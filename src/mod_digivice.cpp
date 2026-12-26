// World of Digimon — Digivice partner system (Phase 1).
// Faction Free realm only for now; do not install on main Descension yet.
//
// Flow:
//   login (first time) -> grant Original Digivice, insert mod_digivice_state row
//   use Original       -> gossip "What color do you prefer?" (10 colors)
//   pick color         -> swap item for colored Digivice, open partner gossip
//   pick partner       -> store partner, learn partner spells, summon it
//   use colored        -> toggle summon/dismiss partner
//   level 21           -> Agumon permanently evolves into Greymon
//
// Phase 1 rules (PHASE1_DESIGN.md, locked 2026-12-26):
//   - Partner is for every class. Main-pet slot is exclusive both ways:
//     the partner cannot be called while a non-partner main pet (hunter pet,
//     warlock demon, DK ghoul, water elemental, ...) is out, and main-pet
//     summon spells are blocked while the partner is out. Guardians and
//     temporary minions use a different slot and coexist.
//   - Partner level matches the owner on summon and on owner level-up.
//   - Death/revive/heal/feed follow hunter-pet rules (core pet handling plus
//     the cloned Revive/Mend/Feed spells below).
//   - Cloned partner spells are learned on partner pick (and re-learned on
//     login if a partner was already chosen) and can only be cast while the
//     owner holds a Digivice.
//
// One ItemScript serves every Digivice item; items are distinguished by entry
// (base entry = Original grant item, base+1..base+10 = the ten colors).
#include "Chat.h"
#include "ConfigValueCache.h"
#include "DatabaseEnv.h"
#include "Item.h"
#include "ItemScript.h"
#include "Log.h"
#include "Pet.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "ScriptedGossip.h"
#include "WorldSession.h"

#include "Spell.h"
#include "Bag.h"
#include "WorldPacket.h"
#include "Opcodes.h"
#include "CharmInfo.h"
#include "AllSpellScript.h"
#include "ServerScript.h"
#include "UnitScript.h"
#include <algorithm>
#include "SpellInfo.h"
#include "MotionMaster.h"
#include "TargetedMovementGenerator.h"
#include <cmath>

#include <array>
#include <string>


namespace Digivice
{
// npc_text IDs seeded by data/sql/db-world/base/mod_digivice.sql. Audit first.
constexpr uint32 GossipTextColorId = 977100;
constexpr uint32 GossipTextPartnerId = 977101;

// Reserved on Faction Free and shared with client/phase1.py.
enum SpellId : uint32
{
    SpellSummonDigimon = 977300, // Digivice item use: "Use: Summon Digimon"
    SpellCallPartner = 977301,
    SpellDismissPartner = 977302,
    SpellRevivePartner = 977303,
    SpellMendPartner = 977304,
    SpellFeedPartner = 977305,
    SpellPepperBreath = 977306, // Agumon (stage 1)
    SpellClaw = 977307,         // Agumon + Greymon
    SpellMegaFlame = 977308,
    SpellPoisonIvy = 977309
};

// Mega Flame unlocks on evolution. PreparePartner sets up the pet bar.
constexpr std::array<uint32, 9> PartnerSpells = {
    SpellCallPartner, SpellDismissPartner, SpellRevivePartner,
    SpellMendPartner, SpellFeedPartner, SpellPepperBreath,
    SpellClaw, SpellMegaFlame, SpellPoisonIvy
};

constexpr std::array<uint32, 9> MainPetSummonSpells = {
    883,   // Call Pet (hunter)
    1515,  // Tame Beast (hunter) — taming would replace the partner slot
    688,   // Summon Imp (warlock)
    697,   // Summon Voidwalker (warlock)
    712,   // Summon Succubus (warlock)
    691,   // Summon Felhunter (warlock)
    30146, // Summon Felguard (warlock)
    46584, // Raise Dead (death knight ghoul pet)
    31687  // Summon Water Elemental (mage)
};

constexpr std::array<char const*, 10> ColorNames = {
    "Original", "Orange", "Blue", "RedOrange", "Purple",
    "Green", "Gray", "Yellow", "Pink", "Black"
};

enum MenuAction : uint32
{
    ActionColorBase = 100,   // + color index 0..9
    ActionPartnerAgumon = 200,
    ActionNoop = 201,
    ActionPartnerPalmon = 202
};

enum class Config : uint8
{
    Enabled,
    ItemEntryBase,
    AgumonEntry,
    GreymonEntry,
    PalmonEntry,
    EvolutionLevel,
    EvolutionStatMultiplier,
    PyromancerFireballSpellId,
    Count
};

class ConfigData : public ConfigValueCache<Config>
{
public:
    ConfigData() : ConfigValueCache(Config::Count) { }

    void BuildConfigCache() override
    {
        SetConfigValue<bool>(Config::Enabled, "Digivice.Enable", true);
        // 900401 = Original grant item; 900402..900411 = ten colors.
        SetConfigValue<uint32>(Config::ItemEntryBase, "Digivice.ItemEntryBase", 900401);
        SetConfigValue<uint32>(Config::AgumonEntry, "Digivice.AgumonEntry", 977200);
        SetConfigValue<uint32>(Config::GreymonEntry, "Digivice.GreymonEntry", 977201);
        SetConfigValue<uint32>(Config::PalmonEntry, "Digivice.PalmonEntry", 977202);
        SetConfigValue<uint32>(Config::EvolutionLevel, "Digivice.EvolutionLevel", 21);
        SetConfigValue<float>(Config::EvolutionStatMultiplier, "Digivice.EvolutionStatMultiplier", 1.5f);
        SetConfigValue<uint32>(Config::PyromancerFireballSpellId,
            "Digivice.PyromancerFireballSpellId", 502011);
    }
};

ConfigData gConfig;

struct State : DataMap::Base
{
    uint8 Color = 0;          // 0 = not chosen yet, else color index + 1
    uint32 PartnerEntry = 0;  // base species creature entry, 0 = none
    uint8 Stage = 0;          // 0 = none, 1 = Rookie (Agumon), 2 = Champion (Greymon)
    bool Fainted = false;
    uint32 Happiness = 166500;
    uint32 Tick = 0, Decay = 0, Flush = 0;
    uint32 ColorDelay = 0, FollowTick = 0;
    bool Returning = false;
    ObjectGuid Active;
    float PendingHealth = 0;
    bool Resummon = false;
    bool Celebrate = false;
    ObjectGuid RoarPet;
};

uint32 ItemBase() { return gConfig.GetConfigValue<uint32>(Config::ItemEntryBase); }
uint32 OriginalEntry() { return ItemBase(); }
uint32 ColoredEntry(uint8 colorIndex) { return ItemBase() + 1 + colorIndex; }
uint32 AgumonEntry() { return gConfig.GetConfigValue<uint32>(Config::AgumonEntry); }
uint32 GreymonEntry() { return gConfig.GetConfigValue<uint32>(Config::GreymonEntry); }

uint32 PalmonEntry() { return gConfig.GetConfigValue<uint32>(Config::PalmonEntry); }

struct PartnerLine
{
    uint32 Base, Champion, RookieAttack, ChampionAttack;
    char const* Evolution;
};

PartnerLine LineFor(uint32 entry)
{
    for (PartnerLine line : std::array<PartnerLine, 2>{{
        {AgumonEntry(), GreymonEntry(), SpellPepperBreath, SpellMegaFlame, "Agumon has evolved into Greymon!"},
        {PalmonEntry(), 0, SpellPoisonIvy, 0, nullptr}
    }})
        if (entry && (entry == line.Base || entry == line.Champion))
            return line;
    return {};
}

void SendMessage(Player* player, char const* message)
{
    ChatHandler(player->GetSession()).SendSysMessage(message);
}


State* LoadState(Player* player)
{
    return player->CustomData.Get<State>("digivice.state");
}

void SaveCare(Player* player, State const& state)
{
    CharacterDatabase.Execute(
        "INSERT INTO mod_digivice_care (guid,fainted,happiness) VALUES ({},{},{}) "
        "ON DUPLICATE KEY UPDATE fainted=VALUES(fainted), happiness=VALUES(happiness)",
        player->GetGUID().GetCounter(), uint32(state.Fainted), state.Happiness);
}

void SaveState(Player* player, State const& state)
{
    CharacterDatabase.Execute(
        "UPDATE mod_digivice_state SET color = {}, partner_entry = {}, stage = {} WHERE guid = {}",
        uint32(state.Color), state.PartnerEntry, uint32(state.Stage),
        player->GetGUID().GetCounter());
}

bool CanUse(Player* player)
{
    if (!gConfig.GetConfigValue<bool>(Config::Enabled))
    {
        SendMessage(player, "The Digivice is dormant.");
        return false;
    }
    if (!player->IsInWorld() || !player->IsAlive())
        return false;
    return true;
}

uint32 StageEntry(State const& state)
{
    auto line = LineFor(state.PartnerEntry);
    if (state.PartnerEntry != line.Base)
        return 0;
    return state.Stage >= 2 && line.Champion ? line.Champion : line.Base;
}

bool IsPartnerEntry(uint32 entry) { return LineFor(entry).Base != 0; }

uint32 AttackFor(uint32 entry)
{
    auto line = LineFor(entry);
    return line.Champion == entry ? line.ChampionAttack : line.RookieAttack;
}

bool IsPartnerOut(Player* player)
{
    Pet* pet = player->GetPet();
    return pet && IsPartnerEntry(pet->GetEntry());
}

// Any Digivice (Original or any color) anywhere in the player's bags.
bool HasDigivice(Player* player)
{
    for (uint32 i = 0; i <= ColorNames.size(); ++i)
        if (player->HasItemCount(ItemBase() + i, 1, false))
            return true;
    return false;
}

constexpr float FollowAngleRightBehind = -2.2f;
constexpr uint32 LevelUpFlash = 47292; // Instant self dummy. Visual 7265, kit 6375, SpellLevelUp.mdx.

float FollowDistance(uint32 entry)
{
    return entry == LineFor(entry).Champion ? 4.5f : 2.0f;
}

Position SummonPoint(Player* owner, uint32 entry)
{
    // Uses the same signed angle, map collision and ground checks as MoveFollow.
    return owner->GetFirstCollisionPosition(FollowDistance(entry), FollowAngleRightBehind);
}

void FollowOwner(Player* owner, Pet* pet, bool fresh)
{
    bool angleChanged = pet->GetFollowAngle() != FollowAngleRightBehind;
    pet->SetFollowAngle(FollowAngleRightBehind);
    auto* charm = pet->GetCharmInfo();
    auto* motion = pet->GetMotionMaster();
    if (!charm || !charm->HasCommandState(COMMAND_FOLLOW) || pet->GetVictim() ||
        pet->HasUnitState(UNIT_STATE_CASTING | UNIT_STATE_ROOT | UNIT_STATE_STUNNED) ||
        motion->GetMotionSlotType(MOTION_SLOT_CONTROLLED) != NULL_MOTION_TYPE)
        return;

    // FollowMovementGenerator adds the follower's combat reach to this range.
    float range = std::max(0.0f, FollowDistance(pet->GetEntry()) - pet->GetCombatReach());
    if (!fresh)
    {
        // PetAI reissues PET_FOLLOW_DIST when it returns from combat.
        // Leave other orders alone and never restart a matching movement spline.
        auto type = motion->GetMotionSlotType(MOTION_SLOT_ACTIVE);
        if (type == FOLLOW_MOTION_TYPE)
        {
            auto* follow = static_cast<FollowMovementGenerator<Creature>*>(motion->GetMotionSlot(MOTION_SLOT_ACTIVE));
            if (follow->GetTarget() != owner || (!angleChanged && std::abs(follow->GetFollowRange() - range) < 0.001f))
                return;
        }
        else if (type != NULL_MOTION_TYPE && type != IDLE_MOTION_TYPE)
            return;
    }
    else
    {
        pet->StopMoving();
        motion->Clear(false);
        // A saved pet loads at the core's default position, ignoring SummonPet coordinates.
        Position point = SummonPoint(owner, pet->GetEntry());
        if (!owner->GetTransport() && pet->GetExactDistSq(&point) > 0.04f)
            pet->NearTeleportTo(point);
    }
    motion->MoveFollow(owner, range, FollowAngleRightBehind);
}

struct ChampionBase : DataMap::Base
{
    uint32 Level = 0;
    float Min = 0, Max = 0;
};

void ApplyStageStats(Pet* pet, bool newBase)
{
    if (pet->GetEntry() != GreymonEntry())
        return;
    // Guardian::InitStatsForLevel uses these exact integer ranges for HUNTER_PET.
    // Reconstruct on a level change if the post-init callback hasn't run yet.
    auto* base = pet->CustomData.GetDefault<ChampionBase>("digivice.champion");
    uint32 level = pet->GetLevel();
    if (base->Level != level || newBase)
    {
        base->Level = level;
        base->Min = float(level - level / 4);
        base->Max = float(level + level / 4);
    }
    float const factor = std::clamp(gConfig.GetConfigValue<float>(Config::EvolutionStatMultiplier), 1.0f, 10.0f);
    // Derive the unscaled percentage from live auras. Never read back a
    // scaled stat as the next baseline. Aura removal can reset TOTAL_PCT.
    float health = factor * pet->GetTotalAuraMultiplier(SPELL_AURA_MOD_INCREASE_HEALTH_PERCENT);
    if (std::abs(pet->GetPctModifierValue(UNIT_MOD_HEALTH, TOTAL_PCT) - health) > 0.0001f)
    {
        float hp = pet->GetHealthPct();
        pet->SetStatPctModifier(UNIT_MOD_HEALTH, TOTAL_PCT, health);
        if (hp > 0)
            pet->SetHealth(std::max<uint32>(1, uint32(std::lround(pet->GetMaxHealth() * hp / 100.0f))));
    }
    pet->SetStatPctModifier(UNIT_MOD_ARMOR, TOTAL_PCT,
        factor * pet->GetTotalAuraMultiplierByMiscMask(SPELL_AURA_MOD_RESISTANCE_PCT, SPELL_SCHOOL_MASK_NORMAL));
    pet->SetStatPctModifier(UNIT_MOD_ATTACK_POWER, TOTAL_PCT,
        factor * pet->GetTotalAuraMultiplier(SPELL_AURA_MOD_ATTACK_POWER_PCT));

    // Guardian::UpdateDamagePhysical ignores the template DamageModifier.
    // Scale only the weapon contribution here. AP is already multiplied above.
    if (pet->GetWeaponDamageRange(BASE_ATTACK, MINDAMAGE) != base->Min * factor ||
        pet->GetWeaponDamageRange(BASE_ATTACK, MAXDAMAGE) != base->Max * factor)
    {
        pet->SetBaseWeaponDamage(BASE_ATTACK, MINDAMAGE, base->Min * factor);
        pet->SetBaseWeaponDamage(BASE_ATTACK, MAXDAMAGE, base->Max * factor);
        pet->UpdateDamagePhysical(BASE_ATTACK);
    }
}


void PreparePartner(Player* player, Pet* pet, State& state)
{
    if (pet->isBeingLoaded() || !pet->IsAlive())
        return;

    if (pet->GetLevel() != player->GetLevel())
        pet->GivePetLevel(player->GetLevel());
    ApplyStageStats(pet, false);
    if (state.Active == pet->GetGUID())
        return;
    FollowOwner(player, pet, true);

    state.Active = pet->GetGUID();
    state.RoarPet = state.Active;
    state.Returning = false;
    state.FollowTick = 0;
    pet->setPowerType(POWER_FOCUS);
    pet->SetMaxPower(POWER_FOCUS, 100);
    pet->SetPower(POWER_FOCUS, 100);
    pet->SetMaxPower(POWER_HAPPINESS, HAPPINESS_LEVEL_SIZE * 3);
    pet->SetPower(POWER_HAPPINESS, state.Happiness);
    if (state.PendingHealth > 0)
    {
        pet->SetHealth(std::max<uint32>(1, uint32(pet->GetMaxHealth() * state.PendingHealth / 100.0f)));
        state.PendingHealth = 0;
    }
    if (auto* charm = pet->GetCharmInfo())
        charm->SetPetNumber(charm->GetPetNumber(), true);
    uint32 breath = AttackFor(pet->GetEntry());
    for (uint32 id : {breath, uint32(SpellClaw)})
        if (!pet->HasSpell(id))
            pet->learnSpell(id);
    player->PetSpellInitialize();
    if (state.Celebrate && pet->GetEntry() == GreymonEntry())
    {
        state.Celebrate = false;
        pet->CastSpell(pet, LevelUpFlash, true);
    }
}

void DismissPartner(Player* player)
{
    if (!IsPartnerOut(player))
        return;
    Pet* pet = player->GetPet();
    if (auto* state = LoadState(player); state && state->Active == pet->GetGUID())
    {
        state->Happiness = pet->GetPower(POWER_HAPPINESS);
        SaveCare(player, *state);
        state->Active.Clear();
    }
    pet->AttackStop();
    pet->StopMoving();
    pet->GetMotionMaster()->Clear(false);
    player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT);
}

bool SummonPartner(Player* player, State& state, bool revive = false)
{
    uint32 entry = StageEntry(state);
    if (!state.PartnerEntry || !HasDigivice(player) || !IsPartnerEntry(entry))
        return false;
    if (state.Fainted != revive)
    {
        SendMessage(player, "Use Revive Partner first.");
        return false;
    }
    if (!player->GetPetGUID().IsEmpty() && !player->GetPet())
    {
        SendMessage(player, "Dismiss your current main pet first.");
        return false;
    }
    if (Pet* current = player->GetPet())
    {
        if (!IsPartnerEntry(current->GetEntry()))
        {
            SendMessage(player, "Dismiss your main pet before calling your partner Digimon.");
            return false;
        }
        if (!revive || current->IsAlive())
            return false;
        DismissPartner(player);
    }
    Position point = SummonPoint(player, entry);
    // SUMMON_PET keeps the partner separate from unslotted hunter pets.
    // A successful asynchronous database load can return nullptr.
    Pet* pet = player->SummonPet(entry, point.GetPositionX(), point.GetPositionY(),
        point.GetPositionZ(), player->GetOrientation(), SUMMON_PET);
    if (!pet)
        pet = player->GetPet();
    if (!pet || pet->GetEntry() != entry)
    {
        SendMessage(player, "Your partner could not answer the call.");
        return false;
    }
    if (revive)
    {
        state.Fainted = false;
        state.PendingHealth = 15;
        SaveCare(player, state);
    }
    PreparePartner(player, pet, state);
    return true;
}

void Progress(Player* player, State& state)
{
    if (!state.PartnerEntry)
        return;
    auto line = LineFor(state.PartnerEntry);
    if (!line.Base || line.Base != state.PartnerEntry)
        return;
    if (line.Champion && state.Stage < 2 && player->GetLevel() >= gConfig.GetConfigValue<uint32>(Config::EvolutionLevel))
    {
        state.Stage = 2;
        state.Celebrate = true;
        SaveState(player, state);
        SendMessage(player, line.Evolution);
    }
    for (uint32 id : PartnerSpells)
        if ((id < SpellPepperBreath || id == SpellClaw || id == AttackFor(StageEntry(state))) && !player->HasSpell(id))
            player->learnSpell(id);
    if (IsPartnerOut(player))
    {
        Pet* pet = player->GetPet();
        if (pet->isBeingLoaded())
            return;
        if (pet->GetEntry() != StageEntry(state))
        {
            if (pet->IsAlive() && state.PendingHealth <= 0)
                state.PendingHealth = pet->GetHealthPct();
            // Allow the map to finish removing the old unit and its spline
            // before the normal call path creates the champion on a later tick.
            if (state.Celebrate && pet->IsAlive())
                pet->CastSpell(pet, LevelUpFlash, true);
            DismissPartner(player);
            state.Resummon = !state.Fainted;
            state.Tick = 0;
        }
        else
            PreparePartner(player, pet, state);
    }
}


void ShowColorMenu(Player* player, Item* item)
{
    ClearGossipMenuFor(player);
    for (uint8 i = 0; i < ColorNames.size(); ++i)
        AddGossipItemFor(player, GOSSIP_ICON_CHAT, ColorNames[i],
            GOSSIP_SENDER_MAIN, ActionColorBase + i);
    SendGossipMenuFor(player, GossipTextColorId, item->GetGUID());
}

void ShowPartnerMenu(Player* player, Item* item)
{
    ClearGossipMenuFor(player);
    AddGossipItemFor(player, GOSSIP_ICON_BATTLE, "Agumon",
        GOSSIP_SENDER_MAIN, ActionPartnerAgumon);
    AddGossipItemFor(player, GOSSIP_ICON_BATTLE, "Palmon",
        GOSSIP_SENDER_MAIN, ActionPartnerPalmon);
    SendGossipMenuFor(player, GossipTextPartnerId, item->GetGUID());
}

class DigiviceWorldScript : public WorldScript
{
public:
    DigiviceWorldScript() : WorldScript("DigiviceWorldScript", {
        WORLDHOOK_ON_BEFORE_CONFIG_LOAD
    }) { }

    void OnBeforeConfigLoad(bool reload) override
    {
        gConfig.Initialize(reload);
    }
};


class DigivicePlayerScript : public PlayerScript
{
public:
    DigivicePlayerScript() : PlayerScript("DigivicePlayerScript", {
        PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_LOGOUT, PLAYERHOOK_ON_LEVEL_CHANGED,
        PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_CAN_GIVE_LEVEL,
        PLAYERHOOK_ON_BEFORE_GUARDIAN_INIT_STATS_FOR_LEVEL,
        PLAYERHOOK_ON_AFTER_GUARDIAN_INIT_STATS_FOR_LEVEL
    }) { }

    void OnPlayerBeforeGuardianInitStatsForLevel(Player*, Guardian* guardian,
        CreatureTemplate const*, PetType& type) override
    {
        if (guardian->IsPet() && IsPartnerEntry(guardian->GetEntry()))
            type = HUNTER_PET;
    }

    void OnPlayerAfterGuardianInitStatsForLevel(Player*, Guardian* guardian) override
    {
        if (guardian->IsPet() && guardian->GetEntry() == GreymonEntry())
            ApplyStageStats(guardian->ToPet(), true);
    }

    void OnPlayerLogin(Player* player) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled))
            return;
        uint32 guid = player->GetGUID().GetCounter();
        auto* state = player->CustomData.GetDefault<State>("digivice.state");
        QueryResult result = CharacterDatabase.Query(
            "SELECT color,partner_entry,stage,fainted,happiness "
            "FROM mod_digivice_state LEFT JOIN mod_digivice_care USING(guid) WHERE guid={}", guid);
        if (result)
        {
            auto* f = result->Fetch();
            state->Color = f[0].Get<uint8>();
            state->PartnerEntry = f[1].Get<uint32>();
            state->Stage = f[2].Get<uint8>();
            state->Fainted = f[3].Get<uint32>() != 0;
            state->Happiness = f[4].IsNull() ? 166500 : f[4].Get<uint32>();
        }
        if (!state->Color && !HasDigivice(player) && !player->HasItemCount(OriginalEntry(), 1, true))
        {
            if (!player->AddItem(OriginalEntry(), 1))
            {
                SendMessage(player, "Free a bag slot and relog to receive your Digivice.");
                return;
            }
            SendMessage(player, "A Digivice has appeared in your bags.");
        }
        if (!result)
            CharacterDatabase.Execute("INSERT IGNORE INTO mod_digivice_state (guid) VALUES ({})", guid);
        // Keep delayed work on the logged-in player. Logout discards the timer.
        state->ColorDelay = state->Color ? 0 : 3000;
        state->Active.Clear();
        Progress(player, *state);
    }

    void OnPlayerLogout(Player* player) override
    {
        if (auto* state = LoadState(player); state && state->PartnerEntry)
        {
            if (IsPartnerOut(player) && state->Active == player->GetPet()->GetGUID())
                state->Happiness = player->GetPet()->GetPower(POWER_HAPPINESS);
            SaveCare(player, *state);
        }
    }

    // GiveLevel synchronizes the pet and fills its health before LevelChanged.
    bool OnPlayerCanGiveLevel(Player* player, uint8 nextLevel) override
    {
        auto* state = LoadState(player);
        if (state && LineFor(state->PartnerEntry).Champion && state->Stage == 1 && nextLevel >= gConfig.GetConfigValue<uint32>(Config::EvolutionLevel)
            && IsPartnerOut(player) && player->GetPet()->IsAlive())
            state->PendingHealth = player->GetPet()->GetHealthPct();
        return true;
    }

    void OnPlayerLevelChanged(Player* player, uint8) override
    {
        if (auto* state = LoadState(player))
            Progress(player, *state);
    }

    void OnPlayerUpdate(Player* player, uint32 elapsed) override
    {
        auto* state = LoadState(player);
        if (!state || !gConfig.GetConfigValue<bool>(Config::Enabled))
            return;
        if (state->ColorDelay && !state->Color)
        {
            if (state->ColorDelay > elapsed)
                state->ColorDelay -= elapsed;
            else if (player->IsInWorld() && player->IsAlive() && !player->IsInCombat())
            {
                state->ColorDelay = 0;
                if (Item* original = player->GetItemByEntry(OriginalEntry()))
                    ShowColorMenu(player, original);
            }
        }
        if (!state->PartnerEntry || (state->Tick += elapsed) < (state->Resummon ? 1000u : 500u))
            return;
        uint32 tick = state->Tick;
        state->Tick = 0;
        if (state->Resummon)
        {
            state->Resummon = false;
            if (player->IsAlive() && player->IsInWorld() && player->GetPetGUID().IsEmpty())
                SummonPartner(player, *state);
            return;
        }
        Pet* pet = player->GetPet();
        if (!pet || !IsPartnerEntry(pet->GetEntry()) || pet->isBeingLoaded())
            return;
        if (!HasDigivice(player) || (state->Fainted && pet->IsAlive()))
        {
            DismissPartner(player);
            return;
        }
        if (!pet->IsAlive())
            return;
        if (pet->GetEntry() != StageEntry(*state))
        {
            Progress(player, *state);
            return;
        }
        // Emit the roar after the client's create and flash packets.
        if (pet->IsInCombat() || player->IsInCombat())
            state->Returning = true;
        else if (state->Returning || (state->FollowTick += tick) >= 2000)
        {
            state->Returning = false;
            state->FollowTick = 0;
            FollowOwner(player, pet, false);
        }
        if (state->RoarPet == pet->GetGUID())
        {
            state->RoarPet.Clear();
            pet->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
        }
        PreparePartner(player, pet, *state);
        if ((state->Decay += tick) >= 7500)
        {
            state->Decay %= 7500;
            pet->LoseHappiness();
        }
        state->Happiness = pet->GetPower(POWER_HAPPINESS);
        if ((state->Flush += tick) >= 60000)
        {
            SaveCare(player, *state);
            state->Flush = 0;
        }
    }
};

class PartnerDeath : public UnitScript
{
public:
    PartnerDeath() : UnitScript("DigiviceDeath", true, {UNITHOOK_ON_UNIT_DEATH}) { }
    void OnUnitDeath(Unit* unit, Unit*) override
    {
        if (!unit->IsPet() || !IsPartnerEntry(unit->GetEntry()))
            return;
        Player* owner = unit->ToPet()->GetOwner();
        auto* state = owner ? LoadState(owner) : nullptr;
        if (!state || state->Fainted)
            return;
        state->Fainted = true;
        if (!owner->InBattleground())
            unit->ModifyPower(POWER_HAPPINESS, -HAPPINESS_LEVEL_SIZE);
        state->Happiness = unit->GetPower(POWER_HAPPINESS);
        SaveCare(owner, *state);
    }
};



class item_digivice : public ItemScript
{
public:
    item_digivice() : ItemScript("item_digivice") { }

    bool OnUse(Player* player, Item* item, SpellCastTargets const& /*targets*/) override
    {
        // Fix-cycle rule: item OnUse acknowledges with
        // SendEquipError(EQUIP_ERR_NONE), and the use spell is the custom
        // instant 977300 "Summon Digimon" — never 483 (Learning; core clears
        // it without a second spell trigger) and no longer 93216 "Drink up!".
        player->SendEquipError(EQUIP_ERR_NONE, item, nullptr);

        if (!CanUse(player) || !HasDigivice(player))
            return true;

        State* state = LoadState(player);
        if (!state)
        {
            SendMessage(player, "This Digivice is not attuned to you.");
            return true;
        }

        if (item->GetEntry() == OriginalEntry() && state->Color == 0)
        {
            state->ColorDelay = 0;
            ShowColorMenu(player, item);
            return true;
        }

        if (state->PartnerEntry == 0)
        {
            ShowPartnerMenu(player, item);
            return true;
        }

        // Toggle summon/dismiss. (Later, once Call/Dismiss spells are in
        // everyday use, right-click becomes a gossip menu for branched
        // evolutions etc. — decided 2026-12-26, not Phase 1.)
        if (IsPartnerOut(player))
            DismissPartner(player);
        else
            SummonPartner(player, *state);
        return true;
    }

    void OnGossipSelect(Player* player, Item* item, uint32 sender, uint32 action) override
    {
        if (sender != GOSSIP_SENDER_MAIN || !CanUse(player))
        {
            CloseGossipMenuFor(player);
            return;
        }

        State* state = LoadState(player);
        if (!state || !HasDigivice(player))
        {
            CloseGossipMenuFor(player);
            return;
        }

        if (!state->Color && item->GetEntry() == OriginalEntry() &&
            action >= ActionColorBase && action < ActionColorBase + ColorNames.size())
        {
            uint8 const colorIndex = uint8(action - ActionColorBase);
            uint32 const newEntry = ColoredEntry(colorIndex);

            // Add the colored Digivice first so a full bag cannot eat the
            // Original. NO_USER_DESTROY only gates client deletion.
            if (!player->AddItem(newEntry, 1))
            {
                CloseGossipMenuFor(player);
                SendMessage(player, "Free a bag slot first.");
                return;
            }

            player->DestroyItemCount(OriginalEntry(), 1, true);
            state->ColorDelay = 0;
            state->Color = colorIndex + 1;
            SaveState(player, *state);

            if (state->PartnerEntry == 0)
                ShowPartnerMenu(player, player->GetItemByEntry(newEntry));
            else
                CloseGossipMenuFor(player);
            return;
        }

        if ((action == ActionPartnerAgumon || action == ActionPartnerPalmon) && !state->PartnerEntry && state->Color &&
            item->GetEntry() == ColoredEntry(state->Color - 1))
        {
            state->PartnerEntry = action == ActionPartnerPalmon ? PalmonEntry() : AgumonEntry();
            state->Stage = 1;
            SaveState(player, *state);
            Progress(player, *state);
            CloseGossipMenuFor(player);
            SendMessage(player, action == ActionPartnerPalmon ? "Palmon is now your partner!" : "Agumon is now your partner!");
            SummonPartner(player, *state);
            return;
        }

        CloseGossipMenuFor(player);
    }
};

// SummonProperties category PET in the locked Faction Free DBC. Guardians,
// temporary minions and totems in the other categories keep their own slots.
bool MainPetSpell(SpellInfo const* info)
{
    if (std::find(MainPetSummonSpells.begin(), MainPetSummonSpells.end(), info->Id) != MainPetSummonSpells.end())
        return true;
    for (auto const& effect : info->Effects)
    {
        switch (effect.Effect)
        {
            case SPELL_EFFECT_SUMMON_PET:
            case SPELL_EFFECT_TAMECREATURE:
            case SPELL_EFFECT_CREATE_TAMED_PET:
                return true;
            case SPELL_EFFECT_SUMMON:
                switch (effect.MiscValueB)
                {
                    case 67: case 207: case 669: case 711: case 825: case 833:
                    case 921: case 1161: case 1163: case 1342: case 1442: case 1561:
                    case 1562: case 1721: case 1942: case 2002: case 7861:
                        return true;
                }
                break;
        }
    }
    return false;
}

int32 FocusCost(uint32 id)
{
    return id == SpellClaw ? 25 : id == SpellMegaFlame ? 40 : 30;
}

// A single global hook also catches triggered custom-class pet summons.
// No per-spell SQL binding is needed. Owner shortcuts delegate to the pet
// so damage, range, cooldowns and the projectile all originate on the pet.
class PartnerCasts : public AllSpellScript
{
public:
    PartnerCasts() : AllSpellScript("DigiviceCasts",
        {ALLSPELLHOOK_ON_SPELL_CHECK_CAST, ALLSPELLHOOK_ON_CAST, ALLSPELLHOOK_ON_PREPARE}) { }

    void OnSpellPrepare(Spell*, Unit* caster, SpellInfo const* info) override
    {
        // Chase and follow suspend while UNIT_STATE_CASTING is set. Stop the
        // current spline immediately and let the core resume it on release/cancel.
        if (caster && caster->IsPet() && IsPartnerEntry(caster->GetEntry()) &&
            info->Id == AttackFor(caster->GetEntry()))
            caster->StopMoving();
    }

    void OnSpellCheckCast(Spell* spell, bool strict, SpellCastResult& result) override
    {
        Unit* caster = spell->GetCaster();
        if (!caster || result != SPELL_CAST_OK)
            return;
        uint32 id = spell->GetSpellInfo()->Id;
        Player* owner = caster->ToPlayer();
        if (id < SpellCallPartner || id > SpellPoisonIvy)
        {
            if (owner && !owner->GetPetGUID().IsEmpty() && MainPetSpell(spell->GetSpellInfo()) && IsPartnerOut(owner))
            {
                if (strict)
                    SendMessage(owner, "Dismiss your partner Digimon before summoning a main pet.");
                result = SPELL_FAILED_ALREADY_HAVE_SUMMON;
            }
            return;
        }
        if (!owner && caster->IsPet())
            owner = caster->ToPet()->GetOwner();
        State* state = owner ? LoadState(owner) : nullptr;
        if (!state || !state->PartnerEntry || !HasDigivice(owner) || !owner->IsAlive() ||
            !gConfig.GetConfigValue<bool>(Config::Enabled))
        {
            result = SPELL_FAILED_CANT_DO_THAT_RIGHT_NOW;
            return;
        }
        Pet* pet = owner->GetPet();
        if (caster != owner && (caster != pet || id < SpellPepperBreath))
        {
            result = SPELL_FAILED_BAD_TARGETS;
            return;
        }
        if (id == SpellCallPartner || id == SpellRevivePartner)
        {
            if (!owner->GetPetGUID().IsEmpty() && (!pet || !IsPartnerEntry(pet->GetEntry()) || pet->IsAlive() || id != SpellRevivePartner))
            {
                if (strict)
                    SendMessage(owner, "Dismiss your current pet first.");
                result = SPELL_FAILED_ALREADY_HAVE_SUMMON;
            }
            else if (state->Fainted != (id == SpellRevivePartner))
                result = state->Fainted ? SPELL_FAILED_TARGETS_DEAD : SPELL_FAILED_TARGET_NOT_DEAD;
            return;
        }
        if (!pet || pet->GetEntry() != StageEntry(*state) || pet->isBeingLoaded() ||
            (id != SpellDismissPartner && (!pet->IsAlive() || state->Fainted)))
        {
            result = SPELL_FAILED_NO_PET;
            return;
        }
        if (id < SpellPepperBreath)
            return;
        if (id != SpellClaw && id != AttackFor(pet->GetEntry()))
        {
            if (strict)
                SendMessage(owner, "This attack belongs to a different partner or evolution stage.");
            result = SPELL_FAILED_DONT_REPORT;
            return;
        }
        if (pet->GetPower(POWER_FOCUS) < FocusCost(id))
        {
            result = SPELL_FAILED_NO_POWER;
            return;
        }
        if (caster == owner)
        {
            result = SPELL_FAILED_DONT_REPORT;
            Unit* target = spell->m_targets.GetUnitTarget();
            if (strict && target && pet->HasSpell(id) && owner->IsValidAttackTarget(target))
                pet->CastSpell(target, id, false);
        }
    }

    void OnSpellCast(Spell*, Unit* caster, SpellInfo const* info, bool) override
    {
        if (!caster || info->Id < SpellCallPartner || info->Id > SpellPoisonIvy)
            return;
        if (caster->IsPet() && info->Id >= SpellPepperBreath && IsPartnerEntry(caster->GetEntry()))
        {
            caster->ModifyPower(POWER_FOCUS, -FocusCost(info->Id));
            return;
        }
        Player* owner = caster->ToPlayer();
        State* state = owner ? LoadState(owner) : nullptr;
        if (!state || !HasDigivice(owner))
            return;
        switch (info->Id)
        {
            case SpellCallPartner: SummonPartner(owner, *state); break;
            case SpellRevivePartner: SummonPartner(owner, *state, true); break;
            case SpellDismissPartner: DismissPartner(owner); break;
        }
    }
};



bool ContainsDevice(Item* item)
{
    if (!item)
        return false;
    if (item->GetEntry() >= ItemBase() && item->GetEntry() <= ItemBase() + ColorNames.size())
        return true;
    if (Bag* bag = item->ToBag())
        for (uint32 i = 0; i < bag->GetBagSize(); ++i)
            if (ContainsDevice(bag->GetItemByPos(i)))
                return true;
    return false;
}

class PartnerStorage : public ServerScript
{
public:
    PartnerStorage() : ServerScript("DigiviceStorage", {SERVERHOOK_CAN_PACKET_RECEIVE}) { }
    bool CanPacketReceive(WorldSession* session, WorldPacket const& packet) override
    {
        Player* player = session ? session->GetPlayer() : nullptr;
        if (!player || packet.size() < 2)
            return true;
        uint8 const* b = packet.contents();
        uint8 from = b[0], slot = b[1], to = INVENTORY_SLOT_BAG_0, dest = NULL_SLOT;
        bool automatic = false;
        switch (packet.GetOpcode())
        {
            case CMSG_AUTOBANK_ITEM:
            case CMSG_AUTOSTORE_BANK_ITEM:
                automatic = true;
                break;
            case CMSG_AUTOSTORE_BAG_ITEM:
                if (packet.size() < 3) return true;
                to = b[2];
                break;
            case CMSG_SWAP_INV_ITEM:
                from = INVENTORY_SLOT_BAG_0; dest = b[0];
                break;
            case CMSG_SWAP_ITEM:
                if (packet.size() < 4) return true;
                to = b[0]; dest = b[1]; from = b[2]; slot = b[3];
                break;
            case CMSG_SPLIT_ITEM:
                if (packet.size() < 4) return true;
                to = b[2]; dest = b[3];
                break;
            default:
                return true;
        }
        bool leaving = Player::IsBankPos(from, slot);
        bool entering = automatic ? !leaving : Player::IsBankPos(to, dest);
        if (leaving == entering || (leaving && dest == NULL_SLOT))
            return true;
        Item* item = leaving ? player->GetItemByPos(to, dest) : player->GetItemByPos(from, slot);
        if (!ContainsDevice(item))
            return true;
        player->SendEquipError(EQUIP_ERR_NONE, item, nullptr);
        SendMessage(player, "Keep your Digivice in your bags.");
        return false;
    }
};
} // namespace Digivice

void AddSC_mod_digivice()
{
    new Digivice::DigiviceWorldScript();
    new Digivice::DigivicePlayerScript();
    new Digivice::item_digivice();
    new Digivice::PartnerDeath();
    new Digivice::PartnerCasts();
    new Digivice::PartnerStorage();
}

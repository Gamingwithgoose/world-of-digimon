// World of Digimon — Digivice partner system (Phase 1).
// Faction Free realm only for now; do not install on main Descension yet.
//
// Flow:
//   login (first time) -> grant Original Digivice, insert mod_digivice_state row
//   use Original       -> gossip "What color do you prefer?" (10 colors)
//   pick color         -> swap item for colored Digivice, open partner gossip
//   pick partner       -> store partner, learn partner spells, summon it
//   use colored        -> toggle summon/dismiss partner
//   level 20           -> Agumon permanently evolves into Greymon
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
#include "SpellScript.h"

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
    SpellMegaFlame = 977308     // Greymon (stage 2)
};

// Mega Flame unlocks on evolution. PreparePartner sets up the pet bar.
constexpr std::array<uint32, 8> PartnerSpells = {
    SpellCallPartner, SpellDismissPartner, SpellRevivePartner,
    SpellMendPartner, SpellFeedPartner, SpellPepperBreath,
    SpellClaw, SpellMegaFlame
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
    ActionNoop = 201
};

enum class Config : uint8
{
    Enabled,
    ItemEntryBase,
    AgumonEntry,
    GreymonEntry,
    EvolutionLevel,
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
        SetConfigValue<uint32>(Config::EvolutionLevel, "Digivice.EvolutionLevel", 20);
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
    ObjectGuid Active;
    float PendingHealth = 0;
};

uint32 ItemBase() { return gConfig.GetConfigValue<uint32>(Config::ItemEntryBase); }
uint32 OriginalEntry() { return ItemBase(); }
uint32 ColoredEntry(uint8 colorIndex) { return ItemBase() + 1 + colorIndex; }
uint32 AgumonEntry() { return gConfig.GetConfigValue<uint32>(Config::AgumonEntry); }
uint32 GreymonEntry() { return gConfig.GetConfigValue<uint32>(Config::GreymonEntry); }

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

// Creature entry to summon for the current stage. PartnerEntry stays the
// base species (Agumon); evolution only advances Stage, permanently.
uint32 StageEntry(State const& state)
{
    if (state.Stage >= 2)
        return GreymonEntry();
    return state.PartnerEntry;
}

bool IsPartnerEntry(uint32 entry)
{
    return entry != 0 && (entry == AgumonEntry() || entry == GreymonEntry());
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

void PreparePartner(Player* player, Pet* pet, State& state)
{
    if (pet->isBeingLoaded() || !pet->IsAlive())
        return;

    if (pet->GetLevel() != player->GetLevel())
        pet->GivePetLevel(player->GetLevel());
    if (state.Active == pet->GetGUID())
        return;

    state.Active = pet->GetGUID();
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
    uint32 breath = pet->GetEntry() == GreymonEntry() ? SpellMegaFlame : SpellPepperBreath;
    for (uint32 id : {breath, uint32(SpellClaw)})
        if (!pet->HasSpell(id))
            pet->learnSpell(id);
    player->PetSpellInitialize();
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
    float x, y, z;
    player->GetClosePoint(x, y, z, player->GetCombatReach(), 2.0f);
    // SUMMON_PET keeps the partner separate from unslotted hunter pets.
    // A successful asynchronous database load can return nullptr.
    Pet* pet = player->SummonPet(entry, x, y, z, player->GetOrientation(), SUMMON_PET);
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
    if (state.Stage < 2 && player->GetLevel() >= gConfig.GetConfigValue<uint32>(Config::EvolutionLevel))
    {
        state.Stage = 2;
        SaveState(player, state);
        SendMessage(player, "Agumon has evolved into Greymon!");
    }
    for (uint32 id : PartnerSpells)
        if ((id != SpellMegaFlame || state.Stage >= 2) && !player->HasSpell(id))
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
            DismissPartner(player);
            if (!state.Fainted)
                SummonPartner(player, state);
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
        PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_CAN_GIVE_LEVEL, PLAYERHOOK_ON_BEFORE_GUARDIAN_INIT_STATS_FOR_LEVEL
    }) { }

    void OnPlayerBeforeGuardianInitStatsForLevel(Player*, Guardian* guardian,
        CreatureTemplate const*, PetType& type) override
    {
        if (guardian->IsPet() && IsPartnerEntry(guardian->GetEntry()))
            type = HUNTER_PET;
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
        if (state && state->Stage == 1 && nextLevel >= gConfig.GetConfigValue<uint32>(Config::EvolutionLevel)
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
        if (!state || !state->PartnerEntry || (state->Tick += elapsed) < 500)
            return;
        uint32 tick = state->Tick;
        state->Tick = 0;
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
            state->Color = colorIndex + 1;
            SaveState(player, *state);

            if (state->PartnerEntry == 0)
                ShowPartnerMenu(player, player->GetItemByEntry(newEntry));
            else
                CloseGossipMenuFor(player);
            return;
        }

        if (action == ActionPartnerAgumon && !state->PartnerEntry && state->Color &&
            item->GetEntry() == ColoredEntry(state->Color - 1))
        {
            state->PartnerEntry = AgumonEntry();
            state->Stage = 1;
            SaveState(player, *state);
            Progress(player, *state);
            CloseGossipMenuFor(player);
            SendMessage(player, "Agumon is now your partner!");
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
        {ALLSPELLHOOK_ON_SPELL_CHECK_CAST, ALLSPELLHOOK_ON_CAST}) { }

    void OnSpellCheckCast(Spell* spell, bool strict, SpellCastResult& result) override
    {
        Unit* caster = spell->GetCaster();
        if (!caster || result != SPELL_CAST_OK)
            return;
        uint32 id = spell->GetSpellInfo()->Id;
        Player* owner = caster->ToPlayer();
        if (id < SpellCallPartner || id > SpellMegaFlame)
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
        if ((id == SpellMegaFlame && state->Stage < 2) || (id == SpellPepperBreath && state->Stage >= 2))
        {
            result = SPELL_FAILED_BAD_TARGETS;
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
        if (!caster || info->Id < SpellCallPartner || info->Id > SpellMegaFlame)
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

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
//
// TODO(verify-in-fork): every API marked as such below is standard
// AzerothCore but is NOT evidenced in this repo's existing code/docs, and
// this file is uncompiled. Codex: check each one against the fork headers
// (SDK build) before trusting it. See PHASE1_PLUGIN_SQL.md for the list.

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

// TODO(verify-in-fork): SpellScript / Spell / spell-result headers and the
// PrepareSpellScript + RegisterSpellScript macros in the plugin SDK.
#include "Spell.h"
#include "SpellDefines.h"
#include "SpellInfo.h"
#include "SpellScript.h"

#include <array>
#include <cmath>
#include <string>
#include <unordered_map>

namespace Digivice
{
// npc_text IDs seeded by data/sql/db-world/base/mod_digivice.sql. Audit first.
constexpr uint32 GossipTextColorId = 977100;
constexpr uint32 GossipTextPartnerId = 977101;

// Custom spell IDs (spell_dbc rows in mod_digivice.sql). Verified free in
// repo text 2026-12-26; still audit against the Faction Free DB + client
// Spell.dbc before applying.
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

// Learned by the player on partner pick. Pepper Breath / Claw / Mega Flame
// are also in petcreateinfo_spells so they appear on the partner's pet bar.
constexpr std::array<uint32, 8> PartnerSpells = {
    SpellCallPartner, SpellDismissPartner, SpellRevivePartner,
    SpellMendPartner, SpellFeedPartner, SpellPepperBreath,
    SpellClaw, SpellMegaFlame
};

// Main-pet summon spells blocked while the partner is out. Standard 3.3.5a
// IDs; TODO(verify-in-fork): audit CoA custom classes for additional
// main-pet summons (and Call Pet ranks) and extend this list + the
// spell_script_names rows in mod_digivice.sql together.
// Guardians/minions (Shadowfiend, Feral Spirit, Necromancer skeletons, ...)
// are deliberately NOT listed: they coexist with the partner.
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
        // 21, not 20: the level-20 spec window hid the evolution moment in
        // Trey's 2026-12-26 in-game test.
        SetConfigValue<uint32>(Config::EvolutionLevel, "Digivice.EvolutionLevel", 21);
        // Champion stat multiplier vs Rookie at the same owner level
        // (Trey: Agumon attack 30 -> Greymon 45). Applied in
        // ApplyStageStats; SQL DamageModifier mirrors it for melee damage.
        SetConfigValue<float>(Config::EvolutionStatMultiplier,
            "Digivice.EvolutionStatMultiplier", 1.5f);
        // TODO-verify: donor spell whose visual/projectile Pepper Breath and
        // Mega Flame clone (Pyromancer fireball). The exact ID is not in the
        // repo/docs, so it stays 0 = unset rather than inventing one. When
        // known, copy its SpellVisualID/Speed into the 977306/977308
        // spell_dbc rows (and client Spell.dbc rows); this config value is
        // documentation for that audit, not read by gameplay code.
        SetConfigValue<uint32>(Config::PyromancerFireballSpellId,
            "Digivice.PyromancerFireballSpellId", 0);
    }
};

ConfigData gConfig;

struct State
{
    uint8 Color = 0;          // 0 = not chosen yet, else color index + 1
    uint32 PartnerEntry = 0;  // base species creature entry, 0 = none
    uint8 Stage = 0;          // 0 = none, 1 = Rookie (Agumon), 2 = Champion (Greymon)
    bool Loaded = false;
};

// Keyed by character GUID counter. Loaded on login, written through on change.
std::unordered_map<uint32, State> gStates;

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
    uint32 const guid = player->GetGUID().GetCounter();
    auto it = gStates.find(guid);
    if (it != gStates.end() && it->second.Loaded)
        return &it->second;

    State state;
    QueryResult result = CharacterDatabase.Query(
        "SELECT color, partner_entry, stage FROM mod_digivice_state WHERE guid = {}", guid);
    if (result)
    {
        Field* fields = result->Fetch();
        state.Color = fields[0].Get<uint8>();
        state.PartnerEntry = fields[1].Get<uint32>();
        state.Stage = fields[2].Get<uint8>();
        state.Loaded = true;
        return &gStates.insert_or_assign(guid, state).first->second;
    }
    return nullptr;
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
// GetItemByEntry is evidenced in the color-swap flow below.
bool HasDigivice(Player* player)
{
    for (uint32 i = 0; i <= ColorNames.size(); ++i)
        if (player->GetItemByEntry(ItemBase() + i))
            return true;
    return false;
}

void LearnPartnerSpells(Player* player)
{
    for (uint32 spellId : PartnerSpells)
    {
        // TODO(verify-in-fork): Player::HasSpell / Player::learnSpell names
        // and signatures (standard AzerothCore: bool HasSpell(uint32),
        // void learnSpell(uint32, bool temporary = false)).
        if (!player->HasSpell(spellId))
            player->learnSpell(spellId);
    }
}

bool SummonPartner(Player* player, State& state); // fwd: evolution resummon


// Follow placement (Trey, 2026-12-26): partner stands to the player's
// RIGHT and slightly behind, not left/far like the stock pet follow.
// Angle is relative to owner facing; sign convention TODO-verify in fork
// (if he ends up mirrored, flip the sign). Distance scales with stage so
// Greymon (DisplayScale 2.7) does not clip the player.
float FollowDistance(State const& state) { return state.Stage >= 2 ? 4.5f : 2.0f; }
constexpr float FollowAngleRightBehind = -2.2f; // radians, right-rear

void ApplyFollowPosition(Player* player, Pet* pet, State const& state)
{
    // TODO(verify-in-fork): MotionMaster::MoveFollow(Unit*, float dist,
    // float angle) signature, and whether core PetAI re-issues its own
    // default follow (left side) and overrides this. If PetAI overrides,
    // the offset must move into a pet AI/update hook instead.
    pet->GetMotionMaster()->MoveFollow(player, FollowDistance(state),
        FollowAngleRightBehind);
}

// Champion stat multiplier. Base stats are captured per pet GUID before
// scaling so re-applying (level sync) never compounds. TODO(verify-in-
// fork): SetMaxHealth/SetArmor/SetBaseAttackPower APIs and whether
// SetLevel/InitializeStatsForLevel recomputes (and thus resets) these;
// if it does, this must run after every stat recompute, which the
// summon + level-sync call sites below cover.
struct BaseStats { uint32 MaxHealth; uint32 Armor; float AttackPower; };
std::unordered_map<uint32, BaseStats> gBaseStats;

void ApplyStageStats(Player* player, Pet* pet, State const& state)
{
    (void)player;
    if (state.Stage < 2)
        return;
    float const mult = gConfig.GetConfigValue<float>(Config::EvolutionStatMultiplier);
    if (mult <= 1.0f)
        return;
    uint32 const guid = pet->GetGUID().GetCounter();
    auto it = gBaseStats.find(guid);
    if (it == gBaseStats.end())
        it = gBaseStats.emplace(guid, BaseStats{ pet->GetMaxHealth(),
            pet->GetArmor(), pet->GetTotalAttackPowerValue(BASE_ATTACK) }).first;
    BaseStats const& base = it->second;
    float const healthPct = pet->GetHealthPct();
    pet->SetMaxHealth(uint32(base.MaxHealth * mult));
    pet->SetHealth(uint32(pet->GetMaxHealth() * healthPct / 100.0f));
    pet->SetArmor(uint32(base.Armor * mult));
    pet->SetBaseAttackPower(base.AttackPower * mult);
}

// Permanent auto-evolution at the configured level. Advances Stage in
// mod_digivice_state; if the old stage is currently out, resummons as the
// new stage at the same health fraction. Returns true if it evolved now.
bool CheckEvolution(Player* player, State& state)
{
    if (state.PartnerEntry == 0 || state.Stage != 1)
        return false;
    if (player->GetLevel() < gConfig.GetConfigValue<uint32>(Config::EvolutionLevel))
        return false;
    // Never evolve a corpse: defer until the partner is revived/called.
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()) && !pet->IsAlive())
        return false;

    state.Stage = 2;
    SaveState(player, state);
    LearnPartnerSpells(player); // Mega Flame check-cast gates on stage anyway
    SendMessage(player, "Your partner is evolving... Agumon digivolved to Greymon!");

    if (Pet* pet = player->GetPet(); pet && pet->GetEntry() == AgumonEntry())
    {
        // TODO(verify-in-fork): Unit::GetHealthPct / SetHealth.
        float const healthPct = pet->GetHealthPct();
        // Stale-animation fix (2026-12-26 test: post-evolution Greymon
        // idled in attack stance and ran in place until death/revive/
        // resummon fixed him): fully remove the old pet and clear its
        // base-stat capture, then summon fresh at the follow position
        // exactly like a manual call, instead of swapping in place.
        gBaseStats.erase(pet->GetGUID().GetCounter());
        pet->GetMotionMaster()->Clear();
        player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT);
        if (SummonPartner(player, state))
            if (Pet* evolved = player->GetPet())
            {
                evolved->SetHealth(uint32(evolved->GetMaxHealth() * healthPct / 100.0f));
                // Evolution moment: roar (Greymon M2 EmoteRoar sequence,
                // DW1 slot 49 head-back) + flash visual. TODO(verify-in-
                // fork): HandleEmoteCommand / EMOTE_ONESHOT_ROAR names,
                // and pick a light-pillar spell visual ID from the fork
                // (not invented here); CastSpell self-visual is the
                // intended route once the donor ID is audited.
                evolved->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
            }
    }
    return true;
}

// Owner-matched level: on summon and on owner level-up while out.
void SyncPartnerLevel(Player* player)
{
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
    {
        // TODO(verify-in-fork): SetLevel alone may not recompute stats in
        // this fork; check InitializeStatsForLevel / UpdateStats, and that
        // family (Ferocity) stat scaling follows the new level.
        pet->SetLevel(player->GetLevel());
        if (State* state = LoadState(player))
        {
            gBaseStats.erase(pet->GetGUID().GetCounter()); // level changed: recapture base
            ApplyStageStats(player, pet, *state);
            ApplyFollowPosition(player, pet, *state);
        }
    }
}

// Partner route: Player::SummonPet with SUMMON_PET (the warlock-style pet).
// Why: it is the only module-accessible mechanism that gives follow + assist
// attack + pet bar + owner scaling hooks out of the box. A TempSummon guardian
// follows but has no pet bar and needs custom AI to attack the owner's target;
// a companion (vanity) pet never fights. Core removes the pet on logout for
// SUMMON_PET. Death follows hunter-pet rules: a dead partner stays the
// player's pet until revived or dismissed, it is never silently replaced.
// TODO(verify-in-fork): SummonPet signature / PetType enum name in CoA core,
// whether it can return null on success (fix-cycle note: check the attached
// living pet, not just the return value), and pet family +
// petcreateinfo_spells handling for the pet bar.
bool SummonPartner(Player* player, State& state)
{
    CheckEvolution(player, state);
    uint32 const entry = StageEntry(state);

    if (Pet* existing = player->GetPet())
    {
        if (IsPartnerEntry(existing->GetEntry()))
        {
            if (existing->GetEntry() == entry && existing->IsAlive())
            {
                SyncPartnerLevel(player);
                return true;
            }
            if (!existing->IsAlive())
            {
                SendMessage(player,
                    "Your partner has fainted. Use Revive Partner to bring it back.");
                return false;
            }
            // Wrong stage out (evolution handled above should prevent this):
            // swap it for the current stage.
            player->RemovePet(existing, PET_SAVE_NOT_IN_SLOT);
        }
        else
        {
            // Main-pet hard block: never remove another class's pet to make
            // room for the partner.
            SendMessage(player,
                "You already have a pet out. Dismiss it before calling your partner Digimon.");
            return false;
        }
    }

    // Summon at the right-rear follow spot, not in front (GetClosePoint
    // put him left/far in the 2026-12-26 test).
    float const dist = FollowDistance(state);
    float const angle = player->GetOrientation() + FollowAngleRightBehind;
    float x = player->GetPositionX() + dist * std::cos(angle);
    float y = player->GetPositionY() + dist * std::sin(angle);
    float z = player->GetPositionZ();
    float o = player->GetOrientation();
    // TODO(verify-in-fork): ground Z at (x,y) — use map height query if
    // the fork exposes one to plugins; player Z is the Phase 1 fallback.

    Pet* pet = player->SummonPet(entry, x, y, z, o, SUMMON_PET);
    if (!pet)
        pet = player->GetPet(); // fix-cycle: SummonPet may return null on success
    if (!pet || pet->GetEntry() != entry || !pet->IsAlive())
    {
        SendMessage(player, "Your partner could not answer the call.");
        return false;
    }

    pet->SetLevel(player->GetLevel());
    // Fresh-summon initialization, identical for manual call and
    // post-evolution resummon (the revive/resummon path that produced
    // correct animations in testing): clear motion, set follow spot,
    // apply stage stats.
    pet->GetMotionMaster()->Clear();
    ApplyStageStats(player, pet, state);
    ApplyFollowPosition(player, pet, state);
    return true;
}

void DismissPartner(Player* player)
{
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
        player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT);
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
        PLAYERHOOK_ON_LOGIN,
        PLAYERHOOK_ON_LOGOUT,
        // TODO(verify-in-fork): hook enum + OnLevelChanged signature
        // (standard AzerothCore: PLAYERHOOK_ON_LEVEL_CHANGED,
        // void OnLevelChanged(Player*, uint8 oldLevel)).
        PLAYERHOOK_ON_LEVEL_CHANGED
    }) { }

    void OnLogin(Player* player) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled))
            return;

        if (State* state = LoadState(player))
        {
            // Already granted once; never re-grant. If a partner was chosen
            // in an earlier session, make sure the partner spells are known
            // and a pending evolution is applied.
            if (state->PartnerEntry != 0)
            {
                LearnPartnerSpells(player);
                CheckEvolution(player, *state);
            }
            return;
        }

        uint32 const guid = player->GetGUID().GetCounter();
        CharacterDatabase.Execute(
            "INSERT IGNORE INTO mod_digivice_state (guid, color, partner_entry, stage) "
            "VALUES ({}, 0, 0, 0)", guid);

        State state;
        state.Loaded = true;
        gStates.insert_or_assign(guid, state);

        // AddItem returns bool in this fork (verified by Manager build
        // 2026-12-25, see color swap below).
        if (!player->AddItem(OriginalEntry(), 1))
            SendMessage(player, "Your Digivice could not be delivered; free a bag slot and relog.");
        else
            SendMessage(player, "A Digivice has appeared in your bags.");
    }

    void OnLogout(Player* player) override
    {
        gStates.erase(player->GetGUID().GetCounter());
    }

    void OnLevelChanged(Player* player, uint8 /*oldLevel*/) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled))
            return;

        State* state = LoadState(player);
        if (!state || state->PartnerEntry == 0)
            return;

        LearnPartnerSpells(player);
        if (!CheckEvolution(player, *state))
            SyncPartnerLevel(player);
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
        // TODO(verify-in-fork): Player::SendEquipError signature
        // (standard AzerothCore: SendEquipError(InventoryResult, Item*,
        // Item* = nullptr, uint32 = 0)) and EQUIP_ERR_NONE enumerator.
        player->SendEquipError(EQUIP_ERR_NONE, item);

        if (!CanUse(player))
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
        if (!state)
        {
            CloseGossipMenuFor(player);
            return;
        }

        if (action >= ActionColorBase && action < ActionColorBase + ColorNames.size())
        {
            uint8 const colorIndex = uint8(action - ActionColorBase);
            uint32 const newEntry = ColoredEntry(colorIndex);

            // Add the colored Digivice first so a full bag cannot eat the
            // Original. AddItem returns bool in this fork (verified by
            // Manager build 2026-12-25); fetch the item by entry after.
            // TODO(verify-in-fork): DestroyItemCount must still work on the
            // Original now that Digivice items carry the indestructible flag
            // (item_template.Flags 32) in SQL. If core blocks scripted
            // destruction too, the color swap needs a different removal path.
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

        if (action == ActionPartnerAgumon)
        {
            state->PartnerEntry = AgumonEntry();
            state->Stage = 1;
            SaveState(player, *state);
            LearnPartnerSpells(player);
            CloseGossipMenuFor(player);
            SendMessage(player, "Agumon is now your partner!");
            SummonPartner(player, *state);
            return;
        }

        CloseGossipMenuFor(player);
    }
};

// ---------------------------------------------------------------------
// Partner spell scripts. Bound by spell_script_names rows in
// mod_digivice.sql. Every partner spell requires the owner to hold a
// Digivice; Call/Dismiss are dummy-effect spells handled here, while
// Revive/Mend/Feed/Pepper Breath/Claw/Mega Flame keep core spell effects
// from their spell_dbc rows and only get the check-cast gate here.
// TODO(verify-in-fork): SpellScript base class, PrepareSpellScript,
// OnCheckCast/OnCast registration, GetCaster(), SpellCastResult values
// (SPELL_CAST_OK / SPELL_FAILED_DONT_REPORT), Unit::ToPlayer(),
// Unit::GetOwner() — all standard AzerothCore, none evidenced in this repo.
// ---------------------------------------------------------------------
class spell_digivice_base : public SpellScript
{
protected:
    // PrepareSpellScript cannot be used through an intermediate base class
    // (it constructs SpellScript directly), so subclasses pass their script
    // name through here and RegisterSpellScript still applies.
    explicit spell_digivice_base(char const* name) : SpellScript(name) { }

    // The player who must hold a Digivice: the caster, or the pet's owner
    // when the partner casts from its pet bar.
    Player* OwnerPlayer()
    {
        Unit* caster = GetCaster();
        if (!caster)
            return nullptr;
        if (Player* player = caster->ToPlayer())
            return player;
        if (Unit* owner = caster->GetOwner())
            return owner->ToPlayer();
        return nullptr;
    }

    SpellCastResult CheckDigivice()
    {
        Player* player = OwnerPlayer();
        if (!player)
            return SPELL_FAILED_DONT_REPORT;
        if (!HasDigivice(player))
        {
            SendMessage(player, "You must hold a Digivice to do that.");
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }
};

class spell_digivice_call : public spell_digivice_base
{
public:
    spell_digivice_call() : spell_digivice_base("spell_digivice_call") { }

private:

    SpellCastResult CheckCast()
    {
        if (SpellCastResult result = CheckDigivice(); result != SPELL_CAST_OK)
            return result;

        Player* player = OwnerPlayer();
        State* state = LoadState(player);
        if (!state || state->PartnerEntry == 0)
        {
            SendMessage(player, "You have no partner Digimon yet.");
            return SPELL_FAILED_DONT_REPORT;
        }
        if (Pet* pet = player->GetPet(); pet && !IsPartnerEntry(pet->GetEntry()))
        {
            SendMessage(player,
                "You already have a pet out. Dismiss it before calling your partner Digimon.");
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void HandleCast()
    {
        Player* player = OwnerPlayer();
        if (State* state = LoadState(player))
            SummonPartner(player, *state);
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_digivice_call::CheckCast);
        OnCast += SpellCastFn(spell_digivice_call::HandleCast);
    }
};

class spell_digivice_dismiss : public spell_digivice_base
{
public:
    spell_digivice_dismiss() : spell_digivice_base("spell_digivice_dismiss") { }

private:

    SpellCastResult CheckCast()
    {
        if (SpellCastResult result = CheckDigivice(); result != SPELL_CAST_OK)
            return result;
        if (!IsPartnerOut(OwnerPlayer()))
        {
            SendMessage(OwnerPlayer(), "Your partner Digimon is not out.");
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void HandleCast()
    {
        DismissPartner(OwnerPlayer());
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_digivice_dismiss::CheckCast);
        OnCast += SpellCastFn(spell_digivice_dismiss::HandleCast);
    }
};

// Revive / Mend / Feed: core effects (summon-dead-pet / heal / feed-pet)
// cloned in spell_dbc; this script only gates on Digivice + partner state.
class spell_digivice_partner_care : public spell_digivice_base
{
public:
    spell_digivice_partner_care() : spell_digivice_base("spell_digivice_partner_care") { }

private:

    SpellCastResult CheckCast()
    {
        if (SpellCastResult result = CheckDigivice(); result != SPELL_CAST_OK)
            return result;

        Player* player = OwnerPlayer();
        Pet* pet = player->GetPet();
        bool const partnerOut = pet && IsPartnerEntry(pet->GetEntry());

        // TODO(verify-in-fork): GetSpellInfo()->Id access from SpellScript.
        uint32 const spellId = GetSpellInfo()->Id;
        if (spellId == SpellRevivePartner)
        {
            if (!partnerOut || pet->IsAlive())
            {
                SendMessage(player, "Your partner Digimon does not need reviving.");
                return SPELL_FAILED_DONT_REPORT;
            }
        }
        else if (!partnerOut || !pet->IsAlive())
        {
            SendMessage(player, "Your partner Digimon is not out.");
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_digivice_partner_care::CheckCast);
    }
};

// Pepper Breath / Claw / Mega Flame: damage effects live in spell_dbc.
// Castable by the partner from its pet bar (owner must hold a Digivice);
// stage gates keep Pepper Breath on Agumon and Mega Flame on Greymon.
class spell_digivice_partner_attack : public spell_digivice_base
{
public:
    spell_digivice_partner_attack() : spell_digivice_base("spell_digivice_partner_attack") { }

private:

    SpellCastResult CheckCast()
    {
        if (SpellCastResult result = CheckDigivice(); result != SPELL_CAST_OK)
            return result;

        Player* player = OwnerPlayer();
        State* state = LoadState(player);
        uint32 const spellId = GetSpellInfo()->Id;
        if (state && spellId == SpellPepperBreath && state->Stage >= 2)
        {
            SendMessage(player, "Greymon uses Mega Flame now.");
            return SPELL_FAILED_DONT_REPORT;
        }
        if (state && spellId == SpellMegaFlame && state->Stage < 2)
        {
            SendMessage(player, "Your partner has not evolved yet.");
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_digivice_partner_attack::CheckCast);
    }
};

// Reverse hard block: bound to the main-pet summon spells in
// MainPetSummonSpells via spell_script_names. Additive rows — if the fork
// already scripts one of those spells, both scripts run.
// TODO(verify-in-fork): multiple spell_script_names rows per spell, and
// whether any CoA custom class main-pet summon is missing from the list.
class spell_digivice_main_pet_block : public SpellScript
{
    PrepareSpellScript(spell_digivice_main_pet_block);

    SpellCastResult CheckCast()
    {
        Unit* caster = GetCaster();
        Player* player = caster ? caster->ToPlayer() : nullptr;
        if (player && IsPartnerOut(player))
        {
            SendMessage(player,
                "Your partner Digimon is out. Dismiss it before summoning another pet.");
            return SPELL_FAILED_DONT_REPORT;
        }
        return SPELL_CAST_OK;
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_digivice_main_pet_block::CheckCast);
    }
};

// Non-deletable / non-storable: no veto hook for item destroy/bank/mail is
// evidenced in this repo's plugin API, so enforcement is SQL-side for now
// (bonding 1 = soulbound, Flags 32 = indestructible) and the bank/mail gap
// is documented in PHASE1_PLUGIN_SQL.md. Do not invent a hook name here.
}

void AddSC_mod_digivice()
{
    new Digivice::DigiviceWorldScript();
    new Digivice::DigivicePlayerScript();
    new Digivice::item_digivice();

    // TODO(verify-in-fork): RegisterSpellScript macro in the plugin SDK.
    RegisterSpellScript(Digivice::spell_digivice_call);
    RegisterSpellScript(Digivice::spell_digivice_dismiss);
    RegisterSpellScript(Digivice::spell_digivice_partner_care);
    RegisterSpellScript(Digivice::spell_digivice_partner_attack);
    RegisterSpellScript(Digivice::spell_digivice_main_pet_block);
}

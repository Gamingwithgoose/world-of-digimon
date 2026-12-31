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

#include "CharmInfo.h"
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
#include "SpellMgr.h"
#include "SpellScript.h"

#include <algorithm>
#include <array>
#include <charconv>
#include "WorldPacket.h"
#include <cmath>
#include <cstddef>
#include <cstring>
#include <string>
#include <string_view>
#include <unordered_map>
#include "digivice_species.h"
#include "digivice_attacks.h"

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
    // Legacy 977306-977309 retired: attacks live in 981000 block
    // (digivice_attacks.h). Claw/Vicious Rend removed 2026-12-28.
};

// Stock 3.3.5a visual spells (not custom IDs; audit if CoA repurposed).
// 47292 is the level-up aura Unit::SetLevel applies when showLevelChange
// is true (the default) — the summon "swoosh". 64446 "Teleport Visual
// Only" is the instant dummy flash stock AzerothCore scripts cast on
// NPCs teleporting in/out (e.g. boss_svala SPELL_TELEPORT_VISUAL).
constexpr uint32 SpellLevelUpVisual = 47292;
constexpr uint32 SpellTeleportVisual = 64446;

// Learned by the player on partner pick. Pepper Breath / Claw / Mega Flame
// are also in petcreateinfo_spells so they appear on the partner's pet bar.
constexpr std::array<uint32, 5> PartnerSpells = {
    SpellCallPartner, SpellDismissPartner, SpellRevivePartner,
    SpellMendPartner, SpellFeedPartner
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
    uint32 PartnerEntry = 0;  // starting Rookie entry, 0 = none
    uint32 CurrentEntry = 0;  // current form entry (evolution target)
    uint8 Stage = 0;          // species stage code, see digivice_species.h
    uint8 Level = 1;          // Digimon's OWN level (not owner's)
    uint32 Exp = 0;           // progress toward next Digimon level
    // Equipped loadout, addon order = pet bar slots 3-6. 0 = empty.
    // All-zero = never set: NormalizeLoadout fills {basic, Growl, 0, 0}.
    // Persisted in mod_digivice_state.loadout1..4 (migration SQL file
    // mod_digivice_loadout.sql; code tolerates columns not existing yet).
    std::array<uint32, 4> Loadout = {0, 0, 0, 0};
    // USB equipment item entries, slots 1-2. 0 = empty. Item is
    // consumed from bags on equip, returned on unequip/swap.
    // Persisted equip1/equip2, migration-tolerant like loadout.
    std::array<uint32, 2> Equip = {0, 0};
    bool Loaded = false;
    uint32 FollowTimer = 0;
    float Rage = 0.0f;              // 0-100, session only
    uint32 SignatureCooldown = 0;    // ms remaining
    uint32 RageTimer = 0;
    uint32 AttackBarTimer = 0;
    uint32 SignatureTimer = 0;   // autocast attempt throttle
    bool PetWasLoading = false;  // async pet restore in progress
    uint8 Inherited = 0;         // ABI-like permanent stat % from evolution cycles
    uint32 PendingTarget = 0;    // evolution animation in progress
    bool PendingDe = false;
    uint32 PendingTimer = 0;     // ms until swap
    float PendingHealthPct = 100.0f;
    // Session-only (Trey 2026-12-29): partner was out when core despawned
    // it for mounting / taxi flight / vehicle, so call it back on
    // dismount. Set whenever a living partner is observed out or called;
    // cleared on manual dismiss, partner death, or another main pet.
    bool PartnerWantedOut = false;
    uint32 ResummonTimer = 0; // ms pet-absent + unmounted before resummon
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
    // Loadout columns arrive via mod_digivice_loadout.sql (not yet run
    // everywhere): if that SELECT fails, fall back to the pre-loadout
    // columns so login never breaks waiting on the migration.
    QueryResult result = CharacterDatabase.Query(
        "SELECT color, partner_entry, stage, current_entry, digimon_level, digimon_exp, loadout1, loadout2, loadout3, loadout4, equip1, equip2 FROM mod_digivice_state WHERE guid = {}", guid);
    bool const hasEquipCols = result != nullptr;
    bool hasLoadoutCols = hasEquipCols;
    if (!result)
    {
        result = CharacterDatabase.Query(
            "SELECT color, partner_entry, stage, current_entry, digimon_level, digimon_exp, loadout1, loadout2, loadout3, loadout4 FROM mod_digivice_state WHERE guid = {}", guid);
        hasLoadoutCols = result != nullptr;
    }
    if (!result)
        result = CharacterDatabase.Query(
            "SELECT color, partner_entry, stage, current_entry, digimon_level, digimon_exp FROM mod_digivice_state WHERE guid = {}", guid);
    if (result)
    {
        Field* fields = result->Fetch();
        state.Color = fields[0].Get<uint8>();
        state.PartnerEntry = fields[1].Get<uint32>();
        state.Stage = fields[2].Get<uint8>();
        state.CurrentEntry = fields[3].Get<uint32>();
        state.Level = fields[4].Get<uint8>();
        state.Exp = fields[5].Get<uint32>();
        if (hasLoadoutCols)
            for (uint8 i = 0; i < 4; ++i)
                state.Loadout[i] = fields[6 + i].Get<uint32>();
        if (hasEquipCols)
            for (uint8 i = 0; i < 2; ++i)
                state.Equip[i] = fields[10 + i].Get<uint32>();
        if (QueryResult inh = CharacterDatabase.Query(
                "SELECT inherited_pct FROM mod_digivice_state WHERE guid = {}", guid))
            state.Inherited = inh->Fetch()[0].Get<uint8>();
        if (!state.CurrentEntry) state.CurrentEntry = state.PartnerEntry;
        if (!state.Level) state.Level = 1;
        state.Loaded = true;
        return &gStates.insert_or_assign(guid, state).first->second;
    }
    return nullptr;
}

void SaveState(Player* player, State const& state)
{
    CharacterDatabase.Execute(
        "UPDATE mod_digivice_state SET color = {}, partner_entry = {}, stage = {}, current_entry = {}, digimon_level = {}, digimon_exp = {} WHERE guid = {}",
        uint32(state.Color), state.PartnerEntry, uint32(state.Stage),
        state.CurrentEntry, uint32(state.Level), state.Exp,
        player->GetGUID().GetCounter());
    // Separate statement: pre-migration this fails harmlessly instead of
    // taking the core state save down with it.
    CharacterDatabase.Execute(
        "UPDATE mod_digivice_state SET loadout1 = {}, loadout2 = {}, loadout3 = {}, loadout4 = {} WHERE guid = {}",
        state.Loadout[0], state.Loadout[1], state.Loadout[2], state.Loadout[3],
        player->GetGUID().GetCounter());
    CharacterDatabase.Execute(
        "UPDATE mod_digivice_state SET inherited_pct = {} WHERE guid = {}",
        uint32(state.Inherited), player->GetGUID().GetCounter());
    CharacterDatabase.Execute(
        "UPDATE mod_digivice_state SET equip1 = {}, equip2 = {} WHERE guid = {}",
        state.Equip[0], state.Equip[1], player->GetGUID().GetCounter());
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
    return state.CurrentEntry ? state.CurrentEntry : state.PartnerEntry;
}

SpeciesInfo const* FindSpecies(uint32 entry)
{
    for (auto const& sp : SpeciesTable)
        if (sp.Entry == entry) return &sp;
    return nullptr;
}
bool IsPartnerRookie(uint32 entry)
{
    // Removed from starter selection (Trey, 2026-12-27); species stay in
    // the server/data so evolution routes referencing them do not break.
    // Ukkomon, Swimmon, Soundbirdmon, SistermonNoir, Phascomon,
    // Opossummon, Omekamon, Liollmon, Angoramon, Zubamon, Chuumon.
    constexpr std::array<uint32, 11> StarterRemoved = {
        980313, 980296, 980293, 980287, 980240, 980228,
        980224, 980182, 980017, 978408, 978352
    };
    for (uint32 r : StarterRemoved) if (r == entry) return false;
    for (uint32 r : PartnerRookies) if (r == entry) return true;
    return false;
}
bool IsPartnerEntry(uint32 entry) { return FindSpecies(entry) != nullptr; }
char const* SpeciesName(uint32 entry)
{
    SpeciesInfo const* sp = FindSpecies(entry);
    return sp ? sp->Name : "Digimon";
}
// Stage multipliers (PLUGIN_WIRING_SPEC): cumulative vs Rookie, no compounding.
float StageMultiplier(uint8 stage)
{
    switch (stage) { case 0: return 0.60f; case 1: return 0.80f; case 3: return 1.25f;
        case 4: return 1.50f; case 5: return 1.75f; case 6: return 2.00f; default: return 1.00f; }
}
// Digimon EXP curve: exact player_xp_for_level table (Faction Free DB,
// exported by Trey 2026-12-27) divided by 4. Partner gains 25% of player
// EXP, so partner levels at the same pace as the player at every level,
// including the level 60 and 70 curve jumps.
uint32 ExpForNextLevel(uint8 level)
{
    static constexpr uint32 Table[79] = {
        100, 225, 350, 525, 700, 900, 1125, 1350, 1625, 1900,
        2200, 2525, 2850, 3225, 3600, 4000, 4425, 4850, 5325, 5800,
        6300, 6825, 7350, 7925, 8500, 9100, 9725, 10350, 11075, 11850,
        12700, 13625, 14650, 15700, 16775, 17900, 19025, 20200, 21425, 22675,
        23950, 25250, 26575, 27950, 29375, 30800, 32275, 33775, 35300, 36875,
        38475, 40100, 41775, 43475, 45200, 46975, 48750, 50575, 52450, 72500,
        79250, 87250, 96500, 107000, 118750, 131750, 146250, 162000, 179250, 380950,
        384900, 388925, 392950, 396975, 401050, 405175, 409350, 413475, 417700
    };
    return (level >= 1 && level <= 79) ? Table[level - 1] : 0;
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



// HasPetUI / Pet tab: core IsPermanentPetFor only marks hunter pets,
// warlock demons and DK undead permanent; a SUMMON_PET Digimon on any
// other class gets pet-number flag false -> HasPetUI nil, Pet tab grey,
// even though family/feeding resolve (Trey 2026-12-28: family=Digimon,
// feeding works, HasPetUI nil nil). Set the flag directly; keep
// SUMMON_PET type so hunter stable/happiness mechanics do not engage.
// Reapply on update tick: AddToWorld may reset it after summon.
void MarkPartnerPermanent(Pet* pet)
{
    if (CharmInfo* charm = pet->GetCharmInfo())
        charm->SetPetNumber(charm->GetPetNumber(), true);
}

// Stock family skill-line spells core teaches Digimon partners; IDs from
// actual client DBC (Codex 2026-12-28). 61684/61685 are Dash/Charge, NOT
// Savage Rend -- do not strip utility.
constexpr uint32 StockPetSpells[] = {
    977306, 977307, 977308, 977309,       // legacy partner attacks
    3009, 3010, 16827, 16828, 16829, 16830, 16831, 16832,
    27049, 52471, 52472,                  // Claw (Pet)
    1992110, 1992111, 1992112, 1992113,   // Claw (Pet) CoA ranks
    50498, 50871, 53578, 53579, 53580, 53581, 53582, // Savage Rend
    17253, 17255, 17256, 17257, 17258, 17259, 17260, 17261,
    27050, 52473, 52474,                  // Bite / Vicious Rend
    2649, 14916, 14917, 14918, 14919, 14920, 14921,
    27047, 61676,                         // Growl
};
bool IsStockPetSpell(uint32 spell)
{
    for (uint32 s : StockPetSpells) if (s == spell) return true;
    return false;
}

// ---------------------------------------------------------------------
// Loadout (Trey 2026-12-28): 4 equipped skills, addon order = pet bar
// slots 3-6. Slot unlocks by Digimon level {1, 1, 15, 30} (addon
// SLOT_UNLOCK). Finisher (signature) is NOT equippable and NOT on the
// bar: passive, auto-cast by the rage logic at 100% in OnPlayerUpdate.
// Intimidating Growl 981800 is a normal equipped skill (threat utility,
// off rage). Equippable today = current form's basic (any grade of its
// family) + Growl; per-species learnsets slot into IsEquippableSpell
// when they get real spell IDs (addon Elemental Attack II/III are
// placeholders with no IDs yet).
// ---------------------------------------------------------------------
constexpr uint32 SpellIntimidatingGrowl = 981800;
constexpr std::array<uint8, 4> LoadoutSlotUnlockLevel = {1, 1, 15, 30};

// Grade families among basics (same name+element, spell-manifest.txt
// 2026-12-28): {lower grade spell, next grade spell, next grade}.
// Only families with 2+ grades exist in the 981600 block today.
struct GradeStep { uint32 From; uint32 To; uint8 ToGrade; };
constexpr GradeStep GradeSteps[] = {
    {981638, 981641, 3}, // Crush Blade Fire -> grade 3
    {981637, 981639, 2}, // Crush Blade Steel -> grade 2
    {981650, 981652, 3}, // Gale Storm Fire -> grade 3
    {981672, 981678, 3}, // Heavy Strike Dark -> grade 3
    {981674, 981680, 3}, // Heavy Strike Fire -> grade 3
    {981676, 981682, 3}, // Heavy Strike Steel -> grade 3
    {981677, 981683, 3}, // Heavy Strike Wind -> grade 3
    {981708, 981709, 2}, // Nanomachine Break Electricity -> grade 2
    {981711, 981712, 3}, // Nightmare Dark -> grade 3
    {981737, 981742, 3}, // Shine Burst Fire -> grade 3
    {981759, 981761, 3}, // Thunder Fall Null -> grade 3
    {981764, 981766, 2}, // Wind Claw Wind -> grade 2
    {981768, 981770, 3}, // Wolkenapalm Dark -> grade 3
    {981767, 981769, 2}, // Wolkenapalm Fire -> grade 2
};
// Learn level per grade: II = 10 (addon LoadoutFor), III = 30 assumed
// (slot-4 unlock; no learnset data yet -- confirm with Trey).
uint8 GradeLearnLevel(uint8 grade) { return grade >= 3 ? 30 : grade == 2 ? 10 : 1; }
GradeStep const* NextGradeStep(uint32 spell)
{
    for (auto const& s : GradeSteps) if (s.From == spell) return &s;
    return nullptr;
}
GradeStep const* PrevGradeStep(uint32 spell)
{
    for (auto const& s : GradeSteps) if (s.To == spell) return &s;
    return nullptr;
}
// Grade of a basic spell: 0 = ungraded/unknown, else 1..3. A spell that
// is only a From with ToGrade 2 is grade 1; only a To is its ToGrade.
uint8 SpellGrade(uint32 spell)
{
    if (GradeStep const* prev = PrevGradeStep(spell)) return prev->ToGrade;
    if (GradeStep const* next = NextGradeStep(spell))
        return next->ToGrade > 1 ? next->ToGrade - 1 : 1;
    return 0;
}
// Same grade family (either direction, transitive over the chain).
bool SameGradeFamily(uint32 a, uint32 b)
{
    if (a == b) return true;
    for (uint32 s = a; GradeStep const* step = NextGradeStep(s); s = step->To)
        if (step->To == b) return true;
    for (uint32 s = a; GradeStep const* step = PrevGradeStep(s); s = step->From)
        if (step->From == b) return true;
    return false;
}

// Learnable attacks 982000-982134 (learnable_spells.py). Per-species
// learn level enforced addon-side + slot unlocks; server accepts the
// block (SELECT-verify 982000 free before SQL, see learnables SQL).
bool IsLearnableSpell(uint32 spell) { return spell >= 982000 && spell <= 982134; }

bool IsEquippableSpell(State const& state, uint32 spell)
{
    if (spell == SpellIntimidatingGrowl) return true;
    if (IsLearnableSpell(spell)) return true;
    if (!IsBasicSpell(spell)) return false; // signatures/stock/other: no
    SpeciesAttack const* atk = FindSpeciesAttack(StageEntry(state));
    return atk && atk->basic && SameGradeFamily(spell, atk->basic);
}

// Bring a stored loadout in line with the current form + level:
// defaults when unset, previous form's basic swaps to the new form's
// basic on evolution, locked slots clear, duplicates clear, and graded
// basics auto-upgrade in place once their learn level is reached
// (lower grade gone, matching addon NormalizeLoadout). Returns changed.
bool NormalizeLoadout(State& state)
{
    if (!state.PartnerEntry) return false;
    SpeciesAttack const* atk = FindSpeciesAttack(StageEntry(state));
    uint32 const basic = atk ? atk->basic : 0;
    std::array<uint32, 4> before = state.Loadout;
    if (state.Loadout == std::array<uint32, 4>{0, 0, 0, 0})
        state.Loadout = {basic, SpellIntimidatingGrowl, 0, 0};
    for (uint8 i = 0; i < 4; ++i)
    {
        uint32& spell = state.Loadout[i];
        if (!spell) continue;
        if (state.Level < LoadoutSlotUnlockLevel[i]) { spell = 0; continue; }
        if (!IsEquippableSpell(state, spell))
            // Stale basic from a previous form: swap to this form's
            // basic (first such slot wins via dedupe below); anything
            // else unequippable clears.
            spell = IsBasicSpell(spell) ? basic : 0;
        // Grade auto-upgrade, chained (I -> II -> III as levels allow).
        while (spell)
        {
            GradeStep const* step = NextGradeStep(spell);
            if (!step || state.Level < GradeLearnLevel(step->ToGrade)) break;
            spell = step->To;
        }
    }
    for (uint8 i = 0; i < 4; ++i)
        for (uint8 j = i + 1; j < 4; ++j)
            if (state.Loadout[j] && state.Loadout[j] == state.Loadout[i])
                state.Loadout[j] = 0;
    return state.Loadout != before;
}

// Validate an addon LOADOUT request against partner, level, and slots.
// All-or-nothing: any bad slot rejects the whole message.
bool ValidateLoadout(Player* player, State const& state,
    std::array<uint32, 4> const& loadout)
{
    if (!state.PartnerEntry)
    {
        SendMessage(player, "You have no partner Digimon yet.");
        return false;
    }
    for (uint8 i = 0; i < 4; ++i)
    {
        uint32 const spell = loadout[i];
        if (!spell) continue;
        if (state.Level < LoadoutSlotUnlockLevel[i])
        {
            SendMessage(player, "That skill slot is not unlocked yet.");
            return false;
        }
        if (IsSignatureSpell(spell))
            // Finisher auto-casts at 100%, never equippable. Drop it
            // silently: rejecting here chat-spammed on every swap/STATE
            // resend when a saved loadout held it (Trey 2026-12-29).
            continue;
        if (!IsEquippableSpell(state, spell))
        {
            SendMessage(player, "Your partner cannot equip that skill.");
            return false;
        }
        if (state.Level < GradeLearnLevel(SpellGrade(spell)))
        {
            SendMessage(player, "Your partner's level is too low for that skill grade.");
            return false;
        }
        for (uint8 j = i + 1; j < 4; ++j)
            if (loadout[j] == spell ||
                (loadout[j] && SameGradeFamily(loadout[j], spell)))
            {
                SendMessage(player, "That skill is already equipped.");
                return false;
            }
    }
    return true;
}

// Partner-only attack-bar reconcile: fresh summon + throttled repair.
// Preserves command/reaction slots (0-2, 7-9); bar slots 3-6 mirror
// the equipped loadout in order (autocast on, Growl included as a
// normal equipped skill); clears stale stock/obsolete/misplaced slots
// even when removeSpell returns false. Finisher (signature) is taught
// but kept OFF the bar, autocast off: passive, cast only by the rage
// logic at 100%. PetSpellInitialize once only when something changed,
// so no per-tick packets. Packet shield below is unchanged: it still
// blocks dirty stock-spell packets during summon/async restore.
bool ReconcilePartnerAttackBar(Player* player, Pet* pet, bool forceSend = false)
{
    if (!player || !pet || !IsPartnerEntry(pet->GetEntry()))
        return false;
    State* state = LoadState(player);
    if (!state || !state->PartnerEntry)
        return false;
    // Defaults / evolution basic swap / grade auto-upgrade land here so
    // summon, evolution resummon, level-up repair, and LOADOUT all agree.
    if (NormalizeLoadout(*state))
        SaveState(player, *state);
    SpeciesAttack const* atk = FindSpeciesAttack(pet->GetEntry());
    uint32 const signature = atk ? atk->signature : 0;
    bool changed = false;

    for (uint32 spell : StockPetSpells)
        if (pet->HasSpell(spell))
        {
            pet->removeSpell(spell, false, true);
            changed = true;
        }
    // Obsolete attack spells from a previous species/stage/loadout are
    // handled by the slot sweep below (no spell-list API to sweep
    // HasSpell with); CleanupActionBar drops unlearned leftovers.

    CharmInfo* charm = pet->GetCharmInfo();
    if (charm)
    {
        for (uint8 slot = 3; slot <= 6; ++slot)
        {
            UnitActionBarEntry const* entry = charm->GetActionBarEntry(slot);
            if (!entry || !entry->IsActionBarForSpell())
                continue;
            uint32 const action = entry->GetAction();
            // Anything that is not exactly this slot's equipped skill
            // goes: stock, legacy, signature (off-bar now), previous
            // form/loadout spells, right spell in the wrong slot.
            if (action && action != state->Loadout[slot - 3] &&
                (IsStockPetSpell(action) ||
                 (action >= 981000 && action <= 982134) ||
                 (action >= 977306 && action <= 977309)))
            {
                charm->SetActionBar(slot, 0, ACT_PASSIVE);
                changed = true;
            }
        }
    }
    if (changed)
        pet->CleanupActionBar();

    for (uint32 spell : state->Loadout)
        if (spell && !pet->HasSpell(spell)) { pet->learnSpell(spell); changed = true; }
    if (signature && !pet->HasSpell(signature)) { pet->learnSpell(signature); changed = true; }

    if (charm)
        for (uint8 i = 0; i < 4; ++i)
        {
            uint8 const slot = 3 + i;
            uint32 const spell = state->Loadout[i];
            UnitActionBarEntry const* entry = charm->GetActionBarEntry(slot);
            if (!spell)
            {
                if (entry && entry->GetAction() != 0 &&
                    entry->IsActionBarForSpell() &&
                    (IsStockPetSpell(entry->GetAction()) ||
                     (entry->GetAction() >= 981000 && entry->GetAction() <= 982134)))
                { charm->SetActionBar(slot, 0, ACT_PASSIVE); changed = true; }
                continue;
            }
            if (!entry || entry->GetAction() != spell || entry->GetType() != ACT_ENABLED)
            { charm->SetActionBar(slot, spell, ACT_ENABLED); changed = true; }
        }
    for (uint32 spell : state->Loadout)
        if (spell)
            if (SpellInfo const* info = sSpellMgr->GetSpellInfo(spell))
            { pet->ToggleAutocast(info, true); if (charm) charm->SetSpellAutocast(info, true); }
    if (signature)
        if (SpellInfo const* info = sSpellMgr->GetSpellInfo(signature))
        { pet->ToggleAutocast(info, false); if (charm) charm->SetSpellAutocast(info, false); }

    if (changed || forceSend)
        player->PetSpellInitialize();
    return changed;
}

bool SummonPartner(Player* player, State& state); // fwd: evolution resummon


// Follow placement (Trey, 2026-12-26): partner stands to the player's
// RIGHT and slightly behind, not left/far like the stock pet follow.
// Angle is relative to owner facing; sign convention TODO-verify in fork
// (if he ends up mirrored, flip the sign). Distance scales with stage so
// Greymon (DisplayScale 2.7) does not clip the player.
float FollowDistance(State const& state) { return state.Stage >= 5 ? 4.5f : state.Stage >= 4 ? 3.5f : state.Stage >= 3 ? 3.0f : 2.0f; }
constexpr float FollowAngleRightBehind = -2.356f; // -3pi/4: right-rear (stock pet = left-rear +3pi/4)

void ApplyFollowPosition(Player* player, Pet* pet, State const& state)
{
    pet->GetMotionMaster()->MoveFollow(player, FollowDistance(state),
        FollowAngleRightBehind);
}

// Capture the original multiplier once per pet. Preserve other sources
// of attack power by applying the stage factor to the SDK's TOTAL_PCT.
struct BaseStats { uint32 MaxHealth; uint32 Armor; float AttackPowerFactor; };
std::unordered_map<uint32, BaseStats> gBaseStats;

// USB equipment (Trey 2026-12-28): items 900412-900429, ATK red /
// DEF yellow / HP green, ranks I..V,MAX gates 1/15/30/45/60/70,
// +5/10/15/20/25/30%. Two slots, stacking allowed (same stat twice
// adds). DEF maps to armor, ATK to attack-power pct, HP to max HP.
struct UsbInfo { uint8 Stat; uint8 Pct; uint8 Gate; }; // 0 ATK 1 DEF 2 HP
bool GetUsbInfo(uint32 item, UsbInfo& out)
{
    if (item < 900412 || item > 900429) return false;
    uint32 const idx = item - 900412;
    static constexpr uint8 pct[6] = {5, 10, 15, 20, 25, 30};
    static constexpr uint8 gate[6] = {1, 15, 30, 45, 60, 70};
    out = {uint8(idx / 6), pct[idx % 6], gate[idx % 6]};
    return true;
}
float EquipPct(State const& state, uint8 stat)
{
    float total = 0.0f;
    for (uint32 item : state.Equip)
    {
        UsbInfo info;
        if (GetUsbInfo(item, info) && info.Stat == stat)
            total += info.Pct / 100.0f;
    }
    return total;
}

void ApplyStageStats(Player* player, Pet* pet, State const& state)
{
    (void)player;
    float const mult = StageMultiplier(state.Stage) * (1.0f + state.Inherited / 100.0f);
    uint32 const guid = pet->GetGUID().GetCounter();
    auto it = gBaseStats.find(guid);
    if (it == gBaseStats.end())
        it = gBaseStats.emplace(guid, BaseStats{ pet->GetMaxHealth(),
            pet->GetArmor(), pet->GetPctModifierValue(UNIT_MOD_ATTACK_POWER, TOTAL_PCT) }).first;
    BaseStats const& base = it->second;
    float const healthPct = pet->GetHealthPct();
    pet->SetMaxHealth(uint32(base.MaxHealth * mult * (1.0f + EquipPct(state, 2))));
    pet->SetHealth(uint32(pet->GetMaxHealth() * healthPct / 100.0f));
    pet->SetArmor(uint32(base.Armor * mult * (1.0f + EquipPct(state, 1))));
    pet->SetStatPctModifier(UNIT_MOD_ATTACK_POWER, TOTAL_PCT,
        base.AttackPowerFactor * mult * (1.0f + EquipPct(state, 0)));
}

// Manual digivolve/de-digivolve via DigiviceUI addon messages.
// Digivolve: edge must exist From=current, Digimon level >= that edge's
// ReqLevel from actual CS/TS evolution data (per-evolution, e.g.
// Agumon->Greymon 20, Agumon->SkullGreymon 34; NOT stage gates).
// De-digivolve: reverse edge, locked until Digimon level 5+.
void FinishEvolution(Player* player, State& state);
bool EvolveTo(Player* player, State& state, uint32 target, bool deDigivolve)
{
    if (!state.PartnerEntry || target == StageEntry(state)) return false;
    bool edgeOk = false; uint8 req = 0;
    for (auto const& e : EvolutionEdges)
    {
        if (!deDigivolve && e.From == StageEntry(state) && e.To == target) { edgeOk = true; req = e.ReqLevel; }
        if (deDigivolve && e.To == StageEntry(state) && e.From == target) edgeOk = true;
    }
    if (!edgeOk) { SendMessage(player, "That evolution is not available."); return false; }
    if (!deDigivolve && state.Level < req)
    {
        SendMessage(player, "Your partner's level is too low for that evolution.");
        return false;
    }
    if (!deDigivolve)
        for (auto const& g : ArmorGates)
            if (g.To == target && player->GetItemCount(g.Item) == 0)
            {
                SendMessage(player, (std::string("Armor digivolution requires the Digi-Egg of ") + g.Egg + ".").c_str());
                return false;
            }
    if (deDigivolve && state.Level < 5)
    {
        SendMessage(player, "Your partner must be level 5 or higher to de-digivolve.");
        return false;
    }
    SpeciesInfo const* sp = FindSpecies(target);
    if (!sp) return false;
    // Same-stage edges (e.g. Rookie -> Rookie ToyAgumon/Shoutmon from
    // Terriermon) are data errors, never valid evolution routes.
    if (SpeciesInfo const* cur = FindSpecies(StageEntry(state)); cur && cur->Stage == sp->Stage)
    {
        SendMessage(player, "That evolution is not available.");
        return false;
    }
    if (state.PendingTarget) return false;
    float healthPct = 100.0f;
    Pet* pet = player->GetPet();
    bool const wasOut = pet && IsPartnerEntry(pet->GetEntry());
    if (wasOut)
    {
        if (!pet->IsAlive()) { SendMessage(player, "Your partner has fainted."); return false; }
        healthPct = pet->GetHealthPct();
        // Evolution sequence, phase 1: old form flares up (teleport
        // rune-circle visual, motion frozen) for ~1.2s before the swap
        // in FinishEvolution, driven by OnPlayerUpdate. No more hotswap.
        // Visual kit 267 = Mage Teleport cast loop; distinct from the
        // stock level-up swoosh (47292) and the summon flash (64446).
        pet->GetMotionMaster()->Clear();
        pet->SendPlaySpellVisual(267); // evolution rune circle
        pet->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
    }
    state.PendingTarget = target;
    state.PendingDe = deDigivolve;
    state.PendingTimer = wasOut ? 1200 : 0;
    state.PendingHealthPct = healthPct;
    if (!wasOut)
        FinishEvolution(player, state);
    return true;
}

// Evolution sequence, phase 2: swap forms, reset to level 1 like
// Cyber Sleuth/Time Stranger, bank an ABI-like inherited stat bonus
// from the level reached (+level/4 %, cap +50%) so cycles make the
// partner permanently stronger, then flare + roar in the new form.
void FinishEvolution(Player* player, State& state)
{
    uint32 const target = state.PendingTarget;
    bool const deDigivolve = state.PendingDe;
    float const healthPct = state.PendingHealthPct;
    state.PendingTarget = 0; state.PendingTimer = 0;
    SpeciesInfo const* sp = FindSpecies(target);
    if (!sp) return;
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
    {
        gBaseStats.erase(pet->GetGUID().GetCounter());
        pet->GetMotionMaster()->Clear();
        player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT);
    }
    uint32 const gain = state.Level / 4;
    state.Inherited = uint8(std::min(50u, uint32(state.Inherited) + gain));
    state.CurrentEntry = target; state.Stage = sp->Stage;
    state.Level = 1; state.Exp = 0; state.Rage = 0;
    SaveState(player, state);
    std::string msg = std::string(SpeciesName(target)) +
        (deDigivolve ? " de-digivolved!" : " digivolved!") +
        " Level reset to 1.";
    SendMessage(player, msg.c_str());
    if (SummonPartner(player, state))
        if (Pet* pet = player->GetPet())
        {
            pet->SetHealth(uint32(pet->GetMaxHealth() * healthPct / 100.0f));
            pet->SendPlaySpellVisual(267); // evolution rune circle
            pet->HandleEmoteCommand(EMOTE_ONESHOT_ROAR);
        }
}
bool CheckEvolution(Player*, State&) { return false; } // manual now, no auto-evolve

// Digimon own level (not owner's): on summon and on owner level-up while out.
// showLevelChange only for a real partner level-up: SetLevel's default
// plays the stock level-up swoosh, which made summoning and evolution
// sound identical to leveling (Trey 2026-12-29).
void SyncPartnerLevel(Player* player, bool showLevelChange = false)
{
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
    {
        // TODO(verify-in-fork): SetLevel alone may not recompute stats in
        // this fork; check InitializeStatsForLevel / UpdateStats, and that
        // family (Ferocity) stat scaling follows the new level.
        if (State* st = LoadState(player)) pet->SetLevel(st->Level, showLevelChange);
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
                MarkPartnerPermanent(existing);
                ReconcilePartnerAttackBar(player, existing);
                state.PartnerWantedOut = true;
                state.ResummonTimer = 0;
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

    // Silent summon: SetLevel(..., false) alone is too late. Inside
    // SummonPet, core already ran Guardian::InitStatsForLevel(owner
    // level) — on both the fresh-create and LoadPetFromDB paths — and
    // that calls SetLevel(level) with showLevelChange defaulting true,
    // applying the 47292 level-up aura before this code runs. Strip it
    // in the same tick, before the create/update flush, so the client
    // never receives the aura and never plays the swoosh. (The async
    // pet-load callback can restore a saved copy; OnPlayerUpdate strips
    // again when loading finishes.)
    pet->RemoveAurasDueToSpell(SpellLevelUpVisual);
    pet->SetLevel(state.Level, false); // no level-up swoosh on summon
    // NOTE: do not SetObjectScale here. Pinning it to 1.0 made Agumon
    // huge again in Trey's 2026-12-27 test; verified sizes come from
    // DisplayScale locks + pet level scaling. Shrink pop is cosmetic
    // and preferable to wrong final size until root-caused properly.
    pet->SetStandState(UNIT_STAND_STATE_STAND);
    // Teach the pet directly on summon (petcreateinfo_spells does not
    // exist in this fork). Loadout skills go on bar slots 3-6 in addon
    // order, autocast on; Finisher is taught but off-bar, passive,
    // auto-cast at 100% rage. Remove legacy/stock attacks from the bar.
    // Stock family spells (Claw/Savage Rend/Growl/Bite ranks) are taught
    // by core from the family skill line, not legacy IDs: strip them too.
    // Re-run periodically in OnPlayerUpdate: core may teach after summon
    // and pet spells persist across dismiss/resummon.
    MarkPartnerPermanent(pet);
    ReconcilePartnerAttackBar(player, pet, true);
    // Fresh-summon initialization, identical for manual call and
    // post-evolution resummon (the revive/resummon path that produced
    // correct animations in testing): clear motion, set follow spot,
    // apply stage stats.
    pet->GetMotionMaster()->Clear();
    ApplyStageStats(player, pet, state);
    ApplyFollowPosition(player, pet, state);
    // Digital arrival flash: stock Teleport Visual spell, triggered so
    // there is no cast bar/GCD. Replaces SendPlaySpellVisual(3394):
    // in AzerothCore that call does take a SpellVisualKit ID (there is
    // no SendPlaySpellVisualKit/duration API here — that is TrinityCore
    // naming and would not compile), but kit 3394 produced no visible
    // flash in game, so the ID itself was wrong/empty for this client.
    // A real spell carries its own SpellVisual, so no kit ID to guess.
    pet->CastSpell(pet, SpellTeleportVisual, true);
    state.PartnerWantedOut = true;
    state.ResummonTimer = 0;
    return true;
}

void DismissPartner(Player* player)
{
    // Manual dismiss (spell or addon, incl. while mounted): never
    // auto-resummon on dismount after this.
    if (State* state = LoadState(player))
    {
        state->Rage = 0; state->SignatureCooldown = 0;
        state->PartnerWantedOut = false; state->ResummonTimer = 0;
    }
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
        player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT);
}

bool GrantPartner(Player* player, State& state, uint32 entry)
{
    if (!IsPartnerRookie(entry)) { SendMessage(player, "That Digimon cannot be a starting partner."); return false; }
    if (state.PartnerEntry == entry) { SendMessage(player, "That Digimon is already your partner."); return false; }
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
        player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT); // replacing partner
    state.PartnerEntry = entry; state.CurrentEntry = entry;
    state.Stage = 2; state.Level = 1; state.Exp = 0;
    state.Loadout = {0, 0, 0, 0}; // NormalizeLoadout fills defaults
    NormalizeLoadout(state);
    SaveState(player, state);
    LearnPartnerSpells(player);
    std::string msg = std::string(SpeciesName(entry)) + " registered as your partner.";
    SendMessage(player, msg.c_str());
    SummonPartner(player, state);
    return true;
}
void SendAddon(Player* player, std::string const& msg);
void SendState(Player* player, State const& state);
// DigiviceUI sends DIGIVICE-prefixed addon whispers to the player.
void HandleAddonMessage(Player* player, std::string const& rawMsg)
{
    constexpr std::string_view prefix = "DIGIVICE\t";
    if (!rawMsg.starts_with(prefix)) return;
    std::string const msg = rawMsg.substr(prefix.size());
    State* state = LoadState(player);
    if (!state || !CanUse(player)) return;
    auto arg = [&]() -> uint32 {
        auto pos = msg.find(':');
        if (pos == std::string::npos) return 0;
        uint32 entry = 0;
        auto end = msg.data() + msg.size();
        auto result = std::from_chars(msg.data() + pos + 1, end, entry);
        return result.ec == std::errc{} && result.ptr == end ? entry : 0;
    };
    // LOADOUT:<id>,<id>,<id>,<id> -- 4 equipped spell IDs in bar order
    // (slots 3-6), 0 = empty. Validated all-or-nothing; reply carries
    // the authoritative loadout after grade auto-upgrade.
    if (msg.rfind("LOADOUT:", 0) == 0)
    {
        std::array<uint32, 4> loadout = {0, 0, 0, 0};
        bool parsed = true;
        std::size_t pos = 8; // strlen("LOADOUT:")
        for (uint8 i = 0; i < 4 && parsed; ++i)
        {
            std::size_t const comma = msg.find(',', pos);
            std::string const token = msg.substr(pos,
                (comma == std::string::npos ? msg.size() : comma) - pos);
            auto result = std::from_chars(token.data(),
                token.data() + token.size(), loadout[i]);
            parsed = result.ec == std::errc{} &&
                result.ptr == token.data() + token.size() &&
                (i == 3 ? comma == std::string::npos
                        : comma != std::string::npos);
            pos = comma == std::string::npos ? msg.size() : comma + 1;
        }
        if (!parsed || !ValidateLoadout(player, *state, loadout))
        {
            if (!parsed)
                SendMessage(player, "That loadout could not be read.");
            SendAddon(player, "LOADOUT_REJECTED");
        }
        else
        {
            state->Loadout = loadout;
            NormalizeLoadout(*state); // grade auto-upgrade in place
            SaveState(player, *state);
            if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
                ReconcilePartnerAttackBar(player, pet, true);
            SendAddon(player, "LOADOUT_OK:" +
                std::to_string(state->Loadout[0]) + "," +
                std::to_string(state->Loadout[1]) + "," +
                std::to_string(state->Loadout[2]) + "," +
                std::to_string(state->Loadout[3]));
        }
    }
    else if (msg.rfind("EQUIP:", 0) == 0 || msg.rfind("UNEQUIP:", 0) == 0)
    {
        // EQUIP:<slot 1-2>:<item entry> / UNEQUIP:<slot 1-2>
        bool const unequip = msg.rfind("UNEQUIP:", 0) == 0;
        std::string const rest = msg.substr(unequip ? 8 : 6);
        auto colon = rest.find(':');
        uint32 slot = 0, item = 0;
        auto parse = [](std::string const& t, uint32& v) {
            auto r = std::from_chars(t.data(), t.data() + t.size(), v);
            return r.ec == std::errc{} && r.ptr == t.data() + t.size();
        };
        bool ok = parse(rest.substr(0, colon), slot) && slot >= 1 && slot <= 2 &&
            (unequip ? colon == std::string::npos
                     : colon != std::string::npos && parse(rest.substr(colon + 1), item));
        UsbInfo info;
        if (ok && !unequip)
            ok = GetUsbInfo(item, info) && state->Level >= info.Gate &&
                player->GetItemCount(item) > 0;
        if (!ok)
        {
            SendMessage(player, unequip ? "That equipment slot could not be cleared."
                : "That USB cannot be equipped yet (level gate or item missing).");
            SendAddon(player, "EQUIP_REJECTED");
        }
        else
        {
            uint32 const old = state->Equip[slot - 1];
            if (!unequip)
                player->DestroyItemCount(item, 1, true);
            if (old)
                player->AddItem(old, 1); // return swapped/unequipped USB
            state->Equip[slot - 1] = unequip ? 0 : item;
            SaveState(player, *state);
            if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
                ApplyStageStats(player, pet, *state);
            SendAddon(player, "EQUIP_OK:" + std::to_string(state->Equip[0]) +
                "," + std::to_string(state->Equip[1]));
        }
    }
    else if (msg.rfind("PARTNER_SELECT:", 0) == 0) GrantPartner(player, *state, arg());
    else if (msg.rfind("DIGIVOLVE:", 0) == 0) EvolveTo(player, *state, arg(), false);
    else if (msg.rfind("DE_DIGIVOLVE:", 0) == 0) EvolveTo(player, *state, arg(), true);
    else if (msg == "OPEN_PARTNER") SendAddon(player, "OPEN_PARTNER");
    else if (msg == "CALL_PARTNER") SummonPartner(player, *state);
    else if (msg == "DISMISS_PARTNER") DismissPartner(player); // addon path, bypasses spell script
    if (state->PartnerEntry) SendState(player, *state);
}
// EXP: partner receives 25% of EXP granted to the player (kills and
// quests) while partner is out. Digimon curve is the player curve
// divided by 4 (see ExpForNextLevel), so a 25% share keeps partner
// pace matched to player pace. Trey design 2026-12-27.
//
// Hard cap: partner level never exceeds player level. The hook amount
// is the pre-split/pre-rate EXP figure, so grouped-with-companions
// kills and any core XP-rate reduction make the player's received EXP
// smaller than the hook amount; without the cap the partner outlevels
// the player (Trey 2026-12-29: player 3, partner 6). A partner already
// ahead simply gains nothing until the player catches up; it is never
// deleveled. Evolution reset to 1 is unaffected: the partner re-levels
// at 25% pace up to the player's level.
void AwardPartnerExp(Player* player, uint32 playerExp)
{
    State* state = LoadState(player);
    if (!state || !state->PartnerEntry || state->Level >= 80) return;
    if (!IsPartnerOut(player)) return;
    uint8 const playerLevel = player->GetLevel();
    if (state->Level >= playerLevel) return; // at/ahead of cap: pause
    uint32 gain = playerExp / 4;
    // Clamp so this award cannot push the partner past player level.
    uint32 room = 0;
    for (uint8 lvl = state->Level; lvl < playerLevel; ++lvl)
        room += ExpForNextLevel(lvl);
    room = room > state->Exp ? room - state->Exp : 0;
    if (gain > room) gain = room;
    if (!gain) return;
    state->Exp += gain;
    // Level < playerLevel in the loop too, so stored Exp above the
    // threshold (legacy rows) can never level past the cap either.
    while (state->Level < playerLevel && state->Level < 80 &&
        state->Exp >= ExpForNextLevel(state->Level))
    {
        state->Exp -= ExpForNextLevel(state->Level);
        ++state->Level;
        SendMessage(player, "Your partner Digimon gained a level!");
        SyncPartnerLevel(player, true); // stock level-up swoosh, only here
    }
    SaveState(player, *state);
}
void ShowColorMenu(Player* player, Item* item)
{
    ClearGossipMenuFor(player);
    for (uint8 i = 0; i < ColorNames.size(); ++i)
        AddGossipItemFor(player, GOSSIP_ICON_CHAT, ColorNames[i],
            GOSSIP_SENDER_MAIN, ActionColorBase + i);
    SendGossipMenuFor(player, GossipTextColorId, item->GetGUID());
}

void SendAddon(Player* player, std::string const& msg)
{
    WorldPacket packet;
    ChatHandler::BuildChatPacket(packet, CHAT_MSG_WHISPER, LANG_ADDON, player, player, "DIGIVICE\t" + msg);
    player->GetSession()->SendPacket(&packet);
}
void SendState(Player* player, State const& state)
{
    // STATE:entry,level,maxLevel,hp,hpMax,sp,spMax,exp,expMax,atk,def,int,spi,spd
    // Addon parses extra fields optionally; older addon builds ignore them.
    uint32 hp = 0, hpMax = 0, sp = 0, spMax = 0;
    uint32 atk = 0, def = 0, intel = 0, spi = 0, spd = 0;
    if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()))
    {
        hp = pet->GetHealth();
        hpMax = pet->GetMaxHealth();
        sp = pet->GetPower(pet->getPowerType());
        spMax = pet->GetMaxPower(pet->getPowerType());
        atk = uint32(pet->GetTotalAttackPowerValue(BASE_ATTACK)); // actual AP incl. stage/USB pct, not raw Strength
        def = pet->GetArmor();
        intel = uint32(pet->GetStat(STAT_INTELLECT));
        spi = uint32(pet->GetStat(STAT_SPIRIT));
        spd = uint32(pet->GetStat(STAT_AGILITY));
    }
    SendAddon(player, "STATE:" + std::to_string(StageEntry(state)) + "," +
        std::to_string(uint32(state.Level)) + ",80," +
        std::to_string(hp) + "," + std::to_string(hpMax) + "," +
        std::to_string(sp) + "," + std::to_string(spMax) + "," +
        std::to_string(state.Exp) + "," +
        std::to_string(ExpForNextLevel(state.Level)) + "," +
        std::to_string(atk) + "," + std::to_string(def) + "," +
        std::to_string(intel) + "," + std::to_string(spi) + "," +
        std::to_string(spd) + "," +
        std::to_string(uint32(state.Rage)) + "," +
        std::to_string(state.Rage >= 100.0f && !state.SignatureCooldown ? 1 : 0) + "," +
        std::to_string(state.SignatureCooldown / 1000) + "," +
        // Appended loadout IDs (bar order); older addons ignore extras.
        std::to_string(state.Loadout[0]) + "," +
        std::to_string(state.Loadout[1]) + "," +
        std::to_string(state.Loadout[2]) + "," +
        std::to_string(state.Loadout[3]) + "," +
        std::to_string(state.Equip[0]) + "," +
        std::to_string(state.Equip[1]));
}
void OpenDigiviceWindow(Player* player, State const& state)
{
    CloseGossipMenuFor(player);
    SendState(player, state);
    SendAddon(player, state.PartnerEntry ? "OPEN_EVOLUTION" : "OPEN_PARTNER");
}


// Packet shield (Codex 2026-12-28): core teaches stock family spells
// and sends the pet bar BEFORE SummonPet returns, and again during
// async restore after reconcile -- client flashes Claw/Growl/Rend for
// a second. Block only dirty partner packets; never mutate, never
// reenter. Clean packets, the 8-byte clear packet, and nonpartners
// pass untouched.
class DigiviceServerScript : public ServerScript
{
public:
    DigiviceServerScript() : ServerScript("DigiviceServerScript", {
        SERVERHOOK_CAN_PACKET_SEND
    }) { }

    bool CanPacketSend(WorldSession* session, WorldPacket const& packet) override
    {
        uint16 const opcode = packet.GetOpcode();
        if (opcode != 0x499 && opcode != 0x179) // SMSG_PET_LEARNED_SPELL / SMSG_PET_SPELLS
            return true;
        if (!session)
            return true;
        Player* player = session->GetPlayer();
        if (!player)
            return true;
        Pet* pet = player->GetPet();
        bool const partnerOut = pet && IsPartnerEntry(pet->GetEntry());
        // During summon the pet may not be attached yet; a stored
        // partner with no nonpartner pet out still shields. A real
        // nonpartner pet out is never shielded.
        if (pet && !partnerOut)
            return true;
        if (!partnerOut)
        {
            auto it = gStates.find(player->GetGUID().GetCounter());
            if (it == gStates.end() || !it->second.PartnerEntry)
                return true;
        }
        uint8 const* data = packet.contents();
        std::size_t const size = packet.size();
        auto read32 = [&](std::size_t off) -> uint32 {
            uint32 v = 0;
            std::memcpy(&v, data + off, 4);
            return v;
        };
        if (opcode == 0x499)
        {
            if (size < 4)
                return true;
            return !IsStockPetSpell(read32(0));
        }
        // SMSG_PET_SPELLS: 8-byte clear packet passes.
        if (size <= 8)
            return true;
        if (size < 59)
            return true; // malformed/short: do not guess
        // Family 860 at offset 8 (uint16) identifies Digimon even
        // before the pet attaches; GUID match when pet is known.
        uint16 family = 0;
        std::memcpy(&family, data + 8, 2);
        if (family != 860 && !partnerOut)
            return true;
        if (partnerOut)
        {
            uint64 guid = 0;
            std::memcpy(&guid, data, 8);
            if (guid != pet->GetGUID().GetRawValue())
                return true;
            if (family != 860)
                return true;
        }
        // Bar: offset 18, ten uint32 packed low-24 spell IDs.
        for (std::size_t i = 0; i < 10; ++i)
            if (IsStockPetSpell(read32(18 + i * 4) & 0x00FFFFFF))
                return false;
        // Spell list: count byte at 58, packed uint32 entries after.
        uint32 const count = data[58];
        for (uint32 i = 0; i < count; ++i)
        {
            std::size_t const off = 59 + std::size_t(i) * 4;
            if (off + 4 > size)
                break;
            if (IsStockPetSpell(read32(off) & 0x00FFFFFF))
                return false;
        }
        return true;
    }
};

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
        PLAYERHOOK_ON_LEVEL_CHANGED,
        PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT,
        PLAYERHOOK_ON_UPDATE,
        PLAYERHOOK_ON_GIVE_EXP
    }) { }

    // Partner EXP: 25% of player EXP from kills and quests while out.
    // Replaces creature-kill hook, which missed gains (second kill gave
    // no partner EXP in Trey's 2026-12-27 test) and ignored quest EXP.
    void OnPlayerGiveXP(Player* player, uint32& amount, Unit* /*victim*/, uint8 /*xpSource*/) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled) || !amount)
            return;
        AwardPartnerExp(player, amount);
        if (State* state = LoadState(player); state && state->PartnerEntry)
            SendState(player, *state); // refresh Digivice EXP display
    }

    void OnPlayerLogin(Player* player) override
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
            else if (state->Color == 0)
            {
                if (Item* item = player->GetItemByEntry(OriginalEntry()))
                    ShowColorMenu(player, item); // auto-open color selector
            }
            else
                OpenDigiviceWindow(player, *state); // auto-open partner grid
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
        {
            SendMessage(player, "A Digivice has appeared in your bags.");
            if (Item* item = player->GetItemByEntry(OriginalEntry()))
                ShowColorMenu(player, item); // auto-open color selector, new character
        }
    }

    bool OnPlayerCanUseChat(Player* player, uint32 type, uint32 lang, std::string& msg, Player* receiver) override
    {
        if (type == CHAT_MSG_WHISPER && lang == LANG_ADDON && receiver == player &&
            gConfig.GetConfigValue<bool>(Config::Enabled))
            HandleAddonMessage(player, msg);
        return true;
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        auto it = gStates.find(player->GetGUID().GetCounter());
        if (it == gStates.end() || !it->second.PartnerEntry) return;
        State& state = it->second;
        if (state.PendingTarget)
        {
            if (state.PendingTimer > diff) state.PendingTimer -= diff;
            else FinishEvolution(player, state);
        }
        // Auto-resummon after dismount (Trey 2026-12-29): core despawns
        // the partner on mount / taxi flight / vehicle entry and never
        // brings it back. Remember it was out, call it back once the
        // player is on foot again. Manual dismiss and partner death
        // clear PartnerWantedOut, so neither is overridden.
        {
            Pet* pet = player->GetPet();
            if (pet && IsPartnerEntry(pet->GetEntry()))
            {
                state.PartnerWantedOut = pet->IsAlive();
                state.ResummonTimer = 0;
            }
            else if (pet)
            {
                // Another main pet took the slot; do not fight it or
                // spam the hard-block message on dismount.
                state.PartnerWantedOut = false;
                state.ResummonTimer = 0;
            }
            else if (state.PartnerWantedOut && !state.PendingTarget &&
                player->IsInWorld() && player->IsAlive() &&
                !player->IsMounted() && !player->IsInFlight() &&
                !player->GetVehicle())
            {
                // Short delay: mount cast / taxi landing / vehicle exit
                // can drop the pet a tick before the mounted/flight
                // state settles; resummoning into that would just be
                // despawned again (or loop).
                state.ResummonTimer += diff;
                if (state.ResummonTimer >= 750)
                {
                    state.ResummonTimer = 0;
                    // Failure (fainted partner, blocked slot, ...) clears
                    // the flag instead of retrying/message-spamming.
                    if (!SummonPartner(player, state))
                        state.PartnerWantedOut = false;
                }
            }
            else
                state.ResummonTimer = 0;
        }
        // Rage: ~17s sustained combat to 100 (5.9/s), decay out of combat.
        if (state.SignatureCooldown > diff) state.SignatureCooldown -= diff;
        else state.SignatureCooldown = 0;
        if (Pet* pet = player->GetPet(); pet && IsPartnerEntry(pet->GetEntry()) && pet->IsAlive())
        {
            MarkPartnerPermanent(pet);
            // Async restore (relog): core relearns stock spells and sends
            // the bar after plugin reconcile; shield below blocks dirty
            // packets, and first update after loading finishes forces
            // one clean send even if nothing changed.
            if (pet->isBeingLoaded())
                state.PetWasLoading = true;
            else if (state.PetWasLoading)
            {
                state.PetWasLoading = false;
                // Async load finished: _LoadAuras may have restored a
                // saved level-up aura (47292) after SummonPartner's
                // same-tick strip. Remove it so a resummon/relog never
                // swooshes. Only on this transition, so a real partner
                // level-up (AwardPartnerExp) still shows its visual.
                pet->RemoveAurasDueToSpell(SpellLevelUpVisual);
                ReconcilePartnerAttackBar(player, pet, true);
            }
            // Throttled repair: core family spells may land after summon;
            // reconcile at most every 2s, packets only when changed.
            state.AttackBarTimer += diff;
            if (state.AttackBarTimer >= 2000)
            {
                state.AttackBarTimer = 0;
                ReconcilePartnerAttackBar(player, pet);
            }
            float const before = state.Rage;
            if (pet->IsInCombat() || player->IsInCombat())
                state.Rage = std::min(100.0f, state.Rage + diff * 0.0059f);
            else
                state.Rage = std::max(0.0f, state.Rage - diff * 0.005f);
            // Snap near-full to exactly 100: float accumulation plus
            // integer-truncated display left the bar stuck at 99%.
            if (state.Rage >= 99.5f) state.Rage = 100.0f;
            state.RageTimer += diff;
            if ((state.RageTimer >= 1000 && uint32(before) != uint32(state.Rage)) ||
                (before < 100.0f && state.Rage >= 100.0f))
            { state.RageTimer = 0; SendState(player, state); }
            // Signature autocasts at full rage on the pet's victim.
            // Manual cast still allowed; HandleCast drains + cooldown.
            state.SignatureTimer += diff;
            if (state.Rage >= 100.0f && !state.SignatureCooldown &&
                state.SignatureTimer >= 1000)
            {
                state.SignatureTimer = 0;
                Unit* victim = pet->GetVictim();
                if (!victim || !victim->IsAlive())
                    victim = player->GetVictim();
                if (victim && victim->IsAlive() && victim->IsInCombat())
                    if (SpeciesAttack const* atk = FindSpeciesAttack(pet->GetEntry());
                        atk && atk->signature)
                    {
                        // Signature is off-bar; bar cleanup can drop it
                        // from the spellbook, and a non-triggered cast
                        // silently fails on GCD/cooldown/cast-in-progress
                        // while basics autocast. Re-teach + triggered cast
                        // (CheckCast/HandleCast still gate + drain rage).
                        if (!pet->HasSpell(atk->signature))
                            pet->learnSpell(atk->signature);
                        pet->CastSpell(victim, atk->signature, true);
                    }
            }
        }
        state.FollowTimer += diff;
        if (state.FollowTimer < 500) return; // tighter follow, less lagging behind
        state.FollowTimer = 0;
        Pet* pet = player->GetPet();
        // Never re-assert follow during combat: MoveFollow overrides the
        // partner's move to attack its target. Only reposition when both
        // player and partner are out of combat and partner has no victim.
        if (pet && IsPartnerEntry(pet->GetEntry()) && pet->IsAlive() &&
            !pet->IsInCombat() && !player->IsInCombat() && !pet->GetVictim())
            ApplyFollowPosition(player, pet, state);
    }

    void OnPlayerLogout(Player* player) override
    {
        gStates.erase(player->GetGUID().GetCounter());
    }

    void OnPlayerLevelChanged(Player* player, uint8 /*oldLevel*/) override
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

        OpenDigiviceWindow(player, *state);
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
                OpenDigiviceWindow(player, *state);
            else
                CloseGossipMenuFor(player);
            return;
        }

        if (action >= 1000)
        {
            CloseGossipMenuFor(player);
            for (uint32 entry : PartnerRookies)
                if (1000 + entry % 100000 == action) { GrantPartner(player, *state, entry); return; }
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
// The SDK defines handler types in each concrete PrepareSpellScript.
// Registration below supplies the unqualified name used in the world DB.
// ---------------------------------------------------------------------
class spell_digivice_base : public SpellScript
{
protected:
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
    PrepareSpellScript(spell_digivice_call);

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
    PrepareSpellScript(spell_digivice_dismiss);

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
    PrepareSpellScript(spell_digivice_partner_care);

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
    PrepareSpellScript(spell_digivice_partner_attack);

private:

    SpellCastResult CheckCast()
    {
        if (SpellCastResult result = CheckDigivice(); result != SPELL_CAST_OK)
            return result;

        Player* player = OwnerPlayer();
        State* state = LoadState(player);
        uint32 const spellId = GetSpellInfo()->Id;
        if (!state) return SPELL_FAILED_DONT_REPORT;
        if (IsSignatureSpell(spellId))
        {
            if (state->SignatureCooldown)
            { SendMessage(player, "Signature attack is recharging."); return SPELL_FAILED_DONT_REPORT; }
            if (state->Rage < 100.0f)
            { SendMessage(player, "Signature attack needs full rage."); return SPELL_FAILED_DONT_REPORT; }
        }
        return SPELL_CAST_OK;
    }

    void HandleCast()
    {
        Player* player = OwnerPlayer();
        State* state = player ? LoadState(player) : nullptr;
        if (!state) return;
        uint32 const spellId = GetSpellInfo()->Id;
        if (IsSignatureSpell(spellId))
        {
            state->Rage = 0;
            state->SignatureCooldown = 20000;
            SendState(player, *state);
        }
        else if (IsBasicSpell(spellId) || IsLearnableSpell(spellId))
        {
            // Energy cost charged to pet Focus/energy pool.
            if (SpeciesAttack const* atk = FindSpeciesAttack(StageEntry(*state)))
                if (Pet* pet = player->GetPet())
                    pet->ModifyPower(pet->getPowerType(), -int32(atk->energy));
        }
    }

    void Register() override
    {
        OnCheckCast += SpellCheckCastFn(spell_digivice_partner_attack::CheckCast);
        OnCast += SpellCastFn(spell_digivice_partner_attack::HandleCast);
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
    new Digivice::DigiviceServerScript();
    new Digivice::DigiviceWorldScript();
    new Digivice::DigivicePlayerScript();
    new Digivice::item_digivice();

    RegisterSpellScriptWithArgs(Digivice::spell_digivice_call, "spell_digivice_call");
    RegisterSpellScriptWithArgs(Digivice::spell_digivice_dismiss, "spell_digivice_dismiss");
    RegisterSpellScriptWithArgs(Digivice::spell_digivice_partner_care, "spell_digivice_partner_care");
    RegisterSpellScriptWithArgs(Digivice::spell_digivice_partner_attack, "spell_digivice_partner_attack");
    RegisterSpellScriptWithArgs(Digivice::spell_digivice_main_pet_block, "spell_digivice_main_pet_block");
}
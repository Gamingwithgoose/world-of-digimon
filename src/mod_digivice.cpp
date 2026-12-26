// World of Digimon — Digivice partner system (Agumon pipeline test).
// Faction Free realm only for now; do not install on main Descension yet.
//
// Flow:
//   login (first time) -> grant Original Digivice, insert mod_digivice_state row
//   use Original       -> gossip "What color do you prefer?" (10 colors)
//   pick color         -> swap item for colored Digivice, open partner gossip
//   pick partner       -> store partner, summon it
//   use colored        -> toggle summon/dismiss partner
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

#include <array>
#include <string>
#include <unordered_map>

namespace Digivice
{
// npc_text IDs seeded by sql/01_digivice_factionfree.sql. Audit before use.
constexpr uint32 GossipTextColorId = 977100;
constexpr uint32 GossipTextPartnerId = 977101;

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
    }
};

ConfigData gConfig;

struct State
{
    uint8 Color = 0;          // 0 = not chosen yet, else color index + 1
    uint32 PartnerEntry = 0;  // creature_template entry, 0 = none
    uint8 Stage = 0;          // 0 = none, 1 = Rookie
    bool Loaded = false;
};

// Keyed by character GUID counter. Loaded on login, written through on change.
std::unordered_map<uint32, State> gStates;

uint32 ItemBase() { return gConfig.GetConfigValue<uint32>(Config::ItemEntryBase); }
uint32 OriginalEntry() { return ItemBase(); }
uint32 ColoredEntry(uint8 colorIndex) { return ItemBase() + 1 + colorIndex; }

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

// Partner route: Player::SummonPet with SUMMON_PET (the warlock-style pet).
// Why: it is the only module-accessible mechanism that gives follow + assist
// attack + pet bar + owner scaling hooks out of the box. A TempSummon guardian
// follows but has no pet bar and needs custom AI to attack the owner's target;
// a companion (vanity) pet never fights. Core removes the pet on logout/death
// for SUMMON_PET, so no explicit cleanup is needed for the test.
// TODO(verify-in-fork): SummonPet signature / PetType enum name in CoA core,
// and whether creature_template needs a pet family + petcreateinfo_spells rows
// for the pet bar to populate.
bool SummonPartner(Player* player, State const& state)
{
    if (Pet* existing = player->GetPet())
    {
        if (existing->GetEntry() == state.PartnerEntry && existing->IsAlive())
            return true;
        player->RemovePet(existing, PET_SAVE_NOT_IN_SLOT);
    }

    float x, y, z, o;
    player->GetClosePoint(x, y, z, player->GetCombatReach(), 2.0f);
    o = player->GetOrientation();

    Pet* pet = player->SummonPet(state.PartnerEntry, x, y, z, o, SUMMON_PET);
    if (!pet)
    {
        SendMessage(player, "Your partner could not answer the call.");
        return false;
    }

    // Scale to owner. TODO(verify-in-fork): SetLevel alone may not recompute
    // stats in this fork; check InitializeStatsForLevel / UpdateStats.
    pet->SetLevel(player->GetLevel());
    return true;
}

void DismissPartner(Player* player)
{
    if (Pet* pet = player->GetPet())
        player->RemovePet(pet, PET_SAVE_NOT_IN_SLOT);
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
        PLAYERHOOK_ON_LOGOUT
    }) { }

    void OnLogin(Player* player) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled))
            return;

        if (LoadState(player))
            return; // already granted once; never re-grant

        uint32 const guid = player->GetGUID().GetCounter();
        CharacterDatabase.Execute(
            "INSERT IGNORE INTO mod_digivice_state (guid, color, partner_entry, stage) "
            "VALUES ({}, 0, 0, 0)", guid);

        State state;
        state.Loaded = true;
        gStates.insert_or_assign(guid, state);

        // TODO(verify-in-fork): AddItem return type (Item* vs bool).
        if (!player->AddItem(OriginalEntry(), 1))
            SendMessage(player, "Your Digivice could not be delivered; free a bag slot and relog.");
        else
            SendMessage(player, "A Digivice has appeared in your bags.");
    }

    void OnLogout(Player* player) override
    {
        gStates.erase(player->GetGUID().GetCounter());
    }
};

class item_digivice : public ItemScript
{
public:
    item_digivice() : ItemScript("item_digivice") { }

    bool OnUse(Player* player, Item* item, SpellCastTargets const& /*targets*/) override
    {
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

        // Toggle summon/dismiss.
        if (Pet* pet = player->GetPet(); pet && pet->GetEntry() == state->PartnerEntry)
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
            state->PartnerEntry = gConfig.GetConfigValue<uint32>(Config::AgumonEntry);
            state->Stage = 1;
            SaveState(player, *state);
            CloseGossipMenuFor(player);
            SendMessage(player, "Agumon is now your partner!");
            SummonPartner(player, *state);
            return;
        }

        CloseGossipMenuFor(player);
    }
};
}

void AddSC_mod_digivice()
{
    new Digivice::DigiviceWorldScript();
    new Digivice::DigivicePlayerScript();
    new Digivice::item_digivice();
}

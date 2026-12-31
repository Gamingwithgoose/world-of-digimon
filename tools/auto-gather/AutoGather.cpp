/*
 * mod-auto-gather
 *
 * Auto-shows mining/herb nodes on minimap for players with gathering
 * professions, and auto-gathers those nodes when within range —
 * depositing loot directly into bags with normal skill progression.
 * Also auto-skins dead creatures that have been fully looted.
 */

#include "Chat.h"
#include "Config.h"
#include "Creature.h"
#include "DataMap.h"
#include "DBCStores.h"
#include "GridNotifiers.h"
#include "GridNotifiersImpl.h"
#include "CellImpl.h"
#include "Log.h"
#include "LootMgr.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "SharedDefines.h"
#include "SpellInfo.h"
#include "SpellMgr.h"

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

static bool     cfgEnable           = true;
static bool     cfgAnnounce         = true;
static bool     cfgAutoTrack        = true;
static bool     cfgAutoLoot         = true;
static float    cfgLootRange        = 10.0f;
static uint32   cfgScanIntervalMs   = 1000;
static bool     cfgAllowInCombat    = false;
static bool     cfgAllowWhileMounted = true;

// Tracking bit values resolved from DBC at startup
static uint32 herbTrackBit = 0;
static uint32 mineTrackBit = 0;

// ---------------------------------------------------------------------------
// Per-player timer state (stored on Player::CustomData)
// ---------------------------------------------------------------------------

struct AutoGatherPlayerData : public DataMap::Base
{
    uint32 scanTimer = 0;
};

// ===========================================================================
//  GAMEOBJECT GATHERING (Mining / Herbalism)
// ===========================================================================

// ---------------------------------------------------------------------------
// Gatherable node check functor (for GameObjectListSearcher)
// ---------------------------------------------------------------------------


// Profession possession check. GetSkillValue() returns 0 both for
// "has profession at rank 1" neighbours and for "does not have the
// profession at all", and low-level nodes/corpses require skill 0,
// so a bare value comparison lets non-gatherers gather. Pure skill
// value is only nonzero when the profession is actually learned.
static bool HasGatherProfession(Player const* player, SkillType skillId)
{
    return player->GetPureSkillValue(skillId) > 0;
}

class GatherableNodeInRange
{
public:
    GatherableNodeInRange(Player const* player, float range)
        : _player(player), _range(range) {}

    bool operator()(GameObject* go)
    {
        if (!go || !go->isSpawned() || go->getLootState() != GO_READY)
            return false;

        if (!_player->IsWithinDist(go, _range, false))
            return false;

        // Only chest-type game objects (herbs, ore veins, etc.)
        if (go->GetGoType() != GAMEOBJECT_TYPE_CHEST)
            return false;

        uint32 lockId = go->GetGOInfo()->GetLockId();
        if (!lockId)
            return false;

        LockEntry const* lockEntry = sLockStore.LookupEntry(lockId);
        if (!lockEntry)
            return false;

        for (uint8 i = 0; i < MAX_LOCK_CASE; ++i)
        {
            if (lockEntry->Type[i] != LOCK_KEY_SKILL)
                continue;

            uint32 lockType = lockEntry->Index[i];
            if (lockType != LOCKTYPE_HERBALISM && lockType != LOCKTYPE_MINING)
                continue;

            SkillType skillId = SkillByLockType(LockType(lockType));
            if (skillId == SKILL_NONE)
                continue;

            // Player must actually have the profession, at required level
            if (!HasGatherProfession(_player, skillId))
                continue;
            if (_player->GetSkillValue(skillId) < lockEntry->Skill[i])
                continue;

            return true;
        }

        return false;
    }

private:
    Player const* _player;
    float _range;
};

// ---------------------------------------------------------------------------
// Core: resolve lock info for a game object
// ---------------------------------------------------------------------------

static bool GetGatherInfo(GameObject* go, Player* player,
                          SkillType& outSkillId, uint32& outReqSkill)
{
    uint32 lockId = go->GetGOInfo()->GetLockId();
    if (!lockId)
        return false;

    LockEntry const* lockEntry = sLockStore.LookupEntry(lockId);
    if (!lockEntry)
        return false;

    for (uint8 i = 0; i < MAX_LOCK_CASE; ++i)
    {
        if (lockEntry->Type[i] != LOCK_KEY_SKILL)
            continue;

        uint32 lockType = lockEntry->Index[i];
        if (lockType != LOCKTYPE_HERBALISM && lockType != LOCKTYPE_MINING)
            continue;

        SkillType skillId = SkillByLockType(LockType(lockType));
        if (skillId == SKILL_NONE)
            continue;

        if (!HasGatherProfession(player, skillId))
            continue;
        if (player->GetSkillValue(skillId) < lockEntry->Skill[i])
            continue;

        outSkillId = skillId;
        outReqSkill = lockEntry->Skill[i];
        return true;
    }

    return false;
}

// ---------------------------------------------------------------------------
// Store all items from a Loot object into a player's bags.
// Returns false if any item cannot fit (pre-check prevents partial loot).
// ---------------------------------------------------------------------------

// Quest loot gate: only auto-store quest items the player actually needs
// for an active quest. FillLoot can include quest_items / needs_quest
// entries regardless; normal loot UI hides them via AllowedForPlayer,
// but AutoStoreLoot bypassed that check.
static bool ShouldAutoStore(Player* player, LootItem const& li, bool isQuestList)
{
    ItemTemplate const* proto = sObjectMgr->GetItemTemplate(li.itemid);
    bool questItem = isQuestList || li.needs_quest ||
        (proto && proto->Class == ITEM_CLASS_QUEST);
    if (questItem && !player->HasQuestForItem(li.itemid))
        return false;
    return true;
}

static bool AutoStoreLoot(Player* player, Loot& loot)
{
    // Pre-check bag space for ALL items before committing
    for (auto const& li : loot.items)
    {
        if (li.is_looted || !ShouldAutoStore(player, li, false))
            continue;

        ItemPosCountVec dest;
        if (player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, li.itemid, li.count) != EQUIP_ERR_OK)
            return false;
    }

    for (auto const& qi : loot.quest_items)
    {
        if (qi.is_looted || !ShouldAutoStore(player, qi, true))
            continue;

        ItemPosCountVec dest;
        if (player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, qi.itemid, qi.count) != EQUIP_ERR_OK)
            return false;
    }

    // Store regular items
    for (auto const& li : loot.items)
    {
        if (li.is_looted || !ShouldAutoStore(player, li, false))
            continue;

        ItemPosCountVec dest;
        player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, li.itemid, li.count);

        Item* item = player->StoreNewItem(dest, li.itemid, true, li.randomPropertyId);
        if (item)
            player->SendNewItem(item, li.count, false, false, true);
    }

    // Store quest items
    for (auto const& qi : loot.quest_items)
    {
        if (qi.is_looted || !ShouldAutoStore(player, qi, true))
            continue;

        ItemPosCountVec dest;
        player->CanStoreNewItem(NULL_BAG, NULL_SLOT, dest, qi.itemid, qi.count);

        Item* item = player->StoreNewItem(dest, qi.itemid, true, qi.randomPropertyId);
        if (item)
            player->SendNewItem(item, qi.count, false, false, true);
    }

    // Give gold if any
    if (loot.gold > 0)
    {
        player->ModifyMoney(loot.gold);
        player->UpdateAchievementCriteria(ACHIEVEMENT_CRITERIA_TYPE_LOOT_MONEY, loot.gold);
    }

    return true;
}

// ---------------------------------------------------------------------------
// Core: auto-gather a single mining/herb node
// ---------------------------------------------------------------------------

static bool AutoGatherNode(Player* player, GameObject* go)
{
    // Re-validate state (could have changed since search)
    if (!go->isSpawned() || go->getLootState() != GO_READY)
        return false;

    if (!go->IsInMap(player) || !go->InSamePhase(player))
        return false;

    SkillType skillId = SKILL_NONE;
    uint32 reqSkill = 0;
    if (!GetGatherInfo(go, player, skillId, reqSkill))
        return false;

    // Generate loot
    uint32 lootId = go->GetGOInfo()->GetLootId();
    if (!lootId)
    {
        go->SetLootState(GO_JUST_DEACTIVATED);
        return true;
    }

    Loot loot;
    loot.FillLoot(lootId, LootTemplates_Gameobject, player, true);

    if (!AutoStoreLoot(player, loot))
        return false; // Bags full — leave node intact

    // Skill-up (mirrors SpellEffects.cpp EffectOpenLock logic)
    if (skillId != SKILL_NONE)
    {
        uint32 pureSkillValue = player->GetPureSkillValue(skillId);
        if (pureSkillValue)
        {
            if (!go->IsInSkillupList(player->GetGUID()))
            {
                go->AddToSkillupList(player->GetGUID());
                player->UpdateGatherSkill(skillId, pureSkillValue, reqSkill);
            }
        }
    }

    // Despawn node (triggers normal respawn cycle)
    go->SetLootState(GO_JUST_DEACTIVATED);

    return true;
}

// ===========================================================================
//  CREATURE SKINNING
// ===========================================================================

// ---------------------------------------------------------------------------
// Skinnable creature check functor (for CreatureListSearcher)
// ---------------------------------------------------------------------------

class SkinnableCreatureInRange
{
public:
    SkinnableCreatureInRange(Player const* player, float range)
        : _player(player), _range(range) {}

    bool operator()(Creature* creature)
    {
        if (!creature || creature->IsAlive())
            return false;

        if (!_player->IsWithinDist(creature, _range, false))
            return false;

        // Must have UNIT_FLAG_SKINNABLE (set after regular loot is emptied)
        if (!creature->HasUnitFlag(UNIT_FLAG_SKINNABLE))
            return false;

        // Must have a skin loot ID
        CreatureTemplate const* cInfo = creature->GetCreatureTemplate();
        if (!cInfo || !cInfo->SkinLootId)
            return false;

        // Check that the player has the required skill type
        SkillType requiredSkill = cInfo->GetRequiredLootSkill();
        if (!HasGatherProfession(_player, requiredSkill))
            return false;

        // Skill level check: mirrors SpellEffects.cpp:4908 and Spell.cpp:6239
        int32 targetLevel = creature->GetLevel();
        int32 playerSkill = _player->GetSkillValue(requiredSkill);
        int32 reqValue = targetLevel < 10 ? 0 : targetLevel < 20 ? (targetLevel - 10) * 10 : targetLevel * 5;

        if (playerSkill < reqValue)
            return false;

        return true;
    }

private:
    Player const* _player;
    float _range;
};

// ---------------------------------------------------------------------------
// Core: auto-skin a single creature
// Mirrors EffectSkinning at SpellEffects.cpp:4889-4914
// ---------------------------------------------------------------------------

static bool AutoSkinCreature(Player* player, Creature* creature)
{
    // Re-validate
    if (creature->IsAlive() || !creature->HasUnitFlag(UNIT_FLAG_SKINNABLE))
        return false;

    if (!creature->IsInMap(player) || !creature->InSamePhase(player))
        return false;

    CreatureTemplate const* cInfo = creature->GetCreatureTemplate();
    if (!cInfo || !cInfo->SkinLootId)
        return false;

    SkillType skillId = cInfo->GetRequiredLootSkill();
    int32 targetLevel = creature->GetLevel();
    int32 reqValue = targetLevel < 10 ? 0 : targetLevel < 20 ? (targetLevel - 10) * 10 : targetLevel * 5;

    if (!HasGatherProfession(player, skillId))
        return false;
    if (player->GetSkillValue(skillId) < reqValue)
        return false;

    // Regular loot must be fully emptied first (except critters)
    if (!creature->IsCritter() && !creature->loot.isLooted())
        return false;

    // Generate skinning loot
    Loot loot;
    loot.FillLoot(cInfo->SkinLootId, LootTemplates_Skinning, player, true);

    if (!AutoStoreLoot(player, loot))
        return false; // Bags full — leave corpse intact

    // Remove skinnable flag and mark as skinned (mirrors EffectSkinning)
    creature->RemoveUnitFlag(UNIT_FLAG_SKINNABLE);

    // Signal corpse system that skinning loot has been taken so the
    // decay timer starts (mirrors the DoLootRelease path after normal skinning).
    creature->loot.clear();
    creature->loot.loot_type = LOOT_SKINNING;
    creature->RemoveDynamicFlag(UNIT_DYNFLAG_LOOTABLE);
    creature->AllLootRemovedFromCorpse();

    // Skill-up with elite bonus (mirrors SpellEffects.cpp:4912-4913)
    int32 pureSkillValue = player->GetPureSkillValue(skillId);
    if (pureSkillValue > 0)
        player->UpdateGatherSkill(skillId, pureSkillValue, reqValue,
                                  creature->isElite() ? 2 : 1);

    return true;
}

// ===========================================================================
//  MINIMAP TRACKING
// ===========================================================================

// ---------------------------------------------------------------------------
// Resolve tracking bit values from spell DBC data
// ---------------------------------------------------------------------------

static void ResolveTrackingBits()
{
    // Find Herbs = spell 2383
    SpellInfo const* herbSpell = sSpellMgr->GetSpellInfo(2383);
    if (herbSpell)
        herbTrackBit = uint32(1) << (herbSpell->GetEffect(EFFECT_0).MiscValue - 1);

    // Find Minerals = spell 2580
    SpellInfo const* mineSpell = sSpellMgr->GetSpellInfo(2580);
    if (mineSpell)
        mineTrackBit = uint32(1) << (mineSpell->GetEffect(EFFECT_0).MiscValue - 1);

    LOG_INFO("module", "mod-auto-gather: Herb tracking bit = 0x{:08X}, Mine tracking bit = 0x{:08X}",
             herbTrackBit, mineTrackBit);
}

// ===========================================================================
//  SCRIPTS
// ===========================================================================

class AutoGatherWorldScript : public WorldScript
{
public:
    AutoGatherWorldScript() : WorldScript("AutoGatherWorldScript",
        {WORLDHOOK_ON_AFTER_CONFIG_LOAD, WORLDHOOK_ON_STARTUP}) {}

    void OnAfterConfigLoad(bool reload) override
    {
        cfgEnable           = sConfigMgr->GetOption<bool>("AutoGather.Enable", true);
        cfgAnnounce         = sConfigMgr->GetOption<bool>("AutoGather.Announce", true);
        cfgAutoTrack        = sConfigMgr->GetOption<bool>("AutoGather.AutoTrack", true);
        cfgAutoLoot         = sConfigMgr->GetOption<bool>("AutoGather.AutoLoot", true);
        cfgLootRange        = sConfigMgr->GetOption<float>("AutoGather.LootRange", 10.0f);
        cfgScanIntervalMs   = sConfigMgr->GetOption<uint32>("AutoGather.ScanIntervalMs", 1000);
        cfgAllowInCombat    = sConfigMgr->GetOption<bool>("AutoGather.AllowInCombat", false);
        cfgAllowWhileMounted = sConfigMgr->GetOption<bool>("AutoGather.AllowWhileMounted", true);

        if (reload)
            ResolveTrackingBits();
    }

    void OnStartup() override
    {
        ResolveTrackingBits();
    }
};

class AutoGatherPlayerScript : public PlayerScript
{
public:
    AutoGatherPlayerScript() : PlayerScript("AutoGatherPlayerScript",
        {PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_UPDATE}) {}

    void OnPlayerLogin(Player* player) override
    {
        if (!cfgEnable)
            return;

        if (cfgAnnounce)
            ChatHandler(player->GetSession()).PSendSysMessage(
                "|cff00ff00[Auto-Gather]|r Module active. Gathering nodes and skinnable creatures will be auto-collected.");
    }

    void OnPlayerUpdate(Player* player, uint32 p_time) override
    {
        if (!cfgEnable)
            return;

        auto* data = player->CustomData.GetDefault<AutoGatherPlayerData>("AutoGather");

        if (data->scanTimer < p_time)
        {
            data->scanTimer = cfgScanIntervalMs;
            DoScan(player);
        }
        else
            data->scanTimer -= p_time;
    }

private:
    static void DoScan(Player* player)
    {
        if (!player->IsAlive())
            return;

        if (!cfgAllowInCombat && player->IsInCombat())
            return;

        if (player->IsFlying() || player->IsInFlight())
            return;

        if (player->GetVehicle())
            return;

        if (player->IsNonMeleeSpellCast(false))
            return;

        if (player->HasUnitState(UNIT_STATE_STUNNED | UNIT_STATE_CONFUSED | UNIT_STATE_FLEEING))
            return;

        bool hasHerbalism = HasGatherProfession(player, SKILL_HERBALISM);
        bool hasMining    = HasGatherProfession(player, SKILL_MINING);
        bool hasSkinning  = HasGatherProfession(player, SKILL_SKINNING);

        // --- Minimap tracking (herbs & minerals only; skinning has no tracking spell) ---
        if (cfgAutoTrack)
        {
            if (hasHerbalism && herbTrackBit &&
                !player->HasFlag(PLAYER_TRACK_RESOURCES, herbTrackBit))
                player->SetFlag(PLAYER_TRACK_RESOURCES, herbTrackBit);
            else if (!hasHerbalism && herbTrackBit &&
                     player->HasFlag(PLAYER_TRACK_RESOURCES, herbTrackBit))
                player->RemoveFlag(PLAYER_TRACK_RESOURCES, herbTrackBit);

            if (hasMining && mineTrackBit &&
                !player->HasFlag(PLAYER_TRACK_RESOURCES, mineTrackBit))
                player->SetFlag(PLAYER_TRACK_RESOURCES, mineTrackBit);
            else if (!hasMining && mineTrackBit &&
                     player->HasFlag(PLAYER_TRACK_RESOURCES, mineTrackBit))
                player->RemoveFlag(PLAYER_TRACK_RESOURCES, mineTrackBit);
        }

        if (!hasHerbalism && !hasMining && !hasSkinning)
            return;

        if (!cfgAutoLoot)
            return;

        if (!cfgAllowWhileMounted && player->IsMounted())
            return;

        float range = cfgLootRange;

        // --- Auto-gather mining/herb nodes ---
        if (hasHerbalism || hasMining)
        {
            std::list<GameObject*> nodes;
            GatherableNodeInRange goCheck(player, range);
            Acore::GameObjectListSearcher<GatherableNodeInRange> goSearcher(player, nodes, goCheck);
            Cell::VisitObjects(player, goSearcher, range);

            for (GameObject* go : nodes)
            {
                if (AutoGatherNode(player, go))
                    break; // One node per scan cycle
            }
        }

        // --- Auto-skin dead creatures ---
        // Some creatures require Herbalism or Mining to skin
        // (CREATURE_TYPE_FLAG_SKIN_WITH_HERBALISM / SKIN_WITH_MINING),
        // so we scan whenever the player has any gathering skill.
        // The functor checks the specific required skill per-creature.
        if (hasSkinning || hasHerbalism || hasMining)
        {
            std::list<Creature*> corpses;
            SkinnableCreatureInRange crCheck(player, range);
            Acore::CreatureListSearcher<SkinnableCreatureInRange> crSearcher(player, corpses, crCheck);
            Cell::VisitObjects(player, crSearcher, range);

            for (Creature* creature : corpses)
            {
                if (AutoSkinCreature(player, creature))
                    break; // One skin per scan cycle
            }
        }
    }
};

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

void AddSC_auto_gather()
{
    new AutoGatherWorldScript();
    new AutoGatherPlayerScript();
}

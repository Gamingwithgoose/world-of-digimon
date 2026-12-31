// Account Friends — Battle.net-style account-level friends for Descension.
//
// Both realms (Goose's Descension id 1, Faction Free - Digimon id 4) run
// this same code and share the auth database (acore_auth), so the friend
// list and presence are account-wide across realms and characters.
//
// Scope (Trey 2026-12-29): whisper/invite SAME REALM ONLY. There is no
// cross-realm grouping and no cross-realm whisper relay in v1; the addon
// disables Whisper/Invite for friends online on the other realm.
//
// Faction Free: compiled into the world-of-digimon DLL (BuildDLLs.bat).
// Main realm: compiled as a standalone account-friends DLL
// (tools/Build-AccountFriends.ps1) so Digivice code never touches main.
//
// Protocol (addon whisper-to-self, LANG_ADDON, prefix ACCTFRIEND):
//   client -> server: LIST | ADD:<accountName> | REMOVE:<accountName>
//   server -> client: LIST_BEGIN:<realmId>:<realmName>
//                     FRIEND:<account>|<online>|<realmId>|<realmName>|<char>|<level>
//                     LIST_END:<count>
//                     RESULT:<1 ok / 0 fail>:<message>
// One FRIEND per addon message keeps every packet far below the
// 255-byte addon-message limit regardless of friend count.
//
// Tables qualified acore_auth.* : Faction Free login DB is
// acore_login_factionfree, separate from shared auth.
// Presence: account_presence row upserted on login + 30s heartbeat,
// deleted on logout. A friend counts as online when the row is fresh
// (< 90s), which also covers worldserver crashes leaving stale rows.
//
// v1 adds are one-way (like the vanilla character friends list): adding
// an account shows its presence without a request/accept handshake.
// Mutual-consent requests are a phase-2 option if Trey wants them.

#include "Chat.h"
#include "ConfigValueCache.h"
#include "DatabaseEnv.h"
#include "Log.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "WorldPacket.h"
#include "WorldSession.h"

#include <cctype>
#include <string>
#include <unordered_map>

namespace AccountFriends
{
enum class Config : uint8
{
    Enabled,
    RealmId,
    RealmName,
    Count
};

class ConfigData : public ConfigValueCache<Config>
{
public:
    ConfigData() : ConfigValueCache(Config::Count) { }

    void BuildConfigCache() override
    {
        SetConfigValue<bool>(Config::Enabled, "AccountFriends.Enable", true);
        // Set per realm in mod_account_friends.conf:
        //   main: RealmId 1, "Goose's Descension"
        //   Faction Free: RealmId 4, "Faction Free - Digimon"
        SetConfigValue<uint32>(Config::RealmId, "AccountFriends.RealmId", 0);
        SetConfigValue<std::string>(Config::RealmName,
            "AccountFriends.RealmName", std::string("Descension"));
    }
};

ConfigData gConfig;

constexpr uint32 MaxFriends = 100;
constexpr uint32 HeartbeatMs = 30000;
constexpr uint32 PresenceFreshSeconds = 90;

// Per-character heartbeat throttle (session only).
std::unordered_map<uint32, uint32> gHeartbeatTimers;
// Tables probed once, then cached. NOTE: on this fork a query against
// a missing table aborts the worldserver (proven 2026-12-29), so the
// probe is NOT graceful degradation -- account_friends.sql must run
// before any DLL/login test. It already has (2026-12-29).
bool gTablesReady = false;

uint32 RealmId()
{
    return gConfig.GetConfigValue<uint32>(Config::RealmId);
}

std::string RealmName()
{
    return gConfig.GetConfigValue<std::string>(Config::RealmName);
}


std::string SqlEscape(std::string value)
{
    size_t pos = 0;
    while ((pos = value.find('\'', pos)) != std::string::npos)
    {
        value.replace(pos, 1, "''");
        pos += 2;
    }
    return value;
}

bool ProbeTables()
{
    if (gTablesReady)
        return true;
    // COUNT(*) always returns a row; SELECT 1 ... LIMIT 1 on an
    // empty table returns no rows and Query() yields nullptr, which
    // read as "tables missing" and blocked the very first add.
    QueryResult result = LoginDatabase.Query(
        "SELECT COUNT(*) FROM acore_auth.account_friends");
    if (!result)
        return false;
    result = LoginDatabase.Query(
        "SELECT COUNT(*) FROM acore_auth.account_presence");
    gTablesReady = result != nullptr;
    return gTablesReady;
}

void SendAddon(Player* player, std::string const& msg)
{
    WorldPacket packet;
    ChatHandler::BuildChatPacket(packet, CHAT_MSG_WHISPER, LANG_ADDON,
        player, player, "ACCTFRIEND\t" + msg);
    player->GetSession()->SendPacket(&packet);
}

void SendResult(Player* player, bool ok, std::string const& message)
{
    SendAddon(player,
        std::string("RESULT:") + (ok ? "1:" : "0:") + message);
}

void WritePresence(Player* player)
{
    // RealmId 0 means mod_account_friends.conf was not set up for this
    // realm. Fail closed: writing presence with realm_id 0 on both
    // realms would make cross-realm friends look same-realm (0 == 0)
    // and enable Whisper/Invite against the wrong realm.
    if (RealmId() == 0 || !ProbeTables())
        return;
    uint32 const accountId = player->GetSession()->GetAccountId();
    // SqlEscape doubles apostrophes: required for the main realm name
    // "Goose's Descension", harmless for character names.
    LoginDatabase.Execute(
        "INSERT INTO acore_auth.account_presence "
        "(account_id, realm_id, realm_name, character_name, level, updated_at) "
        "VALUES ({}, {}, '{}', '{}', {}, UNIX_TIMESTAMP()) "
        "ON DUPLICATE KEY UPDATE realm_id = VALUES(realm_id), "
        "realm_name = VALUES(realm_name), "
        "character_name = VALUES(character_name), "
        "level = VALUES(level), updated_at = UNIX_TIMESTAMP()",
        accountId, RealmId(), SqlEscape(RealmName()), SqlEscape(player->GetName()),
        uint32(player->GetLevel()));
}

void ClearPresence(Player* player)
{
    if (!gTablesReady || RealmId() == 0)
        return;
    // Only clear our own row: if the account already logged in on the
    // other realm, that realm's fresher row must survive this logout.
    LoginDatabase.Execute(
        "DELETE FROM acore_auth.account_presence WHERE account_id = {} "
        "AND realm_id = {} AND character_name = '{}'",
        player->GetSession()->GetAccountId(), RealmId(), SqlEscape(player->GetName()));
}

void SendList(Player* player)
{
    SendAddon(player, "LIST_BEGIN:" + std::to_string(RealmId()) + ":" +
        RealmName());
    uint32 count = 0;
    if (ProbeTables())
    {
        QueryResult result = LoginDatabase.Query(
            "SELECT a.username, "
            "IF(p.updated_at IS NOT NULL AND "
            "   p.updated_at >= UNIX_TIMESTAMP() - {}, 1, 0) AS online, "
            "IFNULL(p.realm_id, 0), IFNULL(p.realm_name, ''), "
            "IFNULL(p.character_name, ''), IFNULL(p.level, 0) "
            "FROM acore_auth.account_friends f "
            "JOIN acore_auth.account a ON a.id = f.friend_account_id "
            "LEFT JOIN acore_auth.account_presence p "
            "  ON p.account_id = f.friend_account_id "
            "WHERE f.account_id = {} "
            "ORDER BY online DESC, a.username ASC",
            PresenceFreshSeconds,
            player->GetSession()->GetAccountId());
        if (result)
        {
            do
            {
                Field* fields = result->Fetch();
                bool const online = fields[1].Get<uint32>() != 0;
                SendAddon(player, "FRIEND:" +
                    fields[0].Get<std::string>() + "|" +
                    (online ? "1" : "0") + "|" +
                    std::to_string(fields[2].Get<uint32>()) + "|" +
                    fields[3].Get<std::string>() + "|" +
                    fields[4].Get<std::string>() + "|" +
                    std::to_string(fields[5].Get<uint32>()));
                ++count;
            } while (result->NextRow());
        }
    }
    SendAddon(player, "LIST_END:" + std::to_string(count));
    if (!ProbeTables())
        // After LIST_END so the addon status line keeps this instead
        // of the empty-list hint.
        SendResult(player, false,
            "Account friends are not set up on the server yet.");
}

// Account names are restricted to a safe charset before they ever
// reach SQL. Anything else is rejected, not escaped-and-hoped.
bool ValidAccountName(std::string const& name)
{
    if (name.empty() || name.size() > 32)
        return false;
    for (char c : name)
    {
        if (!std::isalnum(static_cast<unsigned char>(c)) &&
            c != '_' && c != '-' && c != '.')
            return false;
    }
    return true;
}

bool IsBotAccountName(std::string const& name)
{
    // CoA Companions host accounts (COABOTHOST%) are not people.
    std::string upper;
    upper.reserve(name.size());
    for (char c : name)
        upper += char(std::toupper(static_cast<unsigned char>(c)));
    return upper.rfind("COABOTHOST", 0) == 0;
}

void HandleAdd(Player* player, std::string const& name, bool add)
{
    if (!ProbeTables())
    {
        SendResult(player, false,
            "Account friends are not set up on the server yet.");
        return;
    }
    if (!ValidAccountName(name) || IsBotAccountName(name))
    {
        SendResult(player, false, "That is not a valid account name.");
        return;
    }
    uint32 const accountId = player->GetSession()->GetAccountId();
    // ValidAccountName already rejects apostrophes; escape anyway so
    // every string interpolation in this file is escaped.
    QueryResult result = LoginDatabase.Query(
        "SELECT id, username FROM acore_auth.account WHERE username = '{}'",
        SqlEscape(name));
    if (!result)
    {
        SendResult(player, false, "No account with that name.");
        return;
    }
    Field* fields = result->Fetch();
    uint32 const friendId = fields[0].Get<uint32>();
    std::string const friendName = fields[1].Get<std::string>();
    if (friendId == accountId)
    {
        SendResult(player, false, "You cannot add your own account.");
        return;
    }
    if (add)
    {
        QueryResult countResult = LoginDatabase.Query(
            "SELECT COUNT(*) FROM acore_auth.account_friends WHERE account_id = {}",
            accountId);
        uint32 const count = countResult
            ? countResult->Fetch()[0].Get<uint32>() : 0;
        if (count >= MaxFriends)
        {
            SendResult(player, false, "Your account friends list is full.");
            return;
        }
        // DirectExecute (synchronous), not Execute: the SendList query
        // below must see this change, and queued async writes can land
        // after that query runs, showing a stale list.
        LoginDatabase.DirectExecute(
            "INSERT IGNORE INTO acore_auth.account_friends "
            "(account_id, friend_account_id, created_at) "
            "VALUES ({}, {}, UNIX_TIMESTAMP())",
            accountId, friendId);
    }
    else
    {
        LoginDatabase.DirectExecute(
            "DELETE FROM acore_auth.account_friends WHERE account_id = {} "
            "AND friend_account_id = {}",
            accountId, friendId);
    }
    // List first, RESULT last: the addon's empty-list status text
    // would otherwise overwrite the add/remove result message.
    SendList(player);
    SendResult(player, true, friendName +
        (add ? " added to account friends."
             : " removed from account friends."));
}

void HandleAddonMessage(Player* player, std::string const& rawMsg)
{
    constexpr std::string_view prefix = "ACCTFRIEND\t";
    if (!rawMsg.starts_with(prefix))
        return;
    std::string const msg = rawMsg.substr(prefix.size());
    if (msg == "LIST")
        SendList(player);
    else if (msg.rfind("ADD:", 0) == 0)
        HandleAdd(player, msg.substr(4), true);
    else if (msg.rfind("REMOVE:", 0) == 0)
        HandleAdd(player, msg.substr(7), false);
}

class AccountFriendsWorldScript : public WorldScript
{
public:
    AccountFriendsWorldScript() : WorldScript("AccountFriendsWorldScript", {
        WORLDHOOK_ON_BEFORE_CONFIG_LOAD
    }) { }

    void OnBeforeConfigLoad(bool reload) override
    {
        gConfig.Initialize(reload);
    }
};

class AccountFriendsPlayerScript : public PlayerScript
{
public:
    AccountFriendsPlayerScript() : PlayerScript("AccountFriendsPlayerScript", {
        PLAYERHOOK_ON_LOGIN,
        PLAYERHOOK_ON_LOGOUT,
        PLAYERHOOK_CAN_PLAYER_USE_PRIVATE_CHAT,
        PLAYERHOOK_ON_UPDATE
    }) { }

    void OnPlayerLogin(Player* player) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled))
            return;
        gHeartbeatTimers[player->GetGUID().GetCounter()] = 0;
        WritePresence(player);
    }

    void OnPlayerLogout(Player* player) override
    {
        gHeartbeatTimers.erase(player->GetGUID().GetCounter());
        if (gConfig.GetConfigValue<bool>(Config::Enabled))
            ClearPresence(player);
    }

    bool OnPlayerCanUseChat(Player* player, uint32 type, uint32 lang,
        std::string& msg, Player* receiver) override
    {
        if (type == CHAT_MSG_WHISPER && lang == LANG_ADDON &&
            receiver == player &&
            gConfig.GetConfigValue<bool>(Config::Enabled))
            HandleAddonMessage(player, msg);
        return true;
    }

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        if (!gConfig.GetConfigValue<bool>(Config::Enabled))
            return;
        uint32& timer = gHeartbeatTimers[player->GetGUID().GetCounter()];
        timer += diff;
        if (timer >= HeartbeatMs)
        {
            timer = 0;
            WritePresence(player);
        }
    }
};
} // namespace AccountFriends

void AddSC_mod_account_friends()
{
    new AccountFriends::AccountFriendsWorldScript();
    new AccountFriends::AccountFriendsPlayerScript();
}

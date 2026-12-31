# Account Friends — install guide

Battle.net-style account friends for Descension. One list per account,
shared across characters and both realms (tables in `acore_auth`;
Faction Free login DB `acore_login_factionfree` is separate, so the
plugin qualifies all queries `acore_auth.*`).
Presence shows character + realm. **Whisper/Invite same-realm only** —
no cross-realm grouping, no cross-realm whisper (Trey, 2026-12-29).
Vanilla character friends list is untouched.

In game: `/afriends` (or `/accountfriends`). Add by **account name**.

## 1. SQL (once, either realm's HeidiSQL session)

Run `data\sql\db-auth\base\account_friends.sql` — it targets
`acore_auth` itself (NOT `acore_login_factionfree`). Idempotent.
Expect the verify SELECT to list both tables. **Already run
2026-12-29 — skip.** Run it before any DLL/login test on a fresh
setup: a missing-table query aborts this fork's worldserver.

## 2. Faction Free - Digimon (rides the normal DLL batch)

Friends code is compiled into the world-of-digimon DLL.

1. Copy `conf\mod_account_friends.conf.dist` to KANTO
   `C:\Games\CoA Faction Free\Core\configs\modules\mod_account_friends.conf`
   and set:
   ```
   AccountFriends.RealmId = 4
   AccountFriends.RealmName = "Faction Free - Digimon"
   ```
2. Edit in `tools\Build-FactionFreeDLL.ps1` (script guardrail blocks
   Betamon): add BOTH `'mod_account_friends.cpp'` and
   `'mod_account_friends_loader.cpp'` to the `$sources` list so future
   builds stage them. Compiling the .cpp alone does not register the
   scripts: the Faction Free adapter/registration must also declare
   and call `Addmod_account_friendsScripts()` beside the digivice
   registration (and the manager CMake must list both sources), unless
   the already-staged manager-project copy does this. Verify that
   registration call exists before the first build — without it the
   DLL builds clean but friends presence/addon messages never run on
   Faction Free. Without the `$sources` edit, later friends-code
   changes would silently not rebuild.
3. `BuildDLLs.bat` → stop Faction Free (`05`) → type `INSTALL` →
   start (`04`). Same as every Digivice batch.

## 3. Main realm — Goose's Descension (standalone DLL)

Digivice code must never land on main, so main gets a friends-only DLL.

1. Place `Build-AccountFriends.bat` in the repo root and
   `Build-AccountFriends.ps1` + `adapter.cpp` + this `README.md` in
   `tools\account-friends\` (the ps1 points at
   `tools\account-friends\README.md`; do not overwrite the repo-root
   README). Script files can't be placed by Betamon — paste/copy from
   the package — then double-click the bat.
   Output: `stage\account-friends\account-friends.dll` + SHA256.
   **Do not install this DLL on Faction Free** (already in its DLL;
   double registration).
2. Copy the DLL to KANTO
   `C:\Games\CoA Server\Core\plugins\account-friends\account-friends.dll`
   (create the folder).
3. Copy `conf\mod_account_friends.conf.dist` to KANTO
   `C:\Games\CoA Server\Core\configs\modules\mod_account_friends.conf`
   and set:
   ```
   AccountFriends.RealmId = 1
   AccountFriends.RealmName = "Goose's Descension"
   ```
4. Add the plugins.lock line. The lock format is
   `name|relative/path|sha256|...` — clone an existing line's shape so
   trailing fields match this core exactly. On KANTO, PowerShell
   (realm stopped first — `.server shutdown 10` in game stops only
   main's worldserver; Database/Auth/Faction Free stay up):

   ```powershell
   $plugins = 'C:\Games\CoA Server\Core\plugins'
   $lock = "$plugins\plugins.lock"
   $hash = (Get-FileHash "$plugins\account-friends\account-friends.dll").Hash.ToLowerInvariant()
   $lines = [IO.File]::ReadAllLines($lock) | Where-Object { $_ -notmatch '^account-friends\|' }
   $template = $lines | Where-Object { $_ -match '\|' } | Select-Object -First 1
   $parts = $template -split '\|'
   $parts[0] = 'account-friends'
   $parts[1] = 'account-friends/account-friends.dll'
   $parts[2] = $hash
   $lines += ($parts -join '|')
   Copy-Item $lock "$lock.bak-before-account-friends"
   [IO.File]::WriteAllLines($lock, $lines, [Text.UTF8Encoding]::new($false))
   ```
   UTF-8 **without BOM** — a BOM makes the core reject the lock file.
5. Start main via the Manager. Check the server log for the
   account-friends plugin loading with no script errors.

## 4. Client addon (both realms, one client)

`AccountFriends` addon is in the live client AddOns and in
BuildUpdate's addon zip list, so the next BuildUpdate + push ships it
to players through the launcher. Test locally first with `/afriends`
after a client restart (new addon folders need a full relog, not
`/reload`).

## 5. Test checklist

- [ ] Main: `/afriends`, add a second account by account name.
- [ ] That account logs into Faction Free → shows online,
      character + "Faction Free - Digimon", Whisper/Invite disabled.
- [ ] That account logs into main → buttons enabled; whisper opens,
      invite works.
- [ ] Remove friend → gone after refresh; relog → list persists.
- [ ] Logout → friend shows Offline within ~90 seconds.
- [ ] Vanilla friends list still works as before.

## Notes / limits (v1)

- Adds are one-way like vanilla friends (no request/accept). Anyone
  who adds your account name can see your presence. Mutual-consent
  requests can be added later if wanted.
- Bot host accounts (`COABOTHOST*`) cannot be added.
- Cap: 100 account friends.
- If the SQL hasn't run, do NOT log in to test: the presence probe
  on login aborts the worldserver on this fork (proven 2026-12-29).
  Tables first, then DLLs.
- If a realm's conf is missing or `RealmId` is left 0, that realm
  writes no presence and Whisper/Invite stay disabled (fail closed)
  until the conf is set and the realm restarts/reloads config.

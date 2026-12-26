# mod-digivice

World of Digimon partner system for AzerothCore / Conquest of Azeroth.
Agumon pipeline test: one partner, **Faction Free realm only** for now.
Do not install on main Descension until the test is ironed out.

## Behavior

1. First login: character is granted the Original Digivice and a row is
   inserted into `mod_digivice_state` (characters DB). Never re-granted —
   deleting the item does not bring it back.
2. Right-click Original Digivice: gossip "What color do you prefer?" with
   ten colors (Original, Orange, Blue, RedOrange, Purple, Green, Gray,
   Yellow, Pink, Black). Choosing swaps it for the colored Digivice and
   immediately opens partner selection.
3. Partner selection (test roster): Agumon. Choosing stores the partner and
   summons it.
4. Right-click colored Digivice afterwards: toggles summon/dismiss.

Partner route: `Player::SummonPet(..., SUMMON_PET)` — follow, assist-attack
and pet bar out of the box; core removes it on logout/death. Level is set to
the owner's level on summon.

## Build (Manager SDK, same as Travel Permit)

1. In CoA Server Manager, on the **main CoA Server entry only** (as compiler),
   add this module from the repo/folder and **Build**.
2. When the **SQL Migrations Review** dialog appears, **Cancel** it. Manager
   maps plugin SQL to `acore_world` (main realm) — accepting it would touch
   the wrong database.
3. Take the built package from
   `C:\Games\CoA Server\.manager\plugin-store\digivice\<version>\`
   (DLL + `mod_digivice.conf.dist`).

## Install (Faction Free, manual)

1. Stop Faction Free (`05 - Stop Faction Free Realm.bat`).
2. Copy the plugin folder/DLL into `C:\Games\CoA Faction Free\Core\plugins\`
   following the same layout as the Travel Permit plugin.
3. Copy `mod_digivice.conf.dist` to
   `C:\Games\CoA Faction Free\Core\configs\modules\mod_digivice.conf`
   and confirm the entry IDs match the audited SQL IDs.
4. Add the `plugins.lock` line with the DLL's SHA256. **Write the file as
   UTF-8 without BOM** (Windows PowerShell 5.1 `Set-Content -Encoding UTF8`
   writes a BOM and the core rejects the file — use
   `[IO.File]::WriteAllLines(..., [Text.UTF8Encoding]::new($false))`).
5. Audit the placeholder IDs in `sql/01_digivice_factionfree.sql` against
   `acore_world_factionfree` / `acore_characters_factionfree`, fill in the
   real Agumon display ID after the DBC step, then apply the SQL.
6. Start Faction Free (`04 - Start Faction Free Realm.bat`) and confirm the
   log shows the digivice plugin loaded with no script errors.

## In-game test checklist

- [ ] Fresh character login: Original Digivice in bags, message shown.
- [ ] Relog: no second Digivice granted.
- [ ] Delete Digivice, relog: still not re-granted (by design).
- [ ] Right-click Original: color menu, all ten colors listed.
- [ ] Pick a color: Original gone, colored Digivice present, partner menu opens.
- [ ] Pick Agumon: partner summons beside you, follows, pet bar present.
- [ ] Attack a mob: Agumon assists.
- [ ] Right-click Digivice: Agumon dismisses. Again: re-summons.
- [ ] Logout/login: partner not auto-summoned; Digivice still summons it.
- [ ] Partner level matches character level after leveling + resummon.
- [ ] Main Descension realm: no Digivice, no changes (scope check).

## Configuration

`conf/mod_digivice.conf.dist`:

- `Digivice.Enable` (default 1)
- `Digivice.ItemEntryBase` (default 977100; colors are base+1..base+10)
- `Digivice.AgumonEntry` (default 977200)

# Manual Faction Free install

KANTO runs realm 4 from `C:\Games\CoA Faction Free`. Use only the realm's 04, 05 and 06 batch files to start, stop or restart it. Never use the imported Faction Free entry in Manager for lifecycle, update or repair operations.

## Build

Use the matching x64 CoA plugin SDK or Manager's compiler. The December 25 repair used the local SDK for server 0.261223.170 with MSVC 19.44, x64 /MD. Compare the SDK ABI fingerprint with `Core\plugins\sdk-source.json` before installing a build. Rebuild against the new SDK after an ABI change.

For Manager, build from the GitHub URL on the **main CoA Server entry only**. Cancel **SQL Migrations Review**. Manager targets the main world database. Inspect the built package's `plugin.json` and DLL listing under `C:\Games\CoA Server\.manager\plugin-store\<id>\<version>`. Take only the artifacts for manual installation.

| Plugin | DLL relative to Core\plugins | Config under Core\configs\modules |
|---|---|---|
| world-of-digimon | world-of-digimon\world-of-digimon.dll | mod_digivice.conf |
| travel-permit | travel-permit\travel-permit.dll | mod_travel_book.conf |

The Faction Free [Travel Permit source](https://github.com/Gamingwithgoose/mod-travel-permit/tree/00fb90a743fefeb18f369c34bba1d212de25cd60) has one local build change. Apply [the small patch](travel-permit.patch) to that checkout before rebuilding. A build directly from the unmodified remote omits the acknowledgement. Leave the main realm's permit alone.

## Install or update

1. Close the client. Stop Faction Free with 05. Back up both DLLs, `plugins.lock`, configs and affected world rows. The December 25 file backup is in `Backups\before-digivice-20261225-234144`.
2. Copy the two DLLs to the listed paths. On first install copy each packaged `.conf.dist` without the `.dist` suffix. Preserve existing configs on updates. Check `Digivice.Enable=1`, `Digivice.ItemEntryBase=900401`, `Digivice.AgumonEntry=977200`, `TravelBook.Enable=1`, `TravelBook.AllowInCombat=0` and `TravelBook.MaxLevel=8`.
3. Compute SHA-256 from each installed DLL with `Get-FileHash`. Replace or append exactly one line per ID, retaining other entries and order. Write UTF-8 **without BOM** using `[IO.File]::WriteAllLines($path, $lines, [Text.UTF8Encoding]::new($false))`. Windows PowerShell 5.1's UTF8 Set-Content adds a BOM.

```text
travel-permit|travel-permit/travel-permit.dll|<sha256>|0|mod_travel_book.conf|
world-of-digimon|world-of-digimon/world-of-digimon.dll|<sha256>|0|mod_digivice.conf|
```

4. In HeidiSQL on KANTO, connect to local MySQL port 3308. Explicitly run `USE acore_world_factionfree;` before world work. Install the six-zone Travel Permit SQL first if needed. Apply [mod_digivice.sql](../data/sql/db-world/base/mod_digivice.sql) last. Reapply it after any permit SQL that restores 483. It switches to `acore_characters_factionfree` for the state table and returns to the Faction Free world schema. Leave the shared login views and main databases alone.
5. Follow the [Phase 1 client packaging steps](../docs/PHASE1.md). Start with 04. Check `Core\Logs\Server.log` for both plugins ready, six destinations and the stream summary. Check `Errors.log` for 977028, 977200, 977201 and 977300–977308. Confirm the permit menu at levels 1–8 and check the icon, summon, dismissal and re-summon without a lingering cast.
6. For rollback, stop with 05, restore the DLLs and their matching lock together, restore the affected world rows from the pre-update backup and park the Digimon archive outside Data. Start with 04. Preserve character choices.

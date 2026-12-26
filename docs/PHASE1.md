# World of Digimon Phase 1 on Faction Free

## Scope and build

The 26 December 2026 deployment targets KANTO realm 4 only. The server is CoA 0.261223.170, revision 33d58812c1a1. The local x64 MSVC 19.44 build uses /MD and the matching plugin SDK. Recheck Core/plugins/sdk-source.json and rebuild on any ABI change. The patched permit DLL from 25 December is unchanged. Apply module/travel-permit.patch to its matching checkout before any future rebuild.

| Artifact | SHA-256 or ABI fingerprint |
|---|---|
| SDK ABI | f1a04d70c2af0340e7f04d2eaf20fc574f8b39b872f3bf8229be19412ac26331 |
| world-of-digimon.dll | afcf0700a3b5aaeb13d1c48e1006ff84fcd0af12540c823c5a278a8fad1ee182 |
| travel-permit.dll | 241930694d6e41815eb55d9277fb218173e15c34154a59bfcc87e09a20328110 |
| patch-ZZZZZZZ.MPQ | c9a8694dc7b1870e8bd6960416df2bc162d29cc950cdde97894c1b3039547e22 |

## What changed

- The model, display and creature IDs are 977200 and 977201. Both use Raptor family 11. The 1.572 yd Greymon mesh uses display scale 1.25. Both M2s use static texture paths and a 0xFFFF lookup sentinel with no transform tracks. Directed casts use sequences 51 and 53. The client chooses the displayed sequence.
- The plugin selects hunter pet stats while keeping the saved type SUMMON_PET. This avoids the core's cleanup of unslotted hunter pets. It tracks fainting and happiness separately in mod_digivice_care. The existing mod_digivice_state rows store the original species, color and permanent stage.
- This fork lacks petcreateinfo_spells. The plugin teaches attacks after pet loading and uses AllSpellScript for cast checks. Direct summon and tame effects, the locked DBC's main pet category, and wrapper spells use the exclusive slot. After a server update, review SummonProperties and new class wrappers.
- The owner learns 977301–977307 at selection and 977308 at evolution. Pepper Breath is restricted to Agumon. Owner attack shortcuts forward to the partner, which spends Focus. Flare Bolt 502011 and 502019 supply missile visuals 2730 and 1000151 at speed 35. Confirm appearance, autocast, class support and balance in play.
- The Faction Free database check found 11 devices on use spell 977300 with bonding 1 and flag 32, 11 icon rows, two linked models and nine new spell records. The permit remains on 93216. Reapply data/sql/db-world/base/mod_digivice.sql last after permit changes.

## Rebuild and verify

From the repo root with 64-bit Windows Python, NumPy for model validation, the matching Faction Free mpq.py and StormLib x64, use a fresh staging folder outside the game.

~~~powershell
python -B tools\check_phase1.py
python -B client\agumon\validate_agumon_m2.py
python -B client\greymon\validate_greymon_m2.py
python -B client\build_patch.py "C:\Games\CoA Faction Free\Client Patch" "C:\Tools\StormLib\x64\StormLib.dll" "D:\Games\CoA\CoA-Fresh\Data" ".\stage"
~~~

Adjust helper and DLL paths to the build machine. Keep client/phase1.py and the SQL spell records synchronized. The packer resolves six winning DBCs, skips its own archive, checks for ID collisions and compares all 22 files on readback. Close the client before installing. Preserve patch-ZZZZZZL.MPQ. Park patch-ZZZZZZZ.MPQ outside Data for normal CoA and before the enable script. Enable Faction Free first and then restore the Digimon archive. Rebuild after any client update.

## Rollback

Use 05 on KANTO to stop Faction Free. Under the Faction Free installation, Backups\before-digivice-20261226-phase1 holds both previous DLLs, their configs, sdk-source.json, plugins.lock and the world rollback SQL. Restore the matching DLLs, configs and lock together. Review rollback.sql against the p1bak_ tables before restoring the targeted rows. The first snapshot contains 12 item templates. Reapplying the migration keeps the first snapshot. Preserve both character tables. With the game closed, park the new MPQ outside Data. The old archive is under D:\Games\CoA\CoA-Fresh\Digivice-backup-20261226-phase1. Restart Faction Free with 04.

## Verification on 26 December

KANTO initialized the world in 2 minutes 42 seconds. The new startup log marked both plugins ready and loaded six enabled Travel Permit destinations. The permit configuration has a level cap of 8. Errors.log had no matches for 977028, 977200, 977201 or 977300–977308 during startup. Unrelated achievement data warnings remain.

The stream prepared 1,819 CreatureModelData, 4,841 CreatureDisplayInfo, 58 ItemDisplayInfo, 165 Item, 5,095 Spell, 58 SuperTrack, 19 QuestSuperTrack, 17 SkillLineAbility and 4 SpellShapeshiftForm rows. The server reported missing dbc_clientset copies of CreatureDisplayInfo, ItemDisplayInfo and Item and used its fallback. The local MPQ includes those tables.

Local validation passed 2,923 Agumon and 3,441 Greymon checks. Two MPQ builds produced the same SHA-256. The original Black Digivice cache record still referenced 93216. Only the Faction Free itemcache.wdb was renamed with the client closed. Trey confirmed the earlier pre-Phase-1 Agumon texture and Digivice icon. [Phase 1 gameplay checks](PHASE1_TESTS.md) await Trey's report.

# Faction Free Digivice DLL · 2026-12-27

- Extended STATE with partner health, active power, experience and combat stats. Added CALL_PARTNER and DISMISS_PARTNER addon commands.
- Excluded 11 species from starter selection while preserving their evolution routes. Rejected same-stage evolutions.
- Changed follow updates to 500 ms. Set object scale to 1 on summon and level sync, and reset the standing pose on summon.
- Taught Agumon Pepper Breath and Claw, Greymon Mega Flame and Claw, and Palmon Poison Ivy on summon.

## Build and deployment

The CoA SDK requires getPowerType() for both power fields. Correcting those two calls resolved MSVC C2039. The interrupted Manager-generated x64 build resumed and linked successfully.

Installed world-of-digimon.dll and updated its SHA-256 in plugins.lock on Faction Free. The previous pair is in Backups\before-digivice-20261227-185319. Restart and in-game testing remain with Trey.

## Faction Free rebuild from 690269d

Built once using Manager’s generated CMake project and adapter with the matching Faction Free SDK. No compile errors or source edits. The generated header now supplies 687 evolution edges. ToyAgumon and Shoutmon no longer lead to Terriermon. Tokomon still does.

Installed world-of-digimon.dll (727,040 bytes) and updated only its SHA-256 entry in plugins.lock, encoded as UTF-8 without a BOM. The previous pair is in Backups\before-digivice-20261227-191530.

Installed SHA-256 is cb2e4dfe06b4039ecc26851a862121f741449ff765371c8c0839454de3ad304f.

Trey handles the MPQ build, restart and in-game testing. This rebuild made no SQL or model changes.

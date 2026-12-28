# Faction Free Digivice DLL · 2026-12-27

- Extended STATE with partner health, active power, experience and combat stats. Added CALL_PARTNER and DISMISS_PARTNER addon commands.
- Excluded 11 species from starter selection while preserving their evolution routes. Rejected same-stage evolutions.
- Changed follow updates to 500 ms. Set object scale to 1 on summon and level sync, and reset the standing pose on summon.
- Taught Agumon Pepper Breath and Claw, Greymon Mega Flame and Claw, and Palmon Poison Ivy on summon.

## Build and deployment

The CoA SDK requires getPowerType() for both power fields. Correcting those two calls resolved MSVC C2039. The interrupted Manager-generated x64 build resumed and linked successfully.

Installed world-of-digimon.dll and updated its SHA-256 in plugins.lock on Faction Free. The previous pair is in Backups\before-digivice-20261227-185319. Restart and in-game testing remain with Trey.

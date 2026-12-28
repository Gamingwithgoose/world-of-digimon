# Faction Free · Partner scale, camera and plugin · 2026-12-27

## Plugin

Built Betamon's src/mod_digivice.cpp once using the Manager-generated x64 project with the SDK fingerprint matched to Faction Free. No compiler fixes were necessary. The kill hook awards partner experience and refreshes the addon state. Follow waits until both units are out of combat and the partner has no victim. The two forced object-scale calls were removed. Level scaling still applies.

Installed world-of-digimon.dll (727,040 bytes) and updated its plugins.lock hash, UTF-8 without BOM. SHA256 `aa787f25832c0c87d89b23dc397b680f6c7760124001d619a1ddd7c4f5eb8fcd`. Previous pair under Faction Free `Backups\before-digivice-20261227-200048`. Activation awaits Trey's restart.

## Model output

[Per-model bake and camera values](ROSTER_FIT.csv) cover 414 TS and 335 CS/pack models. 468 resized, 385 adjusted vertically, 675 distinct M2/SKIN pairs changed. 74 retained their prior dimensions and placement. The model factor is relative to the incoming export. Breakdramon and Gankoomon were re-exported before normalization because extreme inverse-scale and hidden-joint transforms inflated their bounds. A converter guard suppresses extreme values before measuring. Editable glTFs stay in source units.

- The new measurement tool samples up to 13 poses each for idle and travel before floor correction. The lower tenth percentile of the lowest skinned point relative to median idle height distinguishes sustained clearance from a stride. The two exporters now share a final pass for vertices, pivots, bone translations, clip envelopes, collision and skin bounds. It retains within-clip movement, keeps death grounded and uses the movement clearance for walk/run. Idle clearance below 2% and travel below 3.5% are treated as contact or noise. Travel inherits idle in the latter case. Lift is capped at 85% of body height. These are estimates from pose data.
- TS height uses the stage reference times the source-to-reference ratio raised to 0.55. CS uses the existing field-scale calculation. Both use stage height limits and a horizontal span cap. The six external DisplayScale values stay separate from the bake to prevent double scaling. Agumon 0.70, Greymon 1.00, Patamon 0.80, Agumon X 0.80, BlackGuilmon 1.28 and Bearmon 1.35.
- Local model and addon backups are under `C:\[World of Digimon]\CoA-Fresh-Backups\scale-fit-20261227-2001`. For the two re-exported models, the first originals are under client there. The bake subfolder contains pre-normalization copies.

## Viewer

The reset previously read an undefined entry. DigiviceUI.lua now reads current.entry and falls back to the model stem or name. Reset, opening and switching select the same fit. The wheel limits expand for unusually near or far fits. Installed Data.lua contains 749 name keys and 666 numeric ID mappings, including aliases. The calculation projects the entire Stand animation box at facing 6.17 into the 316 × 331 viewport. It uses an assumed 45-degree vertical field of view, 86% framing and Agumon's calibrated (-0.875, -0.024, -1.122) as the reference. In-game framing remains for Trey to check.

21 registry labels lack a matching local model. They retain the Agumon fallback. No creature registrations were changed.

| ID | Unmatched label |
|---|---|
| 977255 | ImperialdramonDM |
| 978369 | CoredramonBlue |
| 978415 | CherubimonGood |
| 978419 | ChronomonHM |
| 979002 | MetalGreymonVirus |
| 979005 | CoredramonGreen |
| 979020 | RosemonBM |
| 979035 | GreymonBlue |
| 979048 | GuardromonGold |
| 979069 | evolution only |
| 979070 | TS Rank 9 exception |
| 979071 | Lv76 gate |
| 979081 | BelphemonSM |
| 979085 | no Champion) |
| 979086 | CherubimonBlack |
| 979091 | ChronomonDM |
| 979092 | Lv80 gate |
| 979093 | DM |
| 979095 | BlackWarGreymon |
| 979097 | AgumonBondofBravery |
| 979100 | GabumonBondofFriendship |

## Reproduction

The source measurements are in tools/roster_measurements.csv. To refresh them run `python tools/measure_roster.py REPO PACK_INDEX MODFILES DSCS_TOOLS TS_EXTRACT NEW_CSV` and replace that input CSV. Both converters apply the shared pass to profiled exports. For a fresh addon copy apply module/DigiviceUI-camera.patch in its directory once. Run `python tools/roster_fit.py PATH_TO_DATA_LUA NEW_BACKUP_DIRECTORY` to bake existing exports and regenerate the data block. Use an unused backup path. The in-place pass reads local assets without changing the MPQ manifest. Models and installed addon files stay local.

No SQL, archive build, restart or game checks performed. Trey builds the MPQ and restarts Faction Free.

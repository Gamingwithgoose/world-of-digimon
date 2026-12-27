# Convert Time Stranger models

Use self-contained, skinned GLBs from dsts-extractor 0.9.0 and 64-bit Python on PATH. The original environment used Python 3.14. Install the dependencies once.

```bat
python -m pip install numpy==2.5.2 Pillow==12.3.0
```

## Run from the repo root

```bat
ConvertDigimon.bat Gabumon
ConvertDigimon.bat "D:\Games\TimeStranger-Extract\gabumon.glb"
ConvertDigimon.bat --mass --source "D:\Games\TimeStranger-Extract"
ConvertDigimon.bat Palmon Togemon Lillymon Rosemon --overwrite --output "D:\Digimon-Preview"
```

Names use `D:\Games\TimeStranger-Extract` by default. Use `--source` to change it. Explicit paths resolve from the current directory. You can also drop a GLB onto the launcher or double-click it and enter a name, path or `all`.

**Mass mode** (`--mass` or `--all`) recursively scans for GLBs, skips any existing species folder and continues after failures. The repo-root `mass-convert.log` appends each run with `SUCCESS`, `SKIP`, `FAIL` and fallback warnings. Exit code 1 means at least one failure. Duplicate stems share one destination. Retry a failed or partial folder by naming its GLB explicitly with `--overwrite`. Mass mode rejects `--overwrite`.

## Output and animation

The GLB stem matches the `SLUG` column in `digimon-list.txt`. The converter uses the `DIGIMON` row's `NAME` capitalization for filenames and embedded names. Unlisted stems retain the first-letter fallback. Each `client\<lowercase species>\` folder receives `<Name>.m2`, `<Name>00.skin`, `<Name>.blp` and a self-contained `<Name>.gltf`. Use `--output` to change the parent folder. Keep generated assets private. Portraits, MPQs and server files are untouched.

Rig detection uses embedded `chr` IDs, joints and materials. The converter omits outlines, normalizes weights to 255 and maps forward to +X with ground at Z=0. MD20 v264 uses a type-0 `Creature\Digimon\<Name>\<Name>.blp` texture, no texture transforms, UV lookup `0xffff` and first BLP mip at byte 1172.

| Clip | WoW sequence |
|---|---|
| bn01 | Stand 0 |
| br01 | Walk 4 blended toward idle, Run 5 |
| ba01 | AttackUnarmed 16 |
| bd01 / bd02 | CombatWound 9 / Death 1 |
| bs01 | ReadySpellDirected 51 and SpellCastDirected 53 share the release pose |
| bv01 | EmoteRoar 74 |

A missing clip uses the nearest numbered take, then a related action, another available clip or finally the bind pose. Each substitution is logged. Matching attachment rigs retain the [Batch 1 gesture edits](BATCH1_PALMON_LINE.md), including the paired-vine head-back pose from `ba01` for 74 and 113. The general cast split is 60%.

## SHA-256 comparison

Reconverted with `--overwrite` into a temporary `--output` folder. Compared each generated file against its existing `client` counterpart. All 16 SHA-256 hashes matched.

| Species | M2 | SKIN | BLP | glTF |
|---|---|---|---|---|
| Palmon | Match | Match | Match | Match |
| Togemon | Match | Match | Match | Match |
| Lillymon | Match | Match | Match | Match |
| Rosemon | Match | Match | Match | Match |

## Mass conversion fixes

- **AssertionError (22 models)** — Nonuniform scale in rotated bind axes produced shear. Normalizing the matrix columns left invalid rotations. For affected keys, the converter now uses SVD to recover a proper rotation and fits positive per-axis scales. M2 cannot encode the remaining shear, so these poses are approximate.
- **KeyError (Aegiochusmon)** — The `eye_s` primitive has no `TEXCOORD_0`. Its white `COLOR_0` now supplies a solid atlas swatch. Meshes with zero normals use incident faces to repair them.
- **IndexError (Aegiomon)** — Facial joint 100 was looked up in the 100-entry body skin. Each mesh now uses its own skin palette, merged by GLB node ID to preserve the face attachment. Aegiochusmon also uses two skins.

Only the named failures were retried with `--overwrite`. Success means the converter wrote M2, SKIN, BLP and glTF. No visual or in-game checks were performed. All 24 succeeded. SHA-256 hashes of all 16 existing Palmon-line files were unchanged before and after the retry.

| Species | Result | Notes |
|---|---|---|
| Aegiochusmon | Success | Solid white eye detail and separate face skin |
| Aegiomon | Success | Separate face skin |
| Alphamon | Success |  |
| Apocalymon | Success |  |
| Bancholillymon | Success |  |
| Breakdramon | Success |  |
| Crowmon | Success |  |
| Examon | Success |  |
| Firamon | Success |  |
| Gankoomon | Success |  |
| Jesmon | Success |  |
| Lilithmon | Success |  |
| Merukimon | Success |  |
| Minotarumon | Success | Diffuse eye material, no free atlas tile |
| Pabumon | Success |  |
| Platinumsukamon | Success | Missing `bs01`, used `ba01` |
| Poyomon | Success |  |
| Shaujinmon | Success |  |
| Sirenmon | Success |  |
| Sukamon | Success | Missing `bs01`, used `ba01`. Diffuse eye material, no free atlas tile |
| Syakomon | Success |  |
| Ulforceveedramon | Success |  |
| Ultimatebrachiomon | Success |  |
| Venusmon | Success |  |

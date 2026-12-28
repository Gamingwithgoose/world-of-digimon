# Faction Free model and roster pass · 2026-12-27

## Output

414 Time Stranger and 335 pack-based outputs completed, 749 total, zero conversion failures. The latter group includes the 334 registered pack models and a separate replacement for Tsukaimon (978452). Five overlapping source names use their existing pack folders. [Per-species pack log](PACK_CONVERSION.log). The TS log and previous local files are in the model-pass-20261227-1900 backup folder. ViximonSmoke remains effect-only. Dantles is outside the roster and Penguinmon is the existing Penmon.

### Animation

- Penmon's mesh name uses chr622. Its own GLB includes chr623 animations shared with Muchomon. The previous prefix filter produced a 33 ms Stand and bind-pose fallback for every action. GeoGreymon, Gigadramon, MasterBlimpmon and Solarmon had the same failure. The TS converter now accepts clips targeting the GLB's skin joints and prefers native names when both are present.
- Both exporters use a tapered blend on both sides of idle and locomotion seams. Align quaternion signs before blending and match neighboring movement across the boundary. Previously the TS exporter replaced only the final frame, and the pack used a short one-sided blend.
- The old sequence records used 0xA0 for every action. The new records follow the local Raptor's embedded sequence flags for looping, one-shot and death actions (0x20, 0x21, 0x23). Direct lookup slots include the high animation IDs. This removes a model-side ambiguity. The data alone cannot establish what keeps an attack or walk active after a switch. Server motion state and client playback were not tested.

### Pack geometry

The previous 53-slot SKIN palettes referenced a separate global index space. The old export checks passed on the reported cases. Of 334 previous models, 197 had at least one weighted global joint index of 53 or higher, including all five reported cases. Distinct model and section indices can be valid. The data does not establish which path CoA's renderer uses, so this is a compatibility change, not proof of an in-game fix.

The pack now bakes the joint hierarchy to mesh-space motion under a neutral root. All draws use the same identity lookup and identical MD20 and SKIN slots. No weighted index can exceed 52. Conversion checks include matching slots, valid weight sums, triangles, finite transforms and visible draw batches. 174 models retain multiple sections. Large cinematic displacement was limited in 65 models. Detached outliers were collapsed toward the body in 19. This can reduce motion on some effects.

173 rigs needed motion clustering to fit the palette. The converter compares the weighted vertices' displacement under different joint transforms at sampled times. The log's cluster-rms is a per-influence estimate relative to the largest bind-pose dimension, not an absolute rendering-error bound. The highest estimates were HououmonX (0.88%), Shagaramon (0.78%) and XiangPengmon (0.70%). The source reader reported an invalid quaternion sample. Its finite-neighbor handling was retained for DiJiangmon.

| Model | Conversion result |
| --- | --- |
| Allomon | 49 weighted joints plus neutral root. No clustering. |
| Amaterasumon | 118 to 52 animated slots. Limited victory travel. Three visible batches. |
| Amphimon | 99 to 52 animated slots. Three batches. |
| AncientMermaimon | 91 to 52 animated slots. Two batches. |
| Akatorimon | 49 animated slots. Folded both wings toward the flanks because the guard pose still left them spread. |
| Candlemon | The head flame lives in separate additive effect geometry. Added a solid tapered flame weighted to the head, using the supplied fire texture for color. This approximates the effect without the original particle system. |
| Tsukaimon | Replaced the Patamon clone with the supplied pack's dedicated tsu713 geometry, skin, actions, diffuse and portrait. No hue shift. The pack credits do not establish official provenance for this particular mesh. Refreshed the editing glTF and the five shared intermediates. |
| PawnChessmon Black and White | The existing short-name images already matched pcb153 and pcw146. The addon requested long names. Re-encoded both images, mapped the two entries directly and included both short and long aliases. |

## Client and roster

- BuildMPQ.bat calls the updated client/build_patch.py. The highest active CreatureFamily.dbc was in patch-M.MPQ with 399 rows, 28 fields and a highest ID of 859. The builder inserts Digimon 860 from Raptor 11, preserves the original and refuses a collision. A DBC entry alone cannot assign a server family. DigimonPortrait formats PetLevelText for recognized partners when the server still reports Raptor. The builder now uses the configured external backup folder for previous client archives.
- Removed only ToyAgumon → Terriermon and Shoutmon → Terriermon, including reciprocal previous entries. Tokomon and all four Terriermon next forms remain. The generated plugin array has 687 edges, down from 689. Other stages were left alone. After regenerating source data run `python -B tools/prune_rookie_edges.py "path/to/DigiviceUI/Data.lua"` to reapply the rule. The generated header takes effect in a future DLL build.
- Local changes are already applied. [Client text patch](../module/client-roster.patch) captures the ignored builder and live addon deltas. For another checkout, apply the client portion from the repository root and Interface portion from the Faction Free client root using the corresponding git apply --include filters. Models and portraits stay local.

## Handoff

Trey builds the archive with the client closed. Reload the updated addons on the next launch. Check idle wrap, walk/run and stop, switching during an attack, the named pack models at different camera angles, the flame, both chess portraits, pet level label, and Terriermon routes. No MPQ, SQL, DLL build, server operation, render, screenshot or game test was performed in this pass.

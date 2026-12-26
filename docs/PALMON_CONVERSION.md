# Palmon conversion for World of Digimon

**Offline conversion passed. In-game verification is pending.** Cyber Sleuth Complete PC character 348, field guide 48 as supplied by Trey. Betamon handles integration. This pass changed no server, SQL, plugin, MPQ, installed game or extracted source file.

## Local deliverables

| File under `client/palmon/` | Bytes | Use |
|---|---:|---|
| Palmon.m2 | 791,962 | MD20 version 264 with embedded skeletal animation |
| Palmon00.skin | 46,556 | One section, one batch, one bone palette |
| Palmon.blp | 175,948 | 512 × 512 opaque DXT1 body, 10 mip levels |
| INV_Digimon_Palmon.blp | 3,916 | 64 × 64 opaque DXT1 portrait, 7 mip levels |
| Palmon.gltf | 1,432,686 | Standalone glTF 2.0 with embedded PNG, geometry, inverse bind matrices, joint weights and 10 actions |

Place the model, skin and body texture together under `Creature\Digimon\Palmon\` when packaging. M2 uses the explicit type-0 path `Creature\Digimon\Palmon\Palmon.blp`, no texture transforms and UV lookup 0xffff. The portrait is intended for `Interface\Icons\INV_Digimon_Palmon.blp`. Both BLP2 files start their first mip at byte 1172. Keep the glTF out of the game archive. This checkout ignores the entire asset folder via local `.git/info/exclude`. Keep these assets private when moving them to another checkout.

**Scale and origin.** At display scale 1, Stand starts at **1.02233 yards** tall from the ground plane to the flower tip. The sampled idle reaches 1.065 yards. The glTF uses Y up and +Z forward. The M2 uses +X forward and +Z up, mapping XYZ to ZXY, with feet at Z = 0 to packing precision. Use the posed height for sizing. The full animation bounds include the jump and extended vines.

## Import and mesh

Read from `D:\Games\CyberSleuth-Extract\DSDB\`. Verified `chr348.geom`, `chr348.skel`, `chr348.name` and all 16 animation files below. Imported a scratch copy with [Blender 4.5.9 LTS](https://download.blender.org/release/Blender4.5/) and [Pherakki's Blender-Tools-for-DSCS 0.2](https://github.com/Pherakki/Blender-Tools-for-DSCS/tree/93221225d8576895e17a94522023896e530542b8), PC mode, original vertex splits. Local compatibility edits used Blender's custom split normals API and integer NLA strip start frames. The importer operated on copies. The conversion sampled Blender pose matrices with the base action and one clip at a time. A local writer embedded the resulting tracks in glTF, then read its buffers to build M2 using the Agumon roster layout.

| Blender mesh | Vertices | Triangles | Treatment |
|---|---:|---:|---|
| MTR_line01 | 3,356 | 4,381 | Omitted the duplicate outline shell, which lacks UVs |
| chr348baseA_01 | 2,444 | 3,236 | Kept |
| chr348baseB_01 | 918 | 1,145 | Removed four unreferenced vertices |
| Imported total | 6,718 | 8,762 | 37 bones |
| glTF and M2 | 3,358 | 4,381 | 32 bones, up to three influences per vertex |

The 32 retained bones include the root hierarchy, jaw, flower, hands and both vine chains. TP01, CP01, GP01, FP01 and GRP_mesh had no weights. Vertex weights are normalized to sum to 255 and match between exports. UV V was inverted for the decoded atlas. The body uses the open-eye texture and a single two-sided opaque material. Outline shading, blink texture changes and the source ramp shaders are omitted.

### Verified source images

| DDS in `images/` | Pixels | Format | Mips | Use |
|---|---:|---|---:|---|
| chr348a01.img | 512 × 512 | DXT3 | 10 | Open-eye atlas. Preserved the opaque RGB blocks in DXT1 order |
| chr348b01.img | 512 × 512 | A8R8G8B8 | 10 | Alternate eyes |
| chr348a01s.img | 128 × 128 | A8R8G8B8 | 8 | Shading reference |
| chr348a02s.img | 128 × 128 | A8R8G8B8 | 8 | Shading reference |
| dot348.img | 32 × 32 | A1R5G5B5 | 6 | Sprite, unused |
| ui_chara_icon_1348.img | 256 × 256 | DXT5 | 9 | Visually confirmed Palmon. Corrected vertical orientation, composited on dark blue-green and reduced to 64 × 64 |

### All source animations

Durations come from the source headers, rounded to milliseconds. Rates are approximately 30 Hz except for ev025 at 512 Hz. Descriptions reflect observed motion or the chosen use. They are not official move labels.

| File | Seconds | Use or observation |
|---|---:|---|
| chr348.anim | 0.000 | Base pose |
| chr348_ba01.anim | 1.333 | Melee and head-back gesture |
| chr348_ba02.anim | 2.400 | Jump attack |
| chr348_bd01.anim | 0.933 | Hit reaction |
| chr348_bd02.anim | 1.000 | Knockdown to death pose |
| chr348_bd03.anim | 1.967 | Recovery |
| chr348_bg01.anim | 0.700 | Guard |
| chr348_bn01.anim | 1.333 | Idle |
| chr348_br01.anim | 0.800 | Native running cycle |
| chr348_bs01.anim | 2.000 | Poison Ivy wind-up and vine extension |
| chr348_bv01.anim | 1.733 | Victory gesture |
| chr348_e570.anim | 2.000 | Unused |
| chr348_ev024.anim | 9.467 | Event, unused |
| chr348_ev025.anim | 11.000 | Event, imported only |
| chr348_fe01.anim | 3.000 | Unused |
| chr348_fe02.anim | 1.733 | Unused |

## WoW sequences

| ID | Action | ms | Keys per channel | Motion |
|---:|---|---:|---:|---|
| 0 | Stand | 1,333 | 41 | bn01, closed loop |
| 1 | Death | 1,500 | 53 | bd02 knockdown and 500 ms prone hold |
| 4 | Walk | 960 | 31 | Shortened stride derived from br01, speed field 2.5 |
| 5 | Run | 480 | 43 | Retimed br01 with alternating lift and flight, speed field 7 |
| 9 | CombatWound | 933 | 45 | bd01 recoil and recovery |
| 16 | AttackUnarmed | 1,633 | 65 | ba01 with a 300 ms return to idle |
| 51 | ReadySpellDirected | 1,300 | 41 | bs01 through frame 30, then a 300 ms hold |
| 53 | SpellCastDirected | 967 | 33 | bs01 release with shortened vines, retraction and recovery |
| 74 | EmoteRoar | 1,133 | 41 | Planted feet and open-mouth head-back motion from ba01 |
| 113 | HeadBack_113 | 1,133 | 41 | Same gesture in the requested slot |

The local CoA `AnimationData.dbc` identifies 74 as EmoteRoar and 113 as EmoteSalute. Both slots carry the gesture, so a salute request will also play it. There is no dedicated roar clip or sound.

**Locomotion.** Smoothed br01 across its loop seam and retimed its 800 ms cycle to 480 ms. Walk blends 62% of the running leg motion, 35% at the center and 42% elsewhere into Stand using shortest-path normalized quaternion interpolation. It doubles the exported run period. Both cycles close on matching poses and alternate the leading foot. Walk grounds the lower foot at each key. Run retains the flight phase. Wrist corrections keep long fingers clear of the floor. Extra keys correct below-ground arcs between samples. The largest remaining midpoint dip measured in glTF is about 0.0015 yards. Both cycles are in place. WoW supplies forward travel, so speed matching needs a live check.

**Casting.** Sequence 51 ends at the first pose of 53. Sequence 53 begins the release, reaches approximately 2.568 yards forward at 333 ms and returns to Stand. The source clip finishes fully extended. Shortening the vine scales and adding a withdrawal keeps the geometry near the pet. A small positive scale hides the vines between casts without singular bone matrices. The separate `eff_bts_chr348_poisonivy.*` and `eff_com_chr348_n_attack.*` sets were confirmed and left out. The spell system controls projectile visuals, release time and movement lock. The 333 ms figure describes peak extension only.

## Offline validation

Reimport into clean Blender 4.5.9 recovered 3,358 vertices, 4,381 triangles, 32 bones, 10 actions and a 512 × 512 atlas. The binary validator reparsed both MD20 and SKIN, checked parents, indices, weights, section ranges, lookups, timestamps, positive scales, compressed quaternion lengths, bounds and material references, then skinned each packed pose against the glTF. Checked decoded body and icon orientation and reviewed pose samples offline.

```text
PASS MD20 v264 | 1 section, 1 batch | 3358 vertices 4381 triangles | 32 bone lookups | weights sum 255, max 3 influences
PASS Creature\Digimon\Palmon\Palmon.blp | type 0 | 0 transforms | UV lookup 0xffff
Stand first key floor, top -3.001135394699708e-05 1.0223304799752433
Walk left/right peak heights [0.0441 0.045 ] peak contact height 1e-05 lead reversal 0.5619
Run left/right peak heights [0.1599 0.1145] peak contact height 0.06594 lead reversal 0.8765
Reach, peak frame, timestamp 2.5676386866054917 13 333
PASS 10 sequences | 960 TRS channels | 434 poses | 1,457,372 skinned positions | 0 nonfinite values | max glTF delta 0.00057960 yd
PASS Palmon.blp 512 DXT1 10 mips 175948 bytes | offset 1172
PASS INV_Digimon_Palmon.blp 64 DXT1 7 mips 3916 bytes | offset 1172
PASS 0 failures
```

The reach line uses the zero-based index of the exported key. Foot and error measurements are in yards. No in-game test was performed.

## Checks after Betamon integrates

1. Confirm the portrait and texture, forward orientation, idle height and foot contact at the chosen display scale.
2. Walk, run, stop and turn. Check stride speed, sliding and transitions to idle.
3. Trigger melee, then cast Poison Ivy while stopped. Check 51 to 53 timing against the projectile, vine retraction and return to movement.
4. Check recoil, prone death hold, revive and resummon. Verify the head-back emote and the intentional salute mapping.


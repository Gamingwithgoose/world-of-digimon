# Batch 1 | Palmon evolution line

**Repo conversion complete.** The four Time Stranger models passed offline checks. The repo now uses Time Stranger Palmon. The installed client still uses Cyber Sleuth Palmon. This batch did not change the MPQ, DBCs, add-on, SQL, configuration, plugin or server. No in-game testing was performed.

## Files and scale

The source files are the four supplied GLBs in `D:\Games\TimeStranger-Extract\`, exported by dsts-extractor 0.9.0. Each folder below contains `Name.m2`, `Name00.skin`, `Name.blp` and `Name.gltf`. The glTF embeds the baked texture, normalized rig, skin weights and actions. Only the first three files belong in a client archive.

| Repo folder | Source and rig prefix | Source clips | Vertices | Triangles | Bones | Body texture | Idle Z range in yards |
|---|---|---:|---:|---:|---:|---:|---:|
| `client/palmon/` | palmon.glb · chr348 | 31 | 4,803 | 7,250 | 32 | 1024² | 0–1.020 |
| `client/togemon/` | togemon.glb · chr349 | 25 | 3,647 | 4,758 | 24 | 1024² | 0–2.035 |
| `client/lillymon/` | lillymon.glb · chr359 | 23 | 8,599 | 11,676 | 72 | 2048² | 0.286–2.420 |
| `client/rosemon/` | rosemon.glb · chr057 | 21 | 9,936 | 14,598 | 41 | 2048² | 0–2.082 |

Heights use the first packed Stand key at scale 1. Lillymon hovers, so her vertical body span is approximately 2.13 yards. Rosemon's source actually identifies her as **chr057**. Use the supplied filename and rig prefix when tracing this conversion.

The source GLBs were read only. The four model directories are excluded via this checkout's local `.git/info/exclude`. The private assets must stay out of public pushes. The previous Palmon files, including the portrait, are preserved locally outside the repo in `C:\Users\maver\Documents\Codex\2026-12-25\new-chat\work\batch1\before-CS-Palmon\`.

## Palmon compared with Cyber Sleuth

| Measurement | Previous CS | New TS |
|---|---:|---:|
| Vertices | 3,358 | 4,803 |
| Triangles | 4,381 | 7,250 |
| Exported bones | 32 | 32 |
| Texture | 512² | 1024² |
| Stand tip at scale 1 | 1.0223 yd | 1.0198 yd |
| Forward vine reach at peak | 2.568 yd | 2.81 yd |
| AttackUnarmed | 1,633 ms | 1,767 ms |
| CombatWound | 933 ms | 1,067 ms |
| Death including final hold | 1,500 ms | 1,600 ms |

At the current 1.15 display scale, the TS flower tip would be about 1.173 yards high, roughly 0.003 yards lower than CS. The TS model has a wider resting hand span. Its open eyes combine the source face, iris and highlights in the atlas. The existing CS mugshot `INV_Digimon_Palmon.blp` remains byte-identical. No new portraits were supplied or generated for the other stages.

Stand, Walk, Run, ReadySpellDirected and SpellCastDirected keep the prior Palmon durations. The vine peak stays 333 ms into release. This preserves the existing 1,633 ms animation timing reference. The actual projectile launch depends on how the client and server select and time the sequences.

## Signature casts

The GLB actions use numeric names. The assignments below follow the observed poses. Frame indices are zero-based on the sampled 30 Hz timeline. The release cues are visual landmarks measured from the start of sequence 53, not spell database settings.

| Partner | Requested cast | Chosen action | Ready 51 | Release 53 | Visual cue during release |
|---|---|---|---:|---:|---|
| Palmon | Poison Ivy | chr348_bs01 | 1,300 ms | 967 ms | Maximum forward extension at 333 ms |
| Togemon | Needle Spray | chr349_bs01 | 1,267 ms | 1,133 ms | Gloves open and chest comes forward around 267 ms |
| Lillymon | Flower Cannon | chr359_bs01 | 1,000 ms | 1,033 ms | Level cannon before recoil around 200 ms |
| Rosemon | Rose Spear | chr057_bs01 | 2,033 ms | 1,067 ms | Maximum spear thrust at 467 ms |

- **Poison Ivy** holds the wind-up at frame 26. The source leaves the vines extended over 13 yards. The bake limits chain stretching, retracts both vines and returns the hands to idle.
- **Needle Spray** uses the native guard, wind-up and outward arm motion. The needles themselves would need a separate spell effect.
- **Flower Cannon** retains the separate cannon skeleton and opening petals. The bake removes 92% of the cinematic rise and adjusts the shared body and cannon pitch for a forward shot. The weapon folds away during recovery.
- **Rose Spear** uses the turn and thrust from bs01. The alternate bs02 hides the weapons and carries the character over 160 yards upward. It was excluded.

The four casts include skeletal poses and attached geometry. No projectile, particles, sound, new spell ID or evolution behavior was added.

## Packed action lengths

All durations are in milliseconds. CoA uses 74 for EmoteRoar. Palmon retains 113 as a second head-back gesture for compatibility with its previous asset and the repo's existing MPQ validator. On this client 113 also maps to salute.

| Sequence | Palmon | Togemon | Lillymon | Rosemon |
|---|---:|---:|---:|---:|
| 0 Stand | 1,333 | 1,667 | 1,733 | 2,000 |
| 1 Death | 1,600 | 1,667 | 1,933 | 1,633 |
| 4 Walk | 960 | 1,100 | 1,350 | 1,350 |
| 5 Run | 480 | 625 | 800 | 800 |
| 9 CombatWound | 1,067 | 1,533 | 1,133 | 1,300 |
| 16 AttackUnarmed | 1,767 | 1,700 | 2,700 | 2,033 |
| 51 ReadySpellDirected | 1,300 | 1,267 | 1,000 | 2,033 |
| 53 SpellCastDirected | 967 | 1,133 | 1,033 | 1,067 |
| 74 EmoteRoar | 1,133 | 1,633 | 1,800 | 1,900 |
| 113 Head-back | 1,133 | — | — | — |

The source mappings are bn01 for idle, br01 for travel, bd01 for recoil, bd02 for death and ba01 for melee. Walk blends the native travel cycle toward Stand with a longer period. Palmon and Togemon use grounded footfalls. Lillymon and Rosemon use slower glides for Walk and faster airborne motion for Run. WoW supplies world movement. Death holds the terminal pose for 500 ms. Slot 74 uses Palmon's head-back attack pose and victory gestures from bv01 on the other three.

## Conversion and validation

The converter sampled the GLB skeletons and normalized their bind axes before packing MD20 v264. It retained weighted joints and their ancestors, mapped forward to WoW +X and up to +Z, and normalized byte weights to 255. Each model has one skin section and one opaque batch. The single-sided material preserves the distinct front and back surfaces of Rosemon's cape. Rosemon uses horizontal texture wrapping for negative U coordinates.

Each texture is BLP2 DXT1 with full mip levels starting at byte 1172. The type-0 path is `Creature\Digimon\Name\Name.blp`. All four files have zero texture transform tracks and UV lookup 0xffff. The bake omits duplicate outline shells, dynamic facial states and the original game's lighting shaders. Eye highlights are baked into the open-eye state for Palmon and Lillymon.

| Partner | Packed poses | Bone TRS channels | Max skinned position difference vs glTF |
|---|---:|---:|---:|
| Palmon | 406 | 960 | 0.000534 yd |
| Togemon | 420 | 648 | 0.000355 yd |
| Lillymon | 395 | 1,944 | 0.000516 yd |
| Rosemon | 461 | 1,107 | 0.000464 yd |

**Passed** across 1,682 poses and 11,458,859 vertex positions. The validator reparsed MD20 and SKIN, checked animation lookups, timestamps, finite values, quaternion lengths, positive scales, bounds, joint indices, weights, triangle ranges, texture references and BLP mip offsets. Stand, Walk and Run close at matching poses. Ready ends at the release pose and release ends at Stand. The largest sampled dip between keys was approximately 0.002 yards.

Blender 4.5.9 reopened all four self-contained glTF files with the expected meshes, textures, skeletons and action counts. Offline previews were rendered using the decoded M2 tracks and BLPs. SHA-256 comparisons verified all 16 repo copies. The existing client asset collector read all 12 runtime files byte-for-byte in memory. No archive was built. In-game stride, clipping, material appearance, spell synchronization and transitions remain unverified.


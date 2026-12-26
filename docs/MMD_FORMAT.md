# DW1 MMD format — verified against AGUM.MMD (72,012 bytes)

Spec source: Trey's `DW_Conversion.md`, `mmd_animation_retarget.py`,
`build_counterpart_mmd_assets.py` (read as documentation, not executed).
Parser written from scratch: `parse_agumon.py`. All offsets/indices below
were checked against the file; uncertain items are labeled.

## Container
- `+0x00` u32 model/TMD offset = 8
- `+0x04` u32 animation section offset = 20,468 (0x4FF4)
- Layout: `[8-byte header][TMD model][animation table + streams]`

## Model section = standard PSX TMD
- Header at +8: id `0x41`, flags 0, **nobj = 16**
- Object table: 16 × 28 bytes at +20. Each entry:
  `vert_top, n_vert, normal_top, n_normal, prim_top, n_prim, scale`
  (all u32 except scale s32 = 0). Offsets are relative to just after the
  TMD header (file offset 20). Verified: prim areas chain exactly into
  vertex areas, vertex areas into normal areas, and the last normal area
  ends exactly at the animation offset.
- Vertices/normals: s16 x,y,z + s16 pad (8 bytes). Normals are
  4096-unit fixed point. Coordinates are **object-local** (each body part
  extends along +X from its bone pivot).
- Primitives: `olen, ilen, flag, mode` bytes + packet; total size
  `4 + ilen*4`. Only two modes present:
  - `0x34` textured Gouraud triangle, 28 bytes (134 of them)
  - `0x3C` textured Gouraud quad, 36 bytes (278), topology
    (0,1,2)+(1,3,2)
  - Packet: uv0+CLUT, uv1+texture-page, uv2(+uv3), then interleaved
    normal/vertex index pairs (u16 each). All indices verified in range.
- **Totals: 16 objects, 390 vertices, 390 normals, 412 primitives,
  690 triangles.** Object sizes range 12–51 verts (object 1 = head,
  51 verts; objects 6/9 and 12/15 are mirrored arm/leg pairs by size).

## Texture (ALLTIM.TIM)
- 3,317,760 bytes = **180 slots × 18,432 bytes**, one TIM per species,
  **slot index = species ID**. Agumon = species 3 (per
  `build_counterpart_mmd_assets.py` PAIRS: ToyAgumon/ClearAgumon donor
  species 3 = AGUM) → slot 3 at byte offset 55,296.
- TIM: magic `0x10`, flags `0x8` (4bpp + CLUT). CLUT block 16×16
  (16 palettes × 16 colors) at VRAM (0,488); image block 64×128 words
  at VRAM (320,0) = **256×128 pixels, 4bpp**. TIM data is 16,672 bytes,
  padded to the 18,432 slot.
- Cross-check with primitives: every prim has texture page `0x0005`
  (VRAM x=320,y=0 ✓) and CLUT `0x7A00/0x7A40/0x7A80` = palette rows
  488/489/490 = CLUT rows 0/1/2 ✓. UVs span u 0–255, v 0–123 ✓.
- `agumon.png` (256×384) stacks the 3 used palette rows vertically;
  OBJ UVs are offset per-face into the matching row. Palette entry
  `0x0000` treated as transparent. Rendered preview confirms identity:
  yellow body, green eyes, white claws, dark red mouth.

## Skeleton / bones
- **Bone hierarchy and object→bone mapping are NOT in the MMD** — they
  live in the game executable (`SLUS_010.32`, skeleton pointer table at
  VA 0x8011CE60 per Trey's tooling). We do not have the exe in this
  workspace, so hierarchy is **unknown from these files alone**.
- **Bone count = 22**, proven by elimination: 22 is the only count in
  8–40 for which every animation stream parses exactly to its end with
  all bone references in range (max referenced bone = 21).
- Slot-0 initial pose shows clear structure: bone 1 root at (0,-100,0);
  mirrored pairs 5–8/9–12 (arms), 14–17/18–21 (legs); chain 2–4
  (spine/neck/head, inferred). Rotations are s16 in 4096 units/turn,
  applied Rz×Ry×Rx per Trey's docs.
- Preview assembly (`agumon-preview.png`) uses a guessed hierarchy —
  parts are recognizably Agumon but limb attachment is approximate.
  Do not treat preview pose as ground truth.

## Animations
- Table at animation-section start: u32 offsets relative to section
  start; count = first_offset/4 = **54 slots**, **44 nonzero**,
  **35 unique streams** (several slots alias the same stream, e.g.
  33=0, 34=1, 35=2, 36=4). Empty slots: 6, 20, 26, 29–32, 38, 39, 45.
- Stream format: u16 frame count (bit 15 = has-scale flag; never set
  in AGUM), then initial pose for bones 1..21 (rotation s16×3 +
  location s16×3 = 12 bytes/bone; 18 with scale), then a bytecode
  "momentum" program:
  - `0x0000` frame/event marker, followed by per-bone instructions
    (`0x8000 | channel-flags | bone`, divisor word, then one s16 per
    flagged channel; channels 0–2 scale, 3–5 rotation, 6–8 translation)
  - `0x1000` / `0x2000` control words (loop/timing, exact semantics
    uncertain)
  - `0x3000` texture-copy + 3 RECT words; `0x4000` sound + 1 word
- Per Trey's conversion doc: slot 0 = idle/base pose, **slot 2 = walk**,
  slots 0,1,2,3,4,27,35,36 cover idle+locomotion. Remaining slot
  semantics (attack/hit/death/care) are **not yet mapped** — frame
  counts suggest slot 37 (9f) is a short reaction and slot 5 (67f) a
  long care/evolution sequence, but that is inference, not verified.

| Slot | Frames | Bytes | | Slot | Frames | Bytes |
|---:|---:|---:|---|---:|---:|---:|
| 0 | 17 | 582 | | 27 | 21 | 1752 |
| 1 | 21 | 594 | | 28 | 21 | 1558 |
| 2 | 17 | 1252 | | 33 | =0 | |
| 3 | 21 | 1602 | | 34 | =1 | |
| 4 | 13 | 1276 | | 35 | =2 | |
| 5 | 67 | 3364 | | 36 | =4 | |
| 7 | 45 | 2296 | | 37 | 9 | 654 |
| 8 | 51 | 1712 | | 40 | 41 | 1880 |
| 9 | 25 | 992 | | 41 | 41 | 2546 |
| 10 | 51 | 1554 | | 42 | =11 | |
| 11 | 51 | 1596 | | 43 | 21 | 902 |
| 12 | 41 | 1064 | | 44 | =21 | |
| 13 | 41 | 1126 | | 46 | 25 | 1834 |
| 14 | =1 | | | 47 | 33 | 1974 |
| 15 | 37 | 1122 | | 48 | 41 | 1998 |
| 16 | 31 | 1532 | | 49 | 31 | 1416 |
| 17 | 51 | 1400 | | 50 | 35 | 1872 |
| 18 | =1 | | | 51 | 41 | 1834 |
| 19 | 21 | 1038 | | 21 | 21 | 1382 |
| 22 | 25 | 994 | | 52 | 41 | 1742 |
| 23 | 31 | 1364 | | 53 | =50 | |
| 24 | 17 | 744 | | 25 | 17 | 780 |

## MMD → WoW M2 conversion assessment
- Geometry/texture: **easy**. 690 tris, one 256×128 texture (→ BLP),
  rigid per-object parts map naturally to M2 bones with 100% weights.
- Skeleton: **the blocker**. Hierarchy + object→bone map must come from
  `SLUS_010.32` (Trey has it in DW1-PSX-Extraction) or be reconstructed
  by fitting initial poses. With the exe table this becomes mechanical.
- Animation: **medium**. Momentum bytecode must be integrated per-frame
  into bone tracks (rotation/translation velocity + divisor), then
  baked to M2 keyframes and mapped to WoW animation IDs
  (stand/walk/run/attack/wound/death). Format is fully parseable;
  semantics of control opcodes and slot→action mapping need one
  reference pass (Trey's recomp project likely already knows slot IDs).
- Scale: DW1 units ≈ centimeters-ish (root at y=-100, head object
  ~160 long); a single global scale to WoW yards will need eyeballing
  against a human model.

## Skeleton + animation semantics — VERIFIED from SLUS_010.32 (2026-12-25)
- Exe header: `PS-X EXE`, text load **0x80090800**, text size 0xA4800;
  file size = 0x800 + 0xA4800 = 675,840 ✓. VA→file offset =
  `VA - 0x80090800 + 0x800` (reconciles retarget tool constant).
- Skeleton pointer table VA **0x8011CE60**, u32 per species; 62 plausible
  pointers then 0. Species 3 (Agumon) → **0x8011C194**; next species at
  +44 bytes = 22 bones × 2 bytes.
- **Skeleton entry = 2 bytes: (u8 object index, u8 parent bone)**, 0xFF =
  none. Agumon: bone0 (—,—) root; 1 (—,0); 2 (obj0,1) torso; 3 (obj1,2)
  head; 4 (obj2,3) jaw/snout; 5 (—,2) arm root; 6/7/8 (obj4/5/6) arm chain;
  9 (—,2); 10/11/12 (obj7/8/9) other arm; 13 (obj3,1) hips; 14 (—,13);
  15/16/17 (obj10/11/12) leg; 18 (—,13); 19/20/21 (obj13/14/15) other leg.
  All 16 objects used exactly once; every parent index < child index.
  Anatomical labels inferred from assembly render, structure verified.
- Species record VA **0x8012CEB4** + species×52: name at +0 ("Agumon"),
  **bone count u32 at +20 = 22** ✓, s16 pair at +24 = (120, 250)
  (location scale / size fields, exact meaning unverified).
- Rest pose = animation slot 0 initial pose (bones 1..21; bone 0 identity).
  Assembly with real hierarchy renders a correct standing Agumon
  (`agumon-preview2.png`); guessed hierarchy superseded.
- **Momentum bytecode semantics (deduced + verified by loop closure):**
  marker word (op 0x0000) low bits = **start frame**; each instruction's
  value = **total delta** for that channel, spread evenly over
  **divisor frames**: contribution at frame f =
  `value × clamp((f − start)/divisor, 0, 1)`. Channels 3–5 rotation,
  6–8 translation. `0x10FF` = stream start, `0x2011` = end at frame 17
  (0x11) then loop markers 1, 0. `0x3001` texture-copy, `0x4003/0x400B`
  sound cues in walk.
  - Idle (slot 0): 17 frames; pose at frame 17 == frame 1 exactly
    (max rot/loc delta 0.0) — perfect loop.
  - Walk (slot 2): 17 frames; rotations loop exactly; root (bone 0)
    translation accumulates **360 units** forward over the cycle
    (locomotion; zero it for in-place cycles). Contact sheet
    `agumon-walk.png` shows alternating leg/arm swing.
  - Frame rate unverified; exports assume 30 fps (17 frames ≈ 0.53 s).
- Export: `agumon-rigged.gltf` (22 joints, rigid 100% weights, embedded
  texture, idle+walk), `agumon-skeleton.json`. PSX→glTF conversion
  C=diag(1,−1,−1). glTF structure self-validated (buffer/accessor bounds);
  not yet opened in an external viewer — visual check pending.
- M2 readiness: geometry/skeleton/animation now mechanical. Remaining:
  slot→WoW animation ID mapping beyond idle/walk, frame-rate confirmation,
  global scale vs human model, BLP conversion, M2 writer itself.

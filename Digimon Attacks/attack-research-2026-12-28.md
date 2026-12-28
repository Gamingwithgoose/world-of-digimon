# Digimon Attack Research Pass — 2026-12-28

Betamon research only. No Codex usage, no builders run, no game files changed
except this report, the roster join CSV, and the icon contact sheet placed
in this folder.

## Enum verification (the important correction)

`element_col21` in ts-digimon-attacks.csv is **not** element. Pepper Breath,
Blue Blaster, Poison Ivy, Aqua Pressure, and Wind Claw all carry value 1;
Electric Shock and Hydro Water carry 2. That column tracks a physical/magic
style split, not element.

The real element column is `col27`, values -1 and 0-10:

| col27 | Element | Icon file | Verified by |
|---|---|---|---|
| -1 | none/system | — | Attack, Guard, Escape, Cross Arts |
| 0 | Null | ui_icon_skill_000.dds | Electric Stun Blast (Null per Game8), Pretty Attack |
| 1 | Fire | ui_icon_skill_001.dds | Pepper Breath, Mega Flame, Wolkenapalm/Burst Flame/Magma Fall |
| 2 | Ice | ui_icon_skill_002.dds | Ice Wolf Claw, Ice Blast, Icicle Edge/Frozen Bullet |
| 3 | Plant | ui_icon_skill_003.dds | Poison Ivy, Crescent Leaf/Thorn Strike |
| 4 | Water | ui_icon_skill_004.dds | Aqua Pressure/Hydro Water/Ocean Wave, Marching Fishes |
| 5 | Electricity | ui_icon_skill_005.dds | Electric Shock, Thunder Fall, Nanomachine Break |
| 6 | Steel | ui_icon_skill_006.dds | Metal Cannon, Crush Blade/Thruster Metal |
| 7 | Wind | ui_icon_skill_007.dds | Air Shot, Wind Claw/Sonic Shot/Gale Storm |
| 8 | Earth | ui_icon_skill_008.dds | Darkside Quake (Earth per Game8), Comet Hammer/Awesome Quake |
| 9 | Light | ui_icon_skill_009.dds | Heaven's Knuckle, Saint Knuckle/Holy Light |
| 10 | Dark | ui_icon_skill_010.dds | Gift of Darkness, Shadow Fang/Nightmare |
| — | Recovery | ui_icon_skill_011.dds | heart icon; no col27 value, heal/support marker |

Blue Blaster is Fire (blue flame), not Ice/Water. That is correct TS data.

Target column: common skills use target 5 = single enemy, target 2 = all
enemies (Magma Fall, Ocean Wave, Awesome Quake). Signature skills
(category 3) all carry target 1, so signature AoE cannot be read from the
target column; Darkside Quake is all-enemies per Game8 despite target 1.
Signature AoE needs the effect table or an external check per signature
before spell generation. Do not guess it from target_col10.

Category column: 1 = physical common, 2 = magic/support common,
3 = signature, 4/5 = special/boss variants. Basics should come from
category 1/2 common skills and species learnsets.

## Element icons

All 12 icons already exist as DDS in Trey's supplied files
(ui_icon_skill_000.dds through ui_icon_skill_011.dds, 128x128 BC7).
Visually verified against the element table above; see
element-icons-contact-sheet.png in this folder. Icon index = col27 value,
so icon selection is mechanical: element N uses ui_icon_skill_00N.
Recovery heart (011) covers heal/support basics.

For WoW: convert each DDS to a 64x64 BLP named e.g.
INV_Digimon_Element_Fire.blp, pack via BuildMPQ, and point each generated
spell's icon at its element icon. Conversion is a binary step for Codex
only if Betamon cannot produce BLPs on the VM; Betamon to attempt first.

## Roster join

roster-attack-join.csv in this folder joins client/mpq-manifest.txt
(680 entries) to ts-species-attacks.csv by normalized name:

- 251 manifest species matched a TS species with a signature.
- 429 unmatched: mostly Cyber Sleuth pack species (980000+) with no TS
  row, plus Japanese-name variants (Biyomon/Piyomon, Gatomon/Tailmon,
  Salamon/Plotmon, Phoenixmon/Hououmon, MagnaAngemon/HolyAngemon,
  MegaKabuterimon/AtlurKabuterimon). Alias mapping is Betamon text work.
- Matched element spread: Fire 40, Null 39, Steel 31, Dark 22,
  Electricity 21, Plant 20, Wind 17, Light 16, Water 15, Ice 11,
  Earth 8, unknown 11 (signature ID missing/unnamed, incl. Ukkomon 0).
- Basics: species learn1/learn2 where present; otherwise the tier-I
  common skill of the signature's element (Agumon/Gabumon Wolkenapalm I,
  Palmon/Wormmon Crescent Leaf I, Betamon/Tentomon Nanomachine Break I,
  Gomamon Aqua Pressure I, Patamon/Hawkmon Wind Claw I). Only 1 matched
  species ended with no basic candidate.

## Spell-generation inputs ready

Per matched species: entry ID, signature ID/name, element + icon, TS
power, SP cost, basic candidate. Locked formulas from the design doc:
energy cost = SP / 2 clamped; signature rage-gated at 100%, 15-20s
refill, ~20s cooldown; AoE radius for all-enemy skills.

## Still open before generating spells

1. Signature AoE flags (effect table or external verification).
2. Alias mapping for Japanese-name species; CS pack species need
   signatures from CS data or element-common fallbacks.
3. Damage scaling formula: TS power + partner level/stage to WoW damage.
4. Icon BLP conversion route (Betamon VM first, Codex only if needed).
5. Spell ID range allocation, checked free like item/display IDs were.

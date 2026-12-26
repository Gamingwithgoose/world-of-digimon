# Faction Free architecture and repairs

The world plugin grants the Original once, swaps it for the chosen color, records the partner and toggles a combat pet with `Player::SummonPet(..., SUMMON_PET)`. The character database stores `mod_digivice_state(guid, color, partner_entry, stage)`. Zero means unchosen, colors are numbered 1–10, and stage 1 is Rookie. The permit remains a separate plugin with its own level gate and flat six-zone menu.

## IDs

The last column completes `Interface\Icons\INV_Digivice_<suffix>.blp`. Both Originals share one texture.

| Item | Display | Choice | Suffix |
|---|---|---|---|
| 900401 | 977100 | Grant | Original |
| 900402 | 977101 | Original | Original |
| 900403 | 977102 | Orange | Tai |
| 900404 | 977103 | Blue | Matt |
| 900405 | 977104 | RedOrange | Sora |
| 900406 | 977105 | Purple | Izzy |
| 900407 | 977106 | Green | Mimi |
| 900408 | 977107 | Gray | Joe |
| 900409 | 977108 | Yellow | TK |
| 900410 | 977109 | Pink | Kari |
| 900411 | 977110 | Black | Meiko |

Keep item entries 977100–977110 reserved for their existing owners. The separate `npc_text` table uses 977100 for color and 977101 for partner selection. Travel Permit uses 977028 for both item and gossip text. Agumon uses 977200 for creature, display and model.

## What broke

- **Silent permit.** KANTO logged a special-learning-format error on 977028. In `ObjectMgr::LoadItemTemplates`, spell 483 requires a second spell with trigger 6. The core cleared the runtime spell because the slot was empty. The old Faction Free WDB lacked 483 on the permit and retained it on the Black Digivice. The validator skips items absent from the base Item store. Both scripts now receive instant on-use spell 93216 with trigger 0. Each acknowledges use with `SendEquipError(EQUIP_ERR_NONE, item, nullptr)` because returning true skips the normal cast. This removes the Learning cast and releases pending uses. Taxi icons, destinations and the level cap stay unchanged.
- **Cube.** The database and client missing-file log agreed on the malformed name `CreatureDigimonAgumonAgumon.m2`. MySQL consumed the separators in the old literal. The SQL builds the path with `CONCAT_WS(CHAR(92), ...)` and supplies the missing `creature_model_info` row.
- **False failure.** This fork returns null after successfully loading a saved pet. Check the attached living pet and its entry before reporting failure. A guardian stats hook sets the pet type for Agumon so custom classes do not fall through the core's class switch.
- **Size.** Pet initialization reads native scale from `creature_template_model.DisplayScale`. Use 1.25 there and 1.0 in both DBC scale fields. The creature template has no scale column.
- **Art.** The archaeology experiment left mismatched icon and texture references. The current SQL supplies icon stems and the model path. The client package supplies the matching files. See the [asset notes](../client/agumon/M2_NOTES.md).

## Client stream

CoA loads the three SQL tables into its DBC pipeline. The model stream adds SQL names absent from the base model file. The display stream enumerates IDs in the loaded display store missing from its client reference. KANTO fell back from the absent `Data\dbc_clientset` to `Data\dbc`. ID 977200 was absent from both base files and present in both `dbc_races` files. A changed value on an existing ID need not change the row count. The model path sent from SQL must be correct even when the on-disk DBC is correct.

Keep the pilot on Faction Free until the client and gameplay checks pass. Use DW1 models with walk tracks for the later roster. Enemy variants can share animation work and use different elemental attacks. DW2 models lack the required walk tracks.

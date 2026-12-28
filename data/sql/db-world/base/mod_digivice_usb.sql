-- World of Digimon USB partner equipment: 18 items (ATK/DEF/HP x I/II/III/IV/V/MAX).
-- NOT RUN. Apply to the Faction Free world DB only, batched with the MPQ rebuild
-- (client\item-manifest.txt entries 900412-900429 / displays 977111-977128),
-- the 18 INV_USB_*.blp icons, and the plugin equip/stat logic, then one restart.
-- Design: docs\usb-equipment.md. Gates are PARTNER levels (enforced by the plugin
-- equip logic, still pending); RequiredLevel mirrors the gate for the tooltip.
-- Stat application is plugin-side; these rows carry no spell/stat of their own.
USE acore_world_factionfree;
START TRANSACTION;
INSERT INTO itemdisplayinfo_dbc(ID,InventoryIcon_1,InventoryIcon_2) VALUES
(977111,'INV_USB_ATK_I',''),
(977112,'INV_USB_ATK_II',''),
(977113,'INV_USB_ATK_III',''),
(977114,'INV_USB_ATK_IV',''),
(977115,'INV_USB_ATK_V',''),
(977116,'INV_USB_ATK_MAX',''),
(977117,'INV_USB_DEF_I',''),
(977118,'INV_USB_DEF_II',''),
(977119,'INV_USB_DEF_III',''),
(977120,'INV_USB_DEF_IV',''),
(977121,'INV_USB_DEF_V',''),
(977122,'INV_USB_DEF_MAX',''),
(977123,'INV_USB_HP_I',''),
(977124,'INV_USB_HP_II',''),
(977125,'INV_USB_HP_III',''),
(977126,'INV_USB_HP_IV',''),
(977127,'INV_USB_HP_V',''),
(977128,'INV_USB_HP_MAX','') AS incoming
ON DUPLICATE KEY UPDATE InventoryIcon_1=incoming.InventoryIcon_1,InventoryIcon_2='';

INSERT INTO `item_template`
  (`entry`, `class`, `subclass`, `name`, `displayid`, `Quality`, `Flags`,
   `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`,
   `AllowableRace`, `ItemLevel`, `RequiredLevel`, `stackable`, `bonding`,
   `description`, `spellid_1`, `spelltrigger_1`, `ScriptName`, `VerifiedBuild`)
VALUES
(900412, 15, 0, 'ATK USB I', 977111, 2, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Partner equipment. Increases partner attack by 5%. Requires partner level 1. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900413, 15, 0, 'ATK USB II', 977112, 2, 0, 1, 0, 0, 0, -1, -1, 15, 15, 1, 1, 'Partner equipment. Increases partner attack by 10%. Requires partner level 15. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900414, 15, 0, 'ATK USB III', 977113, 3, 0, 1, 0, 0, 0, -1, -1, 30, 30, 1, 1, 'Partner equipment. Increases partner attack by 15%. Requires partner level 30. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900415, 15, 0, 'ATK USB IV', 977114, 3, 0, 1, 0, 0, 0, -1, -1, 45, 45, 1, 1, 'Partner equipment. Increases partner attack by 20%. Requires partner level 45. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900416, 15, 0, 'ATK USB V', 977115, 4, 0, 1, 0, 0, 0, -1, -1, 60, 60, 1, 1, 'Partner equipment. Increases partner attack by 25%. Requires partner level 60. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900417, 15, 0, 'ATK USB MAX', 977116, 5, 0, 1, 0, 0, 0, -1, -1, 70, 70, 1, 1, 'Partner equipment. Increases partner attack by 30%. Requires partner level 70. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900418, 15, 0, 'DEF USB I', 977117, 2, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Partner equipment. Increases partner defense by 5%. Requires partner level 1. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900419, 15, 0, 'DEF USB II', 977118, 2, 0, 1, 0, 0, 0, -1, -1, 15, 15, 1, 1, 'Partner equipment. Increases partner defense by 10%. Requires partner level 15. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900420, 15, 0, 'DEF USB III', 977119, 3, 0, 1, 0, 0, 0, -1, -1, 30, 30, 1, 1, 'Partner equipment. Increases partner defense by 15%. Requires partner level 30. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900421, 15, 0, 'DEF USB IV', 977120, 3, 0, 1, 0, 0, 0, -1, -1, 45, 45, 1, 1, 'Partner equipment. Increases partner defense by 20%. Requires partner level 45. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900422, 15, 0, 'DEF USB V', 977121, 4, 0, 1, 0, 0, 0, -1, -1, 60, 60, 1, 1, 'Partner equipment. Increases partner defense by 25%. Requires partner level 60. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900423, 15, 0, 'DEF USB MAX', 977122, 5, 0, 1, 0, 0, 0, -1, -1, 70, 70, 1, 1, 'Partner equipment. Increases partner defense by 30%. Requires partner level 70. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900424, 15, 0, 'HP USB I', 977123, 2, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Partner equipment. Increases partner maximum health by 5%. Requires partner level 1. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900425, 15, 0, 'HP USB II', 977124, 2, 0, 1, 0, 0, 0, -1, -1, 15, 15, 1, 1, 'Partner equipment. Increases partner maximum health by 10%. Requires partner level 15. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900426, 15, 0, 'HP USB III', 977125, 3, 0, 1, 0, 0, 0, -1, -1, 30, 30, 1, 1, 'Partner equipment. Increases partner maximum health by 15%. Requires partner level 30. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900427, 15, 0, 'HP USB IV', 977126, 3, 0, 1, 0, 0, 0, -1, -1, 45, 45, 1, 1, 'Partner equipment. Increases partner maximum health by 20%. Requires partner level 45. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900428, 15, 0, 'HP USB V', 977127, 4, 0, 1, 0, 0, 0, -1, -1, 60, 60, 1, 1, 'Partner equipment. Increases partner maximum health by 25%. Requires partner level 60. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL),
(900429, 15, 0, 'HP USB MAX', 977128, 5, 0, 1, 0, 0, 0, -1, -1, 70, 70, 1, 1, 'Partner equipment. Increases partner maximum health by 30%. Requires partner level 70. Equip it from the Digivice Equipment tab.', 0, 0, '', NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `name` = incoming.`name`, `displayid` = incoming.`displayid`,
  `Quality` = incoming.`Quality`, `ItemLevel` = incoming.`ItemLevel`,
  `RequiredLevel` = incoming.`RequiredLevel`,
  `description` = incoming.`description`;
COMMIT;

-- Faction Free only. Apply manually after the Travel Permit base SQL.
-- Item IDs 900401..900411. Display IDs 977100..977110 are NOT item entries.
-- Agumon creature, display and model use 977200 in their respective tables.
USE `acore_world_factionfree`;

-- Back up anything we are about to replace (no-op if IDs are truly free).
CREATE TABLE IF NOT EXISTS `item_template_backup_20261225_digivice` LIKE `item_template`;
INSERT IGNORE INTO `item_template_backup_20261225_digivice`
  SELECT * FROM `item_template` WHERE `entry` BETWEEN 900401 AND 900411;

CREATE TABLE IF NOT EXISTS `creature_template_backup_20261225_digivice` LIKE `creature_template`;
INSERT IGNORE INTO `creature_template_backup_20261225_digivice`
  SELECT * FROM `creature_template` WHERE `entry` = 977200;

-- ---------------------------------------------------------------------
-- Digivice items. Spell 93216 + trigger 0 + ScriptName is the same pattern
-- as the Travel Permit: right-click sends item-use to the item script.
-- class 15 / subclass 0 = Miscellaneous, not equippable, stackable 1,
-- bonding 1 = binds on pickup.
-- ---------------------------------------------------------------------
INSERT INTO `item_template`
  (`entry`, `class`, `subclass`, `name`, `displayid`, `Quality`, `Flags`,
   `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`,
   `AllowableRace`, `ItemLevel`, `RequiredLevel`, `stackable`, `bonding`,
   `description`, `spellid_1`, `spelltrigger_1`, `ScriptName`, `VerifiedBuild`)
VALUES
(900401, 15, 0, 'Digivice', 977100, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'A strange device. Right-click to choose its color.', 93216, 0, 'item_digivice', NULL),
(900402, 15, 0, 'Digivice (Original)', 977101, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900403, 15, 0, 'Digivice (Orange)', 977102, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900404, 15, 0, 'Digivice (Blue)', 977103, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900405, 15, 0, 'Digivice (RedOrange)', 977104, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900406, 15, 0, 'Digivice (Purple)', 977105, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900407, 15, 0, 'Digivice (Green)', 977106, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900408, 15, 0, 'Digivice (Gray)', 977107, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900409, 15, 0, 'Digivice (Yellow)', 977108, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900410, 15, 0, 'Digivice (Pink)', 977109, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL),
(900411, 15, 0, 'Digivice (Black)', 977110, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 93216, 0, 'item_digivice', NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `name` = incoming.`name`, `displayid` = incoming.`displayid`,
  `description` = incoming.`description`, `spellid_1` = incoming.`spellid_1`,
  `spelltrigger_1` = incoming.`spelltrigger_1`, `ScriptName` = incoming.`ScriptName`;

-- ---------------------------------------------------------------------
-- Gossip text. IDs must match GossipTextColorId / GossipTextPartnerId in
-- src/mod_digivice.cpp.
-- ---------------------------------------------------------------------
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `Probability0`, `VerifiedBuild`)
VALUES
(977100, 'What color do you prefer?', 'What color do you prefer?', 1, NULL),
(977101, 'Choose your partner.', 'Choose your partner.', 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `text0_0` = incoming.`text0_0`, `text0_1` = incoming.`text0_1`;

-- ---------------------------------------------------------------------
-- Agumon creature. type 1 = Beast, unit_class 1 = Warrior.
-- faction 35 = friendly to all (pet faction is overridden by owner anyway).
-- speed_walk/run are multipliers. No `scale` column in this fork's
-- creature_template (verified 2026-12-25); DisplayScale below handles size.
-- ---------------------------------------------------------------------
INSERT INTO `creature_template`
  (`entry`, `name`, `subname`, `minlevel`, `maxlevel`, `exp`, `faction`,
   `npcflag`, `speed_walk`, `speed_run`, `rank`, `dmgschool`,
   `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`,
   `unit_flags`, `dynamicflags`, `family`, `type`, `type_flags`,
   `RegenHealth`, `VerifiedBuild`)
VALUES
(977200, 'Agumon', 'Partner Digimon', 1, 80, 0, 35,
 0, 1, 1.14286, 0, 0,
 1, 2000, 2000, 1,
 0, 0, 0, 1, 0,
 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `name` = incoming.`name`, `subname` = incoming.`subname`,
  `minlevel` = incoming.`minlevel`, `maxlevel` = incoming.`maxlevel`;

INSERT INTO `creature_template_model`
  (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
VALUES (977200, 0, 977200, 1.25, 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `CreatureDisplayID` = incoming.`CreatureDisplayID`,
  `DisplayScale` = incoming.`DisplayScale`;

-- =====================================================================
-- 483 is Learning and fails validation without a second, learnable spell.
-- 93216 is the instant on-use signal used by CoA's Book of Origins.
UPDATE item_template SET spellid_1=93216, spelltrigger_1=0, spellcharges_1=0,
 spellcooldown_1=0, spellcategory_1=0, spellcategorycooldown_1=0
WHERE (entry=977028 AND ScriptName='item_arcane_tome_of_displacement')
   OR (entry BETWEEN 900401 AND 900411 AND ScriptName='item_digivice');

INSERT INTO itemdisplayinfo_dbc (ID,InventoryIcon_1,InventoryIcon_2) VALUES
(977100,'INV_Digivice_Original',''),
(977101,'INV_Digivice_Original',''),
(977102,'INV_Digivice_Tai',''),
(977103,'INV_Digivice_Matt',''),
(977104,'INV_Digivice_Sora',''),
(977105,'INV_Digivice_Izzy',''),
(977106,'INV_Digivice_Mimi',''),
(977107,'INV_Digivice_Joe',''),
(977108,'INV_Digivice_TK',''),
(977109,'INV_Digivice_Kari',''),
(977110,'INV_Digivice_Meiko','') AS incoming
ON DUPLICATE KEY UPDATE InventoryIcon_1=incoming.InventoryIcon_1,InventoryIcon_2='';

-- CHAR(92) keeps every separator regardless of MySQL string escape mode.
INSERT INTO creaturemodeldata_dbc
 (ID,ModelName,ModelScale,CollisionWidth,CollisionHeight,WorldEffectScale,AttachedEffectScale)
VALUES (977200,CONCAT_WS(CHAR(92),'Creature','Digimon','Agumon','Agumon.m2'),1,0.70,0.89,1,1) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,ModelScale=1,
 CollisionWidth=0.70,CollisionHeight=0.89,WorldEffectScale=1,AttachedEffectScale=1;

INSERT INTO creaturedisplayinfo_dbc
 (ID,ModelID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1)
VALUES (977200,977200,1,255,'Agumon')
ON DUPLICATE KEY UPDATE ModelID=977200,CreatureModelScale=1,
 CreatureModelAlpha=255,TextureVariation_1='Agumon';

INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender)
VALUES (977200,0.35,1.5,2)
ON DUPLICATE KEY UPDATE BoundingRadius=0.35,CombatReach=1.5,Gender=2;

-- Character state lives in the CHARACTERS database, not world.
-- NOTE THE USE SWITCH: acore_characters_factionfree.
-- =====================================================================
USE `acore_characters_factionfree`;

CREATE TABLE IF NOT EXISTS `mod_digivice_state` (
  `guid` int unsigned NOT NULL,
  `color` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0=unchosen, else color index+1',
  `partner_entry` int unsigned NOT NULL DEFAULT 0 COMMENT 'creature_template entry, 0=none',
  `stage` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0=none, 1=Rookie',
  PRIMARY KEY (`guid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='World of Digimon per-character Digivice state';

USE `acore_world_factionfree`;

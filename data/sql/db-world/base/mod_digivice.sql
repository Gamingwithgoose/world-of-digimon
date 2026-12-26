-- World of Digimon — Digivice + Agumon partner (pipeline test)
-- FACTION FREE ONLY. Never apply to the main Descension databases.
--
-- =====================================================================
-- PLACEHOLDER IDs — AUDIT BEFORE APPLYING. Every ID below must be verified
-- free in acore_world_factionfree (and the client DBCs) before this runs:
--   items          900401 (Original grant) + 900402..900411 (ten colors) [audited free 2026-12-25; 977100 block was occupied]
--   npc_text       977100 (color menu), 977101 (partner menu)
--   Agumon         creature_template 977200
--   display ID     977200 (CreatureDisplayInfo — FILL AFTER DBC AUDIT)
--   item display   977100..977110 (ItemDisplayInfo rows whose icon is
--                  Interface\Icons\INV_Digivice_<Color>.blp; item_template
--                  has no icon column, the icon lives in that DBC row)
-- If any ID moves, update module/conf/mod_digivice.conf.dist to match
-- (Digivice.ItemEntryBase / Digivice.AgumonEntry) — no recompile needed.
-- =====================================================================

USE `acore_world_factionfree`;

-- Back up anything we are about to replace (no-op if IDs are truly free).
CREATE TABLE IF NOT EXISTS `item_template_backup_20261225_digivice` LIKE `item_template`;
INSERT IGNORE INTO `item_template_backup_20261225_digivice`
  SELECT * FROM `item_template` WHERE `entry` BETWEEN 900401 AND 900411;

CREATE TABLE IF NOT EXISTS `creature_template_backup_20261225_digivice` LIKE `creature_template`;
INSERT IGNORE INTO `creature_template_backup_20261225_digivice`
  SELECT * FROM `creature_template` WHERE `entry` = 977200;

-- ---------------------------------------------------------------------
-- Digivice items. Spell 483 + trigger 0 + ScriptName is the same pattern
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
(900401, 15, 0, 'Digivice', 977100, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'A strange device. Right-click to choose its color.', 483, 0, 'item_digivice', NULL),
(900402, 15, 0, 'Digivice (Original)', 977101, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900403, 15, 0, 'Digivice (Orange)', 977102, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900404, 15, 0, 'Digivice (Blue)', 977103, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900405, 15, 0, 'Digivice (RedOrange)', 977104, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900406, 15, 0, 'Digivice (Purple)', 977105, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900407, 15, 0, 'Digivice (Green)', 977106, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900408, 15, 0, 'Digivice (Gray)', 977107, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900409, 15, 0, 'Digivice (Yellow)', 977108, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900410, 15, 0, 'Digivice (Pink)', 977109, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL),
(900411, 15, 0, 'Digivice (Black)', 977110, 3, 0, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 483, 0, 'item_digivice', NULL)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `displayid` = VALUES(`displayid`),
  `description` = VALUES(`description`), `spellid_1` = VALUES(`spellid_1`),
  `spelltrigger_1` = VALUES(`spelltrigger_1`), `ScriptName` = VALUES(`ScriptName`);

-- ---------------------------------------------------------------------
-- Gossip text. IDs must match GossipTextColorId / GossipTextPartnerId in
-- module/src/mod_digivice.cpp.
-- ---------------------------------------------------------------------
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `Probability0`, `VerifiedBuild`)
VALUES
(977100, 'What color do you prefer?', 'What color do you prefer?', 1, NULL),
(977101, 'Choose your partner.', 'Choose your partner.', 1, NULL)
ON DUPLICATE KEY UPDATE
  `text0_0` = VALUES(`text0_0`), `text0_1` = VALUES(`text0_1`);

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
 1, NULL)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `subname` = VALUES(`subname`),
  `minlevel` = VALUES(`minlevel`), `maxlevel` = VALUES(`maxlevel`);

-- PLACEHOLDER display ID 977200: replace with the real CreatureDisplayInfo
-- ID created for the Agumon M2 during the DBC/MPQ step.
INSERT INTO `creature_template_model`
  (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
VALUES (977200, 0, 977200, 1, 1, NULL)
ON DUPLICATE KEY UPDATE
  `CreatureDisplayID` = VALUES(`CreatureDisplayID`),
  `DisplayScale` = VALUES(`DisplayScale`);

-- =====================================================================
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

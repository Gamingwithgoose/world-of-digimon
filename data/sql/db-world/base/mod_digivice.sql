USE acore_world_factionfree;
-- Reapply after Travel Permit SQL. Archive only the first pre-Phase-1 snapshot.
SET @PYROMANCER_FIREBALL_SPELL_ID := 502011;
SET @MEGA_FLAME_DONOR := 502019;
CREATE TABLE IF NOT EXISTS digivice_p1_snapshot (id INT PRIMARY KEY, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE IF NOT EXISTS p1bak_item_template LIKE item_template;
CREATE TABLE IF NOT EXISTS p1bak_itemdisplayinfo_dbc LIKE itemdisplayinfo_dbc;
CREATE TABLE IF NOT EXISTS p1bak_npc_text LIKE npc_text;
CREATE TABLE IF NOT EXISTS p1bak_creature_template LIKE creature_template;
CREATE TABLE IF NOT EXISTS p1bak_creature_template_model LIKE creature_template_model;
CREATE TABLE IF NOT EXISTS p1bak_creature_model_info LIKE creature_model_info;
CREATE TABLE IF NOT EXISTS p1bak_creaturemodeldata_dbc LIKE creaturemodeldata_dbc;
CREATE TABLE IF NOT EXISTS p1bak_creaturedisplayinfo_dbc LIKE creaturedisplayinfo_dbc;
CREATE TABLE IF NOT EXISTS p1bak_spell_dbc LIKE spell_dbc;
USE acore_characters_factionfree;
CREATE TABLE IF NOT EXISTS `mod_digivice_state` (
  `guid` int unsigned NOT NULL,
  `color` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0=unchosen, else color index+1',
  `partner_entry` int unsigned NOT NULL DEFAULT 0 COMMENT 'base species creature entry, 0=none',
  `stage` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0=none, 1=Rookie, 2=Champion',
  PRIMARY KEY (`guid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='World of Digimon per-character Digivice state';
CREATE TABLE IF NOT EXISTS mod_digivice_care (
  guid INT UNSIGNED PRIMARY KEY,
  fainted INT UNSIGNED NOT NULL DEFAULT 0,
  happiness INT UNSIGNED NOT NULL DEFAULT 166500
) ENGINE=InnoDB;
USE acore_world_factionfree;
START TRANSACTION;
INSERT INTO p1bak_item_template SELECT * FROM item_template WHERE (entry BETWEEN 900401 AND 900411 OR (entry=977028 AND ScriptName='item_arcane_tome_of_displacement')) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_itemdisplayinfo_dbc SELECT * FROM itemdisplayinfo_dbc WHERE (ID BETWEEN 977100 AND 977110) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_npc_text SELECT * FROM npc_text WHERE (ID IN (977100,977101)) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_creature_template SELECT * FROM creature_template WHERE (entry IN (977200,977201)) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_creature_template_model SELECT * FROM creature_template_model WHERE (CreatureID IN (977200,977201) AND Idx=0) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_creature_model_info SELECT * FROM creature_model_info WHERE (DisplayID IN (977200,977201)) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_creaturemodeldata_dbc SELECT * FROM creaturemodeldata_dbc WHERE (ID IN (977200,977201)) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_creaturedisplayinfo_dbc SELECT * FROM creaturedisplayinfo_dbc WHERE (ID IN (977200,977201)) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);
INSERT INTO p1bak_spell_dbc SELECT * FROM spell_dbc WHERE (ID BETWEEN 977300 AND 977308) AND NOT EXISTS (SELECT 1 FROM digivice_p1_snapshot WHERE id=1);

INSERT IGNORE INTO digivice_p1_snapshot (id) VALUES (1);
UPDATE item_template SET spellid_1=93216,spelltrigger_1=0,spellcharges_1=0,spellcooldown_1=0,
 spellcategory_1=0,spellcategorycooldown_1=0 WHERE entry=977028 AND ScriptName='item_arcane_tome_of_displacement';
INSERT INTO itemdisplayinfo_dbc(ID,InventoryIcon_1,InventoryIcon_2) VALUES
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

INSERT INTO `item_template`
  (`entry`, `class`, `subclass`, `name`, `displayid`, `Quality`, `Flags`,
   `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`,
   `AllowableRace`, `ItemLevel`, `RequiredLevel`, `stackable`, `bonding`,
   `description`, `spellid_1`, `spelltrigger_1`, `ScriptName`, `VerifiedBuild`)
VALUES
(900401, 15, 0, 'Digivice', 977100, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'A strange device. Right-click to choose its color.', 977300, 0, 'item_digivice', NULL),
(900402, 15, 0, 'Digivice (Original)', 977101, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900403, 15, 0, 'Digivice (Orange)', 977102, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900404, 15, 0, 'Digivice (Blue)', 977103, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900405, 15, 0, 'Digivice (RedOrange)', 977104, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900406, 15, 0, 'Digivice (Purple)', 977105, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900407, 15, 0, 'Digivice (Green)', 977106, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900408, 15, 0, 'Digivice (Gray)', 977107, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900409, 15, 0, 'Digivice (Yellow)', 977108, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900410, 15, 0, 'Digivice (Pink)', 977109, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL),
(900411, 15, 0, 'Digivice (Black)', 977110, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `name` = incoming.`name`, `displayid` = incoming.`displayid`,
  `Flags` = incoming.`Flags`, `bonding` = incoming.`bonding`,
  `description` = incoming.`description`, `spellid_1` = incoming.`spellid_1`,
  `spelltrigger_1` = incoming.`spelltrigger_1`, `ScriptName` = incoming.`ScriptName`;
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `Probability0`, `VerifiedBuild`)
VALUES
(977100, 'What color do you prefer?', 'What color do you prefer?', 1, NULL),
(977101, 'Choose your partner.', 'Choose your partner.', 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `text0_0` = incoming.`text0_0`, `text0_1` = incoming.`text0_1`;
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
 0, 0, 11, 1, 0,
 1, NULL),
(977201, 'Greymon', 'Partner Digimon', 1, 80, 0, 35,
 0, 1, 1.14286, 0, 0,
 1.5, 2000, 2000, 1,
 0, 0, 11, 1, 0,
 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `name` = incoming.`name`, `subname` = incoming.`subname`,
  `minlevel` = incoming.`minlevel`, `maxlevel` = incoming.`maxlevel`,
  DamageModifier = incoming.DamageModifier,
  `family` = incoming.`family`, `type` = incoming.`type`;
INSERT INTO `creature_template_model`
  (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
VALUES
(977200, 0, 977200, 1.3, 1, NULL),
(977201, 0, 977201, 2.7, 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `CreatureDisplayID` = incoming.`CreatureDisplayID`,
  `DisplayScale` = incoming.`DisplayScale`;
INSERT INTO `creature_model_info`
  (`DisplayID`, `BoundingRadius`, `CombatReach`, `Gender`, `DisplayID_Other_Gender`, `VerifiedBuild`)
VALUES
(977200, 0.45, 1.5, 2, 0, NULL),
(977201, 1.50, 3.0, 2, 0, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `BoundingRadius` = incoming.`BoundingRadius`,
  `Gender` = 2, `CombatReach` = incoming.`CombatReach`;
INSERT INTO `creaturemodeldata_dbc`
  (`ID`, `Flags`, `ModelName`, `SizeClass`, `ModelScale`, `BloodID`,
   `FootprintTextureID`, `FootprintTextureLength`, `FootprintTextureWidth`,
   `FootprintParticleScale`, `FoleyMaterialID`, `FootstepShakeSize`,
   `DeathThudShakeSize`, `SoundID`, `CollisionWidth`, `CollisionHeight`,
   `MountHeight`, `GeoBoxMinX`, `GeoBoxMinY`, `GeoBoxMinZ`,
   `GeoBoxMaxX`, `GeoBoxMaxY`, `GeoBoxMaxZ`, `WorldEffectScale`,
   `AttachedEffectScale`, `MissileCollisionRadius`, `MissileCollisionPush`,
   `MissileCollisionRaise`)
VALUES
(977200, 0, CONCAT_WS(CHAR(92), 'Creature', 'Digimon', 'Agumon', 'Agumon.m2'),
 0, 1, 3, 5, 0, 0, 0, 0, 0, 0, 0, 0.35, 0.9, 0,
 -0.488, -0.424, 0, 0.364, 0.424, 0.900, 1, 1, 0, 0, 0),
(977201, 0, CONCAT_WS(CHAR(92), 'Creature', 'Digimon', 'Greymon', 'Greymon.m2'),
 0, 1, 3, 5, 0, 0, 0, 0, 0, 0, 0, 0.70, 1.9, 0,
 -1.0, -0.85, 0, 0.75, 0.85, 1.9, 1, 1, 0, 0, 0) AS incoming
ON DUPLICATE KEY UPDATE
  `ModelName` = incoming.`ModelName`, `ModelScale` = incoming.`ModelScale`,
  `CollisionWidth` = incoming.`CollisionWidth`,
  `CollisionHeight` = incoming.`CollisionHeight`,
  `GeoBoxMinX` = incoming.`GeoBoxMinX`, `GeoBoxMinY` = incoming.`GeoBoxMinY`,
  `GeoBoxMinZ` = incoming.`GeoBoxMinZ`, `GeoBoxMaxX` = incoming.`GeoBoxMaxX`,
  `GeoBoxMaxY` = incoming.`GeoBoxMaxY`, `GeoBoxMaxZ` = incoming.`GeoBoxMaxZ`;
INSERT INTO `creaturedisplayinfo_dbc`
  (`ID`, `ModelID`, `SoundID`, `ExtendedDisplayInfoID`, `CreatureModelScale`,
   `CreatureModelAlpha`, `TextureVariation_1`, `TextureVariation_2`,
   `TextureVariation_3`, `PortraitTextureName`, `BloodLevel`, `BloodID`,
   `NPCSoundID`, `ParticleColorID`, `CreatureGeosetData`, `ObjectEffectPackageID`)
VALUES
(977200, 977200, 0, 0, 1, 255, 'Agumon', '', '', '', 0, 3, 0, 0, 0, 0),
(977201, 977201, 0, 0, 1, 255, 'Greymon', '', '', '', 0, 3, 0, 0, 0, 0) AS incoming
ON DUPLICATE KEY UPDATE
  `ModelID` = incoming.`ModelID`,
  `CreatureModelScale` = incoming.`CreatureModelScale`,
  `TextureVariation_1` = incoming.`TextureVariation_1`, `CreatureModelAlpha` = incoming.`CreatureModelAlpha`;
-- Generated from client/phase1.py. AllSpellScript handles cast policy without spell_script_names.
INSERT INTO spell_dbc (`ID`, `DispelType`, `Attributes`, `AttributesEx`, `AttributesEx2`, `Targets`, `FacingCasterFlags`, `CastingTimeIndex`, `RecoveryTime`, `InterruptFlags`, `ProcChance`, `DurationIndex`, `RangeIndex`, `Speed`, `EquippedItemClass`, `Effect_1`, `Effect_2`, `EffectDieSides_1`, `EffectRealPointsPerLevel_1`, `EffectBasePoints_1`, `ImplicitTargetA_1`, `ImplicitTargetA_2`, `EffectAura_1`, `EffectAuraPeriod_1`, `EffectTriggerSpell_1`, `EffectTriggerSpell_2`, `SpellVisualID_1`, `SpellIconID`, `Name_Lang_enUS`, `Name_Lang_Mask`, `Description_Lang_enUS`, `Description_Lang_Mask`, `StartRecoveryCategory`, `StartRecoveryTime`, `DefenseType`, `PreventionType`, `SchoolMask`, `EffectBonusMultiplier_1`) VALUES
(977300,0,0,0,0,0,0,1,0,0,101,0,1,0,-1,3,0,0,0,0,1,0,0,0,0,0,0,977300,'Summon Digimon',16712190,'Summon Digimon',16712190,0,0,0,0,1,0),
(977301,0,0,0,0,0,0,1,0,0,101,0,1,0,-1,3,0,0,0,0,1,0,0,0,0,0,0,977301,'Call Partner',16712190,'Call your partner Digimon.',16712190,133,1500,0,0,1,0),
(977302,0,0,0,0,0,0,1,0,0,101,0,1,0,-1,3,0,0,0,0,1,0,0,0,0,0,0,977302,'Dismiss Partner',16712190,'Dismiss your partner Digimon.',16712190,133,1500,0,0,1,0),
(977303,0,0,0,0,0,0,7,0,15,101,0,1,0,-1,3,0,0,0,0,1,0,0,0,0,0,3223,977303,'Revive Partner',16712190,'Revive your partner with 15% health.',16712190,133,1500,0,0,8,0),
(977304,1,0,0,1073741824,0,0,1,0,0,101,8,36,0,-1,6,0,1,2.0,24,5,0,8,3000,0,0,652,977304,'Mend Partner',16712190,'Heal your partner for $s1 every $t1 sec for $d.',16712190,133,1500,1,1,8,0),
(977305,0,402718736,131072,0,16,0,1,10000,0,101,0,7,0,-1,101,64,1,0,34999,1,5,0,0,1539,51284,11249,977305,'Feed Partner',16712190,'Feed meat to your partner to increase happiness.',16712190,0,0,0,0,1,0),
(977306,0,0,0,0,0,1,1,6000,0,101,0,5,35.0,-1,2,0,5,1.5,9,6,0,0,0,0,0,2730,977306,'Pepper Breath',16712190,'Spend 30 partner Focus to breathe a fireball for $s1 Fire damage.',16712190,133,1500,1,1,4,0),
(977307,0,327696,512,0,0,1,1,3000,0,101,0,2,0.0,-1,2,0,3,0.5,4,6,0,0,0,0,0,6762,977307,'Claw',16712190,'Spend 25 partner Focus to claw an enemy for $s1 Physical damage.',16712190,133,1500,2,2,1,1.0),
(977308,0,0,0,0,0,1,1,8000,0,101,0,5,35.0,-1,2,0,8,2.5,19,6,0,0,0,0,0,1000151,977308,'Mega Flame',16712190,'Spend 40 partner Focus to blast an enemy for $s1 Fire damage.',16712190,133,1500,1,1,4,0) AS incoming
ON DUPLICATE KEY UPDATE
  `DispelType`=incoming.`DispelType`,
  `Attributes`=incoming.`Attributes`,
  `AttributesEx`=incoming.`AttributesEx`,
  `AttributesEx2`=incoming.`AttributesEx2`,
  `Targets`=incoming.`Targets`,
  `FacingCasterFlags`=incoming.`FacingCasterFlags`,
  `CastingTimeIndex`=incoming.`CastingTimeIndex`,
  `RecoveryTime`=incoming.`RecoveryTime`,
  `InterruptFlags`=incoming.`InterruptFlags`,
  `ProcChance`=incoming.`ProcChance`,
  `DurationIndex`=incoming.`DurationIndex`,
  `RangeIndex`=incoming.`RangeIndex`,
  `Speed`=incoming.`Speed`,
  `EquippedItemClass`=incoming.`EquippedItemClass`,
  `Effect_1`=incoming.`Effect_1`,
  `Effect_2`=incoming.`Effect_2`,
  `EffectDieSides_1`=incoming.`EffectDieSides_1`,
  `EffectRealPointsPerLevel_1`=incoming.`EffectRealPointsPerLevel_1`,
  `EffectBasePoints_1`=incoming.`EffectBasePoints_1`,
  `ImplicitTargetA_1`=incoming.`ImplicitTargetA_1`,
  `ImplicitTargetA_2`=incoming.`ImplicitTargetA_2`,
  `EffectAura_1`=incoming.`EffectAura_1`,
  `EffectAuraPeriod_1`=incoming.`EffectAuraPeriod_1`,
  `EffectTriggerSpell_1`=incoming.`EffectTriggerSpell_1`,
  `EffectTriggerSpell_2`=incoming.`EffectTriggerSpell_2`,
  `SpellVisualID_1`=incoming.`SpellVisualID_1`,
  `SpellIconID`=incoming.`SpellIconID`,
  `Name_Lang_enUS`=incoming.`Name_Lang_enUS`,
  `Name_Lang_Mask`=incoming.`Name_Lang_Mask`,
  `Description_Lang_enUS`=incoming.`Description_Lang_enUS`,
  `Description_Lang_Mask`=incoming.`Description_Lang_Mask`,
  `StartRecoveryCategory`=incoming.`StartRecoveryCategory`,
  `StartRecoveryTime`=incoming.`StartRecoveryTime`,
  `DefenseType`=incoming.`DefenseType`,
  `PreventionType`=incoming.`PreventionType`,
  `SchoolMask`=incoming.`SchoolMask`,
  `EffectBonusMultiplier_1`=incoming.`EffectBonusMultiplier_1`;
COMMIT;
USE acore_world_factionfree;

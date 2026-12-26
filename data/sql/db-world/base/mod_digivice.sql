-- World of Digimon — Digivice + partner Digimon (Phase 1)
-- FACTION FREE ONLY. Never apply to the main Descension databases.
-- Pinned schemas, same as before: acore_world_factionfree for world data,
-- acore_characters_factionfree for per-character state (USE switch below).
-- Do NOT let CoA Server Manager apply this: it maps plugin SQL to the main
-- realm's acore_world. Apply manually to Faction Free only.
--
-- =====================================================================
-- ID MAP — audit every ID against acore_world_factionfree AND the client
-- DBCs before applying. 977201 / 977300-977308 verified free in repo text
-- 2026-12-26 only; that is not a DB/DBC audit.
--   items          900401 (Original grant) + 900402..900411 (ten colors)
--                  [audited free 2026-12-25; 977100 block was occupied]
--   item display   977100..977110 (ItemDisplayInfo icon rows, client MPQ)
--   npc_text       977100 (color menu), 977101 (partner menu)
--   Agumon         creature / display / model 977200
--   Greymon        creature / display / model 977201
--   spells         977300 Summon Digimon (Digivice item use)
--                  977301 Call Partner      977302 Dismiss Partner
--                  977303 Revive Partner    977304 Mend Partner
--                  977305 Feed Partner      977306 Pepper Breath (Agumon)
--                  977307 Claw              977308 Mega Flame (Greymon)
-- If any ID moves, update conf/mod_digivice.conf.dist and the SpellId enum
-- in src/mod_digivice.cpp to match.
--
-- Reconciliation note (2026-12-26): the previous working-copy SQL lagged
-- the fix-cycle rules in PHASE1_DESIGN.md (repo head c9eaa418). This file
-- now: uses custom instant use-spell 977300 instead of 483 (never 483;
-- also replaces the interim 93216 "Drink up!"), adds creature_model_info
-- + creaturemodeldata_dbc / creaturedisplayinfo_dbc stream rows with
-- CONCAT_WS(CHAR(92),...) paths, sets the Ferocity pet family, and makes
-- Digivices soulbound + indestructible. TODO-verify items are marked
-- inline; full list in PHASE1_PLUGIN_SQL.md.
-- =====================================================================

USE `acore_world_factionfree`;

-- TODO-verify: donor spell whose visual/projectile Pepper Breath and Mega
-- Flame clone (Pyromancer fireball). Exact ID is not recorded in the repo,
-- so this stays 0 = unset rather than inventing one. When known, copy its
-- SpellVisualID_1 / Speed / SpellMissileID into the 977306 + 977308 rows
-- below and the matching client Spell.dbc rows. Mirrors
-- Digivice.PyromancerFireballSpellId in conf/mod_digivice.conf.dist.
SET @PYROMANCER_FIREBALL_SPELL_ID := 0;
SET @PEPPER_BREATH_VISUAL_ID := 0; -- TODO-verify: from donor above
SET @MEGA_FLAME_VISUAL_ID := 0;    -- TODO-verify: bigger fireball visual

-- Back up anything we are about to replace (no-op if IDs are truly free).
CREATE TABLE IF NOT EXISTS `item_template_backup_20261225_digivice` LIKE `item_template`;
INSERT IGNORE INTO `item_template_backup_20261225_digivice`
  SELECT * FROM `item_template` WHERE `entry` BETWEEN 900401 AND 900411;

CREATE TABLE IF NOT EXISTS `creature_template_backup_20261225_digivice` LIKE `creature_template`;
INSERT IGNORE INTO `creature_template_backup_20261225_digivice`
  SELECT * FROM `creature_template` WHERE `entry` IN (977200, 977201);

-- TODO-verify: spell_dbc is the standard AzerothCore spell overlay table;
-- confirm the fork streams custom spells from it (vs a fork-specific spell
-- stream table) before applying. If the table does not exist, this whole
-- file must be reworked to the fork's recipe — do not apply partially.
CREATE TABLE IF NOT EXISTS `spell_dbc_backup_20261226_digivice` LIKE `spell_dbc`;
INSERT IGNORE INTO `spell_dbc_backup_20261226_digivice`
  SELECT * FROM `spell_dbc` WHERE `ID` BETWEEN 977300 AND 977308;

-- ---------------------------------------------------------------------
-- Digivice items. Use spell is the custom instant 977300 "Summon Digimon"
-- (tooltip reads "Use: Summon Digimon"), trigger 0, ScriptName routes the
-- use to the item script. Never spell 483.
-- class 15 / subclass 0 = Miscellaneous, not equippable, stackable 1,
-- bonding 1 = binds on pickup (soulbound).
-- Flags 32 = ITEM_FLAG_INDESTRUCTIBLE (cannot be destroyed by the player).
-- TODO-verify: scripted DestroyItemCount in the color swap must still work
-- with this flag, and there is no known flag/hook for non-storable
-- (bank/mail) — see PHASE1_PLUGIN_SQL.md gap note.
-- ---------------------------------------------------------------------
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
(900411, 15, 0, 'Digivice (Black)', 977110, 3, 32, 1, 0, 0, 0, -1, -1, 1, 1, 1, 1, 'Your partner Digivice. Right-click to call your partner.', 977300, 0, 'item_digivice', NULL)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `displayid` = VALUES(`displayid`),
  `Flags` = VALUES(`Flags`), `bonding` = VALUES(`bonding`),
  `description` = VALUES(`description`), `spellid_1` = VALUES(`spellid_1`),
  `spelltrigger_1` = VALUES(`spelltrigger_1`), `ScriptName` = VALUES(`ScriptName`);

-- ---------------------------------------------------------------------
-- Gossip text. IDs must match GossipTextColorId / GossipTextPartnerId in
-- src/mod_digivice.cpp.
-- ---------------------------------------------------------------------
INSERT INTO `npc_text` (`ID`, `text0_0`, `text0_1`, `Probability0`, `VerifiedBuild`)
VALUES
(977100, 'What color do you prefer?', 'What color do you prefer?', 1, NULL),
(977101, 'Choose your partner.', 'Choose your partner.', 1, NULL)
ON DUPLICATE KEY UPDATE
  `text0_0` = VALUES(`text0_0`), `text0_1` = VALUES(`text0_1`);

-- ---------------------------------------------------------------------
-- Partner creatures. type 1 = Beast, unit_class 1 = Warrior.
-- family 11 = Raptor (Ferocity in 3.3.5a; Devilsaur is 39). The family
-- drives pet stat scaling, the Ferocity talent tree, diet/happiness
-- (Feed Partner) and pet passives in core. TODO-verify in fork DB:
--   SELECT entry, name, family FROM creature_template
--   WHERE family IN (11, 39) LIMIT 10;  -- expect Raptors / Devilsaurs
-- faction 35 = friendly to all (pet faction is overridden by owner anyway).
-- speed_walk/run are multipliers. No `scale` column in this fork's
-- creature_template (verified 2026-12-25); DisplayScale below handles size.
-- Level is set to the owner's level on summon / level-up by the plugin;
-- min/max level only bound the template.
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
 0, 0, 11, 1, 0,
 1, NULL),
(977201, 'Greymon', 'Partner Digimon', 1, 80, 0, 35,
 0, 1, 1.14286, 0, 0,
 1.5, 2000, 2000, 1,
 0, 0, 11, 1, 0,
 1, NULL)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `subname` = VALUES(`subname`),
  `minlevel` = VALUES(`minlevel`), `maxlevel` = VALUES(`maxlevel`),
  `family` = VALUES(`family`), `type` = VALUES(`type`),
  `DamageModifier` = VALUES(`DamageModifier`);

-- DisplayScale (Trey, in-game 2026-12-26): Agumon 1.3 = waist-high
-- (~1.15 yd). Greymon 2.7 (~4.25 yd) confirmed good via .mod scale 2.7
-- screenshot. Tune here, never in the DBC rows (DBC scales stay 1.0).
-- Future MetalGreymon: 1.5x Greymon height (~6.4 yd).
INSERT INTO `creature_template_model`
  (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
VALUES
(977200, 0, 977200, 1.3, 1, NULL),
(977201, 0, 977201, 2.7, 1, NULL)
ON DUPLICATE KEY UPDATE
  `CreatureDisplayID` = VALUES(`CreatureDisplayID`),
  `DisplayScale` = VALUES(`DisplayScale`);

-- Required per display (fix-cycle rule). BoundingRadius/CombatReach are
-- placeholders scaled with DisplayScale — tune with the model in game.
-- TODO-verify: exact creature_model_info columns in this fork (a Gender
-- column exists in some schemas; omitted here so its default applies).
INSERT INTO `creature_model_info`
  (`DisplayID`, `BoundingRadius`, `CombatReach`, `DisplayID_Other_Gender`, `VerifiedBuild`)
VALUES
(977200, 0.45, 1.5, 0, NULL),
(977201, 1.50, 3.0, 0, NULL)
ON DUPLICATE KEY UPDATE
  `BoundingRadius` = VALUES(`BoundingRadius`),
  `CombatReach` = VALUES(`CombatReach`);

-- ---------------------------------------------------------------------
-- Model/display stream rows (server copies of CreatureModelData.dbc /
-- CreatureDisplayInfo.dbc rows; the client MPQ must carry identical rows).
-- Paths built with CONCAT_WS(CHAR(92),...) — MySQL eats backslashes.
-- TODO-verify: stream table names + column lists in this fork
-- (creaturemodeldata_dbc / creaturedisplayinfo_dbc are the standard
-- AzerothCore overlay names). Agumon values mirror the verified MPQ rows
-- (cloned PenguinPet model 2901 / display 26452, sound 0, geo box from the
-- M2 bounds); Greymon clones the Agumon row shape with placeholder
-- collision/geo box to be replaced from the Greymon M2 bounds.
-- ---------------------------------------------------------------------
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
 0, 1, 3, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0.70, 1.9, 0,
 -1.0, -0.85, 0, 0.75, 0.85, 1.9, 1, 1, 0, 0, 0)
ON DUPLICATE KEY UPDATE
  `ModelName` = VALUES(`ModelName`), `ModelScale` = VALUES(`ModelScale`),
  `CollisionWidth` = VALUES(`CollisionWidth`),
  `CollisionHeight` = VALUES(`CollisionHeight`),
  `GeoBoxMinX` = VALUES(`GeoBoxMinX`), `GeoBoxMinY` = VALUES(`GeoBoxMinY`),
  `GeoBoxMinZ` = VALUES(`GeoBoxMinZ`), `GeoBoxMaxX` = VALUES(`GeoBoxMaxX`),
  `GeoBoxMaxY` = VALUES(`GeoBoxMaxY`), `GeoBoxMaxZ` = VALUES(`GeoBoxMaxZ`);

-- Texture variations empty: each M2 hardcodes its type-0 BLP path
-- (Creature\Digimon\<Name>\<Name>.blp). CreatureModelScale stays 1.0;
-- size is DisplayScale above.
INSERT INTO `creaturedisplayinfo_dbc`
  (`ID`, `ModelID`, `SoundID`, `ExtendedDisplayInfoID`, `CreatureModelScale`,
   `CreatureModelAlpha`, `TextureVariation_1`, `TextureVariation_2`,
   `TextureVariation_3`, `PortraitTextureName`, `BloodLevel`, `BloodID`,
   `NPCSoundID`, `ParticleColorID`, `CreatureGeosetData`, `ObjectEffectPackageID`)
VALUES
(977200, 977200, 0, 0, 1, 255, '', '', '', '', 0, 3, 0, 0, 0, 0),
(977201, 977201, 0, 0, 1, 255, '', '', '', '', 0, 3, 0, 0, 0, 0)
ON DUPLICATE KEY UPDATE
  `ModelID` = VALUES(`ModelID`),
  `CreatureModelScale` = VALUES(`CreatureModelScale`),
  `CreatureModelAlpha` = VALUES(`CreatureModelAlpha`);

-- ---------------------------------------------------------------------
-- Pet-bar spells per partner entry (petcreateinfo_spells pattern, same as
-- warlock demons). Family passives/talents come from family 11 above.
-- TODO-verify: table + column names in this fork (entry, spell1..spell4
-- is the standard AzerothCore shape) and that SUMMON_PET pets pick these
-- up for non-hunter owners.
-- ---------------------------------------------------------------------
INSERT INTO `petcreateinfo_spells` (`entry`, `spell1`, `spell2`, `spell3`, `spell4`)
VALUES
(977200, 977306, 977307, 0, 0),
(977201, 977308, 977307, 0, 0)
ON DUPLICATE KEY UPDATE
  `spell1` = VALUES(`spell1`), `spell2` = VALUES(`spell2`),
  `spell3` = VALUES(`spell3`), `spell4` = VALUES(`spell4`);

-- ---------------------------------------------------------------------
-- Custom spells (spell_dbc overlay; client Spell.dbc rows in the MPQ must
-- mirror these — see PHASE1_PLUGIN_SQL.md builder additions).
-- Donor pattern: Call/Dismiss are dummy-effect spells handled by the
-- plugin (donors Call Pet 883 / Dismiss Pet 2641 for icon/visual);
-- Revive = summon-dead-pet effect (donor Revive Pet 982), Feed = feed-pet
-- effect (donor Feed Pet 6991), Mend = heal (donor Mend Pet 136, authored
-- as instant heal + cooldown until the donor duration/aura columns are
-- cloned), Pepper Breath / Mega Flame = fire school damage with the
-- Pyromancer fireball visual (donor ID TODO-verify above), Claw = melee
-- weapon damage (donor hunter-pet Claw for icon/visual).
-- Effect IDs: 3 dummy, 2 school damage, 58 weapon damage, 10 heal,
-- 101 feed pet, 109 summon dead pet. Implicit targets: 1 caster, 5 pet,
-- 6 target enemy. SchoolMask: 1 physical, 4 fire. PowerType 2 = focus
-- (pet abilities). CastingTimeIndex 1 = instant. RangeIndex 1 = melee,
-- 5 = 30 yd. TODO-verify all of these enum values + Targets flags,
-- Attributes (pet autocast), SpellIconID and SpellVisualID against the
-- donor rows in the fork's spell data before applying; NULL/0 columns
-- read as 0 for new spells, so anything not listed here is off.
-- Numbers are Phase 1 placeholders (modest, all classes): damage/heal
-- scale with caster level via EffectRealPointsPerLevel.
-- ---------------------------------------------------------------------
INSERT INTO `spell_dbc`
  (`ID`, `CastingTimeIndex`, `RecoveryTime`, `StartRecoveryCategory`,
   `StartRecoveryTime`, `PowerType`, `ManaCost`, `RangeIndex`, `Speed`,
   `Effect_1`, `EffectDieSides_1`, `EffectRealPointsPerLevel_1`,
   `EffectBasePoints_1`, `ImplicitTargetA_1`, `SpellVisualID_1`,
   `SpellIconID`, `Name_Lang_enUS`, `Description_Lang_enUS`, `SchoolMask`,
   `DefenseType`)
VALUES
-- 977300 item use: instant, dummy, tooltip "Use: Summon Digimon"
(977300, 1, 0, 133, 0, 0, 0, 1, 0, 3, 0, 0, 0, 1, 0, 0,
 'Summon Digimon', 'Summon your partner Digimon.', 1, 0),
-- 977301 Call Partner (dummy; plugin summons)
(977301, 1, 0, 133, 1500, 0, 0, 1, 0, 3, 0, 0, 0, 1, 0, 0,
 'Call Partner', 'Call your partner Digimon to your side.', 1, 0),
-- 977302 Dismiss Partner (dummy; plugin dismisses)
(977302, 1, 0, 133, 1500, 0, 0, 1, 0, 3, 0, 0, 0, 1, 0, 0,
 'Dismiss Partner', 'Dismiss your partner Digimon.', 1, 0),
-- 977303 Revive Partner (summon dead pet; cast time placeholder instant,
-- clone donor 982 cast time when audited)
(977303, 1, 0, 133, 1500, 0, 0, 1, 0, 109, 0, 0, 0, 5, 0, 0,
 'Revive Partner', 'Revive your partner Digimon.', 1, 0),
-- 977304 Mend Partner (instant heal placeholder for Mend Pet HoT clone)
(977304, 1, 10000, 133, 1500, 0, 0, 5, 0, 10, 5, 2.0, 19, 5, 0, 0,
 'Mend Partner', 'Heal your partner Digimon.', 1, 0),
-- 977305 Feed Partner (feed-pet effect; happiness via family diet.
-- TODO-verify Targets flag: donor 6991 targets a food item in the bags)
(977305, 1, 0, 133, 1500, 0, 0, 1, 0, 101, 0, 0, 0, 5, 0, 0,
 'Feed Partner', 'Feed your partner Digimon to keep it happy.', 1, 0),
-- 977306 Pepper Breath (Agumon; fire, focus cost, 6s cooldown)
(977306, 1, 6000, 133, 0, 2, 30, 5, 20, 2, 5, 1.5, 9, 6, @PEPPER_BREATH_VISUAL_ID, 0,
 'Pepper Breath', 'Spit a ball of fire at the target.', 4, 1),
-- 977307 Claw (melee weapon damage, focus cost, 3s cooldown)
(977307, 1, 3000, 133, 0, 2, 25, 1, 0, 58, 3, 0.5, 4, 6, 0, 0,
 'Claw', 'Slash the target with sharp claws.', 1, 2),
-- 977308 Mega Flame (Greymon; bigger fireball, 8s cooldown)
(977308, 1, 8000, 133, 0, 2, 40, 5, 18, 2, 8, 2.5, 19, 6, @MEGA_FLAME_VISUAL_ID, 0,
 'Mega Flame', 'Spit a huge ball of fire at the target.', 4, 1)
ON DUPLICATE KEY UPDATE
  `CastingTimeIndex` = VALUES(`CastingTimeIndex`),
  `RecoveryTime` = VALUES(`RecoveryTime`),
  `StartRecoveryCategory` = VALUES(`StartRecoveryCategory`),
  `StartRecoveryTime` = VALUES(`StartRecoveryTime`),
  `PowerType` = VALUES(`PowerType`), `ManaCost` = VALUES(`ManaCost`),
  `RangeIndex` = VALUES(`RangeIndex`), `Speed` = VALUES(`Speed`),
  `Effect_1` = VALUES(`Effect_1`),
  `EffectDieSides_1` = VALUES(`EffectDieSides_1`),
  `EffectRealPointsPerLevel_1` = VALUES(`EffectRealPointsPerLevel_1`),
  `EffectBasePoints_1` = VALUES(`EffectBasePoints_1`),
  `ImplicitTargetA_1` = VALUES(`ImplicitTargetA_1`),
  `SpellVisualID_1` = VALUES(`SpellVisualID_1`),
  `SpellIconID` = VALUES(`SpellIconID`),
  `Name_Lang_enUS` = VALUES(`Name_Lang_enUS`),
  `Description_Lang_enUS` = VALUES(`Description_Lang_enUS`),
  `SchoolMask` = VALUES(`SchoolMask`), `DefenseType` = VALUES(`DefenseType`);

-- ---------------------------------------------------------------------
-- Spell script bindings (plugin classes in src/mod_digivice.cpp).
-- INSERT IGNORE: additive, never clobbers an existing script row — the
-- main-pet block must coexist with any fork scripts on those spells.
-- TODO-verify: spell_script_names columns (spell_id, ScriptName) and the
-- main-pet summon list against CoA custom classes (extend both this list
-- and MainPetSummonSpells in the plugin together).
-- ---------------------------------------------------------------------
INSERT IGNORE INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
(977301, 'spell_digivice_call'),
(977302, 'spell_digivice_dismiss'),
(977303, 'spell_digivice_partner_care'),
(977304, 'spell_digivice_partner_care'),
(977305, 'spell_digivice_partner_care'),
(977306, 'spell_digivice_partner_attack'),
(977307, 'spell_digivice_partner_attack'),
(977308, 'spell_digivice_partner_attack'),
-- Main-pet hard block (partner out => these cannot be cast):
(883,   'spell_digivice_main_pet_block'),  -- Call Pet
(1515,  'spell_digivice_main_pet_block'),  -- Tame Beast
(688,   'spell_digivice_main_pet_block'),  -- Summon Imp
(697,   'spell_digivice_main_pet_block'),  -- Summon Voidwalker
(712,   'spell_digivice_main_pet_block'),  -- Summon Succubus
(691,   'spell_digivice_main_pet_block'),  -- Summon Felhunter
(30146, 'spell_digivice_main_pet_block'),  -- Summon Felguard
(46584, 'spell_digivice_main_pet_block'),  -- Raise Dead
(31687, 'spell_digivice_main_pet_block');  -- Summon Water Elemental

-- =====================================================================
-- Character state lives in the CHARACTERS database, not world.
-- NOTE THE USE SWITCH: acore_characters_factionfree.
-- stage: 0 = none, 1 = Rookie (Agumon), 2 = Champion (Greymon, permanent
-- evolution at level 21). partner_entry stays the base species entry.
-- =====================================================================
USE `acore_characters_factionfree`;

CREATE TABLE IF NOT EXISTS `mod_digivice_state` (
  `guid` int unsigned NOT NULL,
  `color` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0=unchosen, else color index+1',
  `partner_entry` int unsigned NOT NULL DEFAULT 0 COMMENT 'base species creature entry, 0=none',
  `stage` tinyint unsigned NOT NULL DEFAULT 0 COMMENT '0=none, 1=Rookie, 2=Champion',
  PRIMARY KEY (`guid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
  COMMENT='World of Digimon per-character Digivice state';

-- Keep the stage comment current on pre-Phase-1 installs (idempotent).
ALTER TABLE `mod_digivice_state`
  MODIFY `stage` tinyint unsigned NOT NULL DEFAULT 0
  COMMENT '0=none, 1=Rookie, 2=Champion';

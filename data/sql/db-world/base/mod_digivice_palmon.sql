-- Faction Free only. Run after mod_digivice.sql. Pet learning and gates are native plugin hooks.
-- Wrath 5176 supplies the nature missile. The plugin charges Focus once on successful cast.
USE acore_world_factionfree;
SET @POISON_IVY_CASTING_TIME_INDEX := 213;
SET @POISON_IVY_ICON_ID := 977309;
SET @POISON_IVY_VISUAL_ID := 3860;

START TRANSACTION;
INSERT INTO spellcasttimes_dbc (ID,Base,PerLevel,Minimum) VALUES
(211,800,0,800),(212,667,0,667),(@POISON_IVY_CASTING_TIME_INDEX,1633,0,1633) AS incoming
ON DUPLICATE KEY UPDATE Base=incoming.Base,PerLevel=incoming.PerLevel,Minimum=incoming.Minimum;
UPDATE spell_dbc SET CastingTimeIndex=211 WHERE ID=977306;
UPDATE spell_dbc SET CastingTimeIndex=212 WHERE ID=977308;

INSERT INTO `creature_template`
  (`entry`, `name`, `subname`, `minlevel`, `maxlevel`, `exp`, `faction`,
   `npcflag`, `speed_walk`, `speed_run`, `rank`, `dmgschool`,
   `DamageModifier`, `BaseAttackTime`, `RangeAttackTime`, `unit_class`,
   `unit_flags`, `dynamicflags`, `family`, `type`, `type_flags`,
   `RegenHealth`, `VerifiedBuild`)
VALUES
(977202, 'Palmon', 'Partner Digimon', 1, 80, 0, 35,
 0, 1, 1.14286, 0, 0,
 1, 2000, 2000, 1,
 0, 0, 11, 1, 0,
 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `name` = incoming.`name`, `subname` = incoming.`subname`,
  `family` = incoming.`family`, `type` = incoming.`type`,
  `DamageModifier` = incoming.`DamageModifier`;

INSERT INTO `creature_template_model`
  (`CreatureID`, `Idx`, `CreatureDisplayID`, `DisplayScale`, `Probability`, `VerifiedBuild`)
VALUES (977202, 0, 977202, 1.15, 1, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `CreatureDisplayID` = incoming.`CreatureDisplayID`,
  `DisplayScale` = incoming.`DisplayScale`;

INSERT INTO `creature_model_info`
  (`DisplayID`, `BoundingRadius`, `CombatReach`, `DisplayID_Other_Gender`, `VerifiedBuild`)
VALUES (977202, 0.35, 1.5, 0, NULL) AS incoming
ON DUPLICATE KEY UPDATE
  `BoundingRadius` = incoming.`BoundingRadius`,
  `CombatReach` = incoming.`CombatReach`;

-- Stream rows; paths via CONCAT_WS(CHAR(92),...) (MySQL eats backslashes).
-- Stand collision bounds read from Palmon.m2.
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
(977202, 0, CONCAT_WS(CHAR(92), 'Creature', 'Digimon', 'Palmon', 'Palmon.m2'),
 0, 1, 3, 5, 0, 0, 0, 0, 0, 0, 0, 0.35, 1.05, 0,
 -0.219442, -0.524948, 0, 0.343816, 0.512614, 1.022346, 1, 1, 0, 0, 0) AS incoming
ON DUPLICATE KEY UPDATE
  `ModelName` = incoming.`ModelName`, `ModelScale` = incoming.`ModelScale`,
  `CollisionWidth` = incoming.`CollisionWidth`,
  CollisionHeight = incoming.CollisionHeight,
  GeoBoxMinX=incoming.GeoBoxMinX, GeoBoxMinY=incoming.GeoBoxMinY, GeoBoxMinZ=incoming.GeoBoxMinZ,
  GeoBoxMaxX=incoming.GeoBoxMaxX, GeoBoxMaxY=incoming.GeoBoxMaxY, GeoBoxMaxZ=incoming.GeoBoxMaxZ;

INSERT INTO `creaturedisplayinfo_dbc`
  (`ID`, `ModelID`, `SoundID`, `ExtendedDisplayInfoID`, `CreatureModelScale`,
   `CreatureModelAlpha`, `TextureVariation_1`, `TextureVariation_2`,
   `TextureVariation_3`, `PortraitTextureName`, `BloodLevel`, `BloodID`,
   `NPCSoundID`, `ParticleColorID`, `CreatureGeosetData`, `ObjectEffectPackageID`)
VALUES (977202, 977202, 0, 0, 1, 255, 'Palmon', '', '', '', 0, 3, 0, 0, 0, 0) AS incoming
ON DUPLICATE KEY UPDATE
  TextureVariation_1 = incoming.TextureVariation_1,
  `ModelID` = incoming.`ModelID`,
  `CreatureModelScale` = incoming.`CreatureModelScale`,
  `CreatureModelAlpha` = incoming.`CreatureModelAlpha`;

INSERT INTO spell_dbc (`ID`, `DispelType`, `Attributes`, `AttributesEx`, `AttributesEx2`, `Targets`, `FacingCasterFlags`, `CastingTimeIndex`, `RecoveryTime`, `InterruptFlags`, `ProcChance`, `DurationIndex`, `RangeIndex`, `Speed`, `EquippedItemClass`, `Effect_1`, `Effect_2`, `EffectDieSides_1`, `EffectRealPointsPerLevel_1`, `EffectBasePoints_1`, `ImplicitTargetA_1`, `ImplicitTargetA_2`, `EffectAura_1`, `EffectAuraPeriod_1`, `EffectTriggerSpell_1`, `EffectTriggerSpell_2`, `SpellVisualID_1`, `SpellIconID`, `Name_Lang_enUS`, `Name_Lang_Mask`, `Description_Lang_enUS`, `Description_Lang_Mask`, `StartRecoveryCategory`, `StartRecoveryTime`, `DefenseType`, `PreventionType`, `SchoolMask`, `EffectBonusMultiplier_1`) VALUES
(977309,0,0,0,0,0,1,@POISON_IVY_CASTING_TIME_INDEX,6000,0,101,0,5,20.0,-1,2,0,5,1.5,9,6,0,0,0,0,0,@POISON_IVY_VISUAL_ID,@POISON_IVY_ICON_ID,'Poison Ivy',16712190,'Spend 30 partner Focus to lash the target with poisonous vines for $s1 Nature damage.',16712190,133,1500,1,1,8,0) AS incoming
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

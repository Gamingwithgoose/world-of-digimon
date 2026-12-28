-- LadyDevimon (979112) + Darkness Wave (981801). Faction Free world DB only.
-- Model/mugshot already converted: client\ladydevimon\ (LadyDevimon.m2/.skin/.blp, INV_Digimon_LadyDevimon.blp).
-- Run once, then BuildMPQ + BuildDLLs + restart Faction Free.
USE acore_world_factionfree;

INSERT INTO creature_template
  (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,
   `rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,
   unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES
(979112,'LadyDevimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,
 0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,subname=incoming.subname,
  minlevel=incoming.minlevel,maxlevel=incoming.maxlevel,
  DamageModifier=incoming.DamageModifier,family=incoming.family,type=incoming.type;

INSERT INTO creature_template_model
  (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979112,0,979112,1,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE CreatureDisplayID=incoming.CreatureDisplayID,
  DisplayScale=incoming.DisplayScale,Probability=1;

INSERT INTO creature_model_info
  (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979112,0.55253936,1.5,2,0,NULL) AS incoming
ON DUPLICATE KEY UPDATE BoundingRadius=incoming.BoundingRadius,
  CombatReach=incoming.CombatReach,Gender=2;

INSERT INTO creaturemodeldata_dbc
  (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,
   FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,
   FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,
   MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,
   WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,
   MissileCollisionRaise)
VALUES
(979112,0,CONCAT_WS(CHAR(92),'Creature','Digimon','LadyDevimon','LadyDevimon.m2'),
 0,1,3,5,0,0,0,0,0,0,0,0.55253936,2.5507681,0,
 -0.72995102,-1.03379345,0,0.3751277,0.80105233,2.5507681,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,ModelScale=1,
  CollisionWidth=incoming.CollisionWidth,CollisionHeight=incoming.CollisionHeight,
  GeoBoxMinX=incoming.GeoBoxMinX,GeoBoxMinY=incoming.GeoBoxMinY,
  GeoBoxMinZ=incoming.GeoBoxMinZ,GeoBoxMaxX=incoming.GeoBoxMaxX,
  GeoBoxMaxY=incoming.GeoBoxMaxY,GeoBoxMaxZ=incoming.GeoBoxMaxZ;

INSERT INTO creaturedisplayinfo_dbc
  (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,
   TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,
   BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979112,979112,0,0,1,255,'LadyDevimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=incoming.ModelID,CreatureModelScale=1,
  CreatureModelAlpha=255,TextureVariation_1=incoming.TextureVariation_1;

DELETE FROM spell_dbc WHERE ID=981801;
DELETE FROM spell_script_names WHERE spell_id=981801;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981801,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981801,'Darkness Wave',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage to the target and enemies within 5 yards.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981801,'spell_digivice_partner_attack');

-- Orphan wiring: 82 species + signature spells + Digi-Eggs. Faction Free world DB only.
-- Bounds generic by stage (M2 bounds not read); refine in polish pass.
USE acore_world_factionfree;
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979113,'Aldamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979113,0,979113,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979113,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979113,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979113,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Aldamon','Aldamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979113,979113,0,0,1,255,'Aldamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979113,TextureVariation_1='Aldamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979114,'AncientWisemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979114,0,979114,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979114,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979114,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979114,0,CONCAT_WS(CHAR(92),'Creature','Digimon','AncientWisemon','AncientWisemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979114,979114,0,0,1,255,'AncientWisemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979114,TextureVariation_1='AncientWisemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979115,'Apocalymon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,2.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979115,0,979115,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979115,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979115,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979115,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Apocalymon','Apocalymon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.5,0,-0.5,-0.5,0,0.5,0.5,3.5,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.5;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979115,979115,0,0,1,255,'Apocalymon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979115,TextureVariation_1='Apocalymon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979116,'Armageddemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,2.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979116,0,979116,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979116,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979116,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979116,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Armageddemon','Armageddemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.5,0,-0.5,-0.5,0,0.5,0.5,3.5,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.5;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979116,979116,0,0,1,255,'Armageddemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979116,TextureVariation_1='Armageddemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979117,'Arukenimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979117,0,979117,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979117,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979117,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979117,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Arukenimon','Arukenimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979117,979117,0,0,1,255,'Arukenimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979117,TextureVariation_1='Arukenimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979118,'AvengeKidmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979118,0,979118,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979118,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979118,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979118,0,CONCAT_WS(CHAR(92),'Creature','Digimon','AvengeKidmon','AvengeKidmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979118,979118,0,0,1,255,'AvengeKidmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979118,TextureVariation_1='AvengeKidmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979119,'BanchoGolemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979119,0,979119,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979119,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979119,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979119,0,CONCAT_WS(CHAR(92),'Creature','Digimon','BanchoGolemon','BanchoGolemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979119,979119,0,0,1,255,'BanchoGolemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979119,TextureVariation_1='BanchoGolemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979120,'BanchoMamemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979120,0,979120,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979120,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979120,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979120,0,CONCAT_WS(CHAR(92),'Creature','Digimon','BanchoMamemon','BanchoMamemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979120,979120,0,0,1,255,'BanchoMamemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979120,TextureVariation_1='BanchoMamemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979121,'Beowolfmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979121,0,979121,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979121,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979121,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979121,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Beowolfmon','Beowolfmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979121,979121,0,0,1,255,'Beowolfmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979121,TextureVariation_1='Beowolfmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979122,'BigMamemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979122,0,979122,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979122,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979122,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979122,0,CONCAT_WS(CHAR(92),'Creature','Digimon','BigMamemon','BigMamemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979122,979122,0,0,1,255,'BigMamemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979122,TextureVariation_1='BigMamemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979123,'BlackKingNumemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979123,0,979123,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979123,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979123,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979123,0,CONCAT_WS(CHAR(92),'Creature','Digimon','BlackKingNumemon','BlackKingNumemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979123,979123,0,0,1,255,'BlackKingNumemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979123,TextureVariation_1='BlackKingNumemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979124,'Brachiomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979124,0,979124,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979124,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979124,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979124,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Brachiomon','Brachiomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979124,979124,0,0,1,255,'Brachiomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979124,TextureVariation_1='Brachiomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979125,'Breakdramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979125,0,979125,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979125,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979125,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979125,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Breakdramon','Breakdramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979125,979125,0,0,1,255,'Breakdramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979125,TextureVariation_1='Breakdramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979126,'BurningGreymon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979126,0,979126,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979126,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979126,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979126,0,CONCAT_WS(CHAR(92),'Creature','Digimon','BurningGreymon','BurningGreymon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979126,979126,0,0,1,255,'BurningGreymon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979126,TextureVariation_1='BurningGreymon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979127,'Callismon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979127,0,979127,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979127,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979127,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979127,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Callismon','Callismon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979127,979127,0,0,1,255,'Callismon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979127,TextureVariation_1='Callismon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979128,'Calmaramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979128,0,979128,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979128,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979128,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979128,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Calmaramon','Calmaramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979128,979128,0,0,1,255,'Calmaramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979128,TextureVariation_1='Calmaramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979129,'CatchMamemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979129,0,979129,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979129,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979129,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979129,0,CONCAT_WS(CHAR(92),'Creature','Digimon','CatchMamemon','CatchMamemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979129,979129,0,0,1,255,'CatchMamemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979129,TextureVariation_1='CatchMamemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979130,'Chaosdramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979130,0,979130,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979130,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979130,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979130,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Chaosdramon','Chaosdramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979130,979130,0,0,1,255,'Chaosdramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979130,TextureVariation_1='Chaosdramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979131,'Chaosmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,2.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979131,0,979131,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979131,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979131,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979131,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Chaosmon','Chaosmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.5,0,-0.5,-0.5,0,0.5,0.5,3.5,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.5;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979131,979131,0,0,1,255,'Chaosmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979131,TextureVariation_1='Chaosmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979132,'Choromon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.6,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979132,0,979132,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979132,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979132,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979132,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Choromon','Choromon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.6,0,-0.5,-0.5,0,0.5,0.5,0.6,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.6;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979132,979132,0,0,1,255,'Choromon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979132,TextureVariation_1='Choromon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979133,'DarkSuperStarmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979133,0,979133,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979133,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979133,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979133,0,CONCAT_WS(CHAR(92),'Creature','Digimon','DarkSuperStarmon','DarkSuperStarmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979133,979133,0,0,1,255,'DarkSuperStarmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979133,TextureVariation_1='DarkSuperStarmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979134,'Datamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979134,0,979134,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979134,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979134,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979134,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Datamon','Datamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979134,979134,0,0,1,255,'Datamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979134,TextureVariation_1='Datamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979135,'Digitamamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979135,0,979135,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979135,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979135,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979135,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Digitamamon','Digitamamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979135,979135,0,0,1,255,'Digitamamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979135,TextureVariation_1='Digitamamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979136,'Digmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979136,0,979136,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979136,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979136,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979136,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Digmon','Digmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979136,979136,0,0,1,255,'Digmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979136,TextureVariation_1='Digmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979137,'Divermon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979137,0,979137,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979137,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979137,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979137,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Divermon','Divermon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979137,979137,0,0,1,255,'Divermon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979137,TextureVariation_1='Divermon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979138,'Dodomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.6,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979138,0,979138,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979138,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979138,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979138,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Dodomon','Dodomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.6,0,-0.5,-0.5,0,0.5,0.5,0.6,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.6;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979138,979138,0,0,1,255,'Dodomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979138,TextureVariation_1='Dodomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979139,'Dorimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.8,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979139,0,979139,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979139,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979139,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979139,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Dorimon','Dorimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.8,0,-0.5,-0.5,0,0.5,0.5,0.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979139,979139,0,0,1,255,'Dorimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979139,TextureVariation_1='Dorimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979140,'EmperorGreymon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,2.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979140,0,979140,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979140,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979140,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979140,0,CONCAT_WS(CHAR(92),'Creature','Digimon','EmperorGreymon','EmperorGreymon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.5,0,-0.5,-0.5,0,0.5,0.5,3.5,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.5;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979140,979140,0,0,1,255,'EmperorGreymon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979140,TextureVariation_1='EmperorGreymon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979141,'ExTyrannomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979141,0,979141,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979141,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979141,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979141,0,CONCAT_WS(CHAR(92),'Creature','Digimon','ExTyrannomon','ExTyrannomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979141,979141,0,0,1,255,'ExTyrannomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979141,TextureVariation_1='ExTyrannomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979142,'Flamedramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979142,0,979142,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979142,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979142,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979142,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Flamedramon','Flamedramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979142,979142,0,0,1,255,'Flamedramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979142,TextureVariation_1='Flamedramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979143,'Garbagemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979143,0,979143,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979143,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979143,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979143,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Garbagemon','Garbagemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979143,979143,0,0,1,255,'Garbagemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979143,TextureVariation_1='Garbagemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979144,'Gigadramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979144,0,979144,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979144,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979144,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979144,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Gigadramon','Gigadramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979144,979144,0,0,1,255,'Gigadramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979144,TextureVariation_1='Gigadramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979145,'GraceNovamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,2.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979145,0,979145,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979145,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979145,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979145,0,CONCAT_WS(CHAR(92),'Creature','Digimon','GraceNovamon','GraceNovamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.5,0,-0.5,-0.5,0,0.5,0.5,3.5,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.5;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979145,979145,0,0,1,255,'GraceNovamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979145,TextureVariation_1='GraceNovamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979146,'GreatGrizzlymon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979146,0,979146,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979146,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979146,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979146,0,CONCAT_WS(CHAR(92),'Creature','Digimon','GreatGrizzlymon','GreatGrizzlymon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979146,979146,0,0,1,255,'GreatGrizzlymon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979146,TextureVariation_1='GreatGrizzlymon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979147,'GroundLocomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979147,0,979147,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979147,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979147,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979147,0,CONCAT_WS(CHAR(92),'Creature','Digimon','GroundLocomon','GroundLocomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979147,979147,0,0,1,255,'GroundLocomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979147,TextureVariation_1='GroundLocomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979148,'Groundramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979148,0,979148,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979148,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979148,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979148,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Groundramon','Groundramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979148,979148,0,0,1,255,'Groundramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979148,TextureVariation_1='Groundramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979149,'Halsemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979149,0,979149,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979149,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979149,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979149,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Halsemon','Halsemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979149,979149,0,0,1,255,'Halsemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979149,TextureVariation_1='Halsemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979150,'Kapurimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.8,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979150,0,979150,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979150,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979150,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979150,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Kapurimon','Kapurimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.8,0,-0.5,-0.5,0,0.5,0.5,0.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979150,979150,0,0,1,255,'Kapurimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979150,TextureVariation_1='Kapurimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979151,'KendoGarurumon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979151,0,979151,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979151,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979151,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979151,0,CONCAT_WS(CHAR(92),'Creature','Digimon','KendoGarurumon','KendoGarurumon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979151,979151,0,0,1,255,'KendoGarurumon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979151,TextureVariation_1='KendoGarurumon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979152,'Kuramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.6,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979152,0,979152,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979152,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979152,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979152,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Kuramon','Kuramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.6,0,-0.5,-0.5,0,0.5,0.5,0.6,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.6;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979152,979152,0,0,1,255,'Kuramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979152,TextureVariation_1='Kuramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979153,'Leviamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979153,0,979153,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979153,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979153,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979153,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Leviamon','Leviamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979153,979153,0,0,1,255,'Leviamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979153,TextureVariation_1='Leviamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979154,'Locomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979154,0,979154,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979154,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979154,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979154,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Locomon','Locomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979154,979154,0,0,1,255,'Locomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979154,TextureVariation_1='Locomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979155,'Lotosmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979155,0,979155,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979155,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979155,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979155,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Lotosmon','Lotosmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979155,979155,0,0,1,255,'Lotosmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979155,TextureVariation_1='Lotosmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979156,'Lucemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979156,0,979156,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979156,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979156,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979156,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Lucemon','Lucemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.2,0,-0.5,-0.5,0,0.5,0.5,1.2,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.2;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979156,979156,0,0,1,255,'Lucemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979156,TextureVariation_1='Lucemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979157,'Machinedramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979157,0,979157,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979157,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979157,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979157,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Machinedramon','Machinedramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979157,979157,0,0,1,255,'Machinedramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979157,TextureVariation_1='Machinedramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979158,'MagnaGarurumon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979158,0,979158,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979158,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979158,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979158,0,CONCAT_WS(CHAR(92),'Creature','Digimon','MagnaGarurumon','MagnaGarurumon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979158,979158,0,0,1,255,'MagnaGarurumon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979158,TextureVariation_1='MagnaGarurumon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979159,'MagnaKidmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979159,0,979159,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979159,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979159,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979159,0,CONCAT_WS(CHAR(92),'Creature','Digimon','MagnaKidmon','MagnaKidmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979159,979159,0,0,1,255,'MagnaKidmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979159,TextureVariation_1='MagnaKidmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979160,'Magnamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979160,0,979160,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979160,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979160,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979160,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Magnamon','Magnamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979160,979160,0,0,1,255,'Magnamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979160,TextureVariation_1='Magnamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979161,'Mamemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979161,0,979161,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979161,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979161,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979161,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Mamemon','Mamemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979161,979161,0,0,1,255,'Mamemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979161,TextureVariation_1='Mamemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979162,'Mammothmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979162,0,979162,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979162,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979162,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979162,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Mammothmon','Mammothmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979162,979162,0,0,1,255,'Mammothmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979162,TextureVariation_1='Mammothmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979163,'MarineAngemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979163,0,979163,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979163,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979163,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979163,0,CONCAT_WS(CHAR(92),'Creature','Digimon','MarineAngemon','MarineAngemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979163,979163,0,0,1,255,'MarineAngemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979163,TextureVariation_1='MarineAngemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979164,'MasterBlimpmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979164,0,979164,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979164,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979164,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979164,0,CONCAT_WS(CHAR(92),'Creature','Digimon','MasterBlimpmon','MasterBlimpmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979164,979164,0,0,1,255,'MasterBlimpmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979164,TextureVariation_1='MasterBlimpmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979165,'Merukimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979165,0,979165,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979165,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979165,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979165,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Merukimon','Merukimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979165,979165,0,0,1,255,'Merukimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979165,TextureVariation_1='Merukimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979166,'Mervamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979166,0,979166,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979166,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979166,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979166,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Mervamon','Mervamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979166,979166,0,0,1,255,'Mervamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979166,TextureVariation_1='Mervamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979167,'MetalMamemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979167,0,979167,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979167,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979167,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979167,0,CONCAT_WS(CHAR(92),'Creature','Digimon','MetalMamemon','MetalMamemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979167,979167,0,0,1,255,'MetalMamemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979167,TextureVariation_1='MetalMamemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979168,'MetalTyrannomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979168,0,979168,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979168,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979168,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979168,0,CONCAT_WS(CHAR(92),'Creature','Digimon','MetalTyrannomon','MetalTyrannomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979168,979168,0,0,1,255,'MetalTyrannomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979168,TextureVariation_1='MetalTyrannomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979169,'Millenniummon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979169,0,979169,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979169,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979169,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979169,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Millenniummon','Millenniummon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979169,979169,0,0,1,255,'Millenniummon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979169,TextureVariation_1='Millenniummon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979170,'Minervamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979170,0,979170,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979170,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979170,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979170,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Minervamon','Minervamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979170,979170,0,0,1,255,'Minervamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979170,TextureVariation_1='Minervamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979171,'Mistymon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979171,0,979171,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979171,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979171,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979171,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Mistymon','Mistymon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979171,979171,0,0,1,255,'Mistymon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979171,TextureVariation_1='Mistymon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979172,'Monzaemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979172,0,979172,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979172,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979172,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979172,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Monzaemon','Monzaemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979172,979172,0,0,1,255,'Monzaemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979172,TextureVariation_1='Monzaemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979173,'Mummymon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979173,0,979173,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979173,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979173,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979173,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Mummymon','Mummymon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979173,979173,0,0,1,255,'Mummymon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979173,TextureVariation_1='Mummymon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979174,'Neptunemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979174,0,979174,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979174,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979174,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979174,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Neptunemon','Neptunemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979174,979174,0,0,1,255,'Neptunemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979174,TextureVariation_1='Neptunemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979084,'OmniShoutmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979084,0,979084,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979084,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979084,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979084,0,CONCAT_WS(CHAR(92),'Creature','Digimon','OmniShoutmon','OmniShoutmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979084,979084,0,0,1,255,'OmniShoutmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979084,TextureVariation_1='OmniShoutmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979175,'Orochimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979175,0,979175,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979175,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979175,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979175,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Orochimon','Orochimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979175,979175,0,0,1,255,'Orochimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979175,TextureVariation_1='Orochimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979176,'Pagumon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.8,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979176,0,979176,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979176,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979176,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979176,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Pagumon','Pagumon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.8,0,-0.5,-0.5,0,0.5,0.5,0.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979176,979176,0,0,1,255,'Pagumon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979176,TextureVariation_1='Pagumon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979177,'Pandamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979177,0,979177,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979177,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979177,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979177,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Pandamon','Pandamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979177,979177,0,0,1,255,'Pandamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979177,TextureVariation_1='Pandamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979178,'Parallelmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979178,0,979178,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979178,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979178,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979178,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Parallelmon','Parallelmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979178,979178,0,0,1,255,'Parallelmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979178,TextureVariation_1='Parallelmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979179,'Pharaohmon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979179,0,979179,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979179,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979179,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979179,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Pharaohmon','Pharaohmon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979179,979179,0,0,1,255,'Pharaohmon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979179,TextureVariation_1='Pharaohmon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979180,'Piximon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979180,0,979180,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979180,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979180,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979180,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Piximon','Piximon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979180,979180,0,0,1,255,'Piximon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979180,TextureVariation_1='Piximon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979181,'RustTyrannomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979181,0,979181,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979181,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979181,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979181,0,CONCAT_WS(CHAR(92),'Creature','Digimon','RustTyrannomon','RustTyrannomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979181,979181,0,0,1,255,'RustTyrannomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979181,TextureVariation_1='RustTyrannomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979182,'Shurimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979182,0,979182,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979182,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979182,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979182,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Shurimon','Shurimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979182,979182,0,0,1,255,'Shurimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979182,TextureVariation_1='Shurimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979183,'SkullBaluchimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979183,0,979183,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979183,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979183,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979183,0,CONCAT_WS(CHAR(92),'Creature','Digimon','SkullBaluchimon','SkullBaluchimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979183,979183,0,0,1,255,'SkullBaluchimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979183,TextureVariation_1='SkullBaluchimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979184,'Submarimon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979184,0,979184,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979184,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979184,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979184,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Submarimon','Submarimon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979184,979184,0,0,1,255,'Submarimon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979184,TextureVariation_1='Submarimon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979185,'Susanomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,2.0,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979185,0,979185,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979185,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979185,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979185,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Susanomon','Susanomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.5,0,-0.5,-0.5,0,0.5,0.5,3.5,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.5;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979185,979185,0,0,1,255,'Susanomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979185,TextureVariation_1='Susanomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979186,'Titamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979186,0,979186,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979186,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979186,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979186,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Titamon','Titamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979186,979186,0,0,1,255,'Titamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979186,TextureVariation_1='Titamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979187,'Triceramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979187,0,979187,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979187,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979187,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979187,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Triceramon','Triceramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979187,979187,0,0,1,255,'Triceramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979187,TextureVariation_1='Triceramon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979188,'Tsumemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.8,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979188,0,979188,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979188,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979188,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979188,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Tsumemon','Tsumemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.8,0,-0.5,-0.5,0,0.5,0.5,0.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979188,979188,0,0,1,255,'Tsumemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979188,TextureVariation_1='Tsumemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979189,'Vademon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979189,0,979189,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979189,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979189,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979189,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Vademon','Vademon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979189,979189,0,0,1,255,'Vademon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979189,TextureVariation_1='Vademon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979190,'Wanyamon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,0.8,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979190,0,979190,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979190,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979190,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979190,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Wanyamon','Wanyamon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,0.8,0,-0.5,-0.5,0,0.5,0.5,0.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=0.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979190,979190,0,0,1,255,'Wanyamon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979190,TextureVariation_1='Wanyamon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979191,'Wisemon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.5,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979191,0,979191,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979191,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979191,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979191,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Wisemon','Wisemon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,2.4,0,-0.5,-0.5,0,0.5,0.5,2.4,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=2.4;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979191,979191,0,0,1,255,'Wisemon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979191,TextureVariation_1='Wisemon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (979192,'ZombiePlutomon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.75,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (979192,0,979192,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=979192,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (979192,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (979192,0,CONCAT_WS(CHAR(92),'Creature','Digimon','ZombiePlutomon','ZombiePlutomon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,3.0,0,-0.5,-0.5,0,0.5,0.5,3.0,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=3.0;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (979192,979192,0,0,1,255,'ZombiePlutomon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=979192,TextureVariation_1='ZombiePlutomon';
INSERT INTO creature_template (entry,name,subname,minlevel,maxlevel,exp,faction,npcflag,speed_walk,speed_run,`rank`,dmgschool,DamageModifier,BaseAttackTime,RangeAttackTime,unit_class,unit_flags,dynamicflags,family,type,type_flags,RegenHealth,VerifiedBuild)
VALUES (980262,'Raidramon','Partner Digimon',1,80,0,35,0,1,1.14286,0,0,1.25,2000,2000,1,0,0,860,1,0,1,NULL) AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,DamageModifier=incoming.DamageModifier,family=860;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability,VerifiedBuild)
VALUES (980262,0,980262,1,1,NULL) AS incoming ON DUPLICATE KEY UPDATE CreatureDisplayID=980262,DisplayScale=1,Probability=1;
INSERT INTO creature_model_info (DisplayID,BoundingRadius,CombatReach,Gender,DisplayID_Other_Gender,VerifiedBuild)
VALUES (980262,0.5,1.5,2,0,NULL) AS incoming ON DUPLICATE KEY UPDATE BoundingRadius=0.5,CombatReach=1.5;
INSERT INTO creaturemodeldata_dbc (ID,Flags,ModelName,SizeClass,ModelScale,BloodID,FootprintTextureID,FootprintTextureLength,FootprintTextureWidth,FootprintParticleScale,FoleyMaterialID,FootstepShakeSize,DeathThudShakeSize,SoundID,CollisionWidth,CollisionHeight,MountHeight,GeoBoxMinX,GeoBoxMinY,GeoBoxMinZ,GeoBoxMaxX,GeoBoxMaxY,GeoBoxMaxZ,WorldEffectScale,AttachedEffectScale,MissileCollisionRadius,MissileCollisionPush,MissileCollisionRaise)
VALUES (980262,0,CONCAT_WS(CHAR(92),'Creature','Digimon','Raidramon','Raidramon.m2'),0,1,3,5,0,0,0,0,0,0,0,0.5,1.8,0,-0.5,-0.5,0,0.5,0.5,1.8,1,1,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelName=incoming.ModelName,CollisionHeight=1.8;
INSERT INTO creaturedisplayinfo_dbc (ID,ModelID,SoundID,ExtendedDisplayInfoID,CreatureModelScale,CreatureModelAlpha,TextureVariation_1,TextureVariation_2,TextureVariation_3,PortraitTextureName,BloodLevel,BloodID,NPCSoundID,ParticleColorID,CreatureGeosetData,ObjectEffectPackageID)
VALUES (980262,980262,0,0,1,255,'Raidramon','','','',0,3,0,0,0,0) AS incoming
ON DUPLICATE KEY UPDATE ModelID=980262,TextureVariation_1='Raidramon';
DELETE FROM spell_dbc WHERE ID=981802;
DELETE FROM spell_script_names WHERE spell_id=981802;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981802,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,67,981802,'Solar Wind Destroyer',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981802,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981803;
DELETE FROM spell_script_names WHERE spell_id=981803;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981803,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,1441,981803,'Laplace''s Demon',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981803,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981804;
DELETE FROM spell_script_names WHERE spell_id=981804;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981804,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,14.0,38,6,0,0,0,0,0,64,981804,'Darkness Zone',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981804,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981805;
DELETE FROM spell_script_names WHERE spell_id=981805;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981805,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,14.0,38,6,0,0,0,0,0,64,981805,'Destiny Destroyer',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981805,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981806;
DELETE FROM spell_script_names WHERE spell_id=981806;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981806,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,8236,981806,'Spider Thread',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Plant damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981806,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981807;
DELETE FROM spell_script_names WHERE spell_id=981807;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981807,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,64,981807,'Destruction Trigger',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981807,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981808;
DELETE FROM spell_script_names WHERE spell_id=981808;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981808,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,459,981808,'Yobori Claw Drill',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981808,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981809;
DELETE FROM spell_script_names WHERE spell_id=981809;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981809,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,1441,981809,'Golden Rush',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981809,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981810;
DELETE FROM spell_script_names WHERE spell_id=981810;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981810,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,7873,981810,'Frozen Hunter',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981810,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981811;
DELETE FROM spell_script_names WHERE spell_id=981811;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981811,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,1441,981811,'Big Smiley Bomber',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981811,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981812;
DELETE FROM spell_script_names WHERE spell_id=981812;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981812,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981812,'Dark Pupil',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981812,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981813;
DELETE FROM spell_script_names WHERE spell_id=981813;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981813,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,7875,981813,'Brachio Bubble',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Water damage.',16712190,133,1500,1,1,16,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981813,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981814;
DELETE FROM spell_script_names WHERE spell_id=981814;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981814,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,832748,981814,'Infinity Boring',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981814,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981815;
DELETE FROM spell_script_names WHERE spell_id=981815;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981815,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981815,'Pyro Barrage',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981815,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981816;
DELETE FROM spell_script_names WHERE spell_id=981816;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981816,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,832748,981816,'Deep Forest',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981816,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981817;
DELETE FROM spell_script_names WHERE spell_id=981817;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981817,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,1441,981817,'Titanic Charge',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981817,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981818;
DELETE FROM spell_script_names WHERE spell_id=981818;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981818,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981818,'Miracle Bomb',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981818,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981819;
DELETE FROM spell_script_names WHERE spell_id=981819;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981819,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,173,981819,'Hyper Infinity Cannon',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981819,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981820;
DELETE FROM spell_script_names WHERE spell_id=981820;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981820,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,14.0,38,6,0,0,0,0,0,64,981820,'Dark Prominence',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981820,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981821;
DELETE FROM spell_script_names WHERE spell_id=981821;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981821,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,3.0,7,6,0,0,0,0,0,173,981821,'Jamming Powder',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981821,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981822;
DELETE FROM spell_script_names WHERE spell_id=981822;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981822,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981822,'Dark Explosion',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981822,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981823;
DELETE FROM spell_script_names WHERE spell_id=981823;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981823,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981823,'Digital Bomb',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981823,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981824;
DELETE FROM spell_script_names WHERE spell_id=981824;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981824,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981824,'Nightmare Syndrome',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981824,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981825;
DELETE FROM spell_script_names WHERE spell_id=981825;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981825,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,8.0,20,6,0,0,0,0,0,459,981825,'Gold Rush',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981825,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981826;
DELETE FROM spell_script_names WHERE spell_id=981826;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981826,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,832748,981826,'Strike Fishing',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981826,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981827;
DELETE FROM spell_script_names WHERE spell_id=981827;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981827,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,3.0,7,6,0,0,0,0,0,832748,981827,'Little Iron Beads',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981827,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981828;
DELETE FROM spell_script_names WHERE spell_id=981828;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981828,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,4.0,10,6,0,0,0,0,0,832748,981828,'Metal Drop',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981828,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981829;
DELETE FROM spell_script_names WHERE spell_id=981829;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981829,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,14.0,38,6,0,0,0,0,0,67,981829,'Dragonfire Crossbow',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981829,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981830;
DELETE FROM spell_script_names WHERE spell_id=981830;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981830,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,1441,981830,'Pretty Attack',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981830,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981831;
DELETE FROM spell_script_names WHERE spell_id=981831;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981831,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,8.0,20,6,0,0,0,0,0,67,981831,'Flaming Fist',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981831,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981832;
DELETE FROM spell_script_names WHERE spell_id=981832;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981832,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,1441,981832,'Poop Bazooka',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981832,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981833;
DELETE FROM spell_script_names WHERE spell_id=981833;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981833,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981833,'Eradication Gears',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981833,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981834;
DELETE FROM spell_script_names WHERE spell_id=981834;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981834,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,14.0,38,6,0,0,0,0,0,67,981834,'Eclipse Finger',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981834,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981835;
DELETE FROM spell_script_names WHERE spell_id=981835;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981835,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,459,981835,'Spirited Claws',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981835,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981836;
DELETE FROM spell_script_names WHERE spell_id=981836;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981836,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,173,981836,'Destruction Crush',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981836,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981837;
DELETE FROM spell_script_names WHERE spell_id=981837;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981837,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,459,981837,'Scrapless Claw',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981837,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981838;
DELETE FROM spell_script_names WHERE spell_id=981838;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981838,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,8.0,20,6,0,0,0,0,0,20506,981838,'Tempest Wing',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Wind damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981838,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981839;
DELETE FROM spell_script_names WHERE spell_id=981839;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981839,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,4.0,10,6,0,0,0,0,0,1441,981839,'Howling Hertz',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981839,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981840;
DELETE FROM spell_script_names WHERE spell_id=981840;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981840,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,832748,981840,'Speed Star',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981840,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981841;
DELETE FROM spell_script_names WHERE spell_id=981841;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981841,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,3.0,7,6,0,0,0,0,0,64,981841,'Glare Eye',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981841,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981842;
DELETE FROM spell_script_names WHERE spell_id=981842;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981842,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,7875,981842,'Biting Crush',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Water damage.',16712190,133,1500,1,1,16,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981842,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981843;
DELETE FROM spell_script_names WHERE spell_id=981843;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981843,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,832748,981843,'Wheel Grinder',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981843,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981844;
DELETE FROM spell_script_names WHERE spell_id=981844;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981844,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,7873,981844,'Seven''s Fantasia',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981844,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981845;
DELETE FROM spell_script_names WHERE spell_id=981845;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981845,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,5.5,14,6,0,0,0,0,0,7873,981845,'Grand Cross',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981845,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981846;
DELETE FROM spell_script_names WHERE spell_id=981846;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981846,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,173,981846,'Infinity Cannon',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981846,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981847;
DELETE FROM spell_script_names WHERE spell_id=981847;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981847,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,832748,981847,'Machinegun Destroyer',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981847,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981848;
DELETE FROM spell_script_names WHERE spell_id=981848;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981848,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,832748,981848,'Happy Bullet Showering',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981848,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981849;
DELETE FROM spell_script_names WHERE spell_id=981849;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981849,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,8.0,20,6,0,0,0,0,0,7873,981849,'Shining Gold Solar Storm',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981849,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981850;
DELETE FROM spell_script_names WHERE spell_id=981850;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981850,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981850,'Smiley Bomb',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981850,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981851;
DELETE FROM spell_script_names WHERE spell_id=981851;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981851,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,1441,981851,'Tusk Strikes',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981851,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981852;
DELETE FROM spell_script_names WHERE spell_id=981852;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981852,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,1441,981852,'Ocean Love',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981852,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981853;
DELETE FROM spell_script_names WHERE spell_id=981853;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981853,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,832748,981853,'Daredevil Break',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981853,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981854;
DELETE FROM spell_script_names WHERE spell_id=981854;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981854,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,20506,981854,'Thousand Fists',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Wind damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981854,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981855;
DELETE FROM spell_script_names WHERE spell_id=981855;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981855,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,20506,981855,'Madness Merry-Go-Round DX',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Wind damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981855,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981856;
DELETE FROM spell_script_names WHERE spell_id=981856;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981856,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,173,981856,'Energy Bomb',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981856,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981857;
DELETE FROM spell_script_names WHERE spell_id=981857;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981857,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,173,981857,'Nuclear Laser',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981857,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981858;
DELETE FROM spell_script_names WHERE spell_id=981858;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981858,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,64,981858,'Time Unlimited',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981858,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981859;
DELETE FROM spell_script_names WHERE spell_id=981859;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981859,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,832748,981859,'Strike Roll',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981859,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981860;
DELETE FROM spell_script_names WHERE spell_id=981860;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981860,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981860,'Blast Fire',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981860,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981861;
DELETE FROM spell_script_names WHERE spell_id=981861;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981861,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,7873,981861,'Hearts Attack',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981861,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981862;
DELETE FROM spell_script_names WHERE spell_id=981862;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981862,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981862,'Snake Bandage',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981862,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981863;
DELETE FROM spell_script_names WHERE spell_id=981863;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981863,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,7875,981863,'Vortex Penetrate',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Water damage.',16712190,133,1500,1,1,16,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981863,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981864;
DELETE FROM spell_script_names WHERE spell_id=981864;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981864,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,67,981864,'Hard Rock Soul',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Fire damage.',16712190,133,1500,1,1,4,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981864,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981865;
DELETE FROM spell_script_names WHERE spell_id=981865;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981865,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,832748,981865,'Ame no Murakumo',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981865,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981866;
DELETE FROM spell_script_names WHERE spell_id=981866;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981866,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,4.0,10,6,0,0,0,0,0,64,981866,'Poison Bubbles',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981866,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981867;
DELETE FROM spell_script_names WHERE spell_id=981867;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981867,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,459,981867,'Animal Nail',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981867,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981868;
DELETE FROM spell_script_names WHERE spell_id=981868;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981868,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,64,981868,'Absorbent Bang',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981868,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981869;
DELETE FROM spell_script_names WHERE spell_id=981869;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981869,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,64,981869,'Necromist',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981869,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981870;
DELETE FROM spell_script_names WHERE spell_id=981870;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981870,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,7873,981870,'Pit Bomb',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981870,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981871;
DELETE FROM spell_script_names WHERE spell_id=981871;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981871,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,173,981871,'Terrors Cluster',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Electricity damage.',16712190,133,1500,1,1,8,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981871,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981872;
DELETE FROM spell_script_names WHERE spell_id=981872;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981872,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,8.0,20,6,0,0,0,0,0,832748,981872,'Double Stars',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Steel damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981872,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981873;
DELETE FROM spell_script_names WHERE spell_id=981873;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981873,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,459,981873,'Grave Bone',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981873,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981874;
DELETE FROM spell_script_names WHERE spell_id=981874;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981874,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,8.0,20,6,0,0,0,0,0,7875,981874,'Oxygen Homing',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Water damage.',16712190,133,1500,1,1,16,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981874,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981875;
DELETE FROM spell_script_names WHERE spell_id=981875;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981875,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,14.0,38,6,0,0,0,0,0,7873,981875,'Celestial Blade',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Light damage.',16712190,133,1500,1,1,2,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981875,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981876;
DELETE FROM spell_script_names WHERE spell_id=981876;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981876,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,459,981876,'Soul Core Attack',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981876,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981877;
DELETE FROM spell_script_names WHERE spell_id=981877;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981877,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,459,981877,'Tri-Horn Attack',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Earth damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981877,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981878;
DELETE FROM spell_script_names WHERE spell_id=981878;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981878,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,4.0,10,6,0,0,0,0,0,64,981878,'Nail Scratch',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981878,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981879;
DELETE FROM spell_script_names WHERE spell_id=981879;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981879,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981879,'Unidentified Flying Kiss',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981879,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981880;
DELETE FROM spell_script_names WHERE spell_id=981880;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981880,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,4.0,10,6,0,0,0,0,0,1441,981880,'Smile Fang',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Null damage.',16712190,133,1500,1,1,1,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981880,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981881;
DELETE FROM spell_script_names WHERE spell_id=981881;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981881,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,10.725,28,6,0,0,0,0,0,64,981881,'Pandora Dialogue',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981881,'spell_digivice_partner_attack');
DELETE FROM spell_dbc WHERE ID=981882;
DELETE FROM spell_script_names WHERE spell_id=981882;
INSERT INTO spell_dbc (`ID`,`DispelType`,`Attributes`,`AttributesEx`,`AttributesEx2`,`Targets`,`FacingCasterFlags`,`CastingTimeIndex`,`RecoveryTime`,`InterruptFlags`,`ProcChance`,`DurationIndex`,`RangeIndex`,`Speed`,`EquippedItemClass`,`Effect_1`,`Effect_2`,`EffectDieSides_1`,`EffectRealPointsPerLevel_1`,`EffectBasePoints_1`,`ImplicitTargetA_1`,`ImplicitTargetA_2`,`EffectAura_1`,`EffectAuraPeriod_1`,`EffectTriggerSpell_1`,`EffectTriggerSpell_2`,`SpellVisualID_1`,`SpellIconID`,`Name_Lang_enUS`,`Name_Lang_Mask`,`Description_Lang_enUS`,`Description_Lang_Mask`,`StartRecoveryCategory`,`StartRecoveryTime`,`DefenseType`,`PreventionType`,`SchoolMask`,`EffectBonusMultiplier_1`) VALUES
(981882,0,0,0,0,0,1,1,20000,0,101,0,5,35.0,-1,2,0,5,12.513,33,6,0,0,0,0,0,64,981882,'Marionette Abomination',16712190,'Signature attack. Requires 100 Finisher. Deals $s1 Dark damage.',16712190,133,1500,1,1,32,0);
INSERT INTO spell_script_names (spell_id,ScriptName) VALUES (981882,'spell_digivice_partner_attack');
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900430,15,0,'Digi-Egg of Courage',977129,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977129,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900431,15,0,'Digi-Egg of Friendship',977130,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977130,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900432,15,0,'Digi-Egg of Love',977131,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977131,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900433,15,0,'Digi-Egg of Knowledge',977132,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977132,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900434,15,0,'Digi-Egg of Sincerity',977133,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977133,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900435,15,0,'Digi-Egg of Reliability',977134,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977134,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900436,15,0,'Digi-Egg of Hope',977135,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977135,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900437,15,0,'Digi-Egg of Light',977136,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977136,description=incoming.description;
INSERT INTO item_template (entry,class,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,ItemLevel,RequiredLevel,stackable,bonding,description)
VALUES (900438,15,0,'Digi-Egg of Miracles',977137,3,0,0,0,-1,-1,1,1,1,1,'Armor digivolution catalyst. Required, with partner level, to armor digivolve.') AS incoming
ON DUPLICATE KEY UPDATE name=incoming.name,displayid=977137,description=incoming.description;

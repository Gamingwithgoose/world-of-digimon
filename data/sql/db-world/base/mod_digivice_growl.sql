-- Intimidating Growl 981800: Growl (Pet) 2649 clone, threat effect 63.
-- Adjusted: category 0, RecoveryTime 5000 (independent 5s cooldown),
-- cost 0, no rank level cap. Off rage: no spell_script_names row.
-- Idempotent; safe to re-run. Faction Free only.
USE acore_world_factionfree;
DELETE FROM spell_dbc WHERE ID = 981800;
DELETE FROM spell_script_names WHERE spell_id = 981800;
INSERT INTO spell_dbc (`ID`, `DispelType`, `Attributes`, `AttributesEx`, `AttributesEx2`, `Targets`, `FacingCasterFlags`, `CastingTimeIndex`, `RecoveryTime`, `InterruptFlags`, `ProcChance`, `DurationIndex`, `RangeIndex`, `Speed`, `EquippedItemClass`, `Effect_1`, `Effect_2`, `EffectDieSides_1`, `EffectRealPointsPerLevel_1`, `EffectBasePoints_1`, `ImplicitTargetA_1`, `ImplicitTargetA_2`, `EffectAura_1`, `EffectAuraPeriod_1`, `EffectTriggerSpell_1`, `EffectTriggerSpell_2`, `SpellVisualID_1`, `SpellIconID`, `Name_Lang_enUS`, `Name_Lang_Mask`, `Description_Lang_enUS`, `Description_Lang_Mask`, `StartRecoveryCategory`, `StartRecoveryTime`, `DefenseType`, `PreventionType`, `SchoolMask`, `EffectBonusMultiplier_1`) VALUES
(981800,0,0,0,0,0,1,1,5000,0,101,0,2,0,-1,63,0,1,1.5,49,6,0,0,0,0,0,34,981800,'Intimidating Growl',16712190,'Growl at the enemy, generating $s1 threat.',16712190,133,1500,1,1,1,0);

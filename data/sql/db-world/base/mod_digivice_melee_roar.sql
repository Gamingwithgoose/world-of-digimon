-- Digimon melee attacks: stock visual 843 (AttackUnarmed swoosh) ->
-- 990843, the builder-cloned visual whose cast-kit sound is a beast
-- roar (Demoralizing Roar donor). Client side comes from BuildUpdate
-- (build_patch.py digimon_melee_visual); this keeps server spell_dbc
-- in sync. Run on Faction Free world DB.
USE acore_world_factionfree;
UPDATE spell_dbc SET SpellVisualID_1 = 990843
WHERE SpellVisualID_1 = 843
  AND (ID BETWEEN 981000 AND 981899 OR ID BETWEEN 982000 AND 982199);

-- Digimon melee attacks: SILENT visual 990843 (supersedes melee roar).
-- Stock visual 843 (AttackUnarmed swoosh) -> 990843, the builder-cloned
-- visual whose precast/cast kit sounds are removed (no swoosh, no
-- roar/growl), strike animation + Bite impact sound kept. The sound
-- change itself is client-side (build_patch.py digimon_melee_visual,
-- shipped via BuildUpdate delta); this only keeps server spell_dbc
-- pointing at 990843. Idempotent: if mod_digivice_melee_roar.sql was
-- already run, this changes 0 rows and no restart is needed for the
-- sound fix. Run on Faction Free world DB.
USE acore_world_factionfree;
UPDATE spell_dbc SET SpellVisualID_1 = 990843
WHERE SpellVisualID_1 = 843
  AND (ID BETWEEN 981000 AND 981899 OR ID BETWEEN 982000 AND 982199);

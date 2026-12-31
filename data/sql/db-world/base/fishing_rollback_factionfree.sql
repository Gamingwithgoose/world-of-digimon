-- Rollback fishing no-pole (factionfree): delete spell_dbc overrides,
-- restart worldserver. Stock Spell.dbc fishing returns (pole required).
-- Note: client delta still clears equipped fields client-side; cast
-- will be rejected server-side until pole equipped / delta rebuilt
-- without patch_fishing_no_pole.
USE acore_world_factionfree;
DELETE FROM `spell_dbc` WHERE ID IN (7620, 7731, 7732, 18248, 33095, 51294);
SELECT COUNT(*) AS fishing_override_rows FROM `spell_dbc`
WHERE ID IN (7620,7731,7732,18248,33095,51294);

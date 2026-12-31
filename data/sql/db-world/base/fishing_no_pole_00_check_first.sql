-- Run FIRST on each world DB (main + Faction Free) and look at both results
-- before running either 01 file. Do not skip: whether the partial-override
-- INSERT in 01 is safe depends on these answers.
--
-- 1) Do Fishing rank rows already exist in spell_dbc?
--    6 rows  -> the UPDATE in 01 handles everything, INSERT is a no-op.
--    0 rows  -> 01 relies on partial-override support (see 2).
SELECT ID, EquippedItemClass, EquippedItemSubclass, EquippedItemInvTypes
FROM spell_dbc
WHERE ID IN (7620, 7731, 7732, 18248, 33095, 51294);

-- 2) Are spell_dbc columns nullable (partial overrides supported)?
--    Current AzerothCore: every column but ID is NULL-able and NULL means
--    "keep the Spell.dbc value", so a 4-column INSERT is a safe override.
--    Older/forked cores: columns are NOT NULL DEFAULT 0 and a partial row
--    REPLACES the whole spell with zeros -- that would break Fishing.
--    IS_NULLABLE = YES for e.g. Attributes/Effect_1  -> run 01 as-is.
--    IS_NULLABLE = NO                                -> do NOT run the
--    INSERT half of 01; the fishing rows must first be imported in full
--    from Spell.dbc (Keira3 / DBC export), then the UPDATE applied.
SELECT COLUMN_NAME, IS_NULLABLE, COLUMN_DEFAULT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'spell_dbc'
  AND COLUMN_NAME IN ('Attributes', 'Effect_1', 'EquippedItemClass');

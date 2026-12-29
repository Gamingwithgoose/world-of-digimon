-- ABI-like inherited stat bonus from evolution cycles (2026-12-29)
-- Run on Faction Free characters DB.
USE acore_characters_factionfree;
ALTER TABLE mod_digivice_state ADD COLUMN inherited_pct TINYINT UNSIGNED NOT NULL DEFAULT 0;

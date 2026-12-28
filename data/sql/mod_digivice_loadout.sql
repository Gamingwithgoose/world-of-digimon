-- World of Digimon loadout persistence: 4 equipped spell IDs in addon
-- order (pet bar slots 3-6), 0 = empty / never set (server fills
-- {basic, Intimidating Growl 981800, 0, 0} defaults).
-- USB equipment slots 1-2 (item entries 900412-900429, 0 = empty).
-- Character DB, Faction Free only. NOT RUN by Betamon -- Trey/Codex
-- run this before/with the loadout plugin build. Plugin tolerates the
-- columns missing (login/save fall back), but loadouts only persist
-- once this has run.
-- Idempotent on MySQL 8 and MariaDB: each column is added only when
-- information_schema shows it missing (ADD COLUMN IF NOT EXISTS is
-- MariaDB-only syntax and errors 1064 on MySQL). Safe to re-run.
USE acore_characters_factionfree;

SET @ddl := (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE mod_digivice_state ADD COLUMN loadout1 INT UNSIGNED NOT NULL DEFAULT 0 AFTER digimon_exp',
    'SELECT ''loadout1 already exists''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'mod_digivice_state'
    AND COLUMN_NAME = 'loadout1');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl := (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE mod_digivice_state ADD COLUMN loadout2 INT UNSIGNED NOT NULL DEFAULT 0 AFTER loadout1',
    'SELECT ''loadout2 already exists''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'mod_digivice_state'
    AND COLUMN_NAME = 'loadout2');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl := (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE mod_digivice_state ADD COLUMN loadout3 INT UNSIGNED NOT NULL DEFAULT 0 AFTER loadout2',
    'SELECT ''loadout3 already exists''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'mod_digivice_state'
    AND COLUMN_NAME = 'loadout3');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl := (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE mod_digivice_state ADD COLUMN loadout4 INT UNSIGNED NOT NULL DEFAULT 0 AFTER loadout3',
    'SELECT ''loadout4 already exists''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'mod_digivice_state'
    AND COLUMN_NAME = 'loadout4');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl := (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE mod_digivice_state ADD COLUMN equip1 INT UNSIGNED NOT NULL DEFAULT 0 AFTER loadout4',
    'SELECT ''equip1 already exists''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'mod_digivice_state'
    AND COLUMN_NAME = 'equip1');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @ddl := (SELECT IF(COUNT(*) = 0,
    'ALTER TABLE mod_digivice_state ADD COLUMN equip2 INT UNSIGNED NOT NULL DEFAULT 0 AFTER equip1',
    'SELECT ''equip2 already exists''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'mod_digivice_state'
    AND COLUMN_NAME = 'equip2');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

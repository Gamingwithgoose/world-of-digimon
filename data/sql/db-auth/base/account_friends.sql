-- Account Friends (Descension, both realms)
-- STATUS: ALREADY RUN by Trey on 2026-12-29 -- SKIP (re-run is harmless:
-- CREATE TABLE IF NOT EXISTS, but it will not alter existing tables if
-- their schema ever drifts).
-- Tables live ONLY in acore_auth. Faction Free's login DB is
-- acore_login_factionfree (separate from main's auth), so the plugin
-- qualifies every query acore_auth.account_friends / account_presence /
-- account -- do NOT create copies in acore_login_factionfree.
-- Run this BEFORE any DLL/login test: on this fork a missing-table query
-- aborts the worldserver (that is how Faction Free crashed 2026-12-29
-- when the queries were unqualified), it does not degrade gracefully.

USE `acore_auth`;

CREATE TABLE IF NOT EXISTS `account_friends` (
  `account_id` INT UNSIGNED NOT NULL,
  `friend_account_id` INT UNSIGNED NOT NULL,
  `created_at` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`account_id`, `friend_account_id`),
  KEY `idx_friend_account_id` (`friend_account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `account_presence` (
  `account_id` INT UNSIGNED NOT NULL,
  `realm_id` INT UNSIGNED NOT NULL DEFAULT 0,
  `realm_name` VARCHAR(64) NOT NULL DEFAULT '',
  `character_name` VARCHAR(64) NOT NULL DEFAULT '',
  `level` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` INT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Verify: expect both tables listed, counts 0 on first run.
SELECT 'account_friends' AS `table`, COUNT(*) AS rows_present FROM `account_friends`
UNION ALL
SELECT 'account_presence', COUNT(*) FROM `account_presence`;

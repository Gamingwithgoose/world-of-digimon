-- Disband ALL all-bot groups - Faction Free - Digimon
-- *** RUN WITH THIS REALM'S WORLDSERVER STOPPED ***
-- Groups are loaded into memory at startup (GroupMgr::LoadGroups).
-- Deleting rows while the realm runs does nothing useful and can be
-- overwritten on save. Stop realm -> run this -> start realm.
--
-- Safety: only groups where EVERY member (and the leader) is on a
-- COABOTHOST% account, groupType 0 (party) or 2 (raid). Any group containing
-- a real-player / altbot account is left completely untouched.
-- BG (1) and LFG (8/12) groups are excluded.
-- Full backup tables are created first; rollback SQL is at the bottom.
USE `acore_characters_factionfree`;

-- Backup (full tables, kept after the wipe)
CREATE TABLE IF NOT EXISTS `groups_bak_20261229_botdisband` LIKE `groups`;
INSERT IGNORE INTO `groups_bak_20261229_botdisband` SELECT * FROM `groups`;
CREATE TABLE IF NOT EXISTS `group_member_bak_20261229_botdisband` LIKE `group_member`;
INSERT IGNORE INTO `group_member_bak_20261229_botdisband` SELECT * FROM `group_member`;

-- Candidate all-bot groups
DROP TEMPORARY TABLE IF EXISTS `tmp_bot_groups`;
CREATE TEMPORARY TABLE `tmp_bot_groups` AS
SELECT g.`guid` AS group_guid
FROM `groups` g
JOIN `characters` lc ON lc.`guid` = g.`leaderGuid`
JOIN `acore_auth`.`account` la ON la.`id` = lc.`account`
WHERE g.`groupType` IN (0, 2)
  AND la.`username` LIKE 'COABOTHOST%'
  AND EXISTS (SELECT 1 FROM `group_member` gm WHERE gm.`guid` = g.`guid`)
  AND NOT EXISTS (
        SELECT 1
        FROM `group_member` gm
        JOIN `characters` c ON c.`guid` = gm.`memberGuid`
        JOIN `acore_auth`.`account` a ON a.`id` = c.`account`
        WHERE gm.`guid` = g.`guid`
          AND NOT (a.`username` LIKE 'COABOTHOST%')
      );

SELECT COUNT(*) AS all_bot_groups_to_disband FROM `tmp_bot_groups`;

-- Wipe members first, then the groups. (lfg_data only exists for
-- LFG groups, which are excluded above, so none is touched.)
DELETE gm FROM `group_member` gm
JOIN `tmp_bot_groups` t ON t.`group_guid` = gm.`guid`;

DELETE g FROM `groups` g
JOIN `tmp_bot_groups` t ON t.`group_guid` = g.`guid`;

-- Verify: expect 0. Any MIXED groups remaining are intentional.
SELECT COUNT(*) AS remaining_all_bot_groups
FROM `groups` g
WHERE g.`guid` IN (SELECT `group_guid` FROM `tmp_bot_groups`);

SELECT COUNT(*) AS groups_remaining_total FROM `groups`;
SELECT COUNT(*) AS group_members_remaining_total FROM `group_member`;

DROP TEMPORARY TABLE IF EXISTS `tmp_bot_groups`;

-- ROLLBACK (realm stopped): restores every backed-up group/member.
-- INSERT IGNORE INTO `groups` SELECT * FROM `groups_bak_20261229_botdisband`;
-- INSERT IGNORE INTO `group_member` SELECT * FROM `group_member_bak_20261229_botdisband`;
-- Once verified in game, backups can be dropped:
-- DROP TABLE `groups_bak_20261229_botdisband`, `group_member_bak_20261229_botdisband`;

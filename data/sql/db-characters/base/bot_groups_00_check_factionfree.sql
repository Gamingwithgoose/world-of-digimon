-- Bot group disband CHECK (read-only) - Faction Free - Digimon
-- Run in HeidiSQL first. Bot accounts = acore_auth.account.username LIKE 'COABOTHOST%'
-- (CoA Companions / mod-coa-playerbots bot host account prefix).
-- If query 1 shows 0 COABOTHOST accounts, STOP: this realm uses a different
-- prefix; do not run the disband file until the prefix is corrected.
USE `acore_characters_factionfree`;

-- 1) Bot account census
SELECT COUNT(*) AS coabot_accounts
FROM `acore_auth`.`account`
WHERE `username` LIKE 'COABOTHOST%';

-- 2) The named bots from the screenshot (first name; surname is display only)
SELECT c.`guid`, c.`name`, c.`online`, a.`username` AS account_name,
       gm.`guid` AS group_guid
FROM `characters` c
JOIN `acore_auth`.`account` a ON a.`id` = c.`account`
LEFT JOIN `group_member` gm ON gm.`memberGuid` = c.`guid`
WHERE c.`name` IN ('Rybrad','Cirio','Haggis','Peria','Kergan');

-- 3) Every group, classified. ALL_BOT groups (groupType 0=party, 2=raid)
--    are exactly what the disband file deletes. MIXED groups are untouched.
SELECT g.`guid` AS group_guid, g.`groupType`,
       COUNT(gm.`memberGuid`) AS members,
       SUM(a.`username` LIKE 'COABOTHOST%') AS bot_members,
       SUM(NOT (a.`username` LIKE 'COABOTHOST%')) AS non_bot_members,
       SUM(c.`online`) AS online_members,
       CASE WHEN SUM(NOT (a.`username` LIKE 'COABOTHOST%')) = 0
            THEN 'ALL_BOT' ELSE 'MIXED' END AS classification,
       GROUP_CONCAT(CONCAT(c.`name`,'(',a.`username`,')')
                    ORDER BY c.`name` SEPARATOR ', ') AS member_list
FROM `groups` g
JOIN `group_member` gm ON gm.`guid` = g.`guid`
JOIN `characters` c ON c.`guid` = gm.`memberGuid`
JOIN `acore_auth`.`account` a ON a.`id` = c.`account`
GROUP BY g.`guid`, g.`groupType`
ORDER BY classification, g.`guid`;

-- Clean Digimon attack descriptions server-side to match client Spell.dbc:
-- remove partner-energy / rage / Finisher bookkeeping from tooltip text.
-- Faction Free world DB only. Description_Lang_enUS is the fork column name.
-- STATUS: old version ALREADY RUN 2026-12-29. This fixed version adds the
-- 'Signature attack. Requires 100 Finisher.' variant (LadyDevimon 981801 +
-- orphan signatures 981802-981882 = 82 rows) that the old version missed.
-- RE-RUN this file once; it is idempotent -- the other updates are no-ops
-- on already-cleaned rows, only those ~82 rows should change.
-- VM-source counts: Spend/partner-energy 310 (175 basics + 135 learnables),
-- rage signatures 588, Finisher signatures 82, Null/double-space cleaned by
-- the last update. Range 981000-982134 covers attacks (981000-981774),
-- Growl 981800 (unaffected), Lady/orphans (981801-981882) and learnables
-- (982000-982134 exactly). REGEXP_REPLACE already proven on this fork by
-- the 2026-12-29 run.
USE acore_world_factionfree;
UPDATE spell_dbc
SET Description_Lang_enUS = REGEXP_REPLACE(Description_Lang_enUS,
      '^Spend [0-9]+ partner energy to deal ', 'Deals ')
WHERE ID BETWEEN 981000 AND 982134;
UPDATE spell_dbc
SET Description_Lang_enUS = REPLACE(Description_Lang_enUS,
      'Signature attack. Requires 100 rage. Deals ', 'Finisher. Deals ')
WHERE ID BETWEEN 981000 AND 982134;
UPDATE spell_dbc
SET Description_Lang_enUS = REPLACE(Description_Lang_enUS,
      'Signature attack. Requires 100 Finisher. Deals ', 'Finisher. Deals ')
WHERE ID BETWEEN 981000 AND 982134;
UPDATE spell_dbc
SET Description_Lang_enUS = REPLACE(REPLACE(Description_Lang_enUS,
      ' Null damage', ' damage'), '  damage', ' damage')
WHERE ID BETWEEN 981000 AND 982134;
-- Verify (paste in HeidiSQL to see the grid): samples + expect 0 remaining.
SELECT ID, Name_Lang_enUS, Description_Lang_enUS FROM spell_dbc
WHERE ID IN (981000, 981801, 982093) ORDER BY ID;
SELECT COUNT(*) AS remaining_bookkeeping FROM spell_dbc
WHERE ID BETWEEN 981000 AND 982134
  AND (Description_Lang_enUS LIKE '%partner energy%'
    OR Description_Lang_enUS LIKE '%Requires 100%'
    OR Description_Lang_enUS LIKE '% Null damage%');

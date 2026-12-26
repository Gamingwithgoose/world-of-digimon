"""Check Phase 1 cross-file invariants without opening CoA."""
import ast
from pathlib import Path
import re
import sys

root = Path.cwd()
sys.path.insert(0, str(root/'client'))
from phase1 import spells

sql = (root/'data/sql/db-world/base/mod_digivice.sql').read_text(encoding='utf8')
assert set(re.findall(r'^USE (\w+);', sql, re.M)) == {'acore_world_factionfree','acore_characters_factionfree'}
assert sql.strip().endswith('USE acore_world_factionfree;')
assert not re.search(r'\b483\b', sql)
devices = [ast.literal_eval(line.split(' AS incoming')[0].rstrip(',').replace('NULL','None'))
           for line in sql.splitlines() if re.match(r'^\(9004\d\d,',line)]
assert [r[0] for r in devices] == list(range(900401,900412))
for i,row in enumerate(devices):
    assert row[4] == 977100+i and row[6] & 32 and row[16] == 1
    assert row[18:21] == (977300,0,'item_digivice')
cols = {0:'ID',2:'DispelType',4:'Attributes',5:'AttributesEx',6:'AttributesEx2',16:'Targets',
        19:'FacingCasterFlags',28:'CastingTimeIndex',29:'RecoveryTime',31:'InterruptFlags',
        35:'ProcChance',40:'DurationIndex',46:'RangeIndex',47:'Speed',68:'EquippedItemClass',
        71:'Effect_1',72:'Effect_2',74:'EffectDieSides_1',77:'EffectRealPointsPerLevel_1',
        80:'EffectBasePoints_1',86:'ImplicitTargetA_1',87:'ImplicitTargetA_2',95:'EffectAura_1',
        98:'EffectAuraPeriod_1',116:'EffectTriggerSpell_1',117:'EffectTriggerSpell_2',
        131:'SpellVisualID_1',133:'SpellIconID',136:'Name_Lang_enUS',152:'Name_Lang_Mask',
        170:'Description_Lang_enUS',186:'Description_Lang_Mask',205:'StartRecoveryCategory',
        206:'StartRecoveryTime',213:'DefenseType',214:'PreventionType',225:'SchoolMask',
        229:'EffectBonusMultiplier_1'}
stmt = sql.split('INSERT INTO spell_dbc (')[1].split(' AS incoming')[0]
names, values = stmt.split(') VALUES\n')
assert re.findall(r'\x60(\w+)\x60',names) == list(cols.values())
rows = ast.literal_eval('['+values+']')
assert len(rows) == 9
for i,record in enumerate(spells()):
    assert set(record) <= cols.keys()
    assert record[0] == record[133] == 977300+i
    assert rows[i] == tuple(record.get(k,0) for k in cols), record[0]
print('Verified both Faction Free schemas, 11 devices, and every populated client/server field for all 9 spells.')


# Check all multi-row upserts, including the 28-field creature model records.
inserts = re.findall(r'INSERT INTO ([\x60\w]+)\s*\(([^()]+)\)\s+VALUES\s+(.*?) AS incoming',sql,re.S)
assert len(inserts) == 9
for table, columns, values in inserts:
    flattened = re.sub(r'CONCAT_WS\(CHAR\(92\),[^)]+\)', '0', values)
    rows = ast.literal_eval('[' + flattened.replace('NULL','None') + ']')
    for row in rows:
        assert len(row) == len(columns.split(',')), (table, row[0], len(row))
print('All nine SQL upserts match their column counts.')


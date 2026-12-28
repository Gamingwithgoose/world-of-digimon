"""Refresh existing forward routes from CS and Ultimate Pack level conditions.
Arguments: DSDB modfiles pack-index-files DigiviceUI/Data.lua new-backup-folder
"""
import struct,re,collections,csv
from pathlib import Path

def tables(path,ts=False):
    b=path.read_bytes()
    off=8
    for _ in range(struct.unpack_from('<I',b,4)[0]):
        n=struct.unpack_from('<I',b,off)[0]
        name=b[off+4:off+4+n].rstrip(b'\0').decode()
        off+=4+n
        if ts: off+=4+struct.unpack_from('<I',b,off)[0]*4
        width,count,_=struct.unpack_from('<3i',b,off)
        off+=12
        stride=(width+7)//8*8
        rows=[struct.unpack_from('<%di'%(width//4),b,off+i*stride) for i in range(count)]
        off+=stride*count
        yield name,rows
def cs_names(cs):
    f=cs/'text/charname.mbe'
    rows=dict(tables(f))['Sheet1']
    b=f.read_bytes()
    p=b.index(b'CHNK')+8
    result={}
    while p<len(b):
        off,n=struct.unpack_from('<II',b,p)
        if (off-48)%56==0:
            result[rows[(off-48)//56][0]-1000]=b[p+8:p+8+n].split(b'\0')[0].decode()
        p+=8+n
    return result
def canon(n):
    return re.sub('[^a-z0-9]','',n.lower())
def levels(cs,mods,idx):
    cn=cs_names(cs)
    pack={r[1]:r[2] for r in csv.reader((idx/'PACK_IDS.csv').open(encoding='utf-8-sig')) if r[0].isdigit()}
    def identify(i):
        if i.isnumeric():return cn.get(int(i))
        name=i[10:-1]
        return pack.get(name,name).split(' (already roster)')[0]
    rows=dict(tables(cs/'data/evolution_condition_para.mbe'))['digimon']
    lookup=collections.defaultdict(list)
    for source,items in [('CS',rows),('Pack',list(csv.reader((mods/'data/evolution_condition_para.mbe/digimon.csv').open(encoding='utf-8-sig')))[1:])]:
        for i,*values in items:
            name=identify(str(i))
            if not name: continue
            for tp,v in zip(values[::3],values[1::3]):
                if str(tp)=='1' and str(v).isdigit() and 0<int(v)<=99:
                    lookup[canon(name)].append((int(v),source,str(i),name))
    return lookup
def graph(h):
    species={int(i):n for i,n in re.findall(r'{(\d+), "([^"]+)", \d+}',h)}
    edges=[(int(i),int(j),int(l)) for i,j,l in re.findall(r'{(\d+), (\d+), (\d+)}',h)]
    return species,edges

# Different localizations in the CS English and pack tables.
ALIASES = {
    'phoenixmon':'hououmon', 'funbeemon':'fanbeemon', 'pilevolcanomon':'pilevolcamon',
    'huckmon':'hackmon', 'iceleomon':'panjyamon', 'cerberusmon':'cerberumon',
    'cherubimongood':'kerpymongood', 'cherubimonblack':'kerpymonblk',
    'gawappamon':'gwappamon', 'shaujinmon':'shawujinmon', 'metalgreymonvirus':'metalgreymonblue',
    'dokugumon':'dokugamon', 'sorcermon':'socerimon', 'lordknightmon':'crusadermon',
    'minotarumon':'minotaurmon', 'omnishoutmonultimate':'omnishoutmon', 'lanamon':'ranamon',
    'wolfmon':'lobomon'
}

def generate(repo,cs,mods,idx,data,backup):
    import shutil
    lookup=levels(cs,mods,idx)
    header=repo/'src/digivice_species.h'
    h=header.read_text(encoding='utf-8')
    s=data.read_text(encoding='utf-8')
    names,edges=graph(h)
    req={}
    audit=[]
    for a,b,old in edges:
        key=canon(names[b])
        # CS has one condition per destination. Prefer the original game
        # for base species, then use the pack for added destinations.
        match=lookup.get(ALIASES.get(key,key))
        level,source,ref,name=match[0] if match else (old,'Retained','','')
        req[a,b]=level
        audit.append([a,names[a],b,names[b],level,source,ref,name])
    h=re.sub(r'{(\d+), (\d+), (\d+)}',lambda m:
        '{%s, %s, %d}'%(m[1],m[2],req[int(m[1]),int(m[2])]),h)
    seen=set()
    def row(m):
        def replace(r):
            pair=int(m[1]),int(r[1])
            seen.add(pair)
            lev=req[pair]
            return 'entry = %s, reqLevel = %d, reqText = "Level %d"'%(r[1],lev,lev)
        return re.sub(r'entry = (\d+), reqLevel = \d+, reqText = "Level \d+"',replace,m[0])
    s=re.sub(r'^[ \t]*\[(\d+)\] = \{ prev = .*?next = \{.*$',row,s,flags=re.M)
    if not edges or len(seen)!=s.count('reqLevel ='):
        raise ValueError('Unexpected evolution graph layout')
    backup.mkdir(parents=True,exist_ok=False)
    for path,text in ((header,h),(data,s)):
        shutil.copy2(path,backup/path.name)
        nl='\r\n' if b'\r\n' in path.read_bytes() else '\n'
        path.write_bytes(text.replace('\n',nl).encode('utf-8'))
    with (repo/'docs/EVOLUTION_LEVELS.csv').open('w',encoding='utf-8',newline='') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(['from','species','to','target','level','source','source_id','source_name'])
        w.writerows(audit)
    print('Plugin',collections.Counter(r[5] for r in audit))
    print('Addon',collections.Counter(r[5] for r in audit if (r[0],r[2]) in seen))
    print('Retained targets',sorted({r[3] for r in audit if r[5]=='Retained'}))

if __name__=='__main__':
    import sys
    generate(Path(__file__).resolve().parents[1],*map(Path,sys.argv[1:]))

"""Measure ungrounded TS and pack clips before the WoW floor corrections.
Arguments: repo pack-index modfiles DSCS-tools TS-extract output.csv
The first four arguments also initialize convert_cs_pack.
"""
import csv
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import sys
import numpy as np


def sample(clip):
    return clip[np.linspace(0, len(clip)-1, min(13, len(clip))).astype(int)]


def measure(job):
    name, key, stage = job
    if key:
        import convert_cs_pack as c
        base = c.src / c.mapping[key]
        g = c.GeomInterface.from_file(str(base)+'.geom','PC')
        sk = c.SkelInterface.from_file(str(base)+'.skel')
        labels = c.NameInterface.from_file(str(base)+'.name')
        pos, _, _, j, w, _, _ = c.mesh(g, labels, key == 'Candlemon', geometry_only=True)
        pa, piv, j, clips, _, roles = c.motions(base,key,sk,g,j,labels)
        j[w == 0] = 0
        def bounds(tag):
            lo, hi, _ = c.measures(pos,j,w.astype(float)/255,sample(clips[tag][0]),pa,piv,None)
            return lo[:,1], hi[:,1]
    else:
        import convert_ts as t
        r = t.rig(name,t.Source(Path(sys.argv[5])/(name.lower()+'.glb'),lambda msg: None))
        def bounds(tag):
            a = sample(r.clip(tag))
            a[:,:,7:] = np.maximum(a[:,:,7:], .0001)
            m = t.fk(t.mats(a),r.par)
            m[:,:,:3,3] -= (m[:,:,:3,:3] @ r.piv[:,:,None])[...,0]
            y = t.skinmat(m,r.pos,r.j,r.w)[:,:,1]
            return y.min(1), y.max(1)
    low, high = bounds('bn01')
    h = np.median(high-low)
    run, _ = bounds('br01')
    # The lower envelope rejects lifts during a stride. A hovering body
    # maintains positive clearance even at its lowest point.
    return [name, 'CS' if key else 'TS', stage, *(round(float(x),6) for x in
            (h, np.percentile(low,10)/h, np.percentile(run,10)/h))]


if __name__ == '__main__':
    import convert_cs_pack as c
    pack = {n.replace(' ','').lower():(key,c.level(int(i),key))
            for i,key,n,_ in c.rows if int(i)!=980321}
    guide = {row[45:78].strip():int(row[79:]) for row in
             (Path(sys.argv[5])/'digimon-list.txt').read_text(encoding='utf-8-sig').splitlines()
             if row.startswith('DIGIMON') and row[79:].isdigit()}
    jobs = []
    for path in sorted(c.client.glob('*/*.m2')):
        name = path.stem.lower()
        if name in pack:
            jobs.append((path.stem,*pack[name]))
        else:
            guide_id = guide[name]
            stage = 1 + sum(guide_id >= x for x in (8,21,82,193,307))
            jobs.append((path.stem,None,stage))
    with ProcessPoolExecutor(max_workers=5) as workers, open(sys.argv[6],'x',newline='') as out:
        writer = csv.writer(out)
        writer.writerow(['name','source','stage','source_height','idle_ratio','travel_ratio'])
        for i, row in enumerate(workers.map(measure,jobs),1):
            writer.writerow(row)
            if i%100==0 or i==len(jobs):
                out.flush()
                print(i,flush=True)

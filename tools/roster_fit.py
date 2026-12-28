"""Shared final MD20/SKIN pass for the two roster exporters. No archive or DB access."""
from functools import lru_cache
from pathlib import Path
import argparse
import csv
import math
import re
import shutil
import struct

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
# Already applied by the realm. Keep native model dimensions on these entries.
DISPLAY = dict(agumon=.70, greymon=1., patamon=.80, agumonx=.80, blackguilmon=1.28, bearmon=1.35)
# Same stage references as the pack converter. Yards, before realm effects.
SIZE = {1:(.50,.42,.68,.94), 2:(.63,.48,.82,1.10), 3:(1.16,.95,1.85,2.55),
        4:(2.18,1.60,3.45,5.05), 5:(2.91,2.23,3.90,6.15),
        6:(3.36,2.40,4.85,6.1), 7:(3.85,3.10,5.15,6.7), 8:(2.16,1.85,2.5,3.5)}
PAD = .025


@lru_cache(None)
def measurements():
    with Path(__file__).with_name('roster_measurements.csv').open() as f:
        return {r['name'].lower():r for r in csv.DictReader(f)}


def pair(buf, offset):
    return struct.unpack_from('<II', buf, offset)


def floats(buf, offset, n, width, stride):
    return np.ndarray((n,width), '<f4', buf, offset, (stride,4))


def normalize(name, files):
    """Only operate on this project's v264 layout with inline clip arrays.
    Target absolute heights and clearances, so another run cannot compound.
    """
    key = name.lower()
    row = measurements().get(key)
    if not row:
        return
    model, skin = name+'.m2', name+'00.skin'
    m, s = bytearray(files[model]), bytearray(files[skin])
    if m[:8] != struct.pack('<4sI', b'MD20',264) or s[:4] != b'SKIN':
        raise ValueError(name+' unsupported export')
    count, seq = pair(m,28)
    clips = np.ndarray(count,'<u2',m,seq,(64,))
    if clips[0] != 0:
        raise ValueError(name+' expected Stand first')
    boxes = floats(m,seq+32,count,7,64)
    body = floats(m,188,1,7,28)[0]
    height = float(body[5]-body[2])
    mid, short, tall, cap = SIZE[int(row['stage'])]
    span = float(max(boxes[0,3:5]-boxes[0,:2]))-2*PAD
    # TS comes in source units. Preserve relative variation within a stage,
    # damping very large/small authored sizes. CS already received its field
    # scale in target_size, so only enforce the shared envelope on that path.
    target = height
    if key not in DISPLAY:
        if row['source']=='TS':
            target = mid*(float(row['source_height'])/mid)**.55
        target = min(max(short,target), tall, cap*height/span)
    factor = target/height
    if abs(factor-1)<1e-5:
        factor = 1.
    if not math.isfinite(factor) or factor<=0:
        raise ValueError(name+' invalid scale')
    # Preserve existing stride lift/bob. Restore source clearance stripped
    # by per-frame grounding, measured as a fraction of posed height.
    idle, travel = (float(row[k]) for k in ('idle_ratio','travel_ratio'))
    idle = min(idle,.85) if idle>.02 else 0.
    travel = min(travel,.85) if travel>.035 else idle
    if not math.isfinite(idle+travel):
        raise ValueError(name+' invalid clearance')
    z = np.zeros(count)
    for i, sid in enumerate(clips):
        floor = float(boxes[i,2])+PAD
        if sid in (0,4,5):
            goal = target*(travel if sid in (4,5) else idle)
            z[i] = goal-floor*factor
        elif sid != 1:
            z[i] = max(0.,target*idle-floor*factor)
    z[np.abs(z)<.001] = 0
    if factor!=1 or z.any():
        nv, vo = pair(m,60)
        floats(m,vo,nv,3,48)[:] *= factor
        nb, bo = pair(m,44)
        floats(m,bo+76,nb,3,88)[:] *= factor
        for bone in range(bo,bo+nb*88,88):
            root = struct.unpack_from('<h',m,bone+8)[0] == -1
            n, values = pair(m,bone+28)
            if n != count:
                raise ValueError(name+' unexpected translation count')
            for i in range(n):
                length, start = pair(m,values+8*i)
                xyz = floats(m,start,length,3,12)
                xyz *= factor
                if root:
                    xyz[:,2] += z[i]
        # Stand frame 0 drives CreatureModelData. Keep a constant envelope
        # pad around each clip, independent of the baked scale.
        body *= factor
        body[[2,5]] += z[0]
        boxes[:,:3] = (boxes[:,:3]+PAD)*factor-PAD
        boxes[:,3:6] = (boxes[:,3:6]-PAD)*factor+PAD
        boxes[:,2] += z
        boxes[:,5] += z
        whole = floats(m,160,1,7,28)[0]
        whole[:3], whole[3:6] = boxes[:,:3].min(0), boxes[:,3:6].max(0)
        whole[6] = np.linalg.norm(whole[3:6]-whole[:3])/2
        boxes[:,6] = whole[6]
        ns, so = pair(s,28)
        sections = floats(s,so+20,ns,7,48)
        sections *= factor
        sections[:,3:6] = (whole[:3]+whole[3:6])/2
        sections[:,6] = whole[6]
        files[model], files[skin] = m,s
    return factor, float(body[5]-body[2]), float(z[0]), bool(z.any()), boxes[0,:6].copy()


BASELINE = np.array([-.875,-.024,-1.122])
FACING = 6.17


def framing(box):
    """Nearest X, projected Y/Z midpoint and fitted extent of Stand at home yaw."""
    x,y,z = np.array(np.meshgrid(box[::3],box[1::3],box[2::3]),float).reshape(3,-1)
    c,s = math.cos(FACING),math.sin(FACING)
    x,y = c*x-s*y,s*x+c*y
    size = max(np.ptp(y)*331/316, np.ptp(z))
    return np.array([max(x),(min(y)+max(y))/2,(min(z)+max(z))/2]),size


def calibrate(frames):
    # SetModelScale changes size uniformly. SetPosition translates the result
    # in distance / horizontal / vertical order. Align the closest plane and
    # both projected centers to the calibrated model without estimating FOV.
    reference,extent = frames['agumon']
    fits = {}
    for key,(anchor,size) in frames.items():
        if size<=0 or not np.isfinite(size):
            raise ValueError('Invalid Stand bounds for '+key)
        scale = extent/size
        position = BASELINE.copy() if key=='agumon' else BASELINE+reference-scale*anchor
        fits[key] = (*position,scale)
    return fits


def registry(data):
    # Use the same canonical paths and alias precedence as the local builder.
    ids = {int(i):n for i,n in re.findall(r'mon\((\d+),\s*"([^"]+)"',data)}
    header = (ROOT/'src/digivice_species.h').read_text(encoding='utf-8')
    ids.update({int(i):n for i,n in re.findall(r'{(\d+), "([^"]+)", \d+}',header)})
    for line in (ROOT/'client/mpq-manifest.txt').read_text(encoding='utf-8-sig').splitlines():
        line = line.partition('#')[0].strip()
        if line:
            i, name = line.split(maxsplit=1)
            ids[int(i)] = name
    return ids


def generate(data, fits):
    begin, end = '-- BEGIN GENERATED ROSTER FIT','-- END GENERATED ROSTER FIT'
    if begin in data:
        a,tail = data.split(begin)
        data = a.rstrip()+'\n'+tail.split(end)[1].lstrip('\n')
    lines = [begin,'D.CameraFitByName = {','  -- depth, right, up. Uniform preview scales are stored separately.']
    for key, values in sorted(fits.items()):
        lines.append('  ["%s"] = {%.5f, %.5f, %.5f},' % (key,*values[:3]))
    lines += ['}', 'D.PreviewScale = {}', 'D.PreviewAsset = {}']
    names = {p.stem.lower():p.stem for p in (ROOT/'client').glob('*/*.m2')}
    for key,values in sorted(fits.items()):
        lines.append('D.PreviewScale[D.CameraFitByName["%s"]] = %.8f' % (key,values[3]))
        lines.append('D.PreviewAsset[D.CameraFitByName["%s"]] = "%s"' % (key,names[key]))
    lines += ['D.CameraFit = {}']
    missing = {}
    ids = registry(data)
    aliases = {'wolfmon':'lobomon', 'omnishoutmon (ultimate':'omnishoutmon'}
    for i,name in sorted(ids.items()):
        key = aliases.get(name.lower(),name.lower())
        if key in fits:
            lines.append('D.CameraFit[%d] = D.CameraFitByName["%s"]' % (i,key))
        else:
            missing[i] = name
    lines.append(end)
    print('CameraFit',len(fits),'names',len(ids)-len(missing),'numeric IDs')
    print('No matching model, fallback:',missing)
    return data.rstrip()+'\n\n'+'\n'.join(lines)+'\n'


def save(path, raw, backup):
    if not backup.exists():
        backup.parent.mkdir(parents=True,exist_ok=True)
        shutil.copy2(path,backup)
    path.write_bytes(raw)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('data',type=Path,help='Faction Free DigiviceUI/Data.lua')
    parser.add_argument('backup',type=Path,help='new local backup directory')
    parser.add_argument('--camera-only',action='store_true',help='Read poses without changing model files')
    args = parser.parse_args()
    data = args.data.read_bytes().decode('utf-8')
    newline = '\r\n' if '\r\n' in data else '\n'
    client = ROOT/'client'
    args.backup.mkdir(parents=True,exist_ok=False)
    rows, frames = [], {}
    scaled = lifted = changed = 0
    for p in sorted(client.glob('*/*.m2')):
        name = p.stem
        key = name.lower()
        skin = p.with_name(name+'00.skin')
        files = {p.name:p.read_bytes()}
        result = None
        if not args.camera_only:
            files[skin.name] = skin.read_bytes()
            result = normalize(name,files)
        if result:
            factor,h,dz,shifted,box = result
            if factor!=1 or shifted:
                for f in (p,skin):
                    save(f, files[f.name], args.backup/f.relative_to(ROOT))
                changed += 1
            scaled += factor!=1
            lifted += shifted
        else:
            # New unprofiled exports still get a camera from their own bounds.
            b = files[p.name]
            _, offset = pair(b,28)
            box = np.array(struct.unpack_from('<6f',b,offset+32))
            h = struct.unpack_from('<f',b,208)[0]-struct.unpack_from('<f',b,196)[0]
            factor,dz = 1.,0.
        frames[key] = framing(box)
        rows.append([name,factor,DISPLAY.get(key,1.),h,dz])
    fits = calibrate(frames)
    if not np.isfinite(list(fits.values())).all():
        raise ValueError('Invalid camera fit')
    generated = generate(data.replace('\r\n','\n'),fits).replace('\n',newline)
    save(args.data,generated.encode('utf-8'),args.backup/'DigiviceUI'/args.data.name)
    with (args.backup/'applied.csv').open('w',newline='') as f:
        writer = csv.writer(f)
        writer.writerow(['model','factor','external_DisplayScale','height','idle_delta','depth','right','up','preview_scale'])
        for row in rows:
            writer.writerow([*row,*fits[row[0].lower()]])
    print('Models',len(rows),'resized',scaled,'clearance adjusted',lifted,'changed pairs',changed)
    print('Agumon',fits['agumon'],'facing',FACING)
    print('Depth range',min(v[0] for v in fits.values()),max(v[0] for v in fits.values()))


if __name__ == '__main__':
    main()

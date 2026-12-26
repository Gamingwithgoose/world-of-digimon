#!/usr/bin/env python3
"""Own pipeline: DW1 AGUM.MMD + SLUS_010.32 skeleton -> assembly, animation
integration, renders, glTF. Format specs from MMD_FORMAT.md (verified)."""
import struct, math, json, base64, io
import numpy as np
from PIL import Image, ImageDraw

W = '/home/hatch/workspace/world-of-digimon-work/'
exec(open(W+'parse_agumon.py').read().split("# ---- OBJ")[0])  # objects, atlas, rows, row_of, cy, d, ao

# ---------- skeleton from exe ----------
exe = open(W+'SLUS_010.32','rb').read()
assert exe[:8] == b'PS-X EXE'
load = struct.unpack_from('<I', exe, 0x18)[0]
tsize = struct.unpack_from('<I', exe, 0x1C)[0]
assert load == 0x80090800 and 0x800 + tsize == len(exe), (hex(load), hex(tsize))
def va2off(va): return va - load + 0x800
def u32(va): return struct.unpack_from('<I', exe, va2off(va))[0]
species = 3
skel_va = u32(0x8011CE60 + species*4)
next_va = u32(0x8011CE60 + (species+1)*4)
rec = 0x8012CEB4 + species*52
name = exe[va2off(rec):va2off(rec)+16].split(b'\0')[0].decode()
bone_count = u32(rec+20)
print(f'exe load {load:#x} size {tsize:#x}; species {species} name {name!r} '
      f'bone_count@+20 {bone_count} s16@+24 {struct.unpack_from("<hh", exe, va2off(rec)+24)} '
      f'skel VA {skel_va:#x} next {next_va:#x} bytes {next_va-skel_va}')
assert name == 'Agumon' and bone_count == 22 and next_va - skel_va == 44
bones = []  # (object or -1, parent or -1)
for i in range(bone_count):
    obj, par = exe[va2off(skel_va)+i*2], exe[va2off(skel_va)+i*2+1]
    bones.append(((-1 if obj == 0xFF else obj), (-1 if par == 0xFF else par)))
print('bones (obj,parent):', bones)
assert sorted(o for o,p in bones if o >= 0) == list(range(16))
assert all(p < i for i,(o,p) in enumerate(bones) if p >= 0)
obj_bone = {o:i for i,(o,p) in enumerate(bones) if o >= 0}

# ---------- animation streams ----------
anim = d[ao:]
first = struct.unpack_from('<I', anim, 0)[0]
offs = [struct.unpack_from('<I', anim, i*4)[0] for i in range(first//4)]
def get_stream(slot):
    off = offs[slot]
    end = min([c for c in offs if c > off] + [len(anim)])
    s = anim[off:end]
    frames = struct.unpack_from('<H', s, 0)[0]
    assert not frames & 0x8000
    frames &= 0x7FFF
    poses = [((0,0,0),(0,0,0))]
    p = 2
    for b in range(1, bone_count):
        rot = struct.unpack_from('<hhh', s, p); loc = struct.unpack_from('<hhh', s, p+6); p += 12
        poses.append((rot, loc))
    # momentum program: marker word = start frame; instruction value = total
    # delta spread evenly over `divisor` frames (verified: idle deltas sum to 0)
    instr = []  # (start_frame, bone, divisor, {channel: value})
    controls = []
    while p + 2 <= len(s):
        w = struct.unpack_from('<H', s, p)[0]; op = w & 0xF000
        if op == 0:
            start = w; p += 2
            while p + 2 <= len(s) and struct.unpack_from('<H', s, p)[0] & 0x8000:
                ins = struct.unpack_from('<H', s, p)[0]
                div = struct.unpack_from('<H', s, p+2)[0]
                vals = {}; q = p + 4
                for ch in range(9):
                    if ins & (0x4000 >> ch):
                        vals[ch] = struct.unpack_from('<h', s, q)[0]; q += 2
                if vals: instr.append((start, ins & 0x3F, div, vals))
                p = q
        elif op == 0x3000: controls.append(('tex', w)); p += 8
        elif op == 0x4000: controls.append(('snd', w)); p += 4
        else: controls.append(('ctl', w)); p += 2
    assert p == len(s), (p, len(s))
    return frames, poses, instr, controls

def pose_at(frames, poses, instr, f):
    """Local rot/loc per bone at frame f (1..frames). Contribution of an
    instruction starting at frame m: value * clamp((f-m)/divisor, 0, 1)."""
    rot = [list(r) for r,l in poses]; loc = [list(l) for r,l in poses]
    for m, b, div, vals in instr:
        t = min(max((f - m) / div, 0.0), 1.0) if div else 1.0
        if t == 0: continue
        for ch, v in vals.items():
            if 3 <= ch <= 5: rot[b][ch-3] += v * t
            elif 6 <= ch <= 8: loc[b][ch-6] += v * t
            else: raise ValueError(f'scale channel {ch} unexpected')
    return rot, loc

def Rmat(rot):
    ax, ay, az = [r * 2 * math.pi / 4096 for r in rot]
    Rx = np.array([[1,0,0],[0,math.cos(ax),-math.sin(ax)],[0,math.sin(ax),math.cos(ax)]])
    Ry = np.array([[math.cos(ay),0,math.sin(ay)],[0,1,0],[-math.sin(ay),0,math.cos(ay)]])
    Rz = np.array([[math.cos(az),-math.sin(az),0],[math.sin(az),math.cos(az),0],[0,0,1]])
    return Rz @ Ry @ Rx

def world_transforms(rot, loc):
    world = []
    for i,(o,p) in enumerate(bones):
        if p < 0:
            world.append((Rmat(rot[i]), np.array(loc[i], float)))
        else:
            pr, pt = world[p]
            world.append((pr @ Rmat(rot[i]), pt + pr @ np.array(loc[i], float)))
    return world

# ---------- textured software renderer ----------
atlas_arr = np.array(atlas)  # H x W x 4
def render(world, view, size=480, bounds=None):
    """view: 3x3 matrix mapping world -> (screen_x, screen_y_up, depth)."""
    tris = []
    for oi, ob in enumerate(objects):
        br, bt = world[obj_bone[oi]]
        wv = np.array([br @ np.array(v, float) + bt for v in ob['verts']])
        sv = wv @ view.T
        for pr in ob['prims']:
            ri = row_of[(pr['clut'] >> 6) - cy]
            cs = pr['corners']
            for tri in ([(0,1,2)] if len(cs) == 3 else [(0,1,2),(1,3,2)]):
                pts = sv[[cs[c][0] for c in tri]]
                uvs = np.array([(cs[c][2], ri*128 + cs[c][3]) for c in tri], float)
                tris.append((pts, uvs))
    if bounds is None:
        allp = np.array([q for pts,_ in tris for q in pts])
        bounds = (allp[:,:2].min(0), allp[:,:2].max(0))
    mn, mx = bounds
    scale = (size - 40) / max(mx - mn)
    img = np.zeros((size, size, 3), np.uint8); img[:] = (24,24,32)
    zbuf = np.full((size, size), -1e18)
    for pts, uvs in tris:
        sp = np.column_stack([(pts[:,0]-mn[0])*scale+20, size-20-(pts[:,1]-mn[1])*scale])
        x0,y0 = np.floor(sp.min(0)).astype(int); x1,y1 = np.ceil(sp.max(0)).astype(int)
        x0,y0 = max(x0,0), max(y0,0); x1,y1 = min(x1,size-1), min(y1,size-1)
        if x1 < x0 or y1 < y0: continue
        ys, xs = np.mgrid[y0:y1+1, x0:x1+1]
        (ax,ay),(bx,by),(cx,cy_) = sp
        den = (by-cy_)*(ax-cx) + (cx-bx)*(ay-cy_)
        if abs(den) < 1e-9: continue
        w0 = ((by-cy_)*(xs-cx) + (cx-bx)*(ys-cy_)) / den
        w1 = ((cy_-ay)*(xs-cx) + (ax-cx)*(ys-cy_)) / den
        w2 = 1 - w0 - w1
        inside = (w0 >= 0) & (w1 >= 0) & (w2 >= 0)
        if not inside.any(): continue
        depth = w0*pts[0,2] + w1*pts[1,2] + w2*pts[2,2]
        u = np.clip((w0*uvs[0,0] + w1*uvs[1,0] + w2*uvs[2,0]).astype(int), 0, 255)
        v = np.clip((w0*uvs[0,1] + w1*uvs[1,1] + w2*uvs[2,1]).astype(int), 0, atlas_arr.shape[0]-1)
        tex = atlas_arr[v, u]
        sub_z = zbuf[y0:y1+1, x0:x1+1]
        take = inside & (depth > sub_z) & (tex[:,:,3] > 0)
        img[y0:y1+1, x0:x1+1][take] = tex[:,:,:3][take]
        sub_z[take] = depth[take]
    return Image.fromarray(img), bounds

# PSX coords: x right, y DOWN, z into screen (typical). Views as matrices
# mapping to (right, up, toward-viewer).
VIEWS = {
    'front': np.diag([-1.,-1,-1]),
    'side':  np.array([[0,0,-1.],[0,-1,0],[-1,0,0]]),
    'back':  np.diag([1.,-1,1]),
    'top':   np.array([[1,0,0.],[0,0,-1],[0,-1,0]]),
}

if __name__ == '__main__':
    frames0, poses0, instr0, ctl0 = get_stream(0)
    frames2, poses2, instr2, ctl2 = get_stream(2)
    print('slot0 frames', frames0, 'instr', len(instr0), 'controls', [(k,hex(v)) for k,v in ctl0])
    print('slot2 frames', frames2, 'instr', len(instr2), 'controls', [(k,hex(v)) for k,v in ctl2])
    # loop-closure check: pose at final frame vs initial
    for label,(fr,po,ins) in {'idle':(frames0,poses0,instr0),'walk':(frames2,poses2,instr2)}.items():
        r0,l0 = pose_at(fr,po,ins,1); r1,l1 = pose_at(fr,po,ins,fr)
        dr = max(abs(np.array(r1)-np.array(r0)).max(), 0)
        dl = abs(np.array(l1)-np.array(l0)).max()
        print(f'{label}: max rot delta frame1->frame{fr} = {dr}, max loc delta = {dl}')
    rot, loc = pose_at(frames0, poses0, instr0, 1)
    world = world_transforms(rot, loc)
    for i,(r,t) in enumerate(world):
        print('bone', i, 'obj', bones[i][0], 'parent', bones[i][1], 'world', np.round(t,1))
    sheet = Image.new('RGB', (960,960), (0,0,0))
    for i,(vn,vm) in enumerate(VIEWS.items()):
        im,_ = render(world, vm, 480)
        ImageDraw.Draw(im).text((10,10), vn, fill=(255,255,255))
        sheet.paste(im, ((i%2)*480, (i//2)*480))
    sheet.save(W+'agumon-preview2.png')
    print('saved agumon-preview2.png')

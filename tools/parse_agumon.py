#!/usr/bin/env python3
"""Own parser for DW1 AGUM.MMD + ALLTIM.TIM slot 3 (species 3 = Agumon).
Format per Trey's DW_Conversion.md / mmd_animation_retarget.py (read as spec,
not executed) plus hex verification against the files."""
import struct, collections, json
from PIL import Image, ImageDraw

W = '/home/hatch/workspace/world-of-digimon-work/'
d = open(W+'AGUM.MMD','rb').read()
mo, ao = struct.unpack_from('<II', d, 0)
assert mo == 8 and ao < len(d)
id_, flags, nobj = struct.unpack_from('<III', d, mo)
base = mo + 12  # TMD offsets relative to just after TMD header
objects = []
for i in range(nobj):
    vt,nv,nt,nn,pt,np_,sc = struct.unpack_from('<IIIIIIi', d, mo+12+i*28)
    verts = [struct.unpack_from('<hhh', d, base+vt+j*8) for j in range(nv)]
    norms = [struct.unpack_from('<hhh', d, base+nt+j*8) for j in range(nn)]
    prims = []; p = base+pt
    for _ in range(np_):
        olen,ilen,flag,mode = d[p],d[p+1],d[p+2],d[p+3]
        assert mode in (0x34,0x3c), (i,hex(mode))
        u0,v0,clut = struct.unpack_from('<BBH', d, p+4)
        u1,v1,tpage = struct.unpack_from('<BBH', d, p+8)
        u2,v2 = struct.unpack_from('<BB', d, p+12)
        if mode == 0x34:
            idx = struct.unpack_from('<HHHHHH', d, p+16)
            corners = [(idx[1],idx[0],u0,v0),(idx[3],idx[2],u1,v1),(idx[5],idx[4],u2,v2)]
        else:
            u3,v3 = struct.unpack_from('<BB', d, p+16)
            idx = struct.unpack_from('<HHHHHHHH', d, p+20)
            corners = [(idx[1],idx[0],u0,v0),(idx[3],idx[2],u1,v1),
                       (idx[5],idx[4],u2,v2),(idx[7],idx[6],u3,v3)]
        for vi,ni,u,v in corners:
            assert vi < nv and ni < nn, (i,vi,nv,ni,nn)
        prims.append(dict(mode=mode,clut=clut,tpage=tpage,corners=corners))
        p += 4 + ilen*4
    objects.append(dict(verts=verts,norms=norms,prims=prims))

# ---- texture: ALLTIM slot = species id; Agumon = 3 ----
t = open(W+'ALLTIM.TIM','rb').read()
slot = 3; o = slot*18432
magic,tflags = struct.unpack_from('<II', t, o); assert magic == 0x10
p = o+8
blen,cx,cy,cw,ch = struct.unpack_from('<IHHHH', t, p)
clut = [struct.unpack_from('<H', t, p+12+i*2)[0] for i in range(cw*ch)]; p += blen
blen,ix,iy,iw,ih = struct.unpack_from('<IHHHH', t, p)
img = t[p+12:p+blen]
print(f'TIM slot {slot}: clut {cw}x{ch} @({cx},{cy}) img words {iw}x{ih} @({ix},{iy}) bppflag {tflags&7}')
def rgb(c):
    return ((c&31)*255//31, ((c>>5)&31)*255//31, ((c>>10)&31)*255//31, 0 if c==0 else 255)
# atlas: stack the CLUT rows actually used (488,489,490 -> rows 0,1,2)
rows = sorted({(pr['clut']>>6)-cy for ob in objects for pr in ob['prims']})
print('clut rows used', rows)
atlas = Image.new('RGBA', (256, 128*len(rows)), (0,0,0,0))
px = atlas.load()
for ri,row in enumerate(rows):
    for y in range(128):
        for x in range(256):
            b = img[y*128 + x//2]
            idx = (b & 15) if x % 2 == 0 else (b >> 4)
            px[x, ri*128+y] = rgb(clut[row*16+idx])
atlas.save(W+'agumon.png')
row_of = {r:i for i,r in enumerate(rows)}

# ---- OBJ export (object-local coords; skeleton hierarchy lives in exe) ----
with open(W+'agumon.mtl','w') as f:
    f.write('newmtl agumon\nmap_Kd agumon.png\n')
voff = noff = 1
with open(W+'agumon.obj','w') as f:
    f.write('mtllib agumon.mtl\nusemtl agumon\n')
    for i,ob in enumerate(objects):
        f.write(f'o object_{i}\n')
        for v in ob['verts']: f.write(f'v {v[0]} {v[1]} {v[2]}\n')
        for n in ob['norms']: f.write(f'vn {n[0]/4096:.4f} {n[1]/4096:.4f} {n[2]/4096:.4f}\n')
        # uv per corner emitted inline via vt lines appended per prim
        for pr in ob['prims']:
            ri = row_of[(pr['clut']>>6)-cy]
            for vi,ni,u,v in pr['corners']:
                f.write(f'vt {u/255:.5f} {1-(ri*128+v)/(128*len(rows)):.5f}\n')
        # faces need vt indices: track running count
        # (rewritten below in second pass style: use negative relative indices)
        nvt = sum(len(pr['corners']) for pr in ob['prims'])
        k = 0
        for pr in ob['prims']:
            cs = pr['corners']
            tris = [(0,1,2)] if len(cs)==3 else [(0,1,2),(1,3,2)]
            for tri in tris:
                parts = []
                for c in tri:
                    vi,ni,u,v = cs[c]
                    vt_idx = -(nvt-(k+c))
                    parts.append(f'{voff+vi}/{vt_idx}/{noff+ni}')
                f.write('f ' + ' '.join(parts) + '\n')
            k += len(cs)
        voff += len(ob['verts']); noff += len(ob['norms'])

tot_v = sum(len(o['verts']) for o in objects)
tot_p = sum(len(o['prims']) for o in objects)
tot_t = sum(1 if len(pr['corners'])==3 else 2 for o in objects for pr in o['prims'])
print(f'objects {nobj} verts {tot_v} prims {tot_p} triangles {tot_t}')

# ---- animations ----
anim = d[ao:]
first = struct.unpack_from('<I', anim, 0)[0]
offs = [struct.unpack_from('<I', anim, i*4)[0] for i in range(first//4)]
streams = {}
for off in offs:
    if off and off not in streams:
        end = min([c for c in offs if c > off] + [len(anim)])
        streams[off] = anim[off:end]
def validate(s, bc):
    fr = struct.unpack_from('<H', s, 0)[0]
    p = 2 + (bc-1)*(18 if fr & 0x8000 else 12)
    if p > len(s): return False
    while p+2 <= len(s):
        w = struct.unpack_from('<H', s, p)[0]; op = w & 0xF000
        if op == 0:
            p += 2
            while p+2 <= len(s) and struct.unpack_from('<H', s, p)[0] & 0x8000:
                ins = struct.unpack_from('<H', s, p)[0]
                if (ins & 0x3f) >= bc: return False
                p += 4 + 2*bin(ins & 0x7fc0).count('1')
                if p > len(s): return False
        elif op in (0x1000,0x2000): p += 2
        elif op == 0x3000: p += 8
        elif op == 0x4000: p += 4
        elif w & 0x8000: return False
        else: p += 2
    return p == len(s)
bones = [bc for bc in range(8,41) if all(validate(s,bc) for s in streams.values())]
print('bone counts validating all streams:', bones, 'unique streams', len(streams),
      'slots', len(offs), 'nonzero', sum(1 for o in offs if o))
inv = []
for i,off in enumerate(offs):
    if not off: inv.append((i,None,None)); continue
    fr = struct.unpack_from('<H', anim, off)[0]
    inv.append((i, fr & 0x7fff, len(streams[off])))
print(json.dumps(inv))
# initial pose of slot 0
s = streams[offs[0]]; p = 2
for b in range(1, bones[0]):
    rot = struct.unpack_from('<hhh', s, p); loc = struct.unpack_from('<hhh', s, p+6); p += 12
    print('bone', b, 'rot', rot, 'loc', loc)
json.dump(dict(objects=nobj, verts=tot_v, prims=tot_p, triangles=tot_t,
               bones=bones, anim_slots=len(offs),
               anim_nonzero=sum(1 for o in offs if o),
               anim_unique=len(streams), inventory=inv),
          open(W+'agumon-parse.json','w'), indent=1)

#!/usr/bin/env python3
"""Walk contact sheet + rigged glTF + skeleton JSON for Agumon.
Coordinate conversion PSX (x right, y down, z out) -> glTF (y up):
C = diag(1,-1,-1), a proper rotation. Local rot' = C R C, loc' = C loc."""
import struct, math, json, base64
import numpy as np
from PIL import Image, ImageDraw
from agumon_pipeline import (W, objects, bones, obj_bone, get_stream, pose_at,
                             world_transforms, render, VIEWS, Rmat, row_of, cy)

C = np.diag([1.,-1,-1])
frames0, poses0, instr0, _ = get_stream(0)
frames2, poses2, instr2, _ = get_stream(2)

# ---- walk contact sheet: 8 frames, side view, root translation removed ----
sheet = Image.new('RGB', (8*320, 360), (0,0,0))
bounds = None
for i, f in enumerate([1,3,5,7,9,11,13,15]):
    rot, loc = pose_at(frames2, poses2, instr2, f)
    loc[0] = [0,0,0]  # in-place cycle
    world = world_transforms(rot, loc)
    im, bounds = render(world, VIEWS['side'], 320, bounds)
    ImageDraw.Draw(im).text((10,10), f'walk frame {f}', fill=(255,255,255))
    sheet.paste(im, (i*320, 20))
sheet.save(W+'agumon-walk.png')
print('saved agumon-walk.png')

# ---- skeleton JSON ----
rot_r, loc_r = pose_at(frames0, poses0, instr0, 1)
json.dump({
  'species': 3, 'name': 'Agumon', 'bone_count': len(bones),
  'source': 'SLUS_010.32 skeleton table VA 0x8011CE60, entry 3 -> VA 0x8011C194; '
            '22 x (u8 object, u8 parent), 0xFF = none',
  'coordinate_system': 'PSX: x right, y down, z out of screen; rotations s16, 4096/turn, Rz*Ry*Rx',
  'bones': [{'index': i, 'object': o, 'parent': p,
             'rest_rotation_s16': list(poses0[i][0]),
             'rest_location': list(poses0[i][1])} for i,(o,p) in enumerate(bones)],
}, open(W+'agumon-skeleton.json','w'), indent=1)
print('saved agumon-skeleton.json')

# ---- glTF ----
def quat_from_mat(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t+1)*2; w = s/4
        x = (m[2,1]-m[1,2])/s; y = (m[0,2]-m[2,0])/s; z = (m[1,0]-m[0,1])/s
    elif m[0,0] > m[1,1] and m[0,0] > m[2,2]:
        s = math.sqrt(1+m[0,0]-m[1,1]-m[2,2])*2; w = (m[2,1]-m[1,2])/s
        x = s/4; y = (m[0,1]+m[1,0])/s; z = (m[0,2]+m[2,0])/s
    elif m[1,1] > m[2,2]:
        s = math.sqrt(1+m[1,1]-m[0,0]-m[2,2])*2; w = (m[0,2]-m[2,0])/s
        x = (m[0,1]+m[1,0])/s; y = s/4; z = (m[1,2]+m[2,1])/s
    else:
        s = math.sqrt(1+m[2,2]-m[0,0]-m[1,1])*2; w = (m[1,0]-m[0,1])/s
        x = (m[0,2]+m[2,0])/s; y = (m[1,2]+m[2,1])/s; z = s/4
    q = np.array([x,y,z,w]); return (q/np.linalg.norm(q)).tolist()

world_rest = world_transforms(rot_r, loc_r)
# bind-pose mesh in model space (glTF coords), rigid weights
pos, nor, uv, joints, weights, idx = [], [], [], [], [], []
for oi, ob in enumerate(objects):
    br, bt = world_rest[obj_bone[oi]]
    base = len(pos)
    # per-corner vertices (UV seams)
    corner_index = {}
    def vert(vi, ni, u, v, ri):
        key = (vi, ni, u, v, ri)
        if key not in corner_index:
            corner_index[key] = len(pos)
            w = br @ np.array(ob['verts'][vi], float) + bt
            pos.append((C @ w).tolist())
            n = br @ (np.array(ob['norms'][ni], float)/4096)
            n = C @ n; n = n/max(np.linalg.norm(n), 1e-9)
            nor.append(n.tolist())
            uv.append([(u+0.5)/256, (ri*128+v+0.5)/384])
            joints.append([obj_bone[oi],0,0,0]); weights.append([1.,0,0,0])
        return corner_index[key]
    for pr in ob['prims']:
        ri = row_of[(pr['clut'] >> 6) - cy]
        cs = pr['corners']
        for tri in ([(0,1,2)] if len(cs)==3 else [(0,1,2),(1,3,2)]):
            idx += [vert(cs[c][0], cs[c][1], cs[c][2], cs[c][3], ri) for c in tri]
print('mesh verts', len(pos), 'tris', len(idx)//3)

buffer = bytearray(); views = []; accessors = []
def add_accessor(data, comp_type, typ, normalized=False):
    raw = data.tobytes()
    while len(buffer) % 4: buffer.append(0)
    views.append({'buffer':0,'byteOffset':len(buffer),'byteLength':len(raw)})
    buffer.extend(raw)
    acc = {'bufferView':len(views)-1,'componentType':comp_type,'count':len(data),'type':typ}
    if normalized: acc['normalized'] = True
    if typ in ('SCALAR','VEC3') and comp_type == 5126:
        acc['min'] = data.min(0).tolist() if data.ndim>1 else [float(data.min())]
        acc['max'] = data.max(0).tolist() if data.ndim>1 else [float(data.max())]
    accessors.append(acc); return len(accessors)-1

a_pos = add_accessor(np.array(pos, np.float32), 5126, 'VEC3')
a_nor = add_accessor(np.array(nor, np.float32), 5126, 'VEC3')
a_uv  = add_accessor(np.array(uv, np.float32), 5126, 'VEC2')
a_jnt = add_accessor(np.array(joints, np.uint8), 5121, 'VEC4')
a_wgt = add_accessor(np.array(weights, np.float32), 5126, 'VEC4')
a_idx = add_accessor(np.array(idx, np.uint32), 5125, 'SCALAR')
# inverse bind matrices (column-major)
ibm = []
for i,(o,p) in enumerate(bones):
    br, bt = world_rest[i]
    m = np.eye(4); m[:3,:3] = C @ br @ C; m[:3,3] = C @ bt
    ibm.append(np.linalg.inv(m).T.flatten())
a_ibm = add_accessor(np.array(ibm, np.float32), 5126, 'MAT4')

nodes = []
for i,(o,p) in enumerate(bones):
    node = {'name': f'bone_{i}' + (f'_obj{o}' if o>=0 else ''),
            'translation': (C @ np.array(loc_r[i], float)).tolist(),
            'rotation': quat_from_mat(C @ Rmat(rot_r[i]) @ C)}
    children = [j for j,(oo,pp) in enumerate(bones) if pp == i]
    if children: node['children'] = children
    nodes.append(node)
mesh_node = len(nodes)
nodes.append({'name':'Agumon','mesh':0,'skin':0})

FPS = 30.0  # assumption, labeled: DW1 anim frame rate not verified
animations = []
for label,(fr,po,ins) in {'idle':(frames0,poses0,instr0),'walk':(frames2,poses2,instr2)}.items():
    times = np.array([(f-1)/FPS for f in range(1, fr+1)], np.float32)
    a_time = add_accessor(times, 5126, 'SCALAR')
    samplers, channels = [], []
    for b in range(len(bones)):
        rots, locs = [], []
        for f in range(1, fr+1):
            rot, loc = pose_at(fr, po, ins, f)
            if label == 'walk' and b == 0: loc[0] = [0,0,0]
            rots.append(quat_from_mat(C @ Rmat(rot[b]) @ C))
            locs.append((C @ np.array(loc[b], float)).tolist())
        if len({tuple(np.round(r,6)) for r in rots}) > 1:
            a = add_accessor(np.array(rots, np.float32), 5126, 'VEC4')
            samplers.append({'input':a_time,'output':a,'interpolation':'LINEAR'})
            channels.append({'sampler':len(samplers)-1,'target':{'node':b,'path':'rotation'}})
        if len({tuple(np.round(l,4)) for l in locs}) > 1:
            a = add_accessor(np.array(locs, np.float32), 5126, 'VEC3')
            samplers.append({'input':a_time,'output':a,'interpolation':'LINEAR'})
            channels.append({'sampler':len(samplers)-1,'target':{'node':b,'path':'translation'}})
    animations.append({'name':label,'samplers':samplers,'channels':channels})
    print(label, 'channels', len(channels), 'duration', times[-1])

png = open(W+'agumon.png','rb').read()
gltf = {
 'asset': {'version':'2.0','generator':'own DW1 MMD pipeline (agumon_export.py)'},
 'scene': 0, 'scenes': [{'nodes':[0, mesh_node]}],
 'nodes': nodes,
 'meshes': [{'name':'Agumon','primitives':[{'attributes':{
    'POSITION':a_pos,'NORMAL':a_nor,'TEXCOORD_0':a_uv,'JOINTS_0':a_jnt,'WEIGHTS_0':a_wgt},
    'indices':a_idx,'material':0}]}],
 'skins': [{'name':'AgumonSkin','joints':list(range(len(bones))),
            'inverseBindMatrices':a_ibm,'skeleton':0}],
 'materials': [{'name':'agumon','pbrMetallicRoughness':{
    'baseColorTexture':{'index':0},'metallicFactor':0,'roughnessFactor':1},
    'alphaMode':'MASK','alphaCutoff':0.5,'doubleSided':True}],
 'textures': [{'source':0,'sampler':0}],
 'samplers': [{'magFilter':9728,'minFilter':9728,'wrapS':33071,'wrapT':33071}],
 'images': [{'mimeType':'image/png',
             'uri':'data:image/png;base64,'+base64.b64encode(png).decode()}],
 'animations': animations,
 'buffers': [{'byteLength':len(buffer),
              'uri':'data:application/octet-stream;base64,'+base64.b64encode(bytes(buffer)).decode()}],
 'bufferViews': views, 'accessors': accessors,
}
json.dump(gltf, open(W+'agumon-rigged.gltf','w'))
print('saved agumon-rigged.gltf', len(json.dumps(gltf)), 'bytes')

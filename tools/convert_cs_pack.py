"""Batch the local DSCS Palmon reader and MD20 writer over the supplied pack.
Usage: python -B tools/convert_cs_pack.py REPO INDEX MODFILES PALMON_WORK [--overwrite | --retry-failed]
Requires the local Blender-Tools-for-DSCS package, NumPy and Pillow.
"""
import os
from digimon_motion import cyclic_pose, flags
os.environ['OPENBLAS_NUM_THREADS']='1'
os.environ['OMP_NUM_THREADS']='1'
from concurrent.futures import ProcessPoolExecutor,as_completed
from types import SimpleNamespace
import traceback
import sys,numpy as np,os,struct,json,csv,io,math,re,types,collections
from pathlib import Path
from PIL import Image,ImageFilter
repo,idx,src,pal=map(Path,sys.argv[1:5])
overwrite='--overwrite' in sys.argv[5:]
rows=[x for x in csv.reader((idx/'PACK_IDS.csv').open(encoding='utf-8-sig')) if x[0].isnumeric() and int(x[0]) not in (980074,980237)]
rows.append(['978452','Tsukaimon','Tsukaimon','images/ui_chara_icon_tsu713.img'])
build=(src.parent/'BUILD.json').read_text(encoding='utf-8-sig')
mapping=dict(re.findall(r'"\[Digimon::(.*?)::filename\(\)\]\.geom"\s*:\s*"(.*?)\.geom"',build))

d=types.ModuleType("dscs")
d.__path__=[str(pal/'dscs')]
sys.modules["dscs"]=d
from dscs.CollatedData.FromReadWrites import GeomInterface,SkelInterface,AnimInterface,NameInterface

client=repo/'client'
cs=Path('D:/Games/CyberSleuth-Extract/DSDB')
stages={r['id'][10:-1]:int(r['level']) for r in csv.DictReader((src/'data/digimon_common_para.mbe/digimon.csv').open(encoding='utf-8-sig'))}
indexed={int(i):stage.strip() for i,stage in re.findall(r'^\|\s*(98\d{4})\s*\|[^|]+\|[^|]+\|([^|]+)\|',(idx/'PACK_INDEX.md').read_text(encoding='utf-8-sig'),re.M)}
shared={row[0][10:-1]:row[1] for row in list(csv.reader((src/'data/same_animation_data.mbe/digimon.csv').open()))[1:] if row}
def level(i,key):
    if i==978452:return stages[key]
    return {'Fresh':1,'In-Training':2,'Rookie':3}.get(indexed[i],stages[key])
def unit(a):
    return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-14)

def dds(path):
    data=bytearray(path.read_bytes())
    if data[84:88]==b'DX10':
        code=struct.unpack_from('<I',data,128)[0]
        struct.pack_into('<I',data,128,{72:71,75:74,78:77,99:98}.get(code,code))
    return Image.open(io.BytesIO(data)).convert('RGBA')

def body_blp(im):
    w,h=im.size
    out=bytearray(1172)
    struct.pack_into('<4sI4BII',out,0,b'BLP2',1,2,0,0,1,w,h)
    for mip in range(w.bit_length()):
        s=io.BytesIO()
        (im if im.width>=4 else im.resize((4,4),Image.Resampling.NEAREST)).save(s,format='DDS',pixel_format='DXT1')
        data=s.getvalue()[128:]
        struct.pack_into('<I',out,20+4*mip,len(out))
        struct.pack_into('<I',out,84+4*mip,len(data))
        out.extend(data)
        if im.width>1: im=im.resize((im.width//2,im.width//2),Image.Resampling.BOX)
    return out
def encode(image):
 # The 8% inset in both installed portrait controls samples the central 84%.
 # Preserve the complete square illustration and extend its edges into the gutter.
 bg=Image.new('RGBA',image.size,(20,37,47,255))
 rgb=Image.alpha_composite(bg,image).convert('RGB')
 mips=[]
 for level in range(10):
  side=512>>level
  border=round(.08*side)
  size=side-2*border
  clean=rgb.resize((size,size),Image.Resampling.LANCZOS)
  if 24<=size<=216:
   clean=clean.filter(ImageFilter.UnsharpMask(radius=.65,percent=50,threshold=3))
  mips.append(Image.fromarray(np.pad(np.asarray(clean),((border,border),(border,border),(0,0)),mode='edge')))
 # Train the palette on the base and the display-sized mip levels.
 samples=Image.new('RGB',(512,1024))
 samples.paste(mips[0])
 for level,y in [(1,512),(2,768),(3,896),(4,960),(5,992),(6,1008),(7,1016),(8,1020),(9,1022)]:
  tile=mips[level]
  for x in range(0,512,tile.width):samples.paste(tile,(x,y))
 pal=samples.quantize(colors=256,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
 rgb_table=bytes(pal.getpalette()).ljust(768,b'\0')
 out=bytearray(1172)
 struct.pack_into('<4sI4BII',out,0,b'BLP2',1,1,8,8,1,512,512)
 for i in range(256):
  r,g,b=rgb_table[3*i:3*i+3]
  struct.pack_into('4B',out,148+4*i,b,g,r,255)
 for level,im in enumerate(mips):
  indices=im.quantize(palette=pal,dither=Image.Dither.NONE).tobytes()
  struct.pack_into('<I',out,20+4*level,len(out))
  struct.pack_into('<I',out,84+4*level,len(indices)*2)
  out.extend(indices)
  out.extend(b'\xff'*len(indices))
 return out


def atlas(charts):
    # Tile wrapped UVs first, then add a repeated gutter to isolate the atlas at lower LOD.
    keys=list(dict.fromkeys(t[0] for t in charts))
    tiles={}
    for key in keys:
        f=next((p/'images'/(key+'.img') for p in (src,cs) if (p/'images'/(key+'.img')).exists()),None)
        if key=='wick-flame': im=flame_ramp()
        elif f: im=dds(f).convert('RGB')
        else: raise FileNotFoundError(key+'.img')
        group=[part for part in charts if part[0]==key]
        uv=np.concatenate([part[1] for part in group])
        lo=np.floor(uv.min(0)+.002).astype(int)
        hi=np.maximum(lo+1,np.ceil(uv.max(0)-.002).astype(int))
        tiles[key]=(im,lo,hi-lo)
    n=math.ceil(math.sqrt(len(keys)))
    maxdim=max(max(im.size) for im,lo,span in tiles.values())
    side=min(2048,max(512,2**math.ceil(math.log2(maxdim*n))))
    canvas=Image.new('RGB',(side,side))
    cell=side//n
    for i,key in enumerate(keys):
        im,lo,span=tiles[key]
        margin=min(12,cell//12)
        wh=np.maximum(1,np.rint((cell-2*margin)/span)).astype(int)
        tile=np.asarray(im.resize(tuple(wh),Image.Resampling.LANCZOS))
        size=wh*span
        pixels=tile[np.arange(-margin,cell-margin)[:,None]%wh[1],np.arange(-margin,cell-margin)[None,:]%wh[0]]
        origin=np.array([i%n,i//n])*cell
        canvas.paste(Image.fromarray(pixels),tuple(origin))
        for name,uv in charts:
            if name==key: uv[:]=(origin+margin+(uv-lo)*size/span)/side
    return canvas


def simplify(pos,nor,uv,j,w,tri,limit=65535):
    # Collapse disjoint interior edges onto existing vertices, retaining charts,
    # authored normals and skin bindings. Reject face flips and nonmanifold edges.
    # Weld coincident split normals only within one chart and skin binding.
    # Keep hard edges apart, recompute a normalized mean for the matched corners.
    _,first,groups=np.unique(np.column_stack((pos,uv,j,w)),axis=0,return_index=True,return_inverse=True)
    pairs=first[groups]
    remap=np.arange(len(pos))
    smooth=(nor*nor[pairs]).sum(1)>.94
    remap[smooth]=pairs[smooth]
    avg=np.zeros_like(nor)
    np.add.at(avg,remap,nor)
    keep,tri2=np.unique(remap[tri],return_inverse=True)
    tri=tri2.reshape(-1,3)
    pos,nor,uv,j,w=(x[keep] for x in (pos,unit(avg),uv,j,w))
    blocked=set()
    while len(pos)>limit:
        n=len(pos)
        sides=tri[:,[0,1,1,2,2,0]].reshape(-1,2)
        key,cnt=np.unique(sides.min(1)*n+sides.max(1),return_counts=True)
        a,b=key//n,key%n
        border=np.zeros(n,bool)
        border[a[cnt!=2]]=True; border[b[cnt!=2]]=True
        scale=max(np.ptp(pos,axis=0))
        allowed=(cnt==2)&(~border[a]|~border[b])
        if blocked:
            allowed &= ~np.isin(key,list(blocked))
        a,b=a[allowed],b[allowed]
        # Keep vertices on open boundaries fixed.
        a,b=np.where(border[b],b,a),np.where(border[b],a,b)
        cost=np.sum(((pos[a]-pos[b])/scale)**2,1)+.025*np.sum((uv[a]-uv[b])**2,1)
        cost*=1+30*np.maximum(0,1-(nor[a]*nor[b]).sum(1))+5*(j[a,0]!=j[b,0])
        # Assign a stable rank to tied edges on uniform tessellations.
        rank=np.empty(len(cost),int)
        rank[np.argsort(cost,kind="stable")]=np.arange(len(cost))
        cost=rank
        score=np.full(n,np.inf)
        for v in (a,b):np.minimum.at(score,v,cost)
        chosen=np.flatnonzero((score[a]==cost)&(score[b]==cost))
        chosen=chosen[np.argsort(cost[chosen])][:n-limit+15]
        srcs=a[chosen];dsts=b[chosen]
        unique,c=np.unique(np.r_[srcs,dsts],return_counts=True)
        once=np.zeros(n,bool);once[unique]=c==1
        ok=once[srcs]&once[dsts]
        remap=np.arange(n);remap[dsts[ok]]=srcs[ok]
        def valid(t):return (t[:,0]!=t[:,1])&(t[:,0]!=t[:,2])&(t[:,1]!=t[:,2])
        def faces(t):return np.cross(pos[t[:,1]]-pos[t[:,0]],pos[t[:,2]]-pos[t[:,0]])
        old=faces(tri)
        for _ in range(4):
            updated=remap[tri];new=faces(updated)
            reject=valid(updated)&((new*old).sum(1)<.08*(old*old).sum(1))
            if not reject.any():break
            remap[tri[reject]]=tri[reject]
        tri=remap[tri]
        tri=tri[valid(tri)]
        keep,index=np.unique(tri,return_inverse=True)
        if len(keep)>=n:
            if not len(srcs):raise ValueError('No safe interior collapses at '+str(n))
            blocked.update((np.minimum(srcs,dsts)*n+np.maximum(srcs,dsts)).tolist())
            continue
        blocked.clear()
        tri=index.reshape(-1,3)
        pos,nor,uv,j,w=(x[keep] for x in (pos,nor,uv,j,w))
    return pos,nor,uv,j,w,tri

def candle_flame(parts,charts,names,total):
    # The source uses separate additive fire planes. A cutout-free opaque
    # flame works with this client's single diffuse, opaque material.
    head=next(i for i,n in enumerate(names.bone_names) if n.endswith('-Head'))
    verts=np.concatenate([p[0][p[3][:,0]==head] for p in parts])
    top=verts[verts[:,1]>verts[:,1].max()-.009].mean(0)
    rings=[(-.022,.027,0.),(.035,.095,0.),(.104,.111,.005),(.173,.080,.016),
           (.237,.050,.010),(.292,.022,-.012),(.352,.001,.018)]
    N=16
    pos=[];normal=[];uv=[];tri=[]
    for i,(y,r,bend) in enumerate(rings):
        for k in range(N):
            a=2*np.pi*k/N
            pos.append(top+[bend+r*np.cos(a),y,r*.87*np.sin(a)])
            normal.append([np.cos(a),y*2-.25,np.sin(a)])
            uv.append([.5,.03+.94*i/(len(rings)-1)])
            if i:
                l=(i-1)*N+k; h=(i-1)*N+(k+1)%N
                tri.extend([(l,l+N,h),(h,l+N,h+N)])
    j=np.zeros((len(pos),4),int);j[:,0]=head
    w=np.zeros_like(j,float);w[:,0]=1.
    tex=np.array(uv)
    charts.append(('wick-flame',tex))
    parts.append((np.array(pos),unit(np.array(normal)),tex,j,w,np.array(tri)+total))


def flame_ramp():
    fire=np.asarray(dds(src/'images/eff_fir_02.img').convert('RGB')).reshape(-1,3)
    # Extract highlights from the actual effect, tint the rim red as in p2.
    hot=fire[np.argsort(fire.astype(float).sum(1))[-200:]].mean(0)
    colors=np.array([hot,[255,226,75],[255,154,22],[242,64,9],[255,129,24]])
    ramp=np.stack([np.interp(np.linspace(0,4,128),np.arange(5),v) for v in colors.T],1)
    return Image.fromarray(np.broadcast_to(ramp[:,None,:],(128,128,3)).astype('u1'))


def mesh(g,names,add_flame=False):
    # Use the actual color sampler on each mesh. Keep separate charts across seams.
    parts=[]; charts=[]; total=0
    for m in g.meshes:
        if not m.vertices or not len(m.polygons): continue
        uniforms=g.material_data[m.material_id].shader_uniforms
        if 'UV' not in m.vertices[0] or 'ColorSampler' not in uniforms: continue
        key=g.texture_data[int(uniforms['ColorSampler'].data[0])]
        if re.search(r'(?:^|_)line\d*$',key,re.I):continue
        idx=np.array(m.polygons,dtype=int)
        idx=idx[(idx[:,0]!=idx[:,1])&(idx[:,1]!=idx[:,2])&(idx[:,2]!=idx[:,0])]
        if not len(idx):continue
        keep,indices=np.unique(idx,return_inverse=True)
        vertices=[m.vertices[i] for i in keep]
        xyz=np.array([v['Position'][:3] for v in vertices],float)
        normal=np.array([v.get('Normal',[0,0,0])[:3] for v in vertices],float)
        uv=np.array([v['UV'][:2] for v in vertices],float)
        tri=indices.reshape(-1,3)
        face=np.cross(xyz[tri[:,1]]-xyz[tri[:,0]],xyz[tri[:,2]]-xyz[tri[:,0]])
        if np.sum(face*normal[tri].sum(1))<0:
            tri=tri[:,::-1];face=-face
        bad=(~np.isfinite(normal).all(1))|(np.linalg.norm(normal,axis=1)<.01)
        if bad.any():
            acc=np.zeros_like(normal)
            for column in tri.T:np.add.at(acc,column,face)
            normal[bad]=acc[bad]
            normal[np.linalg.norm(normal,axis=1)<1e-14]=[0,1,0]
        j=np.zeros((len(vertices),4),int);w=np.zeros_like(j,float)
        groups=list(m.vertex_group_bone_idxs) or [0]
        for i,v in enumerate(vertices):
            # DSCS vertex indices address the mesh palette, not the skeleton.
            # Combine repeated influences before taking the four M2 slots.
            weights={}
            for slot,weight in zip(v.get('WeightedBoneID',[0]),v.get('BoneWeight',[1])):
                if weight<=0:continue
                if int(slot)<0 or int(slot)>=len(groups) or not math.isfinite(weight):
                    raise ValueError('Invalid source influence')
                bone=int(groups[int(slot)])
                weights[bone]=weights.get(bone,0.)+float(weight)
            pairs=sorted(weights.items(),key=lambda pair:-pair[1])[:4] or [(groups[0],1.)]
            for t,(bone,wt) in enumerate(pairs): j[i,t]=bone;w[i,t]=wt
        charts.append((key,uv))
        parts.append((xyz,unit(normal),uv,j,w,tri+total))
        total+=len(vertices)
    if not parts: raise ValueError('No diffuse mesh')
    if add_flame: candle_flame(parts,charts,names,total)
    pos,nor,uv,j,w,tri=map(np.concatenate,zip(*parts))
    # Merge only matching vertices, including original split normals and UV seams.
    if len(pos)>65535:
        tags=np.concatenate([np.full(len(a),keys) for keys,a in enumerate([x[0] for x in parts])])
        _,retain,remap=np.unique(np.column_stack((tags,pos,nor,uv,j,w)),axis=0,return_index=True,return_inverse=True)
        tri=remap[tri]
    else: retain=slice(None)
    diffuse=atlas(charts)
    uv=np.concatenate([v for k,v in charts])
    pos,nor,uv,j,w=[x[retain] for x in (pos,nor,uv,j,w)]
    if len(pos)>65535: pos,nor,uv,j,w,tri=simplify(pos,nor,uv,j,w,tri)
    # Match TS: largest-remainder quantization with zero in unused slots.
    raw=w*255/w.sum(axis=1,keepdims=True)
    w=np.floor(raw).astype(int)
    order=np.argsort(w-raw,axis=1)
    for t in range(4):
        short=np.flatnonzero(w.sum(1)<255)
        w[short,order[short,t]]+=1
    j[w==0]=0
    return pos,nor,uv,j,w.astype('u1'),tri,diffuse

def quatmat(q):
    a,b,c,d=np.moveaxis(unit(q),-1,0)
    return np.stack([1-2*(b*b+c*c),2*(a*b-c*d),2*(a*c+b*d),
                     2*(a*b+c*d),1-2*(a*a+c*c),2*(b*c-a*d),
                     2*(a*c-b*d),2*(b*c+a*d),1-2*(a*a+b*b)],-1).reshape(q.shape[:-1]+(3,3))

def continuous(q):
    q=q.copy()
    q[1:]*=np.cumprod(np.where((q[1:]*q[:-1]).sum(-1,keepdims=True)<0,-1,1),axis=0)
    return q

def decompose(R):
    # Choose the largest quaternion component to avoid singularities at half turns.
    s=np.linalg.norm(R,axis=-2)
    s[...,0]*=np.where(np.linalg.det(R)<0,-1,1)
    m=R/np.where(abs(s)<1e-10,1,s)[...,None,:]
    m=m.reshape(-1,3,3)
    a,b,c,d,e,f,g,h,i=m.reshape(-1,9).T
    diag=np.array([1+a-e-i,1+e-a-i,1+i-a-e,1+a+e+i]).T
    q=np.zeros((len(m),4))
    largest=diag.argmax(1)
    for k,v in enumerate([[diag[:,0],b+d,c+g,h-f],[b+d,diag[:,1],f+h,c-g],[c+g,f+h,diag[:,2],d-b],[h-f,c-g,d-b,diag[:,3]]]):
        use=largest==k
        q[use]=np.stack(v,1)[use]
    return continuous(unit(q.reshape(*R.shape[:2],4))),s


def joint_roles(labels):
    # Match both DSCS J_* and Bip/Max names. Use joint positions rather than
    # mesh width to distinguish straight arms from spread wings or a cape.
    groups={'foot':[], 'arm':[], 'hand':[], 'wing':[]}
    for i,label in enumerate(labels):
        words=re.sub(r'[^a-z]+',' ',label.lower()).split()
        if 'end' in words:continue
        if any(t in words for t in ('wing','wings','hane','tsubasa','lwing','rwing','lhane','rhane')):
            groups['wing'].append(i)
        if any(t in words for t in ('foot','toe','heel','kakato','tuma','toebase','ankle')):
            groups['foot'].append(i)
        if any(t in words for t in ('hand','te','palm')):groups['hand'].append(i)
        if any(t in words for t in ('upperarm','arm','ude')):groups['arm'].append(i)
    return groups

def interpolate(a,b,t):
    # Blending in the short quaternion hemisphere avoids a roll on loop wrap.
    result=a+(b-a)*t
    qa=a[...,3:7];qb=b[...,3:7]
    qb=qb*np.where((qa*qb).sum(-1,keepdims=True)<0,-1,1)
    result[...,3:7]=unit(qa+(qb-qa)*t)
    return result

def loop(a):
    return cyclic_pose(a)


def choose_wing_idle(clips,pa,piv,roles,notes):
    # Wing joints are often separate from arms. A standing bird can have
    # animated feathers while both wing chains remain in a spread rest pose.
    wing=set(roles['wing'])
    roots=[b for b in sorted(wing) if pa[b] not in wing]
    if len(roots)!=2 or not roles['foot']:return
    def descendants(root,only_wings):
        group={root}
        for b,parent in enumerate(pa):
            if parent in group and (not only_wings or b in wing):group.add(b)
        return sorted(group)
    sides=[descendants(b,True) for b in roots]
    if min(map(len,sides))<2:return
    mask=sorted(set().union(*(descendants(b,False) for b in roots)))
    def centers(a):
        m=fk(a,pa,piv)
        return (m[:,:,:,:3]@piv[...,None])[...,0]+m[:,:,:,3]
    def reach(a):
        world=centers(a)
        return np.stack([abs(world[:,chain,0]-world[:,[b],0]).max(1)
                         for chain,b in zip(sides,roots)],axis=1)
    rest=np.array([abs(piv[chain,0]-piv[b,0]).max() for chain,b in zip(sides,roots)])
    if min(rest)<.07*np.ptp(piv,axis=0).max():return
    idle,duration=clips['bn01']
    opened=np.median(reach(idle),axis=0)
    if min(opened/rest)<.79:return
    # Prefer a complete looping field idle. Only borrow the wing chains from
    # a guard if no field/secondary idle brings the wings close to the body.
    for tag in ('fe01','bn02','bg01'):
        if tag not in clips:continue
        other,ms=clips[tag]
        fraction=(reach(other)/opened).mean(1)
        if np.median(fraction)<.81 and tag!='bg01' and len(other)>=4:
            # Preserve feet and the body's breathing phase from the battle idle.
            phase=np.linspace(0,len(other)-1,len(idle))
            lo=phase.astype(int);hi=np.minimum(lo+1,len(other)-1)
            folded=interpolate(other[lo][:,mask],other[hi][:,mask],(phase-lo)[:,None,None])
            idle[:,mask]=folded
        elif fraction.min()<.72:
            idle[:,mask]=interpolate(other[fraction.argmin(),mask],idle[:,mask],.12)
        else:continue
        # A guard can still point both wing tips straight out. Use it
        # only if the folded pose stays close to the torso on both sides.
        if np.max(np.median(reach(idle),axis=0)/rest)<.40:
            clips['bn01']=loop(idle),duration
            notes.append('wings='+tag)
            return
        break
    # If every take is splayed, fold the wings down and back toward the flanks.
    idle=idle.copy()
    world=centers(idle)
    m=fk(idle,pa,piv)
    for b,side in zip(roots,sides):
        tip=max(side,key=lambda i:abs(piv[i,0]-piv[b,0]))
        aim=unit(world[:,tip]-world[:,b])
        target=unit(np.column_stack((np.sign(aim[:,0])*.14,-.72*np.ones(len(idle)),-np.ones(len(idle)))))
        axis=np.cross(aim,target)
        if pa[b]>=0:axis=(np.linalg.pinv(m[:,pa[b],:,:3])@axis[...,None])[...,0]
        q=unit(np.column_stack((unit(axis)*np.linalg.norm(np.cross(aim,target),axis=1)[:,None],1+(aim*target).sum(1))))
        idle[:,b,3:7]=decompose((quatmat(q)@quatmat(idle[:,b,3:7]))[:,None])[0][:,0]
    clips['bn01']=loop(idle),duration
    notes.append('wings=fold')

def choose_stand(clips,pa,piv,roles,notes):
    # Discard isolated reference frames. A tiny amount of motion from the
    # root or a dangling accessory alone doesn't establish an idle pose.
    arms=roles['arm'];hands=roles['hand']
    # Several rigs carry extra hands for effects or weapons. Pair a hand
    # only with its own nearest upper-arm ancestor, never by name count.
    paths={}
    for hand in hands:
        chain=[hand]
        b=pa[hand]
        while b>=0:
            chain.append(b)
            if b in arms:
                if b not in paths or len(chain)<len(paths[b]):paths[b]=chain
                break
            b=pa[b]
    upper=list(paths)
    palms=[paths[b][0] for b in upper]
    def arm_score(a,xyz):
        if len(upper)<2:return np.zeros(len(a)),np.ones(len(a))
        line=xyz[:,palms]-xyz[:,upper]
        length=np.maximum(np.linalg.norm(line,axis=2),1.e-9)
        side=np.abs(line[:,:,0])/length
        # Detect both stiff arms even if the head, wings or cloth move.
        angle=np.abs(unit(a[:,upper,3:7])[:,:,3])
        stiff=(side>.87)&(angle>.985)
        reach=np.where(stiff,side,0.)
        rigid=np.partition(reach,-2,axis=1)[:,-2]
        drop=np.mean(-line[:,:,1]/length,axis=1)
        return rigid,drop
    def centers(a):
        m=fk(a,pa,piv)
        return (m[:,:,:,:3]@piv[...,None])[...,0]+m[:,:,:,3]
    def quality(a):
        xyz=centers(a)
        span=max(1.e-10,np.median(np.ptp(xyz,axis=1).max(1)))
        delta=xyz-xyz[:,pa<0].mean(1,keepdims=True)
        motion=np.percentile(np.linalg.norm(np.ptp(delta,axis=0),axis=1),90)/span
        q=unit(a[:,:,3:7])
        turn=1-np.abs((q*q[:1]).sum(-1)).min(0)
        still=motion<.001 and np.sum(turn>1.e-5)<2
        tpose=arm_score(a,xyz)[0]>.87
        # Inspect only joints that actually move in this take, so numerous
        # unkeyed attachment joints cannot hide a neutral lead-in.
        changing=turn>1.e-5
        near=np.mean(abs(q[:,changing,3])>.99995,axis=1) if changing.any() else np.zeros(len(a))
        bind=(near>.90)&(near>near.min()+.20)
        return still,tpose,bind
    base,duration=clips['bn01']
    still,flat,bind=quality(base)
    invalid=still or flat.mean()>.40
    if invalid:
        # Prefer an alternate neutral cycle. A moving guard pose is a safer
        # source for arms than the rest skeleton when both idles are unusable.
        for tag in ('bn02','bg01','fe01','br01'):
            if tag not in clips:continue
            other,other_ms=clips[tag]
            frozen,outstretched,neutral=quality(other)
            usable=np.flatnonzero(~(outstretched|neutral))
            if not len(usable) or (frozen and tag!='bg01'):continue
            _,drop=arm_score(other,centers(other))
            if not still and tag!='bn02' and drop[usable].max()<.12:continue
            if tag=='bn02':
                base=other[usable];duration=other_ms
            else:
                # Use a held pose, not the full guard entry, emote or stride.
                pose=other[usable[np.argmax(drop[usable])]]
                if still:
                    base=np.repeat(pose[None],41,axis=0)
                    phase=np.sin(np.linspace(0,2*np.pi,len(base)))[:,None]
                    base[:,pa<0,7:10]*=1+phase[:,:,None]*[.003,.012,.003]
                    duration=2000
                else:
                    affected=set(upper)
                    for b,p in enumerate(pa):
                        if p in affected:affected.add(b)
                    mask=sorted(affected)
                    base=base.copy()
                    base[:,mask]=interpolate(pose[mask],base[:,mask],.12)
            notes.append('idle='+tag+('-pose' if tag!='bn02' else ''))
            break
        else:
            # If every sibling take is also a reference pose, lower the
            # paired arms toward gravity in the parent's coordinate frame.
            if upper and flat.any():
                base=base.copy()
                centers0=centers(base)
                transforms=fk(base,pa,piv)
                for b,hand in zip(upper,palms):
                    d=unit(centers0[:,hand]-centers0[:,b])
                    axis=unit(np.cross(d,[0.,-1.,0.]))
                    if pa[b]>=0:
                        axis=unit((np.linalg.pinv(transforms[:,pa[b],:,:3])@axis[...,None])[...,0])
                    angle=np.maximum(0.,np.arccos(np.clip(-d[:,1],-1.,1.))-.54)
                    delta=np.column_stack((axis*np.sin(.5*angle[:,None]),np.cos(.5*angle)))
                    base[:,b,3:7]=decompose((quatmat(delta)@quatmat(base[:,b,3:7]))[:,None])[0][:,0]
                notes.append('idle=relaxed-arms')
    if not invalid and (bind.any() or flat.any()):
        bad=bind|flat
        good=np.flatnonzero(~bad)
        if len(good)>=3 and bad.any():
            base=base[good]
            notes.append('idle=trimmed')
    if len(base)<3:
        base=np.concatenate((base,base[:1]))
    # Start at a representative posed frame, never at the exported T-pose.
    a=base[:-1] if len(base)>3 and np.allclose(base[0],base[-1],atol=1.e-4) else base
    _,flat,bind=quality(a)
    candidate=np.flatnonzero(~(flat|bind))
    if candidate.size:
        mid=candidate[len(candidate)//2]
        # Close at the source seam before cycling the new start to frame zero.
        closed=loop(base)
        a=np.roll(closed[:-1],-min(mid,len(closed)-2),axis=0)
        base=np.concatenate((a,a[:1]))
    clips['bn01']=loop(base),duration
def motions(base,key,sk,g,j,names):
    if j.min()<0 or j.max()>=sk.num_bones:
        raise ValueError('Invalid mesh-to-skeleton index')
    parents=dict(sk.parent_bones)
    active=set()
    for bone in np.unique(j):
        while bone>=0 and bone not in active:
            active.add(bone);bone=parents[bone]
    def depth(i):
        return 0 if parents[i]<0 else 1+depth(parents[i])
    bones=sorted(active,key=lambda i:(depth(i),i))
    if len(bones)>256:raise ValueError('Bone palette '+str(len(bones)))
    pa=np.array([bones.index(parents[i]) if parents[i]>=0 else -1 for i in bones])
    bone_map=np.zeros(sk.num_bones,int);bone_map[bones]=np.arange(len(bones))
    B=len(bones)
    ibm=np.array(g.inverse_bind_pose_matrices)[bones]
    # GEOM supplies model-space inverse binds. SKEL supplies local rest TRS.
    # The DSCS animation layers are offsets in each joint's own bind frame.
    bind=np.linalg.inv(ibm)
    piv=bind[:,:3,3].copy()
    local=bind.copy()
    child=pa>=0
    local[child]=ibm[pa[child]]@bind[child]
    span=piv.copy()
    span[child]-=piv[pa[child]]
    axes=bind[:,:3,:3]
    rest=np.array([list(t[:3])+list(q)+list(s[:3]) for q,t,s in sk.rest_pose])[bones]
    # Fill absent base tracks the same way as the DSCS importer. An unkeyed
    # action channel is neutral, so it always inherits the base layer.
    fallback=rest.copy()
    unbind=np.linalg.inv(local[:,:3,:3])
    fallback[:,:3]=(unbind@(rest[:,:3]-local[:,:3,3])[...,None])[...,0]
    fallback[:,3:7]=decompose((unbind@quatmat(rest[:,3:7]))[None])[0][0]
    neutral=np.zeros((B,10))
    neutral[:,6:]=1.
    def sample(path,default):
        a=AnimInterface.from_file(str(path),sk)
        groups=[(a.locations,0,3),(a.rotations,3,7),(a.scales,7,10)]
        last=max([1]+[max(track) for data,_,_ in groups for track in data.values() if track])
        time=np.linspace(0,last,min(76,last+1))
        x=np.broadcast_to(default,(len(time),B,10)).copy()
        for data,l,h in groups:
            for col,b in enumerate(bones):
                tr=data.get(b)
                if not tr:continue
                # Some compressed rotations contain an invalid missing component.
                # Interpolate across those samples using only finite neighboring keys.
                frames=sorted(f for f in tr if np.isfinite(tr[f]).all())
                if not frames:continue
                v=np.array([tr[f] for f in frames])[:,:h-l]
                if l==3:v=continuous(np.roll(v,-1,axis=1))
                if len(v)==1:x[:,col,l:h]=v
                else:
                    for k,values in enumerate(v.T):x[:,col,l+k]=np.interp(time,frames,values)
        return x,max(100,round(1000*last/(a.playback_rate or 30)))
    base_pose=sample(base.with_suffix('.anim'),fallback)[0][0]
    base_rot=quatmat(base_pose[:,3:7])
    prefix=cs/shared[key] if key in shared else base
    clips={}
    shear=np.zeros(B)
    notes=[]
    for tag in ('bn01','bd02','br01','bd01','ba01','bs01','bv01','bn02','bg01','fe01'):
        # Some packs include exported takes for an unrelated rig. Never
        # index an animation against bones from a different skeleton.
        options={'bn01':('bn02','bg01','fe01'),'bs01':('bs02','ba02','ba01'),'bv01':('bv02','bg01','bn01')}
        for take in (tag,*options.get(tag,())):
            path=Path(str(prefix)+'_'+take+'.anim')
            if path.is_file():
                with path.open('rb') as stream:
                    header=stream.read(16)
                if len(header)==16 and struct.unpack_from('<H',header,14)[0]==sk.num_bones:
                    break
        else:
            if tag in ('bn02','bg01','fe01'):continue
            raise ValueError('No compatible animation for '+tag)
        if take!=tag:notes.append(tag+'='+take)
        try:
            x,duration=sample(path,neutral)
        except Exception:
            if tag in ('bn02','bg01','fe01'):continue
            raise
        x[:,:,:3]+=base_pose[:,:3]
        x[:,:,7:]*=base_pose[:,7:]
        # Noise in authoring scales used to create a helper for almost
        # every vertex group. Preserve actual nonuniform scale changes.
        scale=x[:,:,7:]
        scale[abs(scale-1)<.0025]=1.
        near=np.ptp(scale,axis=2)<.0002
        scale[near]=np.mean(scale[near],axis=1,keepdims=True)
        # DSCS hides props by collapsing a parent and moving children far
        # away. A singular skin matrix or an interpolated sentinel translation
        # is unsafe in MD20. Keep hidden props at a small positive scale.
        tiny=np.max(np.abs(scale),axis=2)<1.e-4
        hidden=tiny.copy()
        span_limit=max(1.e-5,np.ptp(piv,axis=0).max())*40.
        for b,p in enumerate(pa):
            if p>=0:hidden[:,b]|=hidden[:,p]
        sentinel=hidden & (np.linalg.norm(x[:,:,:3],axis=2)>span_limit)
        if sentinel.any():
            x[:,:,:3][sentinel]=0.
            if 'hidden-props' not in notes:notes.append('hidden-props')
        scale[:]=np.maximum(1.e-4,scale)
        # Only an off-axis stretch needs a separate orientation joint.
        stretch=(axes*x[:,:,None,7:])@ibm[:,:3,:3]
        stretch[:,:,np.arange(3),np.arange(3)]=0
        shear=np.maximum(shear,np.abs(stretch).max(axis=(0,2,3)))
        clips[tag]=x,duration

    # M2 joints use model-aligned pivot axes. Keep nonuniform scaling in its
    # original axes to avoid turning it into shear. Where necessary, add a
    # co-located skin joint to undo that basis after scaling.
    palette=bone_map[j]
    oriented=shear>.0025
    helpers=np.intersect1d(np.flatnonzero(oriented),np.unique(palette))
    # Preserve the full hierarchy. Spend the remaining byte-indexed slots on
    # the largest off-axis effects, projecting the smallest onto model axes.
    if len(helpers)>256-B:
        order=helpers[np.argsort(-shear[helpers],kind='stable')]
        dropped=order[256-B:]
        oriented[dropped]=False
        helpers=order[:256-B]
        notes.append(f'projected_scale_bones={len(dropped)}')
    frame=np.broadcast_to(np.eye(3),(B,3,3)).copy()
    frame[oriented]=axes[oriented]
    inv_frame=np.linalg.inv(frame)
    parent_inv=inv_frame[pa].copy()
    parent_inv[~child]=np.eye(3)
    left=parent_inv@axes
    right=ibm[:,:3,:3]@frame
    if len(helpers):
        remap=np.arange(B)
        remap[helpers]=B+np.arange(len(helpers))
        palette=remap[palette]
        pa=np.r_[pa,helpers]
        piv=np.vstack([piv,piv[helpers]])
        undo=neutral[helpers].copy()
        undo[:,3:7],undo[:,7:]=(a[0] for a in decompose(inv_frame[helpers][None]))

    for tag,(x,duration) in clips.items():
        # Local skin transform = parent bind * local pose * inverse bind.
        # Retain the parent-to-child span even for an explicit zero key.
        x[:,:,:3]=(parent_inv@span[...,None])[...,0]+(left@x[:,:,:3,None])[...,0]
        rotation=left@base_rot@quatmat(x[:,:,3:7])@right
        # Scale stays independent so a hidden joint with scale zero does
        # not corrupt quaternion interpolation when it becomes visible.
        x[:,:,3:7]=decompose(rotation)[0]
        aligned=~oriented
        stretch=(axes[aligned]*x[:,aligned,None,7:])@ibm[aligned,:3,:3]
        x[:,aligned,7:]=np.maximum(.0001,np.diagonal(stretch,axis1=-2,axis2=-1))
        if len(helpers):
            x=np.concatenate((x,np.broadcast_to(undo,(len(x),*undo.shape))),axis=1)
        if not np.isfinite(x).all():raise ValueError('Nonfinite motion '+tag)
        clips[tag]=x,duration
    roles=joint_roles([names.bone_names[b] for b in bones])
    choose_stand(clips,pa,piv,roles,notes)
    choose_wing_idle(clips,pa,piv,roles,notes)
    stand=clips['bn01'][0][0]
    run,duration=clips['br01']
    run=run.copy()
    run[:,:,3:7]*=np.where((stand[:,3:7]*run[:,:,3:7]).sum(-1,keepdims=True)<0,-1,1)
    walk=stand+.55*(run-stand);walk[:,:,3:7]=continuous(unit(walk[:,:,3:7]))
    clips['walk']=walk,round(duration*1.55)
    attack,duration=clips['bs01']
    cut=max(1,min(len(attack)-2,round((len(attack)-1)*.58)))
    clips['ready']=attack[:cut+1],round(duration*.58)
    clips['cast']=attack[cut:],round(duration*.42)
    return pa,piv,palette,clips,notes,roles

def fk(x,pa,piv):
    rot=quatmat(x[:,:,3:7])*x[:,:,None,7:]
    pos=x[:,:,:3].copy()
    for b,p in enumerate(pa):
        if p>=0:
            pos[:,b]=pos[:,p]+(rot[:,p]@pos[:,b,:,None])[...,0]
            rot[:,b]=rot[:,p]@rot[:,b]
    return np.concatenate((rot,(pos-(rot@piv[...,None])[...,0])[...,None]),-1)


# Yard references measured from the TS Stand bounds by stage. The interval
# permits variation inside a stage. Direct TS counterparts take precedence.
#                         typical, short, tall, maximum horizontal span
SIZE={1:(.50,.42,.68,.94),2:(.63,.48,.82,1.10),3:(1.16,.95,1.85,2.55),
      4:(2.18,1.60,3.45,5.05),5:(2.91,2.23,3.90,6.15),
      6:(3.36,2.40,4.85,6.1),7:(3.85,3.10,5.15,6.7),8:(2.16,1.85,2.5,3.5)}
# Calibrated once from the prior model's deformed Stand height, not its
# incorrect 1.12-yard collision box. Repeated conversions must not compound.
NOIR_HEIGHT=4*.5672
field_scales={r['digimonID'][10:-1]:float(r['fieldScale']) for r in
              csv.DictReader((src/'data/model_default_scale.mbe/digimon.csv').open(encoding='utf-8-sig'))
              if r.get('fieldScale') and r['fieldScale'].replace('.','',1).isdigit()}
pack_names={name.replace(' ','').casefold() for _,_,name,_ in rows}
def target_size(name,key,stage,height,width,notes):
    mid,short,tall,cap=SIZE[stage]
    # Use authored relative size as a mild adjustment within TS stage ranges.
    # Some source files use centimetres, others use metres or arbitrary units.
    intended=height*field_scales.get(key,1.)
    hint=np.clip(intended/(.70*mid),.5,2.)
    target=np.clip(mid*hint**.35,short,tall)
    if name.endswith('X') and name[:-1].lower() not in pack_names:
        ts=client/name[:-1].lower()/(name[:-1]+'.m2')
        if ts.is_file():
            with ts.open('rb') as f:
                f.seek(188)
                box=struct.unpack('<6f',f.read(24))
            target=box[5]-box[2]
            cap=max(cap,box[3]-box[0],box[4]-box[1])
            notes.append('size=TS-'+name[:-1])
    if name=='SistermonNoir':
        notes.append('size=Noir-4x')
        return NOIR_HEIGHT
    if name=='SistermonNoirAwakened':
        return NOIR_HEIGHT*1.10
    if name=='Allomon':
        # Long horizontal body: use the TS Armor reference rather than
        # scaling toward a bipedal Champion silhouette.
        target=mid
        notes.append('size=TS-Armor')
    if target*width>cap*height:
        notes.append('span-limited')
        target=cap*height/width
    return float(target)

def contacts(j,w,pa,roles):
    # Include toe descendants and their scale helpers. Require a meaningful
    # weight to avoid mixing the shin, loose props or upper body into the sole.
    bones=set(roles['foot'])
    for i,p in enumerate(pa):
        if p in bones:bones.add(i)
    mask=(w*np.isin(j,list(bones))).sum(axis=1)>.45
    return mask if mask.sum()>=6 else None

def measures(pos,j,w,x,pa,piv,feet):
    # Skin only occupied influence slots. Each frame uses the same normalized
    # weights and bone palette as the M2. Keep original coordinate precision.
    mats=fk(x,pa,piv)
    points=np.column_stack((pos,np.ones(len(pos))))
    slots=[]
    for col in range(4):
        ids=np.flatnonzero(w[:,col]>0)
        if len(ids):slots.append((ids,j[ids,col],points[ids]*w[ids,col,None]))
    lo=[];hi=[];soles=[]
    for mat in mats:
        v=np.einsum('ijk,ik->ij',mat[slots[0][1]],slots[0][2])
        for ids,bones,wp in slots[1:]:
            v[ids]+=np.einsum('ijk,ik->ij',mat[bones],wp)
        low=v.min(0);high=v.max(0)
        lo.append(low);hi.append(high)
        sole=v[feet,1].min() if feet is not None else low[1]
        # A named foot far up the body is not a useful ground marker.
        if sole-low[1]>.20*(high[1]-low[1]):sole=low[1]
        soles.append(sole)
    return np.asarray(lo),np.asarray(hi),np.array(soles)

def compact_motion(pos, joints, weights, pa, piv, clips, notes):
    """Bake FK to a common mesh-space palette below 53 slots, including root.

    The same slot must be safe for both the MD20 vertex and SKIN property.
    When necessary, cluster similar animated transforms by displacement of
    the actual weighted vertices. Do not truncate the skeleton by index.
    """
    used=np.unique(joints[weights>0])
    tags=('bn01','bd02','walk','br01','bd01','ba01','ready','cast','bv01')
    world={tag:fk(clips[tag][0],pa,piv)[:,used] for tag in tags}
    size=max(1.e-8,np.ptp(pos,axis=0).max())
    # A few cinematic attacks leave the battlefield. Keep the relative
    # pose, subtracting only excessive common motion from the body.
    ref=np.median(world['bn01'][0,:,:,3],axis=0)
    for tag,m in world.items():
        shift=np.median(m[:,:,:,3],axis=1)-ref
        excess=np.maximum(0.,1.-2*size/np.maximum(1.e-9,np.linalg.norm(shift,axis=1)))
        if excess.any():
            m[:,:,:,3]-=(shift*excess[:,None])[:,None]
            notes.append('travel-limit='+tag)
    count=len(used)
    slots=np.arange(count)
    raw=np.searchsorted(used,joints)
    if count>PALETTE-1:
        # E[|| (M_i - M_j) p ||^2] for the points bound to i. Sum
        # second moments once, then evaluate without a vertex-by-bone tensor.
        samples=np.concatenate([m[np.linspace(0,len(m)-1,min(8,len(m))).astype(int)]
                                for m in world.values()])
        moment=np.zeros((count,4,4))
        for col in range(4):
            mask=weights[:,col]>0
            p=np.column_stack((pos[mask],np.ones(mask.sum())))*weights[mask,col,None]/255.
            np.add.at(moment,raw[mask,col],p[:,:,None]*p[:,None,:])
        flat=samples.transpose(1,0,2,3).reshape(count,-1,4)
        gram=flat.transpose(0,2,1)@flat
        weighted=flat@moment
        self_cost=(weighted*flat).sum((1,2))
        cost=(self_cost[:,None]+moment.reshape(count,16)@gram.reshape(count,16).T
              -2*weighted.reshape(count,-1)@flat.reshape(count,-1).T)
        cost=np.maximum(0.,cost/len(samples))
        np.fill_diagonal(cost,0)
        # Agglomerate by least total additional deformation, accounting
        # for every influence previously transferred to the donor.
        pooled=cost.copy()
        live=np.ones(count,bool)
        for _ in range(count-(PALETTE-1)):
            delta=pooled-np.diag(pooled)[:,None]
            delta[~live]=np.inf
            delta[:,~live]=np.inf
            np.fill_diagonal(delta,np.inf)
            a,b=np.unravel_index(delta.argmin(),delta.shape)
            live[a]=False
            pooled[b]+=pooled[a]
        slots=np.flatnonzero(live)
        assign=cost[:,slots].argmin(1)
        assign[slots]=np.arange(len(slots))
        rms=np.sqrt(cost[np.arange(count),slots[assign]].sum()/len(pos))/size
        notes.append(f'cluster-rms={100*rms:.3f}%')
        raw=assign[raw]
    # Combine transferred contributions in byte space (exact weight sum).
    j=raw+1
    w=weights.astype(int)
    for b in range(1,4):
        for a in range(b):
            dup=j[:,a]==j[:,b]
            w[dup,a]+=w[dup,b]
            w[dup,b]=0
    order=np.argsort(-w,axis=1,kind='stable')
    w=np.take_along_axis(w,order,axis=1)
    j=np.take_along_axis(j,order,axis=1)
    j[w==0]=0
    pivots=np.vstack([np.zeros(3),piv[used[slots]]])
    parents=np.zeros(len(pivots),int)
    parents[0]=-1
    result={}
    for tag,m in world.items():
        m=m[:,slots]
        # Keep a neutral root outside all keyed motion. Child keys are
        # absolute pivot centres, written as deltas by the MD20 writer.
        x=np.zeros((len(m),len(pivots),10))
        x[:,:,6:]=1
        centers=(m[:,:,:,:3]@pivots[1:,:,None])[...,0]+m[:,:,:,3]
        # Suppressed props often carry off-screen coordinates. Keep them
        # collapsed at the character rather than interpolating from infinity.
        body=np.median(centers,axis=1,keepdims=True)
        far=np.linalg.norm(centers-body,axis=2)>2.5*size
        if far.any():
            centers=np.where(far[...,None],body,centers)
            notes.append('detached='+tag)
        x[:,1:,:3]=centers
        q,sc=decompose(m[:,:,:,:3])
        x[:,1:,3:7]=q
        x[:,1:,7:]=np.where(far[...,None],.0001,np.clip(sc,.0001,8.))
        result[tag]=x,clips[tag][1]
    notes.append(f'source-joints={count}')
    return j,w.astype('u1'),parents,pivots,result


def convert(name,key,stage,intermediate_only=False):
    base=src/mapping[key]
    g=GeomInterface.from_file(str(base)+'.geom','PC')
    sk=SkelInterface.from_file(str(base)+'.skel')
    names=NameInterface.from_file(str(base)+'.name')
    pos,nor,uv,j,w8,tri,diffuse=mesh(g,names,key=="Candlemon")
    pa,piv,j,clips,notes,roles=motions(base,key,sk,g,j,names)
    j[w8==0]=0
    # The SKIN vertex lookup can duplicate seam vertices. Reserve index space
    # for those entries as well as the source mesh.
    for attempt in range(5):
        ranges=partition(tri,j,w8)
        extra=section_size(tri,ranges)-len(pos)
        if len(pos)+extra<=65535:break
        pos,nor,uv,j,w8,tri=simplify(pos,nor,uv,j,w8,tri,limit=65535-extra-256)
    else:raise ValueError('Insufficient SKIN seam space')
    w=w8.astype(float)/255
    feet=contacts(j,w,pa,roles)
    j,w8,pa,piv,clips=compact_motion(pos,j,w8,pa,piv,clips,notes)
    w=w8.astype(float)/255
    idle=clips['bn01'][0]
    samples=idle[np.linspace(0,len(idle)-1,min(11,len(idle))).astype(int)]
    lo,hi,sole=measures(pos,j,w,samples,pa,piv,feet)
    height=float(np.median(hi[:,1]-sole))
    width=float(np.median((hi-lo)[:,[0,2]].max(1)))
    if not np.isfinite(height) or height<=1.e-9:raise ValueError('No usable idle pose')
    target=target_size(name,key,stage,height,width,notes)
    scale=target/height
    center=np.median((hi+lo)*.5,axis=0)
    center[1]=np.median(sole)
    pos=(pos-center)*scale;piv=(piv-center)*scale
    offset=piv.copy();offset[pa>=0]-=piv[pa[pa>=0]]
    notes.extend([f'height={target:.3f}', 'contact=foot' if feet is not None else 'contact=mesh'])
    acts=[]
    for sid,tag in [(0,'bn01'),(1,'bd02'),(4,'walk'),(5,'br01'),(9,'bd01'),(16,'ba01'),(51,'ready'),(53,'cast'),(74,'bv01')]:
        x,duration=clips[tag]
        x=x.copy();x[:,:,:3]*=scale;x[:,pa<0,:3]-=center*scale
        if len(x)==1:x=np.repeat(x,2,axis=0)
        if sid in (0,4,5): x=loop(x)
        x[:,:,3:7]=continuous(x[:,:,3:7])
        low,high,floor=measures(pos,j,w,x,pa,piv,feet)
        if sid in (0,4,5,51,53):
            shift=floor
        else:
            # Retain intentional airborne motion, but remove the clip's own
            # initial hover and keep the fallen body above the ground.
            shift=np.minimum(low[:,1],floor[0])
            if sid==1:
                rest=max(1,len(x)//4)
                shift[-rest:]=low[-rest:,1]
        x[:,pa<0,1]-=shift[:,None]
        low[:,1]-=shift;high[:,1]-=shift
        acts.append((sid,np.rint(np.linspace(0,duration,len(x))).astype(int),x,{4:2.5,5:7.}.get(sid,0.),low,high))
    ax=[2,0,1]
    dg=SimpleNamespace(pos=pos[:,ax],nor=nor[:,ax],uv=uv,joints=j.astype('u1'),weights=w8,idx=tri.ravel(),parents=pa,pivots=piv[:,ax])
    # Some folders used to contain TS models. Do not leave a different
    # species or rig in a previously generated editing intermediate.
    intermediate={}
    if intermediate_only or key=='Tsukaimon' or (client/name.lower()/(name+'.gltf')).is_file():
        from convert_ts import gltf
        rig=SimpleNamespace(n=name,par=pa,piv=piv,labels=[f'joint_{i}' for i in range(len(pa))],
                            pos=pos,nor=nor,uv=uv,j=j,w=w8,idx=tri,tex=np.asarray(diffuse))
        labels=['Stand','Death','Walk','Run','CombatWound','AttackUnarmed',
                'ReadySpellDirected','SpellCastDirected','EmoteRoar']
        gltf(rig,[(i,label,t,x,v) for label,(i,t,x,v,_,_) in zip(labels,acts)],intermediate)
        if intermediate_only:return intermediate,notes
    m2,skin,peak=build(name,dg,acts,offset,ranges)
    check_export(m2,skin,dg)
    notes.extend([f'bones={len(pa)}',f'palette={peak}',f'sections={len(ranges)}','skin=OK'])
    return {name+'.m2':m2,name+'00.skin':skin,name+'.blp':body_blp(diffuse),**intermediate},notes

class Blob:
    def __init__(self, header_size):
        self.data = bytearray(header_size)
    def alloc(self, raw, align=4):
        while len(self.data) % align:
            self.data.append(0)
        off = len(self.data); self.data.extend(raw); return off
    def patch(self, off, raw):
        self.data[off:off + len(raw)] = raw


def arr(count, off):
    return struct.pack('<II', count, off)



# Creature 00.skin references from the local 3.3.5 client use 53-slot palettes.
# A vertex in MD20 always contains global skeleton indices. The corresponding
# SKIN properties record contains four indices LOCAL to the draw's bone combo.
PALETTE=53

def partition(tri,j,w):
    # Assign whole triangles to contiguous batches. Keep the authored ordering
    # within each mesh, and duplicate only the lookup entries across seams.
    mask=[sum(1<<int(i) for i in bones[weights>0]) for bones,weights in zip(j,w)]
    start=0
    used=0
    ranges=[]
    for face,(a,b,c) in enumerate(tri.tolist()):
        required=mask[a]|mask[b]|mask[c]
        if (required|used).bit_count()>PALETTE or face-start>=65535//3:
            ranges.append((start,face))
            start=face
            used=0
        used|=required
    ranges.append((start,len(tri)))
    return ranges

def section_size(tri,ranges):
    return sum(len(np.unique(tri[a:b])) for a,b in ranges)

def skin_sections(dg,ranges):
    tri=dg.idx.reshape(-1,3)
    vertices=bytearray();indices=bytearray();properties=bytearray()
    sections=bytearray();batches=bytearray();combo=[]
    peak=0
    for k,(begin,end) in enumerate(ranges):
        faces=tri[begin:end]
        verts,local=np.unique(faces,return_inverse=True)
        first=len(vertices)//2
        if first+len(verts)>65535:raise ValueError('SKIN vertex lookup overflow')
        start=begin*3
        joints=dg.joints[verts]
        active=dg.weights[verts]>0
        palette=np.arange(len(dg.parents))  # identical slots in MD20 and SKIN
        peak=max(peak,len(palette))
        if not 0<len(palette)<=PALETTE:raise ValueError('Invalid local palette size')
        inverse=np.zeros(len(dg.parents),dtype='u1')
        inverse[palette]=np.arange(len(palette))
        props=np.where(active,inverse[joints],0).astype('u1')
        vertices.extend(verts.astype('<u2').tobytes())
        indices.extend((local.ravel()+first).astype('<u2').tobytes())
        properties.extend(props.tobytes())
        pts=dg.pos[verts]
        midpoint=(pts.min(0)+pts.max(0))*.5
        radius=np.linalg.norm(pts-midpoint,axis=1).max()
        influences=int(active.sum(1).max())
        sections.extend(struct.pack('<10H7f',0,start>>16,first,len(verts),
                                    start&65535,faces.size,len(palette),0,
                                    influences,0,*pts.mean(0),*midpoint,radius))
        if not k: combo.extend(palette.tolist())
        # Visible base geoset, one two-sided opaque material, no color animation.
        batches.extend(struct.pack('<Bb11H',16,0,0,k,k,0xffff,0,0,1,0,0,0,0))
    skin=Blob(48)
    struct.pack_into('<4s',skin.data,0,b'SKIN')
    for at,data,stride in [(4,vertices,2),(12,indices,2),(20,properties,4),
                           (28,sections,48),(36,batches,24)]:
        off=skin.alloc(data)
        struct.pack_into('<II',skin.data,at,len(data)//stride,off)
    struct.pack_into('<I',skin.data,44,PALETTE)
    return skin.data,combo,peak

def check_export(m2,skin,dg):
    """Conversion gate on in-memory output. Never open or render installed assets."""
    def require(ok,what):
        if not ok:raise ValueError(what)
    def array(buf,at,fmt):
        count,off=struct.unpack_from('<II',buf,at)
        return np.frombuffer(buf,dtype=fmt,count=count,offset=off)
    nb,bo=struct.unpack_from('<II',m2,44)
    nv,vo=struct.unpack_from('<II',m2,60)
    w=np.ndarray((nv,4),np.uint8,m2,vo+12,strides=(48,1))
    j=np.ndarray((nv,4),np.uint8,m2,vo+16,strides=(48,1))
    require(np.all(w.sum(1)==255) and np.all(j<nb) and not j[w==0].any(),'Vertex weights or global joint IDs')
    require(np.isfinite(dg.pos).all() and np.isfinite(dg.nor).all() and np.isfinite(dg.uv).all(),'Nonfinite geometry')
    parents=np.ndarray(nb,'<i2',m2,bo+8,strides=(88,))
    require(np.all((parents>=-1)&(parents<np.arange(nb))),'Bone hierarchy')
    combos=array(m2,120,'<u2')
    lookup=array(skin,4,'<u2')
    triangles=array(skin,12,'<u2')
    props=array(skin,20,'4u1')
    sections=array(skin,28,'V48')
    batches=array(skin,36,'V24')
    require(nb<=PALETTE and np.array_equal(combos,np.arange(nb)) and
            np.array_equal(props,j[lookup]),'Nonidentity SKIN shader slots')
    require(len(lookup)==len(props) and len(sections)==len(batches)>0,'Missing skin data')
    require(np.all(lookup<nv) and np.all(triangles<len(lookup)) and np.array_equal(lookup[triangles],dg.idx),'Triangle remap')
    require(tuple(array(m2,112,'2u2')[0])==(4,0),'Invisible material')
    used=0
    for k,raw in enumerate(sections):
        sid,level,sv,nv,si,ni,bcount,base,inf,center=struct.unpack_from('<10H',raw)
        si+=level<<16
        idx=triangles[si:si+ni]
        require(si==used and ni and ni%3==0 and len(idx)==ni and idx.min()>=sv and idx.max()<sv+nv,'Section index range')
        used+=ni
        pal=combos[base:base+bcount]
        require(0<bcount<=PALETTE and len(pal)==bcount and np.all(pal<nb),'Section palette')
        vs=lookup[sv:sv+nv];local=props[sv:sv+nv]
        mask=w[vs]>0
        require(len(vs)==nv and inf==mask.sum(1).max() and not local[~mask].any(),'Section influences')
        require(np.all(local<bcount) and np.array_equal(pal[local[mask]],j[vs][mask]),'Unresolved skin joint')
        batch=struct.unpack_from('<Bb11H',batches[k])
        require(sid==0 and batch==(16,0,0,k,k,65535,0,0,1,0,0,0,0),'Hidden or missing geoset')
    require(used==len(triangles) and used>0,'Partial draw')
    collision=np.frombuffer(m2,dtype='<f4',count=6,offset=188)
    require(np.isfinite(collision).all() and np.all(collision[3:]>collision[:3]),'Empty Stand bounds')

def build(name,dg,actions,offset,ranges):
    B=len(offset);ax=[2,0,1]
    skin,combo,peak=skin_sections(dg,ranges)
    NB=B;SEQS=[];bone_tracks=[[] for _ in range(B)]
    for sid,tm,x,speed,lo,hi in actions:
        if not (np.isfinite(x).all() and np.isfinite(lo).all() and np.isfinite(hi).all()
                and np.all(x[:,:,7:]>0) and np.all(np.diff(tm)>0)
                and np.all(np.linalg.norm(x[:,:,3:7],axis=-1)>.99)):
            raise ValueError(f'Unsafe transform or timing in sequence {sid}')
        t=(x[:,:,:3]-offset)[:,:,ax];q=x[:,:,[5,3,4,6]];sc=x[:,:,[9,7,8]]
        v=np.stack((lo[:,ax],hi[:,ax]),1)
        if sid==0:collision=(v[0,0],v[0,1])
        SEQS.append(dict(id=sid,duration=int(tm[-1]),movespeed=speed,low=v.min((0,1))-.025,high=v.max((0,1))+.025))
        for b in range(B):bone_tracks[b].append((tm,t[:,b],q[:,b],sc[:,b]))
    NS=len(SEQS)


    blob = Blob(0x130)
    name_bytes = (name + '\0').encode()
    name_off = blob.alloc(name_bytes)
    texname = f'Creature\\Digimon\\{name}\\{name}.blp\0'.encode()
    texname_off = blob.alloc(texname)

    def write_track(per_seq_values, packer):
        time_arrays, val_arrays = [], []
        for times, vals in per_seq_values:
            if len(times)>1 and (vals==vals[0]).all():
                times=times[:1];vals=vals[:1]
            toff = blob.alloc(np.asarray(times,dtype='<u4').tobytes()) if len(times) else 0
            if packer is pack_vec3: raw=np.asarray(vals,dtype='<f4').tobytes()
            elif packer is pack_compquat: raw=np.rint(np.clip((np.asarray(vals)+1)*32767.5,0,65535)).astype('<u2').tobytes()
            else: raw=b''.join(packer(v) for v in vals)
            voff=blob.alloc(raw)
            time_arrays.append(arr(len(times), toff))
            val_arrays.append(arr(len(vals), voff))
        t_outer = blob.alloc(b''.join(time_arrays))
        v_outer = blob.alloc(b''.join(val_arrays))
        return struct.pack('<HH', 1, 0xFFFF) + arr(NS, t_outer) + arr(NS, v_outer)

    def pack_vec3(v):
        return struct.pack('<fff', *v)
    def pack_compquat(q):
        return struct.pack('<HHHH', *[max(0, min(65535, int(round((c + 1) / 2 * 65535))))
                                      for c in q])
    def pack_fixed16(v):
        return struct.pack('<H', v)

    bone_raw = []
    for b in range(NB):
        tr = write_track([(bone_tracks[b][s][0], bone_tracks[b][s][1])
                          for s in range(NS)], pack_vec3)
        ro = write_track([(bone_tracks[b][s][0], bone_tracks[b][s][2])
                          for s in range(NS)], pack_compquat)
        sc = write_track([(f[0],f[3]) for f in bone_tracks[b]],pack_vec3)
        bone_raw.append(struct.pack('<iIhHI', -1, 0x200, dg.parents[b], 0, 0)
                        + tr + ro + sc + struct.pack('<fff', *dg.pivots[b]))
    assert len(bone_raw[0]) == 88
    bones_off = blob.alloc(b''.join(bone_raw))

    bmin, bmax = np.min([s['low'] for s in SEQS],0),np.max([s['high'] for s in SEQS],0)
    center = (bmin + bmax) / 2
    radius = float(np.linalg.norm(bmax - center))
    seq_raw = b''
    for seq in SEQS:
        seq_raw += struct.pack('<HHIfIhHII', seq['id'], 0, seq['duration'],
                               seq['movespeed'], flags(seq['id']), 32767, 0, 0, 0)
        seq_raw += struct.pack('<I', 150)
        seq_raw += struct.pack('<ffffff', *seq['low'], *seq['high'])
        seq_raw += struct.pack('<f', radius)
        seq_raw += struct.pack('<hH', -1, 0)
    assert len(seq_raw) == 64 * NS
    seq_off = blob.alloc(seq_raw)

    lookup = [-1] * 127
    for i, seq in enumerate(SEQS):
        j = seq['id'] % len(lookup); stride = 1
        while lookup[j] != -1:
            j = (j + stride * stride) % len(lookup); stride += 1
        lookup[j] = i
    seq_lookup_off = blob.alloc(struct.pack('<127h', *lookup))
    key_bone_off = blob.alloc(struct.pack('<27h', 0, *([-1] * 26)))

    vert_raw = bytearray()
    for i in range(len(dg.pos)):
        u, v = dg.uv[i]
        vert_raw += struct.pack('<fff', *dg.pos[i])
        vert_raw += bytes(dg.weights[i]) + bytes(dg.joints[i])
        vert_raw += struct.pack('<fff', *dg.nor[i])
        vert_raw += struct.pack('<ffff', u, v, u, v)
    assert len(vert_raw) == 48 * len(dg.pos)
    verts_off = blob.alloc(vert_raw)

    tex_off = blob.alloc(struct.pack('<II', 0, 0) + arr(len(texname), texname_off))
    mat_off = blob.alloc(struct.pack('<HH', 0x04, 0))  # two-sided, opaque
    bone_combo_off = blob.alloc(np.asarray(combo,dtype='<u2').tobytes())
    tex_combo_off = blob.alloc(struct.pack('<H', 0))
    tex_map_off = blob.alloc(struct.pack('<h', 0))
    weight_track = write_track([([0], [0x7FFF]) for _ in range(NS)], pack_fixed16)
    weights_off = blob.alloc(weight_track)
    weight_combo_off = blob.alloc(struct.pack('<H', 0))
    static_uv = blob.alloc(struct.pack('<H', 0xffff))  # static UV lookup for batch 0

    h = bytearray(0x130)
    struct.pack_into('<4sI', h, 0, b'MD20', 264)
    struct.pack_into('<II', h, 0x08, len(name_bytes), name_off)
    struct.pack_into('<I', h, 0x10, 0)
    struct.pack_into('<II', h, 0x1C, NS, seq_off)
    struct.pack_into('<II', h, 0x24, len(lookup), seq_lookup_off)
    struct.pack_into('<II', h, 0x2C, NB, bones_off)
    struct.pack_into('<II', h, 0x34, 27, key_bone_off)
    struct.pack_into('<II', h, 0x3C, len(dg.pos), verts_off)
    struct.pack_into('<I', h, 0x44, 1)                    # skin profiles
    struct.pack_into('<II', h, 0x50, 1, tex_off)
    struct.pack_into('<II', h, 0x58, 1, weights_off)
    struct.pack_into('<II', h, 0x60, 0, 0)                # texture transforms: none
    struct.pack_into('<II', h, 0x70, 1, mat_off)
    struct.pack_into('<II', h, 0x78, len(combo), bone_combo_off)
    struct.pack_into('<II', h, 0x80, 1, tex_combo_off)
    struct.pack_into('<II', h, 0x88, 1, tex_map_off)
    struct.pack_into('<II', h, 0x90, 1, weight_combo_off)
    struct.pack_into('<II', h, 0x98, 1, static_uv)        # no transform
    struct.pack_into('<ffffff', h, 0xA0, *bmin, *bmax)
    struct.pack_into('<f', h, 0xB8, radius)
    struct.pack_into('<ffffff', h, 0xBC, *collision[0], *collision[1])
    struct.pack_into('<f', h, 0xD4, np.linalg.norm(collision[1]-collision[0])/2)
    blob.patch(0, bytes(h))
    return blob.data,skin,peak

def process(row):
    i,key,name,icon=row
    name=name.replace(' ','')
    folder=client/name.lower()
    stage=level(int(i),key)
    model=folder/(name+'.m2')
    existing=model.exists() and not overwrite and '--retry-failed' not in sys.argv[5:]
    files,notes=({},[]) if existing else convert(name,key,stage)
    portrait=folder/('INV_Digimon_'+name+'.blp')
    if key in ('PawnChessmonB','PawnChessmonW','Tsukaimon') or not portrait.is_file():
        files[portrait.name]=encode(dds(src/icon).transpose(Image.Transpose.FLIP_TOP_BOTTOM))
    if key in ('PawnChessmonB','PawnChessmonW'):
        alias={'PawnChessmonB':'PawnChessmonBlack','PawnChessmonW':'PawnChessmonWhite'}[key]
        files['INV_Digimon_'+alias+'.blp']=files[portrait.name]
    folder.mkdir(exist_ok=True)
    for file in sorted(files,key=lambda f:f.endswith('.m2')):
        (folder/file).write_bytes(files[file])
    return ('REUSE' if existing else 'OK',stage,notes)
def main():
    requested=[row for row in rows if int(row[0])!=980321]
    output=repo/'docs/PACK_CONVERSION.log'
    completed=set()
    if output.exists() and not overwrite:
        completed={l.split()[1] for l in output.read_text().splitlines() if l.startswith(('OK ','REUSE '))}
    jobs=[row for row in requested if row[0] not in completed]
    with output.open('w' if overwrite else 'a',encoding='utf-8',buffering=1) as log, ProcessPoolExecutor(max_workers=int(os.environ.get('DIGIMON_WORKERS','5'))) as pool:
        tasks={pool.submit(process,row):row for row in jobs}
        for count,future in enumerate(as_completed(tasks),1):
            i,key,name,icon=tasks[future]
            name=name.replace(' ','')
            try:
                status,stage,notes=future.result()
                completed.add(i)
                print(status,i,name,'level='+str(stage),*notes,file=log)
            except Exception as e:
                msg=' '.join(str(e).split())[:140]
                print('FAIL',i,name,type(e).__name__,msg,file=log)
                print('FAIL',i,name,type(e).__name__,msg,flush=True)
            if count%40==0:print('Processed',count,'of',len(tasks),flush=True)
    # Last outcome for each ID, while retaining corrective notes.
    by_id={l.split()[1]:l for l in output.read_text().splitlines() if l.startswith(('FAIL ','OK ','REUSE '))}
    by_id['980321']='SKIP 980321 ViximonSmoke effect only, no model, no registration'
    for i,note in [('980085','interpolated invalid death rotation samples'),('980165','reduced to skin vertex limit'),('980261','reduced to skin vertex limit')]:
        if by_id.get(i,'').startswith('OK ') and note not in by_id[i]: by_id[i]+=' '+note
    output.write_text(''.join(by_id[k]+'\n' for k in sorted(by_id)),encoding='utf-8')
    failed=[n for i,k,n,ic in requested if i not in completed]
    fixes=[text for text in by_id.values() if text.startswith('OK ')]
    def field(l,key):
        return int(next((v.split('=')[1] for v in l.split() if v.startswith(key+'=')),0))
    print('Skin gates',sum('skin=OK' in line for line in fixes),'multiple sections',sum(field(l,'sections')>1 for l in fixes),
          'max palette',max((field(l,'palette') for l in fixes),default=0))
    print('Wing idles:',[l.split()[2] for l in fixes if 'wings=' in l])
    print('Hidden props:',[l.split()[2] for l in fixes if 'hidden-props' in l])
    for l in fixes:
        if l.split()[2] in ('Allomon','Akatorimon','Amphimon','Amaterasumon','AncientMermaimon','AgumonX'):print(l)
    print('Complete',len(completed),'failed',len(failed),failed)
    if failed: raise SystemExit(1)
if __name__=='__main__': main()

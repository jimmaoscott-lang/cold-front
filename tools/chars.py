import bpy,bmesh,math,glob,re,sys
from mathutils import Vector as V,Matrix as M,Quaternion as Q
sys.argv=sys.argv[:1];OUT='/home/claude/cold-front/people/'
FACE=re.compile('eye|lip|mouth|jaw|tongue|cheek|brow|nostril|face|Nub',re.I)
def load_anim(f):
    before=set(bpy.data.objects);bpy.ops.import_scene.fbx(filepath=f'/root/work/anim/{f}.fbx',use_anim=True);new=[o for o in bpy.data.objects if o not in before];ar=[o for o in new if o.type=='ARMATURE'][0]
    act=ar.animation_data.action;a,b=[int(x) for x in act.frame_range];S=[];rest={x.name:(ar.matrix_world@x.matrix_local).to_quaternion() for x in ar.data.bones};rp={x.name:(ar.matrix_world@x.matrix_local).translation.copy() for x in ar.data.bones}
    sc=bpy.context.scene
    for fr in range(a,min(b,a+30*7)+1,2):
        sc.frame_set(fr);S.append({p.name:((ar.matrix_world@p.matrix).to_quaternion(),(ar.matrix_world@p.matrix).translation.copy()) for p in ar.pose.bones})
    for o in new:bpy.data.objects.remove(o)
    return S,rest,rp,(b-a)/30
def go(name,src,sex,clips,dec=1.0,extra=None):
    bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;sc.render.fps=30
    bpy.ops.import_scene.gltf(filepath=f'/root/work/gt/ch/{src}.glb')
    for o in list(bpy.data.objects):
        if o.name.startswith('Icosphere'):bpy.data.objects.remove(o)
    ar=[o for o in bpy.data.objects if o.type=='ARMATURE'][0];ms=[o for o in bpy.data.objects if o.type=='MESH'];ar.animation_data_clear()
    for p in ar.pose.bones:p.custom_shape=None
    for o in ms:
        o.shape_key_clear();
        for i,m in enumerate(o.data.materials):
            k='head' if 'head' in m.name else 'hair' if 'opacity' in m.name else 'body';o.data.materials[i]=bpy.data.materials.get(k) or bpy.data.materials.new(k)
    bpy.ops.object.select_all(action='DESELECT')
    for o in ms:o.select_set(True)
    bpy.context.view_layer.objects.active=ms[0];bpy.ops.object.join() if len(ms)>1 else None;me=bpy.context.view_layer.objects.active;me.name=name
    for u in list(me.data.uv_layers)[1:]:me.data.uv_layers.remove(u)
    if dec<1:
        d=me.modifiers.new('d','DECIMATE');d.ratio=dec;bpy.ops.object.modifier_move_to_index(modifier='d',index=0);bpy.ops.object.modifier_apply(modifier='d')
    W=ar.matrix_world;hb=[b for b in ar.data.bones if b.name.endswith('Head')][0];hp=W@hb.matrix_local.translation
    zs=[(me.matrix_world@v.co) for v in me.data.vertices];top=max(z.z for z in zs);hv=[z for z in zs if z.z>hp.z+.03];cy=sum(z.y for z in hv)/len(hv);cx=sum(z.x for z in hv)/len(hv);
    # facing direction: toes
    ft=[z for z in zs if z.z<.05];fy=sum(z.y for z in ft)/len(ft);an=[z for z in zs if .10<z.z<.16];ay=sum(z.y for z in an)/len(an);fwd=1 if fy>ay else -1;print(name,'top',round(top,2),'head',round(hp.z,2),'fwd',fwd,'polys',len(me.data.polygons),[b.name for b in ar.data.bones][:3])
    rx=max(abs(z.x-cx) for z in hv if z.z>hp.z+.09);ry=(max(z.y for z in hv if z.z>hp.z+.13)-min(z.y for z in hv if z.z>hp.z+.13))/2;ex=[]
    def lathe(rings,mat,open_=False):   # rings: (rx,ry,y offset forward,z)
        n=22;v=[];f=[]
        for a,b,dy,z in rings:v+=[(cx+a*math.cos(2*math.pi*i/n),cy+fwd*dy+b*math.sin(2*math.pi*i/n),z) for i in range(n)]
        for r in range(len(rings)-1):f+=[(r*n+i,r*n+(i+1)%n,(r+1)*n+(i+1)%n,(r+1)*n+i) for i in range(n)]
        if not open_:f.append(tuple(range((len(rings)-1)*n,len(rings)*n)))
        m=bpy.data.meshes.new('x');m.from_pydata(v,[],f);o=bpy.data.objects.new('x',m);bpy.context.collection.objects.link(o);u=m.uv_layers.new(name=me.data.uv_layers[0].name)
        for p in m.polygons:
            p.use_smooth=True
            for l in p.loop_indices:q=m.vertices[m.loops[l].vertex_index].co;u.data[l].uv=(q.x*3,q.z*3+q.y*2)
        m.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat));return o
    if extra=='cap' or extra=='fcap':
        z=top-.058;o=lathe([(rx*.98,ry*1.0,0,z-.022),(rx*1.03,ry*1.05,0,z),(rx*1.20,ry*1.17,.012,z+.020),(rx*1.19,ry*1.15,.012,z+.038),(rx*.92,ry*.90,.002,z+.060),(rx*.3,ry*.3,.0,z+.067)] if extra=='cap' else [(rx*1.0,ry*1.02,0,z-.03),(rx*1.04,ry*1.06,0,z),(rx*1.03,ry*1.05,-.005,z+.045),(rx*.8,ry*.85,-.01,z+.068),(rx*.2,ry*.2,-.01,z+.072)],'hat');ex.append((o,hb.name))
        pk=bpy.data.meshes.new('p');n=9;v=[];f=[]
        for i in range(n):
            a=math.pi*(.16+.68*i/(n-1));
            for e,dz in((1.0,0),(1.42,-.018)):v.append((cx+rx*1.0*e**.35*math.cos(a),cy+fwd*(ry*e*math.sin(a)+.004),z-.020+dz*math.sin(a)))
        f=[(2*i,2*i+1,2*i+3,2*i+2) for i in range(n-1)];pk.from_pydata(v,[],f);o=bpy.data.objects.new('p',pk);bpy.context.collection.objects.link(o);pk.uv_layers.new(name=me.data.uv_layers[0].name);pk.materials.append(bpy.data.materials['hat']);ex.append((o,hb.name))
    if extra=='fedora':
        z=top-.055;ex.append((lathe([(rx*1.02,ry*1.03,0,z),(rx*1.75,ry*1.62,0,z+.004),(rx*1.78,ry*1.65,0,z+.012),(rx*1.05,ry*1.06,0,z+.016),(rx*1.0,ry*1.02,0,z+.08),(rx*.80,ry*.9,.0,z+.112),(rx*.45,ry*.7,0,z+.100)],'hat'),hb.name))
    if extra=='scarf':
        o=lathe([(rx*.80,ry*.72,-.045,hp.z-.035),(rx*1.02,ry*.98,-.026,hp.z+.03),(rx*1.13,ry*1.08,-.018,hp.z+.10),(rx*1.10,ry*1.08,-.012,top-.05),(rx*.8,ry*.82,-.010,top-.003),(rx*.25,ry*.25,-.010,top+.012)],'hat');bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.delete(bm,geom=[q for q in bm.faces if (q.calc_center_median().y-cy)*fwd>ry*.35 and q.calc_center_median().z<top-.055],context='FACES');bm.to_mesh(o.data);bm.free();ex.append((o,hb.name))
    if extra=='skirt':
        bl=[b for b in ar.data.bones if b.name.endswith('Pelvis')][0];pz=(W@bl.matrix_local.translation).z;kn=[b for b in ar.data.bones if b.name.endswith('L Calf')][0];kz=(W@kn.matrix_local.translation).z;bd=[z for z in zs if abs(z.z-pz-.05)<.03];rx2=max(abs(z.x-cx) for z in bd if abs(z.x-cx)<.25);yy=[z.y for z in bd if abs(z.x-cx)<.12];by=(max(yy)+min(yy))/2;ry2=(max(yy)-min(yy))/2
        n=40;v=[];f=[];R=8
        for r in range(R):
            t=r/(R-1);z=pz+.09+(kz-.03-pz-.09)*t
            for i in range(n):a=2*math.pi*i/n;pl=1+.055*t*math.cos(a*10);k=1.05+.52*t**.8;v.append((cx+rx2*k*pl*math.cos(a),by+(ry2*(1.06+.75*t**.8))*pl*math.sin(a),z))
        for r in range(R-1):f+=[(r*n+(i+1)%n,r*n+i,(r+1)*n+i,(r+1)*n+(i+1)%n) for i in range(n)]
        m=bpy.data.meshes.new('sk');m.from_pydata(v,[],f);o=bpy.data.objects.new('sk',m);bpy.context.collection.objects.link(o);u=m.uv_layers.new(name=me.data.uv_layers[0].name)
        for p in m.polygons:
            p.use_smooth=True
            for l in p.loop_indices:q=m.loops[l].vertex_index;u.data[l].uv=((q%n)/n*4,(q//n)/R*2)
        m.materials.append(bpy.data.materials.new('skirt'));g=[ar.data.bones[x].name for x in(bl.name,)]
        th={s:[b for b in ar.data.bones if b.name.endswith(s+' Thigh')][0].name for s in 'LR'};lx=(W@ar.data.bones[th['L']].matrix_local.translation).x
        G={k:o.vertex_groups.new(name=k) for k in(bl.name,th['L'],th['R'])}
        for i,q in enumerate(v):
            t=(i//n)/(R-1);s=max(-1,min(1,(q[0]-cx)/(rx2*.7)))*(1 if lx>cx else -1);w=min(.85,t*1.0);G[bl.name].add([i],1-w,'REPLACE');G[th['L']].add([i],w*(.5+.5*s),'REPLACE');G[th['R']].add([i],w*(.5-.5*s),'REPLACE')
        ex.append((o,None))
    if name=='girl':
        for k in(-1,1):   # two braids with ribbons
            v=[];f=[];n=8;N=30;P=[]
            for i in range(N):
                t=i/(N-1);P.append((cx+k*(rx*.80+.020*math.sin(t*2.2)),cy-fwd*(ry*.38-.050*t*1.7),hp.z+.115-.265*t,.0165*(1-.35*t)*(1+.26*abs(math.sin(t*math.pi*7)))*(1.25 if t>.93 else 1)))
            for x,y,z,r in P:v+=[(x+r*math.cos(2*math.pi*j/n)*1.15,y+r*math.sin(2*math.pi*j/n),z) for j in range(n)]
            f=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(N-1) for j in range(n)]+[tuple(range(n)),tuple(range((N-1)*n,N*n))]
            m=bpy.data.meshes.new('b');m.from_pydata(v,[],f);o=bpy.data.objects.new('b',m);bpy.context.collection.objects.link(o);u=m.uv_layers.new(name=me.data.uv_layers[0].name)
            for q in m.polygons:
                q.use_smooth=True
                for l in q.loop_indices:c=m.vertices[m.loops[l].vertex_index].co;u.data[l].uv=(c.x*3,c.z*3)
            m.materials.append(bpy.data.materials.get('braid') or bpy.data.materials.new('braid'));ex.append((o,hb.name))
    for o,bn in ex:
        if bn:o.vertex_groups.new(name=bn).add(range(len(o.data.vertices)),1,'REPLACE')
        o.data.transform(me.matrix_world.inverted()@o.matrix_world);o.matrix_world=me.matrix_world.copy()
    if ex:
        bpy.ops.object.select_all(action='DESELECT')
        for o,_ in ex:o.select_set(True)
        me.select_set(True);bpy.context.view_layer.objects.active=me;bpy.ops.object.join()
    # ---- retarget
    ar.animation_data_create();bones=[b for b in ar.data.bones];Wq=W.to_quaternion();Wi=W.inverted();rest={b.name:(W@b.matrix_local).to_quaternion() for b in bones}
    for cn,fn in clips.items():
        S,sr,sp,dur=load_anim(fn);root=[b.name for b in bones if b.parent is None or b.name.endswith('Pelvis')];act=bpy.data.actions.new(cn);ar.animation_data.action=act
        pel=[n for n in sr if n.endswith('Pelvis')][0];tp=[b for b in bones if b.name.endswith('Pelvis')][0];sca=(W@tp.matrix_local.translation).z/sp[pel].z;N=len(S);bl_=min(10,N//4)
        if fn==list(clips.values())[0]:print('  bones matched',sum(b.name in sr for b in bones),'of',len(bones),'scale',round(sca,2),'rest diff',round(max(math.degrees((sr[b.name]@rest[b.name].inverted()).angle) for b in bones if b.name in sr and 'Finger' not in b.name),1))
        for k in range(N-bl_):
            pose={};fr=k*2
            for b in bones:
                lr=(b.parent.matrix_local.inverted()@b.matrix_local) if b.parent else b.matrix_local.copy();base=(pose[b.parent.name] if b.parent else M())@lr
                if b.name in sr and not FACE.search(b.name):
                    d=S[k][b.name][0]@sr[b.name].inverted()
                    if k>=N-2*bl_:   # ease the end of the clip into its start so it loops
                        u=(k-(N-2*bl_))/bl_;d2=S[max(0,k-(N-bl_)+0)][b.name][0]@sr[b.name].inverted();d=d.slerp(d2,u*u*(3-2*u)) if d.dot(d2)>=0 else d.slerp(-d2,u*u*(3-2*u))
                    des=(Wi.to_quaternion()@(d@sr[b.name]));loc=base.translation
                    if b is tp:
                        off=(S[k][pel][1]-sp[pel])*sca
                        if k>=N-2*bl_:u=(k-(N-2*bl_))/bl_;off=off.lerp((S[max(0,k-(N-bl_))][pel][1]-sp[pel])*sca,u*u*(3-2*u))
                        off.x*=.4;off.y*=.4;loc=Wi@((W@b.matrix_local.translation)+off)
                    full=M.Translation(loc)@des.to_matrix().to_4x4()@M.Diagonal(b.matrix_local.to_scale()).to_4x4()
                else:full=base
                pose[b.name]=full;ba=base.inverted()@full;pb=ar.pose.bones[b.name]
                if b.name in sr and not FACE.search(b.name):
                    pb.rotation_mode='QUATERNION';q=ba.to_quaternion();
                    if k and pb.rotation_quaternion.dot(q)<0:q=-q
                    pb.rotation_quaternion=q;pb.keyframe_insert('rotation_quaternion',frame=fr)
                    if b is tp:pb.location=ba.translation;pb.keyframe_insert('location',frame=fr)
        act.use_fake_user=True;tr=ar.animation_data.nla_tracks.new();tr.name=cn;st=tr.strips.new(cn,0,act);tr.mute=True;ar.animation_data.action=None
    bpy.ops.object.select_all(action='DESELECT');ar.select_set(True);me.select_set(True)
    bpy.ops.export_scene.gltf(filepath=OUT+name+'.glb',use_selection=True,export_yup=True,export_materials='EXPORT',export_animations=True,export_animation_mode='NLA_TRACKS',export_morph=False,export_optimize_animation_size=True,export_force_sampling=False,export_all_influences=False,export_def_bones=False)
K=lambda s:dict(cheer1=f'{s}_cheer_01',cheer2=f'{s}_cheer_03',cheer3=f'{s}_cheer_05',wave=f'{s}_wave_01',look=f'{s}_idle_look_around_01')
A=lambda s:dict(clap=f'{s}_claphands_01',wave=f'{s}_wave_01',cheer1=f'{s}_cheer_04',idle=f'{s}_idle_neutral_01',look=f'{s}_idle_look_around_01')
L=dict(boy=('Male_Child_01','m',K('m'),1,'cap'),girl=('Female_Child_01','f',K('f'),1,'skirt'),crew=('Male_Adult_14','m',A('m'),.6,'fcap'),manA=('Male_Adult_02','m',A('m'),.45,'fedora'),manB=('Business_Male_04','m',A('m'),.45,'fedora'),manC=('Male_Adult_03','m',A('m'),.45,'cap'),womA=('Female_Adult_02','f',A('f'),.42,'scarf'),womB=('Female_Adult_15','f',A('f'),.42,None),womC=('Business_Female_03','f',A('f'),.42,'scarf'))
for n,a in L.items():go(n,*a)

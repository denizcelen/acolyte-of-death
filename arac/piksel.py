# YÖNTEM ÖRNEĞİ (24 Ara 2026, denendi): 3D parça iskelet -> kenar yumuşatmasız küçük basım -> 3 tonlu piksel kare + dış çizgi.
# Çalıştır: /opt/b3d/v/bin/python arac/piksel.py <çıktı.png>   Silah ayrı parça: aynı hareket, başka silah.
import bpy, math, sys, time, numpy as np
from mathutils import Vector, Matrix
from PIL import Image
W,H,PX=208,136,26.0   # kare boyu; 1 birim = 26 piksel (karakter ~50 piksel). Uzun silah sığmalı, ayak altında ~18 piksel pay var
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene
sc.render.engine='CYCLES'; sc.cycles.samples=1; sc.cycles.use_denoising=False; sc.cycles.pixel_filter_type='BOX'; sc.cycles.filter_width=.01; sc.cycles.max_bounces=0
sc.render.resolution_x,sc.render.resolution_y=W,H; sc.render.film_transparent=True; sc.view_settings.view_transform='Raw'; sc.render.image_settings.color_mode='RGBA'
c=bpy.data.cameras.new('c'); c.type='ORTHO'; c.ortho_scale=W/PX; cam=bpy.data.objects.new('c',c); sc.collection.objects.link(cam); cam.location=(.25,-10,H/PX/2-.75); cam.rotation_euler=(math.pi/2,0,0); sc.camera=cam
def mat(ad,tonlar):
    m=bpy.data.materials.new(ad); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; n.clear()
    g=n.new('ShaderNodeNewGeometry'); d=n.new('ShaderNodeVectorMath'); d.operation='DOT_PRODUCT'; d.inputs[1].default_value=Vector((.45,-.5,.75)).normalized()
    r=n.new('ShaderNodeValToRGB'); r.color_ramp.interpolation='CONSTANT'; e=r.color_ramp.elements; e[0].position=0; e[1].position=.12
    if len(tonlar)>2: e.new(.62)
    for i,h in enumerate(tonlar): e[i].color=(*[((h>>s)&255)/255 for s in(16,8,0)],1)
    em=n.new('ShaderNodeEmission'); o=n.new('ShaderNodeOutputMaterial')
    l.new(g.outputs['Normal'],d.inputs[0]); l.new(d.outputs['Value'],r.inputs[0]); l.new(r.outputs[0],em.inputs[0]); l.new(em.outputs[0],o.inputs[0]); return m
M=dict(zirh=mat('z',[0x2a2146,0x4b3d78,0x8674b8]),koyu=mat('k',[0x15122a,0x2a2248,0x463a70]),kemik=mat('km',[0x6e6478,0xc4b8a8,0xf4ecd8]),gece=mat('g',[0x0a0816,0x0a0816,0x0a0816]),ruh=mat('r',[0x58e8e0,0x8cf8ee,0xc8fffa]),ten=mat('t',[0x7a4a3c,0xc98a62,0xf0c49a]),pelerin=mat('p',[0x4a1a3a,0x8e2b4e,0xd0506a]),altin=mat('a',[0x7a4a1e,0xd09030,0xffe08a]),celik=mat('c',[0x6a7a9a,0xc8d8ea,0xffffff]),ahsap=mat('h',[0x3c2620,0x6e4632,0xa07048]))
def koni(ad,r0,r1,m,kare=False):
    bpy.ops.mesh.primitive_cone_add(vertices=4 if kare else 16,radius1=r0,radius2=r1,depth=1); o=bpy.context.object; o.name=ad; o.data.materials.append(M[m])
    if not kare:
        for p in o.data.polygons: p.use_smooth=True
    return o
def kure(ad,r,m,olc=(1,1,1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=r); o=bpy.context.object; o.scale=olc; o.data.materials.append(M[m]); bpy.ops.object.shade_smooth(); o['s']=olc; return o
P={}
for y in 'sa': # sağ / arka
    m='zirh' if y=='s' else 'koyu'
    P['ust'+y]=koni('u',.12,.1,m);P['on'+y]=koni('o',.11,.13,m);P['el'+y]=kure('e',.1,'kemik');P['omuz'+y]=kure('om',.17,'kemik' if y=='s' else 'koyu',(1.1,1,.85))
    P['but'+y]=koni('b',.15,.12,'koyu');P['bal'+y]=koni('l',.12,.14,m);P['ayak'+y]=kure('a',.13,m,(1.5,1,.7))
P['govde']=koni('g',.2,.3,'zirh');P['bel']=koni('be',.24,.2,'kemik');P['etek']=koni('et',.36,.22,'zirh');P['goz1']=kure('g1',.045,'ruh',(.8,1,1.3));P['goz2']=kure('g2',.04,'ruh',(.7,1,1.2));P['bas']=kure('ba',.27,'zirh',(1,1,1.05));P['yuz']=kure('y',.21,'gece',(.8,1,.95));P['tepe']=koni('t',.24,.01,'zirh')
for i in range(4): P['pel%d'%i]=koni('p%d'%i,.13+.045*i,.17+.045*i,'pelerin')
SIL={'tirpan':[('ahsap',(-.5,0),(1.05,0),.04,.04),('celik',(1.02,-.08),(1.1,.3),.1,.1),('celik',(1.1,.26),(.98,.58),.1,.075),('celik',(.98,.55),(.7,.84),.075,.005)],'mizrak':[('ahsap',-.8,1.3,.035,.035),('altin',1.25,1.34,.08,.08),('celik',1.34,1.8,.11,.005)],'balta':[('ahsap',-.25,1.05,.045,.045),('celik',.72,1.05,.34,.2)]}
S={k:[(koni(k,a[3],a[4],a[0],a[0]=='celik'),a[1],a[2]) for a in v] for k,v in SIL.items()}
def koy(o,a,b,yas=1):
    a,b=Vector(a),Vector(b); d=b-a; q=d.to_track_quat('Z','Y').to_matrix().to_4x4(); o.matrix_world=Matrix.Translation((a+b)/2)@q@Matrix.Diagonal((1,yas,d.length,1))
def nok(o,p): o.matrix_world=Matrix.Translation(p)@Matrix.Diagonal((*o['s'],1))
def yon(a,boy): a=math.radians(a); return Vector((math.sin(a),0,-math.cos(a)))*boy   # 0 = aşağı, 90 = ileri
# pozlar: kalça x,z · gövde eğimi · sağ kol(omuz,dirsek) · sol kol · sağ bacak(but,diz) · sol bacak · silah açısı (90 ileri, 180 yukarı) · pelerin
A=dict(bekle=[0,.86,6,20,70,-10,40,18,-14,-14,-22,118,-12],kur=[-.12,.80,-14,-120,-60,40,70,30,-6,-30,-50,235,8],vur=[.22,.72,26,95,100,-40,-10,62,2,-38,-44,92,-60],son=[.26,.70,32,40,20,-55,-30,64,0,-42,-46,20,-72],
 kur2=[.2,.72,22,-20,-60,-30,10,55,0,-36,-44,-45,-50],vur2=[.3,.78,2,120,140,-50,-20,50,-4,-30,-40,150,-40],kur3=[.05,.9,-18,175,200,120,170,34,-30,-10,-70,250,30],vur3=[.42,.62,40,70,60,60,70,78,10,-50,-60,62,-80],son3=[.44,.58,46,55,40,45,50,80,12,-52,-62,35,-60])
def poz(v,sil):
    x,z,eg,o1,d1,o2,d2,b1,z1,b2,z2,sa,pe=v; k=Vector((x,0,z)); g=k-yon(eg*-1,.0)+Vector((math.sin(math.radians(eg)),0,math.cos(math.radians(eg))))*.62
    koy(P['bel'],k+Vector((0,0,-.08)),k+(g-k)*.25); koy(P['govde'],k+(g-k)*.15,g,.8)
    ba=g+(g-k).normalized()*.3+Vector((.05,0,0)); nok(P['bas'],ba); nok(P['yuz'],ba+Vector((.12,-.12,-.03))); nok(P['goz1'],ba+Vector((.17,-.36,.0))); nok(P['goz2'],ba+Vector((.27,-.34,.0))); koy(P['tepe'],ba+Vector((-.06,0,.1)),ba+Vector((-.42,0,.36))); koy(P['etek'],k+Vector((-.05,0,-.36)),k+Vector((0,0,.08)),.8)
    for y,o,d,b,zz,yy in(('s',o1,d1,b1,z1,-.24),('a',o2,d2,b2,z2,.24)):
        om=g+Vector((0,yy,-.06)); di=om+yon(o,.3); el=di+yon(d,.28); nok(P['omuz'+y],om); koy(P['ust'+y],om,di); koy(P['on'+y],di,el); nok(P['el'+y],el)
        kl=k+Vector((0,yy*.5,-.05)); dz=kl+yon(b,.4); ay=dz+yon(zz,.4); koy(P['but'+y],kl,dz); koy(P['bal'+y],dz,ay); nok(P['ayak'+y],ay+Vector((.07,0,0)))
        if y=='s': u=yon(sa,1); v=Vector((u.z,0,-u.x)); nk=lambda c:el+u*c[0]+v*c[1] if isinstance(c,tuple) else el+u*c; [koy(ob,nk(a),nk(b2_)) for ob,a,b2_ in S[sil]]
    q=g+Vector((-.12,.05,.02))
    for i in range(4): r=q+yon(pe-10*i*(1 if pe<0 else -1)*.3,.27); koy(P['pel%d'%i],r,q,.5); q=r
def ara(a,b,t): return [i+(j-i)*t for i,j in zip(A[a],A[b])]
def bas(v,sil):
    for k,l in S.items():
        for o,_,_ in l: o.hide_render=k!=sil
    poz(v,sil); sc.render.filepath='/tmp/_k.png'; bpy.ops.render.render(write_still=True); a=np.array(Image.open('/tmp/_k.png').convert('RGBA')); d=a[...,3]>127
    r=np.zeros_like(a); r[d]=a[d]; r[d,3]=255; p=np.pad(d,1); kom=(p[:-2,1:-1]|p[2:,1:-1]|p[1:-1,:-2]|p[1:-1,2:])&~d; r[kom]=(16,14,30,255); return r
KOMBO=[A['bekle'],ara('bekle','kur',.7),A['kur'],A['vur'],A['son'],A['kur2'],A['vur2'],A['kur3'],ara('kur3','vur3',.0),A['vur3'],A['son3'],ara('son3','bekle',.6)]
t=time.time(); sat=[np.concatenate([bas(v,s) for v in KOMBO],1) for s in('tirpan','mizrak','balta')]; print('KARE',3*len(KOMBO),'SN',round(time.time()-t,1))
Image.fromarray(np.concatenate(sat,0)).save(sys.argv[1]); print('renk',len(np.unique(np.concatenate(sat,0).reshape(-1,4),axis=0)))

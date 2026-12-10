"""Generate stylized-realistic farm animal GLB assets for Dehkadeh Sabz.
Run: python generate_animals.py --output ../../Assets/Art/Models/Animals
"""
import argparse, os
import trimesh, numpy as np

def mat(name, color, rough=0.85):
    return trimesh.visual.material.PBRMaterial(name=name, baseColorFactor=list(color), metallicFactor=0.0, roughnessFactor=rough)
M = {
 'cream':mat('Warm ivory coat',(0.91,0.86,0.72,1)), 'white':mat('Feather ivory',(0.96,0.93,0.84,1)),
 'black':mat('Charcoal markings',(0.12,0.13,0.12,1)), 'brown':mat('Warm brown',(0.36,0.19,0.10,1)),
 'wood':mat('Horn',(0.73,0.48,0.22,1)), 'pink':mat('Comb and muzzle',(0.78,0.19,0.17,1)),
 'red':mat('Wattle red',(0.72,0.12,0.12,1)), 'orange':mat('Beak and legs',(0.95,0.52,0.08,1)),
 'eye':mat('Eyes',(0.025,0.02,0.015,1)), 'hoof':mat('Hooves',(0.19,0.15,0.12,1)),
 'grass':mat('Ground',(0.30,0.43,0.22,1)), 'gold':mat('Golden feather',(0.78,0.54,0.22,1))
}
def ellipsoid(name,pos,scale,material):
    m=trimesh.creation.icosphere(subdivisions=2,radius=1); m.apply_scale(scale); m.apply_translation(pos)
    m.visual.material=M[material]; m.metadata['name']=name; return m
def rod(name,a,b,r,material,sections=12):
    a=np.array(a,float); b=np.array(b,float); d=b-a
    m=trimesh.creation.cylinder(radius=r,height=np.linalg.norm(d),sections=sections)
    m.apply_transform(trimesh.geometry.align_vectors([0,0,1],d)); m.apply_translation((a+b)/2)
    m.visual.material=M[material]; m.metadata['name']=name; return m
def cone(name,a,b,r,material):
    a=np.array(a,float); b=np.array(b,float); d=b-a
    m=trimesh.creation.cone(radius=r,height=np.linalg.norm(d),sections=12)
    m.apply_transform(trimesh.geometry.align_vectors([0,0,1],d)); m.apply_translation((a+b)/2)
    m.visual.material=M[material]; m.metadata['name']=name; return m
def add_named(scene, mesh):
    base = str(mesh.metadata.get('name', 'AnimalPart')).replace(' ', '_')
    counts = getattr(add_named, '_counts', {})
    index = counts.get(base, 0) + 1
    counts[base] = index
    add_named._counts = counts
    node = f'{base}_{index:02d}'
    scene.add_geometry(mesh, geom_name=node, node_name=node)

def cow():
    add_named._counts = {}
    s=trimesh.Scene()
    def e(*a): add_named(s, ellipsoid(*a)))
    e('body',(0,0,1.42),(1.05,.48,.58),'cream'); e('shoulder',(.62,0,1.47),(.48,.49,.56),'cream')
    e('rump',(-.72,0,1.48),(.45,.47,.53),'cream'); e('neck',(.78,0,1.72),(.34,.37,.62),'cream')
    e('head',(1.02,0,2.02),(.43,.34,.43),'cream'); e('muzzle',(1.36,0,1.86),(.25,.29,.20),'pink')
    e('left flank patch',(-.30,-.435,1.52),(.36,.055,.34),'black')
    e('right flank patch',(-.18,.435,1.52),(.33,.055,.31),'black')
    e('rump patch',(-.82,-.20,1.75),(.23,.18,.19),'black')
    for x,y in [(-.68,-.29),(-.68,.29),(.55,-.30),(.55,.30)]:
        ankle=(x+(.04 if x>0 else -.03),y,.27); add_named(s, rod('leg',(x,y,1.15),ankle,.105,'cream',14)))
        e('hoof',(ankle[0],y,.13),(.15,.13,.13),'hoof')
    for side in [-1,1]:
        e('ear',(.88,side*.38,2.22),(.27,.16,.12),'brown')
        add_named(s, cone('horn',(.83,side*.20,2.34),(.73,side*.25,2.60),.075,'wood')))
        e('eye',(1.20,side*.285,2.10),(.055,.035,.065),'eye')
    add_named(s, rod('tail',(-1.03,0,1.68),(-1.35,0,1.05),.035,'cream')))
    e('tail tuft',(-1.38,0,.98),(.08,.07,.18),'black'); e('udder',(-.05,0,.96),(.27,.25,.19),'pink')
    for x in [-.20,-.06,.08,.20]: add_named(s, rod('teat',(x,0,.91),(x,0,.78),.035,'pink',10)))
    s.metadata.update(asset='Dehkadeh Sabz stylized-realistic cow',forward_axis='+X'); return s
def chicken():
    add_named._counts = {}
    s=trimesh.Scene()
    def e(*a): add_named(s, ellipsoid(*a)))
    e('body',(0,0,.78),(.53,.36,.48),'white'); e('breast',(.30,0,.72),(.34,.32,.38),'white')
    e('neck',(.30,0,1.08),(.24,.23,.35),'white'); e('head',(.38,0,1.36),(.29,.25,.27),'white')
    e('wing',(-.02,-.31,.84),(.36,.10,.26),'gold'); e('wing',(-.02,.31,.84),(.36,.10,.26),'gold')
    for i,y in enumerate([-.18,0,.18]): add_named(s, cone('tail feather',(-.36,y,.93),(-.78,y,1.23+(.05 if i==1 else 0)),.095,'gold')))
    for x in [.24,.36,.48]: e('comb',(x,0,1.62),(.105,.095,.13),'pink')
    e('wattle',(.43,0,1.08),(.10,.09,.16),'red')
    add_named(s, cone('beak',(.60,0,1.36),(.82,0,1.32),.105,'orange')))
    for side in [-1,1]: e('eye',(.49,side*.225,1.42),(.045,.03,.05),'eye')
    for y in [-.14,.14]:
        add_named(s, rod('shank',(.12,y,.48),(.12,y,.12),.035,'orange',10)))
        add_named(s, rod('middle toe',(.12,y,.12),(.32,y,.08),.025,'orange',8)))
        add_named(s, rod('outer toe',(.12,y,.12),(.03,y+(.09 if y>0 else -.09),.08),.023,'orange',8)))
    s.metadata.update(asset='Dehkadeh Sabz stylized-realistic hen',forward_axis='+X'); return s
if __name__ == '__main__':
    p=argparse.ArgumentParser(); p.add_argument('--output',default='.')
    out=p.parse_args().output; os.makedirs(out,exist_ok=True)
    for name,scene in [('cow',cow()),('chicken',chicken())]:
        path=os.path.join(out,name+'.glb'); scene.export(path)
        print(f'Created {path}: {len(scene.geometry)} mesh parts, {os.path.getsize(path)} bytes')

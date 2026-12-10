"""Generate a stylized-realistic, mobile-friendly Gilani farmhouse GLB for Dehkadeh Sabz.
Run: python generate_gilani_farmhouse.py [output.glb]
Requires: trimesh, numpy
Coordinate system: X left/right, Y up, Z front/back. Front porch faces -Z.
"""
from pathlib import Path
import sys
import numpy as np
import trimesh

OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('gilani_farmhouse.glb')
scene = trimesh.Scene()
COL = {
    'plaster': (213,198,164,255), 'timber': (105,66,42,255),
    'timber_light': (151,105,66,255), 'roof': (126,62,48,255),
    'roof_light': (157,83,61,255), 'stone': (115,111,98,255),
    'dark': (47,43,36,255), 'glass': (76,111,119,255),
    'green': (83,104,67,255), 'metal': (75,78,72,255),
}
def add_box(name, size, pos, color, rot=None):
    m=trimesh.creation.box(extents=size)
    if rot is not None: m.apply_transform(rot)
    m.apply_translation(pos); m.visual.face_colors=COL.get(color,color)
    scene.add_geometry(m,node_name=name,geom_name=name); return m
def add_cylinder(name,radius,height,pos,color,sections=10,axis='y'):
    m=trimesh.creation.cylinder(radius=radius,height=height,sections=sections)
    if axis=='z': m.apply_transform(trimesh.transformations.rotation_matrix(np.pi/2,[1,0,0]))
    m.apply_translation(pos); m.visual.face_colors=COL.get(color,color)
    scene.add_geometry(m,node_name=name,geom_name=name); return m

# Raised stone foundation and timber floor.
add_box('stone_foundation',(8.4,.55,6.2),(0,.28,0),'stone')
add_box('raised_floor',(8.15,.22,5.95),(0,.66,0),'timber_light')
add_box('main_walls',(7.5,3.25,5.15),(0,2.38,.25),'plaster')
for x in [-3.68,3.68]:
    for z in [-2.22,2.72]: add_box('corner_post',(.22,3.35,.22),(x,2.35,z),'timber')
for y in [1.05,3.75]:
    add_box('front_rear_beam',(7.75,.18,.18),(0,y,-2.35),'timber')
    for x in [-3.72,3.72]: add_box('side_beam',(.18,.18,5.25),(x,y,.25),'timber')

# Steep, broad tiled gable roof.
roof_angle=np.arctan2(1.75,3.05)
for side in [-1,1]:
    rot=trimesh.transformations.rotation_matrix(side*roof_angle,[1,0,0])
    add_box('main_roof_slope',(8.35,.18,3.75),(0,5.05,.25+side*1.52),'roof',rot)
    add_box('roof_fascia',(8.45,.22,.18),(0,3.98,.25+side*3.0),'timber')
    for i in range(1,7):
        add_box('roof_tile_course',(8.18,.055,.10),(0,5.05-i*.25,.25+side*i*.43),'roof_light',rot)
add_box('ridge_cap',(8.55,.22,.24),(0,5.94,.25),'roof_light')

# Covered front porch, posts, railing and steps.
add_box('porch_deck',(8.0,.18,2.1),(0,.82,-3.75),'timber_light')
add_box('porch_roof',(8.2,.16,2.25),(0,3.75,-3.72),'roof')
add_box('porch_front_fascia',(8.25,.22,.16),(0,3.64,-4.82),'timber')
for x in [-3.45,-1.15,1.15,3.45]:
    add_box('porch_post_base',(.42,.20,.42),(x,1.02,-4.48),'stone')
    add_cylinder('porch_column',.105,2.55,(x,2.37,-4.48),'timber_light',12)
    add_box('post_cap',(.36,.14,.36),(x,3.68,-4.48),'timber')
for side in [-1,1]:
    x=side*3.82
    add_box('porch_rail_top',(.14,.13,1.65),(x,1.48,-3.65),'timber')
    add_box('porch_rail_bottom',(.12,.12,1.65),(x,1.02,-3.65),'timber_light')
    for j in range(1,6): add_box('porch_baluster',(.09,.43,.09),(x,1.25,-4.38+j*.25),'timber_light')
for i in range(3): add_box('porch_step',(2.1,.20,.48),(0,.36+i*.16,-5.15+i*.43),'stone')

# Paneled front door and two shuttered windows.
add_box('door_frame',(1.38,2.45,.16),(0,1.95,-2.39),'timber')
add_box('front_door',(1.12,2.20,.10),(0,1.92,-2.49),'timber_light')
add_box('door_lower_panel',(.82,.72,.035),(0,1.45,-2.56),'timber')
add_box('door_upper_panel',(.82,.92,.035),(0,2.16,-2.56),'timber')
add_cylinder('door_handle',.055,.06,(.39,1.9,-2.60),'metal',8,'z')
for x in [-2.35,2.35]:
    add_box('window_frame',(1.35,1.18,.16),(x,2.55,-2.39),'timber')
    add_box('window_glass',(1.08,.91,.08),(x,2.57,-2.49),'glass')
    add_box('window_mullion_v',(.08,.96,.05),(x,2.57,-2.55),'timber_light')
    add_box('window_mullion_h',(1.12,.08,.05),(x,2.57,-2.55),'timber_light')
    for sx in [-1,1]: add_box('window_shutter',(.24,1.18,.12),(x+sx*.79,2.55,-2.38),'green')
for side in [-1,1]:
    x=side*3.82
    add_box('side_window_frame',(.14,1.05,1.35),(x,2.45,.55),'timber')
    add_box('side_window_glass',(.08,.82,1.10),(x+side*.07,2.45,.55),'glass')

# Exposed rafters, rain barrels, and modest flower boxes.
for x in np.linspace(-3.55,3.55,9): add_box('rafter_end',(.12,.18,.28),(x,3.96,-2.62),'timber_light')
for x,z in [(-4.25,1.9),(4.25,1.9)]:
    add_cylinder('rain_barrel',.34,.82,(x,.82,z),'timber',12)
    add_cylinder('barrel_rim',.36,.08,(x,1.26,z),'metal',12)
for x in [-3.0,3.0]:
    add_box('flower_box',(.9,.25,.35),(x,1.15,-4.95),'timber')
    for dx in [-.25,0,.25]:
        add_cylinder('flower_stem',.035,.42,(x+dx,1.45,-4.95),'green',6)
        add_cylinder('flower_head',.11,.10,(x+dx,1.68,-4.95),'roof_light',7)
add_box('ground_reference',(9.5,.08,7.2),(0,-.04,-.2),(100,125,83,255))
scene.metadata.update({'asset_name':'Dehkadeh Sabz - Gilani Farmhouse','style':'stylized realism / low-mid poly','units':'meters (approximate)'})
scene.export(OUT,file_type='glb')
print(f'Wrote {OUT.resolve()} ({OUT.stat().st_size:,} bytes)')

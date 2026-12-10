"""Rig procedural animal GLBs and author simple loopable actions.
Run with Blender 3.6+:
blender -b --python tools/3d/rig_animals_blender.py -- --input-dir Build/3D/Animals --output-dir Build/3D/Rigged
"""
import bpy
import os
import sys
import math
from mathutils import Vector

def args_after_dashes():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    values = {"--input-dir": "Build/3D/Animals", "--output-dir": "Build/3D/Rigged"}
    i = 0
    while i < len(args):
        key = args[i]
        if key in values and i + 1 < len(args):
            values[key] = args[i + 1]
            i += 2
        else:
            i += 1
    return values

def make_armature(name, bones):
    arm_data = bpy.data.armatures.new(name + "_Skeleton")
    arm_obj = bpy.data.objects.new(name + "_Rig", arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    arm_obj.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for bone_name, head, tail, parent in bones:
        bone = arm_data.edit_bones.new(bone_name)
        bone.head = Vector(head)
        bone.tail = Vector(tail)
        if parent:
            bone.parent = arm_data.edit_bones[parent]
            bone.use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    arm_obj.select_set(False)
    return arm_obj

def bone_parent(obj, arm, bone_name):
    world = obj.matrix_world.copy()
    obj.parent = arm
    obj.parent_type = "BONE"
    obj.parent_bone = bone_name
    obj.matrix_world = world

def add_action(arm, name, frame_count, sampler):
    action = bpy.data.actions.new(name)
    arm.animation_data_create()
    arm.animation_data.action = action
    bpy.context.scene.frame_start = 1
    bpy.context.scene.frame_end = frame_count
    for frame in sorted(set([1, frame_count // 2, frame_count])):
        bpy.context.scene.frame_set(frame)
        sampler(frame, frame_count)
    arm.animation_data.action = None
    track = arm.animation_data.nla_tracks.new()
    track.name = name
    strip = track.strips.new(name, 1, action)
    strip.action_frame_start = 1
    strip.action_frame_end = frame_count
    strip.blend_type = "REPLACE"
    strip.extrapolation = "NOTHING"
    return action

def key_rotation(arm, bone, xyz, frame):
    pb = arm.pose.bones.get(bone)
    if pb:
        pb.rotation_mode = "XYZ"
        pb.rotation_euler = xyz
        pb.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone)

def key_location(arm, bone, xyz, frame):
    pb = arm.pose.bones.get(bone)
    if pb:
        pb.location = xyz
        pb.keyframe_insert(data_path="location", frame=frame, group=bone)

def rig_cow(objects, out_path):
    bones = [
        ("Root", (0,0,0), (0,0,0.35), None),
        ("Body", (0,0,1.42), (0.55,0,1.50), "Root"),
        ("Neck", (0.58,0,1.55), (0.90,0,1.88), "Body"),
        ("Head", (0.90,0,1.88), (1.22,0,2.04), "Neck"),
        ("FrontLeg.L", (0.55,-0.30,1.12), (0.59,-0.30,0.28), "Body"),
        ("FrontLeg.R", (0.55,0.30,1.12), (0.59,0.30,0.28), "Body"),
        ("BackLeg.L", (-0.68,-0.29,1.12), (-0.71,-0.29,0.28), "Body"),
        ("BackLeg.R", (-0.68,0.29,1.12), (-0.71,0.29,0.28), "Body"),
        ("Tail", (-1.02,0,1.68), (-1.34,0,1.05), "Body")
    ]
    arm = make_armature("Cow", bones)
    for obj in objects:
        n = obj.name.lower()
        x, y, z = obj.matrix_world.translation
        if any(k in n for k in ("body_", "shoulder_", "rump_", "flank", "udder_", "teat_")):
            target = "Body"
        elif "neck_" in n:
            target = "Neck"
        elif any(k in n for k in ("head_", "muzzle_", "ear_", "horn_", "eye_")):
            target = "Head"
        elif "tail" in n:
            target = "Tail"
        elif "leg_" in n or "hoof_" in n:
            front = x > -0.05
            side = "L" if y < 0 else "R"
            target = ("FrontLeg." if front else "BackLeg.") + side
        else:
            target = "Body"
        bone_parent(obj, arm, target)

    def idle(frame, total):
        p = 2 * math.pi * (frame - 1) / (total - 1)
        key_location(arm, "Root", (0,0,0.018 * math.sin(p)), frame)
        key_rotation(arm, "Body", (0,0.012 * math.sin(p),0), frame)
        key_rotation(arm, "Head", (0,0.035 * math.sin(p + 0.6),0), frame)
        key_rotation(arm, "Tail", (0,0.18 * math.sin(p * 2),0.08 * math.sin(p)), frame)
    add_action(arm, "Cow_Idle", 25, idle)

    def walk(frame, total):
        p = 2 * math.pi * (frame - 1) / (total - 1)
        key_location(arm, "Root", (0,0,0.025 * (1-math.cos(2*p))), frame)
        key_rotation(arm, "Body", (0,0.025 * math.sin(2*p),0), frame)
        for bone, phase in [("FrontLeg.L",0),("BackLeg.R",0),("FrontLeg.R",math.pi),("BackLeg.L",math.pi)]:
            key_rotation(arm, bone, (0,0.32 * math.sin(p+phase),0), frame)
        key_rotation(arm, "Head", (0,0.035 * math.sin(p),0), frame)
        key_rotation(arm, "Tail", (0,0.2 * math.sin(2*p),0), frame)
    add_action(arm, "Cow_Walk", 17, walk)

    def eat(frame, total):
        p = (frame - 1) / (total - 1)
        nod = math.sin(p * 2 * math.pi)
        key_rotation(arm, "Neck", (0,0.20 + 0.10 * nod,0), frame)
        key_rotation(arm, "Head", (0,0.18 + 0.12 * nod,0), frame)
        key_rotation(arm, "Tail", (0,0.08 * nod,0), frame)
        key_location(arm, "Root", (0,0,0.008 * math.sin(p * 4 * math.pi)), frame)
    add_action(arm, "Cow_Eat", 25, eat)
    export_rigged(arm, objects, out_path)

def rig_chicken(objects, out_path):
    bones = [
        ("Root", (0,0,0), (0,0,0.20), None),
        ("Body", (0,0,0.78), (0.25,0,0.82), "Root"),
        ("Neck", (0.20,0,0.90), (0.33,0,1.20), "Body"),
        ("Head", (0.33,0,1.20), (0.48,0,1.40), "Neck"),
        ("Wing.L", (0,-0.22,0.85), (0,-0.42,0.90), "Body"),
        ("Wing.R", (0,0.22,0.85), (0,0.42,0.90), "Body"),
        ("Leg.L", (0.12,-0.14,0.48), (0.12,-0.14,0.12), "Body"),
        ("Leg.R", (0.12,0.14,0.48), (0.12,0.14,0.12), "Body"),
        ("Tail", (-0.32,0,0.92), (-0.72,0,1.20), "Body")
    ]
    arm = make_armature("Chicken", bones)
    for obj in objects:
        n = obj.name.lower()
        x, y, z = obj.matrix_world.translation
        if any(k in n for k in ("body_", "breast_")):
            target = "Body"
        elif "wing_" in n:
            target = "Wing.L" if y < 0 else "Wing.R"
        elif any(k in n for k in ("neck_",)):
            target = "Neck"
        elif any(k in n for k in ("head_", "comb_", "wattle_", "beak_", "eye_")):
            target = "Head"
        elif any(k in n for k in ("tail_",)):
            target = "Tail"
        elif any(k in n for k in ("shank_", "toe_")):
            target = "Leg.L" if y < 0 else "Leg.R"
        else:
            target = "Body"
        bone_parent(obj, arm, target)

    def idle(frame, total):
        p = 2 * math.pi * (frame - 1) / (total - 1)
        key_location(arm, "Root", (0,0,0.018 * math.sin(2*p)), frame)
        key_rotation(arm, "Body", (0,0.018 * math.sin(2*p),0), frame)
        key_rotation(arm, "Head", (0,0.035 * math.sin(p),0), frame)
        key_rotation(arm, "Tail", (0,0.05 * math.sin(2*p),0), frame)
    add_action(arm, "Chicken_Idle", 25, idle)

    def walk(frame, total):
        p = 2 * math.pi * (frame - 1) / (total - 1)
        key_location(arm, "Root", (0,0,0.025 * (1-math.cos(2*p))), frame)
        key_rotation(arm, "Body", (0,0.025 * math.sin(2*p),0), frame)
        key_rotation(arm, "Leg.L", (0,0.38 * math.sin(p),0), frame)
        key_rotation(arm, "Leg.R", (0,0.38 * math.sin(p+math.pi),0), frame)
        key_rotation(arm, "Head", (0,0.035 * math.sin(p),0), frame)
    add_action(arm, "Chicken_Walk", 17, walk)

    def peck(frame, total):
        p = (frame - 1) / (total - 1)
        dip = max(0.0, math.sin(p * 2 * math.pi))
        key_rotation(arm, "Neck", (0,0.18 + 0.20 * dip,0), frame)
        key_rotation(arm, "Head", (0,0.12 + 0.32 * dip,0), frame)
        key_location(arm, "Root", (0,0,0.01 * dip), frame)
    add_action(arm, "Chicken_Peck", 25, peck)

    def flap(frame, total):
        p = 2 * math.pi * (frame - 1) / (total - 1)
        key_rotation(arm, "Wing.L", (0,0,0.35 * math.sin(p)), frame)
        key_rotation(arm, "Wing.R", (0,0,-0.35 * math.sin(p)), frame)
        key_rotation(arm, "Body", (0,0.015 * math.sin(2*p),0), frame)
    add_action(arm, "Chicken_WingFlap", 17, flap)
    export_rigged(arm, objects, out_path)

def export_rigged(arm, objects, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        export_animations=True,
        export_nla_strips=True,
        export_skins=True,
        export_apply=True
    )
    fbx_path = os.path.splitext(path)[0] + ".fbx"
    bpy.ops.export_scene.fbx(
        filepath=fbx_path,
        add_leaf_bones=False,
        axis_forward="-Z",
        axis_up="Y"
    )
    print("RIGGED_EXPORT", path, os.path.getsize(path))
    print("UNITY_FBX_EXPORT", fbx_path, os.path.getsize(fbx_path))

def process(input_path, output_path, species):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=input_path)
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not meshes:
        raise RuntimeError("No mesh objects imported from " + input_path)
    if species == "cow":
        rig_cow(meshes, output_path)
    else:
        rig_chicken(meshes, output_path)

def patch_blender_501_fbx_exporter():
    # Ubuntu's Blender 5.0.1 package ships an FBX operator with missing
    # class attributes. Restore the defaults read by the bundled exporter.
    operator = getattr(bpy.types, "EXPORT_SCENE_OT_fbx", None)
    if operator is None:
        return
    defaults = {
        "use_space_transform": True,
        "object_types": {"ARMATURE", "MESH", "EMPTY", "CAMERA", "LIGHT", "OTHER"},
        "bake_anim": True,
        "bake_anim_use_all_bones": True,
        "bake_anim_use_nla_strips": True,
        "bake_anim_use_all_actions": True,
        "bake_anim_force_startend_keying": True,
        "bake_anim_step": 1.0,
        "bake_anim_simplify_factor": 1.0,
        "use_selection": False,
        "add_leaf_bones": False,
    }
    for name, value in defaults.items():
        if not hasattr(operator, name):
            setattr(operator, name, value)

def main():
    patch_blender_501_fbx_exporter()
    args = args_after_dashes()
    os.makedirs(args["--output-dir"], exist_ok=True)
    for species in ("cow", "chicken"):
        source = os.path.join(args["--input-dir"], species + ".glb")
        target = os.path.join(args["--output-dir"], species + "_animated.glb")
        process(source, target, species)

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print("ANIMAL_RIGGING_FAILED:", repr(exc), file=sys.stderr)
        sys.exit(1)

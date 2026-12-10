"""Convert a generated static GLB into a Unity-friendly FBX using Blender 5+.
Run: blender -b --python tools/3d/export_static_model_blender.py -- --input model.glb --output model.fbx
"""
import bpy
import os
import sys

def parse_args():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    values = {"--input": "", "--output": ""}
    i = 0
    while i < len(args):
        if args[i] in values and i + 1 < len(args):
            values[args[i]] = args[i + 1]
            i += 2
        else:
            i += 1
    if not values["--input"] or not values["--output"]:
        raise ValueError("Both --input and --output are required")
    return values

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
    args = parse_args()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=args["--input"])
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not meshes:
        raise RuntimeError("No mesh objects found in " + args["--input"])
    bpy.ops.object.select_all(action="DESELECT")
    for obj in meshes:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    os.makedirs(os.path.dirname(args["--output"]), exist_ok=True)
    bpy.ops.export_scene.fbx(
        filepath=args["--output"],
        axis_forward="-Z",
        axis_up="Y"
    )
    print("STATIC_FBX_EXPORT", args["--output"], os.path.getsize(args["--output"]))

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        print("STATIC_MODEL_EXPORT_FAILED:", repr(exc), file=sys.stderr)
        sys.exit(1)

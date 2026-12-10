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

def main():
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
        bake_anim=False,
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

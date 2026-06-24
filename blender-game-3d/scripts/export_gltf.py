"""
Headless Blender: export a .blend (or an imported model) to a game-ready GLB
with the locked cross-platform preset (web Three.js / Android Filament).

Preset: +Y Up, 4 bone influences, Custom Properties -> extras, Actions + sampling,
optimize animation size, no cameras/lights. Textures stay PNG/JPEG here; do the
WebP/KTX2/Draco/Meshopt compression as a SEPARATE gltf-transform build step
(see ../reference.md), and derive the iOS USDZ from this clean GLB via glb_to_usdz.py.

Run (open a .blend and export the scene):
  /Applications/Blender.app/Contents/MacOS/Blender --background \
    --python export_gltf.py -- --blend scene.blend --output out.glb [--tangents] [--apply] [--selection]

Run (convert/clean an existing model):
  /Applications/Blender.app/Contents/MacOS/Blender --background \
    --python export_gltf.py -- --input model.glb --output out.glb
"""
import bpy, os, sys

a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
def opt(name, default=None): return a[a.index(name) + 1] if name in a and a.index(name) + 1 < len(a) else default
def flag(name): return name in a

BLEND = opt("--blend")
SRC = opt("--input")
OUT = opt("--output")
if not OUT:
    raise SystemExit("usage: export_gltf.py -- (--blend f.blend | --input f.glb) --output out.glb [--tangents] [--apply] [--selection]")
os.makedirs(os.path.dirname(os.path.abspath(OUT)), exist_ok=True)

if BLEND:
    bpy.ops.wm.open_mainfile(filepath=BLEND)
else:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if SRC:
        ext = os.path.splitext(SRC)[1].lower()
        if ext in (".glb", ".gltf"):
            bpy.ops.import_scene.gltf(filepath=SRC)
        elif ext == ".fbx":
            bpy.ops.import_scene.fbx(filepath=SRC)
        elif ext == ".obj":
            bpy.ops.wm.obj_import(filepath=SRC)
        else:
            raise SystemExit(f"unsupported input: {ext}")

base = dict(
    filepath=OUT,
    export_format="GLB",
    export_yup=True,
    export_extras=True,            # Custom Properties -> glTF extras -> Three.js userData
    export_cameras=False,
    export_lights=False,
    export_skins=True,
    export_all_influences=False,   # 4 bone weights (web/engine limit)
    export_animations=True,
    export_animation_mode="ACTIONS",
    export_force_sampling=True,    # sample constraints/IK/drivers
    export_optimize_animation_size=True,
    export_apply=flag("--apply"),  # apply modifiers (disables shape keys)
    export_tangents=flag("--tangents"),  # turn on if the asset ships normal maps
    use_selection=flag("--selection"),
)
try:
    bpy.ops.export_scene.gltf(**base)
    print("export_scene.gltf OK")
except TypeError as e:
    print("retry minimal (unsupported kwarg):", e)
    bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", export_yup=True)

size = os.path.getsize(OUT) if os.path.exists(OUT) else 0
if size == 0:
    raise SystemExit("GLB export failed")
print(f"RESULT {OUT} ({size} bytes)")
print("NEXT: optimize as a build step, e.g.")
print("  npx @gltf-transform/cli@4 optimize", OUT, "web.glb --compress quantize --texture-compress webp --texture-size 1024")

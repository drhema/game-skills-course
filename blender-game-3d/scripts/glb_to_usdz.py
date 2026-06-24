"""
Headless Blender: GLB/glTF (rig + clips) -> USDZ for RealityKit (iOS).

Why: RealityKit can't load glTF, and the GLTFKit2 runtime path mis-handles skinned
animation. RealityKit plays USD (UsdSkel) natively. Blender re-authors a clean,
explicitly-rooted skeleton on import (fixing glTF `skeleton:null`) and exports UsdSkel.

Rules baked in:
- Strip stray meshes (Meshy leaves an `Icosphere`); keep the main skinned body.
- Force textures to PNG — USDZ/RealityKit do NOT support WebP.
- DO NOT apply scale (it breaks animated armatures); normalize size in the engine on load.
- Re-import the USDZ to verify the skeleton + animation survived.

Run:
  /Applications/Blender.app/Contents/MacOS/Blender --background \
    --python glb_to_usdz.py -- --input model.glb --output model.usdz

If the input is WebP/quantized (web-optimized), transcode it first:
  npx @gltf-transform/cli@4 dequantize in.glb tmp.glb
  npx @gltf-transform/cli@4 png       tmp.glb clean.glb --formats webp
"""
import bpy, os, sys


def arg(name, default=None):
    a = sys.argv
    if "--" in a:
        a = a[a.index("--") + 1:]
    return a[a.index(name) + 1] if name in a and a.index(name) + 1 < len(a) else default


SRC = arg("--input")
OUT = arg("--output")
if not SRC or not OUT:
    raise SystemExit("usage: glb_to_usdz.py -- --input <file.glb> --output <file.usdz>")
if not os.path.isfile(SRC):
    raise SystemExit(f"input not found: {SRC}")
os.makedirs(os.path.dirname(os.path.abspath(OUT)), exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)

objs = list(bpy.context.scene.objects)
print("IMPORT:", [(o.name, o.type, len(o.data.vertices) if o.type == "MESH" else "-") for o in objs])

# Keep only the main skinned body (most verts) + armatures/empties; drop strays.
meshes = [o for o in objs if o.type == "MESH"]
if len(meshes) > 1:
    main = max(meshes, key=lambda o: len(o.data.vertices))
    for o in meshes:
        if o is not main:
            print(f"  drop stray mesh {o.name!r} verts={len(o.data.vertices)}")
            bpy.data.objects.remove(o, do_unlink=True)

# Frame range from the armature's action.
for a in [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]:
    print(f"  armature {a.name!r} bones={len(a.data.bones)}")
    if a.animation_data and a.animation_data.action:
        fr = a.animation_data.action.frame_range
        print(f"  action {a.animation_data.action.name!r} range={tuple(fr)}")
        bpy.context.scene.frame_start = int(fr[0])
        bpy.context.scene.frame_end = int(fr[1])

# USDZ/RealityKit only accept PNG/JPEG textures.
for img in bpy.data.images:
    if img.source in {"FILE", "PACKED"} and img.file_format not in {"PNG", "JPEG"}:
        print(f"  re-encode texture {img.name!r} {img.file_format} -> PNG")
        img.file_format = "PNG"
        img.pack()

# Export USDZ — arg set varies by Blender version, so fall back gracefully.
exported = False
for kw in (
    dict(export_animation=True, export_materials=True, export_textures=True, export_armatures=True, selected_objects_only=False),
    dict(export_animation=True, export_materials=True, export_textures=True),
    dict(export_animation=True, export_materials=True),
    dict(export_animation=True),
):
    try:
        bpy.ops.wm.usd_export(filepath=OUT, **kw)
        print("usd_export OK:", sorted(kw))
        exported = True
        break
    except TypeError as e:
        print("retry (unsupported kwarg):", e)
    except Exception as e:
        print("usd_export error:", e)
        break

size = os.path.getsize(OUT) if os.path.exists(OUT) else 0
if not exported or size == 0:
    raise SystemExit("USDZ export failed")

# Verify the round-trip: re-import and confirm skeleton + animation.
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.usd_import(filepath=OUT)
v = list(bpy.context.scene.objects)
for a in [o for o in v if o.type == "ARMATURE"]:
    has_anim = bool(a.animation_data and (a.animation_data.action or a.animation_data.nla_tracks))
    print(f"VERIFY armature {a.name!r} bones={len(a.data.bones)} hasAnimation={has_anim}")
print(f"VERIFY meshes={len([o for o in v if o.type == 'MESH'])}")
print(f"RESULT {OUT} ({size} bytes)")

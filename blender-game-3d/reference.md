# blender-game-3d — reference

Detail behind [`SKILL.md`](SKILL.md). Deep web/Three.js theory (baking, KTX2, Draco/Meshopt,
color-space, full export-preset table, pitfalls) lives in
[`/Users/dribrahimm/1-Games/blender-3d.md`](../../blender-3d.md) — don't duplicate it; read it.

## Connecting the Blender MCP (optional)
Official server: <https://www.blender.org/lab/mcp-server/> · add-on download (Blender ≥ 5.1):
`https://projects.blender.org/lab/blender_mcp/releases/download/v1.0.0/mcp-1.0.0.zip`

1. Blender → Edit → Preferences → Add-ons → Install → pick the downloaded zip → enable; start its server panel.
2. Add the MCP server to the agent's MCP config (e.g. `.mcp.json` / Claude Code MCP settings) and reconnect.
3. Verify: search your tools for "blender" — if Blender MCP tools appear, you can run `bpy` *live*.

If they don't appear, the MCP isn't wired into this session — **use the headless CLI** (the scripts here).
The MCP and the CLI run the same `bpy`; the MCP just lets you see and iterate. Headless is best for
batch/CI and is what these scripts assume.

## Per-platform deep notes

### Web — Three.js (`.glb`)
- Export with the locked preset (`scripts/export_gltf.py`): `+Y Up`, `Tangents` if normal-mapped,
  `Skins` 4-influence, `Custom Properties` → `extras` → `userData`, Animations = Actions + sample.
- **Decoder-free** delivery = `--compress quantize --texture-compress webp` (Three.js needs no Draco/KTX2
  decoder). Max compression = `--compress draco --texture-compress ktx2` (wire `DRACOLoader` + `KTX2Loader`).
- Budgets: hero 50–100k tris; props 0.5–5k; scene < ~500k. Watch **draw calls** (< 100 desktop / < 50 mobile)
  more than triangles — merge/instance/atlas.

### iOS — RealityKit (`.usdz`)
- Use `scripts/glb_to_usdz.py`. RealityKit cannot load glTF; GLTFKit2's RealityKit path mishandles
  skinned animation; **USDZ/UsdSkel is the reliable skeletal route**.
- **PNG/JPEG textures only** — WebP and mesh-quantization break it. Feed the converter an un-WebP,
  un-quantized GLB (transcode with gltf-transform first if needed).
- Don't bake scale in Blender (breaks animated armatures). **Normalize on load** in Swift instead.
- Min iOS 17 → load via `ARView`(.nonAR)+`UIViewRepresentable`; iOS 18+ may use `RealityView`. Use a
  **non-AR** virtual camera (no passthrough).

### Android — Filament (`.glb`/`.gltf` via `gltfio`)
- Standard glTF; supports Draco/Meshopt + KTX2. Prefer **KTX2** (transcodes to ASTC) + **Meshopt**.
- Same 4-weight skinning + +Y-up GLB as web; reuse the web GLB, re-optimize for KTX2.

## gltf-transform recipe library
```sh
# inspect / validate before anything
npx @gltf-transform/cli@4 inspect model.glb
npx @gltf-transform/cli@4 validate model.glb

# make a web-optimized GLB (decoder-free): quantize geometry + WebP textures
npx @gltf-transform/cli@4 optimize in.glb web.glb --compress quantize --texture-compress webp --texture-size 1024

# max-compression web (needs DRACOLoader + KTX2Loader in Three.js)
npx @gltf-transform/cli@4 optimize in.glb web.glb --compress draco --texture-compress ktx2

# Android / Filament: Meshopt + KTX2
npx @gltf-transform/cli@4 optimize in.glb android.glb --compress meshopt --texture-compress ktx2 --texture-size 1024

# prep a source for USDZ conversion (strip the web optimizations)
npx @gltf-transform/cli@4 dequantize in.glb tmp.glb
npx @gltf-transform/cli@4 png        tmp.glb clean.glb --formats webp   # WebP -> PNG

# targeted ops: dedup, prune, weld, simplify (LOD), resize textures, draw-call join
npx @gltf-transform/cli@4 simplify in.glb lod.glb --ratio 0.5 --error 0.01
npx @gltf-transform/cli@4 resize   in.glb out.glb --width 1024 --height 1024
```

## Normalize-on-load (engine side, since we don't bake scale)
RealityKit (Swift), after loading the USDZ entity — scale to a target height, drop feet to ground,
wrap so art-local transform never fights world placement:
```swift
let bounds = entity.visualBounds(relativeTo: nil)
let height = max(bounds.extents.y, 0.0001)
entity.scale *= targetHeight / height                 // e.g. targetHeight = 1.8
entity.position.y -= entity.visualBounds(relativeTo: nil).min.y  // feet to ground
// then add `entity` as a child of a wrapper Entity you position in the world
if let anim = entity.availableAnimations.first {
    entity.playAnimation(anim.repeat(), transitionDuration: 0.2)
}
```
Three.js does the same (scale-to-height, center X/Z, drop to y=0, wrap in a Group), then
`AnimationMixer` + `clipAction(...).play()`.

## Verify before shipping
- USDZ: `glb_to_usdz.py` already re-imports and prints `hasAnimation` + bone/mesh counts. Also open
  in Xcode's USDZ preview / on device.
- GLB: `gltf-transform inspect` + Don McCurdy's glTF viewer (gltf-viewer.donmccurdy.com) for color,
  normals, animation.

## Common failure → fix (quick)
| Symptom | Fix |
| --- | --- |
| RealityKit: untextured / pink | WebP texture in USDZ → re-source PNG (`png --formats webp`) |
| RealityKit: no animation | loaded GLB instead of USDZ, or `skeleton:null` → go through Blender → USDZ |
| Character at 1 cm / wrong place | Meshy baked scale → normalize on load (don't apply in Blender) |
| Stray sphere in scene | strip non-main meshes (the converter does) |
| Jitter / splayed fingers | >4 bone weights → limit to 4 on export |
| Looks flat/black (web) | no env map (PBR needs IBL/lights) or KTX2 transcoder not configured |
| `bpy` export TypeError | operator arg differs by Blender version → scripts fall back to a minimal arg set |

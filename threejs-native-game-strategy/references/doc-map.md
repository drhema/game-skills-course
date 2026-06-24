# Local Framework Reference Map

Use these local docs before making framework-specific claims or implementation choices.

## Paths

- Three.js: `/Users/dribrahimm/1-Games/ai-resources/threejs/LLMs.txt`
- GSAP: `/Users/dribrahimm/1-Games/ai-resources/gsap/LLMs.txt`
- WebGL/MDN: `/Users/dribrahimm/1-Games/ai-resources/webgl/LLMs.txt`
- RealityKit: `/Users/dribrahimm/1-Games/ai-resources/realitykit/LLMs.txt`
- Filament: `/Users/dribrahimm/1-Games/ai-resources/filament/LLMs.txt`

## Search Examples

Use `rg` with narrow terms:

```bash
rg -n "GLTFLoader|DRACOLoader|KTX2Loader|AnimationMixer|dispose" /Users/dribrahimm/1-Games/ai-resources/threejs/LLMs.txt
rg -n "WebGL best practices|WebGL2RenderingContext|texture|performance" /Users/dribrahimm/1-Games/ai-resources/webgl/LLMs.txt
rg -n "Entity|RealityView|ModelEntity|Animation|Material|Metal" /Users/dribrahimm/1-Games/ai-resources/realitykit/LLMs.txt
rg -n "gltfio|Engine|Renderer|SwapChain|Material|Texture|Vulkan|OpenGL" /Users/dribrahimm/1-Games/ai-resources/filament/LLMs.txt
rg -n "timeline|ScrollTrigger|ticker|context|kill" /Users/dribrahimm/1-Games/ai-resources/gsap/LLMs.txt
```

## Routing

- Use Three.js docs for web renderer setup, loaders, animation, scene lifecycle, memory disposal, and asset loading.
- Use WebGL/MDN docs for browser-level rendering, context loss, texture limitations, canvas behavior, and PWA-adjacent platform behavior.
- Use GSAP docs only when the task needs animation timelines, scroll-linked web motion, or UI/game-feel motion.
- Use RealityKit docs for iOS native 3D scene setup, entities/components, animation, materials, physics, SwiftUI integration, and Apple platform availability.
- Use Filament docs for Android native 3D rendering, glTF loading, material setup, swap chains, surfaces, render loop, and backend choices.

## Staleness Rule

The `LLMs.txt` files are generated snapshots. If a version-sensitive API, platform requirement, store-policy point, or renderer limitation matters, verify against official live docs before finalizing the recommendation.

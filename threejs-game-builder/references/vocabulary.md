# The Vocabulary — words that unlock games

The thesis: **the difference between an ugly game and a professional one is often a single word.** Same logic, same prompt — swap one word and the whole scene changes. This file is the expandable dictionary. Pick deliberately from each category, state the choices, and the build follows.

---

## 1. Visual style words

Pick **one** primary style. It drives geometry detail, material type, lighting, and post-processing. Each maps to concrete Three.js choices.

| Word | Look | Three.js recipe |
|---|---|---|
| **Low poly** | Faceted, few triangles, clean | `flatShading: true` on `MeshStandardMaterial`; low-segment geometry; ambient + 1 directional light; bright flat palette |
| **Voxel** | Cubes / Minecraft-like | Many box geometries → **merge or `InstancedMesh`**; nearest-filter textures; ambient occlusion fakeable with vertex colors |
| **Pixel art** | Crunchy, retro 2.5D | Render to a small `WebGLRenderTarget`, upscale with `NearestFilter`; or a low-res renderer sized up via CSS `image-rendering: pixelated` |
| **Cell-shaded / toon** | Cartoon, banded light | `MeshToonMaterial` + a gradient map; outline via inverted-hull or post-process edge detect |
| **Flat-shaded** | Hard edges, no smoothing | `flatShading: true`; compute face normals |
| **Isometric** | Angled top-down, no perspective | `OrthographicCamera` at a fixed 30–45° angle |
| **Wireframe** | Lines only, techy | `wireframe: true` or `WireframeGeometry` / `LineSegments` |
| **Retro / PSX** | 90s console, jittery, dithered | Vertex snapping in a shader, affine texture warp, low color depth, fog |
| **Realistic / PBR** | Physically based, photoreal-ish | `MeshStandardMaterial`/`MeshPhysicalMaterial` + HDRI environment map + `ACESFilmicToneMapping` + soft shadows |
| **Claymation** | Soft, matte, handmade | Subsurface-ish soft materials, rounded geometry, soft area lights |
| **Neon / synthwave** | Glowing grid, 80s | Emissive materials + **`UnrealBloomPass`** + dark scene + grid floor + fog |

Post-processing words that amplify a style: **bloom**, **depth of field**, **SSAO** (ambient occlusion), **outline**, **film grain**, **vignette**, **chromatic aberration**, **FXAA/SMAA** (anti-aliasing). These run through `EffectComposer`.

---

## 2. Three.js concept words

Name what you need; precision improves the build. Look any of these up in `resources/threejs-llms.txt`.

- **Cameras:** `PerspectiveCamera` (3D depth), `OrthographicCamera` (isometric/2.5D).
- **Materials:** `MeshBasicMaterial` (unlit), `MeshStandardMaterial`/`MeshPhysicalMaterial` (PBR), `MeshToonMaterial` (cartoon), `ShaderMaterial`/`RawShaderMaterial` (custom), `PointsMaterial` (particles), `SpriteMaterial` (billboards).
- **Lights:** `AmbientLight`, `HemisphereLight`, `DirectionalLight` (sun + shadows), `PointLight`, `SpotLight`, `RectAreaLight`. Most "black screen" bugs = no light.
- **Geometry:** `BoxGeometry`, `SphereGeometry`, `PlaneGeometry`, `CylinderGeometry`, `ExtrudeGeometry`, `BufferGeometry` (custom), `InstancedMesh` (many copies).
- **Controls (addons):** `OrbitControls`, `PointerLockControls` (FPS), `TransformControls`, `FlyControls`, `MapControls`.
- **Loaders (addons):** `GLTFLoader` (models), `TextureLoader`, `RGBELoader` (HDRI), `DRACOLoader` (compressed meshes).
- **Effects:** `EffectComposer`, `RenderPass`, `UnrealBloomPass`, `OutlinePass`, `SSAOPass`, `ShaderPass`.
- **Helpers:** `Clock` (delta-time), `Raycaster` (picking/clicking objects), `Group`, `Fog`/`FogExp2`, shadow maps.
- **Animation:** `AnimationMixer` + `AnimationClip` for skinned/keyframed models; **GSAP** for tweening transforms and UI (see `resources/gsap-llms.txt`).

---

## 3. Genre words

The genre name pulls in expected camera, controls, loop, and spawning. State the genre and these follow automatically:

| Genre | Camera | Controls | Core loop | Watch for |
|---|---|---|---|---|
| **Endless runner** | Chase/3rd-person | lane swipe, jump, slide | run → dodge/collect → speed up → crash | procedural chunk spawning; **instanced** obstacles |
| **FPS** | First-person | `PointerLockControls`, WASD + mouse | move → aim → shoot → enemies | raycast hits; instanced projectiles/enemies |
| **Tower defense** | Iso/top-down ortho | click to place | place → wave spawns → defend → upgrade | pathfinding; instanced enemies |
| **Kart racer** | Chase | steer + accelerate | lap → drift → boost | physics library; track collision |
| **Match-3 / puzzle** | Ortho top-down | click/drag tiles | match → clear → cascade → score | grid logic; tweened swaps (GSAP) |
| **Idle / clicker** | Ortho/fixed | click | tap → earn → upgrade → automate | number formatting; offline progress |
| **Twin-stick shooter** | Top-down | move + aim sticks | move → shoot → swarm → survive | **instancing** for bullets/enemies |
| **Platformer (2.5D)** | Side ortho/persp | run + jump | traverse → avoid → reach goal | physics or custom AABB collision |
| **Survival / sandbox** | 1st/3rd | WASD + interact | gather → craft → build → survive | chunked world; instancing for foliage |

---

## 4. Scale words — instancing

When the user wants **a lot of something**, the word is **instancing** (`InstancedMesh` / instanced buffer geometry). It renders one geometry many times in a single draw call.

- Triggers: grass, leaves, trees, particles, crowds, soldiers, bullets, asteroids, stars, bricks, coins.
- Rule of thumb: more than ~100 identical objects → instance them. Naïvely creating thousands of meshes freezes the browser; instancing makes millions feasible.
- See `references/threejs-patterns.md` for the `InstancedMesh` pattern (per-instance matrix and color).

---

## 5. Realism words — physics

When things must **fall, bounce, collide, or obey gravity**, name a physics library — never hand-roll it.

| Library | Use | Notes |
|---|---|---|
| **cannon-es** | General 3D physics, easiest start | Maintained fork of Cannon.js; great default |
| **Rapier** | High-performance 3D | Rust/WASM, very fast, deterministic |
| **Ammo.js** | Advanced (vehicles, soft bodies) | Bullet physics port; heavier |
| **Matter.js** | **2D only** | Use for 2D/2.5D, not true 3D |

Pattern: create a physics world with gravity, make a rigid body per object, step the world each frame, then copy each body's position/quaternion onto its Three.js mesh. See `references/threejs-patterns.md`.

---

## Worked examples (request → words → build)

- *"A math game where you chop trees and collect numbered logs"* → **low poly** + **collect/sandbox** genre + `InstancedMesh` trees + GSAP pop-in on collect + raycast to click logs.
- *"Subway Surfers but a bird"* → **endless runner** genre + **low poly** style + procedural chunk spawning + instanced obstacles + lane controls + a "sky phase" set-piece.
- *"An FPS with a huge grassy field"* → **FPS** genre + **realistic/PBR** + **instanced** grass (millions of blades, one draw call, wind in a vertex shader) + `PointerLockControls`.
- *"A domino chain builder"* → **physics** (`cannon-es`) + **low poly** + click-to-place + step world on play.
- *"Clone this brain-game screenshot"* → screenshot-to-clone workflow + **isometric/ortho** + tweened tiles.

Swapping one style word (low poly → voxel → cell-shaded) re-skins any of these without touching the logic.

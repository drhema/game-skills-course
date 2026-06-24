# Three.js Patterns — copy-ready idioms

Canonical single-file scaffold and the high-value patterns. Use these instead of re-deriving boilerplate. Verify the chosen version is current with `resources/threejs-llms.txt` (the bundled reference was built from three r184).

## Canonical single-file HTML scaffold (CDN + import map)

This is the default output shape. It runs by opening the file in a browser — no build step.

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Game</title>
  <style>
    html, body { margin: 0; height: 100%; overflow: hidden; background: #0b0e14; }
    canvas { display: block; }
    #hud { position: fixed; top: 12px; left: 12px; color: #fff;
           font: 16px/1.3 system-ui, sans-serif; pointer-events: none; }
  </style>
  <script type="importmap">
  {
    "imports": {
      "three": "https://unpkg.com/three@0.184.0/build/three.module.js",
      "three/addons/": "https://unpkg.com/three@0.184.0/examples/jsm/"
    }
  }
  </script>
</head>
<body>
  <div id="hud">Score: 0</div>
  <script type="module">
    import * as THREE from 'three';
    import { OrbitControls } from 'three/addons/controls/OrbitControls.js';

    // --- Renderer ---
    const renderer = new THREE.WebGLRenderer({ antialias: true });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2)); // cap for perf
    renderer.setSize(innerWidth, innerHeight);
    renderer.shadowMap.enabled = true;
    document.body.appendChild(renderer.domElement);

    // --- Scene & camera ---
    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0x0b0e14);
    scene.fog = new THREE.Fog(0x0b0e14, 20, 80);

    const camera = new THREE.PerspectiveCamera(60, innerWidth / innerHeight, 0.1, 200);
    camera.position.set(6, 6, 10);

    const controls = new OrbitControls(camera, renderer.domElement);
    controls.enableDamping = true;

    // --- Lights (no light = black screen) ---
    scene.add(new THREE.HemisphereLight(0xffffff, 0x223344, 0.7));
    const sun = new THREE.DirectionalLight(0xffffff, 2.2);
    sun.position.set(8, 12, 6);
    sun.castShadow = true;
    scene.add(sun);

    // --- World ---
    const ground = new THREE.Mesh(
      new THREE.PlaneGeometry(60, 60),
      new THREE.MeshStandardMaterial({ color: 0x3a7d44 })
    );
    ground.rotation.x = -Math.PI / 2;
    ground.receiveShadow = true;
    scene.add(ground);

    const player = new THREE.Mesh(
      new THREE.BoxGeometry(1, 1, 1),
      new THREE.MeshStandardMaterial({ color: 0xffcc33, flatShading: true }) // low poly
    );
    player.position.y = 0.5;
    player.castShadow = true;
    scene.add(player);

    // --- Resize ---
    addEventListener('resize', () => {
      camera.aspect = innerWidth / innerHeight;
      camera.updateProjectionMatrix();
      renderer.setSize(innerWidth, innerHeight);
    });

    // --- Game loop (delta-time) ---
    const clock = new THREE.Clock();
    function animate() {
      const dt = clock.getDelta();            // seconds since last frame
      player.rotation.y += dt;                // frame-rate independent
      controls.update();
      renderer.render(scene, camera);
      requestAnimationFrame(animate);
    }
    animate();
  </script>
</body>
</html>
```

Key rules baked in: pinned version, capped pixel ratio, a light, a resize handler, and a **delta-time** loop (multiply movement by `dt` so it's the same on every device).

## Instancing — many objects, one draw call

Use the instant a request implies many similar objects (grass, coins, crowd, bullets).

```js
const count = 5000;
const geo = new THREE.ConeGeometry(0.1, 0.6, 4);          // a grass blade
const mat = new THREE.MeshStandardMaterial({ color: 0x4caf50 });
const grass = new THREE.InstancedMesh(geo, mat, count);

const m = new THREE.Matrix4();
const q = new THREE.Quaternion();
const s = new THREE.Vector3(1, 1, 1);
for (let i = 0; i < count; i++) {
  const x = (Math.random() - 0.5) * 60;
  const z = (Math.random() - 0.5) * 60;
  q.setFromAxisAngle(new THREE.Vector3(0, 1, 0), Math.random() * Math.PI);
  m.compose(new THREE.Vector3(x, 0.3, z), q, s);
  grass.setMatrixAt(i, m);
}
grass.instanceMatrix.needsUpdate = true;
scene.add(grass);
// For millions of blades with wind, drive sway in a vertex shader (ShaderMaterial/onBeforeCompile).
```

To animate per-instance each frame, update matrices and set `instanceMatrix.needsUpdate = true`. Per-instance color: `setColorAt(i, color)`.

## Physics — cannon-es (default 3D)

Add to the import map: `"cannon-es": "https://unpkg.com/cannon-es@0.20.0/dist/cannon-es.js"`.

```js
import * as CANNON from 'cannon-es';

const world = new CANNON.World({ gravity: new CANNON.Vec3(0, -9.82, 0) });

// ground
world.addBody(new CANNON.Body({ type: CANNON.Body.STATIC, shape: new CANNON.Plane(),
  quaternion: new CANNON.Quaternion().setFromEuler(-Math.PI / 2, 0, 0) }));

// a falling box, paired with its mesh
const boxBody = new CANNON.Body({ mass: 1, shape: new CANNON.Box(new CANNON.Vec3(0.5,0.5,0.5)) });
boxBody.position.set(0, 8, 0);
world.addBody(boxBody);

// in the loop: step physics, then copy transforms onto meshes
function step(dt) {
  world.step(1/60, dt, 3);
  player.position.copy(boxBody.position);
  player.quaternion.copy(boxBody.quaternion);
}
```

Pattern is identical for **Rapier** (faster, WASM — `await RAPIER.init()` first) and **Ammo.js**. **Matter.js is 2D only.** Choose per the vocabulary table.

## Controls per genre

- **Orbit viewer:** `OrbitControls` (above).
- **FPS:** `PointerLockControls` — `controls.lock()` on click; WASD updates a velocity vector; apply with `dt`.
- **Endless runner:** read swipe/arrow keys → tween player between fixed lane X positions (GSAP `gsap.to(player.position, {x: laneX, duration: 0.15})`).
- **Click to pick/place:** `Raycaster` from camera through normalized pointer coords → `intersectObjects` → act on the first hit.

```js
const raycaster = new THREE.Raycaster();
const pointer = new THREE.Vector2();
addEventListener('pointerdown', (e) => {
  pointer.set((e.clientX/innerWidth)*2 - 1, -(e.clientY/innerHeight)*2 + 1);
  raycaster.setFromCamera(pointer, camera);
  const hit = raycaster.intersectObjects(scene.children)[0];
  if (hit) { /* select / place / shoot */ }
});
```

## Post-processing (style amplifiers)

```js
import { EffectComposer } from 'three/addons/postprocessing/EffectComposer.js';
import { RenderPass } from 'three/addons/postprocessing/RenderPass.js';
import { UnrealBloomPass } from 'three/addons/postprocessing/UnrealBloomPass.js';

const composer = new EffectComposer(renderer);
composer.addPass(new RenderPass(scene, camera));
composer.addPass(new UnrealBloomPass(new THREE.Vector2(innerWidth, innerHeight), 0.8, 0.4, 0.85));
// render with composer.render() instead of renderer.render(); also resize the composer.
```

## Loading models (GLTF)

```js
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
new GLTFLoader().load('model.glb', (gltf) => {
  scene.add(gltf.scene);
  // skinned animation: const mixer = new THREE.AnimationMixer(gltf.scene);
  // mixer.clipAction(gltf.animations[0]).play();  then mixer.update(dt) in the loop.
});
```

## Performance checklist (ship this, not a frozen tab)

- Cap `setPixelRatio(Math.min(devicePixelRatio, 2))`.
- Instance anything repeated; merge static geometry (`BufferGeometryUtils.mergeGeometries`).
- Reuse materials/geometries; `dispose()` what you remove.
- Keep lights and shadow-casters few; shadow maps are expensive.
- Use `FogExp2` to cull distant detail; set sensible camera `far`.
- Prefer `MeshStandardMaterial` over `MeshPhysicalMaterial` unless you need the extra features.

## Common "it's broken" causes

- **Black screen:** no light, or camera inside/behind geometry, or nothing added to scene.
- **Nothing animates:** forgot `requestAnimationFrame(animate)` or `renderer.render`.
- **Import error:** import-map path wrong, or addon imported without the `three/addons/` prefix.
- **Jelly/too-fast motion:** movement not multiplied by `dt`.
- **Stretched view:** missing resize handler / `camera.updateProjectionMatrix()`.

# Meshy image→GLB — reference

Detail behind [`SKILL.md`](SKILL.md): the API, parameters, tuning, and troubleshooting.
Docs: <https://docs.meshy.ai/>

## API (all under `https://api.meshy.ai/openapi/v1`)
Auth: header `Authorization: Bearer $MESHY_KEY` on every request.
Each `POST` returns `{"result": "<task_id>"}`; then `GET <endpoint>/<task_id>` and poll `status`
(`PENDING → IN_PROGRESS → SUCCEEDED` | `FAILED` | `CANCELED` | `EXPIRED`) with a `progress` 0–100.

| Step | Method + path | Key body fields |
| --- | --- | --- |
| Generate | `POST /image-to-3d` | `image_url` (http URL **or** `data:<mime>;base64,…`), `should_texture`, `topology:"triangle"`, `target_polycount`, `model_type:"standard"`, `target_formats:["glb"]` |
| Reduce | `POST /remesh` | `input_task_id` (the image-to-3d id), `target_polycount`, `topology`, `target_formats:["glb"]` |
| Rig+animate | `POST /rigging` | `input_task_id` (the **remesh** id), `height_meters` |
| Fetch result | `GET /<endpoint>/<id>` | — (read `status`, `progress`, and the GLB url(s)) |

The GLB url(s) live somewhere in the SUCCEEDED result JSON (e.g. `model_urls.glb`, plus animated
variants for rigging). The script finds every `http…​.glb` string and prefers paths mentioning
`run`/`walk`/`anim`.

## Parameters & tuning
| Asset | `--mode` | `--polycount` | `--height` | Texture | Compress |
| --- | --- | --- | --- | --- | --- |
| Player / pursuer (character) | `rigged` | 20000 | ~1.8 | yes | yes |
| Seller / customer (NPC) | `static` | 9000 | — | yes | yes |
| Crate / package / scooter (prop) | `static` | 10000 | — | yes | yes |

- **`target_polycount`**: image-to-3d uses 30000 as a generation hint, but the **remesh** value is what
  actually bounds the mesh. Keep characters ≤20k, props/NPCs ≤10k for a comfortable mobile budget.
- **`--height`** only scales the *rig*; the game re-normalizes display size on load, so it need not be exact.
- **`--no-texture`** skips PBR baking — faster, smaller, untextured (use for greybox/placeholder).

## Compression (`--compress`)
Runs `npx @gltf-transform/cli@4 optimize <glb> <glb> --compress quantize --texture-compress webp
--texture-size <N>`. Typical **10–30×** shrink (e.g. ~12 MB → ~0.5–1.7 MB). Uses
**KHR_mesh_quantization + EXT_texture_webp**, both loaded **natively by three.js with no decoder**
(do **not** use Draco/meshopt here — they'd need a WASM decoder shipped and wired into GLTFLoader).

## Gotchas
- **Rigging rejects > 300000 faces.** Raw image-to-3d meshes are ~500k → always remesh first. The script
  does this unconditionally.
- **Remesh route is `/openapi/v1/remesh`** — an error message once claimed `v2`; that route 404s. Trust v1.
- **Auto-rig gives only walk + run** (no jump/roll/idle/stumble). Fine for an endless runner; for richer
  motion, retarget the rigged GLB through **Mixamo** (the skeleton is standard glTF).
- **bash 3.2 (macOS) has no `declare -A`.** This script avoids associative arrays and `mapfile`.
- **Generation is slow** (minutes per asset) and **costs credits** — each `--mode rigged` run is 3 Meshy
  tasks (generate + remesh + rig). Batch overnight if doing many.
- **Key hygiene:** pass via `MESHY_KEY`; never commit it. Rotate any key shared in plaintext.

## Game integration recap (Delivery Runner)
- Save under `delivery-runner/game/public/models/` (`player.glb`, `pursuer.glb`, `npcs/*.glb`, `props/*.glb`).
- The game's loader **normalizes** every model (scale-to-target-height, center, feet-to-ground, rotate
  180° to face into the screen) and wraps it in a parent group, so don't pre-transform the mesh.
- Replacing a file at an existing path needs **no code change** (same filename → same loader/clone path).
  New asset *types* need a new pool + loader call in `src/main.ts`.
- Loader HEAD-probes each url and falls back to procedural greybox on failure → a bad/missing model
  never crashes the game.

## Troubleshooting
| Symptom | Cause / fix |
| --- | --- |
| `no API key` | `export MESHY_KEY=msy_…` or pass `--key`. |
| submit prints empty id | bad key, no credits, or rate-limited — check the Meshy dashboard. |
| `rigging FAILED … 300000` | polycount too high — lower `--polycount` (script remeshes, but verify it ran). |
| `no GLB url found` | result had no glb (e.g. texture step still running) — re-run; check the printed JSON. |
| character faces camera / wrong size | expected — the **game** rotates/scales on load; don't fix in the model. |
| compress skipped | `npx` not on PATH (install Node) — the uncompressed GLB still works, just larger. |
| model sinks/floats in game | a game-side loader issue, not Meshy — see `game-tricks.md` §3.1 (wrapper-group fix). |

# Bundled Resources Index

`references/resources/` holds compact, AI-optimized API references ("LLMs.txt" format: per-class summaries with constructors, properties, methods, and lookup keywords — code samples reduced to identifier-only notes). Grep them for exact APIs instead of guessing.

| File | Size | What it is | When to use |
|---|---|---|---|
| **`threejs-llms.txt`** | ~750 KB | The full Three.js API (r184): cameras, materials, lights, geometry, loaders, controls, post-processing, math. | **Primary reference.** Look up any Three.js class before using it. |
| **`gsap-llms.txt`** | ~185 KB | GSAP animation library: tweens, timelines, easing, plugins. | Tweening transforms, UI, juice (lane swaps, pop-ins, camera moves). |
| **`webgl-llms.txt`** | ~235 KB | Low-level WebGL API. | Custom shaders, raw rendering, debugging GL-level issues. |
| `filament-llms.txt` | ~60 KB | Google **Filament** — a **native** (C++/Android) PBR renderer. | **Not for browser games.** Bonus reference only; do not use for Three.js builds. |
| `realitykit-llms.txt` | ~2.1 MB | Apple **RealityKit** — **native** iOS/visionOS AR framework. | **Not for browser games.** Bonus reference only; off-topic for web Three.js. |

For browser Three.js games you build with this skill, the relevant files are **threejs**, **gsap**, and **webgl**. Filament and RealityKit are included because the user asked to bundle all resources, but they target native platforms, not the browser.

## How to look something up

```bash
# Exact class entry (constructor, properties, methods):
grep -i -A8 "### InstancedMesh" references/resources/threejs-llms.txt

# Find which class owns a concept by keyword:
grep -i -B2 "Lookup keywords:.*shadow" references/resources/threejs-llms.txt

# A GSAP method:
grep -i -A6 "timeline" references/resources/gsap-llms.txt
```

These files are large — always `grep` for the entry you need; never read one in full into context.

## Regenerating / updating

The original generator scripts live in the project at `ai-resources/<lib>/build_<lib>_llms.py` (not copied into the skill). Re-run those against the live docs to refresh a reference, then re-copy the updated `LLMs.txt` here.

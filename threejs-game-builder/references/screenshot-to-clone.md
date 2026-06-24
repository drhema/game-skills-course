# Screenshot → Clone

When the user has **no words but has an image** — a game they found and want something similar — the picture *is* the prompt. Read the image and rebuild it as a Three.js game, then let them tweak.

## Workflow

1. **Read the screenshot carefully.** Extract:
   - **Genre & core mechanic** — what does the player do? (match tiles, drive, shoot, place towers, run, drag…)
   - **Camera/view** — isometric, top-down orthographic, first-person, side, 3rd-person chase.
   - **Visual style** — map it to a style word (low poly, voxel, flat, pixel, cell-shaded, realistic). State which.
   - **Layout & UI** — grid size, HUD elements (score, timer, lives, buttons), board dimensions, color palette (pull approximate hex values).
   - **Objects** — distinct pieces, are any repeated many times (→ instancing)?
   - **Motion/physics** — falling, bouncing, sliding, gravity (→ physics library)?
2. **Restate what you see** in 3–5 lines and name the words you'll use, so the user can correct a misread before you build.
3. **Rebuild, don't trace.** Recreate the *mechanic and feel*, not a pixel-perfect copy. Use the canonical scaffold and the matching genre pattern.
4. **Then add their tweaks.** The point of cloning is to make a custom version — invite their own features once the base runs.

## Mapping cues → build

| What you see | Likely build |
|---|---|
| Flat angled board, no perspective | `OrthographicCamera`, isometric style |
| Grid of tiles, swap/clear | match-3/puzzle logic + GSAP tweened swaps + raycast picking |
| Road receding to horizon, obstacles | endless runner: procedural chunks + instanced obstacles + chase camera |
| Many identical units/enemies | `InstancedMesh` |
| Things stacking/falling/bouncing | physics library (`cannon-es`/Rapier) |
| Cartoon outlines, banded shading | `MeshToonMaterial` + outline pass |
| Glowing elements on dark bg | emissive + `UnrealBloomPass` |
| HUD with score/lives/timer | DOM overlay (`#hud` div), updated each frame |

## Cautions

- **Don't reproduce trademarked art, logos, characters, or copyrighted level layouts.** Clone the *mechanic and genre*, use original/free assets (Kenney, Quaternius, Poly Pizza), and an original name. Treat the screenshot as inspiration for systems, not a sprite source.
- If the screenshot is ambiguous, ask one clarifying question (e.g. "is this turn-based or real-time?") rather than guessing wrong and building the whole thing.
- State assumptions you had to make so the user can redirect cheaply.

# Game Skills Course

Reusable Codex / Claude skills for planning, building, converting, and shipping AI-assisted game projects.

This repository accompanies the YouTube tutorial:

[Developing a game from scratch with AI and no programming experience](https://www.youtube.com/watch?v=ef_Yjsd9XBI)

## What's Included

| Skill | Purpose |
| --- | --- |
| `game-idea-to-gdd` | Turns a rough game idea or reference game into a structured Game Design Document before coding starts. |
| `threejs-game-builder` | Builds browser/WebGL game prototypes with Three.js using clear game-development vocabulary, performance rules, and working scaffolds. |
| `threejs-native-game-strategy` | Plans and reviews the path from a Three.js web game to native iOS and Android apps. |
| `meshy-image-to-glb` | Converts 2D concept art into optimized GLB models using Meshy AI. Useful for characters, NPCs, and props. |
| `blender-game-3d` | Converts and optimizes 3D assets for web, iOS, and Android using Blender, including GLB and USDZ export workflows. |

## How To Use These Skills

Clone the repository:

```bash
git clone https://github.com/drhema/game-skills-course.git
```

Copy the skill folders into your agent skills directory.

For Codex-style local skills:

```bash
mkdir -p ~/.agents/skills
cp -R game-skills-course/* ~/.agents/skills/
```

For Claude Desktop-style skills, copy the same skill folders into your Claude skills directory if your setup supports local skills.

Restart your coding agent after copying the folders so it can discover the new skills.

## Recommended Workflow

1. Start with `game-idea-to-gdd`.
   Use it to turn a vague idea such as "make a game like Subway Surfers" into a clear GDD with mechanics, camera, controls, progression, assets, backend needs, and first-playable scope.

2. Use `threejs-game-builder` for the first playable web version.
   Build the web prototype first because it is faster to test, easier to deploy, and gives the AI a concrete reference before native mobile work.

3. Use `meshy-image-to-glb` and `blender-game-3d` for assets.
   Generate or convert characters, NPCs, props, textures, and platform-specific formats such as GLB for web/Android and USDZ for iOS.

4. Use `threejs-native-game-strategy` before starting iOS or Android.
   It helps separate shared game data from platform-specific rendering and avoids blindly copying Three.js code into native apps.

## Example Prompts

Create a GDD:

```text
Use game-idea-to-gdd. I want to make a mobile endless runner inspired by Subway Surfers, but themed around Cairo street delivery. Ask me questions first.
```

Build the web prototype:

```text
Use threejs-game-builder. Build the first playable Three.js version from the approved GDD. Focus on 3 lanes, back camera, jump, roll, coins, obstacles, and a simple HUD.
```

Plan native conversion:

```text
Use threejs-native-game-strategy. I have a working Three.js web game. Plan the iOS SwiftUI/RealityKit and Android Kotlin/Filament versions while keeping one shared backend.
```

Convert an image into a 3D model:

```text
Use meshy-image-to-glb. Convert this full-body character image into a rigged GLB with a run animation for the game.
```

Prepare iOS assets:

```text
Use blender-game-3d. Convert this animated GLB into a RealityKit-safe USDZ and verify the texture and skeletal animation survive export.
```

## Notes

- These skills are intended to guide AI agents. They are not standalone applications.
- Keep API keys and secrets out of this repository.
- Generated game assets can be large; store production assets in the game project, not inside this skills repository unless they are small examples.
- Always test the generated game in a real browser or simulator. A compile-only pass is not enough for games.

## License

Use these skills as course material and adapt them for your own AI-assisted game-development workflow.

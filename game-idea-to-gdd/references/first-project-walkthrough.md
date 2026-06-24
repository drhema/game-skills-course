# First Project Walkthrough — "Falling Catch"

Use this when the user is a beginner, has no reference games, or asks "what should I actually build first?". It is a concrete, engine-agnostic starter that teaches the core concepts a real game needs, without the complexity of a full production. Hand it to a beginner *alongside* a light GDD, not instead of one.

> Mirror the user's language. For an Arabic-speaking learner, explain in Arabic and pair the key English term (it's what they'll search for): the **game loop** (حلقة اللعبة), **collision** (التصادم), **state** (الحالة).

## The game in one sentence

A square at the bottom moves left/right to **catch** blocks falling from the top. Catching scores points; missing costs a life; survive/score enough to win, lose all lives to end.

This tiny game contains the same skeleton as any game: a **game loop**, **input**, **movement**, **collision**, **scoring**, **win/lose states**, and a **state machine** (menu → play → game over).

## The three things every game has

1. **Game loop** — the game repeats this every frame, ~60×/second:

   ```text
   loop forever:
       read input        (which keys are down?)
       update             (move things, check collisions, update score)
       render             (draw everything in its new position)
   ```

   Nothing in a game happens "once and stops" — it happens a little bit, every frame. This is the single most important idea.

2. **State** — the game is always in exactly one state: `MENU`, `PLAYING`, or `GAME_OVER`. Input and updates mean different things in each (in `MENU`, pressing Space starts the game; in `PLAYING`, arrows move the player). Don't run gameplay while on the menu.

3. **Rules as "When X → Do Y"** — all gameplay logic is just event → response:

   ```text
   When Right pressed         -> move player right
   When Left pressed          -> move player left
   When a block hits the floor -> remove it, lose 1 life
   When a block touches player -> remove it, score += 1
   When score reaches 20       -> WIN
   When lives reach 0          -> GAME_OVER
   ```

## Spec for the first build

- **Play area:** 400 × 600 (width × height).
- **Player:** a 60 × 20 rectangle near the bottom; moves left/right, clamped to the screen edges.
- **Falling blocks:** 30 × 30 squares; spawn at a random x at the top every ~1 second; fall at a steady speed (scaled by delta-time so it's the same on fast and slow devices).
- **HUD:** score (top-left), lives (top-right) — start at 3 lives.
- **Win:** reach 20 points. **Lose:** lives hit 0.

## What to build first (do these in order — one working step at a time)

1. **An empty loop that draws a still player.** Get a window, a player rectangle, and the loop running. Nothing moves yet. (Proves your setup works.)
2. **Move the player with arrow keys.** Add input + movement + edge clamping. Now it *feels* alive.
3. **Spawn one falling block and make it fall.** Add a timer and gravity/fall speed.
4. **Add collision** — block vs player (catch) and block vs floor (miss). Wire up the two "When X → Do Y" rules.
5. **Add score, lives, and the HUD text.**
6. **Add the three states + the start/win/game-over screens.** This is your state machine.
7. **Polish (optional):** a catch sound, a tiny particle/flash on catch, faster blocks as score rises (your first difficulty knob).

Each step is runnable. If a step breaks, you only have a few new lines to check — that's the point of building in this order.

## Where to build it

Pick the path that matches the user; all can build the spec above.

- **Web (no install, share by link):** plain HTML5 Canvas + JavaScript, or **Phaser.js** (2D), **Three.js** / **Babylon.js** (3D). Best first choice for most beginners.
- **Game engine (visual editor, exports to mobile/PC):** **Godot** (free, beginner-friendly), **Unity**, or **Unreal**.
- **Mobile-native:** Unity, Godot, or **Flutter Flame** for simple 2D.

## Free placeholder assets (don't draw your own yet)

- **Art/sprites:** Kenney.nl (huge free packs), OpenGameArt.org, itch.io free assets.
- **Sound/music:** freesound.org, OpenGameArt, Kenney audio packs.

Use plain colored rectangles for the very first build — placeholders are correct, not lazy. Add art only once the game *works*.

## Habits to start now

- **Save backups / use version control (Git)** from day one — the classic beginner disaster is losing everything to one bad change.
- **Playtest by feel:** play your own build, notice "this is too fast / too hard", change **one** number, play again. That loop *is* game design.

## Bridge to the GDD

When the user is ready for more, map this starter onto the GDD template:

- "Falling Catch" → §1 Executive Summary & §5 Core Loop
- the "When X → Do Y" rules → §6 Mechanics
- MENU/PLAYING/GAME_OVER → §17 Game State Machine
- the catch/miss feedback → §13 Art/Audio & §14 Game Feel
- "faster blocks as score rises" → §8 Progression & §29 Balancing

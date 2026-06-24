# Game Design Document Template

Use this template when the user asks for a GDD, game design document, full game plan, or production-ready planning document.

## How to use this template

- **Write decisions, not labels.** Every section is prose or a table that states *the choice, the reason, and one concrete example or number.* "Scoring: points" is a failure; "Score = coins × combo multiplier; combo resets on hit; shown top-right" is a decision. (See the worked examples in §5 and §17.)
- **Size it to the user.** A beginner / solo / jam GDD covers fewer sections at one page; mark the rest skipped. A studio GDD uses the full set. Do not pad.
- **Mark non-applicable sections "N/A" with a one-line reason** instead of generating filler (e.g. *"Backend: N/A — fully offline single-player"*). Sections tagged *(conditional)* are the usual candidates.
- **GDD vs TDD.** The technical sections (§22–§25) are design-level. For a larger project, split them into a separate Technical Design Document and keep this one focused on design.
- **Living document.** Keep a working title, a last-updated note, and an "Open Questions / TBD" list at the top so the doc stays honest as decisions firm up.

### Sections
Concept: 1 Executive Summary · 2 Design Pillars & Non-Goals · 3 Idea & Objective · 4 Target Player & Experience
Design: 5 Core Gameplay Loop · 6 Mechanics & Rules · 7 Controls & Input · 8 Progression & Motivation · 9 Economy & Progression Math *(conditional)*
Content & world: 10 Game Content · 11 Level Design & Pacing · 12 Story & Characters *(conditional)*
Presentation: 13 Art, Animation & Audio · 14 Game Feel & Camera
Player flow: 15 UI & HUD · 16 Onboarding / FTUE · 17 Game State Machine
Data, online, business: 18 Data & Save · 19 Backend & Online *(conditional)* · 20 Monetization, Marketing, Analytics & Launch *(conditional)* · 21 Accessibility & Localization
Technical: 22 Technical Architecture · 23 Runtime Loop & Update Model · 24 Performance & Optimization · 25 Security & Privacy *(conditional)*
Production & quality: 26 Scope & First Playable · 27 Risks & Dependencies · 28 Testing & QA Plan · 29 Playtesting & Balancing · 30 Milestones

---

## 1. Executive Summary

- Working title
- One-sentence pitch (the elevator hook)
- Genre and format
- Target platform(s)
- Target player
- Reference games
- Core promise to the player (the single feeling/experience you guarantee)

## 2. Design Pillars & Non-Goals

The 3–5 principles every decision must serve, and the things you are deliberately *not* doing.

- Design pillars (e.g. "one-thumb playable", "every death feels fair", "a run is under 2 minutes")
- Non-goals / explicit cuts (e.g. "no story mode", "no PvP", "no online in v1")

Pillars resolve arguments later; non-goals prevent scope creep.

## 3. Game Idea and Objective

- Game premise
- Main player goal
- Session goal (what one play session is about)
- Long-term goal (what keeps them across sessions)
- Primary challenge
- Unique hook (why this and not the reference game)

## 4. Target Player and Experience

- Audience profile
- Player fantasy (who the player gets to *be*)
- Desired emotional experience
- Skill level and expected familiarity
- Session length
- Accessibility expectations (expanded in §21)

## 5. Core Gameplay Loop

Describe the repeated design loop (this is the *economy/decision* loop; the *runtime* loop is §23):

```text
Player action -> Game response -> Reward/risk -> Progression -> Next decision
```

Write 2–4 sentences naming the **primary verb, the feedback, the reward, and what resets.** Include:

- Primary verbs (the 1–3 actions the player does constantly)
- Moment-to-moment loop (seconds)
- Level/session loop (minutes)
- Meta-progression loop (across sessions)

> **Worked example.** "Player swipes to switch lanes (verb); coins and a rising combo meter reward clean dodges (reward + feedback); a single hit ends the run and banks coins toward upgrades (risk + reset). A run lasts ~60–90s; the meta loop is spending coins on permanent upgrades between runs."

## 6. Mechanics and Rules

For each: state the rule, the constraint, and how it's tuned.

- Movement
- Interaction
- Core genre mechanics (combat, puzzle, racing, building, etc.)
- Resource systems
- Scoring (the exact formula)
- Win conditions
- Lose/fail conditions
- Difficulty rules (the specific knobs — see §29)

## 7. Controls and Input

- Input methods: keyboard/mouse, touch, gamepad, motion (multi-select)
- Default control map
- Mobile gestures if relevant
- Input edge cases (simultaneous inputs, dead zones, lost focus)
- Accessibility: remapping, hold-vs-toggle (see §21)

## 8. Progression and Motivation

- Level/stage progression
- Difficulty curve (the shape: ramp, plateaus, spikes)
- Rewards
- Achievements
- Unlockables
- Daily/weekly challenges
- Retention loops (what brings them back tomorrow)

## 9. Economy & Progression Math *(conditional — currency, upgrades, crafting, or IAP)*

Model the economy or it breaks (runaway inflation or pay-walls). Cover:

- Currency table: each currency with its **sources/faucets** and **sinks/drains**
- Earn rate vs spend rate per session and per day
- Price and upgrade cost curves (state the formula)
- XP/level curve formula and target level pacing
- Target time-to-unlock for key items
- Sanity check: do free and paying paths both stay tensioned?

> **Worked example.** Currency *coins*. Sources: ~50/run avg, +25 daily login. Sinks: upgrades at 100/250/600 (geometric ×2.4), cosmetics 300. Level curve: `XP_to_next = 100 * level^1.5`. Target: tier-1 upgrade affordable in ~2 runs; full tree ~3 weeks F2P. Sanity: total daily faucet < cheapest meaningful sink, so goals retain tension.

## 10. Game Content

- Levels or missions
- Environments
- Characters
- Enemies or obstacles
- Items, power-ups, inventory, or abilities
- Bosses or special challenges
- Which content is required for first playable vs later (tie to §26)
- Which content is expensive to produce

## 11. Level Design & Pacing

The methodology, not just a level list:

- **Segment grammar** — named chunk/beat types (intro, develop, twist, rest, climax — or easy/medium/hard/rest) and the rules for sequencing them
- **Mechanic introduction schedule** — teach → test → combine, one new thing at a time
- **Reusable building blocks** — tiles, encounter templates, chunk library
- **Procedural rules** (for endless/runner/roguelike) — assembly + difficulty ramp over distance/time
- Intensity/pacing curve (cross-reference the difficulty curve in §8)

> **Worked example (runner).** Chunks tagged easy/medium/hard/rest. Rule: never two hard chunks back-to-back before 500m; insert a rest chunk every ~4 chunks. Teach order: 0–200m jump only; 200–500m add slide; 500m+ combine.

## 12. Story and Characters *(conditional)*

- Story premise
- World and setting
- Main characters
- NPCs
- Narrative delivery method (cutscene, environmental, dialogue, none)
- Dialogue/cutscene needs

## 13. Art, Animation, and Audio

- Visual style and references
- Character art
- Environment art
- UI art
- **Animation list** — per character: idle, walk, run, jump, attack, hit, death; per object: collect, open, move
- **Sound effects** — the critical-feedback set (jump, collect, hit, win, lose)
- **Music** — mood per context, and whether it's adaptive/dynamic (layers, intensity states) or looped tracks
- **Audio mixing/states** — ducking on pause, mute behavior, SFX vs music volume
- Feedback moments that need audio/visual polish

## 14. Game Feel & Camera

Often the difference between "works" and "feels good":

- **Juice / game feel** — screen shake, hit-stop/freeze frames, particles, tweens, easing, anticipation/follow-through — list the moments that get it (landing, hit, collect, death)
- **Camera** — view (2D side/top/iso, 3D follow/orbit), framing, follow lag, look-ahead, zoom, screen shake authority, what the camera does on death/transition

## 15. UI and HUD

- Start screen
- Settings
- Pause menu
- Gameplay HUD (score/health/currency/timer indicators — state what's always visible)
- Win screen
- Game Over screen
- Shop, inventory, map, or progression screens if relevant
- How the game communicates damage, rewards, progress, failure, and success

## 16. Onboarding / First-Time User Experience (FTUE)

The biggest driver of retention — players quit in the first 60 seconds if lost.

- First-session script: what the first ~30–60 seconds looks like
- Teaching method: contextual prompts vs forced tutorial vs learn-by-design
- One-mechanic-at-a-time introduction order
- Skip/replay handling on repeat launches
- First-session success criterion (e.g. "80% of new players reach the first checkpoint")
- *(if analytics in scope)* FTUE funnel events to find drop-off

## 17. Game State Machine

The states the game moves between and the legal transitions — beginners universally get this wrong (input firing during pause, music not stopping on game-over).

- **State list** (e.g. Boot, MainMenu, Loading, Playing, Paused, LevelComplete, GameOver, Settings)
- **Transition table** — every legal transition and its trigger
- **Per-state notes** — what updates / renders / accepts input, and what is suspended

> **Worked example.** Transitions: `Playing --(pause)--> Paused --(resume)--> Playing`; `Playing --(hp<=0)--> GameOver --(retry)--> Loading`. In **Paused**: simulation frozen (time_scale 0), input limited to menu nav, music ducked. In **GameOver**: simulation stopped, telemetry `run_ended` fired.

## 18. Data and Save Systems

- What must be saved (current level, score, coins, lives, settings, unlocks, achievements)
- **Save format and a schema `version` field**
- **Migration policy** when the format changes across updates (vN → vN+1) — so an update doesn't brick existing saves
- **Corruption handling / safe write** (write-temp-then-rename, backup slot)
- Save slots and autosave cadence (when does it save?)
- Local save (PlayerPrefs / LocalStorage / JSON / SQLite) vs cloud
- **Local-vs-cloud conflict resolution** (last-write-wins, merge, or prompt)
- Restore behavior

## 19. Backend and Online Systems *(conditional)*

Include only if relevant:

- User accounts / authentication
- Leaderboards
- Cloud save
- Multiplayer / session sync
- In-app purchases
- Push notifications
- Admin/content tools
- Anti-cheat (see §25 for depth)

## 20. Monetization, Marketing, Analytics, and Launch *(conditional)*

- Monetization model (premium, F2P, ads, IAP, subscription)
- Store/platform requirements
- Analytics events (the specific events and what question each answers)
- Retention metrics (D1/D7/D30)
- Launch channels
- Trailer/screenshots/key art needs
- Competitive/market positioning
- Community or live-ops plan

## 21. Accessibility & Localization

- **Accessibility** — colorblind-safe palette/patterns, control remapping, hold-vs-toggle, subtitles/captions, reduce-motion/screen-shake toggle, text scaling, difficulty/assist options
- **Localization** — which languages, RTL support (e.g. Arabic), text expansion in UI, externalized strings, locale-aware number/date/currency formatting, localized store copy

## 22. Technical Architecture

Do not fill until gameplay and scope are clear. For larger projects, split into a separate TDD.

- Recommended engine/framework (and *why* it fits this game — e.g. Phaser/Three.js/Babylon for web, Unity/Unreal/Godot for engine, native/Flutter Flame for mobile)
- Client architecture / modules
- Backend architecture (if any)
- Database entities
- API list
- Deployment plan
- Platform constraints
- Build/export requirements

## 23. Runtime Loop & Update Model

The per-frame engineering loop (distinct from the design loop in §5) — the foundational concept for anything real-time.

- Fixed vs variable timestep, and target tick rate vs render FPS
- Deterministic vs frame-rate-dependent simulation
- How delta-time is applied to movement/physics (frame-rate independence)
- Subsystem update order (input → AI → physics → collision → animation → render)
- How `pause` (time_scale 0) and `slow-mo` (time_scale < 1) flow through the loop
- Collision/physics as a *design* decision (what collides, response rules), not only a test

> **Worked example.** `while (running) { dt = clock.tick(); input.poll(); state.update(dt); physics.step(dt); render(); }` — fixed 60 Hz sim with interpolated render; all movement multiplied by `dt`; pause sets `time_scale = 0`.

## 24. Performance and Optimization

- Target FPS and target devices (incl. low-end)
- Loading-time and app-size targets
- Asset optimization (image/texture/audio compression)
- Object pooling and off-screen culling (reuse, don't re-create; disable what's off-screen)
- Reduce heavy effects / moving-object counts
- Offline behavior

## 25. Security and Privacy *(conditional — when backend, accounts, purchases, multiplayer, analytics, anti-cheat, admin, or UGC are in scope)*

- Account security / authentication
- Purchase validation (server-side receipt checks)
- Save integrity (don't trust the client)
- Anti-cheat (what's authoritative server-side; obfuscation; rate limits)
- Admin access controls
- User-generated content moderation
- Analytics/privacy consent (GDPR/CCPA)
- Child-safety requirements (COPPA) if aimed at children

## 26. Scope & First Playable

Where the scope-down decision lands in the artifact.

- Each major feature tagged **Must / Should / Could / Won't** (MoSCoW), with the v1 cut line
- The single smallest version that is still fun (the first playable)
- What's in the vertical slice
- What's explicitly deferred or cut

## 27. Risks & Dependencies

- **Risk register** — table of Risk | Likelihood | Impact | Mitigation | Owner (absorb the "what's risky/unknown/expensive?" answers here)
- **Dependencies** — system-to-system blockers, third-party SDKs/services, store/platform approvals (with lead times), asset/font/licensing dependencies, critical path

> **Example.** Risk: "procedural layouts can be unfair" (likelihood med / impact high) → mitigation: seed validation + handcrafted fallback chunks. Dependency: leaderboard depends on backend auth; IAP depends on store approval (~2 wk lead).

## 28. Testing & QA Plan

Engineering verification ("does it work / not crash"):

- Core loop tests
- Controls tests
- Collision/physics tests
- Frame-rate-independence / timestep tests
- UI flow tests
- Save/load and **migration** tests
- Backend/API tests
- Performance tests
- Device/browser/platform matrix
- Monetization/purchase sandbox tests
- Regression tests

## 29. Playtesting & Balancing

Design validation ("is it fun / is it fair") — a different discipline from §28.

- Playtest cadence tied to milestones (first playable, vertical slice, alpha, beta)
- Tester types: fresh/"kleenex" testers for FTUE vs returning testers for balance
- What to observe: where players get stuck, rage-quit points, FTUE drop-off, first-death cause
- Capture method: think-aloud, no help for first N minutes, recordings, post-play survey
- Metrics: completion %, avg deaths/level, quit points
- **Balancing loop:** form one hypothesis, change **one** knob, re-test, compare, keep or revert
- Target curve (e.g. ~90% of testers clear level 1 unaided; failure rate climbs gradually, no single wall)

## 30. Milestones

Map *this game's* features to phases (don't just list generic phases):

1. Concept lock
2. Paper prototype or simple interactive prototype
3. First playable
4. Vertical slice
5. Content production
6. Alpha
7. Beta
8. Launch candidate
9. Launch
10. Post-launch updates

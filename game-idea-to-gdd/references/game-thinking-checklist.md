# Game Thinking Checklist

Use this checklist to find gaps in a game idea before implementation. Use it during the question phase and for missing-systems / scope-risk passes. Skip groups that don't apply to the game's scope.

## Reference and Positioning

- What games are closest references?
- What does the new game copy, avoid, or improve?
- What is the main hook?
- Why would a player choose this game over the references?

## Player

- Who is the target player, and are they a beginner or experienced?
- What does the player do every 5 seconds?
- What does the player feel when playing?
- What skill is the player improving?
- What makes the player return?

## Core Loop

- What is the smallest repeated loop?
- What is the reward?
- What is the risk or pressure?
- What creates mastery?
- What changes after 1 minute, 10 minutes, and 1 hour?

## Mechanics

- What are the primary verbs?
- What are the rules and constraints?
- What is the fail state? The success state?
- What can be tuned for difficulty?
- Is collision/physics behavior a design decision (what collides, what happens), not just a test?

## Content

- What characters, enemies, levels, items, abilities, and environments are needed?
- Which content is required for the first playable? Which can wait?
- What content is expensive to produce?

## Level Design & Pacing

- What are the level/segment building blocks?
- In what order are mechanics taught, tested, then combined?
- For endless games, what are the assembly and difficulty-ramp rules?
- Where are the rest beats and the climaxes?

## Visuals, Animation, Audio & Feel

- What visual style supports the player fantasy?
- Which animations are required for readability?
- Which sound effects provide critical feedback?
- What music mood fits, and is it adaptive or looped?
- What "juice" moments need polish (landing, hit, collect, death)?
- What does the camera do (view, follow, shake, on death)?
- What can be placeholder in the prototype?

## UI and Feedback

- What must the player always know?
- What does the HUD show?
- How does the game communicate damage, rewards, progress, failure, and success?
- What screens are required for a playable prototype?

## Game State & Flow

- List every game state and every legal transition.
- In each state, what still accepts input, what is paused/suspended?
- What happens to music, simulation, and timers on pause and on game-over?

## Onboarding / Teaching

- How is each mechanic taught?
- In what order are mechanics introduced (one at a time)?
- Where are new players most likely to get lost or quit in the first minute?
- What is the first-session "success moment", and what % should reach it?

## Progression

- How does difficulty increase (the specific shape and knobs)?
- What is unlocked over time?
- What motivates repeat play?
- Are there levels, missions, seasons, upgrades, or achievements?

## Economy (if currency / upgrades / IAP)

- What are the currency faucets and drains?
- Does total faucet-per-session stay below the cheapest meaningful sink (so goals keep tension)?
- What is the cost/XP curve, and the target time-to-unlock?
- Do free and paying paths both stay balanced?

## Data and Backend

- What data must be saved?
- If the save format changes in a future update, how do existing players' saves migrate without data loss?
- How are local and cloud saves reconciled on conflict?
- Does the game need accounts, cloud sync, leaderboards, multiplayer, purchases, analytics, push notifications, anti-cheat, or admin tools?
- What can stay offline/local in the first version?

## Monetization and Launch

- Is the game premium, free, ad-supported, IAP-driven, subscription, or experimental?
- What store/platform rules affect design?
- What analytics events are needed, and what question does each answer?
- What screenshots, trailer moments, and store copy are needed?

## Accessibility & Localization

- Colorblind-safe? Remappable controls? Reduce-motion / shake toggle? Subtitles?
- Which languages, and is RTL (e.g. Arabic) supported?
- Are UI strings externalized and tolerant of text expansion?

## Performance

- What target FPS matters, on what devices/platforms?
- What assets are likely to be heavy?
- What needs optimization early (pooling, off-screen culling)?

## Security & Privacy (if backend / accounts / purchases / UGC)

- What must be authoritative server-side (not trusted from the client)?
- How are purchases validated and saves protected?
- Is there consent handling, moderation, and (if for children) child-safety compliance?

## Scope Control

- What is the smallest fun version (first playable)?
- What belongs in the vertical slice?
- What is tagged Must / Should / Could / Won't?
- What should be cut from v1?
- What is risky, unknown, or expensive — and is it captured in a risk register?

## Playtesting & Balancing

- Who tests each build, and how often?
- What do you watch for (stuck points, rage-quits, FTUE drop-off)?
- How is feedback captured (think-aloud, metrics, survey)?
- Which single variable changes per balance iteration?
- What is the target difficulty/economy curve, and how will you know it's met?

## Technical Planning

Only answer after gameplay and scope are clear:

- Which engine/framework fits the actual game, and why?
- What is the update/tick model — fixed or variable timestep? Is movement delta-time scaled?
- What is the subsystem update order, and how do pause and slow-mo flow through the loop?
- What client modules, backend services, database entities, and APIs are needed?
- What needs testing before production?

## Internal Consistency (run before declaring the GDD done)

- Platform ↔ controls ↔ UI agree?
- Online features imply backend auth and anti-cheat?
- Monetization implies purchase validation, save integrity, and a supporting economy?
- Scope ↔ milestones agree (cut line matches "first playable")?

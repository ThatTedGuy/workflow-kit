# Game design checklist

The game topics pre-production has to settle. This file holds no answers. `/pre-pro` works through it with {{OWNER}} one topic at a time, asking the choices as multiple choice (rule 9), and writes each answer in the home named on the topic's line. `docs/DESIGN.md` stays the top doc.

- **Who edits what:** `/pre-pro` ticks a topic once its answers are written in their home. A topic that doesn't fit the game, such as combat in a puzzle game, is marked N/A, and only with {{OWNER}}'s OK.
- **Not settled yet:** a question that needs research or a prototype goes in `docs/preprod/QUESTIONS.md`. {{OWNER}}'s raw ideas stay in `docs/preprod/NOTES.md`.
- **Scope:** "MVP or later?" answers go in `docs/DESIGN.md` under "v1 scope" or "Not in v1". Ideas for later go in `docs/AFTER_V1.md`.
- **Systems:** most topics below become one subsection of "Core systems design" in `docs/DESIGN.md`, written so `/qa-docreview` can check the code against it.

Contents: Concept · Gameplay · Presentation · Technical

## Concept

- [ ] **Concept** → `docs/DESIGN.md` "Vision" and "Design pillars", anti-pillars included
  - Gut check: which games does {{OWNER}} love, and why (the feel, not the genre)? What in games annoys {{OWNER}}?
  - What should players feel in the first 5 minutes, and what should they tell a friend afterward?
  - Concept line: a [genre] game where you play as [who] in [setting], doing [core verb] to reach [goal], while [main tension].
  - Hook: what sets it apart from the closest similar game? The one thing it must do better than anything else. Is the hook a mechanic, a story, a setting, or a feeling?
  - Core fantasy: who does the player get to be?
  - Basics: genre, perspective (side, top-down, isometric, first or third person), 2D or 3D, single-player or multiplayer, session length, total playtime, tone in a few words, rating target, and who the game is for.
  - Pillars: 3 to 5, each with what it means in practice and one feature that serves it. Anti-pillars: what the game is not, on purpose.
  - Reality check: hours a week, time to a playable prototype (the core loop working end to end, with placeholder art allowed) and to a finished game, team, skills to learn or cover with placeholders, and what {{OWNER}} is willing to cut.

## Gameplay

- [ ] **Core loop** → `docs/DESIGN.md` "Core systems design", "Core loop"
  - Seconds: what is the player doing most of the time?
  - Minutes: action → result → reward → choice → back to action.
  - One sitting: the goal of a typical session, natural stopping points, the reason to come back.
  - Whole game: the progression arc, and how play changes mid-game and late.
  - If it can't be said in 3 sentences, settle it before the other gameplay topics.

- [ ] **Player goals** → `docs/DESIGN.md` "Core systems design", "Player goals"
  - Win and lose conditions, and the failure state.
  - Short, mid, and long-term goals.
  - The interesting choices the game asks the player to make.
  - The cost of failure, and how forgiving it is.

- [ ] **Mechanics** → `docs/DESIGN.md` "Core systems design", one subsection per mechanic
  - List the mechanics, then fill one section per mechanic with these lines:

    ```markdown
    ### Mechanic name

    - Pillar it serves:
    - What it does:
    - Player input:
    - Rules or formula:
    - Feedback (visual, audio, UI, haptic):
    - Limits, cooldowns, costs:
    - Works with other mechanics:
    - Failure and edge cases:
    - Skill ceiling:
    - Tuning values (starting guesses):
    ```

  - Fill a matrix of how each pair interacts (synergy, conflict, or none), and keep it in the same part of the design doc. For example:

    | | Jumping | Grappling | Stamina |
    | --- | --- | --- | --- |
    | **Jumping** | | A jump extends the grapple's reach | Each jump costs stamina |
    | **Grappling** | | | Hanging drains stamina slowly |
    | **Stamina** | | | |

- [ ] **Controls** → `docs/DESIGN.md` "Core systems design", "Controls"
  - Which inputs: keyboard and mouse, gamepad, touch.
  - A table of actions (move, primary, secondary, interact, pause) per input.
  - Remapping, input buffering, coyote time, aim assist.
  - Game feel targets: how responsive, heavy, or snappy.

- [ ] **Camera and movement** → `docs/DESIGN.md` "Core systems design", "Camera and movement"
  - How the camera behaves in play. Field of view and framing for art are set in `docs/ART_BIBLE.md`.
  - Movement model: grid, free, or physics.
  - Speed, acceleration, jump, and dash values as starting guesses.
  - Collision rules, and traversal abilities with when each unlocks.

- [ ] **Combat** → `docs/DESIGN.md` "Core systems design", "Combat"
  - Real time, turn based, tactical, or none.
  - Player attacks and defenses, damage model, health, status effects.
  - Hit feedback timing: screen shake, hitstop, sounds. How the effects look goes in `docs/ART_BIBLE.md`.
  - Ways to get past a fight without fighting: stealth, talking, avoiding.

- [ ] **Enemies and AI** → `docs/DESIGN.md` "Core systems design", "Enemies and AI"
  - Per enemy type: what it teaches or tests, stats, behavior states (idle, detect, chase, attack, flee), detection, attack patterns and their warnings, weakness, where it spawns, drops.
  - General rules: pathfinding, group behavior, fairness rules such as "telegraph every attack".
  - Who the enemies are goes in `docs/LORE_BIBLE.md`, and how they look in `docs/ART_BIBLE.md`.

- [ ] **Progression and economy** → `docs/DESIGN.md` "Core systems design", "Progression" and "Economy"
  - Progression type: levels, skill tree, gear, unlocks, knowledge, or none. XP sources and curve, and how strong the player is at the start, middle, and end.
  - Items: categories, inventory model (slots, weight, unlimited), crafting, loot and rarity, equipment slots.
  - Economy: currencies, where they come from, where they go, shops and trade, and how long key items take to afford.

- [ ] **Levels** → `docs/DESIGN.md` "Core systems design", "Levels"; the count for v1 → "v1 scope"
  - Structure: linear, hub, open world, procedural, rooms, or runs.
  - How many levels or zones for v1, what unlocks what, checkpoints.
  - Procedural rules, if any.
  - Per level, once planned: purpose, what it introduces, key encounters, play time, and difficulty out of 10.

- [ ] **Difficulty and onboarding** → `docs/DESIGN.md` "Core systems design", "Difficulty and onboarding"
  - The difficulty curve and difficulty options.
  - Tutorial: explicit, taught through play, or none. The order mechanics are introduced.
  - What happens in the first 5 and first 30 minutes.
  - Pacing between busy and quiet moments, and features that cut frustration.

## Presentation

- [ ] **Story** → `docs/LORE_BIBLE.md`, written by {{OWNER}} only
  - How the story is told, and how story and gameplay gate each other.
  - Which story beats land on which gameplay moments and levels.
  - Does the gameplay support the story or work against it?
  - Names, canon, and story text come from {{OWNER}} (rule 7).

- [ ] **UI screens** → `docs/DESIGN.md` "Core systems design", "UI screens"; look and behavior → `docs/UI_GUIDE.md`
  - The screens list: title, main menu, HUD, pause, settings, inventory, map, game over, credits.
  - The menu flow, for example: title → main menu → new game, continue, settings, quit.
  - What the HUD shows, and when.
  - Feedback for key events, such as damage, pickup, or a new objective.
  - Gameplay signals that need their own color or icon, such as danger, rarity, or objectives.
  - UI text is {{OWNER}}'s (rule 7).

- [ ] **Art direction** → `docs/ART_BIBLE.md`
  - The look in one sentence, and how realistic.
  - When the art phase starts, and what placeholder art is used until then.
  - What the art must make readable for play, such as enemies seen from far off or pickups that stand out from the ground.
  - Where art comes from (rules 6 and 10).

- [ ] **Audio** → `docs/DESIGN.md` "Core systems design", "Audio"
  - Music style and references, and whether music changes with play (combat, exploring).
  - Sound effect style, and the key sounds that must feel great.
  - Voice: none, text blips, or full. Voices are always made by people (rule 10).
  - Ambience per area, mix priorities, and where sounds come from (rules 6 and 10).

## Technical

- [ ] **Saves** → `docs/DESIGN.md` "Core systems design", "Saves"; how it works in code → `docs/ARCHITECTURE.md`
  - What is saved: progress, inventory, settings, story flags.
  - Autosave, manual saves, or checkpoints.
  - How old saves keep working after an update, and how a save is kept safe from corruption.

- [ ] **Accessibility and localization** → `docs/DESIGN.md` "v1 scope" or "Not in v1"; UI rules → `docs/UI_GUIDE.md`
  - Which features ship in v1: color-blind modes, subtitles, remapping, difficulty options, a screen shake toggle.
  - Languages for v1, whether text goes in string tables from the start, and room for longer translations.

- [ ] **Tech stack** → the stack decision in `docs/DECISIONS.md`, and "Environment" in `AGENTS.md`
  - Engine or framework, language, and version.
  - Art and audio tools, and the build and export pipeline.
  - Libraries and plugins, each logged in `CREDITS.md` before use (rule 6).
  - Target platforms, and their store rules, controller support, and resolution scaling.

- [ ] **Performance** → `docs/PERFORMANCE.md`
  - The target hardware, frame rate, and resolution.
  - The split by system, and memory limits.
  - Known risks, such as many units, large maps, or heavy physics.

- [ ] **Monetization**, only if the game is sold → the decision in `docs/DECISIONS.md`
  - Model: free, paid, free with purchases, or a hobby or portfolio piece.
  - Price, where it's sold, and the plan after launch.

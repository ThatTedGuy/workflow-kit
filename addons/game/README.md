# Game add-on

Optional extras for a game project. The core kit is deliberately generic; this adds what games need:

- **Lore and in-game text** stay the owner's, with `TODO-LORE` and `TODO-TEXT` placeholders, a lore bible of prompts for the owner, and a table of when each piece of lore is needed.
- **The AI-content rule:** AI-made art and sound only as a last resort, and never AI-made text, voices, or lore.
- **A game design checklist** that `/pre-pro` works through with the owner: core loop, mechanics, controls, combat, economy, levels, saves, and more. The answers go in `DESIGN.md` and the other docs, so `DESIGN.md` stays the one design doc.
- **An art bible and a UI guide** that keep the game's look consistent: values with LOCKED, DRAFT, or OPEN status, hard rules the agent checks, and setups for golden screenshots and a reviewer agent.
- **A performance budget:** target hardware and frame-time limits, checked at every phase gate.
- **Git LFS** for models, textures, audio, and fonts.

**Needs:** the creative-content add-on (this one changes its rule 7 and placeholder kinds). For a Unity game, add the Unity add-on too; for an Unreal game, the Unreal add-on.

Pick it when installing (`/setup`, or `-AddOns creative-content,game`), before pre-production starts. Install copies the files in step 1; `/setup` then makes steps 2 to 4. By hand, or for a project installed without it, ask the agent in the project: "Apply the game add-on, following `addons/game/README.md` in the kit."

It changes only files the project owns: `AGENTS.md`, `.agents/kit-settings.psd1`, `.gitattributes`, and `docs/`. It never edits the kit's own rules, skills, or check scripts, so kit updates keep working.

## 1. Files (install copies these)

| From `addons/game/files/` | To the project |
| --- | --- |
| `docs/LORE_BIBLE.md` | `docs/LORE_BIBLE.md` |
| `docs/ART_BIBLE.md` | `docs/ART_BIBLE.md` |
| `docs/UI_GUIDE.md` | `docs/UI_GUIDE.md` |
| `docs/PERFORMANCE.md` | `docs/PERFORMANCE.md` |
| `docs/preprod/GAME_DESIGN_CHECKLIST.md` | `docs/preprod/GAME_DESIGN_CHECKLIST.md` |
| `dot-gitattributes` | `.gitattributes`, replacing the kit's |

Git LFS has to be installed (https://git-lfs.com). Run `git lfs install --local` once in the project after `git init`. The engine section at the end of `.gitattributes` holds Godot's binary types as an example. For another engine, replace those lines: the Unreal add-on gives its lines; a Unity project deletes them, since Unity's scenes and prefabs are text.

## 2. Change `AGENTS.md`

In "Kit settings", the "Add-ons" line lists `game`.

**Under "Project rules",** replace the creative-content add-on's rule 7 line with the first rule below, and add the second:

> - **Rule 7, for lore:** the owner owns the lore. Use clearly marked placeholders such as `TODO-LORE: name of nation A` for names and story text, and never invent canon. In-game text, such as UI labels, tooltips, item descriptions, and tutorial text, uses `TODO-TEXT: what it is`, or the exact words the owner gives. Debug-only text that never ships is fine.
> - **Rule 10, new: AI-generated content only as a last resort, and only for art and sound.** The agent writes code, shaders, tests, tools, data, tuning numbers, and internal docs. Everything players see or hear is made by people or comes from properly licensed sources (rule 6), with one exception: art and sound (models, textures, UI art, sound effects, ambience, and music) may be AI-generated when no free option can be found. The agent first searches CC0 and creditable sources, then shows the owner what it found and asks before making anything, every time (rule 9). For a batch, such as an `/art` session, that's one question for the whole batch, not one per asset. Each `CREDITS.md` entry for AI-generated assets (one entry can cover a folder or a batch) says "Generated with <tools>", and has one `AI use:` line saying where the agent looked and when the owner approved it. Stores such as Steam need an AI disclosure for these, and `CREDITS.md` is the list for it. Text, voices, and lore are always made by people.

**Under "Placeholder kinds",** replace the `TODO-CONTENT` line with:

> - `TODO-LORE`: names, factions, places, and story.
> - `TODO-TEXT`: in-game text, such as UI labels, tooltips, item descriptions, and tutorial text.

**Under "Technical principles",** add:

> - **A performance budget.** Pre-production sets the target hardware and frame-time budget, and every phase gate checks it. Both are in `docs/PERFORMANCE.md`.

**Under "Project docs":**

- Add `docs/LORE_BIBLE.md`, `docs/ART_BIBLE.md`, `docs/UI_GUIDE.md`, and `docs/PERFORMANCE.md` to the long docs.
- Add these rows to the table:

> | `docs/LORE_BIBLE.md` | Names, factions, places, story, and the "When lore is needed" table | The owner only |
> | `docs/ART_BIBLE.md` | How the game world looks: palette, lighting, materials, asset budgets, hard art rules, and how the look is checked | The agent; the owner approves LOCKED values and any change to them |
> | `docs/UI_GUIDE.md` | How the UI looks and behaves: layout, type, color, components, input, accessibility, and hard UI rules | The agent; the owner approves LOCKED values and any change to them |
> | `docs/PERFORMANCE.md` | Target hardware, frame-time budget, memory limits, how to measure, and the results log | The agent; the owner approves changes to the specs, totals, or target |
> | `docs/preprod/GAME_DESIGN_CHECKLIST.md` | The game design topics pre-production settles, and where each answer goes | `/pre-pro` ticks topics; the owner approves any marked N/A |

**Under "Project additions to the commands,"** replace each "None." with:

- **`/pre-pro`, design items:**

  > - **Game design item:** work through `docs/preprod/GAME_DESIGN_CHECKLIST.md` with the owner, one or a few topics per session. Write each answer in the home the checklist names, and tick the topic. A topic that doesn't fit the game is marked N/A with the owner's OK.
  > - **Art and UI item:** with the owner, set the values `docs/ART_BIBLE.md` and `docs/UI_GUIDE.md` mark as settled in pre-production, and mark each LOCKED or DRAFT. The rest stay OPEN until a step needs them.
  > - **Performance item:** fill in `docs/PERFORMANCE.md` with the owner: the target hardware, the target frame rate, and the split by system. Ask the choices as multiple choice (rule 9).
  > - **Roadmap item, art order:** the first playable build uses placeholder art. After it, and before bulk asset work starts, the roadmap has the owner approve the art test scene, the material library (`docs/ART_BIBLE.md` section 7), and the first benchmarks (`docs/art/RECIPE.md`). Locking the look never delays the playable build.

- **`/plan-it`, extra reading:**

  > - For work that costs frame time or memory, such as rendering, physics, or simulation, read `docs/PERFORMANCE.md` for the budget it must fit.
  > - For work on what the world looks like, read the matching sections and the hard rules in `docs/ART_BIBLE.md`. For UI work, the same in `docs/UI_GUIDE.md`. If the work needs a value still marked OPEN, add an open question asking the owner to set it.
  > - **Lore needed:** read the "When lore is needed" table in `docs/LORE_BIBLE.md`. If it lists this sub-step and the entry is still `TODO-LORE`, add an open question asking the owner for it, with keeping the placeholder for now as one option. Never suggest names or story text as options (rule 7); research-backed facts are fine.

- **`/art`, extra steps:**

  > - Before a batch, read the hard rules (section 16) of `docs/ART_BIBLE.md` and the sections the recipe points to. Ask before building on an OPEN row.
  > - Once they're set up (Part D), the art lint is the asset check, and the art reviewer pre-checks the previews in its "Asset previews" mode.

- **`/qa-docreview`, extra QA:**

  > - At a phase gate, measure the phase's worst case against `docs/PERFORMANCE.md` ("How to measure"), and add a row to its results log.
  > - When the focus includes visuals or UI, check screenshots of the changed views against the hard rules in `docs/ART_BIBLE.md` and `docs/UI_GUIDE.md`, and against any golden screenshots the project keeps.

## 3. Change the tracker

In `docs/ROADMAP_STATUS.md`, add to the pre-production checklist:

- `- [ ] Game design checklist worked through: every topic in docs/preprod/GAME_DESIGN_CHECKLIST.md ticked or marked N/A`
- `- [ ] Art direction and UI basics set in docs/ART_BIBLE.md and docs/UI_GUIDE.md`
- `- [ ] Target hardware and frame-time budget set in docs/PERFORMANCE.md`
- `- [ ] "When lore is needed" table filled in, in docs/LORE_BIBLE.md`

## 4. Change the check settings

In `.agents/kit-settings.psd1`, add these lines inside the `@{ }`, or uncomment the matching examples there. If another add-on already set one of them, add to its list instead:

```
ExtraRequiredDocs    = @('docs/LORE_BIBLE.md', 'docs/ART_BIBLE.md', 'docs/UI_GUIDE.md', 'docs/PERFORMANCE.md')
PlaceholderKinds     = @('TODO-LORE', 'TODO-TEXT')
ExtraPlaceholderSkip = @('docs/LORE_BIBLE.md')
```

- `ExtraPlaceholderSkip` leaves out `docs/LORE_BIBLE.md` because it lists what's still open rather than using placeholders.

**The engine's file types.** A Unity or Unreal project takes these from its engine add-on and skips the lines below. For Godot, or an engine with no add-on, add the engine's binary types (the same ones as `.gitattributes`) to `ExtraAssetExtensions`, and its text types to `ExtraTextExtensions` so the doc check finds placeholders in them. For Godot:

```
ExtraAssetExtensions = @('.scn', '.res', '.material', '.anim', '.mesh', '.lmbake')
ExtraTextExtensions  = @('.gd', '.tscn', '.tres', '.godot', '.gdshader')
```

# Changelog

One entry per kit version. `tools/install.ps1 -Update` prints every entry newer than the project's version.

- **Kit-owned changes:** what an update replaces: `.agents/kit/`, the kit's own skills, and the kit rules block in `AGENTS.md` (before 2.0.0: `.claude/kit/` and the skills).
- **Manual steps:** changes the owner makes by hand in project-owned files (the rest of `AGENTS.md`, `.agents/kit-settings.psd1`, `docs/`; before 2.0.0: `CLAUDE.md` and `.claude/kit-settings.psd1`). Update lists them and never makes them.

Versions: **patch** fixes kit-owned files only; **minor** adds features, with any manual steps optional; **major** has at least one required manual step. Projects on the old mixed layout count as 0.x.

## 2.3.1 — 2026-12-24

"Open" lines in the design doc get settled by the work that answers them. Before, the answer was only in the decision log and the code, and the line still said "Open". A design doc with no "Open" lines works as before.

### Kit-owned changes

- **Kit rules:** say what an "Open" line is, and let `/review-fix-commit` settle one. This is the one exception to "Never edit `docs/DESIGN.md` unless the owner asks".
- **`/pre-pro`** marks anything left undecided "Open", with the sub-step or phase that settles it.
- **`/plan-it`** turns each "Open" line that fits the sub-step into a question for the owner, or says why it waits and where it moves. The plan template has a line for this.
- **`/review-fix-commit`** replaces a settled marker with the owner's logged answer, keeps any unsettled part "Open", and shows each line before and after.
- **`/code`** leaves findings about "Open" lines to `/review-fix-commit`.
- **`/qa-docreview`** lists, at each gate, "Open" lines whose sub-step or phase is done or was cut. `/review-fix-commit` settles them, with no `/replan` session. The report template has a line for this.
- **`/replan`** updates "Open" lines that name a sub-step it cuts or renumbers.

### New installs

- `docs/DESIGN.md`: a line at the top on marking undecided things "Open".

### Manual steps

None needed. Optional: copy that line into your own `docs/DESIGN.md`.

## 2.3.0 — 2026-12-24

Minor review findings no longer get written down and lost. Before, `/review-fix-commit` left them in the plan's "Review notes", which nobody reads after the commit, and `/plan-it` never looked at the tech debt table. The manual steps are optional, so this is a minor version.

### Kit-owned changes

- **`/review-fix-commit`:**
  - It fixes small, safe minor findings in the same review: those in the new work with the other fixes, and those in older code in the cleanup commit. It leaves one only when a later step deletes that code, or the fix needs the owner's OK.
  - Each finding left gets a tech debt row naming the sub-step that settles it, and is listed in the summary to the owner. A remark with nothing to fix isn't a finding.
  - It sets the rows the work settled to Fixed, and changes the step on rows the plan moved.
- **`/plan-it`** searches the tech debt rows for the sub-step's ID and the systems it touches. Each match goes in the plan as work, or the plan says why it waits and which sub-step it moves to. A row taken in counts as IN in the scope check. The plan template has a line for this.
- **`/qa-docreview`** reports, at each gate and code health review, every tech debt row that isn't Fixed and names no open sub-step. This replaces the subagent's check for rows open for more than one phase, which flagged rows correctly waiting for a later one. A finding the owner accepts as tech debt names its sub-step too. The report template has a line for this.
- **`/replan`** updates the tech debt rows that name a sub-step it cuts or renumbers.
- **`/quick-fix`** sets a tech debt row to Fixed when the fix settles it.
- **Kit rules:** "Each fact in one home" says where findings left for later go: the tech debt table in `docs/ARCHITECTURE.md`, or, in a project without that doc, lines under "Notes" in `docs/ROADMAP_STATUS.md`.

### New installs

- `docs/ARCHITECTURE.md`, section 12: says the Plan column names the sub-step that settles the row.

### Manual steps

Both optional.

- In `docs/ARCHITECTURE.md` section 12, add this sentence after "closed when it's fixed", and name a sub-step in each open row that has none: "The Plan column names the sub-step that settles the row, such as 2.3.1, and what it will do: `/plan-it` searches this table for its sub-step's ID, and a row that names no open sub-step is reported at the phase gate."
- If the project added its own version of these rules to `AGENTS.md` under "Project additions to the commands", remove it after this update:
  - the `/plan-it` "Leftovers from earlier reviews" bullet
  - the `/review-fix-commit` "minor findings" block
  - the first `/qa-docreview` bullet, on going through the tech debt table

  Also remove any pointer to those additions in `docs/ARCHITECTURE.md` section 12.

## 2.2.2 — 2026-12-22

The kit no longer sets when Claude Code compacts a long session. The manual step is optional and there are no new features, so this is a patch.

### Kit-owned changes

- **Kit rules:** the doc map's `.claude/settings.json` row no longer lists `autoCompactWindow`.

### New installs

- `.claude/settings.json` no longer has `"autoCompactWindow": 400000`. A project's settings outrank a user's own, so the line silently overrode the size each user had set with `/autocompact`. `/setup` and install no longer suggest adding it.

### Manual steps

- Optional: remove the `"autoCompactWindow": 400000` line from the project's `.claude/settings.json`, so each user's own setting applies. Keep it to go on compacting every session there at 400,000 tokens.

## 2.2.1 — 2026-12-20

A fix to the license check's pre-commit run. No manual steps, so this is a patch.

### Kit-owned changes

- **License check with `-Staged`** (`check-credits.ps1`, run by the pre-commit hook): it now reads the staged lines of a package file that was already committed, such as `Packages/manifest.json` or `package.json`. Before, the `--cached` flag reached Git one character at a time, Git failed, and the check read no lines, so a newly added package with no `CREDITS.md` entry got through. Happened in both PowerShell 7 and Windows PowerShell 5.1. Runs without `-Staged`, and `-All` runs, weren't affected.
- If that Git call fails, the check now stops with "License check could not run" and blocks the commit, instead of passing quietly.

## 2.2.0 — 2026-12-18

Two additions to the Art track that keep assets in one look: benchmark assets, and found textures processed the same way every time. The manual steps are optional, so this is a minor version.

### Kit-owned changes

- **Benchmarks.** Each Kind section of the recipe template has a "Benchmark" line: one kept asset, and its saved preview, that every later asset of that kind must match. It starts empty, and only the owner sets or replaces it.
  - When a batch keeps the first assets of a kind with no benchmark, `/art` asks (multiple choice) whether to make one of them the benchmark. It writes the recipe line only on the owner's pick, and logs it in `docs/DECISIONS.md`.
  - The owner can pick a different kept asset at any time (`rare-cases.md`, "Changing a benchmark"). If the benchmark is cut or remade, `/art` asks for another or none.
  - On the contact sheet, each new asset of a kind with a benchmark is shown next to it, and the owner judges it against the benchmark. The image pre-check gets the benchmark previews too.
  - `/qa-docreview`'s gate sheets show each kept asset next to its kind's benchmark too, and its consistency subagent gets the benchmark previews and checks each asset against them.
- **Found textures.** The recipe template has a new "Kind: found texture" section for textures found online, such as CC0 scans from Poly Haven or ambientCG. The steps, in order: license first (rule 6, `CREDITS.md` entry with the source page link before use); keep the original download untouched in a source folder the recipe names; process it the same way every time (palette, detail level, texel density, roughness range, tiling); then the normal `/art` loop.
  - `/art` can make `found texture` rows in planned and on-the-spot sessions. It searches only when the agent's tools can reach the web; otherwise it says so and the owner downloads the texture into the source folder.
- **The contact sheet script** (`contact-sheet.ps1`) takes an optional `Benchmark` column: the benchmark's saved preview. That tile spans two columns and shows the new preview and the benchmark side by side. A missing benchmark file is flagged and fails like a missing preview.
- **Tests:** the install test checks a tile with a benchmark and a missing benchmark file. `tests/art/sheet.csv` has a benchmark row.

### Add-ons

- **Game add-on:**
  - `docs/ART_BIBLE.md`: Part A says what benchmarks are and points to `docs/art/RECIPE.md` for the list. Section 7 has a new row, "Texture detail level", which found textures are simplified to. The art reviewer brief's "Asset previews" mode (Part D, item 4) compares each asset with its kind's benchmark and reports mismatches in palette, materials, detail level and scale. The art lint list (Part D, item 5) checks texture sizes and texel density for found textures too.
  - `README.md`: a new `/pre-pro` line for `AGENTS.md`, "Roadmap item, art order": the art test scene, the material library and the first benchmarks are approved after the first playable build, which uses placeholder art, and before bulk asset work starts.

### Manual steps

All optional.

1. In `docs/art/RECIPE.md`, add the Benchmark paragraph below the intro and a `- **Benchmark:** none yet.` line to each Kind section, from `.agents/skills/art/recipe-template.md`.
2. To use found textures, copy the "Kind: found texture" section from the same file into `docs/art/RECIPE.md`, and fill it in through the Build track.

With the game add-on, also:

1. In `docs/ART_BIBLE.md`, add the "Benchmarks" paragraph at the end of Part A's "The fix: seven layers", the "Texture detail level" row in section 7, and the two texture lines in Part D, item 5, from `addons/game/files/docs/ART_BIBLE.md`. Write the owner's name for `{{OWNER}}`.
2. In `docs/art/ART_REVIEWER.md`, if the project has one, replace the "Asset previews" part with the new one from Part D, item 4.
3. If the project's art lint exists, add checks for found textures' sizes and texel density.
4. In `AGENTS.md`, under "Project additions to the commands", add the "Roadmap item, art order" line under `/pre-pro`, from section 2 of `addons/game/README.md`.

## 2.1.0 — 2026-12-18

A new command, `/replan`, for changing the plan once production starts, and roadmaps that reach a playable build early, with a build to try at every phase gate. The manual steps are optional, so this is a minor version.

### Kit-owned changes

- **New `/replan` command** (`replan` in both skill folders): the lane for changing the plan in Production and Post-production, in one session from the owner's request to a commit.
  - It changes the roadmap (add, cut, edit, reorder, split or merge sub-steps, steps and phases, and their "Done when" lines and gates) and the rest of `docs/DESIGN.md`, and moves items between v1 and the parking lot. In Post-production it does the same for the update being built.
  - It shows the impact first and changes nothing until the owner approves. Then it mirrors the change in `docs/ROADMAP_STATUS.md` (with the "Next sub-step" and "Art in progress" lines), marks plans for cut or changed sub-steps `Superseded`, sets unmade asset list rows back to "suggested" or "on hold", logs one decision, runs the Doc check, and commits with a `replan:` subject.
  - It never changes code, tests or assets, and never unticks finished work: rework becomes a new sub-step. Finished IDs never change and cut IDs are never reused. A new item takes the next unused number, even out of numeric order. A step that moves to another phase takes a new ID there, since the Doc check works out a step's phase from its ID.
- **Playable early.** A new rule under "Also" in the kit rules: the roadmap reaches a rough playable build early (the core loop, or the main workflow, end to end, with placeholder art allowed), every phase ends with a build the owner can try, and every phase gate has a "tried the build" condition.
  - `/pre-pro` drafts roadmaps that way: a build to run at the end of Phase 1, the core loop or main workflow end to end by the end of Phase 2 at the latest, and a "tried the build" condition at every gate. If v1 scope makes that hard, it says what to cut or push later. Updates and retrofits follow the same rule.
  - `/qa-docreview` gives the owner a checklist for trying the build at each gate: how to run it, what to try, and what they should see. The gate can't pass until the owner confirms they tried it, even when the gate line is older than this rule. Problems found while trying it become findings. The report template has the row and the checklist.
- **The kit rules** name `/replan` in the session types, the commands table, the Stages table, rule 3 (items move between v1 and After v1 through `/replan`), "Never edit `docs/DESIGN.md`" (a change the owner asks for follows `/replan`), and the doc map.
- **Other commands point to `/replan`:** `/talk`'s wrap-up for design doc notes, `/quick-fix` for design doc and roadmap changes, `/plan-it` for flagged work the owner wants in, `/code` when a plan can't be built as written or added work becomes a new sub-step, and `/qa-docreview` for drift that needs a design doc change. `/plan-it` writes a new plan instead of revising a `Superseded` one, and `/code` sends a `Superseded` plan back to `/plan-it`.
- **Install and tests:** `replan` joins the kit-owned skills. The install test checks every kit skill in both skill folders, and that the Doc check passes a roadmap with IDs out of numeric order, a cut ID, and a moved phase (`tests/roadmap/`).

### Add-ons

- **Game add-on:** the "Reality check" line in `docs/preprod/GAME_DESIGN_CHECKLIST.md` says what playable means for a game: the core loop working end to end, with placeholder art allowed.

### Manual steps

All optional.

1. In `docs/DESIGN.md`, replace the Roadmap intro paragraph that begins "This roadmap is the Production stage" with the new text from `template/docs/DESIGN.md`, through the line about the "tried the build" condition. Write the owner's name for `{{OWNER}}`.
2. In `docs/ROADMAP_STATUS.md`, replace the checklist item "Roadmap written: ..." with the one in `template/docs/ROADMAP_STATUS.md`, with the owner's name for `{{OWNER}}`.
3. Run `/replan` once to add a "tried the build" condition to every open phase gate.

With the game add-on, also copy the new "Reality check" line from `addons/game/files/docs/preprod/GAME_DESIGN_CHECKLIST.md` into the project's copy.

## 2.0.0 — 2026-12-14

The kit now works with any AI coding agent: Claude Code, Codex, Gemini CLI, Antigravity, and opencode, including several on one project at once, each in its own worktree. Required manual steps, so this is a major version.

### Kit-owned changes

- **The kit rules live inside `AGENTS.md`,** between two `kit-rules` marker lines, so every agent loads them with the project's own rules. Install fills the block and an update replaces it; the rest of `AGENTS.md` is project-owned. An update stops, changing nothing, if the markers are missing. `.claude/kit/RULES.md` is gone.
- **Neutral folders:** `.claude/kit/` moved to `.agents/kit/`. The kit's skills install to `.agents/skills/`, which Codex, Gemini CLI, Antigravity and opencode read, and an identical copy goes to `.claude/skills/` for Claude Code. An update replaces both.
- **The kit rules:**
  - Say "the agent" instead of "Claude" throughout, as do the skills, docs and add-ons.
  - Rule 9 and the "Multiple-choice questions" setting use the tool's own question tool, and ask in chat where there's none (Codex outside Plan mode).
  - New in "Also": "Several agents at once" (one worktree each, rule 1 still applies, and how to settle the expected conflict on the "Next sub-step" line) and "Subagents" (use the tool's subagent feature, or hand the brief to a fresh session).
  - New paragraph, "Calling a command": how each tool calls a skill, what to do when the owner asks for one in plain words, and that unfilled `$ARGUMENTS` means whatever the owner typed with the command.
  - The doc map lists `AGENTS.md`, `CLAUDE.md`, `.gemini/settings.json`, and both skill folders.
- **`/talk`'s guard** (`talk-guard.ps1`) has a neutral form any harness or tool hook can call: `-Action shell|edit|read`, `-Path`, `-Root`, with exit 0 to allow and 2 to block. Claude Code's hook input still works, and `/talk` still registers it.
- **`/qa-docreview`** points its independent review at the "Subagents" rule. **`/art`'s** image pre-check runs in the same session where the tool can't start a subagent.
- **The Doc check** fails an `AGENTS.md` longer than Codex reads (new setting `AgentsFileMaxBytes`, default 32768). The Code and Doc checks also skip `.agents/`.
- **Install:** `-Update` and `-Migrate` stop on a kit 1.x project (its kit in `.claude/kit/`) and point to the manual steps below. Install keeps a project's own `.gemini/settings.json`, as it does `.claude/settings.json`.

### Add-ons

- **Game add-on:** the art bible's Part D works in every agent and under any harness. The short art rules file moves to `docs/art/ART_RULES.md`, and the UI guide's to `docs/UI_RULES.md`, each read through a line in `AGENTS.md`. The art reviewer is a plain brief, `docs/art/ART_REVIEWER.md`, that the agent gives a fresh subagent. The art lint has a set interface (files in, exit 0 or 2) that the art loop runs and any hook can call, with a Claude Code example. Golden shots are locked by a Git pre-commit check instead of a Claude Code deny rule: only the owner commits new ones, with `git -c kit.approveGolden=true commit`.

### Manual steps

- For a project on kit 1.x (required), before running the update, which stops until these are done:
  1. Rename `CLAUDE.md` to `AGENTS.md`. Replace its line `@.claude/kit/RULES.md` with the two marker lines from `template/AGENTS.template.md`, change "this file wins" in the next line to "the project rule wins", change each `RULES.md` to "the kit rules", and change "Claude" to "the agent" wherever it doesn't mean Claude Code.
  2. Make a new `CLAUDE.md` from `template/CLAUDE.template.md`: the project name and the line `@AGENTS.md`. Copy `template/dot-gemini/settings.json` to `.gemini/settings.json`.
  3. Move `.claude/kit/` to `.agents/kit/` and `.claude/kit-settings.psd1` to `.agents/kit-settings.psd1`, and change `.claude/kit/` to `.agents/kit/` in `AGENTS.md` (the Checks table) and `.githooks/pre-commit`. Then search the project for `.claude/kit` and `RULES.md`, and fix what's left, such as comments in `.agents/kit-settings.psd1` and `.gitattributes`.
  4. Run `tools/install.ps1 -Project <folder> -Update`. It fills the kit rules block and puts the kit's skills in both skill folders. Then run the Doc check.
- Optional, for parallel agents: add the union-merge lines for `docs/DECISIONS.md`, `docs/AFTER_V1.md` and `CREDITS.md` from `template/dot-gitattributes` to the project's `.gitattributes`.
- With the game add-on, for a project that already made the Part D setup files (optional, but they work only in Claude Code until then):
  1. Move `.claude/rules/art.md` to `docs/art/ART_RULES.md` without its `paths` header, and add the "Art rules" line from Part D item 1 to "Project rules" in `AGENTS.md`. Do the same for `.claude/rules/ui.md`: `docs/UI_RULES.md` and the "UI rules" line from `UI_GUIDE.md` section 17.
  2. Move `.claude/agents/art-reviewer.md` to `docs/art/ART_REVIEWER.md` without its header, add the golden-status step from Part D item 4, and add the "art reviewer" line under "Project additions to the commands" in `AGENTS.md`.
  3. Remove the `deny` rule for the golden folder from `.claude/settings.json`, and add the golden-folder lines from Part D item 3 to `.githooks/pre-commit`.
  4. Copy the new Part D, the table at the top of the bible, rules R6 and R7, the sources, and `UI_GUIDE.md`'s rule UR7 and rules-file paragraph from the kit's `addons/game/files/docs/`.

## 1.5.1 — 2026-12-13

### Added

- **Game add-on:** `UI_GUIDE.md` section 2 has a new anti-pillar, X10 "Swapped default": one default replaced by the next well-known "tasteful" one, such as cream with terracotta. The anti-pillars paragraph adds that a screen can match none of them and still look like a template if only its colors and fonts were swapped, so its look should come from the game's world and `docs/ART_BIBLE.md`. The "Default look" visual check now asks about X1 to X10.

### Manual steps

- With the game add-on, optional: in `docs/UI_GUIDE.md` section 2, copy the X10 row and the new sentences after "Mark the ones this game must avoid and add the project's own." from the kit's `addons/game/files/docs/UI_GUIDE.md`, and change "X1 to X9" to "X1 to X10" in the "Default look" visual check.

## 1.5.0 — 2026-12-11

### Kit-owned changes

- **A new Art track, with one command: `/art`.** It makes art assets in batches: it makes them, shows them on a contact sheet, keeps or redoes each one on the owner's one-line reply (such as "keep 1-6 and 8, redo 7 too shiny, cut 9"), runs the License and Doc checks, and commits its own work. The owner's eye is the review, so there's no `/review-fix-commit` step. It takes three inputs: `/art <sub-step>` makes the next batch of that sub-step's asset list rows; `/art <request>` makes up to 3 assets on the spot, after a one-line scope check and a duplicate check; and `/art <QA report>` remakes what a report's art findings name. It makes only discrete assets with no behaviour, never places them in a level, and follows the project's own recipe (`docs/art/RECIPE.md`) for how each kind is made, so the command fits any engine. With no recipe section for a kind, it works in sketch mode. `SKILL.md` covers one session; `rare-cases.md` covers sketch mode, sub-steps that build the recipe, QA report mode, cut-off sessions, the owner taking over an asset, and recipe changes mid-session. The skill folder also holds the templates for the asset list, its group files, and the recipe.
- **The asset list:** `docs/art/ASSET_LIST.md` (the column guide, the statuses, and a contents table) plus one file of rows per group in `docs/art/assets/`. The statuses are suggested, to make, waiting for review, kept, sketch, on hold, and cut. Claude only suggests rows; only rows the owner approved get made. `/plan-it` or `/art` makes the files from the templates the first time a sub-step needs art.
- **Two new scripts** in `.claude/kit/tools/`, plain PowerShell with no dependencies. `art-list.ps1` prints a sub-step's next batch, finds rows by name or status, sums up a sub-step's rows and whether its art is finished, and checks the list's format, so sessions never read the whole list. `contact-sheet.ps1` writes an HTML page of numbered previews from a CSV list: images, sounds and clips that play, links for anything else, and flagged tiles, each opening at full size on click.
- **`RULES.md`:**
  - The Art track in "Session types and commands", the Stages table, and the command table. `/plan-it` now also writes asset list rows.
  - Rule 1 and the top line let a long art sub-step sit on a new "Art in progress" line in `docs/ROADMAP_STATUS.md` while later sub-steps start. "Next sub-step" then points at the first open sub-step not on that line, and starting one after it still asks first.
  - Rule 4: the owner's keep, redo and cut calls and one-off overrides are recorded in the asset's row only. Rule 5: the last session in the plan's order ticks the sub-step. Rule 9: the one-line replies to a contact sheet or to drafted rows are an exception, and work the same with multiple-choice questions off.
  - A new Kit setting, "Art batch size" (default 10). "Token use" reads the asset list through its helper.
  - The doc map adds the asset list, the recipe, `docs/art/previews/`, and the `.art-scratch/` folder. `/art` runs the License check itself. The Quality track says art findings are fixed by `/art`, not `/code`.
- **`/plan-it` runs an art check** right after the scope check, every time: yes, no, or ask the owner. For yes, it drafts the sub-step's rows group by group for a one-line approval per group, checks that the recipe has a section for every kind, and writes the session order with a rough count of `/art` sessions (art first for a mixed sub-step). The plan template adds "Art check", "Sessions" and "Art notes", and "Art only" wording for art-only sub-steps. The hand-off names the first session in the order. The skill's sections 4 to 6 are now 5 to 7.
- **`/code`** treats a missing art asset as something the plan missed: it adds a suggested row and asks whether to carry on with a script-made placeholder or stop for `/art` (offered only when the recipe has a section for that kind). It stops on an art-only plan.
- **`/review-fix-commit`** ticks a sub-step with art only when its art is finished and it's the last session in the plan's order, and leaves the plan `Approved` when `/art` comes after it. It and **`/quick-fix`** now stage by path, never everything, so they can't sweep up another session's uncommitted work.
- **`/qa-docreview`,** at a gate, builds one contact sheet per group from the saved previews of assets kept since the last gate, has a subagent check them for one consistent look, and lists sketch and on-hold rows at the top of the report and in its summary. The report template adds "Art waiting on the owner" and the "art" finding type.
- **`/talk`** and its guard allow edits to the asset list, with the owner's OK. **`/pre-pro`** says `/art` starts in Production, and may draft a recipe section from an art tool prototype, marked Draft.
- **The Doc check** accepts the "Art in progress" line: each ID on it must be an open sub-step, and "Next sub-step" must point at the first open sub-step not on it. It also runs `art-list.ps1 -Check` when the project has an asset list.
- **The License check** has a new optional setting, `ArtCreditFolders`. Inside those folders, an entry for a folder above them no longer counts, so a generated asset needs its own "Generated with ..." entry for its folder or file. Without it, a broad own-work entry could cover generated assets unseen.
- The skills' descriptions no longer say "session 1 of 3" and the like, since a sub-step's sessions now come from its plan.

### Added

- `template/CLAUDE.template.md`: the "Art batch size" Kit setting, and an `/art` line under "Project additions to the commands".
- `template/docs/DESIGN.md`: the roadmap's opening says each sub-step's plan gives its sessions, with `/art` when it needs art.
- `template/dot-claude/kit-settings.psd1`: `ArtCreditFolders`, commented out.
- **Game add-on:** rule 10 keeps AI art as a last resort but asks once per batch, with one `AI use:` line per `CREDITS.md` entry. A new `/art` line under "Project additions to the commands". `ART_BIBLE.md` says the art loop, R6 and the section 17 sign-off are for look work on the whole scene, while single assets from `/art` are judged on its contact sheet and make no golden shots; the art reviewer gets an "Asset previews" mode.
- **Unreal add-on:** the `/plan-it` line lists script-made assets only, with art assets in the asset list; the Asset check line includes `/art`; section 5 explains `ArtCreditFolders` next to the own-work entry.
- **Creative-content add-on:** a note that the doc check counts placeholders in asset list rows.
- `tests/art/`: two sample asset list group files, a tiny image, sound and clip, and a contact sheet list. `tools/test-install.ps1` has new cases for both scripts, the Doc check's "Art in progress" rules and asset list check, `ArtCreditFolders`, the `/talk` guard, and an update that adds a new kit skill folder.

### Manual steps

An update brings the `/art` skill and its templates, the two scripts, and every kit-owned change above by itself. "Art batch size" works without an edit, since a missing setting means 10. `docs/art/` needs nothing: `/plan-it` or `/art` makes its files from the templates the first time a sub-step needs art.

- Recommended: in `CLAUDE.md`, under "Kit settings", add `- **Art batch size:** 10 (a whole number, 1 or more)`.
- Recommended: in `CLAUDE.md`, under "Project additions to the commands", add the `/art` bullet from the kit's `template/CLAUDE.template.md` ("None" until the project has extra steps).
- Recommended, a change you make yourself (Claude doesn't edit `DESIGN.md`): in `docs/DESIGN.md`, change the roadmap line "Each sub-step is one Build-track cycle (`/plan-it` → `/code` → `/review-fix-commit`)." to "Each sub-step starts with `/plan-it`, and its plan gives the sessions that follow: `/code` → `/review-fix-commit`, with `/art` added when it needs art assets."
- Optional: copy the commented `ArtCreditFolders` block from the kit's `template/dot-claude/kit-settings.psd1` into `.claude/kit-settings.psd1`.
- With the game add-on, recommended: copy the new rule 10 from `addons/game/README.md` into "Project rules" in `CLAUDE.md`, unless the project has its own version, and add its `/art` bullet under "Project additions to the commands". In `docs/ART_BIBLE.md`, copy the new lines from the kit's `addons/game/files/docs/ART_BIBLE.md`: the paragraph on single assets after the art loop, rule R6, the opening of section 17, the last line of the rules file in Part D, and the art reviewer's "Asset previews" mode (also in `.claude/agents/art-reviewer.md`, if the project made one).
- With the Unreal add-on, recommended: in `CLAUDE.md`, replace the `/plan-it` line that begins "For work that adds or changes assets, the plan lists each asset" with the new one from `addons/unreal/README.md`, and add `/art` to the Asset check line. Once the art recipe names the folders `/art` saves to, set `ArtCreditFolders` in `.claude/kit-settings.psd1` (section 5 of that README).

## 1.4.0 — 2026-12-07

### Kit-owned changes

- **A code standards doc.** `RULES.md` adds `docs/CODE_STANDARDS.md` to the doc map: how code is written, as short rules someone can check. "Each fact in one home" points to it. `/plan-it` searches it, `/code` follows it, `/review-fix-commit` and `/quick-fix` review against it, `/qa-docreview` checks the code and the doc against each other, and `/pre-pro` fills it once the stack is chosen (or drafts it from the code in a retrofit). A project without it keeps using the code conventions in its `CLAUDE.md`.
- **A code check.** New `.claude/kit/tools/check-code.ps1`, with its parser `code-scan.ps1`, makes the size limits hard: it fails files, functions, and lines over the limits, and blocks of code repeated within a file or across files. It reads C, C++, C#, Java, JavaScript, TypeScript, Go, Rust, Swift, Kotlin, PowerShell, Python, and GDScript, in plain PowerShell. By default it checks the files changed since the last commit, and compares them with the last commit, so problems that were already there and didn't grow don't fail it; `-All` checks everything. Limits and exceptions are settings (below). `/code` runs it and fixes what it finds; `/review-fix-commit` requires it to pass for the new work and starts its clean-code review from its output; `/quick-fix` requires it to pass, and a fix that would need a split is too big for that lane. `RULES.md` lists it under "Checks", and says Claude never adds an exception to the limits alone. A project with no Code check row checks the limits by hand, as before.
- **System cards are written in the plan.** `/plan-it` reads the systems index and the cards the work touches, searches the code for anything that already does part of the work, and has a new step, "Systems": a drafted card for each new system, the card changes for each changed one, where the code goes, and a check against the big rules and boundaries. A new boundary or a broken rule becomes an open question and a decision to log; work that fits no system, or spreads across many, gets a warning. The handoff names the systems. `/code` builds to the cards and stops at a boundary the card doesn't allow. `/review-fix-commit` moves the cards into `docs/ARCHITECTURE.md` in the same commit, and a card that changed its job or boundaries while being built goes to the owner. A project without the architecture doc skips all of this.
- **A lessons file.** `RULES.md` adds `docs/LESSONS.md` to the doc map and to "Each fact in one home": warnings learned from mistakes, each with a "Stale when" line. `/review-fix-commit` adds a lesson when a problem is likely to come back (fixed twice, found again, or costly), plus the ones a QA report proposed. `/qa-docreview` proposes lessons in its report, in a new "Lessons" section. `/plan-it` searches the file and names the lessons that apply in the plan's Approach; `/code` reads those, and `/quick-fix` searches it for the area it touches. A project without the file skips all of this.
- **A code health review at every phase gate.** `/qa-docreview` gets a new section 4, run at every gate and when the focus is "code health". A mechanical pass comes first: the Code check with `-All`, the largest files and functions, the files changed most since the last gate, hotspots, fix log areas with three or more entries, and a dependency scan against the boundaries in `docs/ARCHITECTURE.md`. Then a fresh subagent, given the architecture doc, the code standards, and the mechanical results but never the plans, reads the hotspots and the edges between systems and looks for systems reaching into each other, scattered features, files that do everything, broken rules, duplication across systems, architecture doc drift, dead code, untested Working systems, and old tech debt. At a gate it also lists lessons to drop or promote. An open blocker or major code health finding fails the gate unless the owner accepts it as tech debt. The report template gets a "Code health" section, the "code health" finding type, and a gate row; the later sections are renumbered. `RULES.md` says gates include it.

### Added

- `template/docs/CODE_STANDARDS.md`, installed in new projects: hard limits, style guides, naming, patterns used and banned, errors and logging, refactor triggers, and what a finished change includes.
- The writing rules move out of `CLAUDE.md`: "Code conventions" keeps a pointer to the new doc, "Dependencies", and "No piled fixes". The language, tests, comments, names and numbers, and "Clean code" lines are now in `docs/CODE_STANDARDS.md`.
- A pre-production checklist line in `docs/ROADMAP_STATUS.md` for the new doc's `TODO-DESIGN:` markers. The `CLAUDE.md` line no longer lists conventions.
- A "Code check" row in the Checks table in `CLAUDE.md`, and a "Code check" section in `.claude/kit-settings.psd1` with the new settings: `MaxFileLines` (500), `MaxFunctionLines` (60), `MaxLineLength` (160), `MinDuplicateLines` (6), and the lists `CodeExtensions`, `CodeSkip`, and `CodeLimitExceptions`, each with an `Extra` twin. The function limit now applies to every function over 60 lines, not only ones that do several jobs.
- The plan template has a "Systems" section and a "System" column in its Files table.
- `docs/ARCHITECTURE.md` sections 4 and 5 say that cards are drafted in the plan and land in the doc when the work is committed. The "Planned" status is gone: the doc describes only built code.
- `template/docs/LESSONS.md`, installed in new projects: the entry format and no lessons yet.
- `.claude/settings.json` in new projects, project-owned, with two Claude Code settings: `autoMemoryEnabled: false`, since the docs and the lessons file are the reviewed homes for what Claude learns, and `autoCompactWindow: 400000`, which compacts a session before it runs deep into a very long context (on a model with a smaller context window, the window is the limit). `RULES.md` lists it in the doc map. Install keeps a project's own `.claude/settings.json` instead of refusing, and `/setup` merges the two keys into it with the owner's OK.
- **Unreal add-on** (`addons/unreal/`), for Unreal Engine 5 projects; for a game, pick it with `creative-content` and `game`. It adds Build, Tests, and Asset check commands; a rule that asset work goes through editor Python scripts or the owner's click steps; command additions (asset lists in plans, the Asset check after asset changes, `Build.cs` and `.uplugin` dependencies checked at gates); suggested technical principles, code standards, and architecture for pre-production to confirm (a Game Feature plugin per feature, gameplay logic in C++, content and tuning in Data Assets and Data Tables, Epic's C++ standard, Allar's asset naming); the license check set up for `.uasset` and `.umap`, with an "own work" credit for the project's own content and plugins; and Git LFS and `.gitignore` lines. `/setup` offers it, and recommends it when the folder has a `.uproject` file.
- **Game add-on:** its `.gitattributes` and README section 4 now mark the Godot lines as an example that Unity and Unreal projects replace.
- The Code check skips `addons/` by default, like the license check's vendor folders. It still checks `plugins/`, where Unreal keeps a project's own plugins.

### Manual steps

- Recommended: copy `template/docs/CODE_STANDARDS.md` from the kit to `docs/CODE_STANDARDS.md` (replace `{{PROJECT_NAME}}` and `{{OWNER}}`). Move the writing rules from "Code conventions" in `CLAUDE.md` into it (language, tests, comments, names and numbers, and the rules in "Clean code"), so no rule is in both, and leave the pointer line from the kit's `template/CLAUDE.template.md` in their place. Leave the limit numbers out of the new doc: they go in the settings (next step). Then ask Claude there to fill in the rest from the code, the way `/pre-pro retrofit` does, for you to approve.
- Recommended: add the Code check row to the Checks table in `CLAUDE.md`, from the kit's `template/CLAUDE.template.md`. Until then, sessions check the limits by hand. If the project's limits in `CLAUDE.md` differ from 500, 60, and 160, put its numbers in `.claude/kit-settings.psd1` (`MaxFileLines`, `MaxFunctionLines`, `MaxLineLength`). Either way, remove the numbers and the "change them here" sentence from `CLAUDE.md`, so the limits live only in the settings. Then run it once with `-All` to see where the code stands: older problems don't block reviews, only new or grown ones.
- Optional: in `docs/ARCHITECTURE.md`, copy the new opening lines of sections 4 and 5 from the kit's template, and remove the "Planned" status. A system still marked Planned belongs in its sub-step's plan, under "Systems".
- Recommended: copy `template/docs/LESSONS.md` from the kit to `docs/LESSONS.md` (replace `{{PROJECT_NAME}}` and `{{OWNER}}`). If the project has lessons elsewhere, such as notes on a bug that kept coming back, move them in, each with a "Stale when" line.
- Recommended: add `"autoMemoryEnabled": false` and `"autoCompactWindow": 400000` to `.claude/settings.json` (create it from the kit's `template/dot-claude/settings.json` if the project has none). Anything worth keeping from Claude's automatic memory for this project belongs in `docs/LESSONS.md` or the doc it's about.
- Optional, for an existing Unreal project: apply the Unreal add-on by asking Claude in the project: "Apply the Unreal add-on, following `addons/unreal/README.md` in the kit." Its suggested defaults go in as `TODO-DESIGN:` proposals for you to confirm; check them against what the code already does before confirming.
- Optional, for a game project on Unity or Unreal: remove the Godot example lines from `.gitattributes` and `.claude/kit-settings.psd1` if they're still there.

## 1.3.0 — 2026-12-06

### Kit-owned changes

- **An architecture doc in every project.** The kit's doc map in `RULES.md` adds `docs/ARCHITECTURE.md`: how the code is built now, with the repo map, each system and what it may talk to, data flow, tech debt, and a fix log. Claude updates it in the same commit as any change that adds, removes, renames, or reconnects a system, and with each round of fixes. "Each fact in one home" points to it for how a system is built, and it joins the long docs that sessions search rather than read whole.
- **`/quick-fix` and `/review-fix-commit` keep it current:** a fix log entry with each fix, and structure changes recorded there. A project without the doc skips this.
- **`/review-fix-commit` runs a clean-code review.** A new step reads every touched file whole, not just the diff, and checks for stacked fixes (against the fix log and Git history), leftovers such as dead code and debug output, duplicated logic, readability, and file size and structure, using the limits in `CLAUDE.md`. Findings are ranked and recorded under "Clean code" in "Review notes". Problems in the new work are fixed before the commit; problems in older code get their own cleanup commit after it. Behavior changes and file splits wait for the owner's OK, or go in the tech debt table. A problem fixed twice that comes back stops the commit and goes to the owner.
- **`/quick-fix` checks for stacked fixes** before changing anything. It replaces an earlier fix instead of adding on top, and stops if the same problem has been fixed twice before. The fix log entry doesn't count toward its 3-file limit.
- **`/pre-pro retrofit` fills in the architecture doc** from its survey of the existing code. The retrofit's `DESIGN.md` draft no longer lists file paths; they go in `docs/ARCHITECTURE.md`.

### Added

- `template/docs/ARCHITECTURE.md`, installed in new projects.
- Two code conventions in `CLAUDE.md`: **No piled fixes** (find the cause first, check the fix log, replace an earlier fix instead of stacking on it, one commit and fix log entry per round, stop after a problem comes back twice) and **Clean code** (no leftovers or duplication; limits of 500 lines a file, 60 lines a method, and 160 characters a line, which the project can change). Also short lines on file headers, names, and tuning numbers. "Folder layout" now points to the repo map in `docs/ARCHITECTURE.md`.
- A pre-production checklist line in `docs/ROADMAP_STATUS.md` for the architecture doc's `TODO-DESIGN:` markers.
- **Game add-on:**
  - New `docs/ART_BIBLE.md`: the world's look as values with LOCKED, DRAFT, or OPEN status, asset budgets, hard art rules, an engine terms table, and example setups for style tokens, an art lint hook, golden screenshots, and an art reviewer agent.
  - New `docs/UI_GUIDE.md`: layout, type, color and contrast, components, states, input, HUD, accessibility, and hard UI rules, with the same status words.
  - New `docs/preprod/GAME_DESIGN_CHECKLIST.md`: the game design topics `/pre-pro` works through with the owner (concept, core loop, mechanics, controls, camera, combat, enemies, economy, levels, onboarding, saves, audio, and more), each naming where its answer goes. `DESIGN.md` stays the one design doc.
  - `docs/LORE_BIBLE.md` gains sections of prompts for the owner: canon rules, world, history, factions, characters, cultures and names, story structure, quests, choices, glossary, and a quick card. Claude still never writes canon.
  - The add-on README adds `/pre-pro`, `/plan-it`, and `/qa-docreview` steps, tracker lines, and required docs for these.

### Manual steps

- Recommended, to add the architecture doc to an existing project (until then, sessions skip the architecture and fix log steps): copy `template/docs/ARCHITECTURE.md` from the kit to `docs/ARCHITECTURE.md` (replace `{{PROJECT_NAME}}` and `{{OWNER}}`), then ask Claude there to fill it in from the code, the way `/pre-pro retrofit` does. Add `docs/ARCHITECTURE.md` to "Long docs" in `CLAUDE.md`.
- Recommended: copy the "No piled fixes" and "Clean code" lines from the kit's `template/CLAUDE.template.md`, "Code conventions", into the project's `CLAUDE.md`.
- Optional, for a game project: copy the new game add-on files from `addons/game/files/docs/` into `docs/`, merge the lore bible's new sections into your own by hand (never overwrite your lore), and make the add-on README's new changes to `CLAUDE.md`, the tracker, and `.claude/kit-settings.psd1`.

## 1.2.0 — 2026-11-10

### Kit-owned changes

- **QA runs the tests and build only when its focus needs them.** `/qa-docreview` runs the Tests and Build checks, and tries the project, at a phase gate or when the focus is whether the code works. For any other focus, such as the workflow, the docs, or a hunt for a fault's cause, it skips them, and the report's new "Tests and build" section gives the last passing run, its date, and what has changed since.
- **Short roadmap notes, each fact in one home.** Rule 5 in `RULES.md` keeps a finished sub-step's note in `ROADMAP_STATUS.md` to one or two lines that name the plan. A new rule, "Each fact in one home", puts decisions in `DECISIONS.md`, how a system works in its reference doc, and what's done and left in the plan's or report's notes; other docs point there. `/review-fix-commit` and `/code` follow it. Older notes stay as they are.
- **The checkpoint carries on.** At about 60 tool calls, `/code` pauses where the build passes, updates "Coding notes", and carries on to the end of the part or batch when what's left is what the plan or report listed, instead of handing off. It asks the owner only about added work the plan didn't list: finish it now, make the rest a new sub-step, accept it as it is (logged), or park it. The next part still gets a fresh session.

### Manual steps

- None.

## 1.1.0 — 2026-10-31

### Kit-owned changes

- **Tests are planned and reported.** A plan's "Tests" section says what each test checks and the command that runs it. With no test runner yet, `/plan-it` says so, suggests one that fits the stack, and asks whether to set it up in this sub-step or test by hand for now, instead of skipping tests silently. `/code` runs the tests the plan lists. `/review-fix-commit` checks they exist and ran, records each check's result in "Review notes", and reports the test results to the owner.
- **Every result ends with an owner checklist.** Rule 8 in `RULES.md` makes test steps a short numbered checklist the owner can follow alone: what to open, what to do, and what they should see. The plan's "How the owner tests it" follows it, including work with nothing to see yet (run the tests; here's what passing looks like). `/review-fix-commit` ends with that checklist, matched to what was built.
- **Plan approval explains the approach.** `/plan-it` now tells the owner the approach, its main tradeoffs, and the options passed over and why, before asking for approval. The plan's "Approach" section names the tradeoffs too. How plain the words are still follows "Explanation level": `beginner` is non-technical.

### Added

- New `obsidian` add-on (`addons/obsidian/`): sets a project up to open in Obsidian as well. Links between docs stay standard Markdown with relative paths, renames update links, and code folders are excluded from the vault. It changes only project-owned files: `CLAUDE.md`, `.gitignore`, and `.obsidian/app.json`.
- `/setup` asks for add-ons in two questions, "Kind of project" and "Tools", since one question holds at most 4 options.

### Manual steps

- None. Plans already in `docs/plans/` keep working; new plans use the new sections.
- Optional: a project whose Tests check in `CLAUDE.md` is `none` or still `TODO-DESIGN` will see a test-runner question in its next plan. To settle it ahead of time, fill in the Tests row and the "Tests" line under "Code conventions".
- To add Obsidian to an existing project, ask Claude there: "Apply the obsidian add-on, following `addons/obsidian/README.md` in the kit."

## 1.0.1 — 2026-10-28

### Kit-owned changes

- `/code`, `/review-fix-commit`, `/talk`, and `/quick-fix` now each name their list under "Project additions to the commands" in `CLAUDE.md`, the way `/plan-it` and `/qa-docreview` already did, instead of relying on the general line in `RULES.md`.

### Manual steps

- None. To give one of these commands extra steps, add a bullet for it under "Project additions to the commands" in `CLAUDE.md`.

## 1.0.0 — 2026-10-27

### Kit-owned changes

- The kit's rules moved out of `CLAUDE.md` into `.claude/kit/RULES.md`, which `CLAUDE.md` imports. `CLAUDE.md` keeps only what's per project.
- The check scripts moved from `tools/workflow/` to `.claude/kit/tools/`. They read their settings from `.claude/kit-settings.psd1`, with built-in defaults, and report leftover `TODO-DESIGN:` markers.
- The skills and scripts hold no blanks. They say "the owner", named in `CLAUDE.md`.
- Install fills four keys: `OWNER`, `PROJECT_NAME`, `PROJECT_ONE_LINE_DESCRIPTION`, `REPO_PATH`. Prompts filled later in pre-production are `TODO-DESIGN:` markers.
- New `.claude/kit/VERSION`.
- New `/talk` command (`.claude/skills/talk/`): a read-only discussion session. Its hook (`.claude/kit/tools/talk-guard.ps1`) blocks shell commands and every edit except `docs/AFTER_V1.md` and `docs/DECISIONS.md` for the rest of the session. `RULES.md` lists it under session types, the command table, and the doc map.
- New `.claude/kit/tools/run-ps.sh`: runs a kit script with `pwsh` if it's installed, else Windows PowerShell. Hooks start in `sh`, so on Windows they need Git Bash, which comes with Git for Windows.
- New `/quick-fix` command (`.claude/skills/quick-fix/`): one session from request to commit for small fixes, with limits (at most 3 files changed, no new files). `RULES.md` lists it under session types and the command table.
- The check scripts' usage notes show PowerShell 7 (`pwsh`) first, with Windows PowerShell 5.1 as the Windows fallback. The scripts run under both.
- License check as a Git pre-commit hook. New `.githooks/pre-commit` (project-owned) runs `check-credits.ps1 -Staged`, which checks only what's staged, against the staged `CREDITS.md`. Install turns the hook on when the project is already a Git repo. `RULES.md` says Claude never skips it with `--no-verify`.
- Kit settings: `RULES.md` has a new "Kit settings" section, read from `CLAUDE.md`: explanation level (`beginner` or `experienced`), Token use (`strict` or `normal`), and multiple-choice questions (`on` or `off`). Rules 8 and 9 and "Token use" follow them. The defaults match how the kit worked before. Install fills them from optional answers.
- Generic core: games, Unity, Godot, and Windows setup moved out of the core into add-ons (`creative-content`, `game`, `unity`, `windows` in the kit's `addons/`). Install copies an add-on's files with `-AddOns`, and records the add-ons on a new "Add-ons" line in `CLAUDE.md`.
- Rule 7 (creative content) is now off unless `CLAUDE.md` has a "Placeholder kinds" section, which the creative-content add-on adds.
- License check settings: `UnityBuiltInPackages` is replaced by `BuiltInPackages`, and the new `JsonPackageFiles` names JSON package files like Unity's `Packages/manifest.json`. `.bytes` and `.unitypackage` are no longer default asset types. The doc check no longer searches Godot file types by default.
- The check scripts find `.claude/kit/` and the settings file with `/` paths, so they can run outside Windows.
- `/pre-pro retrofit`: for a project that had code before the kit, surveys the code and drafts `DESIGN.md` and a roadmap for the remaining work.
- In the kit itself (not copied into projects): `/setup` installs the kit into a new or existing project, and install reads a personal profile (`personal/profile.psd1`).

### Manual steps

- For projects on the old layout: see the README, "Migrating from the old layout".
- **Required for projects that had a "Placeholder kinds" section in `CLAUDE.md`:** nothing, since rule 7 stays on. **Projects that turned rule 7 off** under "Project rules" can delete the "Placeholder kinds" section instead.
- **Required for Unity projects:** add the Unity add-on's settings to `.claude/kit-settings.psd1` (`addons/unity/README.md`), and rename any `UnityBuiltInPackages` or `ExtraUnityBuiltInPackages` setting to `BuiltInPackages` or `ExtraBuiltInPackages`. Without this, the check stops on the old name, or skips Unity's package list.
- **Required for Godot projects:** add `ExtraTextExtensions = @('.gd', '.tscn', '.tres', '.godot', '.gdshader')` to `.claude/kit-settings.psd1`, or the doc check stops searching those files for placeholders.
- Optional, to change the Kit settings: copy the "Kit settings" section from `template/CLAUDE.template.md` into `CLAUDE.md`, under the import line, and fill in the values. Without it, the defaults apply.
- Optional, to get the license hook: copy `template/dot-githooks/pre-commit` from the kit to `.githooks/pre-commit` in the project, run `git config core.hooksPath .githooks` there, and commit the hook. Outside Windows, also run `chmod +x .githooks/pre-commit`.
- Optional: if PowerShell 7 is installed, change the License check and Doc check commands in the Checks table in `CLAUDE.md` to `pwsh -NoProfile -File .claude/kit/tools/<script>.ps1`. The `powershell -NoProfile -ExecutionPolicy Bypass -File` form keeps working on Windows.

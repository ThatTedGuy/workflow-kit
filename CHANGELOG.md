# Changelog

One entry per kit version. `tools/install.ps1 -Update` prints every entry newer than the project's version.

- **Kit-owned changes:** files an update replaces: `.claude/kit/` and the kit's own skills.
- **Manual steps:** changes the owner makes by hand in project-owned files (`CLAUDE.md`, `.claude/kit-settings.psd1`, `docs/`). Update lists them and never makes them.

Versions: **patch** fixes kit-owned files only; **minor** adds features, with any manual steps optional; **major** has at least one required manual step. Projects on the old mixed layout count as 0.x.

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

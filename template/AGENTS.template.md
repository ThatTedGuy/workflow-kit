# {{PROJECT_NAME}}

{{PROJECT_ONE_LINE_DESCRIPTION}}

- **Owner:** {{OWNER}}. "The owner" in the kit rules means {{OWNER}}.
- **Repo path:** `{{REPO_PATH}}`

<!-- kit-rules:start. Kit-owned: a kit update replaces everything up to kit-rules:end. -->
<!-- kit-rules:end -->

The kit rules above apply to every session, whichever agent runs it. Where "Project rules" below change one, the project rule wins.

## Kit settings

How the kit's rules and commands behave here (see "Kit settings" in the kit rules). Change a value to change how sessions work.

- **Explanation level:** {{EXPLANATION_LEVEL}} (`beginner` or `experienced`)
- **Token use:** {{TOKEN_USE}} (`strict` or `normal`)
- **Multiple-choice questions:** {{MULTIPLE_CHOICE}} (`on` or `off`)
- **Art batch size:** 10 (a whole number, 1 or more)
- **Add-ons:** {{ADDONS}}. Each one's changes are in this file; its README is in the kit's `addons/` folder.

## Where things stand

- **Stage and next sub-step:** see the top of `docs/ROADMAP_STATUS.md`.
- TODO-DESIGN: a few lines on what exists so far: stack and tools. Keep this current. The folders and systems are in `docs/ARCHITECTURE.md`.

## Project rules

Changes to the kit rules for this project, each naming the rule it changes. For example, a project with a hosted test server could change rule 8 to name the URL to test on. None yet.

## Technical principles

From `DESIGN.md`. Every change has to respect them, and `/review-fix-commit` and `/qa-docreview` check them.

1. TODO-DESIGN: e.g. Settings and tuning values live in config files, not in code.
2. TODO-DESIGN: e.g. Every math or business-logic module has automated tests.
3. TODO-DESIGN: e.g. The core library makes no network calls.

## Code conventions

- **How code is written:** `docs/CODE_STANDARDS.md`: hard limits, style guides, naming, patterns, and what a finished change includes. Every session that writes or reviews code follows it.
- **Folder layout:** the repo map in `docs/ARCHITECTURE.md`.
- **Dependencies:** add the `CREDITS.md` entry before adding any package or asset.
- **No piled fixes.** Find the cause before changing anything, and never add a tweak that only hides the effect. Before a fix, check the fix log in `docs/ARCHITECTURE.md` and the Git history for earlier fixes in the same area. If the new fix would undo, fight, or redo one, replace that fix and remove what it leaves unused. When a setting is the cause, change the setting before adding code. Each round of fixes is one commit with a fix log entry. If one problem has been fixed twice and comes back, stop patching and bring the owner a different approach before building it.

## Project docs

**Long docs** (see "Token use" in the kit rules: search them, don't read them whole): none yet beyond the ones the kit rules lists.

The project's own docs, beyond the kit's doc map in the kit rules:

| File | What it is | Who edits it |
| --- | --- | --- |

## Project additions to the commands

Extra steps the session commands follow in this project. Add a bullet under a command; "None" means the command runs as the kit wrote it.

- **`/pre-pro`, design items:** None.
- **`/plan-it`, extra reading:** None. For example, a performance budget, an API spec, or research notes, and when to read each.
- **`/qa-docreview`, extra QA:** None. For example, performance limits or a test checklist.
- **`/art`, extra steps:** None. For example, a naming rule for asset files, or a step to run before each batch.

## Checks

The session commands run these. Write `none` for a check the project doesn't have yet, and the agent does that check by hand instead.

| Check | Command |
| --- | --- |
| Tests | TODO-DESIGN: the test command |
| Build | TODO-DESIGN: the build command, or none. Say if it runs the tests too. |
| License check | `pwsh -NoProfile -File .agents/kit/tools/check-credits.ps1` (add `-All` to check every file) |
| Doc check | `pwsh -NoProfile -File .agents/kit/tools/check-docs.ps1` |
| Code check | `pwsh -NoProfile -File .agents/kit/tools/check-code.ps1` (add `-All` to check every file) |

The kit's scripts run in PowerShell 7 (`pwsh`).

## Environment

- TODO-DESIGN: OS, shell, installed tools and versions, and anything else the agent needs to run the checks.

---
name: quick-fix
description: Quick-fix lane. One session from request to commit for a typo, wording, a config or tuning value, or a small bug whose cause is known. At most 3 files changed and no new files. Redirects anything bigger to /plan-it or the Quality track.
argument-hint: "[what to fix, e.g. 'typo in the README intro' or 'jump height should be 4']"
disable-model-invocation: true
---

# /quick-fix — small fix, one session

The quick-fix lane (see the kit rules). It skips the plan and the roadmap for changes too small to need them, but still runs the checks, reviews the diff, and commits.

Input: $ARGUMENTS

## 1. Check the limits

A quick fix is one of:

- A typo or wording fix.
- A config or tuning value.
- A small bug whose cause is already known, or found in a few minutes of reading.

And all of these hold:

- **At most 3 files changed**, counting tests and docs, but not the fix log entry in `docs/ARCHITECTURE.md` or a tech debt row set to Fixed.
- **No new files.**
- No new feature or behavior, no design change, no new dependency or asset, and no decision only the owner can make.
- When rule 7 is on, creative content stays the owner's: fixing a typo in their text is fine; writing new text isn't.

If the input is blank, ask what to fix. If the request fails a limit, say which one and stop without changing anything. Suggest the right path: `/plan-it` for a feature or anything on the roadmap, `/qa-docreview` when the cause of a bug is unknown, `/replan` for a change to the design doc or roadmap (`/pre-pro` in Pre-production), `/talk` for a design question.

## 2. Fix

- Read only the code or text the fix needs (kit rules, "Token use"). If the project has `docs/LESSONS.md`, search its "Applies to" lines for the area you'll touch, and follow any lesson that applies.
- **Check for stacked fixes first** ("No piled fixes" in AGENTS.md): read the fix log entries for the same area in `docs/ARCHITECTURE.md`, if the project has it, and `git log` for the files you'll touch.
  - If your fix would undo, fight, or redo an earlier one, replace that fix instead of adding on top. If replacing it breaks a limit, stop and suggest `/plan-it` or the Quality track.
  - If the same problem has been fixed twice before, stop without changing anything. Tell the owner, and suggest finding a different approach through `/qa-docreview`.
- Make the change. Add or update a test when the fix is to logic and the project has tests.
- **If the fix grows past the limits while you work** (a fourth file, a new file, a design question), stop. Undo your changes with `git restore` and `git clean` on only the files you touched, tell the owner what you found, and suggest `/plan-it` or the Quality track.

## 3. Check

- Run the Tests and Build checks from the "Checks" table in AGENTS.md. They must pass.
- Run the License check. It must pass (a quick fix adds no assets or packages, so a failure means the fix is out of bounds).
- Run the Doc check if any doc changed.
- Run the Code check from the same table (skip it if there's no row or it says `none`). It must pass for the touched files. If passing would need a split or a new file, the fix is too big for this lane: undo it as in section 2 and suggest `/plan-it` or the Quality track.
- Review your own diff (`git diff`): it does only what was asked, respects the technical principles and code conventions in AGENTS.md and the rules in `docs/CODE_STANDARDS.md` (if the project has it), and changes at most 3 files.
- Anything listed for `/quick-fix` under "Project additions to the commands" in AGENTS.md.

## 4. Commit

- If the fix involved a choice, such as which of two values, log it in `docs/DECISIONS.md` (rule 4) in the same commit.
- Add an entry to the fix log in `docs/ARCHITECTURE.md` (what changed, why, and any earlier fix it replaces) in the same commit, if the project has that doc.
- If the fix settles a tech debt row (kit rules, "Each fact in one home"), set it to Fixed in the same commit.
- Don't touch anything else in `docs/ROADMAP_STATUS.md`: quick fixes aren't roadmap work.
- Stage by path: only the files this fix changed and its doc updates. Never `git add -A` or `git add .`: other sessions may have uncommitted work side by side.
- Commit message subject: `Quick fix: <what changed>`, then a line or two on why.
- Never push unless the owner asks.

## 5. Tell the owner

In plain language: what changed and why, the check results, and exactly how to test it. If it uses a terminal, start with the `cd` into the repo folder (rule 8).

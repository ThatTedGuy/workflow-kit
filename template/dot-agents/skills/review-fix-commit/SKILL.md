---
name: review-fix-commit
description: Build track and quality track, the last session. Reviews the uncommitted work against its plan or QA report, fixes problems, runs the blocking license check, updates the roadmap and decision log, then commits.
argument-hint: "[sub-step id or QA report name; blank = the work in progress]"
disable-model-invocation: true
---

# /review-fix-commit — review, fix, commit

This is the Review/Fix/Commit session (see the kit rules). It checks the uncommitted work, fixes what is wrong, and commits the work together with its doc updates.

Input: $ARGUMENTS

## 1. Gather the work

- Run `git status` and `git diff`. The work is the files its plan or report names (the plan's Files table, "Coding notes", "Fixes made") and the new files that belong to it. Leave other uncommitted files alone: another session, such as `/art`, may be working side by side.
- Open the plan in `docs/plans/` or the report in `docs/qa/` that the work came from.
- If there is nothing to commit, say so and stop. An art-only plan has no work for this session, since `/art` commits its own: say so and stop.
- If the plan has build parts and "Coding notes" doesn't mark them all done, say which are left and stop. The next session is `/code` for the next part.
- Read only what the review needs (kit rules, "Token use"): the diff, the plan, and the code around the changes.

## 2. Review

Check each point, and note what you find:

- **Plan match:** the diff does what the plan or report says, and nothing more. Remove anything that is OUT or UNLISTED for v1 instead of committing it. Parked ideas go to `docs/AFTER_V1.md`.
- **Correctness:** bugs, edge cases, error handling, and crashes.
- **Principles and standards:** every technical principle and code convention in AGENTS.md holds, and so does every rule in `docs/CODE_STANDARDS.md` (if the project has it), including its "A finished change includes" list. When rule 7 is on, the content it names uses placeholders of the kinds under "Placeholder kinds" in AGENTS.md, such as `TODO-CONTENT`, and none was invented.
- **Tests and build:** run the Tests and Build checks from the "Checks" table in AGENTS.md. They must pass. New logic has tests, and for a plan, the tests its "Tests" section lists exist and ran. Record each check's result, such as how many tests passed, in "Review notes". If the project has no test runner yet, say so there.
- **Code check:** run the Code check from the same table. It must pass for the new work. What it lists as older code goes to the clean-code review (section 3). If the table has no Code check row, or says `none`, step 3 checks the limits by hand.
- **Docs:**
  - Any tool that was added or changed is documented.
  - `docs/DESIGN.md` was not edited, unless the owner asked for it. This session settles its "Open" lines later, in section 6.
- Anything listed for `/review-fix-commit` under "Project additions to the commands" in AGENTS.md.

## 3. Clean-code review

Messy code that no review catches can sink a project, so this step looks past the diff. It uses `docs/CODE_STANDARDS.md`, or in a project without it, the standards and limits under "Code conventions" in AGENTS.md. The limits themselves come from `.agents/kit-settings.psd1` through the Code check. Review the code as if someone else wrote it.

- **Start from the Code check's output** (section 2): its problems in the new work, and what it lists as older code in the touched files.
- **Read every touched file whole,** not just the diff: slow growth doesn't show in a diff, and the script can't judge readability or see the same idea written two different ways. This is reading the review needs (kit rules, "Token use").
- **Stacked fixes:** when the work fixes something, read the fix log entries for the same area in `docs/ARCHITECTURE.md` and `git log` for the touched files.
  - If the change undoes, fights, or redoes an earlier fix, replace that fix instead of adding on top, and remove what it leaves unused.
  - If the same problem has now been fixed twice and come back, stop. Tell the owner, and propose a different approach instead of committing another patch.
- **Leftovers:** dead code, commented-out code, debug output, workarounds that are no longer needed, and stale comments.
- **Duplication:** repeated logic, or two ways of doing the same thing.
- **Readability:**
  - Names that no longer match what the code does, or a field reused to mean something else.
  - Methods over the limit, and methods under it that still do several jobs.
  - Lines over the limit, or several statements on one line, that hide logic.
  - Tuning numbers loose in the code, and files that don't open with a line on what they hold.
- **Structure:** a touched file over the size limit, or one that mixes several systems, with a split proposal. Code that crosses the boundaries in `docs/ARCHITECTURE.md`.

Flag only what would break, mislead, or slow down a reader, not formatting taste. "Clean" is a valid result. Give a verdict, then rank the findings critical, worth fixing, or minor, and record them under "Clean code" in "Review notes".

These rules cover the findings from step 2 too:

- **In the new work:** fix every finding in step 5, minor ones included, unless the rules below leave it.
- **In older code in the touched files:** keep it out of this commit. Fix critical and worth-fixing items, and small, safe minor ones, in a separate cleanup commit after it (step 7).
- **Needs the owner's OK:** a cleanup that changes behavior, any file split, and a minor fix that isn't small and safe.
- **Leave a minor finding only when** a later step deletes that code, or the fix needs the owner's OK.
- **Each finding left gets a tech debt row** (kit rules, "Each fact in one home"), since nobody reads a plan's "Review notes" after its commit. Its Plan column names the sub-step that settles it: the next open one that works on that code or, if none does, the last open one in the phase (in the next phase, if this one has none left).
- **A remark with nothing to fix isn't a finding.** Leave it out.

## 4. License check (blocking)

Run the License check from the "Checks" table in AGENTS.md. If it says `none`, compare every new package and file in the diff with `CREDITS.md` by hand.

- **A failed check means do not commit.** Fix it in one of two ways, then check again until it passes:
  - Add the missing `CREDITS.md` entries. Ask the owner for the source or license if you don't know them.
  - Or remove the item.
- **What a script can't see:** read the diff for:
  - Borrowed code, such as a function adapted from an open-source project or a forum answer.
  - Copied text.
  - Datasets.

  Each one needs a `CREDITS.md` entry.
- **Licenses:**
  - Allowed without asking: CC0, public domain, CC-BY, MIT, BSD, Apache-2.0, and zlib.
  - Anything else, including GPL, LGPL, CC-BY-SA, NonCommercial, NoDerivatives, or an unclear license: stop and ask the owner.

## 5. Fix

- Fix what the review and the clean-code review found in the new work, then run the tests and the license check again.
- If a fix would change the plan's scope, or needs the owner's call, stop and ask instead of committing.

## 6. Update the docs (same commit as the work)

- **`docs/ROADMAP_STATUS.md`:**
  - Tick each finished sub-step `[x]`, and update the "Next sub-step" line to the first open sub-step that isn't on the "Art in progress" line.
  - **A sub-step with art** is finished only when its art is too: the helper's `.agents/kit/tools/art-list.ps1 -Summary <id>` says "Art finished: yes". Tick only if it does and this is the last session in the plan's "Sessions". If the art isn't finished, don't tick: say what's left, and that the next session is `/art <id>`.
  - Any note on it is one or two lines that name the plan, not a retelling of it (kit rule 5).
  - Each fact goes in its one home (kit rules, "Each fact in one home"): the review's decisions in `DECISIONS.md`, how systems are built and connected in `docs/ARCHITECTURE.md` (with a fix log entry for each round of fixes), a system's changes in its reference doc, and what each check showed in the plan's "Review notes". Leave older notes as they are.
  - Tick a step's "Done when" line only once it is true. If the owner has to verify it, leave it open, add a dated note, and say so.
- **`docs/ARCHITECTURE.md`, system cards:** move the plan's "Systems" into it: a systems index row and a card for each new system, and the changes to each changed card, all updated to match what was built. If what was built differs from the approved card in its job or its boundaries, that's a finding for the owner, not a quiet update: ask before committing. A project without the doc skips this.
- **Tech debt rows:** add one for each finding left (step 3), and set the rows this work settled to Fixed. Change the step on any row the plan moved. A row the cleanup commit settles is set to Fixed in that commit.
- **`docs/LESSONS.md`,** if the project has it: add a lesson when the review found a problem likely to come back: one fixed twice, one the reviews keep finding, or one that cost a lot of time. For QA fixes, also add the lessons the report proposed. Follow the doc's entry format, with a "Stale when" line, and don't write one that only restates a rule in `docs/CODE_STANDARDS.md`. Drop or promote lessons only as a QA report's gate review lists, with the owner's OK.
- **`docs/DECISIONS.md`:** add an entry for each decision made (date, decision, reason, rejected options, who decided). Read only the last few entries, then add yours at the bottom.
- **"Open" lines in `docs/DESIGN.md`** (kit rules, ""Open" lines in the design doc"): settle each one this work answered. Look for the ones that name the sub-step, the ones the plan or report lists, and the ones in the part of the design this work built, even if they name no step.
  - Replace the marker with the answer in a few words, and name where the values live, such as a settings file: "Open: how many results a page shows (Phase 2, 2.3.1)" becomes "25 results a page, set in `search.json`".
  - Use only an answer the owner approved that's in `docs/DECISIONS.md`. If there's none, ask the owner and log the answer first, or leave the line "Open".
  - If only part is settled, keep the rest "Open" with the sub-step that settles it. A line the plan or the owner moved gets its new sub-step.
  - Change nothing else in the design doc, and check that with `git diff docs/DESIGN.md`.
  - Give each line before and after in "Review notes".
- **The plan or QA report:** fill in "Review notes" and set its status to `Done`. For a plan whose "Sessions" puts `/art` after this session, such as one that builds the recipe, leave it `Approved`: the session that ticks the sub-step sets `Done`.
- **Doc check:** run the Doc check from the "Checks" table in AGENTS.md and fix any problems it lists. If it says `none`, check by hand that `ROADMAP_STATUS.md` matches the roadmap in `DESIGN.md` and that "Next sub-step" points at the first open one not on the "Art in progress" line.

## 7. Commit

- Stage the work and its doc updates together, by path: the files from section 1 and the docs this session updated. Never `git add -A` or `git add .`, which could sweep up another session's uncommitted work.
- Commit message:
  - Subject: `<sub-step id>: <what changed>`. For QA fixes, use `QA <report date>: <what changed>`.
  - Body: a few plain-language lines.
- **Cleanup commit,** when step 3 found items to fix in older code: fix them after the work's commit, run the tests again, and commit them on their own with the subject `Cleanup <sub-step id or QA date>: <what changed>`. Leave out anything still waiting for the owner's OK.
- Never push unless the owner asks.

## 8. Tell the owner

In plain language:

- What was committed.
- What the review fixed.
- The clean-code verdict, one line per finding, what the cleanup commit changed, and anything waiting for the owner's OK.
- Each finding left, why, and the sub-step that settles it.
- Each "Open" line changed in the design doc, before and after.
- The test results, and the license check result.
- Exactly how to test it, as a short numbered checklist (kit rule 8): for a plan, its "How the owner tests it" steps, matching what was built; for QA fixes, steps written from "Fixes made". If it uses a terminal, start with the `cd` into the repo folder.
- Which sub-step is next.

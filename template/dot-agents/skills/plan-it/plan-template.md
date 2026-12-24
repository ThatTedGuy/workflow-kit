# <sub-step id> — <title>

**Status:** Draft
**Step "Done when":** <quote from DESIGN.md>
**Pillars served:** <the design pillars this serves>

## Goal

One or two plain sentences on what exists once this is done.

## Scope check

| Work item | Verdict | Covered by (quote DESIGN.md) |
| --- | --- | --- |

Flagged and left out: <the items, or "none">

## Art check

Does this sub-step need art assets (`/plan-it` section 4)? **Yes, art only**, **yes, mixed**, or **no**, and the reason in one line.

For yes: the groups in its slice of the asset list (the rows marked with this sub-step's ID) with a count for each, and the recipe check: each kind in the slice and its section in `docs/art/RECIPE.md`, or the build parts that add it, or that this sub-step builds or tests the recipe.

## Approach

The steps in plain language. Explain each choice, its main tradeoffs (what it gains, and what it costs or risks), and the options passed over and why.

Lessons that apply (from `docs/LESSONS.md`), each with how this plan follows it, or "None".

Tech debt rows that match this sub-step or its systems: each one taken in as work, or why it waits and the sub-step it moves to, or "None".

"Open" lines in `docs/DESIGN.md` that name this sub-step or belong to what it builds: each one quoted, with the open question or decision that settles it, or why it waits and the sub-step it moves to, or "None".

## Systems

The systems this work adds or changes (`/plan-it` section 5). `/review-fix-commit` moves these into `docs/ARCHITECTURE.md` when the work is committed.

- **New systems:** a full card for each, in the format of `docs/ARCHITECTURE.md` section 5, plus where its code goes (folder, module, or plugin).
- **Changed systems:** each one's card changes, line by line.
- **Rules and boundaries:** which big rules (section 2) and boundaries (section 6) the work touches, and that it keeps them. A new boundary or a broken rule is an open question below and a decision to log.
- **Warnings:** work that fits no system, or spreads across many. Write "None" if there are none.

Write "Art only" for an art-only sub-step, here and under Build parts, Files and Tests.

## Build parts

One `/code` session builds each part (`/plan-it` section 6). For each part: its letter, what it builds, its files, and how to check it's done (the build passes, plus what the tests or the owner can see). Write "One part" for a small sub-step. Art batches aren't build parts.

## Sessions

The sessions that build this sub-step, in order. With no art: `/code` (one per build part), then `/review-fix-commit`. With art (`/plan-it` section 4): the order and a rough count of `/art` sessions, such as `/art 3.6.2` × 3. The last session in this order ticks the sub-step.

## Files

Every file belongs to exactly one system. Flag a file with no system, or two, under "Warnings" above.

| File | New or changed | System | What |
| --- | --- | --- | --- |

## Credits needed

| Item | Source | License | CREDITS.md entry |
| --- | --- | --- | --- |

Write "None" if nothing is third-party. Each tool in an art chain is listed once, not per asset.

## Tests

The automated tests to add or run, what each one checks, and the command that runs them (the Tests check in AGENTS.md). If the project has no test runner yet, say so here, name one that fits the stack, and ask about it under "Open questions for the owner" (`/plan-it` section 6).

## How the owner tests it

A short numbered checklist the owner can follow alone (kit rule 8). Exact steps: what to open, what to click or type, and what should happen. If any step uses a terminal, step 1 is the `cd` into the repo path from AGENTS.md. If the work has nothing to see yet, such as internal logic, the checklist runs the tests and says what passing looks like. For an art-only sub-step, the contact sheet is the test: say so.

## Decisions to log

Each decision this plan makes, to go in `docs/DECISIONS.md`.

## Open questions for the owner

Each question with its options, recommended one first. `/plan-it` also asks them as a multiple-choice prompt (kit rule 9), then records the answers under "The owner's answers (YYYY-MM-DD)".

---

## Coding notes

Filled in by `/code`: what was built, what changed from the plan and why, and the test results.

## Art notes

Filled in by `/art`: one or two lines per session, pointing to the asset list instead of repeating it.

## Review notes

Filled in by `/review-fix-commit`: what the review found and fixed, the check results, and the commit.

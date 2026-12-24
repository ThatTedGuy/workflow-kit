---
name: plan-it
description: Build track, the first session of a sub-step. Plans one roadmap sub-step, runs the v1 scope check and the art check, and saves the plan to docs/plans/. Writes no code.
argument-hint: "[sub-step id like 1.1.1, or a task description; blank = next open sub-step]"
disable-model-invocation: true
---

# /plan-it — plan one sub-step

This is the Plan session of the Build track (see the kit rules). It produces one plan file for the owner to approve. Do not write code, and do not commit.

Input: $ARGUMENTS

## 1. Pick the sub-step

- **Stage:** read the "Stage:" line in `docs/ROADMAP_STATUS.md`. In Pre-production there's no approved roadmap yet, so stop and say the next session is `/pre-pro` (kit rules, "Stages"). The same goes in Post-production when no approved update has open sub-steps.
- **No input:** use the "Next sub-step" line at the top of `docs/ROADMAP_STATUS.md`.
- **Art in progress:** a sub-step on the "Art in progress" line still counts as open (rule 1). If one comes before the sub-step you'd plan, even the one "Next sub-step" names, say so and ask before going on.
- **A sub-step ID:** check that it is the next open sub-step. If it is not, tell the owner which one is next (rule 1) and stop unless the owner confirms.
- **A task description instead of an ID:** find the sub-step it belongs to. If it belongs to none, take it straight to the scope check in section 3, where it will most likely be flagged.
- **A plan for this sub-step already in `docs/plans/`:** read it and revise it instead of starting over. Skip a plan whose status is `Superseded`: write a new plan instead, with a new file name if the old one is taken (such as `<id>-<slug>-2.md`), and link the old plan in it.

## 2. Gather context

Read only what the plan needs (kit rules, "Token use"): search for a heading, then read that range.

- In `docs/DESIGN.md`, read:
  - The sub-step itself.
  - Its step's "Done when" line and the phase gate.
  - The matching "Core systems design" section.
  - "Technical principles".
- Read the recent entries in `docs/DECISIONS.md`: the last 150 lines or so, plus any entry a search for the sub-step's ID or system finds. Older phases' entries may be in `docs/DECISIONS_PHASE_<n>.md`.
- In `docs/CODE_STANDARDS.md`, search for the sections the work needs, such as the patterns to use, the banned patterns, and naming. A project without it uses the code conventions in AGENTS.md.
- In `docs/LESSONS.md`, if the project has it, search "Applies to" for the systems, folders, and kind of work this touches. The plan's Approach names each lesson that applies and how the plan follows it.
- In `docs/ARCHITECTURE.md`, if the project has it, read the systems index (section 4), then the cards (section 5) of the systems the work touches, the big rules (section 2), and the boundaries (section 6).
- **Tech debt:** search the tech debt rows (kit rules, "Each fact in one home") for this sub-step's ID and for the systems it touches. Each match that isn't Fixed goes in the plan as work, or the plan says why it waits and which sub-step it moves to.
- **"Open" lines** (kit rules, ""Open" lines in the design doc"): search `docs/DESIGN.md` for the ones that name this sub-step, or that belong to the part of the design it builds. Each one becomes an open question for the owner, or the plan says why it waits and which sub-step it moves to. If `docs/DECISIONS.md` already has the owner's answer, don't ask again: name the entry in the plan.
- Read the existing code the work will touch, and any tools the project already has, so the plan reuses them. Search the code for anything that already does part of the work, so the plan reuses it instead of adding a second version.
- Anything listed for `/plan-it` under "Project additions to the commands" in AGENTS.md.

## 3. Scope check (required, before anything is written)

List every piece of work the plan would add, and give each one a verdict:

| Verdict | Meaning | Action |
| --- | --- | --- |
| IN | Covered by this sub-step, and by "v1 scope" or "Core systems design". Quote the line. | Keep |
| LATER | In v1, but part of a later sub-step. Name that sub-step. | Leave out; note it |
| OUT | In "Not in v1" or the After v1 parking lot. | Leave out; flag it |
| UNLISTED | Not in `DESIGN.md` at all. | Leave out; flag it; offer to add it to `docs/AFTER_V1.md` |

- Small helpers the sub-step needs to be built and tested, such as a unit test or a debug readout of a new value, count as IN. Say so in the table.
- A tech debt row the plan takes in counts as IN. Name the row in the table. A row that would add a feature or change the design isn't tech debt: give it its own verdict.
- Settling an "Open" line counts as IN. Quote the line. An answer that adds a feature, or changes the design around the line, gets its own verdict.
- Every IN item must serve at least one design pillar. Name the pillar.
- **Post-production:** the scope check uses the current update's "Scope" and "Not in this update" lines under "Updates after v1" in `DESIGN.md`, instead of "v1 scope" and "Not in v1". A parking lot idea not picked for this update is OUT (kit rules, "Stages").
- **If anything is OUT or UNLISTED, or the whole request is: stop.** Show the owner the scope table, say plainly what you would leave out and why, and ask how to go on. If the owner wants the work in, suggest `/replan` to add it to the roadmap or scope first. Never save a plan that includes flagged work.

## 4. Art check (required, every run)

Right after the scope check, answer one question: does this sub-step need art assets (kit rules, "Art track")? Record the answer and the reason under "Art check" in the plan.

- **Where the line falls:** placeholder art made by a script with no judging by eye, such as gray boxes or test cubes, stays part of `/code`. Anything the owner would judge by looking at it goes through `/art`, within its limits: discrete assets with no behaviour. Look work on the whole scene stays in the build parts.
- **No:** say so in one line, and plan no assets.
- **Not sure:** ask the owner with a multiple-choice prompt (rule 9) before going on.
- **Yes:**
  - **The asset list:** if `docs/art/ASSET_LIST.md` doesn't exist yet, make it from `.agents/skills/art/asset-list-template.md`, and each new group file from `group-template.md` in the same folder, as `docs/art/assets/<group>.md`.
  - **The slice:** the sub-step's rows are the ones whose Sub-step column holds its ID. See what's there with the helper, `.agents/kit/tools/art-list.ps1 -Summary <id>`, and search with `-Find` before adding a row, so nothing is listed twice. Read rows only through the helper.
  - **Draft the missing rows** group by group, from `docs/DESIGN.md` and from what's already built (such as placeholder props or buildings in the levels), and show them as a numbered list per group. The owner replies in one line per group, such as "approve all but 4 and 9, add a milk can" (rule 9's one-line exception). Add the rows the owner approves as "suggested" with this sub-step's ID, and leave out the rest. Row names are plain descriptions; when rule 7 is on, never invented names or text.
  - **Scope table:** one line per group, not per row.
  - **Recipe check:** does `docs/art/RECIPE.md` have a section for every kind in the slice? A section marked Draft doesn't count. If one is missing, the plan either builds the missing sections in its build parts (the recipe and its scripts are Build-track work; the first build part makes the file from `.agents/skills/art/recipe-template.md` if there's none), or marks the sub-step as one that builds or tests the recipe (`/art`'s `rare-cases.md`, "Sub-steps that build the recipe").
  - **Art only or mixed:** art-only means the plan has no build parts; mixed means it has both. Art batches aren't build parts.
  - **Sessions:** the session order, with a rough count of `/art` sessions: the rows divided by "Art batch size" in AGENTS.md, rounded up. A mixed sub-step's default order is `/art` first, then `/code`, then `/review-fix-commit`, so the code is built and tested with the real assets; explain if it needs another order. A sub-step that builds the recipe puts its build parts first (`/code`, then `/review-fix-commit`), then `/art`. The last session in the order ticks the sub-step.

## 5. Systems

Decide where the work lives before any code exists, while moving it is still cheap. This goes under "Systems" in the plan. A project without `docs/ARCHITECTURE.md` skips this step: write "No architecture doc yet" there and leave the Files table's System column empty.

- **Each system the work adds:** draft its card in the format of `docs/ARCHITECTURE.md` section 5, and say where its code goes (folder, module, or plugin).
- **Each system the work changes:** write the changes to its card.
- **Rules and boundaries:** check the work against the big rules (section 2) and the boundaries (section 6). If it needs a new boundary or breaks a rule, that's an open question for the owner and a decision to log, never a quiet choice.
- **Warnings:** if the work belongs to no system, or spreads across many, say so plainly. It often means the work or the systems need another cut.
- **Every file in the Files table belongs to exactly one system.** Flag a file with none, or two.

This session writes only the plan. The cards reach `docs/ARCHITECTURE.md` when `/review-fix-commit` commits the work.

## 6. Write the plan

Save it to `docs/plans/<sub-step id>-<short-slug>.md`, following [plan-template.md](plan-template.md). Keep it short and in plain language.

- **Credits:** list every third-party asset, library, dataset, or piece of borrowed code under "Credits needed", with its license. A license that is not CC0, public domain, CC-BY, MIT, BSD, Apache-2.0, or zlib is a question for the owner.
- **Creative content (when rule 7 is on):** every piece of the content named under "Placeholder kinds" in AGENTS.md, such as names and user-facing text, is a placeholder of a kind listed there, such as `TODO-CONTENT` (kit rule 7).
- **Build parts:** size the build for `/code` sessions that stay short (kit rules, "Token use"). If the work is more than one session can build comfortably, split it into parts A, B, and so on, under "Build parts". A part is roughly what about 40 tool calls can build and test: as a guide, 2 to 4 new or heavily changed code files with their tests. Each part ends with the build passing, and with something the owner or the tests can check. Small sub-steps are one part.
- **Tests:** say how each build part will be tested: the automated tests to add or run, and the owner's checklist under "How the owner tests it". If the project has no test runner yet (the Tests check in AGENTS.md is `none` or still `TODO-DESIGN`), never skip this silently: say so in the plan, suggest a runner that fits the stack, and add an open question. Its options are setting the runner up in this sub-step (it then counts as IN, like other small helpers, and needs its `CREDITS.md` entry), or testing by hand for now.
- **Art** (when the art check says yes): fill in "Art check" and "Sessions". Under "Credits needed", list each tool in the art chain once, not per asset. An art-only plan writes "Art only" under Systems, Build parts, Files and Tests, and its "How the owner tests it" says the contact sheet is the test. Leave "Art notes" for `/art`.
- **Status:** set it to `Draft`.

## 7. Hand off to the owner

Tell the owner, in plain language (kit rule 8, at the "Explanation level"):

- What the plan does.
- The approach: how it will be built, the main tradeoffs, and the options passed over and why.
- The scope verdicts, and the art check's answer.
- The systems it adds or changes, and any boundary question or warning.
- Any choices the owner needs to make.
- How the owner will test the result.

Then ask the plan's open questions and for approval in one multiple-choice prompt (kit rule 9): one question per open question, with the plan's recommendation first, and a last question asking for approval of the plan. Record the answers in the plan under "The owner's answers (YYYY-MM-DD)" and apply them. On approval, set its status to `Approved (the owner, YYYY-MM-DD)`, and set its suggested asset list rows to "to make". `/plan-it` doesn't commit: the next session commits the plan (with art first, `/art` commits it with its rows). The next session is the first one in the plan's "Sessions": `/code <sub-step id>`, or `/art <sub-step id>` when art comes first.

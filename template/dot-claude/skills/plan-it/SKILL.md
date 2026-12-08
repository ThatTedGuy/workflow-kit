---
name: plan-it
description: Build track, session 1 of 3. Plans one roadmap sub-step, runs the v1 scope check, and saves the plan to docs/plans/. Writes no code.
argument-hint: "[sub-step id like 1.1.1, or a task description; blank = next open sub-step]"
disable-model-invocation: true
---

# /plan-it — plan one sub-step

This is the Plan session of the Build track (see RULES.md). It produces one plan file for the owner to approve. Do not write code, and do not commit.

Input: $ARGUMENTS

## 1. Pick the sub-step

- **Stage:** read the "Stage:" line in `docs/ROADMAP_STATUS.md`. In Pre-production there's no approved roadmap yet, so stop and say the next session is `/pre-pro` (RULES.md, "Stages"). The same goes in Post-production when no approved update has open sub-steps.
- **No input:** use the "Next sub-step" line at the top of `docs/ROADMAP_STATUS.md`.
- **A sub-step ID:** check that it is the next open sub-step. If it is not, tell the owner which one is next (rule 1) and stop unless the owner confirms.
- **A task description instead of an ID:** find the sub-step it belongs to. If it belongs to none, take it straight to the scope check in section 3, where it will most likely be flagged.
- **A plan for this sub-step already in `docs/plans/`:** read it and revise it instead of starting over.

## 2. Gather context

Read only what the plan needs (RULES.md, "Token use"): search for a heading, then read that range.

- In `docs/DESIGN.md`, read:
  - The sub-step itself.
  - Its step's "Done when" line and the phase gate.
  - The matching "Core systems design" section.
  - "Technical principles".
- Read the recent entries in `docs/DECISIONS.md`: the last 150 lines or so, plus any entry a search for the sub-step's ID or system finds. Older phases' entries may be in `docs/DECISIONS_PHASE_<n>.md`.
- In `docs/CODE_STANDARDS.md`, search for the sections the work needs, such as the patterns to use, the banned patterns, and naming. A project without it uses the code conventions in CLAUDE.md.
- In `docs/LESSONS.md`, if the project has it, search "Applies to" for the systems, folders, and kind of work this touches. The plan's Approach names each lesson that applies and how the plan follows it.
- In `docs/ARCHITECTURE.md`, if the project has it, read the systems index (section 4), then the cards (section 5) of the systems the work touches, the big rules (section 2), and the boundaries (section 6).
- Read the existing code the work will touch, and any tools the project already has, so the plan reuses them. Search the code for anything that already does part of the work, so the plan reuses it instead of adding a second version.
- Anything listed for `/plan-it` under "Project additions to the commands" in CLAUDE.md.

## 3. Scope check (required, before anything is written)

List every piece of work the plan would add, and give each one a verdict:

| Verdict | Meaning | Action |
| --- | --- | --- |
| IN | Covered by this sub-step, and by "v1 scope" or "Core systems design". Quote the line. | Keep |
| LATER | In v1, but part of a later sub-step. Name that sub-step. | Leave out; note it |
| OUT | In "Not in v1" or the After v1 parking lot. | Leave out; flag it |
| UNLISTED | Not in `DESIGN.md` at all. | Leave out; flag it; offer to add it to `docs/AFTER_V1.md` |

- Small helpers the sub-step needs to be built and tested, such as a unit test or a debug readout of a new value, count as IN. Say so in the table.
- Every IN item must serve at least one design pillar. Name the pillar.
- **Post-production:** the scope check uses the current update's "Scope" and "Not in this update" lines under "Updates after v1" in `DESIGN.md`, instead of "v1 scope" and "Not in v1". A parking lot idea not picked for this update is OUT (RULES.md, "Stages").
- **If anything is OUT or UNLISTED, or the whole request is: stop.** Show the owner the scope table, say plainly what you would leave out and why, and ask how to go on. Never save a plan that includes flagged work.

## 4. Systems

Decide where the work lives before any code exists, while moving it is still cheap. This goes under "Systems" in the plan. A project without `docs/ARCHITECTURE.md` skips this step: write "No architecture doc yet" there and leave the Files table's System column empty.

- **Each system the work adds:** draft its card in the format of `docs/ARCHITECTURE.md` section 5, and say where its code goes (folder, module, or plugin).
- **Each system the work changes:** write the changes to its card.
- **Rules and boundaries:** check the work against the big rules (section 2) and the boundaries (section 6). If it needs a new boundary or breaks a rule, that's an open question for the owner and a decision to log, never a quiet choice.
- **Warnings:** if the work belongs to no system, or spreads across many, say so plainly. It often means the work or the systems need another cut.
- **Every file in the Files table belongs to exactly one system.** Flag a file with none, or two.

This session writes only the plan. The cards reach `docs/ARCHITECTURE.md` when `/review-fix-commit` commits the work.

## 5. Write the plan

Save it to `docs/plans/<sub-step id>-<short-slug>.md`, following [plan-template.md](plan-template.md). Keep it short and in plain language.

- **Credits:** list every third-party asset, library, dataset, or piece of borrowed code under "Credits needed", with its license. A license that is not CC0, public domain, CC-BY, MIT, BSD, Apache-2.0, or zlib is a question for the owner.
- **Creative content (when rule 7 is on):** every piece of the content named under "Placeholder kinds" in CLAUDE.md, such as names and user-facing text, is a placeholder of a kind listed there, such as `TODO-CONTENT` (RULES.md rule 7).
- **Build parts:** size the build for `/code` sessions that stay short (RULES.md, "Token use"). If the work is more than one session can build comfortably, split it into parts A, B, and so on, under "Build parts". A part is roughly what about 40 tool calls can build and test: as a guide, 2 to 4 new or heavily changed code files with their tests. Each part ends with the build passing, and with something the owner or the tests can check. Small sub-steps are one part.
- **Tests:** say how each build part will be tested: the automated tests to add or run, and the owner's checklist under "How the owner tests it". If the project has no test runner yet (the Tests check in CLAUDE.md is `none` or still `TODO-DESIGN`), never skip this silently: say so in the plan, suggest a runner that fits the stack, and add an open question. Its options are setting the runner up in this sub-step (it then counts as IN, like other small helpers, and needs its `CREDITS.md` entry), or testing by hand for now.
- **Status:** set it to `Draft`.

## 6. Hand off to the owner

Tell the owner, in plain language (RULES.md rule 8, at the "Explanation level"):

- What the plan does.
- The approach: how it will be built, the main tradeoffs, and the options passed over and why.
- The scope verdicts.
- The systems it adds or changes, and any boundary question or warning.
- Any choices the owner needs to make.
- How the owner will test the result.

Then ask the plan's open questions and for approval in one multiple-choice prompt (RULES.md rule 9): one question per open question, with the plan's recommendation first, and a last question asking for approval of the plan. Record the answers in the plan under "The owner's answers (YYYY-MM-DD)" and apply them. On approval, set its status to `Approved (the owner, YYYY-MM-DD)`. The next session is `/code <sub-step id>`.

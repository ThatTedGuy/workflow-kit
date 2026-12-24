---
name: replan
description: Plan changes in Production and Post-production. One session from the owner's request to a commit - changes the roadmap or other parts of docs/DESIGN.md, or moves items between v1 and the parking lot, and keeps the status tracker, plans, asset list and decision log in step. Shows the impact first and changes nothing until the owner approves. Never changes code, tests or assets.
argument-hint: "[the change, e.g. 'split 2.3.1 in two' or 'park the crafting system'; blank = ask]"
disable-model-invocation: true
---

# /replan — change the plan

The lane for changing the plan once the roadmap is approved (kit rules, "Session types and commands"). It changes `docs/DESIGN.md` and every doc that depends on it, in one session from the owner's request to a commit, the way `/quick-fix` does for small code fixes. It changes only docs: never code, tests or assets.

Input: $ARGUMENTS

## 1. Check the request

- **Stage:** read the "Stage:" line in `docs/ROADMAP_STATUS.md`. In Pre-production the roadmap is still a draft, so stop and say changes go through `/pre-pro`.
- **Uncommitted work:** if `git status` shows uncommitted changes, stop. Ask the owner to commit them, or to finish the session that made them, first.
- **No input:** ask the owner what they want to change.

`/replan` can change:

- **The roadmap:** add, cut, edit, reorder, split or merge sub-steps, steps and phases, and edit "Done when" lines and phase gates.
- **The rest of `docs/DESIGN.md`:** v1 scope, "Not in v1", core systems design, and technical principles. Vision and design pillars too, but warn the owner first: every other section depends on them.
- **Scope:** items moving between v1 and the parking lot (`docs/AFTER_V1.md`). Only the owner moves them (rule 3), and this is where they do it.
- **Post-production:** the same, for the update being built under "Updates after v1". Planning a new update stays with `/pre-pro`.

It never:

- Writes or changes code, tests or assets.
- Unticks a finished sub-step, step or gate. When built work has to change, the rework is a new sub-step.
- Deletes a kept asset.
- Makes a change the owner hasn't approved in this session.

**Limits:**

- One change request per session. It can touch several items, but it has to be one coherent change. Anything else waits for its own `/replan` session.
- If the change can't be decided without research or a throwaway prototype, say so and stop. Once the owner decides, the research or prototype can become a sub-step through `/replan`.

## 2. Read only what the change touches

Follow the kit rules, "Token use".

- Search `docs/DESIGN.md` and `docs/ROADMAP_STATUS.md` for the affected headings and IDs, then read those ranges. Read the Vision and Design pillars too.
- List the plans in `docs/plans/` for those IDs, and read their Status lines and "Coding notes".
- If the project has an asset list, read the affected rows with `.agents/kit/tools/art-list.ps1`: `-Summary <id>` for a sub-step's rows, `-Find <text>` for others.
- Search the tech debt rows (kit rules, "Each fact in one home") and the "Open" lines in `docs/DESIGN.md` for the affected IDs.
- For a scope move, search `docs/AFTER_V1.md` and the parking lot in `DESIGN.md` for the item.
- To find the next unused IDs, also search `docs/DECISIONS.md` and the plan file names for IDs in the affected steps and phases: a cut ID is gone from the roadmap, but it's never reused.
- Anything listed for `/replan` under "Project additions to the commands" in AGENTS.md.

## 3. Show the impact before editing anything

Give the owner a short list:

- **`DESIGN.md`:** each change, as before and after lines, with the IDs new items will take (section 4).
- **Finished or started work it touches:** ticked items, and open sub-steps whose plans show build parts or art already done. Ticked items stay ticked; rework becomes a new sub-step.
- **Plans** that no longer match.
- **Asset list rows** that no longer match, and any ID on the "Art in progress" line that's affected.
- **Tech debt rows** that name a cut or renumbered sub-step, and the sub-step you suggest for each row whose own is cut.
- **"Open" lines** in the design doc that name a cut or renumbered sub-step, and the sub-step you suggest for each line whose own is cut.
- **Scope:** anything moving between v1 and After v1, and the design pillar each new item serves. A new item that serves no pillar goes to the parking lot (kit rules, "Also").
- **Next sub-step:** where the line will point after the change.
- **Playable builds:** whether the roadmap still reaches a playable build early, and every phase still ends with a build the owner can try (kit rules, "Playable early"). Flag it if the change breaks that.

Then ask for approval with a multiple-choice prompt (rule 9). Each choice the change needs gets its own question, with the recommended option first, and a last question approves the change. Change nothing until the owner approves. If the owner changes the request, show the impact again.

## 4. Make the change, only after the owner approves

**IDs.** Plan file names, decision log entries and commit messages name IDs, so IDs stay put:

- Never renumber a finished sub-step, step or phase, and never reuse a cut ID.
- A new item takes the next unused number in its step or phase, even when that puts IDs out of numeric order, such as 2.1.5 placed before 2.1.3.
- Open items keep their IDs when they move, with one exception: a step that moves to another phase. The Doc check works out a step's phase from its ID, so the step takes the next unused step number in its new phase, and each of its open sub-steps the matching new ID. Rename their plans to the new IDs (`git mv`), with a line in each naming the old ID, and change the Sub-step column of their asset list rows. Finished sub-steps don't move: they stay where they are, ticked.
- A step whose "Done when" line is ticked, and a phase whose gate is ticked, are finished. Their ticked lines aren't edited, and new work never goes into them: put it in an open step, or in a new step in an open phase.

**The docs:**

- **`docs/DESIGN.md`:** the approved edits. A change to the technical principles goes in their copy in `AGENTS.md` too.
- **`docs/ROADMAP_STATUS.md`:**
  - Mirror the roadmap as checkboxes, in the same order. Ticks on finished items stay.
  - Point the "Next sub-step" line at the first open sub-step that isn't on the "Art in progress" line.
  - On the "Art in progress" line, drop cut IDs and change moved ones to their new IDs. Remove the line if it's left empty.
  - Add a dated line under Notes: what changed, and that the decision log has the reasons.
- **Plans:** a plan for a cut or changed sub-step gets its Status line set to `Superseded (the owner, YYYY-MM-DD)`, plus one line on why. The file stays as history, and the next `/plan-it` writes a new plan. A plan for a sub-step that only moved stays as it is, apart from the renames above.
- **Asset list:** rows for a cut or changed sub-step that aren't made yet ("suggested" or "to make") go back to "suggested", or to "on hold", as the owner says. Rows already made keep their status: never delete a kept asset. A row whose sub-step was cut gets `-` in its Sub-step column, or the ID of the sub-step that takes it over, with a note naming the cut ID.
- **Tech debt rows:** a row that names a renumbered sub-step gets the new ID. One that names a cut sub-step gets the one the owner picked.
- **"Open" lines:** a line that names a renumbered sub-step gets the new ID, and the new phase if it names one. One that names a cut sub-step gets the one the owner picked, unless the approved edits remove the line.
- **Scope moves,** only the items the owner named:
  - Into v1: take its row out of `docs/AFTER_V1.md` and out of the parking lot in `DESIGN.md`, and add it to v1 scope, and to the roadmap if it needs work.
  - Out of v1: take it out of v1 scope and out of the roadmap (open items only), and add a row for it to `docs/AFTER_V1.md` and the parking lot in `DESIGN.md`.
  - Post-production: into the update, write the update's version in the row's Version column and add it to the update's Scope line. Out of the update, clear the Version column and take it out of the Scope line.
- **`docs/DECISIONS.md`:** one entry for the change (rule 4): what changed, why, the options passed over, and that the owner decided. List the IDs added, cut and renumbered.

## 5. Check and commit

- Run the Doc check from the "Checks" table in AGENTS.md, and fix what it reports in the files this session touched. Tell the owner about problems elsewhere, and leave them. If the asset list changed, also run `.agents/kit/tools/art-list.ps1 -Check`.
- Review your own diff (`git diff`): it does only what the owner approved, and changes no code, tests or assets.
- Stage by path: only the files this session changed. Never `git add -A` or `git add .`.
- Commit message subject: `replan: <what changed>`, then a line or two on why.
- Never push unless the owner asks.

## 6. Wrap up

Tell the owner, in plain language (rule 8): what changed, where "Next sub-step" points now, and what to read to check it. Then name the command to run next in a new session, usually `/plan-it`.

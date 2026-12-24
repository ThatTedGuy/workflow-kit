---
name: code
description: Build track and quality track. Builds an approved plan from docs/plans/, or the fixes in a report from docs/qa/. Does not commit.
argument-hint: "[sub-step id or QA report name; blank = newest approved plan]"
disable-model-invocation: true
---

# /code — build what was approved

This is the Code session (see the kit rules). It builds exactly what was approved and leaves the work uncommitted for `/review-fix-commit`.

Input: $ARGUMENTS

## 1. Load the work

- **Sub-step ID, or no input:** open the matching plan in `docs/plans/`, or the newest plan if there was no input. Its status must say `Approved`. If it says `Draft`, ask the owner to approve it first. If it says `Superseded`, `/replan` changed the sub-step: the next session is `/plan-it <sub-step id>`.
- **QA report name:** open the report in `docs/qa/`. Work through the findings owned by the agent, most severe first. Skip the "For the owner" items.
- **Plan and `docs/DESIGN.md` disagree:** stop and ask the owner.
- **An art-only plan** (its Build parts say "Art only"): there's nothing to build. Say the next session is `/art <sub-step id>` and stop. If the plan's "Sessions" puts `/art` before `/code` and its art isn't finished (`.agents/kit/tools/art-list.ps1 -Summary <id>`), say so and ask before going on.

**One part per session.** If the plan has "Build parts", build only the first part not yet marked done in "Coding notes", and name it when you start ("Part B of 3"). A QA report with many findings works the same way: fix a batch of about 40 tool calls' worth, most severe first. When a session picks up a build an earlier one left unfinished, say what's already done.

**Read only what the work needs** (kit rules, "Token use"). Read the plan, the lessons its Approach names (in `docs/LESSONS.md`), then the code the part touches. Don't read whole design docs; search them for the section you need.

## 2. Build only what was approved

- Build the work items marked IN, and nothing else.
- **Build to the system cards** under "Systems" in the plan: each piece of code goes where its card says. A new file that isn't in the plan's Files table gets a line in "Coding notes" naming its system. Code that would have to cross a boundary its card doesn't allow is added work: stop and ask, as below.
- **Something the plan missed:**
  - If it is small and clearly part of the same sub-step, build it and record it under "Coding notes".
  - If it is bigger, or belongs outside the sub-step, it is added work. Stop at the next point where the build passes, record what's done and what's left in "Coding notes", and ask the owner (rule 9): finish it now, make the rest a new sub-step (through `/replan`), accept it as it is (logged in `docs/DECISIONS.md`), or park it (in `docs/AFTER_V1.md`). Record the answer in "Coding notes". On "finish it now", carry on in this session.
  - If it is a new idea, it becomes a row in `docs/AFTER_V1.md`, not code.
  - **The plan can't be built as written,** and the fix needs a roadmap or design doc change: stop at the next point where the build passes, record what's done and what's left in "Coding notes", and suggest `/replan` in a new session.
  - **A missing art asset:** if the work needs an asset that isn't made yet, never make eye-judged art here. Stop at the next point where the build passes, add a suggested row for it to the asset list with this sub-step's ID if there isn't one (search with `.agents/kit/tools/art-list.ps1 -Find`; make the list from `.agents/skills/art/`'s templates if there's none), record what's left in "Coding notes", and ask (rule 9): carry on with a script-made placeholder (recommended when the code can be tested with one), or stop so the next session is `/art` for that row, then `/code` again. Offer stopping only if `docs/art/RECIPE.md` has a section (not marked Draft) for the row's kind; otherwise the other option is a plan revision with `/plan-it <sub-step id>` to add that section. On stop, set the row to "to make": the next session is `/art <sub-step id>`.
- **Credits first:** before adding any third-party asset, library, dataset, or borrowed code, add its `CREDITS.md` entry (rule 6).
- **Standards:** follow the technical principles in AGENTS.md and `docs/CODE_STANDARDS.md`; read it whole, it's short. A project without it follows the code conventions in AGENTS.md. When rule 7 is on, use placeholders of the kinds under "Placeholder kinds" in AGENTS.md, such as `TODO-CONTENT`, for the content it names.
- Anything listed for `/code` under "Project additions to the commands" in AGENTS.md.
- **Docs you must not touch here:**
  - Do not edit `docs/DESIGN.md`. Leave a QA finding about an "Open" line for `/review-fix-commit`.
  - Do not tick anything in `docs/ROADMAP_STATUS.md`; the review session does that.

## 3. Check the work

- Run the Tests and Build checks from the "Checks" table in AGENTS.md, including the tests the plan's "Tests" section lists.
- Run the License check from the same table and fix whatever it reports. If the table says `none`, compare the diff's new packages and files with `CREDITS.md` by hand.
- Run the Code check from the same table, and fix what it reports in the new work by splitting by job, never by squeezing lines. Problems it lists as older code stay for the review session. If the table has no Code check row, or says `none`, check the new work against the limits by hand.
- Try the result yourself as far as you can, for example by running it.

## 4. Record and hand off

- In the plan, fill in "Coding notes". For a QA report, fill in "Fixes made" instead. Cover:
  - What was built.
  - What changed from the plan, and why.
  - The test results.
  - Anything left undone.
- With build parts, mark the part done in "Coding notes", for example "Part A: done".
- Write each fact once, in its home (kit rules, "Each fact in one home").
- **The checkpoint carries on.** If a part or a batch of fixes takes far more than planned, past about 60 tool calls, pause at the next point where the build passes and update "Coding notes" with what's done and what's left. Then carry on, with no question to the owner, when what's left is what the plan or report listed. Ask only for added work (section 2). The next part still gets a fresh session.
- Make sure "How the owner tests it" matches what was actually built.
- Do not commit.

Tell the owner, in plain language:

- What changed.
- Exactly how to test it. If it uses a terminal, start with the `cd` into the repo folder (kit rule 8).
- Anything unfinished.

The next session is a fresh `/code <same input>` if parts or fixes are left, `/art <same input>` if this session stopped for a missing asset, otherwise the next one in the plan's "Sessions" (usually `/review-fix-commit <same input>`). Say which.

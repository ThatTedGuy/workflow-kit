---
name: qa-docreview
description: Quality track, the first session. Checks code and docs for drift from DESIGN.md, tests the build when the focus needs it, reviews the whole codebase's health at phase gates, and writes a findings report to docs/qa/. Changes no code. Run at every phase gate and whenever bugs or doc drift pile up.
argument-hint: "[focus, e.g. 'Phase 1 gate', 'code health' or 'login'; blank = everything built so far]"
disable-model-invocation: true
---

# /qa-docreview — find bugs and doc drift

This is the QA/DocReview session of the Quality track (see the kit rules). It finds problems and reports them. Do not change code or docs; the only file it writes is the report.

Input: $ARGUMENTS

## 1. Check the docs against each other

Run the Doc check from the "Checks" table in AGENTS.md. If it says `none`, check by hand:

- Every doc in the doc map in the kit rules and under "Project docs" in AGENTS.md exists.
- `ROADMAP_STATUS.md` lists the same steps, sub-steps, and phase gates as the roadmap in `DESIGN.md`, in the same order.
- Every step in `DESIGN.md` has a "Done when" line.
- No step or gate is ticked while work under it is open, and "Next sub-step" points at the first open one that isn't on the "Art in progress" line. Every sub-step on that line is open.
- The asset list, if the project has one, passes `.agents/kit/tools/art-list.ps1 -Check`.
- Every idea in `AFTER_V1.md` is also in the parking lot in `DESIGN.md`. List the missing ones for the owner.
- The count of each placeholder kind, such as `TODO-CONTENT`, by file (the doc check reports them).

Every problem and note goes in the report.

## 2. Doc-drift check: code against DESIGN.md

For everything built so far, or for the focus area, compare the code with `docs/DESIGN.md`. List every mismatch:

- **Core systems design:** check that each built system behaves as its spec says.
- **Technical principles and standards:** search for code that breaks any principle or code convention in AGENTS.md, or a rule in `docs/CODE_STANDARDS.md` (if the project has it), and for borrowed code with no credit. Check too that the doc still matches the code: a pattern it names whose example no longer exists, or a pattern the code uses everywhere that it doesn't name.
- **v1 scope:** any built feature that is in "Not in v1", or nowhere in `DESIGN.md`.
- **`ROADMAP_STATUS.md`:** every ticked sub-step exists and works.
- **Other docs:**
  - Tool docs match the tools.
  - `docs/DECISIONS.md` matches what the code does.
  - The doc map in the kit rules and the "Project docs" table in `AGENTS.md` are accurate.
- **Credits:** run the License check over the whole project, or compare every package and third-party file with `CREDITS.md` by hand.

For each mismatch, quote the `DESIGN.md` line and give the file and line in the code. Then say which side looks wrong:

- **The code:** the agent fixes it.
- **The design doc:** only the owner can change it. Recommend `/replan` for the change, except for an "Open" line the work has settled: `/review-fix-commit` settles that (section 5).

## 3. QA

- **Tests and build only when the focus needs them.** At a phase gate, or when the focus is whether the code works, run the Tests and Build checks from the "Checks" table in AGENTS.md, then run the project and try what it does, as far as you can. For any other focus, such as the workflow, the docs, or a hunt for a fault's cause, skip them. The report then gives the last passing run, when it was (from the newest "Review notes" or `git log`), and what has changed since.
- Anything listed for `/qa-docreview` under "Project additions to the commands" in AGENTS.md.
- Record every bug with steps to reproduce it.

## 4. Code health (at every phase gate, and when the focus is "code health")

The reviews in `/review-fix-commit` see one change at a time. Some problems only show across the whole codebase, such as systems that look separate but reach into each other's internals. This review looks for them. It's the expensive review, so it runs at gates and on request, never for other focuses.

**Mechanical pass first.** It's cheap, and it tells the reading where to look:

- The Code check from the "Checks" table in AGENTS.md, with `-All`. With no row, or `none`, note that and go on.
- The largest code files, and the longest functions the Code check found.
- The files changed most since the last gate (`git log` since the last gate report's date in `docs/qa/`, or since the project began at the first gate).
- Hotspots: files that are both large and often changed.
- Fix log areas in `docs/ARCHITECTURE.md` with three or more entries this phase.
- A dependency scan: the imports and includes between systems (by the repo map), plus anything listed for `/qa-docreview` under "Project additions to the commands", checked against the boundaries table in `docs/ARCHITECTURE.md` section 6.

**Independent review.** Hand the reading and judging to a fresh subagent (kit rules, "Subagents"), so it judges the code as it is, not as the plans meant it. Its brief holds only: `docs/ARCHITECTURE.md`, `docs/CODE_STANDARDS.md` (or the code conventions in AGENTS.md), the mechanical results, the paths of the hotspots and of the files on each edge between systems, the list below, and how to report (a finding per problem: where, what, why it matters, and a severity). Never the phase's plans or QA reports, or this session's notes. It reads the hotspots and the edges between systems, not the whole codebase. This session reads only its findings, so the cost is about what reading the code here would be, and this session stays short. Look for:

- **The Modular Mirage:** code reaching into another system's internals, shared state that several systems change, circular dependencies, and a "module" every other module needs.
- **Scattered functionality:** one feature's logic spread across many systems, or one idea built in several places.
- **God classes and files:** one that many systems call, that keeps growing, and that owns unrelated jobs.
- **Broken big rules and layers** (`docs/ARCHITECTURE.md` sections 2 and 6).
- **Duplication across systems.**
- **Architecture doc drift:** the repo map, systems index, and cards against the code.
- **Dead code and unused systems.**
- **Systems marked Working that have no tests.**

Check each finding the subagent returns against the file and line it names before it goes in the report, and drop any that don't hold. Code health findings have the type "code health", and the report's "Code health" section gets the verdict. A project without `docs/ARCHITECTURE.md` skips the boundary and drift checks, with a note.

**Tech debt rows** (kit rules, "Each fact in one home"). This session checks these itself, against `docs/ROADMAP_STATUS.md`. Report each row that isn't Fixed and names no open sub-step: its step is done or was cut, or it names none. The suggested fix is to do it now, or to name the open sub-step that will.

**Lessons, at a gate,** if the project has `docs/LESSONS.md`: search it for lessons whose "Stale when" has come true, lessons that didn't apply all phase, and lessons ready to become a standing rule in `docs/CODE_STANDARDS.md` or `docs/ARCHITECTURE.md`. List them under "Lessons" in the report, for the owner to approve. Also list lessons to merge if the file holds more than about 30.

**Blocking:** a phase gate can't pass while a blocker or major code health finding is open. The owner can accept one as tech debt, with a tech debt row naming the sub-step that settles it and an entry in `docs/DECISIONS.md`; then it stops blocking.

## 5. Phase gate (when the focus is a gate)

Mark each condition in the gate line PASS, FAIL, or "the owner verifies", with the evidence. Do the same for the "Done when" line of every step in the phase, and for the code health condition (section 4): PASS when no blocker or major code health finding is open, or each one is accepted as tech debt.

**Trying the build** (kit rules, "Playable early"). The report gives the owner a short checklist for the gate's "tried the build" condition, in the rule 8 style: how to run the build, what to try, and what they should see. The condition stays "the owner verifies" until the owner confirms they tried it, and the gate can't pass without it. That holds for a gate line that doesn't name the condition yet, from a roadmap drafted before the rule: add it to the report's gate table all the same, and note that `/replan` can add it to the gate line. Problems the owner reports while trying the build become findings, like any other.

**"Open" lines in the design doc** (kit rules, ""Open" lines in the design doc"). Check the ones in `docs/DESIGN.md` against `docs/ROADMAP_STATUS.md`. Report each one whose sub-step or phase is done, or whose sub-step was cut. The phase at this gate counts as done, but when a line names a sub-step too, the sub-step decides. Only count the lines that name no step. These findings don't block the gate. The suggested fix:

- **The owner's answer is in `docs/DECISIONS.md`:** the agent owns the finding, and `/review-fix-commit <report name>` settles the line.
- **It isn't:** the owner owns the finding: answer it, or name the open sub-step that will. `/review-fix-commit <report name>` then logs the answer and updates the line.

**Workflow review.** Look back at how the phase's work went, not the work itself. Search the phase's plans and QA reports (their "Coding notes", "Fixes made", and "Review notes"), the decision log, and `git log` for:

- Sessions that ran long: build parts that hit the checkpoint, or sub-steps that needed extra `/code` sessions.
- Plans that changed a lot while being built, and why.
- Problems `/review-fix-commit` or this QA kept finding, especially the same kind more than once.
- Steps the owner found confusing or slow, from the owner's notes or answers. Ask the owner for the usage numbers if they're useful.

Suggest at most three changes to the workflow (the session commands, the kit rules, `AGENTS.md`, or the templates), each with the evidence behind it. These are for the owner to approve, so they go under "For the owner", never straight into the files.

**Art,** for a project with an asset list. This session changes no rows: it only reports.

- **Contact sheets:** list the rows kept since the last gate with `.agents/kit/tools/art-list.ps1 -Status kept` (their Kept dates are after the last gate report's date). Build one sheet per group from their saved previews, with `.agents/kit/tools/contact-sheet.ps1`, into the scratch folder the recipe names (or `.art-scratch/`). Nothing is rendered again. A kept asset with no saved preview is a finding. When a row's kind has a benchmark (the Benchmark line in that kind's section of the recipe), put the benchmark's saved preview in the sheet's Benchmark column, as `/art` does, except on the benchmark's own row.
- **Consistency:** a subagent with its own context checks the sheets against the project's art QA list, if it has one, or else for one consistent look across the groups, and each asset against its kind's benchmark. Use the project's art reviewer in its "Asset previews" mode, if it has one. It sees only the sheets, the rows' names, kinds and references, each kind's benchmark preview, and the list. Each failure is a finding of type "art", owned by the agent: `/art <report name>` fixes it, not `/code`.
- **Sketches and on-hold rows** (`-Status sketch` and `-Status 'on hold'`) are listed, not failed, but put in front of the owner: at the top of the report under "Art waiting on the owner", and in the chat summary, each with a count and every row's name.

## 6. Write the report

Save it to `docs/qa/<YYYY-MM-DD>-<focus-slug>.md`, following [report-template.md](report-template.md). Give each finding:

- An ID: Q1, Q2, and so on.
- A type.
- A severity.
- An owner: the agent or the owner.

**Lessons.** This session changes no docs, so it proposes lessons in the report instead, under "Lessons", in the entry format of `docs/LESSONS.md`: one for each problem likely to come back, such as one fixed twice or found again by this review. The `/review-fix-commit` session that commits the report's fixes adds them. A project without `docs/LESSONS.md` skips this.

## 7. Hand off

Tell the owner, in plain language:

- The top findings.
- At a gate or a code health review, the code health verdict.
- At a gate with art: the count and names of sketch and on-hold rows, from "Art waiting on the owner".
- Anything blocking.
- The items only the owner can do: design doc changes (through `/replan`), creative content, hands-on testing, such as trying the build at a gate, and approvals.

Next, `/code <report name>` fixes the agent's items, then `/review-fix-commit` commits them. Art findings go to `/art <report name>`, which commits its own fixes. When the only fixes left are "Open" lines, go straight to `/review-fix-commit <report name>`.

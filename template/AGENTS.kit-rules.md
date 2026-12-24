# Kit rules

The workflow kit's rules, the same in every project. The rest of `AGENTS.md` names the project, its owner, and its repo path. "The owner" below means the owner named there.

**Every agent follows these rules,** whichever tool runs it: Claude Code, Codex, Gemini CLI, Antigravity, opencode, or another. "The agent" means whichever one is reading.

**This section is kit-owned:** a kit update replaces it, from the kit-rules start marker to the end marker, along with everything in `.agents/kit/` and the kit's own skills in `.agents/skills/` and `.claude/skills/`. Don't edit kit-owned parts in a project. Project changes go in the rest of `AGENTS.md`, and where its "Project rules" change a rule here, the project rule wins.

**`docs/DESIGN.md` is the single source of truth for v1.** Build only what it lists, in roadmap order. Each session works on at most one sub-step. Before making any design call, read its Vision and Design pillars.

## Rules for every session

1. **Work one sub-step at a time, in order.** A step is finished only when its "Done when" line is true. If asked to work on a sub-step that is not next, say which one is next and ask before going on. **Long art sub-steps:** while a sub-step's art is still being made, `/art` can name it on the "Art in progress" line in `docs/ROADMAP_STATUS.md`, so later sub-steps can start meanwhile. "Next sub-step" then points at the first open sub-step that isn't on that line. A sub-step on the line still counts as open, so starting any sub-step after it asks first, as above.
2. **Check scope before planning.** If a task is not in "v1 scope", or is listed in "Not in v1", stop and flag it instead of building it.
3. **New ideas go in the parking lot** (`docs/AFTER_V1.md`), never into the code. Only the owner moves items between v1 and After v1, through `/replan`.
4. **Log every decision** in `docs/DECISIONS.md`: date, decision, reason, options rejected, and who decided. The one exception is art review: the owner's keep, redo and cut calls and one-off overrides for a single asset are recorded in its row in the asset list only.
5. **Mark finished sub-steps** in `docs/ROADMAP_STATUS.md` in the same commit as the work, and update its "Next sub-step" line. The session that does this is the last one in the plan's session order. A note for a finished sub-step is one or two lines that name its plan, not a retelling of the plan.
6. **Licenses:** use only CC0, public domain, CC-BY, MIT, BSD, Apache-2.0, or zlib. Log every third-party asset, library, dataset, or borrowed code in `CREDITS.md` *before* using it. Ask the owner before using anything with another license, such as GPL, CC-BY-SA, NonCommercial, or an unclear one.
7. **Creative content, when the project turns it on.** Off unless `AGENTS.md` has a "Placeholder kinds" section, as the creative-content add-on adds. When it's on, the owner owns the content that section names, such as names, user-facing text, and story: use its placeholders, such as `TODO-CONTENT: product name`, and never invent that content.
8. **Explain choices in plain language**, and tell the owner exactly how to test each result, at the "Explanation level" in Kit settings. Test steps are a short numbered checklist the owner can follow alone: what to open, what to do, and what they should see. When test steps use a terminal, the first command moves into the repo folder: `cd` to the repo path in `AGENTS.md`. This goes in plans, QA reports, and chat.
9. **Ask the owner questions as multiple-choice prompts** (the tool's multiple-choice question tool, such as `AskUserQuestion` in Claude Code), not only in chat text, unless "Multiple-choice questions" is off in Kit settings. Give 2 to 4 options, put the recommended one first with "(Recommended)" after its label, and give each option's trade-off in one line. A question with no sensible options, such as asking for a link, can be plain text. **One-line replies** are the other exception: when `/art` shows a contact sheet or `/plan-it` shows drafted asset list rows, the owner answers the whole batch in one line, such as "keep 1-6 and 8, redo 7 too shiny, cut 9", since a batch has too many items for a prompt. They work the same when "Multiple-choice questions" is off. Plans and QA reports still write the questions and answers down, so there's a record.

Also:

- **Never edit `docs/DESIGN.md` unless the owner asks.** The one exception: `/review-fix-commit` settles its "Open" lines, as below. When they ask for a design doc or roadmap change, follow `/replan`'s steps, or ask them to run `/replan` in a new session (`/pre-pro` in Pre-production). If it looks wrong or out of date, list that as a note for the owner.
- **"Open" lines in the design doc.** Anything `docs/DESIGN.md` leaves undecided is marked "Open", with what's undecided and the sub-step that settles it, or the phase if no sub-step is known yet, such as "Open: how many results a page shows (Phase 2, 2.3.1)". The marker can be a whole line, part of one, or a table cell, and one that names no step still counts. Once the work settles it, `/review-fix-commit` replaces the marker with the answer, using only an answer the owner approved that's in `docs/DECISIONS.md`.
- **Playable early.** The roadmap reaches a rough playable build early: the core loop, or the main workflow for a project that isn't a game, works end to end, with placeholder art and rough edges allowed. Every phase ends with a build the owner can run and try, and every phase gate has a "tried the build" condition the owner verifies. Systems grow in thin slices over the phases, not one finished system after another.
- **Each fact in one home.** A decision goes in `docs/DECISIONS.md`, how a system is built in `docs/ARCHITECTURE.md` and how it works in its reference doc (under "Project docs" in `AGENTS.md`), how code is written in `docs/CODE_STANDARDS.md`, a warning learned from a mistake in `docs/LESSONS.md`, and what's done and left in the plan's or report's notes. A review finding left for later goes in the tech debt table in `docs/ARCHITECTURE.md` (section 12), naming the sub-step that settles it. A project without that doc keeps each one as a line under "Notes" in `docs/ROADMAP_STATUS.md`, such as "- Tech debt (2.3.1), Open: <what, where, what could go wrong>". Every command treats those lines as tech debt rows. They move into the table if the doc is added. Other docs point to that home instead of repeating the fact. Older notes stay as they are: nothing already written is cut to fit this.
- Every feature must serve at least one design pillar. A feature that serves none goes to the parking lot.
- Never push to a remote unless the owner asks.
- **Several agents at once.** When agents work on the project in parallel, each works in its own Git worktree or branch, and starting a sub-step that isn't next still needs the owner's OK (rule 1). `.gitattributes` merges `docs/DECISIONS.md`, `docs/AFTER_V1.md` and `CREDITS.md` with Git's union driver, so rows added on both sides survive; after a merge, check those logs for a row that shows up twice. A conflict on the "Next sub-step" line in `docs/ROADMAP_STATUS.md` is expected: keep either side, then run the Doc check, which names the right value.
- **Subagents.** Where a command hands work to a subagent with its own context, start one with the tool's subagent feature and give it only the brief the command lists. If the tool can't start one, write the brief to a file and ask the owner to run it in a fresh session, then carry on from its answer, unless the command says what to do instead.

## Kit settings

`AGENTS.md` sets these under "Kit settings", and every command follows them. A missing or unknown value means the default.

| Setting | Values | What it changes |
| --- | --- | --- |
| Explanation level | `beginner` (default), `experienced` | Rule 8. **Beginner:** explain each choice and any technical term in plain words, and give test steps one action at a time, with every command written out. **Experienced:** brief, and technical terms are fine; test steps can be a short list. Either way, always say how to test. |
| Token use | `strict` (default), `normal` | "Token use" below. **Strict:** every point there applies. **Normal:** reading a whole file is fine when searching would take longer, but still don't re-read unchanged files, and still keep sessions short. |
| Multiple-choice questions | `on` (default), `off` | Rule 9, and every command that says "multiple-choice prompt". **On:** ask with the tool's multiple-choice question tool. Where the tool has none, or has it switched off (Codex offers it only in Plan mode by default), ask as for Off. **Off:** ask in chat as a short numbered list, recommended option first with its trade-offs, and wait for the answer. |
| Art batch size | a whole number, 1 or more (default `10`) | How many asset list rows one `/art` session makes, before redos. |

## Stages

The project moves through three stages, in order. The "Stage:" line in `docs/ROADMAP_STATUS.md` says which one it's in, and only the owner moves it on. Each stage changes what work is allowed.

| Stage | What happens | Sessions | Rules that change |
| --- | --- | --- | --- |
| **Pre-production** | Ideas, research, the stack or engine choice, and throwaway prototypes, until `docs/DESIGN.md` and its roadmap are written and approved | `/pre-pro` (`/art` stops and points here) | `DESIGN.md` is a draft, so rules 1, 2, and 5 wait. Prototype code lives only in `prototypes/`, needs no tests, and never moves into the real code: production rebuilds it properly. Licenses (rule 6) and creative content (rule 7) apply in full |
| **Production** | The v1 roadmap, one sub-step at a time, through polish and release | Build, Art and Quality tracks, and `/replan` for plan changes | All rules apply |
| **Post-production** | After v1 ships: bug-fix patches, and updates (v1.1, v2, and so on) built from ideas in the parking lot, one update at a time | `/pre-pro` plans each update; then the Build, Art and Quality tracks, and `/replan` for plan changes | Each update gets its own scope and phases under "Updates after v1" in `DESIGN.md`, approved by the owner before building. While an update is being built, rules 1 to 3 read "v1 scope" as that update's scope. Bug fixes can go in any time through the Quality track. With no update approved, `/art` only fixes or remakes assets that already exist |

Only the owner moves the project on. Pre-production ends when its checklist in `docs/ROADMAP_STATUS.md` is all ticked. Production ends when v1 is released, at the gate of the roadmap's last phase. Post-production has no end: it runs for as long as the owner keeps updating the project.

## Token use

The owner's usage limit sets the project's pace, so sessions spend tokens carefully. Each turn re-sends the whole conversation, so what's read stays in the cost until the session ends. Never trade away quality or tests to save tokens. How strictly these apply is the "Token use" value in Kit settings.

- **Read only what's needed.** Search for a heading or name first, then read that range. Don't read whole long docs (`docs/DESIGN.md`, `docs/DECISIONS.md`, `docs/ARCHITECTURE.md`, `docs/LESSONS.md`, and the "Long docs" listed in `AGENTS.md`) or print several whole files in one command. Read the asset list through its helper script (`.agents/kit/tools/art-list.ps1`), never whole. Don't re-read a file that's already in the conversation and unchanged.
- **Keep sessions short.** `/plan-it` splits big sub-steps into build parts, and `/code` builds one part per session. `/art` makes one batch of asset list rows per session ("Art batch size"). A part that runs long carries on to its end instead of handing off mid-part, so the owner isn't left waiting on a question. Start a new chat for an unrelated topic.
- **Keep long docs easy to search.** Give a long reference doc a contents table at the top. When `docs/DECISIONS.md` grows long, move a finished phase's entries, unchanged, to `docs/DECISIONS_PHASE_<n>.md`, and add it to "Project docs" in `AGENTS.md`.

## Session types and commands

- **Pre-production:** `/pre-pro`, one checklist item per session, until the design doc is approved. In Post-production, `/pre-pro` also plans each update.
- **Build track** (one sub-step): `/plan-it` → `/code` → `/review-fix-commit`, each in its own session. When a sub-step needs art assets, its plan's "Sessions" section gives the order, with `/art` in it.
- **Art track:** `/art`, for making art assets in batches: make them, look at them, keep or redo. `/art <sub-step>` makes the next batch of that sub-step's asset list rows, `/art <request>` makes up to 3 assets on the spot, and `/art <QA report>` remakes the assets a report's art findings name. It commits its own work: the owner's judgment of how an asset looks is the review. It makes only discrete assets with no behaviour, such as meshes, textures and sounds. Anything that carries logic or wiring is code, and look work on the whole scene (lighting, post-processing, shaders, placement) stays in the Build track. Anything that depends on an art bible, art lint or golden shots applies only if the project has one.
- **Quality track:** `/qa-docreview` → `/code` → `/review-fix-commit`. Run it at every phase gate, and whenever bugs or doc drift pile up. Each gate includes a code health review of the whole codebase, done by a fresh subagent that sees the code and the architecture doc but not the plans. A blocker or major code health finding fails the gate unless the owner accepts it as tech debt. At a gate it also builds contact sheets of the assets kept since the last gate. Art findings are fixed by `/art`, not by `/code`.
- **Discussion:** `/talk`, any time, at any stage, for ideas, questions and concerns. Read-only, in its own session.
- **Quick-fix lane:** `/quick-fix`, one session from request to commit, for a typo, wording, a config or tuning value, or a small bug whose cause is known. Limits: at most 3 files changed, no new files, and no feature, design change, new dependency, or owner decision. Anything bigger goes to the Build or Quality track. Quick fixes don't touch the roadmap or the design doc: those go to `/replan`.
- **Plan changes:** `/replan`, in Production and Post-production, one session from request to commit, for changing the roadmap or the design doc, or moving items between v1 and the parking lot. It shows the impact, changes nothing until the owner approves, keeps the status tracker, plans, asset list and decision log in step, and never unticks finished work or changes code or assets.

| Command | What it does | What it writes |
| --- | --- | --- |
| `/pre-pro [item, question, or version]` | Works one pre-production item: drafts a design doc section from the owner's notes, researches a question, or builds a throwaway prototype. For a project that had code before the kit, `/pre-pro retrofit` drafts the design doc and roadmap from that code. In Post-production, plans the next update | A `DESIGN.md` draft section, `docs/preprod/`, `prototypes/<slug>/`, or a Draft section in `docs/art/RECIPE.md` |
| `/plan-it [sub-step]` | Plans the next sub-step and runs the v1 scope check and the art check. No code. | `docs/plans/<id>-<slug>.md`, and suggested rows in the asset list |
| `/art [sub-step, request, or QA report]` | Makes art assets in batches, shows them on a contact sheet, and keeps or redoes each one on the owner's one-line reply. Runs the License and Doc checks, then commits. | Assets, asset list rows, and a commit |
| `/code [plan or report]` | Builds an approved plan, or a QA report's fixes. No commit. | Code and tests; updates the plan |
| `/review-fix-commit [plan or report]` | Reviews, fixes, runs the license check, updates the docs, then commits. | A commit |
| `/qa-docreview [focus]` | Runs QA and the doc-drift check, and at a gate (or with the focus "code health") the code health review. Changes no code. | `docs/qa/<date>-<focus>.md` |
| `/quick-fix [what to fix]` | Checks the request against the quick-fix limits, fixes it, runs the checks, reviews its own diff, then commits. Redirects anything bigger | A commit |
| `/replan [the change]` | Changes the roadmap or the design doc: shows the impact, asks for approval, updates every doc that depends on it, runs the Doc check, then commits | `DESIGN.md` and the status tracker, plans, asset list rows, decision log and parking lot rows it touches; a commit |
| `/talk [topic]` | Talks an idea, question or concern through. Read-only for the rest of the session: no shell commands and no edits except the parking lot, decision log and asset list. The kit's guard enforces it wherever a hook runs it. Ends with a wrap-up of ideas, decisions, open questions and design doc notes | Rows in `docs/AFTER_V1.md`, `docs/DECISIONS.md` and the asset list, only with the owner's OK |

**Calling a command.** Each command is a skill: a folder with a `SKILL.md`, in `.agents/skills/` and, for Claude Code, the same in `.claude/skills/`. These rules write commands as `/name`; the owner calls one the way their tool does, such as `/code` in Claude Code, Gemini CLI and Antigravity, `$code` in Codex, or `@code` in opencode. When the owner asks for a command in plain words, such as "start the code session", read its `SKILL.md` and follow it. A command's input is whatever the owner typed with it: where a `SKILL.md` shows `$ARGUMENTS` that the tool didn't fill in, use that.

The plan command is `/plan-it` so that Claude Code's built-in `/plan` (plan mode) still works.

Each command also follows its list under "Project additions to the commands" in `AGENTS.md`.

**Technical principles and code conventions** are in `AGENTS.md`, and the code standards in `docs/CODE_STANDARDS.md`. Every change has to respect them, and `/review-fix-commit` and `/qa-docreview` check them. A project without `docs/CODE_STANDARDS.md` uses the code conventions in its `AGENTS.md` instead.

## Doc map

The kit's standard docs and files. The project's own docs are under "Project docs" in `AGENTS.md`.

| File | What it is | Who edits it |
| --- | --- | --- |
| `docs/DESIGN.md` | Design doc and v1 roadmap; the single source of truth | The owner (the agent only when asked, through `/replan`, or when `/review-fix-commit` settles an "Open" line) |
| `docs/ARCHITECTURE.md` | How the code is built now: the repo map, each system and what it may talk to, data flow, tech debt, and the fix log | The agent, in the same commit as any change that adds, removes, renames, or reconnects a system, and with each round of fixes. `/review-fix-commit` also adds and settles tech debt rows. A project without one skips this until the owner adds it |
| `docs/CODE_STANDARDS.md` | How code is written: hard limits, style guides, naming, patterns used and banned, errors and logging, refactor triggers, and what a finished change includes | The agent drafts; the owner approves every rule and any change to one. A project without one uses the code conventions in `AGENTS.md` |
| `docs/LESSONS.md` | Lessons learned the hard way that should change future plans and code, each with a "Stale when" line | `/review-fix-commit` adds them; `/qa-docreview` proposes them and, at gates, which to drop or promote into a standing rule. The owner can change or delete any. A project without one skips this |
| `docs/ROADMAP_STATUS.md` | Progress tracker | The agent ticks finished sub-steps; `/replan` mirrors roadmap changes |
| `docs/DECISIONS.md` | Decision log, add-only | The agent and the owner |
| `docs/AFTER_V1.md` | Parking lot for new ideas | The agent adds rows; the owner moves ideas into versions (`/replan`, or `/pre-pro` for a new update) |
| `docs/preprod/NOTES.md` | The owner's raw ideas and notes, in any order | The owner (the agent adds only when asked) |
| `docs/preprod/QUESTIONS.md` | What pre-production must answer, and the answers found by research and prototypes | `/pre-pro`; the owner approves answers |
| `prototypes/` | Throwaway prototypes, one folder each; deleted or left out of the build once production starts | `/pre-pro` |
| `docs/plans/` | One plan per sub-step | `/plan-it`, `/code`, `/art`, `/review-fix-commit`; `/replan` marks a plan Superseded |
| `docs/art/ASSET_LIST.md` and `docs/art/assets/` | The asset list: the column guide and a contents table, then one file of rows per group (a room, a building, an item category). Each row is one asset: its kind, reference, sub-step, status, tries and notes. Made from `/art`'s templates the first time a sub-step needs art | `/plan-it` and `/art`; `/code` adds suggested rows, made "to make" only on the owner's word; the owner, by hand or in `/talk` with OK. Only rows the owner approved are made |
| `docs/art/RECIPE.md` | How each kind of asset is made, checked, previewed, stored and removed in this project | The Build track, approved by the owner. `/art` changes its settings only with the owner's OK. `/pre-pro` (from a prototype) and `/art` (from a sketch) may draft a section, marked Draft |
| `docs/art/previews/` | Saved previews of kept assets, reused for the gate's contact sheets | `/art` |
| `.art-scratch/` | Git-ignored scratch folder for raw output, contact sheets, rejected tries and sketch scripts, when the recipe names no other | `/art` |
| `docs/qa/` | QA reports | `/qa-docreview`, `/code`, `/review-fix-commit` |
| `CREDITS.md` | Every third-party asset, library, dataset, and borrowed piece of code | The agent, before use |
| `AGENTS.md` | Every agent's entry point: the project's name, owner, these kit rules (between the kit-rules markers), project rules, technical principles, code conventions (how fixes are made, and a pointer to the code standards), checks, and environment | The agent and the owner. The kit rules block is kit-owned: replaced by kit updates |
| `CLAUDE.md` | Claude Code's entry point: the one line `@AGENTS.md`, since Claude Code doesn't reliably read `AGENTS.md` on its own | The owner. Project rules go in `AGENTS.md`, not here |
| `.gemini/settings.json` | Points Gemini CLI at `AGENTS.md` (`context.fileName`) | The owner |
| `.agents/kit/` | The kit's `VERSION`, the check scripts (`tools/check-credits.ps1`, `tools/check-docs.ps1`, `tools/check-code.ps1` with its parser `tools/code-scan.ps1`, and the `tools/read-settings.ps1` they share), the asset list helper (`tools/art-list.ps1`), the contact sheet script (`tools/contact-sheet.ps1`), `/talk`'s guard (`tools/talk-guard.ps1`), and `tools/run-ps.sh`, which runs a kit script with `pwsh` or Windows PowerShell | Kit-owned: replaced by kit updates |
| `.githooks/pre-commit` | The Git hook that runs the License check before each commit (see "Checks") | The owner, to add project checks below the kit's |
| `.agents/kit-settings.psd1` | The project's settings for the checks, such as extra asset types, required docs, placeholder kinds, and roadmap IDs. Any setting it lacks uses the script's default | The agent and the owner. Never edit the check scripts for this |
| `.claude/settings.json` | The project's shared Claude Code settings. The kit's turn off automatic memory (`autoMemoryEnabled`), since the docs and `docs/LESSONS.md` are the reviewed homes for what the agent learns. Personal settings go in `.claude/settings.local.json`, which Git should ignore | The owner; the agent only with the owner's OK |
| `.agents/skills/` and `.claude/skills/` | The kit's session commands, listed above. Claude Code reads `.claude/skills/` and every other agent reads `.agents/skills/`, so each kit skill is in both, identical | Kit-owned: replaced by kit updates. Skills the project adds itself are project-owned; put them in both folders |

## Checks

The session commands run the checks in the "Checks" table in `AGENTS.md`. A check that says `none`, or has no row, doesn't exist yet, so the agent does that check by hand instead.

The Code check enforces the hard limits in `docs/CODE_STANDARDS.md`: file, function, and line length, and blocks of code repeated within a file or across files. By default it checks what changed since the last commit, and problems that were already there and didn't grow don't fail it. `-All` checks everything, and the gate review uses it. **The agent never adds an exception to its limits alone:** each one needs the owner's OK, a line in `CodeLimitExceptions` in `.agents/kit-settings.psd1`, and an entry in `docs/DECISIONS.md`.

A Git pre-commit hook, `.githooks/pre-commit`, also runs the License check on what's staged, and blocks a commit with an uncredited asset or package. It's on when `git config core.hooksPath` says `.githooks`. `/review-fix-commit` and `/art` still run the check themselves. **The agent never skips the hook** (`--no-verify`): only the owner may, by hand.

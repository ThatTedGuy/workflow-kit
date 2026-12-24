# {{PROJECT_NAME}} — Architecture

How the code is built right now: its systems, what each one may talk to, and where its data lives. `docs/DESIGN.md` says what the code should do; this doc says what is. The agent keeps it current: any change that adds, removes, renames, or reconnects a system updates this doc in the same commit. {{OWNER}} settles the stack and the big rules in pre-production.

## Contents

1. At a glance
2. Big rules
3. Repo map
4. Systems index
5. System cards
6. Boundaries and layers
7. Data flow
8. Data files
9. Execution order and timing
10. Performance hot spots
11. Packages
12. Tech debt
13. Fix log
14. Keep it true

## 1. At a glance

- **What the codebase is:** TODO-DESIGN: two or three sentences: the stack (language, engine or framework, platform) and the overall shape
- **Main parts and how they connect:** TODO-DESIGN: a text diagram, for example:

```
[Input / requests] → [Core logic] → [Output: screen, files, responses]
         ↓                ↑
    [Storage]       [Config and data files]
```

## 2. Big rules

Three to five rules that must never break. Each one should be checkable by reading the code.

1. TODO-DESIGN: rule, for example "Core logic never calls the UI or the network layer"
2. TODO-DESIGN: rule, for example "Tuning values come from config or data files, not numbers typed into code"
3. TODO-DESIGN: rule, for example "Only the storage system reads or writes files on disk"

## 3. Repo map

One row per top folder. Rows are added as folders are created.

| Folder | What lives here | Owner system | The agent may edit? |
| --- | --- | --- | --- |
| `docs/` | Project docs | None | Yes |

"The agent may edit?" is Yes, Ask first, or Never. Generated output, vendored code, and third-party packages are usually Never.

## 4. Systems index

One row per built system. A system is planned in its sub-step's plan, under "Systems": `/plan-it` drafts its card there, and `/review-fix-commit` adds the row and card here in the same commit as the code, matched to what was built. Rows are updated as systems change.

| System | Folder or main files | Job (one line) | Depends on | Status | Card |
| --- | --- | --- | --- | --- | --- |

Status words:

| Status | Meaning |
| --- | --- |
| Working | Built, tested, and stable |
| Fragile | Works, but breaks easily or has no tests |
| Rework | Needs rebuilding; see section 12 |

## 5. System cards

One card per built system. Each card is drafted in the plan that first builds the system, approved with it, and lands here when that work is committed. This doc always describes the code as it is. Keep each card to one screen. If a system needs more, give it its own doc and link it from the card.

Copy this card for each system:

```
### <System name>

- Job:
- Not its job (common mix-ups):
- Entry points and key files:
- What other systems may call (its public surface):
- Events or messages it sends and listens for:
- Data it owns (only this system writes it):
- Rules that must stay true:
- Known problems:
- How it's tested (test files, debug tools):
- Design: docs/DESIGN.md, "Core systems design", <subsection>
- Status / last reviewed: <status> / YYYY-MM-DD
```

## 6. Boundaries and layers

Layers from top to bottom. A layer may use the layers below it, never the ones above.

1. TODO-DESIGN: top layer, for example UI, command-line interface, or public API
2. TODO-DESIGN: layer, for example application or feature logic
3. TODO-DESIGN: layer, for example domain rules or simulation
4. TODO-DESIGN: bottom layer, for example storage, utilities, and data loading

| From | May use | Must never use | Why |
| --- | --- | --- | --- |
| TODO-DESIGN: layer or system | TODO-DESIGN | TODO-DESIGN | TODO-DESIGN: for example "so the UI can be replaced without touching the rules" |

- **How the rules are enforced:** TODO-DESIGN: for example module or assembly references, a lint rule, an import check in the tests, or review only

## 7. Data flow

Filled in as the systems that own each path are built.

- **Startup:** what loads first, and what waits on what
- **Main loop or request path:** how one unit of work moves through the systems (a frame, a request, a command, a job)
- **Save or write path:** what gets gathered, in what order, and where it's written
- **Load or read path:** including old file or schema versions
- **Shutdown or scene change:** what's kept, what's rebuilt, what's flushed
- **Outside programs and services:** what exchanges data with this code, and how (files, HTTP, a socket, a shared database)

Main events or messages, one row each:

| Event or message | Sent by | Heard by | Carries |
| --- | --- | --- | --- |

## 8. Data files

One row per kind of data file. Rows are added when the first file of that kind is created.

| Data | Format | Location | Hand-written or generated | Written by | Read by | Format check |
| --- | --- | --- | --- | --- | --- | --- |

For example: item definitions, YAML, `data/items/`, hand-written, {{OWNER}} or the agent, the inventory system, a schema check in the tests. Or: user settings, JSON, the user's app data folder, generated, the settings system, every system at startup, a version field checked on load.

## 9. Execution order and timing

What runs when, and on which thread. Filled in as systems are built.

- **Update order:** which systems run in which order each cycle. For a game, the frame order (input, simulation, then rendering) and any fixed tick rate. For a server, the middleware and handler order. For a tool, the pipeline stages.
- **Threads, workers, and async jobs:** what runs off the main thread, and what it may touch
- **Determinism:** what must give the same result from the same input or seed
- **Time rules:** pause, speed up, timeouts, retries, scheduled jobs

## 10. Performance hot spots

The parts that cost the most time or memory. Targets live in the project's performance doc if it has one (for example `docs/PERFORMANCE.md`); this table records what each part costs today. Rows are added when something is measured.

| System or feature | What's expensive | Current cost | How measured |
| --- | --- | --- | --- |

## 11. Packages

What each third-party package or library is used for. Licenses and credits live in `CREDITS.md`. Rows are added when a package is added.

| Package | Used for | Used by system | Cost to replace (Low, Medium, High) |
| --- | --- | --- | --- |

## 12. Tech debt

Known shortcuts, weak spots, and risks in the code. Rows are added when one is found, and closed when it's fixed. The Plan column names the sub-step that settles the row, such as 2.3.1, and what it will do: `/plan-it` searches this table for its sub-step's ID, and a row that names no open sub-step is reported at the phase gate. Open questions for {{OWNER}} go in `docs/preprod/QUESTIONS.md`, not here.

| Item | Where | What could go wrong | Plan | Status (Open, Planned, Fixed) |
| --- | --- | --- | --- | --- |

## 13. Fix log

Fixes to the code, one entry per round of fixes (one commit each), newest first, so a new fix can replace an earlier one instead of stacking on it ("No piled fixes" under "Code conventions" in `AGENTS.md`). Before fixing anything, read the entries for the same area.

| Date | Area (system, file) | What changed | Why (the cause) | Replaces or removes | Commit |
| --- | --- | --- | --- | --- | --- |

Changes to structure (new, renamed, or reconnected systems) aren't logged here. They show in git history, and the reasons go in `docs/DECISIONS.md`.

## 14. Keep it true

Before a commit that changes structure, check:

- [ ] Every big rule in section 2 still holds.
- [ ] The layer rules in section 6 still hold.
- [ ] Each system touched still has one clear job (section 5).
- [ ] Sections 3 to 9 match the code, including new or removed systems, files, and events.
- [ ] A fix round has its fix log entry (section 13).
- [ ] A change to a big rule or a layer is logged in `docs/DECISIONS.md` with {{OWNER}}'s OK.

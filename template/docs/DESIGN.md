# {{PROJECT_NAME}} — Design

The single source of truth for v1. The session commands look for the sections below by these names, so keep the headings. Anything left undecided is marked "Open", with what's undecided and the sub-step that settles it, or the phase if no sub-step is known yet. `/review-fix-commit` replaces the marker with {{OWNER}}'s answer once the work settles it.

**Status:** Draft (pre-production). TODO-DESIGN: when {{OWNER}} approves it, write "Approved ({{OWNER}}, YYYY-MM-DD)".

## Vision

TODO-DESIGN: Two or three sentences: what this is and who it's for.

## Design pillars

Every feature must serve at least one.

1. TODO-DESIGN: **pillar name:** one line
2. TODO-DESIGN: **pillar name:** one line

## v1 scope

TODO-DESIGN: What v1 includes. Be specific: /plan-it quotes these lines to mark work IN.

## Not in v1

TODO-DESIGN: What v1 leaves out on purpose. /plan-it flags work that lands here as OUT.

## Core systems design

One subsection per system, saying how it should behave. `/qa-docreview` checks the code against these.

### TODO-DESIGN: System name

TODO-DESIGN: How it works.

## Technical principles

TODO-DESIGN: The same list as in AGENTS.md.

## Roadmap

Phases hold steps, and steps hold sub-steps. Each sub-step starts with `/plan-it`, and its plan gives the sessions that follow: `/code` → `/review-fix-commit`, with `/art` added when it needs art assets. Each step has a "Done when" line, and each phase ends with a gate.

This roadmap is the Production stage (kit rules, "Stages"). Pre-production isn't in it, since it's what writes the roadmap. Work after release goes under "Updates after v1".

**Playable early.** The roadmap reaches a rough playable build early, and every phase ends with a build {{OWNER}} can run and try. Playable means the core loop works end to end, or for a project that isn't a game, the main workflow. Placeholder art and rough edges are fine. Systems grow in thin slices over the phases, instead of being finished one after another. The usual order, adjusted to fit the project:

1. Foundations, such as folders, tests, and the build, ending with something {{OWNER}} can run by the end of Phase 1.
2. A rough playable build, by the end of Phase 2 at the latest.
3. A first polish pass on what's there.
4. The more detailed work, phase by phase.
5. Polish again, bug fixing, and the v1 release.

Every phase gate includes a "tried the build" condition marked "({{OWNER}} verifies)", which says what to try.

### Phase 1 — TODO-DESIGN: name

#### Step 1.1 — TODO-DESIGN: name

- 1.1.1 TODO-DESIGN: sub-step
- 1.1.2 TODO-DESIGN: sub-step

Done when: TODO-DESIGN: a statement someone can check

#### Step 1.2 — TODO-DESIGN: name

- 1.2.1 TODO-DESIGN: sub-step

Done when: TODO-DESIGN: a statement someone can check

**Phase 1 gate:** TODO-DESIGN: conditions that must all be true before Phase 2 starts

## Updates after v1

The Post-production stage. Empty until v1 ships. `/pre-pro` adds one subsection per update, planned from the parking lot ideas {{OWNER}} picked for it, and {{OWNER}} approves it before building starts. Phase numbers carry on from the last one before, so sub-step IDs never clash: if v1 ends at Phase 9, v1.1 starts at Phase 10.

### v1.1 — TODO-DESIGN: name

**Status:** Draft. TODO-DESIGN: when {{OWNER}} approves it, write "Approved ({{OWNER}}, YYYY-MM-DD)".

**Scope:** TODO-DESIGN: the parking lot ideas picked for this update, and how each should work. /plan-it quotes these lines to mark work IN.

**Not in this update:** TODO-DESIGN: what's left for later.

**Phases:** TODO-DESIGN: laid out like the v1 roadmap: phases, steps, sub-steps, "Done when" lines, and gates. The last phase releases the update.

## Parking lot

{{OWNER}}'s reviewed copy of the ideas in `docs/AFTER_V1.md`.

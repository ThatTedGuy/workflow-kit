# QA report — <focus> — <YYYY-MM-DD>

**Status:** Open
**Reviewed:** <what was checked>
**Commit:** <commit hash>

## Summary

Two or three plain sentences on overall health, and anything blocking.

## Doc check output

<the problems and notes from the doc check>

## Tests and build

<the results; or, when the focus skips them: "Not run", the last passing run and its date, and what has changed since>

## Code health

Only at a gate, or when the focus is "code health" (`/qa-docreview` section 4).

- **Verdict:** Pass, or Needs work (a blocker or major code health finding is open and not accepted as tech debt).
- **Mechanical pass:** the Code check result with `-All`, the largest files and functions, the hotspots, fix log areas with three or more entries, and boundary breaks the dependency scan found, each in a line or two.
- **Independent review:** what the subagent read, how many findings it returned, and how many held up when checked. The findings themselves go in the table below.

## Findings

| ID | Type | Severity | Where | What is wrong | Suggested fix | Owner |
| --- | --- | --- | --- | --- | --- | --- |

- Type: bug, drift, doc gap, scope, license, performance, or code health.
- Severity: blocker, major, or minor.
- Owner: Claude or the owner.

## Lessons

Proposed lessons, in the entry format of `docs/LESSONS.md`, for `/review-fix-commit` to add. At a gate, also the lessons to drop or promote into a standing rule, each with the reason. Write "None" if there are none.

## Phase gate

Only for gate reviews.

| Gate condition | Result | Evidence |
| --- | --- | --- |
| Code health: no blocker or major code health finding open, or each accepted as tech debt | | |

## Workflow review

Only for gate reviews. How the phase's work went, and up to three suggested changes to the workflow (`/qa-docreview` section 5).

| What happened | Evidence | Suggested change |
| --- | --- | --- |

The owner approves or turns down each one under "For the owner". If the project came from the workflow starter kit, note which approved changes are worth copying back into it.

## For the owner

Items only the owner can do: changes to the design doc, creative content, hands-on testing, and approvals.

---

## Fixes made

Filled in by `/code`.

## Review notes

Filled in by `/review-fix-commit`.

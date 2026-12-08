# {{PROJECT_NAME}} — Lessons

Things learned the hard way that should change future plans and code. Each lesson is a warning from a mistake, short enough to act on, with a line saying when it stops being true. {{OWNER}} can read, change, or delete any of them.

## How this differs from the other docs

- The fix log in `docs/ARCHITECTURE.md` says what changed in an area. A lesson says what to do differently next time.
- `docs/DECISIONS.md` records choices. A lesson records a mistake not to repeat.
- `docs/CODE_STANDARDS.md` holds standing rules {{OWNER}} approved. A lesson that proves itself moves there, or into `docs/ARCHITECTURE.md`, with {{OWNER}}'s OK, and leaves this file. A lesson that only restates a standing rule isn't written.

## Who writes and reads it

- `/review-fix-commit` adds a lesson, in the same commit as the work, when the review found a problem likely to come back: one fixed twice, one the reviews keep finding, or one that cost a lot of time. It also adds the lessons a QA report proposed.
- `/qa-docreview` proposes lessons in its report, and at each phase gate it lists lessons to drop (their "Stale when" came true, or they didn't apply all phase) or to promote into a standing rule.
- `/plan-it` searches "Applies to" for the systems and folders the work touches, and the plan's Approach names the lessons that apply. `/code` reads those. `/quick-fix` searches for the area it touches.
- Keep about 20 to 30 active lessons at most. Past that, the next gate merges or promotes some.

## Entry format

```
### L<n>: <one-line title>
- Rule: <what to do now, as one checkable line>
- Applies to: <system, folder, or kind of work>
- From: <plan, QA report, fix log entry, or commit>
- Added: YYYY-MM-DD
- Stale when: <what makes this lesson obsolete, such as "the save system is rebuilt">
```

Number lessons in order and never reuse a number. A dropped or promoted lesson is deleted; its history is in Git.

## Lessons

None yet.

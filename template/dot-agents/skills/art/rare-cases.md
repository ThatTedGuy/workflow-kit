# /art — rare cases

The parts of `/art` that don't come up every session. `SKILL.md` points to each one; read only the part you need.

## Sketch mode

Sketch mode applies per kind: when the recipe has no section for the kind asked for (a section marked Draft doesn't count), or there's no recipe at all. On-the-spot `/art` still works then. A planned session gets here only in a sub-step that builds the recipe (below).

- **Say so** before making anything: these will be sketches, made with improvised steps.
- **Where it goes:** with no recipe section, nothing says where the finished asset belongs. Ask once (rule 9), offering the engine's usual folder for this kind, and use the answer in the draft recipe below.
- **Scratch folder:** with no recipe, use `.art-scratch/` (`SKILL.md` section 5 checks `.gitignore`).
- **Throwaway scripts** are the one kind of new code `/art` writes. They go in the scratch folder, never into the real code or `prototypes/`.
- **Credits, creative content, and the project's AI rule** apply as in `SKILL.md` section 5.
- **Make** up to 3 tries in one go. The preview is whatever is possible, such as the generator's own render or a screenshot. Say it isn't the test lighting.
- **The sheet** says "These are sketches" (the sheet script's `-Note`). In the reply, **keep** saves an asset as a sketch, and **keep final** saves it as kept. Repeat back which one before acting. The other words work as usual.
- **The row** records the status sketch and, in Notes, which checks were skipped (for example "skipped: recipe checks, test lighting").
- **Afterwards,** offer to save the steps as a section in `docs/art/RECIPE.md` (made from `recipe-template.md` in this folder if the file is new), marked Draft. It's only a starting point for the Build track, which writes the real recipe.
- A sketch becomes kept when the owner says so in any `/art` session, or goes back to "to make" for a remake.

## Sub-steps that build the recipe

A sub-step whose plan says it builds or tests the recipe (such as a project's first art test) is the named exception to "no recipe section, no planned `/art`".

- The plan's session order puts the build parts first (`/code`, then `/review-fix-commit`), then `/art`. If the scripts aren't committed yet, name the next session and stop.
- Planned `/art` runs in sketch mode (above), from the steps the plan lists, using the scripts the build parts made. Everything it makes is a sketch.
- The owner approves the recipe when the sub-step ends. Finishing works as in `SKILL.md` section 9.

## QA report mode

`/art <QA report name>`, for the art findings in a report from `/qa-docreview`. `/qa-docreview` only writes its report, so the rows haven't changed yet.

- Read only the report's art findings.
- Set each row a finding names back to "to make", with a note naming the report and the finding, and Tries back to 0. A remake keeps the same name and path, so placed copies keep working.
- Make them in batches as in `SKILL.md` sections 5 to 9, with the rows found by `-Find` instead of `-Next`. Don't touch the roadmap.
- Fill in "Fixes made" in the report for each finding fixed. The session that fixes the last open art finding sets the report's status to `Done` if no other finding is open.
- Commit subject: `QA <report date> art: <what changed>`.

## A cut-off session

When `git status` or the helper shows work an earlier `/art` session left behind: rows "waiting for review", or made files in the scratch folder or the asset folders that aren't committed.

- List what you found, and ask (rule 9): show them on a contact sheet (recommended), or delete them.
- **Show them:** they go first on this session's sheet, without being made again. A row whose files are missing goes back to "to make".
- **Delete them:** remove them the way the recipe says, set their rows back to "to make", and remove any `CREDITS.md` lines that named only them.

## The owner takes over an asset

The owner can take over a single asset at any point: swap the reference, use their own photo, pick a different generator, change the look, push past the tries limit, or do a step themselves in another tool while the agent waits.

- A new generator or tool still gets its license checked and its `CREDITS.md` entry first (`SKILL.md` section 5).
- Wait while the owner works. When they say they're done, carry on from the next step and run the checks again (`SKILL.md` section 7), then put the asset back on the sheet.
- Record the change in the row only: the reference, an override, or a note. LOCKED values in the art bible change only with the owner's OK and a `docs/DECISIONS.md` entry.

## Recipe changes during a session

- **Settings** (which generator, step order, tool settings): change them only with the owner's OK. A lasting change gets one entry in `docs/DECISIONS.md`; a change for one asset is an override in its row.
- **Budgets** aren't recipe settings. Changing one is an art bible change, with the owner's OK.
- **Script code:** never patch a script mid-batch. A bug in a recipe script goes to `/quick-fix`, or to the Build track if it's bigger, so the fix gets tested. Finish or stop the batch, and say which session fixes it.

## Changing a benchmark

Only the owner sets or replaces a kind's benchmark. They can do it at any time: in any `/art` session, or as the whole request, such as `/art make the oak barrel the prop model benchmark`.

- Check other sessions' work first (`SKILL.md` section 2), since this changes the recipe.
- The asset must be kept (not a sketch) and have a saved preview. Find its row with `-Find`.
- Repeat back the change in one line, then write the kind's Benchmark line in the recipe and log it in `docs/DECISIONS.md`.
- Commit the recipe and the log, staging by path. Subject: `Art: <kind> benchmark`.
- **The benchmark is cut or remade:** say so when you repeat back the reply, and ask (rule 9): pick another kept asset, or leave the kind with no benchmark for now.

---
name: art
description: Art track. Makes art assets in batches, shows them on a contact sheet, keeps or redoes each one on the owner's one-line reply, runs the checks, and commits. Works a sub-step's asset list rows, a request on the spot (up to 3 assets), or a QA report's art findings.
argument-hint: "[sub-step id like 3.6.2, a request like 'a rusty mailbox', or a QA report name; blank = the art in progress]"
disable-model-invocation: true
---

# /art — make art assets

This is the Art track (see the kit rules). Each session makes a batch, shows it, keeps or redoes each asset, and commits. The owner's judgment of how an asset looks is the review, so `/art` commits its own work and doesn't hand off to `/review-fix-commit`.

Input: $ARGUMENTS

**Rare cases** are in `rare-cases.md` in this skill's folder. Read only the part you need, when it comes up: sketch mode, sub-steps that build the recipe, QA report mode, a cut-off session, the owner taking over an asset, recipe changes mid-session, and changing a benchmark.

**Names used below.** "The helper" is `.agents/kit/tools/art-list.ps1` and "the sheet script" is `.agents/kit/tools/contact-sheet.ps1`, both run like the checks in AGENTS.md. "The asset list" is `docs/art/ASSET_LIST.md` and the group files in `docs/art/assets/`. "The recipe" is `docs/art/RECIPE.md`. "The scratch folder" is the one the recipe names, or `.art-scratch/`. The art bible, art lint, golden shots, the art reviewer, the art QA list and the asset check apply only if the project has them.

**What `/art` makes.** Any kind the recipe has a section for, but only discrete assets with no behaviour: meshes, textures, materials, sounds, animations and the like.

- Anything that carries logic or wiring (scripts, visual scripting graphs such as Blueprints, scenes or prefabs with components) is code, whatever its file type: it goes through the Build track. For assets made by a script with settings per asset, the script is code, and `/art` may write only the per-asset settings.
- Look work on the whole scene (lighting, post-processing, shaders, terrain materials, placement rules) stays in the Build track.
- **Making, not placing.** `/art` may replace a placeholder under the same name and path when the row's Replaces column names it, since that changes no level. It never adds, moves or removes things in a level.
- The only new code `/art` writes is throwaway sketch scripts in the scratch folder (`rare-cases.md`, "Sketch mode").

## 1. Read the input and the stage

- **Stage** (the "Stage:" line in `docs/ROADMAP_STATUS.md`): in Pre-production, stop and say the next session is `/pre-pro`. In Post-production, scope checks use the current update's "Scope" lines in `docs/DESIGN.md`, and with no approved update, `/art` only fixes or remakes assets that already exist.
- **Which input:**
  - **A sub-step ID**, only if it exactly matches one in `docs/ROADMAP_STATUS.md`: planned mode.
  - **A QA report**, only if it matches a report in `docs/qa/`: `rare-cases.md`, "QA report mode".
  - **A benchmark change** (the owner names a kept asset as its kind's benchmark): `rare-cases.md`, "Changing a benchmark".
  - **Blank:** look at the "Art in progress" line, then the "Next sub-step" line. If one names an art sub-step with rows "to make", work on it, the one in progress first. If its remaining rows are all suggested or on hold, say so and ask (rule 9): approve rows, or finish the sub-step. Otherwise ask what to make.
  - **Anything else** is a request on the spot (section 3). `/art 3 kitchen chairs` is a request, not an ID.
- **Planned mode checks:**
  - Open the sub-step's plan in `docs/plans/`. Its status must be `Approved`, or `Done` for a remake (below). Otherwise say the next session is `/plan-it <id>` and stop.
  - If its "Art check" says no art, say so and name the next session from its "Sessions". The exception is a row `/code` stopped for (its "Coding notes" say so): make that row, and note in "Art notes" that the art check missed it.
  - The plan is **art-only** if it has no build parts, and **mixed** if it has both.
  - **Rule 1:** if the ID isn't the next open sub-step and isn't on the "Art in progress" line, say which one is next and ask before going on. A sub-step that's already ticked but has rows set back to "to make" is a remake: make them without asking, and don't touch the roadmap.
  - If the plan's "Sessions" order puts build parts before this `/art` session and they aren't committed yet, name the next session and stop.

## 2. Check other sessions' work

Other sessions may run side by side, so `/art` stages only the files it made or changed, by path, never everything.

- Run `git status`.
- **Expected, carry on:**
  - The plan file and the asset list rows `/plan-it` left uncommitted for this sub-step: commit them with this session's work.
  - `/code`'s uncommitted work, when its "Coding notes" say it stopped for a missing asset: commit only your own files and the asset list, write your Art notes in the plan, and leave the code and the plan file uncommitted for `/review-fix-commit`.
- **Anything else uncommitted that touches a file `/art` must change** (the asset list, `CREDITS.md`, the recipe, `docs/ROADMAP_STATUS.md`): stop, say what you found, and ask (rule 9): finish that work first (recommended), or go on.
- **Rows "waiting for review" or files in the scratch folder from a session that was cut off:** `rare-cases.md`, "A cut-off session".

## 3. On the spot: scope and duplicates

For a request, up to 3 assets, from request to commit in this session, like `/quick-fix`. It doesn't touch the roadmap.

- **Scope check, in one line:**
  - **Covered:** quote the line in `docs/DESIGN.md` it serves.
  - **Unlisted:** ask the owner, and log a yes in `docs/DECISIONS.md` as a one-off asset.
  - **Under "Not in v1" or in the parking lot:** say so plainly, and make it only if the owner confirms. Log the yes as a one-off asset, not a scope change (rule 3).
- **No asset list yet:** make `docs/art/ASSET_LIST.md` from `asset-list-template.md` in this folder. A new group gets its own file from `group-template.md` and a line in the contents table.
- **More than 3 assets:** add them as suggested rows (Sub-step `-`), commit the rows, and say the next step is for the owner to approve them and give them a sub-step. Make nothing.
- **Duplicates:** search the asset list with `-Find`. If a row already matches, make that row instead of adding a second. Otherwise add a row in the group it fits: Sub-step `-`, status "to make", and the reference the owner gave (`owner's photo` for their own photo or scan). Every asset `/art` makes has a row.
- **No recipe, or no section for this kind:** `rare-cases.md`, "Sketch mode". A section marked Draft doesn't count.
- **Textures:** when the recipe has a "found texture" section, a texture can be a `found texture` row. If another section could also make it, follow the project's own rule on sources, or ask which (rule 9).

## 4. Get the batch

- Planned: run the helper with `-Next <id>`. It lists rows left "waiting for review" first, then rows "to make", in list order, up to "Art batch size" in AGENTS.md. Follow another order only if the plan gives one. If rows were left waiting, say what's already made: they skip making and go straight to the sheet.
- **Recipe check:** every kind in the batch needs a section in the recipe, not marked Draft. If one is missing, a sub-step the plan marks as building or testing the recipe goes to `rare-cases.md` ("Sub-steps that build the recipe"). Otherwise stop: the next session is `/plan-it <id>`.
- A row the owner added after the plan was approved counts as the owner's direction: give it the one-line scope check from section 3 before making it.

## 5. Prepare

- **Read only what the batch needs** (kit rules, "Token use"): the recipe's "Shared settings" and the sections for the kinds in the batch, the art bible sections and hard rules they point to, and the list for `/art` under "Project additions to the commands" in AGENTS.md.
- **Open values:** if a value the recipe points to is still open in the art bible, such as a budget or a texture size, ask before making anything that depends on it.
- **Creative content,** when rule 7 is on: never invent brand, store or product names, sign or label text, emblems, or any readable writing on an asset. Row names are plain descriptions (`cereal box`). For each asset that needs such content the owner hasn't given, ask (rule 9), once for the batch: give the words now, make it blank or with a placeholder label, or skip the row. Never offer names as options. A placeholder label goes in the row's notes with a kind from "Placeholder kinds" in AGENTS.md, so the Doc check counts it.
- **AI-made content:** follow the project's own rule on it, as `AGENTS.md` words it. Where that rule says to ask, ask once for the batch, not per asset.
- **Credits first** (rule 6). Every tool in the chain needs a `CREDITS.md` entry before its first use.
  - A tool the recipe doesn't already list gets its license checked and its entry added first. A license outside rule 6's list stops for the owner's OK.
  - One entry covers a folder: "Generated with A, B and C", with a `- Files:` line naming the art folder (ending in `/`). The row doesn't repeat the tools.
  - If `.agents/kit-settings.psd1` sets `ArtCreditFolders`, a broad entry for a folder above those art folders no longer covers them: the entry must name the art folder or the files.
  - The owner's own photo or scan, if committed, needs an own-work entry; one folder entry can cover all of them. A store asset, a found texture, or anything else third party gets a normal entry, and a store license off rule 6's list needs the owner's OK each time.
- **Scratch folder:** if `.gitignore` doesn't list it, ask before adding it.
- **Before the batch:** do what the recipe's "Before every batch" says, and say if a step costs money per run, and how many runs.

## 6. Make

- Run the recipe, with one command for the whole batch where it allows. Start long generator and render jobs in the background and check on them rarely.
- For a step the owner does by hand, give the recipe's click steps and wait.
- **Found textures:** search the recipe's sites only when the agent's tools can reach the web. If they can't, say so, and ask the owner to download one into the recipe's source folder or to hold the row. Then follow the recipe's steps in order, license and `CREDITS.md` entry first.
- As soon as an asset is made, set its row to "waiting for review" (edit the row at the file and line the helper printed), so a cut-off session can be picked up.
- Raw output and rejected tries go in the scratch folder.

## 7. Check what was made

- Run the recipe's checks and the project's asset check on each new asset.
- An asset that fails is remade once with adjusted settings. That doesn't count as a try. If it fails again, it goes on the sheet flagged with the reason.
- Keeping an asset makes no decision log entry and no golden shot, and `/art` never changes golden shots.

## 8. The contact sheet and the owner's reply

- **Previews:** render each one the way the recipe says (in the project's test lighting, if it has one), into the scratch folder.
- **Pre-check:** before the owner sees them, a subagent with its own context looks at the previews, so the images stay out of this session's cost. Use the project's art reviewer in its "Asset previews" mode, if it has one. It gets only the previews, each row's name, kind and reference, the saved preview of each kind's benchmark, and the recipe's checks, and reports obvious failures in words: wrong object, broken geometry, stray text, logos or real brands, or a clear mismatch with the benchmark. Remake each failure once (as in section 7) or flag it. If the tool can't start a subagent, look at the previews in this session instead: the pre-check only saves tokens.
- **The sheet:** write a CSV list in the scratch folder with the columns Number, Label, File, Flag, Benchmark, and run the sheet script with `-List <list> -Out <scratch folder>/sheet-<date>.html`, adding `-Open` if the recipe says so. Number the batch from 1; redone assets keep their numbers. Give the owner the path, and offer any number at full size. For things that move or make sound, the recipe says whether they go on the sheet or in a numbered list.
- **Benchmarks:** when an asset's kind has a benchmark (its recipe section's Benchmark line), put the benchmark's saved preview in the Benchmark column. The sheet shows the two side by side, and the owner judges the new asset against the benchmark.
- **The reply** is one line for the whole batch (rule 9's exception, the same when multiple-choice questions are off), such as "keep 1-6 and 8, redo 7 too shiny, cut 9". The words: **keep**, **redo** (with a note), **sketch** (keep as a placeholder), **hold** (set aside, still needed), **cut** (no longer needed). An asset the reply doesn't mention stays "waiting for review" and comes back on the next sheet.
- **Repeat back** what you understood in one short line before acting. Ask only if something is unclear, and confirm before a cut.
- **Act on it,** saving the reply in each row's notes:
  - **keep:** status kept, today's date in Kept. Save its preview where the recipe says (by default `docs/art/previews/<group>/<name>.png`). The first time the project saves a preview, add one own-work `CREDITS.md` entry for `docs/art/previews/`.
  - **First of a kind:** when the batch keeps the first assets of a kind with no benchmark (no other kept row of that kind; `-Status kept` shows each row's kind), ask (rule 9) whether to make one the benchmark. Offer up to three of them, the lowest number first, and "not yet". On a pick, write the kind's Benchmark line in the recipe with the saved preview, and log it in `docs/DECISIONS.md`. Never set or replace a benchmark without the owner's pick.
  - **redo:** add 1 to Tries, and take it through sections 6 to 8 again in this session.
  - **sketch:** status sketch. **hold:** status on hold. **cut:** status cut, and remove its files the way the recipe's "Remove cleanly" says.
- **Tries:** after the owner sends one asset back a third time, stop and ask (rule 9): try again with a change the owner describes; use another source (a licensed store asset, or a scan of a real object); make a simpler version; or set it aside (on hold or cut). The owner can always say to keep going.
- **A long session:** finish the current round, commit what was kept, and say the next session carries on. A redo not yet remade goes back to "to make", its note and Tries kept.

## 9. Update, check, commit

- **The asset list:** status, Tries, Kept, Overrides and Notes for each row, and the contents table's row counts if rows were added. The owner's calls and one-off overrides go in the row only (rule 4's exception). LOCKED values in the art bible change only with the owner's OK and a `docs/DECISIONS.md` entry.
- **Rejected tries:** delete them the way the recipe says, along with any `CREDITS.md` lines that named them.
- **The plan's "Art notes"** (planned mode): one or two lines for this session, pointing to the asset list instead of repeating it.
- **"Art in progress"** (planned mode, not a remake). The line names a sub-step only while its art is unfinished.
  - If this session leaves the art unfinished: make sure the sub-step is on the `**Art in progress:**` line just below "Next sub-step" (add the line if there's none; IDs are separated by commas), and point "Next sub-step" at the first open sub-step that isn't on that line.
  - When the art finishes: take the sub-step off the line (remove the line when it's empty), and point "Next sub-step" at the first open sub-step not on it. For a mixed sub-step that's usually this one again, for `/code`.
- **Finishing the sub-step.** The art is finished when the helper's `-Summary <id>` says so: no row "to make" or "waiting for review". Sketch, on hold and cut rows don't block it. If only suggested or on-hold rows are left, ask as in section 1 (blank input).
  - **Art-only:** the session that finishes the art ticks the sub-step and updates "Next sub-step" (kit rule 5), and sets the plan's status to `Done`, in its commit.
  - **Mixed:** tick only if `/art` is last in the plan's "Sessions" order and every build part is done and committed. Otherwise the next session in that order ticks.
  - Tick the step's "Done when" line only once it's true. If the owner has to verify it, leave it open with a dated note.
- **Checks before the commit:**
  - The License check (blocking). It must pass, and **never** skip the hook with `--no-verify`.
  - The Doc check. Fix any problem it lists.
  - The Build check, if the recipe says imports can break the build. Tests and the Code check don't run, since `/art` changes no code.
  - **Large files:** for each new file type, if `.gitattributes` has Git LFS lines (`filter=lfs`), check `git check-attr filter -- <file>`. If the type isn't covered, stop and ask.
  - Anything listed for `/art` under "Project additions to the commands" in AGENTS.md.
- **Commit,** once per session, staging by path only: the kept assets (sketches included) and their committed sources, saved previews, the asset list files, `CREDITS.md`, the plan, the recipe, `docs/ROADMAP_STATUS.md` and `docs/DECISIONS.md` if changed, and the expected files from section 2.
  - Subject: `<sub-step id> art: <what changed>`, or `Art: <what changed>` on the spot. Body: a few plain lines.
  - Never push unless the owner asks.

## 10. Tell the owner

In plain language (rule 8):

- What was committed.
- Where each kept asset is, and how to look at it in the engine, from the recipe.
- Which assets aren't in the game world yet, and which sub-step will place them, if one is known. Rows that replaced a placeholder are already in place.
- What's left for the sub-step, from `-Summary`: rows to make, and the names of sketch, on hold and cut rows.
- The next session: `/art <id>` again, the next one in the plan's "Sessions", or the next sub-step.

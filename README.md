# Workflow kit

Session commands, rules, and doc templates that take a project from raw ideas to a released v1, one small piece at a time. They work with Claude Code, Codex, Gemini CLI, Antigravity, and opencode, including several of them on one project at once (see "Agents").

Version: see `VERSION`. Changes: `CHANGELOG.md`.

## Getting started

Clone or download the kit, open its folder in Claude Code, and run **`/setup`**. (`/setup` is a Claude Code command. With another agent, see "Install by hand".) It asks a few questions, installs the kit into your project folder, applies the add-ons you pick, turns on the license hook, and checks the result.

- **A new project:** give `/setup` an empty or new folder. Then open that folder in any of the agents and start with `/pre-pro`: it turns your ideas into a design doc and a roadmap, one item per session.
- **An existing project:** give `/setup` the project's folder. It moves aside any file the kit would replace, such as an old `CLAUDE.md` or `AGENTS.md`, into `docs/preprod/existing/`. Then open the project in any of the agents and start with `/pre-pro retrofit`: it surveys the code, maps it in the architecture doc, and drafts the design doc and a roadmap for the remaining work, for you to correct and approve.

To install without `/setup`, see "Install by hand".

## What's here

| Path | What it is |
| --- | --- |
| `template/` | The product that install copies into a project. Its names are disguised (`AGENTS.template.md`, `CLAUDE.template.md`, `dot-agents/`, `dot-claude/`, `dot-gemini/`, `dot-gitattributes`) so no agent loads them here. `AGENTS.kit-rules.md` holds the kit rules that install puts inside `AGENTS.md` |
| `addons/` | Optional add-ons: `creative-content`, `game`, `obsidian`, `unity`, `unreal`, `windows` (see "Add-ons") |
| `.claude/skills/setup/` | The `/setup` command |
| `personal/` | Your personal profile and answers files, which Git ignores. `example.psd1` shows the format |
| `tests/` | Inputs for the kit's tests: sample answers, code samples for the code check, roadmap samples for the doc check, and asset list and media samples for the art scripts |
| `tools/install.ps1` | Install, update, and migrate |
| `tools/test-install.ps1` | Installs into a temp folder and checks the result |
| `tools/test-install-art.ps1` | The art scripts' part of that test, which runs it |
| `tools/check-template.ps1` | Fails if a loadable name slips into `template/` or `addons/` |

**Kit-owned vs project-owned.** In a project, the kit rules block in `AGENTS.md` (between its `kit-rules` marker lines), `.agents/kit/`, and the kit's skills (`art`, `code`, `plan-it`, `pre-pro`, `qa-docreview`, `quick-fix`, `replan`, `review-fix-commit`, `talk`) in both `.agents/skills/` and `.claude/skills/` are kit-owned: an update replaces them, so don't edit them there. Everything else, including the rest of `AGENTS.md`, `CLAUDE.md`, `.gemini/settings.json`, `.agents/kit-settings.psd1`, `.githooks/`, `docs/`, and any skills you add, belongs to the project and is never touched by an update.

## Commands

What a project gets. The kit rules block in the project's `AGENTS.md` has the full rules.

Stages use the film and game-dev sense: pre-production is planning, production is building v1, and post-production is everything after release. "Production" here doesn't mean a live server.

| Command | When |
| --- | --- |
| `/pre-pro` | Pre-production: turn ideas into the design doc and roadmap, research a question, or build a throwaway prototype. `/pre-pro retrofit` drafts them, and the architecture doc, from an existing project's code. Later, plan each update. Roadmaps reach a rough playable build by the end of Phase 2 at the latest, and every phase ends with a build you can try |
| `/plan-it` → `/code` → `/review-fix-commit` | Build track: one roadmap sub-step, each command in its own session. The plan drafts the card of each system the work adds or changes, so where code goes and what it may touch are settled before it's written. `/code` and the review run the Code check, which fails files, functions, and lines over the limits and copied blocks of code. The review adds a clean-code review of every touched file: stacked fixes, leftovers, duplication, readability, and size. Mess in older code gets its own cleanup commit. Small findings are fixed on the spot, and any left is logged against the sub-step that settles it, so a later plan picks it up. The plan also asks whether the sub-step needs art; if so, it drafts the sub-step's rows in the asset list for you to approve, and gives the session order with `/art` in it. The review also replaces any "Open" line in the design doc that the work settled with your answer |
| `/qa-docreview` → `/code` → `/review-fix-commit` | Quality track: at every phase gate, and when bugs or doc drift pile up. Each gate adds a code health review of the whole codebase by a fresh subagent that never sees the plans: systems that reach into each other, scattered features, files that do everything, and the architecture doc against the code. It's the expensive review, so it runs at gates rather than every sub-step, and its blocker and major findings block the gate. A gate also builds contact sheets of the assets kept since the last one, and lists sketches and assets on hold at the top of the report. Every gate gives you a short checklist for trying the build, and can't pass until you have |
| `/art` | Art track: make art assets in batches. Each session makes a batch, shows it on a contact sheet (an HTML page of numbered previews, sounds and clips), and keeps or redoes each asset on your one-line reply, such as "keep 1-6 and 8, redo 7 too shiny, cut 9". `/art <sub-step>` works through a sub-step's rows in the asset list, `/art <request>` makes up to 3 assets on the spot, and `/art <QA report>` remakes what a gate flagged. Each project writes a recipe for how its assets are made, so the command fits any engine. Once you pick a benchmark for a kind (one kept asset), each new asset of that kind is shown next to it on the sheet. The recipe can also take textures found online, such as CC0 scans, through the same steps every time: license first, the original kept, then colors, detail and size fitted to your look. It runs the license check and commits its own work: your eye is the review. Only assets with no behaviour: anything with logic or wiring stays in the Build track |
| `/quick-fix` | A typo, wording, a config or tuning value, or a small bug whose cause is known, from request to commit in one session. It checks first that the fix doesn't stack on an earlier one. Limits: at most 3 files changed, no new files, no feature, design change, new dependency, or owner decision |
| `/replan` | Change the plan in production or after release: add, cut, move, split or merge roadmap items, change scope or the design doc, or move ideas between v1 and the parking lot, from request to commit in one session. It shows what the change touches before editing anything, and keeps the status tracker, plans, asset list and decision log in step. Finished work stays ticked: rework becomes a new sub-step |
| `/talk` | Talk an idea, question or concern through. Read-only: no shell commands and no edits except the parking lot, decision log and asset list. A guard script enforces it where a hook runs it (see "Agents") |

**Kit settings.** Each project's `AGENTS.md` has four settings that change how sessions behave: explanation level (`beginner` or `experienced`), Token use (`strict` or `normal`), multiple-choice questions (`on` or `off`), and art batch size (how many assets one `/art` session makes). The defaults are beginner, strict, on, and 10. The kit rules say what each changes.

## Agents

Every agent reads the same rules and commands. Each tool needs at most one small file of its own, and install writes them all.

| Agent | Reads the rules from | Reads the commands from | Calls a command | `/talk` guard |
| --- | --- | --- | --- | --- |
| Claude Code | `CLAUDE.md`, which imports `AGENTS.md` | `.claude/skills/` | `/code` | Built in, as a hook in the skill |
| Codex | `AGENTS.md` | `.agents/skills/` | `$code` | Your harness, or a Codex hook |
| Gemini CLI | `AGENTS.md`, through `.gemini/settings.json` | `.agents/skills/` | `/code` | Your harness, or a Gemini CLI hook |
| Antigravity | `AGENTS.md` | `.agents/skills/` | `/code` | Your harness, or an Antigravity hook |
| opencode | `AGENTS.md` | `.agents/skills/` | `@code` | Your harness, or an opencode plugin |

The kit's skills are identical in `.claude/skills/` and `.agents/skills/`: Claude Code reads only the first, and the others read the second.

- **Codex reads only the first 32 KiB of `AGENTS.md`** (its `project_doc_max_bytes`) and drops the rest. It counts every `AGENTS.md` Codex joins from the repo root down to the folder it starts in, so nested ones use it up too. The doc check fails a project `AGENTS.md` over the limit. A game project with the Unreal add-on can go over: raise Codex's limit and `AgentsFileMaxBytes` in `.agents/kit-settings.psd1` together.
- **Questions and subagents.** The rules have each agent ask with its tool's multiple-choice question tool and hand reviews to subagents, with a fallback where a tool lacks one. Codex offers its question tool only in Plan mode by default, so there it asks in chat.
- **The `/talk` guard** is `.agents/kit/tools/talk-guard.ps1`. A harness or hook calls it before each tool call with `-Action shell`, `edit` or `read`, `-Path <file>` for an edit, and `-Root <project>`. Exit 0 lets the call run; exit 2 blocks it, with the reason on stderr. Antigravity's hooks block with a JSON deny and exit 0, so map the exit code there.
- **Several agents at once.** Give each its own Git worktree or branch. `.gitattributes` merges the add-only logs (`docs/DECISIONS.md`, `docs/AFTER_V1.md`, `CREDITS.md`) with Git's union driver, so rows added on both sides survive.
- **Gemini CLI** stopped serving free and Google AI Pro/Ultra users on June 18, 2026, when Antigravity CLI replaced it. It still works with paid API keys.
- **opencode with Ollama** needs a model with at least 64k context, per Ollama's docs. Local models may follow the rules less closely than hosted ones.
- **Not yet tested in each tool:** whether Antigravity accepts the Claude Code fields in the skills' frontmatter, and whether a command name such as `code` clashes with a tool's built-in commands.

## Add-ons

The core kit names no operating system, engine, or kind of project, and assumes no language (the Code check reads many). Add-ons add the specific parts. `/setup` asks which you want; each one's `README.md` lists what it changes, all in project-owned files.

| Add-on | For |
| --- | --- |
| `creative-content` | Projects with content the owner writes: names, user-facing text, story. The agent uses placeholders such as `TODO-CONTENT` and never invents it |
| `game` | Games: a game design checklist for pre-production, an art bible and UI guide that keep the look consistent, a lore bible with lore and in-game text placeholders, the AI-content rule, a performance budget, Git LFS. Needs `creative-content` |
| `obsidian` | Projects whose docs you also read in Obsidian: standard Markdown links, code folders kept out of the vault. Obsidian is optional and not included |
| `unity` | Unity projects: Unity's file and package types for the license check |
| `unreal` | Unreal Engine 5 projects: build, test, and asset checks; suggested principles, code standards, and architecture (a Game Feature plugin per feature, gameplay logic in C++, content in Data Assets); credits for the project's own assets and plugins; Git LFS and ignore rules. For a game, pick it with `creative-content` and `game`. Not with `unity` |
| `windows` | Running the kit's scripts in Windows PowerShell 5.1 when PowerShell 7 isn't installed |

## Personal profile

If you install the kit into several projects, keep your usual answers in `personal/profile.psd1`: your name, Kit settings, and the add-ons you always use. Copy `personal/example.psd1` to start. Install and `/setup` read it whenever it exists, so each project only needs its own name, description, and path. Git ignores `personal/` (except the example), so your profile stays on your machine, and pulling a new version of the kit never touches it.

## Requirements

- One or more of the agents above, and Git. `/setup` and the `-WithClaude` test need [Claude Code](https://claude.com/claude-code).
- **PowerShell 7 (`pwsh`)** runs the kit's scripts. On Windows, the built-in Windows PowerShell 5.1 works too (pick the `windows` add-on): write `powershell -NoProfile -ExecutionPolicy Bypass -File` wherever this README says `pwsh -NoProfile -File`. The `-ExecutionPolicy Bypass` part is for Windows only; Mac and Linux have no execution policy.
- On Windows, Claude Code hooks run in Git Bash, which comes with Git for Windows. `/talk`'s guard in Claude Code needs it.
- Windows is tested. Mac and Linux are expected to work but untested.

Commands below run from the kit folder.

## Install by hand

1. Write an answers file with the four install keys, plus any Kit settings you want to change from the defaults and any add-ons (`AddOns = @('creative-content')`). Copy `tests/sample-answers.psd1` and change the values. Keys your profile sets can be left out.
2. Run:

   ```
   pwsh -NoProfile -File tools/install.ps1 -Project <folder> -Answers <answers.psd1>
   ```

   Add `-AddOns creative-content,game` to pick add-ons here instead. `-ProfilePath <file>` reads a different profile, and `-SkipProfile` reads none. Install refuses a folder that already has `AGENTS.md`, `CLAUDE.md` or `.agents/kit/`, or any file it would overwrite, and stops before writing if an answer is missing. The exceptions are `.claude/settings.json` and `.gemini/settings.json`: install keeps the project's own and names the settings to add to it (see `template/dot-claude/settings.json` and `template/dot-gemini/settings.json`).
3. Make each add-on's changes from its `README.md` (install copies only its files), or ask the agent in the project to.
4. In the project: `git init`, turn on the license hook with `git config core.hooksPath .githooks`, then commit. (If the folder was already a Git repo, install turned the hook on.) Open it in any of the agents and start with `/pre-pro`, or `/pre-pro retrofit` for an existing project after adding the retrofit item to the checklist (see `.claude/skills/setup/SKILL.md`, step 6).

## License hook

Every project gets a Git pre-commit hook, `.githooks/pre-commit`, that runs the license check on what's staged. A commit that adds an asset, a vendored file, or a package with no `CREDITS.md` entry is blocked, with a message saying how to fix it: add the entry, stage `CREDITS.md`, and commit again.

- **Turn it on** once per clone, in the project: `git config core.hooksPath .githooks`. Install and `/setup` do this when the folder is a Git repo.
- **Skip it** with `git commit --no-verify`. That's for the owner's use only, such as committing a fix to the hook itself. The agent never skips it.
- `/review-fix-commit` still runs the license check itself, so a project without the hook is still checked.
- The hook is project-owned, so a project can add its own checks below the kit's. The Code check isn't in it, since it can be slow on a big project and reads the working tree rather than only what's staged. To run it before every commit anyway, add a line below the kit's that runs `.agents/kit/tools/check-code.ps1` through `run-ps.sh`, the same way.

## Update

A project on kit 1.x, with its kit in `.claude/kit/`, needs the 2.0.0 manual steps in `CHANGELOG.md` first: update stops until they're done.

1. Commit the project first, so you can see and undo what changes.
2. Run:

   ```
   pwsh -NoProfile -File tools/install.ps1 -Project <folder> -Update
   ```

   It replaces the kit-owned files and the kit rules block in `AGENTS.md`, removes files the new version dropped, writes the new `.agents/kit/VERSION`, and prints the changelog entries since your version. The rest of `AGENTS.md` stays as it is. If the block's two marker lines are missing, it stops and changes nothing: put them back as in `template/AGENTS.template.md`.
3. Do the "Manual steps" it prints. Check `git diff`: if you had edited a kit-owned file or the kit rules block, the edit is gone. Move it to `AGENTS.md`, outside the block ("Project rules" or "Project additions to the commands"), and commit.

## Migrating from the old layout

For a project made from the old kit (`workflow-starter-kit`), where the rules sit in `CLAUDE.md` and the scripts in `tools/workflow/`.

1. Commit the project first.
2. Run:

   ```
   pwsh -NoProfile -File tools/install.ps1 -Project <folder> -Migrate
   ```

   It replaces the kit's skills, in both `.agents/skills/` and `.claude/skills/`, adds `.agents/kit/` and `.agents/kit-settings.psd1`, and changes nothing else.
3. **Move the rules to `AGENTS.md`.** Write `AGENTS.md` from the old `CLAUDE.md`, using `template/AGENTS.template.md` as the shape: keep the project's name, description, owner, repo path, "Where things stand", technical principles, code conventions, checks, and environment. Add the two `kit-rules` marker lines under the header, and the "Kit settings" section. Leave out the sections the kit rules now hold: rules 1 to 9 and "Also", Stages, Token use, Session types and commands, and the doc map rows for kit files. Then replace `CLAUDE.md` with `template/CLAUDE.template.md` (the line `@AGENTS.md` under the project name), copy `template/dot-gemini/settings.json` to `.gemini/settings.json`, and run install with `-Update` to fill the kit rules block. Put any project change to a kit rule under "Project rules". If the project used placeholders for creative content, keep its "Placeholder kinds" section, which keeps rule 7 on.
4. **Move skill customizations.** If the project's old skills had filled-in blanks or extra steps, put them in `AGENTS.md` under "Project additions to the commands". (`git diff .claude/skills` shows them.)
5. **Move script settings.** Copy any values changed at the top of `tools/workflow/check-credits.ps1` or `check-docs.ps1` into `.agents/kit-settings.psd1`, then delete `tools/workflow/`. Point the Checks table in `AGENTS.md` at `.agents/kit/tools/`. For a Unity or Godot project, add the settings from the matching add-on's README.
6. Optional: copy `template/dot-githooks/pre-commit` to `.githooks/pre-commit` and turn on the license hook (see "License hook").
7. Run the doc check (`pwsh -NoProfile -File .agents/kit/tools/check-docs.ps1`) in the project, fix what it reports, and commit.

You can also ask the agent in the project to do steps 3 to 7, following this section.

## Testing the kit

```
pwsh -NoProfile -File tools/check-template.ps1
```

```
pwsh -NoProfile -File tools/test-install.ps1
```

The second installs into a temp folder and checks the result: no leftover placeholders, the kit's commands, docs, and settings, add-ons and profiles, the kit rules block in `AGENTS.md` and each agent's own small file, the doc check, the `/talk` guard in both its forms, the license hook and the union merge of the add-only logs in a throwaway Git repo, the code check on the samples in `tests/code-check/`, the art scripts and checks on the samples in `tests/art/`, an update of an older project, and the refusals. It tests whichever PowerShell runs it, so run it once with `pwsh` and once with Windows PowerShell to compare the two. Add `-WithClaude` to also start a short headless Claude Code session in the test folder and ask which commands it sees (uses a little of your usage). It needs a signed-in `claude` command; without one it skips. To check by hand instead, install into a scratch folder, open it in the desktop app, and type `/`: the kit's commands should be listed, and asking "who is the owner?" should give the name from your answers file. For the other agents, open the same scratch folder in each, ask who the owner is, and ask it to list the project's commands.

## License

MIT: see `LICENSE`. Use it, change it, and share it.

If the kit saves you time, you can leave a tip on [Ko-fi](https://ko-fi.com/thattedguy). Thank you!

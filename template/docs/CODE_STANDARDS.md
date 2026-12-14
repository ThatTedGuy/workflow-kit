# {{PROJECT_NAME}} — Code standards

How code is written here. `docs/ARCHITECTURE.md` says where code goes and what may talk to what; `docs/DESIGN.md` says what it does. Every rule is one line someone can check, by the Code check or by reading a diff. Generic advice that any good developer follows anyway stays out. Keep this file short enough to read whole, under about 120 lines. {{OWNER}} approves every rule and any change to one.

## 1. Hard limits

The Code check (the "Checks" table in `AGENTS.md`) enforces these. The numbers live in `.agents/kit-settings.psd1`, not here.

- **File length** (`MaxFileLines`), **function length** (`MaxFunctionLines`, counting lines that aren't blank or only comments), **line length** (`MaxLineLength`), and **duplicated blocks** (`MinDuplicateLines` matching lines in a row, within a file or across files).
- **When a limit trips, split by job:** pull a helper out, move one job to its own file, or extract the shared part of a copy. Never squeeze code to pass, such as joining lines or cutting useful comments.
- **Exceptions:** only with {{OWNER}}'s OK, a line in `CodeLimitExceptions` in `.agents/kit-settings.psd1`, and an entry in `docs/DECISIONS.md` saying why. The agent never adds one alone.

## 2. Languages and style guides

One line per language: the base style guide (with a link), and the formatter and its config file, if the project uses one.

- TODO-DESIGN: e.g. Python: PEP 8 (https://peps.python.org/pep-0008/), formatted with Black (`pyproject.toml`).
- **Tests:** TODO-DESIGN: framework, where tests live, how test files are named.
- **Line endings:** LF, set by `.gitattributes`.

## 3. Naming

One rule each, with one example.

- **Types:** TODO-DESIGN: e.g. PascalCase nouns: `InventorySlot`.
- **Functions:** TODO-DESIGN: e.g. verbs that say what they do: `load_save_file`, not `handle_data`.
- **Booleans:** TODO-DESIGN: e.g. read as a yes/no question: `is_open`, `has_key`.
- **Files:** TODO-DESIGN: e.g. one main type per file, named after it.
- **Assets:** TODO-DESIGN: the naming guide, or "none" if the project has no assets.
- **Names stay true:** a name that stops matching what the code does gets changed, and a field is never reused to mean something else.
- **Numbers have names:** tuning numbers live in settings, data files, or named constants, not loose in the code.

## 4. Patterns we use

Each with when to use it and where a good example lives in the code. Add one when the code first shows it.

- TODO-DESIGN: e.g. **Settings object:** every tunable value is read from `config/` through one settings loader. Example: `src/config/loader.py`.

## 5. Banned patterns

Each with the reason and what to do instead.

- TODO-DESIGN: e.g. **Global mutable state:** any system can change it, so bugs can't be traced. Pass the state in, or give one system ownership of it.

## 6. Errors and logging

- TODO-DESIGN: how errors are reported (exceptions, result values, error codes), and where they're caught.
- TODO-DESIGN: the logger, its levels, and what each level is for.
- No silent failures: a caught error is logged or passed on, never swallowed.

## 7. Refactor triggers

Concrete and checkable. These are the defaults; {{OWNER}} can change them.

- **Third copy:** before writing a third copy of similar logic (the same idea written a bit differently each time), extract the shared part. Identical blocks are already caught by the duplicate limit.
- **Near the limit:** a file past about 80% of `MaxFileLines` gets its split planned in the next plan that touches it.
- **Flag parameters:** a function that gains a flag parameter which switches what it does gets split into two functions.
- **Reaching inside:** work that needs another system's internals stops and goes back to the plan. That's a boundary question for `docs/ARCHITECTURE.md`, not a coding choice.

## 8. A finished change includes

- Tests for new logic, run and passing.
- A one-line header at the top of each new file saying what it holds.
- No debug output, dead code, commented-out code, workarounds that are no longer needed, or two ways of doing the same thing.
- Comments that explain why, not what, kept short and plain. A comment the change made stale is fixed.
- `docs/ARCHITECTURE.md` updated for any system change, and a fix log entry for each round of fixes.
- Credits done for anything third-party ("Dependencies" in `AGENTS.md`).

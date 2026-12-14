# Unreal add-on

For an Unreal Engine 5 project: build, test, and asset checks; suggested principles, code standards, and architecture for pre-production to confirm; the license check set up for Unreal's assets and plugins; and Git LFS and ignore rules. For an Unreal game, pick `creative-content`, `game`, and `unreal`. Don't pick it with `unity`.

Pick it when installing (`/setup`, or `-AddOns creative-content,game,unreal`). `/setup` makes the changes below. By hand, or for a project installed without it, ask the agent in the project: "Apply the Unreal add-on, following `addons/unreal/README.md` in the kit."

It changes only files the project owns: `AGENTS.md`, `.agents/kit-settings.psd1`, `CREDITS.md`, `docs/CODE_STANDARDS.md`, `docs/ARCHITECTURE.md`, `.gitattributes`, and `.gitignore`. It ships no files. Create a file that doesn't exist yet. In one that does, add these changes and keep everything else.

**Placeholders.** The commands are templates. Replace `<EngineDir>` with the engine's folder (such as `C:\Program Files\Epic Games\UE_5.8`), `<ProjectDir>` with the folder that holds the `.uproject` file, and `<ProjectName>` with that file's name without `.uproject`. Lines marked "Check this" weren't confirmed in Epic's docs for every 5.x version: confirm them on the project's first sub-step that uses them.

**Suggested defaults.** The technical principles in section 1, and sections 2 and 3, offer defaults for pre-production. Put each one after its `TODO-DESIGN:` marker and keep the marker, such as `TODO-DESIGN: confirm: Gameplay logic lives in C++...`. `/pre-pro` then goes through them with the owner, who confirms, changes, or drops each one, and removes the marker.

## 1. Change `AGENTS.md`

In "Kit settings", the "Add-ons" line lists `unreal`.

**Under "Project rules",** add:

> - **Rule 8, for Unreal assets:** the agent can't edit `.uasset` or `.umap` files, which are binary. Asset work is done one of two ways: an editor Python script that the agent writes (the Python Editor Script Plugin), run by the commandlet `"<EngineDir>\Engine\Binaries\Win64\UnrealEditor-Cmd.exe" "<ProjectDir>\<ProjectName>.uproject" -run=pythonscript -script="<path to the .py file>"` or by the owner in the editor (File > Execute Python Script); or exact click steps for the owner, written as rule 8 says. Epic's Unreal MCP plugin is experimental, so the workflow never depends on it. Trying it in a prototype is fine.

**Under "Project additions to the commands,"** add these lines to each command's bullet, replacing its "None." (another add-on, such as `game`, may already have added lines there; keep them). Add a bullet for a command that has none:

- **`/plan-it`, extra reading:**

  > - For work that adds or changes assets made by script or by click steps, such as levels, Blueprints and data assets, the plan lists each one, how it gets made (an editor Python script, or the owner's click steps), and its name under the asset naming rules in `docs/CODE_STANDARDS.md`. Art assets judged by eye go in the asset list instead: the plan names its slice of rows, and each row's name follows the same naming rules. A new feature names the Game Feature plugin it lives in.

- **`/code`, `/review-fix-commit`, `/quick-fix`, and `/art`:**

  > - Run the Asset check when `.uasset` or `.umap` files changed.

- **`/qa-docreview`, extra QA:**

  > - At a phase gate, check the module lists in every `*.Build.cs` (`PublicDependencyModuleNames` and `PrivateDependencyModuleNames`) and the `Plugins` list in every `.uplugin` against the boundaries in `docs/ARCHITECTURE.md`. A feature plugin that lists another feature's module or plugin is a break. Run the Asset check on everything.

**Under "Technical principles",** suggested defaults (see "Suggested defaults" above):

> - Gameplay logic lives in C++. Blueprints and maps hold only setup, art, and the wiring of assets. A Blueprint graph that makes a decision is logic, and moves to C++.
> - Content and tuning live in Data Assets and Data Tables, the same format mods would use, not in code or Blueprint defaults.
> - Each feature is its own Game Feature plugin (Epic's Game Features and Modular Gameplay plugins) with a defined interface. A feature never depends on another feature's internals. Shared code lives in a core module or plugin that features depend on, never the reverse.
> - Rendering and UI read game state and never change it.
> - For a multiplayer game only: the server decides. Clients send input and show the results.

**In the "Checks" table,** fill in the Tests and Build rows, and add the Asset check row:

> | Tests | `"<EngineDir>\Engine\Binaries\Win64\UnrealEditor-Cmd.exe" "<ProjectDir>\<ProjectName>.uproject" -ExecCmds="Automation RunTests <ProjectName>;Quit" -unattended -nopause -NullRHI -nosplash -log` |
> | Build | `"<EngineDir>\Engine\Build\BatchFiles\Build.bat" <ProjectName>Editor Win64 Development -Project="<ProjectDir>\<ProjectName>.uproject" -WaitMutex`. Doesn't run the tests. Close the editor, or turn off Live Coding, first: while Live Coding is on, the build stops with "Unable to build while Live Coding is active". |
> | Asset check | `"<EngineDir>\Engine\Binaries\Win64\UnrealEditor-Cmd.exe" "<ProjectDir>\<ProjectName>.uproject" -run=DataValidation`. Needs the Data Validation plugin turned on (it comes with the engine). |

- **Tests:** name every test under the project's name (`<ProjectName>.<System>.<Case>`), so `RunTests <ProjectName>` finds them all. A failed test ends the run with a non-zero exit code. Add `-ReportExportPath="<ProjectDir>\Saved\Automation\Reports"` for a JSON and HTML report.
- **Which test framework:** CQTest, which comes with the engine (add the `CQTest` module to the test module's `Build.cs`), for tests that need the engine: actors, worlds, and server and client tests. Low Level Tests (Catch2) for plain logic that doesn't. Those are separate test programs, built with BuildGraph (`"<EngineDir>\Engine\Build\BatchFiles\RunUAT.bat" BuildGraph -Script="Engine/Build/LowLevelTests.xml" -Target="<TestName> Tests Win64"`) or Unreal Build Tool, and run directly. Check this: confirm the command on the first sub-step that adds a Low Level Test, and give it its own row in the Checks table.
- **Asset check:** it runs every asset validator over every asset. A later sub-step can add a validator of the project's own (a `UEditorValidatorBase` subclass) that enforces the asset naming rules.

**Under "Environment",** add:

> - Unreal Engine TODO-DESIGN: version (5.x), installed at TODO-DESIGN: the engine folder.
> - TODO-DESIGN: Visual Studio 2022 or Rider, and its version. Visual Studio needs the workloads Epic lists for this engine version ("Setting Up Visual Studio" in Epic's docs). Check this against that page.
> - Live Coding is on in the editor by default. Close the editor, or turn Live Coding off, before running the Build check.

## 2. Change `docs/CODE_STANDARDS.md`

Suggested defaults (see "Suggested defaults" above).

**"Languages and style guides":**

> - **C++:** Epic's C++ coding standard (https://dev.epicgames.com/documentation/en-us/unreal-engine/epic-cplusplus-coding-standard-for-unreal-engine). Type prefixes: `U` for UObject classes, `A` for actors, `S` for Slate widgets, `I` for interfaces, `E` for enums, `T` for templates, `C` for concept structs, `F` for other classes and structs, and `b` for bools (`bIsOpen`). PascalCase. Each file includes what it uses; headers use forward declarations where they're enough.
> - **C# build files** (`*.Build.cs`, `*.Target.cs`): changed only to add or remove modules and plugins.
> - **Formatter:** TODO-DESIGN: none, or clang-format with the project's `.clang-format`.
> - **Tests:** CQTest in each module's `Private/Tests/` folder, one file per system, named `<System>Tests.cpp`. Test names start with the project's name: `<ProjectName>.<System>.<Case>`.

**"Naming":**

> - **Assets:** Allar's UE5 style guide (https://github.com/Allar/ue5-style-guide), with two project choices: `SM_` for static meshes (Allar uses `S_` and notes that many use `SM_`), and `DA_` for Data Assets (Allar prefixes those by their class). Common prefixes: `BP_` Blueprint, `WBP_` widget Blueprint, `M_` material, `MI_` material instance, `T_` texture, `SM_` static mesh, `SK_` skeletal mesh, `DA_` Data Asset, `DT_` Data Table. The project's own content lives under `Content/<ProjectName>/`. No spaces or special characters in asset or folder names.
> - **Gameplay Tags:** dotted, from general to specific, such as `Item.Weapon.Axe`.

**"Patterns we use":**

> - **A Game Feature plugin per feature,** in `Plugins/GameFeatures/<Feature>/`, with its own modules, content, and Data Assets. It adds itself to the game through Game Feature actions; the core never calls into it.
> - **Data Assets loaded through the Asset Manager,** as primary assets, not by hard reference.
> - **Gameplay Tags as identifiers,** so mods can add their own, instead of enums or string names.
> - **Subsystems** (game instance, world, or local player) instead of singletons or static globals.
> - **Features talk through interfaces, Gameplay Tags, and events** (delegates), not by calling into each other's classes.
> - **One File Per Actor in every level,** so each actor saves to its own file and two people or sessions rarely change the same file. In the level's World Settings, tick "Use External Actors". Levels that use World Partition have it on already.

**"Banned patterns":**

> - **Decisions in Blueprint graphs:** they can't be read in a diff or tested in C++. Write the logic in C++ and expose it to Blueprints.
> - **Tick where an event or timer would do:** it costs time every frame. Use events, delegates, or timers.
> - **Hard references from one feature's assets to another's:** they load together and tie the features to each other. Use soft references (`TSoftObjectPtr`) or Asset Manager IDs.
> - **Asset paths typed into C++:** they break when an asset moves. Use Data Assets, soft references set in data, or the Asset Manager.
> - **`GetAllActorsOfClass` in gameplay code:** it walks every actor in the world. Keep a list in a subsystem, or use events.

## 3. Change `docs/ARCHITECTURE.md`

Suggested defaults for pre-production (see "Suggested defaults" above).

**"Repo map":** the repo map lists only folders that exist, so add this as a marker under its table, and turn each line into a row when its folder is first created:

> TODO-DESIGN: confirm the planned layout:
> - `Source/<ProjectName>/`: the core module, code every feature may use. Owner system: Core. The agent may edit: Yes.
> - `Plugins/GameFeatures/<Feature>/`: one Game Feature plugin per feature, with its code, content, and data. Owner system: that feature. The agent may edit: Yes.
> - `Content/<ProjectName>/`: the project's own assets. Owner system: by folder. The agent may edit: Ask first (assets change through scripts or the owner's steps).
> - `Config/`: engine and project settings (`.ini`). Owner system: none. The agent may edit: Ask first.

**"Big rules",** examples:

> - Features never depend on each other. They talk through the core's interfaces, Gameplay Tags, and events.
> - The core never depends on a feature.
> - UI and rendering read game state and never write it.
> - For a multiplayer game: the server decides; clients send input.

**"Boundaries and layers":**

> - **How the rules are enforced:** the module lists in each `*.Build.cs` and the plugin lists in each `.uplugin`, checked at every phase gate. A module or plugin may list only what its layer may use.

## 4. Change the check settings

In `.agents/kit-settings.psd1`, add these lines inside the `@{ }`. If another add-on already set one of them, add to its list instead. With the game add-on, these replace its Godot example lines (its section 4).

```
ExtraAssetExtensions = @('.uasset', '.umap')
ExtraTextExtensions  = @('.uproject', '.uplugin', '.usf', '.ush')
ExtraCodeSkip        = @('*.generated.h', '*.Build.cs', '*.Target.cs', 'Intermediate/*', '*/Intermediate/*', 'Binaries/*',
    '*/Binaries/*', 'Saved/*', 'DerivedDataCache/*', 'Source/ThirdParty/*', 'Plugins/*/Source/ThirdParty/*')
```

- `.uasset` and `.umap` are Unreal's binary assets and maps, so the license check covers them.
- The text types let the doc check find placeholders in project, plugin, and shader files. `.ini`, `.cpp`, `.h`, and `.cs` are already on its list.
- `ExtraCodeSkip` keeps generated code, build output, and third-party source out of the Code check, and the `Build.cs` and `Target.cs` files too: their module lists repeat from plugin to plugin on purpose. Git normally ignores the build output already (section 6).
- **Each outside plugin** (one you didn't write) gets its folder added to `ExtraCodeSkip`, such as `'Plugins/<PluginName>/*'`, so the Code check doesn't treat its code as the project's.

## 5. Credits: the project's own assets and plugins

Every `.uasset` and `.umap` counts as an asset, and the license check treats any file inside a folder named `plugins` as third-party. So the project's own content and its own Game Feature plugins need a `CREDITS.md` entry, the same as any original work. Add one entry for them:

```
### <ProjectName>: own work
- Files: `Content/<ProjectName>/`, `Content/__ExternalActors__/<ProjectName>/`, `Content/__ExternalObjects__/<ProjectName>/`, `Plugins/GameFeatures/`
- Author: <the owner>
- License: the project's own
- Attribution: none required
- Added: YYYY-MM-DD
```

- The two `__External...__` folders hold the files One File Per Actor saves for the project's own levels (section 2). Check this: confirm the folder names after saving the first level.
- **Generated art.** The entry also covers what `/art` saves in these folders, so a generated asset there would pass with no "Generated with" entry. Once the art recipe names the folders `/art` saves to, list them as `ArtCreditFolders` in `.agents/kit-settings.psd1`, such as `ArtCreditFolders = @('Content/<ProjectName>/Generated/')`. Inside them, this entry no longer counts: each needs an entry for its folder or files.
- **Keep outside files out of these folders.** The entry covers everything in them, so a third-party asset copied in would pass unseen. Outside content packs go in their own folder under `Content/`, such as `Content/<PackName>/`, and outside plugins in `Plugins/<PluginName>/`, each with its own entry.
- **Why not change the vendor folders instead:** taking `plugins` off the vendor folder list would let every outside plugin pass with no entry.
- **Epic's content:** Lyra, Epic's sample game, shows the patterns in section 2 well. Copy its patterns, not its code or content. Lyra, Fab content, and Epic's samples and Starter Content come under Epic's own license terms, which aren't on rule 6's list, so using any of them needs the owner's OK first and its own `CREDITS.md` entry.

## 6. Git

**Git LFS.** `.uasset` and `.umap` files go to Git LFS. Git LFS has to be installed (https://git-lfs.com); run `git lfs install --local` once in the project after `git init`. With the game add-on, replace the Godot lines in the engine section of `.gitattributes` with these. Without it, add them to the end of the kit's `.gitattributes`:

```gitattributes
# Unreal Engine: assets and maps.
*.uasset filter=lfs diff=lfs merge=lfs -text
*.umap filter=lfs diff=lfs merge=lfs -text
# Once a second person edits assets, use these two lines instead. Binary assets
# can't be merged, so a lockable file is read-only until someone locks it
# (git lfs lock <file>). Locks don't separate two sessions in one clone.
# *.uasset filter=lfs diff=lfs merge=lfs -text lockable
# *.umap filter=lfs diff=lfs merge=lfs -text lockable
```

**`.gitignore`.** Add these lines, or the ones that are missing. They're based on GitHub's Unreal Engine template (https://github.com/github/gitignore, `UnrealEngine.gitignore`, CC0):

```gitignore
# Unreal Engine: build output, caches, and generated files
Binaries/*
Plugins/**/Binaries/*
Intermediate/*
Plugins/**/Intermediate/*
Saved/*
DerivedDataCache/*
*_BuiltData.uasset

# Builds: Build/ is ignored, except the per-platform PakBlacklist files and icons
Build/*
!Build/*/
Build/*/**
!Build/*/PakBlacklist*.txt
!Build/**/*.ico

# Compiled files
*.slo
*.lo
*.o
*.obj
*.gch
*.pch
*.so
*.dylib
*.dll
*.mod
*.lai
*.la
*.a
*.lib
*.exe
*.out
*.app
*.ipa

# Project and IDE files the engine generates
.vs/
.idea/
.vscode/
*.code-workspace
*.xcodeproj
*.xcworkspace
*.sln
*.slnx
*.suo
*.opensdf
*.sdf
*.VC.db
*.VC.opendb
.vsconfig

# Claude Code: personal settings
.claude/settings.local.json
```

- If the project commits prebuilt third-party libraries, such as `.dll` or `.lib` files in `Source/ThirdParty/`, add a `!` line for each so Git keeps them.
- `SourceArt/` is where GitHub's template expects source images that are left out; add `SourceArt/**/*.png` and `SourceArt/**/*.tga` if the project keeps one.

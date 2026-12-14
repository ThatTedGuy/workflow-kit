# Settings for the kit's checks in .agents/kit/tools/: check-credits.ps1,
# check-docs.ps1, and check-code.ps1 (art-list.ps1 reads the roadmap IDs too).
# This file belongs to the project: kit updates never change it.
#
# Every setting is optional, and one that's left out uses its built-in default.
# A setting replaces its default. Each list setting also has an Extra twin, such
# as ExtraAssetExtensions, that adds to the default instead. Uncomment only what
# this project changes. The defaults are at the top of each check script; if a
# default shown here differs, the script's is the one used.
#
# A setting name the checks don't know stops them, so a typo never passes quietly.
@{
    # --- Every check -------------------------------------------------------------

    # The name the checks give the owner in their messages.
    # Default: the name on AGENTS.md's "Owner:" line.
    # Owner = 'Sam'

    # --- License check (check-credits.ps1) ----------------------------------------

    # File types that need a CREDITS.md entry. Add the project's own binary types,
    # such as a tool's resource files, and every Git LFS type in .gitattributes.
    # Default: 3D models, images, audio, video, fonts, map data, and prebuilt
    # libraries (the full list is in check-credits.ps1).
    # ExtraAssetExtensions = @('.scn', '.res')

    # Other JSON package files that list packages under "dependencies", like
    # package.json, by path from the project root. Default: @()
    # ExtraJsonPackageFiles = @('Packages/manifest.json')

    # Packages that come with the platform or tool, by name prefix, so they need
    # no CREDITS.md entry. Default: @()
    # ExtraBuiltInPackages = @('com.example.builtin.')

    # Any file inside a folder with one of these names counts as third-party.
    # Default: @('addons', 'vendor', 'third_party', 'thirdparty', 'external', 'plugins')
    # ExtraVendorFolders = @()

    # Folders /art saves generated assets to. Inside them, an entry for a folder
    # above (such as an own-work entry for the whole content folder) doesn't count:
    # each needs an entry naming its art folder or the file. Default: @()
    # ArtCreditFolders = @('Content/Game/Props/Generated/')

    # --- Doc check (check-docs.ps1) -------------------------------------------------

    # The most AGENTS.md may hold, in bytes. Codex reads only its project_doc_max_bytes
    # (32768 by default) and drops the rest, so raise both together. Default: 32768
    # AgentsFileMaxBytes = 49152

    # Docs that must exist. Default: @('AGENTS.md', 'CREDITS.md', 'docs/DESIGN.md',
    # 'docs/ROADMAP_STATUS.md', 'docs/DECISIONS.md', 'docs/AFTER_V1.md')
    # ExtraRequiredDocs = @('docs/API_SPEC.md')

    # Placeholder kinds to count. Keep in step with "Placeholder kinds" in AGENTS.md.
    # Default: @('TODO-CONTENT')
    # PlaceholderKinds = @('TODO-NAME', 'TODO-TEXT')

    # Files that explain the placeholders rather than use them. Wildcards allowed.
    # Default: @('AGENTS.md', 'README.md', 'docs/DESIGN.md', 'docs/DECISIONS*.md',
    # 'docs/ROADMAP_STATUS.md', 'docs/plans/*', 'docs/qa/*', '.agents/*', '.claude/*')
    # ExtraPlaceholderSkip = @()

    # Files that explain TODO-DESIGN markers rather than use them. Wildcards allowed.
    # Default: @('.agents/*', '.claude/*', 'docs/plans/*', 'docs/qa/*', 'docs/DECISIONS*.md')
    # ExtraDesignMarkerSkip = @()

    # File types searched for placeholders and blanks. Default: Markdown, plain text,
    # and common code, data, and config types (the full list is in check-docs.ps1).
    # ExtraTextExtensions = @('.rb')

    # Roadmap IDs, as regexes. The defaults read Phase 1, Step 1.2, sub-step 1.2.3.
    # GateOfStepPattern finds the gate a step belongs to: its first group.
    # SubStepPattern    = '\d+\.\d+\.\d+'
    # StepWord          = 'Step'
    # StepPattern       = '\d+\.\d+'
    # GateWord          = 'Phase'
    # GatePattern       = '\d+'
    # GateOfStepPattern = '^(\d+)\.'

    # --- Code check (check-code.ps1) ------------------------------------------------
    # docs/CODE_STANDARDS.md says how to meet these limits. Change a number only
    # with the owner's OK and a docs/DECISIONS.md entry.

    # Longest file, in lines. Default: 500
    # MaxFileLines = 500

    # Longest function, in lines that aren't blank or only comments. Default: 60
    # MaxFunctionLines = 60

    # Longest line, in characters. A long link doesn't count. Default: 160
    # MaxLineLength = 160

    # Matching lines in a row that count as a duplicate, within a file or across
    # files. Blank lines, comments, braces, and imports don't count. 0 turns the
    # duplicate search off. Default: 6
    # MinDuplicateLines = 6

    # File types the code check reads. Default: common code types (the full list
    # is in check-code.ps1).
    # ExtraCodeExtensions = @('.vue')

    # Files the code check never reads, as wildcards from the project root.
    # Default: the kit's own scripts, prototypes/, addons/, vendor/, third_party/,
    # thirdparty/, external/, node_modules, and generated or minified files (the
    # full list is in check-code.ps1).
    # ExtraCodeSkip = @('src/generated/*')

    # Exceptions to the limits, each with the owner's OK and a docs/DECISIONS.md
    # entry saying why. 'path' lets that file past MaxFileLines; 'path: Name' lets
    # that function past MaxFunctionLines. Wildcards allowed. The check lists every
    # problem an exception skips. Default: @()
    # CodeLimitExceptions = @('src/parser/Grammar.cs', 'src/parser/Lexer.cs: NextToken')
}

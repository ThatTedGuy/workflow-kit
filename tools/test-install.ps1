# Tests tools/install.ps1 in a temp folder: a fresh install, its result,
# the refusals, and an update. -WithClaude also asks a headless Claude Code
# session in the test project what it loaded (uses a little usage).
#
# Run: pwsh -NoProfile -File tools/test-install.ps1 [-WithClaude] [-Keep]
# Windows PowerShell 5.1: powershell -NoProfile -ExecutionPolicy Bypass -File tools/test-install.ps1
# It tests whichever of the two runs it.

param(
    [switch]$WithClaude,
    [switch]$Keep
)

$ErrorActionPreference = 'Stop'
$KitRoot = Split-Path -Parent $PSScriptRoot
$Install = Join-Path $PSScriptRoot 'install.ps1'
$Answers = Join-Path $KitRoot 'tests/sample-answers.psd1'
$Skills = @('art', 'code', 'plan-it', 'pre-pro', 'qa-docreview', 'quick-fix', 'review-fix-commit', 'talk')
$Version = (Get-Content -LiteralPath (Join-Path $KitRoot 'VERSION') -Raw).Trim()

$base = Join-Path ([System.IO.Path]::GetTempPath()) 'kit-install-test'
if (Test-Path -LiteralPath $base) { Remove-Item -LiteralPath $base -Recurse -Force }
New-Item -ItemType Directory -Path $base | Out-Null
$project = Join-Path $base 'project'

# Child scripts run in the same PowerShell as this test (pwsh or Windows PowerShell),
# so one run tests one shell.
$PSExe = (Get-Process -Id $PID).Path
$PSArgs = @('-NoProfile')
if ($env:OS -eq 'Windows_NT') { $PSArgs += @('-ExecutionPolicy', 'Bypass') }

$script:failures = 0
function Check([string]$Name, [bool]$Ok, [string]$Detail = '') {
    if ($Ok) { Write-Output "  pass  $Name" }
    else { Write-Output "  FAIL  $Name $Detail"; $script:failures++ }
}
# Skips any personal profile unless a test names one, so results don't depend on the machine.
function Run-Install([string[]]$Arguments) {
    if ($Arguments -notcontains '-ProfilePath' -and $Arguments -notcontains '-Update') { $Arguments += '-SkipProfile' }
    $out = & $PSExe @PSArgs -File $Install @Arguments 2>&1 | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Output = $out }
}
# Keys use / on every system.
function Get-Hashes([string]$Folder) {
    $h = @{}
    $full = (Resolve-Path -LiteralPath $Folder).Path.TrimEnd('\', '/')
    foreach ($f in Get-ChildItem -LiteralPath $Folder -Recurse -Force -File) {
        $h[$f.FullName.Substring($full.Length + 1).Replace('\', '/')] = (Get-FileHash -LiteralPath $f.FullName).Hash
    }
    return $h
}

Write-Output "Test folder: $base"
Write-Output "Shell: $PSExe ($($PSVersionTable.PSEdition) $($PSVersionTable.PSVersion))"

Write-Output 'Fresh install'
$r = Run-Install @('-Project', $project, '-Answers', $Answers)
Check 'install succeeds' ($r.Code -eq 0) $r.Output
$files = @(Get-ChildItem -LiteralPath $project -Recurse -Force -File)
$left = @($files | Select-String -Pattern '\{\{' -List | ForEach-Object { $_.Path })
Check 'no {{ left anywhere' ($left.Count -eq 0) ($left -join ', ')
$disguised = @(Get-ChildItem -LiteralPath $project -Recurse -Force | Where-Object { $_.Name -like 'dot-*' -or $_.Name -like '*.template.md' })
Check 'no disguised names left' ($disguised.Count -eq 0) (($disguised | ForEach-Object { $_.Name }) -join ', ')
$claude = Get-Content -LiteralPath (Join-Path $project 'CLAUDE.md') -Raw
Check 'CLAUDE.md has the import line' ($claude -match '(?m)^@\.claude/kit/RULES\.md\s*$')
Check 'CLAUDE.md has the owner' ($claude -match 'Owner:\*\* Sam\.')
Check 'Kit settings get their defaults' (($claude -match 'Explanation level:\*\* beginner ') -and ($claude -match 'Token use:\*\* strict ') -and ($claude -match 'Multiple-choice questions:\*\* on '))
Check 'RULES.md installed' (Test-Path -LiteralPath (Join-Path $project '.claude/kit/RULES.md'))
Check '.gitattributes installed' (Test-Path -LiteralPath (Join-Path $project '.gitattributes'))
foreach ($doc in @('docs/CODE_STANDARDS.md', 'docs/LESSONS.md')) { Check "$doc installed" (Test-Path -LiteralPath (Join-Path $project $doc)) }
Check 'CLAUDE.md points to the code standards' ($claude -match 'docs/CODE_STANDARDS\.md')
Check 'CLAUDE.md has the Code check row' ($claude -match '(?m)^\| Code check \| `pwsh -NoProfile -File \.claude/kit/tools/check-code\.ps1`')
$settingsJson = $null
try { $settingsJson = Get-Content -LiteralPath (Join-Path $project '.claude/settings.json') -Raw | ConvertFrom-Json } catch { }
Check '.claude/settings.json parses, with both keys' ($settingsJson -and $settingsJson.autoMemoryEnabled -eq $false -and $settingsJson.autoCompactWindow -eq 400000)
Check 'VERSION written' ((Get-Content -LiteralPath (Join-Path $project '.claude/kit/VERSION') -Raw).Trim() -eq $Version)
foreach ($s in $Skills) {
    $skill = Join-Path $project ".claude/skills/$s/SKILL.md"
    $ok = (Test-Path -LiteralPath $skill) -and ((Get-Content -LiteralPath $skill -TotalCount 5) -contains "name: $s")
    Check "command /$s present" $ok
}

Write-Output 'Doc check in the installed project'
Push-Location $project
$doc = & $PSExe @PSArgs -File '.claude/kit/tools/check-docs.ps1' 2>&1 | Out-String
$docCode = $LASTEXITCODE
Pop-Location
Check 'doc check passes' ($docCode -eq 0) $doc
$doc.TrimEnd() -split '\r?\n' | ForEach-Object { Write-Output "        $_" }

Write-Output '/talk guard in the installed project'
# Exit 0 lets the tool call run; exit 2 blocks it.
$guard = Join-Path $project '.claude/kit/tools/talk-guard.ps1'
$env:CLAUDE_PROJECT_DIR = $project
$guardCases = @(
    @(2, 'blocks a code edit', @{ tool_name = 'Edit'; tool_input = @{ file_path = (Join-Path $project 'src/main.py') } }),
    @(2, 'blocks a DESIGN.md write', @{ tool_name = 'Write'; tool_input = @{ file_path = (Join-Path $project 'docs/DESIGN.md') } }),
    @(2, 'blocks a path that climbs out', @{ tool_name = 'Edit'; tool_input = @{ file_path = (Join-Path $project 'docs/../src/AFTER_V1.md') } }),
    @(2, 'blocks shell commands', @{ tool_name = 'Bash'; tool_input = @{ command = 'ls' } }),
    @(0, 'allows the parking lot', @{ tool_name = 'Edit'; tool_input = @{ file_path = (Join-Path $project 'docs/AFTER_V1.md') } }),
    @(0, 'allows the decision log, relative', @{ tool_name = 'Write'; tool_input = @{ file_path = 'docs/DECISIONS.md' } }),
    @(0, 'allows the asset list', @{ tool_name = 'Edit'; tool_input = @{ file_path = (Join-Path $project 'docs/art/ASSET_LIST.md') } }),
    @(0, 'allows an asset list group file', @{ tool_name = 'Edit'; tool_input = @{ file_path = 'docs/art/assets/x.md' } }),
    @(2, 'blocks a subfolder of the group files', @{ tool_name = 'Write'; tool_input = @{ file_path = 'docs/art/assets/old/x.md' } }),
    @(2, 'blocks a non-Markdown file there', @{ tool_name = 'Write'; tool_input = @{ file_path = 'docs/art/assets/x.png' } }),
    @(2, 'blocks the recipe', @{ tool_name = 'Edit'; tool_input = @{ file_path = 'docs/art/RECIPE.md' } }),
    @(0, 'allows reading', @{ tool_name = 'Read'; tool_input = @{ file_path = (Join-Path $project 'src/main.py') } })
)
# The guard writes its reason to stderr, which Windows PowerShell turns into an error under 'Stop'.
$ErrorActionPreference = 'Continue'
foreach ($c in $guardCases) {
    $null = ($c[2] | ConvertTo-Json -Compress) | & $PSExe @PSArgs -File $guard 2>&1
    Check "guard $($c[1])" ($LASTEXITCODE -eq $c[0]) "(exit $LASTEXITCODE)"
}
$ErrorActionPreference = 'Stop'
Remove-Item Env:CLAUDE_PROJECT_DIR

Write-Output 'Refusals'
$r = Run-Install @('-Project', $project, '-Answers', $Answers)
Check 'refuses a folder with CLAUDE.md' ($r.Code -ne 0 -and $r.Output -match 'already has')
$partial = Join-Path $base 'partial.psd1'
"@{ OWNER = 'Sam' }" | Set-Content -LiteralPath $partial -Encoding ascii
$empty = Join-Path $base 'empty'
$r = Run-Install @('-Project', $empty, '-Answers', $partial)
Check 'refuses missing answers, writes nothing' ($r.Code -ne 0 -and -not (Test-Path -LiteralPath $empty)) $r.Output
$r = Run-Install @('-Project', $empty, '-Update')
Check 'update refuses a non-kit folder' ($r.Code -ne 0)
$badSetting = Join-Path $base 'bad-setting.psd1'
(Get-Content -LiteralPath $Answers -Raw) -replace '# EXPLANATION_LEVEL\s*=', 'EXPLANATION_LEVEL =' -replace "'beginner'", "'expert'" |
    Set-Content -LiteralPath $badSetting -Encoding ascii
$r = Run-Install @('-Project', $empty, '-Answers', $badSetting)
Check 'refuses a setting value it does not know' ($r.Code -ne 0 -and $r.Output -match 'EXPLANATION_LEVEL' -and -not (Test-Path -LiteralPath $empty)) $r.Output
$r = Run-Install @('-Project', $empty, '-Answers', $Answers, '-AddOns', 'nosuch')
Check 'refuses an add-on it does not know' ($r.Code -ne 0 -and $r.Output -match 'nosuch' -and -not (Test-Path -LiteralPath $empty)) $r.Output
$r = Run-Install @('-Project', $empty, '-Answers', $Answers, '-AddOns', 'game')
Check 'refuses an add-on without the one it needs' ($r.Code -ne 0 -and $r.Output -match 'creative-content' -and -not (Test-Path -LiteralPath $empty)) $r.Output
$hasSettings = Join-Path $base 'has-settings'
New-Item -ItemType Directory -Path (Join-Path $hasSettings '.claude') | Out-Null
Set-Content -LiteralPath (Join-Path $hasSettings '.claude/settings.json') -Value '{ "model": "mine" }' -Encoding ascii
$r = Run-Install @('-Project', $hasSettings, '-Answers', $Answers)
$kept = (Get-Content -LiteralPath (Join-Path $hasSettings '.claude/settings.json') -Raw).Trim()
Check 'keeps a project''s own .claude/settings.json and says what to add' ($r.Code -eq 0 -and $kept -eq '{ "model": "mine" }' -and
    $r.Output -match 'Kept the project''s own \.claude/settings\.json' -and $r.Output -match 'autoCompactWindow') $r.Output

Write-Output 'Add-ons and profile'
$withAddons = Join-Path $base 'with-addons'
$r = Run-Install @('-Project', $withAddons, '-Answers', $Answers, '-AddOns', 'creative-content,game')
Check 'install with add-ons succeeds' ($r.Code -eq 0) $r.Output
Check 'add-on files copied' (Test-Path -LiteralPath (Join-Path $withAddons 'docs/LORE_BIBLE.md'))
Check 'add-on file replaces the template''s' ((Get-Content -LiteralPath (Join-Path $withAddons '.gitattributes') -Raw) -match 'filter=lfs')
Check 'CLAUDE.md lists the add-ons' ((Get-Content -LiteralPath (Join-Path $withAddons 'CLAUDE.md') -Raw) -match 'Add-ons:\*\* `creative-content`, `game`\.')
Push-Location $withAddons
$doc = & $PSExe @PSArgs -File '.claude/kit/tools/check-docs.ps1' 2>&1 | Out-String
Pop-Location
Check 'doc check passes with add-ons' ($LASTEXITCODE -eq 0) $doc
foreach ($set in @('creative-content,game,unreal', 'unreal')) {
    $dir = Join-Path $base ('addons-' + ($set -replace ',', '-'))
    $r = Run-Install @('-Project', $dir, '-Answers', $Answers, '-AddOns', $set)
    Push-Location $dir
    $doc = & $PSExe @PSArgs -File '.claude/kit/tools/check-docs.ps1' 2>&1 | Out-String
    Pop-Location
    Check "install with $set succeeds and its doc check passes" ($r.Code -eq 0 -and $LASTEXITCODE -eq 0) ($r.Output + $doc)
}
$noOwner = Join-Path $base 'no-owner.psd1'
(Get-Content -LiteralPath $Answers) | Where-Object { $_ -notmatch '^\s*OWNER\s*=' } | Set-Content -LiteralPath $noOwner -Encoding ascii
$fromProfile = Join-Path $base 'from-profile'
$r = Run-Install @('-Project', $fromProfile, '-Answers', $noOwner, '-ProfilePath', (Join-Path $KitRoot 'personal/example.psd1'))
$claudeP = if (Test-Path -LiteralPath (Join-Path $fromProfile 'CLAUDE.md')) { Get-Content -LiteralPath (Join-Path $fromProfile 'CLAUDE.md') -Raw } else { '' }
Check 'profile fills the owner and add-ons' ($r.Code -eq 0 -and $claudeP -match 'Owner:\*\* Sam\.' -and $claudeP -match 'Add-ons:\*\* `creative-content`\.') $r.Output
$r = Run-Install @('-Project', (Join-Path $base 'no-profile'), '-Answers', $noOwner)
Check 'without a profile, a missing owner stops install' ($r.Code -ne 0 -and $r.Output -match 'OWNER') $r.Output

Write-Output 'Update'
# Fake an older project: an edited kit file, a file the kit dropped, an old
# version, plus project-owned changes that must survive.
Add-Content -LiteralPath (Join-Path $project '.claude/kit/RULES.md') -Value 'local edit'
Set-Content -LiteralPath (Join-Path $project '.claude/kit/dropped.txt') -Value 'old kit file'
[System.IO.File]::WriteAllText((Join-Path $project '.claude/kit/VERSION'), "0.9.0`n")
New-Item -ItemType Directory -Path (Join-Path $project '.claude/skills/mine') | Out-Null
Set-Content -LiteralPath (Join-Path $project '.claude/skills/mine/SKILL.md') -Value "---`nname: mine`n---`nProject skill."
Add-Content -LiteralPath (Join-Path $project 'CLAUDE.md') -Value 'Project note.'
# A 1.3.0 project has none of 1.4.0's project-owned files, and no Code check row.
foreach ($f in @('docs/CODE_STANDARDS.md', 'docs/LESSONS.md', '.claude/settings.json')) { Remove-Item -LiteralPath (Join-Path $project $f) }
# Nor the /art skill, which came later.
Remove-Item -LiteralPath (Join-Path $project '.claude/skills/art') -Recurse
$claudePath = Join-Path $project 'CLAUDE.md'
(Get-Content -LiteralPath $claudePath) | Where-Object { $_ -notmatch '^\| Code check \|' } | Set-Content -LiteralPath $claudePath -Encoding utf8
$before = Get-Hashes $project
$r = Run-Install @('-Project', $project, '-Update')
Check 'update succeeds' ($r.Code -eq 0) $r.Output
Check 'update prints the changelog' ($r.Output -match "## $([regex]::Escape($Version))")
$after = Get-Hashes $project
$templateRules = (Get-FileHash -LiteralPath (Join-Path $KitRoot 'template/dot-claude/kit/RULES.md')).Hash
Check 'kit-owned file replaced' ($after['.claude/kit/RULES.md'] -eq $templateRules)
Check 'dropped kit file removed' (-not $after.ContainsKey('.claude/kit/dropped.txt'))
Check 'update adds a new kit skill folder' (Test-Path -LiteralPath (Join-Path $project '.claude/skills/art/recipe-template.md'))
Check 'VERSION updated' ((Get-Content -LiteralPath (Join-Path $project '.claude/kit/VERSION') -Raw).Trim() -eq $Version)
$kitOwned = '^\.claude/(kit/|skills/(' + ($Skills -join '|') + ')/)'
$changed = @($before.Keys | Where-Object { $_ -notmatch $kitOwned -and $before[$_] -ne $after[$_] })
Check 'project-owned files unchanged' ($changed.Count -eq 0) ($changed -join ', ')
Check 'update adds no project-owned files' (-not (Test-Path -LiteralPath (Join-Path $project 'docs/CODE_STANDARDS.md')))
Push-Location $project
$doc = & $PSExe @PSArgs -File '.claude/kit/tools/check-docs.ps1' 2>&1 | Out-String
Pop-Location
Check 'doc check passes in an updated older project' ($LASTEXITCODE -eq 0) $doc

Write-Output 'License hook (Git pre-commit)'
# Git writes progress to stderr, which Windows PowerShell turns into an error under 'Stop'.
$ErrorActionPreference = 'Continue'
function Git-Commit([string]$Message) {
    $out = git -C $project -c commit.gpgsign=false commit -q -m $Message 2>&1 | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Output = $out }
}
git -C $project init -q 2>&1 | Out-Null
git -C $project config user.name 'Kit Test'
git -C $project config user.email 'kit-test@example.invalid'
git -C $project config core.hooksPath .githooks
git -C $project add -A 2>&1 | Out-Null
$r = Git-Commit 'Initial commit'
Check 'first commit passes' ($r.Code -eq 0) $r.Output
New-Item -ItemType Directory -Path (Join-Path $project 'art') | Out-Null
[System.IO.File]::WriteAllBytes((Join-Path $project 'art/logo.png'), [byte[]](137, 80, 78, 71))
git -C $project add art/logo.png 2>&1 | Out-Null
$r = Git-Commit 'Add logo'
Check 'blocks an asset with no credit' ($r.Code -ne 0 -and $r.Output -match 'art/logo\.png' -and $r.Output -match 'How to fix') $r.Output
Add-Content -LiteralPath (Join-Path $project 'CREDITS.md') -Value "`n## Logo`n`n- Files: ``art/logo.png```n- License: CC0`n"
$r = Git-Commit 'Add logo'
Check 'still blocks while CREDITS.md is unstaged' ($r.Code -ne 0) $r.Output
git -C $project add CREDITS.md 2>&1 | Out-Null
[System.IO.File]::WriteAllBytes((Join-Path $project 'art/other.png'), [byte[]](137, 80, 78, 71))
$r = Git-Commit 'Add logo'
Check 'passes with the entry staged, ignoring unstaged files' ($r.Code -eq 0) $r.Output

Write-Output 'Code check'
# Its own project, so the samples meet no other code. The samples are in tests/code-check/.
$codeProject = Join-Path $base 'code-project'
$r = Run-Install @('-Project', $codeProject, '-Answers', $Answers)
Check 'install for the code check succeeds' ($r.Code -eq 0) $r.Output
$src = Join-Path $codeProject 'src'
New-Item -ItemType Directory -Path $src | Out-Null
Copy-Item -Path (Join-Path $KitRoot 'tests/code-check/sample.*') -Destination $src
git -C $codeProject init -q 2>&1 | Out-Null
git -C $codeProject config user.name 'Kit Test'
git -C $codeProject config user.email 'kit-test@example.invalid'
function Run-CodeCheck([string]$Settings, [switch]$All) {
    Set-Content -LiteralPath (Join-Path $codeProject '.claude/kit-settings.psd1') -Value "@{ $Settings }" -Encoding ascii
    $codeArgs = @('-File', (Join-Path $codeProject '.claude/kit/tools/check-code.ps1'))
    if ($All) { $codeArgs += '-All' }
    $out = & $PSExe @PSArgs @codeArgs 2>&1 | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Output = $out }
}
function Write-Lines([string]$Name, [string[]]$Lines) { Set-Content -LiteralPath (Join-Path $src $Name) -Value $Lines -Encoding ascii }

$r = Run-CodeCheck ''
Check 'clean code passes' ($r.Code -eq 0 -and $r.Output -match 'PASSED') $r.Output
$r = Run-CodeCheck 'MaxFunctionLines = 4'
$names = @([regex]::Matches($r.Output, 'function (\S+) is') | ForEach-Object { $_.Groups[1].Value } | Sort-Object)
$expected = @('AMyActor::CountItems', 'Describe', 'Describe', 'first_word', 'Get-Greeting', 'load_items', 'parseItems', 'wrapped_signature')
Check 'finds the long function in each language, and only those' (($names -join ',') -eq ($expected -join ',')) $r.Output

Write-Lines 'long.py' (@(1..520) | ForEach-Object { "value_$_ = $_" })
Write-Lines 'big.ts' (@('export function bigOne(): number {', '  let total = 0;') + (@(1..65) | ForEach-Object { "  total += $_;" }) + @('  return total;', '}'))
Write-Lines 'wide.ts' @(('export const wide = "' + ('a' * 150) + '";'))
$block = @(1..7) | ForEach-Object { "  const a$_ = input * $_;" }
Write-Lines 'copy-a.ts' (@('export function copyA(input: number): number {') + $block + @('  return a7;', '}'))
Write-Lines 'copy-b.ts' (@('export function copyB(input: number): number {') + $block + @('  return a1;', '}'))
Write-Lines 'a-solo.ts' (@('export function solo(input: number): number {') + (@(1..7) | ForEach-Object { "  const s$_ = input - $_;" }) + @('  return s7;', '}'))
$r = Run-CodeCheck ''
Check 'fails a long file' ($r.Code -eq 1 -and $r.Output -match 'src/long\.py:1\s+file is 520 lines \(limit 500\)') $r.Output
Check 'fails a long function' ($r.Output -match 'src/big\.ts:1\s+function bigOne is 67 lines \(limit 60\)') $r.Output
Check 'fails a long line' ($r.Output -match 'src/wide\.ts:1\s+line is 173 characters \(limit 160\)') $r.Output
Check 'fails a duplicated block' ($r.Output -match 'src/copy-a\.ts:2\s+lines 2-8, 7 lines, repeat src/copy-b\.ts:2') $r.Output
$r = Run-CodeCheck "CodeLimitExceptions = @('src/long.py', 'src/big.ts: bigOne')"
$parts = $r.Output -split 'Skipped by CodeLimitExceptions'
Check 'skips listed exceptions and prints them' ($parts.Count -eq 2 -and $parts[0] -notmatch 'long\.py|bigOne' -and
    $parts[1] -match 'src/long\.py' -and $parts[1] -match 'function bigOne') $r.Output
$r = Run-CodeCheck 'MaxFileLine = 10'
Check 'stops on an unknown setting' ($r.Code -eq 1 -and $r.Output -match 'could not run' -and $r.Output -match 'MaxFileLine') $r.Output
$r = Run-CodeCheck "MaxFileLines = 'many'"
Check 'stops on a limit that is not a number' ($r.Code -eq 1 -and $r.Output -match 'MaxFileLines .* whole number') $r.Output

git -C $codeProject add -A 2>&1 | Out-Null
git -C $codeProject -c commit.gpgsign=false commit -q -m 'Code samples' 2>&1 | Out-Null
$r = Run-CodeCheck ''
Check 'changed-files mode passes with nothing changed' ($r.Code -eq 0 -and $r.Output -match 'Checked 0 code files') $r.Output
$r = Run-CodeCheck '' -All
Check '-All checks every file' ($r.Code -eq 1 -and $r.Output -match 'file is 520 lines' -and $r.Output -match 'function bigOne') $r.Output
$bigPath = Join-Path $src 'big.ts'
(Get-Content -LiteralPath $bigPath) -replace 'total \+= 3;', 'total += 33;' | Set-Content -LiteralPath $bigPath -Encoding ascii
$r = Run-CodeCheck ''
Check 'a problem that was already there and did not grow is older code' ($r.Code -eq 0 -and
    $r.Output -match 'Already in older code[\s\S]*function bigOne is 67') $r.Output
(Get-Content -LiteralPath $bigPath) -replace 'total \+= 65;', "total += 65;`n  total += 999;" | Set-Content -LiteralPath $bigPath -Encoding ascii
$r = Run-CodeCheck ''
Check 'a problem that grew fails' ($r.Code -eq 1 -and $r.Output -match 'Problems in the new work[\s\S]*function bigOne is 68') $r.Output
git -C $codeProject checkout -q -- src/big.ts 2>&1 | Out-Null
Copy-Item -LiteralPath (Join-Path $src 'copy-a.ts') -Destination (Join-Path $src 'copy-c.ts')
$r = Run-CodeCheck ''
Check 'a new copy of committed code fails' ($r.Code -eq 1 -and $r.Output -match 'src/copy-c\.ts:1\s+lines 1-9, 9 lines, repeat src/copy-a\.ts:1') $r.Output
# The original changed too, and sorts first: the copy is still new work.
Add-Content -LiteralPath (Join-Path $src 'a-solo.ts') -Value '// touched'
Copy-Item -LiteralPath (Join-Path $src 'a-solo.ts') -Destination (Join-Path $src 'z-solo.ts')
$r = Run-CodeCheck ''
$newPart = ($r.Output -split 'Already in older code')[0]
Check 'a new copy fails when its original changed too' ($r.Code -eq 1 -and $newPart -match 'src/a-solo\.ts:1\s+lines 1-9, 9 lines, repeat src/z-solo\.ts:1') $r.Output

Write-Output 'Art scripts'
# Their own project, in production, with the samples from tests/art/.
$artProject = Join-Path $base 'art-project'
$r = Run-Install @('-Project', $artProject, '-Answers', $Answers)
Check 'install for the art scripts succeeds' ($r.Code -eq 0) $r.Output
$samples = Join-Path $KitRoot 'tests/art'
function Run-Art([string[]]$ArtArgs) {
    Push-Location $artProject
    $out = & $PSExe @PSArgs -File '.claude/kit/tools/art-list.ps1' @ArtArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
    Pop-Location
    return [pscustomobject]@{ Code = $code; Output = $out }
}
$r = Run-Art @('-Next', '1.1.1')
Check 'helper says when there is no asset list yet' ($r.Code -eq 0 -and $r.Output -match 'No asset list yet') $r.Output
$artDocs = Join-Path $artProject 'docs/art'
New-Item -ItemType Directory -Path (Join-Path $artDocs 'assets') -Force | Out-Null
$index = Get-Content -LiteralPath (Join-Path $artProject '.claude/skills/art/asset-list-template.md') -Encoding UTF8
$index += @('| Farmhouse kitchen | [assets/kitchen.md](assets/kitchen.md) | 9 |', '| Pantry | [assets/pantry.md](assets/pantry.md) | 3 |')
Set-Content -LiteralPath (Join-Path $artDocs 'ASSET_LIST.md') -Value $index -Encoding utf8
Copy-Item -Path (Join-Path $samples 'kitchen.md'), (Join-Path $samples 'pantry.md') -Destination (Join-Path $artDocs 'assets')
$r = Run-Art @('-Check')
Check 'a list made from the template passes -Check' ($r.Code -eq 0 -and $r.Output -match 'PASSED: 12 rows in 2 group') $r.Output
$r = Run-Art @('-Next', '1.1.1', '-Count', '3')
Check '-Next puts rows waiting for review first, then rows to make' ($r.Output -match '(?s)Waiting for review.*kitchen chair.*To make \(2\).*fridge.*cereal box' -and
    $r.Output -notmatch 'wall clock' -and $r.Output -match 'after this batch: 2') $r.Output
$r = Run-Art @('-Next', '1.1.1')
Check '-Next uses the default batch size' ($r.Output -match 'batch size 10' -and $r.Output -match 'oven \| stove' -and $r.Output -match 'after this batch: 0') $r.Output
$artClaude = Join-Path $artProject 'CLAUDE.md'
(Get-Content -LiteralPath $artClaude) -replace '\*\*Art batch size:\*\* 10', '**Art batch size:** 2' | Set-Content -LiteralPath $artClaude -Encoding utf8
$r = Run-Art @('-Next', '1.1.1')
Check '-Next reads "Art batch size" from CLAUDE.md' ($r.Output -match 'batch size 2' -and $r.Output -match 'fridge' -and $r.Output -notmatch 'cereal box') $r.Output
$r = Run-Art @('-Find', 'CAN')
Check '-Find matches names, ignoring case, with file and line' ($r.Output -match 'docs/art/assets/pantry\.md:7\s+\[Pantry\] milk can') $r.Output
$r = Run-Art @('-Status', 'on hold')
Check '-Status lists rows by status' ($r.Output -match ': 1' -and $r.Output -match 'spice rack') $r.Output
$r = Run-Art @('-Status', 'done')
Check '-Status refuses an unknown status' ($r.Code -eq 1) $r.Output
$r = Run-Art @('-Summary', '1.1.1')
Check '-Summary: art not finished while rows are to make or waiting' ($r.Output -match 'to make: 4' -and $r.Output -match 'Art finished: no') $r.Output
$r = Run-Art @('-Summary', '1.1.2')
Check '-Summary: finished, naming the rows that do not block' ($r.Output -match 'cut: 1 \(pantry shelf\)' -and
    $r.Output -match 'sketch: 1 \(flour sack\)' -and $r.Output -match 'Art finished: yes') $r.Output
Add-Content -LiteralPath (Join-Path $artDocs 'assets/pantry.md') -Value @(
    '| fridge | prop model | - | - | 9.9.9 | done | x | - | - | - |')
Set-Content -LiteralPath (Join-Path $artDocs 'assets/yard.md') -Value @('# Yard', '', '| Name | Status |', '| --- | --- |') -Encoding utf8
$r = Run-Art @('-Check')
Check '-Check finds each format problem' ($r.Code -eq 1 -and $r.Output -match 'pantry\.md:10\s+name "fridge" is also used' -and
    $r.Output -match 'unknown status "done"' -and $r.Output -match 'tries "x"' -and $r.Output -match 'sub-step "9\.9\.9" is not in' -and
    $r.Output -match 'says docs/art/assets/pantry\.md has 3 rows; it has 4' -and $r.Output -match 'yard\.md\s+is not in the contents' -and
    $r.Output -match 'yard\.md:3\s+table has no column: Kind') $r.Output

$scratch = Join-Path $artProject '.art-scratch'
New-Item -ItemType Directory -Path $scratch | Out-Null
Copy-Item -Path (Join-Path $samples '*') -Include '*.png', '*.wav', '*.webm' -Destination $scratch
$csv = Join-Path $scratch 'sheet.csv'
Set-Content -LiteralPath $csv -Encoding utf8 -Value @('Number,Label,File,Flag', '1,crate,.art-scratch/crate.png,', '2,creak,.art-scratch/creak.wav,',
    '3,"spin, sign",.art-scratch/spin.webm,Stray text on frame 4')
function Run-Sheet {
    Push-Location $artProject
    $sheetArgs = @('-List', '.art-scratch/sheet.csv', '-Out', '.art-scratch/sheet.html', '-Note', 'These are sketches.')
    $out = & $PSExe @PSArgs -File '.claude/kit/tools/contact-sheet.ps1' @sheetArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
    Pop-Location
    $html = Get-Content -LiteralPath (Join-Path $scratch 'sheet.html') -Raw -Encoding UTF8
    return [pscustomobject]@{ Code = $code; Output = $out; Html = $html }
}
$r = Run-Sheet
Check 'contact sheet: an image, a sound and a clip, numbered and linked' ($r.Code -eq 0 -and $r.Html -match '<img src="crate\.png"' -and
    $r.Html -match '<audio controls[^>]*src="creak\.wav"' -and $r.Html -match '<video controls[^>]*src="spin\.webm"' -and
    $r.Html -match '<span class="num">3</span> spin, sign' -and $r.Html -match 'Stray text on frame 4' -and $r.Html -match 'These are sketches') $r.Output
Add-Content -LiteralPath $csv -Value '4,gone,.art-scratch/gone.png,'
$r = Run-Sheet
Check 'contact sheet: a missing file is flagged and fails' ($r.Code -eq 1 -and $r.Output -match '4 \.art-scratch/gone\.png' -and $r.Html -match 'File not found') $r.Output
Write-Output 'Art checks: doc check and license check'
function Run-ArtDoc {
    Push-Location $artProject
    $out = & $PSExe @PSArgs -File '.claude/kit/tools/check-docs.ps1' 2>&1 | Out-String
    $code = $LASTEXITCODE
    Pop-Location
    return [pscustomobject]@{ Code = $code; Output = $out }
}
$r = Run-ArtDoc
Check 'doc check fails on asset list problems' ($r.Code -eq 1 -and $r.Output -match 'Asset list: docs/art/assets/pantry\.md:10\s+unknown status') $r.Output
Remove-Item -LiteralPath (Join-Path $artDocs 'assets/yard.md')
Copy-Item -LiteralPath (Join-Path $samples 'pantry.md') -Destination (Join-Path $artDocs 'assets') -Force
$r = Run-ArtDoc
Check 'doc check passes with a good asset list' ($r.Code -eq 0 -and $r.Output -match '\[OK\]\s+Asset list: 12 rows in 2 group') $r.Output
$artStatus = Join-Path $artProject 'docs/ROADMAP_STATUS.md'
$statusText = (Get-Content -LiteralPath $artStatus -Raw -Encoding UTF8) -replace '\*\*Stage:\*\* Pre-production', '**Stage:** Production'
function Set-ArtStatus([string]$Next, [string]$ArtLine, [switch]$Tick) {
    $t = $statusText -replace '\*\*Next sub-step:\*\*[^\r\n]*', ("**Next sub-step:** $Next" + $(if ($ArtLine) { "`n`n**Art in progress:** $ArtLine" }))
    if ($Tick) { $t = $t -replace '- \[ \] 1\.1\.1 ', '- [x] 1.1.1 ' }
    [System.IO.File]::WriteAllText($artStatus, $t)
}
Set-ArtStatus '1.1.1'
$r = Run-ArtDoc
Check 'without the line, "Next sub-step" is still the first open one' ($r.Code -eq 0 -and $r.Output -match 'next sub-step is 1\.1\.1') $r.Output
Set-ArtStatus '1.1.2 (/plan-it 1.1.2)' '1.1.1'
$r = Run-ArtDoc
Check 'a valid "Art in progress" line passes' ($r.Code -eq 0 -and $r.Output -match 'next sub-step is 1\.1\.2, art in progress: 1\.1\.1') $r.Output
Set-ArtStatus '1.1.1' '1.1.1'
$r = Run-ArtDoc
Check '"Next sub-step" must skip the sub-steps on the line' ($r.Code -eq 1 -and $r.Output -match 'first open one not on the "Art in progress" line is 1\.1\.2') $r.Output
Set-ArtStatus '1.1.2' '1.1.1' -Tick
$r = Run-ArtDoc
Check 'a ticked sub-step on the line fails' ($r.Code -eq 1 -and $r.Output -match '1\.1\.1 is on the "Art in progress" line but is ticked') $r.Output

git -C $artProject init -q 2>&1 | Out-Null
git -C $artProject config user.name 'Kit Test'
git -C $artProject config user.email 'kit-test@example.invalid'
Add-Content -LiteralPath (Join-Path $artProject '.gitignore') -Value '.art-scratch/'
Add-Content -LiteralPath (Join-Path $artProject 'CREDITS.md') -Value "`n## Own work`n`n- Files: ``Content/```n- License: owner's own work`n"
git -C $artProject add -A 2>&1 | Out-Null
git -C $artProject -c commit.gpgsign=false commit -q -m 'Art project' 2>&1 | Out-Null
$generated = Join-Path $artProject 'Content/Props/Generated'
New-Item -ItemType Directory -Path $generated -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $samples 'crate.png') -Destination $generated
function Run-ArtCredits([string]$Settings) {
    Set-Content -LiteralPath (Join-Path $artProject '.claude/kit-settings.psd1') -Value "@{ $Settings }" -Encoding ascii
    $out = & $PSExe @PSArgs -File (Join-Path $artProject '.claude/kit/tools/check-credits.ps1') 2>&1 | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Output = $out }
}
$r = Run-ArtCredits ''
Check 'without ArtCreditFolders, a broad own-work entry covers a generated file' ($r.Code -eq 0) $r.Output
$r = Run-ArtCredits "ArtCreditFolders = @('Content/Props/Generated')"
Check 'in an art folder, a broad entry no longer covers it' ($r.Code -eq 1 -and $r.Output -match 'Content/Props/Generated/crate\.png\s+\(asset file in art folder') $r.Output
Add-Content -LiteralPath (Join-Path $artProject 'CREDITS.md') -Value "`n## Generated props`n`n- Files: ``Content/Props/Generated/```n- Generated with: a test tool`n- License: CC0`n"
$r = Run-ArtCredits "ArtCreditFolders = @('Content/Props/Generated/')"
Check 'an entry for the art folder covers it' ($r.Code -eq 0) $r.Output
$ErrorActionPreference = 'Stop'

if ($WithClaude) {
    Write-Output 'Headless Claude Code session in the test project'
    $exe = (Get-Command claude -ErrorAction SilentlyContinue).Source
    if (-not $exe -and $env:APPDATA) {
        $exe = Get-ChildItem -Path (Join-Path $env:APPDATA 'Claude/claude-code') -Recurse -Filter 'claude.exe' -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
    if (-not $exe) { Check 'claude found' $false 'no claude on PATH or in the desktop app' }
    else {
        $prompt = 'Answer from your context only, without tools. Line 1: the project owner named in your project instructions. Line 2: YES if your instructions include the text "This file is kit-owned", else NO. Then every slash command or skill defined in this project''s .claude/skills folder, one name per line, and nothing else.'
        Push-Location $project
        $answer = & $exe -p $prompt --model haiku --max-turns 1 2>&1 | Out-String
        Pop-Location
        $answer.TrimEnd() -split '\r?\n' | ForEach-Object { Write-Output "        $_" }
        if ($answer -match 'Not logged in|/login') {
            Write-Output '  skip  headless session: this claude is not signed in. Run it once and use /login, or check in the desktop app (README, "Testing the kit").'
        }
        else {
            Check 'session names the owner' ($answer -match 'Sam')
            Check 'session loaded RULES.md through the import' ($answer -match 'YES')
            foreach ($s in $Skills + @('mine')) { Check "session sees /$s" ($answer -match "(?m)^\W*/?$([regex]::Escape($s))\W*$") }
        }
    }
}

if (-not $Keep) { Remove-Item -LiteralPath $base -Recurse -Force }
if ($script:failures -gt 0) { Write-Output "FAIL: $script:failures check(s) failed."; exit 1 }
Write-Output 'OK: every install check passed.'
exit 0

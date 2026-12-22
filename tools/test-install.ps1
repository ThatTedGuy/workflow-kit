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
$Skills = @('art', 'code', 'plan-it', 'pre-pro', 'qa-docreview', 'quick-fix', 'replan', 'review-fix-commit', 'talk')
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
# ReadAllText reads UTF-8 in both shells; Get-Content in Windows PowerShell 5.1 would read ANSI.
$agents = [System.IO.File]::ReadAllText((Join-Path $project 'AGENTS.md'))
$templateRules = [System.IO.File]::ReadAllText((Join-Path $KitRoot 'template/AGENTS.kit-rules.md')).TrimEnd()
# The kit rules block: the lines between the start marker's line and the end marker.
function Get-RulesBlock([string]$Text) {
    if ($Text -match '(?s)<!-- kit-rules:start[^\n]*\n(.*?)\n<!-- kit-rules:end -->') { return $Matches[1] -replace '\r', '' } else { return $null }
}
function Remove-RulesBlock([string]$Text) { return ($Text -replace '(?s)(<!-- kit-rules:start[^\n]*\n).*?(\n<!-- kit-rules:end -->)', '$1$2') }
Check 'AGENTS.md holds the kit rules, between the markers' ((Get-RulesBlock $agents) -eq ($templateRules -replace '\r', ''))
Check 'AGENTS.md has the owner' ($agents -match 'Owner:\*\* Sam\.')
Check 'Kit settings get their defaults' (($agents -match 'Explanation level:\*\* beginner ') -and ($agents -match 'Token use:\*\* strict ') -and ($agents -match 'Multiple-choice questions:\*\* on '))
Check 'the rules source is not copied as a file' (-not (Test-Path -LiteralPath (Join-Path $project 'AGENTS.kit-rules.md')))
$claudeMd = Get-Content -LiteralPath (Join-Path $project 'CLAUDE.md') -Raw
Check 'CLAUDE.md imports AGENTS.md' ($claudeMd -match '(?m)^@AGENTS\.md\s*$')
$geminiJson = $null
try { $geminiJson = Get-Content -LiteralPath (Join-Path $project '.gemini/settings.json') -Raw | ConvertFrom-Json } catch { }
Check '.gemini/settings.json points Gemini CLI at AGENTS.md' ($geminiJson -and @($geminiJson.context.fileName) -contains 'AGENTS.md')
Check '.gitattributes installed' (Test-Path -LiteralPath (Join-Path $project '.gitattributes'))
foreach ($doc in @('docs/CODE_STANDARDS.md', 'docs/LESSONS.md')) { Check "$doc installed" (Test-Path -LiteralPath (Join-Path $project $doc)) }
Check 'AGENTS.md points to the code standards' ($agents -match 'docs/CODE_STANDARDS\.md')
Check 'AGENTS.md has the Code check row' ($agents -match '(?m)^\| Code check \| `pwsh -NoProfile -File \.agents/kit/tools/check-code\.ps1`')
$settingsJson = $null
try { $settingsJson = Get-Content -LiteralPath (Join-Path $project '.claude/settings.json') -Raw | ConvertFrom-Json } catch { }
Check '.claude/settings.json parses, turns off automatic memory, and leaves the compaction size to the user' ($settingsJson -and $settingsJson.autoMemoryEnabled -eq $false -and
    $settingsJson.PSObject.Properties.Name -notcontains 'autoCompactWindow')
Check 'VERSION written' ((Get-Content -LiteralPath (Join-Path $project '.agents/kit/VERSION') -Raw).Trim() -eq $Version)
foreach ($s in $Skills) {
    foreach ($folder in @('.agents/skills', '.claude/skills')) {
        $skill = Join-Path $project "$folder/$s/SKILL.md"
        $ok = (Test-Path -LiteralPath $skill) -and ((Get-Content -LiteralPath $skill -TotalCount 5) -contains "name: $s")
        Check "command /$s present in $folder" $ok
    }
}
# Claude Code reads only .claude/skills, so it gets an identical copy of each kit skill.
$agentsSkills = Get-Hashes (Join-Path $project '.agents/skills')
$claudeSkills = Get-Hashes (Join-Path $project '.claude/skills')
$differ = @($agentsSkills.Keys | Where-Object { $agentsSkills[$_] -ne $claudeSkills[$_] })
$differ += @($claudeSkills.Keys | Where-Object { -not $agentsSkills.ContainsKey($_) })
Check '.claude/skills is an exact copy of .agents/skills' ($agentsSkills.Count -gt 0 -and $differ.Count -eq 0) ($differ -join ', ')

Write-Output 'Doc check in the installed project'
Push-Location $project
$doc = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
$docCode = $LASTEXITCODE
Pop-Location
Check 'doc check passes' ($docCode -eq 0) $doc
$doc.TrimEnd() -split '\r?\n' | ForEach-Object { Write-Output "        $_" }

Write-Output 'Doc check on a roadmap /replan changed'
$replanDir = Join-Path $base 'replan'
$r = Run-Install @('-Project', $replanDir, '-Answers', $Answers)
Check 'install for the roadmap test succeeds' ($r.Code -eq 0) $r.Output
# The phases come from tests/roadmap/ (its README says what each sample tests).
$samples = Join-Path $KitRoot 'tests/roadmap'
$designRoadmap = [System.IO.File]::ReadAllText((Join-Path $samples 'design.md'))
$statusRoadmap = [System.IO.File]::ReadAllText((Join-Path $samples 'status.md'))
$designFile = Join-Path $replanDir 'docs/DESIGN.md'
$statusFile = Join-Path $replanDir 'docs/ROADMAP_STATUS.md'
$designText = [System.IO.File]::ReadAllText($designFile) -replace '(?s)### Phase 1 .*?(?=## Updates after v1)', $designRoadmap
[System.IO.File]::WriteAllText($designFile, $designText)
$statusText = [System.IO.File]::ReadAllText($statusFile) -replace '(?s)## Phase 1 .*?(?=## Updates after v1)', $statusRoadmap `
    -replace '\*\*Stage:\*\* Pre-production', '**Stage:** Production' `
    -replace '\*\*Next sub-step:\*\*[^\r\n]*', '**Next sub-step:** 2.1.4 Jump (/plan-it 2.1.4)'
$roadmapCases = @(
    @('passes IDs out of numeric order, a cut ID, and a moved phase', $statusText, 0, 'Roadmap sync: 6 sub-steps, 4 steps, and 4 gates match'),
    @('still fails the status in another order than DESIGN.md',
        ($statusText -replace '(- \[ \] 2\.1\.4 Jump)(\r?\n)(- \[ \] 2\.1\.2 Run)', '$3$2$1'), 1, 'different order in ROADMAP_STATUS\.md'),
    @('still fails a Next sub-step that follows numeric order instead',
        ($statusText -replace '\*\*Next sub-step:\*\* 2\.1\.4', '**Next sub-step:** 2.1.2'), 1, 'the first open one is 2\.1\.4')
)
foreach ($c in $roadmapCases) {
    [System.IO.File]::WriteAllText($statusFile, $c[1])
    Push-Location $replanDir
    $doc = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
    $docCode = $LASTEXITCODE
    Pop-Location
    Check "doc check $($c[0])" ($docCode -eq $c[2] -and $doc -match $c[3]) $doc
}

Write-Output '/talk guard in the installed project'
# Exit 0 lets the tool call run; exit 2 blocks it.
$guard = Join-Path $project '.agents/kit/tools/talk-guard.ps1'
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
Remove-Item Env:CLAUDE_PROJECT_DIR
# The neutral form any harness or other tool's hook can call.
$neutralCases = @(
    @(2, 'blocks shell', @('-Action', 'shell')),
    @(2, 'blocks a code edit', @('-Action', 'edit', '-Path', 'src/main.py', '-Root', $project)),
    @(0, 'allows the parking lot', @('-Action', 'edit', '-Path', 'docs/AFTER_V1.md', '-Root', $project)),
    @(2, 'blocks an edit with no path', @('-Action', 'edit', '-Root', $project)),
    @(0, 'allows reading', @('-Action', 'read')),
    @(2, 'blocks an action it does not know', @('-Action', 'delete'))
)
foreach ($c in $neutralCases) {
    $null = & $PSExe @PSArgs -File $guard @($c[2]) 2>&1
    Check "neutral guard $($c[1])" ($LASTEXITCODE -eq $c[0]) "(exit $LASTEXITCODE)"
}
$ErrorActionPreference = 'Stop'

Write-Output 'Refusals'
$r = Run-Install @('-Project', $project, '-Answers', $Answers)
Check 'refuses a folder with AGENTS.md' ($r.Code -ne 0 -and $r.Output -match 'already has')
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
New-Item -ItemType Directory -Path (Join-Path $hasSettings '.gemini') | Out-Null
Set-Content -LiteralPath (Join-Path $hasSettings '.gemini/settings.json') -Value '{ "theme": "mine" }' -Encoding ascii
$r = Run-Install @('-Project', $hasSettings, '-Answers', $Answers)
$kept = (Get-Content -LiteralPath (Join-Path $hasSettings '.claude/settings.json') -Raw).Trim()
Check 'keeps a project''s own .claude/settings.json and says what to add' ($r.Code -eq 0 -and $kept -eq '{ "model": "mine" }' -and
    $r.Output -match 'Kept the project''s own \.claude/settings\.json' -and $r.Output -match 'autoMemoryEnabled') $r.Output
$keptGemini = (Get-Content -LiteralPath (Join-Path $hasSettings '.gemini/settings.json') -Raw).Trim()
Check 'keeps a project''s own .gemini/settings.json and says what to add' ($keptGemini -eq '{ "theme": "mine" }' -and
    $r.Output -match 'Kept the project''s own \.gemini/settings\.json' -and $r.Output -match 'context\.fileName') $r.Output
# A kit 1.x project (its kit in .claude/kit/) is sent to the 2.0.0 manual steps by both update and migrate.
$kit1 = Join-Path $base 'kit-1x'
New-Item -ItemType Directory -Path (Join-Path $kit1 '.claude/kit') | Out-Null
Set-Content -LiteralPath (Join-Path $kit1 '.claude/kit/VERSION') -Value '1.5.1' -Encoding ascii
foreach ($mode in @('-Update', '-Migrate')) {
    $r = Run-Install @('-Project', $kit1, $mode)
    Check "$mode refuses a kit 1.x project, changing nothing" ($r.Code -ne 0 -and $r.Output -match 'kit 1\.x' -and $r.Output -match 'CHANGELOG' -and
        -not (Test-Path -LiteralPath (Join-Path $kit1 '.agents'))) $r.Output
}

Write-Output 'Migrate from the old layout'
$oldLayout = Join-Path $base 'old-layout'
New-Item -ItemType Directory -Path (Join-Path $oldLayout 'tools/workflow') | Out-Null
Set-Content -LiteralPath (Join-Path $oldLayout 'CLAUDE.md') -Value 'Old rules.' -Encoding ascii
$r = Run-Install @('-Project', $oldLayout, '-Migrate')
$migrated = (Test-Path -LiteralPath (Join-Path $oldLayout '.agents/kit-settings.psd1')) -and
    (Test-Path -LiteralPath (Join-Path $oldLayout '.agents/skills/code/SKILL.md')) -and (Test-Path -LiteralPath (Join-Path $oldLayout '.claude/skills/code/SKILL.md'))
Check 'migrate adds the kit, its settings, and both skill copies' ($r.Code -eq 0 -and $migrated -and
    (Get-Content -LiteralPath (Join-Path $oldLayout '.agents/kit/VERSION') -Raw).Trim() -eq $Version) $r.Output
Check 'migrate leaves CLAUDE.md alone' ((Get-Content -LiteralPath (Join-Path $oldLayout 'CLAUDE.md') -Raw).Trim() -eq 'Old rules.')

Write-Output 'Add-ons and profile'
$withAddons = Join-Path $base 'with-addons'
$r = Run-Install @('-Project', $withAddons, '-Answers', $Answers, '-AddOns', 'creative-content,game')
Check 'install with add-ons succeeds' ($r.Code -eq 0) $r.Output
Check 'add-on files copied' (Test-Path -LiteralPath (Join-Path $withAddons 'docs/LORE_BIBLE.md'))
Check 'add-on file replaces the template''s' ((Get-Content -LiteralPath (Join-Path $withAddons '.gitattributes') -Raw) -match 'filter=lfs')
Check 'AGENTS.md lists the add-ons' ((Get-Content -LiteralPath (Join-Path $withAddons 'AGENTS.md') -Raw) -match 'Add-ons:\*\* `creative-content`, `game`\.')
Push-Location $withAddons
$doc = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
Pop-Location
Check 'doc check passes with add-ons' ($LASTEXITCODE -eq 0) $doc
# AGENTS.md over the size Codex reads fails the doc check; a bad setting stops it cleanly.
$settingsFile = Join-Path $withAddons '.agents/kit-settings.psd1'
$settingsText = [System.IO.File]::ReadAllText($settingsFile)
foreach ($c in @(@('100', 'AGENTS\.md is \d+ bytes, over the 100'), @("'many'", 'AgentsFileMaxBytes .* must be a whole number'))) {
    Set-Content -LiteralPath $settingsFile -Value "@{ AgentsFileMaxBytes = $($c[0]) }" -Encoding ascii
    Push-Location $withAddons
    $doc = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
    Pop-Location
    Check "doc check with AgentsFileMaxBytes = $($c[0]) fails, saying why" ($LASTEXITCODE -ne 0 -and $doc -match $c[1]) $doc
}
[System.IO.File]::WriteAllText($settingsFile, $settingsText)
foreach ($set in @('creative-content,game,unreal', 'unreal')) {
    $dir = Join-Path $base ('addons-' + ($set -replace ',', '-'))
    $r = Run-Install @('-Project', $dir, '-Answers', $Answers, '-AddOns', $set)
    Push-Location $dir
    $doc = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
    Pop-Location
    Check "install with $set succeeds and its doc check passes" ($r.Code -eq 0 -and $LASTEXITCODE -eq 0) ($r.Output + $doc)
}
$noOwner = Join-Path $base 'no-owner.psd1'
(Get-Content -LiteralPath $Answers) | Where-Object { $_ -notmatch '^\s*OWNER\s*=' } | Set-Content -LiteralPath $noOwner -Encoding ascii
$fromProfile = Join-Path $base 'from-profile'
$r = Run-Install @('-Project', $fromProfile, '-Answers', $noOwner, '-ProfilePath', (Join-Path $KitRoot 'personal/example.psd1'))
$claudeP = if (Test-Path -LiteralPath (Join-Path $fromProfile 'AGENTS.md')) { Get-Content -LiteralPath (Join-Path $fromProfile 'AGENTS.md') -Raw } else { '' }
Check 'profile fills the owner and add-ons' ($r.Code -eq 0 -and $claudeP -match 'Owner:\*\* Sam\.' -and $claudeP -match 'Add-ons:\*\* `creative-content`\.') $r.Output
$r = Run-Install @('-Project', (Join-Path $base 'no-profile'), '-Answers', $noOwner)
Check 'without a profile, a missing owner stops install' ($r.Code -ne 0 -and $r.Output -match 'OWNER') $r.Output

Write-Output 'Update'
# Fake an older project: an edited kit file, a file the kit dropped, an old
# version, plus project-owned changes that must survive.
$agentsPath = Join-Path $project 'AGENTS.md'
$agentsText = [System.IO.File]::ReadAllText($agentsPath)
[System.IO.File]::WriteAllText($agentsPath, ($agentsText -replace '(<!-- kit-rules:start[^\n]*\n)', "`$1local edit`n"))
Set-Content -LiteralPath (Join-Path $project '.agents/kit/tools/run-ps.sh') -Value 'local edit'
Set-Content -LiteralPath (Join-Path $project '.agents/kit/dropped.txt') -Value 'old kit file'
[System.IO.File]::WriteAllText((Join-Path $project '.agents/kit/VERSION'), "0.9.0`n")
New-Item -ItemType Directory -Path (Join-Path $project '.claude/skills/mine') | Out-Null
Set-Content -LiteralPath (Join-Path $project '.claude/skills/mine/SKILL.md') -Value "---`nname: mine`n---`nProject skill."
Add-Content -LiteralPath $agentsPath -Value 'Project note.'
# A 1.3.0 project has none of 1.4.0's project-owned files, and no Code check row.
foreach ($f in @('docs/CODE_STANDARDS.md', 'docs/LESSONS.md', '.claude/settings.json')) { Remove-Item -LiteralPath (Join-Path $project $f) }
# Nor the /art skill, which came later.
foreach ($d in @('.agents/skills/art', '.claude/skills/art')) { Remove-Item -LiteralPath (Join-Path $project $d) -Recurse }
(Get-Content -LiteralPath $agentsPath) | Where-Object { $_ -notmatch '^\| Code check \|' } | Set-Content -LiteralPath $agentsPath -Encoding utf8
$before = Get-Hashes $project
$agentsOriginal = [System.IO.File]::ReadAllText($agentsPath)
$agentsBefore = Remove-RulesBlock $agentsOriginal
# An AGENTS.md without the block stops the update before it changes anything.
$noBlock = $agentsOriginal -replace '<!-- kit-rules:end -->', ''
[System.IO.File]::WriteAllText($agentsPath, $noBlock)
$r = Run-Install @('-Project', $project, '-Update')
$unchanged = Get-Hashes $project
$unchanged.Remove('AGENTS.md'); $kitStill = ($unchanged['.agents/kit/tools/run-ps.sh'] -eq $before['.agents/kit/tools/run-ps.sh'])
Check 'update refuses an AGENTS.md without the kit rules block, changing nothing' ($r.Code -ne 0 -and $r.Output -match 'kit rules block' -and $kitStill -and
    [System.IO.File]::ReadAllText($agentsPath) -eq $noBlock) $r.Output
[System.IO.File]::WriteAllText($agentsPath, $agentsOriginal)
$r = Run-Install @('-Project', $project, '-Update')
Check 'update succeeds' ($r.Code -eq 0) $r.Output
Check 'update prints the changelog' ($r.Output -match "## $([regex]::Escape($Version))")
$after = Get-Hashes $project
$agentsAfter = [System.IO.File]::ReadAllText($agentsPath)
Check 'kit rules block replaced' ((Get-RulesBlock $agentsAfter) -eq ($templateRules -replace '\r', ''))
Check 'AGENTS.md outside the block unchanged' ((Remove-RulesBlock $agentsAfter) -eq $agentsBefore)
$templateRunPs = (Get-FileHash -LiteralPath (Join-Path $KitRoot 'template/dot-agents/kit/tools/run-ps.sh')).Hash
Check 'kit-owned file replaced' ($after['.agents/kit/tools/run-ps.sh'] -eq $templateRunPs)
Check 'dropped kit file removed' (-not $after.ContainsKey('.agents/kit/dropped.txt'))
Check 'update adds a new kit skill folder, in both skill folders' ((Test-Path -LiteralPath (Join-Path $project '.agents/skills/art/recipe-template.md')) -and
    (Test-Path -LiteralPath (Join-Path $project '.claude/skills/art/recipe-template.md')))
Check 'VERSION updated' ((Get-Content -LiteralPath (Join-Path $project '.agents/kit/VERSION') -Raw).Trim() -eq $Version)
$kitOwned = '^\.(agents/kit/|(agents|claude)/skills/(' + ($Skills -join '|') + ')/)'
$changed = @($before.Keys | Where-Object { $_ -notmatch $kitOwned -and $_ -ne 'AGENTS.md' -and $before[$_] -ne $after[$_] })
Check 'project-owned files unchanged' ($changed.Count -eq 0) ($changed -join ', ')
Check 'update adds no project-owned files' (-not (Test-Path -LiteralPath (Join-Path $project 'docs/CODE_STANDARDS.md')))
Push-Location $project
$doc = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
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

Write-Output 'Union merge of the add-only logs (one worktree per agent)'
$decisions = Join-Path $project 'docs/DECISIONS.md'
$main = (git -C $project rev-parse --abbrev-ref HEAD | Out-String).Trim()
git -C $project checkout -q -b agent-a 2>&1 | Out-Null
Add-Content -LiteralPath $decisions -Value '- Decision from agent A.'
git -C $project add docs/DECISIONS.md 2>&1 | Out-Null
$null = Git-Commit 'Agent A decision'
git -C $project checkout -q $main 2>&1 | Out-Null
Add-Content -LiteralPath $decisions -Value '- Decision from agent B.'
git -C $project add docs/DECISIONS.md 2>&1 | Out-Null
$null = Git-Commit 'Agent B decision'
$out = git -C $project -c commit.gpgsign=false merge -q --no-edit agent-a 2>&1 | Out-String
$mergeCode = $LASTEXITCODE
$merged = [System.IO.File]::ReadAllText($decisions)
$bothRows = $merged -match 'agent A' -and $merged -match 'agent B' -and $merged -notmatch '<<<<<<<'
Check 'rows added on two branches both survive the merge' ($mergeCode -eq 0 -and $bothRows) $out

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
    Set-Content -LiteralPath (Join-Path $codeProject '.agents/kit-settings.psd1') -Value "@{ $Settings }" -Encoding ascii
    $codeArgs = @('-File', (Join-Path $codeProject '.agents/kit/tools/check-code.ps1'))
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

# The art scripts and checks live in their own file, to keep this one readable.
. (Join-Path $PSScriptRoot 'test-install-art.ps1')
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
        $prompt = 'Answer from your context only, without tools. Line 1: the project owner named in your project instructions. Line 2: YES if your instructions include the text "This section is kit-owned", else NO. Then every slash command or skill defined in this project''s .claude/skills folder, one name per line, and nothing else.'
        Push-Location $project
        $answer = & $exe -p $prompt --model haiku --max-turns 1 2>&1 | Out-String
        Pop-Location
        $answer.TrimEnd() -split '\r?\n' | ForEach-Object { Write-Output "        $_" }
        if ($answer -match 'Not logged in|/login') {
            Write-Output '  skip  headless session: this claude is not signed in. Run it once and use /login, or check in the desktop app (README, "Testing the kit").'
        }
        else {
            Check 'session names the owner' ($answer -match 'Sam')
            Check 'session loaded the kit rules through AGENTS.md' ($answer -match 'YES')
            foreach ($s in $Skills + @('mine')) { Check "session sees /$s" ($answer -match "(?m)^\W*/?$([regex]::Escape($s))\W*$") }
        }
    }
}

if (-not $Keep) { Remove-Item -LiteralPath $base -Recurse -Force }
if ($script:failures -gt 0) { Write-Output "FAIL: $script:failures check(s) failed."; exit 1 }
Write-Output 'OK: every install check passed.'
exit 0

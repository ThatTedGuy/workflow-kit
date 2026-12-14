<#
.SYNOPSIS
    Code check. Finds files, functions, and lines over the project's size limits,
    and blocks of code repeated within a file or across files.

.DESCRIPTION
    By default it checks only what changed since the last commit: staged,
    unstaged, and new (untracked) code files. A changed file is also read as it
    was at the last commit, and a problem that was already there and didn't grow
    is listed as older code: it doesn't fail the check. Use -All to check every
    code file, where every problem counts. Before the first commit, it always
    checks every file.

    Duplicates in a checked file are compared against every code file in the
    project, since copying existing code is the usual way logic gets duplicated.
    Files Git ignores are never read.

    The limits and the file types are settings in .agents/kit-settings.psd1, and
    docs/CODE_STANDARDS.md says how to meet them. An exception (a file allowed past
    the file limit, or a function past the function limit) needs the owner's OK,
    a line in CodeLimitExceptions, and an entry in docs/DECISIONS.md. Exceptions
    that skip a problem are always listed. How code is read, and its limits, are
    in code-scan.ps1.

    Exit code 0: no problem in the new work. Exit code 1: problems found, or the
    check could not run.

.EXAMPLE
    pwsh -NoProfile -File .agents/kit/tools/check-code.ps1

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File .agents/kit/tools/check-code.ps1
    Windows PowerShell 5.1, on Windows without PowerShell 7.

.EXAMPLE
    pwsh -NoProfile -File .agents/kit/tools/check-code.ps1 -All
#>
param(
    [switch]$All
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# --- Settings ------------------------------------------------------------------
# Built-in defaults. A project changes them in .agents/kit-settings.psd1, never
# here: kit updates replace this file.

. (Join-Path $PSScriptRoot 'read-settings.ps1')
. (Join-Path $PSScriptRoot 'code-scan.ps1')

$root = Find-ProjectRoot $PSScriptRoot
if (-not $root) {
    Write-Host 'Code check could not run: no folder above it holds .agents/kit/.'
    exit 1
}

$defaults = @{}
$defaults.Owner = Get-OwnerName $root
$defaults.MaxFileLines = 500
$defaults.MaxFunctionLines = 60
$defaults.MaxLineLength = 160
# Matching lines in a row that count as a duplicate, after blank lines, comments,
# braces, imports, and other boilerplate are dropped. 0 turns the search off.
$defaults.MinDuplicateLines = 6
$defaults.CodeExtensions = @('.c', '.h', '.cpp', '.cc', '.cxx', '.hpp', '.hh', '.hxx', '.inl', '.cs', '.java',
    '.kt', '.kts', '.swift', '.go', '.rs', '.js', '.jsx', '.mjs', '.cjs', '.ts', '.tsx', '.ps1', '.psm1',
    '.py', '.gd', '.lua', '.rb', '.php', '.sh')
# Files never checked, as wildcards from the project root: the kit's own scripts,
# prototypes, vendored code, and generated or minified files. The vendor folders
# match the license check's, except "plugins": a project's own plugins are checked.
$defaults.CodeSkip = @('.agents/*', '.claude/*', 'prototypes/*', 'addons/*', '*/addons/*', 'vendor/*', '*/vendor/*', 'third_party/*', '*/third_party/*',
    'thirdparty/*', '*/thirdparty/*', 'external/*', '*/external/*', 'node_modules/*', '*/node_modules/*',
    '*.min.js', '*.generated.*', '*.g.cs', '*.designer.cs')
# 'path' lets a file past MaxFileLines; 'path: Name' lets one function past MaxFunctionLines.
$defaults.CodeLimitExceptions = @()

$settings = Read-KitSettings $root $defaults 'Code check'
if ($null -eq $settings) { exit 1 }
$Owner = $settings.Owner
$limits = @{}
foreach ($name in @('MaxFileLines', 'MaxFunctionLines', 'MaxLineLength', 'MinDuplicateLines')) {
    $value = $settings[$name] -as [int]
    $lowest = if ($name -eq 'MinDuplicateLines') { 0 } else { 1 }
    if ($null -eq $value -or $value -lt $lowest -or "$($settings[$name])" -notmatch '^\d+$') {
        Write-Host "Code check could not run: $name in .agents/kit-settings.psd1 must be a whole number of $lowest or more."
        exit 1
    }
    $limits[$name] = $value
}
$CodeExtensions = @($settings.CodeExtensions | ForEach-Object { "$_".ToLowerInvariant() })
$CodeSkip = @($settings.CodeSkip)
$exceptions = @($settings.CodeLimitExceptions | ForEach-Object {
    $parts = "$_" -split ':\s+', 2
    [pscustomobject]@{ Text = "$_"; Path = $parts[0].Trim().Replace('\', '/'); Name = $(if ($parts.Count -gt 1) { $parts[1].Trim() }); Used = $false }
})

# --- Files ----------------------------------------------------------------------

git -C $root rev-parse --show-toplevel > $null 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Code check could not run: the project is not inside a Git repository.'
    exit 1
}
git -C $root rev-parse --verify --quiet HEAD > $null
$hasHead = ($LASTEXITCODE -eq 0)

function Test-CodeFile([string]$f) {
    if ($CodeExtensions -notcontains [IO.Path]::GetExtension($f).ToLowerInvariant()) { return $false }
    foreach ($p in $CodeSkip) { if ($f -like $p) { return $false } }
    return (Test-Path -LiteralPath (Join-Path $root $f) -PathType Leaf)
}
function Get-GitPaths([string[]]$gitArgs) {
    # Git's line-ending warnings go to stderr; they aren't paths.
    @(git -C $root -c core.quotepath=off @gitArgs 2>$null | Where-Object { $_ } | ForEach-Object { $_.Trim().Replace('\', '/') })
}

$codeFiles = @(Get-GitPaths @('ls-files', '--cached', '--others', '--exclude-standard') | Sort-Object -Unique |
    Where-Object { Test-CodeFile $_ })
$baselineOn = (-not $All -and $hasHead)
if ($baselineOn) {
    $mode = 'code files changed since the last commit'
    $changed = @(Get-GitPaths @('diff', '--name-only', '--relative', '--diff-filter=ACMR', 'HEAD')) +
               @(Get-GitPaths @('ls-files', '--others', '--exclude-standard'))
    $targets = @($changed | Sort-Object -Unique | Where-Object { Test-CodeFile $_ })
} else {
    $mode = if ($All) { 'every code file' } else { 'every code file (no commits yet)' }
    $targets = $codeFiles
}

$models = @{}
function Get-Model([string]$f) {
    if (-not $models.ContainsKey($f)) {
        $text = [IO.File]::ReadAllText((Join-Path $root $f), [Text.Encoding]::UTF8)
        $models[$f] = Read-CodeModel $text $f
    }
    return $models[$f]
}
# The file as it was at the last commit, or $null if it's new.
function Get-HeadModel([string]$f) {
    $old = @(git -C $root show "HEAD:./$f" 2>$null)
    if ($LASTEXITCODE -ne 0) { return $null }
    return Read-CodeModel ($old -join "`n") $f
}

# --- Size limits --------------------------------------------------------------------

# Size problems in one model, each with a key that matches the same problem at HEAD.
function Get-SizeProblems($model) {
    $f = $model.Path
    $out = @()
    $n = $model.Lines.Count
    if ($n -gt $limits.MaxFileLines) {
        $out += [pscustomobject]@{ File = $f; Line = 1; Kind = 'file'; Name = $null; Size = $n; Key = 'file'
            Text = "file is $n lines (limit $($limits.MaxFileLines))" }
    }
    foreach ($fn in (Get-CodeFunctions $model)) {
        if ($fn.Length -le $limits.MaxFunctionLines) { continue }
        $out += [pscustomobject]@{ File = $f; Line = $fn.Line; Kind = 'function'; Name = $fn.Name; Size = $fn.Length
            Key = "function:$($fn.Name)"; Text = "function $($fn.Name) is $($fn.Length) lines (limit $($limits.MaxFunctionLines))" }
    }
    for ($i = 0; $i -lt $n; $i++) {
        $line = $model.Lines[$i].TrimEnd("`r")
        # A long link is fine: only the rest of the line counts.
        if (($line -replace 'https?://\S+', '').Length -le $limits.MaxLineLength) { continue }
        $out += [pscustomobject]@{ File = $f; Line = $i + 1; Kind = 'line'; Name = $null; Size = $line.Length
            Key = "line:$($line.Trim())"; Text = "line is $($line.Length) characters (limit $($limits.MaxLineLength))" }
    }
    return $out
}

$problems = New-Object System.Collections.Generic.List[object]
$older = New-Object System.Collections.Generic.List[object]
$headModels = @{}
foreach ($f in $targets) {
    try { $model = Get-Model $f } catch { Write-Host "Code check could not read $f; skipped. $($_.Exception.Message)"; continue }
    $found = @(Get-SizeProblems $model)
    $before = @{}
    if ($baselineOn -and $found.Count) {
        $headModels[$f] = Get-HeadModel $f
        if ($headModels[$f]) {
            foreach ($p in (Get-SizeProblems $headModels[$f])) {
                if (-not $before.ContainsKey($p.Key) -or $before[$p.Key] -lt $p.Size) { $before[$p.Key] = $p.Size }
            }
        }
    }
    foreach ($p in $found) {
        if ($before.ContainsKey($p.Key) -and $p.Size -le $before[$p.Key]) { $older.Add($p) } else { $problems.Add($p) }
    }
}

# --- Duplicates ---------------------------------------------------------------------

$N = $limits.MinDuplicateLines
if ($N -gt 0 -and $targets.Count) {
    $norm = @{}
    $index = New-Object 'System.Collections.Generic.Dictionary[int,System.Collections.Generic.List[object]]'
    foreach ($f in $codeFiles) {
        try { $norm[$f] = Get-NormalizedLines (Get-Model $f) } catch { continue }
        $t = $norm[$f].Text
        for ($p = 0; $p -le $t.Count - $N; $p++) {
            $key = [string]::Join("`n", $t, $p, $N).GetHashCode()
            if (-not $index.ContainsKey($key)) { $index[$key] = New-Object System.Collections.Generic.List[object] }
            $index[$key].Add(@($f, $p))
        }
    }
    # The window hashes a changed file had at the last commit. A copy is older code only
    # if both of its files had it then; a file that didn't change had all of its windows.
    $headKeys = @{}
    function Test-WindowAtHead([string]$file, [int]$key) {
        if (-not $baselineOn) { return $false }
        if ($targets -notcontains $file) { return $true }
        if (-not $headKeys.ContainsKey($file)) {
            $set = New-Object System.Collections.Generic.HashSet[int]
            if (-not $headModels.ContainsKey($file)) { $headModels[$file] = Get-HeadModel $file }
            if ($headModels[$file]) {
                $ot = (Get-NormalizedLines $headModels[$file]).Text
                for ($p = 0; $p -le $ot.Count - $N; $p++) { [void]$set.Add([string]::Join("`n", $ot, $p, $N).GetHashCode()) }
            }
            $headKeys[$file] = $set
        }
        return $headKeys[$file].Contains($key)
    }
    $reported = New-Object System.Collections.Generic.HashSet[string]
    foreach ($f in $targets) {
        if (-not $norm.ContainsKey($f)) { continue }
        $t = $norm[$f].Text
        $run = $null
        for ($p = 0; $p -le $t.Count - $N + 1; $p++) {
            $partner = $null
            $key = 0
            if ($p -le $t.Count - $N) {
                $window = [string]::Join("`n", $t, $p, $N)
                $key = $window.GetHashCode()
                if ($index.ContainsKey($key)) {
                    foreach ($c in $index[$key]) {
                        if ($c[0] -eq $f -and [Math]::Abs($c[1] - $p) -lt $N) { continue }
                        if ([string]::Join("`n", $norm[$c[0]].Text, $c[1], $N) -ceq $window) { $partner = $c; break }
                    }
                }
            }
            if ($run -and $partner -and $partner[0] -eq $run.PFile -and $partner[1] -eq $run.PPos + ($p - $run.Start)) {
                $run.End = $p
                $run.Old = $run.Old -and (Test-WindowAtHead $f $key) -and (Test-WindowAtHead $partner[0] $key)
                continue
            }
            if ($run) {
                $a = $norm[$f].Line[$run.Start]; $b = $norm[$f].Line[$run.End + $N - 1]
                $pl = $norm[$run.PFile].Line[$run.PPos]
                $pair = @("$f`:$a", "$($run.PFile)`:$pl") | Sort-Object
                if ($reported.Add($pair -join '|')) {
                    $count = $run.End - $run.Start + $N
                    $d = [pscustomobject]@{ File = $f; Line = $a; Kind = 'duplicate'; Name = $null; Size = $count; Key = $null
                        Text = "lines $a-$b, $count lines, repeat $($run.PFile):$pl (limit $N lines in a row)" }
                    if ($run.Old) { $older.Add($d) } else { $problems.Add($d) }
                }
                $run = $null
            }
            if ($partner) {
                $old = (Test-WindowAtHead $f $key) -and (Test-WindowAtHead $partner[0] $key)
                $run = @{ Start = $p; End = $p; PFile = $partner[0]; PPos = $partner[1]; Old = $old }
            }
        }
    }
}

# --- Exceptions ---------------------------------------------------------------------

$skipped = New-Object System.Collections.Generic.List[object]
foreach ($list in $problems, $older) {
    foreach ($p in $list.ToArray()) {
        if ($p.Kind -ne 'file' -and $p.Kind -ne 'function') { continue }
        foreach ($e in $exceptions) {
            if ($p.File -notlike $e.Path) { continue }
            if (($p.Kind -eq 'file' -and -not $e.Name) -or ($p.Kind -eq 'function' -and $e.Name -and $p.Name -like $e.Name)) {
                $e.Used = $true; $skipped.Add($p); [void]$list.Remove($p); break
            }
        }
    }
}

# --- Report -------------------------------------------------------------------------

function Write-Problems($list) {
    $shown = 0
    foreach ($p in ($list | Sort-Object File, Line)) {
        if ($shown -ge 100) { Write-Host "  ...and $($list.Count - 100) more."; break }
        Write-Host "  $($p.File):$($p.Line)  $($p.Text)"
        $shown++
    }
}

Write-Host 'Code check (.agents/kit/tools/check-code.ps1)'
Write-Host "Checked $($targets.Count) code files: $mode. Duplicates compared against $($codeFiles.Count) code files."
Write-Host ("Limits: files $($limits.MaxFileLines) lines, functions $($limits.MaxFunctionLines) lines, " +
    "lines $($limits.MaxLineLength) characters, duplicates $(if ($N) { "$N lines" } else { 'off' }).")
if ($problems.Count) {
    Write-Host ''
    Write-Host "Problems in the new work ($($problems.Count)):"
    Write-Problems $problems
}
if ($older.Count) {
    Write-Host ''
    Write-Host "Already in older code, and not grown, so not counted ($($older.Count)):"
    Write-Problems $older
}
if ($skipped.Count) {
    Write-Host ''
    Write-Host "Skipped by CodeLimitExceptions in .agents/kit-settings.psd1 ($($skipped.Count)):"
    Write-Problems $skipped
}
$unused = @($exceptions | Where-Object { -not $_.Used })
if ($All -and $unused.Count) {
    Write-Host ''
    Write-Host 'Exceptions that match nothing now (remove them from CodeLimitExceptions):'
    foreach ($e in $unused) { Write-Host "  $($e.Text)" }
}
Write-Host ''
if ($problems.Count -eq 0) {
    Write-Host 'PASSED: no code over the limits, and no new duplicated blocks.'
    exit 0
}
Write-Host 'How to fix: split by job. Move a helper or one job into its own function or file, and'
Write-Host 'extract the shared part of a duplicate. Never squeeze code to pass, such as joining'
Write-Host 'lines or cutting comments. docs/CODE_STANDARDS.md has the rules. An exception needs'
Write-Host "$Owner's OK, a line in CodeLimitExceptions, and an entry in docs/DECISIONS.md."
Write-Host ''
Write-Host "FAILED: $($problems.Count) problem(s) in the new work."
exit 1

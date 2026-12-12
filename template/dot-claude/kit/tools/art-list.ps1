<#
.SYNOPSIS
    Asset list helper. Prints the rows a session needs, so no session reads the
    whole asset list.

.DESCRIPTION
    The asset list is docs/art/ASSET_LIST.md (the column guide and a contents
    table of groups) plus one file of rows per group in docs/art/assets/. Each
    row is one asset. Run with exactly one of:

      -Next <sub-step>     That sub-step's next batch: rows left "waiting for
                           review" by an earlier session first, then rows marked
                           "to make", in list order, up to the batch size
                           ("Art batch size" in CLAUDE.md, default 10). -Count
                           sets another size.
      -Find <text>         Rows whose name contains the text.
      -Status <status>     Rows with that status, such as sketch or "on hold".
      -Summary <sub-step>  Counts per status for that sub-step, the names of
                           rows that don't block finishing, and whether its art
                           is finished (no row "to make" or "waiting for review").
      -Check               Format problems: a missing column, an unknown status,
                           a duplicate name, a bad tries count, a sub-step ID not
                           in the roadmap, a group file missing from the contents
                           table or a wrong row count there. The Doc check runs it.

    Each row printed starts with its file and line, so a session can edit that
    row without reading the rest of the file.

    Exit code 0: done, or -Check found no problems. Exit code 1: -Check found
    problems, or the helper could not run.

.EXAMPLE
    pwsh -NoProfile -File .claude/kit/tools/art-list.ps1 -Next 3.6.2

.EXAMPLE
    pwsh -NoProfile -File .claude/kit/tools/art-list.ps1 -Status 'on hold'
#>

param(
    [string]$Next,
    [int]$Count = 0,
    [string]$Find,
    [string]$Status,
    [string]$Summary,
    [switch]$Check
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

. (Join-Path $PSScriptRoot 'read-settings.ps1')

# The asset list's shape. The templates in .claude/skills/art/ use the same names.
$ListPath = 'docs/art/ASSET_LIST.md'
$GroupFolder = 'docs/art/assets'
$Columns = @('Name', 'Kind', 'Reference', 'Replaces', 'Sub-step', 'Status', 'Tries', 'Kept', 'Overrides', 'Notes')
$Statuses = @('suggested', 'to make', 'waiting for review', 'kept', 'sketch', 'on hold', 'cut')
# Statuses that keep a sub-step's art from being finished.
$BlockingStatuses = @('to make', 'waiting for review')
$DefaultBatchSize = 10

$modes = @(@($Next, $Find, $Status, $Summary) | Where-Object { $_ }).Count + [int][bool]$Check
if ($modes -ne 1) {
    Write-Output 'Give exactly one of -Next <sub-step>, -Find <text>, -Status <status>, -Summary <sub-step>, or -Check.'
    exit 1
}

$root = Find-ProjectRoot $PSScriptRoot
if (-not $root) {
    Write-Output 'Asset list helper could not run: no folder above it holds .claude/kit/.'
    exit 1
}
$settings = Read-KitSettings $root @{ SubStepPattern = $DefaultSubStepPattern } 'Asset list helper'
if ($null -eq $settings) { exit 1 }

if (-not (Test-Path -LiteralPath (Join-Path $root $ListPath))) {
    Write-Output "No asset list yet ($ListPath). /plan-it or /art makes it the first time a sub-step needs art."
    exit 0
}

$problems = New-Object System.Collections.Generic.List[string]

# A Markdown table row's cells, trimmed. "\|" inside a cell is a literal pipe.
function Split-Row([string]$line) {
    $inner = $line.Trim()
    if ($inner.StartsWith('|')) { $inner = $inner.Substring(1) }
    if ($inner.EndsWith('|') -and -not $inner.EndsWith('\|')) { $inner = $inner.Substring(0, $inner.Length - 1) }
    return , @($inner -split '(?<!\\)\|' | ForEach-Object { $_.Trim().Replace('\|', '|') })
}

function Read-Lines([string]$rel) {
    return , @(Get-Content -LiteralPath (Join-Path $root $rel) -Encoding UTF8)
}

# The contents table in ASSET_LIST.md: each group's name, file, and row count.
function Read-Contents {
    $groups = New-Object System.Collections.Generic.List[object]
    $lines = Read-Lines $ListPath
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -notmatch '^\s*\|' -or $line -match '^\s*\|[\s:|-]+\|\s*$') { continue }
        $cells = Split-Row $line
        $fileCell = @($cells | Where-Object { $_ -match 'assets/[^)\]`\s|]+\.md' }) | Select-Object -First 1
        if (-not $fileCell) { continue }
        $null = $fileCell -match 'assets/([^)\]`\s|]+\.md)'
        $file = "$GroupFolder/$($Matches[1])"
        $rows = $null
        if ($cells.Count -ge 3 -and $cells[-1] -match '^\d+$') { $rows = [int]$cells[-1] }
        $groups.Add([pscustomobject]@{ Name = $cells[0]; File = $file; Rows = $rows; Line = $i + 1 })
    }
    return , $groups.ToArray()
}

# Every row in one group file, as objects with the column names as properties.
function Read-GroupRows($group) {
    $out = New-Object System.Collections.Generic.List[object]
    $lines = Read-Lines $group.File
    $header = $null
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        # Any other line ends the table.
        if ($line -notmatch '^\s*\|') { $header = $null; continue }
        if ($line -match '^\s*\|[\s:|-]+\|\s*$') { continue }
        $cells = Split-Row $line
        if (-not $header) {
            if ($cells -notcontains 'Name' -or $cells -notcontains 'Status') { continue }
            $header = $cells
            $missing = @($Columns | Where-Object { $header -notcontains $_ })
            if ($missing.Count) { $problems.Add("$($group.File):$($i + 1)  table has no column: $($missing -join ', ')") }
            continue
        }
        if ($cells.Count -ne $header.Count) {
            $problems.Add("$($group.File):$($i + 1)  row has $($cells.Count) cells, the header has $($header.Count)")
            continue
        }
        $row = [ordered]@{ Group = $group.Name; File = $group.File; Line = $i + 1 }
        foreach ($c in $Columns) {
            $at = [array]::IndexOf($header, $c)
            $row[$c] = if ($at -ge 0) { $cells[$at] } else { '' }
        }
        $out.Add([pscustomobject]$row)
    }
    return , $out.ToArray()
}

# Group files in the contents table, in its order, then any others in the folder.
$groups = Read-Contents
$listed = @($groups | ForEach-Object { $_.File })
$folderFull = Join-Path $root $GroupFolder
$onDisk = @()
if (Test-Path -LiteralPath $folderFull) {
    $onDisk = @(Get-ChildItem -LiteralPath $folderFull -Filter '*.md' -File | Sort-Object Name | ForEach-Object { "$GroupFolder/$($_.Name)" })
}
foreach ($g in $groups) {
    if ($onDisk -notcontains $g.File) { $problems.Add("$($ListPath):$($g.Line)  contents table names $($g.File), which doesn't exist") }
}
foreach ($f in $onDisk) {
    if ($listed -notcontains $f) {
        $problems.Add("$f  is not in the contents table in $ListPath")
        $groups += [pscustomobject]@{ Name = [IO.Path]::GetFileNameWithoutExtension($f); File = $f; Rows = $null; Line = 0 }
    }
}

$all = New-Object System.Collections.Generic.List[object]
foreach ($g in $groups) {
    if ($onDisk -notcontains $g.File) { continue }
    $rows = Read-GroupRows $g
    if ($null -ne $g.Rows -and $g.Rows -ne $rows.Count) {
        $problems.Add("$($ListPath):$($g.Line)  contents table says $($g.File) has $($g.Rows) rows; it has $($rows.Count)")
    }
    foreach ($r in $rows) { $all.Add($r) }
}

if ($problems.Count -and -not $Check) {
    Write-Output "Note: the asset list has $($problems.Count) format problem(s). Run this helper with -Check to list them."
}

function Format-Row($r) {
    $parts = @("$($r.Name) ($($r.Kind))", $r.Status, "tries $($r.Tries)")
    foreach ($c in @('Reference', 'Replaces', 'Sub-step', 'Kept', 'Overrides', 'Notes')) {
        $v = $r.$c
        if ($v -and $v -ne '-') { $parts += "$($c.ToLower()): $v" }
    }
    return "  $($r.File):$($r.Line)  [$($r.Group)] " + ($parts -join ' | ')
}

function Get-BatchSize {
    if ($Count -ge 1) { return $Count }
    $claude = Join-Path $root 'CLAUDE.md'
    if (Test-Path -LiteralPath $claude) {
        foreach ($l in Get-Content -LiteralPath $claude -Encoding UTF8) {
            if ($l -match '^\s*-\s*\*\*Art batch size:\*\*\s*(\d+)' -and [int]$Matches[1] -ge 1) { return [int]$Matches[1] }
        }
    }
    return $DefaultBatchSize
}

if ($Next) {
    $size = Get-BatchSize
    $mine = @($all | Where-Object { $_.'Sub-step' -eq $Next })
    $waiting = @($mine | Where-Object { $_.Status -eq 'waiting for review' } | Select-Object -First $size)
    $room = $size - $waiting.Count
    $toMake = @()
    if ($room -gt 0) { $toMake = @($mine | Where-Object { $_.Status -eq 'to make' } | Select-Object -First $room) }
    Write-Output "Next batch for $Next (batch size $size):"
    if ($waiting.Count) {
        Write-Output "Waiting for review, left from an earlier session ($($waiting.Count)):"
        $waiting | ForEach-Object { Write-Output (Format-Row $_) }
    }
    Write-Output "To make ($($toMake.Count)):"
    $toMake | ForEach-Object { Write-Output (Format-Row $_) }
    $left = @($mine | Where-Object { $_.Status -eq 'to make' }).Count - $toMake.Count
    Write-Output "Rows marked ""to make"" after this batch: $left"
    exit 0
}

if ($Find) {
    $hits = @($all | Where-Object { $_.Name -like "*$Find*" })
    Write-Output "Rows whose name contains ""$Find"": $($hits.Count)"
    $hits | ForEach-Object { Write-Output (Format-Row $_) }
    exit 0
}

if ($Status) {
    if ($Statuses -notcontains $Status) {
        Write-Output "Unknown status ""$Status"". The statuses are: $($Statuses -join ', ')."
        exit 1
    }
    $hits = @($all | Where-Object { $_.Status -eq $Status })
    Write-Output "Rows with status ""$Status"": $($hits.Count)"
    $hits | ForEach-Object { Write-Output (Format-Row $_) }
    exit 0
}

if ($Summary) {
    $mine = @($all | Where-Object { $_.'Sub-step' -eq $Summary })
    Write-Output "Asset list rows for $($Summary): $($mine.Count)"
    if (-not $mine.Count) { exit 0 }
    foreach ($s in $Statuses) {
        $these = @($mine | Where-Object { $_.Status -eq $s })
        if (-not $these.Count) { continue }
        $line = "  $($s): $($these.Count)"
        if ($BlockingStatuses -notcontains $s -and $s -ne 'kept') { $line += " ($((@($these | ForEach-Object { $_.Name })) -join ', '))" }
        Write-Output $line
    }
    $blocking = @($mine | Where-Object { $BlockingStatuses -contains $_.Status }).Count
    if ($blocking) { Write-Output "Art finished: no ($blocking row(s) to make or waiting for review)" }
    else { Write-Output 'Art finished: yes' }
    exit 0
}

# -Check
$roadmapIds = @()
$statusDoc = Join-Path $root 'docs/ROADMAP_STATUS.md'
if (Test-Path -LiteralPath $statusDoc) {
    foreach ($l in Get-Content -LiteralPath $statusDoc -Encoding UTF8) {
        if ($l -match "^\s*-\s+\[[ xX]\]\s+($($settings.SubStepPattern))\s") { $roadmapIds += $Matches[1] }
    }
}
$seen = @{}
foreach ($r in $all) {
    $at = "$($r.File):$($r.Line)"
    if (-not $r.Name) { $problems.Add("$at  row has no name"); continue }
    $key = $r.Name.ToLower()
    if ($seen.ContainsKey($key)) { $problems.Add("$at  name ""$($r.Name)"" is also used at $($seen[$key])") }
    else { $seen[$key] = $at }
    if ($Statuses -notcontains $r.Status) { $problems.Add("$at  unknown status ""$($r.Status)"" (use: $($Statuses -join ', '))") }
    if ($r.Tries -and $r.Tries -notmatch '^\d+$') { $problems.Add("$at  tries ""$($r.Tries)"" is not a whole number") }
    $sub = $r.'Sub-step'
    if ($sub -and $sub -ne '-' -and $roadmapIds.Count -and $roadmapIds -notcontains $sub) {
        $problems.Add("$at  sub-step ""$sub"" is not in docs/ROADMAP_STATUS.md")
    }
}

if ($problems.Count) {
    Write-Output "Asset list check FAILED: $($problems.Count) problem(s)"
    $problems | ForEach-Object { Write-Output "  $_" }
    exit 1
}
Write-Output "Asset list check PASSED: $($all.Count) rows in $($groups.Count) group(s)"
exit 0

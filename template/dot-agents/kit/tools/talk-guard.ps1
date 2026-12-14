# The guard for /talk. Keeps the session read-only: blocks shell commands and
# every file edit except the parking lot, the decision log, and the asset list.
# It stays on for the rest of that session, so building happens in a new session.
#
# Any agent tool or harness can call it before a tool call. Exit 0 lets the call
# run; exit 2 blocks it, with the reason on stderr. Two ways to call it:
#   Neutral:     talk-guard.ps1 -Action shell|edit|read [-Path <file>] [-Root <project>]
#   Claude Code: no arguments, its PreToolUse hook JSON on stdin (/talk's SKILL.md
#                registers it). Other tools' hooks send other JSON, so they, or the
#                harness, map the call to the neutral form.

param(
    [string]$Action,  # shell, edit, or read. Anything else is blocked, to be safe.
    [string]$Path,    # the file an edit would change, absolute or relative to the project
    [string]$Root     # the project folder. Default: the current folder (Claude Code's form: CLAUDE_PROJECT_DIR or the hook's cwd)
)

$ErrorActionPreference = 'Stop'
$Writable = @('docs/AFTER_V1.md', 'docs/DECISIONS.md', 'docs/art/ASSET_LIST.md')
# Folders whose Markdown files (not subfolders) are writable: the asset list's group files.
$WritableFolders = @('docs/art/assets')
$Note = '/talk is read-only for the rest of this session. Start a new session to build or run things.'

function Block([string]$Why) {
    [Console]::Error.WriteLine("Blocked: $Why $Note")
    exit 2
}

if (-not $Action) {
    # Claude Code's hook JSON, mapped to the neutral form.
    try { $call = [Console]::In.ReadToEnd() | ConvertFrom-Json }
    catch { Block 'the hook could not read the tool call, so it was stopped to be safe.' }
    $tool = [string]$call.tool_name
    $Action = if ($tool -in @('Bash', 'PowerShell')) { 'shell' }
        elseif ($tool -in @('Edit', 'Write', 'MultiEdit', 'NotebookEdit')) { 'edit' }
        else { 'read' }
    $Path = [string]$call.tool_input.file_path
    if (-not $Path) { $Path = [string]$call.tool_input.notebook_path }
    if (-not $Root) { $Root = $env:CLAUDE_PROJECT_DIR }
    if (-not $Root) { $Root = [string]$call.cwd }
}
if (-not $Root) { $Root = (Get-Location).Path }

switch ($Action) {
    'read' { exit 0 }
    'shell' { Block 'shell commands are off in /talk.' }
    'edit' { }
    default { Block "the action '$Action' is not shell, edit, or read." }
}

if (-not $Path) { Block 'the edit gave no file path.' }
if (-not [System.IO.Path]::IsPathRooted($Path)) { $Path = Join-Path $Root $Path }
$full = [System.IO.Path]::GetFullPath($Path)

# Windows paths ignore case; elsewhere they don't.
function Test-SamePath([string]$a, [string]$b) {
    if ([System.IO.Path]::DirectorySeparatorChar -eq '\') { return $a -ieq $b }
    return $a -ceq $b
}

foreach ($w in $Writable) {
    if (Test-SamePath $full ([System.IO.Path]::GetFullPath((Join-Path $Root $w)))) { exit 0 }
}
foreach ($w in $WritableFolders) {
    $folder = [System.IO.Path]::GetFullPath((Join-Path $Root $w))
    $inFolder = Test-SamePath ([System.IO.Path]::GetDirectoryName($full)) $folder
    if ($inFolder -and [System.IO.Path]::GetExtension($full) -ieq '.md') { exit 0 }
}
Block "in /talk, the agent can change only $($Writable -join ', ') and the Markdown files in $($WritableFolders -join ', ')."

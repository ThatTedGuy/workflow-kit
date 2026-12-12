<#
.SYNOPSIS
    Contact sheet. Writes an HTML page of numbered previews for the owner to
    review: images show as pictures, sounds and clips get play controls, and
    anything else gets a link. Clicking a tile opens it at full size.

.DESCRIPTION
    -List is a CSV file with a header line and these columns:
      Number  the number the owner uses in their reply
      Label   the asset's name
      File    the preview file: a path from the folder this runs in, or a full path
      Flag    optional: why a check flagged this one, shown on its tile

    The page needs no JavaScript and nothing installed. It links to the preview
    files where they are, so keep them until the review is done. /art writes
    sheets to its scratch folder; /qa-docreview builds gate sheets from the
    saved previews in docs/art/previews/.

    Exit code 0: sheet written. Exit code 1: the list could not be read, or a
    preview file is missing (the sheet is still written, with those tiles flagged).

.EXAMPLE
    pwsh -NoProfile -File .claude/kit/tools/contact-sheet.ps1 -List .art-scratch/sheet.csv -Out .art-scratch/sheet.html -Open

.EXAMPLE
    pwsh -NoProfile -File .claude/kit/tools/contact-sheet.ps1 -List sheet.csv -Out sheet.html -Title 'Kitchen props' -Note 'These are sketches.'
#>

param(
    [Parameter(Mandatory = $true)][string]$List,
    [Parameter(Mandatory = $true)][string]$Out,
    [string]$Title = 'Contact sheet',
    [string]$Note,
    [switch]$Open
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ImageTypes = @('.png', '.jpg', '.jpeg', '.gif', '.webp', '.bmp', '.svg', '.avif')
$SoundTypes = @('.wav', '.mp3', '.ogg', '.oga', '.flac', '.m4a', '.aac')
$ClipTypes = @('.mp4', '.webm', '.ogv', '.m4v')
$TileWidth = 260   # pixels

function Get-FullPath([string]$path) {
    if ([IO.Path]::IsPathRooted($path)) { return [IO.Path]::GetFullPath($path) }
    return [IO.Path]::GetFullPath((Join-Path (Get-Location).Path $path))
}

function Encode([string]$text) { return [System.Net.WebUtility]::HtmlEncode($text) }

# A link from the sheet's folder to the file, relative where possible so the
# page still works if the folders move together.
function Get-Link([string]$sheetFolder, [string]$file) {
    $from = New-Object System.Uri ($sheetFolder.TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar)
    $to = New-Object System.Uri $file
    return $from.MakeRelativeUri($to).ToString()
}

function Get-TileBody([string]$kind, [string]$href, [string]$label) {
    switch ($kind) {
        'image' { return "<a href=""$href"" target=""_blank""><img src=""$href"" alt=""$label""></a>" }
        'sound' { return "<audio controls preload=""none"" src=""$href""></audio><a class=""open"" href=""$href"" target=""_blank"">Open</a>" }
        'clip' { return "<video controls preload=""metadata"" src=""$href""></video><a class=""open"" href=""$href"" target=""_blank"">Full size</a>" }
        'missing' { return '<div class="none">File not found</div>' }
        default { return "<a class=""open"" href=""$href"" target=""_blank"">Open</a>" }
    }
}

$listFull = Get-FullPath $List
if (-not (Test-Path -LiteralPath $listFull)) { Write-Output "Contact sheet: no list file at $List."; exit 1 }
try { $items = @(Import-Csv -LiteralPath $listFull -Encoding UTF8 -ErrorAction Stop) }
catch { Write-Output "Contact sheet: $List could not be read as CSV. $($_.Exception.Message)"; exit 1 }
if (-not $items.Count) { Write-Output "Contact sheet: $List has no rows."; exit 1 }
foreach ($col in @('Number', 'Label', 'File')) {
    if ($items[0].PSObject.Properties.Name -notcontains $col) {
        Write-Output "Contact sheet: $List needs the columns Number, Label, File (and optionally Flag)."
        exit 1
    }
}

$outFull = Get-FullPath $Out
$sheetFolder = Split-Path -Parent $outFull
if (-not (Test-Path -LiteralPath $sheetFolder)) { New-Item -ItemType Directory -Path $sheetFolder | Out-Null }

$missing = New-Object System.Collections.Generic.List[string]
$tiles = New-Object System.Collections.Generic.List[string]
foreach ($item in $items) {
    $file = Get-FullPath $item.File
    $ext = [IO.Path]::GetExtension($file).ToLower()
    $flag = if ($item.PSObject.Properties.Name -contains 'Flag') { $item.Flag } else { '' }
    $href = ''
    if (-not (Test-Path -LiteralPath $file)) {
        $kind = 'missing'
        $missing.Add("$($item.Number) $($item.File)")
    } else {
        $href = Encode (Get-Link $sheetFolder $file)
        $kind = if ($ImageTypes -contains $ext) { 'image' } elseif ($SoundTypes -contains $ext) { 'sound' }
                elseif ($ClipTypes -contains $ext) { 'clip' } else { 'other' }
    }
    $label = Encode $item.Label
    $flagHtml = if ($flag) { "<p class=""flag"">$(Encode $flag)</p>" } else { '' }
    $tiles.Add(@"
<figure class="tile$(if ($flag -or $kind -eq 'missing') { ' flagged' })">
<div class="media">$(Get-TileBody $kind $href $label)</div>
<figcaption><span class="num">$(Encode $item.Number)</span> $label</figcaption>
$flagHtml</figure>
"@)
}

$noteHtml = if ($Note) { "<p class=""note"">$(Encode $Note)</p>" } else { '' }
$page = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>$(Encode $Title)</title>
<style>
body { margin: 24px; background: #eceae6; color: #1d1d1b; font: 15px/1.4 Segoe UI, Helvetica, Arial, sans-serif; }
h1 { font-size: 20px; margin: 0 0 4px; }
.note { margin: 0 0 16px; }
.grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(${TileWidth}px, 1fr)); gap: 16px; }
.tile { margin: 0; background: #fff; border: 1px solid #c9c6bf; }
.tile.flagged { border: 2px solid #b3261e; }
.media { background: #808080; min-height: 120px; display: flex; flex-direction: column; align-items: center; justify-content: center; }
.media img, .media video { display: block; width: 100%; height: ${TileWidth}px; object-fit: contain; }
.media audio { width: 92%; margin: 16px 0 8px; }
.open { color: #fff; margin: 6px; }
.none { color: #fff; padding: 24px; }
figcaption { padding: 8px 10px; }
.num { display: inline-block; min-width: 1.6em; padding: 0 4px; margin-right: 6px; background: #1d1d1b; color: #fff; font-weight: 700; text-align: center; }
.flag { margin: 0; padding: 0 10px 8px; color: #b3261e; }
</style>
</head>
<body>
<h1>$(Encode $Title)</h1>
$noteHtml
<div class="grid">
$($tiles -join "`n")
</div>
</body>
</html>
"@

[IO.File]::WriteAllText($outFull, $page, (New-Object System.Text.UTF8Encoding $false))
Write-Output "Contact sheet: $Out ($($items.Count) previews)"
if ($missing.Count) {
    Write-Output "Missing preview files, flagged on the sheet: $($missing -join '; ')"
}
if ($Open) { Invoke-Item -LiteralPath $outFull }
if ($missing.Count) { exit 1 }
exit 0

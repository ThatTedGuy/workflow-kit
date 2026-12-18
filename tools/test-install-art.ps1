# The art part of tools/test-install.ps1: the art scripts (art-list.ps1 and
# contact-sheet.ps1) and the art checks in the doc and license checks, on the
# samples in tests/art/. test-install.ps1 dot-sources it, so it shares that
# script's helpers (Check, Run-Install, $PSExe) and test folder. Don't run it alone.

Write-Output 'Art scripts'
# Their own project, in production, with the samples from tests/art/.
$artProject = Join-Path $base 'art-project'
$r = Run-Install @('-Project', $artProject, '-Answers', $Answers)
Check 'install for the art scripts succeeds' ($r.Code -eq 0) $r.Output
$samples = Join-Path $KitRoot 'tests/art'
function Run-Art([string[]]$ArtArgs) {
    Push-Location $artProject
    $out = & $PSExe @PSArgs -File '.agents/kit/tools/art-list.ps1' @ArtArgs 2>&1 | Out-String
    $code = $LASTEXITCODE
    Pop-Location
    return [pscustomobject]@{ Code = $code; Output = $out }
}
$r = Run-Art @('-Next', '1.1.1')
Check 'helper says when there is no asset list yet' ($r.Code -eq 0 -and $r.Output -match 'No asset list yet') $r.Output
$artDocs = Join-Path $artProject 'docs/art'
New-Item -ItemType Directory -Path (Join-Path $artDocs 'assets') -Force | Out-Null
$index = Get-Content -LiteralPath (Join-Path $artProject '.agents/skills/art/asset-list-template.md') -Encoding UTF8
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
$artClaude = Join-Path $artProject 'AGENTS.md'
(Get-Content -LiteralPath $artClaude) -replace '\*\*Art batch size:\*\* 10', '**Art batch size:** 2' | Set-Content -LiteralPath $artClaude -Encoding utf8
$r = Run-Art @('-Next', '1.1.1')
Check '-Next reads "Art batch size" from AGENTS.md' ($r.Output -match 'batch size 2' -and $r.Output -match 'fridge' -and $r.Output -notmatch 'cereal box') $r.Output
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
    $out = & $PSExe @PSArgs -File '.agents/kit/tools/contact-sheet.ps1' @sheetArgs 2>&1 | Out-String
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
Set-Content -LiteralPath $csv -Encoding utf8 -Value @('Number,Label,File,Flag,Benchmark', '1,crate,.art-scratch/crate.png,,',
    '2,new crate,.art-scratch/crate.png,,.art-scratch/crate.png')
$r = Run-Sheet
Check 'contact sheet: an asset with a benchmark is shown next to it' ($r.Code -eq 0 -and
    ([regex]::Matches($r.Html, '<figure class="tile wide">')).Count -eq 1 -and ([regex]::Matches($r.Html, '<img src="crate\.png"')).Count -eq 3 -and
    $r.Html -match '(?s)<span class="side">New</span>.*<span class="side">Benchmark: crate</span>.*<span class="num">2</span> new crate') $r.Output
Add-Content -LiteralPath $csv -Value '3,other crate,.art-scratch/crate.png,,.art-scratch/gone.png'
$r = Run-Sheet
Check 'contact sheet: a missing benchmark is flagged and fails' ($r.Code -eq 1 -and $r.Output -match '3 benchmark \.art-scratch/gone\.png' -and
    $r.Html -match '<figure class="tile wide flagged">') $r.Output
Write-Output 'Art checks: doc check and license check'
function Run-ArtDoc {
    Push-Location $artProject
    $out = & $PSExe @PSArgs -File '.agents/kit/tools/check-docs.ps1' 2>&1 | Out-String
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
    Set-Content -LiteralPath (Join-Path $artProject '.agents/kit-settings.psd1') -Value "@{ $Settings }" -Encoding ascii
    $out = & $PSExe @PSArgs -File (Join-Path $artProject '.agents/kit/tools/check-credits.ps1') 2>&1 | Out-String
    return [pscustomobject]@{ Code = $LASTEXITCODE; Output = $out }
}
$r = Run-ArtCredits ''
Check 'without ArtCreditFolders, a broad own-work entry covers a generated file' ($r.Code -eq 0) $r.Output
$r = Run-ArtCredits "ArtCreditFolders = @('Content/Props/Generated')"
Check 'in an art folder, a broad entry no longer covers it' ($r.Code -eq 1 -and $r.Output -match 'Content/Props/Generated/crate\.png\s+\(asset file in art folder') $r.Output
Add-Content -LiteralPath (Join-Path $artProject 'CREDITS.md') -Value "`n## Generated props`n`n- Files: ``Content/Props/Generated/```n- Generated with: a test tool`n- License: CC0`n"
$r = Run-ArtCredits "ArtCreditFolders = @('Content/Props/Generated/')"
Check 'an entry for the art folder covers it' ($r.Code -eq 0) $r.Output

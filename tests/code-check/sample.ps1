# Sample PowerShell file for the code check tests.
param([string]$Name)

function Get-Greeting([string]$Who) {
    $text = "Hello { $Who }"
    $quote = 'it''s {'
    $items = @(1, 2, 3) | ForEach-Object {
        $_ * 2
    }
    <# block { comment #>
    return "$text $quote $($items.Count)"
}

function Get-Short {
    return 1
}

Write-Host (Get-Greeting $Name)

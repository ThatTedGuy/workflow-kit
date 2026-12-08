# Shared parsing for check-code.ps1, which dot-sources it. Reads one code file
# into lines, finds its functions, and gives the normalized lines that the
# duplicate search compares. Plain PowerShell, so it runs in 7 and in 5.1.
#
# How it reads code, and its known limits:
#   - Brace languages (C, C++, C#, Java, JavaScript, TypeScript, Go, Rust, Swift,
#     Kotlin, PowerShell): comments and strings are found by one regex pass, then
#     braces are matched. A "{" after a header that ends in ")" (plus return types
#     and qualifiers such as const or throws), or after a function keyword (function,
#     func, fn, fun), opens a function. Control statements, classes, structs,
#     namespaces, and initializers don't.
#   - Python and GDScript: a def or func line opens a function, and its body is the
#     lines indented deeper. Docstrings count as comments.
#   - Other types in CodeExtensions get the file, line, and duplicate checks only.
#   - A "{" inside open parentheses, such as a callback passed to a call, belongs
#     to the function around it. Functions inside functions count toward the outer
#     one. A callback at the top of a file, such as describe(() => {...}), is not a
#     function, so test files often have no function-length check.
#   - Function length counts the lines between the braces (or the indented body)
#     that aren't blank or only comments. Lines inside a multi-line string count.
#   - Preprocessor lines and lines that are only an all-caps macro, such as
#     EXPORT_API(...) or DECLARE_BODY(), are skipped when reading headers.
#   - Not handled: JavaScript regex literals that contain braces or quotes, C++
#     constructor initializer lists that use braces (Foo() : a{1} {), string
#     interpolation that nests the same quote, and a function whose header is only
#     an all-caps macro with the brace on the next line, such as TEST(Suite, Name).
#     These are rare; a wrong result shows as a missing or merged function, never
#     as a crash.
#   - No nesting-depth check: brace depth counts lambdas, object literals, and
#     initializer lists as nesting, so it would raise too many false alarms.

$CodeBraceStyles = @{
    '.c' = 'c'; '.h' = 'c'; '.cpp' = 'c'; '.cc' = 'c'; '.cxx' = 'c'; '.hpp' = 'c'; '.hh' = 'c'; '.hxx' = 'c'
    '.inl' = 'c'; '.ipp' = 'c'; '.cs' = 'c'; '.java' = 'c'; '.kt' = 'c'; '.kts' = 'c'; '.swift' = 'c'
    '.go' = 'c'; '.rs' = 'c'; '.js' = 'js'; '.jsx' = 'js'; '.mjs' = 'js'; '.cjs' = 'js'; '.ts' = 'js'
    '.tsx' = 'js'; '.ps1' = 'ps'; '.psm1' = 'ps'; '.py' = 'py'; '.gd' = 'py'
}

# Comments (group c) and strings (group s), tried left to right at each position.
$CodeTokenPatterns = @{
    'c'  = '(?<c>/\*[\s\S]*?(?:\*/|\z))|(?<c>//[^\r\n]*)|(?<s>"""[\s\S]*?(?:"""|\z))|(?<s>@"(?:[^"]|"")*"?)' +
           '|(?<s>R"(?<d>[^(\s"\\]{0,16})\([\s\S]*?\)\k<d>")|(?<s>"(?:\\.|[^"\\\r\n])*"?)' +
           '|(?<s>''(?:\\.[^\r\n'']{0,9}|[^''\\\r\n])'')|(?<s>`[^`]*`)'
    'js' = '(?<c>/\*[\s\S]*?(?:\*/|\z))|(?<c>//[^\r\n]*)|(?<s>"(?:\\.|[^"\\\r\n])*"?)' +
           '|(?<s>''(?:\\.|[^''\\\r\n])*''?)|(?<s>`(?:\\[\s\S]|[^`\\])*`?)'
    'ps' = '(?<c><#[\s\S]*?(?:#>|\z))|(?<s>@"\r?\n[\s\S]*?\r?\n"@)|(?<s>@''\r?\n[\s\S]*?\r?\n''@)' +
           '|(?<c>#[^\r\n]*)|(?<s>"(?:`[\s\S]|""|[^"`])*"?)|(?<s>''(?:''''|[^''])*''?)'
    'py' = '(?<s>[rRbBuUfF]{0,2}"""[\s\S]*?(?:"""|\z))|(?<s>[rRbBuUfF]{0,2}''''''[\s\S]*?(?:''''''|\z))' +
           '|(?<c>#[^\r\n]*)|(?<s>"(?:\\.|[^"\\\r\n])*"?)|(?<s>''(?:\\.|[^''\\\r\n])*''?)'
}
$CodeTokenRegex = @{}
foreach ($k in $CodeTokenPatterns.Keys) { $CodeTokenRegex[$k] = New-Object regex($CodeTokenPatterns[$k], 'Compiled') }

# Lines the header reader skips in brace languages: preprocessor lines (with their
# \ continuations) and lines that are only an all-caps macro, such as DECLARE_BODY().
$CodeSkipLineRegex = New-Object regex(('(?m)^[ \t]*#[ \t]*(?:if|ifdef|ifndef|elif|else|endif|define|undef|include|pragma|region|' +
    'endregion|error|warning|line|import)\b(?:[^\n]*\\\r?\n)*[^\n]*|^[ \t]*[A-Z_][A-Z0-9_]*[ \t]*(?:\([^;{}\n]*\))?[ \t]*\r?$'))

$CodeControlWords = @('if', 'else', 'elseif', 'for', 'foreach', 'while', 'switch', 'catch', 'using', 'lock', 'fixed',
    'with', 'when', 'synchronized', 'until', 'return', 'await', 'unsafe', 'checked', 'unchecked', 'try', 'do',
    'trap', 'match', 'guard', 'yield', 'throw', 'case', 'new', 'sizeof', 'typeof', 'defer')
$CodeTypeWords = '\b(?:class|struct|enum|interface|namespace|union|impl|trait|record|extension|protocol|object|module|mod)\b'

# Returns the brace style for a path's extension, or $null for a line-only type.
function Get-CodeStyle([string]$path) {
    $ext = [IO.Path]::GetExtension($path).ToLowerInvariant()
    if ($CodeBraceStyles.ContainsKey($ext)) { return $CodeBraceStyles[$ext] }
    return $null
}

# Reads text into a model: the raw lines, the lines with comments removed
# (strings kept, for the duplicate search), a skeleton with comments and string
# contents removed (for structure), and a running count of code lines.
function Read-CodeModel([string]$text, [string]$path) {
    $text = $text -replace "`r`n", "`n"
    if ($text.EndsWith("`n")) { $text = $text.Substring(0, $text.Length - 1) }
    $style = Get-CodeStyle $path
    $noComments = $text
    $skeleton = $text
    if ($style) {
        $sbCode = New-Object System.Text.StringBuilder($text.Length)
        $sbSkel = New-Object System.Text.StringBuilder($text.Length)
        $pos = 0
        foreach ($m in $CodeTokenRegex[$style].Matches($text)) {
            $between = $text.Substring($pos, $m.Index - $pos)
            [void]$sbCode.Append($between); [void]$sbSkel.Append($between)
            $breaks = [string]::new([char]10, ($m.Value.Length - $m.Value.Replace("`n", '').Length))
            $isComment = $m.Groups['c'].Success
            if (-not $isComment -and $style -eq 'py' -and $m.Value -match '^[rRbBuUfF]{0,2}("""|'''''')') {
                # A triple-quoted string that starts a line is a docstring: a comment.
                $lineStart = $text.LastIndexOf("`n", [Math]::Max(0, $m.Index - 1)) + 1
                if ($m.Index -eq 0) { $lineStart = 0 }
                $isComment = ($text.Substring($lineStart, $m.Index - $lineStart).Trim() -eq '')
            }
            if ($isComment) { [void]$sbCode.Append($breaks); [void]$sbSkel.Append($breaks) }
            else { [void]$sbCode.Append($m.Value); [void]$sbSkel.Append('""' + $breaks) }
            $pos = $m.Index + $m.Length
        }
        [void]$sbCode.Append($text.Substring($pos)); [void]$sbSkel.Append($text.Substring($pos))
        $noComments = $sbCode.ToString()
        $skeleton = $sbSkel.ToString()
        if ($style -ne 'py') {
            # Blank the skipped lines but keep their line breaks, so line numbers hold.
            $skeleton = $CodeSkipLineRegex.Replace($skeleton, [System.Text.RegularExpressions.MatchEvaluator] {
                param($s) [string]::new([char]10, ($s.Value.Length - $s.Value.Replace("`n", '').Length)) })
        }
    }
    $lines = $text.Split("`n")
    $codeLines = $noComments.Split("`n")
    # codeCount[i] = code lines among lines 1..i, so a range's count is one subtraction.
    $codeCount = New-Object int[] ($lines.Count + 1)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $codeCount[$i + 1] = $codeCount[$i] + [int]($codeLines[$i].Trim() -ne '')
    }
    return [pscustomobject]@{
        Path = $path; Style = $style; Lines = $lines; CodeLines = $codeLines
        Skeleton = $skeleton; CodeCount = $codeCount; Functions = $null
    }
}

# Code lines from line $from to line $to, both 1-based and included.
function Get-CodeLineCount($model, [int]$from, [int]$to) {
    if ($to -lt $from) { return 0 }
    return $model.CodeCount[$to] - $model.CodeCount[$from - 1]
}

# Every function in the file: Name, Line (where its name is), Length (code lines),
# and Start and End (its body's first and last line). Found once, then kept.
function Get-CodeFunctions($model) {
    if ($null -eq $model.Functions) {
        if ($model.Style -eq 'py') { $model.Functions = @(Get-IndentFunctions $model) }
        elseif ($model.Style) { $model.Functions = @(Get-BraceFunctions $model) }
        else { $model.Functions = @() }
    }
    return $model.Functions
}

function Get-IndentFunctions($model) {
    $skel = $model.Skeleton.Split("`n")
    $defPattern = if ($model.Path -like '*.gd') { '^(\s*)(?:static\s+)?func\s+(\w+)' } else { '^(\s*)(?:async\s+)?def\s+(\w+)' }
    $found = @()
    $i = 0
    while ($i -lt $skel.Count) {
        if ($skel[$i] -notmatch $defPattern) { $i++; continue }
        $indent = ($Matches[1] -replace "`t", '    ').Length
        $name = $Matches[2]
        # A signature can wrap over several lines and end at the def's own indent,
        # as "    ) -> int:". The body starts after the line where its brackets close.
        $start = $i
        $open = 0
        do {
            $line = $skel[$start]
            $open += ($line.Length - ($line -replace '[(\[]', '').Length) - ($line.Length - ($line -replace '[)\]]', '').Length)
            if ($open -le 0) { break }
            $start++
        } while ($start -lt $skel.Count)
        $j = $start + 1
        while ($j -lt $skel.Count) {
            $s = $skel[$j]
            if ($s.Trim() -ne '') {
                $lead = ($s -replace '^(\s*).*$', '$1' -replace "`t", '    ').Length
                if ($lead -le $indent) { break }
            }
            $j++
        }
        # Body: the lines after the signature, up to the last line before $j.
        $found += [pscustomobject]@{ Name = $name; Line = $i + 1; Start = $start + 2; End = $j
            Length = (Get-CodeLineCount $model ($start + 2) $j) }
        $i = $j
    }
    return $found
}

# Line number (1-based) of a character index in the skeleton.
function Get-LineAt([int[]]$lineStarts, [int]$index) {
    $k = [Array]::BinarySearch($lineStarts, $index)
    if ($k -lt 0) { $k = (-bnot $k) - 1 }
    return $k + 1
}

# Where the last statement in a header starts. Many languages end a statement at a
# line break, so the header is cut at the last top-level line break, unless the
# lines around it carry one statement on (a line starting with ":" or "->", or
# ending with "," or "=").
function Get-StatementStart([string]$header) {
    $depth = 0
    $cuts = @()
    foreach ($m in [regex]::Matches($header, '[()\[\]\n]')) {
        if ('(['.Contains($m.Value)) { $depth++ } elseif (')]'.Contains($m.Value)) { if ($depth -gt 0) { $depth-- } }
        elseif ($depth -eq 0) { $cuts += $m.Index }
    }
    for ($k = $cuts.Count - 1; $k -ge 0; $k--) {
        $next = $header.Substring($cuts[$k] + 1).TrimStart()
        $prev = $header.Substring(0, $cuts[$k]).TrimEnd()
        if (-not $next) { continue }
        if ($next -match '^(?::|,|\.|->|=>|\?|&&|\|\||(?:throws|where|extends|implements|const|override|noexcept|requires)\b)') { continue }
        if ($prev -match '(?:[(,=:+\-*/&|<.]|->)$') { continue }
        return $cuts[$k] + 1
    }
    return 0
}

# Decides whether the text before a "{" opens a function. Returns its name and the
# name's offset in the header, or $null.
function Test-FunctionHeader([string]$header, [string]$style) {
    $start = Get-StatementStart $header
    $h = $header.Substring($start)
    $h = $h -replace '^[\s,;]+', '' -replace '^(?:(?:public|private|protected|internal)\s*:\s*)+', ''
    $start = $header.Length - $h.Length
    $flat = ($h -replace '\s+', ' ').Trim()
    if (-not $flat) { return $null }
    $first = ($flat -split '[\s(]', 2)[0]
    if ($CodeControlWords -contains $first) { return $null }
    # A function keyword makes it one. PowerShell's are any case; the rest exact.
    if ($style -eq 'ps') {
        if ($h -match '(?i)^(?:function|filter|workflow)\s+([\w:.-]+)') { return @($Matches[1], ($start + $h.IndexOf($Matches[1]))) }
        return $null
    }
    if ($h -cmatch '\b(?:function|func|fn|fun)\b\s*(?:\([^)]*\)\s*)?(?:<[^>]*>\s*)?([\w$.]*)') {
        $n = $Matches[1]; if (-not $n) { $n = '(anonymous)' }
        return @($n, ($start + [Math]::Max(0, $h.IndexOf($n))))
    }
    # An arrow function assigned to a name: f = (a) => { or onClick: () => {
    if ($flat -match '([\w$]+)\s*[=:]\s*(?:async\s*)?(?:\([^()]*\)|[\w$]+)\s*(?::\s*[^=]+)?=>$') {
        return @($Matches[1], ($start + $h.IndexOf($Matches[1])))
    }
    if ($flat -cmatch $CodeTypeWords) { return $null }
    # Otherwise: ends in ")" plus optional qualifiers, and isn't an assignment.
    $suffix = '(?:\s*(?:const|override|final|noexcept(?:\([^)]*\))?|volatile|mutable|&&?|throws(?:\s+[\w.,\s]+)?|rethrows|async' +
        '|where\s+.+|->\s*.+|:\s*[\w.<>\[\],?|&*: ]+))*'
    if ($flat -notmatch ('\)' + $suffix + '$')) { return $null }
    $noOps = $flat -replace '\boperator\s*[^\s(]+', 'operator'
    $depth = 0
    foreach ($ch in $noOps.ToCharArray()) {
        if ('(['.Contains($ch)) { $depth++ } elseif (')]'.Contains($ch)) { $depth-- }
        elseif ($ch -eq '=' -and $depth -le 0) { return $null }
    }
    # The name: the first identifier before a top-level "(", skipping macros and annotations.
    foreach ($m in [regex]::Matches($h, '(?<![@\w])([A-Za-z_~][\w:.~]*(?:<[^()]*>)?)\s*\(')) {
        $before = $h.Substring(0, $m.Index)
        $open = ($before.Length - $before.Replace('(', '').Length) - ($before.Length - $before.Replace(')', '').Length)
        if ($open -ne 0 -or $m.Groups[1].Value -cmatch '^[A-Z_][A-Z0-9_]*$') { continue }
        return @($m.Groups[1].Value, ($start + $m.Index))
    }
    return @('(unnamed)', $start)
}

function Get-BraceFunctions($model) {
    $skel = $model.Skeleton
    $starts = New-Object System.Collections.Generic.List[int]
    $starts.Add(0)
    for ($p = $skel.IndexOf("`n"); $p -ge 0; $p = $skel.IndexOf("`n", $p + 1)) { $starts.Add($p + 1) }
    $lineStarts = $starts.ToArray()

    $found = @()
    $stack = New-Object System.Collections.Generic.List[object]
    $parens = 0
    $inFunction = 0
    $boundary = 0
    foreach ($m in [regex]::Matches($skel, '[{}();\[\]]')) {
        switch ($m.Value) {
            '(' { $parens++ }
            '[' { $parens++ }
            ')' { if ($parens -gt 0) { $parens-- } }
            ']' { if ($parens -gt 0) { $parens-- } }
            ';' { if ($parens -eq 0) { $boundary = $m.Index + 1 } }
            '{' {
                $frame = [pscustomobject]@{ Func = $false; Parens = $parens; Name = $null; NameIndex = 0; Open = $m.Index }
                if ($parens -eq 0 -and $inFunction -eq 0) {
                    $hit = Test-FunctionHeader $skel.Substring($boundary, $m.Index - $boundary) $model.Style
                    if ($hit) { $frame.Func = $true; $frame.Name = $hit[0]; $frame.NameIndex = $boundary + $hit[1] }
                }
                if ($frame.Func) { $inFunction++ }
                $stack.Add($frame)
                $parens = 0
                $boundary = $m.Index + 1
            }
            '}' {
                if ($stack.Count -eq 0) { $boundary = $m.Index + 1; continue }
                $frame = $stack[$stack.Count - 1]
                $stack.RemoveAt($stack.Count - 1)
                $parens = $frame.Parens
                if ($frame.Func) {
                    $inFunction--
                    $openLine = Get-LineAt $lineStarts $frame.Open
                    $closeLine = Get-LineAt $lineStarts $m.Index
                    $found += [pscustomobject]@{
                        Name = $frame.Name; Line = (Get-LineAt $lineStarts $frame.NameIndex)
                        Start = $openLine + 1; End = $closeLine - 1
                        Length = (Get-CodeLineCount $model ($openLine + 1) ($closeLine - 1))
                    }
                }
                $boundary = $m.Index + 1
            }
        }
    }
    return $found
}

# Lines the duplicate search ignores, after trimming: blank, brace-only, imports,
# access labels, macro-only lines, annotations, and tiny statements that repeat
# everywhere.
$CodeDupSkip = New-Object regex(('^(?:' + (@(
    '[{}()\[\];,]*',
    '(?:\}\s*)?(?:else|try|finally|do)\s*:?\s*\{?',
    '#\s*\w+.*',
    '(?:import|from\s+\S+\s+import|using(?!\s*\()|package|use|extern\s+crate|require|extends|class_name)\b.*',
    '(?:public|private|protected|internal)\s*:',
    '[A-Z_][A-Z0-9_]*\s*(?:\(.*\))?',
    '@\w+(?:\(.*\))?',
    '\[[\w.]+(?:\(.*\))?\]',
    '(?:pass|break|continue|return|default)\s*[:;]?'
) -join '|') + ')$'), 'Compiled')

# The lines the duplicate search compares: whitespace collapsed, with the line
# number each came from. In C-style languages only lines inside function bodies
# count, since the rest is declarations, fields, and macros that sibling classes
# repeat on purpose. Script languages keep every line: top-level code is logic.
function Get-NormalizedLines($model) {
    $text = New-Object System.Collections.Generic.List[string]
    $nums = New-Object System.Collections.Generic.List[int]
    $inBody = $null
    if ($model.Style -eq 'c') {
        $inBody = New-Object bool[] ($model.CodeLines.Count + 1)
        foreach ($fn in (Get-CodeFunctions $model)) { for ($k = $fn.Start; $k -le $fn.End; $k++) { $inBody[$k] = $true } }
    }
    for ($i = 0; $i -lt $model.CodeLines.Count; $i++) {
        if ($inBody -and -not $inBody[$i + 1]) { continue }
        $n = ($model.CodeLines[$i] -replace '\s+', ' ').Trim()
        if ($CodeDupSkip.IsMatch($n)) { continue }
        $text.Add($n); $nums.Add($i + 1)
    }
    return [pscustomobject]@{ Text = $text.ToArray(); Line = $nums.ToArray() }
}

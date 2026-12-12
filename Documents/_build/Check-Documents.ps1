#Requires -Version 7.3
<#
  Check-Documents.ps1 - format checks of every Markdown document under Documents/
  (Documents/Export/ is skipped).

  Checks
  - plain ASCII and LF line endings (no CR, no byte above 127);
  - documents outside User-Manuals start with "# <Title>" and the 8-field header block, in order;
    Status is Draft, Reviewed by owner or Current;
  - user manuals start with "# <Title>", "- Audience:", "- Version:", "- Date:", and each has a
    register entry "### User-Manuals/<file>" in Documents/README.md with the 8 fields (and every
    register entry has its file);
  - screenshot placeholders have the exact form
    "[Screenshot: <screen> - supplied by Gashpy Software]";
  - no remote images (the export makes no network calls); with pandoc installed, every image
    target must be images/<name>.<png|jpg|gif|svg> next to the document and no raw block
    (openxml, html, ...) is allowed;
  - no secret-like text (connection-string parts, password assignments, private IP addresses,
    mail addresses other than the example domains; since step DA1 also password hashes and salts
    in the form of Common.HashPassword, and DPAPI-protected values);
  - step DA1: the optional "Commit" field (the SHA the document was last verified against) right
    after "Applies to", in a header block or a manual's register entry: a WARNING when it is
    missing or empty (exit code unchanged), a failure when it is not right after "Applies to";
  - every Mermaid block parses, when mermaid-cli and node are found; otherwise the Mermaid check
    is reported as skipped, with what was searched and the fix. Step DT2: mermaid-cli is found by
    the script (BMMS_DOC_TOOLS, C:\Tools\bmms-doc-tools, the global npm folder %APPDATA%\npm, then
    mmdc on PATH) and printed as "mermaid-cli: <version> (<package folder>)"; a -Mmdc that is not a
    mermaid-cli install stops the check before anything runs. The parse writes temporary files only
    under Documents/Export/_check/ (removed at the end, also after a failure) and starts a
    headless browser with all network traffic blocked. Step DT1: the browser is -Edge, else the
    installed Microsoft Edge, else the newest chrome-headless-shell cached by puppeteer, each
    probed with a tiny diagram first; the run prints "Mermaid browser: <name> <version> (<path>)".
    When the chosen browser fails during the run, the run is repeated once with the next one
    (not with -Edge). When no browser works, that is one failure, not one per block. Step SX6:
    each block gets at most -MermaidTimeoutSec seconds (default 60, 10 to 600); a block that takes
    longer is stopped with its browser, reported as one failure ("<file>:<line>: Mermaid block did
    not finish within <n> s; it was stopped and the check went on with the next block.") and the
    check goes on with the next block.

  Exit code 0 when every check passes, 1 otherwise.

  Usage (from the repository root):
    pwsh -File Documents/_build/Check-Documents.ps1
    -Mmdc only when mermaid-cli is somewhere else (no fallback when given). Accepted: the package
      folder ...\node_modules\@mermaid-js\mermaid-cli, a local shim ...\node_modules\.bin\mmdc(.cmd|.ps1),
      a global npm shim <npm folder>\mmdc(.cmd|.ps1), or ...\@mermaid-js\mermaid-cli\src\cli.js; e.g.
    pwsh -File Documents/_build/Check-Documents.ps1 -Mmdc "$env:APPDATA\npm\node_modules\@mermaid-js\mermaid-cli"
    -Edge <browser .exe> only to force one browser (it is probed and never replaced).
    -MermaidTimeoutSec <10 to 600> the time each Mermaid block may take (default 60).
#>
[CmdletBinding()]
param(
    [string]$Mmdc,
    [string]$Edge,
    [ValidateRange(10, 600)][int]$MermaidTimeoutSec = 60
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Native programs get their arguments quoted the standard way (each argument stays one argument).
$PSNativeCommandArgumentPassing = 'Standard'

. (Join-Path $PSScriptRoot 'DocTools.ps1')

# Step DT1: a wrong -Edge stops the check before anything runs. Step DT2: mermaid-cli and node are
# found first, and a -Mmdc that is not a mermaid-cli install stops the check too (no fallback).
$hintProblem = Test-DocBrowserHint $Edge
$mermaid = Resolve-DocMermaidCli -Hint $Mmdc
$refused = @()
if ($mermaid.Missing -eq 'hint') { $refused += $mermaid.Message }
if ($hintProblem) { $refused += $hintProblem }
if ($refused.Count -gt 0) { $refused | ForEach-Object { Write-Output "Check refused: $_" }; exit 1 }

$repo = Get-DocRepoRoot
$docs = Join-Path $repo 'Documents'
$exportDir = Join-Path $docs 'Export'
$failures = [System.Collections.Generic.List[string]]::new()
function Add-Fail([string]$msg) { $failures.Add($msg) }
$warnings = [System.Collections.Generic.List[string]]::new()
function Add-CommitNote([string]$where, [string]$state) {
    if ($state -eq 'misplaced') { Add-Fail "${where}: field 'Commit' must come right after 'Applies to'" }
    elseif ($state) { $warnings.Add("${where}: 'Commit' field is $state") }
}

$exportReadme = Join-Path $exportDir 'README.md'
$files = Get-ChildItem -LiteralPath $docs -Recurse -File -Force -Filter '*.md' |
    Where-Object { (-not (Test-DocUnder $_.FullName $exportDir)) -or ($_.FullName -eq $exportReadme) }

$headerFields = @('Title', 'Audience', 'Shipped', 'Applies to', 'Last updated by', 'Status', 'Verified against', 'To confirm')
$statuses = @('Draft', 'Reviewed by owner', 'Current')

$readme = Join-Path $docs 'README.md'
$register = Get-DocRegister -ReadmePath $readme

$mermaidBlocks = [System.Collections.Generic.List[object]]::new()

foreach ($f in $files) {
    $rel = Get-DocRelPath $repo $f.FullName
    $bytes = [IO.File]::ReadAllBytes($f.FullName)
    if ($bytes -contains 13) { Add-Fail "${rel}: CR found (LF line endings required)" }
    $high = @($bytes | Where-Object { $_ -gt 127 }).Count
    if ($high -gt 0) { Add-Fail "${rel}: $high byte(s) above 127 (plain ASCII required)" }

    $text = [Text.Encoding]::ASCII.GetString($bytes).Replace("`r", '')
    $lines = $text.Split("`n")

    if ($lines[0] -notmatch '^# \S') { Add-Fail "${rel}: line 1 is not '# <Title>'" }

    $isManual = $rel.StartsWith('Documents/User-Manuals/')
    if ($isManual) {
        $expect = @('- Audience: ', '- Version: ', '- Date: ')
        for ($k = 0; $k -lt 3; $k++) {
            if ($lines.Count -le 2 + $k -or -not $lines[2 + $k].StartsWith($expect[$k])) {
                Add-Fail "${rel}: line $(3 + $k) must start with '$($expect[$k].Trim())'"
            }
        }
        $key = $rel.Substring('Documents/'.Length)
        if (-not $register.ContainsKey($key)) {
            Add-Fail "${rel}: no register entry '### $key' in Documents/README.md"
        } else {
            $entry = $register[$key]
            foreach ($h in $headerFields) { if (-not $entry.Contains($h)) { Add-Fail "Documents/README.md register ${key}: field '$h' missing" } }
            Add-CommitNote "Documents/README.md register $key" (Test-DocCommitField $entry)
            if ($entry.Contains('Status') -and $statuses -notcontains $entry['Status']) { Add-Fail "Documents/README.md register ${key}: Status '$($entry['Status'])' not allowed" }
        }
    } else {
        $fields = Get-DocHeader -Lines $lines
        if ($null -eq $fields) {
            Add-Fail "${rel}: header block missing (line 3 onwards must be the 8 fields)"
        } else {
            $names = Get-DocFieldNamesWithoutCommit $fields
            Add-CommitNote $rel (Test-DocCommitField $fields)
            for ($k = 0; $k -lt $headerFields.Count; $k++) {
                if ($names.Count -le $k -or $names[$k] -ne $headerFields[$k]) {
                    Add-Fail "${rel}: header field $($k + 1) must be '$($headerFields[$k])'"
                    break
                }
            }
            if ($fields.Contains('Status') -and $statuses -notcontains $fields['Status']) { Add-Fail "${rel}: Status '$($fields['Status'])' not allowed" }
        }
    }

    $inFence = $false
    $fenceLang = ''
    $blockStart = 0
    $block = [System.Text.StringBuilder]::new()
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^```') {
            if (-not $inFence) {
                $inFence = $true; $fenceLang = $line.Substring(3).Trim(); $blockStart = $i + 1; [void]$block.Clear()
            } else {
                if ($fenceLang -eq 'mermaid') { $mermaidBlocks.Add([pscustomobject]@{ File = $rel; Line = $blockStart; Text = $block.ToString() }) }
                $inFence = $false
            }
            continue
        }
        if ($inFence) { [void]$block.AppendLine($line); continue }

        # Placeholders quoted as inline code (in the rules) are not placeholders.
        $plain = [regex]::Replace($line, '`[^`]*`', '')
        if ($plain -match '\[Screenshot' -and $plain.Trim() -notmatch '^\[Screenshot: [^\]]+ - supplied by Gashpy Software\]$') {
            Add-Fail "${rel}:$($i + 1): screenshot placeholder not in the form '[Screenshot: <screen> - supplied by Gashpy Software]'"
        }
        if ($line -match '!\[[^\]]*\]\(\s*(https?:|//)' -or $line -match '<img[^>]+src\s*=\s*["'']?(https?:|//)') {
            Add-Fail "${rel}:$($i + 1): remote image (only local images are allowed)"
        }
        $secret = Find-DocSecret $line
        if ($secret) { Add-Fail "${rel}:$($i + 1): secret-like text '$secret'" }
    }
    if ($inFence) { Add-Fail "${rel}: code fence opened at line $blockStart is not closed" }
}

# Structure check through pandoc (image targets, raw blocks), when pandoc is installed.
$pandocPath = Find-DocPandoc
$astNote = ''
if ($pandocPath) {
    foreach ($f in $files) {
        foreach ($pr in (Test-DocAst -PandocPath $pandocPath -File $f.FullName)) { Add-Fail "$(Get-DocRelPath $repo $f.FullName): $pr" }
    }
    $astNote = 'checked'
} else {
    $astNote = 'SKIPPED: pandoc not found'
}

foreach ($key in $register.Keys) {
    if (-not (Test-Path -LiteralPath (Join-Path $docs $key))) { Add-Fail "Documents/README.md register: '$key' has no file" }
}

# Mermaid parse
$mermaidNote = ''
if ($mermaidBlocks.Count -eq 0) {
    $mermaidNote = 'no Mermaid blocks'
} elseif (-not $mermaid.Ok) {
    # Step DT2: what was searched and the fix; never a browser message.
    Write-Output $mermaid.Message
    $what = if ($mermaid.Missing -eq 'node') { 'node not found' } else { 'mermaid-cli not found' }
    $mermaidNote = "SKIPPED: $what ($($mermaidBlocks.Count) block(s) not parsed)"
} else {
    Write-Output $mermaid.Line
    # Step DT1: a probed headless browser; one failure (never one per block) when none works.
    $notRun = "NOT RUN, no working headless browser ($($mermaidBlocks.Count) block(s) not parsed)"
    $sel = Select-DocMermaidBrowser -Mermaid $mermaid -Hint $Edge
    $sel.Lines | ForEach-Object { Write-Output $_ }
    if ($sel.Refusal) {
        Add-Fail $sel.Refusal
        $mermaidNote = $notRun
    } else {
        $work = Join-Path $exportDir '_check'
        $stale = Remove-DocWorkDir $work
        if ($stale) {
            Add-Fail "Documents/Export/_check could not be removed before the Mermaid check ($(Protect-DocText $stale)); close the program that holds it and delete the folder."
            $mermaidNote = "NOT RUN, the work folder is locked ($($mermaidBlocks.Count) block(s) not parsed)"
        } else {
            try {
                New-Item -ItemType Directory -Path $work | Out-Null
                $jobs = [System.Collections.Generic.List[object]]::new()
                $n = 0
                foreach ($b in $mermaidBlocks) {
                    $n++
                    $in = Join-Path $work ("m{0:D3}.mmd" -f $n)
                    [IO.File]::WriteAllText($in, $b.Text, [Text.Encoding]::ASCII)
                    $jobs.Add([pscustomobject]@{ In = $in; Out = (Join-Path $work ("m{0:D3}.svg" -f $n)); Where = "$($b.File):$($b.Line): Mermaid block does not parse"
                                                 Block = "$($b.File):$($b.Line): Mermaid block"; TimeoutNote = ' and the check went on with the next block' })
                }
                $run = Invoke-DocMermaidRun -Mermaid $mermaid -Selection $sel -Jobs $jobs.ToArray() -WorkDir $work -BlockTimeoutSec $MermaidTimeoutSec
                $run.Lines | ForEach-Object { Write-Output $_ }
                if ($run.Fatal) {
                    Add-Fail $run.Fatal
                    $mermaidNote = $notRun
                } else {
                    foreach ($f in $run.Failures) { Add-Fail $f }
                    $mermaidNote = "$n block(s) parsed, $(@($run.Failures).Count) failed"
                }
            } finally {
                $left = Remove-DocWorkDir $work
                if ($left) { Add-Fail "Documents/Export/_check could not be removed ($(Protect-DocText $left)); close the program that holds it and delete the folder." }
            }
        }
    }
}

Write-Output ("Checked {0} Markdown file(s) under Documents/; register entries: {1}; images and raw blocks: {2}; Mermaid: {3}." -f @($files).Count, $register.Count, $astNote, $mermaidNote)
if ($warnings.Count -gt 0) {
    $warnings | ForEach-Object { Write-Output "WARNING $_" }
    Write-Output ("{0} warning(s) (the Commit field; a release export refuses a document without it)." -f $warnings.Count)
}
if ($failures.Count -gt 0) {
    $failures | ForEach-Object { Write-Output "FAIL $_" }
    Write-Output ("{0} failure(s)." -f $failures.Count)
    exit 1
}
Write-Output 'All document checks passed.'
exit 0

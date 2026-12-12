#Requires -Version 7.3
<#
  Export-Documents.ps1 - exports BMMS documents to Word and PDF with the Gashpy Software label.

  Made at release, not at every step. Writes only under Documents/Export/<label folder>/ and
  makes no network calls:
  - mermaid-cli renders each Mermaid block to PNG with a headless browser, all network traffic
    blocked and the browser profile inside the work folder. Step DT1: the browser is -Edge, else
    the installed Microsoft Edge, else the newest chrome-headless-shell cached by puppeteer, each
    probed with a tiny diagram first; all blocks are rendered before the first document is
    built, and when the chosen browser fails during that run it is repeated once with the next
    browser (not with -Edge). No working browser is one refusal. The run prints "Mermaid browser:
    <name> <version> (<path>)"; a successful export writes what it printed to export-log.txt in
    the export folder (paths under the user profile as %USERPROFILE%). Step SX6: each block gets
    at most -MermaidTimeoutSec seconds (default 60, 10 to 600); a block that takes longer is
    stopped with its browser and the export is refused, nothing written ("<file>: Mermaid block
    <n> did not finish within <n> s; it was stopped.");
  - pandoc converts the Markdown to .docx with Documents/_build/gashpy-reference.docx;
  - Word (COM) fills in the title, version and date in the header and footer, builds the table of
    contents, saves the .docx and saves the PDF.

  Refuses (before writing anything) any file that is outside Documents/ or inside
  Documents/Export/, whose name is not plain (letters, digits, dot, dash, underscore), that has
  an inline [[CONFIRM: ...]], a non-empty "To confirm" field (in its header block or, for a user
  manual, in its register entry), an image target other than images/<name>.<png|jpg|gif|svg>,
  any raw block (openxml, html, ...), or - for a user manual - any hit of Check-UserManuals.ps1.
  Step DA1: any file under Documents/Audit/ (audit files are internal, never exported); and for a
  release export (vX.Y.Z) a document whose "Commit" field (header block, or a manual's register
  entry) is missing or empty. A draft export only warns about the Commit field.
  Step WF2d3b2: -Draft turns a non-empty "To confirm" in a user manual's register entry (which is
  never printed) into a warning that names the open points; every other refusal stays, including
  a non-empty "To confirm" in a header block. -Draft is refused when the label is a release.
  No personal data in the shipped files: Word saves the .docx without personal information, then
  the author and 'last modified by' in docProps/core.xml are set to "Gashpy Software"; the PDF
  carries only the title and the author "Gashpy Software" as document properties. The .docx is
  saved in Word 2013+ mode (compatibilityMode 15), so Word does not open it in Compatibility Mode.
  Word updates only the table of contents (and the page numbers it lays out itself); no other
  field is refreshed.
  Step WF2d3b3: the layout. Every table row is "can't split" and the header row repeats; every
  table gets column widths measured from its content and fitted to the page width (each column at
  least its longest word, the rest to the columns with the most text); a table whose longest words
  fit only a landscape page gets landscape pages of its own (with its title, and a footer whose page
  number sits at the landscape right edge); a word wider than its column
  gives a WARNING naming the table and column (never a refusal). Label paragraphs ("Steps:", ...),
  table titles and pictures with their captions are kept with what follows. "Gashpy" is marked as
  not to be proofed. A finished .docx with a heading that has no text is refused. After Word, the
  document properties of the .docx (core.xml, app.xml, custom.xml) and the PDF (Info dictionary,
  XMP metadata, text; read with poppler's pdfinfo and pdftotext) are searched for the Windows user
  name (whole word), the machine name and "C:\Users"; a hit refuses the export. Every document is
  finished in its work folder first, and only when all have passed are they moved to the export
  folder: a refusal leaves nothing written.

  Label: "Version X.Y.Z" when HEAD carries tag vX.Y.Z equal to AssemblyInformationalVersion
  (and Documents/ has no uncommitted change); otherwise "Draft - <date>". The latest step tag
  appears only in the Export folder name (Documents/Export/Draft-<step tag>-<date>/), never in
  the document.

  The Glossary (User-Manuals/Glossary.md) is not exported on its own: it is appended to the
  Overall manual's export, and it passes the same pre-checks.

  Usage (from the repository root):
    pwsh -File Documents/_build/Export-Documents.ps1
        (the Overall manual with the Glossary, and the four role manuals)
    pwsh -File Documents/_build/Export-Documents.ps1 -Files Documents/Data-Flow/00-Notation.md
    pwsh -File Documents/_build/Export-Documents.ps1 -Draft
        (a draft of the manuals while their register still lists points to confirm)
  Step DT2: mermaid-cli is found by the script (BMMS_DOC_TOOLS, C:\Tools\bmms-doc-tools, the global
  npm folder %APPDATA%\npm, then mmdc on PATH) and printed, and written to export-log.txt, as
  "mermaid-cli: <version> (<package folder>)" before the "Mermaid browser" line. -Mmdc only when it
  is somewhere else (no fallback when given; a -Mmdc that is not a mermaid-cli install is refused,
  also when the files have no Mermaid block). Accepted: the package folder
  ...\node_modules\@mermaid-js\mermaid-cli, a local shim ...\node_modules\.bin\mmdc(.cmd|.ps1), a global
  npm shim <npm folder>\mmdc(.cmd|.ps1), or ...\@mermaid-js\mermaid-cli\src\cli.js.
  -MermaidTimeoutSec <10 to 600>: the time each Mermaid block may take (default 60).
#>
[CmdletBinding()]
param(
    [string[]]$Files = @(
        'Documents/User-Manuals/00-Overall.md',
        'Documents/User-Manuals/01-User.md',
        'Documents/User-Manuals/02-Manager.md',
        'Documents/User-Manuals/03-Controller.md',
        'Documents/User-Manuals/04-Admin.md'
    ),
    [switch]$NoPdf,
    [switch]$KeepWork,
    [switch]$Draft,
    [string]$Pandoc,
    [string]$Mmdc,
    [string]$Edge,
    [string]$Poppler,
    [ValidateRange(10, 600)][int]$MermaidTimeoutSec = 60
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
# Native programs get their arguments quoted the standard way (each argument stays one argument).
$PSNativeCommandArgumentPassing = 'Standard'

. (Join-Path $PSScriptRoot 'DocTools.ps1')

# "pwsh -File" passes "a.md,b.md" as one string: split it.
$Files = @($Files | ForEach-Object { $_ -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })

$repo = Get-DocRepoRoot
$docs = Join-Path $repo 'Documents'
$exportDir = Join-Path $docs 'Export'
$manualDir = Join-Path $docs 'User-Manuals'
$reference = Join-Path $PSScriptRoot 'gashpy-reference.docx'
$register = Get-DocRegister -ReadmePath (Join-Path $docs 'README.md')

# ---- tools ----
$pandocPath = Find-DocPandoc -Hint $Pandoc
if (-not $pandocPath) { throw 'pandoc not found; install it or pass -Pandoc <path to pandoc.exe>.' }
if (-not (Test-Path -LiteralPath $reference)) { throw "Word template missing: $reference (run New-ReferenceDocx.ps1)." }

# ---- label ----
$lab = Get-DocLabel -Repo $repo
if ($lab.IsRelease -and $Draft) { throw "-Draft refused, nothing written: HEAD carries the release tag $($lab.Folder); a release export cannot be a draft." }
if ($lab.IsRelease) {
    $dirty = @(& git -C $repo status --porcelain -- Documents)
    if ($dirty.Count -gt 0) { throw "Release export refused: Documents/ has uncommitted changes." }
}

# ---- pre-checks: all files must pass before anything is written ----
$refusals = [System.Collections.Generic.List[string]]::new()
$commitWarnings = [System.Collections.Generic.List[string]]::new()
$confirmWarnings = [System.Collections.Generic.List[string]]::new()   # step WF2d3b2 (-Draft)
# Step DT1: a wrong -Edge is a refusal; what the export prints also goes to export-log.txt.
$hintProblem = Test-DocBrowserHint $Edge
# Step DT2: mermaid-cli and node are found first; a -Mmdc that is not a mermaid-cli install is a
# refusal (no fallback), also when the files have no Mermaid block.
$mermaid = Resolve-DocMermaidCli -Hint $Mmdc
if ($mermaid.Missing -eq 'hint') { $refusals.Add($mermaid.Message) }
if ($hintProblem) { $refusals.Add($hintProblem) }
$logLines = [System.Collections.Generic.List[string]]::new()
function Write-ExportLine([string]$Text) { $Text = Protect-DocText $Text; $logLines.Add($Text); Write-Output $Text }
# Step DA1: the Commit field. A release export refuses a document without it; a draft warns.
function Add-CommitCheck([string]$rel, [string]$state) {
    if (-not $state) { return }
    if ($lab.IsRelease) { $refusals.Add("${rel}: release export needs the 'Commit' field filled in ($state)") }
    else { $commitWarnings.Add("${rel}: 'Commit' field is $state (a release export would refuse it)") }
}
$glossary = Join-Path $manualDir 'Glossary.md'
$overall = Join-Path $manualDir '00-Overall.md'
$checkList = [System.Collections.Generic.List[string]]::new()
foreach ($f in $Files) {
    $checkList.Add($f)
    if ([IO.Path]::GetFullPath((Join-Path $repo $f)) -eq $overall) { $checkList.Add((Get-DocRelPath $repo $glossary)) }
}
$items = foreach ($f in $checkList) {
    $full = [IO.Path]::GetFullPath((Join-Path $repo $f))
    $rel = Get-DocRelPath $repo $full
    if (-not (Test-Path -LiteralPath $full)) { $refusals.Add("${rel}: file not found"); continue }
    if (-not (Test-DocUnder $full $docs) -or (Test-DocUnder $full $exportDir) -or [IO.Path]::GetExtension($full) -ne '.md') {
        $refusals.Add("${rel}: only Markdown files inside Documents/ (not Documents/Export/) can be exported"); continue
    }
    if ([IO.Path]::GetFileName($full) -notmatch '^[A-Za-z0-9._-]+\.md$') { $refusals.Add("${rel}: file name must use only letters, digits, dot, dash and underscore"); continue }
    if (Test-DocUnder $full (Join-Path $docs 'Audit')) { $refusals.Add("${rel}: audit files are internal and are never exported"); continue }
    foreach ($pr in (Test-DocAst -PandocPath $pandocPath -File $full)) { $refusals.Add("${rel}: $pr") }
    $text = (Get-Content -Raw -LiteralPath $full).Replace("`r", '')
    $lines = $text.Split("`n")
    $isManual = Test-DocUnder $full $manualDir
    if ($text.IndexOf('[[CONFIRM', [StringComparison]::OrdinalIgnoreCase) -ge 0) { $refusals.Add("${rel}: has an open [[CONFIRM: ...]] point") }
    if ($isManual) {
        $key = $rel.Substring('Documents/'.Length)
        if (-not $register.ContainsKey($key)) { $refusals.Add("${rel}: no register entry in Documents/README.md") }
        elseif (-not $register[$key].Contains('To confirm')) { $refusals.Add("${rel}: register entry has no 'To confirm' field") }
        elseif ($register[$key]['To confirm']) {
            if ($Draft) { $confirmWarnings.Add("${rel}: register 'To confirm' is not empty (a draft only; a release export would refuse it): $($register[$key]['To confirm'])") }
            else { $refusals.Add("${rel}: register 'To confirm' is not empty: $($register[$key]['To confirm'])") }
        }
        if ($register.ContainsKey($key)) { Add-CommitCheck $rel (Test-DocCommitField $register[$key]) }
        $chk = & pwsh -NoProfile -File (Join-Path $PSScriptRoot 'Check-UserManuals.ps1') -Files $rel -Pandoc $pandocPath 2>&1
        if ($LASTEXITCODE -ne 0) { $refusals.Add("${rel}: Check-UserManuals.ps1 found internal material:`n    " + (($chk | Out-String).Trim() -replace "`n", "`n    ")) }
    } else {
        $h = Get-DocHeader -Lines $lines
        if ($null -eq $h -or -not $h.Contains('To confirm')) { $refusals.Add("${rel}: header block or its 'To confirm' field missing") }
        elseif ($h['To confirm']) { $refusals.Add("${rel}: 'To confirm' is not empty: $($h['To confirm'])") }
        Add-CommitCheck $rel (Test-DocCommitField $h)
    }
    if ($lines[0] -notmatch '^# (.+)$') { $refusals.Add("${rel}: line 1 is not '# <Title>'"); continue }
    $title = $Matches[1].Trim()
    if ($title -notmatch "^[A-Za-z0-9 ,.:()'&/-]+$") { $refusals.Add("${rel}: the title may use only letters, digits, spaces and , . : ( ) ' & / -"); continue }
    [pscustomobject]@{ Full = $full; Rel = $rel; Lines = $lines; Title = $title; IsManual = $isManual; IsGlossary = ($full -eq $glossary) }
}
$glossaryItem = $items | Where-Object { $_.IsGlossary } | Select-Object -First 1
$exportItems = @($items | Where-Object { -not $_.IsGlossary })
$hasMermaid = @($items | Where-Object { ($_.Lines -match '^```mermaid\s*$').Count -gt 0 }).Count -gt 0
$browserSel = $null
if ($hasMermaid -and $mermaid.Missing -ne 'hint') {
    if (-not $mermaid.Ok) { $refusals.Add($mermaid.Message) }   # step DT2: mermaid-cli or node not found
    elseif (-not $hintProblem) {
        Write-ExportLine $mermaid.Line
        # Step DT1: a probed headless browser (the probe works in a temporary folder outside the repository).
        $browserSel = Select-DocMermaidBrowser -Mermaid $mermaid -Hint $Edge
        $browserSel.Lines | ForEach-Object { Write-ExportLine $_ }
        if ($browserSel.Refusal) { $refusals.Add($browserSel.Refusal) }
    }
}
# Step WF2d3b3: poppler reads the finished PDF for the personal-data search.
$popplerBin = $null
if (-not $NoPdf) {
    $popplerBin = Find-DocPoppler -Hint $Poppler
    if (-not $popplerBin) { $refusals.Add('poppler (pdfinfo.exe, pdftotext.exe) not found; install it (winget install --id oschwartz10612.Poppler --scope user) or pass -Poppler <folder>. The PDF cannot be checked for personal data without it.') }
}
foreach ($w in $commitWarnings) { Write-ExportLine "WARNING $w" }
foreach ($w in $confirmWarnings) { Write-ExportLine "WARNING $w" }
if ($refusals.Count -gt 0) {
    Write-Output 'Export refused, nothing written:'
    $refusals | ForEach-Object { Write-Output "- $_" }
    exit 1
}

# ---- output folder ----
$outDir = Join-Path $exportDir $lab.Folder
if (-not (Test-DocUnder $outDir $exportDir)) { throw 'Output folder is outside Documents/Export.' }
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$pageBreak = '<w:p><w:r><w:br w:type="page"/></w:r></w:p>'
$tocXml = '<w:p><w:pPr><w:pStyle w:val="TOCHeading"/></w:pPr><w:r><w:t>Contents</w:t></w:r></w:p>' +
          '<w:p><w:r><w:fldChar w:fldCharType="begin" w:dirty="true"/></w:r>' +
          '<w:r><w:instrText xml:space="preserve"> TOC \o "1-2" \h \z \u </w:instrText></w:r>' +
          '<w:r><w:fldChar w:fldCharType="separate"/></w:r><w:r><w:t>Contents</w:t></w:r>' +
          '<w:r><w:fldChar w:fldCharType="end"/></w:r></w:p>'

# Step WF2d3b2: a built-in document property through late binding (Word's property collection is
# not reachable through PowerShell's COM adapter).
function Set-WordDocProperty($Doc, [string]$Name, [string]$Value) {
    $props = $Doc.BuiltInDocumentProperties
    $prop = [System.__ComObject].InvokeMember('Item', [Reflection.BindingFlags]::GetProperty, $null, $props, @($Name))
    [void][System.__ComObject].InvokeMember('Value', [Reflection.BindingFlags]::SetProperty, $null, $prop, @($Value))
}

# Step WF2d3b2: after Word's save (without personal information), the author and 'last modified by'
# in docProps/core.xml become "Gashpy Software", and word/settings.xml is set to Word 2013+ mode
# (Word 2010 saves its own mode 14; see ConvertTo-DocWord2013Settings in DocTools.ps1).
function Set-DocxAuthorAndCheckCompat([string]$Docx, [string]$Rel) {
    try {
        Update-DocxPart -Docx $Docx -Part 'word/settings.xml' -Transform { param($x) ConvertTo-DocWord2013Settings $x }
        Update-DocxPart -Docx $Docx -Part 'docProps/core.xml' -Transform {
            param($cx)
            if ($cx -notmatch 'xmlns:dc="http://purl.org/dc/elements/1.1/"' -or $cx -notmatch 'xmlns:cp="[^"]+"' -or $cx -notmatch '</cp:coreProperties>') {
                throw 'docProps/core.xml has an unexpected form'
            }
            $cx = $cx -replace '<dc:creator\s*/>|<dc:creator>[^<]*</dc:creator>', '' -replace '<cp:lastModifiedBy\s*/>|<cp:lastModifiedBy>[^<]*</cp:lastModifiedBy>', ''
            $cx.Replace('</cp:coreProperties>', '<dc:creator>Gashpy Software</dc:creator><cp:lastModifiedBy>Gashpy Software</cp:lastModifiedBy></cp:coreProperties>')
        }
    } catch {
        throw "${Rel}: $($_.Exception.Message)"
    }
}

$word = $null
$results = [System.Collections.Generic.List[string]]::new()
$layoutWarnings = [System.Collections.Generic.List[string]]::new()   # step WF2d3b3
$finished = [System.Collections.Generic.List[object]]::new()          # step WF2d3b3: moved at the end
$works = [System.Collections.Generic.List[string]]::new()
$ok = $false
# The lines of a document as it is exported: the Overall manual gets the Glossary appended.
function Get-ExportBodyLines($it) {
    $bodyLines = [System.Collections.Generic.List[string]]::new()
    $bodyLines.AddRange([string[]]$it.Lines)
    if ($it.Full -eq $overall -and $glossaryItem) {
        # The Glossary follows the Overall manual: its title becomes a section; its Audience,
        # Version and Date lines are left out.
        $bodyLines.Add('')
        $bodyLines.Add('## ' + $glossaryItem.Title)
        foreach ($g in ($glossaryItem.Lines | Select-Object -Skip 1)) {
            if ($g -match '^- (Audience|Version|Date): ') { continue }
            $bodyLines.Add(($g -replace '^## ', '### '))
        }
    }
    , $bodyLines
}

try {
    # Step DT1: first every work folder and every Mermaid block of every document, rendered in one
    # run (so a browser that fails during the run is replaced before any document is built).
    $bodies = @{}
    $jobs = [System.Collections.Generic.List[object]]::new()
    foreach ($it in $exportItems) {
        $name = [IO.Path]::GetFileNameWithoutExtension($it.Full)
        $work = Join-Path $outDir "work-$name"
        if (Test-Path -LiteralPath $work) {
            $busy = Remove-DocWorkDir $work
            if ($busy) { throw "Export refused, nothing written: the old work folder $(Get-DocRelPath $repo $work) could not be removed ($busy)." }
        }
        New-Item -ItemType Directory -Path (Join-Path $work 'img') | Out-Null
        $works.Add($work)
        $bodyLines = Get-ExportBodyLines $it
        $bodies[$it.Full] = $bodyLines
        $n = 0
        for ($i = 1; $i -lt $bodyLines.Count; $i++) {
            if ($bodyLines[$i] -match '^```mermaid\s*$') {
                $j = $i + 1
                $code = [System.Text.StringBuilder]::new()
                while ($j -lt $bodyLines.Count -and $bodyLines[$j] -notmatch '^```\s*$') { [void]$code.AppendLine($bodyLines[$j]); $j++ }
                $n++
                $mmd = Join-Path $work ("img\{0}-{1:D3}.mmd" -f $name, $n)
                [IO.File]::WriteAllText($mmd, $code.ToString(), [Text.Encoding]::ASCII)
                $jobs.Add([pscustomobject]@{ In = $mmd; Out = (Join-Path $work ("img\{0}-{1:D3}.png" -f $name, $n)); Where = "$($it.Rel): Mermaid block $n did not render"
                                                 Block = "$($it.Rel): Mermaid block $n"; TimeoutNote = '' })
                $i = $j
            }
        }
    }
    if ($jobs.Count -gt 0) {
        $browserWork = Join-Path $outDir 'work-_browser'
        if (Test-Path -LiteralPath $browserWork) {
            $busy = Remove-DocWorkDir $browserWork
            if ($busy) { throw "Export refused, nothing written: the old work folder $(Get-DocRelPath $repo $browserWork) could not be removed ($busy)." }
        }
        New-Item -ItemType Directory -Path $browserWork | Out-Null
        $works.Add($browserWork)
        $run = Invoke-DocMermaidRun -Mermaid $mermaid -Selection $browserSel -Jobs $jobs.ToArray() -WorkDir $browserWork -Scale 2 -BlockTimeoutSec $MermaidTimeoutSec
        $run.Lines | ForEach-Object { Write-ExportLine $_ }
        if ($run.Fatal) { throw "Export refused, nothing written: $($run.Fatal)" }
        if (@($run.Failures).Count -gt 0) { throw "Export refused, nothing written: $(@($run.Failures)[0])" }
    }

    foreach ($it in $exportItems) {
        $name = [IO.Path]::GetFileNameWithoutExtension($it.Full)
        $work = Join-Path $outDir "work-$name"
        # Body: everything after the title line; Version and Date lines of a manual filled in;
        # Mermaid blocks replaced by the pictures rendered above.
        $bodyLines = $bodies[$it.Full]
        $sb = [System.Text.StringBuilder]::new()
        $n = 0
        for ($i = 1; $i -lt $bodyLines.Count; $i++) {
            $line = $bodyLines[$i]
            if ($it.IsManual -and $line -eq '- Version: filled in at export') { $line = "- Version: $($lab.Label)" }
            if ($it.IsManual -and $line -eq '- Date: filled in at export') { $line = "- Date: $($lab.Date)" }
            if ($line -match '^```mermaid\s*$') {
                $j = $i + 1
                $code = [System.Text.StringBuilder]::new()
                while ($j -lt $bodyLines.Count -and $bodyLines[$j] -notmatch '^```\s*$') { [void]$code.AppendLine($bodyLines[$j]); $j++ }
                $n++
                $png = Join-Path $work ("img\{0}-{1:D3}.png" -f $name, $n)
                if (-not (Test-Path -LiteralPath $png)) { throw "$($it.Rel): Mermaid block $n has no picture" }
                [void]$sb.AppendLine(("![](img/{0}-{1:D3}.png)" -f $name, $n))
                $i = $j
                continue
            }
            [void]$sb.AppendLine($line)
        }
        # The text as pandoc will read it (the Overall manual with the Glossary joined, Mermaid
        # blocks replaced by their pictures) is checked once more as a whole: images only from
        # images/ next to the document or img/ in the work folder, no raw block, no metadata.
        $checkMd = Join-Path $work "$name.check.md"
        [IO.File]::WriteAllText($checkMd, $sb.ToString(), [Text.Encoding]::ASCII)
        $roots = @{ 'images' = (Join-Path ([IO.Path]::GetDirectoryName($it.Full)) 'images'); 'img' = (Join-Path $work 'img') }   # step WF2d1
        $joined = Test-DocAst -PandocPath $pandocPath -File $checkMd -ImageRoots $roots
        if ($joined.Count -gt 0) { throw "$($it.Rel): the text to export failed the check: $($joined -join '; ')" }

        # Only now the script's own cover break and table of contents are put in front.
        $md = Join-Path $work "$name.md"
        $front = '```{=openxml}' + "`n" + $pageBreak + $tocXml + $pageBreak + "`n" + '```' + "`n`n"
        [IO.File]::WriteAllText($md, $front + $sb.ToString(), [Text.Encoding]::ASCII)

        $docx = Join-Path $work "$name.docx"
        $resPath = $work + ';' + [IO.Path]::GetDirectoryName($it.Full)
        $pArgs = @($md, '-f', 'markdown-yaml_metadata_block', '-t', 'docx', '--reference-doc', $reference,
                   '--resource-path', $resPath, '--shift-heading-level-by=-1',
                   '-M', "title=$($it.Title)", '-M', "subtitle=$($lab.Label)",
                   '-M', 'author=Gashpy Software', '-o', $docx)
        # A draft label already carries the date; a release label gets the date on its own line.
        if ($lab.IsRelease) { $pArgs += @('-M', "date=$($lab.Date)") }
        $pout = & $pandocPath @pArgs 2>&1 | Out-String
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $docx)) { throw "$($it.Rel): pandoc failed: $pout" }
        # Step WF2d3b3: rows that never split, labels, table titles and pictures kept with what follows.
        Update-DocxPart -Docx $docx -Part 'word/document.xml' -Transform {
            param($x)
            $lw = [System.Collections.Generic.List[string]]::new()
            $r = ConvertTo-DocLayoutXml $x $lw
            foreach ($w in $lw) { $layoutWarnings.Add("$($it.Rel): $w") }
            $r
        }

        if ($null -eq $word) {
            $word = New-Object -ComObject Word.Application
            $word.Visible = $false
            $word.DisplayAlerts = 0
        }
        $doc = $word.Documents.Open($docx, $false, $false, $false)
        try {
            # Step WF2d3b2: Word 2013+ mode (wdWord2013 = 15) for the layout below, where the Word
            # in use has it (Word 2010 keeps its mode 14; the saved file is set to 15 afterwards).
            if ($doc.CompatibilityMode -ne 15) { $doc.SetCompatibilityMode(15) }
            # Footer "Gashpy Software | <label> | <date>": a draft label already carries the date.
            $map = [ordered]@{}
            if (-not $lab.IsRelease) { $map[' | %%DATE%%'] = '' }
            $map['%%TITLE%%'] = ConvertTo-WordReplaceText $it.Title
            $map['%%VERSION%%'] = ConvertTo-WordReplaceText $lab.Label
            $map['%%DATE%%'] = ConvertTo-WordReplaceText $lab.Date
            foreach ($story in $doc.StoryRanges) {
                $rng = $story
                while ($null -ne $rng) {
                    foreach ($k in $map.Keys) {
                        $find = $rng.Find
                        [void]$find.Execute($k, $true, $false, $false, $false, $false, $true, 1, $false, $map[$k], 2)
                    }
                    $rng = $rng.NextStoryRange
                }
            }
            # Step WF2d3b3: a landscape section (a wide table) gets its own header and footer, with
            # the footer's right tab (the page number) at the landscape text width.
            foreach ($sec in $doc.Sections) {
                if ($sec.PageSetup.Orientation -eq 1) {       # wdOrientLandscape
                    $lw = $sec.PageSetup.PageWidth - $sec.PageSetup.LeftMargin - $sec.PageSetup.RightMargin
                    $sec.Headers.Item(1).LinkToPrevious = $false
                    $ftr = $sec.Footers.Item(1); $ftr.LinkToPrevious = $false
                    $ftr.Range.ParagraphFormat.TabStops.ClearAll()
                    [void]$ftr.Range.ParagraphFormat.TabStops.Add($lw, 2)
                }
            }
            # Diagrams and screenshots: no taller than 80 percent of the text height (so a heading
            # fits above them on the same page) and no wider than the text width.
            $ps = $doc.Sections.Item(1).PageSetup
            $maxH = ($ps.PageHeight - $ps.TopMargin - $ps.BottomMargin) * 0.8
            $maxW = $ps.PageWidth - $ps.LeftMargin - $ps.RightMargin
            foreach ($shape in $doc.InlineShapes) {
                $shape.LockAspectRatio = -1
                if ($shape.Height -gt $maxH) { $shape.Height = $maxH }
                if ($shape.Width -gt $maxW) { $shape.Width = $maxW }
            }
            # Step WF2d3b3: "Gashpy" not proofed.
            Set-DocWordNoProofing $doc
            # Only the table of contents is updated; PAGE and NUMPAGES are laid out by Word itself.
            foreach ($toc in $doc.TablesOfContents) { $toc.Update() }
            # No personal data in the shipped files: Word drops the author and 'last modified by'
            # (the Windows user name) when it saves.
            $doc.RemovePersonalInformation = $true
            $doc.Save()
            if (-not $NoPdf) {
                $pdf = Join-Path $work "$name.pdf"
                # Step WF2d3b2: the PDF carries the title and the author "Gashpy Software" (set
                # after the save, so only the PDF sees them; the document is closed unsaved). Word
                # leaves both out of the PDF while RemovePersonalInformation is on, so it is turned
                # off for the PDF only; the saved .docx keeps it, and every property that could
                # carry a name is set here.
                $doc.RemovePersonalInformation = $false
                Set-WordDocProperty $doc 'Title' $it.Title
                Set-WordDocProperty $doc 'Author' 'Gashpy Software'
                foreach ($p in @('Company', 'Manager', 'Subject', 'Keywords', 'Comments')) { Set-WordDocProperty $doc $p '' }
                # Arguments: file, wdExportFormatPDF, no open, print quality, whole document, from,
                # to, content only, IncludeDocProps.
                $doc.ExportAsFixedFormat($pdf, 17, $false, 0, 0, 1, 1, 0, $true)
            }
        } finally {
            $doc.Close(0)
            [void][Runtime.InteropServices.Marshal]::ReleaseComObject($doc)
        }
        Set-DocxAuthorAndCheckCompat -Docx $docx -Rel $it.Rel

        # Step WF2d3b3: the finished files are checked in the work folder; a refusal moves nothing.
        Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
        $zr = [IO.Compression.ZipFile]::OpenRead($docx)
        try {
            $readPart = { param($n) $sr = [IO.StreamReader]::new($zr.GetEntry($n).Open()); try { $sr.ReadToEnd() } finally { $sr.Dispose() } }
            $empty = @(Find-DocxEmptyHeadings -DocXml (& $readPart 'word/document.xml') -StylesXml (& $readPart 'word/styles.xml'))
        } finally { $zr.Dispose() }
        if ($empty.Count -gt 0) { throw "Export refused, nothing written: $($it.Rel): $($empty -join '; ')" }
        $pd = @(Get-DocxPersonalData -Docx $docx)
        $pdfPath = Join-Path $work "$name.pdf"
        if (-not $NoPdf) { $pd += @(Get-PdfPersonalData -Pdf $pdfPath -PopplerBin $popplerBin) }
        if ($pd.Count -gt 0) { throw "Export refused, nothing written: $($it.Rel): personal data found: $($pd -join '; ')" }
        $finished.Add([pscustomobject]@{ Name = $name; Work = $work; Docx = $docx; Pdf = $(if ($NoPdf) { $null } else { $pdfPath }) })
    }
    # All documents passed: only now they go to the export folder.
    foreach ($f in $finished) {
        Move-Item -LiteralPath $f.Docx -Destination (Join-Path $outDir "$($f.Name).docx") -Force
        $results.Add((Get-DocRelPath $repo (Join-Path $outDir "$($f.Name).docx")))
        if ($f.Pdf) {
            Move-Item -LiteralPath $f.Pdf -Destination (Join-Path $outDir "$($f.Name).pdf") -Force
            $results.Add((Get-DocRelPath $repo (Join-Path $outDir "$($f.Name).pdf")))
        }
    }
    $ok = $true
} finally {
    if ($null -ne $word) {
        $word.Quit(0)
        [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word)
    }
    if (-not $KeepWork) { foreach ($w in $works) { [void](Remove-DocWorkDir $w) } }
    if (-not $ok -and (Test-Path -LiteralPath $outDir) -and -not (Get-ChildItem -LiteralPath $outDir -Force | Select-Object -First 1)) {
        Remove-Item -LiteralPath $outDir -Force -ErrorAction SilentlyContinue
    }
}

foreach ($w in $layoutWarnings) { Write-ExportLine "WARNING layout: $w" }
if ($Draft -and $confirmWarnings.Count -gt 0) {
    Write-ExportLine "Exported as a DRAFT with label '$($lab.Label)'; $($confirmWarnings.Count) register 'To confirm' points open:"
} elseif ($Draft) {
    Write-ExportLine "Exported as a DRAFT with label '$($lab.Label)'; no register 'To confirm' points open:"
} else {
    Write-ExportLine "Exported with label '$($lab.Label)':"
}
$results | ForEach-Object { Write-ExportLine "- $_" }
# Step DT1: the export log, only for an export that wrote its files (paths under the user profile
# are already shown as %USERPROFILE%).
$logPath = Join-Path $outDir 'export-log.txt'
$logText = "Export-Documents.ps1, $((Get-Date).ToString('yyyy-MM-dd HH:mm'))`n" + (($logLines | ForEach-Object { ConvertTo-DocPlainText $_ }) -join "`n") + "`n"
[IO.File]::WriteAllText($logPath, $logText, [Text.Encoding]::ASCII)
Write-Output "- $(Get-DocRelPath $repo $logPath)"
exit 0

#Requires -Version 7.3
<#
  DocTools.ps1 - helpers shared by Check-Documents.ps1, Export-Documents.ps1 and
  New-ReferenceDocx.ps1. Dot-source it; it defines functions only and does nothing on its own.

  The external tools are looked up in this order:
  - mermaid-cli (step DT2, Resolve-DocMermaidCli): -Mmdc (no fallback), else
    $env:BMMS_DOC_TOOLS\node_modules\@mermaid-js\mermaid-cli, then
    C:\Tools\bmms-doc-tools\node_modules\@mermaid-js\mermaid-cli, then
    %APPDATA%\npm\node_modules\@mermaid-js\mermaid-cli (a global npm install), then every mmdc on PATH;
    -Mmdc and each mmdc found may be the package folder, a local shim node_modules\.bin\mmdc(.cmd|.ps1),
    a global npm shim <npm folder>\mmdc(.cmd|.ps1) or src\cli.js itself; accepted only when
    package.json names @mermaid-js/mermaid-cli and src\cli.js exists. Then node.exe: on PATH, then
    %ProgramFiles%\nodejs\node.exe;
  - pandoc: -Pandoc, then pandoc on PATH, then the winget per-user and per-machine folders;
  - the headless browser mermaid-cli renders with (step DT1, Select-DocMermaidBrowser): -Edge
    (probed, no fallback), else the installed Microsoft Edge from the standard folders, else the
    newest chrome-headless-shell cached by puppeteer under
    %USERPROFILE%\.cache\puppeteer\chrome-headless-shell; each one is probed with a tiny diagram;
  - poppler (pdfinfo.exe, pdftotext.exe; step WF2d3b3): -Poppler (the folder or one of the two
    programs), then pdfinfo on PATH, then the winget per-user folder of oschwartz10612.Poppler.
#>

Set-StrictMode -Version Latest

function Get-DocRepoRoot {
    (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
}

function Get-DocRelPath([string]$Repo, [string]$FullName) {
    [IO.Path]::GetRelativePath($Repo, $FullName).Replace('\', '/')
}

function Test-DocUnder([string]$Path, [string]$Dir) {
    $p = [IO.Path]::GetFullPath($Path)
    $d = [IO.Path]::GetFullPath($Dir).TrimEnd('\', '/') + [IO.Path]::DirectorySeparatorChar
    $p.StartsWith($d, [StringComparison]::OrdinalIgnoreCase)
}

# Reads "- Field: value" lines (with two-space continuation lines) starting at $Start, until a
# blank line. Returns an ordered dictionary, or $null when the first line is not a field.
function Read-DocFields([string[]]$Lines, [int]$Start) {
    $fields = [ordered]@{}
    $last = $null
    for ($i = $Start; $i -lt $Lines.Count; $i++) {
        $line = $Lines[$i]
        if ($line.Trim() -eq '') { break }
        if ($line -match '^- ([A-Za-z][A-Za-z ]*):(.*)$') {
            $last = $Matches[1]
            $fields[$last] = $Matches[2].Trim()
        } elseif ($line -match '^  \S' -and $null -ne $last) {
            $fields[$last] = ($fields[$last] + ' ' + $line.Trim()).Trim()
        } else {
            break
        }
    }
    if ($fields.Count -eq 0) { return $null }
    $fields
}

# Header block of an internal document: line 1 "# Title", line 2 blank, fields from line 3.
function Get-DocHeader([string[]]$Lines) {
    if ($Lines.Count -lt 3 -or $Lines[1].Trim() -ne '') { return $null }
    Read-DocFields -Lines $Lines -Start 2
}

# Register of the user manuals in Documents/README.md: "### User-Manuals/<file>" followed by a
# blank line and the fields. Returns a hashtable: "User-Manuals/<file>" -> ordered fields.
function Get-DocRegister([string]$ReadmePath) {
    $reg = @{}
    if (-not (Test-Path -LiteralPath $ReadmePath)) { return $reg }
    $lines = (Get-Content -Raw -LiteralPath $ReadmePath).Replace("`r", '').Split("`n")
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^### (User-Manuals/\S+\.md)\s*$') {
            $key = $Matches[1]
            $start = $i + 1
            while ($start -lt $lines.Count -and $lines[$start].Trim() -eq '') { $start++ }
            $f = Read-DocFields -Lines $lines -Start $start
            $reg[$key] = if ($null -eq $f) { [ordered]@{} } else { $f }
        }
    }
    $reg
}

# Step DA1: the optional "Commit" field (the SHA a document was last verified against). It comes
# right after "Applies to" in a header block or a register entry. Returns "" when it is filled in,
# "missing" or "empty" otherwise, and "misplaced" when it is not right after "Applies to".
function Test-DocCommitField($Fields) {
    if ($null -eq $Fields -or -not $Fields.Contains('Commit')) { return 'missing' }
    $names = @($Fields.Keys)
    $i = [array]::IndexOf($names, 'Commit')
    if ($i -lt 1 -or $names[$i - 1] -ne 'Applies to') { return 'misplaced' }
    if (-not $Fields['Commit']) { return 'empty' }
    ''
}

# The header fields in order without the optional Commit field (for the order check).
function Get-DocFieldNamesWithoutCommit($Fields) {
    @(@($Fields.Keys) | Where-Object { $_ -ne 'Commit' })
}

# Returns the first secret-like match in a line, or $null.
function Find-DocSecret([string]$Line) {
    $patterns = @(
        # Step DA1: a password hash of Common.HashPassword ("<iterations>.<salt base64>.<hash base64>": 16-byte salt,
        # 32-byte hash), a 16-byte salt or a 32-byte hash on its own (base64), and a DPAPI-protected setting value
        '\b\d{3,7}\.[A-Za-z0-9+/]{20,}={0,2}\.[A-Za-z0-9+/]{20,}={0,2}',
        '(?<![A-Za-z0-9+/])[A-Za-z0-9+/]{22}==(?![A-Za-z0-9+/=])',
        '(?<![A-Za-z0-9+/])[A-Za-z0-9+/]{43}=(?![A-Za-z0-9+/=])',
        '(?i)\bdpapi:[A-Za-z0-9+/]{16,}',
        '(?i)\b(password|pwd)\s*=\s*[^\s<;"]+',
        '(?i)\bData Source\s*=',
        '(?i)\bInitial Catalog\s*=',
        '(?i)\bUser ID\s*=',
        '\b(?:10|127)\.\d{1,3}\.\d{1,3}\.\d{1,3}\b',
        '\b192\.168\.\d{1,3}\.\d{1,3}\b',
        '\b172\.(?:1[6-9]|2\d|3[01])\.\d{1,3}\.\d{1,3}\b',
        # A mail address, except the reserved example domains and (step SX6, D3) exactly
        # support@bmms.co.in, the owner's support address; "support@bmms.co.in.other.com",
        # "xsupport@bmms.co.in" and any other address at bmms.co.in are still found.
        '(?i)(?<![A-Za-z0-9._%+-])(?!support@bmms\.co\.in(?!\.?[A-Za-z0-9-]))[A-Za-z0-9._%+-]+@(?![A-Za-z0-9-]+\.example\b|example\.(?:com|org|net)\b)[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+'
    )
    foreach ($p in $patterns) {
        $m = [regex]::Match($Line, $p)
        if ($m.Success) { return $m.Value }
    }
    $null
}

# Only a real pandoc.exe is accepted (never a .cmd or .bat shim, which cmd.exe would read).
function Find-DocPandoc([string]$Hint) {
    if ($Hint -and $Hint -match '\.exe$' -and (Test-Path -LiteralPath $Hint)) { return (Resolve-Path -LiteralPath $Hint).Path }
    $cmd = Get-Command pandoc -CommandType Application -ErrorAction SilentlyContinue | Where-Object { $_.Source -match '\.exe$' } | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    foreach ($c in @((Join-Path $env:LOCALAPPDATA 'Pandoc\pandoc.exe'), 'C:\Program Files\Pandoc\pandoc.exe')) {
        if (Test-Path -LiteralPath $c) { return $c }
    }
    $null
}

# ---- Step DT1: the headless browser for mermaid-cli ----

# A path for the console and the export log: the user profile part becomes %USERPROFILE%, so the
# Windows user name is never printed.
function Format-DocPath([string]$Path) {
    $p = [string]$Path
    $up = [string]$env:USERPROFILE
    if ($up) {
        $up = $up.TrimEnd('\', '/')
        if ($p.Equals($up, [StringComparison]::OrdinalIgnoreCase)) { return '%USERPROFILE%' }
        if ($p.StartsWith($up + '\', [StringComparison]::OrdinalIgnoreCase)) { return '%USERPROFILE%' + $p.Substring($up.Length) }
    }
    $p
}

# Any text for the console or the export log: the user profile folder (its long form, and the short
# 8.3 form the temporary folder may use) becomes %USERPROFILE% wherever it appears (plain text,
# case ignored), so program output that quotes a path does not print the Windows user name.
function Protect-DocText([string]$Text) {
    $t = [string]$Text
    $forms = [System.Collections.Generic.List[string]]::new()
    if ($env:USERPROFILE) { $forms.Add(([string]$env:USERPROFILE).TrimEnd('\', '/')) }
    if ([IO.Path]::GetTempPath() -match '^(.+?)\\AppData\\Local\\Temp\\?$') { $forms.Add($Matches[1]) }
    foreach ($f in ($forms | Where-Object { $_ } | Sort-Object Length -Descending -Unique)) {
        # Step DT2: each separator may be written as \ or / (a value typed as C:/Users/<name>/...).
        # A doubled separator (C://Users/<name>, or C:\\Users\\<name> in JSON-escaped output) is masked too.
        $rx = [regex]::Escape($f) -replace '\\\\', '[\\/]+'
        $t = [regex]::Replace($t, $rx, '%USERPROFILE%', [Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    $t
}

# Text from a file or a program, cut to printable ASCII on one line (a file description cannot
# bring control characters to the console), with the user profile masked.
function ConvertTo-DocPlainText([string]$Text) {
    (Protect-DocText (([string]$Text) -replace '[^\x20-\x7E]', ' ' -replace '\s+', ' ')).Trim()
}

# Name, version and path of a browser program. Name: the file description, else the product name,
# else the file name; version: the product version, else a puppeteer cache folder name
# "win64-<a.b.c.d>" above the program, else "version unknown". No process is started.
function Get-DocBrowserInfo([string]$Path) {
    $vi = (Get-Item -LiteralPath $Path).VersionInfo
    $name = ConvertTo-DocPlainText $vi.FileDescription
    if (-not $name) { $name = ConvertTo-DocPlainText $vi.ProductName }
    if (-not $name) { $name = ConvertTo-DocPlainText ([IO.Path]::GetFileNameWithoutExtension($Path)) }
    $ver = ConvertTo-DocPlainText $vi.ProductVersion
    if (-not $ver) {
        $d = [IO.Path]::GetDirectoryName($Path)
        for ($k = 0; $k -lt 3 -and $d; $k++) {
            if ([IO.Path]::GetFileName($d) -match '^win64-(\d+\.\d+\.\d+\.\d+)$') { $ver = $Matches[1]; break }
            $d = [IO.Path]::GetDirectoryName($d)
        }
    }
    if (-not $ver) { $ver = 'version unknown' }
    [pscustomobject]@{ Name = $name; Version = $ver; Path = $Path; Display = "$name $ver ($(Format-DocPath $Path))" }
}

# The -Edge value: "" when it is usable, otherwise the plain reason.
function Test-DocBrowserHint([string]$Hint) {
    if (-not $Hint) { return '' }
    if (-not (Test-Path -LiteralPath $Hint -PathType Leaf)) {
        return "-Edge file not found: $(Protect-DocText $Hint). Give the full path of a browser .exe, or leave -Edge out and the script will choose one."
    }
    if ([IO.Path]::GetExtension($Hint) -ne '.exe') { return "-Edge must name a .exe file: $(Protect-DocText $Hint)." }
    ''
}

# ---- Step DT2: mermaid-cli and node, found before any browser is tried ----

$script:DocMermaidForms = 'Accepted forms: the package folder ...\node_modules\@mermaid-js\mermaid-cli; a local shim ...\node_modules\.bin\mmdc, mmdc.cmd or mmdc.ps1; a global npm shim <npm folder>\mmdc, mmdc.cmd or mmdc.ps1; or ...\@mermaid-js\mermaid-cli\src\cli.js. Or leave -Mmdc out and the script will look for it.'
$script:DocMermaidFix = '  Fix: install it once with "npm install -g @mermaid-js/mermaid-cli" (the scripts never install anything), or pass -Mmdc <package folder>, for example -Mmdc "%APPDATA%\npm\node_modules\@mermaid-js\mermaid-cli".'
$script:DocMermaidPackageName = '@mermaid-js/mermaid-cli'

# One path (the -Mmdc value or a place searched) to the mermaid-cli package. A shim (mmdc, mmdc.cmd,
# mmdc.ps1) is never read or run: only its folder is used. Returns Ok, Package, Cli, Version and
# Reason (plain text, paths masked). No network or device path is touched.
function Test-DocMermaidPackage([string]$Path) {
    $res = [pscustomobject]@{ Ok = $false; Package = ''; Cli = ''; Version = ''; Reason = '' }
    $p = ([string]$Path).Trim().Trim('"').Trim()
    if (-not $p) { $res.Reason = 'not found'; return $res }
    if ($p.StartsWith('\\') -or $p.StartsWith('//')) { $res.Reason = 'a network or device path is not accepted'; return $res }
    try { $full = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($p) }
    catch { $res.Reason = 'not one of the accepted forms'; return $res }
    if (-not $full -or $full.StartsWith('\\') -or $full -notmatch '^[A-Za-z]:\\') { $res.Reason = 'a network or device path is not accepted'; return $res }
    if ($full.Length -gt 3) { $full = $full.TrimEnd('\', '/') }
    $pkg = $null
    if (Test-Path -LiteralPath $full -PathType Container) {
        $pkg = $full
    } elseif (Test-Path -LiteralPath $full -PathType Leaf) {
        $name = [IO.Path]::GetFileName($full)
        $dir = [IO.Path]::GetDirectoryName($full)
        if ($name -ieq 'cli.js' -and [IO.Path]::GetFileName($dir) -ieq 'src') {
            $pkg = [IO.Path]::GetDirectoryName($dir)
        } elseif (@('mmdc', 'mmdc.cmd', 'mmdc.ps1') -icontains $name) {
            $parent = [IO.Path]::GetDirectoryName($dir)
            if ([IO.Path]::GetFileName($dir) -ieq '.bin' -and $parent -and [IO.Path]::GetFileName($parent) -ieq 'node_modules') {
                $pkg = Join-Path $parent '@mermaid-js\mermaid-cli'          # local shim
            } else {
                $pkg = Join-Path $dir 'node_modules\@mermaid-js\mermaid-cli' # global npm shim
            }
        } else {
            $res.Reason = 'not one of the accepted forms'; return $res
        }
    } else {
        $res.Reason = 'not found'; return $res
    }
    $shown = Format-DocPath $pkg
    $pj = Join-Path $pkg 'package.json'
    if (-not (Test-Path -LiteralPath $pj -PathType Leaf)) { $res.Reason = "no package.json in $shown"; return $res }
    $j = $null
    try {
        if ((Get-Item -LiteralPath $pj).Length -gt 256KB) { throw 'too large' }
        # -NoEnumerate: a top-level array stays an array (and is refused below), even with one element.
        $j = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($pj)) -NoEnumerate -ErrorAction Stop
    } catch { $j = $null }
    # A JSON object only (not an array or a single value; [pscustomobject] would match any wrapped value).
    if ($j -isnot [System.Management.Automation.PSCustomObject]) { $res.Reason = "package.json in $shown could not be read"; return $res }
    $nm = if ($j.PSObject.Properties['name'] -and $j.name -is [string]) { $j.name } else { '' }
    if (-not [string]::Equals($nm, $script:DocMermaidPackageName, [StringComparison]::Ordinal)) {
        $shownName = ConvertTo-DocPlainText $nm
        if ($shownName.Length -gt 60) { $shownName = $shownName.Substring(0, 60) + '...' }
        $res.Reason = "package.json in $shown names '$shownName', not $($script:DocMermaidPackageName)"; return $res
    }
    $cli = Join-Path $pkg 'src\cli.js'
    if (-not (Test-Path -LiteralPath $cli -PathType Leaf)) { $res.Reason = "src\cli.js missing in $shown"; return $res }
    $ver = if ($j.PSObject.Properties['version'] -and $j.version -is [string]) { ConvertTo-DocPlainText $j.version } else { '' }
    if ($ver -notmatch '^[0-9A-Za-z.+-]{1,40}$') { $ver = 'version unknown' }
    $res.Ok = $true; $res.Package = $pkg; $res.Cli = $cli; $res.Version = $ver
    $res
}

# node.exe for mermaid-cli: node on PATH (a real .exe only), then the $Fallback places.
# Returns Path (or '') and Searched (the text for the message). -SkipPath and -Fallback are for tests.
function Find-DocNode {
    param(
        [string[]]$Fallback = @((Join-Path $(if ($env:ProgramFiles) { $env:ProgramFiles } else { 'C:\Program Files' }) 'nodejs\node.exe')),
        [switch]$SkipPath
    )
    $searched = @()
    if (-not $SkipPath) {
        $searched += 'node.exe on PATH'
        $cmd = Get-Command node -CommandType Application -ErrorAction SilentlyContinue | Where-Object { $_.Source -match '\.exe$' } | Select-Object -First 1
        if ($cmd) { return [pscustomobject]@{ Path = $cmd.Source; Searched = '' } }
    }
    foreach ($f in @($Fallback | Where-Object { $_ })) {
        $searched += (Format-DocPath $f)
        if (Test-Path -LiteralPath $f -PathType Leaf) { return [pscustomobject]@{ Path = $f; Searched = '' } }
    }
    [pscustomobject]@{ Path = ''; Searched = ($searched -join ', ') }
}

# mermaid-cli for both scripts. With -Mmdc ($Hint): that value only, no fallback. Otherwise the
# places in the order of the header of this file. Returns Ok, Given, Missing ('' when Ok; 'hint',
# 'mermaid-cli' or 'node'), Cli, Package, Version, Node, Line (the "mermaid-cli: <version>
# (<package folder>)" line, when Ok) and Message (the plain text to print, paths masked).
# -NodeFallback and -SkipNodePath are for tests.
function Resolve-DocMermaidCli {
    param(
        [string]$Hint,
        [string[]]$NodeFallback = @((Join-Path $(if ($env:ProgramFiles) { $env:ProgramFiles } else { 'C:\Program Files' }) 'nodejs\node.exe')),
        [switch]$SkipNodePath
    )
    $res = [pscustomobject]@{ Ok = $false; Given = [bool]$Hint; Missing = ''; Cli = ''; Package = ''; Version = ''; Node = ''; Line = ''; Message = '' }
    $found = $null
    if ($Hint) {
        $t = Test-DocMermaidPackage $Hint
        if (-not $t.Ok) {
            $res.Missing = 'hint'
            $res.Message = Protect-DocText ("-Mmdc is not a mermaid-cli install: $(ConvertTo-DocPlainText $Hint): $($t.Reason).`n  " + $script:DocMermaidForms)
            return $res
        }
        $found = $t
    } else {
        $searched = [System.Collections.Generic.List[string]]::new()
        $searched.Add('-Mmdc: not given')
        $places = [System.Collections.Generic.List[object]]::new()
        if ($env:BMMS_DOC_TOOLS) { $places.Add((Join-Path $env:BMMS_DOC_TOOLS 'node_modules\@mermaid-js\mermaid-cli')) } else { $places.Add('BMMS_DOC_TOOLS: not set') }
        $places.Add('C:\Tools\bmms-doc-tools\node_modules\@mermaid-js\mermaid-cli')
        if ($env:APPDATA) { $places.Add((Join-Path $env:APPDATA 'npm\node_modules\@mermaid-js\mermaid-cli')) } else { $places.Add('APPDATA: not set') }
        foreach ($pl in $places) {
            if ($pl -match ': not set$') { $searched.Add($pl); continue }
            $t = Test-DocMermaidPackage $pl
            if ($t.Ok) { $found = $t; break }
            $why = if ($t.Reason -eq 'not found') { 'not there' } else { $t.Reason }
            $searched.Add("$(ConvertTo-DocPlainText $pl): $why")
        }
        if (-not $found) {
            $cmds = @(Get-Command mmdc -All -CommandType Application, ExternalScript -ErrorAction SilentlyContinue |
                ForEach-Object { [string]$_.Source } | Where-Object { $_ } | Select-Object -Unique)
            if ($cmds.Count -eq 0) { $searched.Add('mmdc on PATH: none') }
            foreach ($c in $cmds) {
                $t = Test-DocMermaidPackage $c
                if ($t.Ok) { $found = $t; break }
                $searched.Add("mmdc on PATH ($(ConvertTo-DocPlainText $c)): $($t.Reason)")
            }
        }
        if (-not $found) {
            $res.Missing = 'mermaid-cli'
            $res.Message = Protect-DocText ("mermaid-cli not found. Searched:`n" + (($searched | ForEach-Object { "  - $_" }) -join "`n") + "`n" + $script:DocMermaidFix)
            return $res
        }
    }
    $res.Cli = $found.Cli; $res.Package = $found.Package; $res.Version = $found.Version
    $node = Find-DocNode -Fallback $NodeFallback -SkipPath:$SkipNodePath
    if (-not $node.Path) {
        $res.Missing = 'node'
        $res.Message = Protect-DocText "node not found (searched: $($node.Searched)). mermaid-cli $($found.Version) ($(Format-DocPath $found.Package)) runs with node; install Node.js or put node.exe on PATH."
        return $res
    }
    $res.Node = $node.Path
    $res.Ok = $true
    $res.Line = Protect-DocText "mermaid-cli: $($found.Version) ($(Format-DocPath $found.Package))"
    $res
}

# The resolved mermaid-cli (Resolve-DocMermaidCli) is required before any browser is tried.
function Assert-DocMermaid($Mermaid) {
    if ($null -eq $Mermaid -or -not $Mermaid.Ok -or -not $Mermaid.Node -or -not $Mermaid.Cli) {
        throw 'mermaid-cli and node must be found (Resolve-DocMermaidCli) before a browser is tried.'
    }
}

# The program files the scripts may stop: node, the two browsers they look for, and every browser
# a puppeteer configuration was written for (New-DocPuppeteerConfig adds its file name).
$script:DocBrowserImages = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($n in @('node.exe', 'msedge.exe', 'chrome-headless-shell.exe')) { [void]$script:DocBrowserImages.Add($n) }

# Stops the processes (never this one) left running from a work folder: only those whose program
# is one of $script:DocBrowserImages AND whose command line names the folder followed by a path
# separator or a closing quote, or as the exact --user-data-dir= value (case ignored, no
# wildcard), so work-X never matches work-X-Y and an editor open on a work file is left alone.
function Stop-DocBrowserForProfile([string]$Dir) {
    if (-not $Dir) { return }
    $full = [IO.Path]::GetFullPath($Dir).TrimEnd('\', '/')
    $esc = [regex]::Escape($full)
    $rx = [regex]::new("$esc[\\/`"]|--user-data-dir=$esc(?=\s|$)", [Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $procs = @(Get-CimInstance -ClassName Win32_Process -ErrorAction SilentlyContinue |
        Where-Object { $_.ProcessId -ne $PID -and $_.Name -and $script:DocBrowserImages.Contains([string]$_.Name) -and
                       $_.CommandLine -and $rx.IsMatch($_.CommandLine) })
    foreach ($p in $procs) { Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue }
    if ($procs.Count -gt 0) { Start-Sleep -Milliseconds 500 }
}

# Removes a work folder after stopping what still runs from it. Returns "" when the folder is
# gone, otherwise the reason.
function Remove-DocWorkDir([string]$Dir) {
    if (-not (Test-Path -LiteralPath $Dir)) { return '' }
    Stop-DocBrowserForProfile $Dir
    $last = ''
    for ($k = 0; $k -lt 3; $k++) {
        try { Remove-Item -LiteralPath $Dir -Recurse -Force -ErrorAction Stop; return '' }
        catch { $last = $_.Exception.Message; Start-Sleep -Milliseconds 700; Stop-DocBrowserForProfile $Dir }
    }
    if (Test-Path -LiteralPath $Dir) { return $last }
    ''
}

# Renders one tiny diagram with $BrowserPath in a temporary folder outside the repository, with
# the same settings as the real run (network blocked, strict Mermaid). node is started with each
# argument on its own (no shell). After $TimeoutSec seconds node and its browser are stopped.
# Returns Ok and the reason when it failed.
function Invoke-DocMermaidProbe($Mermaid, [string]$BrowserPath, [int]$TimeoutSec = 30) {
    $dir = Join-Path ([IO.Path]::GetTempPath()) ('bmms-mermaid-probe-' + [guid]::NewGuid().ToString('N'))
    $p = $null
    try {
        New-Item -ItemType Directory -Path $dir | Out-Null
        $in = Join-Path $dir 'probe.mmd'
        $out = Join-Path $dir 'probe.svg'
        [IO.File]::WriteAllText($in, "flowchart LR`n  A --> B`n", [Text.Encoding]::ASCII)
        $pconf = New-DocPuppeteerConfig -WorkDir $dir -EdgePath $BrowserPath
        $mconf = New-DocMermaidConfig -WorkDir $dir
        $mm = $Mermaid
        $psi = [Diagnostics.ProcessStartInfo]::new($mm.Node)
        foreach ($a in @($mm.Cli, '-i', $in, '-o', $out, '-p', $pconf, '-c', $mconf, '-b', 'white', '-q')) { $psi.ArgumentList.Add($a) }
        $psi.UseShellExecute = $false
        $psi.CreateNoWindow = $true
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $p = [Diagnostics.Process]::Start($psi)
        $so = $p.StandardOutput.ReadToEndAsync()
        $se = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($TimeoutSec * 1000)) {
            try { $p.Kill($true) } catch { }
            [void]$p.WaitForExit(5000)
            return [pscustomobject]@{ Ok = $false; Reason = "no diagram within $TimeoutSec s" }
        }
        $p.WaitForExit()
        $text = ($so.Result + "`n" + $se.Result)
        $ok = ($p.ExitCode -eq 0) -and (Test-Path -LiteralPath $out) -and ((Get-Content -Raw -LiteralPath $out) -match '<svg')
        if ($ok) { return [pscustomobject]@{ Ok = $true; Reason = '' } }
        $first = ConvertTo-DocPlainText (($text -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 1) -join '')
        if (-not $first) { $first = "exit code $($p.ExitCode), no diagram" }
        if ($first.Length -gt 200) { $first = $first.Substring(0, 200) + '...' }
        [pscustomobject]@{ Ok = $false; Reason = $first }
    } catch {
        [pscustomobject]@{ Ok = $false; Reason = (ConvertTo-DocPlainText $_.Exception.Message) }
    } finally {
        if ($null -ne $p) { $p.Dispose() }
        [void](Remove-DocWorkDir $dir)
    }
}

$script:DocBrowserFix = '  Fix: pass -Edge <full path of a browser .exe that starts headless>, for example a chrome-headless-shell.exe.'

# Chooses the browser for mermaid-cli. With -Edge ($Hint): that one, probed, no fallback.
# Otherwise: the first existing of $EdgeCandidates, else the newest chrome-headless-shell under
# $ShellRoot (the highest win64-<a.b.c.d> folder name, compared as a version); each is probed.
# $EdgeCandidates and $ShellRoot are for tests; the scripts use the defaults.
# Returns Browser (or $null), Rest (the browsers after it, not yet probed; none with -Edge), Given,
# Lines (notes and the "Mermaid browser:" line, to print and log) and Refusal (text, or "").
function Select-DocMermaidBrowser {
    param(
        [Parameter(Mandatory)]$Mermaid,
        [string]$Hint,
        [string[]]$EdgeCandidates = @('C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
                                      'C:\Program Files\Microsoft\Edge\Application\msedge.exe'),
        [string]$ShellRoot = (Join-Path $env:USERPROFILE '.cache\puppeteer\chrome-headless-shell'),
        [int]$ProbeTimeoutSec = 30
    )
    Assert-DocMermaid $Mermaid   # step DT2
    $lines = [System.Collections.Generic.List[string]]::new()
    $res = [pscustomobject]@{ Browser = $null; Rest = @(); Given = [bool]$Hint; Lines = $lines; Refusal = '' }
    if ($Hint) {
        $bad = Test-DocBrowserHint $Hint
        if ($bad) { $res.Refusal = $bad; return $res }
        $b = Get-DocBrowserInfo ([IO.Path]::GetFullPath($Hint))
        $pr = Invoke-DocMermaidProbe -Mermaid $Mermaid -BrowserPath $b.Path -TimeoutSec $ProbeTimeoutSec
        if (-not $pr.Ok) {
            $res.Refusal = "The browser given with -Edge did not render the test diagram: $($b.Display): $($pr.Reason). Leave -Edge out and the script will choose one, or give another browser."
            return $res
        }
        $res.Browser = $b
        $lines.Add("Mermaid browser: $($b.Display)")
        return $res
    }
    $tried = [System.Collections.Generic.List[string]]::new()
    $cands = [System.Collections.Generic.List[object]]::new()
    $edge = $EdgeCandidates | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Leaf) } | Select-Object -First 1
    if ($edge) { $cands.Add((Get-DocBrowserInfo $edge)) } else { $tried.Add('Microsoft Edge: not installed in the standard folders') }
    $shell = $null
    if ($ShellRoot -and (Test-Path -LiteralPath $ShellRoot -PathType Container)) {
        $shell = Get-ChildItem -LiteralPath $ShellRoot -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^win64-\d{1,9}\.\d{1,9}\.\d{1,9}\.\d{1,9}$' } |
            ForEach-Object { [pscustomobject]@{ Ver = [version]$_.Name.Substring(6); Exe = (Join-Path $_.FullName 'chrome-headless-shell-win64\chrome-headless-shell.exe') } } |
            Where-Object { Test-Path -LiteralPath $_.Exe -PathType Leaf } |
            Sort-Object Ver -Descending | Select-Object -First 1
    }
    $shellMissing = ''
    if ($shell) { $cands.Add((Get-DocBrowserInfo $shell.Exe)) } else { $shellMissing = "chrome-headless-shell: none cached under $(Format-DocPath $ShellRoot)" }
    for ($k = 0; $k -lt $cands.Count; $k++) {
        $b = $cands[$k]
        $pr = Invoke-DocMermaidProbe -Mermaid $Mermaid -BrowserPath $b.Path -TimeoutSec $ProbeTimeoutSec
        if ($pr.Ok) {
            $res.Browser = $b
            $res.Rest = @($cands | Select-Object -Skip ($k + 1))
            $lines.Add("Mermaid browser: $($b.Display)")
            return $res
        }
        $tried.Add("$($b.Display): $($pr.Reason)")
        if ($k + 1 -lt $cands.Count) { $lines.Add("Note: $($b.Name) $($b.Version) did not start headless ($($pr.Reason)); trying the cached chrome-headless-shell.") }
    }
    if ($shellMissing) { $tried.Add($shellMissing) }
    $res.Refusal = "No working headless browser for the Mermaid diagrams. Tried:`n" + (($tried | ForEach-Object { "  - $_" }) -join "`n") + "`n" + $script:DocBrowserFix
    $res
}

# mermaid-cli output that means the browser did not work (rather than a diagram error).
$script:DocBrowserStartPattern = '(?i)Failed to launch the browser process|browser is already running|Browser was not found|Could not find (Chrome|Chromium|expected browser)|spawn \S+ (ENOENT|EACCES|EPERM|UNKNOWN)|Target closed|Protocol error|Session closed|waiting for the WS endpoint|Navigating frame was detached'
# mermaid-cli output that means the diagram itself is wrong.
$script:DocDiagramErrorPattern = '(?i)Parse error|Lexical error|Syntax error|No diagram type detected|UnknownDiagramError'

# Step DT1: renders every job ({In; Out; Where}) with the chosen browser; the puppeteer and Mermaid
# settings and the browser profile go in $WorkDir. The run counts as a browser failure when the
# first block fails with a browser-start error, or when at least two blocks all fail and none with a
# diagram error. Then (not with -Edge) the next browser is probed and the whole run is repeated once.
# Returns Browser (the one that rendered), Lines (to print and log), Failures ("<Where>: <message>"
# for each block that failed in a working run) and Fatal (text, or "" when the run worked).
# Step SX6 (D5): each block gets at most $BlockTimeoutSec seconds; a block that takes longer is
# stopped (node and its browser) and counts as failed, and the run goes on with the next block.
# A job may carry Block (e.g. "<file>:<line>: Mermaid block") and TimeoutNote (text added after
# "it was stopped"); the failure text of a timeout is then "<Block> did not finish within <n> s;
# it was stopped<TimeoutNote>.". A timeout never counts as a browser-start failure.
function Invoke-DocMermaidRun {
    param(
        [Parameter(Mandatory)]$Mermaid,
        [Parameter(Mandatory)]$Selection,
        [Parameter(Mandatory)][object[]]$Jobs,
        [Parameter(Mandatory)][string]$WorkDir,
        [int]$Scale = 1,
        [int]$ProbeTimeoutSec = 30,
        [ValidateRange(10, 600)][int]$BlockTimeoutSec = 60
    )
    Assert-DocMermaid $Mermaid   # step DT2
    $lines = [System.Collections.Generic.List[string]]::new()
    $res = [pscustomobject]@{ Browser = $Selection.Browser; Lines = $lines; Failures = @(); Fatal = '' }
    $browser = $Selection.Browser
    $rest = [System.Collections.Generic.Queue[object]]::new()
    if (-not $Selection.Given) { foreach ($r in @($Selection.Rest)) { $rest.Enqueue($r) } }
    $history = [System.Collections.Generic.List[string]]::new()
    for ($attempt = 1; $attempt -le 2; $attempt++) {
        $profDir = Join-Path $WorkDir 'edge-profile'
        [void](Remove-DocWorkDir $profDir)
        foreach ($j in $Jobs) { if (Test-Path -LiteralPath $j.Out) { Remove-Item -LiteralPath $j.Out -Force } }
        $pconf = New-DocPuppeteerConfig -WorkDir $WorkDir -EdgePath $browser.Path
        $fails = [System.Collections.Generic.List[object]]::new()
        $broken = $false
        foreach ($j in $Jobs) {
            $r = Invoke-DocMmdc -Mermaid $Mermaid -InFile $j.In -OutFile $j.Out -PuppeteerConfig $pconf -Scale $Scale -TimeoutSec $BlockTimeoutSec
            if (-not $r.Ok) {
                if ($r.TimedOut) {
                    $blockProp = $j.PSObject.Properties['Block']
                    $noteProp = $j.PSObject.Properties['TimeoutNote']
                    $note = if ($noteProp) { [string]$noteProp.Value } else { '' }
                    $text = if ($blockProp) { "$($blockProp.Value) did not finish within $BlockTimeoutSec s; it was stopped$note." }
                            else { "$($j.Where): did not finish within $BlockTimeoutSec s; it was stopped$note." }
                } else {
                    $text = "$($j.Where): $($r.Message)"
                }
                $fails.Add([pscustomobject]@{ Where = $j.Where; Message = $r.Message; TimedOut = [bool]$r.TimedOut; Text = $text })
                if ($fails.Count -eq 1 -and $j -eq $Jobs[0] -and -not $r.TimedOut -and $r.Message -match $script:DocBrowserStartPattern) { $broken = $true; break }
            }
        }
        [void](Remove-DocWorkDir $profDir)
        if (-not $broken -and $Jobs.Count -ge 2 -and $fails.Count -eq $Jobs.Count -and
            -not ($fails | Where-Object { $_.Message -match $script:DocDiagramErrorPattern })) { $broken = $true }
        if (-not $broken) {
            $res.Browser = $browser
            $res.Failures = @($fails | ForEach-Object { Protect-DocText $_.Text })
            return $res
        }
        $reason = ConvertTo-DocPlainText $fails[0].Message
        if (-not $reason) { $reason = 'no output' }
        if ($reason.Length -gt 200) { $reason = $reason.Substring(0, 200) + '...' }
        $history.Add("$($browser.Display): failed during the run ($reason)")
        if ($attempt -eq 2 -or $rest.Count -eq 0) { break }
        # The next browser in the order: probed first, then the whole run once more.
        $next = $null
        while ($rest.Count -gt 0 -and -not $next) {
            $c = $rest.Dequeue()
            $pr = Invoke-DocMermaidProbe -Mermaid $Mermaid -BrowserPath $c.Path -TimeoutSec $ProbeTimeoutSec
            if ($pr.Ok) { $next = $c } else { $history.Add("$($c.Display): did not render the test diagram ($($pr.Reason))") }
        }
        if (-not $next) { break }
        $lines.Add("Note: $($browser.Name) $($browser.Version) failed during the run ($reason); repeating the Mermaid run with $($next.Name) $($next.Version).")
        $lines.Add("Mermaid browser: $($next.Display)")
        $browser = $next
    }
    $fix = if ($Selection.Given) { '  Fix: leave -Edge out and the script will choose one, or give another browser.' } else { $script:DocBrowserFix }
    $res.Browser = $null
    $res.Fatal = "The Mermaid run failed with every browser tried (no block checked one by one):`n" + (($history | ForEach-Object { "  - $_" }) -join "`n") + "`n" + $fix
    $res
}

# Step WF2d3b3: the poppler folder that holds pdfinfo.exe and pdftotext.exe (real .exe files only).
# Returns the folder, or $null.
function Find-DocPoppler([string]$Hint) {
    $cands = @()
    if ($Hint) { $cands += $(if ($Hint -match '\.exe$') { Split-Path -Parent $Hint } else { $Hint }) }
    $cmd = Get-Command pdfinfo -CommandType Application -ErrorAction SilentlyContinue | Where-Object { $_.Source -match '\.exe$' } | Select-Object -First 1
    if ($cmd) { $cands += (Split-Path -Parent $cmd.Source) }
    $pkgs = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'
    if (Test-Path -LiteralPath $pkgs) {
        $cands += @(Get-ChildItem -LiteralPath $pkgs -Directory -Filter 'oschwartz10612.Poppler*' -ErrorAction SilentlyContinue |
            ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -Directory -Filter 'poppler-*' -ErrorAction SilentlyContinue } |
            Sort-Object Name -Descending | ForEach-Object { Join-Path $_.FullName 'Library\bin' })
    }
    foreach ($c in $cands) {
        if ((Test-Path -LiteralPath (Join-Path $c 'pdfinfo.exe')) -and (Test-Path -LiteralPath (Join-Path $c 'pdftotext.exe'))) { return (Resolve-Path -LiteralPath $c).Path }
    }
    $null
}

# Puppeteer launch options for mermaid-cli: the chosen browser (step DT1), its profile inside $WorkDir, and
# every network request blocked (all host names fail to resolve and all traffic goes to a dead
# local proxy). Mermaid-cli renders from local files only.
function New-DocPuppeteerConfig([string]$WorkDir, [string]$EdgePath) {
    [void]$script:DocBrowserImages.Add([IO.Path]::GetFileName($EdgePath))   # step DT1
    $conf = [ordered]@{
        executablePath = $EdgePath
        headless       = $true
        userDataDir    = (Join-Path $WorkDir 'edge-profile')
        args           = @(
            '--no-first-run', '--no-default-browser-check', '--disable-extensions',
            '--disable-background-networking', '--disable-component-update', '--disable-sync',
            '--disable-default-apps', '--disable-domain-reliability',
            '--disable-client-side-phishing-detection', '--metrics-recording-only',
            '--proxy-server=http://127.0.0.1:9', '--proxy-bypass-list=<-loopback>',
            '--host-resolver-rules=MAP * ~NOTFOUND'
        )
    }
    $path = Join-Path $WorkDir 'puppeteer.json'
    [IO.File]::WriteAllText($path, ($conf | ConvertTo-Json -Depth 4), [Text.Encoding]::ASCII)
    $path
}

# Mermaid's own settings: strict security level and no HTML labels, so a label cannot load or
# show anything but text.
function New-DocMermaidConfig([string]$WorkDir) {
    # "secure" stops a %%{init}%% directive inside a diagram from changing these settings.
    $conf = [ordered]@{
        securityLevel = 'strict'; htmlLabels = $false; flowchart = [ordered]@{ htmlLabels = $false }
        secure = @('secure', 'securityLevel', 'startOnLoad', 'maxTextSize', 'maxEdges',
                   'suppressErrorRendering', 'dompurifyConfig', 'themeCSS', 'htmlLabels', 'flowchart')
    }
    $path = Join-Path $WorkDir 'mermaid.json'
    [IO.File]::WriteAllText($path, ($conf | ConvertTo-Json -Depth 4), [Text.Encoding]::ASCII)
    $path
}

# mermaid-cli is started through node with its own script (src/cli.js, resolved by
# Resolve-DocMermaidCli, step DT2), never through an mmdc shim, so no path or argument is read by
# cmd.exe or another shell.
# Step SX6 (D5): node is started with each argument on its own (no shell), as in the probe. After
# $TimeoutSec seconds node and every process it started (its browser) are stopped, then any browser
# still using the profile folder next to $PuppeteerConfig; the block counts as failed (TimedOut).
function Invoke-DocMmdc($Mermaid, [string]$InFile, [string]$OutFile, [string]$PuppeteerConfig, [int]$Scale = 1, [int]$TimeoutSec = 60) {
    $mm = $Mermaid
    $workDir = [IO.Path]::GetDirectoryName($PuppeteerConfig)
    $mconf = New-DocMermaidConfig -WorkDir $workDir
    $mmArgs = @($mm.Cli, '-i', $InFile, '-o', $OutFile, '-p', $PuppeteerConfig, '-c', $mconf, '-b', 'white', '-q')
    if ($Scale -gt 1) { $mmArgs += @('-s', "$Scale") }
    $psi = [Diagnostics.ProcessStartInfo]::new($mm.Node)
    foreach ($a in $mmArgs) { $psi.ArgumentList.Add($a) }
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $p = $null
    try {
        $p = [Diagnostics.Process]::Start($psi)
        $so = $p.StandardOutput.ReadToEndAsync()
        $se = $p.StandardError.ReadToEndAsync()
        if (-not $p.WaitForExit($TimeoutSec * 1000)) {
            try { $p.Kill($true) } catch { }
            [void]$p.WaitForExit(5000)
            Stop-DocBrowserForProfile (Join-Path $workDir 'edge-profile')
            return [pscustomobject]@{ Ok = $false; TimedOut = $true; Message = "did not finish within $TimeoutSec s; it was stopped" }
        }
        $p.WaitForExit()
        $out = $so.Result + "`n" + $se.Result
        $ok = ($p.ExitCode -eq 0) -and (Test-Path -LiteralPath $OutFile)
        $msg = ($out -split "`n" | Where-Object { $_.Trim() } | Select-Object -First 3) -join ' / '
        if (-not $ok -and -not $msg) { $msg = "exit code $($p.ExitCode), no diagram" }
        [pscustomobject]@{ Ok = $ok; TimedOut = $false; Message = $msg }
    } catch {
        [pscustomobject]@{ Ok = $false; TimedOut = $false; Message = (ConvertTo-DocPlainText $_.Exception.Message) }
    } finally {
        if ($null -ne $p) { $p.Dispose() }
    }
}

# The Markdown reading used everywhere: pandoc markdown without YAML metadata blocks, so a
# document cannot carry metadata (which pandoc would also turn into content).
$script:DocMarkdownFormat = 'markdown-yaml_metadata_block'

# Structure check through pandoc's own reading of the Markdown (pandoc -t json), so that no
# spelling of an image or raw block gets past a line pattern:
# - every image target must be a plain relative path <prefix>/<name>.<png|jpg|jpeg|gif|svg>
#   whose prefix is one of $ImageRoots (default: images, next to the document) and which exists
#   there (no URL, no network share, no absolute or parent path);
# - raw blocks and raw inlines (openxml, html, latex, ...) are not allowed;
# - the metadata must be empty.
# Returns a list of problem texts (empty when the file passes). Runs pandoc locally; no network.
function Test-DocAst([string]$PandocPath, [string]$File, [hashtable]$ImageRoots) {
    $problems = [System.Collections.Generic.List[string]]::new()
    # Each prefix maps to the folder its pictures are in (step WF2d1: images/ is the folder images next to the
    # document; before, the prefix was looked up in the document's own folder, so a picture in images/ was not found).
    if (-not $ImageRoots) { $ImageRoots = @{ 'images' = (Join-Path ([IO.Path]::GetDirectoryName($File)) 'images') } }
    $json = & $PandocPath -f $script:DocMarkdownFormat -t json -- $File 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { $problems.Add("pandoc could not read the file: $($json.Trim())"); return , $problems }
    $ast = $json | ConvertFrom-Json -Depth 200 -AsHashtable
    if ($ast['meta'] -and $ast['meta'].Count -gt 0) { $problems.Add('metadata is not allowed in a document') }
    $prefixes = ($ImageRoots.Keys | ForEach-Object { [regex]::Escape($_) }) -join '|'
    $stack = [System.Collections.Generic.Stack[object]]::new()
    $stack.Push($ast['blocks'])
    $stack.Push($ast['meta'])
    while ($stack.Count -gt 0) {
        $node = $stack.Pop()
        if ($node -is [System.Collections.IDictionary]) {
            $t = $node['t']
            if ($t -eq 'Image') {
                $target = [string]$node['c'][2][0]
                if ($target -notmatch "^($prefixes)/[A-Za-z0-9._-]+\.(png|jpg|jpeg|gif|svg)$") {
                    $problems.Add("image target not allowed (only images/<name>.png and similar): '$target'")
                } else {
                    $prefix = $target.Substring(0, $target.IndexOf('/'))
                    if (-not (Test-Path -LiteralPath (Join-Path $ImageRoots[$prefix] $target.Substring($prefix.Length + 1)))) {
                        $problems.Add("image not found: '$target'")
                    }
                }
            } elseif ($t -eq 'RawBlock' -or $t -eq 'RawInline') {
                $fmt = [string]$node['c'][0]
                $problems.Add("raw $fmt content is not allowed in a document")
            }
            foreach ($v in $node.Values) { if ($v -is [System.Collections.IEnumerable] -and $v -isnot [string]) { $stack.Push($v) } }
        } elseif ($node -is [System.Collections.IEnumerable] -and $node -isnot [string]) {
            foreach ($v in $node) { if ($v -is [System.Collections.IEnumerable] -and $v -isnot [string]) { $stack.Push($v) } }
        }
    }
    , $problems
}

# Step WF2d3b2: rewrites one XML part of a .docx (a zip) through $Transform (text in, text out).
# Throws when the part is missing. The part is written back as UTF-8 without a byte-order mark.
function Update-DocxPart([string]$Docx, [string]$Part, [scriptblock]$Transform) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::Open($Docx, [IO.Compression.ZipArchiveMode]::Update)
    try {
        $entry = $zip.GetEntry($Part)
        if ($null -eq $entry) { throw "$Part missing in $([IO.Path]::GetFileName($Docx))" }
        $sr = [IO.StreamReader]::new($entry.Open()); $text = $sr.ReadToEnd(); $sr.Dispose()
        $new = [string](& $Transform $text)
        $entry.Delete()
        $out = $zip.CreateEntry($Part)
        $sw = [IO.StreamWriter]::new($out.Open(), [Text.UTF8Encoding]::new($false)); $sw.Write($new); $sw.Dispose()
    } finally {
        $zip.Dispose()
    }
}

# Step WF2d3b2: word/settings.xml in Word 2013+ mode. Word 2010 (the Word on the build laptop) can only
# save its own mode 14, which a newer Word opens as "[Compatibility Mode]"; the compatibilityMode
# setting is therefore set to 15 in the saved file. Exactly one such setting must be there.
function ConvertTo-DocWord2013Settings([string]$SettingsXml) {
    $rx = [regex]'(<w:compatSetting\s+w:name="compatibilityMode"\s+w:uri="http://schemas\.microsoft\.com/office/word"\s+w:val=")\d+(")'
    $n = $rx.Matches($SettingsXml).Count
    if ($n -ne 1) { throw "word/settings.xml: expected one compatibilityMode setting, found $n" }
    $rx.Replace($SettingsXml, '${1}15${2}')
}

# Word Find/Replace treats ^ in the replacement text as a code (^c pastes the clipboard).
function ConvertTo-WordReplaceText([string]$Text) { $Text.Replace('^', '^^') }

$script:DocW = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'

function Get-DocXmlParts([string]$Xml) {
    $x = [xml]::new(); $x.PreserveWhitespace = $true; $x.LoadXml($Xml)
    $ns = [Xml.XmlNamespaceManager]::new($x.NameTable); $ns.AddNamespace('w', $script:DocW)
    @{ Doc = $x; Ns = $ns }
}
function Get-DocParaText($P, $Ns) { (@($P.SelectNodes('.//w:t', $Ns)) | ForEach-Object { $_.InnerText }) -join '' }
function Get-DocParaStyle($P, $Ns) {
    $s = $P.SelectSingleNode('w:pPr/w:pStyle', $Ns)
    if ($s) { $s.GetAttribute('val', $script:DocW) } else { '' }
}

# Step WF2d3b3: the column widths of one table (twips), measured in the table's font. pandoc writes
# a fixed grid of equal columns, which breaks words in narrow columns and wastes width in others.
# Each column gets at least its longest word (plus the cell margins); what is left of the text
# width goes to the columns by how much more width their longest text would need; a table whose
# text is shorter than the page is widened in proportion. When even the longest words do not fit,
# the columns are narrowed in proportion and each column whose longest word no longer fits gives
# a warning (table and column named). Returns the widths, or $null for a table with merged cells.
# $Info (a hashtable), when given, gets SumMin: the width the longest words need in all (twips).
function Get-DocTableWidths($Tbl, $Ns, [int]$TextWidth, [int]$TableNo, $Warnings, [string]$FontName, [double]$FontSize, [hashtable]$Info) {
    Add-Type -AssemblyName System.Drawing
    $rows = @($Tbl.SelectNodes('w:tr', $Ns))
    if ($rows.Count -eq 0) { return $null }
    if ($Tbl.SelectNodes('.//w:gridSpan|.//w:vMerge|.//w:tbl', $Ns).Count -gt 0) { return $null }
    $nCols = @($rows[0].SelectNodes('w:tc', $Ns)).Count
    foreach ($r in $rows) { if (@($r.SelectNodes('w:tc', $Ns)).Count -ne $nCols) { return $null } }
    $bmp = [Drawing.Bitmap]::new(1, 1); $g = [Drawing.Graphics]::FromImage($bmp); $g.PageUnit = [Drawing.GraphicsUnit]::Point
    $fmt = [Drawing.StringFormat]::GenericTypographic
    $reg = [Drawing.Font]::new($FontName, [single]$FontSize, [Drawing.FontStyle]::Regular, [Drawing.GraphicsUnit]::Point)
    $bold = [Drawing.Font]::new($FontName, [single]$FontSize, [Drawing.FontStyle]::Bold, [Drawing.GraphicsUnit]::Point)
    $pad = 2 * 108 + 40   # cell margins 5.4 pt each side, and 2 pt to spare (twips)
    $min = [double[]]::new($nCols); $max = [double[]]::new($nCols); $word = [string[]]::new($nCols); $head = [string[]]::new($nCols)
    try {
        for ($ri = 0; $ri -lt $rows.Count; $ri++) {
            $cells = @($rows[$ri].SelectNodes('w:tc', $Ns))
            for ($ci = 0; $ci -lt $nCols; $ci++) {
                foreach ($para in @($cells[$ci].SelectNodes('w:p', $Ns))) {
                    $txt = (Get-DocParaText $para $Ns).Trim()
                    if ($ri -eq 0) { $head[$ci] = (($head[$ci], $txt) | Where-Object { $_ }) -join ' ' }
                    if (-not $txt) { continue }
                    $f = if ($ri -eq 0 -or $para.SelectSingleNode('.//w:rPr/w:b', $Ns)) { $bold } else { $reg }
                    $full = $g.MeasureString($txt, $f, [Drawing.PointF]::new(0, 0), $fmt).Width * 20 + $pad
                    if ($full -gt $max[$ci]) { $max[$ci] = $full }
                    foreach ($w in ($txt -split '\s+')) {
                        $ww = $g.MeasureString($w, $f, [Drawing.PointF]::new(0, 0), $fmt).Width * 20 + $pad
                        if ($ww -gt $min[$ci]) { $min[$ci] = $ww; $word[$ci] = $w }
                    }
                }
            }
        }
    } finally { $reg.Dispose(); $bold.Dispose(); $g.Dispose(); $bmp.Dispose() }
    for ($ci = 0; $ci -lt $nCols; $ci++) { if ($min[$ci] -lt $pad) { $min[$ci] = $pad; $max[$ci] = [Math]::Max($max[$ci], $pad) } }
    $sumMin = ($min | Measure-Object -Sum).Sum; $sumMax = ($max | Measure-Object -Sum).Sum
    if ($null -ne $Info) { $Info['SumMin'] = $sumMin }
    $w = [double[]]::new($nCols)
    if ($sumMax -le $TextWidth) {
        for ($ci = 0; $ci -lt $nCols; $ci++) { $w[$ci] = $max[$ci] * $TextWidth / $sumMax }
    } elseif ($sumMin -le $TextWidth) {
        $extra = $TextWidth - $sumMin; $want = $sumMax - $sumMin
        for ($ci = 0; $ci -lt $nCols; $ci++) { $w[$ci] = $min[$ci] + $extra * ($max[$ci] - $min[$ci]) / $want }
    } else {
        for ($ci = 0; $ci -lt $nCols; $ci++) {
            $w[$ci] = $min[$ci] * $TextWidth / $sumMin
            if ($null -ne $Warnings) {
                $Warnings.Add(("table {0}, column {1} (""{2}""): the word '{3}' needs {4:N0} pt, the column has {5:N0} pt" -f $TableNo, ($ci + 1), $head[$ci], $word[$ci], (($min[$ci] - $pad) / 20), (($w[$ci] - $pad) / 20)))
            }
        }
    }
    $ints = @($w | ForEach-Object { [int][Math]::Floor($_) })
    $ints[$nCols - 1] += $TextWidth - ($ints | Measure-Object -Sum).Sum
    $ints
}

# Step WF2d3b3: the layout of the pandoc .docx, set in word/document.xml before Word opens it.
# - Every table row: "can't split" (w:cantSplit), so a row is never broken across pages. pandoc
#   already marks the header row as a repeated heading row (w:tblHeader).
# - Every table: column widths by Get-DocTableWidths, written as a fixed layout (w:tblGrid, w:tcW,
#   w:tblW in twips), so Word lays the columns out as measured. Warnings go to $Warnings.
# - A table whose longest words do not fit the portrait text width but fit the landscape one is
#   put on landscape pages of its own (a section; with its title paragraph when it has one); the
#   cover's "different first page" stays with the first section only.
# - "Keep with next" (w:keepNext) on a body paragraph that
#   - stands just before a table (the table title or its lead-in),
#   - is a label: body text of one line, at most 80 characters, ending in ":" ("Steps:",
#     "Fields and buttons:", "Messages and what to do:", ...),
#   - holds a picture followed by its caption (the picture stays with its caption).
# Other paragraphs are not changed, so ordinary text is never pulled onto the next page.
function ConvertTo-DocLayoutXml([string]$DocXml, $Warnings = $null, [string]$FontName = 'Calibri', [double]$FontSize = 10.5) {
    $p = Get-DocXmlParts $DocXml; $x = $p.Doc; $ns = $p.Ns
    $W = $script:DocW
    $body = $x.SelectSingleNode('/w:document/w:body', $ns)
    if ($null -eq $body) { throw 'word/document.xml has no body' }
    $pgSz = $body.SelectSingleNode('w:sectPr/w:pgSz', $ns); $pgMar = $body.SelectSingleNode('w:sectPr/w:pgMar', $ns)
    # Without a page size in the body (a document not made from the template): A4 less 2 cm margins.
    $textWidth = 9639
    if ($null -ne $pgSz -and $null -ne $pgMar) { $textWidth = [int]$pgSz.GetAttribute('w', $W) - [int]$pgMar.GetAttribute('left', $W) - [int]$pgMar.GetAttribute('right', $W) }
    $final = $body.SelectSingleNode('w:sectPr', $ns)
    $landWidth = 0
    if ($null -ne $pgSz -and $null -ne $pgMar -and $null -ne $final) { $landWidth = [int]$pgSz.GetAttribute('h', $W) - [int]$pgMar.GetAttribute('left', $W) - [int]$pgMar.GetAttribute('right', $W) }
    $newSectPr = {
        param([bool]$Landscape, [bool]$KeepTitlePg)
        $sp = $final.CloneNode($true)
        if (-not $KeepTitlePg) { foreach ($n in @($sp.SelectNodes('w:titlePg', $ns))) { [void]$sp.RemoveChild($n) } }
        if ($Landscape) {
            foreach ($n in @($sp.SelectNodes('w:headerReference|w:footerReference|w:titlePg', $ns))) { [void]$sp.RemoveChild($n) }
            $sz = $sp.SelectSingleNode('w:pgSz', $ns)
            $pw = $sz.GetAttribute('w', $W); $ph = $sz.GetAttribute('h', $W)
            [void]$sz.SetAttribute('w', $W, $ph); [void]$sz.SetAttribute('h', $W, $pw); [void]$sz.SetAttribute('orient', $W, 'landscape')
        }
        $sp
    }
    $breaks = 0
    $tn = 0
    foreach ($tbl in @($x.SelectNodes('//w:body/w:tbl', $ns))) {
        $tn++
        $info = @{}
        $tw = $textWidth
        $widths = Get-DocTableWidths $tbl $ns $textWidth $tn $null $FontName $FontSize $info
        if ($null -eq $widths) { continue }
        $landscape = ($info['SumMin'] -gt $textWidth -and $landWidth -gt 0 -and $info['SumMin'] -le $landWidth)
        if ($landscape) { $tw = $landWidth }
        $widths = Get-DocTableWidths $tbl $ns $tw $tn $Warnings $FontName $FontSize
        if ($landscape) {
            # The section before ends at the paragraph before the table (or before its title).
            $start = $tbl
            $prev = $tbl.PreviousSibling; while ($null -ne $prev -and $prev.NodeType -ne [Xml.XmlNodeType]::Element) { $prev = $prev.PreviousSibling }
            if ($null -ne $prev -and $prev.LocalName -eq 'p' -and (Get-DocParaStyle $prev $ns) -in @('FirstParagraph', 'BodyText') -and (Get-DocParaText $prev $ns).Trim()) { $start = $prev }
            $before = $start.PreviousSibling; while ($null -ne $before -and $before.NodeType -ne [Xml.XmlNodeType]::Element) { $before = $before.PreviousSibling }
            if ($null -eq $before -or $before.LocalName -ne 'p' -or $null -ne $before.SelectSingleNode('w:pPr/w:sectPr', $ns)) {
                $before = $x.CreateElement('w', 'p', $W); [void]$body.InsertBefore($before, $start)
            }
            $bp = $before.SelectSingleNode('w:pPr', $ns)
            if ($null -eq $bp) { $bp = $x.CreateElement('w', 'pPr', $W); [void]$before.PrependChild($bp) }
            [void]$bp.AppendChild((& $newSectPr $false ($breaks -eq 0)))
            # The landscape section ends at a new empty paragraph right after the table.
            $after = $x.CreateElement('w', 'p', $W); $ap = $x.CreateElement('w', 'pPr', $W)
            [void]$ap.AppendChild((& $newSectPr $true $false)); [void]$after.AppendChild($ap)
            [void]$body.InsertAfter($after, $tbl)
            $breaks++
        }
        $tblPr = $tbl.SelectSingleNode('w:tblPr', $ns)
        $tblW = $tblPr.SelectSingleNode('w:tblW', $ns)
        if ($null -eq $tblW) { $tblW = $x.CreateElement('w', 'tblW', $W); [void]$tblPr.AppendChild($tblW) }
        [void]$tblW.SetAttribute('type', $W, 'dxa'); [void]$tblW.SetAttribute('w', $W, [string]$tw)
        $lay = $tblPr.SelectSingleNode('w:tblLayout', $ns)
        if ($null -eq $lay) { $lay = $x.CreateElement('w', 'tblLayout', $W); [void]$tblPr.InsertAfter($lay, $tblW) }
        [void]$lay.SetAttribute('type', $W, 'fixed')
        $grid = $tbl.SelectSingleNode('w:tblGrid', $ns)
        $gcs = @($grid.SelectNodes('w:gridCol', $ns))
        if ($gcs.Count -ne $widths.Count) { continue }
        for ($i = 0; $i -lt $widths.Count; $i++) { [void]$gcs[$i].SetAttribute('w', $W, [string]$widths[$i]) }
        foreach ($tr in @($tbl.SelectNodes('w:tr', $ns))) {
            $tcs = @($tr.SelectNodes('w:tc', $ns))
            for ($i = 0; $i -lt $tcs.Count; $i++) {
                $tcPr = $tcs[$i].SelectSingleNode('w:tcPr', $ns)
                if ($null -eq $tcPr) { $tcPr = $x.CreateElement('w', 'tcPr', $W); [void]$tcs[$i].PrependChild($tcPr) }
                $tcW = $tcPr.SelectSingleNode('w:tcW', $ns)
                if ($null -eq $tcW) { $tcW = $x.CreateElement('w', 'tcW', $W); [void]$tcPr.PrependChild($tcW) }
                [void]$tcW.SetAttribute('type', $W, 'dxa'); [void]$tcW.SetAttribute('w', $W, [string]$widths[$i])
            }
        }
    }
    # The cover's different first page belongs to the first section only.
    if ($breaks -gt 0) { foreach ($n in @($final.SelectNodes('w:titlePg', $ns))) { [void]$final.RemoveChild($n) } }
    foreach ($tr in @($x.SelectNodes('//w:tbl/w:tr', $ns))) {
        $trPr = $tr.SelectSingleNode('w:trPr', $ns)
        if ($null -eq $trPr) { $trPr = $x.CreateElement('w', 'trPr', $script:DocW); [void]$tr.PrependChild($trPr) }
        if ($null -eq $trPr.SelectSingleNode('w:cantSplit', $ns)) { [void]$trPr.PrependChild($x.CreateElement('w', 'cantSplit', $script:DocW)) }
    }
    $els = @($body.ChildNodes | Where-Object { $_.NodeType -eq [Xml.XmlNodeType]::Element })
    for ($i = 0; $i -lt $els.Count; $i++) {
        $el = $els[$i]
        if ($el.LocalName -ne 'p' -or $el.NamespaceURI -ne $script:DocW) { continue }
        $next = if ($i + 1 -lt $els.Count) { $els[$i + 1] } else { $null }
        $style = Get-DocParaStyle $el $ns
        $text = (Get-DocParaText $el $ns).Trim()
        $keep = $false
        if ($null -ne $next -and $next.LocalName -eq 'tbl' -and $text -and $style -in @('FirstParagraph', 'BodyText')) { $keep = $true }
        elseif ($style -in @('FirstParagraph', 'BodyText') -and $text.Length -le 80 -and $text.EndsWith(':')) { $keep = $true }
        elseif ($style -eq 'CaptionedFigure' -and $null -ne $next -and $next.LocalName -eq 'p' -and (Get-DocParaStyle $next $ns) -eq 'ImageCaption') { $keep = $true }
        if (-not $keep) { continue }
        $pPr = $el.SelectSingleNode('w:pPr', $ns)
        if ($null -eq $pPr) { $pPr = $x.CreateElement('w', 'pPr', $script:DocW); [void]$el.PrependChild($pPr) }
        if ($null -ne $pPr.SelectSingleNode('w:keepNext', $ns)) { continue }
        $kn = $x.CreateElement('w', 'keepNext', $script:DocW)
        $ps = $pPr.SelectSingleNode('w:pStyle', $ns)
        if ($ps) { [void]$pPr.InsertAfter($kn, $ps) } else { [void]$pPr.PrependChild($kn) }
    }
    $x.OuterXml
}

# Step WF2d3b3: paragraphs that Word lists as headings (Navigation pane, outline level 1 to 9, from
# the paragraph itself or its style chain) but that have no text. Returns one line per paragraph.
function Find-DocxEmptyHeadings([string]$DocXml, [string]$StylesXml) {
    $s = Get-DocXmlParts $StylesXml
    $styles = @{}
    foreach ($st in @($s.Doc.SelectNodes('//w:style[@w:type="paragraph"]', $s.Ns))) {
        $o = $st.SelectSingleNode('w:pPr/w:outlineLvl', $s.Ns); $b = $st.SelectSingleNode('w:basedOn', $s.Ns)
        $styles[$st.GetAttribute('styleId', $script:DocW)] = @{
            Outline = $(if ($o) { [int]$o.GetAttribute('val', $script:DocW) } else { $null })
            Based   = $(if ($b) { $b.GetAttribute('val', $script:DocW) } else { $null })
        }
    }
    $levelOf = {
        param([string]$id)
        $seen = @{}
        while ($id -and $styles.ContainsKey($id) -and -not $seen.ContainsKey($id)) {
            $seen[$id] = 1
            if ($null -ne $styles[$id].Outline) { return $styles[$id].Outline }
            $id = $styles[$id].Based
        }
        9
    }
    $d = Get-DocXmlParts $DocXml
    $hits = [System.Collections.Generic.List[string]]::new()
    $n = 0
    foreach ($p in @($d.Doc.SelectNodes('/w:document/w:body//w:p', $d.Ns))) {
        $n++
        $o = $p.SelectSingleNode('w:pPr/w:outlineLvl', $d.Ns)
        $style = Get-DocParaStyle $p $d.Ns
        $lvl = if ($o) { [int]$o.GetAttribute('val', $script:DocW) } else { & $levelOf $(if ($style) { $style } else { 'Normal' }) }
        if ($lvl -lt 9 -and -not (Get-DocParaText $p $d.Ns).Trim()) { $hits.Add("paragraph $n (style '$style', outline level $($lvl + 1)) is a heading without text") }
    }
    $hits
}

# Step WF2d3b3: personal data in the text of a shipped file. The Windows user name and the machine
# name count only as whole words (letters and digits on neither side), so "HP" is not found inside
# "Gashpy"; any "C:\Users" (or C:/Users) path counts. Returns one line per kind found, without the
# found text itself.
function Find-DocPersonalData([string]$Text, [string]$Where, [string]$UserName = $env:USERNAME, [string]$ComputerName = $env:COMPUTERNAME) {
    $hits = [System.Collections.Generic.List[string]]::new()
    if (-not $Text) { return $hits }
    $opt = [Text.RegularExpressions.RegexOptions]::IgnoreCase
    foreach ($pair in @(@($UserName, 'the Windows user name'), @($ComputerName, 'the machine name'))) {
        if ($pair[0] -and [regex]::IsMatch($Text, '(?<![A-Za-z0-9])' + [regex]::Escape($pair[0]) + '(?![A-Za-z0-9])', $opt)) { $hits.Add("${Where}: $($pair[1])") }
    }
    if ([regex]::IsMatch($Text, 'C:[\\/]+Users', $opt)) { $hits.Add("${Where}: a C:\Users path") }
    $hits
}

# Step WF2d3b3: the document properties of a .docx (docProps/core.xml, app.xml and, when present,
# custom.xml) searched for personal data.
function Get-DocxPersonalData([string]$Docx, [string]$UserName = $env:USERNAME, [string]$ComputerName = $env:COMPUTERNAME) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $hits = [System.Collections.Generic.List[string]]::new()
    $zip = [IO.Compression.ZipFile]::OpenRead($Docx)
    try {
        foreach ($part in @('docProps/core.xml', 'docProps/app.xml', 'docProps/custom.xml')) {
            $e = $zip.GetEntry($part)
            if ($null -eq $e) {
                if ($part -ne 'docProps/custom.xml') { $hits.Add("${part}: missing, cannot be checked") }
                continue
            }
            $sr = [IO.StreamReader]::new($e.Open()); $t = $sr.ReadToEnd(); $sr.Dispose()
            foreach ($h in (Find-DocPersonalData -Text $t -Where $part -UserName $UserName -ComputerName $ComputerName)) { $hits.Add($h) }
        }
    } finally { $zip.Dispose() }
    $hits
}

# Step WF2d3b3: a PDF searched for personal data in what a reader can see of it: the Info dictionary
# (pdfinfo -custom: the standard and any custom entries), the XMP metadata stream (pdfinfo -meta)
# and the text (pdftotext). The raw bytes are not searched (a short user name such as "HP" would
# be found in compressed streams by chance). A program that fails counts as a hit.
function Get-PdfPersonalData([string]$Pdf, [string]$PopplerBin, [string]$UserName = $env:USERNAME, [string]$ComputerName = $env:COMPUTERNAME) {
    $hits = [System.Collections.Generic.List[string]]::new()
    $runs = @(
        @('Info dictionary', (Join-Path $PopplerBin 'pdfinfo.exe'), @('-custom', '-enc', 'UTF-8', $Pdf)),
        @('XMP metadata', (Join-Path $PopplerBin 'pdfinfo.exe'), @('-meta', '-enc', 'UTF-8', $Pdf)),
        @('text', (Join-Path $PopplerBin 'pdftotext.exe'), @('-q', '-enc', 'UTF-8', $Pdf, '-'))
    )
    $prev = [Console]::OutputEncoding
    try {
        [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
        foreach ($r in $runs) {
            $out = & $r[1] @($r[2]) 2>$null | Out-String
            if ($LASTEXITCODE -ne 0) { $hits.Add("PDF $($r[0]): could not be read ($([IO.Path]::GetFileName($r[1])) exit $LASTEXITCODE)"); continue }
            foreach ($h in (Find-DocPersonalData -Text $out -Where "PDF $($r[0])" -UserName $UserName -ComputerName $ComputerName)) { $hits.Add($h) }
        }
    } finally { [Console]::OutputEncoding = $prev }
    $hits
}

# Step WF2d3b3 (Word COM): "Gashpy" (and so "Gashpy Software") marked as not to be proofed in every
# part of the document (body, header, footer), so Word shows no spelling mark under it.
function Set-DocWordNoProofing($Doc, [string]$Text = 'Gashpy') {
    foreach ($story in $Doc.StoryRanges) {
        $rng = $story
        while ($null -ne $rng) {
            $find = $rng.Find
            $find.ClearFormatting(); $find.Replacement.ClearFormatting()
            $find.Replacement.NoProofing = $true
            # FindText, MatchCase, MatchWholeWord, Wildcards, SoundsLike, AllForms, Forward, Wrap
            # (wdFindStop), Format, ReplaceWith (the found text), Replace (wdReplaceAll).
            [void]$find.Execute($Text, $true, $false, $false, $false, $false, $true, 0, $true, '^&', 2)
            $rng = $rng.NextStoryRange
        }
    }
}

# Export label. A release is HEAD carrying a tag vX.Y.Z equal to AssemblyInformationalVersion;
# anything else is a draft. A draft shows only "Draft - <date>" in the document (cover, subtitle,
# footer, Version line), so no step tag reaches its text; the latest step tag is used only in the
# name of the Export folder (Draft-<step tag>-<date>).
function Get-DocLabel([string]$Repo) {
    $date = (Get-Date).ToString('yyyy-MM-dd')
    $asmInfo = Join-Path $Repo 'BMMS\Properties\AssemblyInfo.cs'
    $version = $null
    if (Test-Path -LiteralPath $asmInfo) {
        $m = [regex]::Match((Get-Content -Raw -LiteralPath $asmInfo), 'AssemblyInformationalVersion\("([^"]+)"\)')
        if ($m.Success) { $version = $m.Groups[1].Value }
    }
    $headTags = @(& git -C $Repo tag --points-at HEAD 2>$null)
    $release = $headTags | Where-Object { $_ -match '^v\d+\.\d+\.\d+$' -and $version -and $_ -eq "v$version" } | Select-Object -First 1
    if ($release) {
        return [pscustomobject]@{ Label = "Version $version"; Folder = $release; Date = $date; IsRelease = $true }
    }
    $stepTag = (& git -C $Repo describe --tags --abbrev=0 2>$null)
    if (-not $stepTag) { $stepTag = 'untagged' }
    [pscustomobject]@{
        Label     = "Draft - $date"
        Folder    = "Draft-$stepTag-$date"
        Date      = $date
        IsRelease = $false
    }
}

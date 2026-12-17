# Development Environment

- Title: Development Environment
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX6 (documents and tools: the Mermaid block timeout of Check-Documents and Export-Documents, -MermaidTimeoutSec); AR1 (The tester: the row "Two SQL logins", the rights bmms_app must hold in BMMS_Quality by the step 70 marker); SP3a (The tester: what the runner changes in the site copy for the access matrix's two proofs and check 2b); LR1 (the ignored files: the monthly page access log); DT2 (Document tools: the mermaid-cli row, the note on mermaid-cli and -Mmdc, the mermaid-cli part of the CONFIRM point); GA1 (Getting the source: the line endings paragraph); DT1 (Document tools: the browser row and the note on the headless browser); VER1 (the working rules and the documentation stage row: the release tag vX.Y.Z); WF4 (the development workflow: reviewers in parallel, re-run of the reviewer that raised a finding, manual-wording Lows fixed in the step, the tester waiver for documents-only steps, who writes in the documentation stage; the doc-writer row of "The agents"; "Documentation checks"); WF2d3b3 (the poppler row of "Document tools", the tools the export needs, the paragraph on the export layout and the personal-data search); WF2d3b2 (the Microsoft Word row of "Document tools"); DEMO1 (the Demo target in "Switching between Local and Azure" and its diagram, the list of files git does not hold, "Check after a switch", the new section "The demo database BMMS_Demo (step DEMO1)"); WF2f (style only: three diagrams changed from flowchart LR to flowchart TB, nothing else); WF2c (documentation part 1: the Database row of "Tools and versions" from the catalog of 2026-11-28; the branch list and the base commit in "Getting the source", the link to the Azure redeploy in "After a database is restored"); HK1 (the section "Connection settings": the two files, the switch, -Show, the -Force backup, the check after a switch, the relink after a restore; the list of files git does not hold); AZ1 (the output folders, the MSBuild row of "The tester: what the development machine needs", the list of files a new working copy lacks, "Building without touching bin and obj"); UD1c (the Database BMMS_Quality row of "The tester: what the development machine needs": eleven qa_ accounts, qa_manager4 and the pack manager-scope); UD1b (the Database BMMS_Quality row of "The tester: what the development machine needs": the account qa_manager3 and the pack two-approvers); DA1 (the doc-auditor row of "The agents", the section "The doc-auditor and its guard", the section "The audit catalog"); UN6e (the SQL Server row and the App_Data row of "The tester: what the development machine needs"); UN6b (the memory reading in "The tester: what the development machine needs"); the rest WF3a2
- Commit: 25bfb66
- Last updated by: SX6, based on 25bfb66 (one bullet); AR1, based on 4cad2bd (one table row of "The tester: what the development machine needs"); SP3a, based on 7a0999a (one paragraph of "The tester: what the development machine needs"); LR1, based on 32a068b (one item of the ignored files); DT2, based on 821d1da (Document tools: the mermaid-cli row, one note, the CONFIRM point narrowed); GA1, based on 5a74071 (one paragraph of Getting the source: line endings); DT1, based on 318a857 (Document tools: the browser row, the note on the headless browser); VER1, based on 7cccf66 (two lines: the release tag); WF4, based on 0ca5667 (the development workflow, the doc-writer row, the git status check, Documentation checks); WF2d3b3, based on 3566133 (Document tools: poppler, the export's layout and personal-data search); WF2d3b2, based on d0d0645 (the Word row of Document tools); DEMO1, based on 6ae9bcd (the Demo target of Switch-Db.ps1 and the section on BMMS_Demo); WF2f, based on 3cd5e12 (the diagram direction only); WF2c, based on 3172059; HK1, based on b3f4407 (Connection settings and the list of files git does not hold); AZ1, based on 00838ed
- Status: Draft
- Verified against: for SX6: Documents/_build/DocTools.ps1 (Invoke-DocMmdc, Invoke-DocMermaidRun), Check-Documents.ps1 and Export-Documents.ps1 of this step, and the timeout proof on a scratch copy; for AR1: the git diff of Tests/_runner/Setup-Quality.ps1, Tester.Common.ps1 and Tests/README.md, Database/README.md (section Step AR1); for SP3a: git diff against 7a0999a of Tests/_runner/Run-Tests.ps1, Tests/packs/access-matrix/README.md, pack.js and planted.json; for LR1: git diff of .gitignore (the line `**/App_Data/PageAccessLog-*.txt`); for DT2: the step's diff of Documents/_build/DocTools.ps1, Check-Documents.ps1 and Export-Documents.ps1, the build runs of 2026-12-02 (Check-Documents and a draft export without -Mmdc), the global npm install read on the Work Laptop (the npm folder under %APPDATA%, package.json version 12.2.0), the scratch scenarios, the owner's tests of 2026-12-03 on the Work Laptop and the owner's word that both laptops have mermaid-cli 12.2.0 as a global npm install, as given; for GA1: .gitattributes as added by the step, git ls-files --eol of the working copy, the scratch clone with core.autocrlf=true (before and after) and the owner's tests of 2026-12-02 as given; for DT1: the step's diff of Documents/_build/DocTools.ps1, Check-Documents.ps1 and Export-Documents.ps1, the build runs of 2026-12-02 (Check-Documents and a draft export without -Edge), the scratch scenarios and the owner's tests of 2026-12-02 on the Work Laptop as given; for VER1: the owner decision of 2026-12-02 and the VER1 plan approval as given, System-Manual/10 ("Tagging and version numbers"); for WF4: CLAUDE.md (development workflow, steps 3, 4, 5 and 7, the agents line) and .claude/agents/doc-writer.md (description and opening text) as changed by the step, the owner decision of 2026-12-02 as given; for WF2d3b3: git diff of Documents/_build/DocTools.ps1, Export-Documents.ps1 and New-ReferenceDocx.ps1, the rebuilt gashpy-reference.docx (word/styles.xml, footer2.xml), the 52 scratch export tests, the draft export 2 of 2026-12-02 in Documents/Export/wf2d3b3/ (page counts, the landscape page, the two diagrams, the personal-data search, read with poppler), the three reviewer records and their two re-reviews as given; for WF2d3b2: git diff of Documents/_build/Export-Documents.ps1, DocTools.ps1 and New-ReferenceDocx.ps1, the rebuilt gashpy-reference.docx (word/settings.xml), the 12 scratch export tests and the draft export of 2026-12-02 (core.xml, app.xml, settings.xml, PDF Info read from the output); for DEMO1: git diff of Tools/Switch-Db.ps1 (read in full: the Demo target, the two keyword checks, the Demo refusals, -Show), Tools/Demo/README.md (read in full) and Tools/Demo/BMMS-Demo-Data.sql (the guards named in Database/README.md, not read line by line), Database/README.md (section DEMO1 and its Known items), the owner's browser test of 2026-11-30 as given; for WF2f: the three diagram header lines only (style change, the text of the chapter was not re-verified); for step WF2c: catalog.txt of the BMMS_Test export of 2026-11-28 at 3172059 (product version, edition, compatibility level; the Database row of "Tools and versions"), git for-each-ref on the working copy at 3172059 (branches, remote-tracking branches and tags), the audit DA-20261119-5f8c4fe (Gap-Register.md DA-G-042, Drift-Register.md), Chapter 03 "Redeploying the Azure copy from a local copy"; for step HK1: git diff HEAD (.gitignore), Tools/Switch-Db.ps1 and BMMS/connectionStrings.Azure.config.example (read in full), BMMS/connectionStrings.config.example (the parts table, from the earlier text), Database/README.md (section Step HK1 and Known items O1 and O2), the build, tester and owner results as given; for step AZ1: git diff HEAD (.gitignore, BMMS/BMMS.csproj, BMMSBAL/BMMSBAL.csproj, Tests/_runner/Tester.Common.ps1, the deleted and moved files under bin), Lib/iTextSharp/README.txt, Lib/AjaxControlToolkit/README.txt, Database/README.md (section Step AZ1), the build and owner results as given; for step UD1c: Tests/README.md, Tests/_runner/Tester.Common.ps1 and Setup-Quality.ps1, Tests/credentials.json.example (diff), Tests/fixture/BMMS-Quality-Fixture.sql and BMMS-Quality-Fixture-Check.sql (diff), Tests/packs/manager-scope/README.md; for step UD1b: Tests/README.md, Tests/_runner/Tester.Common.ps1 and Setup-Quality.ps1, Tests/credentials.json.example (diff), Tests/packs/two-approvers/README.md; for step DA1: .claude/agents/doc-auditor.md, .claude/hooks/doc-auditor-guard.ps1 (header comment and the lines that name the write pattern and the Grep extension list; not read line by line), Documents/_build/Export-Catalog.ps1 (parameters, the output-folder rule, the fingerprint), Documents/Audit/README.md, CLAUDE.md (diff); for step UN6e: Tests/README.md (diff: the Server and Site lines), Database/README.md (section Step UN6e, Tester); for step UN6b: Tests/_runner/Tester.Common.ps1 (diff: Get-QaMemory, QaMemoryWarnMB),
  Run-Tests.ps1 (diff, preflight), Tests/README.md (diff, the memory warning row); for the development workflow (steps 1, 5, 6, 7 and 9) and the agents: CLAUDE.md (diff),
  .claude/agents/tester.md; for the section "The tester: what the development machine needs": Tests/package.json,
  Tests/README.md, Tests/_runner/Tester.Common.ps1 and Run-Tests.ps1 (tool lookup), Tests/lib/run.js,
  .gitignore, Database/README.md (section Step WF3a1); and for the rest: BMMS.sln, BMMS/BMMS.csproj, BMMSBAL/BMMSBAL.csproj, BMMSDAL/BMMSDAL.csproj,
  BMMS/Web.config (connectionStrings and compilation lines), BMMS/connectionStrings.config.example,
  .gitignore, CLAUDE.md, .claude/agents/*.md (name and description lines),
  .claude/hooks/doc-writer-guard.ps1, Documents/README.md, Documents/_build/DocTools.ps1,
  Documents/_build/Export-Documents.ps1 and Check-Documents.ps1 (tool lookup), Database/README.md
  (the sqlcmd -I line and the csc line), 07-database.txt of the BMMS_Test catalog export of
  2026-11-09 (kept outside the repository), the refs shown by git for-each-ref and git log, and, as
  leads only, Documentation/Architecture (BMMS-Architecture.md section 8 and
  BMMS-Current-State-Architecture.md); git ls-files BMMS/dll and the HintPaths of
  BMMSBAL/BMMSBAL.csproj
- To confirm: the exact command lines for the compile, the site precompile and the SQL parse; the
  branch policy (the recovery-baseline branch, main, called master in the old notes, protected; modernization for development); which Visual Studio workloads
  and which SQL Server edition a developer needs; how the
  documentation tools other than mermaid-cli (pandoc, poppler) are installed

This chapter describes what a developer needs to build and test BMMS. The projects, the layers and
the third-party components are in 01-Overview-and-Architecture; they are not repeated here.
Installing BMMS on a server is in 03-Deployment-and-Installation.

## Tools and versions

| Item | What the files show |
|---|---|
| Solution | `BMMS.sln` is a Visual Studio solution file (format version 12.00) written by Visual Studio version 18 (`# Visual Studio Version 18`, `VisualStudioVersion = 18.10.12224.181`); it requires at least `MinimumVisualStudioVersion = 10.0.40219.1` |
| Projects | BMMS, BMMSBAL, BMMSDAL, each `TargetFrameworkVersion` v4.8 (.NET Framework 4.8) |
| Configurations | Debug and Release, each for Any CPU and for x86 (the solution lists all four) |
| C# language version | `LangVersion` 7.3 is set in the x86 configurations of the three projects (see 01-Overview-and-Architecture) |
| Web server for development | BMMS.csproj has `UseIISExpress` false |
| Database | SQL Server. The BMMS_Test catalog export of 2026-11-28 (catalog.txt) shows product version 17.0.1000.7 (RTM), Express Edition (64-bit), on the instance `.\SQLEXPRESS`, with BMMS_Test at compatibility level 100 (the export of 2026-11-09 showed 17.0.1145.4, Enterprise Developer Edition; which edition a developer needs is the open point under this table) |
| Database scripts | Transact-SQL for compatibility level 100 (see "The development workflow"). From the command line they run with `sqlcmd -I` (quoted identifiers ON; Database/README.md) |
| Shell for the tools | PowerShell 7 (the check, export and guard scripts start with `#Requires -Version 7` or 7.3) |
| Source control | git |

Output folders. In BMMS.csproj every configuration writes to `bin\`. In BMMSBAL.csproj and
BMMSDAL.csproj the Debug configuration writes to `bin\Debug\` and Release to `bin\Release\` (the
x86 configurations to `bin\x86\Debug\` and `bin\x86\Release\`). `.gitignore` lists `bin/` and `obj/`.
Since step AZ1 git tracks no file under any bin or obj folder: the third-party DLLs are in `Lib\`
(one folder per library) and the projects reference them with a HintPath (see
01-Overview-and-Architecture for the components). The build copies them to `BMMS\bin`.

[[CONFIRM: which Visual Studio workloads and which SQL Server edition a developer needs; the files name only the solution's Visual Studio version and the edition of the test server in the export]]

### Document tools

The documents in Documents/ are checked and exported by scripts in Documents/_build/ (Documents/README.md,
"Checks and export"). They use these tools, found as follows (Documents/_build/DocTools.ps1):

| Tool | Used for | How the scripts find it |
|---|---|---|
| pandoc | Reading Markdown for the checks; Markdown to Word | `-Pandoc <path to pandoc.exe>`, then pandoc on PATH, then the winget per-user folder and `C:\Program Files\Pandoc`. Only a real `.exe` is accepted |
| mermaid-cli (mmdc; step DT2) | Parsing and rendering the Mermaid diagrams | `-Mmdc` (optional; no fallback when given), else `$env:BMMS_DOC_TOOLS\node_modules\@mermaid-js\mermaid-cli`, then `C:\Tools\bmms-doc-tools\node_modules\@mermaid-js\mermaid-cli`, then the global npm install `%APPDATA%\npm\node_modules\@mermaid-js\mermaid-cli`, then mmdc on PATH. Used only when its package.json names `@mermaid-js/mermaid-cli` and `src\cli.js` exists; started through node (`node.exe` on PATH, then `%ProgramFiles%\nodejs\node.exe`) with `src\cli.js`, never through an mmdc shim |
| Headless browser (step DT1) | The browser mermaid-cli renders with (network traffic blocked); nothing is downloaded for it | `-Edge <browser .exe>` (tested, never replaced), else Microsoft Edge from the standard install folders, else the newest chrome-headless-shell that puppeteer keeps under `%USERPROFILE%\.cache\puppeteer\chrome-headless-shell\` (the highest `win64-<version>` folder). Each is tested with a tiny diagram (30 s at most) before it is used |
| poppler (pdfinfo, pdftotext; step WF2d3b3) | Export only: reads the finished PDF for the personal-data search (Info dictionary, XMP metadata, page text); pdftoppm renders pages for the reviewers. Installed per user, outside the repository: `winget install --id oschwartz10612.Poppler --scope user` (26.09.0 in December 2026) | `-Poppler <folder>`, then pdfinfo on PATH, then the winget per-user folder of oschwartz10612.Poppler. Only real `.exe` files are accepted |
| Microsoft Word | Export only: fills the title, version and date and updates the table of contents (COM). Word 2010 or later; Word 2010 saves its own mode 14 and the script sets Word 2013+ mode in the saved file (step WF2d3b2) | Not searched; the export script starts Word through COM |

The check scripts (`Check-Documents.ps1`, `Check-UserManuals.ps1`) need pandoc and, for the Mermaid
check, mermaid-cli; they skip a check they cannot run and say so. The export script needs pandoc,
mermaid-cli, a headless browser (below) and Word, and poppler for the PDF (without -NoPdf it refuses when poppler is missing);
it makes no network calls. On both laptops mermaid-cli 12.2.0 is a global npm install
(`npm install -g @mermaid-js/mermaid-cli`, in `%APPDATA%\npm`), which the scripts find without -Mmdc.
[[CONFIRM: how the other documentation tools (pandoc, poppler) are installed on the owner's machine; the scripts only say where they look]]

mermaid-cli (step DT2). The scripts find mermaid-cli themselves and print which one they use, before
the "Mermaid browser" line; the export also writes the line to export-log.txt:

```text
mermaid-cli: 12.2.0 (%USERPROFILE%\AppData\Roaming\npm\node_modules\@mermaid-js\mermaid-cli)
```

- -Mmdc is optional: give it only when mermaid-cli is somewhere the scripts do not look. It may name
  the package folder `...\node_modules\@mermaid-js\mermaid-cli`, a local shim
  `...\node_modules\.bin\mmdc` (`.cmd`, `.ps1`), a global npm shim `<npm folder>\mmdc` (`.cmd`,
  `.ps1`) or `src\cli.js`, for example
  `pwsh -File Documents/_build/Check-Documents.ps1 -Mmdc "$env:APPDATA\npm\node_modules\@mermaid-js\mermaid-cli"`.
- A -Mmdc that is not a mermaid-cli install stops the check ("Check refused: ...") or the export
  ("Export refused, nothing written:", also when the files have no Mermaid block), with the
  accepted forms; there is no fallback.
- When mermaid-cli is not found, the check reports the Mermaid check as SKIPPED and the export
  refuses; both print "mermaid-cli not found. Searched: ..." with the places tried and the fix
  (install it once with `npm install -g @mermaid-js/mermaid-cli`, or pass -Mmdc with the package
  folder). A missing node has its own message ("node not found"). Neither is reported as a browser
  failure.

The headless browser (step DT1). Since Microsoft Edge 158 (November 2026) Edge does not always
start headless on the development laptop. The scripts therefore choose the browser themselves and
print which one they use, for example:

```text
Mermaid browser: Microsoft Edge 158.0.4370.45 (C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe)
Mermaid browser: chrome-headless-shell 157.0.8103.50 (%USERPROFILE%\.cache\puppeteer\chrome-headless-shell\win64-157.0.8103.50\chrome-headless-shell-win64\chrome-headless-shell.exe)
```

- No -Edge is needed. When Edge fails the test diagram, a "Note:" line says so and the cached
  chrome-headless-shell is used (it comes with mermaid-cli's puppeteer; nothing is downloaded).
- When the chosen browser passes the test but fails during the run, a "Note:" line says so and the
  whole Mermaid run is repeated once with the next browser (not when -Edge was given).
- When no browser works, the check reports one failure ("No working headless browser for the
  Mermaid diagrams. Tried: ...") and the export refuses with the same text; neither fails block by
  block. The text names what was tried and the fix: pass -Edge with the full path of a browser
  .exe that starts headless.
- A wrong -Edge (no such file, or not a .exe) stops the script before it checks or writes anything.
- Paths under the user profile are shown as %USERPROFILE%. The export writes what it printed,
  with the "Mermaid browser" line, to export-log.txt in its export folder (only when the export
  succeeds; the release uploads only the PDFs).
- The work folder Documents/Export/_check is removed at the end of every check, also after a
  failure; a node or browser process still running from it is stopped first (only those
  programs, never an editor open on a file there).
- Each Mermaid block may take at most 60 seconds (step SX6; `-MermaidTimeoutSec <10 to 600>` on
  both scripts changes it). A block that takes longer is stopped, with the browser it started.
  The check reports one failure for it and goes on with the next block:
  `Documents/<file>.md:<line>: Mermaid block did not finish within 60 s; it was stopped and the check went on with the next block.`
  The export refuses with `Export refused, nothing written: Documents/<file>.md: Mermaid block <n> did not finish within 60 s; it was stopped.`
  Before step SX6 a block that never finished stopped the whole run with no message.

The export's own checks (step WF2d3b3): the layout of each table is measured before Word opens the
file (Word 2010's autofit does not change pandoc's equal columns), so a word wider than its column
prints a `WARNING layout:` line and never stops the export; a table that fits only a landscape page
gets one. A heading without text, or the Windows user name, the machine name or `C:\Users` in the
document properties or the PDF, refuses the export, and nothing is written to the export folder.
The export folder of a draft is named `Draft-<step tag>-<date>`; a folder per step such as
`Documents/Export/wf2d3b3/` is that folder renamed by hand (git ignores all of Documents/Export/).

### The tester: what the development machine needs

The tester (step WF3a1; what it is and how it runs are in 10-Testing-and-Release) needs this on the
development machine:

| Item | What the files show |
|---|---|
| PowerShell 7 | The runner scripts start with `#Requires -Version 7` |
| Node.js | Version 20 or later (`engines` in Tests/package.json); the runner refuses when node is not found |
| playwright-core | The one Node package, version 1.65.0 (Tests/package.json, with package-lock.json). Install once per machine, and after Tests/package.json changes, with `npm ci` in the Tests folder (needs the internet). No browser is downloaded |
| Chrome | The installed Google Chrome, started headless through playwright-core (`channel: 'chrome'` in Tests/lib/run.js) |
| MSBuild | Found with vswhere from the Visual Studio Installer, else at a fixed Visual Studio 18 Community path; the runner builds BMMS/BMMS.csproj into Tests/_build (the projects' own bin and obj are not written). Since step AZ1 the build passes no `/p:ReferencePath`: the references resolve from Lib through their HintPaths, so the tester's build also proves that a fresh clone builds |
| IIS Express | `C:\Program Files (x86)\IIS Express\iisexpress.exe`, run on port 18573 with the .NET 4 runtime |
| SQL Server | The local default instance (the tester's server name is fixed as `.`), with sysadmin rights for the owner's Windows login for the one-time setup. Since step UN6e (Tests/README.md) the two instances are named: the owner's BMMS, BMMS_Test and BMMS_New stay on `.\SQLEXPRESS`, which the tester never connects to; BMMS_Quality on `.` is made from a COPY_ONLY backup of BMMS_Test taken on `.\SQLEXPRESS` and passed through a folder both instances' service accounts can use (neither can read the other's backup folder); on `.` bmms_app is a login of its own, linked to its user in BMMS_Quality, with a password nobody keeps |
| Folder `BMMS\App_Data` | Must exist in the working tree (empty is enough). A fresh clone lacks it, because git keeps no empty folder, and the site sync then refuses the run; create it once with `mkdir BMMS\App_Data` |
| Database BMMS_Quality | A restore of BMMS_Test with every database step installed, then cleared, given its fixture and baselined by Tests/_runner/Setup-Quality.ps1. It is separate from BMMS and BMMS_Test, which the tester never uses. Since step UD1b (database step 53) the fixture had ten qa_ accounts (qa_manager3, Manager of Credit, the second Manager of Credit; `manager3` in Tests/credentials.json.example and Tester.Common.ps1; read by the pack two-approvers). Since step UD1c (database step 54) it has eleven qa_ accounts: qa_manager4 (Manager, Credit as home department and HRD; `manager4` in the same two files) is new, and the pack manager-scope (10-Testing-and-Release) reads it; after a new setup the credentials file is generated with the new account |
| Two SQL logins | bmms_tester (owner of BMMS_Quality) and bmms_site (the site copy's login), made by the setup; neither has a server role or access to another database. bmms_app must already be linked in BMMS_Quality with exactly the rights of the step 70 state: since step 70 (AR1) db_backupoperator, EXECUTE on schema dbo and DENY EXECUTE on the 26 procedures that no page calls (the object grant on spr_GetDashboardApprovals may stay); before it db_backupoperator, db_datareader, db_datawriter and EXECUTE on schema dbo. The setup gives bmms_site the same set and refuses anything wider (chapter 10) |
| Port 18573 | Must be free when a run starts (the runner refuses otherwise). Port 49673 was tried first and lies in the Windows range for outgoing connections |
| sqlcmd | Used by the runner and the setup scripts |
| Memory reading (step UN6b) | The preflight reads the available memory (Task Manager's "Available") with `Get-CimInstance` on the class Win32_PerfFormattedData_PerfOS_Memory, else `Get-Counter '\Memory\Available MBytes'`. Below 1500 MB it prints a warning and the run goes on; it is never a refusal. Keep at least 1500 MB available: with less, the browser can be stopped or SQL Server can make queries wait, and a run can end VOID or with pages that "could not be loaded" (Tests/README.md; 10-Testing-and-Release). No setup is needed |

Local folders that git does not hold (`.gitignore`): `Tests/_results/` (results of every run),
`Tests/_site/` (the site copy, rebuilt at every run), `Tests/_build/` (its build), `Tests/local/` (the
generated credentials and the baseline record, readable by the owner's Windows account only) and
`Tests/node_modules/`. The baseline backup BMMS_Quality_baseline.bak lies in the SQL Server backup
folder. Nothing in these folders is committed, and no password is written in a document.

The access-matrix pack changes only the site copy's `Tests/_site/XML/PageAccess.xml`, never
`BMMS/XML/PageAccess.xml` of the working tree: the standing proof takes one role away from one page
(since step SP3a), and the broken-policy proof (step SP3a) cuts the closing tag off the file; the runner
puts the working tree's file back in a finally block after each, and a run whose copy differs from it at
the end is VOID. The broken-policy proof hands over between the browser part and the runner through two
small files in the run's results folder (`broken-ready.txt`, `broken-go.txt`). Check 2b (step SP3a)
reads the page code (`BMMS/*.aspx.cs`) of the working tree as text. Details: 10-Testing-and-Release, "The
access-matrix pack".

## Getting the source

The repository has these branches and tags (git for-each-ref on the working copy):

- Local branches `main`, `modernization` and `wip-h1`; remote-tracking branches `origin/HEAD`,
  `origin/main`, `origin/modernization` and `origin/wip-h1`.
- Tags: one per step (for example `user-ud1a`, `workflow-wf2a`, `hk1`), and the tag
  `BMMS-Recovered-Baseline`.
- `modernization` and `origin/modernization` are at 3172059 (the tag `hk1`), the base of this chapter
  for step WF2c. `main`, `origin/main` and `origin/HEAD` are at 990b26d, the commit of the tag
  `BMMS-Recovered-Baseline`; `wip-h1` and `origin/wip-h1` are at ba361c3, the commit of the tag
  `header-popups-h1`.

Branch policy. The older architecture notes (Documentation/Architecture/BMMS-Current-State-Architecture.md)
say that `master` is the recovery baseline with no direct changes (emergency fixes only) and that
`modernization` is the branch for active development. The repository has no branch `master` today; the
branch at the recovery baseline is `main`. The current development work is committed on
`modernization`. [[CONFIRM: that the recovery-baseline branch (`main`, called `master` in the old notes) is protected and `modernization` is the development branch; the policy comes from the old notes, git shows only that the branches exist and that development commits are on modernization; confirm with the owner]]

Working rules that apply to the source (CLAUDE.md): one tag per step; at a release also the tag
vX.Y.Z (10-Testing-and-Release, "Tagging and version numbers"); commits are staged by explicit
path (`git add <path>`), never as a whole; the owner commits, tags and pushes, not the tools.
Left out of commits: BMMS/Files/AgendaText/, Database/BMMS-Check-SmallintParameters.sql,
bin and obj. Rebuilt binaries are never committed (since step AZ1 none is tracked).

Line endings (step GA1). Every Markdown file is stored with LF line endings and is always checked
out with LF: the file `.gitattributes` at the repository root holds the rule `*.md text eol=lf`.
So `core.autocrlf` (true by default in Git for Windows) no longer matters for the documents, and
Check-Documents.ps1 does not report "CR found" on a fresh clone. No other file type has a rule.
A working copy that was checked out with `core.autocrlf=true` before GA1 keeps its CRLF Markdown
files until they are checked out again. To do that, first make sure
`git status --short -- '*.md'` shows no Markdown change of your own, then run from the
repository root:

```powershell
git ls-files -- '*.md' | ForEach-Object { Remove-Item -LiteralPath $_ }
git checkout -- '*.md'
git ls-files --eol -- '*.md' | Select-String -NotMatch 'w/lf'
```

The last command prints nothing when every Markdown file has LF line endings.

Files that git does not hold and a new working copy therefore lacks (`.gitignore`):

- `BMMS/connectionStrings.config` (the connection string; see the next section) and, since step HK1,
  every other copy of it in BMMS/: `BMMS/connectionStrings*.config` (`.Local`, `.Azure`, " - Copy" and the
  `.Demo` (step DEMO1, below) and the `connectionStrings.Force-backup.config` of the switch script) and hand copies with another suffix
  (`BMMS/connectionStrings*.config.*`, for example `.old`, `.orig`, `.txt`). The two files that end in `.example`
  stay tracked;
- `BMMS/Properties/PublishProfiles/` (Visual Studio publish profiles, which can hold a server and a user name) and the
  working folder `Claude outputs/` (since step HK1);
- `App_Data/PageAccessLog.txt` and, since step LR1, the monthly files `App_Data/PageAccessLog-*.txt`, and the upload and output folders `BMMS/Files/MemberPhoto/`,
  `BMMS/Files/MemberResume/`, `BMMS/Files/PDF/`, `BMMS/Files/AgendaAttach/`,
  `BMMS/Files/SqlBackup/`, `BMMS/Files/Branding/` and the contents of `BMMS/Files/Temp/` (the
  folder itself is kept by a `.gitkeep` file, which the Send Mail page needs);
- the `Log/` folders and `*.bak` files;
- the build output: `bin/` and `obj/` of every project. A fresh clone has none of them; the build
  makes them.

A fresh clone builds as it is (step AZ1): every third-party DLL is tracked in `Lib\`
(`Lib\HtmlAgilityPack`, `Lib\iTextSharp`, `Lib\AjaxControlToolkit`) and referenced with a HintPath, so
Build or Rebuild Solution, Debug or Release, needs nothing restored by hand. The folder `BMMS\dll`
is not used any more, and no Office or Word installation is needed (01-Overview-and-Architecture).
After a pull that deletes DLLs from `BMMS\bin` (the pull of step AZ1 did), build before opening the
site: until the build copies the DLLs back from Lib, every page answers with the error page "BMMS -
Error" (Database/README.md, section Step AZ1).

## Connection settings (placeholders only)

BMMS/Web.config does not hold the connection string: it contains
`<connectionStrings configSource="connectionStrings.config"/>`, so ASP.NET reads the section from
the file `BMMS/connectionStrings.config` next to Web.config. That file is in `.gitignore`
(twice, in two spellings) and is never committed; since step HK1 every copy of it is ignored too
(see "Files that git does not hold" above). The data layer reads the connection named
`ConnectionString` (see 01-Overview-and-Architecture).

Since step HK1 a developer who works against two databases (the Local one and the Azure one)
keeps two source files and lets a script copy the one he needs over `connectionStrings.config`.
Since step DEMO1 there is a third, optional target, Demo, for the photo session of the user-manual
screenshots (below, "The demo database BMMS_Demo").

#### Making the two source files (once per machine)

Both examples are tracked; both copies are ignored by git. Make each copy in `BMMS/` and put the real
values in it (never into a document, a commit message or a tracked file):

| Source file | Copy it to | Put in |
|---|---|---|
| `BMMS/connectionStrings.config.example` | `BMMS/connectionStrings.Local.config` | the Local server, `<database>`, `<login>` and `<password>` (table below) |
| `BMMS/connectionStrings.Azure.config.example` | `BMMS/connectionStrings.Azure.config` | `<password>` of the Azure login (the example already names the Azure server on port 1433, the database BMMS_Test and the user bmms_app; change the server if yours differs) |

The Azure example sets `Encrypt=True`, `TrustServerCertificate=False` and `Connection Timeout=30`. On a
machine that uses one database only, copying `connectionStrings.config.example` to
`connectionStrings.config` by hand, as before, still works.

The example `connectionStrings.config.example` holds one `add` element named `ConnectionString`, with these parts:

| Part | Value in the example | What you put there |
|---|---|---|
| server | `.` (the local default instance) | `<server>` of your SQL Server |
| database | `BMMS` | `<database>`: BMMS_Test for development and tests (see below) |
| login | `bmms_app` | the SQL login of the application, `<login>` |
| password | `YOUR_PASSWORD` | `<password>`, kept only in your own `connectionStrings.config` |
| TrustServerCertificate | `True` | as the example has it |

Never put the real values into a document, a commit message or a tracked file. Test scripts run on
BMMS_Test only (CLAUDE.md); the database-name guard in the scripts is `BMMS%`, so the name of a
test copy must start with BMMS (see 03-Deployment-and-Installation for the scripts).
[[CONFIRM: which database name and login a developer's connectionStrings.config should use; the example shows BMMS and bmms_app, the house rules say tests run on BMMS_Test]]

#### Switching between Local and Azure (Tools/Switch-Db.ps1, step HK1)

`Tools/Switch-Db.ps1` runs on Windows PowerShell 5.1 and on PowerShell 7. It finds the BMMS folder from its own
location (`..\BMMS`), so it works from any current folder, and it makes no network call: the connection string is only
read, never opened. Windows blocks scripts by default, so every command is written in this form (found in the owner's
test; `<repo>` is the folder of the working copy):

```powershell
powershell -ExecutionPolicy Bypass -File <repo>\Tools\Switch-Db.ps1 -Show
powershell -ExecutionPolicy Bypass -File <repo>\Tools\Switch-Db.ps1 -Target Local
powershell -ExecutionPolicy Bypass -File <repo>\Tools\Switch-Db.ps1 -Target Azure
powershell -ExecutionPolicy Bypass -File <repo>\Tools\Switch-Db.ps1 -Target Azure -Force
powershell -ExecutionPolicy Bypass -File <repo>\Tools\Switch-Db.ps1 -Target Demo
```

| Command | What it does |
|---|---|
| `-Target Local`, `-Target Azure` or `-Target Demo` | Copies `BMMS\connectionStrings.<Target>.config` over `BMMS\connectionStrings.config`, then prints Target, Server and Database read from the copied file. It never prints the user name, the password or the whole connection string. When the current file already is that file it says so and copies nothing. After a copy a running site restarts by itself (the section is read from a file named in Web.config) and signed-in users must sign in again |
| `-Show` | Prints the current Target (Local, Azure, Demo or unknown), Server and Database, and changes nothing. It takes no `-Target` or `-Force` |
| `-Force` | Only with `-Target`. Needed only when the current `connectionStrings.config` matches none of the Local, Azure and Demo files (see the refusals). The script first saves the current file as `BMMS\connectionStrings.Force-backup.config` (an older backup is replaced; git ignores it), then copies |

The script refuses, prints "REFUSED" and "Nothing was changed." and ends with exit code 1, when:

- the source file `connectionStrings.Local.config`, `connectionStrings.Azure.config` or `connectionStrings.Demo.config` is
  missing (the message names the example to copy; for Demo it says to copy the Local file and change only the database to
  BMMS_Demo);
- the source file is not XML, or has no `ConnectionString` entry under `connectionStrings`;
- (step DEMO1) the source file names the server, or the database, twice under two names (for example `database` and
  `initial catalog`; the server synonyms are `server`, `data source`, `address`, `addr` and `network address`): SqlClient takes
  the last one, so the file is refused and what the script prints is what the site opens. This applies to every source file;
- (step DEMO1) with `-Target Demo`: the Demo file names a database other than BMMS_Demo, or a server other than the server of
  `connectionStrings.Local.config` (the two texts are compared as written, case ignored), or the Local file is missing or unreadable, so
  its server cannot be checked. `-Force` does not skip these checks;
- the current `connectionStrings.config` matches none of the Local, Azure and Demo files, so a copy could lose a hand edit.
  Save it first by copying it to `connectionStrings.Local.config` or `connectionStrings.Azure.config`, or run again with
  `-Force`; the backup `connectionStrings.Force-backup.config` then holds the replaced file. The backup is never used as a
  source file.

Called with no parameter, or with `-Show` together with `-Target` or `-Force`, it prints the usage line and ends with exit code 2.

```mermaid
flowchart TB
    L[connectionStrings.Local.config]
    A[connectionStrings.Azure.config]
    D[connectionStrings.Demo.config]
    S[Switch-Db.ps1]
    C[connectionStrings.config]
    B[connectionStrings.Force-backup.config]
    L -->|source| S
    A -->|source| S
    D -->|"source, checked against Local"| S
    S -->|copy| C
    S -->|"saved first, only with -Force"| B
```

| From | To | Data | Notes |
|---|---|---|---|
| connectionStrings.Local.config, connectionStrings.Azure.config, connectionStrings.Demo.config | Switch-Db.ps1 | The chosen file, read for its server and database | The files are made by hand (Local and Azure from the examples, Demo from the Local file) and are ignored by git. For Demo the database must be BMMS_Demo and the server that of the Local file |
| Switch-Db.ps1 | connectionStrings.config | A copy of the chosen file | Only when the current file is a known one, or with -Force |
| Switch-Db.ps1 | connectionStrings.Force-backup.config | The replaced file | Only with -Force on an unknown file |

Drawn from: Tools/Switch-Db.ps1, Database/README.md (sections Step HK1 and DEMO1).

##### Check after a switch

Both the Local and the Azure database are named BMMS_Test, so the name alone cannot tell them apart; the Demo database is
named BMMS_Demo, and `-Show` then says Target Demo. After a switch:

1. Run `-Show` and read the Server line (the Local server or the Azure server) and the Database line.
2. Sign in as Admin (or Controller): the footer shows "Database: [name]". It confirms the database name only; the Server
   line of `-Show` confirms which server it is (Database/README.md, Known items, O1).

##### After a database is restored

A restore of a database brings back the application user without its login. Link it again in that database:

```sql
ALTER USER bmms_app WITH LOGIN = bmms_app
```

The same statement is part of redeploying the Azure copy of BMMS_Test from a local copy: see
03-Deployment-and-Installation, "Redeploying the Azure copy from a local copy".

##### The demo database BMMS_Demo (step DEMO1)

BMMS_Demo is a database for one purpose: the screenshots of the user manuals (Documents/README.md, "Shot list (all
screenshots)"). It holds an invented company, Sample Industries Ltd., with invented departments, committees and eleven
people, so that no picture shows a real name, a test login or a test text. It is a tool, not an installed step: it has no
Fix, Rollback or Test script, no marker, and no row in `BMMS-Check-InstalledSteps.sql`, and it changes no product code.
The owner guide, with every command, is `Tools/Demo/README.md`; this section only says what it is.

- How it is built (guide, section 2). A COPY_ONLY backup of BMMS_Test is restored as BMMS_Demo (a COPY_ONLY backup changes
  nothing in BMMS_Test and leaves its backup chain alone); the application's reset procedure, `spr_sys_ResetDatabase`, is run
  in BMMS_Demo (it must end with Result 1; `ALTER USER bmms_app WITH LOGIN = bmms_app` comes first, as after every restore,
  see "After a database is restored"); then `Tools/Demo/BMMS-Demo-Data.sql` fills it. The backup file is a full copy of
  BMMS_Test with its real organisation details, so it is deleted after a good restore. A rebuild is the same three parts; the
  restore replaces the old BMMS_Demo and only that database.
- What the data script refuses. It runs only when `DB_NAME()` is exactly BMMS_Demo and the database is exactly as the reset
  left it, and it refuses a second run ("demo data is already present"). It runs in one transaction and any refusal rolls
  everything back. It sends no mail (the reset sets the mail server to localhost, port 25); the guide asks for a mail catcher
  on that port during the session.
- What is not real. The past meetings are run through the whole workflow on the build date and then dated back, so their
  items, approvals, alerts and audit rows carry the build date, and only the meeting dates and the due dates are the planned
  past dates. Dates such as "overdue" and "date passed" are relative to the build date: the guide says to take the pictures
  within 5 days of it, and that any retake after the four data-changing shots needs a rebuild.
- Sign-in. The demo accounts keep the application's default password and the first sign-in asks for a new one; the guide
  tells the owner to choose one demo password and keep it in a password manager. No password is written in any file. The
  logins and names are in the guide, section 4.
- How the site is pointed at it. `Tools/Switch-Db.ps1 -Target Demo` copies `BMMS\connectionStrings.Demo.config` over
  `BMMS\connectionStrings.config`; `-Target Local` points it back. The Demo file is made once by hand: copy
  `connectionStrings.Local.config` and change only `database=BMMS_Test` to `database=BMMS_Demo`. It holds a password, so it
  is never committed (the `.gitignore` line `/BMMS/connectionStrings*.config` of step HK1 covers it). The refusals are listed
  above.
- What it is never used for. Pictures are never taken on BMMS_Quality (the tester's baseline), BMMS_Test or the real BMMS,
  and BMMS_Demo is used for nothing else: the tester and the Test scripts of the steps do not use it (the tester uses
  BMMS_Quality only; Test scripts run on BMMS_Test only, CLAUDE.md). The BMMS_Test and BMMS_Quality figures were the same
  before and after the build of the step (Database/README.md, section DEMO1).

Open points on the tool (Low, Database/README.md, "Known items for later steps"): a Demo file with `AttachDbFilename` or
`Failover Partner` is not refused; the server texts are compared as written (case ignored), so "." and "(local)" count as different.

##### Visual Studio and the publish profile

On the Base Laptop Visual Studio adds a publish-profile line to `BMMS/BMMS.csproj`, which git tracks. Git cannot ignore one
line of a tracked file, so that line stays out of commits by practice (the owner leaves it out). The folder `BMMS/Properties/PublishProfiles/` itself is ignored.

## Building without touching bin and obj

The house rule (CLAUDE.md, step 2 of the development workflow) is: compile into a scratch folder,
with Build and not Rebuild, so that `bin` and `obj` of the repository stay untouched. This matters
because a rebuild changes the binaries in the working tree; rebuilt binaries must not go into
commits. (Since step AZ1 git tracks none, so a rebuild no longer shows in git status; the rule
stays, so the owner's own bin and obj are not disturbed.)

Method:

1. Compile the projects with the Roslyn compiler (csc), with the output folder set to a scratch
   folder outside the repository, `<scratch folder>`. The order follows the references: BMMSDAL,
   then BMMSBAL (references BMMSDAL, `HtmlAgilityPack`, `itextsharp`), then BMMS (references BMMSBAL, `AjaxControlToolkit`,
   `HtmlAgilityPack`, `itextsharp`). The sources and references are those of the three project
   files (01-Overview-and-Architecture).
2. The compile must end with 0 errors. Nothing is written under `bin` or `obj`.

```mermaid
flowchart TB
    S[Source in the repository]
    C[Roslyn compile]
    O[Scratch folder outside the repository]
    S -->|sources and references| C
    C -->|assemblies| O
```

| From | To | Data | Notes |
|---|---|---|---|
| Source | Roslyn compile | The `.cs` files and the references of the project files | `bin` and `obj` are not used |
| Roslyn compile | Scratch folder | Assemblies | Kept outside the repository; deleted when no longer needed |

Drawn from: CLAUDE.md (development workflow, step 2), the three project files.

The exact command line (the csc path, the switches, the reference list, the scratch folder) is not
in a tracked file. [[CONFIRM: the exact compile command line for the three projects; it is not in a tracked file, ask the owner for the script or command used for the build check]] The tracked
Database/README.md shows, for a small check program, a call of the .NET Framework 4 compiler of the
form `csc.exe /nologo /r:BMMSBAL.dll /r:System.Data.dll /r:System.Web.dll /out:<program>.exe <program>.cs`;
that is an example of the compiler's use, not the build command.

Visual Studio's own Build writes to `bin` and `obj` (the output paths above). To use Visual Studio
without changing tracked files, do not commit what it writes; stage source files by explicit path.

## Site precompile check

Step 2 of the development workflow also names a site precompile. It compiles the `.aspx`, `.ascx`
and master pages of the BMMS web application, as ASP.NET does on the first request, and so finds
errors in the page markup and in inline code that a compile of the `.cs` files does not. It is run
against the repository's BMMS folder and writes to a target folder outside the repository, in the
same way as the compile above: `<scratch folder>`, never `bin` or `obj`.

The tool and the command line are not in a tracked file. [[CONFIRM: the exact site precompile command (tool, source and target folders, switches); not in a tracked file, ask the owner]]
A precompile needs the application's `bin` folder with the compiled assemblies of the build, or a
copy of them. [[CONFIRM: how the precompile gets the assemblies when the compile goes to a scratch folder]]

## The development workflow

CLAUDE.md sets the workflow for every step. In short:

1. Plan first. The owner approves the plan before any code or file change. Every plan names the
   documents affected (by the update matrix in Documents/README.md) or says "documents affected:
   none". It lists its browser checks in two sets: "tester" (the packs the tester runs) and "owner
   by eye" (looks, print, Word, PDF layout).
2. Build, then the build checks: the compile into a scratch folder, the site precompile, an SQL
   parse, and the step's Test script on BMMS_Test.
3. Review: three read-only reviewer agents, run in parallel, each on the step's git diff and its new
   untracked files, each given the step's requirement and not the reasoning behind the code.
4. Fix the High and Medium findings, or list them as open with a reason. A Low that is only manual
   wording is fixed in the step; other Low findings go to the backlog ("Known items for later steps"
   in Database/README.md). After a fix, run the build checks again and re-run only the reviewer that
   raised the finding, on the changed lines.
5. Tester, after the fixes and before the owner's tests: the tester agent runs the step's packs
   (always at least access-matrix), waived for a documents-only step unless the owner asks. A
   documents-only step changes only files under Documents/ (not Documents/_build/), CLAUDE.md, the
   "Known items for later steps" of Database/README.md, and the description and body text of
   .claude/agents/*.md; any other file (BMMS/, Database/ otherwise, Tests/, Documents/_build/,
   .claude/hooks/, an agent's hooks, tools or model) means the tester runs. A step with a
   new database script first brings the tester's baseline up to date with
   Tests/_runner/Update-Baseline.ps1, on the owner's approval of the build.
   A failed check goes to the owner as it is, with the main session's reading of it; the tester
   never writes or changes a test, a pack or an expected result, and nothing is changed to make a
   run pass without the owner's word. A REFUSED, VOID or RUNNER FAILED result is reported, and the
   tester is run again once the cause is removed (10-Testing-and-Release, "The tester").
6. Report to the owner in six parts: the build checks and results, the files changed, the three
   reviewer records, what was fixed and what is open, test steps for the owner (the "owner by eye"
   set), and the tester record verbatim (for a waived tester: "Tester waived: documents-only step"
   and the git status --short list that shows it).
7. Documentation stage, after the owner's tests pass and before the commit: the main session writes
   the small and mechanical document changes itself (picture links, shot-list rows, register
   entries, CHANGELOG, Known items, reviewer fixes, wording corrections); the doc-writer agent is
   used only for large new prose (a new manual or chapter), given an exact list. git status
   --short --ignored is compared before and after the stage; the two check scripts run; the
   documents go in the same commit as the step.
8. Nobody but the owner commits, tags or pushes.

```mermaid
flowchart TB
    A[Plan approved by owner]
    B[Build and build checks]
    C[Three reviews]
    D[Fix or list open]
    T[Tester]
    E[Owner tests]
    F[Documentation stage]
    G[Owner commits and tags]
    A --> B
    B --> C
    C --> D
    D --> T
    T --> E
    E --> F
    F --> G
```

| From | To | Data | Notes |
|---|---|---|---|
| Plan approved by owner | Build and build checks | The approved plan | Names the documents affected |
| Build and build checks | Three reviews | The step's git diff and new files | Reviewers get the requirement, not the reasoning |
| Three reviews | Fix or list open | Findings | High and Medium fixed or listed open; Low to the backlog |
| Fix or list open | Tester | The step's packs; a new database script first updates the baseline | The tester agent runs the packs; a failure goes to the owner as it is |
| Tester | Owner tests | The report in six parts, the tester record verbatim | Build checks run again after a fix |
| Owner tests | Documentation stage | The test result | The main session writes small changes; for large new prose the doc-writer gets an exact list, the requirement, the diff and the test result |
| Documentation stage | Owner commits and tags | Code and documents | One commit and one tag per step; at a release also the tag vX.Y.Z |

Drawn from: CLAUDE.md (development workflow, steps 1 to 9).

### The build checks

| Check | What it is | Where it is described |
|---|---|---|
| Compile | Build (not Rebuild) into a scratch folder; `bin` and `obj` untouched; 0 errors | "Building without touching bin and obj" |
| Site precompile | Compile of the pages | "Site precompile check" |
| SQL parse | Each new or changed script is parsed, not run, with `sqlcmd` and `SET NOEXEC ON` (the batches are compiled by the server and nothing executes). The exact command is not in a tracked file | below |
| Test script | The step's Test script, run on BMMS_Test only | 10-Testing-and-Release |

The SQL parse: connect to `<server>` with `sqlcmd -I` (quoted identifiers ON, as in
Database/README.md), run `SET NOEXEC ON;` first and then the script, and read the errors the
server reports. [[CONFIRM: the exact sqlcmd command line and how the script is fed to it for the NOEXEC parse; not in a tracked file, ask the owner]]

### SQL house rules for scripts

From CLAUDE.md:

- Test scripts run on BMMS_Test only.
- Numbered database steps have a Fix, a Rollback and a Test script, a marker in the procedure text
  and a row in `BMMS-Check-InstalledSteps.sql`.
- Compatibility level 100: no `THROW`, `TRY_CONVERT`, `IIF`, `CONCAT`, `FORMAT` or `OFFSET`.
- Database-name guard `BMMS%` (the scripts check the database name against it; the checking code is
  described in 03-Deployment-and-Installation).
- Plain ASCII; LF line endings in `.sql` files.
- One README section per step (Database/README.md).

### The agents

The agents are Claude Code subagents defined in `.claude/agents/`:

| Agent | Purpose (its description line) |
|---|---|
| security-reviewer | Read-only security review of one step: SQL and procedures, input and output handling, roles and acting-user rules, mail headers, secrets, uploads, audit rows, races and rollback. Never edits files |
| ux-reviewer | Read-only usability review of one step: steps per role, the owner's terms, messages about what was and was not saved, validation, confirmations, read-only states, keyboard use, edge cases, mail failure after a save. Never edits files |
| ui-reviewer | Read-only visual review of one step: use of bmms-workbench.css and existing page patterns, clipping and overflow at laptop widths, column alignment, colour and contrast, icons with text or tooltip, Chrome and Edge at 100 percent. Never edits files |
| tester | Runs the tester's packs (Tests/_runner/Run-Tests.ps1) and returns a fixed record; tools Read and Bash, confined by .claude/hooks/tester-guard.ps1; writes nothing and changes no test (10-Testing-and-Release) |
| doc-writer | Writes large new prose in Documents/ for one step (a new manual or chapter), from an exact list given by the main session (small and mechanical changes are made by the main session itself), after the owner's tests pass and before the commit, and returns a record of the documents changed, the statements it could not verify and a shot list. Writes only inside Documents/ |
| doc-auditor | Audits the documents in Documents/ against the documents standard, the code, the Database scripts and a read-only catalog of BMMS_Test, and writes one run folder of four files under Documents/Audit/. Runs at each release candidate and on the owner's request; not part of the per-step gate. Model sonnet; tools Read, Grep, Glob, Write and Bash (Bash only for read-only git). Guard: .claude/hooks/doc-auditor-guard.ps1 ("The doc-auditor and its guard", below) |

The doc-writer has a guard hook (`.claude/hooks/doc-writer-guard.ps1`, declared in the agent's
frontmatter, so it runs only while doc-writer runs). It blocks:

- any Write or Edit outside the Documents/ folder, and inside Documents/Export/ and
  Documents/_build/;
- any Bash command that is not one read-only git command (log, diff, show, status, ls-files,
  blame, describe, for-each-ref, rev-parse), and any such command with characters other than
  letters, digits, spaces and `. _ / : = @ % ^ ~ , + -`, or with an option such as `--output`,
  `--ext-diff`, `--textconv`, `--exec`, `--no-index` or `-O`;
- anything it cannot read or understand (it fails closed; the hook command ends with
  `|| exit 2`).

It is a second layer. The main session also compares `git status --short --ignored` before and
after the documentation stage (whoever writes); only files inside Documents/ may change.

### The doc-auditor and its guard

The doc-auditor (`.claude/agents/doc-auditor.md`, model sonnet, tools Read, Grep, Glob, Write and
Bash) reads and never changes a document, the code or the database. Its method, the run folder and
the table of runs are in Documents/Audit/README.md; when it runs is in 10-Testing-and-Release
("Documentation audit (step DA1)"). Its guard hook (`.claude/hooks/doc-auditor-guard.ps1`, declared
in the agent's frontmatter, so it runs only while doc-auditor runs; the hook command ends with
`|| exit 2`) has these rules:

- Write: only the four files Audit-Summary.md, Coverage-Matrix.md, Gap-Register.md and
  Drift-Register.md of the folder `Documents/Audit/DA-<yyyymmdd>-<short SHA of HEAD>/`. Documents/Audit/README.md, an
  earlier run folder, Documents/Standards/ and every other file are refused.
- No Edit, MultiEdit or NotebookEdit: each file is written whole.
- Bash: one read-only git command only (as for the doc-writer's guard).
- Read: `connectionStrings.config` and any file under a `Log\` or `App_Data\` folder are refused.
- Grep: the glob must be one pattern ending in an allowed file extension (.cs .aspx .ascx .master
  .asax .sql .md .js .css .xml .xsl .ps1 .psm1 .json .csproj .sln .resx .html .htm) or one
  trailing list of them.
- Any other tool is blocked, and so is anything the hook cannot read or understand (it fails
  closed).

The guard does not compare the date in the run-folder name with today's date; the owner accepted
that (CHANGELOG, DA1). The doc-writer's guard has no read rule. The main session also compares
`git status --short --ignored` before and after a run.

### The audit catalog

`Documents/_build/Export-Catalog.ps1` writes the read-only catalog of a database that the
doc-auditor reads. It runs only SELECT statements; `-Server` and `-Database` are mandatory (there
is no default). It writes `%LOCALAPPDATA%\BMMS-Audit\catalog-<yyyymmdd>-<short SHA>\`, a folder
outside the repository (the script refuses an output folder inside the working tree, so the
catalog never shows in git status). A fingerprint of the database is taken before and after the
export and the script fails if they differ (no schema change during the export). The catalog holds
procedure texts as installed, so keep it on this machine. The command line is in
Documents/Audit/README.md ("How to run an audit").

### Documentation checks

After the documents are written (by the main session or the doc-writer), run from the repository root in PowerShell 7:

- `pwsh -File Documents/_build/Check-Documents.ps1`
- `pwsh -File Documents/_build/Check-UserManuals.ps1`

What they check, and the export, are in Documents/README.md ("Checks and export"). The export
refuses a document with an inline `[[CONFIRM: ...]]` or a non-empty "To confirm" field.

# Deployment and Installation

- Title: Deployment and Installation
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX12 (the Export to Word sentence); SX9 (database step 73: the Test-script count; "Run order" and "Rolling back a step": the rows of step 73 and the Azure order; the refusal table (41 and 54 while 73 is installed); "Checking installed steps": 69 rows; the re-run line of step 73); SX8 (database step 72: the Test-script count; "Run order" and "Rolling back a step": the rows of step 72; "Checking installed steps": 68 rows; the re-run line of step 72; the BackupFolder sentence: the System Settings setting comes first); SX7 (database step 71: the Test-script count; "Run order" and "Rolling back a step": the rows of step 71; "Checking installed steps": 67 rows; the re-run line of step 71); SX6 (documents only: the Test-script guard counts; "Run order": the intro, the rows of steps 66 to 68 and point 4 of the out-of-order installs; "Rolling back a step": the rows of steps 66 to 68); SX5 (code only: the Test-script guard paragraph (exact BMMS_Test); the BackupFolder sentence of the Web.config step: full path, refused inside the site); AR1 (database step 70: "Server prerequisites" (the rights of the application login, the Reset Database line corrected); "Checking installed steps" (how step 70 is detected, its row count); its rows in "Run order" and "Rolling back a step", its re-run line; the new section "Installing step 70 on a test database" (BMMS_Test, the Base Laptop, Azure, a client's fresh install); "Redeploying the Azure copy from a local copy" (Fix 70 and the SP3a Change after each redeploy); the change record); PS1 (database step 69: its rows in "Run order" and "Rolling back a step", its re-run line, the install order with the build; the change record); SP3b2 (database step 65: the rows of step 65 in "Run order" and "Rolling back a step", its re-run line, and the install order: the database first, then the build); SP3b1 (code only, no database step: "Server prerequisites" (the session module for static files and the `<location path="Files">` section); "Folders the application writes to" (the files under Files only for a signed-in session, the Send Mail file types); "Upgrading an existing installation" point 5 (the Web.config lines of SP3b1)); SP3a (code only, no database step: PageAccess.xml must be present with mode="Enforce" ("Web application install", the App_Data row, "Upgrading an existing installation" point 5); the part "The rights of bmms_app on Azure (step SP3a)" under "Redeploying the Azure copy from a local copy"); SP2 (step 64: its run order row, its Rollback row, the re-run line, the Check script row count; the backup folder; the Release publish (no .pdb, no connectionStrings.config, debug off, customErrors); open item O2 closed); SP1 (step 63: its run order row, its Rollback row, the re-run line, the Check script row count); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; step 62: its run order row, its Rollback row, the re-run line, the Check script row count; history kept); RD1 (step 61: its run order row, the re-run chain, its Rollback row, the Check script row count, the new section "Installing step 61 on a test database"); LR1 (step 60: its run order row, its Rollback row, the new section "Installing step 60 on a test database", the Check script row count, the two log rows of "Folders the application writes to"); WF2f (documents only: the counts of "What is installed" and "Checking installed steps" re-baselined to the catalog export of 2026-11-29 at step 59; "Safe way to install any step" point 5, "Web application install" (how the build reaches the server), "Rolling back a step" (the way back for steps 1 to 31 and D1, step 32 reserved); the stub notes for Data-Flow 04-Workflows/06 removed; the To confirm list); UD1d (step 59: the run order row, the re-run chain, the Check script row count, the Rollback table row and order, and the new section "Installing step 59 on a test database"); FU3 (step 58: the run order, the re-run rule, the Check script row count, the Rollback table and the section "Installing step 58 on a test database"); WF2c (documentation part 1, no code or database change: "What is installed" counts, the run-order table rows 47 to 57, the rows of "Checking installed steps", the section "Rolling back a step" for steps 33 to 57, the section "Redeploying the Azure copy from a local copy" with "Azure SQL firewall", and the Outdated rows of the audit DA-20261119-5f8c4fe); HK1 (no database step: "Web application install" point 3, the connection string on Azure App Service); AZ2 (step 57: the run order, the re-run rule and the section "Installing step 57 on a test database", with the Azure redeploy); AZ1 (no database step: the server prerequisites, "Web application install" point 0 and point 4); GM1a (step 56: the run order, the re-run rule and the section "Installing step 56 on a test database"); IU1 (step 55: the run order, the re-run rule and the section "Installing step 55 on a test database"); UD1c (step 54: the run order, the re-run rule and the section "Installing step 54 on a test database"); UD1b (step 53: the run order, the re-run rule and the section "Installing step 53 on a test database"); MR1 (step 52: the run order, the re-run rule and the section "Installing step 52 on a test database"); RA1d (step 51: the run order and the section "Installing step 51 on a test database"); UN6e (step 50: the run order and the section "Installing step 50 on a test database"); FU2b (step 49: the run order and the section "Installing step 49 on a test database"); FU2a (step 48: the run order and the section "Installing step 48 on a test database"); FU1 (step 47: the run order, rollback and the section "Installing step 47 on a test database"); UN6d (step 46: the run order, rollback and the section "Installing step 46 on a test database"); UN6c2b (step 45: the run order, rollback and the section "Installing step 45 on a test database"); UN6c2a (step 44: the run order, rollback and the section "Installing step 44 on a test database"); UN6c1 (step 43: the run order, rollback and the section "Installing step 43 on a test database"); UN6b (step 42: the run order, rollback and the section "Installing step 42 on a test database"); WF3a2 (section "The tester's baseline after a new database step"); the rest RA1b (step 41)
- Commit: 7748cbc
- Last updated by: SX12, based on 7748cbc (one sentence); SX9, based on af57f45 (two table rows, two refusal rows, one list paragraph, three sentences, one change record); SX8, based on 304cf8b (two table rows, one list paragraph, four sentences, one change record); SX7, based on 264c608 (two table rows, one list paragraph, four sentences, one change record); SX6, based on 25bfb66 (one paragraph, six table rows, two list paragraphs); SX5, based on 6d3f579 (one paragraph, one sentence); AR1, based on 4cad2bd (the parts named under Applies to); PS1, based on c3a45bb (the parts named under Applies to); SP3b2, based on 5dd7f0e (the parts named under Applies to); SP3b1, based on 9c05a7a (the parts named under Applies to); SP3a, based on 7a0999a (the parts named under Applies to); SP2, based on a18336e (the parts named under Applies to); SP1, based on 86bdaf8 (the step 63 rows and lines); RN1, based on 59d93af (the role name and code); RD1, based on 4b97448 (the parts named under Applies to); LR1, based on 32a068b (the parts named under Applies to); WF2f, based on 3cd5e12; UD1d, based on 871901c; FU3, based on ae9fbb8; WF2c, based on 3172059; HK1, based on b3f4407 (point 3 of "Web application install"); AZ2, based on 1b5ec0a
- Status: Draft
- Verified against: for SX12: the step's diff (git diff of 7748cbc against the working tree) with the new BMMSBAL/ReportHeader.cs, and Database/README.md section Step SX12; for SX9: the headers and guards of Database/BMMS-Fix-ReportSort-Step73.sql and BMMS-Rollback-ReportSort-Step73.sql, the step 73 guards added to the Fix and Rollback scripts of steps 41 and 54, BMMS-Check-InstalledSteps.sql (the step 73 rows), the guard lines of the 68 Database/BMMS-Test-*.sql (grep), Database/README.md (Run order, section Step SX9); for SX8: the headers and guards of Database/BMMS-Fix-MasterOrder-Step72.sql and BMMS-Rollback-MasterOrder-Step72.sql, BMMS-Set-BackupFolder.sql (header), BMMS-Check-InstalledSteps.sql (the step 72 rows), the guard lines of the 67 Database/BMMS-Test-*.sql (grep), Database/README.md (Run order, section Step SX8); for SX7: the headers and guards of Database/BMMS-Fix-ProcedureFixes-Step71.sql and BMMS-Rollback-ProcedureFixes-Step71.sql, BMMS-Check-InstalledSteps.sql (the step 71 comment, rows and Partly hint), the guard lines of the 66 Database/BMMS-Test-*.sql (grep), Database/README.md (Run order, section Step SX7); for SX6: the guard lines of the 65 Database/BMMS-Test-*.sql (grep), the headers and guards of the Fix and Rollback scripts of steps 66 to 68, BMMS-Check-InstalledSteps.sql (the step comments and the Partly hints of steps 59 to 69), Database/README.md (Run order, the sections of steps 59 to 70); for SX5: git diff against 6d3f579 of Database/BMMS-Test-*.sql (the guard lines), BMMSBAL/Sql_Backup_Mgr.cs, BMMS/Master/BackupDatabase.aspx.cs and BMMS/Global.asax.cs; for AR1: Database/BMMS-Fix-AppRights-Step70.sql and BMMS-Rollback-AppRights-Step70.sql (headers, guards, messages), BMMS-Test-AppRights-Step70.sql and BMMS-Test-ResetAsApp-Step70.sql (headers), BMMS-Check-InstalledSteps.sql (the step 70 rows), Database/README.md (section Step AR1: decisions, "What to run where", re-run rule, results, the owner's tests of 2026-12-11 on BMMS_Test); for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (header: order, guards, re-run rule), BMMS-Rollback-ProcedureSweep-Step69.sql (header), Database/README.md (section Step PS1: re-run rule, "What to run where"); for SP3b2: Database/BMMS-Fix-ActingUser-Step65.sql (header: order, guards, re-run list), BMMS-Rollback-ActingUser-Step65.sql (header), Database/README.md (section Step SP3b2, install rule and "What to run where");
  for SP3a: git diff against 7a0999a of BMMS/PageAccessModule.cs (fail closed, the fixed public list) and BMMS/XML/PageAccess.xml (header comment), the headers and guards of Database/BMMS-Azure-AppUserRights-Report.sql, -Change.sql and -Rollback.sql, the SP3a build report (proof 3: missing, malformed, locked file, no mode and LogOnly all fail closed) as given; for SP2: Database/README.md (section Step SP2: install order, publish, proofs P3 and P5), the headers of BMMS-Fix-SmtpTls-Step64.sql and BMMS-Rollback-SmtpTls-Step64.sql, BMMS-Check-InstalledSteps.sql (the step 64 rows), BMMS/Web.config (BackupFolder), BMMS/Web.Release.config and BMMS/BMMS.csproj (diff);
  for SP1: Database/README.md (section Step SP1: install rule, what to run where), the headers of BMMS-Fix-SignIn-Step63.sql and BMMS-Rollback-SignIn-Step63.sql, BMMS-Check-InstalledSteps.sql (the step 63 rows); for RD1: Database/BMMS-Fix-DefaultLogins-Step61.sql, BMMS-Rollback-DefaultLogins-Step61.sql and BMMS-Test-DefaultLogins-Step61.sql (headers, guards, messages), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step RD1, run order and re-run note), Tests/_runner/Setup-Quality.ps1 (run on 2026-12-03), the build checks of 2026-12-03 on BMMS_Test (Fix, Test 61: 26 of 26, Check: 57 rows, step 61 Installed; Rollback: SHA-1 matched, step 61 Missing, a second run refused) and the owner's tests of 2026-12-04 on a throw-away copy; for LR1: Database/BMMS-Fix-LogRetention-Step60.sql, BMMS-Rollback-LogRetention-Step60.sql and BMMS-Test-LogRetention-Step60.sql (headers and guards), BMMS-Check-InstalledSteps.sql (diff), Tests/_runner/Update-Baseline.ps1 (run on 2026-12-03), the build checks of 2026-12-03 on BMMS_Test (Fix, Test 60: 19 of 19, Check: 56 rows, step 60 Installed; Rollback: Partly 1 of 2, a second run refused); for WF2f: the owner's answers (the build route, the way back for steps 1 to 31 and D1, the browser check at a site), the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12 (catalog.txt for the counts, installed-steps.txt for the 55 rows of the Check script, all Installed; kept outside the repository), BMMS/BMMS.csproj (connectionStrings.config listed as Content), git ls-files Database and the file list of Database/ (27 Rollback scripts, Step33 to Step59; none for Step32, D1 has a Fix and a Test script only), Database/README.md (step 32 reserved); for UD1d (step 59): Database/BMMS-Fix-ManagerNewItem-Step59.sql (header, guards, spr_GetManagerItemCreationMailId and the clean-up read), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UD1d, "What to run where", Results), the owner's test result as given; the Rollback and Test scripts of step 59 were not read line by line (their description is taken from Database/README.md); for FU3 (step 58): Database/BMMS-Fix-ConfirmedDecision-Step58.sql (header and guards, spr_UpdateMinutes and spr_GetConfirmedFollowupMinutes read), BMMS-Check-InstalledSteps.sql (diff), BMMS-Test-FollowupFinal-Step47.sql (diff), Database/README.md (section Step FU3, "What to run where", Results), the owner's test result as given; the Rollback and Test scripts of step 58 were not read line by line (their description is taken from Database/README.md); for WF2c: the catalog export of BMMS_Test of 2026-11-28 at 3172059 (catalog.txt for the counts, installed-steps.txt for the Check script rows; kept outside the repository), git ls-files Database (the 25 Rollback scripts of steps 33 to 57), the guards and closing messages of the Rollback scripts of steps 33, 36, 37, 39, 43 to 57 (RAISERROR and PRINT lines; the scripts were not read line by line), the guard blocks (the conditions of the IF lines before the first change, and the closing messages) of the Rollback scripts of steps 34, 35, 38, 40, 41, 42, 48, 49, 50, 51, 55 and 56 (read in WF2c, run 4; the bodies that restore the texts were not read), the header comments of the Fix scripts of steps 54, 55 and 56, Database/README.md (section "Run order", Step AZ2 with "What to run where" point 4 and Known items, Step HK1 with the relink line), the audit DA-20261119-5f8c4fe (Drift-Register.md, Gap-Register.md DA-G-041), Chapter 02 "Switching between Local and Azure", the owner's statement of 2026-11-28 (WF2c request) for the Azure redeploy steps and the firewall rule (no repository file holds them); WF2c Low fixes: the owner's statement of 2026-11-28 for the rename and drop commands and the removal of a client IP rule (no repository file holds them); for HK1: Database/README.md (section Step HK1 and Known items O1 and O2), Tools/Switch-Db.ps1 (read in full), the owner's statement of 2026-11-28 that the connection string is set on the App Service as given; BMMS.csproj was not read for this step (the Content entry is taken from Known item O2); for AZ2 (step 57): Database/BMMS-Fix-DatabaseLocal-Step57.sql (guards, closing count and messages), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step AZ2: owner decisions, "What to run where", the re-run line), the Test and tester results as given; the Rollback and Test scripts of step 57 were read only at their header lines and guards; for AZ1: git diff HEAD (BMMS/Web.config, BMMS/BMMS.csproj, BMMSBAL/BMMSBAL.csproj), Database/README.md (section Step AZ1: the IIS Express check of the .woff2 entry, the build checks), the build and owner results as given; for GM1a (step 56): Database/BMMS-Fix-GovernanceLog-Step56.sql (the table, the setting, the object list), the guards added to the Fix and Rollback scripts of steps 47 and 54 (diff), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step GM1a, "What to run where"), the Test results as given; the Rollback and Test scripts of step 56 were not read line by line; for IU1 (step 55): Database/BMMS-Fix-InactiveUsers-Step55.sql (the object list, the guards and the three new objects), the guards added to the Fix scripts of steps 23 and 53 and the Rollback of step 53 (diff), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step IU1, "What to run where"), the Test results as given; the Rollback and Test scripts of step 55 were not read line by line; for UD1c (step 54): Database/BMMS-Fix-ManagerScope-Step54.sql (the object list and guards as described in Database/README.md; the Fix, Rollback and Test scripts of step 54 not read line by line), the guards added to the Fix and Rollback scripts of steps 33 and 53 (diff, read), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UD1c, "What to run where"), the Test results as given; for UD1b (step 53): Database/BMMS-Fix-DepartmentApprovers-Step53.sql (header, guards and closing messages), the guards added to the Fix and Rollback scripts of earlier steps (diff), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UD1b), the Test result as given; the Rollback and Test scripts of step 53 were not read line by line; for MR1 (step 52): Database/README.md (section Step MR1: "What to run where", the re-run rule, the repair of BMMS_Test, Known items), the Fix scripts of steps 39 and 44 (diff: the guards), BMMS-Check-InstalledSteps.sql (diff); the three step 52 scripts were not read line by line; for RA1d (step 51): Database/BMMS-Fix-SessionCheck-Step51.sql (header and guards), Database/README.md (section Step RA1d, "What to run where"), BMMS-Check-InstalledSteps.sql (diff), the Test results as given; for UN6e (step 50): Database/BMMS-Fix-Indexes-Step50.sql (header), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6e, "What to run where"), the Test results as given; the Rollback and Test scripts of step 50 were not read line by line; for FU2b (step 49): Database/BMMS-Fix-FollowupReports-Step49.sql (header and guards, read), Database/BMMS-Rollback-FollowupFinal-Step47.sql (diff: the guard), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step FU2b, "What to run where", the re-run lines); the Rollback script of step 49 and the Test script were not read line by line;
  for FU2a (step 48): Database/README.md (section Step FU2a, "What to run where"), BMMS-Check-InstalledSteps.sql (diff), the Rollback scripts of steps 43 and 45 (diff); the Fix, Rollback and Test scripts of step 48 were not read line by line (only the Reason lines of the Fix script);
  for FU1 (step 47): Database/README.md (section Step FU1, "What to run where"), BMMS-Check-InstalledSteps.sql (diff), Tests/README.md (diff); the Fix, Rollback and Test scripts of step 47 were not read line by line;
  for UN6d (step 46): Database/BMMS-Fix-FollowupSave-Step46.sql and BMMS-Rollback-FollowupSave-Step46.sql (read in full), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6d, "What to run where"), the Test script result (56 of 56) and the tester runs of 2026-11-15 as given;
  for UN6c2b (step 45): Database/BMMS-Fix-DashboardSummary-Step45.sql (guards, messages), BMMS-Rollback-DashboardSummary-Step45.sql (guards, messages), BMMS-Rollback-AgendaWaitingFor-Step44.sql (diff), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6c2b, "What to run where"), the owner's test result and the tester run of 2026-11-15 as given;
  for UN6c2a (step 44): Database/BMMS-Fix-AgendaWaitingFor-Step44.sql (guards, messages, read in full), BMMS-Rollback-AgendaWaitingFor-Step44.sql (guards, messages),
  BMMS-Test-AgendaWaitingFor-Step44.sql (header, the comparison cases), BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6c2a, "What to run where"), the owner's test result and the tester run of 2026-11-14 as given;
  for UN6c1 (step 43): Database/BMMS-Fix-DashboardAlerts-Step43.sql (guards, messages),
  BMMS-Rollback-DashboardAlerts-Step43.sql (guards, messages), BMMS-Test-DashboardAlerts-Step43.sql (header),
  BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6c1, "What to run where"), the owner's
  test result as given (128 numbered checks passed); for UN6b (step 42): Database/BMMS-Fix-DashboardMeetings-Step42.sql (header, guards, messages),
  BMMS-Rollback-DashboardMeetings-Step42.sql (guards, messages), BMMS-Test-DashboardMeetings-Step42.sql (header, guards),
  BMMS-Check-InstalledSteps.sql (diff), Database/README.md (section Step UN6b, "What to run where"), the owner's
  test result as given (71 of 71); for WF3a2: CLAUDE.md (step 5), Tests/_runner/Update-Baseline.ps1 (diff),
  Database/README.md (section Step WF3a2); and for the rest: Database/README.md ("Always test on a copy first", "Run order" with its
  re-run notes, "Test and check scripts", the "what to run where" parts of steps 13, 15, 29, 30
  and UD1a (step 39)), the header comments and guard code of the Database/ Fix, Rollback, Add,
  Check and Test scripts (all names listed by git; BMMS-Check-SmallintParameters.sql left out),
  Database/BMMS-Fix-UserHistory-Step39.sql, BMMS-Rollback-UserHistory-Step39.sql and
  BMMS-Test-UserHistory-Step39.sql in full, Database/BMMS-Check-InstalledSteps.sql,
  BMMS/Web.config, BMMS/connectionStrings.config.example, BMMS/BMMS.csproj (Fonts content),
  BMMS/Properties/AssemblyInfo.cs, BMMSBAL/Utilities.cs (WriteErrorLog), BMMSBAL/Sql_Backup_Mgr.cs,
  BMMSBAL/OrganisationDetails.cs, BMMSBAL/PdfFonts.cs, BMMS/PageAccessModule.cs,
  BMMS/Master/BackupDatabase.aspx.cs, BMMS/Master/Agenda.aspx.cs, BMMS/Master/Member.aspx.cs,
  BMMS/Report/SendMail.aspx.cs (folders written), git ls-files (BMMS/Files, BMMS/Fonts), 07-database.txt
  of the BMMS_Test catalog export of 2026-11-09 (kept outside the repository), Chapters 01 and 02
  of this manual, Documents/Data-Flow/04-Workflows/06-Release-and-Install.md (written in WF2e4);
  the CREATE OR ALTER lines of BMMS-Fix-UserHistory-Step39.sql, git ls-files BMMS/dll, the
  HintPaths of BMMSBAL/BMMSBAL.csproj; for step 40 (RA1a): Database/BMMS-Fix-RoleAccess-Step40.sql
  (header, guards, messages), BMMS-Rollback-RoleAccess-Step40.sql (guards, messages),
  BMMS-Test-RoleAccess-Step40.sql (header), BMMS-Check-InstalledSteps.sql (the step 40 rows),
  Database/README.md (step RA1a: order, test result); for step 41 (RA1b):
  Database/BMMS-Fix-ReportAccess-Step41.sql (header, guards, messages), BMMS-Rollback-ReportAccess-Step41.sql
  (guards, messages), BMMS-Test-ReportAccess-Step41.sql (header), BMMS-Check-InstalledSteps.sql (diff),
  Database/README.md (step RA1b section and run order line 41)
- To confirm: that the .woff2 fonts answer 200 on Azure App Service (the publish check is deferred until after step AZ2); the IIS settings (site, application pool, .NET version, identity, bindings, folder
  permissions); the server prerequisites beyond what the project files show; what is installed on
  BMMS (step state, build, runtime Web.config, SMTP settings); the minimum SQL Server version; the
  exact sqlcmd command line and login option; whether the SQL Server service can write to the
  backup folder under the site; the Check script's result after the
  step 39 rollback (its two headers disagree); that the live connection string does not use the sa
  login; the permission the application login needs for Backup Database; the step 42 Test script was read in
  part (header and part 1), not in full (its count, 71 numbered checks, is confirmed by the owner's full run)

This chapter covers installing BMMS: the database scripts, the web application and the order of
both. The projects and layers are in 01-Overview-and-Architecture, the development tools, the
connection settings of a development machine and the SQL house rules are in
02-Development-Environment; they are not repeated here. What the scripts and Test scripts prove is
in 10-Testing-and-Release; the install and release workflow as lanes is in
Data-Flow/04-Workflows/06-Release-and-Install.md (written in WF2e4).

## What is installed

BMMS has two parts that are installed separately and in a fixed relation to each other.

| Part | What it is | Where the repository holds it |
|---|---|---|
| Web application | The ASP.NET Web Forms site (BMMS project) with its two class libraries compiled in, its XML settings, fonts and folders | `BMMS/` (site), `BMMSBAL/`, `BMMSDAL/` |
| Database | One SQL Server database. The live one is called `BMMS`; test copies are called `BMMS_Test` (the copy the tests run on), `BMMS_bak1` and `BMMS_Quality` in Database/README.md | `Database/*.sql` and `Database/README.md` |

The web application reads the database through the connection named `ConnectionString` in
`BMMS/connectionStrings.config`, a file that is not in git (see 02-Development-Environment). The
application also sends mail through an SMTP server named in the database table of mail settings
(SMTP Configuration page); chapter 07 describes mail.

What the BMMS_Test catalog export of 2026-11-29 (made at 3cd5e12, kept outside the repository) shows
for that copy, for orientation: compatibility level 100 and every numbered step Installed (step 59, all
55 rows of the Check script), with 35 user tables, 11 views, 203 stored procedures, 27 inline
table-valued functions and 5 scalar functions, 63 foreign keys, 34 primary keys, 1 unique constraint,
16 check constraints and 26 default constraints. (The collation of BMMS_Test,
SQL_Latin1_General_CP1_CI_AS, is stated in Database/README.md, step AZ2; the catalog does not hold it.) The installed `BMMS` may differ from BMMS_Test;
BMMS-Check-InstalledSteps.sql (below) is the way to see the real state of any database.

BMMS_Test also exists as a copy on Azure SQL Database (server `bmmstest.database.windows.net`, user
`bmms_app`; Chapter 02, "Connection settings"). That copy is replaced from a local BMMS_Test by a
redeploy: see "Redeploying the Azure copy from a local copy" at the end of this chapter.

[[CONFIRM: what is installed on BMMS today (which steps, which build, which Web.config); run BMMS-Check-InstalledSteps.sql on BMMS and compare the site folder; Database/README.md dates its "installed on" statements and they are older than steps 31 to 39]]

## Server prerequisites

Web server. Facts from the files:

- .NET Framework 4.8: every project targets v4.8 (01-Overview-and-Architecture).
- IIS in integrated pipeline mode: Web.config registers the `PageAccess` and `ScriptModule`
  modules under `system.webServer/modules` with `preCondition="integratedMode"`, and the
  request-filtering rule that hides the folders `PDF`, `SqlBackup` and `Log` is an IIS setting
  (`system.webServer/security/requestFiltering/hiddenSegments`), answered by IIS before the
  application.
- Since step SP3b1 Web.config also removes and adds the `Session` module with `preCondition=""`
  (the session module runs for static files too) and has a `<location path="Files">` section
  (handlers, `directoryBrowse`, `requestFiltering/fileExtensions` and a custom header). The server
  must let Web.config set these sections; a server that locks one of them answers every request
  with an IIS configuration error (500.19). IIS Express and Azure App Service accept them.
  [[CONFIRM: that the live IIS server lets Web.config set the handlers and modules sections]]
- Windows authentication is declared (`authentication mode="Windows"`); the application's own
  login is a session login on the Default.aspx page (01-Overview-and-Architecture).
- Session state is in process (`sessionState mode="InProc"`, 10 minutes): the site must run as a
  single worker process, and an application pool recycle ends every session.
- The PDF font files in `BMMS/Fonts/Pdf` must be present in the site folder: a missing file stops
  the PDF export with the message "The PDF font file is missing: [path]" in the error log
  (BMMSBAL/PdfFonts.cs). The files are Content in BMMS.csproj, so Publish copies them.
- Microsoft Word is not needed on the web server: since step AZ1 the project has no Office or
  Interop reference at all, and the Export to Word button sends a `.doc` download (since step SX12 a
  single-file web page with the logo inside; 01-Overview-and-Architecture).
- The `.woff2` MIME type (step AZ1): the Public Sans fonts in `BMMS/Fonts` are `.woff2` files. Web.config
  holds, in `system.webServer`, `<staticContent><remove fileExtension=".woff2"/><mimeMap
  fileExtension=".woff2" mimeType="font/woff2"/></staticContent>`. Azure App Service has no MIME
  type for `.woff2` and answered 404 for the fonts without it; the `remove` line avoids a duplicate
  error where IIS already knows the type. Checked on IIS Express (404 without the entry where IIS
  lacks the type, 200 `font/woff2` with it; no duplicate error where IIS knows it). A runtime
  Web.config kept apart from the repository's needs the same lines (web install, point 4).
  [[CONFIRM: that the fonts answer 200 on Azure App Service; the publish check is deferred until after step AZ2]]

Database server.

- SQL Server. The scripts are written for compatibility level 100 (no `THROW`, `TRY_CONVERT`,
  `IIF`, `CONCAT`, `FORMAT` or `OFFSET`, CLAUDE.md) but they do use `CREATE OR ALTER`, filtered
  indexes and table-value constructors, so the server itself must support those. BMMS_Test runs
  on product version 17.0.1000.7, Express Edition (64-bit), at compatibility level 100 (catalog.txt of
  the export of 2026-11-29).
- The application login (named `bmms_app` in the connection string example) needs, in the BMMS
  database, CONNECT, EXECUTE on schema dbo and, on SQL Server, db_backupoperator (Backup Database),
  and no table right: since step 70 (AR1) it is in neither db_datareader nor db_datawriter, and it is
  denied the procedures that no page calls ("Installing step 70 on a test database"). Never give it
  db_owner, db_ddladmin or a table right. Reset Database does not work as this login: it stops at
  its first DBCC CHECKIDENT (error 2557), rolls back and logs the error (owner decision D2 of AR1;
  Database/README.md, Known items). A first install runs the reset once as dbo from SQL Server
  Management Studio (chapter 09, "First install").
  [[CONFIRM: lead from old Errata notes: check that the live connection string does not use the sa login]]
  [[CONFIRM: that the application login on the live BMMS has db_backupoperator; the permission was verified on BMMS_Test only (BMMS-Test-AppRights-Step70.sql and the owner's Backup Database test, 2026-12-11)]]
- Backup Database (Admin menu) runs a `BACKUP DATABASE` statement (BMMSBAL/Sql_Backup_Mgr.cs,
  BMMS/Master/BackupDatabase.aspx.cs). Since step SP2 the file goes to the SQL Server default backup
  folder, or to the folder in the Web.config appSetting `BackupFolder` (a folder on the SQL Server
  machine, outside the web root, that the SQL Server service account can write); nothing is written
  under the site. Since step 72 (SX8) the folder saved on System Settings, card "Backup folder", comes first, and the
  Web.config value is used only when that is empty; a network folder is set only with BMMS-Set-BackupFolder.sql
  (09-Operations-and-Support, "The backup folder"). On Azure SQL Database (engine edition 5) the page says that backup is not available.

Mail. Every alert mail, Notice, Send Mail and Reset Password use the SMTP settings. A new or reset
database has the safe default (localhost, port 25, no login, no real mail, step 30), so real
settings must be entered on SMTP Configuration before BMMS can mail (Database/README.md,
step 30 and the mail sender of step 37).

[[CONFIRM: the IIS settings of the live site: site and application pool names, pool identity, integrated pipeline, .NET CLR version, bindings and certificate, upload limits; none is in a tracked file]]
[[CONFIRM: the minimum SQL Server version the scripts need (CREATE OR ALTER and the filtered indexes); the files show only the version of the test server]]
[[CONFIRM: that the SQL Server service and the application pool identity can write where the site needs them to (the folders below); the code shows what is written, not the accounts]]

## Database install: run order of the numbered steps

### Safe way to install any step

From Database/README.md ("Always test on a copy first"): every change goes to a test copy before
it goes to `BMMS`.

1. Restore the latest `BMMS` backup as a second database with another name. The README uses
   `BMMS_bak1` and, for later steps, `BMMS_Test`; the name must start with BMMS (see the
   database-name guard below). Never restore over `BMMS` for a test, and never over an existing
   test database. In SSMS: Restore Database, change the database name and the two file names.
2. Run the scripts and the tests on the copy. Every test must show PASS (or SKIPPED) before going
   on.
3. Back up `BMMS` with `BACKUP DATABASE BMMS TO DISK = N'<backup folder>\BMMS_before_change.bak' WITH COPY_ONLY;`
   (the README's example statement, with the folder replaced).
4. Run the same scripts on `BMMS`, in the same order. Since step 33 the README's "what to run
   where" lists give for `BMMS`: the Check script, the Fix script, the Check script again, then the
   build; "no test script on BMMS".

5. After the build is deployed to `BMMS`, check it in the browser: a tester run where the tester is
   installed (Tests/README.md), and a short manual walk by role: sign in, Agenda Entry, Dashboard and
   one report (owner's answer, WF2f).

A backup of `BMMS` before every step is required (point 3): for steps 1 to 31 and D1, which have no
Rollback script, the backup is the only way back (see "Rolling back a step").

Test scripts run on BMMS_Test only (CLAUDE.md). The Reset Database test refuses to run on a database
named exactly `BMMS`.

### The database-name guard

Chapter 02 refers to this section. Every Fix, Rollback, Check and Test script, except scripts 1, 2
and 4 to 9 and BMMS-Check-Orphans.sql (named below), has no `USE` line: it works in the database that is selected (the SSMS toolbar, or the
`-d` option of sqlcmd) and begins with a guard batch. The guard of a Fix or Rollback script, as the
scripts show it:

1. It reads `DB_NAME()` and compares it with the pattern `BMMS%`. A name that does not start with
   BMMS stops the script with the error text "Current database is "[name]". Select the BMMS
   database (or its test copy) and run again. Nothing was changed."
2. It checks that the steps it depends on are installed, by the marker text each step leaves in the
   procedures it owns (see "Checking installed steps"). When one is missing it stops with a message
   that names the missing step and ends with "Nothing was changed." (The step 39 script's checks
   are listed in the worked example below.)
3. Each failed check raises the error and then runs `SET NOEXEC ON`. With NOEXEC on, SQL Server
   skips every following batch, so nothing is created, changed or deleted, even though the file
   has more `GO` batches. The last batch of the file runs `SET NOEXEC OFF`, so the next script in
   the same window starts clean.
4. A script that passes the guard prints `Database: [name]` before its first change.

The scripts 1, 2 and 4 to 9 (BMMS-Fix-Login-Procedures.sql, BMMS-Fix-Delete-Procedures.sql,
BMMS-Add-PrimaryKeys.sql, BMMS-Add-ForeignKeys-Safe.sql, BMMS-Fix-FK-Procedures.sql,
BMMS-Add-ForeignKeys-Step3.sql, BMMS-Fix-MinutesFinalize-Procedure.sql,
BMMS-Add-ForeignKeys-Step4.sql) and BMMS-Check-Orphans.sql start with `USE [BMMS]`; they have no
name guard. To run one of them on a test copy, change that first line to the copy's name in the
SSMS window and do not save the change (Database/README.md). Step 3 (BMMS-Fix-ResetDatabase-Seeds.sql)
lost its `USE` line in step 29 and has the usual guard.

Since step SX5 (T4) the Test scripts run on the database named exactly `BMMS_Test` and stop on any
other name ("Current database is "[name]". This test runs only on BMMS_Test. Select BMMS_Test and run
again. Nothing was changed."); before, 55 of them accepted any name like `BMMS%`. Of the 68 Test
scripts (67 until step 73, 66 until step 72, 65 until step 71), 66 stop on any name but `BMMS_Test`; two also accept `BMMS_Quality`:
BMMS-Test-AppRights-Step70.sql and BMMS-Test-ResetAsApp-Step70.sql (each `BMMS_Test` or
`BMMS_Quality`). The Fix, Rollback and Check scripts keep the `BMMS%` guard above.

Two scripts stop for other reasons as well: BMMS-Add-ForeignKeys-Step4.sql adds nothing and prints
a message when Reset Database has not been updated (step 3), and BMMS-Add-ForeignKeys-Step5.sql
refuses a key whose column holds an unknown user (Database/README.md, steps 9 and 11).

### Run order

The list below is the install order as Database/README.md ("Run order") gives it. The README holds
the full description of each script (what it replaces, what it needs); the table here names the
script, what it is for in a few words, and what the README says about the order with the web
build. "SQL before the build" means: install the database script first, then deploy the web
application. The README's list has one line for every numbered step up to step 73; the per-step
sections of the README hold the details. Which Rollback refuses while a later step is installed is in
"Rolling back a step".

| Step | Script | In short | Order notes (from the README) |
|---|---|---|---|
| 1 | BMMS-Fix-Login-Procedures.sql | Login lookup split, needed by the password hashing | `USE [BMMS]` line |
| 2 | BMMS-Fix-Delete-Procedures.sql | Delete procedures with reference checks | `USE [BMMS]` line |
| 3 | BMMS-Fix-ResetDatabase-Seeds.sql | Reset Database seeds hashed passwords and "no manager" as NULL; installs the procedure only | Does not reset anything |
| 4 | BMMS-Add-PrimaryKeys.sql | Primary keys | `USE [BMMS]` line |
| 5 | BMMS-Add-ForeignKeys-Safe.sql | FK_Agenda_Committee, FK_Attendance_Committee | `USE [BMMS]` line |
| 6 | BMMS-Fix-FK-Procedures.sql | Seven procedures changed so the next keys can be added | Needs the MemberDB.cs NULL-state fix deployed |
| 7 | BMMS-Add-ForeignKeys-Step3.sql | Four foreign keys | `USE [BMMS]` line |
| 8 | BMMS-Fix-MinutesFinalize-Procedure.sql | Minutes finalization no longer duplicates action items | `USE [BMMS]` line |
| 9 | BMMS-Add-ForeignKeys-Step4.sql | FK_Users_ManagerId | After the build that stores "no manager" as NULL; refuses on a restored baseline until `UPDATE dbo.Users SET ManagerId = NULL WHERE ManagerId = 0;` has been run |
| 10 | BMMS-Fix-UserDelete-Procedure.sql | A user with history cannot be deleted | Always after steps 2 and 6 |
| 11 | BMMS-Add-ForeignKeys-Step5.sql | 21 keys from user-id columns to Users | Refuses until step 10 is installed |
| 12 | BMMS-Fix-Attendance-FutureMeeting.sql | Attendance only for a meeting dated today or earlier | Before deploying the build that reads its Result |
| 13 | BMMS-Fix-UserProtection-Stage1.sql | Who may change which user account | After step 10, before the build that reads Reason |
| 14 | BMMS-Fix-UserStatus-Stage2a.sql | Inactive users | SQL before the build |
| 15 | BMMS-Fix-MeetingLocks.sql | Meeting-state locks | SQL before the build, the build straight after (no gap) |
| 16 | BMMS-Fix-MeetingLocks-Step16.sql | Meeting locks part 2, table App_Setting | SQL before the build, the build straight after |
| 17 | BMMS-Fix-UserStatus-Stage2b.sql | Inactive users get no new alerts or mail | SQL before the build, the build straight after |
| 18 | BMMS-Fix-SystemAccount-Stage3.sql | The protected System Administrator account | SQL before the build, the build straight after |
| 19 | BMMS-Fix-OrganisationSettings-Step19.sql | Organisation details as settings | SQL before the build |
| 21 | BMMS-Fix-MemberTypes-Step21.sql | Member Type Master | Installed before step 20 (step 20 needs it); SQL before the build, the build straight after |
| 20 | BMMS-Fix-AgendaRouting-Step20.sql | Agenda routing and the meeting signer | Needs steps 18, 19 and 21; SQL before the build, the build straight after |
| 22 | BMMS-Fix-MinutesGating-Step22.sql | Minutes reports only after Minutes Finalisation | Needs step 15; SQL before the build |
| 24 | BMMS-Fix-MeetingDates-Step24.sql | Meeting dates | Needs steps 16, 17 and 18; SQL before the build |
| 23 | BMMS-Fix-WorkflowOrder-Step23.sql | Meeting workflow order | Installed after step 28 (numbered before steps 24 to 28 were built); needs steps 12 and 15 to 18; SQL before the build |
| 29 | BMMS-Fix-ResetDatabase-Step29.sql | Reset Database made safe | Needs steps 18 and 21; SQL before the build; in the last group, after step 23 |
| 30 | BMMS-Fix-SmtpDefault-Step30.sql | Safe SMTP default | Needs steps 18 and 21; SQL before the build (the build works with or without it) |
| 31 | BMMS-Fix-UnicodeText-Step31.sql | Unicode agenda and minutes text | Needs steps 18, 20 and 23; SQL before the build of step U1b; refuses to run once step 32 has replaced one of its procedures |
| D1 | BMMS-Fix-MeetingDelete-D1.sql | Meeting delete rules | After step 31; either order with the build; shown as step 100 by the Check script |
| 33 | BMMS-Fix-ManagerDepartment-Step33.sql | Agenda Entry list by department | After step D1 (step 32 is reserved and not built); before the build of step C2; BMMS-Rollback-ManagerDepartment-Step33.sql |
| 34 | BMMS-Fix-LoginName-Step34.sql | Login ID in the access log | After step 33; either order with the build |
| 35 | BMMS-Fix-CommentAuthor-Step35.sql | Who last saved a comment, and when | After step 34 |
| 36 | BMMS-Fix-AlertRefresh-Step36.sql | A changed agenda item alerts again | After step 35; the script stops when step 35 is not installed |
| 37 | BMMS-Fix-UpdateMail-Step37.sql | Mail on Update | After step 36; the sender must be set (README, "The sender") |
| 38 | BMMS-Fix-MinutesDueDate-Step38.sql | Optional due date on a Followup decision | Needs step 31; either order with the build |
| 39 | BMMS-Fix-UserHistory-Step39.sql | Role and department history | After step 38; needs steps 13, 14, 18 and 30; either order with the build |
| 40 | BMMS-Fix-RoleAccess-Step40.sql | User accounts and member types for Admin only | After step 39 (stops otherwise); either order with the build; BMMS-Rollback-RoleAccess-Step40.sql |
| 41 | BMMS-Fix-ReportAccess-Step41.sql | Minutes report in every status for the Controller and Management; Followup for Management | After step 40 (stops otherwise; also needs step 22); SQL before the build (the build calls the procedures); BMMS-Rollback-ReportAccess-Step41.sql |
| 42 | BMMS-Fix-DashboardMeetings-Step42.sql | Dashboard Meetings card: status colours, last 10 completed meetings, counts by role and department | After step 41 (stops otherwise; also needs the tables User_Department and Agenda_Status); SQL before the build (the build calls the objects); BMMS-Rollback-DashboardMeetings-Step42.sql |
| 43 | BMMS-Fix-DashboardAlerts-Step43.sql | Dashboard Alerts card (Recent, Unread, All; server paging; person and event date; Remove from my list), header count, Action Items scope, Due date and Overdue; no functional alerts or mail for Admin | After step 42 (stops otherwise; also needs steps 35, 37 and 38); SQL before the build (the build calls the objects); BMMS-Rollback-DashboardAlerts-Step43.sql |
| 44 | BMMS-Fix-AgendaWaitingFor-Step44.sql | Dashboard My approvals panel and Waiting for me column; one rule (fn_AgendaWaitingFor) for who may approve; the Approve and Reject buttons read the server | After step 43 (stops otherwise; also needs step 42's fn_UserDepartmentScope and the procedures spr_UpdateAgendaByAgendaId and spr_GetDashboardMeetings); stops when either of those two is neither the text the step was built from nor the step 44 text; SQL before the build (the build calls the objects; the earlier build keeps working with step 44 installed); BMMS-Rollback-AgendaWaitingFor-Step44.sql (since step 45 it refuses while step 45 is installed: roll step 45 back first) |
| 45 | BMMS-Fix-DashboardSummary-Step45.sql | Dashboard summary cards (Items in progress, Items rejected); the Committee filter rule (fn_DashboardCommitteeFilter: all, or an active committee) for the meeting list, My approvals and the Action Items card; the Action Items card follows the Committee and Department filters; statistics for the Executive | After step 44 (stops otherwise); stops when spr_GetDashboardMeetings, spr_GetDashboardApprovals or spr_GetDashboardActionItems is neither the text the step was built from (steps 44 and 43) nor the step 45 text; SQL before the build (the build calls the new procedure and parameters; the earlier build keeps working with step 45 installed); BMMS-Rollback-DashboardSummary-Step45.sql |
| 46 | BMMS-Fix-FollowupSave-Step46.sql | Followup page (Master/Followup.aspx): two new procedures, spr_SaveFollowupActionText and spr_SaveFollowupConfirmed, decide every save from the acting user (only an active Controller); the Submit is one call, all or nothing | After step 45 (stops otherwise); SQL before the build (the build calls the two procedures; the earlier build keeps working with step 46 installed, because spr_UpdateActionItem is not changed); replaces nothing, grants nothing, changes no data; BMMS-Rollback-FollowupSave-Step46.sql (refuses while step 47 is installed) |
| 47 | BMMS-Fix-FollowupFinal-Step47.sql | A confirmed followup is final; Reopen with a reason: the table Action_Item_Status_History, spr_ReopenFollowup and spr_GetFollowupList new; spr_SaveFollowupConfirmed and spr_SaveFollowupActionText (step 46) and spr_DeleteUserByUserId (step 39) replaced | After step 46 (stops otherwise); install it and deploy the FU1 build together; BMMS-Rollback-FollowupFinal-Step47.sql (refuses while step 49 or step 56 is installed; keeps the table); re-running step 46 removes step 47 from the two Followup procedures and re-running step 2, 6, 10, 13 or 39 removes it from spr_DeleteUserByUserId (Partly): run step 47 again; the Fix script stops while step 56 is installed |
| 48 | BMMS-Fix-DashboardFollowupFinal-Step48.sql | A confirmed followup is final on the Dashboard too: fn_DashboardActionItemScope new; fn_DashboardActionItems, spr_GetDashboardActionItems, spr_OpenDashboardActionItem and spr_SaveDashboardActionText replaced | After steps 43, 45 and 47 (stops otherwise); stops when one of the four texts is neither the text it was built from nor the step 48 text; install it and deploy the FU2a build together; BMMS-Rollback-DashboardFollowupFinal-Step48.sql; the Rollbacks of steps 43 and 45 refuse while step 48 is installed; re-running step 43 or 45 removes step 48 from the objects it replaces (Partly): run step 48 again |
| 49 | BMMS-Fix-FollowupReports-Step49.sql | The Followup reports show who confirmed or reopened each followup: fn_FollowupStatusLatest, spr_GetFollowupReport and spr_GetFollowupByDepartmentReport new; spr_GetFollowupList and spr_ReopenFollowup replaced | After steps 41, 47 and 48 (stops otherwise); stops when one of the two texts is neither the step 47 text nor the step 49 text; safe to run again; install it and deploy the FU2b build together; BMMS-Rollback-FollowupReports-Step49.sql; the Rollback of step 47 refuses while step 49 is installed; re-running step 47 puts back its two texts (Partly): run step 49 again (a re-run of step 46 needs step 47 first, then step 49) |
| 50 | BMMS-Fix-Indexes-Step50.sql | Three nonclustered indexes for the Dashboard lists; no procedure text, no data | After step 49 (stops otherwise); either order with the build; a re-run of an earlier step does not remove the indexes; BMMS-Rollback-Indexes-Step50.sql drops only its own three indexes, and the build may be rolled back alone |
| 51 | BMMS-Fix-SessionCheck-Step51.sql | One new read-only procedure, spr_GetUserAccessState, read on every signed-in request | After step 50; needs steps 18, 39 and 40 (stops otherwise); install it BEFORE the build of RA1d; no earlier script contains it, so a re-run of an earlier step leaves it; BMMS-Rollback-SessionCheck-Step51.sql (roll back the build first) |
| 52 | BMMS-Fix-ManagerRelease-Step52.sql | The Manager release rule and the meeting-date rule: fn_ManagerReleaseRefusal, spr_AddEditUser, spr_SetUserStatusByUserId and spr_UpdateAgendaByAgendaId replaced | After step 51; needs steps 39, 44 and 51 (stops otherwise); the Fix scripts of steps 39 and 44 stop while step 52 is installed; a re-run of any other step that holds one of the four objects brings back an older text (Partly): run step 52 again; BMMS-Rollback-ManagerRelease-Step52.sql (refuses while step 53 is installed) |
| 53 | BMMS-Fix-DepartmentApprovers-Step53.sql | Any Manager of the item's department approves: fn_DepartmentManagers and spr_SetManagerAlertRows new, 18 texts replaced, four new columns, a back-fill of the Managers' alert rows | After step 52; needs steps 39, 44 and 52 (stops otherwise); changes nothing when one of the 18 texts is neither the text it was built from nor the step 53 text; the Fix scripts of steps 20, 24, 36, 37, 43 and 52 and the Rollback scripts of steps 36, 37, 39, 43, 44 and 52 stop while step 53 is installed; install the build after the Fix; a re-run of the Fix script of step 13, 16, 17, 18, 31 or 35 brings back an older text (Partly): run step 53 again; BMMS-Rollback-DepartmentApprovers-Step53.sql (refuses while step 54 or step 55 is installed; keeps the four columns and the rows) |
| 54 | BMMS-Fix-ManagerScope-Step54.sql | Lists for Managers with several departments: seven new objects (fn_ManagerDepartments, fn_ReportingPersonAllowed, spr_GetManagerDepartments, spr_GetReportingPersonList, spr_GetAgendaReport, spr_GetMinutesReportByUser, spr_GetReportSubjectNos); spr_GetAgendaByMeetingIdDeptId, spr_AddEditAgendaByManager and spr_AddEditUser replaced; no table or column | After step 53; needs steps 33, 39, 52 and 53 (stops otherwise); changes nothing when one of the three texts is neither the text it was built from nor the step 54 text; the Fix and Rollback scripts of steps 33 and 53 stop while step 54 is installed; install the build after the Fix; safe to run again; a re-run of the Fix script of step 13, 16, 17, 18, 31 or 35 brings back an older text of spr_AddEditAgendaByManager or spr_AddEditUser (steps 53 and 54 read Partly); BMMS-Rollback-ManagerScope-Step54.sql (refuses while step 56 is installed) |
| 55 | BMMS-Fix-InactiveUsers-Step55.sql | Inactive users and the Admin role in mails, action item rows and Reset Password: fn_FunctionalUsers, spr_GetMeetingCommitteeMailId and spr_GetResetPasswordMail new; spr_AddEditMeeting, spr_AddEditCommittee and spr_MinutesFinalizeByMeetingId replaced; no table or column | After step 54; needs steps 23, 53 and 54 (stops otherwise); changes nothing when one of the three texts is neither the text it was built from nor the step 55 text; safe to run again; the Fix scripts of steps 23 and 53 and the Rollback script of step 53 stop while step 55 is installed; install the build after the Fix; a re-run of the Fix script of step 8, 15, 16, 17, 18 or 21 brings back an older text (Partly); BMMS-Rollback-InactiveUsers-Step55.sql (roll back the build before it) |
| 56 | BMMS-Fix-GovernanceLog-Step56.sql | The Governance Matrix and the governance change log: the table Governance_Change_Log, the setting GovernanceLogFrom, 12 functions and 7 procedures new; spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_AddEditDepartment, spr_SetDepartmentManagerRule, spr_SetAppSetting and spr_sys_ResetDatabase replaced; a back-fill of the log from the step 39 history and the settings' audit rows | After step 55; needs steps 39, 53, 54 and 55 (stops otherwise); changes nothing when one of the seven texts is neither the text it was built from nor the step 56 text; the Fix and Rollback scripts of steps 47 and 54 stop while step 56 is installed; install the build after the Fix, roll the build back before the Rollback; a re-run of the Fix script of step 2, 3, 6, 10, 13, 16, 18, 21, 29 or 30 brings back an older text (Partly); BMMS-Rollback-GovernanceLog-Step56.sql (keeps the table, its rows and the setting row) |
| 57 | BMMS-Fix-DatabaseLocal-Step57.sql | No reference to another database: spr_SetOrganisationSettings and spr_AddEditMemberType get a numbers list inside the text instead of master.dbo.spt_values, so the database deploys to Azure SQL Database; no new object, no table, no data change | After step 56 (stops otherwise, and unless the two procedures still carry the markers OrganisationSettings-Step19 and RoleAccess-Step40); can be run again; a re-run of the Fix script of step 19, 21 or 40 or of the Rollback script of step 40 after step 57 brings spt_values back (step 57 reads Partly): run step 57 again, after step 56; BMMS-Rollback-DatabaseLocal-Step57.sql (refuses on Azure SQL Database; no build to roll back) |
| 58 | BMMS-Fix-ConfirmedDecision-Step58.sql | A confirmed Followup keeps its action item through Update Minutes: spr_UpdateMinutes replaced (Reason 35: a decision change of a minute whose followup is confirmed is refused; a Followup save writes nothing to a confirmed item) and one new read-only procedure, spr_GetConfirmedFollowupMinutes; no table, no data change | After steps 38 and 47 (stops otherwise: spr_UpdateMinutes must carry both step 38 markers); SQL AND build TOGETHER (the FU3 build reads spr_GetConfirmedFollowupMinutes: without step 58 Update Minutes shows an error page when it opens the minutes; an older build with step 58 saves row by row and shows Reason 35 as "Record Not Saved"); can be run again; a re-run of the Fix script of step 6, 16, 17, 18, 23, 31 or 38 after step 58 brings back an older spr_UpdateMinutes (step 58 reads Partly, 1 of 2): run step 58 again, after steps 38 and 47, not guarded; BMMS-Rollback-ConfirmedDecision-Step58.sql (roll the FU3 build back with it) |
| 59 | BMMS-Fix-ManagerNewItem-Step59.sql | Who is alerted and mailed when a Manager enters a new agenda item: the alert type AMN "New item by another Manager" and the column Alert_User_Map.RowAlertTypeCode (with its check and key) new; spr_GetManagerItemCreationMailId new (read only); spr_AddEditAgendaByManager, spr_AddEditAgendaByController, fn_DashboardAlerts and spr_sys_ResetDatabase replaced; a re-runnable clean-up of the rows already there (the creator's own rows deleted, the other Managers' rows of open agendas made AMN) | After step 58; needs steps 53, 54, 56 and 58 (stops, changing nothing, when a replaced object lacks a marker of the steps it holds, or Alert_User_Map.HandledReason, fn_DepartmentManagers or Alert_Type is missing); SQL AND build TOGETHER (the UD1d build reads spr_GetManagerItemCreationMailId for a Manager's new item: without it the page logs the error and says the mail was not sent, the item stays saved; an older build with step 59 mails the Reporting Person only); safe to run again (the second run changes 0 rows); the Fix scripts of steps 53 and 54 stop by themselves (their text check); a re-run of the Fix script of an earlier step that holds one of the four replaced objects after step 59 brings back an older text (step 59 reads Partly): run step 59 again, after step 58, not guarded; BMMS-Rollback-ManagerNewItem-Step59.sql (roll the UD1d build back with it) |
| 60 | BMMS-Fix-LogRetention-Step60.sql | Log retention: the App_Setting row LogRetentionDays ('90', added only when missing) and the new procedure spr_SetLogRetentionDays (the System Settings card "Log files"); no table, no other data change | After step 59 (stops otherwise, and when App_Setting or spr_GetAppSetting of step 16 is missing); SQL AND build TOGETHER (the LR1 build shows the card only when the row exists, and its Save calls the procedure; without the row the site keeps its log files for 90 days); can be run again (the value is kept); no earlier script holds its objects; BMMS-Rollback-LogRetention-Step60.sql (keeps the row; roll the LR1 build back with it) |
| 61 | BMMS-Fix-DefaultLogins-Step61.sql | Reset Database for a first install: spr_sys_ResetDatabase replaced (one default login per role, the one department Admin and the committee Board of Directors; RAISERROR instead of THROW); no table, no data change | After step 60; needs the markers of steps 18, 21, 29, 30, 39, 56 and 59 in spr_sys_ResetDatabase (stops otherwise); either order with the build (only the text of the Reset Database page changed); safe to run again; a re-run of the Fix script of step 3, 18, 21, 29, 30, 39, 56 or 59 brings back an older reset text: run step 61 again; BMMS-Rollback-DefaultLogins-Step61.sql |
| 62 | BMMS-Fix-RoleExecutive-Step62.sql | The role MD Secretariat is named Executive, role code executive (was md_sect); RoleId stays 6: the Roles row, seven objects replaced (spr_GetDashboardMeetings, spr_GetFollowupList, spr_sys_ResetDatabase; four with comments only), the seeded login mdsect renamed executive only while it is exactly as the reset left it; audit rows by the system account | After step 61; needs the 22 earlier markers of the seven objects (stops otherwise); together with the RN1 build in one maintenance window (app_offline.htm); the Azure demo database gets it before the RN1 build is deployed there; safe to run again; a re-run of an earlier Fix that replaces one of the seven objects brings back md_sect there: run step 62 again; BMMS-Rollback-RoleExecutive-Step62.sql |
| 63 | BMMS-Fix-SignIn-Step63.sql | Sign-in, passwords and session: four Users columns (MustChangePassword, FailedSignInCount, LockedUntil, SignInStamp), the unique index UX_Users_LoginName, the table Sign_In_Failure; six procedures replaced (spr_GetUserByLoginName, spr_RecordLoginByUserId, spr_GetUserAccessState, spr_ResetPasswordByUserId, spr_AddEditUser, spr_sys_ResetDatabase), three new (spr_RecordSignInFailure, spr_SetMustChangePassword, spr_sys_UnlockUser) | After step 62; needs the markers of the six replaced objects; stops on a duplicate login or more than one NULL login (it lists them); install it BEFORE the SP1 build (the SP1 build shows "Database not connected" at sign-in without it; the build before SP1 keeps working on step 63); on the Azure demo database before the next publish and on BMMS_Demo before the picture retakes, each time the database first, then the build; safe to run again; BMMS-Rollback-SignIn-Step63.sql |
| 64 | BMMS-Fix-SmtpTls-Step64.sql | Mail over a secure connection (STARTTLS): the column SMTP_Master.EnableSsl (BIT, default 0, constraint DF_SMTP_Master_EnableSsl); spr_UpdateSMTPMaster replaced (new last parameter @EnableSsl; NULL keeps the stored value) | After step 63; needs step 30 and step 63; install it BEFORE the SP2 build (the SP2 SMTP Configuration passes @EnableSsl, which the step 30 procedure refuses; the build before SP2 keeps working on step 64); existing rows get 0, so mail goes on as before until an Admin ticks the box; safe to run again |
| 65 | BMMS-Fix-ActingUser-Step65.sql | The acting user and the role checked in 16 meeting, agenda and minutes procedures (four of them get a new required @ActingUserId); the Agenda Entry rules and the past-meeting rule of Meeting Master on the server; the business date (App_Setting BusinessUtcOffsetMinutes 330, fn_BusinessToday, spr_GetBusinessToday); fn_ActingUserRefusal and fn_AgendaItemRefusal | After step 64; needs the latest earlier marker of each of the 16 procedures (stops otherwise); install it together with the SP3b2 build, the database first, in one maintenance window (app_offline.htm): the build before SP3b2 fails on step 65 (the new parameters, the attendance result row) and the SP3b2 build fails without it (no spr_GetBusinessToday); on the Azure demo database Fix 65, then the publish at once; safe to run again |
| 66 | BMMS-Fix-MastersActingUser-Step66.sql | The acting user and the role checked in 14 master and SMTP procedures (the saves and deletes of Member, Committee, Committee Member, Designation, Subject Type and Decision Type, the Department delete and spr_UpdateSMTPMaster); the deletes, the Department delete and spr_UpdateSMTPMaster get a new @ActingUserId | After step 65 (stops otherwise, and when one of the 14 is not at its earlier step text); install it together with the SP3b3 build, the database first, in one window: the build before SP3b3 fails on step 66 (the deletes and the SMTP save miss @ActingUserId) and the SP3b3 build fails without it (the saves return no Reason); on the Azure demo database Fix 66 right before the publish; safe to run again |
| 67 | BMMS-Fix-ControllerMasters-Step67.sql | The six functional masters Controller only: 13 procedures replaced, only their role list (the twelve saves and deletes of Member, Committee, Committee Member, Meeting, Meeting Member and Attendance, and spr_GetMeetingCommitteeMailId) | After steps 65 and 66 (stops otherwise, and when one of the 13 is not at its earlier step text); Fix 67 before the RA2 build on every database: the build before RA2 still runs on a step 67 database, but an Admin who opens one of the six pages there gets "Nothing was saved" or "Nothing was deleted" on every save and delete |
| 68 | BMMS-Fix-MastersInUse-Step68.sql | Delete greyed on a master row in use: 7 list procedures replaced (the in-use counts and CanDelete as new columns at the end of the result) and 2 new | After step 67 (stops otherwise); stops in a window with an open transaction, and when one of the 7 is neither at its baseline text nor at the step 68 text; either order with the build, except that the MD1 build needs step 68 on Committee Member Tag / UnTag and Meeting Master (the two new procedures); the build before MD1 ignores the new columns; safe to run again |
| 69 | BMMS-Fix-ProcedureSweep-Step69.sql | The acting user and the role checked in 9 of the 10 procedures the pages still called without them (meeting alerts, alert read and remove, backup log, mail log, Audit Trail, three mail lists; new or newly checked @ActingUserId, result rows, the OUTPUT parameters of spr_RemoveAlertForUser removed); spr_GenerateSubjectNoByMeetingId keeps its parameters (covered by the approval) and gets the meeting row lock and the rule "only an item without a subject number" | After step 68; needs the 9 markers of step 68 and fn_ActingUserRefusal, and each of the 10 at its known text or at step 69 (stops otherwise); install it together with the PS1 build, the database first, in one maintenance window: the build before PS1 fails on step 69 (the new parameters, the result rows) and the PS1 build fails without it; on the Azure demo database Fix 69, then the publish at once; safe to run again |
| 70 | BMMS-Fix-AppRights-Step70.sql | The application user reaches data only through procedures: bmms_app leaves db_datareader and db_datawriter and is denied EXECUTE on the 26 procedures no page calls (19 on a copy made by BACPAC, which has no SSMS diagram procedures); marker: the database extended property BMMS-Step70; on BMMS_Quality the same for bmms_site; no procedure text changes | After step 69 (its 10 markers); stops on the database named exactly BMMS, on a role or grant that reaches tables besides the two roles (it names it: take it away first, REVOKE for a grant, ALTER ROLE ... DROP MEMBER for a role), on a missing application procedure of the list or a GRANT on one of the 26, and on a module that would need a table right; no build goes with it (the code is unchanged); on Azure db_backupoperator is not touched; safe to run again |
| 71 | BMMS-Fix-ProcedureFixes-Step71.sql | The procedure fixes held back from SX2 to SX6: 11 procedures replaced, each keeping its earlier markers (Agenda Finalisation all or nothing with the lists the page showed, Reason 41; Update Minutes no longer writes the Proposed Resolution and writes the Short Text audit row; the Dashboard action item refusals, Reasons 38 and 42; the Controller role read by its code in three procedures; the sitting fee at the first save as present; attendance and the chairman until Minutes Confirmation, Reason 43; the attendance rule again at Minutes Confirmation, Reason 18; the certificate total); no table, view, function or right changes | After step 70 (stops otherwise, in a window with an open transaction, when one of the four functions it uses is missing, and when one of the 11 is neither at its step 70 text nor carries the step 71 marker; texts compared by SHA-1); install it together with the SX7 build, the database first: the SX7 pages pass the new parameters of spr_AgendaFinalizeByMeetingId and do not work against a step 70 database; the SX6 pages still work against a step 71 database; safe to run again |
| 72 | BMMS-Fix-MasterOrder-Step72.sql | The print order of Department, Subject Type and Member Type kept by BMMS (1 to n; a new row at the end, a delete closes the gap, Up and Down through three new move procedures, Reasons 44 to 46), the Member Type Code generated (fn_NextMemberTypeCode), the backup folder as a setting (App_Setting row BackupFolder, spr_SetBackupFolder, the internal spr_GetBackupFolderSeen); 8 procedures replaced, each keeping its earlier markers; the table Step72_Order_Keep (the order before the step, for the Rollback); no right changes | After step 71 (stops otherwise, in a window with an open transaction, and when one of the 8 is neither at its step 71 text nor carries the step 72 marker; texts compared by SHA-1); install it together with the SX8 build, the database first: the SX8 pages call the move procedures and spr_SetBackupFolder and do not work against a step 71 database; the SX7 pages still work against a step 72 database (a typed order and a typed Member Type Code are ignored on Add); safe to run again (a second run changes no row and keeps the setting). Check folder needs SQL Server 2017 or later (sys.dm_os_file_exists); without it the folder cannot be saved from the page or BMMS-Set-BackupFolder.sql, and Backup Database uses the Web.config BackupFolder key |
| 73 | BMMS-Fix-ReportSort-Step73.sql | Report order and Controller-approved items only: spr_GetAgendaReport (new @SortBy 1 to 4, Reason 47), spr_GetMinutesReportByUser and spr_GetMinutesReportAllStatus replaced; the four reports of Report/Reports.aspx list only items with AgendaStatusCode 'ACA' and a Subject No, in the new order | After step 72 (stops otherwise, and in a window with an open transaction, and when one of the 3 is neither at its step 54 / step 41 text nor carries the step 73 marker); SQL before the build (the SX9 pages pass @SortBy; the SX8 pages still work against step 73). On Azure SQL Database: Fix 71, then Fix 72, then Fix 73, then the publish |

Steps 25, 26 and 28 have no database script (code only). Step 27 is not built. Step 32 is reserved
for role permissions and not built. The lettered code steps that have a database script are D1
(above); the others in Database/README.md ("Step E1", "Step A2a" and so on) are code, markup or CSS
only and need no database script.

The out-of-number-order installs, in the order to install:

1. Steps 1 to 19, then 21, then 20, then 22 and 24.
2. Step 23, after step 28 was built (the list in the README stays in number order; step 24 was
   installed before it on the databases that followed the README order).
3. Steps 29, 30 and 31, last of the numbered group, in that order.
4. Step D1, then steps 33 to 70 in number order. Each step stops unless the steps it needs are installed; the table above gives for
   every step what it needs, what it replaces, which Fix and Rollback scripts of earlier steps stop
   while it is installed, its re-run rule and its order with the build. Steps 52 to 59, 62 to 67 and
   69 replace procedure and function texts of earlier steps, so a re-run of an older Fix script can
   bring back an older text (the later step then reads Partly in the Check script: run it again, in
   number order). Step 61 also replaces an earlier text (spr_sys_ResetDatabase), but it has one marker,
   so after such a re-run it reads Missing, not Partly; run it again as well. Step 60 replaces no
   object of an earlier step, and no earlier script holds the procedures of step 68.
   Re-running step 13, 14, 18 or 21 brings back an older text: run step 40 again. The Rollbacks run
   in the reverse order and several refuse while a later step is installed: see "Rolling back a step".

On a new database (restored from the baseline, not `BMMS`), after step 30, the README adds one
call: `EXEC dbo.spr_sys_SetSmtpDefault @ConfirmDatabaseName = N'[the database name]';` (Result 1).
The restored mail row would otherwise keep mailing through whatever server it names. Never run it
on `BMMS`, which keeps its real settings.

If you install from the command line use `sqlcmd -I` (quoted identifiers ON); installing from SSMS
already does this (Database/README.md). The filtered indexes of step 39 need it, and its header
says so. The
scripts also set the ANSI options they need (for example step 39 sets ANSI_NULLS and
QUOTED_IDENTIFIER ON itself).

```mermaid
flowchart TD
    aInst(["Installer"])
    fCopy[/"Restore of the BMMS backup as a test copy"/]
    fFix[/"Fix script of the step"/]
    fTest[/"Test script, BMMS_Test only"/]
    fChk[/"BMMS-Check-InstalledSteps.sql"/]
    fBak[/"Backup of BMMS, COPY_ONLY"/]
    fLive[/"Same Fix script on BMMS"/]
    fBuild[/"Deploy the web build"/]
    aInst -->|"restore"| fCopy
    fCopy -->|"database name starts with BMMS"| fFix
    fFix -->|"installed"| fTest
    fTest -->|"all PASS"| fChk
    fChk -->|"step Installed"| fBak
    fBak -->|"backup file"| fLive
    fLive -->|"database part done"| fBuild
```

| From | To | Data | Notes |
|---|---|---|---|
| Installer | Restore | Backup of BMMS | Never over BMMS or an existing test database |
| Restore | Fix script | The test copy | The guard stops any database whose name does not start with BMMS |
| Fix script | Test script | Installed objects | Test runs on BMMS_Test only |
| Test script | Check script | PASS rows | PASS or SKIPPED for every check |
| Check script | Backup | Status Installed | Read only |
| Backup | Same Fix script on BMMS | Backup file | A backup of BMMS before the change |
| Same Fix script on BMMS | Deploy the web build | Database part done | For most steps the SQL goes first; see the table above |

Drawn from: Database/README.md ("Always test on a copy first", "Run order"),
Database/BMMS-Fix-UserHistory-Step39.sql (guard).

## Checking installed steps

BMMS-Check-InstalledSteps.sql is read only: it reads object definitions and constraint names, and
creates, changes and deletes nothing, so it can run on `BMMS` as well as on a copy. It has the
database-name guard of a script without a `USE` line.

How a step is detected. Each numbered step leaves a marker: a text in a comment inside the
procedures, functions and views the step owns, for example `UserHistory-Step39` in the text of the
eight objects of step 39. The Check script reads the text of each object (`OBJECT_DEFINITION`)
and looks for the marker with `LIKE`. For a step that is replaced by a later one it checks what
survives (the older markers the later step keeps). Some steps also check a column, a table, a
constraint or a setting row (for step 39: the tables User_Role and User_Department and the
App_Setting row DeptNoManagerAction, 11 markers in all). Step 70 (AR1) changes no procedure: its
marker is the database extended property BMMS-Step70, and its other three rows read the rights of
bmms_app (not in db_datareader, not in db_datawriter, EXECUTE on schema dbo with every DENY of the
list and nothing else that reaches tables).

What it prints (result grids):

1. One row per step (1 to 24, 29, 30, 31, 33 to 62, and step D1 shown as step 100; 53 rows on
   BMMS_Test, catalog export of 2026-11-28; the export of 2026-11-29 holds 55 rows, all Installed; 54 rows with step 58, all Installed on BMMS_Test after the FU3 install, Database/README.md section Step FU3; 55 rows with step 59, all Installed on BMMS_Test after the UD1d install, Database/README.md section Step UD1d; 56 rows with step 60, all Installed on BMMS_Test after the LR1 install, Database/README.md section Step LR1; 57 rows with step 61, all Installed on BMMS_Test after the RD1 install, Database/README.md section Step RD1; 58 rows with step 62, all Installed on BMMS_Test after the RN1 install, Database/README.md section Step RN1; 59 rows with step 63, all Installed on BMMS_Test after the SP1 install, Database/README.md section Step SP1; 60 rows with step 64, all Installed on BMMS_Test after the SP2 install, Database/README.md section Step SP2; 66 rows with step 70, all Installed on BMMS_Test after the AR1 install, Database/README.md section Step AR1; 67 rows with step 71, all Installed on BMMS_Test after the SX7 install, Database/README.md section Step SX7; 68 rows with step 72, all Installed on BMMS_Test after the SX8 install, Database/README.md section Step SX8; 69 rows with step 73, all Installed on BMMS_Test after the SX9 install, Database/README.md section Step SX9): Step,
   Script, Status, Detail. Status is Installed (every marker present), Partly (some present),
   Missing (none) or Not detectable (none of today's steps). Detail gives "[n] of [m] markers" and,
   for Partly, which step to run again.
2. Every marker that is missing, for a step that is not fully installed.
3. The mail sender of step 37 (whether MailSenderUserId names an active Controller-role user whose
   address is the From Mail Id of SMTP Configuration; the addresses are not shown).
4. The history check of step 39 (whether the history rows agree with Users; counts only, no names).
5. The name of the current database.

Partly usually means that an older script was run again after a newer one, which brings back an
older procedure text (see "Upgrading an existing installation"). Step 32 is reserved and has no
row.

### The tester's baseline after a new database step

After a new numbered database step the tester's baseline (the database BMMS_Quality on the
development machine) is brought up to date with Tests/_runner/Update-Baseline.ps1, on the owner's
approval of the build and before the tester runs (CLAUDE.md, step 5); until then every tester run is
refused as "out of date". It does not install the step on BMMS or BMMS_Test. How it works is in
10-Testing-and-Release ("Upkeep after a new database step").

## Web application install

There is no deployment script or publish profile in the repository (the tracked scripts are the
database scripts and the documentation tools). How the build reaches a client's server (the owner's
answer, WF2f): a Visual Studio Publish in Release to a folder, and that folder is copied to the client's
IIS server. `connectionStrings.config` is made on the server and never copied: since step SP2 BMMS.csproj keeps it
out of every publish (ExcludeFilesFromDeployment), so the folder carries no connection file (proof P5); check the
folder before the copy all the same, because a server's file must never be overwritten. A Release publish also has no
.pdb files (ExcludeGeneratedDebugSymbol), and Web.Release.config sets compilation debug="false" and customErrors
mode="On" (ResponseRewrite to ~/Error/ErrorPage.aspx, a fallback behind Application_Error, chapter 08). In the publish
profile, "Exclude files from the App_Data folder" is ticked and "Remove additional files at destination" stays off, so
the server's connectionStrings.config and logs stay (the profile is the owner's and is not in git). The Azure
demo is a Release Publish from Visual Studio. The facts the files give:

0. Fresh install point (step AZ1): a fresh clone builds as it is, Debug and Release. The third-party
   DLLs (HtmlAgilityPack, iTextSharp, AjaxControlToolkit) are tracked in `Lib\` and referenced with
   a HintPath; nothing is restored by hand, no `BMMS\dll` folder is used, and no Office or Word is
   needed on the build machine or the server. After a pull from before step AZ1, Build or Rebuild
   Solution before the site is opened: the DLLs are no longer in `BMMS\bin` until the build copies
   them from Lib, and until then every page answers with the error page "BMMS - Error".
1. Build the three projects (02-Development-Environment). BMMS.csproj marks the fonts as Content, so
   Publish includes them; the BMMS project output goes to `bin\`.
2. The site folder (the IIS application root) holds the pages, `bin`, `Fonts`, `XML`, `CSS`,
   `JScript`, `Web.config` and the folders listed below. The version shown in the footer is
   AssemblyInformationalVersion, `1.1.0` in BMMS/Properties/AssemblyInfo.cs.
3. Create `connectionStrings.config` next to `Web.config` from `connectionStrings.config.example`:
   one `add` element named `ConnectionString`. Put the real values in only on the server
   (02-Development-Environment lists the parts: server, database, login, password,
   TrustServerCertificate). For BMMS the database is `BMMS`; for a test site, `BMMS_Test`.
   On Azure App Service the connection string named `ConnectionString` is set in the portal and overrides the
   file. Since 2026-11-28 it is set on the App Service bmms-demo (the owner; type SQLAzure, a plain value, no XML escapes
   such as `&amp;`), so the target of the Base Laptop (Local or Azure, `Tools/Switch-Db.ps1`, see
   02-Development-Environment, "Connection settings") at publish time no longer matters for the demo. Since step SP2
   the publish no longer copies the Base Laptop's file (item O2 closed); a file copied by an earlier publish stays on
   App Service until it is deleted there.
4. Web.config is not deployed over the runtime Web.config of a server: lines that a step adds to
   Web.config (the `globalization` line of step U1b, the hidden-segments and custom-header lines
   of steps 26 and E2c, and the `.woff2` MIME entry of step AZ1) are added to the runtime file by hand (Database/README.md, steps U1b and
   F1 and E2c). Compare the runtime file with the repository's after each deployment. Since step SP2 the appSetting `BackupFolder`
   is one of these lines: leave it empty (SQL Server's default backup folder) or name a folder on the SQL Server machine.
   BackupFolder must be a full path (a drive path such as `D:\SQLBackup` or a UNC share) outside the site folder:
   since step SX5 Backup Database is turned off, with a note on the page and one line in the error log at start-up,
   when it is not a full path or when it is inside the site (09-Operations-and-Support, "The Backup Database page").
   The check compares the paths as text (an 8.3 short name, a junction, symlink or mapped drive into the site, or a UNC
   path to the web server itself is not seen), so the installer still checks it. Since step 72 (SX8) the Admin can
   save the folder on System Settings instead; that value comes first and the same checks apply to it.
   [[CONFIRM: the installed Web.config, in particular compilation debug="true" (see 01-Overview-and-Architecture)]]
5. Recycle the application pool after a Web.config change (the README does so in its test steps).
   Session state is in process, so every user is signed out by a recycle.
6. Open the site: the login page (Default.aspx) is the only public page besides Logout and the
   error page; every other `.aspx` page needs a signed-in user whose role is listed in
   `XML/PageAccess.xml` (01-Overview-and-Architecture).

The XML files in `BMMS/XML` are part of the site: `AppSettings.xml`, `PageAccess.xml`,
`PageSettings.xml` and `ReportSettings.xml` (what they hold is chapter 06).

`XML/PageAccess.xml` must be on the server, readable by the application pool's identity, valid XML,
with `mode="Enforce"` on its root element (as in the repository file; since step SP3a there is no
other mode). Otherwise the site fails closed: the sign-in page, Logout and the error page still open,
but every other page, the Dashboard included, shows "Access denied" for every user, and the page
access log gets a POLICY-NOT-LOADED line (chapter 08, "Page access"). The file is part of the build
(a Content item of BMMS.csproj); deploy it unchanged and do not edit it on the server: every page
also checks its roles in its own code, so a change of roles needs a new build (chapter 08). After putting the
file right the site reads it again (at once when the file changes, at the latest after 30 seconds); no
recycle is needed.

### Folders the application writes to

The code creates or writes these folders under the site. Git does not hold their contents
(02-Development-Environment), so a new site has them empty or absent. The identity that runs the
application pool must be able to create and write files in them.

| Folder | Written by | Notes |
|---|---|---|
| `Log` | `Utilities.WriteErrorLog`: one file per day, `yyyy_MM_dd_ErrorLog.txt` | Created when missing. Hidden from browsers (hidden segment `Log`). Since step LR1 the files older than the retention (System Settings, card "Log files"; 90 days by default) are deleted once a day (chapter 09, "Logs") |
| `App_Data` | PageAccessModule: `PageAccessLog-yyyy-MM.txt`, one file per month (since step LR1; before it one file `PageAccessLog.txt`, left in place for removal by hand), a line for each request refused, the session check lines and the POLICY-NOT-LOADED lines (PageAccess.xml could not be read) | Created when missing. Never served by IIS. The monthly files older than the retention are deleted once a day (chapter 09, "Logs") |
| `Files/AgendaAttach` | Agenda Entry: attachments of an agenda item | Names made safe and unique; served to signed-in pages by link |
| `Files/AgendaText` | Agenda Entry: uploaded agenda text file | Left out of commits (CLAUDE.md) |
| `Files/MemberPhoto` | Member Master: photo, `<member code>-Photo.jpg` | The two default photos (MalePhoto.png, FemalePhoto.png) are tracked in git |
| `Files/MemberResume` | Member Master: resume, `<member code>-Resume.Doc` | |
| `Files/Temp` | Send Mail: the attachment of a mail in preparation (since step SP3b1 only PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, JPG, PNG); files older than 24 hours are removed | The folder is kept by a `.gitkeep` file; Send Mail needs it. A file stays here after the mail is sent until a later attachment removes it (Known items) |
| `Files/SqlBackup` | No longer written since step SP2 (Backup Database writes to the SQL Server backup folder or `BackupFolder`); backups of before SP2 stay here until they are moved | Hidden from browsers (hidden segment `SqlBackup`) |
| `Files/Branding` | System Settings: the organisation logo, `report-logo.png` | Created by the logo upload |
| `Files/PDF` | No longer written by the report pages (steps 25 and 26 build the PDFs in memory); Followup pages still write `Followup.pdf` there | Hidden from browsers (hidden segment `PDF`) |
| `Fonts/Pdf` | Read only: the Noto Serif files for PDF output | Part of the build (Content); must be present |

Since step SP3b1 every file under `Files` (the folders above, whatever the letter case or the
encoding of the address) opens only for a signed-in session that still matches the database and
has finished the first password change; the role does not matter. Otherwise the browser gets
"Access denied" (HTTP 403) and the page access log a DENIED-FILE line (chapter 08, "Uploads").
Nothing under `Files` runs as a script: `.aspx`, `.ashx`, `.asmx`, `.config` and the other
script and configuration extensions get 404, there is no folder listing, and every answer there
carries `X-Content-Type-Options: nosniff`. No public page (sign-in, Logout, error page) uses a
file under `Files`; the sign-in banner and the logos of the master pages are under `Images/Brand`.

The Reset Database page counts the files in `Files/AgendaAttach`, `AgendaText`, `MemberPhoto`,
`MemberResume` and `SqlBackup`; a reset does not remove them (Database/README.md, step 29).

[[CONFIRM: which accounts need which permission on these folders on the live server; and whether the site and SQL Server run on the same machine (the backup path is a path on the SQL Server machine)]]

## Upgrading an existing installation

1. Run BMMS-Check-InstalledSteps.sql on the database (on `BMMS` it is allowed, it reads only) and
   note which steps are Installed, Partly or Missing.
2. Rehearse on a copy (restore of the live backup as `BMMS_Test` or another BMMS name), as in
   "Safe way to install any step": install the missing steps in the run order, run the Test script
   of each, run the Check script again.
3. Back up `BMMS`, then run on `BMMS`: for each missing step the Check script, the Fix script, the
   Check script again (the "what to run where" lists of the README steps 33 and later give exactly
   this, "no test script on BMMS").
4. Deploy the build in the relation to the SQL that the step's README section gives: for most steps
   the SQL first, and for steps 15 to 18, 20 and 21 straight after, in a quiet period, with no gap
   (the README describes what the older build does during the gap). For steps 34, 38, 39 and D1
   either order is safe.
5. Add by hand to the runtime Web.config any line the step added (see the web install above), and
   recycle the application pool. Check that `<site>\XML\PageAccess.xml` came with the build and that
   its root element reads `<pageAccess mode="Enforce">`: a missing or older file with another mode makes every page but the sign-in page
   show "Access denied" (step SP3a; see the web install above). Step SP3b1 adds the `Session`
   module lines under `system.webServer/modules` and the `<location path="Files">` section; a
   runtime Web.config kept from before SP3b1 must get both. Without the `Session` lines the files
   are not opened without a sign-in, but nobody can open them: a request under `Files` has no
   session, so every file is refused for every user, signed in or not ("Access denied" with "Please
   sign in again to open this file.", a DENIED-FILE line "no session state for the request").
   Without the `<location path="Files">` section the files still need a sign-in, but a script file
   placed under `Files` runs for a signed-in user, there is no nosniff header and the folder listing
   follows the server default.

The re-run rule. Many procedures are replaced by several steps, each time keeping the earlier
steps' marker texts. A step that is run again later brings back an older text of a procedure that a
newer step had replaced, and the newer step then reads Partly or Missing in the Check script. The
rule in the README is: after re-running an older step, run the later steps that replace the same
procedures again, in number order, with the steps 29, 30, 31 and 39 last. Examples from the
README:

- If step 2, 3, 6, 10, 13, 18, 21, 29 or 30 is run again, run step 39 again. Step
  39 is safe to run again: it keeps its tables, rows and setting value and re-syncs the rows with
  Users.
- If step 13, 14, 18 or 21 is run again, run step 40 again, after step 39 (step 40 changes no data
  and is safe to run again). The Check script then reads step 40 Partly or Missing until you do.
- Step 41 adds three procedures and replaces nothing, so re-running an older step does not remove it.
  The Fix script checks that spr_GetMinutesReport and spr_GetMinutesReportMeetings carry the step 22
  marker, that View_Minute, View_Meeting and View_Action_Item exist, and that step 40 is installed.
- Step 42 adds five objects (three inline table functions and two procedures) and replaces nothing, so
  re-running an older step does not remove it. The Fix script checks that spr_GetFollowupReportForManagement
  carries the step 41 marker and that the tables User_Department and Agenda_Status exist.
- Steps 47 to 58: the re-run rule of each (which older Fix script brings back an older text, and which
  Fix or Rollback scripts stop while the step is installed) is in its row of the run-order table above.
- If step 3, 18, 21 or 29 is run again, run step 30 again, as the last step (it holds the whole
  step 29 text).
- If step 6, 15, 16, 17, 18, 20 or 23 is run again, run step 31 again, as the last step of that
  chain (its columns stay Unicode, but an older procedure turns new text into `?`, and the Check
  script shows step 31 Partly until then).
- If step 6, 16, 17, 18, 23 or 31 is run again, run step 38 again, then step 58 (it replaces the step 38 text of spr_UpdateMinutes). If step 16, 17, 18, 20, 31 or 35
  is run again, run step 35, 36 and 37 again in that order.
- If step 16, 17, 18, 31, 35, 36, 37, 53 or 54 (spr_AddEditAgendaByManager), 16, 17, 18, 31, 35, 36, 37 or 53 (spr_AddEditAgendaByController), 43 or 53
  (fn_DashboardAlerts) or 18, 21, 29, 30, 39 or 56 (spr_sys_ResetDatabase) is run again, run step 59 again, after step 58 (the
  Check script shows step 59 Partly until then).
- If step 3, 18, 21, 29, 30, 39, 56 or 59 is run again, run step 61 again (it replaces their text of spr_sys_ResetDatabase; the
  Check script shows step 61 Missing until then).
- If step 45, 48, 49 or 61 is run again, run step 62 again (it replaces their text of the seven objects; the Check script shows step
  62 Partly until then).
- If an earlier Fix that replaces spr_GetUserByLoginName, spr_RecordLoginByUserId, spr_GetUserAccessState,
  spr_ResetPasswordByUserId, spr_AddEditUser or spr_sys_ResetDatabase is run again (for example step 34, 51, 56 or 62), run step 63
  again (the Check script shows step 63 Partly until then).
- If step 30 is run again (also after a re-run of step 3, 18, 21 or 29, which asks for step 30 again), run step 64 again
  (it replaces the step 30 text of spr_UpdateSMTPMaster; the Check script shows step 64 Partly until then).
- If an earlier Fix that creates one of the 16 procedures of step 65 is run again (the list is in the header of
  BMMS-Fix-ActingUser-Step65.sql; for example step 15, 23, 53, 55, 58 or 59), run step 65 again (the Check script shows
  step 65 Partly until then).
- If Fix 43 (spr_RemoveAlertForUser) or Fix 53 (spr_GetAlertMailId, spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId),
  or an older script of those three mail procedures (Stage 2b, Stage 3, step 20 or 37), is run again after step 69, run step
  69 again (the Check script shows step 69 Partly until then). After a re-run of Fix 43 the Dashboard Remove from my list
  fails until step 69 is run again.
- Step 70 replaces no procedure text, so a re-run of an earlier Fix keeps it while that Fix alters a procedure in place. A
  Fix that drops and creates one of the 26 procedures again loses its DENY, and a role or grant given to bmms_app by hand
  undoes step 70 too: the Check script shows step 70 Partly; run step 70 again (it names a right to take away first).
- If step 48, 53, 62, 65, 67 or 69, or an older script or Rollback that holds one of the 11 procedures of step 71 (the
  list is in the header of BMMS-Fix-ProcedureFixes-Step71.sql), is run again after step 71, run step 71 again (it puts
  back a text without the fixes; the Check script shows step 71 Partly until then).
- If step 21, 39, 40, 56, 57 or 66, or BMMS-Fix-Delete-Procedures.sql, or an older script or Rollback that holds one of the
  8 procedures of step 72 (the list is in the header of BMMS-Fix-MasterOrder-Step72.sql), is run again after step 72, run
  step 72 again (it puts back a text that writes a typed order; the Check script shows step 72 Partly until then).
- The Fix and Rollback scripts of steps 41 and 54 stop while step 73 is installed. If an older script that holds
  spr_GetAgendaReport, spr_GetMinutesReportByUser or spr_GetMinutesReportAllStatus is run after step 73, run step 73
  again (the Check script shows step 73 Partly until then).

The full chains for every step are the paragraphs that follow the run order list in
Database/README.md; the Detail column of the Check script names the step to run again for each
Partly row. Step 31 refuses to run once step 32 has replaced one of its procedures.

## Rolling back a step

Rollback scripts exist for steps 33 to 60 (Database/BMMS-Rollback-*-StepNN.sql, 28 files, one per step;
git ls-files Database). The column "What it keeps" also names the Rollbacks that refuse: a Rollback
refuses, prints the message and ends with "Nothing was changed.", while a later step that replaced
or needs its objects is installed. The refusals are the RAISERROR lines of the scripts.

| Step | Script | What it restores or drops | What it keeps, and when it refuses |
|---|---|---|---|
| 33 | BMMS-Rollback-ManagerDepartment-Step33.sql | The baseline texts of the two agenda list procedures | Changes no data; refuses while step 54 is installed (it replaced spr_GetAgendaByMeetingIdDeptId again): roll back step 54 first; the Check script then reads step 33 Missing |
| 34 | BMMS-Rollback-LoginName-Step34.sql | The step 1 text of the login procedure | The column Login_Name with its login IDs; step 34 then reads Partly. Refuses only when the step 1 login procedure does not exist; it checks for no later step |
| 35 | BMMS-Rollback-CommentAuthor-Step35.sql | The step 31 texts of the three agenda procedures | The who and when values already written; roll back step 36 first; step 35 then reads Missing. Refuses when one of the four Agenda columns of who and when or the refusal function of the agenda is missing, and when one of the three procedures does not carry the step 31 marker (the script restores the step 31 text over step 31 or step 35 only) |
| 36 | BMMS-Rollback-AlertRefresh-Step36.sql | The texts of steps 31 and 35 | The alerts already refreshed; roll back step 37 first; refuses while step 53 is installed; step 36 then reads Missing |
| 37 | BMMS-Rollback-UpdateMail-Step37.sql | The step 36 texts; drops the mail-recipient procedure and deletes the MailSenderUserId setting row | The alert refresh of step 36. Refuses while step 53 is installed. Roll back the build first (or at the same time): the step 37 build would show "the mail could not be sent" |
| 38 | BMMS-Rollback-MinutesDueDate-Step38.sql | The step 31 text of the minutes update procedure | The due dates already stored. Refuses when the minutes update procedure does not carry the step 31 marker (it restores the step 31 text over step 31 or step 38 only); the build may stay. It does not refuse while step 58 is installed: roll step 58 back first (see the row of step 58) |
| 39 | BMMS-Rollback-UserHistory-Step39.sql | The older procedures (steps 2, 13 and 30); drops the three new objects | The tables User_Role and User_Department with all rows, and the setting row; refuses while step 53 is installed |
| 40 | BMMS-Rollback-RoleAccess-Step40.sql | The step 18 text of the user rule function and the step 21 texts of the two member type procedures (THROW included) | Changes no data; the Check script then reads step 40 Missing; stops with "Nothing was changed" when no object carries the step 40 marker |
| 41 | BMMS-Rollback-ReportAccess-Step41.sql | Nothing is restored: it drops the three procedures spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus and spr_GetFollowupReportForManagement | Changes no data; spr_GetMinutesReport and spr_GetMinutesReportMeetings of step 22 stay; roll back the build first (the step 41 build calls the procedures and would show the error page for the Controller's and Management's Minutes report and Management's Followup); stops with "Nothing was changed" when none of the three exists; the Check script then reads step 41 Missing |
| 42 | BMMS-Rollback-DashboardMeetings-Step42.sql | Nothing is restored: it drops spr_GetDashboardMeetings, spr_GetDashboardDepartments, fn_MeetingDashboardState, fn_UserDepartmentScope and fn_AgendaStatusGroup | Changes no data; spr_GetScheduleMeet was never changed; roll back the build first or at the same time (the step 42 build calls the objects; without them the Meetings card shows "The meeting list could not be loaded. Reload the page to try again." and the alerts and action items still work); stops with "Nothing was changed" when none of the five exists; the Check script then reads step 42 Missing |
| 43 | BMMS-Rollback-DashboardAlerts-Step43.sql | Drops the eight new objects and puts spr_GetAlertMailId and spr_GetAgendaUpdateMailId back as the texts of steps 18 and 37, letter for letter (the script compares the SHA-1 of the restored texts with the texts the step was built from) | Roll back the build first (the step 43 build calls the new procedures). The read rows that opening an action item created in ActionItem_User_Map stay; the earlier build lists an item for everyone who has a row. Refuses while step 53 is installed (roll step 53 back first) and while step 48 is installed (roll step 48 back first, then step 45, then this one). Stops with "Nothing was changed" when none of the eight exists and the mail procedures do not carry the step 43 marker; the Check script then reads step 43 Missing |
| 44 | BMMS-Rollback-AgendaWaitingFor-Step44.sql | Drops the three new objects (fn_AgendaWaitingFor, spr_GetAgendaApprovalState, spr_GetDashboardApprovals); spr_UpdateAgendaByAgendaId and spr_GetDashboardMeetings back as the texts of steps 35 and 42, letter for letter (SHA-1 compared) | Changes no data. Refuses while step 53 is installed and while step 45 is installed (roll them back first, in that order: 53, then 45). Roll back the build first (with the step 44 build and no step 44 the approvals panel shows its "could not be loaded" message). The Check script then reads step 44 Missing |
| 45 | BMMS-Rollback-DashboardSummary-Step45.sql | Drops fn_DashboardCommitteeFilter and spr_GetDashboardSummary; spr_GetDashboardMeetings, spr_GetDashboardApprovals and spr_GetDashboardActionItems back as the texts of steps 44 and 43, letter for letter (SHA-1 compared) | Changes no data. Refuses while step 48 is installed (roll step 48 back first). Roll back the build first. Stops with "nothing to roll back" when step 45 is not installed. The Check script then reads step 45 Missing |
| 46 | BMMS-Rollback-FollowupSave-Step46.sql | Drops spr_SaveFollowupActionText and spr_SaveFollowupConfirmed | Changes no data; spr_UpdateActionItem (step 31) is not touched (the script says so when it is missing: run step 31 again). Refuses while step 47 is installed (roll step 47 back first). Roll back the build first or at the same time (with the step 46 build every Save and Submit of the Followup page shows its "could not be saved" message). A second run is refused ("nothing to roll back"). The Check script then reads step 46 Missing |
| 47 | BMMS-Rollback-FollowupFinal-Step47.sql | The step 46 texts of spr_SaveFollowupActionText and spr_SaveFollowupConfirmed and the step 39 text of spr_DeleteUserByUserId; drops spr_ReopenFollowup and spr_GetFollowupList | Keeps the table Action_Item_Status_History with its rows (after the Rollback, deleting a user who has history rows is refused by the foreign key). Refuses while step 49 is installed (roll step 49 back first) and while step 56 is installed (roll step 56 back first). Roll back the build first. A second run is refused. The Check script then reads step 47 Partly, 1 of 6 |
| 48 | BMMS-Rollback-DashboardFollowupFinal-Step48.sql | The step 43 and 45 texts of fn_DashboardActionItems, spr_GetDashboardActionItems, spr_OpenDashboardActionItem and spr_SaveDashboardActionText, letter for letter (SHA-1 compared); drops fn_DashboardActionItemScope | Changes no data. Roll back the build first. Roll back step 48 before step 45 and step 43: their Rollbacks refuse while step 48 is installed. Also refuses when fn_DashboardCommitteeFilter (step 45) or fn_UserDepartmentScope (step 42) is missing. A second run is refused. The Check script then reads step 48 Missing |
| 49 | BMMS-Rollback-FollowupReports-Step49.sql | The step 47 texts of spr_GetFollowupList and spr_ReopenFollowup, letter for letter (SHA-1 compared); drops fn_FollowupStatusLatest, spr_GetFollowupReport and spr_GetFollowupByDepartmentReport | Changes no data. First checks that the two procedures are the step 49 (or step 47) texts and refuses when they are neither ("a change made after step 49 would be lost"). Roll back the build first. A second run is refused. The Check script then reads step 49 Missing and step 47 Installed |
| 50 | BMMS-Rollback-Indexes-Step50.sql | Drops the three indexes of step 50 | Drops an index only when it has the step 50 definition; otherwise it refuses and drops nothing. An index that is not there is skipped. No table, procedure or data is touched. The build may be rolled back on its own (it does not need the indexes). The Check script then reads step 50 Missing |
| 51 | BMMS-Rollback-SessionCheck-Step51.sql | Drops spr_GetUserAccessState | Nothing else is changed. Roll back the build first (the build reads the procedure on every signed-in request and fails closed without it). Refuses when the procedure does not exist. The Check script then reads step 51 Missing |
| 52 | BMMS-Rollback-ManagerRelease-Step52.sql | The step 39 and 44 texts of fn_ManagerReleaseRefusal, spr_AddEditUser, spr_SetUserStatusByUserId and spr_UpdateAgendaByAgendaId, letter for letter (SHA-1 compared) | Changes no data. Refuses while step 53 is installed (roll step 53 back first). Roll back the build first. Refuses when step 52 is not installed. The Check script then reads step 52 Missing |
| 53 | BMMS-Rollback-DepartmentApprovers-Step53.sql | The 18 texts of earlier steps, letter for letter (SHA-1 compared); drops fn_DepartmentManagers and spr_SetManagerAlertRows | Keeps the four columns (HandledReason, HandledBy, HandledOn on Alert_User_Map, RouteNote on Agenda), their checks and key, and the rows step 53 marked or added. Refuses while step 55 is installed and while step 54 is installed (roll step 55 back, with the build of IU1 first, and step 54, first). Roll back the build first. It ends with two counts to read (see "Installing step 53 on a test database"). The Check script then reads step 53 at 1 of 21 |
| 54 | BMMS-Rollback-ManagerScope-Step54.sql | The step 33 text of spr_GetAgendaByMeetingIdDeptId and the step 53 texts of spr_AddEditAgendaByManager and spr_AddEditUser, letter for letter (SHA-1 compared); drops the seven new objects | No data to undo; no table or column was added. Refuses while step 56 is installed (roll step 56 back first). Roll back the build first. Refuses when step 54 is not installed. The Check script then reads step 54 Missing |
| 55 | BMMS-Rollback-InactiveUsers-Step55.sql | The step 53 texts of spr_AddEditMeeting and spr_AddEditCommittee and the step 23 text of spr_MinutesFinalizeByMeetingId (letter for letter, SHA-1 compared); drops fn_FunctionalUsers, spr_GetMeetingCommitteeMailId and spr_GetResetPasswordMail | Changes no data; the action item rows written while step 55 was installed stay. Roll back the build of step IU1 FIRST (its pages call the two procedures the script drops). The script has no check for a later step; roll back in the reverse order (step 56 first). Refuses when step 55 is not installed. The Check script then reads step 55 Missing |
| 56 | BMMS-Rollback-GovernanceLog-Step56.sql | The seven texts step 56 replaced (spr_AddEditUser the step 54 text, spr_SetUserStatusByUserId step 53, spr_DeleteUserByUserId step 47, spr_AddEditDepartment the baseline text, spr_SetDepartmentManagerRule step 39, spr_SetAppSetting step 16, spr_sys_ResetDatabase step 39); drops the 19 new functions and procedures | Keeps the table Governance_Change_Log with its rows, its key to Users, the DENY and the setting row GovernanceLogFrom; the Check script then reads step 56 Partly, 1 of 27. While it is rolled back with rows in the log a user recorded there cannot be deleted (Reason 9) and Reset Database fails and changes nothing: install step 56 again first (the back-fill does not run again while the log has rows). Roll back the build of step GM1a FIRST. Refuses when step 56 is not installed |
| 57 | BMMS-Rollback-DatabaseLocal-Step57.sql | The step 19 text of spr_SetOrganisationSettings and the step 40 text of spr_AddEditMemberType (both read master.dbo.spt_values again); prints the SHA-256 of both definitions | Changes no data; no build to roll back. Refuses on Azure SQL Database (the restored texts name another database, which Azure SQL cannot do) and when step 57 is not installed. The Check script then reads step 57 Missing and steps 19, 21 and 40 Installed |
| 58 | BMMS-Rollback-ConfirmedDecision-Step58.sql | The step 38 text of spr_UpdateMinutes, letter for letter (the batch of the step 38 Fix; SHA-1 of the restored text compared with the text step 58 was built from, in pieces of 4,000 characters, and the result printed); drops spr_GetConfirmedFollowupMinutes | Changes no data. Refuses when step 58 is not installed. Roll the FU3 build back with it (that build reads the dropped procedure). The Check script then reads step 58 Missing (0 of 2) and steps 6, 16, 17, 18, 23, 31, 38 and 47 Installed; Test 47 then runs its 95 checks (the step 38 path). Order: roll step 58 back before step 38. BMMS-Rollback-MinutesDueDate-Step38.sql does not refuse while step 58 is installed: its only guards are the database name and the marker UnicodeText-Step31 on spr_UpdateMinutes, which the step 58 text keeps. Run after step 58 it puts the step 31 text back, steps 38 and 58 then read Missing and Partly (1 of 2), and spr_GetConfirmedFollowupMinutes stays. |
| 59 | BMMS-Rollback-ManagerNewItem-Step59.sql | The four replaced texts, letter for letter: spr_AddEditAgendaByManager (the step 54 text), spr_AddEditAgendaByController (step 53), fn_DashboardAlerts (step 53) and spr_sys_ResetDatabase (step 56), the batches of the Fix scripts copied byte for byte, SHA-1 compared at its end in pieces of 4,000 characters (carriage returns left out); drops spr_GetManagerItemCreationMailId | Keeps the column Alert_User_Map.RowAlertTypeCode with its check and key, the alert type AMN and the AMN rows, and prints their number (the older texts never read the column: an AMN row reads as an ordinary AMA row again, hidden from a Manager, as before step 59). The creator rows the Fix deleted are not put back (the Controller's decision gives the creator his row). Refuses when step 59 is not installed; a second run is refused. Roll the UD1d build back with it. The Check script then reads step 59 Partly, 1 of 6, and every other step Installed. The Rollback scripts of steps 53, 54 and 56 were not changed in this step: roll step 59 back before them |
| 60 | BMMS-Rollback-LogRetention-Step60.sql | Drops spr_SetLogRetentionDays | Keeps the App_Setting row LogRetentionDays with its value and prints it (owner decision: a later install of step 60 keeps the value). Changes no data. Refuses when step 60 is not installed; a second run is refused. Roll the LR1 build back with it (a build of LR1 left in place still shows the card "Log files" while the row exists, and its Save then goes to the error page). The Check script then reads step 60 Partly, 1 of 2 |
| 61 | BMMS-Rollback-DefaultLogins-Step61.sql | The step 59 text of spr_sys_ResetDatabase, letter for letter (the batch of the step 59 Fix copied byte for byte; SHA-1 compared in pieces of 4,000 characters, carriage returns left out) | Changes no data. Refuses when step 61 is not installed; a second run is refused. No build to roll back (the page text describes the step 61 seed only). The Check script then reads step 61 Missing. Order: roll step 61 back before step 59 (the step 59 Rollback does not check for step 61) |
| 62 | BMMS-Rollback-RoleExecutive-Step62.sql | The seven earlier texts letter for letter (SHA-1 compared), RoleId 6 back to md_sect / MD Secretariat, the seeded login back to mdsect only where it is exactly as step 62 left it; audit rows for what it changes back | Refuses when step 62 is not installed; a second run is refused. Roll back the RN1 build in the same window (the build before RN1 knows only md_sect). The Check script then reads step 62 Missing |
| 63 | BMMS-Rollback-SignIn-Step63.sql | The six earlier procedure texts letter for letter; the three new procedures, the index, the table Sign_In_Failure, the defaults and the four Users columns dropped | Roll back the SP1 build first (it needs the new columns). The Check script then reads step 63 Missing |
| 64 | BMMS-Rollback-SmtpTls-Step64.sql | The step 30 text of spr_UpdateSMTPMaster letter for letter; the column SMTP_Master.EnableSsl and its default dropped (a saved "Use secure connection" setting is lost) | Roll back the SP2 build first (its SMTP Configuration Update passes the new parameter); mail goes on without a secure connection. The Check script then reads step 64 Missing |
| 65 | BMMS-Rollback-ActingUser-Step65.sql | The earlier text of the 16 procedures; fn_ActingUserRefusal, fn_AgendaItemRefusal, fn_BusinessToday, spr_GetBusinessToday and the row BusinessUtcOffsetMinutes removed | Roll back the SP3b2 build first (it calls spr_GetBusinessToday and passes the new parameters). The Check script then reads step 65 Missing |
| 66 | BMMS-Rollback-MastersActingUser-Step66.sql | The 14 earlier texts (the em dash of the step 2 comments as "-") | Roll back the SP3b3 build first (it passes the new @ActingUserId). Refused when step 66 is not installed. The Check script then reads step 66 Missing |
| 67 | BMMS-Rollback-ControllerMasters-Step67.sql | The step 66 texts of the 13 procedures (the Admin allowed again) | Roll back the RA2 build first. Refused when step 67 is not installed. Roll back step 67 before step 66 or 65. The Check script then reads step 67 Missing |
| 68 | BMMS-Rollback-MastersInUse-Step68.sql | The 7 texts of before the Fix put back and the two new procedures dropped, in one transaction; stops with nothing changed unless the 7 texts equal the baseline afterwards (SHA-1) | Roll back the MD1 build first. Refused in a window with an open transaction and when a procedure is neither at the step 68 text nor at its baseline text. Roll back step 68 before step 67. The Check script then reads step 68 Missing |
| 69 | BMMS-Rollback-ProcedureSweep-Step69.sql | The 10 texts of before the Fix letter for letter (SHA-1 compared) | Roll back the PS1 build first (it passes the new parameters). Roll back step 69 before step 68. The Check script then reads step 69 Missing |
| 70 | BMMS-Rollback-AppRights-Step70.sql | The standard rights from before step 70: bmms_app joins db_datareader and db_datawriter again, the DENYs on the 26 are revoked, the marker is dropped (on BMMS_Quality the same for bmms_site) | No build to roll back. It does not know what was there before the Fix: a role bmms_app lacked is given, and a DENY on one of the 26 that was there before the Fix is removed. Refused when step 70 is not installed ("there is nothing to roll back") and on the database named exactly BMMS. Roll back step 70 before step 69. The Check script then reads step 70 Missing |
| 71 | BMMS-Rollback-ProcedureFixes-Step71.sql | The step 70 texts of the 11 procedures, in one transaction, each checked by SHA-1; ten are put back with ALTER PROCEDURE; spr_GetTotAmtByMemberId (its baseline text spells "create" in small letters) is dropped and created inside the transaction and the rights given or denied on the procedure itself are written again, with the person who runs the Rollback as grantor | Roll back the SX7 build first (put back the SX6 build: the SX7 pages pass the new parameters). Refused when no procedure carries the step 71 marker (not installed, or already rolled back) and when one of the 11 neither carries the marker nor is at its step 70 text. Data written while step 71 was installed stays (items rejected by a finalize, Short Text audit rows, stored sitting fees). The Check script then reads step 71 Missing |
| 72 | BMMS-Rollback-MasterOrder-Step72.sql | The step 71 texts of the 8 procedures, each checked by SHA-1 and put back with ALTER; the order of every row still there from Step72_Order_Keep (a row added while step 72 was installed keeps its number); the move procedures, spr_SetBackupFolder, spr_GetBackupFolderSeen, fn_NextMemberTypeCode and the keep table dropped; the setting row BackupFolder deleted; one transaction | Roll back the SX8 build first (put back the SX7 build: the SX8 pages call the new procedures). Refused when step 72 is not installed (or already rolled back) and when one of the 8 neither carries the marker nor is at its step 72 text. The Member Type Codes generated while step 72 was installed stay. After it Backup Database uses the Web.config BackupFolder key again. The Check script then reads step 72 Missing |
| 73 | BMMS-Rollback-ReportSort-Step73.sql | The step 72 texts of the 3 procedures (the step 54 texts of spr_GetAgendaReport and spr_GetMinutesReportByUser, the step 41 text of spr_GetMinutesReportAllStatus), in one transaction, each put back with ALTER and checked by SHA-1; no data | Roll back the SX9 build first (it passes @SortBy). Refused when step 73 is not installed or a text is neither the step 73 nor the step 72 one. The Check script then reads step 73 Missing |

Each Rollback script has the database-name guard, checks that the step it undoes (or the step
before it) is in place and stops with "Nothing was changed" otherwise, changes no other data, and is
safe to run again, also where the step was never installed (a second run of several scripts is refused
with "nothing to roll back"; step 50 skips an index that is not there).

Order. Roll steps back in the reverse of their install order: 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48,
47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33. Roll back the application build of the step
too, so the database is not left half way (README, step 39). The build goes first, before the
Rollback script, for every step except two: step 57 has no build to roll back, and the build of step
50 does not need its indexes, so it may be rolled back alone (the indexes can stay or go in either
order). Where the Rollback refuses (the table above), the later step is rolled back first; the
refusals in short:

| Rollback of step | Refuses while step is installed |
|---|---|
| 33 | 54 |
| 36, 37, 39 | 53 |
| 41 | 73 |
| 43 | 53, 48 |
| 44 | 53, 45 |
| 45 | 48 |
| 46 | 47 |
| 47 | 49, 56 |
| 52 | 53 |
| 53 | 54, 55 |
| 54 | 56, 73 |
| 57 | Azure SQL Database (the script stops there, whatever the later steps) |

The guards of the Rollbacks of steps 34, 35, 38, 40 to 42, 48 to 51, 55 and 56 were read in full
(WF2c): beyond the database-name guard each refuses only on the conditions in the table above, and
none checks for a later step by name. Steps 35 and 38 look for the step 31 marker on the objects they
restore, so a later step that replaced those objects without the marker is refused indirectly; step 55
and step 56 look only for their own marker, so nothing stops them while a later step is installed.
Keep to the reverse order in every case. The row of step 35 (roll back step 36 first) is the one in the table
above, taken from the earlier text of this chapter; the guard of the step 35 script does not name step 36.

Step 32 is reserved (RolePermissions-Step32) and not built: it has no Fix, Rollback or Test script. Steps 1 to
31 and D1 have no Rollback script (D1 has a Fix and a Test script only). The way back for those steps is
to restore the backup taken before the step, so a backup before every step is required (owner's answer,
WF2f; see "Safe way to install any step").

## Installing step 39 on a test database

A worked example with the step 39 scripts (step UD1a: role and department history). It shows what
the scripts do, in numbered steps. The server is `<server>` and the database is `BMMS_Test`.

Before you start. Step 39 is installed last and needs steps 13, 14, 18 and 30 (and the App_Setting
table of step 16). Its header says it is installed after step 38. The script itself does not look
for step 38; the Check script does (step 1 below).

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. The first grid
   should show step 38 Installed and step 39 Missing (Database/README.md, step UD1a). If step 13,
   14, 18 or 30 is not Installed, run those first; step 39 will refuse otherwise.
2. Back up the database you are about to change. For `BMMS_Test` take a copy before you start if the
   current state matters (for `BMMS`, as in "Safe way to install any step", step 3).
3. Run the Fix script. In SSMS: select `BMMS_Test` in the toolbar, open
   `Database/BMMS-Fix-UserHistory-Step39.sql` and execute it. From the command line:

   `sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-UserHistory-Step39.sql`

   `-I` is needed (quoted identifiers ON; the filtered indexes need it) and `-d` selects the
   database because the script has no `USE` line. [[CONFIRM: the exact sqlcmd command line and login option (for example -E or -U) of the owner; only the -I option is in a tracked file]]
4. The guard runs first. It stops the script, with "Nothing was changed.", and changes nothing,
   in these cases (the messages as the script has them, with the database name in place of
   [name]):
   - the database name does not start with BMMS;
   - "Step 13 (BMMS-Fix-UserProtection-Stage1.sql) is not installed in "[name]" (or step 2, 6 or 10
     was re-run after it). Run it first, then steps 14 and 18, then this script.";
   - "Steps 14 and 18 (...) are not installed in "[name]". Run them first, then this script.";
   - "Step 30 (BMMS-Fix-SmtpDefault-Step30.sql) is not installed in "[name]" (or step 3, 18, 21 or
     29 was re-run after it). Run it first, then this script.";
   - Table App_Setting (step 16) or Audit_Trail_Master is missing;
   - the number of users flagged as the system account is not exactly one ("exactly one is
     needed");
   - a user has a DepartmentId or RoleId that is not in Department or Roles ("Correct them
     first");
   - a table named User_Role or User_Department already exists but is not the step 39 table.
5. What the script prints when it succeeds, in order (no row counts are printed, NOCOUNT is on):
   - `Database: BMMS_Test`
   - `Table User_Role created.` and `Table User_Department created.` (only the first time)
   - `App_Setting DeptNoManagerAction added: "refuse".` (or `... kept: "[value]".` when the row
     exists)
   - three lines of counts: `User_Role: [n] opened, [n] closed rows added for inactive users, [n]
     closed (role changed), [n] closed (user inactive).`, the same for `User_Department`, and
     `Now: [n] users, [n] active; open role rows [n], open home department rows [n], open
     department rows [n]; all rows [n] and [n].`
   - `Step 39 installed: User_Role, User_Department, the setting DeptNoManagerAction and 8
     procedures (UserHistory-Step39); the texts of steps 3, 10, 13, 18, 21, 29 and 30 kept.`

   Note: the script says "8 procedures", but it creates 7 procedures (spr_AddEditUser,
   spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_DeleteDepartmentByDeptId,
   spr_GetUserDepartmentMap, spr_SetDepartmentManagerRule, spr_sys_ResetDatabase) and 1 function
   (fn_ManagerReleaseRefusal), as its CREATE OR ALTER lines 381 to 1323 show. The "8 objects"
   elsewhere in this chapter is correct.

   If the last check finds something missing, the script ends with "Step 39 is not complete:
   markers [n] of 8, older texts [n] of 10, tables [n] of 2, setting row [n], delete parameters
   [n] of 5, reset parameters [n] of 4. Read the messages above and run the script again."
6. Run it a second time to see that it is safe. The tables and the setting are kept and nothing is
   created again; the migration runs again and prints its counts. The README states that a second
   run prints 0 opened and 0 closed (the rows already agree with Users). If a user was changed
   between the runs, the script closes the rows that no longer agree and opens the missing ones
   (the re-sync).
7. Run BMMS-Check-InstalledSteps.sql again. Step 39 should read Installed, 11 of 11 markers; steps
   2, 3, 10, 13, 18, 21, 29 and 30 should still read Installed; the history grid should read
   "history rows agree with Users".
8. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-UserHistory-Step39.sql`. It refuses
   a database named exactly `BMMS` and any name that does not start with BMMS, and stops if step 39
   is not installed. Part 1 only reads; part 2 works inside one transaction that is rolled back,
   with made-up users and departments (names beginning ZZ39); part 3 runs the Reset Database
   procedure inside a transaction that is rolled back and puts every identity counter back. The
   result is one grid with a Status per check, which should be PASS for every row, then one row with
   the database name and the counts Passed, Failed and Skipped. [[CONFIRM: the number of checks of the step 39 test on BMMS_Test; the script builds the list at run time and no tracked file states the count]]
9. Deploy the build when you are ready; for step 39 either order with the SQL is safe (the build
   sends the department list only when the new procedure exists).
10. To undo: run `Database/BMMS-Rollback-UserHistory-Step39.sql` on the same database
    (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Rollback-UserHistory-Step39.sql`). It stops
    unless the database name starts with BMMS and steps 18 and 30 are installed. It restores the
    older procedures and drops the three new objects; it keeps both tables, all their rows and the
    setting row. On success it prints `Step 39 rolled back: the procedures of steps 2, 13 and 30 are
    back; kept: User_Role ([n] rows), User_Department ([n] rows) and the setting
    DeptNoManagerAction.` If an object still carries the step 39 marker it ends with "Step 39 is not
    fully rolled back".
11. After a rollback: while the history rows exist and step 39 is rolled back, deleting a user who has
    history rows is refused by the foreign keys (User Master says "other data still refers to
    them"), and Reset Database fails and changes nothing. Install step 39 again (step 3 above)
    before deleting users or resetting the database; it re-syncs the rows with Users and prints the
    counts. The Check script reads step 39 Partly, 3 of 11 after the rollback (the tables and the
    setting row stay). [[CONFIRM: the Check script's status after the step 39 rollback; the Check script's own header and Database/README.md say Partly, 3 of 11, the Rollback script's header says Missing; run the Check script after a rollback on BMMS_Test]]

```mermaid
sequenceDiagram
    participant I as Installer
    participant K as BMMS-Check-InstalledSteps.sql
    participant F as BMMS-Fix-UserHistory-Step39.sql
    participant T as BMMS-Test-UserHistory-Step39.sql
    participant R as BMMS-Rollback-UserHistory-Step39.sql
    participant D as BMMS_Test
    I->>K: Run (step 38 Installed, step 39 Missing)
    K->>D: Read marker texts
    I->>F: Run with -I
    F->>D: Guard: name, steps 13, 14, 18, 30
    alt a check fails
        F-->>I: Message, Nothing was changed
    else guard passed
        F->>D: Tables, setting row, 8 objects, migration
        F-->>I: Counts and Step 39 installed
    end
    I->>K: Run again (step 39 Installed)
    I->>T: Run (BMMS_Test only)
    T->>D: Checks inside rolled-back transactions
    T-->>I: One row per check, PASS expected
    I->>R: Run to undo
    R->>D: Older procedures back, tables and rows kept
    R-->>I: Step 39 rolled back
```

| From | To | Data | Notes |
|---|---|---|---|
| Installer | Check script | Run on BMMS_Test | Read only |
| Check script | BMMS_Test | Marker texts | One row per step |
| Installer | Fix script | Run with -I | Select the database first |
| Fix script | BMMS_Test | Guard reads, then tables, setting row, 8 objects and the migration | One transaction for the migration |
| Fix script | Installer | Messages | A failed check prints the message and sets NOEXEC |
| Installer | Test script | Run on BMMS_Test | Refuses BMMS |
| Test script | Installer | One grid with a Status per check | Rolled back; counters put back |
| Installer | Rollback script | Run to undo | Needs steps 18 and 30 |
| Rollback script | BMMS_Test | Older texts restored | Tables, rows and the setting row stay |

Drawn from: Database/BMMS-Fix-UserHistory-Step39.sql, Database/BMMS-Rollback-UserHistory-Step39.sql,
Database/BMMS-Test-UserHistory-Step39.sql, Database/BMMS-Check-InstalledSteps.sql, Database/README.md
(step UD1a, "what to run where").

## Installing step 40 on a test database

A worked example with the step 40 scripts (step RA1a: user accounts, member types and the code
masters for Admin only). The server is `<server>` and the database is `BMMS_Test`. The step changes
no data: it replaces one function and two procedures.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 39 should read
   Installed and step 40 Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-RoleAccess-Step40.sql`).
   It has no `USE` line; select the database first. It stops with "Nothing was changed." when the
   database name does not start with BMMS, when fn_UserChangeRefusal does not have the step 18
   text or the two member type procedures do not have the step 21 text (the message names the
   steps to run first), or when step 39 is not installed ("The steps are installed in order: run
   step 39 first, then this script.").
4. On success it prints `Database: BMMS_Test` and then `Step 40 installed: fn_UserChangeRefusal,
   spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId (RoleAccess-Step40); the markers of
   steps 13, 14, 18 and 21 kept.` If an object lacks the marker afterwards it ends with "Step 40 is
   not complete: [n] of 3 objects carry the marker RoleAccess-Step40, [n] of 5 older markers kept.
   Read the messages above and run the script again." A second run prints the same success line.
5. Run BMMS-Check-InstalledSteps.sql again. Step 40 should read Installed, 3 of 3 markers; steps 13,
   14, 18, 21 and 39 should still read Installed.
6. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-RoleAccess-Step40.sql`. It refuses a
   database named exactly `BMMS` and any name that does not start with BMMS, and stops if step 40 is
   not installed. Part 1 only reads; part 2 works inside one transaction that is rolled back, with
   made-up users, a department and a member type (names beginning ZZ40), and puts every identity
   counter back. The result is one grid with a Status per check: 43 of 43 PASS on BMMS_Test (owner's
   run for step RA1a). Then run the older user and member type Test scripts (chapter 10).
7. Deploy the build when you are ready; either order with the SQL is safe. The build alone keeps
   the Controller out of the pages; the SQL alone makes the database refuse the same changes (an
   older build then shows a Controller the Reason 4 message).
8. To undo: run `Database/BMMS-Rollback-RoleAccess-Step40.sql` on the same database, and the
   previous build. It stops with "Step 40 is not installed in [name] (no object carries the marker
   RoleAccess-Step40): nothing to roll back. Nothing was changed." when none of the three objects
   carries the marker. On success it prints `Step 40 rolled back: fn_UserChangeRefusal of step 18
   and the member type procedures of step 21 are back.` If an object still carries the marker it
   ends with "Step 40 is not fully rolled back: [n] objects still carry RoleAccess-Step40. Read the
   messages above and run the script again." The Check script then reads step 40 Missing.

Drawn from: Database/BMMS-Fix-RoleAccess-Step40.sql, Database/BMMS-Rollback-RoleAccess-Step40.sql,
Database/BMMS-Test-RoleAccess-Step40.sql, Database/BMMS-Check-InstalledSteps.sql, Database/README.md
(step RA1a, "what to run where").

## Installing step 41 on a test database

A worked example with the step 41 scripts (step RA1b: the Minutes report in every status for the
Controller and Management, Followup for Management). The server is `<server>` and the database is
`BMMS_Test`. The step adds three read-only procedures, replaces nothing and changes no data. Run the
SQL before you deploy the build: the build calls the procedures.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 40 should read
   Installed and step 41 Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-ReportAccess-Step41.sql`).
   It has no `USE` line; select the database first. It stops with "Nothing was changed." when the
   database name does not start with BMMS, when spr_GetMinutesReport or spr_GetMinutesReportMeetings
   does not have the step 22 text (or View_Minute, View_Meeting or View_Action_Item is missing), or when
   step 40 is not installed ("The steps are installed in order: run step 40 first, then this script.").
4. On success it prints `Database: BMMS_Test` and then `Step 41 installed:
   spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus and
   spr_GetFollowupReportForManagement (ReportAccess-Step41); spr_GetMinutesReport and
   spr_GetMinutesReportMeetings of step 22 unchanged.` A second run prints the same line. If a
   procedure lacks the marker it ends with "Step 41 is not complete: [n] of 3 procedures carry the
   marker ReportAccess-Step41. Read the messages above and run the script again."
5. Run BMMS-Check-InstalledSteps.sql again. Step 41 should read Installed, 3 of 3 markers.
6. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-ReportAccess-Step41.sql`. It refuses a
   database named exactly `BMMS` and any name that does not start with BMMS, and stops if step 41 is not
   installed. Part 1 only reads; part 2 works inside one transaction that is rolled back, with made-up
   data (names beginning ZZ41). Result: one grid with a Status per check, all PASS (44 checks according to
   Database/README.md; the owner's run for step RA1b passed every row). Then run, unchanged, the Test
   scripts of steps 22, 31, 23 and 40 (chapter 10).
7. Deploy the build, then make the browser checks of Database/README.md (section RA1b).
8. To undo: the previous build first, then `Database/BMMS-Rollback-ReportAccess-Step41.sql`. It stops with
   "Step 41 is not installed in [name] (none of its three procedures exists): nothing to roll back.
   Nothing was changed." when none exists. On success it prints `Step 41 rolled back:
   spr_GetMinutesReportMeetingsAllStatus, spr_GetMinutesReportAllStatus and
   spr_GetFollowupReportForManagement dropped.` If a procedure is still there it ends with "Step 41 is
   not fully rolled back: [n] procedures are still there. Read the messages above and run the script
   again." The Check script then reads step 41 Missing.

Drawn from: Database/BMMS-Fix-ReportAccess-Step41.sql, Database/BMMS-Rollback-ReportAccess-Step41.sql,
Database/BMMS-Test-ReportAccess-Step41.sql (header), Database/BMMS-Check-InstalledSteps.sql,
Database/README.md (step RA1b, "what to run where"). Chapter 03 agrees with the README section of step 41
(order, SQL before the build, three markers, rollback behaviour); see "To confirm" for the points where it
does not.

## Installing step 42 on a test database

A worked example with the step 42 scripts (step UN6b: the Dashboard's Meetings card). The server is `<server>`
and the database is `BMMS_Test`. The step adds five read-only objects (three inline table functions and two
procedures), replaces nothing and changes no data. Run the SQL before you deploy the build: the build calls
the procedures.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 41 should read
   Installed and step 42 Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DashboardMeetings-Step42.sql`).
   It has no `USE` line; select the database first. It stops with "Nothing was changed." when the database name
   does not start with BMMS, or when spr_GetFollowupReportForManagement does not carry the step 41 marker or the
   table User_Department or Agenda_Status is missing ("The steps are installed in order: run step 41 first,
   then this script.").
4. On success it prints `Database: BMMS_Test` and then `Step 42 installed: fn_MeetingDashboardState,
   fn_UserDepartmentScope, fn_AgendaStatusGroup, spr_GetDashboardMeetings and spr_GetDashboardDepartments
   (DashboardMeetings-Step42); spr_GetScheduleMeet unchanged.` A second run prints the same line. If an object
   lacks the marker it ends with "Step 42 is not complete: [n] of 5 objects carry the marker
   DashboardMeetings-Step42. Read the messages above and run the script again."
5. Run BMMS-Check-InstalledSteps.sql again. Step 42 should read Installed, 5 of 5 markers.
6. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-DashboardMeetings-Step42.sql`. It refuses a
   database named exactly `BMMS` and any name that does not start with BMMS, and stops if step 42 is not
   installed. Part 1 only reads; part 2 works inside one transaction that is rolled back, with made-up data
   (names beginning ZZ42). Result: one grid with a Status per check, all PASS (71 of 71 in the owner's run for
   step UN6b).
7. Deploy the build, then make the browser checks of Database/README.md (section Step UN6b).
8. To undo: the previous build first, then `Database/BMMS-Rollback-DashboardMeetings-Step42.sql`. It stops with
   "Step 42 is not installed in [name] (none of its five objects exists): nothing to roll back. Nothing was
   changed." when none exists. On success it prints `Step 42 rolled back: spr_GetDashboardMeetings,
   spr_GetDashboardDepartments, fn_MeetingDashboardState, fn_UserDepartmentScope and fn_AgendaStatusGroup
   dropped.` If an object is still there it ends with "Step 42 is not fully rolled back: [n] objects are still
   there. Read the messages above and run the script again." The Check script then reads step 42 Missing.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again (steps 1, 3 and 5
of this list) after the backup (there is no Test script on `BMMS`), then deploys the build
(Database/README.md, section Step UN6b, "What to run where").

The tester's baseline was brought up to date for step 42 with Update-Baseline.ps1, and BMMS_Quality was built
afresh with the extended fixture (Setup-Quality.ps1, 2026-11-12); see 10-Testing-and-Release.

Drawn from: Database/BMMS-Fix-DashboardMeetings-Step42.sql, Database/BMMS-Rollback-DashboardMeetings-Step42.sql,
Database/BMMS-Test-DashboardMeetings-Step42.sql (header), Database/BMMS-Check-InstalledSteps.sql,
Database/README.md (section Step UN6b, "What to run where").

## Installing step 43 on a test database

A worked example with the step 43 scripts (step UN6c1: the Dashboard's Alerts card, the header count, the
Action Items scope). The server is `<server>` and the database is `BMMS_Test`. The step adds eight objects
(two inline table functions and six procedures) and replaces two procedures, spr_GetAlertMailId and
spr_GetAgendaUpdateMailId (the Admin role is left out of both). It changes no data. Run the SQL before you
deploy the build: the build calls the new procedures.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 42 should read Installed
   and step 43 Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DashboardAlerts-Step43.sql`).
   It has no `USE` line; select the database first. It stops with "Nothing was changed." when the database
   name does not start with BMMS, when step 42 or an earlier step it needs (35, 37, 38) is missing ("The steps
   are installed in order: run them first, then this script."), or when spr_GetAlertMailId or
   spr_GetAgendaUpdateMailId is neither the text the step was built from nor the step 43 text (a change made
   since would be lost; tell the Consultant).
4. On success it prints `Database: BMMS_Test` and then `Step 43 installed: fn_DashboardAlerts,
   spr_GetDashboardAlerts, spr_GetAlertCount, spr_RemoveAlertForUser, fn_DashboardActionItems,
   spr_GetDashboardActionItems, spr_OpenDashboardActionItem and spr_SaveDashboardActionText are new;
   spr_GetAlertMailId and spr_GetAgendaUpdateMailId leave out the Admin role (DashboardAlerts-Step43).` If an
   object lacks the marker it ends with "Step 43 is not complete: [n] of 10 objects carry the marker
   DashboardAlerts-Step43. Read the messages above and run the script again."
5. Run BMMS-Check-InstalledSteps.sql again. Step 43 should read Installed, 10 of 10 markers.
6. Run the Test script on `BMMS_Test` only, in a new query window:
   `Database/BMMS-Test-DashboardAlerts-Step43.sql`. Result: 128 numbered checks, all must PASS (all passed in
   the owner's run for step UN6c1).
7. Deploy the build, then make the browser checks of Database/README.md (section Step UN6c1).
8. To undo: the previous build first, then `Database/BMMS-Rollback-DashboardAlerts-Step43.sql`. On success it
   prints `Step 43 rolled back: the eight new objects are dropped; spr_GetAlertMailId and
   spr_GetAgendaUpdateMailId are again the texts of steps 18 and 37, letter for letter (SHA-1 compared).` If an
   object is still there it ends with "Step 43 is not fully rolled back: [n] of its eight new objects are
   still there. Read the messages above and run the script again." The Check script then reads step 43
   Missing. The Fix, Rollback, Fix sequence was checked on BMMS_Test.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup
(there is no Test script on `BMMS`), then deploys the build. Steps 37 to 42 come first there: the steps are
installed in order.

The tester's baseline was brought up to date for step 43 with Update-Baseline.ps1 -FixScript, and BMMS_Quality
was built afresh with the extended fixture (Setup-Quality.ps1, 2026-11-12); see 10-Testing-and-Release.

Drawn from: Database/BMMS-Fix-DashboardAlerts-Step43.sql, Database/BMMS-Rollback-DashboardAlerts-Step43.sql,
Database/BMMS-Test-DashboardAlerts-Step43.sql (header), Database/BMMS-Check-InstalledSteps.sql,
Database/README.md (section Step UN6c1, "What to run where").

## Installing step 44 on a test database

A worked example with the step 44 scripts (step UN6c2a: the Dashboard's My approvals panel, the Waiting for me
column and one rule for who may approve). The server is `<server>` and the database is `BMMS_Test`. The step adds
three objects (one inline table function, fn_AgendaWaitingFor, and two procedures, spr_GetAgendaApprovalState and
spr_GetDashboardApprovals) and replaces two procedures, spr_UpdateAgendaByAgendaId (the test "may this user act"
reads the function) and spr_GetDashboardMeetings (one more column and one more output). It changes no data and
grants nothing (the application login holds EXECUTE on the schema). Run the SQL before you deploy the build: the
build calls the new objects. The earlier build keeps working with step 44 installed.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 43 should read Installed
   and step 44 Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-AgendaWaitingFor-Step44.sql`).
   It has no `USE` line; select the database first. It stops with "Nothing was changed." when the database
   name does not start with BMMS, when step 43 or an earlier object it needs is missing ("The steps are installed
   in order: run them first, then this script."), or when spr_UpdateAgendaByAgendaId or spr_GetDashboardMeetings
   is neither the text this step was built from (steps 35 and 42, compared by SHA-1 in pieces of 4,000
   characters) nor the step 44 text (a change made since would be lost; tell the Consultant).
4. On success it prints `Database: BMMS_Test` and then `Step 44 installed: fn_AgendaWaitingFor,
   spr_GetAgendaApprovalState and spr_GetDashboardApprovals are new; spr_UpdateAgendaByAgendaId reads its routing
   rule from the function and spr_GetDashboardMeetings has the column WaitingForMe (AgendaWaitingFor-Step44).` If
   an object lacks the marker it ends with "Step 44 is not complete: [n] of 5 objects carry the marker
   AgendaWaitingFor-Step44. Read the messages above and run the script again."
5. Run BMMS-Check-InstalledSteps.sql again. Step 44 should read Installed, 5 of 5 markers. Re-running step 16,
   17, 18, 20, 31, 35 or 42 afterwards brings back an older text and step 44 then reads Partly: run step 44 again.
6. Run the Test script on `BMMS_Test` only, in a new query window:
   `Database/BMMS-Test-AgendaWaitingFor-Step44.sql`. All numbered checks must PASS; among them the 1352-case
   comparison of the earlier and the new approval procedure (13 acting users x 13 items x 8 action words, no
   difference allowed). 120 checks, all PASS (run of 2026-11-14 on BMMS_Test). Then run
   BMMS-Test-DashboardMeetings-Step42.sql (71 checks, adjusted for the step 44 shape) and
   BMMS-Test-DashboardAlerts-Step43.sql (128 checks, unchanged).
7. Deploy the build, then make the browser checks of Database/README.md (section Step UN6c2a).
8. To undo: the previous build first, then `Database/BMMS-Rollback-AgendaWaitingFor-Step44.sql`. On success it
   prints `Step 44 rolled back: the three new objects are dropped; spr_UpdateAgendaByAgendaId and
   spr_GetDashboardMeetings are again the texts of steps 35 and 42, letter for letter (SHA-1 compared).` If an
   object is still there it ends with "Step 44 is not fully rolled back: [n] of its three new objects are still
   there. Read the messages above and run the script again."; if a restored text differs it says so and tells the
   Consultant. The Check script then reads step 44 Missing. The Fix, Rollback, Fix sequence was checked on
   BMMS_Test (Database/README.md). With the new build and no step 44 the panel shows its "could not be loaded"
   message, the meeting list fails to load and no item can be approved from the Dashboard.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup
(there is no Test script on `BMMS`), then deploys the build. Steps 43 and earlier come first there: the steps
are installed in order.

The tester's baseline was brought up to date for step 44 (the tester run of 2026-11-14 ran on the baseline
with step 44, and the fixture check passes 38 of 38); see 10-Testing-and-Release.

Drawn from: Database/BMMS-Fix-AgendaWaitingFor-Step44.sql, Database/BMMS-Rollback-AgendaWaitingFor-Step44.sql,
Database/BMMS-Test-AgendaWaitingFor-Step44.sql (header), Database/BMMS-Check-InstalledSteps.sql,
Database/README.md (section Step UN6c2a, "What to run where").

## Installing step 45 on a test database

A worked example with the step 45 scripts (step UN6c2b: the Dashboard summary cards and the Committee filter on
every card). The server is `<server>` and the database is `BMMS_Test`. The step adds two objects (the inline table
function fn_DashboardCommitteeFilter and the procedure spr_GetDashboardSummary) and replaces three procedures,
spr_GetDashboardMeetings, spr_GetDashboardApprovals and spr_GetDashboardActionItems (the last gets two optional
parameters, @CommitteeId and @DepartmentId, with the default 0). It changes no data and grants nothing. Run the SQL
before you deploy the build: the build calls the new procedure and the new parameters. The earlier build keeps
working with step 45 installed.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 44 should read Installed and step 45
   Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DashboardSummary-Step45.sql`). It has
   no `USE` line; select the database first. It stops with "Nothing was changed." when the database name does not
   start with BMMS, when step 44 or an earlier object it needs is missing ("The steps are installed in order: run
   them first, then this script."), or when one of the three procedures is neither the text this step was built from
   (steps 44 and 43) nor the step 45 text (a change made since would be lost; tell the Consultant).
4. On success it prints `Database: BMMS_Test` and then `Step 45 installed: fn_DashboardCommitteeFilter and
   spr_GetDashboardSummary are new; ... (DashboardSummary-Step45).` If an object lacks the marker it ends with "Step
   45 is not complete: [n] of 5 objects carry the marker DashboardSummary-Step45. Read the messages above and run the
   script again."
5. Run BMMS-Check-InstalledSteps.sql again. Step 45 should read Installed, 5 of 5 markers. Re-running step 42, 43 or
   44 afterwards brings back an older text and step 45 then reads Partly: run step 45 again.
6. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-DashboardSummary-Step45.sql`.
   All numbered checks must PASS (66 checks, run of 2026-11-14 on BMMS_Test). Then run
   BMMS-Test-DashboardMeetings-Step42.sql (71), BMMS-Test-DashboardAlerts-Step43.sql (128) and
   BMMS-Test-AgendaWaitingFor-Step44.sql (120); each was adjusted to pass with step 45 installed and with it rolled
   back.
7. Deploy the build, then make the browser checks of Database/README.md (section Step UN6c2b).
8. To undo: the previous build first, then `Database/BMMS-Rollback-DashboardSummary-Step45.sql`. It stops when step 45
   is not installed ("nothing to roll back"). On success it prints `Step 45 rolled back: the two new objects are
   dropped; spr_GetDashboardMeetings, spr_GetDashboardApprovals and spr_GetDashboardActionItems are again the texts of
   steps 44 and 43, letter for letter (SHA-1 compared).` If a new object is still there it ends with "Step 45 is not
   fully rolled back: [n] of its two new objects are still there. ..."; if a restored text differs it says so and tells
   the Consultant. The Check script then reads step 45 Missing. The step 44 Rollback must not be run before it: it
   refuses with "Step 45 is installed ... Run the step 45 Rollback (BMMS-Rollback-DashboardSummary-Step45.sql) first,
   then this script. Nothing was changed." The Fix, Rollback, Rollback again (refused), Fix, Fix again sequence was
   checked on BMMS_Test (Database/README.md). With the new build and no step 45 the cards and the Action Items card
   show their "could not be loaded" messages.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup (there is
no Test script on `BMMS`), then deploys the build. Steps 44 and earlier come first there.

A new database step needs the tester's baseline brought up to date before the tester runs (fixture committee QA9
was added in step 45; the fixture check has 39 checks; tester run of 2026-11-15, dashboard pack 388 checks PASSED);
see 10-Testing-and-Release.

Drawn from: Database/BMMS-Fix-DashboardSummary-Step45.sql (guards, messages), BMMS-Rollback-DashboardSummary-Step45.sql
(guards, messages), BMMS-Rollback-AgendaWaitingFor-Step44.sql (diff), BMMS-Check-InstalledSteps.sql (diff),
Database/README.md (section Step UN6c2b, "What to run where").

## Installing step 46 on a test database

A worked example with the step 46 scripts (step UN6d: the Followup page saves, decided on the server). The server is
`<server>` and the database is `BMMS_Test`. The step adds two procedures, spr_SaveFollowupActionText and
spr_SaveFollowupConfirmed. It replaces nothing (spr_UpdateActionItem of step 31 is not changed, so a re-run of step 31
does not touch step 46), changes no data and grants nothing (the application login holds EXECUTE on the schema). Run
the SQL before you deploy the build: the build calls the two procedures. The earlier build keeps working with step 46
installed.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 45 should read Installed and step 46
   Missing.
2. Back up the database as for any step ("Safe way to install any step").
3. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-FollowupSave-Step46.sql`). It has no
   `USE` line; select the database first. It stops with "Nothing was changed." when the database name does not start
   with BMMS, or when step 45 or an earlier object it needs is missing ("The steps are installed in order: run them
   first, then this script.").
4. On success it prints `Database: BMMS_Test` and then `Step 46 installed: spr_SaveFollowupActionText and
   spr_SaveFollowupConfirmed are new; spr_UpdateActionItem is not changed (FollowupSave-Step46).` If a procedure lacks
   the marker it ends with "Step 46 is not complete: [n] of 2 procedures carry the marker FollowupSave-Step46. Read the
   messages above and run the script again."
5. Run BMMS-Check-InstalledSteps.sql again. Step 46 should read Installed, 2 of 2 markers.
6. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-FollowupSave-Step46.sql`. All
   numbered checks must PASS (56 checks, run of 2026-11-15 on BMMS_Test). Then run BMMS-Test-UnicodeText-Step31.sql
   (41), BMMS-Test-DashboardAlerts-Step43.sql (128) and BMMS-Test-DashboardSummary-Step45.sql (66); they pass with step
   46 installed.
7. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-FollowupSave-Step46.sql`, then `pwsh -NoProfile -File
   Tests\_runner\Setup-Quality.ps1` (see "The tester's baseline after a new database step").
8. Deploy the build, then make the browser checks of Database/README.md (section Step UN6d).
9. To undo: the build first (or at the same time), then `Database/BMMS-Rollback-FollowupSave-Step46.sql`. It stops when
   neither procedure exists ("nothing to roll back"); a second run is therefore refused. On success it prints `Step 46
   rolled back: spr_SaveFollowupActionText and spr_SaveFollowupConfirmed are dropped; spr_UpdateActionItem (step 31) is
   still installed.` If a procedure is still there it ends with "Step 46 is not fully rolled back: [n] of its two
   procedures are still there. ..."; if spr_UpdateActionItem is missing it says so and tells the Consultant to run
   step 31 again. The Check script then reads step 46 Missing. With the new build and the Rollback run, every Save and
   Submit of the Followup page shows its "could not be saved" message and saves nothing. The Fix, Fix again,
   Rollback, Rollback again (refused), Fix sequence was checked on BMMS_Test (Database/README.md).

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup (there is
no Test script on `BMMS`), then deploys the build. Steps 42 to 45 come first there.

Drawn from (step 46): Database/BMMS-Fix-FollowupSave-Step46.sql (guards, messages, read in full),
BMMS-Rollback-FollowupSave-Step46.sql (guards, messages, read in full), BMMS-Check-InstalledSteps.sql (diff),
Database/README.md (section Step UN6d, "What to run where").

## Installing step 47 on a test database

A worked example with the step 47 scripts (step FU1: a confirmed followup becomes final). The server is `<server>` and
the database is `BMMS_Test`. The step adds the table Action_Item_Status_History and two procedures (spr_ReopenFollowup,
spr_GetFollowupList), and replaces spr_SaveFollowupActionText and spr_SaveFollowupConfirmed (step 46) and
spr_DeleteUserByUserId (step 39), with the new texts keeping the older markers. It stops unless step 46 is installed.
It grants nothing (the application login holds EXECUTE on the schema). Install step 47 and deploy the FU1 build
together: the build of step UN6d cannot Submit with step 47 (its Submit is refused, nothing saved), and the FU1 build
cannot list the followups without step 47 (spr_GetFollowupList is missing, so View goes to the error page).

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 46 should read Installed and step 47
   Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-FollowupFinal-Step47.sql`). On success it
   prints "Step 47 installed: ..." (the exact text is in the script).
3. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-FollowupFinal-Step47.sql`. All 95
   numbered checks must PASS (run of 2026-11-16). Then run BMMS-Test-ResetDatabase.sql (40), BMMS-Test-UnicodeText-Step31.sql
   (41), BMMS-Test-DashboardAlerts-Step43.sql (128), BMMS-Test-DashboardSummary-Step45.sql (66), BMMS-Test-UserDelete.sql
   (75) and BMMS-Test-UserHistory-Step39.sql (58).
4. Run BMMS-Check-InstalledSteps.sql again. Step 47 should read Installed, 6 of 6 markers; step 46 Installed, 2 of 2.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-FollowupFinal-Step47.sql`, then `pwsh -NoProfile -File Tests\_runner\Setup-Quality.ps1`.
6. Deploy the build together with step 47, then make the browser checks of Database/README.md (section Step FU1).
7. To undo: roll back the build first, then run `Database/BMMS-Rollback-FollowupFinal-Step47.sql`. It puts back the step
   46 texts of the two Followup procedures and the step 39 text of spr_DeleteUserByUserId, drops spr_ReopenFollowup and
   spr_GetFollowupList, and keeps the table with its rows. The Check script then reads step 47 Partly, 1 of 6, and step 46
   Installed. A second run is refused. Roll back step 47 before step 46: the step 46 Rollback refuses while step 47 is
   installed. After the Rollback, deleting a user who has history rows is refused by the foreign key (an error, nothing
   deleted).
8. Re-run rule: re-running step 46 removes step 47 from the two Followup procedures (Partly, 4 of 6), and re-running step 2,
   6, 10, 13 or 39 removes it from spr_DeleteUserByUserId (Partly, 5 of 6): run step 47 again.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup (there is no
Test script on `BMMS`), then deploys the build. Steps 42 to 46 come first there.

Drawn from (step 47): Database/README.md (section Step FU1, "What to run where", the Fix, Rollback and re-run texts as
described there), BMMS-Check-InstalledSteps.sql (diff), Tests/README.md (diff). The three step 47 scripts were not read
line by line.

## Installing step 48 on a test database

A worked example with the step 48 scripts (step FU2a: a confirmed followup is final on the Dashboard too). The server is
`<server>` and the database is `BMMS_Test`. The step adds the function fn_DashboardActionItemScope and replaces
fn_DashboardActionItems, spr_GetDashboardActionItems, spr_OpenDashboardActionItem and spr_SaveDashboardActionText (the new
texts keep the markers of steps 43 and 45; only spr_GetDashboardActionItems keeps that of step 45). It stops unless steps 43,
45 and 47 are installed, and when one of the four replaced texts is neither the text it was built from (SHA-1) nor the
step 48 text. It grants nothing (the application login holds EXECUTE on the schema). Install step 48 and deploy the FU2a
build together: the result sets of the three read procedures have seven more columns (35 instead of 28), and the
build of step FU1 does not know the Reason 26 that spr_SaveDashboardActionText now gives for a confirmed item.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Steps 43, 45 and 47 should read Installed and
   step 48 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DashboardFollowupFinal-Step48.sql`). On
   success it prints "Step 48 installed: ..." (the exact text is in the script).
3. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-DashboardFollowupFinal-Step48.sql`. All
   43 numbered checks must PASS (run of 2026-11-16). Then run BMMS-Test-DashboardAlerts-Step43.sql (128),
   BMMS-Test-AgendaWaitingFor-Step44.sql (120), BMMS-Test-DashboardSummary-Step45.sql (66) and
   BMMS-Test-FollowupFinal-Step47.sql (95). The Test scripts of steps 43 and 45 expect the step 48 results by the
   step 48 marker (see chapter 10).
4. Run BMMS-Check-InstalledSteps.sql again. Step 48 should read Installed, 5 of 5 markers; steps 43 and 45 Installed.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-DashboardFollowupFinal-Step48.sql`.
6. Deploy the build together with step 48, then make the browser checks of Database/README.md (section Step FU2a).
7. To undo: roll back the build first, then run `Database/BMMS-Rollback-DashboardFollowupFinal-Step48.sql`. It puts back
   the step 43 and 45 texts of the four objects letter for letter (SHA-1 checked) and drops fn_DashboardActionItemScope. The
   Check script then reads step 48 Missing and steps 43 and 45 Installed. A second run is refused. Roll back step 48
   before step 45 or 43: their Rollbacks refuse while step 48 is installed.
8. Re-run rule: re-running step 43 or 45 removes step 48 from the objects it replaces (Partly in the Check script): run
   step 48 again.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup (there is no
Test script on `BMMS`), then deploys the build. Steps 42 to 47 come first there.

Drawn from (step 48): Database/README.md (section Step FU2a, "What to run where"), BMMS-Check-InstalledSteps.sql (diff),
the guards named in the Rollback scripts of steps 43 and 45 (diff). The three step 48 scripts were not read line by line.

## Installing step 49 on a test database

A worked example with the step 49 scripts (step FU2b: the Followup reports show who confirmed or reopened each followup).
The server is `<server>` and the database is `BMMS_Test`. The step adds the function fn_FollowupStatusLatest and the procedures
spr_GetFollowupReport and spr_GetFollowupByDepartmentReport, and replaces spr_GetFollowupList and spr_ReopenFollowup of step 47
(the new texts keep the step 47 marker and add the step 49 marker). It stops unless steps 41, 47 and 48 are installed, and when
one of the two replaced texts is neither the step 47 text (SHA-1) nor the step 49 text. It grants nothing (the application login
holds EXECUTE on the schema) and changes no data; it is safe to run again. Install step 49 and deploy the FU2b build together:
the build reads the two new procedures.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Steps 41, 47 and 48 should read Installed and
   step 49 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-FollowupReports-Step49.sql`).
3. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-FollowupReports-Step49.sql`. All 33
   numbered checks must PASS. Then run BMMS-Test-ReportAccess-Step41.sql (44), BMMS-Test-DashboardAlerts-Step43.sql (128),
   BMMS-Test-AgendaWaitingFor-Step44.sql (120), BMMS-Test-DashboardSummary-Step45.sql (66), BMMS-Test-FollowupFinal-Step47.sql
   (95) and BMMS-Test-DashboardFollowupFinal-Step48.sql (43). The Test script of step 47 orders its old-query copy by the step 49
   marker (see chapter 10).
4. Run BMMS-Check-InstalledSteps.sql again. Step 49 should read Installed, 5 of 5 markers; step 47 Installed, 6 of 6.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-FollowupReports-Step49.sql`.
6. Deploy the build together with step 49, then make the browser checks of Database/README.md (section Step FU2b).
7. To undo: roll back the build first, then run `Database/BMMS-Rollback-FollowupReports-Step49.sql`. It checks that the two
   procedures are the step 49 (or step 47) texts, puts the step 47 texts back letter for letter (SHA-1 checked) and drops the
   three new objects. The Check script then reads step 49 Missing and step 47 Installed. A second run is refused.
8. Re-run rule: re-running step 47 puts back its two texts (the Check script reads step 49 Partly, 3 of 5): run step 49 again.
   The Rollback of step 47 refuses while step 49 is installed. A re-run of step 46 needs step 47 first, then step 49.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup (there is no
Test script on `BMMS`), then deploys the build. Steps 42 to 48 come first there.

Drawn from (step 49): Database/BMMS-Fix-FollowupReports-Step49.sql (header and guards), Database/README.md (section Step FU2b,
"What to run where"), BMMS-Check-InstalledSteps.sql (diff), BMMS-Rollback-FollowupFinal-Step47.sql (diff).

## Installing step 50 on a test database

A worked example with the step 50 scripts (step UN6e: three nonclustered indexes for the Dashboard lists). The server is
`<server>` and the database is `BMMS_Test`. The step creates the indexes IX_Alert_User_Map_UserId_StatusId,
IX_Alert_Master_SourceType_SourceTypeId and IX_Agenda_MeetingId (chapter 04, "Indexes added by step 50") and nothing else: no
primary key, table, procedure or function, and no data. It is installed after step 49 and stops otherwise. The build of the step
does not need it, so either order with the build works.

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 49 should read Installed and step 50 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-Indexes-Step50.sql`). It prints "Created ..." three
   times. Run it again: "already present" three times. It stops, creating nothing, when an index of the same name on that table
   has another definition (it never drops it) or when another index there has the same first key column.
3. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-Indexes-Step50.sql`. All 9 numbered checks
   must PASS. Then run the Test scripts of steps 42 (71), 43 (128), 44 (120), 45 (66), 47 (95), 48 (43) and 49 (33).
4. Run BMMS-Check-InstalledSteps.sql again. Step 50 should read Installed, 3 of 3 markers, every other row unchanged.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-Indexes-Step50.sql`.
6. Deploy the build, then make the browser checks of Database/README.md (section Step UN6e). After the deployment no browser
   cache has to be cleared for a stylesheet change: the stylesheet links carry a version stamp that is renewed when the
   application restarts (chapter 05, "Stylesheet version stamp (step UN6e)"); Ctrl+F5 is a fallback only.
7. To undo: `Database/BMMS-Rollback-Indexes-Step50.sql` drops the three indexes, and only when each has the step 50 definition (it
   refuses otherwise and drops nothing). The Check script then reads step 50 Missing. A second run is skipped. The build can be
   rolled back on its own.
8. Re-run rule: step 50 has no procedure text, so re-running the Fix script of an earlier step does not remove the indexes and
   step 50 keeps reading Installed. If an index is missing or was changed by hand, run step 50 again.

On `BMMS`, the Consultant runs the Check script, the Fix script and the Check script again after the backup (there is no Test
script on `BMMS`), then deploys the build. Steps 42 to 49 come first there.

Drawn from (step 50): Database/BMMS-Fix-Indexes-Step50.sql (header), Database/README.md (section Step UN6e, "What to run where"),
BMMS-Check-InstalledSteps.sql (diff).

## Installing step 51 on a test database

A worked example with the step 51 scripts (step RA1d: the session check). The server is `<server>` and the database is
`BMMS_Test`. The step creates one read-only procedure, spr_GetUserAccessState (chapter 04), and nothing else. It is installed after
step 50 and needs steps 18, 39 and 40. Unlike step 50 the order with the build matters: INSTALL THE STEP BEFORE THE BUILD. The
build reads the procedure on every signed-in request; without it every signed-in request fails closed and shows the safe error
page. The build is not run against a database that is at an earlier step than 51 (the real BMMS database on the Work Laptop is at
step 37).

1. Check the state. Select `BMMS_Test` and run BMMS-Check-InstalledSteps.sql. Step 50 should read Installed and step 51 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-SessionCheck-Step51.sql`). It prints "Step 51
   installed" and may be run again. It stops, changing nothing, when step 18, 39 or 40 is missing.
3. Run the Test script on `BMMS_Test` only, in a new query window: `Database/BMMS-Test-SessionCheck-Step51.sql`. All 18 numbered
   checks must PASS. Then run the Test scripts of steps 39 (58), 40 (43) and the user scripts (UserProtection-Stage1 142,
   UserStatus-Stage2a 50, UserStatus-Stage2b 63, SystemAccount-Stage3 51).
4. Run BMMS-Check-InstalledSteps.sql again. Step 51 should read Installed, 1 of 1 markers, every other row unchanged.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-SessionCheck-Step51.sql`.
6. Deploy the build. App_Data/PageAccessLog.txt (since step LR1 the monthly file PageAccessLog-yyyy-MM.txt) then also receives SESSION-ENDED and SESSION-CHECK-ERROR lines (chapter 08).
7. To undo: roll back the build first, then run `Database/BMMS-Rollback-SessionCheck-Step51.sql`, which drops the procedure and
   refuses when it is not installed. The Check script then reads step 51 Missing.
8. Re-run rule: no earlier script contains the procedure, so re-running the Fix script of an earlier step leaves step 51 Installed.

Drawn from (step 51): Database/BMMS-Fix-SessionCheck-Step51.sql (header), Database/README.md (section Step RA1d, "What to run
where"), BMMS-Check-InstalledSteps.sql (diff).

## Installing step 52 on a test database

A worked example with the step 52 scripts (step MR1: a Manager stays needed while items routed to him wait). The server is
`<server>` and the database is `BMMS_Test`. The step replaces four objects (chapter 04, "Step 52 (MR1)") and changes no table or
data. It needs steps 39, 44 and 51. The build (message texts in UserMgr.cs and MeetingMgr.cs) follows the script (Database/README.md
step order: Fix, then the build); a new build on a database without step 52 gets the step 39 message for Reason 24.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Step 51 should read Installed and step 52 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-ManagerRelease-Step52.sql`). It prints
   "Step 52 installed". It stops, changing nothing, when one of the four texts is neither the installed text it was built from nor
   already the step 52 text, or when step 39, 44 or 51 is missing.
3. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-ManagerRelease-Step52.sql`. All 28 numbered checks must PASS. Then
   the Test scripts of steps 20 (56), 35 (28), 39 (59) and 44 (120); their open meetings are now dated ahead and their expected
   values are those of step 52.
4. Run BMMS-Check-InstalledSteps.sql again. Step 52 should read Installed, 4 of 4 markers, every other row Installed.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-ManagerRelease-Step52.sql`.
6. To undo: roll back the build first, then run `Database/BMMS-Rollback-ManagerRelease-Step52.sql`. It puts the four texts of steps
   39 and 44 back letter for letter (SHA-1 compared) and refuses when step 52 is not installed.
7. Re-run rule: the Fix scripts of steps 39 and 44 stop while step 52 is installed and name the Rollback script. Re-running the
   Fix script of 2, 3, 6, 10, 13, 14, 16, 17, 18, 20, 21, 29, 30, 31, 35 or 42 brings back an older text of one of the four
   objects: step 52 reads Partly; run step 52 again. Before the guard, a re-run of the step 44 Fix script on BMMS_Test replaced the
   texts of steps 45 and 52; it was repaired by running the Fix scripts of steps 45, 48 and 52 again, and the 213 module texts were
   compared with BMMS_Quality (only the four of step 52 differ).
8. Backlog: before an install-all script runs every Fix in order, audit the re-run guard of every Fix script (a guard that
   accepts "already this step's text" by its marker can replace a later step's text; Database/README.md, Known items).
9. Not on the Work Laptop's BMMS (step 37), and on BMMS only after steps 38 to 51 are installed there and a backup is taken.

Drawn from (step 52): Database/README.md (section Step MR1, "What to run where", the repair of BMMS_Test, Known items),
BMMS-Check-InstalledSteps.sql (diff).

## Installing step 53 on a test database

A worked example with the step 53 scripts (step UD1b: any Manager of the item's department approves). The server is `<server>` and
the database is `BMMS_Test`. The step creates two objects, replaces 18 (chapter 04, "Step 53 (UD1b)"), adds four columns and
back-fills alert rows for the items that wait. It needs steps 39, 44 and 52. The build (the new messages, the new parameter of the
route procedure) follows the script; a new item of a User on a database without step 53 raises an error that names the Fix script (the route procedure has no
RouteNote column).

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Step 52 should read Installed and step 53 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DepartmentApprovers-Step53.sql`). It prints the
   back-fill counts (rows added, rows opened again, waiting items without an alert, reported only) and "Step 53 installed: 20 objects
   carry DepartmentApprovers-Step53; the columns HandledReason, HandledBy, HandledOn and RouteNote are in place." It stops, changing
   nothing, when step 39, 44 or 52 is missing, or when one of the 18 texts is neither the installed text it was built from nor already
   the step 53 text. The back-fill runs as the first active Admin other than the system account; when there is none the objects are
   installed, the script ends with an error that says the back-fill did NOT run, and it is run again once an Admin is active.
   Run it a second time: it adds nothing.
3. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-DepartmentApprovers-Step53.sql`. All 70 numbered checks must PASS
   (it works in one transaction that it rolls back). Then the older Test scripts, whose expected values follow step 53 (the Tests
   of steps 16, 31, 36 and 37 date their one meeting 10 days ahead, as the Tests of steps 20 and 35 did in step 52).
4. Run BMMS-Check-InstalledSteps.sql again. Step 53 should read Installed, 21 of 21 markers (the 20 objects and the columns).
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-DepartmentApprovers-Step53.sql`.
6. To undo: roll back the build first, then run `Database/BMMS-Rollback-DepartmentApprovers-Step53.sql`. It puts the 18 texts back
   letter for letter (SHA-1 compared) and drops the two new objects. It keeps the four columns, their checks and key, and the rows
   step 53 marked or added. It ends with two counts: the alert rows of items at AC held by active Managers who are not Managers of
   the item's department, and the items at AC that no active Manager could decide. Read both (Chapter 04 explains them). The Check
   script then reads step 53 at 1 of 21.
7. Re-run rule: the Fix scripts of steps 20, 24, 36, 37, 43 and 52 and the Rollback scripts of steps 36, 37, 39, 43, 44 and 52 stop
   while step 53 is installed. A re-run of the Fix script of step 13, 16, 17, 18, 31 or 35 brings back an older text of one of the 18:
   step 53 reads Partly; run step 53 again.
8. Not on the Work Laptop's BMMS (step 37), and on BMMS only after steps 38 to 52 are installed there and a backup is taken.

Drawn from (step 53): Database/BMMS-Fix-DepartmentApprovers-Step53.sql (header, guards, closing messages), Database/README.md
(section Step UD1b, "What to run where"), BMMS-Check-InstalledSteps.sql (diff), the Fix and Rollback scripts of steps 20, 24, 36,
37, 39, 43, 44 and 52 (diff: the guards), the Test result as given. The Rollback and Test scripts of step 53 were not read line
by line.

## Installing step 54 on a test database

A worked example with the step 54 scripts (step UD1c: lists for Managers with several departments). The server is `<server>` and
the database is `BMMS_Test`. The step creates seven objects and replaces three (chapter 04, "Step 54 (UD1c)"); it adds no table,
column or key and changes no data. It needs steps 33, 39, 52 and 53. The build follows the script: the pages call the new
procedures (the Department filter of Agenda Entry, the reports, the Reporting Person list of User Master).

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Step 53 should read Installed and step 54 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-ManagerScope-Step54.sql`). It prints "Step 54
   installed". It stops, changing nothing, when step 33, 39, 52 or 53 is missing, or when one of the three texts is neither the
   installed text it was built from nor already the step 54 text. It can be run again.
3. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-ManagerScope-Step54.sql`. All 42 numbered checks must PASS (part 2
   works in one transaction that it rolls back). Then `BMMS-Test-ManagerDepartment-Step33.sql` (check 3 follows
   fn_ManagerDepartments since step 54) and the other older Test scripts.
4. Run BMMS-Check-InstalledSteps.sql again. Step 54 should read Installed, 10 of 10 markers.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-ManagerScope-Step54.sql`. The fixture also has a new account, qa_manager4; when the fixture
   script changes, Setup-Quality.ps1 is run again instead of Update-Baseline.ps1 (chapter 10, "Upkeep after a new database step").
6. To undo: roll back the build first, then run `Database/BMMS-Rollback-ManagerScope-Step54.sql`. It puts the three texts back
   letter for letter (SHA-1 compared at its end), drops the seven new objects and refuses when step 54 is not installed. There is
   no data to undo. Then run the Check script: step 54 reads Missing.
7. Re-run rule: the Fix and Rollback scripts of steps 33 and 53 stop while step 54 is installed and name the Rollback of step 54.
   A re-run of the Fix script of step 13, 16, 17, 18, 31 or 35 brings back an older text of spr_AddEditAgendaByManager or
   spr_AddEditUser: steps 53 and 54 read Partly; roll step 54 back, redo the step 53 notes, then run step 54 again.
8. Not on the Work Laptop's BMMS (step 37), and on BMMS only after steps 38 to 53 are installed there and a backup is taken.

Drawn from (step 54): Database/README.md (section Step UD1c, "What to run where"), BMMS-Check-InstalledSteps.sql (diff), the
guards of the Fix and Rollback scripts of steps 33 and 53 (diff), the Test result as given.

## Installing step 55 on a test database

A worked example with the step 55 scripts (step IU1: inactive users and the Admin role in mails, action item rows and Reset
Password). The server is `<server>` and the database is `BMMS_Test`. The step creates three objects (fn_FunctionalUsers,
spr_GetMeetingCommitteeMailId, spr_GetResetPasswordMail) and replaces three (spr_AddEditMeeting, spr_AddEditCommittee,
spr_MinutesFinalizeByMeetingId; chapter 04, "Step 55 (IU1)"); it adds no table, column or key and changes no data. It needs steps 23,
53 and 54. The build follows the script: the Meeting, Committee and Reset Password pages call the two new procedures.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Step 54 should read Installed and step 55 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-InactiveUsers-Step55.sql`). It prints "Step 55
   installed". It stops, changing nothing, when step 23, 53 or 54 is missing, or when one of the three texts is neither the installed
   text it was built from nor already the step 55 text. It can be run again. Then install the build.
3. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-InactiveUsers-Step55.sql`. All 48 numbered checks must PASS (part 2
   works in one transaction that it rolls back). Then the older Test scripts; three of them (BMMS-Test-SystemAccount-Stage3.sql
   check 45, BMMS-Test-FK-Procedures.sql check 17, BMMS-Test-UserStatus-Stage2b.sql check 51) expect, while step 55 is installed,
   that the Admin role gets no action item row.
4. Run BMMS-Check-InstalledSteps.sql again. Step 55 should read Installed, 6 of 6 markers.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-InactiveUsers-Step55.sql` (chapter 10, "Upkeep after a new database step").
6. To undo: roll back the build FIRST (the new pages call the two new procedures), then run
   `Database/BMMS-Rollback-InactiveUsers-Step55.sql`. It puts the three texts back letter for letter (SHA-1 compared at its end),
   drops the three new objects and refuses when step 55 is not installed. There is no data to undo. Then run the Check script: step
   55 reads Missing.
7. Re-run rule: the Fix scripts of steps 23 and 53 and the Rollback script of step 53 stop while step 55 is installed. A re-run of
   the Fix script of step 8, 15, 16, 17, 18 or 21 brings back an older text: step 55 reads Partly; tell the Consultant.
8. Not on the Work Laptop's BMMS (step 37), and on BMMS only after steps 38 to 54 are installed there and a backup is taken. Before
   a fresh install, check that every user has an address of his own: an Admin who shares an address with other users receives
   their mails.

Drawn from (step 55): Database/README.md (section Step IU1, "What to run where" and Known items), BMMS-Check-InstalledSteps.sql
(diff), the guards of the Fix and Rollback scripts of steps 23 and 53 (diff), the Test result as given.

## Installing step 56 on a test database

A worked example with the step 56 scripts (step GM1a: the Governance Matrix and the governance change log). The server is `<server>`
and the database is `BMMS_Test`. The step creates the table Governance_Change_Log, the setting row GovernanceLogFrom, 12 functions and 7
procedures, and replaces seven procedure texts (chapter 04, "Step 56 (GM1a)"). It needs steps 39, 53, 54 and 55. The build follows the
script: the new page Report/GovernanceMatrix.aspx and the changed Department Master call the new and replaced procedures.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Step 55 should read Installed and step 56 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-GovernanceLog-Step56.sql`). It prints "Step 56
   installed" and the counts of the back-fill (rows from the history, rows from the audit trail). It stops, changing nothing, when step
   39, 53, 54 or 55 is missing, or when one of the seven texts is neither the installed text it was built from nor already the step 56
   text. It can be run again (the back-fill runs only while the log is empty). Then install the build.
3. Run the Test script on `BMMS_Test` only: `Database/BMMS-Test-GovernanceLog-Step56.sql`. All 49 numbered checks must PASS (part 2
   works in one transaction that it rolls back). Then BMMS-Test-ResetDatabase.sql, which now expects 32 keys to Users, and the older
   Test scripts.
4. Run BMMS-Check-InstalledSteps.sql again. Step 56 should read Installed, 27 of 27 markers.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-GovernanceLog-Step56.sql` (chapter 10, "Upkeep after a new database step").
6. To undo: roll back the build FIRST, then run `Database/BMMS-Rollback-GovernanceLog-Step56.sql`. It puts the seven texts back letter
   for letter (SHA-1 compared at its end) and drops the 19 new functions and procedures; it keeps the table, its rows, its key, the
   DENY and the setting row, so the Check script then reads step 56 Partly, 1 of 27. While it is rolled back with rows in the log a
   user recorded there cannot be deleted (Reason 9) and Reset Database fails and changes nothing: install step 56 again first.
7. Re-run rule: the Fix and Rollback scripts of steps 47 and 54 stop while step 56 is installed. A re-run of the Fix script of step 2, 3,
   6, 10, 13, 16, 18, 21, 29 or 30 brings back an older text: step 56 reads Partly; tell the Consultant.
8. Not on the Work Laptop's BMMS (step 37), and on BMMS only after steps 38 to 55 are installed there and a backup is taken.

Drawn from (step 56): Database/README.md (section Step GM1a, "What to run where"), BMMS-Check-InstalledSteps.sql (diff), the guards of the
Fix and Rollback scripts of steps 47 and 54 (diff), the Test result as given.

## Installing step 57 on a test database

A worked example with the step 57 scripts (step AZ2: no reference to another database, so the database deploys to Azure SQL Database).
The server is `<server>` and the database is `BMMS_Test`. The step replaces two procedure texts, spr_SetOrganisationSettings and
spr_AddEditMemberType (chapter 04, "Step 57 (AZ2)"): the list of the 33 control characters (0 to 31 and 127) was read from
master.dbo.spt_values and is now made by a numbers list inside each procedure. Parameters, result sets, Reasons and messages are
unchanged; there is no change in the build and no data change. It needs step 56. The deploy of BMMS_Test from SSMS had failed with
SQL71562 because of the reference to master.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Step 56 should read Installed and step 57 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DatabaseLocal-Step57.sql`). It stops, changing nothing,
   when the database name is not like BMMS%, when step 56 is not installed, or when the two procedures do not carry the markers of
   steps 19 and 40. It prints "Step 57 installed ..." with the count of references to another database or server, which must be 0.
   That count leaves out one row of spr_SaveFollowupConfirmed (the XML method call x.n.value, which SQL Server lists as a three-part
   name and which names no database). It can be run again.
3. Run the Test script on the test database only: `Database/BMMS-Test-DatabaseLocal-Step57.sql`. All 30 checks must PASS. It names no
   other database, so it also runs on Azure SQL Database. Then the Test scripts of steps 19, 21 and 40.
4. Run BMMS-Check-InstalledSteps.sql again. Step 57 should read Installed, 3 of 3 markers (the two procedures, and no procedure,
   function, view or trigger names another database or server).
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase
   BMMS_Quality -FixScript BMMS-Fix-DatabaseLocal-Step57.sql` (chapter 10, "Upkeep after a new database step").
6. Install order for the machines: the Work Laptop's `BMMS_Test`, then the tester's baseline (step 5), then the Base Laptop's
   `BMMS_Test`, then the redeploy to Azure SQL Database ("Redeploying the Azure copy from a local copy", below). After the redeploy check that the view dbo.vw_spt_values_P (a hand change on
   the Azure copy, not in git) is gone.
7. To undo (not on Azure SQL Database): `Database/BMMS-Rollback-DatabaseLocal-Step57.sql`. It stops when step 57 is not installed and
   on Azure SQL Database, because the restored texts cannot run there. It puts the step 19 and step 40 texts back and prints the
   SHA-256 of both definitions. No build to roll back.
8. Re-run rule: the Fix scripts of steps 19, 21 and 40 and the Rollback script of step 40 still contain master.dbo.spt_values and do
   not stop while step 57 is installed. Run after step 57, they bring the reference back: step 57 reads Partly; run step 57 again.

Drawn from (step 57): Database/README.md (section Step AZ2, "What to run where" and Known items), BMMS-Fix-DatabaseLocal-Step57.sql
(guards and closing lines), BMMS-Check-InstalledSteps.sql (diff), the Test and tester results as given.

## Installing step 58 on a test database

A worked example with the step 58 scripts (step FU3: a confirmed Followup keeps its action item through Update Minutes). The server is
`<server>` and the database is `BMMS_Test`. The step replaces the text of spr_UpdateMinutes (chapter 04, "Step 58 (FU3)") and adds one
read-only procedure, spr_GetConfirmedFollowupMinutes. It needs steps 38 and 47. No table and no data change. Install it and deploy the
FU3 build together: the build reads the new procedure when Update Minutes shows the minutes.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Steps up to 57 should read Installed and step 58 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-ConfirmedDecision-Step58.sql`). It stops, changing
   nothing, when the database name is not like BMMS% or when spr_UpdateMinutes does not carry the markers MinutesDueDate-Step38 and
   DueDateKeep-Step38. It prints "Step 58 installed: spr_UpdateMinutes and spr_GetConfirmedFollowupMinutes (ConfirmedDecision-Step58).
   No data was changed." and can be run again. It grants nothing: the application login holds EXECUTE on the schema dbo.
3. Run the Test script in a new query window on the test database only: `Database/BMMS-Test-ConfirmedDecision-Step58.sql` (36 checks, all
   must PASS; it refuses an open transaction and leaves no row behind). Then the older Test scripts that call spr_UpdateMinutes: steps 16,
   23, 31, 38, 47 (96 checks with step 58, 95 without), 55, Stage2b, Stage3 and FK (chapter 10).
4. Run BMMS-Check-InstalledSteps.sql again. Step 58 should read Installed, 2 of 2 markers, and every other step Installed.
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase BMMS_Quality -FixScript
   BMMS-Fix-ConfirmedDecision-Step58.sql` (chapter 10, "Upkeep after a new database step").
6. Deploy the FU3 build at the same time as step 58. On `BMMS`, install only after steps 38 to 57 are installed there, after the backup.
7. To undo: roll the build back to the one before FU3, run `Database/BMMS-Rollback-ConfirmedDecision-Step58.sql`, then the Check script.
8. Re-run rule: the Fix scripts of steps 6, 16, 17, 18, 23, 31 and 38 contain older texts of spr_UpdateMinutes and do not stop while step 58
   is installed. Run after step 58, they bring the older text back: step 58 reads Partly (1 of 2); run step 58 again.

Drawn from (step 58): Database/README.md (section Step FU3, "What to run where", Results), BMMS-Fix-ConfirmedDecision-Step58.sql (header, guards,
closing lines), BMMS-Check-InstalledSteps.sql (diff), the owner's test result as given.

## Installing step 59 on a test database

A worked example with the step 59 scripts (step UD1d: who is alerted and mailed when a Manager enters a new agenda item). The server is
`<server>` and the database is `BMMS_Test`. The step adds the alert type AMN and the column Alert_User_Map.RowAlertTypeCode, replaces four
procedures and functions and adds the read-only procedure spr_GetManagerItemCreationMailId (chapter 04, "Step 59 (UD1d)"). It needs steps 53,
54, 56 and 58. Install it and deploy the UD1d build together.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Steps up to 58 should read Installed and step 59 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-ManagerNewItem-Step59.sql`). It stops, changing nothing,
   when the database name is not like BMMS%, when a replaced object lacks a marker of the steps it holds, or when Alert_User_Map.HandledReason,
   fn_DepartmentManagers or Alert_Type is missing. It prints "Step 59 installed: ..." and the clean-up counts (rows deleted, rows made AMN, rows left on
   past or finalised meetings, items without a row). On BMMS_Test: 2 creator rows deleted, 1 row made AMN; a second run: 0 in each count. It grants
   nothing: the application login holds EXECUTE on the schema dbo.
3. Run the Test script in a new query window on the test database only: `Database/BMMS-Test-ManagerNewItem-Step59.sql` (40 checks, all must
   PASS; it refuses an open transaction and leaves no row behind). Then the older Test scripts (chapter 10), among them Stage2b (63 checks; "Agenda by
   Manager AMA: active test users" reads 5 0 with step 59) and Step 54 (42 checks; "Answer 6" without the creator with step 59).
4. Run BMMS-Check-InstalledSteps.sql again. Step 59 should read Installed, 6 of 6 markers, and every other step Installed (55 rows).
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase BMMS_Quality -FixScript
   BMMS-Fix-ManagerNewItem-Step59.sql` (chapter 10, "Upkeep after a new database step").
6. Deploy the UD1d build at the same time as step 59. On `BMMS`, install only after steps 38 to 58 are installed there, after the backup.
7. To undo: roll the build back to the one before UD1d, run `Database/BMMS-Rollback-ManagerNewItem-Step59.sql`, then the Check script (step 59
   reads Partly, 1 of 6).
8. Re-run rule: the Fix scripts of the earlier steps that hold one of the four replaced objects contain older texts and do not stop while step 59
   is installed (the Fix scripts of steps 53 and 54 stop by themselves). Run after step 59, they bring the older text back: step 59 reads Partly;
   run step 59 again, after step 58.

Drawn from (step 59): Database/README.md (section Step UD1d, "What to run where", Results), BMMS-Fix-ManagerNewItem-Step59.sql (header, guards,
the clean-up), BMMS-Check-InstalledSteps.sql (diff), the owner's test result as given.

## Installing step 60 on a test database

A worked example with the step 60 scripts (step LR1: log retention). The server is `<server>` and the database is `BMMS_Test`. The step
adds the App_Setting row LogRetentionDays and the procedure spr_SetLogRetentionDays (chapter 04, "Step 60 (LR1)"). It needs step 59. Install it
and deploy the LR1 build together.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Steps up to 59 should read Installed and step 60 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-LogRetention-Step60.sql`). It stops, changing nothing, when
   the database name is not like BMMS%, when step 59 is not installed, or when App_Setting or spr_GetAppSetting of step 16 is missing. It
   prints "Setting LogRetentionDays added with the value 90." (a second run: "already there; its value is kept.") and "Step 60 installed.
   LogRetentionDays = 90." It grants nothing: the application login holds EXECUTE on the schema dbo.
3. Run the Test script in a new query window on the test database only: `Database/BMMS-Test-LogRetention-Step60.sql` (19 checks, all must
   PASS; it refuses the database named BMMS, and rolls back everything it does, identity counters included).
4. Run BMMS-Check-InstalledSteps.sql again. Step 60 should read Installed, 2 of 2 markers, and every other step Installed (56 rows).
5. Bring the tester's baseline up to date: `pwsh -NoProfile -File Tests\_runner\Update-Baseline.ps1 -ConfirmDatabase BMMS_Quality -FixScript
   BMMS-Fix-LogRetention-Step60.sql` (chapter 10, "Upkeep after a new database step").
6. Deploy the LR1 build at the same time as step 60. On `BMMS`, install only after steps 38 to 59 are installed there, after the backup. From
   the first request the page access log is written to the monthly file `App_Data\PageAccessLog-yyyy-MM.txt`; the old `PageAccessLog.txt`
   stays where it is (chapter 09, "Logs": remove it by hand once nothing from before the switch-over is needed). The identity of the
   application pool must be able to delete files in `Log` and `App_Data`, as it already writes them.
7. To undo: roll the build back to the one before LR1, run `Database/BMMS-Rollback-LogRetention-Step60.sql`, then the Check script (step 60
   reads Partly, 1 of 2: the row stays).
8. Re-run rule: no earlier script holds the procedure or the row, so a re-run of an earlier Fix script leaves step 60 Installed.

Drawn from (step 60): Database/README.md (section Step LR1), BMMS-Fix-LogRetention-Step60.sql (header, guards, messages),
BMMS-Check-InstalledSteps.sql (diff), the build checks and the owner's tests of 2026-12-03.

## Installing step 61 on a test database

A worked example with the step 61 scripts (step RD1: Reset Database for a first install). The server is `<server>` and the database is
`BMMS_Test`. The step replaces spr_sys_ResetDatabase only (chapter 04, "Step 61 (RD1)"). It needs step 59 (and, by the run order,
step 60). The script changes no data: it does not reset anything.

1. Check the state. Run BMMS-Check-InstalledSteps.sql on `BMMS_Test`. Steps up to 60 should read Installed and step 61 Missing.
2. Run the Fix script (`sqlcmd -S <server> -d BMMS_Test -I -i Database/BMMS-Fix-DefaultLogins-Step61.sql`). It stops, changing nothing,
   when the database name is not like BMMS%, when a marker of steps 18, 21, 29, 30, 39, 56 or 59 is missing from spr_sys_ResetDatabase,
   or when spr_sys_SetSmtpDefault, Governance_Change_Log or the alert type AMN is missing. It prints "Step 61 installed: ...".
3. Run the Test script in a new query window on the test database only: `Database/BMMS-Test-DefaultLogins-Step61.sql` (26 checks, all must
   PASS; it refuses the database named BMMS, runs the reset inside a transaction that it always rolls back, and puts the identity
   counters back). Then run BMMS-Test-ResetDatabase.sql (40 checks) and BMMS-Test-UserHistory-Step39.sql (59 checks), which now expect
   the step 61 seed. Run all three when nobody uses the test database: the reset locks it for a few seconds.
4. Run BMMS-Check-InstalledSteps.sql again. Step 61 should read Installed, 1 of 1 markers, and every other step Installed (57 rows).
5. Bring the tester's baseline up to date (chapter 10, "Upkeep after a new database step"). For step 61 the fixture changed too, so
   install the Fix on BMMS_Quality and rebuild the baseline with `pwsh -NoProfile -File Tests\_runner\Setup-Quality.ps1 -ConfirmDatabase
   BMMS_Quality` (as done on 2026-12-03).
6. Deploy the RD1 build at any time: only the text of the Reset Database page changed. On `BMMS`, install only after steps 38 to 60 are
   installed there, after the backup. Installing step 61 does not reset BMMS; a reset there is never run.
7. To undo: run `Database/BMMS-Rollback-DefaultLogins-Step61.sql`, then the Check script (step 61 reads Missing). The page text then
   describes a seed that the procedure no longer makes; roll the build back too if that matters.
8. Re-run rule: a re-run of the Fix script of step 3, 18, 21, 29, 30, 39, 56 or 59 brings back an older reset text: run step 61 again.

Drawn from (step 61): Database/README.md (section Step RD1), BMMS-Fix-DefaultLogins-Step61.sql (header, guards, messages),
BMMS-Check-InstalledSteps.sql (diff), the build checks of 2026-12-03 and the owner's tests of 2026-12-04.

## Installing step 70 on a test database

Step 70 (AR1) takes the table rights away from the application's database user: bmms_app leaves
db_datareader and db_datawriter, and is denied EXECUTE on the 26 procedures that no page calls
(chapter 08, "Database rights of the application user"). The site reaches every table through
procedures owned by dbo, so nothing changes on the pages; no build goes with the step. It needs
step 69. The server is `<server>`.

On `BMMS_Test` (the owner runs it, as dbo, each script in a new query window):

1. Take a full backup to a named file first, for example
   `BACKUP DATABASE BMMS_Test TO DISK = N'BMMS_Test_before_AR1.bak' WITH INIT, CHECKSUM;` (SQL Server
   writes it to its default backup folder).
2. Run BMMS-Check-InstalledSteps.sql: step 70 reads Missing, every earlier step Installed.
3. Run BMMS-Fix-AppRights-Step70.sql. It prints a "Done" line for each part, then "Step 70 installed:
   ..." with the number of procedures denied (26), and on SQL Server that db_backupoperator was kept.
   It stops, changing nothing, on the database named exactly BMMS, on an open transaction, without
   step 69, when bmms_app is missing or not linked (it prints the relink line), and when bmms_app or
   public holds a right that reaches tables besides db_datareader and db_datawriter: it names the
   right; take it away by hand (REVOKE for a grant, ALTER ROLE ... DROP MEMBER for a role) and run it again. A stop that ends "Do not install step 70;
   give this message to the developer." means that a procedure would need a table right.
4. Run BMMS-Test-AppRights-Step70.sql: every row PASS; the bmms_site row is SKIPPED (it applies to
   BMMS_Quality only). Run BMMS-Test-ResetAsApp-Step70.sql: 8 rows PASS, and the table named is
   Audit_Trail_Master (Reset Database still fails as bmms_app and changes nothing, owner decision D2).
   Then the older Test scripts as usual.
5. Run BMMS-Check-InstalledSteps.sql again: step 70 Installed, 4 of 4 markers, every step Installed.
6. In the browser, sign in as each role and open the menus, save on a master and on Update Minutes,
   and take a backup with Backup Database: each works as before. Do not run Reset Database.

The tester's baseline takes step 70 with Update-Baseline.ps1 (chapter 10, "Upkeep after a new
database step"); it changes bmms_site on BMMS_Quality the same way.

On the Base Laptop, after BMMS_Test has passed, one of two ways:

- Its database still has step 69 only: take a backup first, then the same order as on BMMS_Test.
- It is restored from a backup of BMMS_Test taken after step 70: the restore already carries the rights
  and the marker. Relink the user (`ALTER USER bmms_app WITH LOGIN = bmms_app`), then run
  BMMS-Check-InstalledSteps.sql (step 70 Installed); Fix 70 is not needed.

On the Azure copy (the owner runs it; engine edition 5), in this order:

1. The Fix scripts of steps 65 to 69, where the Check script shows them missing.
2. BMMS-Fix-AppRights-Step70.sql. The copy was made by BACPAC and has no SSMS diagram procedures, so it
   says that it denied the 19 no-caller procedures of this database (the 26 less the 7 SSMS diagram
   procedures it does not have), and that db_backupoperator was not touched (step SP3a has its own
   script for it, "The rights of bmms_app on Azure").
3. BMMS-Check-InstalledSteps.sql: step 70 Installed.
4. BMMS-Test-AppRights-Step70.sql: 30 rows PASS and three SKIPPED: db_backupoperator and BACKUP DATABASE
   (Backup Database is not offered on Azure) and bmms_site (it applies on BMMS_Quality only).

A client's fresh install: create the application's database user with CONNECT, EXECUTE on schema dbo
and, on SQL Server, db_backupoperator only; never db_datareader, db_datawriter, db_owner or
db_ddladmin. Install the numbered steps in their run order; Fix 70 then adds the DENYs and the
marker (it says "Already so" for the two roles) and the Check script reads step 70 Installed. The
first reset runs once as dbo from SQL Server Management Studio (chapter 09, "First install"). Fix 70
refuses a database named exactly BMMS: on a client database of that name step 70 waits for the later
step that lifts that refusal (Database/README.md, Known items); give the user only the rights above, and
the Check script reads step 70 Missing until then. A client database with another name that starts with
BMMS takes Fix 70 at once.

`BMMS`: not in this step; Fix 70 refuses the database named exactly BMMS (Database/README.md, Known
items).

To undo: run BMMS-Rollback-AppRights-Step70.sql, then the Check script (step 70 Missing). See
"Rolling back a step" for what it puts back.

Drawn from (step 70): Database/README.md (section Step AR1), the headers of the step 70 Fix, Rollback
and Test scripts, BMMS-Check-InstalledSteps.sql (the step 70 rows) and the owner's tests of 2026-12-11
on BMMS_Test.

## Redeploying the Azure copy from a local copy

The Azure copy of BMMS_Test (a database on Azure SQL Database, server `bmmstest.database.windows.net`, user
`bmms_app`) is replaced as a whole by a deploy from a local copy of BMMS_Test that has the steps installed.
Step 57 made the deploy possible (the database no
longer names another database; "Installing step 57 on a test database"), and the redeploy replaces the hand
change of 2026-11-18 on the Azure copy (the view dbo.vw_spt_values_P, not in git; Database/README.md, step
AZ2, "What to run where" point 4 and Known items). The steps below are the owner's statement of 2026-11-28; the
relink in step 2 and step 5 is the line of Database/README.md, step HK1.

1. Restore or take the local copy: the database BMMS_Test with every step installed (run
   BMMS-Check-InstalledSteps.sql on it first; "Checking installed steps").
2. Relink the application user in the local copy:

   ```sql
   ALTER USER bmms_app WITH LOGIN = bmms_app
   ```

   A restore brings the user back without its login (Chapter 02, "After a database is restored"). If the
   user is orphaned, the SSMS task "Deploy Database to Microsoft Azure SQL Database" fails with the error
   SQL71564.
3. Rename the old Azure copy first: the deploy needs the name BMMS_Test to be free on the Azure server. Run in the
   master database of the Azure server:

   ```sql
   ALTER DATABASE BMMS_Test MODIFY NAME = BMMS_Test_<reason>;
   ```
4. Deploy from SSMS: the task "Deploy Database to Microsoft Azure SQL Database" on the local BMMS_Test, to
   the Azure server.
5. Relink bmms_app on the new Azure copy the same way (the same ALTER USER statement, run in the new Azure
   BMMS_Test).
6. Check the new Azure copy:
   - run BMMS-Check-InstalledSteps.sql on it and compare the rows with the local copy (the script has the
     guard `BMMS%`; the database is named BMMS_Test);
   - switch the Base Laptop to the Azure target and read it: `Tools/Switch-Db.ps1 -Show` prints Server and
     Database (Chapter 02, "Switching between Local and Azure" and "Check after a switch"; it is not repeated
     here);
   - sign in as Admin or Controller: the footer shows "Database: [name]", which confirms the name only;
     the Server line of `-Show` confirms which server it is.
   - since step 70 (AR1): run BMMS-Fix-AppRights-Step70.sql on the new Azure copy. When the local copy had
     step 70 it says "Already so: bmms_app: DENY EXECUTE on the 19 no-caller procedures of this database
     (0 added, 19 already there)." ("Installing step 70 on a test database"),
     then the SP3a Change script ("The rights of bmms_app on Azure"): the local copy brings
     db_backupoperator and the object grant on spr_GetDashboardApprovals back to Azure.
7. Practice: drop the renamed old Azure copy only after both the Base Laptop site and the demo have signed in on the
   new copy. Run, also in master:

   ```sql
   DROP DATABASE BMMS_Test_<reason>;
   ```

The connection string of the demo site on App Service is set in the portal and does not change with the
redeploy: "Web application install", point 3. Test 57 may run on the new Azure copy (it names no other
database; Database/README.md, step AZ2). After the redeploy check that the view dbo.vw_spt_values_P is gone
(step 57, point 6).

### Azure SQL firewall

A connection to the Azure server that is refused with the error 40615 ("Client with IP address ... is not
allowed to access the server") means that the client's IP address is not in the rules of the server. Add that
single client IP address on the SQL server `bmmstest`, under Networking, in the Azure portal. Do not open wide
ranges. When that address is no longer used, delete its client IP rule on the same Networking page.

### The rights of bmms_app on Azure (step SP3a)

Three scripts in `Database/`, not numbered steps (no Check script row, no Test script). They are run
by the owner only, in SSMS, in the BMMS database on the Azure server:

1. `BMMS-Azure-AppUserRights-Report.sql` first. It only reads (the engine edition, the user bmms_app,
   its role memberships and explicit permissions, the step 56 DENY rows). Keep its output.
2. `BMMS-Azure-AppUserRights-Change.sql` only after that output has been reviewed. It stops, with
   "Nothing was changed", on a database whose name does not start with BMMS, on any engine edition
   other than 5 (Azure SQL Database) and when bmms_app is missing, so it never changes a local copy.
   It takes bmms_app out of db_backupoperator and revokes the object grant on
   dbo.spr_GetDashboardApprovals. Each part prints "Done" (changed), "Already so" (nothing to change)
   or, for the object grant, "Kept" (not revoked, because bmms_app has no EXECUTE on schema dbo and
   still needs it; send the output to the developer). Keep this output too. After a stop ("Stopped:
   ... Nothing was changed.") nothing was changed: put the cause right and run the Report again.
3. `BMMS-Azure-AppUserRights-Rollback.sql` only to undo the Change script, and only when the Change
   script reported "Done" for both parts: the Rollback always runs both parts and adds whichever right is
   missing. A part reported "Kept" has nothing to undo; a part reported "Already so" was not there
   before, and the Rollback would add it. When only one part was "Done", do not run it: undo that part
   by hand, in the same database, with the one statement the script headers give
   (`ALTER ROLE db_backupoperator ADD MEMBER bmms_app;` for part 1,
   `GRANT EXECUTE ON dbo.spr_GetDashboardApprovals TO bmms_app;` for part 2).

What the scripts change and why is in chapter 08, "Azure SQL Database". The local copies have both
rights (db_backupoperator and the object grant), so a redeploy from a local copy brings them back to
Azure: after each redeploy run Fix 70, then the Report and the Change script (owner, step AR1). Fix 70
does not touch these two rights on Azure; the SP3a Change script does not touch db_datareader,
db_datawriter or the step 70 DENYs.

Drawn from: the owner's statement of 2026-11-28 (WF2c request) for the steps and the firewall rule;
the headers of the three BMMS-Azure-AppUserRights scripts (step SP3a) for the bmms_app part;
Database/README.md (Step AZ2: "What to run where" point 4, Known items; Step HK1: the relink line);
Database/BMMS-Rollback-DatabaseLocal-Step57.sql (the Azure refusal); Chapter 02 (HK1 sections).

## Change record (SX9)

- "Run order" and "Rolling back a step": the rows of step 73, with the Azure order (Fix 71, 72, 73, then the publish).
- The refusal table: the Rollback of step 41 and of step 54 refuse while step 73 is installed.
- "Checking installed steps": 69 rows with step 73. The Test-script count: 68 scripts, 66 on BMMS_Test only.
- The re-run line of step 73.

## Change record (SX8)

- "Run order" and "Rolling back a step": the rows of step 72.
- "Checking installed steps": 68 rows with step 72. The Test-script count: 67 scripts, 65 on BMMS_Test only.
- The re-run line of step 72.
- The Web.config BackupFolder sentence: the System Settings setting comes first since step 72.

## Change record (SX7)

- "Run order" and "Rolling back a step": the rows of step 71 (11 procedures; together with the SX7 build, the database
  first; the Rollback's drop and create of spr_GetTotAmtByMemberId).
- The re-run lines: step 48, 53, 62, 65, 67 or 69 after step 71.
- "Checking installed steps": 67 rows with step 71. The Test-script count: 66 scripts, 64 on BMMS_Test only.

## Change record (AR1)

- "Server prerequisites": the rights of the application login (CONNECT, EXECUTE on schema dbo,
  db_backupoperator on SQL Server, no table right since step 70); the line that it needed DELETE and
  ALTER on the tables for Reset Database is corrected (Reset Database does not work as this login,
  owner decision D2; the first reset runs as dbo); the open point on the backup permission narrowed to
  the live BMMS.
- "Checking installed steps": how step 70 is detected (an extended property and the rights), 66 rows.
- "Run order" and "Rolling back a step": the rows of step 70; the re-run line of step 70.
- New section "Installing step 70 on a test database": BMMS_Test, the Base Laptop, the Azure order
  (Fix 65 to 69, Fix 70, Check, Test 70; 19 DENYs on a BACPAC copy), a client's fresh install.
- "Redeploying the Azure copy from a local copy" and "The rights of bmms_app on Azure": Fix 70 and the
  SP3a Change script after each redeploy.

## Change record (PS1)

- "Run order" and "Rolling back a step": the rows of step 69.
- The re-run lines: Fix 43, Fix 53 and the older scripts of the three mail procedures after step 69.
- The rows of steps 66 to 68 are not in this chapter yet (Database/README.md has them).

## Change record (WF2f)

- "What is installed" and the Check script paragraph: the counts are now those of the catalog export of 2026-11-29 at step 59 (203 stored procedures, 63 foreign keys, 16 check constraints; 55 Check script rows, all Installed); the version line names the same export.
- "Safe way to install any step": new point 5 (the browser check at a site: a tester run and a short manual walk by role) and a sentence that a backup before every step is required.
- "Web application install": the route of the build to a client's server (Release Publish to a folder, copied to the IIS server, connectionStrings.config deleted from the folder before the copy; the Azure demo is a Release Publish) replaces the open point; one clause says the folder's file is the developer's and overwrites the server's file unless deleted (pointer to chapter 08).
- "Rolling back a step": the way back for steps 1 to 31 and D1 (the backup taken before the step) replaces the open point; step 32 is reserved and has no script.
- The two notes that Data-Flow 04-Workflows/06-Release-and-Install.md is a stub or not written are corrected (it was written in WF2e4). The To confirm list no longer holds the way back for steps 1 to 31 or the route of the build.

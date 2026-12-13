# Program to Program: System Settings

- Title: Program to Program: System Settings
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX12 (code only: the No-logo text, the second help line, the logo row); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX8 (database step 72 and code: the new card "Backup folder" (spr_SetBackupFolder, spr_GetBackupFolderSeen); six cards); SX6 (documents only: the page checks RequireRole("admin")); SX2 (code only: the messages in their own card, the scroll position kept, the labels bound to their boxes, the Log files not-valid text repeating the typed value (LR1-1 to LR1-3)); LR1 (step 60: the new section "The Log files card"; the five cards in Scope, Programs involved and Main flow; the rows of spr_SetLogRetentionDays in Refusal paths, Where each rule lives and Tables read and written); WF2f (Tables read and written: the row of spr_SetDepartmentManagerRule); WF2e3 (the cards "Agenda", "Organisation details" and "Organisation logo" written: sections "The Agenda card", "The Organisation details card", "The Organisation logo card"; "Scope", "Programs involved", "Refusal paths", "Where each rule lives", "Tables read and written" and "Drawn from" extended; closes DA-G-014); GM1a (step 56: one paragraph under "Tables read and written"); UD1b (step 53: the setting "Department without an active Manager" is read by the route of a new item); user-ud1a
- Commit: 7748cbc
- Last updated by: SX12, based on 7748cbc (two sentences, one table row); SX10, based on 7dd5b74 (the quoted message texts); SX8, based on 304cf8b (the parts named under Applies to); SX6, based on 25bfb66 (one sentence, one table cell); SX2, based on 06dc583 (the parts named under Applies to); LR1, based on 32a068b (the parts named under Applies to); WF2f, based on 3cd5e12 (one table row); WF2e3, based on dcc4cf8 (the three cards and the extended tables; the card "Department without an active Manager" and the GM1a paragraph were last updated by GM1a, based on 32c619d, and UD1b, based on db1d641, and are kept as they were)
- Status: Draft
- Verified against: for SX12: the step's diff (git diff of 7748cbc against the working tree) with the new BMMSBAL/ReportHeader.cs, and Database/README.md section Step SX12; for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX8: git diff of 304cf8b against the working tree of BMMS/Master/SystemSettings.aspx and .aspx.cs, BMMSBAL/Sql_Backup_Mgr.cs and Utilities.cs, BMMSDAL/UtilitiesDB.cs; Database/BMMS-Fix-MasterOrder-Step72.sql (spr_SetBackupFolder, spr_GetBackupFolderSeen); for SX6: BMMS/Master/SystemSettings.aspx.cs (RequireRole in Page_Load and before each save); for SX2: git diff against 06dc583 of BMMS/Master/SystemSettings.aspx, .aspx.cs and .aspx.designer.cs; owner tests of 2026-12-12 (LR1 passed); for LR1: BMMS/Master/SystemSettings.aspx and .aspx.cs (the card "Log files": LoadLogRetention, btnSaveLogRetention_Click), BMMSBAL/Utilities.cs and BMMSDAL/UtilitiesDB.cs (SetLogRetentionDays), BMMSBAL/LogRetention.cs, Database/BMMS-Fix-LogRetention-Step60.sql; for WF2f: the module texts of spr_SetDepartmentManagerRule and spr_WriteGovernanceChange in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12, Documents/Data-Flow/02-Level1-Modules.md (the Settings matrix, row of spr_SetDepartmentManagerRule); for WF2e3: BMMS/Master/SystemSettings.aspx and .aspx.cs (all handlers and loaders), BMMSBAL/Utilities.cs (App settings region), BMMSBAL/OrganisationDetails.cs (the whole class), BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, AgendaFinalizedMessage), BMMSDAL/UtilitiesDB.cs (the calls), BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, the users of OrganisationDetails.Current (Grep); the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_GetAppSetting, spr_SetAppSetting, spr_SetOrganisationSettings, spr_GetOrganisationSettings, spr_RecordOrganisationLogo, spr_SetDepartmentManagerRule, fn_AgendaChangeRefusal and its callers); Database/BMMS-Fix-MeetingLocks-Step16.sql, BMMS-Fix-OrganisationSettings-Step19.sql, BMMS-Fix-GovernanceLog-Step56.sql (searched: it does not replace spr_SetOrganisationSettings or spr_RecordOrganisationLogo); Documents/System-Manual/06-Configuration-and-Settings.md (sections "Database settings rows" and "System Settings page"); for GM1a: Database/README.md (section Step GM1a), Database/BMMS-Fix-GovernanceLog-Step56.sql (the Reason lines of spr_SetDepartmentManagerRule and spr_SetAppSetting); for UD1b: BMMS/Master/SystemSettings.aspx and .aspx.cs (the card, LoadDeptRule, btnSaveDeptRule_Click), BMMSBAL/Utilities.cs (DeptNoManagerAction), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_AgendaRoute), Database/README.md (section Step UD1b)
- To confirm: nothing open
- Change record (WF2e3): the three other cards written; the Scope line and the CONFIRM line that the other settings were not written removed. The text of the card "Department without an active Manager" and the GM1a paragraph are unchanged. Corrected in the Programs table: the page row now names all four cards. WF2e3 correction (consistency pass): the section "Main flow" repeated the From/To table of the card "Department without an active Manager"; it is now a short overview of the four cards with a pointer to their sections (the table is in the card section); the System-Manual links are in one form. WF2e3: security review Low fixes: the Agenda option values are written as on and off (the validation rule keeps its literal values).

## Scope

This file covers the System Settings page (menu Admin, System Settings) with its six cards: "Agenda" (the setting
AgendaControllerBypass), "Department without an active Manager" (the setting DeptNoManagerAction), "Log files" (the setting
LogRetentionDays, since step LR1), "Backup folder" (the setting BackupFolder, since step SX8), "Organisation details" (twelve
settings saved together) and "Organisation logo" (a file kept by the application, with an audit row). The list of settings, their
lengths and their texts is in `System-Manual/06-Configuration-and-Settings.md, sections "Database settings rows" and "System Settings page"`;
it is not repeated here.

The card "Department without an active Manager": until step 52 it was only stored. Since step UD1b (database step 53) fn_AgendaRoute
reads it when a User saves a new agenda item whose department has no active Manager: Refused (the default) or Sent to the
Controller.

Who can use the page: Admin only. PageAccess.xml lists Master/SystemSettings.aspx for the role admin; the menu shows System Settings in
the Admin menu. The page calls RequireRole("admin") on opening and again before each save (SP3a); every procedure of the page reads the acting user and refuses a role other
than Admin (Reason 4) or a missing or inactive user (Reason 8) before anything is changed.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/SystemSettings.aspx(.cs) | Page | The six cards: "Agenda" (`LoadSettings`, `btnSave_Click`), "Department without an active Manager" with the choices "Refused (default)" and "Sent to the Controller" (`LoadDeptRule`, `btnSaveDeptRule_Click`), "Log files" (`LoadLogRetention`, `btnSaveLogRetention_Click`), "Backup folder" (`LoadBackupFolder`, `btnCheckBackupFolder_Click`, `btnSaveBackupFolder_Click`, both through `BackupFolderAction`), "Organisation details" (`LoadOrganisation`, `btnSaveOrganisation_Click`), "Organisation logo" (`LoadLogo`, `btnUploadLogo_Click`, `btnRemoveLogo_Click`) |
| Utilities.GetAppSetting, Utilities.SetAppSetting, Utilities.SetDepartmentManagerRule, Utilities.SetLogRetentionDays | BAL | Read and save the three single settings |
| Utilities.SetBackupFolder, Sql_Backup_Mgr | BAL | Check or save the backup folder (spr_SetBackupFolder); the page checks of a typed folder (`TypedFolderProblem`), of the saved one (`StoredFolderProblem`) and `IsNetworkFolder` |
| LogRetention | BAL | The range 30 to 730 and the default 90 (`IsValid`, `ParseOrDefault`); takes the saved value into use at once (`Set`) |
| OrganisationDetails | BAL | Reads (`GetSettings`, `Current`), saves (`Save`), checks and stores the logo (`PrepareLogo`, `UploadLogo`, `RemoveLogo`), formats the text printed on the output |
| spr_GetAppSetting | Procedure | One setting with its last change taken from Audit_Trail_Master |
| spr_SetAppSetting | Procedure | Saves AgendaControllerBypass (Admin only), writes the audit row and the governance log row |
| spr_SetDepartmentManagerRule | Procedure | Saves the value (Admin only) and writes the audit row |
| spr_SetLogRetentionDays | Procedure | Saves LogRetentionDays (Admin only, 30 to 730), adds the row when missing, writes the audit row |
| spr_SetBackupFolder | Procedure | Checks, and on Save stores, the backup folder (Admin only); writes the audit row and the governance log row |
| spr_GetBackupFolderSeen | Procedure, internal | Asks SQL Server whether it sees the folder (sys.dm_os_file_exists); only spr_SetBackupFolder calls it |
| spr_GetOrganisationSettings | Procedure | The twelve settings in a fixed order, each with its last change |
| spr_SetOrganisationSettings | Procedure | Saves the twelve settings together (Admin only) and writes the audit rows |
| spr_RecordOrganisationLogo | Procedure | Writes the audit row of a logo upload or removal (Admin only) |
| fn_AgendaChangeRefusal | Inline table function | Reads AgendaControllerBypass for the agenda lock after finalisation |
| fn_AgendaRoute | Inline table function | Reads the value when the department has no active Manager |
| spr_AddEditAgenda, spr_GetAgendaCreationMailId | Procedures | Read the route; refuse with Reason 29 or save with RouteNote 'N' |

## The Agenda card

The card has one choice, "Controller can add, edit and delete agenda items after the agenda is finalized", with the help text
"Applies until the minutes are finalized. Default: on." and the line "Last changed by [name] on [date and time]." The line is the
newest Audit_Trail_Master row of the key AgendaControllerBypass, read by spr_GetAppSetting; no row, no line. With no row in
App_Setting the page shows the choice ticked and the procedures read it as on.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as SystemSettings.aspx.cs
    participant S as spr_SetAppSetting
    participant T as App_Setting, Audit_Trail_Master, Governance_Change_Log
    participant F as fn_AgendaChangeRefusal

    A->>P: ticks or clears the choice, Save
    P->>S: AgendaControllerBypass, on or off, acting user
    S->>T: the role of the acting user
    alt user missing or inactive (Reason 8), role not Admin (Reason 4), setting or value not valid (Reason 3)
        S-->>P: Result 0 and the Reason
        P-->>A: the refusal text
    else accepted
        S->>T: the new value (inserted when there was no row)
        S->>T: when the value changed, one audit row and one governance row (type ST), same transaction
        S-->>P: Result 1
        P-->>A: "The setting "Controller can add, edit ..." was updated (now on)." (or "(now off).")
    end
    P->>P: reloads the choice and the Last changed line (spr_GetAppSetting)
    F->>T: reads the value for a Controller's change after finalisation
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | SystemSettings.aspx | The choice and Save | The Cancel button goes to the Dashboard |
| SystemSettings.aspx | spr_SetAppSetting | The code AgendaControllerBypass, on (ticked) or off, the signed-in user id | Through Utilities.SetAppSetting and UtilitiesDB |
| spr_SetAppSetting | App_Setting | The value | Insert when the row is missing, else update |
| spr_SetAppSetting | Audit_Trail_Master | One row: Audit_Table App_Setting, Key_Field SettingCode, Key_Value AgendaControllerBypass, Field_Name SettingValue, the old and new value, Update_By the acting user | Only when the value changed |
| spr_SetAppSetting | Governance_Change_Log | One row of type ST (setting changed) | Same transaction, only when the value changed; read on the Governance Matrix (15-Governance-Matrix.md) |
| App_Setting | fn_AgendaChangeRefusal | The value, read as on when there is no row | See below |

What it controls: fn_AgendaChangeRefusal is asked by spr_AddEditAgendaByController, spr_DeleteAgendaByAgendaId and
spr_UpdateSubjectNoByAgendaId (bypass allowed) and by spr_AddEditAgenda and spr_AddEditAgendaByManager (bypass not allowed), and read for
the page by spr_GetAgendaLockByMeetingId. When the meeting's minutes are finalized or confirmed it answers Reason 1. When the agenda is
Open it allows the change. Once the agenda is finalized it allows a Controller's add, edit, delete and Subject No change only when the
setting is on; with the setting off a Controller gets Reason 5 with the detail BypassOff, whose message adds "Controller changes after
finalization are switched off in System Settings." to "The agenda for this meeting is finalized, so agenda items can no longer be
added, changed or deleted." A Manager's or a User's save gets Reason 5 with the detail Finalized whatever the setting says. The
Governance Matrix also reads the value as it was on a day (fn_SettingOn). Agenda Entry and Finalisation are in
04-Agenda-Entry-and-Routing.md and 06-Finalisation-and-Mail.md.

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 8 | spr_SetAppSetting | The acting user is missing or inactive | "Your session is no longer valid. Please log in again." |
| 4 | spr_SetAppSetting | The role is not Admin | "Only an Admin can change system settings." |
| 3 | spr_SetAppSetting | The setting is not AgendaControllerBypass, or the value is not '0' or '1' | "The value is not valid." |

## The Department without an active Manager card

This card is also described in the sections Refusal paths, Where each rule lives and Tables read and written below
(unchanged since steps UD1b and GM1a).

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as SystemSettings.aspx.cs
    participant S as spr_SetDepartmentManagerRule
    participant T as App_Setting and Audit_Trail_Master
    participant R as fn_AgendaRoute
    participant U as User saving a new item

    A->>P: chooses Refused or Sent to the Controller, Save
    P->>S: value (refuse or controller), acting user
    S->>T: SettingValue, and the audit row
    S-->>P: Result
    P-->>A: the Saved message
    U->>R: a new item of a department with no active Manager
    T-->>R: SettingValue
    alt refuse
        R-->>U: Route R, Reason 29, "Not saved: the department [department name] has no active Manager. Ask the Admin to nominate a Manager for the department."
    else controller
        R-->>U: Route C with RouteNote N, saved and sent to the Controller
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | SystemSettings.aspx | The choice and Save | The card text: "Used when a new agenda item's department has no active Manager. A change is written to the audit trail." |
| SystemSettings.aspx | spr_SetDepartmentManagerRule | The value, the acting user | Only the two values are sent; anything else is refused (Reason 3) |
| spr_SetDepartmentManagerRule | App_Setting, Audit_Trail_Master | The value, the audit row | |
| SystemSettings.aspx | Admin | The Saved message | "Saved: when a department has no active Manager, a new agenda item will be sent to the Controller. The setting is now in use." or "Saved: when a department has no active Manager, a new agenda item will be refused. The setting is now in use." |
| App_Setting | fn_AgendaRoute | DeptNoManagerAction | Any value other than 'controller' reads as 'refuse'; read only when the Reporting Person is not an active Controller and the department has no active Manager other than the creator |
| fn_AgendaRoute | the new item | Route R (refuse) or C with RouteNote 'N' | R: Reason 29; C: the save message and the Created mail add "Sent to the Controller: the department had no active Manager." |

## The Log files card

Since step LR1 (database step 60). The card is shown only when the row LogRetentionDays exists; the box shows the value as
read (`LogRetention.ParseOrDefault`: 90 for a value that is not a whole number from 30 to 730). The site itself reads the value at
its start and uses it to delete old log files (System-Manual/09-Operations-and-Support.md, section "Logs"); this card only changes it.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as SystemSettings.aspx.cs
    participant S as spr_SetLogRetentionDays
    participant T as App_Setting and Audit_Trail_Master
    participant L as LogRetention

    A->>P: the number of days, Save (or Enter in the box)
    P->>P: whole number from 30 to 730?
    alt not valid
        P-->>A: Not saved, the typed value and the range
    else valid
        P->>S: days, acting user
        S->>T: SettingValue (the row added when missing), and the audit row when the value changed
        S-->>P: Result
        P->>L: Set(days) on Result 1
        P-->>A: the Saved message, the card read again
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | SystemSettings.aspx | The number of days and Save | The card text: "The log files on the server (errors and page access). Each day BMMS deletes the files older than this. 30 to 730 days; recommended: 90." The box takes 4 characters; Enter in the box presses this card's Save |
| SystemSettings.aspx | itself | The typed text | Digits only (no sign, space or decimal), 30 to 730; otherwise the not-valid text: "Not saved: \"[what was typed, at most 20 characters and ...]\" is not a whole number of days from 30 to 730. Enter a number from 30 to 730." (HTML-encoded), or for an empty box "Not saved: enter the number of days to keep the log files, from 30 to 730." (`RetentionNotValidMessage`, step SX2; before it "Not saved: enter a whole number of days from 30 to 730.") and nothing is sent |
| SystemSettings.aspx | spr_SetLogRetentionDays | The days, the acting user | The procedure checks the range again (Reason 3) |
| spr_SetLogRetentionDays | App_Setting, Audit_Trail_Master | The value, the audit row | One audit row when the value changed; none for the same value; no governance change log row |
| SystemSettings.aspx | LogRetention | The days | `Set`: the site uses the new value from the next clean-up on |
| SystemSettings.aspx | Admin | The Saved message | "Saved: log files older than [n] days are deleted from now on." and the "Last changed by [name] on [date and time]." line |

## The Backup folder card

Since step SX8 (database step 72). The card is shown only when the row BackupFolder exists. Backup Database reads the value on every
backup (Sql_Backup_Mgr.GetBackupFolder: this value, else the Web.config key BackupFolder, else SQL Server's default backup folder;
System-Manual/09-Operations-and-Support.md, "The backup folder"); this card only checks and changes it.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as SystemSettings.aspx.cs
    participant S as spr_SetBackupFolder
    participant F as spr_GetBackupFolderSeen
    participant T as App_Setting, Audit_Trail_Master, Governance_Change_Log

    A->>P: the folder, Check folder (or Enter) or Save
    P->>P: RequireRole admin, then TypedFolderProblem (length, characters, network, full path, inside the site)
    alt refused on the page
        P-->>A: Not accepted (nothing was saved), or the network text
    else accepted
        P->>S: folder, acting user, CheckOnly 1 or 0
        S->>S: acting user (8, 4), length, characters, network, full path (Reason 3)
        S->>F: the folder (not for '')
        F-->>S: IsFolder 1, 0, or no answer
        alt Save, the folder found or ''
            S->>T: SettingValue, when it changed, one audit row and one governance row (type ST)
        end
        S-->>P: Result, Reason, ReasonDetail
        P-->>A: Folder found / Saved / the refusal, the card read again
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | SystemSettings.aspx | The folder; Check folder or Save | The box takes 200 characters; Enter presses Check folder (the card's default button). No folder picker and no list of the server's folders |
| SystemSettings.aspx | itself | The typed text, trimmed | `TypedFolderProblem`: Length, Characters, Network (\\ or // at the start: refused before the database is asked), NotFullPath, InsideSite |
| SystemSettings.aspx | spr_SetBackupFolder | The folder, the acting user, @CheckOnly | The same checks again; @FromScript is 0 from the page, so a network folder is always Reason 3 'Network' |
| spr_SetBackupFolder | spr_GetBackupFolderSeen | The folder | sys.dm_os_file_exists as the SQL Server service. No answer, an error or a missing function (before SQL Server 2017, Azure SQL Database): 'NotChecked'; not a folder: 'NotFound'; nothing is saved in either case |
| spr_SetBackupFolder | App_Setting, Audit_Trail_Master, Governance_Change_Log | On Save only: the value; when it changed, one audit row (Field_Name SettingValue) and one governance row (type ST, Source 'spr_SetBackupFolder/page') through spr_WriteGovernanceChange | One transaction; the same value writes no row. Check folder writes nothing |
| SystemSettings.aspx | Admin | The message in the card's own box (`UseCardMessage`) | "Folder found: SQL Server sees the folder [folder]. Nothing was saved yet: press Save to use it. ..."; "Saved: backups go to the folder [folder] from the next backup on. ..."; "Saved: no backup folder is set here now. ..."; refusals "Not accepted (nothing was saved): ..." or "Not saved: ..."; the folder HTML-encoded and cut at 200 characters |
| SystemSettings.aspx | Admin | On opening (`LoadBackupFolder`) | The saved value, "Last changed by [name] on [date and time].", the note for a network folder set by the script, and a warning when the saved value is not a full path or is inside the site (`StoredFolderProblem`) |

BMMS-Set-BackupFolder.sql calls the same procedure with @FromScript = 1 as the system account (System-Manual/09-Operations-and-Support.md,
"The backup folder"); a network folder is accepted only that way, by a sysadmin login, and the governance row then names that login.

## The Organisation details card

Twelve text boxes under the heading "Organisation details (printed on notices, minutes, reports and certificates)", and one button,
"Save organisation details". The settings, their lengths and their kinds of characters are in `System-Manual/06-Configuration-and-Settings.md, sections "Database settings rows" and "System Settings page"`. An empty field
is left out of the printed output. When the page loads with an empty Organisation name it shows the notice "Organisation details are not set.
Notices, minutes, reports and certificates print no organisation name or address until you fill them in below."

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as SystemSettings.aspx.cs
    participant O as OrganisationDetails.Save
    participant S as spr_SetOrganisationSettings
    participant T as App_Setting, Audit_Trail_Master
    participant G as spr_GetOrganisationSettings
    participant X as Notices, minutes, reports, certificates, mail headers

    A->>P: Save organisation details
    P->>O: the twelve trimmed values, acting user
    O->>S: the values in the fixed order
    S->>T: the role of the acting user
    alt user missing or inactive (Reason 8), role not Admin (Reason 4)
        S-->>O: Result 0 and the Reason
    else a value not valid (Reason 3, the code of the first value in order)
        S-->>O: Result 0, nothing saved
    else all twelve valid
        S->>T: one audit row for each value that changed
        S->>T: update the changed values, insert a missing row
        S-->>O: Result 1
    end
    O-->>P: the result, and the request's copy is dropped
    P-->>A: "Organisation details saved." or the refusal text
    G->>T: the twelve values and the last change of each
    G-->>X: OrganisationDetails.Current, read once per request
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | SystemSettings.aspx | The twelve values | Trimmed by the page |
| SystemSettings.aspx | OrganisationDetails.Save | The values in the order of OrganisationDetails.SettingCodes, the signed-in user id | |
| OrganisationDetails.Save | spr_SetOrganisationSettings | The twelve values, the acting user | One call; all twelve are saved or none, in one transaction |
| spr_SetOrganisationSettings | Audit_Trail_Master | One row for each value that differs from the stored one (Key_Value the setting code) | Written before the update, in the same transaction; none when nothing differs |
| spr_SetOrganisationSettings | App_Setting | The changed values | A row removed by hand is inserted again |
| spr_GetOrganisationSettings | SystemSettings.aspx | Seq, SettingCode, SettingValue, LastChangedOn, LastChangedBy | The page shows the newest change of the twelve as "Last changed by [name] on [date and time]." |
| spr_GetOrganisationSettings | OrganisationDetails.Current | The twelve values | One read for each request, kept in the request; `Save` drops it |
| OrganisationDetails | Notices, minutes, reports, certificates, mail headers | The name, short name, term, sign-off, office label and address lines, phone, fax, e-mail | PDF headers and the sitting-fee certificate (PDF_Reports, PDFUtilities, PdfFonts), the HTML reports and the Followup report pages (Reports, FollowupActionTaken), the notice and Followup mail header (MailHeaderRowHtml), the Agenda Approval and Notice PDFs. An empty term reads "Company"; an empty sign-off reads the name |

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 8 | spr_SetOrganisationSettings | The acting user is missing or inactive | "Your session is no longer valid. Please log in again." |
| 4 | spr_SetOrganisationSettings | The role is not Admin | "Only an Admin can change system settings." |
| 3 | spr_SetOrganisationSettings | The first value in the fixed order that is too long, holds a control character or a character the database code page cannot hold, or has the wrong kind of characters (letters and spaces for the term, digits for the PIN code, the phone and fax characters, one e-mail address) | "Not saved: [field label with its limit] is not valid. Line breaks and characters outside Windows-1252 are not allowed." The typed values stay in the boxes |

The save writes Audit_Trail_Master rows only. It writes no Governance_Change_Log row: the procedure was not replaced by step 56, and
the log's setting rows are for the two settings above (type ST).

## The Organisation logo card

Heading "Organisation logo (printed at the top of PDFs and reports)". It shows the current logo, or "No logo is set: printed output
shows the organisation name and address without a logo.", a file chooser and the buttons "Upload logo" and "Remove logo" (a confirm box "Remove the
organisation logo?"). The help text says "PNG, JPEG or GIF, at most 500 KB and 1000 x 300 pixels. It is stored as a PNG." A second help line
(step SX12) says "The logo prints at the top left of every report, at most 18 mm high and 50 mm wide, next to the organisation
name and address. Best: a landscape logo about 3 times as wide as it is high, at least 600 x 180 pixels, PNG with a
transparent background. A smaller logo is enlarged and looks blurred."

The logo is a file, not a database row: ~/Files/Branding/report-logo.png (a fixed name). The database holds only the audit row.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as SystemSettings.aspx.cs
    participant O as OrganisationDetails
    participant S as spr_RecordOrganisationLogo
    participant T as Audit_Trail_Master
    participant F as report-logo.png

    A->>P: Upload logo (a file)
    alt no file chosen
        P-->>A: "Choose an image file first."
    else a file
        P->>O: the bytes, acting user
        O->>O: PrepareLogo checks the bytes
        alt the checks fail
            O-->>P: the refusal text, nothing recorded
        else the checks pass
            O->>S: "Upload", the file detail, acting user
            S->>T: the role of the acting user
            alt Reason 8 or 4
                S-->>O: Result 0
                O-->>P: the refusal text, no file written
            else accepted
                S->>T: one audit row
                S-->>O: Result 1
                O->>F: the PNG is written to a temporary file, then put in place
                O-->>P: "Logo saved ([detail])."
            end
        end
    end
    A->>P: Remove logo
    P->>O: acting user
    alt no logo file
        O-->>P: "No logo is set."
    else a logo
        O->>S: "Remove", acting user
        S->>T: one audit row (Result 1)
        O->>F: the file is deleted
        O-->>P: "Logo removed."
    end
    P-->>A: the message, the card shows the new state
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | SystemSettings.aspx | The image file, or Remove | Only the bytes are used: the file name and the type the browser sends are ignored |
| SystemSettings.aspx | OrganisationDetails.UploadLogo, RemoveLogo | The bytes, the signed-in user id | |
| OrganisationDetails.PrepareLogo | the bytes | The checks | At most 500 KB; a PNG, JPEG or GIF that decodes as such; its own structure complete (chunks and checksums of a PNG, markers of a JPEG, blocks of a GIF); at most 1000 x 300 pixels; re-drawn and stored as a PNG |
| OrganisationDetails | spr_RecordOrganisationLogo | "Upload" with the file detail (for example "PNG 600 x 120, 18 KB"), or "Remove" | The audit row is written first |
| spr_RecordOrganisationLogo | Audit_Trail_Master | One UP row: Audit_Table App_Setting, Key_Value OrganisationLogo, Field_Name LogoFile, New_Value "Uploaded: [file detail]" or "Removed" | No Governance_Change_Log row |
| OrganisationDetails | report-logo.png | The PNG written (a temporary file replaced into place), or the file deleted | Only after Result 1 |
| report-logo.png | Printed output | The logo | Every Print, PDF and Word output shows it in the one print header when the file exists and can be read (ReportHeader, step SX12); the Word file holds a copy |

The refusal texts of the checks, as the code has them: "Choose an image file first.", "The logo is larger than 500 KB.", "The logo
must be a PNG, JPEG or GIF image.", "The file is not a valid image (it is damaged or incomplete).", "The file is not a valid image.", "The
logo must be at most 1000 x 300 pixels (this one is [width] x [height])." The procedure's refusals show "Your session is no longer
valid. Please log in again." (Reason 8), "Only an Admin can change system settings." (Reason 4) and "Record Not Saved" (any other Reason,
for example Reason 3 for an action other than Upload or Remove). A refusal shows in the warning style, a success in the success style.

## Main flow

The page has six cards and each card is saved by its own button and its own procedure; there is no common save. Each procedure checks the acting user first (Reason 8, then Reason 4) and writes only what its card holds.

```mermaid
flowchart TB
    A(["Admin on System Settings"])
    C1["Agenda card: spr_SetAppSetting"]
    C2["Department without an active Manager card: spr_SetDepartmentManagerRule"]
    C5["Log files card: spr_SetLogRetentionDays"]
    C6["Backup folder card: spr_SetBackupFolder"]
    C3["Organisation details card: spr_SetOrganisationSettings"]
    C4["Organisation logo card: spr_RecordOrganisationLogo"]
    A --> C1
    A --> C2
    A --> C5
    A --> C6
    A --> C3
    A --> C4
```

The flow, the messages and the tables of each card are in the sections "The Agenda card", "The Department without an active Manager card", "The Log files card", "The Backup folder card", "The Organisation details card" and "The Organisation logo card" above.

Since step SX2 (LR1) each card shows its messages in its own box, just above its buttons: each handler calls `UseCardMessage` with the card's `divMsg...` and `spanMsg...` (Agenda, DeptRule, LogRetention, Organisation, Logo), and `MsgHide` hides the bar above the cards and all five boxes. The bar above the cards still shows the "Organisation details are not set" note. The page keeps its scroll position after a postback (`MaintainScrollPositionOnPostBack`), and the 14 text labels are `asp:Label` controls with `AssociatedControlID`, so a click on a label puts the cursor in its box.

## Refusal paths

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 29 | spr_AddEditAgenda | A new item of a User whose department has no active Manager, with the setting on Refused | "Not saved: the department [department name] has no active Manager. Ask the Admin to nominate a Manager for the department." (on Agenda Entry) |
| 4, 8 | spr_SetDepartmentManagerRule | Only an Admin may save; an invalid acting user | "Not saved: only an Admin can change system settings." / the acting-user message (SystemSettings.aspx.cs) |
| 3 | spr_SetDepartmentManagerRule | The value is not 'refuse' or 'controller' | "Not saved: the value is not valid." |
| 8, 4, 3 | spr_SetAppSetting | See "The Agenda card" | "Your session is no longer valid. Please log in again.", "Only an Admin can change system settings.", "The value is not valid." |
| 8, 4, 3 | spr_SetLogRetentionDays | An invalid acting user; not an Admin; NULL or a value outside 30 to 730 | "Your session is no longer valid. Please log in again.", "Not saved: only an Admin can change system settings.", the not-valid text of the page check (Reason 3 shows the same text, step SX2) |
| 8, 4, 3 | spr_SetBackupFolder | See "The Backup folder card"; Reason 3 with ReasonDetail Length, Characters, Network, NotFullPath, NotFound or NotChecked | "Your session is no longer valid. Please log in again.", "Not saved: only an Admin can change system settings.", the texts of that card |
| 8, 4, 3 | spr_SetOrganisationSettings | See "The Organisation details card" | The texts of that card |
| 8, 4, 3 | spr_RecordOrganisationLogo | See "The Organisation logo card" | The texts of that card |
| none | The page, PageAccessModule | A role other than Admin | The "Access denied" page (HTTP 403) before the page runs |

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| The two values and the default refuse | `LoadDeptRule`, `btnSaveDeptRule_Click` | spr_SetDepartmentManagerRule; fn_AgendaRoute |
| What each value does to a new item | `CheckNewItemRoute` (Agenda.aspx.cs) | fn_AgendaRoute, spr_AddEditAgenda |
| The card text | SystemSettings.aspx | none |
| Admin only for the page | PageAccess.xml, the menu and RequireRole("admin") on opening and before each save (SP3a) | The Reason 8 and 4 check of each of the five procedures |
| The log retention range 30 to 730 and the default 90 | `btnSaveLogRetention_Click`, LogRetention (`IsValid`, `ParseOrDefault`) | spr_SetLogRetentionDays (Reason 3) |
| The backup folder: a full drive path, at most 200 characters, outside the site, a folder SQL Server sees; a network folder only from the script | `TypedFolderProblem`, `StoredFolderProblem` (Sql_Backup_Mgr) | spr_SetBackupFolder (Reason 3), spr_GetBackupFolderSeen (the lookup); the inside-the-site check is in the page only |
| The Agenda option, on or off, default on | `LoadSettings`, `btnSave_Click` | spr_SetAppSetting; fn_AgendaChangeRefusal (no row reads as on) |
| The twelve values, their lengths and characters | The text boxes' MaxLength, `FieldLabel` | spr_SetOrganisationSettings (the checks and the first invalid code) |
| All twelve saved or none | none | spr_SetOrganisationSettings (one transaction) |
| The logo size, type, structure and dimensions | OrganisationDetails.PrepareLogo | none |
| The logo is stored as a PNG with a fixed name | OrganisationDetails.UploadLogo | none |
| The audit row comes before the file is written or deleted | OrganisationDetails.UploadLogo, RemoveLogo | spr_RecordOrganisationLogo |
| The text printed from the twelve values (empty fields left out, the term defaults to "Company") | OrganisationDetails (the formatting members) | spr_GetOrganisationSettings |
| The last change line of each card | `LoadSettings`, `LoadDeptRule`, `LoadLogRetention`, `LoadOrganisation` | spr_GetAppSetting, spr_GetOrganisationSettings (the newest Audit_Trail_Master row) |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_SetDepartmentManagerRule | Users, Roles (the acting user), App_Setting, and Department (through spr_WriteGovernanceChange, for the department name of the log row) | App_Setting, Audit_Trail_Master, Governance_Change_Log (through spr_WriteGovernanceChange) |
| fn_AgendaRoute | App_Setting, Users, Roles, Department, and fn_DepartmentManagers | none |
| spr_GetAppSetting | App_Setting, Audit_Trail_Master, Users | none |
| spr_SetAppSetting | Users, Roles, App_Setting | App_Setting, Audit_Trail_Master, Governance_Change_Log (through spr_WriteGovernanceChange) |
| fn_AgendaChangeRefusal | Users, Roles, Meeting, App_Setting | none |
| spr_GetOrganisationSettings | App_Setting, Audit_Trail_Master, Users | none |
| spr_SetLogRetentionDays | Users, Roles, App_Setting | App_Setting, Audit_Trail_Master |
| spr_SetBackupFolder | Users, Roles, App_Setting | App_Setting, Audit_Trail_Master, Governance_Change_Log (through spr_WriteGovernanceChange) |
| spr_GetBackupFolderSeen | Users, Roles, sys.dm_os_file_exists | none |
| spr_SetOrganisationSettings | Users, Roles, App_Setting | App_Setting, Audit_Trail_Master |
| spr_RecordOrganisationLogo | Users, Roles | Audit_Trail_Master |
| OrganisationDetails.UploadLogo, RemoveLogo | none | The file ~/Files/Branding/report-logo.png |

Since step GM1a (database step 56) spr_SetDepartmentManagerRule, like spr_SetAppSetting, also writes one row of change type ST (setting
changed) into Governance_Change_Log when the value changed, in the same transaction; a save that changes nothing writes no row. The
row is read on the Governance Matrix page (Data-Flow/03-Program-to-Program/15-Governance-Matrix.md). The System Settings page, its messages
and the audit row are unchanged.

## Change record (WF2f)

- Tables read and written, row of spr_SetDepartmentManagerRule: the Reads now name Users and Roles (the acting user) and Department (read through spr_WriteGovernanceChange for the department name of the log row); the Writes now name Governance_Change_Log (through spr_WriteGovernanceChange), as the matrix row of the procedure in 02-Level1-Modules does. The row said App_Setting only.

## Drawn from

BMMS/Master/SystemSettings.aspx (the cards) and .aspx.cs (LoadSettings, btnSave_Click, LoadDeptRule, btnSaveDeptRule_Click, LoadLogRetention,
btnSaveLogRetention_Click, LoadOrganisation, btnSaveOrganisation_Click, FieldLabel, LoadLogo, btnUploadLogo_Click, btnRemoveLogo_Click), BMMSBAL/Utilities.cs, BMMSBAL/LogRetention.cs,
BMMSBAL/OrganisationDetails.cs, BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, AgendaFinalizedMessage),
Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_AgendaRoute), Database/BMMS-Fix-MeetingLocks-Step16.sql and the catalog text of
spr_SetAppSetting, spr_GetAppSetting and fn_AgendaChangeRefusal, Database/BMMS-Fix-OrganisationSettings-Step19.sql and the catalog texts of
spr_SetOrganisationSettings, spr_GetOrganisationSettings and spr_RecordOrganisationLogo (step 57 text), Database/BMMS-Fix-GovernanceLog-Step56.sql,
Database/BMMS-Fix-LogRetention-Step60.sql, Database/README.md (sections Step UD1b and Step LR1), `System-Manual/06-Configuration-and-Settings.md, sections "Database settings rows" and "System Settings page"`.

# Program to Program: Reset Database

- Title: Program to Program: Reset Database
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SP1 (database step 63: the sign-in failure table cleared, the six default users marked to change the password at the first sign-in, new sign-in stamps; the forced change now made by the server); UI3c (the breadcrumb "Admin / Reset Database"); RD1 (step 61: the card text on the default users, the seed by group (one department, one default user per role, one committee), the error raised again with RAISERROR, the first install as dbo); WF2e3 (the whole file: Scope, Programs involved, Main flow, Refusal paths, Where each rule lives, Tables read and written, Drawn from); user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SP1, based on 86bdaf8 (the default users and the first sign-in; the sessions of other users; the tables written); UI3c, based on 26471a2 (the breadcrumb); RD1, based on 4b97448 (the parts named under Applies to); WF2e3, based on dcc4cf8
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SP1: Database/BMMS-Fix-SignIn-Step63.sql (spr_sys_ResetDatabase: the clearing list and the seed block read for column names only; no seed value copied), Database/README.md (section Step SP1); for UI3c: the step's diff (git diff of 26471a2 against the working tree) and Database/README.md section Step UI3c; for RD1: BMMS/Master/ResetDatabase.aspx (diff: the card "What a reset does"), Database/BMMS-Fix-DefaultLogins-Step61.sql (the seed block and the CATCH block read for groups and the error text; no seed value copied), Database/README.md (section Step RD1 and Known items), the owner's tests of 2026-12-04 on a throw-away copy; for WF2e3: BMMS/Master/ResetDatabase.aspx and ResetDatabase.aspx.cs (read in full), BMMSBAL/Utilities.cs (ResetDatabase, GetDatabaseName), BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, MeetingChangeReason: the constants 4 and 8), BMMSDAL/UtilitiesDB.cs (ResetDatabase, GetDatabaseName), BMMS/XML/PageAccess.xml, the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_sys_ResetDatabase and spr_sys_SetSmtpDefault read in full for table names and the order of the steps only, fn_GovernanceHistoryStart, columns.txt and foreign-keys.txt for the tables and the cascade of Action_Item_Status_History), Database/BMMS-Fix-GovernanceLog-Step56.sql (the replaced reset text carries GovernanceLog-Step56) and Database/BMMS-Fix-DatabaseLocal-Step57.sql (read at its header and prechecks: it does not replace spr_sys_ResetDatabase), Database/README.md (sections Step 29, Step 30, Step UD1a and the Step FU1 known item on the reset), Documents/System-Manual/04-Database.md (section "Reset Database and backup")
- To confirm: nothing open
- Change record (RD1): the seed by group (one department, one default user per role, the committee Board of Directors), the card text on the default users and their passwords, the error raised again with RAISERROR since step 61, the first install as dbo; no login name copied.
- Change record (WF2e3): the skeleton is written in full; nothing earlier existed. The CONFIRM lines of every section and the old To confirm text are closed. The procedure text was read for table names, the order of its steps and its Reasons only: no seed row, login name, password or hash is copied here. Old wording in System-Manual/04-Database.md (section "Reset Database and backup") is listed in the WF2e3 record, not changed here. WF2e3 correction (consistency pass): the later mention of the protected system account reads "the system account"; the System-Manual link in Drawn from is in one form.

## Scope

This file covers the Reset Database page (Master/ResetDatabase.aspx, Admin menu, breadcrumb "Admin / Reset Database") and the procedure spr_sys_ResetDatabase it calls: who may run it, what the page asks, what the procedure empties,
keeps and re-creates (by group, no values), the one audit row it writes, the end of the session, the refusals and the error path. A reset deletes every record of the working data of the
database it is connected to; it is a tool for a new or test database, never for a database in use (Database/README.md, Step 29).

The procedure is named here and never quoted. The seed rows, the login names and the password hashes of the re-created users are in the procedure text and are deliberately not copied into any document.

## Programs involved

| Program | Part in this flow |
|---|---|
| Master/ResetDatabase.aspx (.cs) | The page: shows the connected database name and the file counts, asks for the name, checks it, runs the reset, ends the session |
| ResetDatabaseConfirm (script in the .aspx) | The browser check of the typed name, then the confirm dialog |
| Utilities.GetDatabaseName, UtilitiesDB.GetDatabaseName | Read DB_NAME() of the connection: the name the Admin must type |
| Utilities.ResetDatabase, UtilitiesDB.ResetDatabase | Business and data layer of the reset; the data layer has its own command with a 300-second command timeout |
| spr_sys_ResetDatabase | The procedure: prechecks, one transaction, clearing, counters, mail default, seeds, one audit row |
| spr_sys_SetSmtpDefault | Called inside the transaction: replaces the mail settings by the safe default |
| MeetingChangeResult (MeetingMgr.cs) | Carries Result, Reason, ReasonDetail; `RefusalMessage` words Reason 8 |
| PageAccessModule | Layer 1: PageAccess.xml opens the page to the role admin |

## Main flow

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as ResetDatabase.aspx.cs
    participant J as ResetDatabaseConfirm script
    participant U as Utilities and UtilitiesDB
    participant S as spr_sys_ResetDatabase
    participant K as spr_sys_SetSmtpDefault
    participant T as The tables of the database
    participant L as Error log

    P-->>A: the page: the connected database name, the file counts per upload folder
    A->>J: the typed name, Reset Database
    J->>J: typed name equals the shown name, capital letters ignored
    alt not equal
        J-->>A: The name you typed is not the name of this database. Nothing was changed.
    else equal
        J-->>A: the confirm dialog
        A->>P: OK, the request is sent and the progress overlay covers the page
        P->>P: administrator check, then the typed name again on the server
        P->>U: ResetDatabase(acting user, typed name)
        U->>S: acting user, typed name, command timeout 300 seconds
        S->>S: prechecks: acting user active, an Admin, typed name is the current database
        alt precheck fails
            S-->>P: Result 0, Reason 8, 4 or 3, nothing changed
            P-->>A: the message of the Reason
        else prechecks pass
            S->>S: save the identity counters
            S->>T: one transaction: clear the tables, child tables first
            S->>T: put the identity counters back to their seeds
            S->>K: replace the mail settings by the safe default
            S->>T: re-create the default rows
            S->>T: one audit row, who reset the database
            S-->>P: Result 1, commit
            P->>P: Session.Clear, Session.Abandon
            P-->>A: redirect to the sign-in page, the page is not drawn
        end
        opt an error or a timeout
            S->>S: roll back, put the saved counters back, raise the error again
            P->>L: the error text
            P-->>A: Nothing was changed. The reset did not run because of an error. Try again. If it happens again, contact BMMS support.
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| ResetDatabase.aspx.cs | Admin | The connected database name (HTML-encoded), the three cards, a table of the upload folders with the number of files each holds | The name comes from `Utilities.GetDatabaseName` (DB_NAME()). The folders are Files/AgendaAttach, AgendaText, MemberPhoto, MemberResume and SqlBackup; the page only counts them |
| Admin | ResetDatabase.aspx | The typed name in the box "Type the database name" | The help text says capital letters do not matter. The box takes at most 128 characters |
| ResetDatabaseConfirm | Admin | The refusal in the page's message bar, or the confirm dialog | Compares the trimmed typed name with the shown name ignoring case; nothing is sent to the server when it differs. The dialog says what is deleted, that organisation settings are kept, that the mail settings are replaced by a safe default, that uploaded files are not removed, and that the Admin signs in afterwards with the default password and chooses a new one |
| ResetDatabase.aspx.cs | itself | The administrator check, the typed name again | `IsAdministrator()` reads the role code of the session; the name is compared again ignoring case (a second check) |
| ResetDatabase.aspx.cs | Utilities.ResetDatabase | Acting user (Session["UserId"]), typed name | Sets `Server.ScriptTimeout` to 330 seconds for this request |
| UtilitiesDB.ResetDatabase | spr_sys_ResetDatabase | @ActingUserId, @ConfirmDatabaseName | Own connection and command, command timeout 300 seconds; one result row Result, Reason, ReasonDetail |
| spr_sys_ResetDatabase | the tables | The clearing, the counters, the mail default, the seeds, one audit row, in one transaction | See "Tables read and written" |
| spr_sys_ResetDatabase | ResetDatabase.aspx.cs | Result, Reason, ReasonDetail | Result 1 ends the session; Result 0 shows a message (see "Refusal paths") |
| ResetDatabase.aspx.cs | Admin | Session.Clear, Session.Abandon, redirect to Default.aspx | The users the session refers to no longer exist. The page does not draw itself again (its Render does nothing for a redirected request), because the master page menu reads the role from the session |

What the page shows while it waits: an overlay with the message "Reset in progress, please wait." and a note that a reset can take a few minutes, that the page must not be closed or reloaded,
and that the sign-in page opens when it is done. On this page only, the browser waits 330 seconds for the answer (`AsyncPostBackTimeout`; the default is 90) and the server lets the request run 330 seconds
(`Server.ScriptTimeout`; the default is 110): both are longer than the 300-second command timeout of the procedure call, so the answer (the sign-in page or a message) reaches the page. If the browser gets no answer
at all, the page shows a message that the page got no answer, that the reset may have finished, and that the Admin should sign in again to check.

## Who can run it

Four layers, the first that fails stops the request:

1. PageAccess.xml: `Master/ResetDatabase.aspx` is opened to the role admin only (PageAccessModule, in Enforce mode a refused request gets the "Access denied" page, HTTP 403).
2. The page, in `Page_Init` before view state is loaded and before any event: `ViewStateUserKey` is bound to the session id; a request without a signed-in user (`Common.IsLoggedIn`) is redirected to the sign-in page; a user whose
   session role code is not admin gets HTTP 403 with the text "Access denied." (`DenyAccess`). The page does not call `PageAccessModule.RequireRole`; it reads the role code of the session, which the session check
   of step RA1d keeps equal to the role in the database on every request (01-Login-and-Session). The button is visible for an administrator only.
3. The button handler checks `IsAdministrator()` again before anything else (defence in depth).
4. The procedure: the acting user must exist and be active (Reason 8), must be an Admin (Reason 4), and the typed name must be the current database (Reason 3). The role and the status are read from the database in the procedure.

Any active Admin may reset, the protected system account included.

## What the page asks

The Admin sees the name of the database the application is connected to and types it into the box. The name is checked three times: in the browser before the dialog opens, on the server after the dialog, and in the procedure
(trimmed, capital letters ignored; Reason 3, ReasonDetail "DatabaseName"). A wrong name is the same message at each place (see the table below). Only after a correct name does the confirm dialog open; only after OK is the request sent.

## Refusal paths

| Case | Where decided | Reason | Message on the page | Changed |
|---|---|---|---|---|
| Not signed in | Page_Init | none | Redirect to the sign-in page | Nothing |
| Not an Admin (session role) | Page_Init, the button handler | none | HTTP 403, "Access denied." | Nothing |
| The typed name differs from the database name | The browser script, the button handler, spr_sys_ResetDatabase | 3 (ReasonDetail DatabaseName) | "The name you typed is not the name of this database. Nothing was changed." | Nothing |
| Acting user missing or inactive | spr_sys_ResetDatabase | 8 | "Your session is no longer valid. Please log in again." (from `MeetingChangeResult.RefusalMessage`) | Nothing |
| The acting user is not an Admin in the database | spr_sys_ResetDatabase | 4 | "Only an Admin can reset the database. Nothing was changed." | Nothing |
| Any other Reason | The button handler | other | The message for the name, as for Reason 3 | Nothing |
| A database error, a timeout or a failed mail default inside the transaction | spr_sys_ResetDatabase (rolls back and raises the error), the button handler | none | "Nothing was changed. The reset did not run because of an error. Try again. If it happens again, contact BMMS support." (error kind; the words since SX10) | Nothing: one transaction, every row rolled back; the identity counters are put back to their saved values |
| The browser gets no answer | The page script | none | A message that the page got no answer and the reset may have finished; sign in again to check | Unknown to the page: the reset may have finished |

The prechecks run before anything is cleared, so a refusal by Reason 8, 4 or 3 changes nothing. An error is written to the error log by the button handler (class ResetDatabase, `btnResetDatabase_Click`); the procedure raises the error again after the rollback (since step 61 with RAISERROR: "Reset Database failed; nothing was changed (all rolled back): error [n]: [message]", the original number and message in the text).
After a refusal or an error the Admin stays signed in. After a success the session is ended.

## What is emptied, kept and re-created

By table group (the procedure names the tables; "Tables read and written" lists them):

| Group | Emptied | Re-created |
|---|---|---|
| Workflow | Agenda items, meetings, committees, members, the member rows of committees and meetings, attendance, minutes, action items (and their followup status history, through the cascading key of the action item), alerts and the alert rows of users, the action item read rows | One committee, Board of Directors (since step 61; two before) |
| Masters and codes | Roles, departments, designations, member types, decision types, subject types, alert types, agenda statuses, the status and sex lookup rows | The default rows of each (since step 61 one department, Admin), member types with their scope, display order and reserved flag, roles with their role codes |
| Users and their history | Users, User_Role and User_Department | The default users: the system account and, since step 61, one default login for each of the other five roles, all in the department Admin; each with one open role row and one open home department row dated the day of the reset, created by the system account |
| Audit | The audit trail of changes, the backup audit, the login audit, the sign-in failure table (since step 63), the governance change log and the mail audit | One audit row (below) |
| Mail settings | The mail settings row | The one safe default row that cannot send real mail (written by spr_sys_SetSmtpDefault inside the transaction) |

Kept: the rows of App_Setting (the organisation settings and logo and the other system settings); the lookup tables the procedure does not name (the state list and the source types); the uploaded files on disk (the page shows how many files each upload folder holds).
After a reset agenda numbers and member codes start again, so a new upload with the same number or code and file name replaces an old file. The page says so; deleting the files is done separately.

Identity counters: the procedure saves every counter first, restarts the counters of the cleared tables after all clearing (a used counter of the tables that TRUNCATE once cleared, of the two history tables and of the governance change log starts again at its seed; the other listed tables restart at zero),
and after a rollback puts every counter back to its saved value. The counter of the followup status history table is not in the procedure's list (Database/README.md, Known items, step FU1).

The default users can sign in with the default password and are then sent to ChangePasswordFirst.aspx (01-Login-and-Session, "Forced change and the first sign-in"). Since step 61 the card
"What a reset does" says that the other default users start with the default password and belong to the department Admin, and that each must get a new password, or be deactivated, before the
site opens to users. Since step 63 the server forces the change: the reset re-creates each of the six default users with MustChangePassword 1 and a new SignInStamp, so the first sign-in of each
reaches only ChangePasswordFirst.aspx until a new password is chosen, and the reset clears the sign-in failure table (Sign_In_Failure). A first install runs the reset once as dbo from SQL Server Management Studio, because as the
application login it stops at its first DBCC CHECKIDENT and changes nothing (System-Manual/09-Operations-and-Support.md, "First install").

## The audit row

Inside the transaction, after the seeds, one row is written to the audit trail of changes (Audit_Trail_Master): the change kind update, the table "Database", the key the database name (cut to the length of the column), the field "Reset",
and a new value "Reset by" followed by the login ID of the acting Admin. The row is made by the system account (the first user re-created by the same reset), because the acting user no longer exists. It is the only row in that table after a reset.
The governance change log starts again from the day of this row (fn_GovernanceHistoryStart reads it; Data-Flow/03-Program-to-Program/15-Governance-Matrix.md).

## The session and the sign-in page

On Result 1 the page runs `Session.Clear()` and `Session.Abandon()`, redirects to Default.aspx and completes the request; the page is not drawn again. The login audit was cleared by the reset, so there is no open login row to close.
Only the Admin's own session is ended by the page. The reset does not touch the sessions of other signed-in users: each is compared with the re-created user rows at its next checked request (01-Login-and-Session); since step 63 the re-created rows carry new sign-in stamps, so every such session ends at that request.

## Where each rule lives

| Rule | C# | Procedure |
|---|---|---|
| Only an Admin opens the page | PageAccess.xml (module); Page_Init and the button handler (IsLoggedIn, IsAdministrator, DenyAccess) | none |
| The acting user is active (Reason 8) and an Admin (Reason 4) | `MeetingChangeResult.RefusalMessage` (Reason 8 text); the handler's text for Reason 4 | spr_sys_ResetDatabase |
| The typed name is the database name (Reason 3) | The script ResetDatabaseConfirm; the button handler (ignoring case); the page shows `Utilities.GetDatabaseName` | spr_sys_ResetDatabase (compares ignoring case with DB_NAME()) |
| The confirm dialog and the progress overlay | ResetDatabase.aspx (OnClientClick text, UpdateProgress template) | none |
| The longer time limits of this page | ResetDatabase.aspx.cs (AsyncPostBackTimeout, Server.ScriptTimeout, 330 seconds), UtilitiesDB.ResetDatabase (command timeout 300 seconds) | none |
| One transaction, nothing changed on an error, the counters put back | The handler catches the error and logs it | spr_sys_ResetDatabase (XACT_ABORT ON, the saved counters) |
| What is emptied, kept and re-created | none | spr_sys_ResetDatabase (App_Setting is not in its list), spr_sys_SetSmtpDefault |
| The one audit row | none | spr_sys_ResetDatabase |
| The session is ended after a success | ResetDatabase.aspx.cs (Session.Clear, Session.Abandon, the redirect) | none |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_sys_ResetDatabase (prechecks) | Users, Roles | none |
| spr_sys_ResetDatabase (clearing, child tables first) | | Deletes the rows of ActionItem_User_Map, Alert_User_Map, Meeting_Member, Committee_Member, Attendance, SysCodeSetting, Audit_Trail_Master, Audit_Trail_SqlBackup, Audit_Trial_Login, Sign_In_Failure (since step 63), Audit_Trail_SendMail, Action_Item (and, through its cascading key, Action_Item_Status_History), Alert_Master, Minutes, Agenda, Agenda_Status, Meeting, Committee, Member, Member_Type, Alert_Type, Decision_Type, Governance_Change_Log, User_Department, User_Role, Users, Department, Designation, Subject_Type, Roles |
| spr_sys_ResetDatabase (counters) | The identity columns of the tables of the database | The counters of the cleared tables |
| spr_sys_SetSmtpDefault | | SMTP_Master (every row replaced by the one safe default row) |
| spr_sys_ResetDatabase (seeds) | | SysCodeSetting, Agenda_Status, Alert_Type, Member_Type, Decision_Type, Subject_Type, Department, Designation, Roles, Users, User_Role, User_Department, Committee |
| spr_sys_ResetDatabase (audit row) | | Audit_Trail_Master (one row) |
| Not touched | | App_Setting, State_Master, Source_Type, the upload files under Files/ |
| ResetDatabase.aspx.cs | The upload folders (a file count each); the error log is written on an error | none in the database |

## Drawn from

BMMS/Master/ResetDatabase.aspx (the cards, the box, the button, the dialog text, the progress overlay, the script ResetDatabaseConfirm and the no-answer handler), BMMS/Master/ResetDatabase.aspx.cs (Page_Init, Page_Load, btnResetDatabase_Click, Render,
BindFileCounts, IsAdministrator, DenyAccess), BMMSBAL/Utilities.cs (ResetDatabase, GetDatabaseName), BMMSBAL/MeetingMgr.cs (MeetingChangeResult.RefusalMessage, MeetingChangeReason), BMMSDAL/UtilitiesDB.cs (ResetDatabase, GetDatabaseName), BMMS/XML/PageAccess.xml,
the catalog of BMMS_Test at step 57 (spr_sys_ResetDatabase and spr_sys_SetSmtpDefault: table names, order, Reasons; fn_GovernanceHistoryStart; foreign-keys.txt), Database/BMMS-Fix-GovernanceLog-Step56.sql (the marker and the clearing of the log), Database/BMMS-Fix-DatabaseLocal-Step57.sql
(its precheck only), Database/BMMS-Fix-DefaultLogins-Step61.sql (the seed groups and the error text), Database/README.md (sections Step 29, Step 30, Step UD1a, Step FU1 known item, Step RD1), `System-Manual/04-Database.md, section "Reset Database and backup"`.

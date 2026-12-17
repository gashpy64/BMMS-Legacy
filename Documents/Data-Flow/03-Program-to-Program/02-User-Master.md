# Program to Program: User Master and History Tables

- Title: Program to Program: User Master and History Tables
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX11 (database step 74 and code: a user's own inactive department or designation on Edit, the page check and Reason 50 on Save and Update, the designation check on Activate); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX3 (code only: A4 the line "Reporting Person cleared: choose one from the new department.": one table row); SX2 (code only: the named Delete confirm; Reset Password: the named confirm, the address read and checked before the reset, the no-valid-address refusal, the mail-failure text without the error log); SX1 (code only: the role-change message, the Department Name of a Manager one per line, the delete success text); SP1 (database step 63: the User ID rule, Reasons 36 and 37, the server password rule on Save, the new user marked to change the password; Reset Password: the mark, the pause ended, the new stamp, the paused line, the messages with the next-sign-in sentence); UI3c (the Delete confirmation "Delete this user? This cannot be undone."); UI3b (the heading of the Reset Password page); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); SF3 (the Reset Password success text); WF2f (Tables read and written: the Reads of spr_AddEditUser); WF2e3 (the new sections "Save: Create and Update", "Role and department history", "Delete", "Activate and Deactivate", "Reset Password (Admin page)", "User protection rules" and "Reasons and messages (all)"; Scope, Programs involved, Where each rule lives, Tables read and written and Drawn from extended); GM1a (step 56: the section "The governance change log (step GM1a)"); UD1c (step 54: the section "The Reporting Person (step UD1c)"); UD1b (step 53: a Manager's role change, removed department or Deactivate, and the closed alerts); user-ud1a
- Commit: 469651e
- Last updated by: SX11, based on 469651e (the parts named under Applies to); SX10, based on 7dd5b74 (the quoted message texts); SX3, based on bb500ff (one table row); SX2, based on 06dc583 (the Delete confirm; Reset Password: the confirm, the order, the messages); SX1, based on 7f10511 (the parts named under Applies to); SP1, based on 86bdaf8 (Save: the checks and the messages; Reset Password: the write and the messages; the Reasons table); UI3c, based on 26471a2 (the Delete confirmation); UI3b, based on f8c38e5 (one sentence); RN1, based on 59d93af (the role name and code); SF3, based on 7aff295 (the Reset Password success text); WF2f, based on 3cd5e12 (the Reads of spr_AddEditUser); WF2e3, based on dcc4cf8; GM1a, based on 32c619d (the GM1a section only; the UD1b and UD1c sections were last updated by UD1c, based on 42cb88c)
- Status: Draft
- Verified against: for SX11: the step's diff (git diff of 469651e against the working tree: BMMS/Master/User.aspx.cs, BMMSBAL/UserMgr.cs), Database/BMMS-Fix-InactiveInUse-Step74.sql (header and spr_AddEditUser), Database/README.md section Step SX11 and the tester run 2026-12-13_202952; for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX3: git diff against bb500ff of BMMS/Master/User.aspx(.cs, .designer.cs), Database/README.md section Step SX3 and the owner's tests of 2026-12-12 on BMMS_Test; for SX2: git diff against 06dc583 of BMMS/Master/User.aspx(.cs), BMMS/Master/ResetPassword.aspx(.cs), BMMSBAL/Common.cs (GridDelete); owner tests of 2026-12-12 (U3/U4 passed); for SX1: git diff against 7f10511 of BMMS/Master/User.aspx, User.aspx.cs and BMMS/CSS/bmms-workbench.css (.wb-dept-list); owner tests of 2026-12-11 (M17 retest passed); for SP1: git diff against 86bdaf8 of BMMS/Master/User.aspx(.cs), BMMS/Master/ResetPassword.aspx.cs, BMMSBAL/UserMgr.cs (Reasons 36 and 37), BMMSBAL/Common.cs (CheckNewPassword); Database/BMMS-Fix-SignIn-Step63.sql (headers of spr_AddEditUser and spr_ResetPasswordByUserId); for UI3c: the step's diff (git diff of 26471a2 against the working tree) and Database/README.md section Step UI3c; for UI3b: the step's diff (git diff of f8c38e5 against the working tree), the page heading in the markup, Database/README.md section Step UI3b; for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2f: the module text of spr_AddEditUser in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12 (no read of User_Role; it writes it); for WF2e3: BMMS/Master/User.aspx and User.aspx.cs (read in full), BMMS/Master/ResetPassword.aspx and ResetPassword.aspx.cs (read in full), BMMS/JScript/Validation.js (UserValidation), BMMSBAL/UserMgr.cs (UserChangeResult, RefusalMessage, DepartmentsMessage, LastManagerMessage, UserChangeReason, the UserMgr methods), BMMSDAL/UserDB.cs (the procedure calls), BMMS/XML/AppSettings.xml (delete_reference), BMMS/XML/PageAccess.xml, the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: the current texts of spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_CheckUserChange, spr_ResetPasswordByUserId, spr_GetResetPasswordMail, spr_GetUserListForUserPage and fn_UserChangeRefusal read in full; indexes.txt, constraints.txt and foreign-keys.txt for User_Role, User_Department, Users, Alert_User_Map and Governance_Change_Log), Database/README.md (sections Step 13, 14, 18, 39 (UD1a), RA1a (step 40) and the Reason list near line 274); for GM1a: Database/BMMS-Fix-GovernanceLog-Step56.sql (comment blocks of the log writers and the replaced procedures), Database/README.md (section Step GM1a); for UD1c: BMMS/Master/User.aspx.cs (diff: LoadMgrController, NotAllowedManagerChosen, PageValidation, the Department change), BMMSBAL/UserMgr.cs (diff), Database/BMMS-Fix-ManagerScope-Step54.sql (fn_ReportingPersonAllowed and spr_GetReportingPersonList read in full; spr_AddEditUser read at its comment block and the two Reason 31 checks), Database/README.md (section Step UD1c); for UD1b: BMMS/Master/User.aspx.cs (diff: the save and the status messages), BMMSBAL/UserMgr.cs (diff: ReleasedMessage, SuccessDetail), BMMSDAL/UserDB.cs (the two procedure calls), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_ManagerReleaseRefusal, spr_SetManagerAlertRows and the comment blocks of spr_AddEditUser and spr_SetUserStatusByUserId read; the long procedure texts not read line by line), Database/README.md (section Step UD1b)
- To confirm: nothing open
- Change record (WF2e3): the UD1b, UD1c and GM1a sections are kept as they were. Corrected: the Scope paragraph said the file covers only the release of a Manager and the history tables were "not written yet"; it now names every flow. The To confirm line and the CONFIRM line of the Scope are closed. The Programs table had only the Manager flow; the rows of the other flows are added. The row "A user who handled an alert row cannot be deleted | the delete message" is kept and made exact in "Delete" (the key refuses the delete and the page shows the Reason 9 text). Code findings are listed in the WF2e3 record, not here. Differs from the RA1a requirement: none found. WF2e3 correction (consistency pass): the Reset Password row to spr_ResetPasswordByUserId no longer names the hashing functions; later mentions of the protected system account read "the system account" (quoted messages and tooltips unchanged). WF2e3: security review Low fixes: the status values of Activate and Deactivate are written as meanings (active, not active); the close reason D, the close reasons C, D and R and the governance codes UA, RC, HC, DA, DR, RP, UV, UD and UX each have their meaning beside the first use.

## Scope

This file covers User Master (Master/User.aspx, Admin only) and the Reset Password page (Master/ResetPassword.aspx, Admin only), and the history tables
User_Role and User_Department they write. It holds: since step UD1b (database step 53), what User Master does when the Admin changes a Manager: a role change away
from Manager, a department removed, a Deactivate, and (the other way) a new Manager, an added department, a role changed to Manager and Activate;
Save (Create and Update); the role and department history rows; Delete and what makes it refuse; Activate and Deactivate in general; the
Reset Password page with its mail; the user protection rules (fn_UserChangeRefusal); and one table of every Reason and message.

Rule 12 (step 39, changed in step 52) stops the change only when no other Manager of the department could
decide the items waiting for him; when it allows it, his waiting alert rows of the department are closed and the page says so.
The protected system account may make these changes (as an Admin).

User Master has no Reset Password button: a password is reset on the separate page Master/ResetPassword.aspx (section "Reset Password (Admin page)").
The sign-in side of passwords is in 01-Login-and-Session; the user's whole life is in Data-Flow/04-Workflows/05-User-Life-Cycle.md.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/User.aspx(.cs) | Page | `btnAdd_Click`, `btnSave_Click` (Create and Update), `PageValidation`, `grvUser_RowCommand` (EditRec, DeleteRec, DeactivateRec, ActivateRec), `grvUser_RowDataBound` (the row buttons by the flags of the list); shows the message |
| Master/ResetPassword.aspx(.cs) | Page | The Admin's reset to the default password and its mail (`btnResetPassword_Click`) |
| UserMgr.AddEditUser, UserMgr.SetUserStatusByUserId | BAL | Call the procedures; `UserChangeResult.ReleasedMessage()` builds the sentence, `SuccessDetail` reads the detail before the Released marker |
| UserMgr.DeleteUserByUserId, UserMgr.CheckUserChange, UserMgr.GetUserListForUserPage | BAL | The delete, the check of one planned change without making it, the list with the Can... flags (the Password column is removed from the list in C#) |
| UserMgr.ResetPasswordByUserId, UserMgr.GetResetPasswordMail | BAL | The password write and the read of the address and status for the Reset Password mail |
| UserMgr.GetUserDepartmentMap, UserMgr.HasUserHistory | BAL | The open department mappings for the page; whether the history tables exist |
| UserChangeResult.RefusalMessage, UserChangeReason | BAL | The text of every refusal, by Reason |
| UserDB.AddEditUser, UserDB.SetUserStatusByUserId, UserDB.DeleteUserByUserId, UserDB.CheckUserChange, UserDB.ResetPasswordByUserId, UserDB.GetResetPasswordMail | DAL | Call the procedures (one result row Result, Reason, ReasonDetail) |
| spr_AddEditUser, spr_SetUserStatusByUserId | Procedures | Rule 12, the history rows, the alert rows, the governance log rows |
| spr_DeleteUserByUserId | Procedure | The delete, its history checks |
| spr_CheckUserChange | Procedure | Reads fn_UserChangeRefusal for one planned change; writes nothing |
| spr_ResetPasswordByUserId, spr_GetResetPasswordMail | Procedures | The password write under the rule of action ResetPassword; the address and status for the mail |
| spr_GetUserListForUserPage | Procedure | The user list with CanEdit, CanChangeRole, CanDelete, CanDeactivate, CanActivate and ManagedCount per row |
| fn_UserChangeRefusal | Scalar function | The one rule for who may change which account (Reasons 8, 7, 1, 4, 2, 3) |
| fn_ManagerReleaseRefusal | Inline table function | What stops a Manager from leaving a department |
| spr_SetManagerAlertRows | Internal procedure | Closes ('N') the waiting rows of the departments he leaves, or gives and re-opens rows |
| fn_DepartmentManagers | Inline table function | The active Managers of a department |
| spr_WriteGovernanceUserChanges, spr_WriteGovernanceChange | Internal procedures | The governance change log rows (see the GM1a section) |

What the page offers (Admin only: PageAccess.xml roles `admin`, and `RequireRole("admin")` first in Page_Load of both pages):

| Action | Page handler | Procedure |
|---|---|---|
| Add, then Save | btnAdd_Click, btnSave_Click with Code "Save" | spr_AddEditUser |
| Edit, then Update | grvUser_RowCommand EditRec (checks spr_CheckUserChange action Edit), btnSave_Click with Code "Update" | spr_AddEditUser |
| Delete | grvUser_RowCommand DeleteRec | spr_DeleteUserByUserId |
| Deactivate, Activate | grvUser_RowCommand DeactivateRec, ActivateRec | spr_SetUserStatusByUserId |
| Reset Password (separate page) | ResetPassword.aspx btnResetPassword_Click | spr_CheckUserChange, spr_ResetPasswordByUserId, spr_GetResetPasswordMail |

The acting user is always the server-side session user (`Session["UserId"]`, 0 when missing; the procedures refuse 0). The row buttons are greyed from the Can... flags
(a tooltip "You cannot edit this user", "You cannot delete this user", "You cannot deactivate this user" or "You cannot activate this user"); this is visual only: the
procedures check again. The system account row is greyed, its Status reads "[Status] (System account)" and the tooltip "Protected system account".

## Main flow

This diagram is the Manager release of step UD1b. The other flows follow in their own sections below.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as User.aspx.cs
    participant B as UserMgr
    participant S as spr_AddEditUser or spr_SetUserStatusByUserId
    participant R as fn_ManagerReleaseRefusal
    participant K as spr_SetManagerAlertRows
    participant T as Users, User_Role, User_Department, Alert_User_Map

    A->>P: Save (role or departments changed) or Deactivate
    P->>B: AddEditUser or SetUserStatusByUserId (user, acting user)
    B->>S: parameters
    S->>R: the Manager and the department he leaves
    R-->>S: the items no other Manager of the department could decide
    alt Reason 24 - such items exist
        S-->>P: Reason 24 with open, past and department counts
        P-->>A: "Not saved: this Manager is still needed." with one line per part and "Nothing was changed."
    else nothing stops it
        S->>T: the user row and the history rows
        S->>K: release his unmarked rows on the items at AC of the departments he leaves
        K->>T: HandledReason N, HandledBy the acting user, HandledOn now, read
        S-->>P: Result 1, detail ending in Released, count and departments
        P-->>A: "User [name] was updated. [n] waiting approval alert(s) of [departments] were closed ..." (full text below)
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | User.aspx | The edited Manager, or Deactivate | Only a Manager's role, departments or status are affected |
| User.aspx | UserMgr | User object and department list, or user id and status | |
| UserMgr / UserDB | spr_AddEditUser, spr_SetUserStatusByUserId | Parameters | One call, one result row |
| spr_AddEditUser, spr_SetUserStatusByUserId | fn_ManagerReleaseRefusal | The Manager, the department or all his departments | Under the lock the procedure takes first |
| fn_ManagerReleaseRefusal | the procedure | Kind P and Q (open and past items nobody else could decide), Kind D (the department's name and its count) | Since step 53 a Manager is stopped only by the items no other Manager of the department could decide |
| spr_AddEditUser, spr_SetUserStatusByUserId | Alert_User_Map | The Manager's unmarked rows on items at AC of the departments he leaves: HandledReason 'N' | Through spr_SetManagerAlertRows (@Release 1); the other Managers keep their rows |
| spr_AddEditUser, spr_SetUserStatusByUserId | Alert_User_Map | For a new Manager, an added department, a role changed to Manager and Activate: unread rows of the items waiting at AC of his departments | His own 'N' or 'M' row is opened again, an 'H' row never; items on open agendas whose meeting date is today or later |
| the procedure | User.aspx | ReasonDetail ending in `\|Released:[n]:[departments]` | `ReleasedMessage()` words it; a successful detail of step 39 or UD1a (MappingsClosed, NotRestored) comes before it |

Messages (BMMS/Master/User.aspx.cs and BMMSBAL/UserMgr.cs): after a save that closed alerts "User [name] was updated. [n] waiting approval alert(s)
of [departments] were closed; the other Managers of the department still have them." (with department mappings closed too: "Saved.
The role changed, so these departments are no longer mapped to the user from today: [departments]." and then the same sentence;
before step SX1: "Saved. Their department mappings were closed today: [departments]."); after a Deactivate "User deactivated.
[the same sentence]". The sentence reads in the singular for one alert ("1 waiting approval alert of [departments] was closed;
the other Managers of the department still have it."). Without closed alerts the messages are those of steps 39 and 52 ("Successfully
Saved", "User deactivated").

## Refusal paths

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 24 | spr_AddEditUser, spr_SetUserStatusByUserId | A role change away from Manager, a removed department or a Deactivate while an item waiting for him could be decided by no other Manager of the department | "Not saved: this Manager is still needed." and one line per part (items still open for approval; items of past meetings whose agenda was never finalized; last active Manager of a department), then "Nothing was changed." |

The refusals of the other flows are in their sections; the full list of Reasons and messages is in "Reasons and messages (all)".
Since step SX2 (M13) a refused Save or Update keeps the form open with the values typed and the message (`btnSave_Click` returns before it closes the panel); only a saved user closes it and reloads the list.

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Rule 12: a Manager is stopped only by items no other Manager of the department could decide | `UserMgr` (the Reason 24 message) | fn_ManagerReleaseRefusal, spr_AddEditUser, spr_SetUserStatusByUserId |
| The waiting rows he leaves are closed, the others keep theirs | `ReleasedMessage` (the words) | spr_SetManagerAlertRows (@Release 1) |
| A new, re-activated or newly mapped Manager gets his rows | none | spr_SetManagerAlertRows (@Release 0), called by both procedures |
| The system account may make these changes | none | spr_SetManagerAlertRows accepts it as the acting user (known and active) |
| A user who handled an alert row cannot be deleted | the Reason 9 text (see "Delete") | FK_Alert_User_Map_HandledBy; spr_DeleteUserByUserId |
| Who may change which account (own account, last Admin and Controller, role, system account, acting user) | `UserChangeResult.RefusalMessage` (the texts) | fn_UserChangeRefusal, called by spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_CheckUserChange, spr_ResetPasswordByUserId, spr_GetResetPasswordMail, spr_GetUserListForUserPage |
| Page and browser checks of Save: required fields, e-mail form, password rule and length (Create), duplicate Login ID, the Reporting Person chosen "(not allowed now)" | User.aspx.cs (`PageValidation`), BMMS/JScript/Validation.js (`UserValidation`) | none (the duplicate Login ID is checked by the page against the list it holds; the procedure and the table have no check or unique key on the Login ID) |
| The list of departments sent (numbers only, existing, active, home included, one only unless Manager) | User.aspx.cs (`DepartmentIdsToSave`) builds it | spr_AddEditUser (Reason 23) |
| The role and department history rows | none | spr_AddEditUser, spr_SetUserStatusByUserId (the filtered unique indexes UX_User_Role_Open, UX_User_Department_Open, UX_User_Department_OpenHome keep one open row) |
| What a delete refuses | `UserChangeResult.RefusalMessage` | spr_DeleteUserByUserId (Reasons 5, 6, 9) |
| The Reset Password mail goes to the stored address of an active user only | ResetPassword.aspx.cs | spr_GetResetPasswordMail |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| fn_ManagerReleaseRefusal | Users, Roles, Agenda, Meeting, Department, User_Department, and fn_AgendaWaitingFor, fn_DepartmentManagers | none |
| spr_AddEditUser | Users, Roles, Department, User_Department, Agenda, Meeting, Alert_Master, Alert_User_Map | Users, User_Role, User_Department, Alert_User_Map, Governance_Change_Log |
| spr_SetUserStatusByUserId | the same | Users (AccountStatus); User_Role and User_Department (since step 39: Deactivate closes the open role and department rows with CloseReason D (closed by a deactivation); Activate opens a new row for the current role and the home department and, for a Manager, for the other departments closed at that deactivation); Alert_User_Map; Governance_Change_Log |
| spr_SetManagerAlertRows | Users, Roles, User_Department, Agenda, Meeting, Alert_Master, Alert_User_Map | Alert_User_Map |
| spr_DeleteUserByUserId | Users, Agenda, Meeting, Meeting_Member, Minutes, Action_Item, Action_Item_Status_History, Committee, Committee_Member, Member, Attendance, Alert_Master, Audit_Trail_Master, Audit_Trail_SendMail, Audit_Trail_SqlBackup, Audit_Trial_Login, Department, Designation, Roles, Alert_Type, Decision_Type, Member_Type, Subject_Type, User_Role, User_Department, Governance_Change_Log | Alert_User_Map, ActionItem_User_Map, User_Department and User_Role (the user's own rows), Users (the row), Governance_Change_Log (one row) |
| spr_CheckUserChange, fn_UserChangeRefusal | Users, Roles | none |
| spr_ResetPasswordByUserId | Users, Roles (through fn_UserChangeRefusal) | Users (Password, UpdatedOn, UpdatedBy) |
| spr_GetResetPasswordMail | Users, Roles | none |
| spr_GetUserListForUserPage | View_Users, Users, Roles (through fn_UserChangeRefusal) | none |

## The Reporting Person (step UD1c)

Since step 54 the Reporting Person ("manager" of a user) must be an active Controller or an active Manager of the user's
department, never the user himself; "- Select -" (none) is always allowed.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as User.aspx.cs
    participant B as UserMgr
    participant SL as spr_GetReportingPersonList
    participant S as spr_AddEditUser
    participant F as fn_ReportingPersonAllowed

    A->>P: choose or change the Department
    P->>B: GetReportingPersonList(acting user, department, edited user, current Reporting Person)
    B->>SL: parameters
    SL->>F: department, edited user
    F-->>SL: active Controllers and the active Managers of the department, not the user
    SL-->>P: rows with Allowed 1, and the current one with Allowed 0 when outside the list
    P-->>A: the list, with - Select - chosen after a Department change and "not allowed now" marked on a current one outside the list
    A->>P: Save
    alt the chosen Reporting Person is one shown "(not allowed now)"
        P-->>A: "Not saved: the Reporting Person must be a Manager of the user's department or a Controller. Choose another, or - Select -."
    else
        P->>S: Create or Update
        S->>F: department, user
        alt Reporting Person not in the list (Reason 31)
            S-->>P: Reason 31, nothing saved
            P-->>A: the same message
        else allowed
            S-->>P: Result 1
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User.aspx.cs (LoadMgrController) | UserMgr.GetReportingPersonList, spr_GetReportingPersonList | Acting user, department, edited user (0 for a new user), current Reporting Person | Admin only: Reason 8 (acting user missing or inactive), Reason 4 (another role), then no rows. Replaces spr_GetMgrControllerByDeptId, which stays in the database and is no longer called |
| spr_GetReportingPersonList | User.aspx.cs | UserId, UserName, LoginName, AccountStatus, RoleCode, Allowed | The page marks Allowed 0 rows " (not allowed now)" and enables the drop-down for every role while one is chosen |
| User.aspx.cs (ddlDepartment change) | the drop-down | "- Select -" | The list is read again for the new department. Since step SX3 (A4), when a Reporting Person had been chosen, the line "Reporting Person cleared: choose one from the new department." shows under the field (spanManagerCleared, class wb-hint, role status, named by aria-describedby on the Reporting Person drop-down, ddlManager); it is not kept in view state, so the next request hides it |
| User.aspx.cs (PageValidation) | the Admin | The refusal message | The form stays open, Save does nothing |
| spr_AddEditUser | fn_ReportingPersonAllowed | The department, the user | Create: the user is not known yet; every Update, also when the Reporting Person is unchanged (strict); Reason 31 |

| Reason | Raised by | Meaning | Message the page shows |
|---|---|---|---|
| 31 | spr_AddEditUser | The Reporting Person is not an active Controller or an active Manager of the user's department, or is the user himself | "Not saved: the Reporting Person must be a Manager of the user's department or a Controller. Choose another, or - Select -." |

fn_ReportingPersonAllowed: the active Controllers other than the system account, and the rows of
fn_DepartmentManagers(department), each without the user himself. Tables read: Users, Roles, and those of
fn_DepartmentManagers (Users, Roles, User_Department). Nothing is written by the list or the function.

## The governance change log (step GM1a)

Since step GM1a (database step 56) spr_AddEditUser, spr_SetUserStatusByUserId and spr_DeleteUserByUserId write one row into
Governance_Change_Log for each thing that changed, in the same transaction as the change and through the internal procedures
spr_WriteGovernanceUserChanges and spr_WriteGovernanceChange: UA user added, RC role changed, HC home department changed, DA Manager
department added, DR Manager department removed, RP Reporting Person changed, UV user activated, UD user deactivated, UX user deleted (OldValue the role, the home
department and the Manager's departments held at the delete). A save that changes nothing writes no row. The rows are read on the Governance
Matrix page, view Change log. Nothing in User Master (the page, UserMgr, UserDB) changed: the page and the messages are as before.
A user who is ChangedBy of a log row cannot be deleted (Reason 6, group "user changes"). The full flow is in
Data-Flow/03-Program-to-Program/15-Governance-Matrix.md.

## Save: Create and Update

`btnSave_Click` in Master/User.aspx.cs. The button reads "Save" after Add (Code "Save", a new user) and "Update" after Edit (Code "Update"). The form: Profile (User Name, Department
or, for the Manager role, Home department with the check list Departments managed, Role, Designation, Reporting Person, Email Id) and Login (User ID, and on Add
Password and Confirm Password). The Reporting Person drop-down is enabled only for the role User, or while a person shown "(not allowed now)" is chosen (the UD1c section).

```mermaid
sequenceDiagram
    participant A as Admin
    participant J as Validation.js UserValidation
    participant P as User.aspx.cs
    participant B as UserMgr
    participant S as spr_AddEditUser
    participant F as fn_UserChangeRefusal
    participant T as Users, User_Role, User_Department
    participant G as Governance_Change_Log

    A->>J: Save or Update
    J-->>A: required fields, e-mail form, password rule and confirmation
    A->>P: the form
    P->>P: PageValidation
    alt password rule broken (Save), duplicate Login ID, a Reporting Person not allowed now, or an inactive Department or Designation (since SX11)
        P-->>A: the message, the form stays open
    else
        P->>B: AddEditUser (user, the department ids, acting user)
        B->>S: parameters
        S->>F: acting user, action Create, or Edit and then RoleChange when the role changes
        alt refused
            S-->>P: Reason 8, 7, 1, 4, 2 or 3
        else allowed
            S->>S: the department list, the Reporting Person, rule 12
            alt Reason 23, 31, 24 or 50
                S-->>P: the Reason and its detail, nothing was changed
            else
                S->>T: the user row and the history rows
                S->>G: one row for each thing that changed
                S-->>P: Result 1 and the detail
            end
        end
        P-->>A: the message, the list read again
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | Validation.js (UserValidation) | The form | In the browser: User Name, Department Name, Role Name, Designation Name, EmailId and its form, LoginName, Password with the character rule and Confirm Password equal to it (messages "[field] is required field" and the rule messages of the script) |
| User.aspx.cs (PageValidation) | the Admin | The messages of the password rule (Save only; Common.CheckNewPassword, System-Manual/08-Security.md, "The password rule"), "Duplicate Login User Id not allowed", the Reporting Person message | Since step SP1 the password follows the server rule (8 to 64 characters, the character rule, the confirmation, not the default password). The duplicate Login ID is compared, ignoring case, with the list held in the page's view state; on Update the edited user is left out of the comparison |
| User.aspx.cs (btnSave_Click) | UserMgr.AddEditUser | Code, UserId, UserName, DepartmentId, DesignationId, ManagerId (Reporting Person), RoleId, EmailId, LoginName, Password (the hash of the typed password on Save, empty on Update), CreatedOn, CreatedBy, UpdatedOn, UpdatedBy (both the acting user), DepartmentIds | DepartmentIds: the home department first, then the ticked ones for a Manager; null when step 39 is not installed or the edited user is inactive (the procedure then keeps the rows). The login box is disabled on Update and the password boxes are not shown |
| UserMgr.AddEditUser | UserDB.AddEditUser, spr_AddEditUser | Parameters | One call, one result row Result, Reason, ReasonDetail |
| spr_AddEditUser | fn_UserChangeRefusal | Action Create (Save) or Edit, and RoleChange when the role really changes (Update) | Reasons 8, 7, 1, 4, 2, 3 (see "User protection rules") |
| spr_AddEditUser | itself | The department list | Reason 23 with ReasonDetail ListNotValid, DepartmentNotFound, OneDepartmentOnly, HomeNotTicked or DepartmentInactive (on Update only for an active user; the list is not used for an inactive user) |
| spr_AddEditUser | itself | The designation, and the home and posted departments (since step 74) | Under the lock (UPDLOCK, HOLDLOCK on the Department and Designation rows, before the user rows): Reason 50 when the designation is inactive, on Save and on an Update that changes the designation (a stored designation is kept as it is); on Save also Reason 23 DepartmentInactive for an inactive home or posted department, also when DepartmentIds is NULL |
| spr_AddEditUser | fn_ReportingPersonAllowed | Department, user | Reason 31 on Create and on every Update (the UD1c section) |
| spr_AddEditUser | itself | The User ID (Save) | Since step 63: Reason 36 when it is empty, longer than 12 characters, or holds a space (also at either end), a full stop, a semicolon or a control character; Reason 37 when another user has it, whatever the capitals or the status (also from the unique index UX_Users_LoginName) |
| spr_AddEditUser | fn_ManagerReleaseRefusal | A Manager who changes role or loses a department | Reason 24 (the UD1b flow above) |
| spr_AddEditUser | Users | Create: a new row with AccountStatus active, CreatedOn and CreatedBy, and since step 63 MustChangePassword 1 (the new user chooses a password at the first sign-in). Update: UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, UpdatedOn, UpdatedBy (since step 63 LoginName is no longer written: the stored User ID is kept) | The password is never written on Update |
| spr_AddEditUser | User_Role, User_Department | The history rows (see the next section) | Same transaction |
| spr_AddEditUser | Alert_User_Map | A new Manager, a role changed to Manager or a department added: the rows of the items waiting at AC of his departments; a Manager leaving: his rows closed | Through spr_SetManagerAlertRows (the UD1b flow) |
| spr_AddEditUser | Governance_Change_Log | UA, RC, HC, DA, DR, RP rows | Only for what changed; a save that changes nothing writes none (the GM1a section) |
| spr_AddEditUser | User.aspx.cs | Result, Reason, ReasonDetail | Result 1: "User [name] was saved." (new) or "User [name] was updated." (since SX10; was "Successfully Saved"), or "User [name] was updated. The role changed, so these departments are no longer mapped to the user from today: [departments]." (a role change away from Manager), with the Released sentence after it when alerts were closed. Result 0 with Reason 0: "Record Not Saved". Result 0 with a Reason: `RefusalMessage("create a user with this role")` on Save, `RefusalMessage("make this change to this user")` on Update |

The page reads the list again after every save and shows the list panel, also after a refusal. The Edit button first runs `spr_CheckUserChange` with action Edit and, if refused, shows
`RefusalMessage("edit this user")` and does not open the form. Since SX11 Edit adds the user's own department or designation
when it is inactive now (it is not in the list of active entries): `AddStoredInactive` puts "[name] (inactive)" at the end of the
list and chooses it (before SX11 Edit threw an error on such a user). PageValidation then reads, fresh from the database
(`GetUserAccessState`, `GetUserByUserId`, `GetDepartmentList(-1)`, `GetDesignationList(-1)`), the user's status and stored
values and the status of the chosen entries (`InactiveChoiceRefusal`): an active entry passes; the stored entry, inactive,
passes for an inactive user and is refused for an active one ("Nothing was saved. [Department or Designation] [name] is
inactive. Choose an active [department or designation], or Deactivate the user first."); any other inactive entry is
refused ("Nothing was saved. [Department or Designation] [name] is inactive. Choose an active [department or
designation]."); an id that is no entry gives the form-not-valid message. The refusals are shown in red and the form stays
open. The Role drop-down is enabled only when the same check with action RoleChange passes (visual: the procedure checks again).
One transaction covers a Create or an Update: an error rolls everything back and is re-raised to the error page.

## Role and department history

Since step 39 (UD1a) every user has history rows in `User_Role` (UserId, RoleId) and `User_Department` (UserId, DepartmentId, IsHome). Users keeps the current RoleId and DepartmentId, so nothing that reads Users changed.

| Column | Meaning |
|---|---|
| EffectiveFrom | The day the row starts (required); the row covers the days from it up to, not including, EffectiveTo (Database/README.md, UD1a) |
| EffectiveTo | Empty while the row is current ("open"); the day the row ended when it is closed |
| CreatedOn, CreatedBy | When the row was opened and the acting user who opened it |
| ClosedOn, ClosedBy | When the row was closed and the acting user who closed it; empty while open |
| CloseReason | Why it was closed: C changed, D deactivated, or R role changed away from Manager. Present exactly when the row is closed (a check constraint) |
| IsHome (User_Department) | The home department, the primary one, marked on exactly one open row |

The filtered unique indexes keep **one open row per value**: one open role row per user, one open row per user and department, one open home department per user.

| Event | History written |
|---|---|
| Create (Save) | One open role row for the role chosen; one open home department row (IsHome); for a Manager one open row for each other department ticked (not home). All dated today, CreatedBy the acting user |
| Update, role changed (active user) | The open role row is closed (EffectiveTo today, ClosedOn now, ClosedBy the acting user, the close reason "changed") and a new open row is written |
| Update, departments changed (active user) | An open department row that is no longer wanted, or whose home flag changes, is closed ("changed"); a wanted department that is not open gets a new open row. A change of the home department closes and reopens the rows whose home flag changes. Only a Manager can have several departments; any other role keeps its home department only |
| Update, role changed away from Manager | His other departments are closed with the close reason "role changed away from Manager" (the home department stays); the page says "User [name] was updated. The role changed, so these departments are no longer mapped to the user from today: [departments]." |
| Update of an inactive user | Only Users changes. The rows stay closed, the department list is not used, and Activate opens the rows |
| Deactivate | Every open role row and every open department row is closed with the close reason "deactivated" |
| Activate | A new role row for the current role (when the user has history and no open role row); the home department row; for a Manager, the other departments closed by the last deactivation that are active now (an inactive one is skipped and named: "Activated. Not restored (department inactive): [departments]"). Refused while the home department is inactive (Reason 23) |
| Delete | The user's own rows go with an otherwise unused user. Rows the user wrote in another user's history (CreatedBy, ClosedBy) make the delete refuse (Reason 6, group "user changes") |
| Reset Database | The rows are cleared and one open role row and one open home department row are written for each default user (13-Reset-Database) |

A user without any history row (inserted directly, as the older Test scripts do) counts as mapped to the department in Users: a row is written only when something changes.
The procedures read the open rows for the Manager checks, the Reporting Person lists, the session check (spr_GetUserAccessState reads the open department rows) and the governance function
fn_GovernanceDeptList; User Master reads the open mappings through spr_GetUserDepartmentMap (the grid shows "[home] (primary)" and then each other department on a line of its own for a user with several; since step SX1, before it one line separated by commas).
The history of a Manager's departments is also what the Governance Matrix reads (15-Governance-Matrix).

## Delete

`grvUser_RowCommand`, command DeleteRec. The button asks "Delete the user [name] ([login])? This cannot be undone." in the browser first (since step SX2 the text names the row: `grvUser_RowDataBound` sets it with `GridDelete.SetConfirm` and `GridDelete.UserRowName`, JavaScript-encoded; before it "Delete this user? This cannot be undone." in the markup). The page calls `UserMgr.DeleteUserByUserId(UserId, acting user)`.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as User.aspx.cs
    participant S as spr_DeleteUserByUserId
    participant F as fn_UserChangeRefusal
    participant T as Users and the user's own rows
    participant G as Governance_Change_Log

    A->>P: Delete, OK in the dialog
    P->>S: UserId, acting user
    S->>F: acting user, user, action Delete
    alt Reason 8, 7, 1, 4, 2 or 3
        F-->>S: the Reason
    else allowed
        S->>S: Reason 5, other users point at the user
        S->>S: Reason 6, history of the user, every group that applies
        alt a Reason is set
            S-->>P: Reason and detail, nothing deleted
        else nothing refers to the user
            S->>T: delete the alert rows, the action item read rows, the user's own history rows and the user
            S->>G: one UX row
            S-->>P: Result 1
        end
    end
    P-->>A: the message, the list read again
```

| From | To | Data | Notes |
|---|---|---|---|
| User.aspx.cs | spr_DeleteUserByUserId | UserId, acting user | Through UserMgr and UserDB. Acting user 0 or missing: Reason 8, no transaction |
| spr_DeleteUserByUserId | fn_UserChangeRefusal | Acting user, user, action Delete | Takes first the lock on the active Admin and Controller rows (rule 2 under concurrency) |
| spr_DeleteUserByUserId | itself | Reason 5 | Another user has the user as Reporting Person (Users.ManagerId), or was created or last updated by the user: the names, separated by commas, are the ReasonDetail |
| spr_DeleteUserByUserId | itself | Reason 6 | The history groups below, every group that applies, separated by commas, are the ReasonDetail |
| spr_DeleteUserByUserId | Alert_User_Map, ActionItem_User_Map | Delete the rows of the user | The alerts received and the action item read rows go with the user |
| spr_DeleteUserByUserId | User_Department, User_Role, Users | Delete the user's own history rows, then the user | |
| spr_DeleteUserByUserId | Governance_Change_Log | One row, change type "user deleted", with the role, the home department and the Manager's departments held at the delete | Only when one user row was deleted; the rows about the deleted user stay (their UserId is no key to Users) |
| spr_DeleteUserByUserId | User.aspx.cs | Result 1 | "User [name] was deleted." (success kind; since SX10, GridDelete.DeletedMessage; before it the setting delete_msg) |
| spr_DeleteUserByUserId | User.aspx.cs | Reason 5, 6, 9 and the protection Reasons | `RefusalMessage("delete this user")`; the table "Reasons and messages (all)" has the texts |

History groups of Reason 6 (the names are the words the page shows):

| Group | The user has |
|---|---|
| agendas/approvals | Created or updated an agenda item, or approved one as Manager or as Controller |
| meetings | Created or updated a meeting or a meeting member row |
| minutes | Created or updated minutes, updated an action item, or confirmed or reopened a followup |
| committees/members | Created or updated a committee, a committee member row or a member |
| attendance | Updated an attendance row |
| alerts sent | Created an alert |
| audit trail | Written a row of the audit trail of changes |
| mail sent | Sent a mail recorded in the mail audit (only rows from the day the user was created on, so an older row of an earlier user with the same id does not count) |
| backups | Written a database backup row |
| login history | Signed in (a login row from the day the user was created on), so a user who has signed in cannot be deleted |
| master data | Created or updated a department, designation, role, alert type, decision type, member type or subject type |
| user changes | Written the role or department history of another user, or a governance change log row |

An unexpected database reference that the checks do not know (error 547 from a foreign key) gives Reason 9: the SQL Server text goes to the error log and the page shows a plain sentence.
A user who handled an alert row (Alert_User_Map.HandledBy, key FK_Alert_User_Map_HandledBy) is not one of the groups: the key refuses the delete and the page shows that Reason 9 sentence.
Any other error is re-raised to the error page; it is never reported as "in use". A refusal changes nothing, so there is nothing to roll back.

## Activate and Deactivate

`grvUser_RowCommand`, commands DeactivateRec and ActivateRec: one button per row, text "Deactivate" for an active user, "Activate" for an inactive one (the row of an inactive user is greyed). Both call
`UserMgr.SetUserStatusByUserId(UserId, the new status (active or not active), acting user)`, which runs `spr_SetUserStatusByUserId`; the procedure checks the rules again under its lock.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as User.aspx.cs
    participant S as spr_SetUserStatusByUserId
    participant F as fn_UserChangeRefusal
    participant R as fn_ManagerReleaseRefusal
    participant T as Users, User_Role, User_Department, Alert_User_Map
    participant G as Governance_Change_Log

    A->>P: Deactivate or Activate, OK in the dialog
    P->>S: UserId, the new status (active or not active), acting user
    S->>F: acting user, user, action Deactivate or Activate
    alt refused
        F-->>S: Reason 8, 7, 1, 4, 2 or 3
    else Deactivate of an active Manager
        S->>R: the Manager and all his departments
        R-->>S: items nobody else could decide, then Reason 24
    else Activate into an inactive home department
        S-->>P: Reason 23
    end
    Note over P: since SX11 the page refuses Activate first when the user's designation is inactive (no call)
    alt allowed
        S->>T: AccountStatus, and the history rows closed (Deactivate) or opened (Activate)
        S->>G: UV (user activated) or UD (user deactivated) when the status changed
        S-->>P: Result 1 and the detail
    else
        S-->>P: Reason and detail, nothing was changed
    end
    P-->>A: the message, the list read again
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | Browser dialog | Deactivate | "Deactivate [login]? They will no longer be able to log in. Their history is kept." and, when the user is the Reporting Person of active users, " They are the reporting person for [n] active user(s); those users keep them as manager, and new agenda items from those who are not Managers or Controllers will be refused until they get an active manager." |
| Admin | Browser dialog | Activate | "Activate [login]? They will be able to log in again." |
| User.aspx.cs (ActivateRec) | the Admin | The designation of the user, read fresh (`ActivateDesignationRefusal`) | Since SX11, before the procedure: an inactive designation gives "Not activated: designation [name] is inactive. Reactivate it or change the user's designation first." in red, and nothing is called |
| spr_SetUserStatusByUserId | fn_UserChangeRefusal | Acting user, user, action Deactivate or Activate | Own account, last active Admin and Controller (Deactivate), role, system account, acting user. The status must be one of the two values (active, not active), otherwise an error is raised |
| spr_SetUserStatusByUserId | fn_ManagerReleaseRefusal | The Manager, all his departments | Deactivate of an active Manager only: Reason 24 (the UD1b flow) |
| spr_SetUserStatusByUserId | itself | Reason 23, "HomeDepartmentInactive" and the department name | Activate of an inactive user whose home department is inactive |
| spr_SetUserStatusByUserId | Users | AccountStatus, UpdatedOn, UpdatedBy | |
| spr_SetUserStatusByUserId | User_Role, User_Department | Deactivate closes every open row (close reason "deactivated"); Activate opens the rows | See "Role and department history" |
| spr_SetUserStatusByUserId | Alert_User_Map | A deactivated Manager's waiting rows closed; an activated Manager's rows opened | Through spr_SetManagerAlertRows (the UD1b flow) |
| spr_SetUserStatusByUserId | Governance_Change_Log | UD or UV | Only when the status changed |
| spr_SetUserStatusByUserId | User.aspx.cs | Result, Reason, ReasonDetail | Deactivate: "User deactivated", or "User deactivated. [Released sentence]". Activate: "User activated", or the warning "Activated. Not restored (department inactive): [departments]". A refusal: `RefusalMessage("deactivate this user")` or `RefusalMessage("activate this user")`; since SX11 a refused Activate is shown in red (Deactivate stays a warning) |

What the status does elsewhere: an inactive user is refused at sign-in after the password (01-Login-and-Session), and a signed-in session of a user who is deactivated ends at the next checked
request. An inactive user is left out of the active user list used for mail, alert and action item recipients and keeps their history; they stay the Reporting Person of other users.
Activate stays allowed for an active Admin, so the system account can be switched on again if it were found inactive.

## Reset Password (Admin page)

User Master has no Reset Password button. A password is reset on the separate page Master/ResetPassword.aspx (heading "Reset Password" since step UI3b, was ":: Reset Password"; PageAccess.xml roles `admin`; `RequireRole("admin")` first in Page_Load and again first in the button handler).
The page lists every user except the system account (the page removes that row), as "Name (login)" with " (inactive)" added for an inactive user, sorted by name. After a choice it shows the user's details and the button "Reset Password",
which asks "Reset the password of [name] ([login]) to the default password?" in the browser (step SX2: set in `ddlLoginUser_SelectedIndexChanged`, JavaScript-encoded; the markup fallback is "Reset this user's password to the default password?"; before SX2 "Are you sure to reset password?").
Since step SX2 the address is read and checked BEFORE the reset: an active user without a valid address is refused and nothing changes.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as ResetPassword.aspx.cs
    participant B as UserMgr
    participant C as spr_CheckUserChange
    participant S as spr_ResetPasswordByUserId
    participant M as spr_GetResetPasswordMail
    participant X as Mail_Mgr.SendWebEmail
    participant T as Users

    A->>P: choose a user, Reset Password
    P->>B: CheckUserChange(acting user, user, ResetPassword)
    B->>C: parameters
    C-->>P: Result, Reason
    alt refused
        P-->>A: the refusal message, nothing reset
    else allowed
        P->>M: acting user, user
        M-->>P: the stored address and whether the user is active, or a Reason
        alt Reason not 0
            P-->>A: The password was not reset. Please try again.
        else active user without a valid address
            P-->>A: not reset, no valid e-mail address, nothing changed
        else read
            P->>B: ResetPasswordByUserId(user, hash of the default password, acting user)
            B->>S: parameters
            S->>T: Password, mark, count and pause cleared, new stamp, UpdatedOn, UpdatedBy
            S-->>P: Result
            alt Result is not 1
                P-->>A: The password was not reset. Please try again.
            else inactive user
                P-->>A: reset, no mail because the user is inactive
            else active user
                P->>X: the stored address, subject, body
                X-->>P: Success or an error
                P-->>A: The password was reset (mail sent) or the mail-failed message
            end
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| ResetPassword.aspx.cs | spr_CheckUserChange | Acting user (the session user, 0 when missing), user, action ResetPassword | The page checks the rule first so that a refusal sends no mail |
| spr_CheckUserChange | ResetPassword.aspx.cs | Result, Reason | Refused: `RefusalMessage("reset this user's password")` |
| ResetPassword.aspx.cs | spr_ResetPasswordByUserId | UserId, the hash of the default password, UpdatedBy (the Admin) | The procedure checks the same rule again. No row returned counts as Result 1 (the procedure from before step 13) |
| spr_ResetPasswordByUserId | Users | Password, UpdatedOn, UpdatedBy; since step 63 MustChangePassword 1, FailedSignInCount 0, LockedUntil cleared and a new SignInStamp | Since step 63 one Audit_Trail_Master row "Unlocked by password reset" when a pause was running; no governance row. The user's open session ends at its next request |
| ResetPassword.aspx.cs | spr_GetResetPasswordMail | Acting user, user | Since step SX2 before the reset (the procedure only reads; was after the reset). A refusal is written to the error log and gives "The password was not reset. Please try again."; an active user whose address fails `Mail_Mgr.FindInvalidMailAddress` (no valid address, or one not valid) gives the no-valid-address message, and nothing is reset. Returns the stored EmailId and IsActive under the same rule (Reason 8, 4 or 7; Reason 4 for a user that does not exist, then no row). The page holds and sends no address |
| ResetPassword.aspx.cs | Mail_Mgr.SendWebEmail | The stored address as To, the subject "Your password has been reset to default password", the body | Only for an active user. The mail holds no password: it says that the password was reset to the default password and to change it after sign-in. The send is made with a required To address (14-Mail-Sending) |
| ResetPassword.aspx.cs | The Admin | The page message, and the list panel is hidden again | See the table below |

Page messages:

| Case | Message | Kind |
|---|---|---|
| Active user, mail sent | "The password was reset to the default password. A mail was sent to the user. The user chooses a new password at the next sign-in." | Success |
| Inactive user, reset done | "The password was reset to the default password. No mail was sent because the user is inactive. The user chooses a new password at the next sign-in, once the user is active." | Success |
| Reset done, the send failed | "The password was reset to the default password, but the mail could not be sent. Check SMTP Configuration, or tell the user that the password was reset. The user chooses a new password at the next sign-in." (step SX2, owner Q4; was "... could not be sent. The error is in the error log. ..."; the error is still written to the error log by Mail_Mgr) | Warning |
| Active user without a valid address (step SX2, U4), nothing reset | "The password was not reset: this user has no valid e-mail address, so the new password could not be mailed. Nothing was changed. Correct the address in User Master and reset again." | Warning |
| Reset not done (Result not 1), or the mail procedure refused before the reset (step SX2) | "The password was not reset. Please try again." | Error |
| Refused by the rule | The refusal text of the Reason: Reason 4 "You are not allowed to reset this user's password. Only an Admin can change other users' accounts."; Reason 7 the system account text; Reason 8 "Your session is no longer valid. Please log in again." | Warning |

A failed mail does not undo the reset: the password is already the default password when the mail is attempted. After a reset the user's next sign-in is routed to ChangePasswordFirst.aspx
(01-Login-and-Session, "Forced change and the first sign-in"). The mail holds no password.

Since step SP1 the user details of the page have the line "Sign-in : Paused after 5 failed tries, until [date and time]. Resetting the password ends the pause." while a pause runs
(read by spr_GetUserByLoginName, IsLocked and LockedUntil; the time in the form dd-MMM-yyyy HH:mm).

## User protection rules

One function, `fn_UserChangeRefusal(acting user, target user, action, new role)`, returns the Reason (0 allowed). Every procedure that changes or reads for a change of an account calls it, so the page, the Can... flags and the procedures agree.
The actions are Create, Edit, RoleChange, Delete, Deactivate, Activate and ResetPassword. The rules are checked in this order; the first that applies is returned:

| Order | Rule | Reason | When |
|---|---|---|---|
| 1 | The acting user must be given and be active | 8 | The acting user is 0, unknown or inactive (the procedures refuse a missing acting user before they call the function). The pages show "Your session is no longer valid. Please log in again." |
| 2 | The system account (the one user flagged IsSystem, step 18) | 7 | Nobody edits, deletes, deactivates it or changes its role, the account itself included. Its password only by the account itself (action ResetPassword by another user gives Reason 7); Activate is not in the rule |
| 3 | Own account | 1 | Delete, Deactivate or RoleChange of one's own account. Editing one's own details and password is allowed |
| 4 | What the acting role may do (step 40, RA1a) | 4 | An Admin may do anything the other rules allow. Every other role, the Controller included since step 40, may only Edit and ResetPassword its own account; Create and every other action on any account give Reason 4. The Controller keeps no rule of its own |
| 5 | The last active Admin or Controller | 2 or 3 | Delete, Deactivate or RoleChange of an active Admin or Controller who is the last active one. The count of Admins leaves the system account out, so the last ordinary active Admin is protected even while the system account is active |

Notes. The last-active rule (README rule 2, order 5 above) is checked inside the same transaction as the change, with a lock on the active Admin and Controller rows, so two simultaneous changes run one after the other and the second sees the first
(spr_AddEditUser takes the lock when the role differs; spr_SetUserStatusByUserId and spr_DeleteUserByUserId always). The Controller has the rule of every role other than Admin: the Controller cannot open User Master or Reset Password (PageAccess.xml),
and the rule gives it Reason 4 for another account in any case; its only account actions are its own Edit and ResetPassword (its own password on Change Password). Management, Executive, Manager and User have the same rule.
Reason 4 for Create: a non-Admin acting user gives Reason 4. Rule 12 (Reason 24) and the Reporting Person rule (Reason 31) are not part of this function; they are in the procedures.

## Reasons and messages (all)

The procedures return one row Result, Reason, ReasonDetail (Result 1 done, 0 refused). `UserChangeResult.RefusalMessage(action text, class)` words the Reason; "[action]" is the page's action text: "create a user with this role" (Save),
"make this change to this user" (Update), "edit this user", "delete this user", "activate this user", "deactivate this user" or "reset this user's password".

| Reason | Meaning | Raised by | Message the page shows |
|---|---|---|---|
| 0 | Done | all | See the page messages below |
| 1 | Own account | fn_UserChangeRefusal (Delete, Deactivate, RoleChange) | "You cannot delete, deactivate or change the role of your own account." |
| 2 | Last active Admin | fn_UserChangeRefusal | "This is the last active Admin. It cannot be deleted, deactivated or given another role." |
| 3 | Last active Controller | fn_UserChangeRefusal | "This is the last active Controller. It cannot be deleted, deactivated or given another role." |
| 4 | Not allowed for the acting role | fn_UserChangeRefusal; spr_GetResetPasswordMail for a user that does not exist | "You are not allowed to [action]. Only an Admin can change other users' accounts." |
| 5 | Other users point at the user | spr_DeleteUserByUserId | "This user cannot be deleted: these users have them as reporting person, or were created or last updated by them: [names]." |
| 6 | The user has history | spr_DeleteUserByUserId | "This user cannot be deleted because they have history: [groups]." |
| 7 | The system account | fn_UserChangeRefusal | "This is the protected system account. It cannot be edited, deactivated, deleted, or have its role or Login ID changed, and only the account itself can change its password (Change Password)." |
| 8 | Acting user missing or inactive | fn_UserChangeRefusal and every procedure | "Your session is no longer valid. Please log in again." |
| 9 | A database reference the checks do not know | spr_DeleteUserByUserId (error 547) | "Nothing was deleted. Other data still refers to this user. Deactivate the user instead." |
| 23 | The departments, or an inactive home department on Activate | spr_AddEditUser, spr_SetUserStatusByUserId | By detail: HomeDepartmentInactive "Not activated: [department] is inactive. Reactivate it or change the user's department first."; HomeNotTicked "Not saved: the home department must be one of the departments managed. Nothing was changed."; OneDepartmentOnly "Not saved: only a Manager can have more than one department. Nothing was changed."; DepartmentInactive "Not saved: a department you ticked is no longer active. Reload the page and try again. Nothing was changed."; DepartmentNotFound "Not saved: a department you ticked no longer exists. Reload the page and try again. Nothing was changed."; any other detail "Not saved: the departments sent were not valid. Reload the page and try again. Nothing was changed." |
| 24 | This Manager is still needed (rule 12) | spr_AddEditUser, spr_SetUserStatusByUserId | "Not saved: this Manager is still needed." and one line per part, then "Nothing was changed." (see Refusal paths) |
| 31 | The Reporting Person is not allowed | spr_AddEditUser | "Not saved: the Reporting Person must be a Manager of the user's department or a Controller. Choose another, or - Select -." |
| 36 | The User ID breaks the rule (Save) | spr_AddEditUser (step 63) | "Not saved: the User ID must have 1 to 12 characters, with no spaces, full stops or semicolons. Nothing was changed." |
| 37 | Another user has the User ID, whatever the capitals (Save) | spr_AddEditUser (step 63) | "Not saved: another user already has this User ID. Choose another one. Nothing was changed." |
| 50 | The designation chosen is inactive (since step 74) | spr_AddEditUser | "Nothing was saved. The designation chosen is inactive. Choose an active designation." |
| any other | A Reason without a text of its own | | The setting delete_reference: "You cannot delete this record, because it has references." |

Messages that are not Reasons:

| Where | Message | Kind |
|---|---|---|
| Save, Result 1 | "User [name] was saved." (new) or "User [name] was updated." (since SX10); or "User [name] was updated. The role changed, so these departments are no longer mapped to the user from today: [departments]."; or "User [name] was updated. [Released sentence]". Since step SP1 a new user (Save) adds " The user chooses a new password at the next sign-in." (with a full stop before it when the text has none) | Success |
| Save, Result 0 and Reason 0 | "Record Not Saved" | Error |
| Delete, Result 1 | "User [name] was deleted." | Success |
| Deactivate, Result 1 | "User deactivated"; or "User deactivated. [Released sentence]" | Success |
| Activate, Result 1 | "User activated" | Success |
| Activate, Result 1 with a department not restored | "Activated. Not restored (department inactive): [departments]" | Warning |
| PageValidation | The messages of the password rule (Save); "Duplicate Login User Id not allowed"; the Reporting Person message of Reason 31 | Warning |
| PageValidation (since SX11) | "Nothing was saved. [Department or Designation] [name] is inactive. Choose an active [department or designation], or Deactivate the user first." (the stored entry, active user); "Nothing was saved. [Department or Designation] [name] is inactive. Choose an active [department or designation]." (another inactive entry) | Error |
| Activate, page check (since SX11) | "Not activated: designation [name] is inactive. Reactivate it or change the user's designation first." | Error |
| Browser (Validation.js) | "User Name is required field", "Department Name is required field", "Role Name is required field", "Designation Name is required field", "EmailId is required field", "LoginName is required field", "Password is required field", "Confirm Password is required field", and the e-mail, password-rule and confirmation messages | Warning |
| Reset Password page | See "Reset Password (Admin page)" | |

## Change record (WF2f)

- Tables read and written: User_Role is taken out of the Reads of spr_AddEditUser (it writes User_Role and does not read it).

## Drawn from

Since step WF2e3: BMMS/Master/User.aspx and User.aspx.cs (read in full: btnAdd_Click, btnSave_Click, PageValidation, grvUser_RowCommand, grvUser_RowDataBound, ShowDepartments,
DepartmentIdsToSave), BMMS/Master/ResetPassword.aspx and ResetPassword.aspx.cs (read in full), BMMS/JScript/Validation.js (UserValidation, nullValidation, zeroValidation), BMMSBAL/UserMgr.cs
(UserChangeResult, RefusalMessage, DepartmentsMessage, LastManagerMessage, SuccessDetail, ReleasedMessage, UserChangeReason, UserMgr), BMMSDAL/UserDB.cs, BMMS/XML/AppSettings.xml (delete_reference), BMMS/XML/PageAccess.xml, the catalog of
BMMS_Test at step 57 (catalog-20261128-3172059: spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_CheckUserChange, spr_ResetPasswordByUserId, spr_GetResetPasswordMail, spr_GetUserListForUserPage,
fn_UserChangeRefusal; indexes.txt, constraints.txt, foreign-keys.txt), Database/README.md (sections Step 13, 14, 18, 39 (UD1a), RA1a and the Reason list near line 274).

Since step GM1a: Database/BMMS-Fix-GovernanceLog-Step56.sql (the comment blocks of the log writers and of the three replaced procedures
read; the long texts not read line by line), Database/README.md (section Step GM1a).

BMMS/Master/User.aspx.cs (btnSave_Click, grvUser_RowCommand), BMMSBAL/UserMgr.cs (UserChangeResult.ReleasedMessage,
SuccessDetail, UserChangeReason.ReleasedMarker), BMMSDAL/UserDB.cs, Database/BMMS-Fix-DepartmentApprovers-Step53.sql
(fn_ManagerReleaseRefusal, spr_SetManagerAlertRows, the comment blocks of spr_AddEditUser and spr_SetUserStatusByUserId), Database/BMMS-Fix-UserHistory-Step39.sql (the history part of spr_SetUserStatusByUserId),
Database/README.md (section Step UD1b).

Since step SX11: BMMS/Master/User.aspx.cs (EditRec, PageValidation, the region "Inactive department or designation", ActivateRec), BMMSBAL/UserMgr.cs
(UserChangeReason.DesignationInactive), Database/BMMS-Fix-InactiveInUse-Step74.sql (header, spr_AddEditUser), Database/README.md (section Step SX11).

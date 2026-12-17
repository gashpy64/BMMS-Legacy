# Workflow: User Life Cycle

- Title: Workflow: User Life Cycle
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX11 (database step 74 and code: the decision points for an inactive department or designation on Update and Activate, and for making a department or designation inactive); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SP1 (database step 63: a new user and a reset user change the password at the first sign-in, the server password rule, the User ID rule and Reasons 36 and 37, the sign-in pause and its end by Reset Password, sign in again after the forced change); RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); WF2e3 (the whole workflow: the lanes of every role, the account life, what each other role may do, the Manager release redrawn top-down, the extended decision points); UD1c (step 54: one decision-points row, the Reporting Person); UD1b (step 53: a Manager leaving or joining a department); user-ud1a
- Commit: 469651e
- Last updated by: SX11, based on 469651e (three decision rows and one changed); SX10, based on 7dd5b74 (the quoted message texts); SP1, based on 86bdaf8 (the account life: Create, Reset Password, sign-in, the forced change; the decision points); RN1, based on 59d93af (the role name and code); WF2e3, based on dcc4cf8; UD1c, based on 42cb88c
- Status: Draft
- Verified against: for SX11: the step's diff (git diff of 469651e against the working tree: BMMS/Master/User.aspx.cs, BMMSBAL/UserMgr.cs), Database/BMMS-Fix-InactiveInUse-Step74.sql (header) and Database/README.md section Step SX11; for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SP1: git diff against 86bdaf8 of BMMS/Default.aspx.cs, BMMS/ChangePasswordFirst.aspx.cs, BMMS/Master/User.aspx.cs, BMMS/Master/ResetPassword.aspx.cs, BMMS/PageAccessModule.cs; Database/BMMS-Fix-SignIn-Step63.sql; 03-Program-to-Program/01-Login-and-Session.md and 02-User-Master.md (read for consistency); for WF2e3: BMMS/XML/PageAccess.xml, BMMS/Master/User.aspx.cs and ResetPassword.aspx.cs (the actions, the messages), BMMS/Default.aspx.cs, BMMS/ChangePasswordFirst.aspx.cs, BMMS/Master/ChangePassword.aspx.cs, BMMS/Logout.aspx.cs, BMMSBAL/UserMgr.cs (RefusalMessage, UserChangeReason), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: fn_UserChangeRefusal, spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId, spr_ResetPasswordByUserId, spr_GetResetPasswordMail, spr_GetUserListForUserPage), Database/README.md (sections Step 13, 14, 18, UD1a, RA1a), 03-Program-to-Program/01-Login-and-Session.md and 02-User-Master.md (read for consistency); for UD1c: Database/BMMS-Fix-ManagerScope-Step54.sql (fn_ReportingPersonAllowed, the two Reason 31 checks of spr_AddEditUser), BMMS/Master/User.aspx.cs (diff), Database/README.md (section Step UD1c); for UD1b: BMMS/Master/User.aspx.cs and BMMSBAL/UserMgr.cs (diff), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (fn_ManagerReleaseRefusal, spr_SetManagerAlertRows, the comment blocks of spr_AddEditUser and spr_SetUserStatusByUserId), Database/README.md (section Step UD1b)
- To confirm: nothing open
- Change record (WF2e3): the UD1b and UD1c content (lanes of the Admin, the Manager, the other Managers and the Database; the diagram; the From/To table; the decision rows) is kept. Corrected: the diagram was `flowchart LR`; Data-Flow workflows run top-down, so the Manager release is now `flowchart TB` and the workflow is split into three diagrams (the account life, what the other roles may do, the Manager release). The old To confirm line (workflow written only for a Manager since UD1b) is closed. The paragraph "Swim lanes" of Data-Flow/00-Notation.md still says workflows use `flowchart LR`: it was not changed here and is reported to the owner. WF2e3 correction (consistency pass): later mentions of the protected system account read "the system account"; the System-Manual reference in Drawn from pointed at chapter 06 for the admin-only rule and now points at 08-Security, section "Page access" (the rule is listed there, line 122).

## Lanes

- Admin: the only role that opens User Master and Reset Password (PageAccess.xml roles `admin`). Creates a user (Add, Save), changes one (Edit, Update: details, role, department, Reporting Person), Deactivates, Activates and Deletes one, and resets a password on the
  separate Reset Password page. Changes a Manager in User Master: a role change away from Manager, a department removed, Deactivate; or nominates a
  Manager: a new Manager, a department added, a role changed to Manager, Activate. The protected system account may do the same
  as an Admin; it cannot be edited, deleted, deactivated or given another role, and only it changes its own password.
- The user (any role): signs in with the password the Admin typed at Create, or with the default password after a Reset Password. Since step SP1 a new user, a reset user and any sign-in with the default password go to ChangePasswordFirst.aspx and must choose a new password, then sign in again with it. After 5 failed tries in a row sign-in is paused for 15 minutes; a Reset Password ends the pause. Changes the own password on Change Password at any time.
  A deactivated user is refused at sign-in after the password; a signed-in session ends at the next click with "Your account is inactive. Contact your Admin." (inactive) or "Your access has changed. Please sign in again." (role or departments changed).
  Signs out on Logout.
- Manager: sees the effect on his Dashboard: his waiting approval alerts of the department he left are closed ("No longer
  Manager of the department (dd-MMM-yyyy)"); the alerts of the waiting items of a department he joined appear unread. Changes only his own password.
- Other Managers of the department: keep their alerts and may decide the waiting items.
- Controller: opens neither User Master nor Reset Password. Since step 40 (RA1a) the rule gives the Controller only its own Edit and its own password (Change Password); every other account action is refused (Reason 4). A Controller may be a user's Reporting Person (UD1c); the last active Controller cannot be deleted, deactivated or given another role.
- Executive and Management: open neither page; change only their own password. No rule of their own.
- Database: checks the rules of fn_UserChangeRefusal, rule 12 and the Reporting Person rule, writes the user, the history rows and the governance change log rows, closes or gives the alert rows, decides which user can be deleted.

## Workflow diagram 1: the account life (Admin and the user)

```mermaid
flowchart TB
    subgraph Admin
        a1(["User Master: Add, fill the form, Save"])
        a2(["User Master: Edit, Update"])
        a3(["User Master: Deactivate"])
        a4(["User Master: Activate"])
        a5(["User Master: Delete"])
        a6(["Reset Password page: choose the user, Reset Password"])
        a7(["Told why it was not done"])
    end
    subgraph Database
        d1{"Allowed? fn_UserChangeRefusal, the department list, the Reporting Person, rule 12"}
        d2["User row, one open role row and open department rows, governance row User added"]
        d3["Active user: role row closed and a new one opened, department rows closed and opened, governance rows. Inactive user: only the user row"]
        d4["Status inactive, every open role and department row closed, a Manager's waiting alerts closed"]
        d5["Status active, role row and home department row opened, a Manager's other departments restored if active"]
        d6{"Does anything refer to the user? Other users, history groups"}
        d7["User, his alert rows and his own history rows deleted, one governance row User deleted"]
        d8["Password set to the hash of the default password, user marked to change it, pause ended, new stamp"]
        d9["Mail to the stored address, active user only, no password in it"]
    end
    subgraph User["The user, any role"]
        u1(["Signs in"])
        u2{"Marked to change the password, or the default password typed?"}
        u3(["ChangePasswordFirst: old password, new password, then sign in again"])
        u4(["Dashboard, Change Password at any time"])
        u5(["Refused at sign-in, or session ended at the next click"])
        u6(["5 failed tries in a row: sign-in paused for 15 minutes"])
    end

    a1 --> d1
    a2 --> d1
    a3 --> d1
    a4 --> d1
    a5 --> d1
    a6 --> d1
    d1 -.->|"refused: Reason 8, 7, 1, 4, 2, 3, 23, 24, 31, 36 or 37"| a7
    d1 -->|"Create"| d2
    d1 -->|"Update"| d3
    d1 -->|"Deactivate"| d4
    d1 -->|"Activate"| d5
    d1 -->|"Delete"| d6
    d1 -->|"ResetPassword"| d8
    d6 -.->|"Reason 5 or 6: other users point at him, or he has history"| a7
    d6 -->|"nothing refers to him"| d7
    d8 --> d9
    d2 -->|"password the Admin typed"| u1
    d5 --> u1
    d8 -->|"next sign-in"| u1
    d4 --> u5
    u1 --> u2
    u2 -->|"yes"| u3
    u2 -->|"no"| u4
    u3 --> u1
    u1 -.->|"inactive account after the password"| u5
    u1 -.->|"wrong password"| u6
    u6 -.->|"after 15 minutes, or a Reset Password"| u1
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | Database | Add and Save: the form | Create: the Admin types the first password; since step SP1 the new user is marked to choose a new one at the first sign-in. Browser and page checks first (required fields, e-mail form, password rule and length, duplicate Login ID, Reporting Person); the database checks the User ID (Reason 36) and that no other user has it, whatever the capitals (Reason 37); one transaction; 02-User-Master, "Save: Create and Update" |
| Admin | Database | Edit and Update | The login box is disabled and the password is never written on Update; since step 63 the stored User ID is kept. A role change checks RoleChange as well; a Manager leaving a department checks rule 12 |
| Database | Admin | Reason and message | The texts are in 02-User-Master, "Reasons and messages (all)": own account (1), last active Admin (2) and Controller (3), role (4), other users point at the user (5), history (6), system account (7), acting user (8), unknown database reference (9), departments (23), Manager still needed (24), Reporting Person (31), User ID rule (36), User ID taken (37) |
| Database | Database | Role and department history rows | Create opens them; Update (active user) closes and opens them; Deactivate closes all; Activate opens them; 02-User-Master, "Role and department history" |
| Admin | Database | Deactivate, Activate | The user's open session ends at his next click when he is deactivated (01-Login-and-Session) |
| Admin | Database | Delete | Refused by history: any user who has signed in, created or changed a record, sent a mail or written another user's history cannot be deleted; make him inactive instead |
| Admin | Database | Reset Password | The page checks the rule, resets, then reads the stored address and status for the mail. Since step 63 the reset also marks the user to change the password, ends a running pause (with an audit row) and gives a new stamp, so an open session of the user ends at its next request |
| Database | The user | The mail | "Your password has been reset to default password" with the sentence to change it after login; an inactive user gets no mail and the Admin is told so |
| The user | Database | Sign-in | The password check is in C#; a failed try is recorded and the fifth in a row pauses sign-in for 15 minutes; the status is checked after the password; the access state is read; the login is recorded; the session keys are set in a new session (01-Login-and-Session) |
| The user | ChangePasswordFirst.aspx | Old password, new password, confirmation | Since step SP1 all the checks are on the server (the old password, a wrong one counts toward the pause; the password rule; the confirmation; not the default and not the current password); the session ends and the sign-in page says "Your password was changed. Sign in with your new password." |

## Workflow diagram 2: what each other role may do to accounts

```mermaid
flowchart TB
    subgraph Controller
        c1(["Opens User Master or Reset Password"])
        c2(["Own account: Edit or password"])
        c3(["Another account: any action"])
    end
    subgraph Others["Manager, User, Executive, Management"]
        o1(["Opens User Master or Reset Password"])
        o2(["Own password on Change Password"])
    end
    subgraph Database
        d1["PageAccess.xml: Access denied page, HTTP 403"]
        d2{"fn_UserChangeRefusal: own account and own Edit or ResetPassword?"}
        d3["Allowed"]
        d4["Reason 4: Only an Admin can change other users' accounts"]
    end

    c1 --> d1
    o1 --> d1
    c2 --> d2
    o2 --> d2
    c3 --> d2
    d2 -->|"yes"| d3
    d2 -.->|"no"| d4
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller, Manager, User, Executive, Management | Database | Opens User Master or Reset Password | PageAccess.xml opens both pages to the role admin only; the pages call `RequireRole("admin")` again |
| Any signed-in role | Database | Own password (Change Password, ChangePasswordFirst) | spr_ResetPasswordByUserId under fn_UserChangeRefusal action ResetPassword: an own account is allowed for every role |
| Controller (since step 40), Manager, User, Executive, Management | Database | Create, Edit, RoleChange, Deactivate, Activate, Delete or ResetPassword of another account | Reason 4. Before step 40 a Controller could change accounts other than Admin and Controller (Database/README.md, step 13); the rule of every role other than Admin applies to it now |
| Any role | Database | Anything on the system account | Reason 7; its password only by the account itself |

## Workflow diagram 3: a Manager leaves or joins a department

```mermaid
flowchart TB
    subgraph Admin
        a1(["Changes a Manager: role, department removed, Deactivate"])
        a2(["Nominates a Manager: new, department added, role to Manager, Activate"])
        a3(["Told: not saved, this Manager is still needed"])
        a4(["Told: saved, [n] waiting approval alert(s) closed"])
    end
    subgraph Database
        d1{"Could another Manager of the department decide each item waiting for him?"}
        d2["Role and department history written"]
        d3["His unmarked rows on items at AC of the departments he leaves marked No longer Manager"]
        d4["Rows for the waiting items of his departments, his own closed rows opened again"]
    end
    subgraph Manager
        m1(["Sees his waiting alerts of that department closed"])
        m2(["Sees unread alerts of the waiting items of his departments"])
    end

    a1 --> d1
    d1 -.->|"no: Reason 24"| a3
    d1 -->|"yes"| d2
    d2 --> d3
    d3 --> a4
    d3 --> m1
    a2 --> d2
    d2 --> d4
    d4 --> m2
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | Database | The changed Manager | Rule 12 checks the items on open agendas whose meeting date has not passed, and past items whose agenda was never finalized |
| Database | Admin | Reason 24 and its lines | "Not saved: this Manager is still needed." and one line per part, then "Nothing was changed." |
| Database | Admin | Result 1 and the Released detail | "User [name] was updated. [n] waiting approval alert(s) of [departments] were closed; the other Managers of the department still have them." (Deactivate: "User deactivated. ...") |
| Database | Manager | Rows marked 'N' | Read; listed under All only, greyed |
| Database | Manager | Unread rows | Only for items on open agendas whose meeting date is today or later; an 'N' or 'M' row of his own opens again, an 'H' row never |

## Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Whether a Manager may leave a department | Database | Refused (Reason 24) only when an item waiting for him could be decided by no other active Manager of the department | fn_ManagerReleaseRefusal (reads fn_AgendaWaitingFor and fn_DepartmentManagers) |
| What happens to his waiting alerts when he may leave | Database | Marked 'N' with HandledBy the acting user; the other Managers keep theirs | spr_SetManagerAlertRows (@Release 1) |
| What a new, re-activated or newly mapped Manager receives | Database | An unread row on the alert of each waiting item of his departments (the creator's own items excepted) | spr_SetManagerAlertRows (@Release 0) |
| Who may make these changes | Page access, database | The Admin role (User Master is admin only); the system account may act as the acting user | PageAccess.xml; spr_SetManagerAlertRows |
| Who may be a user's Reporting Person (step 54) | Admin (the choice), database (the check) | An active Controller or an active Manager of the user's department, never the user himself; "- Select -" is always allowed; refused with Reason 31 on Create and on every Update, also when the Reporting Person is unchanged; a Department change clears the choice | fn_ReportingPersonAllowed, spr_GetReportingPersonList, spr_AddEditUser; User.aspx.cs |
| Whether an action on an account is allowed | Database | In this order: acting user active (8), the system account (7), own account for Delete, Deactivate and RoleChange (1), the acting role (4: only an Admin changes other accounts; every other role only its own Edit and password), the last active Admin or Controller (2, 3) | fn_UserChangeRefusal, called by every user procedure |
| Whether a user can be created | Page, database | The browser and page checks pass (required fields, e-mail form, password rule and length, no duplicate Login ID, Reporting Person), the User ID follows the rule and is not taken (Reasons 36 and 37, step 63), the acting user is an Admin, the department list is valid (a Manager only may have several, the home one included, all active), the Reporting Person is allowed | User.aspx.cs (PageValidation), Validation.js (UserValidation), spr_AddEditUser |
| Whether a user is sent to ChangePasswordFirst at sign-in | Default.aspx, database | Since step SP1: when the user is marked (a new user, a Reset Password, a seeded login after Reset Database) or the typed password is the default password; until the change, the session reaches no other page | Default.aspx.cs (btnLogin_Click), spr_GetUserAccessState (MustChangePassword), PageAccessModule |
| Whether a user can sign in after failed tries (step 63) | Database | After 5 failed tries in a row sign-in is paused for 15 minutes, also with the right password; a Reset Password or spr_sys_UnlockUser (db_owner) ends it | spr_RecordSignInFailure, spr_RecordLoginByUserId, spr_ResetPasswordByUserId |
| Whether a deactivated user can sign in or keep the session | Default.aspx, PageAccessModule | Refused after a correct password with the inactive message; an open session ends at the next checked request | Default.aspx.cs; PageAccessModule (01-Login-and-Session) |
| Whether history rows are written on Update | Database | Only for an active user; an inactive user's rows stay closed and Activate opens them; a save that changes nothing writes no governance row | spr_AddEditUser, spr_SetUserStatusByUserId |
| Which departments a re-activated Manager gets back | Database | The home department and the other departments closed by the last deactivation that are active now; an inactive one is skipped and named; an inactive home department refuses the activation (Reason 23) | spr_SetUserStatusByUserId |
| Whether a user can be activated with an inactive designation (since SX11) | Page | Refused before the procedure is called: "Not activated: designation [name] is inactive. ..." (red) | User.aspx.cs (ActivateRec, ActivateDesignationRefusal) |
| Whether a user can be saved with an inactive department or designation (since SX11) | Page, database | Edit shows the user's own inactive entry as "[name] (inactive)". The page refuses it for an active user ("... or Deactivate the user first.") and accepts it, kept as it is, for an inactive user; any other inactive entry is refused. Under its lock the procedure refuses an inactive designation on Save and on a changed designation (Reason 50), and on Save an inactive department (Reason 23) | User.aspx.cs (PageValidation, InactiveChoiceRefusal); spr_AddEditUser |
| Whether a department or designation can be made inactive (since SX11) | Database | Refused while any user, active or inactive, has it as home department, an open Departments managed row, or designation (Reasons 48 and 49, with the count and up to five names); only the change from active to inactive is checked | spr_AddEditDepartment, spr_AddEditDesignation |
| Whether a user can be deleted | Database | Refused when another user has him as Reporting Person or was created or last updated by him (Reason 5), or when he has history in any group (Reason 6), including login history; a database key the checks do not know gives Reason 9 | spr_DeleteUserByUserId |
| Whether a Reset Password mail is sent | Reset Password page, database | The rule allows the reset; the user is active (read by spr_GetResetPasswordMail); the mail holds no password. An inactive user is reset without a mail; a failed mail does not undo the reset | ResetPassword.aspx.cs; spr_GetResetPasswordMail |
| Who may reset which password | Database | An Admin for any account except the system account; every other role only its own; the system account only itself | fn_UserChangeRefusal (action ResetPassword), spr_ResetPasswordByUserId |
| What the Controller, Executive, Management, Manager and User may do to accounts | Page access, database | Neither page opens for them; the rule allows only their own Edit and password (Reason 4 for anything else); since step 40 the Controller has no rule of its own | PageAccess.xml; fn_UserChangeRefusal |

## Drawn from

BMMS/Master/User.aspx.cs (btnSave_Click, grvUser_RowCommand), BMMS/Master/ResetPassword.aspx.cs (btnResetPassword_Click), BMMS/Default.aspx.cs (btnLogin_Click), BMMS/ChangePasswordFirst.aspx.cs, BMMS/Master/ChangePassword.aspx.cs,
BMMS/Logout.aspx.cs, BMMSBAL/UserMgr.cs (ReleasedMessage, RefusalMessage), BMMS/XML/PageAccess.xml, the catalog of BMMS_Test at step 57 (fn_UserChangeRefusal, spr_AddEditUser, spr_SetUserStatusByUserId, spr_DeleteUserByUserId,
spr_ResetPasswordByUserId, spr_GetResetPasswordMail), Database/BMMS-Fix-DepartmentApprovers-Step53.sql
(fn_ManagerReleaseRefusal, spr_SetManagerAlertRows, the comment blocks of spr_AddEditUser and spr_SetUserStatusByUserId), Database/README.md
(sections Step UD1b, Step 13, Step RA1a), `System-Manual/08-Security.md, section "Page access"` (who may use what since step RA1a),
Data-Flow/03-Program-to-Program/01-Login-and-Session.md and 02-User-Master.md. Since step SX11: BMMS/Master/User.aspx.cs (PageValidation, ActivateRec,
the region "Inactive department or designation"), Database/BMMS-Fix-InactiveInUse-Step74.sql (header), Database/README.md (section Step SX11).

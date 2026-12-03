# Program to Program: Login and Session

- Title: Program to Program: Login and Session
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: LR1 (the page access log is one file per month: App_Data/PageAccessLog-yyyy-MM.txt in Programs involved, the diagram, the Flows table and Tables read and written); SF3 (the old-password refusal text of both change-password pages); WF2e3 (the new sections "Sign-in", "First sign-in and default password", "Change Password", "Reset Password (the Login side)" and "Sign-out"; Scope, Programs involved, Refusal paths, Where each rule lives, Tables read and written and Drawn from extended; one From/To row corrected); RA1d (the session check: what the session keeps at sign-in and the check on every request); the rest user-ud1a
- Commit: 32a068b
- Last updated by: LR1, based on 32a068b (the log file name in four places); SF3, based on 7aff295 (the old-password refusal text of both change-password pages); WF2e3, based on dcc4cf8; RA1d, based on d642746
- Status: Draft
- Verified against: for LR1: git diff of BMMS/PageAccessModule.cs (Log: the file name from LogRetention.PageAccessLogFileName, the clean-up after the line); for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2e3: BMMS/Default.aspx.cs (read in full), BMMS/ChangePasswordFirst.aspx.cs, BMMS/Master/ChangePassword.aspx.cs, BMMS/Logout.aspx.cs, BMMS/Master/ResetPassword.aspx.cs (read in full), BMMS/Global.asax.cs (Session_End), BMMS/MasterPage/Main.Master and MainNoMenu.Master (the Change Password and Logout links), BMMS/JScript/Validation.js (ChangePasswordValidation, ChkPasswordRules), BMMS/XML/PageAccess.xml and AppSettings.xml (the setting names only), BMMSBAL/UserMgr.cs (GetUserByLoginName, RecordLogin, GetUserAccessState, ResetPasswordByUserId, GetUserDataTableByUserId), BMMSBAL/Common.cs (HashPassword, VerifyPassword, DefaultPassword, IsLoggedIn: function names only, no value), BMMSBAL/Utilities.cs (AddEditAuditTrialLogin, GetLocalIPAddress), BMMSDAL/UserDB.cs and UtilitiesDB.cs, Database/BMMS-Fix-Login-Procedures.sql (spr_GetUserByLoginName), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin, spr_ResetPasswordByUserId, fn_UserChangeRefusal, spr_GetUserAccessState), System-Manual/08-Security.md (sections "Sign-in and passwords" and "Session", read for consistency); for RA1d: BMMS/PageAccessModule.cs, BMMS/Default.aspx.cs, BMMS/Global.asax.cs (diff), BMMSBAL/UserMgr.cs and BMMSDAL/UserDB.cs (diff), Database/BMMS-Fix-SessionCheck-Step51.sql (read in full), Database/README.md (section Step RA1d), Tests/packs/session-check/README.md
- To confirm: nothing open
- Change record (WF2e3): the skeleton is written in full; the RA1d session-check part (diagram, From/To table, refusal table for the check) is kept. Corrected: the From/To row "The password check is not described here" now points to the section "Sign-in"; the Scope paragraph "This file holds, so far, ..." is replaced; the old To confirm line and the CONFIRM line on the password check, the first-login password change and the sign-out are closed; the table row "Database error at sign-in" is kept and the refusal table is extended; the System-Manual link is in one form and the system account is worded the same way throughout; security wording reduced to the pointer to System-Manual 08; review fixes applied.

## Scope

This file covers the whole life of a sign-in: the sign-in itself (Default.aspx: the lookup of the user row, the password check in C#,
the status, the access state, the login audit row, the session keys, the route to ChangePasswordFirst.aspx or the Dashboard), the first
sign-in with the default password (ChangePasswordFirst.aspx), Change Password (Master/ChangePassword.aspx), the Login side of an Admin's
Reset Password, the sign-out (Logout.aspx and Session_End), and, since step RA1d, what happens to a signed-in user on every later
request. A signed-in request to a page is compared with the database before the page runs; when the user is missing or inactive, or the
role or the departments changed, the session ends and the user is sent to the sign-in page. The check does not decide who may open which
page (PageAccess.xml and the role checks of the pages do that).

The password storage, the limits and the known weaknesses of sign-in are in `System-Manual/08-Security.md, sections "Sign-in and passwords" and
"Session"`. The Admin page that resets a password is in 02-User-Master ("Reset Password (Admin page)"); the user's whole life is in
Data-Flow/04-Workflows/05-User-Life-Cycle.md.

Checked by the session check: every .aspx request that PageAccess.xml does not open to visitors, with its postbacks and UpdatePanel
postbacks, Report/ViewReport.aspx (the pop-up, the PDF stream, the Word export) and ChangePasswordFirst.aspx.
Not checked: Default.aspx, Logout.aspx, Error/ErrorPage.aspx, WebResource.axd, ScriptResource.axd and static
files. The project has no .ashx or .asmx.

## Programs involved

| Program | Part in this flow |
|---|---|
| Default.aspx (Default.aspx.cs) | The sign-in page: reads the user row, checks the password, the status and the access state, records the login, fills the session, routes the user; shows the fixed message for `?status=` |
| UserMgr.GetUserByLoginName, UserDB.GetUserByLoginName | Business and data layer of the lookup |
| spr_GetUserByLoginName | Read-only lookup of the user row by Login ID (Users, Roles, Designation); the password is not compared in it |
| Common.VerifyPassword, Common.HashPassword | The password check and the hashing, in C# (BMMSBAL/Common.cs) |
| UserMgr.RecordLogin, UserDB.RecordLogin | Business and data layer of the login audit row |
| spr_RecordLoginByUserId | Closes the earlier login rows of the user and writes a new open row |
| ChangePasswordFirst.aspx (.cs) | The change of the default password right after sign-in; ends at the sign-in page |
| Master/ChangePassword.aspx (.cs) | Change Password for a signed-in user; the session continues |
| UserMgr.ResetPasswordByUserId, UserDB.ResetPasswordByUserId | Business and data layer of the password write |
| spr_ResetPasswordByUserId, fn_UserChangeRefusal | The password write under the rule of action ResetPassword |
| Master/ResetPassword.aspx (.cs) | The Admin's reset to the default password (02-User-Master) |
| Logout.aspx (Logout.aspx.cs) | Sign-out: closes the login rows, clears and abandons the session |
| PageAccessModule (BMMS/PageAccessModule.cs) | Reads the access state once per request, compares it with the session, ends the session on a difference |
| UserMgr.GetUserAccessState, UserDB.GetUserAccessState | Business and data layer of the one read |
| spr_GetUserAccessState | The read-only procedure (step 51) |
| Global.asax.cs | `Session_End` closes the open login rows; `WriteSafeAnswer` is the safe error page |
| spr_AddEditAuditTrialLogin | Closes the open login rows of a user (called by Logout.aspx and Session_End) |
| App_Data/PageAccessLog-yyyy-MM.txt | SESSION-ENDED and SESSION-CHECK-ERROR lines, in the file of the month (since step LR1; the files older than the retention are deleted once a day, System-Manual/09-Operations-and-Support.md, "Logs") |

## Main flow

The diagram is the session check of step RA1d with the sign-in step that fills the session. The sign-in itself is in the next section.

```mermaid
sequenceDiagram
    participant U as User browser
    participant D as Default.aspx
    participant M as PageAccessModule
    participant B as UserMgr.GetUserAccessState
    participant S as spr_GetUserAccessState
    participant P as Any checked page
    participant G as Global Session_End
    participant L as PageAccessLog-yyyy-MM.txt

    U->>D: login ID, password
    D->>B: UserId
    B->>S: UserId
    S-->>B: RoleCode, RoleName, AccountStatus, IsSystem, DepartmentSet
    B-->>D: UserAccessState
    D->>D: session keeps RoleCode, RoleName and DepartmentSet
    U->>M: any checked request
    M->>B: UserId of the session
    B->>S: UserId
    S-->>B: current access state
    B-->>M: UserAccessState
    alt role and DepartmentSet equal, user active
        M->>P: the request runs
        P-->>U: the page
    else user missing, inactive, role or departments changed
        M->>L: SESSION-ENDED, user, page, reason
        M->>G: Session.Abandon
        G->>G: closes the open login rows
        M-->>U: redirect to Default.aspx with a fixed code, session cookie expired
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Default.aspx | Login ID and password | Checked as described under "Sign-in" below |
| Default.aspx | UserMgr.GetUserAccessState | UserId | Made after the password is right and before the login is recorded; a missing or inactive user gets the inactive text |
| UserMgr.GetUserAccessState | spr_GetUserAccessState | UserId | Through UserDB.GetUserAccessState |
| spr_GetUserAccessState | Default.aspx | RoleCode, RoleName, AccountStatus, IsSystem, DepartmentSet | DepartmentSet is Users.DepartmentId, a vertical bar, the open department rows with the home one marked "h" |
| Default.aspx | Session | RoleCode, RoleName, DepartmentSet | The other session keys are unchanged |
| User | PageAccessModule | A checked request | On PostAcquireRequestState, before any page, master page or menu code |
| PageAccessModule | spr_GetUserAccessState | UserId | One call per request; the result is kept in HttpContext.Items and reused by RequireRole and HasRole |
| PageAccessModule | PageAccessLog-yyyy-MM.txt | SESSION-ENDED line | User, role, page without query string, "UserId [n]; [reason]" with the reason "missing", "inactive", "role X to Y" or "departments changed" |
| PageAccessModule | Session | Session.Abandon without Clear | So Session_End still finds the UserId |
| Global Session_End | Audit_Trial_Login | Close the open login rows of the user | Through the audit procedure; inside a try/catch with an error log line; the UserId is read with int.TryParse |
| PageAccessModule | User | Redirect to Default.aspx with `?status=inactive` or `?status=changed`; the session cookie expired | An UpdatePanel postback gets the AJAX pageRedirect answer, the pop-up and the exports no half page or file |
| Default.aspx | User | A fixed message | See the refusal paths |

## Sign-in

Default.aspx, button handler `btnLogin_Click`. The Login ID and the password are trimmed. The order is fixed: the user row, then the password,
then the status after the password, then the access state, then the login audit row, then the session keys, then the route.

```mermaid
sequenceDiagram
    participant U as User browser
    participant D as Default.aspx
    participant B as UserMgr
    participant L as spr_GetUserByLoginName
    participant C as Common.VerifyPassword
    participant A as spr_GetUserAccessState
    participant R as spr_RecordLoginByUserId
    participant S as Session

    U->>D: Login ID, password
    D->>B: GetUserByLoginName
    B->>L: Login ID only
    L-->>D: the user row with the stored password text, or no row
    alt no row for the Login ID
        D-->>U: the same refusal, both boxes emptied
    else a row
        D->>C: typed password, stored text
        alt password not accepted
            D-->>U: the same refusal, both boxes emptied
        else password accepted
            alt the account is not active
                D-->>U: Your account is inactive. Contact the administrator.
            else active
                D->>B: GetUserAccessState
                B->>A: UserId
                A-->>D: role, status, department set
                alt no row or not active
                    D-->>U: Your account is inactive. Contact the administrator.
                else
                    D->>R: UserId, address, page address
                    R-->>D: earlier rows closed, one open row written
                    D->>S: the session keys
                    alt the typed password is the default password
                        D-->>U: redirect to ChangePasswordFirst.aspx
                    else
                        D-->>U: redirect to the Dashboard
                    end
                end
            end
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Default.aspx | Login ID, password | The boxes hold at most the lengths of the settings LoginIdMaxLength and PasswordMaxLength (browser limit); the browser script `LoginValidation` runs first |
| Default.aspx | spr_GetUserByLoginName | Login ID | Through UserMgr.GetUserByLoginName and UserDB. The old parameters (password, address, page address) are still passed and ignored. The match on the Login ID is case sensitive |
| spr_GetUserByLoginName | Default.aspx | Users.* (with the stored password text), DesignationName, RoleCode, RoleName | Reads Users, Roles and Designation; writes nothing. The password is not compared in the procedure (split from the audit write in database step 1) |
| Default.aspx | Common.VerifyPassword | Typed password, stored password text | In C#. A false answer is the same refusal as an unknown Login ID |
| Default.aspx | Session | LoginCount | Counted on a wrong password |
| Default.aspx | spr_GetUserAccessState | UserId | After the password and the status; see "Main flow" |
| Default.aspx | spr_RecordLoginByUserId | UserId, the address from Utilities.GetLocalIPAddress, the page address | Closes every earlier row of the user and writes one open row with the login time, the address, the page address and the Login ID |
| Default.aspx | Session | UserId, UserName, LoginName, DesignName, RoleCode, RoleName, the department-set key, NoRecord, IsSystem | UserName is the person's name, LoginName the Login ID; RoleCode, RoleName and the department set come from the access state; NoRecord is the empty-list text of the settings; IsSystem says whether the user is the system account or not the system account |
| Default.aspx | User | Redirect | To ChangePasswordFirst.aspx when the typed password is the default password (a comparison in Default.aspx with the constant Common.DefaultPassword), otherwise to DashBoard/Dashboard.aspx |

The address recorded in the login row is the one `Utilities.GetLocalIPAddress` finds for the web server's own host name; the page does not read the client address.

## First sign-in and default password

A user who signs in with the default password is sent to ChangePasswordFirst.aspx. The route depends only on the typed password: a user
whose password was set by an Admin's Reset Password, or seeded by Reset Database, or who was given the default password in User Master,
is sent there at the next sign-in. PageAccess.xml lets every signed-in role open the page (roles `*`) and PageAccessModule checks the
session on it like on any other page.

```mermaid
sequenceDiagram
    participant U as User browser
    participant P as ChangePasswordFirst.aspx
    participant V as Common.VerifyPassword
    participant B as UserMgr
    participant S as spr_ResetPasswordByUserId
    participant F as fn_UserChangeRefusal
    participant T as Users

    U->>P: old password, new password, confirmation
    P->>P: browser script ChangePasswordValidation
    U->>P: Save
    P->>B: GetUserDataTableByUserId of the session user
    B-->>P: the user row with the stored password text
    P->>V: old password, stored text
    alt old password not accepted
        P-->>U: Please enter the correct old password.
    else accepted
        alt new password not longer than PasswordMinLength
            P-->>U: Password length minimum of [n] characters in length
        else
            P->>B: ResetPasswordByUserId, hash of the new password, acting user the same user
            B->>S: UserId, Password, UpdatedBy
            S->>F: acting user, user, action ResetPassword
            F-->>S: Reason 0 for an own account
            S->>T: Password, UpdatedOn, UpdatedBy
            S-->>P: Result, Reason
            P-->>U: Your password changed successfully, then the sign-in page
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User | ChangePasswordFirst.aspx | Old password, new password, confirmation | The browser script requires all three, a digit, a lower-case letter, an upper-case letter and a special character in the new password, and a confirmation equal to it |
| ChangePasswordFirst.aspx | spr_GetUserByUserId | UserId of the session | Through UserMgr.GetUserDataTableByUserId; reads the stored password text |
| ChangePasswordFirst.aspx | Common.VerifyPassword | Old password, stored text | Server side. Message "Please enter the correct old password." |
| ChangePasswordFirst.aspx | itself | Length of the trimmed new password | Server side: the new password must be longer than the setting PasswordMinLength; message "Password length minimum of [n] characters in length" |
| ChangePasswordFirst.aspx | spr_ResetPasswordByUserId | UserId, hash of the new password, UpdatedBy (the same user) | Through UserMgr and UserDB. The hash comes from Common.HashPassword |
| spr_ResetPasswordByUserId | fn_UserChangeRefusal | Acting user, user, action ResetPassword | An own account is allowed for every role; Reason 8 when the acting user is missing or inactive; for another user's account only an Admin passes (Reason 4 otherwise), and the system account's password only by itself (Reason 7) |
| spr_ResetPasswordByUserId | Users | Password, UpdatedOn, UpdatedBy | No audit row and no history row |
| ChangePasswordFirst.aspx | User | A browser alert "Your password changed successfully", then Default.aspx | The page does not end the session; the sign-in page is public and the next sign-in overwrites the session keys |

## Change Password

Master/ChangePassword.aspx is for a signed-in user of any role (PageAccess.xml roles `*`). The header of both master pages has the link "Change Password" next to "Logout". The page has the same three boxes,
the same browser script, the same server checks (the old password, the length) and the same call (UserMgr.ResetPasswordByUserId with the hash of the new password and
the same user as acting user) as ChangePasswordFirst.aspx. The difference is the end: the page shows "Successfully Saved" (success kind) and the session continues; the user is not sent to the sign-in
page. The system account changes its own password here and nowhere else (Reset Password does not list it).

## Reset Password (the Login side)

An Admin resets a password on Master/ResetPassword.aspx (02-User-Master, "Reset Password (Admin page)"): the page runs
`UserMgr.CheckUserChange` with action ResetPassword, then `UserMgr.ResetPasswordByUserId` with the hash of the default password and the Admin as
acting user. What the Login side sees:

- The user's stored password is now the hash of the default password. The user's open session, if any, is not ended: the session check
  compares status, role and departments, not the password.
- At the next sign-in the typed default password is accepted by `Common.VerifyPassword`, the status and access state are checked as in "Sign-in", and
  `btnLogin_Click` routes to ChangePasswordFirst.aspx. After the change the user signs in again with the new password and reaches the Dashboard.
- An inactive user is reset too (the Admin page lists the user with "(inactive)"); that user still gets the inactive message at sign-in until an Admin activates the account.

## Sign-out

Logout.aspx is public in PageAccess.xml. The link "Logout" in the header of both master pages posts to it.

```mermaid
sequenceDiagram
    participant U as User browser
    participant O as Logout.aspx
    participant A as spr_AddEditAuditTrialLogin
    participant S as Session
    participant G as Global Session_End

    U->>O: Logout
    alt the session holds a UserId
        O->>A: UserId
        A-->>O: the open login rows closed with the logout time
    end
    O->>S: Clear
    O->>S: Abandon
    O-->>U: redirect to Default.aspx, no cache
    S->>G: Session_End
    G->>G: no UserId in the cleared session, nothing is closed again
```

| From | To | Data | Notes |
|---|---|---|---|
| Logout.aspx | spr_AddEditAuditTrialLogin | UserId from Session["UserId"] | Through Utilities.AddEditAuditTrialLogin and UtilitiesDB. Closes the user's rows that are open: the status becomes closed and the logout time is set. An error is swallowed (try/catch with no log line) so it never stops the sign-out |
| Logout.aspx | Session | Session.Clear, then Session.Abandon | The cache is set to no-cache; then Response.Redirect to ~/Default.aspx with the request ended |
| Global Session_End | spr_AddEditAuditTrialLogin | UserId, when the session still holds one | Runs when a session is abandoned or times out. After Logout.aspx the session is cleared, so it finds no UserId and closes nothing a second time. After a timeout, or after PageAccessModule's Session.Abandon (without Clear), it finds the UserId and closes the open rows; an error is written to the error log |

A later sign-in of the same user also closes the earlier rows (spr_RecordLoginByUserId), without a logout time.

## Refusal paths

The session check has no Reason codes: the procedure only reads, and the module decides. The sign-in refusals are decided in Default.aspx; the only
procedure that returns a Reason in this flow is spr_ResetPasswordByUserId (Result, Reason), whose Reason the two change-password pages do not read.

| Case | Session | Message and code | Log line |
|---|---|---|---|
| User not in View_Users | Ended | "Your account is inactive. Contact the administrator." (`status=inactive`) | SESSION-ENDED, reason "missing" |
| The account is not active | Ended | "Your account is inactive. Contact the administrator." (`status=inactive`) | SESSION-ENDED, reason "inactive" |
| RoleCode differs from the session (trimmed, case ignored) | Ended | "Your access has changed. Please sign in again." (`status=changed`) | SESSION-ENDED, reason "role X to Y" |
| DepartmentSet differs from the session, or the session has none | Ended | "Your access has changed. Please sign in again." (`status=changed`) | SESSION-ENDED, reason "departments changed" (with the role reason when both differ) |
| Database error during the check | Kept | Safe error page (HTTP 500), or the error bar for an UpdatePanel postback; the next request checks again | SESSION-CHECK-ERROR, and the error log |
| Database error at sign-in | Not opened | "Database not connected" | The error log |

Sign-in refusals (Default.aspx):

| Case | Session | Message | Notes |
|---|---|---|---|
| No row for the Login ID | Not opened | The same refusal as for a wrong password | Both boxes emptied; the focus returns to the Login ID box |
| Password not accepted | Not opened | The same refusal as for an unknown Login ID | Both boxes emptied. |
| Password accepted, the account is not active | Not opened | "Your account is inactive. Contact the administrator." | Given only after a correct password. The status is read from the row of the lookup |
| Password accepted, no access state or not active | Not opened | The same inactive message | A second read, made just before the login is recorded |
| Database error in any step | Not opened | "Database not connected" (error kind) | The error log (class Login, `btnLogin_Click`) |

Change-password refusals (ChangePasswordFirst.aspx and Master/ChangePassword.aspx): "Please enter the correct old password." for an old password that
`VerifyPassword` does not accept; "Password length minimum of [n] characters in length" for a new password not longer than PasswordMinLength.
Both are shown on the page, nothing is saved.

The sign-in page compares `status` with the two fixed codes and shows fixed text; any other value shows nothing.
Unsaved work in the ended session is lost.

## Where each rule lives

| Rule | C# | Procedure |
|---|---|---|
| The lookup reads the row only; the Login ID match is case sensitive | Default.aspx.cs (btnLogin_Click), UserMgr.GetUserByLoginName | spr_GetUserByLoginName (Database/BMMS-Fix-Login-Procedures.sql) |
| The password check | Common.VerifyPassword (BMMSBAL/Common.cs), called by Default.aspx.cs, ChangePasswordFirst.aspx.cs and Master/ChangePassword.aspx.cs | none |
| The same refusal for an unknown Login ID and a wrong password | Default.aspx.cs (btnLogin_Click) | none |
| The status is checked after the password | Default.aspx.cs (btnLogin_Click, InactiveMessage) | none |
| What the session keeps at sign-in | Default.aspx.cs (btnLogin_Click) | spr_GetUserAccessState (read) |
| The login audit row | UserMgr.RecordLogin | spr_RecordLoginByUserId |
| The route to ChangePasswordFirst.aspx | Default.aspx.cs (typed password equals Common.DefaultPassword) | none |
| Old password and minimum length of a new password | ChangePasswordFirst.aspx.cs and Master/ChangePassword.aspx.cs (PageValidation); the confirmation and the character rule in BMMS/JScript/Validation.js | none |
| Who may write a password | UserMgr.ResetPasswordByUserId | spr_ResetPasswordByUserId, fn_UserChangeRefusal (action ResetPassword) |
| Which requests are checked | PageAccessModule (.aspx paths that are not public in PageAccess.xml) | none |
| The comparison | PageAccessModule.SessionMatches | none |
| Ending the session, the log line, the cookie | PageAccessModule.EndSession | none |
| The messages and the codes | Default.aspx.cs (InactiveMessage, AccessChangedMessage) and the constants StatusInactive and StatusChanged of PageAccessModule | none |
| Database error during the check | PageAccessModule (ReadAccessState, then Global.WriteSafeAnswer) | none |
| Closing the login rows | Logout.aspx.cs, Global.asax.cs (Session_End) | spr_AddEditAuditTrialLogin |

## Tables read and written

| Table or file | Read | Written | By |
|---|---|---|---|
| Users, Roles, Designation | Yes | No | spr_GetUserByLoginName (the lookup) |
| Users | Yes (the Login ID, for the audit row) | Yes (Password, UpdatedOn, UpdatedBy) | spr_RecordLoginByUserId (read); spr_ResetPasswordByUserId (write) |
| View_Users (Users, Roles and others) | Yes | No | spr_GetUserAccessState |
| User_Department | Yes (open rows, EffectiveTo NULL) | No | spr_GetUserAccessState |
| Audit_Trial_Login | No | Yes (earlier rows closed, one open row written at sign-in; open rows closed with a logout time at sign-out and at Session_End) | spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin (called by Logout.aspx and Session_End) |
| App_Data/PageAccessLog-yyyy-MM.txt | No | Yes (SESSION-ENDED, SESSION-CHECK-ERROR) | PageAccessModule |

## Drawn from

BMMS/Default.aspx.cs (btnLogin_Click, the `status` handling, the two message constants), BMMS/ChangePasswordFirst.aspx.cs
(btnChangePwd_Click, PageValidation), BMMS/Master/ChangePassword.aspx.cs (btnChangePwd_Click, PageValidation), BMMS/Logout.aspx.cs,
BMMS/Master/ResetPassword.aspx.cs (btnResetPassword_Click, for the Login side only), BMMS/Global.asax.cs (Session_End, WriteSafeAnswer),
BMMS/PageAccessModule.cs (ReadAccessState, SessionMatches, EndSession, the status constants, Log, Clean), BMMS/JScript/Validation.js
(ChangePasswordValidation, ChkPasswordRules), BMMS/XML/PageAccess.xml, BMMSBAL/UserMgr.cs (GetUserByLoginName, RecordLogin,
UserAccessState, GetUserAccessState, ResetPasswordByUserId), BMMSBAL/Common.cs (HashPassword, VerifyPassword, IsLoggedIn,
the constant DefaultPassword), BMMSBAL/Utilities.cs (AddEditAuditTrialLogin, GetLocalIPAddress), BMMSDAL/UserDB.cs
(GetUserByLoginName, RecordLogin, ResetPasswordByUserId, GetUserAccessState), BMMSDAL/UtilitiesDB.cs (AddEditAuditTrialLogin),
Database/BMMS-Fix-Login-Procedures.sql (spr_GetUserByLoginName), Database/BMMS-Fix-SessionCheck-Step51.sql (spr_GetUserAccessState), the
catalog of BMMS_Test at step 57 (spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin, spr_ResetPasswordByUserId, fn_UserChangeRefusal),
Database/README.md (sections Step RA1d and Step 29), Tests/packs/session-check/README.md.

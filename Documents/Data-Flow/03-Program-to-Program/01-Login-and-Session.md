# Program to Program: Login and Session

- Title: Program to Program: Login and Session
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SP1 (sign-in, passwords and session, database step 63: the body rewritten: Scope, Programs involved, Main flow, Sign-in, the new parts "Failed tries and the pause" and "Forced change and the first sign-in", Change Password, Reset Password, Refusal paths, Where each rule lives, Tables, Drawn from); LR1 (the page access log is one file per month: App_Data/PageAccessLog-yyyy-MM.txt in Programs involved, the diagram, the Flows table and Tables read and written); SF3 (the old-password refusal text of both change-password pages); WF2e3 (the new sections "Sign-in", "First sign-in and default password", "Change Password", "Reset Password (the Login side)" and "Sign-out"; Scope, Programs involved, Refusal paths, Where each rule lives, Tables read and written and Drawn from extended; one From/To row corrected); RA1d (the session check: what the session keeps at sign-in and the check on every request); the rest user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SP1, based on 86bdaf8 (the body); LR1, based on 32a068b (the log file name in four places); SF3, based on 7aff295 (the old-password refusal text of both change-password pages); WF2e3, based on dcc4cf8; RA1d, based on d642746
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SP1: git diff against 86bdaf8 of the files listed under "Drawn from", Database/BMMS-Fix-SignIn-Step63.sql (headers); for LR1: git diff of BMMS/PageAccessModule.cs (Log: the file name from LogRetention.PageAccessLogFileName, the clean-up after the line); for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2e3: BMMS/Default.aspx.cs (read in full), BMMS/ChangePasswordFirst.aspx.cs, BMMS/Master/ChangePassword.aspx.cs, BMMS/Logout.aspx.cs, BMMS/Master/ResetPassword.aspx.cs (read in full), BMMS/Global.asax.cs (Session_End), BMMS/MasterPage/Main.Master and MainNoMenu.Master (the Change Password and Logout links), BMMS/JScript/Validation.js (ChangePasswordValidation, ChkPasswordRules), BMMS/XML/PageAccess.xml and AppSettings.xml (the setting names only), BMMSBAL/UserMgr.cs (GetUserByLoginName, RecordLogin, GetUserAccessState, ResetPasswordByUserId, GetUserDataTableByUserId), BMMSBAL/Common.cs (HashPassword, VerifyPassword, DefaultPassword, IsLoggedIn: function names only, no value), BMMSBAL/Utilities.cs (AddEditAuditTrialLogin, GetLocalIPAddress), BMMSDAL/UserDB.cs and UtilitiesDB.cs, Database/BMMS-Fix-Login-Procedures.sql (spr_GetUserByLoginName), the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin, spr_ResetPasswordByUserId, fn_UserChangeRefusal, spr_GetUserAccessState), System-Manual/08-Security.md (sections "Sign-in and passwords" and "Session", read for consistency); for RA1d: BMMS/PageAccessModule.cs, BMMS/Default.aspx.cs, BMMS/Global.asax.cs (diff), BMMSBAL/UserMgr.cs and BMMSDAL/UserDB.cs (diff), Database/BMMS-Fix-SessionCheck-Step51.sql (read in full), Database/README.md (section Step RA1d), Tests/packs/session-check/README.md
- To confirm: nothing open
- Change record (WF2e3): the skeleton is written in full; the RA1d session-check part (diagram, From/To table, refusal table for the check) is kept. Corrected: the From/To row "The password check is not described here" now points to the section "Sign-in"; the Scope paragraph "This file holds, so far, ..." is replaced; the old To confirm line and the CONFIRM line on the password check, the first-login password change and the sign-out are closed; the table row "Database error at sign-in" is kept and the refusal table is extended; the System-Manual link is in one form and the system account is worded the same way throughout; security wording reduced to the pointer to System-Manual 08; review fixes applied.

## Scope

This file covers the whole life of a sign-in: the sign-in itself (Default.aspx: the lookup of the user row, the password check in C#,
the failed-try count and the pause, the status, the access state, the login audit row, the one-time sign-in key that fills a new
session, the route to ChangePasswordFirst.aspx or the Dashboard), the forced change of the password (ChangePasswordFirst.aspx), Change
Password (Master/ChangePassword.aspx), the Login side of an Admin's Reset Password, the sign-out (Logout.aspx and Session_End), and what
happens to a signed-in user on every later request (steps RA1d and SP1). A signed-in request to a page is compared with the database
before the page runs; when the user is missing or inactive, the sign-in stamp changed, the user must choose a new password, or the role
or the departments changed, the session ends and the user is sent to the sign-in page. A session waiting for a new password reaches only
ChangePasswordFirst.aspx. The check does not decide who may open which page (PageAccess.xml and the role checks of the pages do that).

The password storage, the password rule and the security notes of sign-in are in `System-Manual/08-Security.md, sections "Sign-in and
passwords" and "Session"`. The Admin page that resets a password is in 02-User-Master ("Reset Password (Admin page)"); the user's whole
life is in Data-Flow/04-Workflows/05-User-Life-Cycle.md.

Checked by the session check: every .aspx request that PageAccess.xml does not open to visitors, with its postbacks and UpdatePanel
postbacks, Report/ViewReport.aspx (the pop-up, the PDF stream, the Word export) and ChangePasswordFirst.aspx.
Not checked: Default.aspx, Logout.aspx, Error/ErrorPage.aspx, WebResource.axd, ScriptResource.axd and static
files. The project has no .ashx or .asmx.

## Programs involved

| Program | Part in this flow |
|---|---|
| Default.aspx (Default.aspx.cs) | The sign-in page: reads the user row, checks the password, records a failed try, checks the status and the access state, records the login, hands the session values over to a new session, routes the user; shows the fixed message for `?status=` |
| UserMgr.GetUserByLoginName, UserDB.GetUserByLoginName | Business and data layer of the lookup |
| spr_GetUserByLoginName | Read-only lookup of the user row by User ID (Users, Roles, Designation), with IsLocked; the password is not compared in it |
| Common.VerifyPassword, Common.HashPassword | The password check and the hashing, in C# (BMMSBAL/Common.cs) |
| UserMgr.RecordSignInFailure, UserDB.RecordSignInFailure, spr_RecordSignInFailure | One failed try: the count, the pause, the row of Sign_In_Failure (step 63) |
| UserMgr.SetMustChangePassword, spr_SetMustChangePassword | Marks a user who signed in with the default password (step 63) |
| UserMgr.RecordLogin, UserDB.RecordLogin | Business and data layer of the login audit row |
| spr_RecordLoginByUserId | Closes the earlier login rows of the user and writes a new open row; since step 63 refuses while a pause lasts and sets the count to 0 |
| Utilities.GetClientAddress | The browser's address as the web server saw it (step SP1) |
| Server cache (System.Web.Caching) | Holds the one-time sign-in entry for 60 seconds |
| ChangePasswordFirst.aspx (.cs) | The forced change of the password; ends the session at the sign-in page |
| Master/ChangePassword.aspx (.cs) | Change Password for a signed-in user; the session continues |
| Common.CheckNewPassword, Common.OldPasswordAccepted | The password rule; the old password as a sign-in try (BMMSBAL/Common.cs, step SP1) |
| UserMgr.ResetPasswordByUserId, UserDB.ResetPasswordByUserId | Business and data layer of the password write |
| spr_ResetPasswordByUserId, fn_UserChangeRefusal | The password write under the rule of action ResetPassword |
| Master/ResetPassword.aspx (.cs) | The Admin's reset to the default password (02-User-Master) |
| Logout.aspx (Logout.aspx.cs) | Sign-out: closes the login rows, clears and abandons the session |
| PageAccessModule (BMMS/PageAccessModule.cs) | Reads the access state once per request, compares it with the session, ends the session on a difference, keeps a session waiting for a new password on ChangePasswordFirst.aspx |
| UserMgr.GetUserAccessState, UserDB.GetUserAccessState | Business and data layer of the one read |
| spr_GetUserAccessState | The read-only procedure (step 51; two more columns since step 63) |
| Global.asax.cs | `Session_End` closes the open login rows; `Application_EndRequest` makes every cookie HttpOnly, and Secure on https; `WriteSafeAnswer` is the safe error page |
| spr_AddEditAuditTrialLogin | Closes the open login rows of a user (called by Logout.aspx and Session_End) |
| App_Data/PageAccessLog-yyyy-MM.txt | SESSION-ENDED and SESSION-CHECK-ERROR lines, in the file of the month (since step LR1; the files older than the retention are deleted once a day, System-Manual/09-Operations-and-Support.md, "Logs") |

## Main flow

The diagram is the session check with the sign-in step that fills the session. The sign-in itself is in the next section.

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

    U->>D: User ID, password
    D->>B: UserId
    B->>S: UserId
    S-->>B: RoleCode, RoleName, AccountStatus, IsSystem, DepartmentSet, MustChangePassword, SignInStamp
    B-->>D: UserAccessState
    D->>D: new session keeps the stamp, and the role and department set or the pending mark
    U->>M: any checked request
    M->>B: UserId of the session
    B->>S: UserId
    S-->>B: current access state
    B-->>M: UserAccessState
    alt everything equal, user active, no new password needed
        M->>P: the request runs
        P-->>U: the page
    else missing, inactive, stamp changed, new password needed, role or departments changed
        M->>L: SESSION-ENDED, user, page, reason
        M->>G: Session.Abandon
        G->>G: closes the open login rows
        M-->>U: redirect to Default.aspx with a fixed code, session cookie expired
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Default.aspx | User ID and password | Checked as described under "Sign-in" below |
| Default.aspx | UserMgr.GetUserAccessState | UserId | Made after the password is right and before the login is recorded; a missing or inactive user gets the inactive text |
| UserMgr.GetUserAccessState | spr_GetUserAccessState | UserId | Through UserDB.GetUserAccessState |
| spr_GetUserAccessState | Default.aspx | RoleCode, RoleName, AccountStatus, IsSystem, DepartmentSet, MustChangePassword, SignInStamp | DepartmentSet is Users.DepartmentId, a vertical bar, the open department rows with the home one marked "h" |
| Default.aspx | New session | The sign-in stamp; RoleCode, RoleName, DepartmentSet, or the pending mark for a user who must choose a new password | Through the one-time sign-in entry (see "Sign-in") |
| User | PageAccessModule | A checked request | On PostAcquireRequestState, before any page, master page or menu code |
| PageAccessModule | spr_GetUserAccessState | UserId | One call per request; the result is kept in HttpContext.Items and reused by RequireRole and HasRole |
| PageAccessModule | PageAccessLog-yyyy-MM.txt | SESSION-ENDED line | User, role, page without query string, "UserId [n]; [reason]" with the reason "missing", "inactive", "sign-in stamp changed ...", "a new password is needed", "role X to Y" or "departments changed" |
| PageAccessModule | Session | Session.Abandon without Clear | So Session_End still finds the UserId |
| Global Session_End | Audit_Trial_Login | Close the open login rows of the user | Through the audit procedure; inside a try/catch with an error log line; the UserId is read with int.TryParse |
| PageAccessModule | User | Redirect to Default.aspx with `?status=inactive`, `?status=signin` or `?status=changed`; the session cookie expired | An UpdatePanel postback gets the AJAX pageRedirect answer, the pop-up and the exports no half page or file |
| Default.aspx | User | A fixed message | See the refusal paths |

## Sign-in

Default.aspx, button handler `btnLogin_Click`. The User ID and the password are trimmed. The order is fixed: the user row, the
password and the pause, the status after the password, the access state, the login audit row, the default-password mark, the
hand-over to a new session, the route.

```mermaid
sequenceDiagram
    participant U as User browser
    participant D as Default.aspx
    participant L as spr_GetUserByLoginName
    participant C as Common.VerifyPassword
    participant F as spr_RecordSignInFailure
    participant A as spr_GetUserAccessState
    participant R as spr_RecordLoginByUserId
    participant K as Server cache

    U->>D: User ID, password
    D->>L: User ID only
    L-->>D: the user row with the stored password text and IsLocked, or no row
    D->>C: typed password, stored text or a dummy hash
    alt no row, password not accepted, or paused
        D->>F: UserId or 0, client address
        D-->>U: the one failure text, both boxes emptied
    else the account is not active
        D-->>U: Your account is inactive. Contact your Admin.
    else active
        D->>A: UserId
        A-->>D: role, status, department set, mark, stamp
        D->>R: UserId, client address, page address
        alt Result 0, paused meanwhile
            D-->>U: the one failure text
        else Result 1
            D->>K: one-time entry under a random key
            D-->>U: key cookie, session ended, redirect to Default.aspx
            U->>D: request with the key cookie, no session cookie
            D->>K: take the entry
            D-->>U: new session, ChangePasswordFirst.aspx or the Dashboard
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User | Default.aspx | User ID, password | The boxes hold at most the lengths of LoginIdMaxLength and PasswordMaxLength (browser limit); the browser script `LoginValidation` runs first |
| Default.aspx | spr_GetUserByLoginName | User ID | Through UserMgr.GetUserByLoginName and UserDB. The old parameters (password, address, page address) are still passed and ignored. The match on the User ID is case sensitive |
| spr_GetUserByLoginName | Default.aspx | Users.* (with the stored password text), DesignationName, RoleCode, RoleName, IsLocked | IsLocked is 1 while Users.LockedUntil is later than now (the database's clock); writes nothing |
| Default.aspx | Common.VerifyPassword | Typed password, stored password text | In C#. For a name that is no user against a fixed dummy hash, so the time does not tell whether the name exists |
| Default.aspx | spr_RecordSignInFailure | UserId (0 for no user), the client's address | On no row, a wrong password or a pause: kind U, F or L; at 5 F in a row the pause starts (see "Failed tries and the pause") |
| Default.aspx | spr_GetUserAccessState | UserId | After the password and the status; see "Main flow" |
| Default.aspx | spr_RecordLoginByUserId | UserId, the client's address (Utilities.GetClientAddress), the page address | Reads the user under a lock: while a pause lasts Result 0 and one Sign_In_Failure row of kind L; otherwise closes every earlier row of the user, writes one open row and sets the count to 0 |
| Default.aspx | spr_SetMustChangePassword | UserId | Only when the typed password is the default password and the user is not marked yet |
| Default.aspx | Server cache | UserId, UserName, LoginName, the sign-in stamp; DesignName, RoleCode, RoleName, the department-set key, NoRecord, IsSystem (or the pending mark); the target page | Key of 32 random bytes, 60 seconds, removed on use; never the password. A different user signed in before in this browser has the earlier login row closed |
| Default.aspx | User | Cookie BMMS_SignIn with the key; the session cookie expired; redirect to Default.aspx | The cookie is HttpOnly, SameSite=Lax, Secure on https, Path / |
| User | Default.aspx | The key cookie, no session cookie | ASP.NET gives the request a new session id. A request that still carries a session cookie is sent round once more with a new key, then refused |
| Default.aspx | New session | The values of the entry | Then a redirect to ChangePasswordFirst.aspx for a marked user, otherwise to DashBoard/Dashboard.aspx. An expired or used key: "The sign-in was not completed. Please sign in again." |

## Failed tries and the pause

spr_RecordSignInFailure (step 63) counts the wrong passwords of a user in a row (Users.FailedSignInCount). At the fifth, Users.LockedUntil is
set to now plus 15 minutes, the count goes back to 0 and one Audit_Trail_Master row is written (Users, SignInLock, by the user). A try while
the pause lasts is recorded (kind L) and not counted. Every failed try is one row of Sign_In_Failure with the time, the client's address and
the kind (F wrong password, L paused, U no such user); the login name is copied from Users only for a user that exists. The rows older than
LogRetentionDays are deleted each time a row is written. The same procedure is called for a wrong old password on the two change-password
pages (Common.OldPasswordAccepted).

A pause ends after 15 minutes; earlier by an Admin's Reset Password (spr_ResetPasswordByUserId clears the count and the pause, with one audit
row "Unlocked by password reset" when a pause was running), or from SSMS by a db_owner with spr_sys_UnlockUser. A successful sign-in sets the
count to 0.

## Forced change and the first sign-in

A user who must choose a new password (Users.MustChangePassword 1) is sent to ChangePasswordFirst.aspx. The mark is set by a sign-in with the
default password (spr_SetMustChangePassword), by an Admin's Reset Password, by the Save of a new user on User Master and for the six seed
users of Reset Database. The session of a marked user holds the user id, the names and the stamp, and the pending mark instead of the role
and the department set. PageAccessModule sends every other request of that session to ChangePasswordFirst.aspx and ends the session when the
user is missing, inactive, no longer marked or has another stamp.

```mermaid
sequenceDiagram
    participant U as User browser
    participant P as ChangePasswordFirst.aspx
    participant O as Common.OldPasswordAccepted
    participant N as Common.CheckNewPassword
    participant S as spr_ResetPasswordByUserId
    participant T as Users

    U->>P: old password, new password, confirmation
    P->>P: browser script ChangePasswordValidation
    U->>P: Save
    P->>O: the user row, old password
    alt wrong, or paused
        O->>O: spr_RecordSignInFailure for a wrong one
        P-->>U: Please enter the correct old password.
    else accepted
        P->>N: new password, confirmation, old password
        alt the rule is broken
            P-->>U: the message of the rule
        else
            P->>S: UserId, hash of the new password, acting user the same user
            S->>T: Password, MustChangePassword 0, new SignInStamp, UpdatedOn, UpdatedBy
            S-->>P: Result, Reason
            P-->>U: session ended, sign-in page: Your password was changed. Sign in with your new password.
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| User | ChangePasswordFirst.aspx | Old password, new password, confirmation | The page shows "Choose a new password before you continue. After the change, sign in again with the new password." and the rule list; the browser script checks the rule except "not the default password" and "not your current password" |
| ChangePasswordFirst.aspx | spr_GetUserByUserId | UserId of the session | Through UserMgr.GetUserDataTableByUserId; reads the stored password text |
| ChangePasswordFirst.aspx | Common.OldPasswordAccepted | The user row, the old password | VerifyPassword, then the pause read by spr_GetUserByLoginName (IsLocked); a wrong one is recorded by spr_RecordSignInFailure; while paused even the right one is refused. One text: "Please enter the correct old password." |
| ChangePasswordFirst.aspx | Common.CheckNewPassword | New password, confirmation, old password | Server side; the messages are in System-Manual/08-Security.md, "The password rule" |
| ChangePasswordFirst.aspx | spr_ResetPasswordByUserId | UserId, hash of the new password, UpdatedBy (the same user) | Through UserMgr and UserDB. The hash comes from Common.HashPassword |
| spr_ResetPasswordByUserId | fn_UserChangeRefusal | Acting user, user, action ResetPassword | An own account is allowed for every role; Reason 8 when the acting user is missing or inactive; for another user's account only an Admin passes (Reason 4 otherwise), and the system account's password only by itself (Reason 7) |
| spr_ResetPasswordByUserId | Users | Password, MustChangePassword 0, a new SignInStamp, UpdatedOn, UpdatedBy | In a transaction; no history row |
| ChangePasswordFirst.aspx | User | Session.Abandon, the session cookie expired, redirect to Default.aspx?status=pwchanged | The sign-in page shows "Your password was changed. Sign in with your new password." A refusal of the database: "Your password was not changed. Please try again." |

## Change Password

Master/ChangePassword.aspx is for a signed-in user of any role (PageAccess.xml roles `*`). The header of both master pages has the link
"Change Password" next to "Logout". The page has the same three boxes, the same rule list and browser script, the same server checks
(Common.OldPasswordAccepted, Common.CheckNewPassword) and the same call (UserMgr.ResetPasswordByUserId with the hash of the new password and the
same user as acting user) as ChangePasswordFirst.aspx. The difference is the end: the session reads the new stamp (spr_GetUserAccessState) and
continues, and the page shows "Your password was changed. Use it the next time you sign in. Any other open session of yours has ended." The
user's other sessions hold the old stamp and end at their next request. If the new stamp cannot be read, the session ends as after
ChangePasswordFirst. The system account changes its own password here and nowhere else (Reset Password does not list it).

## Reset Password (the Login side)

An Admin resets a password on Master/ResetPassword.aspx (02-User-Master, "Reset Password (Admin page)"): the page runs
`UserMgr.CheckUserChange` with action ResetPassword, then `UserMgr.ResetPasswordByUserId` with the hash of the default password and the Admin as
acting user. What the Login side sees:

- The user's stored password is now the hash of the default password, the user is marked to choose a new password, a running pause and the
  count are cleared, and the stamp is new: the user's open session, if any, ends at its next request ("Your password was changed or reset.
  Please sign in again.").
- At the next sign-in the default password is accepted, the status and access state are checked as in "Sign-in", and the new session goes to
  ChangePasswordFirst.aspx. After the change the user signs in again with the new password and reaches the Dashboard.
- An inactive user is reset too (the Admin page lists the user with "(inactive)"); that user still gets the inactive message at sign-in until an
  Admin activates the account.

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
| Logout.aspx | spr_AddEditAuditTrialLogin | UserId from the session (Common.SessionUserId) | Through Utilities.AddEditAuditTrialLogin and UtilitiesDB. Closes the user's rows that are open: the status becomes closed and the logout time is set. An error is swallowed (try/catch with no log line) so it never stops the sign-out |
| Logout.aspx | Session | Session.Clear, then Session.Abandon | The cache is set to no-cache; then Response.Redirect to ~/Default.aspx with the request ended |
| Global Session_End | spr_AddEditAuditTrialLogin | UserId, when the session still holds one | Runs when a session is abandoned or times out. After Logout.aspx the session is cleared, so it finds no UserId and closes nothing a second time. After a timeout, or after PageAccessModule's Session.Abandon (without Clear), it finds the UserId and closes the open rows; an error is written to the error log |

A later sign-in of the same user also closes the earlier rows (spr_RecordLoginByUserId), without a logout time.

## Refusal paths

The session check has no Reason codes: the procedure only reads, and the module decides. The sign-in refusals are decided in Default.aspx.

| Case | Session | Message and code | Log line |
|---|---|---|---|
| User not in View_Users | Ended | "Your account is inactive. Contact your Admin." (`status=inactive`) | SESSION-ENDED, reason "missing" |
| The account is not active | Ended | "Your account is inactive. Contact your Admin." (`status=inactive`) | SESSION-ENDED, reason "inactive" |
| The sign-in stamp differs (password changed or reset, or Reset Database) | Ended | "Your password was changed or reset. Please sign in again." (`status=signin`) | SESSION-ENDED, reason "sign-in stamp changed (password changed or reset, or Reset Database)" |
| A full session, but the user must choose a new password | Ended | "Your password was changed or reset. Please sign in again." (`status=signin`) | SESSION-ENDED, reason "a new password is needed" |
| A session waiting for a new password: the stamp changed, or the user is no longer marked | Ended | `status=signin`, or `status=changed` | SESSION-ENDED |
| RoleCode differs from the session (trimmed, case ignored) | Ended | "Your access has changed. Please sign in again." (`status=changed`) | SESSION-ENDED, reason "role X to Y" |
| DepartmentSet differs from the session, or the session has none | Ended | "Your access has changed. Please sign in again." (`status=changed`) | SESSION-ENDED, reason "departments changed" (with the role reason when both differ) |
| Database error during the check | Kept | Safe error page (HTTP 500), or the error bar for an UpdatePanel postback; the next request checks again | SESSION-CHECK-ERROR, and the error log |

Sign-in refusals (Default.aspx):

| Case | Session | Message | Notes |
|---|---|---|---|
| No row for the User ID, a wrong password, or a pause | Not opened | "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." | One text for all three; both boxes emptied; one Sign_In_Failure row |
| Password accepted, the account is not active | Not opened | "Your account is inactive. Contact your Admin." | Given only after a correct password and no pause |
| Password accepted, no access state or not active | Not opened | The same inactive message | A second read, made just before the login is recorded |
| Paused meanwhile by another sign-in (spr_RecordLoginByUserId Result 0) | Not opened | The one failure text | The procedure has recorded the try |
| The one-time key expired, used or refused | Not opened | "The sign-in was not completed. Please sign in again." | |
| Database error in any step | Not opened | "Database not connected" (error kind) | The error log (`btnLogin_Click`) |

Change-password refusals (ChangePasswordFirst.aspx and Master/ChangePassword.aspx): "Please enter the correct old password." for a wrong old
password or during a pause; the messages of the password rule; "Your password was not changed. Please try again." when the database refuses.
All are shown on the page, nothing is saved.

The sign-in page compares `status` with the four fixed codes (inactive, changed, pwchanged, signin) and shows fixed text; any other value shows
nothing. Unsaved work in the ended session is lost.

## Where each rule lives

| Rule | C# | Procedure |
|---|---|---|
| The lookup reads the row only; the User ID match is case sensitive | Default.aspx.cs (btnLogin_Click), UserMgr.GetUserByLoginName | spr_GetUserByLoginName |
| The password check | Common.VerifyPassword (BMMSBAL/Common.cs) | none |
| One failure text; the failed try recorded | Default.aspx.cs (btnLogin_Click, SignInFailedMessage), UserMgr.RecordSignInFailure | spr_RecordSignInFailure |
| The pause (5 in a row, 15 minutes) | none | spr_RecordSignInFailure, spr_GetUserByLoginName (IsLocked), spr_RecordLoginByUserId |
| The status is checked after the password | Default.aspx.cs (btnLogin_Click, InactiveMessage) | none |
| The new session at sign-in | Default.aspx.cs (StartSignIn, HandOver, CompleteSignIn), PageAccessModule.ExpireSessionCookie | none |
| The forced change | Default.aspx.cs (the default password), PageAccessModule (the pending session) | spr_SetMustChangePassword, spr_ResetPasswordByUserId, spr_AddEditUser, spr_sys_ResetDatabase (the mark) |
| The password rule | Common.CheckNewPassword; the browser copy in BMMS/JScript/Validation.js | none |
| The old password as a sign-in try | Common.OldPasswordAccepted | spr_RecordSignInFailure |
| Who may write a password | UserMgr.ResetPasswordByUserId | spr_ResetPasswordByUserId, fn_UserChangeRefusal (action ResetPassword) |
| Which requests are checked | PageAccessModule (.aspx paths that are not public in PageAccess.xml) | none |
| The comparison | PageAccessModule.SessionMatches, PendingSessionMatches | none |
| Ending the session, the log line, the cookie | PageAccessModule.EndSession, EndSessionAfterPasswordChange | none |
| The cookie flags | Web.config httpCookies, Global.asax.cs (Application_EndRequest) | none |
| The messages and the codes | Default.aspx.cs (the message constants) and the Status constants of PageAccessModule | none |
| Database error during the check | PageAccessModule (ReadAccessState, then Global.WriteSafeAnswer) | none |
| Closing the login rows | Logout.aspx.cs, Global.asax.cs (Session_End) | spr_AddEditAuditTrialLogin |

## Tables read and written

| Table or file | Read | Written | By |
|---|---|---|---|
| Users, Roles, Designation | Yes | No | spr_GetUserByLoginName (the lookup) |
| Users | Yes | Yes (FailedSignInCount, LockedUntil; MustChangePassword; Password, SignInStamp, UpdatedOn, UpdatedBy) | spr_RecordSignInFailure, spr_RecordLoginByUserId, spr_SetMustChangePassword, spr_ResetPasswordByUserId |
| Sign_In_Failure | No | Yes (one row per failed try; old rows deleted) | spr_RecordSignInFailure, spr_RecordLoginByUserId (kind L) |
| Audit_Trail_Master | No | Yes (one row when a pause starts or a reset ends it) | spr_RecordSignInFailure, spr_ResetPasswordByUserId |
| View_Users (Users, Roles and others) | Yes | No | spr_GetUserAccessState |
| User_Department | Yes (open rows, EffectiveTo NULL) | No | spr_GetUserAccessState |
| Audit_Trial_Login | No | Yes (earlier rows closed, one open row written at sign-in; open rows closed with a logout time at sign-out and at Session_End) | spr_RecordLoginByUserId, spr_AddEditAuditTrialLogin (called by Logout.aspx and Session_End) |
| App_Data/PageAccessLog-yyyy-MM.txt | No | Yes (SESSION-ENDED, SESSION-CHECK-ERROR) | PageAccessModule |

## Drawn from

BMMS/Default.aspx.cs (btnLogin_Click, StartSignIn, HandOver, CompleteSignIn, the `status` handling, the message constants),
BMMS/ChangePasswordFirst.aspx(.cs), BMMS/Master/ChangePassword.aspx(.cs), BMMS/Logout.aspx.cs, BMMS/Master/ResetPassword.aspx.cs
(for the Login side only), BMMS/Global.asax.cs (Session_End, Application_EndRequest, WriteSafeAnswer), BMMS/PageAccessModule.cs
(ReadAccessState, SessionMatches, PendingSessionMatches, EndSession, EndSessionAfterPasswordChange, ExpireSessionCookie, the status
constants, Log), BMMS/JScript/Validation.js, BMMS/XML/PageAccess.xml, BMMS/Web.config (httpCookies), BMMSBAL/UserMgr.cs,
BMMSBAL/Common.cs (HashPassword, VerifyPassword, CheckNewPassword, OldPasswordAccepted, SessionUserId, the constant DefaultPassword),
BMMSBAL/Utilities.cs (AddEditAuditTrialLogin, GetClientAddress), BMMSDAL/UserDB.cs, BMMSDAL/UtilitiesDB.cs,
Database/BMMS-Fix-SignIn-Step63.sql (the headers of the nine procedures), Database/BMMS-Fix-SessionCheck-Step51.sql, the catalog of
BMMS_Test at step 57 (spr_AddEditAuditTrialLogin, fn_UserChangeRefusal), Database/README.md (sections Step RA1d, Step 29 and Step SP1),
Tests/packs/session-check/README.md, Tests/packs/sign-in/README.md.

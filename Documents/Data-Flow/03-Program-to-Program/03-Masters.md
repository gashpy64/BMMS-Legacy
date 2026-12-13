# Program to Program: Master Lists

- Title: Program to Program: Master Lists
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX11 (database step 74 and code: a department or designation that users have cannot be made inactive, Reasons 48 and 49, the locks and the two indexes); SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX8 (database step 72 and code: the order of Department, Subject Type and Member Type kept by BMMS (Up and Down, a new row at the end, a delete closes the gap); the generated Member Type Code; the new section "Up and Down"; the messages and the rules); SX2 (code only: the confirmation naming the row (M11), the form kept open on a refused save (M13), the member uploads written after the save (M14)); SX1 (code only: the delete success text, the error handling of seven delete handlers, the Member Type tooltip, the Committee Member appointment date message and fee box); MD1 (database step 68 and code: the greyed Delete in "The master lists" with its diagram, one sentence in "Delete rules"); RA2 (database step 67 and code: Member Master, Committee Master and Committee Member Tag / UnTag for the Controller only, in the page list, the menu, the page checks and the procedures; the committee mail list Controller only); SP3b3 (database step 66: the acting user and the role checked in the save and delete procedures of Member, Committee, Committee Member, Designation, Subject Type, Decision Type and the Department delete; the result row of every save; the Committee mail only after a saved committee; the Committee Member delete message shown after the list is reloaded: "The master lists", "Who can use each master", "Messages of the masters", "Main flow", "Refusal paths", "Where each rule lives"); SF3 (the Display Order No check of Department and Subject Type on the server, the Committee texts "greater than zero" and the master-record text); WF2e3 (the master lists written: Department, Designation, Member Type, Subject Type, Decision Type, Member, Committee, Committee Member Tag / UnTag; new sections "The master lists", "Who can use each master", "Delete rules", "Messages of the masters"; "Scope", "Programs involved", "Refusal paths", "Where each rule lives", "Tables read and written", "Drawn from" extended; closes DA-G-005); IU1 (step 55: the Committee Created and Updated mail is sent again, to the same users as the alert rows; one shared rule); UD1b (step 53: no alert row for the Admin role on a committee save); user-ud1a
- Commit: 469651e
- Last updated by: SX11, based on 469651e (the parts named under Applies to); SX10, based on 7dd5b74 (the quoted message texts); SX8, based on 304cf8b (the parts named under Applies to); SX2, based on 06dc583 (the parts named under Applies to); SX1, based on 7f10511 (the parts named under Applies to); MD1, based on a8d8ab4 (the parts named under Applies to); RA2, based on 24dfa31 (the parts named under Applies to); SP3b3, based on 7bd3b94 (the parts named under Applies to); SF3, based on 7aff295 (the Display Order No check of Department and Subject Type on the server, the Committee texts "greater than zero" and the master-record text); WF2e3, based on dcc4cf8 (the master lists; the committee alert and mail sections were last updated by IU1, based on 79f50ea, and are kept as they were)
- Status: Draft
- Verified against: for SX11: the step's diff (git diff of 469651e against the working tree: BMMS/Master/Designation.aspx.cs, BMMSBAL/DepartmentMgr.cs and MeetingMgr.cs, BMMSDAL/DepartmentDB.cs), Database/BMMS-Fix-InactiveInUse-Step74.sql (header), Database/README.md section Step SX11 and the tester run 2026-12-13_202952; for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX8: the step's diff (git diff of 304cf8b against the working tree: BMMS/Master/Department, SubjectType and MemberType (.aspx, .aspx.cs), BMMSBAL/Common.cs (GridMove), DepartmentMgr.cs, SubjectTypeMgr.cs, MemberTypeMgr.cs, BMMSDAL/DepartmentDB.cs, SubjectTypeDB.cs, MemberTypeDB.cs, BMMS/JScript/Validation.js), Database/BMMS-Fix-MasterOrder-Step72.sql (header and the move procedures); for SX2: git diff against 06dc583 of the Master pages (Committee, CommitteeMember, DecisionType, Department, Designation, Member, MemberType, SubjectType, User .aspx and .aspx.cs) and BMMSBAL/Common.cs (GridDelete); owner tests of 2026-12-12 (M11, M13, M14 passed); for SX1: git diff against 7f10511 of the Master pages (Committee, CommitteeMember, DecisionType, Department, Designation, Member, MemberType, SubjectType .aspx.cs) and BMMSBAL/Common.cs (GridDelete.FailedMessage); BMMS/XML/AppSettings.xml (delete_msg, delete_reference); owner tests of 2026-12-11; for MD1: git diff against a8d8ab4 of the nine Master pages, BMMSBAL/Common.cs (GridDelete), Database/BMMS-Fix-MastersInUse-Step68.sql; for RA2: git diff against 24dfa31 of BMMS/XML/PageAccess.xml, BMMS/UserControl/MenuUserControl.ascx, BMMS/Master/Member.aspx.cs, Committee.aspx.cs and CommitteeMember.aspx.cs; Database/BMMS-Fix-ControllerMasters-Step67.sql (the role lines); Database/README.md (section Step RA2); for SP3b3: git diff against 7bd3b94 of BMMS/Master/Member.aspx.cs, Committee.aspx.cs, CommitteeMember.aspx.cs, Designation.aspx.cs, SubjectType.aspx.cs, DecisionType.aspx.cs, Department.aspx.cs, BMMSBAL (the Mgr classes, MeetingMgr.FromTable) and BMMSDAL (the DB classes); Database/BMMS-Fix-MastersActingUser-Step66.sql (the role and acting-user lines); Database/README.md (section Step SP3b3); the owner's tests of 2026-12-10 as given; for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2e3: BMMS/Master/Department.aspx.cs, Designation.aspx.cs, MemberType.aspx.cs, SubjectType.aspx.cs, DecisionType.aspx.cs, Member.aspx.cs, Committee.aspx.cs, CommitteeMember.aspx.cs (the save, validation and delete handlers; no .aspx markup was needed), BMMSBAL/DepartmentMgr.cs, MemberTypeMgr.cs, MemberMgr.cs, MeetingMgr.cs (MeetingChangeResult.RefusalMessage, MeetingChangeReason), Common.cs (GetAppSetting), BMMSDAL/DepartmentDB.cs, DesignationDB.cs, MemberTypeDB.cs, SubjectTypeDB.cs, MemberDB.cs, CommitteeDB.cs, CommitteeMemberDB.cs, CommonDB.cs (ExecuteProcedure), BMMS/UserControl/MenuUserControl.ascx, BMMS/XML/PageAccess.xml, BMMS/XML/AppSettings.xml (keys delete_reference, delete_msg, data.notDelete), BMMS/PageAccessModule.cs (RequireRole, the module); the catalog of BMMS_Test at step 57 (catalog-20261128-3172059: spr_AddEditDepartment, spr_AddEditDesignation, spr_AddEditSubjectType, spr_AddEditDecisionType, spr_AddEditMemberType, spr_AddEditMember, spr_AddEditCommittee, spr_AddEditCommitteeMember, spr_DeleteDepartmentByDeptId, spr_DeleteDesignationByDesignationId, spr_DeleteMemberTypeByMemberTypeId, spr_DeleteSubjectTypeBySubjectTypeId, spr_DeleteDecisionTypeByDecisionTypeId, spr_DeleteMemberByMemberId, spr_DeleteCommitteeByCommitteeId, spr_DeleteCommitteeMemberByCommitteeMemberId), Database/BMMS-Fix-Delete-Procedures.sql, BMMS-Fix-FK-Procedures.sql, BMMS-Fix-MemberTypes-Step21.sql, BMMS-Fix-RoleAccess-Step40.sql, BMMS-Fix-UserHistory-Step39.sql, BMMS-Fix-GovernanceLog-Step56.sql (spr_AddEditDepartment); for IU1: the step's diff (BMMS/Master/Committee.aspx.cs, BMMSBAL/AlertMgr.cs, BMMSDAL/AlertDB.cs), Database/BMMS-Fix-InactiveUsers-Step55.sql, BMMS-Test-InactiveUsers-Step55.sql, Database/README.md (section Step IU1); for UD1b: Database/BMMS-Fix-DepartmentApprovers-Step53.sql (the alert insert of spr_AddEditCommittee and the comment), Database/README.md (section Step UD1b)
- To confirm: nothing open
- Change record (WF2e3): the master lists written (the Scope line that the lists were not written, the CONFIRM lines and the old To confirm line removed). The committee alert and mail text is unchanged. Corrected in the committee alert text: nothing. Code findings of this step are listed in the step record, not here. WF2e3 correction (consistency pass): checked against 02, 11 and 13 (no audit row for the master saves and deletes, department status change in the governance log) and against the code texts of Reasons 4, 8 and 25; no text changed. WF2e3: security review Low fixes: the committee flag is written as a meaning (marked deleted), and KA and KD have their meaning (department activated, department deactivated) at the first use.

## Scope

This file covers the master lists on the Master menu and the committee alert and mail.

The master lists: Department Master, Designation Master, Member Type, Subject Type, Decision Type (the five code masters, Admin
only), Member Master, Committee Master and Committee Member Tag / UnTag (Controller only since step RA2; Admin and Controller
before). For each it says the screen's
add, edit and delete, the procedure called, the delete rule, the messages, and who can use it. User Master is in
02-User-Master.md. Meeting Master, Meeting - Member Tag / UnTag and Attendance are on the same menu but are in
07-Meeting.md; they are not repeated here.

The committee alert and mail: who gets the alert and who gets the mail when a committee is created (CC, Created mail) or
updated (CU, Updated mail). Since step IU1 (database step 55) both follow one rule, fn_FunctionalUsers: every active user other
than the person who saved, the protected system account and the users of the Admin role. The Committee mail had been switched
off in Committee.aspx.cs since the baseline; since step IU1 it is sent after a successful save, by the path of the Meeting page.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/Department.aspx(.cs) | Page | Department Master: list, Add, Edit, Delete, Up and Down (since SX8); asks the department code from the next-code read |
| Master/Designation.aspx(.cs) | Page | Designation Master |
| Master/MemberType.aspx(.cs) | Page | Member Type: the scope (Committee or Meeting), Up and Down (since SX8; the display order was typed before), the code shown read-only (generated since SX8), the reserved check on Edit |
| Master/SubjectType.aspx(.cs) | Page | Subject Type: code, name, status, Up and Down (since SX8; the order number was typed before) |
| Master/DecisionType.aspx(.cs) | Page | Decision Type: code, name, status |
| Master/Member.aspx(.cs) | Page | Member Master: the member's details, photo and resume files |
| Master/Committee.aspx(.cs) | Page | Committee Master; saves the committee, then builds and sends the Created or Updated mail |
| Master/CommitteeMember.aspx(.cs) | Page | Committee Member Tag / UnTag: the members of one committee |
| DepartmentMgr, DesignationMgr, MemberTypeMgr, SubjectTypeMgr, DecisionTypeMgr, MemberMgr, CommitteeMgr, CommitteeMemberMgr and their DB classes | BAL, DAL | Pass the call to the procedure; DepartmentMgr, MemberTypeMgr and MeetingChangeResult turn a Reason into the message |
| Common.GetAppSetting | BAL | Reads a message text from XML/AppSettings.xml (the key delete_reference and two others) |
| spr_AddEditDepartment, spr_AddEditDesignation, spr_AddEditSubjectType, spr_AddEditDecisionType, spr_AddEditMemberType, spr_AddEditMember, spr_AddEditCommittee, spr_AddEditCommitteeMember | Procedures | Save (insert or update) |
| spr_DeleteDepartmentByDeptId, spr_DeleteDesignationByDesignationId, spr_DeleteMemberTypeByMemberTypeId, spr_DeleteSubjectTypeBySubjectTypeId, spr_DeleteDecisionTypeByDecisionTypeId, spr_DeleteMemberByMemberId, spr_DeleteCommitteeByCommitteeId, spr_DeleteCommitteeMemberByCommitteeMemberId | Procedures | Delete after the reference checks |
| AlertMgr, AlertDB | BAL, DAL | Call spr_GetMeetingCommitteeMailId |
| Mail_Mgr | Mail | Sends the committee mail (the ML2c address checks) |
| fn_FunctionalUsers | Function | The one list of users for the alert rows and the mail (UserId, EmailId) |
| spr_GetMeetingCommitteeMailId | Procedure | Returns the addresses for the Bcc of the mail (the same procedure as for the meeting mail) |

## The master lists

All eight pages work the same way. The page shows the list. Add opens the form (the code of a Department, Designation, Subject
Type, Decision Type, Member and Committee is filled by a next-code read and cannot be typed; Member Type takes the code typed;
the status choice is disabled on Add and open on Edit, except on Committee where it is disabled on both; Committee Member has no status). Save calls the save procedure once. Edit fills the form from the row.
Delete calls the delete procedure from the list and reloads the list. Cancel returns to the list.

Since step MD1 (database step 68) the list also says which rows are in use. The list procedure returns, at the end of each
row, the counts that its delete procedure checks and CanDelete (spr_GetDepartment, spr_GetDesignation, spr_GetSubjectType,
spr_GetDecisionType, spr_GetMember, spr_GetCommittee; Committee Member Tag / UnTag reads the new
spr_GetCommitteeMemberForUnTag). The page greys out Delete on a row with CanDelete 0 and sets the reason as its tooltip from
the counts above 0 (BMMSBAL Common.cs, GridDelete.Reason), for example "In use on 2 user rows and 1 member row: it cannot
be deleted". Member Type has done this since step 21; since step SX1 its tooltip is made by GridDelete.Reason too
("committee member" and "meeting member" rows). The delete procedure still checks: a row that
became in use after the list was shown is refused with the message of "Delete rules".

Since step SX2 (M11) the confirmation names the row. The fixed `OnClientClick` of each Delete button was taken out of the
markup; the RowDataBound handler of each page sets it with `GridDelete.SetConfirm` (BMMSBAL Common.cs), which passes the
text through `HttpUtility.JavaScriptStringEncode`: "Delete the [master] [name]? This cannot be undone." (the old "Delete
this [master]? ..." when the name is empty), "Delete the user [name] ([login])? ..." on User Master,
"Remove [member] from the committee [committee]?" on Committee Member Tag / UnTag, and on the meeting pages
"Delete meeting [no] of [committee]? ..." and "Remove [member] from meeting [no]?" (07-Meeting).

Since step SX2 (M13) a refused save keeps the form open with the values typed and the message: the handler returns before
it closes the panel and reloads the list. Only a row that no longer exists closes the form: Reason 4 (NotFound) on the
pages that use MeetingChangeResult (Designation, Subject Type, Decision Type, Member, Committee, Committee Member, and
Meeting and Meeting Member in 07-Meeting), Reason 3 with detail "NotFound" on Member Type. Department and User Master keep the
form open on every refusal (they have no not-found reason). Committee Member and Meeting Member show the message before the
member details are cleared.

```mermaid
flowchart LR
    L[list procedure] -->|rows, counts, CanDelete| P[master page]
    P -->|CanDelete 0| G[Delete greyed, reason as tooltip]
    P -->|CanDelete 1| D[Delete enabled]
    D -->|OK to the confirmation| S[delete procedure: counts again, then the delete]
```

```mermaid
sequenceDiagram
    participant U as Admin or Controller
    participant P as Master page
    participant B as Mgr and DB class
    participant S as save or delete procedure
    participant T as the master table

    U->>P: Save (Add or Edit)
    P->>P: page checks (duplicate name, dates)
    P->>B: the fields, the acting user
    B->>S: one call
    S->>T: insert or update
    S-->>B: Result, Reason and ReasonDetail
    B-->>P: the result, or the message for the Reason
    P-->>U: "[Item] [name] was saved." / "... was updated." (green) or the refusal text (red)
    U->>P: Delete (a row of the list)
    P->>B: the id, the acting user
    B->>S: one call
    S->>S: the acting user and the role (step 66, Member Type since step 21)
    S->>T: the reference counts, then the delete
    S-->>B: Result, Reason and ReasonDetail
    B-->>P: the result, or the message for the Reason
    P->>P: reload the list
    P-->>U: "[Item] [name] was deleted." or the refusal text
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin or Controller | Master page | The fields, Save or Delete | Admin: the five code masters; Controller: Member, Committee, Committee Member (since step RA2 the Controller only; the Admin had them too before) |
| Master page | Mgr and DB class | The fields and the signed-in user id (Common.SessionUserId(), from the session only; 0 without a session) | Every page sends it as CreatedBy and UpdatedBy and, on a delete, as the acting user; never a value from the page |
| DB class | Save or delete procedure | One call | Every save and delete procedure checks the acting user and the role (Member Type since step 21, the Department save since step 56, the others since step 66) |
| Save procedure | Master table | Insert (code Save) or update (code Update) | |
| Delete procedure | Master table | The delete, after the reference counts | See "Delete rules" |
| Procedure | Master page | Result, Reason and ReasonDetail (every master since step 66; before, Designation, Subject Type, Decision Type, Member and Committee answered with the number of rows affected or nothing) | See "Messages of the masters" |

### The masters, one by one

| Master (menu text) | Page, procedure to save | Fields the page sends | Add and Edit checks on the page |
|---|---|---|---|
| Department Master | Department.aspx, spr_AddEditDepartment | Code (next-code read), name, status (since SX8 no order number: the procedure puts a new row at the end and an Edit keeps the place; before SX8 the Display Order No was typed and checked, step SF3) | Name not equal (any case) to another department's name: "Duplicate Department not allowed". The procedure checks the acting user (Reasons 8 and 4); an Edit that changes the status between active and inactive writes a row of type KA (department activated) or KD (department deactivated) to Governance_Change_Log in the same transaction (15-Governance-Matrix.md); a new department and an Edit that keeps the status write none. Since step 74 an Edit from active to inactive is refused (Reason 48) while a user has the department (below) |
| Designation Master | Designation.aspx, spr_AddEditDesignation | Code (next-code read), name, status | "Duplicate Designation not allowed" (the same name test). Since step 74 an Edit from active to inactive is refused (Reason 49) while a user has the designation (below) |
| Member Type | MemberType.aspx, spr_AddEditMemberType | Name, Used On (Committee or Meeting), status; the code box is read-only (since SX8: on Add it shows the next code, MT and three digits, and the procedure generates the code under the table lock, ignoring the posted one; ReasonDetail CodesUsedUp when none is left; an Edit keeps the code); no display order (since SX8 a new row goes to the end) | "Used On is required field"; the procedure checks the acting user, a reserved type, the lengths (1 to 50 characters), the characters, the duplicate code and the duplicate name (Reason 3 with the field), and refuses a change of Used On while the type is in use (Reason 5) |
| Subject Type | SubjectType.aspx, spr_AddEditSubjectType | Code (next-code read), name, status (since SX8 no order number, as Department) | "Duplicate Subject Type not allowed" |
| Decision Type | DecisionType.aspx, spr_AddEditDecisionType | Code (next-code read), name, status | "Duplicate Decision Type not allowed" |
| Member Master | Member.aspx, spr_AddEditMember | Code (next-code read), name, sex, designation, date of birth, address, city, state, PIN, date of joining, e-mail, DIN, photo, resume, relieving date, status | "Date of Birth should not be greater than current date"; "Date of Join should not be greater than current date"; "Date of Join should be greater than Date of Birth"; "Date of Relieving should be greater than Date of Join". No duplicate check. A photo or a resume chosen on the form is written to the Files folders by the page before the procedure is called |
| Committee Master | Committee.aspx, spr_AddEditCommittee | Code (next-code read), name, Board, incorporation date, meeting starting number, colour, cessation date, status | "Duplicate Committee Name not allowed"; "Incorporation Date is required."; "Meeting starting no must be greater than zero." A save writes the alert and sends the mail (below) |
| Committee Member Tag / UnTag | CommitteeMember.aspx, spr_AddEditCommitteeMember | Committee (chosen first), member (only the members not yet tagged to that committee are offered on Add), member type, appointment date, cessation date, fee applicable, fee | "Choose a Committee Name, then press Add." (Add without a committee); "No UnTagged Members Available for this Committee"; "Appointment Date must be on or after the committee's Incorporation Date ([dd-MMM-yyyy]). Choose that date or a later one." (without a date in brackets, ending "Choose a later date.", when the committee has none; step SX1). On an Edit the fee box is enabled only when fee applicable is Yes (step SX1, as on an Add). The member types offered are the active types of the Committee scope (plus the row's own type on an Edit) |

A save that the procedure accepts shows "[Item] [name] was saved." (an Add) or "[Item] [name] was updated." (an
Edit) in the success style (since SX10, SaveText.Saved; before it "Successfully Saved"); since SX10 a refused save is in
the error style (red; before it the warning style), the colour chosen from the page's saved flag, not from the text. A text the page builds from a refusal is shown in
the warning style; "Record Not Saved" is shown in the error style.

### Up and Down (since SX8)

Department Master, Subject Type and Member Type keep their order themselves (database step 72): the numbers are 1 to n
with no gap, a new row goes to the end, a delete moves every row below it up one place, and the columns Display Order
(Department, Subject Type) and the order of Member Type (one list for committee and meeting types together) are no
longer typed. The order sets the drop-downs of each master and, for Member Type, the order of the members in the
attendance of the minutes.

```mermaid
flowchart LR
  P[Master page, Up or Down] -->|row id, neighbour id, U or D, acting user| B[DepartmentMgr / SubjectTypeMgr / MemberTypeMgr .Move...]
  B --> D[DepartmentDB / SubjectTypeDB / MemberTypeDB .Move...]
  D --> S[spr_MoveDepartment / spr_MoveSubjectType / spr_MoveMemberType]
  S -->|swap the two order numbers, one transaction| T[(Department / Subject_Type / Member_Type)]
  S -->|Result, Reason, ReasonDetail| P
```

| Step | What happens |
|---|---|
| The page shows the list | GridMove.InDisplayOrder: Up and Down work only while the list is in its order; after a click on another heading both buttons are greyed ("Sort by Display Order to move rows"). Up is greyed on the first row of the whole list and Down on the last |
| The click | The page sends the row and the neighbour it showed above (Up) or below (Down), from the whole list, not only the grid page. A move posted while the list is sorted otherwise is refused on the page: "Nothing was moved: the list is not in Display Order. Click the Display Order heading, then use Up or Down." |
| The procedure | Checks the acting user as the master's save does (Reason 8; 4, or 38 for Subject Type), locks the table as Add and Delete do, and swaps the two numbers when the neighbour is still the one shown. Reason 44 (already first or last), 45 (the neighbour changed) or 46 (the row is gone) write nothing |
| The answer | A move that worked shows no message; the list is reloaded, the Department grid (10 rows a page) shows the page of the moved row and the focus goes back to the same button. A refused move shows its text (below) and reloads the list. No audit row and no governance row are written, as for an Edit |

## Who can use each master

PageAccess.xml (mode Enforce in the repository file) lists the pages as follows. The menu shows the entries to the same roles, so
a role without the entry does not see the link; the page access module still refuses a typed address (the "Access denied" page,
HTTP 403).

| Master | PageAccess.xml roles | Menu | Check on the page | Check in the procedure |
|---|---|---|---|---|
| Department Master | admin | Master menu, Admin | RequireRole admin in Page_Load (role read from the database) | spr_AddEditDepartment: Reason 8 (acting user missing or inactive), Reason 4 (not an Admin). spr_DeleteDepartmentByDeptId since step 66: Reason 8, Reason 38 |
| Designation Master | admin | Master menu, Admin | RequireRole admin | Since step 66 the save and the delete: Reason 8, Reason 38 |
| Member Type | admin | Master menu, Admin | RequireRole admin | spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId: Reason 8, Reason 4 |
| Subject Type | admin | Master menu, Admin | RequireRole admin | Since step 66 the save and the delete: Reason 8, Reason 38 |
| Decision Type | admin | Master menu, Admin | RequireRole admin | Since step 66 the save and the delete: Reason 8, Reason 38 |
| Member Master | controller (since RA2) | Master menu, Controller | RequireRole controller (Page_Load, Save, the row command; since SP3a, Controller only since RA2) | Since step 66 the save and the delete: Reason 8, Reason 38; since step 67 Controller only (the Admin and the system account get Reason 38) |
| Committee Master | controller (since RA2) | Master menu, Controller | RequireRole controller (Page_Load, Save, the row command; since SP3a, Controller only since RA2) | Since step 66 the save and the delete: Reason 8, Reason 38; since step 67 Controller only (the Admin and the system account get Reason 38); spr_GetMeetingCommitteeMailId, read after the save, refuses a role other than Controller (Reason 4; since step 67) |
| Committee Member Tag / UnTag | controller (since RA2) | Master menu, Controller | RequireRole controller (Page_Load, Save, the row command; since SP3a, Controller only since RA2) | Since step 66 the save and the delete: Reason 8, Reason 38; since step 67 Controller only (the Admin and the system account get Reason 38); Reason 4 of spr_AddEditCommitteeMember still means a Code other than Save or Update, or a row that does not exist |

## Delete rules

Each delete is a procedure that counts the rows that point at the record and deletes only when every count is zero. The
procedures are in Database/BMMS-Fix-Delete-Procedures.sql (step 2) and the later scripts named in the table.

| Master | Refused when | Reason and answer | Message on the page |
|---|---|---|---|
| Department | An agenda item has the department, or a user has it as home department | Result 0, Reason 5 | The in-use message |
| Department | No reference as above, but a user is still mapped to the department now (an open mapping) | Result 0, Reason 25, detail "Mapped" with the user names, in order | "This department cannot be deleted: it is mapped to [user names]. Remove it from them in User Master first, or make it inactive." |
| Department | Only closed mappings exist (a mapping that ended) | Result 0, Reason 25, detail "History" | "This department cannot be deleted: it is used in the department history of users. Make it inactive instead." |
| Designation | A user or a member has the designation | Result 0 | The in-use message |
| Member Type | The type is reserved (the application uses it for the minutes, the notices and their signer) | Reason 7 | "This member type is reserved: the application uses it for the minutes, the notices and their signer, so it cannot be changed or deleted." |
| Member Type | Committee Member or Meeting Member rows use it | Reason 5, detail "[n] committee, [m] meeting" | "This member type is in use ([n] committee, [m] meeting member rows), so it cannot be deleted. You can make it inactive instead." |
| Member Type | The row does not exist | Reason 3, detail "NotFound" | "This member type no longer exists. Reload the page." |
| Subject Type | An agenda item has the subject type | Result 0 | The in-use message |
| Decision Type | A minute has the decision type | Result 0 | The in-use message |
| Member | A committee member row, a meeting member row, or a meeting (as Chairman) has the member | Result 0 | The in-use message |
| Committee | A meeting or a committee member row has the committee | Result 0 | The in-use message |
| Committee | The committee is marked as a master record (the committee is marked deleted in Committee.IsDelete); checked by the page before the procedure | no procedure call | "This is a master record, so you cannot delete it." |
| Committee Member (UnTag) | Attendance exists for the same committee and member | Result 0 | The in-use message |

The list procedures give the same counts (step 68), so Delete is greyed on such a row and these refusals come only for a row
that became in use after the list was shown. The in-use message is the text of the key delete_reference in XML/AppSettings.xml, read by Common.GetAppSetting: "You cannot
delete this record, because it has references." The pages show it when the procedure answers Result 0. Since step SX1 a
call that raises an error is handled in two ways on Member, Committee, Committee Member, Designation, Subject Type, Decision
Type and Department: a foreign-key error (SqlException 547) is written to the error log and shows the in-use message; any
other error is written to the error log and shows "Nothing was deleted. The [master] could not be deleted because of an
error. Try again. If it happens again, tell your Admin." (for the Admin "... contact BMMS support."; since SX10; BMMSBAL
Common.cs, GridDelete.FailedMessage and ErrorEnding). Before SX1
every error showed the in-use message and was not logged. Since step SX1 every master shows the success text of the key
delete_msg: "Record deleted successfully." (before: Committee only; the others "Record Deleted Successfully"). Since SX10 every master names the item instead ("Department HRD was deleted.", GridDelete.DeletedMessage with the name read from the grid row; "The department was deleted." when it cannot be read); the key delete_msg is no longer read. The text of data.notDelete is the master-record
refusal above. Member Type and Department show their own texts as in the table. A deleted department or member type
without a reference is removed; there is no soft delete: the way to retire a record is to make it inactive.

```mermaid
sequenceDiagram
    participant A as Admin
    participant P as Department.aspx.cs
    participant M as DepartmentMgr.DeleteDepartment
    participant S as spr_DeleteDepartmentByDeptId
    participant T as Agenda, Users, User_Department, Department

    A->>P: Delete
    P->>M: department id
    M->>S: department id
    S->>T: count Agenda rows, then Users rows
    alt a reference is found
        S-->>M: Result 0, Reason 5
        M-->>P: the in-use message
    else none
        S->>T: open mappings in User_Department
        alt an open mapping
            S-->>M: Result 0, Reason 25, "Mapped" and the names
            M-->>P: "This department cannot be deleted: it is mapped to [user names]. Remove it from them in User Master first, or make it inactive."
        else only closed mappings
            S-->>M: Result 0, Reason 25, "History"
            M-->>P: "This department cannot be deleted: it is used in the department history of users. Make it inactive instead."
        else no mapping
            S->>T: delete the department
            S-->>M: Result 1
            M-->>P: null
        end
    end
    P-->>A: "[Item] [name] was deleted.", or the refusal text
```

| From | To | Data | Notes |
|---|---|---|---|
| Department.aspx.cs | DepartmentMgr.DeleteDepartment | Department id | An error raised by the call shows the in-use message |
| spr_DeleteDepartmentByDeptId | Agenda, Users | Counts by DepartmentId | Users counts the home department |
| spr_DeleteDepartmentByDeptId | User_Department | Open mappings (EffectiveTo empty), then any mapping | Step 39 (UserHistory-Step39) |
| spr_DeleteDepartmentByDeptId | Department | The delete | Only when Result is 1 |
| DepartmentMgr.DeleteDepartment | Department.aspx.cs | The message, or nothing when deleted | The names are HTML-encoded |

## Messages of the masters

| Text | Where | When |
|---|---|---|
| "[Item] [name] was saved." / "[Item] [name] was updated." (Meeting by its Meeting No, Committee Member and Meeting Member by the member; was "Successfully Saved" until SX10) | Every master page | The save returned Result 1. The Committee page shows it after the save when the mail went out. Since SX8 an Add on Department, Subject Type and Member Type adds " The new [department / subject type / member type] is at the end of the list (place [n])."; Member Type first adds ". Member Type Code: [code]." |
| "Record Not Saved" | Department, Designation, Subject Type, Decision Type, Member, Committee | The save returned Result 0 with a Reason that has no text of its own (Reason 0: nothing was written; Department: such as Reason 3) |
| "Record Not Saved" | Member Type, Committee Member | The default of the Reason table when the Reason has no text of its own |
| "Duplicate [master] not allowed" | Department, Designation, Subject Type, Decision Type; "Duplicate Committee Name not allowed" on Committee | The name equals another row's name on the loaded list; the test is made by the page |
| "Another member type already has this code." and "Another member type already has this name." | Member Type | Reason 3 with detail DuplicateCode or DuplicateName |
| "Member Type Code must be 1 to 50 characters, without line breaks, tabs or characters the database cannot store." (and the same for Name), "Choose where the member type is used: Committee or Meeting.", "Choose a status." | Member Type | Reason 3 with detail MemberTypeCode, MemberTypeName, MemberScope, StatusId (the code check still applies to an Edit; before SX8 also DisplayOrder, "Display Order must be a number from 0 to 9999.") |
| "Not saved: no Member Type Code is left (MT001 to MT999 are used). Nothing was changed." | Member Type Add | Reason 3 with detail CodesUsedUp (since SX8) |
| "Nothing was moved: this [department / subject type / member type] is already the first in the list." (or "... the last in the list.") | Department, Subject Type, Member Type: Up or Down | Reason 44 (since SX8) |
| "Nothing was moved: the list was changed by someone else in the meantime. The list was reloaded; check the order and press Up or Down again." | The same | Reason 45 |
| "Nothing was moved: this [department / subject type / member type] no longer exists. The list was reloaded." | The same | Reason 46 |
| "Nothing was moved: your account is not active. Sign in again." and "Nothing was moved: only an Admin can change the Display Order." | The same | Reason 8; Reason 4 (Department, Member Type) or 38 (Subject Type) |
| "Nothing was moved. The list was reloaded; try again." | The same | Any other answer |
| "This member type is in use ([n] committee, [m] meeting member rows), so it cannot be moved to the other tagging page." | Member Type Edit | Reason 5: Used On changed while Committee Member or Meeting Member rows use the type |
| "Only an Admin can change member types." | Member Type | Reason 4 |
| "Nothing was saved. Department [name] cannot be made inactive: [n] users have it as their department or manage it: [names]. In User Master, move them to another department, or take it off their departments managed, first." ("1 user has it as their department or manages it") | Department Edit | Reason 48 (since step 74). ReasonDetail "[n]\|[the first five user names]"; more than five add " and [n] more"; MeetingChangeReason.InUseMessage; the name is the stored one (MeetingChangeReason.StoredName); red, the form stays open |
| "Nothing was saved. Designation [name] cannot be made inactive: [n] users have it: [names]. Give them another designation in User Master first." | Designation Edit | Reason 49 (since step 74), the same way |
| "Not saved: only an Admin can change departments. Nothing was changed." | Department | Reason 4 |
| "Not saved: your account is not active. Sign in again. Nothing was changed." | Department | Reason 8 |
| "Your session is no longer valid. Please log in again." | Member Type, Member, Committee, Committee Member, Designation, Subject Type, Decision Type; the Department delete | Reason 8 |
| "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." (on a delete: "Nothing was deleted: your role does not allow this change. ...") | Member, Committee, Committee Member, Designation, Subject Type, Decision Type; the Department delete | Reason 38 (step 66) |
| "The member type [type] cannot be used here: it is inactive or belongs to the other tagging page. Reload the page and choose another type." | Committee Member | Reason 13 of spr_AddEditCommitteeMember |
| "The meeting or member no longer exists. Reload the page." | Committee Member | Reason 4 (the same text the meeting pages use for their Reason 4) |
| "[Item] [name] was deleted." (for example "Department HRD was deleted."; "The [item] was deleted." when the name cannot be read) | Every master | The delete was done (since SX10, GridDelete.DeletedMessage; before it the AppSettings.xml key delete_msg "Record deleted successfully.") |
| "You cannot delete this record, because it has references." | Every master | The in-use message (AppSettings.xml key delete_reference): Reason 21 of the step 66 delete procedures, Reason 5 of the Department delete. Committee Member shows it (and every other delete message) after the list is reloaded; before SP3b3 the reload hid it. Since step SX1 also a foreign-key error (SqlException 547) of the delete, written to the error log |
| "Nothing was deleted. The [master] could not be deleted because of an error. Try again. If it happens again, tell your Admin." (Admin pages: "... contact BMMS support.") | Member, Committee, Committee Member, Designation, Subject Type, Decision Type, Department | Any other error of the delete call, written to the error log (step SX1, GridDelete.FailedMessage) |

The Edit button of a reserved member type shows the reserved text and does not open the form. On an Edit of a member type that is
in use, Used On is disabled with the note "In use on [n] committee and [m] meeting member rows, so it stays on this page."

## Main flow

The committee alert and mail (steps UD1b and IU1; unchanged).

```mermaid
sequenceDiagram
    participant C as Controller
    participant P as Committee.aspx.cs
    participant S as spr_AddEditCommittee
    participant F as fn_FunctionalUsers
    participant T as Committee, Alert_Master, Alert_User_Map
    participant M as spr_GetMeetingCommitteeMailId
    participant X as Mail_Mgr

    C->>P: Save the committee
    P->>S: committee fields, acting user
    S->>S: the acting user and the role (Reason 8 or 38: nothing written, no mail)
    S->>T: the committee row
    S->>F: the users for the alert
    S->>T: the alert (CC on Save, CU on Update)
    S->>T: one unread row for each user of the list, except the person who saved
    S-->>P: Result, Reason and ReasonDetail (the mail below only when Result is 1)
    P->>M: acting user
    M->>F: the users for the mail
    M-->>P: the addresses of those users, except the person who saved (Reason 0)
    alt no address in the list
        P-->>C: green "The committee was saved. No mail was sent because there were no recipients."
    else addresses found
        P->>X: To the person who saved, Bcc the list
        X-->>P: Success or an error
        P-->>C: "Committee [name] was saved." (or "... was updated."), or the warning "The committee was saved, but the mail could not be sent. If it happens again, tell your Admin."
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| Controller | Committee.aspx | The committee fields | The Controller only since step RA2 |
| Committee.aspx | spr_AddEditCommittee | Committee fields, acting user | Through CommitteeMgr and CommitteeDB; the save comes first |
| spr_AddEditCommittee | Alert_Master, Alert_User_Map | The alert CC or CU and one unread row per recipient | Since step 53 the Admin role is not a recipient; older Admin rows stay and are not listed; since step 55 the users come from fn_FunctionalUsers |
| Committee.aspx | spr_GetMeetingCommitteeMailId | The acting user | After the save, through AlertMgr and AlertDB |
| spr_GetMeetingCommitteeMailId | Committee.aspx | The Bcc addresses, and the Reason | Reason 8: the acting user is missing, 0 or inactive; Reason 4: a role other than Controller (since step 67; Admin and Controller before); then no rows |
| Committee.aspx | Mail_Mgr | To: the address of the person who saved; Bcc: the list | The ML2c address checks apply |

A user without an address keeps the alert row and gets no mail. The mail is read again after the save; it is not taken from
the alert rows of the event.

## Refusal paths

| Case | Where | What the page does |
|---|---|---|
| The master's page check fails (duplicate name, date rule, missing value) | The page, before any call | The warning text of "Messages of the masters"; no procedure is called; the form stays open |
| A role not listed for the page | PageAccessModule, RequireRole | The "Access denied" page (HTTP 403); no handler runs |
| Department save: Reason 8 or 4 | spr_AddEditDepartment | The two "Not saved" texts; nothing changed |
| Department or Designation made inactive while users have it: Reason 48 or 49 (since step 74) | spr_AddEditDepartment, spr_AddEditDesignation | The in-use text with the count and up to five names, in red; nothing saved, no governance row; the form stays open |
| Member Type save or delete: Reasons 3, 4, 5, 7, 8 | spr_AddEditMemberType, spr_DeleteMemberTypeByMemberTypeId | The texts of "Messages of the masters" and "Delete rules"; since step SX2 every refused save keeps the form open, except Reason 3 NotFound |
| Committee Member save: Reason 4 or 13 | spr_AddEditCommitteeMember | The two texts above; since step SX2 Reason 13 keeps the form open, Reason 4 (not found) reloads the list |
| Any master save or delete: Reason 8 or 38 (step 66) | The save and delete procedures of Member, Committee, Committee Member, Designation, Subject Type, Decision Type; the Department delete | The two texts of "Messages of the masters"; nothing written; Committee sends no mail |
| A delete with a reference | The delete procedures | The in-use message, or the Department texts |
| The Bcc procedure refuses (Reason not 0) | Committee.aspx.cs GenerateMail | Logs "spr_GetMeetingCommitteeMailId refused the acting user" with the Reason; the committee stays saved; the page shows the warning "The committee was saved, but the mail could not be sent. If it happens again, tell your Admin." |
| No address in the list | Committee.aspx.cs GenerateMail | No mail is sent; green "The committee was saved. No mail was sent because there were no recipients." |
| The mail fails (address check or send) | Mail_Mgr, Committee.aspx.cs | The committee stays saved; the warning above; the error is written to the error log |
| The save itself fails | The page | The error page, as before. For the Committee page nothing is mailed |

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Admin only for the five code masters | RequireRole admin in Page_Load of Department, Designation, MemberType, SubjectType, DecisionType; PageAccess.xml | spr_AddEditDepartment (Reasons 8, 4), spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId (Reasons 8, 4); since step 66 spr_DeleteDepartmentByDeptId and the Designation, Subject Type and Decision Type save and delete procedures (Reasons 8, 38) |
| Controller only for Member, Committee, Committee Member (since RA2; Admin and Controller before) | PageAccess.xml, the menu and RequireRole controller (since SP3a; Controller only since RA2) | Since step 66 the save and delete procedures (fn_ActingUserRefusal, Reasons 8, 38; one role line each, 'controller' since step 67) |
| Duplicate name (Department, Designation, Subject Type, Decision Type, Committee) | PageValidation of each page, on the list already loaded, any case | none |
| Duplicate code and name of a member type, lengths, characters | PageValidation (Used On) | spr_AddEditMemberType (Reason 3) |
| The order of Department, Subject Type and Member Type: 1 to n, a new row at the end, a delete closes the gap, one place up or down (since SX8) | GridMove (BMMSBAL/Common.cs): the buttons, the neighbour, the sort check, the texts | The save, delete and move procedures of the three masters (Reasons 44, 45, 46) |
| The Member Type Code is generated (since SX8) | MemberType.aspx.cs shows the next code read-only | fn_NextMemberTypeCode, in spr_AddEditMemberType under the table lock |
| Reserved member types cannot be changed or deleted | MemberType.aspx.cs (Edit), MemberTypeMgr.ReservedMessage | spr_AddEditMemberType and spr_DeleteMemberTypeByMemberTypeId (Reason 7) |
| A member type in use cannot be deleted or moved to the other scope | MemberTypeMgr.RefusalMessage | The same two procedures (Reason 5, with the counts) |
| A department mapped to users, or in their history, cannot be deleted | DepartmentMgr.DeleteDepartment (the texts) | spr_DeleteDepartmentByDeptId (Reason 25) |
| The other delete reference checks | The pages show delete_reference | The delete procedures (see "Delete rules") |
| A committee marked as a master record cannot be deleted | Committee.aspx.cs (key data.notDelete) | none |
| The member type of a committee member must be an active Committee-scope type (an Edit may keep its own) | CommitteeMember.aspx.cs (the list offered), MeetingChangeResult.RefusalMessage (Reason 13) | spr_AddEditCommitteeMember |
| Appointment date not before the committee's incorporation date | CommitteeMember.aspx.cs PageValidation | none |
| A department status change is logged | none | spr_AddEditDepartment (KA, KD in Governance_Change_Log) |
| A department or designation that a user has stays active (since step 74): any user, active or inactive, with it as home department (Users.DepartmentId) or an open Departments managed row (User_Department, EffectiveTo empty), or with the designation (Users.DesignationId). Only the change from active to inactive is checked. On a user Update the procedure checks again under its lock only a changed designation and newly posted departments, not a changed home department (the page checks it, outside the lock; Known items in Database/README.md) | MeetingChangeReason.InUseMessage (BMMSBAL/MeetingMgr.cs) words the refusal | spr_AddEditDepartment (Reason 48), spr_AddEditDesignation (Reason 49); each locks its row (UPDLOCK, HOLDLOCK), then the user rows, the same order as spr_AddEditUser; the indexes IX_Users_DepartmentId and IX_Users_DesignationId |
| Users of the alert rows and of the mail: active, not the system account, not the Admin role | none | fn_FunctionalUsers, read by spr_AddEditCommittee and spr_GetMeetingCommitteeMailId |
| Not the person who saved | none | spr_AddEditCommittee (rows), spr_GetMeetingCommitteeMailId (Bcc) |
| The To of the mail is the person who saved | Committee.aspx.cs MailToActingUser | none |
| No recipients: no mail, green message | Committee.aspx.cs GenerateMail | none |
| A mail failure never undoes the save | Committee.aspx.cs | none |

None of the eight saves or deletes writes a row to Audit_Trail_Master (11-Audit-Trail.md); only the department status change goes
to Governance_Change_Log.

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_AddEditDepartment | Users, Roles (the acting user), Department; since step 74 Users and User_Department (the users who have it) | Department; Governance_Change_Log (KA or KD, through spr_WriteGovernanceChange) |
| spr_DeleteDepartmentByDeptId | Agenda, Users, User_Department | Department (delete) |
| spr_AddEditDesignation | Users, Roles (the acting user, since step 66); since step 74 Designation and Users (the users who have it) | Designation |
| spr_AddEditSubjectType, spr_AddEditDecisionType | none | Subject_Type, Decision_Type |
| spr_DeleteDesignationByDesignationId | Users, Member | Designation (delete) |
| spr_DeleteSubjectTypeBySubjectTypeId | Agenda | Subject_Type (delete) |
| spr_DeleteDecisionTypeByDecisionTypeId | Minutes | Decision_Type (delete) |
| spr_AddEditMemberType | Users, Roles, Member_Type, Committee_Member, Meeting_Member | Member_Type |
| spr_DeleteMemberTypeByMemberTypeId | Users, Roles, Member_Type, Committee_Member, Meeting_Member | Member_Type (delete) |
| spr_AddEditMember | none | Member; on an Edit with a relieving date, Committee_Member (CessationDate set where it was empty) |
| spr_DeleteMemberByMemberId | Committee_Member, Meeting_Member, Meeting | Member (delete) |
| spr_AddEditCommittee (committee part) | Users (the creator's department) | Committee |
| spr_DeleteCommitteeByCommitteeId | Meeting, Committee_Member | Committee (delete) |
| spr_AddEditCommitteeMember | Committee_Member, Member_Type | Committee_Member |
| spr_DeleteCommitteeMemberByCommitteeMemberId | Committee_Member, Attendance | Committee_Member (delete) |
| spr_AddEditCommittee (alert part) | Users, Roles (through fn_FunctionalUsers) | Alert_Master, Alert_User_Map |
| spr_GetMeetingCommitteeMailId | Users, Roles (through fn_FunctionalUsers) | none |

Member photo and resume files are written by Member.aspx.cs under the Files folder (MemberPhoto, MemberResume); no other
master writes a file. Since step SX2 (M14) the order is: the page works out the names from the member code it holds
("[code]-Photo.jpg", "[code]-Resume.Doc"; on Add the code comes from the next-code read when Add is pressed), writes each
chosen upload to a temporary file beside its place ("[name].upload-[guid].tmp", StageUpload) BEFORE the save, and calls
spr_AddEditMember. If a temporary file cannot be written, nothing is saved ("Nothing was saved. The chosen file could not
be stored on the server. ..."). After Result 1 the temporary file is copied over the member's file (CommitUpload); a copy
that fails leaves the member saved with "The member was saved, but the [photo|resume|photo and the resume] could not be
stored. Edit the member, choose the file again and save." A refused save, or an error, deletes the temporary files
(DiscardUpload; a delete that fails is written to the error log and leaves the .tmp file). Before SX2 the files were
written with SaveAs before the save, so a refused save had already replaced the member's files. A refused save with a file
chosen adds " Choose the file again before you save." to its message. The page access module and RequireRole read the user through the access-state
read (spr_GetUserAccessState) as described in 01-Login-and-Session.md.

## Drawn from

BMMS/Master/Department.aspx.cs, Designation.aspx.cs, MemberType.aspx.cs, SubjectType.aspx.cs, DecisionType.aspx.cs,
Member.aspx.cs, Committee.aspx.cs (btnSave_Click, PageValidation, grvCommittee_RowCommand, GenerateMail, MailToActingUser, the
messages), CommitteeMember.aspx.cs; BMMSBAL/DepartmentMgr.cs (AddEditDepartment, DeleteDepartment), MemberTypeMgr.cs
(RefusalMessage, ReservedMessage), MeetingMgr.cs (MeetingChangeResult.RefusalMessage); BMMSDAL/DepartmentDB.cs,
MemberTypeDB.cs, MemberDB.cs, CommitteeDB.cs, CommitteeMemberDB.cs; BMMS/XML/AppSettings.xml, PageAccess.xml;
BMMS/UserControl/MenuUserControl.ascx; the catalog procedure texts named in "Verified against";
Database/BMMS-Fix-InactiveUsers-Step55.sql (fn_FunctionalUsers, spr_GetMeetingCommitteeMailId, spr_AddEditCommittee),
Database/BMMS-Fix-DepartmentApprovers-Step53.sql (spr_AddEditCommittee, the alert insert and the comment), Database/README.md
(sections Step IU1 and Step UD1b).

Since step SX11: BMMS/Master/Designation.aspx.cs (the Reason 49 branch), BMMSBAL/DepartmentMgr.cs (AddEditDepartment), MeetingMgr.cs
(MeetingChangeReason: DepartmentInUse, DesignationInUse, InUseMessage, StoredName), BMMSDAL/DepartmentDB.cs (AddEditDepartment, ReasonDetail),
Database/BMMS-Fix-InactiveInUse-Step74.sql (header), Database/README.md (section Step SX11).

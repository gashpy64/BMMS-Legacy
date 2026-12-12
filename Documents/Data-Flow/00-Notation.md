# Data-Flow Notation

- Title: Data-Flow Notation
- Audience: Developers, installers, Gashpy Software
- Shipped: No
- Applies to: WF2e4 (the example re-checked against the text installed at step 57: two writes, two refusals and the message table added; the "Swim lanes" paragraph and the flowchart direction rule now say top-down, `flowchart TB`); UD1b (the Reason 24 row of the example, reworded); MR1 (one table row of the example: Reason 24); user-ud1a
- Commit: fc7320a
- Last updated by: WF2e4, based on fc7320a; UD1b, based on db1d641 (the Reason 24 row; the rest as WF2a)
- Status: Draft
- Verified against: for WF2e4: the catalog text of BMMS_Test at step 57 (spr_AddEditUser, fn_ManagerReleaseRefusal,
  spr_SetManagerAlertRows, spr_WriteGovernanceUserChanges, spr_WriteGovernanceChange), BMMS/Master/User.aspx.cs
  (btnSave_Click), BMMSBAL/UserMgr.cs (UserChangeResult, RefusalMessage, UserChangeReason),
  BMMSDAL/UserDB.cs (AddEditUser), Database/BMMS-Fix-ManagerRelease-Step52.sql (read for the Reason 24 history only:
  its fn_ManagerReleaseRefusal and spr_AddEditUser are replaced by step 53 and step 56), the workflow files of
  04-Workflows (all use `flowchart TB`); earlier: BMMS/Master/User.aspx.cs (btnSave, UserMgr.AddEditUser),
  BMMSBAL/UserMgr.cs (AddEditUser, UserChangeResult), BMMSDAL/UserDB.cs (AddEditUser calls
  spr_AddEditUser), Database/BMMS-Fix-UserHistory-Step39.sql
- To confirm:

"Data flow" in these documents means the flow of data from one program to another: from a page
to a business-layer (BAL) method, to a data-layer (DAL) method, to a stored procedure, to a table,
and out again to a file or a mail. Every diagram is Mermaid, so it renders on GitHub and in the
Word and PDF exports.

## Shapes

| Element | Shape | Mermaid syntax | Example |
|---|---|---|---|
| Page (.aspx, user control) | Rounded box | `id("text")` | `pUser("User Master - User.aspx")` |
| BAL or DAL method | Rectangle | `id["text"]` | `bSave["UserMgr.AddEditUser"]` |
| Table | Cylinder | `id[("text")]` | `tUsers[("Users")]` |
| Stored procedure or function | Hexagon | `id{{"text"}}` | `sSave{{"spr_AddEditUser"}}` |
| File or mail | Parallelogram | `id[/"text"/]` | `fMail[/"Mail to the Manager"/]` |
| External actor (a person in a role, the mail server) | Stadium | `id(["text"])` | `aAdmin(["Admin"])` |

Rules:

- Node ids start with a letter for the kind: `a` actor, `p` page, `b` BAL, `d` DAL, `s` procedure
  or function, `t` table, `f` file or mail.
- Labels are always in double quotes, so brackets and dots in names do not break the diagram.
- Every arrow carries a label naming the data, in the direction the data moves:
  `pUser -->|"user details, departments"| bSave`.
  A read is drawn from the table to the procedure (`tUsers -->|"current role"| sSave`), a write
  from the procedure to the table.
- A refusal is a dashed arrow labelled with the Reason code and its meaning:
  `sSave -.->|"Reason 24: last active Manager"| pUser`.
- One diagram shows one main flow. Side flows go in their own diagram.
- Flowcharts run top-down (`flowchart TB`, the same as `TD`) so they stay readable on an A4 page in
  the exports; left-to-right (`LR`) only for short flows of four or five nodes. A diagram that gets too
  wide is split in two.

## Table after each diagram

Every diagram is followed by a table with one row per arrow, then the list of files it was drawn
from:

| From | To | Data | Notes |
|---|---|---|---|

"Drawn from:" lists the files, procedures and Test scripts read, with the section or method name.

## Sequence diagrams

Program-to-program files show the main flow as a `sequenceDiagram`. Participants are named by
kind and name (`participant P as User.aspx`); refusal paths are `alt` blocks, each labelled with
its Reason code; the place where each rule lives (C# method and procedure) is listed in a table
after the diagram.

## Swim lanes

Mermaid has no swim-lane diagram. Workflows use `flowchart TB` (top-down, as the workflow files do)
with one `subgraph` per role (the lane) and the steps of that role inside it. Decisions are diamonds `id{"question"}`. Every
workflow ends with a decision-points table:

| Decision | Who | Rule | Where it lives |
|---|---|---|---|

## Example: saving a user on User Master

```mermaid
flowchart TB
    aAdmin(["Admin"])
    pUser("User Master - User.aspx")
    bMgr["UserMgr.AddEditUser"]
    dDb["UserDB.AddEditUser"]
    sSave{{"spr_AddEditUser"}}
    tUsers[("Users")]
    tRole[("User_Role")]
    tDept[("User_Department")]
    tAlert[("Alert_User_Map")]
    tGov[("Governance_Change_Log")]

    aAdmin -->|"user details, role, departments"| pUser
    pUser -->|"user object, department list"| bMgr
    bMgr -->|"parameters"| dDb
    dDb -->|"parameters"| sSave
    sSave -->|"user row"| tUsers
    sSave -->|"role history row"| tRole
    sSave -->|"department history rows"| tDept
    sSave -->|"approval alert rows of a new Manager, rows closed for a Manager who leaves (through spr_SetManagerAlertRows)"| tAlert
    sSave -->|"governance change rows (through spr_WriteGovernanceUserChanges)"| tGov
    sSave -->|"Result, Reason, ReasonDetail"| dDb
    dDb -->|"result table"| bMgr
    bMgr -->|"UserChangeResult"| pUser
    pUser -->|"message"| aAdmin
    sSave -.->|"Reason 24: last active Manager"| pUser
    sSave -.->|"Reason 31: Reporting Person not allowed"| pUser
```

| From | To | Data | Notes |
|---|---|---|---|
| Admin | User Master | User details, role, departments | Departments are offered for a Manager only |
| User Master | UserMgr.AddEditUser | User object and department list | Called from the Save button |
| UserMgr.AddEditUser | UserDB.AddEditUser | Parameters | |
| UserDB.AddEditUser | spr_AddEditUser | Parameters | One call, one result row |
| spr_AddEditUser | Users | The user row | Insert or update |
| spr_AddEditUser | User_Role | Role history row | Closes the old row, opens the new one on a role change |
| spr_AddEditUser | User_Department | Department history rows | Home department plus the extra departments of a Manager |
| spr_AddEditUser | Alert_User_Map | Approval alert rows | Through spr_SetManagerAlertRows: a user who is a Manager after the save gets a row for each item waiting at AC in his departments, and the rows of a Manager who leaves a department are closed for him |
| spr_AddEditUser | Governance_Change_Log | Governance change rows | Through spr_WriteGovernanceUserChanges: a new user, and a change of role, home department, a Manager's departments or Reporting Person; a save that changes none of them writes nothing |
| spr_AddEditUser | UserDB.AddEditUser | Result, Reason, ReasonDetail | |
| UserMgr.AddEditUser | User Master | UserChangeResult | Turned into the message shown |
| spr_AddEditUser | User Master | Reason 24 | Refusal: items are waiting that no other Manager of the department could decide (since step 52 with the detail open/past counts, and the same refusal on Deactivate in spr_SetUserStatusByUserId; since step 53 only when no other Manager of the department could decide them). The rule is read from fn_ManagerReleaseRefusal; the page turns the detail into the message |
| spr_AddEditUser | User Master | Reason 31 | Refusal (step 54): the Reporting Person chosen is not an active Controller or an active Manager of the user's department, and not the user himself; nothing is saved. "- Select -" (none) stays allowed |

Other refusals of the same procedure, not drawn: Reason 8 (no acting user), the Reasons of the user-protection rule (fn_UserChangeRefusal) and Reason 23 (the department list is not valid). They are described in 03-Program-to-Program/02-User-Master.md.

Drawn from: BMMS/Master/User.aspx.cs (btnSave_Click), BMMSBAL/UserMgr.cs (AddEditUser, UserChangeResult,
RefusalMessage, UserChangeReason), BMMSDAL/UserDB.cs (AddEditUser), and the catalog text of BMMS_Test at step 57
(spr_AddEditUser, fn_ManagerReleaseRefusal, spr_SetManagerAlertRows, spr_WriteGovernanceUserChanges). The text of
spr_AddEditUser installed today is the one of Database/BMMS-Fix-GovernanceLog-Step56.sql (step 56); that of
fn_ManagerReleaseRefusal is the one of BMMS-Fix-DepartmentApprovers-Step53.sql (step 53). The step 39 and step 52
scripts hold older texts of both.

## Change record (WF2e4)

- Corrected: the example named the step 39 script as its source for spr_AddEditUser and fn_ManagerReleaseRefusal; both
  have been replaced since (fn_ManagerReleaseRefusal in step 53, spr_AddEditUser in steps 52, 53, 54 and 56). The example
  is now drawn from the installed text.
- Extended: two writes the procedure makes through other procedures (Alert_User_Map, Governance_Change_Log), the refusal
  of Reason 31 and the pointer to the other refusals; the diagram and the table were extended, no node removed.
- Corrected: the "Swim lanes" paragraph said `flowchart LR`; the workflows are top-down (`flowchart TB`). The flowchart
  direction rule and the example now say `flowchart TB` (`TD` is the same direction).

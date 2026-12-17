# Program to Program: Mail Sending

- Title: Program to Program: Mail Sending
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SX10 (code only: the quoted message texts of the wording batch, no on-screen word of the error log, the role ending); SX7 (database step 71 and code: the rejection mails of Agenda Finalisation are sent after the finalize has committed, one for each item it rejected, and a failed mail is named in the message; the Controllers of the AMA mail are read by the role code controller: three rows of "Which event sends which mail" and one new row of "Refusal paths"); SX6 (documents only: the decision mail with no Bcc rows keeps the SMTP Configuration Bcc); PS1 (database step 69: the mail log row as the acting user and its refusal and error paths; the three recipient reads spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId and spr_GetAlertMailId with the acting user, no rows when refused; "Refusal paths" and "The mail log"; the change record); RA2 (database step 67: the Meeting and Committee Bcc list (spr_GetMeetingCommitteeMailId) for the Controller only, in "Refusal paths" and the IU1 section); SP2 (the secure connection (STARTTLS) in "The send" and "Limits seen in the code"; the Notice text); SF3 (the Reset Password success text); WF2f (the recipients of the Notice of Next Meeting in "Every mail type": the committee members of the meeting, not each member of the meeting); UD1d (step 59: the Created mail of a Manager's new item, the table row and the limit line); WF2e4 (the sending itself: Mail_Mgr, the stored SMTP settings, the mail log, failure handling; every mail type with sender, To, Cc and Bcc and the procedure that gives the recipients; the refusal paths; the sections "The send", "Every mail type", "The mail log" and "Limits seen in the code" are new, "Scope", "Programs involved", "Refusal paths", "Where each rule lives" and "Tables read and written" are extended, the two flowcharts now run top-down); IU1 (step 55: the section "Meeting, Committee and Reset Password mails"); UD1b (step 53: the recipients of the agenda mails); user-ud1a
- Commit: 7dd5b74
- Last updated by: SX10, based on 7dd5b74 (the quoted message texts); SX7, based on 264c608 (the parts named under Applies to); SX6, based on 25bfb66 (one table cell); PS1, based on c3a45bb (the parts named under Applies to); RA2, based on 24dfa31 (two rows); SP2, based on a18336e (two limits, one paragraph); SF3, based on 7aff295 (the Reset Password success text); WF2f, based on 3cd5e12 (one table row); UD1d, based on 871901c (the Created mail of a Manager's item); WF2e4, based on fc7320a (earlier: IU1, based on 79f50ea; UD1b, based on db1d641)
- Status: Draft
- Verified against: for SX10: the step's diff (git diff of 7dd5b74 against the working tree) and Database/README.md section Step SX10; for SX7: git diff against 264c608 of BMMS/Master/AgendaFinalization.aspx.cs, Database/BMMS-Fix-ProcedureFixes-Step71.sql (spr_AgendaFinalizeByMeetingId, spr_GetAlertMailId), Database/README.md section Step SX7; for SX6: BMMS/DashBoard/DashBoard.aspx.cs, BMMS/Master/AgendaFinalization.aspx.cs, BMMSBAL/Mail_Mgr.cs (step ML2a); for PS1: Database/BMMS-Fix-ProcedureSweep-Step69.sql (spr_SaveSendMail and the three recipient reads), BMMSBAL/Common.cs (SaveSendMail), BMMSBAL/Mail_Mgr.cs, BMMSBAL/AgendaMgr.cs and BMMS/Master/Agenda.aspx.cs (git diff against c3a45bb), Database/README.md (section Step PS1); for RA2: Database/BMMS-Fix-ControllerMasters-Step67.sql (spr_GetMeetingCommitteeMailId), Database/README.md (section Step RA2); for SP2: git diff against a18336e of BMMSBAL/Mail_Mgr.cs, BMMSBAL/Utilities.cs (SmtpEnableSsl), BMMS/Report/Notice.aspx.cs; Database/README.md (section Step SP2, proofs P2 and P6);
  for SF3: the step's diff (git diff of 7aff295 against the working tree) and the changed page code; for WF2f: BMMS/Report/Notice.aspx.cs (the recipients) and the module text of spr_GetCommitteeMemberByMeetingId in the catalog export of BMMS_Test of 2026-11-29 at 3cd5e12; for UD1d: BMMS/Master/Agenda.aspx.cs (GenerateMail, the manager branch), BMMSBAL/AgendaMail.cs (AddressListOnce), BMMSBAL/AgendaMgr.cs (GetManagerItemCreationMailId), Database/BMMS-Fix-ManagerNewItem-Step59.sql (spr_GetManagerItemCreationMailId), Database/README.md (section Step UD1d); for WF2e4: BMMSBAL/Mail_Mgr.cs (read in full), BMMSBAL/Common.cs (SaveSendMail, GetCommitteeMemberMailId), BMMSBAL/Utilities.cs (GetSMTPMaster, UpdateSMTPMaster, WriteErrorLog), BMMS/Master/SMTPServerConfig.aspx.cs (the read and the save of the settings), BMMSBAL/AlertMgr.cs and BMMSDAL/AlertDB.cs (GetAlertMailId, GetMeetingCommitteeMailId), BMMSBAL/AgendaMgr.cs (GetAgendaUpdateMailId, GetAgendaCreationMailId), the ten calls of Mail_Mgr.SendWebEmail (a search of every .cs file finds exactly these, none other): BMMS/DashBoard/DashBoard.aspx.cs (btnApprove_Click, btnReject_Click, GenerateMail), BMMS/Master/Agenda.aspx.cs (btnSave_Click, GenerateMail, GenerateUpdateMail), AgendaFinalization.aspx.cs (btnFinalize_Click, RejectAgenda, GenerateMail), Committee.aspx.cs and Meeting.aspx.cs (btnSave_Click, GenerateMail, MailToActingUser), ResetPassword.aspx.cs (btnResetPassword_Click), BMMS/Report/Followup.aspx.cs (btnSendMail_Click, CreateBodyText; BMMS/Report/*.aspx searched for a button), Notice.aspx.cs (btnSendMail_Click, CreateBodyText), SendMail.aspx.cs (btnSendMail_Click, CreateBodyText); the BMMS_Test catalog of step 57 (catalog-20261128-3172059: spr_GetSMTPMaster, spr_SaveSendMail, spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId, spr_GetAlertMailId, spr_GetMeetingCommitteeMailId, spr_GetResetPasswordMail, fn_FunctionalUsers, spr_GetActiveUserList, spr_GetCommitteeMemberByMeetingId, spr_GetCommitteeMemberByCommitteeId, spr_GetCompanySecretary, View_Committee_Member, View_Member), System-Manual/06-Configuration-and-Settings.md, 07-Mail.md and 08-Security.md (read for what is already written there); for IU1: the step's diff (BMMS/Master/Meeting.aspx.cs, Committee.aspx.cs, ResetPassword.aspx.cs, BMMSBAL/AlertMgr.cs, UserMgr.cs), Database/BMMS-Fix-InactiveUsers-Step55.sql, Database/README.md (section Step IU1); for UD1b: BMMS/Master/Agenda.aspx.cs (GenerateMail, GenerateUpdateMail), BMMS/DashBoard/DashBoard.aspx.cs (the mail after Result 1), BMMS/Master/AgendaFinalization.aspx.cs (the call of AlertMgr.GetAlertMailId), Database/BMMS-Fix-DepartmentApprovers-Step53.sql (spr_GetAlertMailId, spr_GetAgendaUpdateMailId, spr_GetAgendaCreationMailId read in full), Database/README.md (section Step UD1b)
- To confirm: (1) a mail with no recipient at all (the To empty and no Bcc address): the code throws nothing in that case, and what the mail library then does is not shown in the repository; verify with a Test script on BMMS_Test with the SMTP default (System-Manual/07-Mail.md holds the same point)
- Change record: WF2e4, based on fc7320a. Corrected: nothing in the earlier text was wrong. Changed: the two flowcharts say `flowchart TB` where they said `TD` (the same direction, the spelling of 00-Notation.md); the two CONFIRM lines of "Scope" and "Refusal paths" and the matching "To confirm" are replaced by the text below. Added: the sections named under "Applies to". The rest is kept. Consistency pass (WF2e4): corrected (1) a repeated statement and a detail beyond names were removed from the table of "The send"
(see "Limits seen in the code"); (2) a repeated statement in "The text after Error" is now a cross-reference; (3) a quoted action name,
a session expression and a control name were reworded; (4) the file did not say where the SMTP settings are saved, as 02-Level1-Modules.md has it: the SMTP Configuration page
(spr_GetSMTPMaster, spr_UpdateSMTPMaster) and the Reset Database default row are added; (5) the alert type codes get their meaning before
first use; (6) three recipient procedures are added to "Tables read and written" as in the matrix of 02-Level1-Modules.md.

## Scope

This file covers the sending of every mail of the system: how Mail_Mgr builds and sends one (the stored SMTP settings, the addresses,
the mail log, the failure handling), and who gets which mail. The rules that are the same for every page (the settings page, the
recipient rules in words, the messages after a failure) are in System-Manual: [06 Configuration and Settings](../../System-Manual/06-Configuration-and-Settings.md)
for the settings, [07 Mail](../../System-Manual/07-Mail.md) for the rules and the failure messages; this file shows the flow of
data and does not repeat them.

Since step UD1b (database step 53) the agenda mail texts do not change, except that the "has been Created" mail of a User's item
sent to the Controller adds the line "Sent to the Controller: the department had no active Manager." The Admin role is in no
recipient list.

Mail is sent by ten calls in nine pages and no other code. No mail is sent for minutes (update, finalise, confirm), attendance,
users, masters or on a timer. The Meeting, Committee, Reset Password and Notice mails are drawn in [07 Meeting](07-Meeting.md) and
[03 Masters](03-Masters.md) and in the section on step IU1 below; the agenda mails in [04 Agenda Entry and Routing](04-Agenda-Entry-and-Routing.md),
[05 Approval](05-Approval.md) and [06 Finalisation and Mail](06-Finalisation-and-Mail.md); this file gives the mail side of all of
them in one place.

## Programs involved

| Program | Kind | Part in the flow |
|---|---|---|
| Master/Agenda.aspx(.cs) | Page | The Created mail (`GenerateMail`) and the update mail (`GenerateUpdateMail`) |
| DashBoard/DashBoard.aspx(.cs) | Page | The mail of an approval or rejection by a Manager or the Controller, after Result 1 |
| Master/AgendaFinalization.aspx(.cs) | Page | The mail of a rejection at finalisation |
| Master/Meeting.aspx(.cs), Master/Committee.aspx(.cs) | Pages | The Created and Updated mails of a meeting and of a committee |
| Master/ResetPassword.aspx(.cs) | Page | The Reset Password mail |
| Report/Notice.aspx(.cs) | Page | The notice of the next meeting, one mail for each member |
| Report/SendMail.aspx(.cs) | Page | A free mail with an optional attachment |
| Report/Followup.aspx(.cs) | Page | A method that would mail the Followup report; no button calls it (see "Limits seen in the code") |
| AgendaMgr.GetAgendaCreationMailId, AgendaMgr.GetAgendaUpdateMailId, AlertMgr.GetAlertMailId, AlertMgr.GetMeetingCommitteeMailId, UserMgr.GetResetPasswordMail | BAL | Read the recipients |
| spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId, spr_GetAlertMailId, spr_GetMeetingCommitteeMailId, spr_GetResetPasswordMail | Procedures | The recipient lists |
| CommitteeMemberMgr (spr_GetCommitteeMemberByMeetingId, spr_GetCommitteeMemberByCommitteeId), Common.GetCommitteeMemberMailId | BAL, procedures | The addresses of the committee members for the notice, the free mail and the Followup mail |
| Mail_Mgr.SendWebEmail | BAL | Sends the mail, writes the mail log, returns "Success" or "Error: ..." |
| Utilities.GetSMTPMaster (spr_GetSMTPMaster) | BAL, procedure | Reads the stored SMTP settings for every send, and for the SMTP Configuration page |
| Master/SMTPServerConfig.aspx(.cs), Utilities.UpdateSMTPMaster (spr_UpdateSMTPMaster) | Page, BAL, procedure | Saves the stored SMTP settings (Admin only) |
| Common.SaveSendMail (spr_SaveSendMail) | BAL, procedure | Writes the mail log row |
| Utilities.WriteErrorLog | BAL | Writes a failure to the error log file |

## The send

Every page builds the subject, the body, the To and the Bcc, and calls `Mail_Mgr.SendWebEmail`. The stored SMTP settings are read for
the send; see System-Manual 08 for how the password is held. The settings are one row, edited on SMTP Configuration (Admin only);
System-Manual 06 and 07 ("Mail server settings") describe the page and its fields. The page SMTP Configuration (SMTPServerConfig.aspx.cs)
reads the row with the same procedure (spr_GetSMTPMaster) and saves it with Utilities.UpdateSMTPMaster (spr_UpdateSMTPMaster), which
inserts the row when none exists yet; Reset Database writes one safe default row (spr_sys_SetSmtpDefault, [13 Reset Database](13-Reset-Database.md)).
The sender of every mail is the From address of that row: the person who acted appears only as the To address and in the mail log.
Since step SP2 (database step 64) the row also says whether to use a secure connection: Mail_Mgr sets `SmtpClient.EnableSsl` from
SMTP_Master.EnableSsl (Utilities.SmtpEnableSsl; off when the row or the column is missing), so the connection is upgraded with
STARTTLS (System-Manual 07, "How Mail_Mgr connects and sends").

```mermaid
sequenceDiagram
    participant P as A page
    participant M as Mail_Mgr.SendWebEmail
    participant G as Utilities.GetSMTPMaster
    participant X as Mail server
    participant L as Common.SaveSendMail
    participant E as Utilities.WriteErrorLog

    P->>M: To, Bcc, subject, body, attachment, ToRequired
    M->>G: read the stored SMTP settings
    G-->>M: the settings row
    Note over M: Bcc of the settings kept, the caller's Bcc added after it
    Note over M: addresses split at comma or semicolon, an invalid address skipped and logged
    Note over M: body gets the footer note, subject and body in UTF-8
    alt no valid address as the rules below require
        M->>E: the exception
        M-->>P: "Error: [message]"
    else the mail is built
        M->>X: send, with a login only when a user name is stored
        alt the server accepts the mail
            X-->>M: accepted
            M->>L: To, subject, body, attachment path, the signed-in user
            L-->>M: the log row is written
            M-->>P: "Success"
        else the server refuses it or cannot be reached
            X-->>M: an error
            M->>E: the exception
            M-->>P: "Error: [message]"
        end
    end
```

| From | To | Data | Notes |
|---|---|---|---|
| A page | Mail_Mgr.SendWebEmail | To, Bcc, subject, body, attachment (path, optional display name), ToRequired | Reset Password and Notice pass ToRequired; Send Mail passes the display name of the attachment |
| Mail_Mgr | spr_GetSMTPMaster | none | Read for every mail; the first row is used. No row: the read fails, the mail fails, the error is logged |
| spr_GetSMTPMaster | Mail_Mgr | The stored SMTP settings | The server, the port, the login, the From address and a copy address (Bcc) of the settings; the fields are in System-Manual 06 and 07 |
| Mail_Mgr | Mail server | The mail | HTML body, UTF-8; credentials only when a user name is stored; the connection is described in System-Manual 07, "How Mail_Mgr connects and sends" |
| Mail_Mgr | Common.SaveSendMail, spr_SaveSendMail | To, subject, body without the footer, attachment path or "-", the UserId of the session as acting user (step 69) | Only after the server accepted the mail; one insert into Audit_Trail_SendMail when the acting user is active (any role); otherwise no row and one error-log line (see "Refusal paths") |
| Mail_Mgr | A page | "Success" or "Error: [message]" | Callers compare the result with "Success"; see "The text after Error" below |
| Mail_Mgr | Error log file | The exception text, class and method | Utilities.WriteErrorLog, one file for each day under the application's Log folder; also the "To address skipped" and "Bcc address skipped" lines |

How the addresses are used (Mail_Mgr, AddRecipients and AddMailAddresses): the Bcc of the stored settings is always kept and the
caller's Bcc is added; an address in the Bcc that is already in the Bcc or the To is dropped, compared without regard to case. An
address that is not valid is skipped and logged once. The mail fails when no valid address is left in To and Bcc together, and, with
ToRequired, when no valid To is left even with a Bcc ("The mail has no To address."). The Cc field is not used: no mail has a Cc.

### The text after Error

Mail_Mgr returns "Error: " followed by the message of the exception. No page shows that text: the pages that call Mail_Mgr compare the
result with "Success" (Notice counts the failures) and show their own fixed message (the messages are listed in System-Manual 07,
"Mail failure after a save"). Agenda.aspx.cs and Meeting.aspx.cs colour a message that starts with "Error: " red, but their mail
messages are fixed texts and never start with it. (One exception: see "Limits seen in the code".)

## Every mail type

The To of an agenda, Meeting or Committee mail is the person who acted; the Bcc is the list of the procedure named. The Bcc of the
stored settings is added to every row. There is no Cc. A recipient procedure returns one address for each row; the page joins them
with a comma and leaves blank addresses out. Subjects and failure messages are in System-Manual 07.

The codes in the table are alert types (the alert of the same event decides who is mailed): AMA Manager Approved, AMR Manager Rejected,
ACA Controller Approved, ACR Controller Rejected (agenda items); MC Meeting Created, MU Meeting Updated, CC Committee Created, CU
Committee Updated. The other seeded types are in [04 Alerts](../04-Workflows/04-Alerts.md).

| Mail | Sent by (page, method) | To | Bcc | Procedure that gives the recipients |
|---|---|---|---|---|
| Agenda Created, item of a User | Agenda.aspx.cs `GenerateMail` | The creator | Route M: the active Managers of the item's department other than the creator. Route C: the active Controllers other than the creator. Never the Admin role or the system account; an address is needed | spr_GetAgendaCreationMailId (fn_AgendaRoute, fn_DepartmentManagers) |
| Agenda Created, item of a Manager (since step 59) | Agenda.aspx.cs `GenerateMail` | The creator | The Reporting Person (the creator's manager) when active and not of the Admin role, plus the active, non-system Controllers with an address; each address once and none equal to the To (`AgendaMail.AddressListOnce`). The other Managers of the department get the alert row (AMN), not this mail (the alert set is in [01 Agenda Life Cycle](../04-Workflows/01-Agenda-Life-Cycle.md), "Who is alerted and who is mailed") | UserMgr.GetActiveUserList (spr_GetActiveUserList) for the Reporting Person; spr_GetManagerItemCreationMailId for the Controllers (Reason 8 or 4: the item is saved, the error is logged, the page says the mail was not sent) |
| Agenda Created, item of the Controller | Agenda.aspx.cs `GenerateMail` | The creator | The Reporting Person (the creator's manager) when active and not of the Admin role; nobody else | UserMgr.GetActiveUserList (spr_GetActiveUserList) |
| Agenda Updated | Agenda.aspx.cs `GenerateUpdateMail` | The person who saved | The users of the refreshed alert other than the person who saved: not rows marked as handled, active, with an address, not the Admin role; a Controller is left out on an ACA or ACR alert, a Manager on an AMA or AMR alert | spr_GetAgendaUpdateMailId |
| Approved or rejected by a Manager (AMA, AMR) | DashBoard.aspx.cs `GenerateMail` | The Manager who decided (his own address) | AMA: the Controllers (since step 71 read by the role code controller; before it as RoleId 2), the creator, and every other active Manager of the item's department. AMR: the creator and the other active Managers of the department. Active, not the system account, not the Admin role | spr_GetAlertMailId |
| Approved or rejected by the Controller (ACA, ACR) | DashBoard.aspx.cs `GenerateMail` | The Controller who decided | The users of the item's alert whose row is not marked as handled; active, not the system account, not the Admin role | spr_GetAlertMailId |
| Rejected by the Controller on agenda finalized (ACR), one for each item | AgendaFinalization.aspx.cs `GenerateMail`, from `btnFinalize_Click`: since step SX7 after the finalize has committed, for each item spr_AgendaFinalizeByMeetingId rejected (before it through `RejectAgenda`, before the finalize) | The Controller who finalised | As the line above | spr_GetAlertMailId |
| Meeting or Committee, Created or Updated | Meeting.aspx.cs, Committee.aspx.cs `GenerateMail` | The person who saved (an active user other than the system account, otherwise empty) | The users who get the alert row of the same event, other than the person who saved, with an address; no address in the list: no mail | spr_GetMeetingCommitteeMailId (fn_FunctionalUsers) |
| Reset Password | ResetPassword.aspx.cs `btnResetPassword_Click` | The chosen user, read from the database (ToRequired); an inactive user gets no mail | None | spr_GetResetPasswordMail |
| Notice of Next Meeting | Notice.aspx.cs `CreateBodyText` | Each committee member who has an address, one mail each (ToRequired): the members of the meeting's committee who are on the committee on the meeting date or have an attendance row for the meeting; invited meeting members get no notice; members without an address are named on the page | None | spr_GetCommitteeMemberByMeetingId, spr_GetCompanySecretary (the signer of the letter) |
| A free mail | SendMail.aspx.cs `btnSendMail_Click` | The addresses typed in To (comma or semicolon); the box is filled from the committee members of the chosen meeting and may be changed | None | Common.GetCommitteeMemberMailId (spr_GetCommitteeMemberByCommitteeId, members not ceased) for the first fill only |
| Followup report (no button) | Followup.aspx.cs `CreateBodyText` | The acting user | The addresses of the committee members of the meeting; the report PDF attached | spr_GetCommitteeMemberByCommitteeId, spr_GetCompanySecretary |
| Minutes (update, finalise, confirm), attendance, user, department and member changes | none | none | none | none: no call of Mail_Mgr |

The members of the notice, the free mail and the Followup mail are rows of the Member table (read through View_Committee_Member and
View_Member), not users of the system: their addresses are the Member addresses.

```mermaid
flowchart TB
    pNotice("Notice - Notice.aspx")
    pSend("Send Mail - SendMail.aspx")
    pFollow("Followup - Followup.aspx, no button")
    sByMeeting{{"spr_GetCommitteeMemberByMeetingId"}}
    sByCommittee{{"spr_GetCommitteeMemberByCommitteeId"}}
    sSecretary{{"spr_GetCompanySecretary"}}
    tMember[("Member, Committee_Member, Meeting, Attendance")]
    bMail["Mail_Mgr.SendWebEmail"]
    fMail[/"Mail"/]

    pNotice -->|"meeting"| sByMeeting
    pSend -->|"committee, meeting"| sByCommittee
    pFollow -->|"committee, meeting"| sByCommittee
    tMember -->|"members on the committee on the meeting date, or with attendance"| sByMeeting
    tMember -->|"members on the committee on the meeting date, or with attendance"| sByCommittee
    sByMeeting -->|"member addresses"| pNotice
    sByCommittee -->|"member addresses"| pSend
    sByCommittee -->|"member addresses"| pFollow
    pNotice -->|"one To for each member, ToRequired"| bMail
    pSend -->|"typed To, attachment"| bMail
    pFollow -->|"To acting user, Bcc members, PDF"| bMail
    pNotice -->|"meeting"| sSecretary
    sSecretary -->|"first member In Attendance"| pNotice
    bMail -->|"the mail"| fMail
```

| From | To | Data | Notes |
|---|---|---|---|
| Notice.aspx | spr_GetCommitteeMemberByMeetingId | MeetingId | Members of the meeting's committee appointed on or before the meeting date and not ceased before it, plus a member with an Attendance row (the same members as the printed notice) |
| SendMail.aspx, Followup.aspx | spr_GetCommitteeMemberByCommitteeId | CommitteeId, MeetingId | With a MeetingId above 0: members of the committee on the meeting date, and a member with an Attendance row stays listed |
| the two procedures | the pages | Member addresses | A member without an address is skipped by Notice (and named on the page); Send Mail drops a member whose cessation date has passed |
| Notice.aspx | spr_GetCompanySecretary | MeetingId | The first member of the meeting with the In Attendance type signs the letter, otherwise "Authorized Signatory" |
| the pages | Mail_Mgr.SendWebEmail | To, Bcc, subject, body, attachment | Notice and Send Mail send no Bcc of their own; Followup is not reachable |

## Main flow

The agenda mails since step UD1b:

```mermaid
flowchart TB
    pAgenda("Agenda Entry - Agenda.aspx")
    pDash("Dashboard - DashBoard.aspx")
    pFin("Agenda Finalization")
    sCreate{{"spr_GetAgendaCreationMailId"}}
    sUpdate{{"spr_GetAgendaUpdateMailId"}}
    sAlert{{"spr_GetAlertMailId"}}
    tMap[("Alert_User_Map")]
    tUsers[("Users")]
    fMail[/"Agenda mail"/]

    pAgenda -->|"user, department"| sCreate
    sCreate -->|"Managers of the department, or the Controllers"| pAgenda
    pAgenda -->|"agenda, acting user"| sUpdate
    tMap -->|"rows not marked as handled"| sUpdate
    sUpdate -->|"addresses"| pAgenda
    pDash -->|"AMA or AMR, item, acting user"| sAlert
    pFin -->|"ACR, item"| sAlert
    tMap -->|"rows not marked (ACA, ACR)"| sAlert
    tUsers -->|"Managers of the item's department (AMA, AMR)"| sAlert
    sAlert -->|"addresses"| pDash
    pAgenda -->|"Created or updated"| fMail
    pDash -->|"Approved or rejected"| fMail
```

| From | To | Data | Notes |
|---|---|---|---|
| Agenda.aspx | spr_GetAgendaCreationMailId | User id (the session user, the acting user since step 69), department id | Route M: Bcc every active Manager of the department other than the creator; route C: the active Controllers; routes I and R: none (the item is refused). Since step 69 no row at all unless the acting user is an active Controller, Manager or User: the item is not saved and the page shows "Your session is no longer valid. Please log in again." |
| Agenda.aspx | Agenda.aspx (GenerateMail) | The Bcc of a Manager's or the Controller's own item | The Reporting Person gets a Bcc, but not one of the Admin role |
| Alert_User_Map | spr_GetAgendaUpdateMailId | The rows of the item's alert except the acting user | Rows marked as handled are left out; Admin, system account, empty addresses and the types a role does not see are left out as before. Since step 69 no rows unless the acting user is an active Controller, Manager or User (then no update mail) |
| DashBoard.aspx | spr_GetAlertMailId | Code AMA or AMR, the session user | AMA: the Controllers and the creator; AMR: the creator; both also every other active Manager of the item's department (the one who decided is left out). Since step 69 no rows unless the session user is active (then the mail has no Bcc) |
| AgendaFinalization.aspx, DashBoard.aspx | spr_GetAlertMailId | Code ACA or ACR | The users of the item's alert whose row is not marked as handled |
| the pages | Agenda mail | Subject, body, addresses | The body of the Created mail adds "Sent to the Controller: the department had no active Manager." when the item went to the Controller for that reason |

## Refusal paths

A refusal of a recipient procedure or a failure of the send never undoes the change that came before the mail: every mail is sent
after the database accepted the change, and a refusal of the change itself sends no mail. The paths of the mail step:

| Case | What happens | Reason code | Where |
|---|---|---|---|
| The acting user is missing, 0 or inactive (Meeting, Committee) | No rows; the page logs "spr_GetMeetingCommitteeMailId refused the acting user: Reason [n]" and shows the "could not be sent" warning; the save stays | Reason 8 | spr_GetMeetingCommitteeMailId; Meeting.aspx.cs, Committee.aspx.cs `GenerateMail` |
| The acting user has a role other than Controller (Meeting, Committee; since step 67, Admin and Controller before) | The same | Reason 4 | The same |
| No address in the Meeting or Committee Bcc | No mail at all; green "The meeting was saved. No mail was sent because there were no recipients." (Committee: "The committee was saved. ...") | none | Meeting.aspx.cs, Committee.aspx.cs |
| The reset rule refuses after the reset (Reset Password) | The page logs "spr_GetResetPasswordMail refused after the reset: Reason [n]" and shows "The password was reset to the default password, but the mail could not be sent. Check SMTP Configuration, or tell the user that the password was reset. The user chooses a new password at the next sign-in." | Reason 8 (acting user missing, 0 or inactive), 4 (another role than Admin for another user's account, or a user that does not exist), 7 (the protected system account) | spr_GetResetPasswordMail (fn_UserChangeRefusal, action ResetPassword); ResetPassword.aspx.cs |
| The chosen user is inactive (Reset Password) | No mail; green "The password was reset to the default password. No mail was sent because the user is inactive." | none | ResetPassword.aspx.cs |
| Nothing changed in an Update, or nobody with an address is left | No mail and no message | none | Agenda.aspx.cs `GenerateUpdateMail` |
| The procedure returned no list of changed fields (database step 37 not installed) | The page logs it and shows "The agenda item was updated, but the mail could not be sent. If it happens again, tell your Admin." | none | Agenda.aspx.cs `GenerateUpdateMail` |
| The item or the user to mail is gone (read fails) | The page logs it and shows its "could not be sent" warning | none | the `GenerateMail` of each page |
| A rejection mail of Agenda Finalisation fails (an exception in the page's `GenerateMail`, or a SendWebEmail result other than Success; since step SX7) | The agenda stays finalized and the items rejected. The page logs an exception and shows a warning: the "Agenda Finalized. ..." text, then " The agenda and the rejections are saved. The rejection mail could not be sent for: [agenda numbers]. Tell the people concerned, or ask your BMMS Admin to check SMTP Configuration." | none | AgendaFinalization.aspx.cs (`btnFinalize_Click`); 06-Finalisation-and-Mail, "Refusal paths" |
| Send Mail: an address in To is not valid, or To has none | Nothing is sent: "This mail address is not valid: [address]. Correct it and send again." or "Enter at least one mail address in To."; the attachment is not sent | none | SendMail.aspx.cs, Mail_Mgr.FindInvalidMailAddress |
| No settings row, a From or server that is not valid, a refused login, a server that cannot be reached, an attachment file that is missing | Mail_Mgr logs the exception and returns "Error: [message]"; the page shows its fixed warning; no log row is written | none | Mail_Mgr.SendWebEmail |
| No valid address in To and Bcc together, or, with ToRequired, no valid To | The same ("The mail has no To address." is the text of the ToRequired case) | none | Mail_Mgr (AddRecipients) |
| The log row cannot be written after the server accepted the mail (a database error, or step 69 not installed) | Since step 69 (PS1): one error-log line (spr_SaveSendMail, the user id, the exception type and message; no address, subject or body) and "Success" is returned, because the mail has gone out; no log row. Before: "Error: [message]" and the "could not be sent" text | none | Common.SaveSendMail |
| The mail log refuses the acting user (missing, 0 or inactive: Reason 8; a role not allowed: Reason 38, not reached today, every role is allowed) | One error-log line with the Reason and the user id (no address, subject or body); "Success" is returned; no log row | Reason 8, 38 | spr_SaveSendMail, Common.SaveSendMail |
| No signed-in user when the mail log is written (user id 0) | The procedure is not called; one error-log line with user id 0; "Success" is returned | none | Common.SaveSendMail |
| A recipient read refuses the acting user (spr_GetAlertMailId, spr_GetAgendaUpdateMailId; since step 69) | No rows: the decision mail goes without the item's Bcc list (the Bcc of SMTP Configuration is still added, step ML2a), the update mail is not sent; nothing on the page, nothing in the error log (Known item) | none (no rows) | DashBoard.aspx.cs, AgendaFinalization.aspx.cs, Agenda.aspx.cs |

The messages the pages show for these cases are listed once, with their colours, in System-Manual 07, "Mail failure after a save". An
installer tells the three causes apart in the error log: the settings, the addresses (the "skipped" lines), and a refusal of a
recipient procedure.

## Where each rule lives

| Rule | C# | Procedure or function |
|---|---|---|
| Recipients of the Created mail | `GenerateMail` | spr_GetAgendaCreationMailId, fn_AgendaRoute, fn_DepartmentManagers |
| Recipients of the approval and rejection mails | `btnApprove_Click`, `btnReject_Click`, AgendaFinalization.aspx.cs `GenerateMail` | spr_GetAlertMailId |
| Recipients of the update mail | `GenerateUpdateMail` | spr_GetAgendaUpdateMailId |
| No mail for the Admin role; none for a handled Manager | none | the three procedures |
| Recipients of the Meeting and Committee mails | Meeting.aspx.cs, Committee.aspx.cs `GenerateMail` | spr_GetMeetingCommitteeMailId, fn_FunctionalUsers |
| The address of the Reset Password mail | ResetPassword.aspx.cs `btnResetPassword_Click` | spr_GetResetPasswordMail, fn_UserChangeRefusal |
| The members of the notice and the Followup mail | Notice.aspx.cs `CreateBodyText`, Followup.aspx.cs `CreateBodyText` | spr_GetCommitteeMemberByMeetingId, spr_GetCommitteeMemberByCommitteeId |
| The addresses typed in a free mail | SendMail.aspx.cs `btnSendMail_Click`, Mail_Mgr.FindInvalidMailAddress | none |
| The Bcc of the stored settings, the skipping of invalid addresses, the ToRequired rule | Mail_Mgr.SendWebEmail, AddRecipients, AddMailAddresses | none |
| The From address, the server, the login | Mail_Mgr.SendWebEmail (reads the stored settings) | spr_GetSMTPMaster |
| The mail log | Mail_Mgr.SendWebEmail, Common.SaveSendMail | spr_SaveSendMail |
| The error log | Utilities.WriteErrorLog | none |

## Tables read and written

| Object | Reads | Writes |
|---|---|---|
| spr_GetAgendaCreationMailId | Users, Roles, Department, App_Setting, User_Department (through fn_AgendaRoute, fn_DepartmentManagers) | none |
| spr_GetAgendaUpdateMailId | Alert_Master, Alert_User_Map, Users, Roles | none |
| spr_GetAlertMailId | Users, Roles, Agenda, Alert_Master, Alert_User_Map, User_Department (through fn_DepartmentManagers) | none |
| spr_GetActiveUserList | View_Users (Users) | none |
| spr_GetSMTPMaster | SMTP_Master | none |
| spr_UpdateSMTPMaster | none | SMTP_Master |
| spr_SaveSendMail | none | Audit_Trail_SendMail |
| spr_GetMeetingCommitteeMailId | Users, Roles (through fn_FunctionalUsers) | none |
| spr_GetResetPasswordMail | Users (Roles through fn_UserChangeRefusal) | none |
| spr_GetCommitteeMemberByMeetingId | View_Member (Member), View_Committee_Member (Committee, Committee_Member, Member), Meeting, Attendance | none |
| spr_GetCommitteeMemberByCommitteeId | View_Committee_Member, Meeting, Attendance | none |
| spr_GetCompanySecretary | View_Meeting_Member | none |

The error log is a file, not a table.

## The mail log

Every mail the server accepted is recorded in Audit_Trail_SendMail by `Common.SaveSendMail` (spr_SaveSendMail), inside
`SendWebEmail` right after the server accepted the mail and before it returns "Success". A mail that failed leaves no row. Mail_To
holds the To argument only, never the Bcc; Mail_Send_By is the UserId of the signed-in user taken from the session, which spr_SaveSendMail checks as the acting user since step 69 (an active user of any role; a refusal or a database error writes no row and one error-log line, and the mail still counts as sent). No page reads the
log; the columns and the other facts are in System-Manual 07, "Mail log". [11 Audit Trail](11-Audit-Trail.md) lists the table with the
other audit tables.

## Meeting, Committee and Reset Password mails (step IU1)

Since step IU1 (database step 55) the Meeting and Committee "Created" and "Updated" mails (MC, MU, CC, CU) go to the users who
get the alert row of the same event, by one rule (fn_FunctionalUsers: active, not the protected system account, not the Admin
role, not the person who saved). The To stays the person who saved. The Committee mail, switched off in Committee.aspx.cs since
the baseline, is sent again after a successful save. The Reset Password mail reads the address and the active status from the
database. The flows are drawn in 07-Meeting and 03-Masters; this section gives the mail side.

```mermaid
flowchart TB
    pMeeting("Meeting - Meeting.aspx")
    pCommittee("Committee - Committee.aspx")
    pReset("Reset Password - ResetPassword.aspx")
    sMailId{{"spr_GetMeetingCommitteeMailId"}}
    sResetMail{{"spr_GetResetPasswordMail"}}
    fFunc{{"fn_FunctionalUsers"}}
    tUsers[("Users")]
    fMail[/"Meeting, Committee or Reset Password mail"/]

    pMeeting -->|"acting user"| sMailId
    pCommittee -->|"acting user"| sMailId
    sMailId --> fFunc
    tUsers -->|"active, not system, not Admin role"| fFunc
    sMailId -->|"Bcc addresses, Reason"| pMeeting
    sMailId -->|"Bcc addresses, Reason"| pCommittee
    pReset -->|"acting user, chosen user"| sResetMail
    tUsers -->|"address, active status"| sResetMail
    sResetMail -->|"address, IsActive, Reason"| pReset
    pMeeting -->|"saved"| fMail
    pCommittee -->|"saved"| fMail
    pReset -->|"active user only"| fMail
```

| From | To | Data | Notes |
|---|---|---|---|
| Meeting.aspx, Committee.aspx | spr_GetMeetingCommitteeMailId | Acting user | Read after the save. Reason 8: acting user missing, 0 or inactive; Reason 4: a role other than Controller (since step 67; Admin and Controller before); then no rows |
| spr_GetMeetingCommitteeMailId | Meeting.aspx, Committee.aspx | The addresses of the users of fn_FunctionalUsers, except the person who saved | A user without an address keeps the alert and gets no mail |
| Meeting.aspx, Committee.aspx | Mail_Mgr | To: the person who saved; Bcc: the list | The ML2c address checks are unchanged. No address in the list: no mail at all, green "The meeting was saved. No mail was sent because there were no recipients." (Committee: "The committee was saved. ...") |
| Meeting.aspx, Committee.aspx | The person who saved | "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin." (Committee: "The committee was saved, but ...") | A mail failure or a refusal of the Bcc procedure never undoes the save |
| ResetPassword.aspx | spr_GetResetPasswordMail | Acting user, chosen user | Called after the reset, under the acting-user check of the reset (fn_UserChangeRefusal, action ResetPassword). The page holds no address; the address is read by the procedure. |
| spr_GetResetPasswordMail | ResetPassword.aspx | The address, IsActive, Reason | Reason 4 for a user that does not exist; the refusals of the reset rule |
| ResetPassword.aspx | The Admin | Active user: the mail, "The password was reset to the default password. A mail was sent to the user."; inactive user: no mail, green "The password was reset to the default password. No mail was sent because the user is inactive." | If the procedure refuses after the reset: "The password was reset to the default password, but the mail could not be sent. Check SMTP Configuration, or tell the user that the password was reset. The user chooses a new password at the next sign-in." |

Where the rules live: the recipient rule in fn_FunctionalUsers (also read by spr_AddEditMeeting, spr_AddEditCommittee and
spr_MinutesFinalizeByMeetingId for their rows); the To, the "no recipients" result and the messages in Meeting.aspx.cs and
Committee.aspx.cs (GenerateMail, MailToActingUser); the inactive-user branch in ResetPassword.aspx.cs
(btnResetPassword_Click). Tables read: Users, Roles. Nothing is written by the three mail procedures.

## Limits seen in the code

- Followup report: Followup.aspx.cs has a method (`btnSendMail_Click`, `CreateBodyText`) that would mail the report PDF to the
  committee members. No page of BMMS/Report has a button for it (a search of the .aspx files finds `btnSendMail` only on Notice and
  Send Mail), so no mail is sent from it today. Were it wired in, it would show "Mail was sent to all members." whatever the result,
  because `CreateBodyText` does not look at the result of the send. Listed in System-Manual 07.
- The mail log is written inside the send, with the UserId of the web session. If that write fails after the server accepted
  the mail, the caller gets "Error: [message]" for a mail that has gone out (see "Refusal paths"). Listed in System-Manual 07.
- Since step SP2 the Notice page shows a fixed text for an unexpected failure other than a send (since SX10: what was sent, then "Try
  again. If it happens again, tell your Admin." when nothing was sent, otherwise "Check with the members which of them have the notice
  before you press Send Mail again. If it happens again, tell your Admin.") and writes the exception
  to the error log only. Mail_Mgr's own "Error: ..." text is never shown (see "The text after Error").
- Agenda.aspx.cs and Meeting.aspx.cs test for a message that starts with "Error: ", but none of their mail messages does, so that
  branch is not reached by a mail failure.
- Since step 59 the Controllers are in the Bcc of the Created mail of a Manager's new item. When no active Controller has an address, the mail goes to the creator
  and his Reporting Person only and the page still says "The agenda item was saved." (Known items, Database/README.md, step UD1d review).
- Mail_Mgr does not use Cc. Since step SP2 it turns STARTTLS on when the setting asks for it; a server that only accepts SSL from the
  start (port 465) is not supported (System-Manual 07, "How Mail_Mgr connects and sends").

## Change record (PS1)

- The mail log as the acting user (step 69): the Mail_Mgr row, four rows of "Refusal paths" (the log row error, the
  refusal, no signed-in user, a refused recipient read) and "The mail log"; the recipient reads with the acting user in the
  table of the agenda mails.

## Change record (RA2)

- "Refusal paths" and the IU1 section: spr_GetMeetingCommitteeMailId refuses every role but the Controller (Reason 4), since step 67.

## Change record (WF2f)

- "Every mail type", Notice of Next Meeting: the recipients are the committee members of the meeting's committee (on the committee on the meeting date, or with an attendance row), not "each member of the meeting"; invited meeting members get no notice. Found while correcting System-Manual 07 (the same wording).

## Drawn from

Database/BMMS-Fix-InactiveUsers-Step55.sql (fn_FunctionalUsers, spr_GetMeetingCommitteeMailId, spr_GetResetPasswordMail),
BMMS/Master/Meeting.aspx.cs, Committee.aspx.cs and ResetPassword.aspx.cs (the messages), Database/README.md (section Step IU1).
Agenda mails: BMMS/Master/Agenda.aspx.cs (GenerateMail, GenerateUpdateMail), BMMS/DashBoard/DashBoard.aspx.cs, BMMS/Master/AgendaFinalization.aspx.cs,
Database/BMMS-Fix-DepartmentApprovers-Step53.sql (spr_GetAgendaCreationMailId, spr_GetAgendaUpdateMailId, spr_GetAlertMailId), System-Manual/07-Mail,
Database/README.md (section Step UD1b). The send and the other mails (WF2e4): BMMSBAL/Mail_Mgr.cs (SendWebEmail, AddRecipients,
AddMailAddresses, FindInvalidMailAddress), BMMSBAL/Common.cs (SaveSendMail, GetCommitteeMemberMailId), BMMSBAL/Utilities.cs (GetSMTPMaster,
WriteErrorLog), BMMSDAL/AlertDB.cs, BMMS/Report/Notice.aspx.cs, SendMail.aspx.cs and Followup.aspx.cs, and the catalog texts named under
"Verified against".

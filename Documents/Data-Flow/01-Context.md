# Data-Flow Context Diagram

- Title: Data-Flow Context Diagram
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: RN1 (the role MD Secretariat is named Executive, role code executive, database step 62: the role name and code in the text; history kept); WF2e4 (the whole file: Context diagram, Flows, Drawn from); user-ud1a
- Commit: fc7320a
- Last updated by: RN1, based on 59d93af (the role name and code); WF2e4, based on fc7320a
- Status: Draft
- Verified against: BMMS/XML/PageAccess.xml (which role opens which page), BMMSBAL/Mail_Mgr.cs and BMMSBAL/Common.cs (SaveSendMail), the callers of Mail_Mgr.SendWebEmail (Agenda.aspx.cs, DashBoard.aspx.cs, AgendaFinalization.aspx.cs, Meeting.aspx.cs, Committee.aspx.cs, ResetPassword.aspx.cs, Notice.aspx.cs, SendMail.aspx.cs, Report/Followup.aspx.cs), the catalog of BMMS_Test at step 57 (spr_sys_ResetDatabase for the role names; the module texts named in 02-Level1-Modules.md), System-Manual/03-Deployment-and-Installation.md (the table of the Files folders), System-Manual/06-Configuration-and-Settings.md and 07-Mail.md (where the SMTP settings live)
- To confirm: none
- Change record (WF2e4): the file was a skeleton; the diagram, the Flows table and Drawn from are written. Nothing from an earlier version was changed. Consistency pass (WF2e4): corrected the mail kinds sent to the SMTP server (diagram arrow and the Flows row): minutes and Followup were listed, but 14-Mail-Sending.md shows that no mail is sent for minutes and that the Followup mail has no button; the notice and the free mail are named instead.

## Context diagram

BMMS is drawn as one box. Around it are the six roles that use it, the mail server it sends through, the database it keeps its
rows in, and the file store it keeps uploaded and generated files in. The diagram shows data kinds only; the programs inside the
box are in 02-Level1-Modules.md and 03-Program-to-Program. The system box is a rectangle, as there is no separate shape for it in
00-Notation.md.

```mermaid
flowchart TB
    aUser(["User"])
    aManager(["Manager"])
    aController(["Controller"])
    aAdmin(["Admin"])
    aExec(["Executive"])
    aMgmt(["Management"])

    bSite["BMMS web site"]

    tDb[("BMMS database")]
    fFiles[/"File store: the Files folders"/]
    aSmtp(["SMTP server"])

    aUser -->|"sign-in, agenda items, attachments, own password"| bSite
    bSite -->|"dashboard, alerts, own items, mail"| aUser
    aManager -->|"sign-in, decisions and comments on items, items of his departments"| bSite
    bSite -->|"dashboard, alerts, items to decide, reports, mail"| aManager
    aController -->|"sign-in, approvals, finalisation, committees, meetings, attendance, minutes, Followup, notices"| bSite
    bSite -->|"dashboard, alerts, reports, notices, minutes, mail"| aController
    aAdmin -->|"sign-in, users, code masters, settings, mail server settings, backup and reset requests"| bSite
    bSite -->|"audit trail, governance matrix, backup record, messages"| aAdmin
    aExec -->|"sign-in, Followup view"| bSite
    bSite -->|"dashboard meeting statistics, Followup list"| aExec
    aMgmt -->|"sign-in, report requests"| bSite
    bSite -->|"dashboard, minutes and Followup reports"| aMgmt

    bSite -->|"every save, audit rows, mail log rows"| tDb
    tDb -->|"users, masters, agenda, meetings, minutes, alerts, settings, mail settings"| bSite
    tDb -->|"database backup file"| fFiles
    bSite -->|"attachments, agenda text, member photos and resumes, organisation logo, mail attachment"| fFiles
    fFiles -->|"files served to signed-in pages, logo for reports"| bSite
    bSite -->|"mail: agenda, meeting, committee, notice, free mail, password reset"| aSmtp
    aSmtp -->|"accepted or refused"| bSite
```

## Flows

| From | To | Data | Notes |
|---|---|---|---|
| User | BMMS web site | Sign-in details, agenda items with attachments and agenda text, own password change | The User role opens Agenda Entry, the Dashboard and Change Password only (BMMS/XML/PageAccess.xml) |
| BMMS web site | User | Dashboard alerts and counts, the User's own items, mail about the User's items | The Admin role is in no mail list (see P2P/14-Mail-Sending.md) |
| Manager | BMMS web site | Sign-in details, approve or reject decisions with comments on items of the departments he manages, items he enters | A Manager also opens Reports; Agenda Entry for his departments |
| BMMS web site | Manager | Dashboard alerts, the items waiting for him, agenda and minutes reports for his departments, mail | Report scope: P2P/10-Reports.md |
| Controller | BMMS web site | Sign-in details, approvals of items, agenda finalisation, committees and members, meetings, attendance, minutes (update, finalise, confirm), Followup, notice and mail requests | Only the Controller opens Agenda Finalization, the three minutes pages, Notice, Send Mail and most report pages |
| BMMS web site | Controller | Dashboard, alerts, reports, notices, minutes, mail | |
| Admin | BMMS web site | Sign-in details, users, code masters (Department, Designation, Member Type, Subject Type, Decision Type), System Settings, mail server settings, database backup and reset requests | The Admin also opens Committee, Member, Meeting, Meeting Member and Attendance (with the Controller) and the Governance Matrix |
| BMMS web site | Admin | Audit trail, governance matrix and change log, backup record, messages | Reset Database and Backup Database: P2P/13-Reset-Database.md, P2P/11-Audit-Trail.md |
| Executive | BMMS web site | Sign-in details, Followup view | The role opens the Dashboard and the Followup page |
| BMMS web site | Executive | Dashboard meeting statistics (read only), the Followup list | No Action Items card for this role |
| Management | BMMS web site | Sign-in details, report requests | Reports and the Followup reports only (BMMS/XML/PageAccess.xml) |
| BMMS web site | Management | Dashboard, minutes report, Followup and Followup Summary reports | |
| BMMS web site | BMMS database | Every save and delete, audit rows, login rows, the mail log row of each send | The site reaches the database through stored procedures; the tables are in 02-Level1-Modules.md |
| BMMS database | BMMS web site | Users and roles, masters, agenda items, meetings, minutes, action items, alerts, settings, the mail server settings | Read through procedures, functions and views |
| BMMS database | File store | The database backup file | Written by the database server into the SqlBackup folder, on the Backup Database request |
| BMMS web site | File store | Agenda attachments (AgendaAttach), agenda text (AgendaText), member photos (MemberPhoto) and resumes (MemberResume), the organisation logo (Branding), a mail attachment in preparation (Temp) | The database holds the file names, not the files; folder rules: System-Manual 03 and 08 |
| File store | BMMS web site | The uploaded files served to signed-in pages, the logo printed on reports | |
| BMMS web site | SMTP server | Mail: agenda mails, meeting and committee mails, the notice of the next meeting, a free mail, password reset | One send routine (Mail_Mgr) for all; no mail is sent for minutes or Followup (P2P/14-Mail-Sending.md); the settings are in the database, see System-Manual 06 and 07 |
| SMTP server | BMMS web site | Accepted or refused | The result is returned to the page; every send writes a mail log row |

Not drawn: the page access log under App_Data and the error log are files written by the site for the developer; they carry no
business data. The Files/PDF folder is no longer written by the report pages (System-Manual 03).

## Drawn from

BMMS/XML/PageAccess.xml (the role of each page), BMMSBAL/Mail_Mgr.cs (SendWebEmail, the call of Common.SaveSendMail), BMMSBAL/Common.cs
(SaveSendMail), the callers of Mail_Mgr.SendWebEmail named in "Verified against", the catalog of BMMS_Test at step 57 (spr_sys_ResetDatabase:
the role names Management and Executive; spr_SaveSendMail), System-Manual/03-Deployment-and-Installation.md (the table of the Files folders),
System-Manual/06-Configuration-and-Settings.md, System-Manual/07-Mail.md, Data-Flow/03-Program-to-Program/01 to 15 (the data kinds of each
role).

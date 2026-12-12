# BMMS Glossary

- Audience: Everyone who uses BMMS
- Version: filled in at export
- Date: filled in at export

This glossary explains the words BMMS uses on its screens and in its mails. Screen names are
written as the menu shows them.

## Roles

Every person who signs in to BMMS has one role. The role decides which menus you see and what
you may do on each screen.

The two top roles share the work by one rule. The Admin is superior for the technical items (user
accounts, the code masters, Reset Password, Backup Database, SMTP Configuration, System Settings,
Audit Trail and Reset Database). The Controller is superior for the functional items (the agenda,
the meetings, the minutes, the follow-up and the reports) and has all of the functional rights.

| Role | In short |
|---|---|
| User | Enters agenda items on Agenda Entry. |
| Manager | Enters agenda items, approves or rejects the agenda items of their departments that wait for a Manager (never their own), and uses the Reports menu. |
| Controller | Approves or rejects agenda items after the Manager, or items sent straight to the Controllers. Uses Agenda Entry, Agenda Finalize, Update Minutes, Finalize Minutes, Minutes Confirmation, Followup and the reports. The Minutes report shows the Controller every meeting that has minutes, in every minutes status, each marked Draft (not finalised), Finalised or Confirmed. The Master menu shows Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag and Attendance. A Controller has no Admin menu, cannot open User Master, the code masters, Reset Password, Backup Database or Audit Trail, and changes only their own password. |
| Admin | Is the only role that uses User Master, Department, Designation, Member Type, Subject Type and Decision Type (Master menu), and the Admin menu (Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Reset Database). Views agenda items on the dashboard but does not approve them. The menu has no Home link for Admin; the dashboard opens after sign-in. |
| Executive | A role in BMMS (called MD Secretariat earlier). It is not the designation "Executive Director". Opens the Followup page to read it only: a line says the role cannot change the followups, the Status column is text without a drop-down, there is no Submit or Reopen button and the Action Text button reads "View". Views agenda items on the dashboard but does not approve them. The menu has no Home link for Executive; the dashboard opens after sign-in. |
| Management | Views agenda items on the dashboard but does not approve them. Has a Reports menu with Minutes, Followup and Followup Summary only: the Minutes report in every minutes status and the follow-up reports for all committees in the list, each marked with its minutes status. Has no Minutes Extract. |

## Terms

**Actual Resolution** - The resolution as recorded in the minutes.

**Agenda Finalize** - The screen where the Controller finalizes the agenda of a meeting. After
that, its agenda items can no longer be approved or rejected; items that were still undecided
are rejected.

**Agenda item** - A subject proposed for a meeting. It is entered on the Agenda Entry screen and is
then approved or rejected.

**Agenda Status** - The column on Agenda Entry that shows where an agenda item stands: Agenda Creation, Manager
Approved, Controller Approved, Manager Rejected or Controller Rejected. The Overall manual explains each word under
"Statuses".

**Alert** - A notice on your dashboard, for example that an agenda item is waiting for your
decision. You can remove an alert from your own list; this does not change the agenda item.

**Approve, reject** - The decision on an agenda item. An item entered by a User whose Reporting
Person is an active Controller goes straight to the Controllers. Otherwise it waits for the Managers of
its department: any active Manager of the department may decide it, the first decision stands, and the
person who entered the item never decides it. If the department has no active Manager, the Admin's
setting decides whether the item is refused or sent to the Controller. After a Manager has approved it,
a Controller decides. The Approve and Reject buttons appear on the
dashboard only for the person who decides the item at that moment. Each decision sends a mail;
if the mail cannot be sent, the decision is still saved and the screen says so.

**Committee** - A group of members that holds meetings, for example a board or one of its
committees.

**Committee member** - A member who belongs to a committee.

**Dashboard** - The screen you see after you sign in. It lists the agenda items and alerts that
concern you. The first time you sign in, BMMS asks you to change your password before it shows
the dashboard.

**Default password** - The password an account has after the Admin has reset it, and the password of the default
users after a reset of the database. When you sign in with it, BMMS does not open the Dashboard: it opens the
screen "Change Password" at once, and you choose a new password; then you sign in again with the new one. BMMS
does the same at the first sign-in of a new account, whatever password the Admin typed for it. The default password
is never accepted as your new password. The mail that tells you about a reset does not contain the password; your
Admin tells you the default password.

**Department** - The part of the organisation a person works in. Every user has one home
department. A Manager can also look after further departments.

**Finalize Minutes, Minutes Confirmation** - The screens where the Controller finalizes the
minutes and then confirms them.

**Followup** - A decision in the minutes that someone must act on, with a due date, and the
screen where its progress is recorded. Followup Summary is a report on them.

**Followup confirmed** - The state of a followup after the Controller has set its Status to Confirmed on the Followup
page. A confirmed followup is final: its action text cannot be changed, and on Update Minutes the Decision of its row
is greyed out, with the words "Followup confirmed" under it. The Action Items card never lists it. The Controller can
make it Pending again with Reopen.

**Handled alert** - An alert of a Manager about an agenda item that the Manager can no longer decide: another
Manager of the department decided it, the Manager stopped being a Manager of the department, or the Controller
moved the item to another department. It is listed under All on the Dashboard only, in grey, with a line such as
"Handled by [Name (login)] on [dd-MMM-yyyy]", "No longer Manager of the department ([dd-MMM-yyyy])" or "Item moved
to another department ([dd-MMM-yyyy])". It is never counted as unread. A "Handled by" alert never comes back. The
other two come back as an ordinary, unread alert when the person is a Manager of the department again while the
item still waits for a Manager, or when the Controller moves the item back to the department.

**Home department** - The department shown with your user details. For a Manager it is always
one of their departments.

**In Attendance** - A person tagged on a meeting as attending without being a committee member.
The first person tagged In Attendance signs the meeting notice and the follow-up mails.

**In progress** - The last count in the Meetings lists of the Dashboard (and the card "Items in
progress"): items not yet approved or rejected. For a Manager this includes items waiting for someone
else; "Waiting for me" is the part waiting for you.

**Meeting** - One sitting of a committee, with a date, its agenda items and its minutes.

**Meeting date passed** - Once the date of the meeting has passed, its agenda items can no longer
be approved or rejected. The dashboard shows them read-only with the message "The meeting date
has passed, so this item can no longer be approved or rejected. It will be rejected when the
agenda is finalized." For a Controller or Manager who could have decided the item, the message is
inside the Agenda Alert panel, just above its buttons.

**Minutes** - The record of what was decided at a meeting.

**Minutes status** - Where the minutes of a meeting stand: Draft (not finalised), Finalised or
Confirmed. The Controller and Management see the Minutes report in every status; the line
"Minutes status: [status]" is printed under each meeting, and a draft also carries a bordered note
"DRAFT - not finalised; this is not the approved text of the minutes." The Manager and the other
roles see finalised and confirmed minutes only.

**My approvals** - A card on the Dashboard for the Controller and the Manager. It lists the agenda
items that wait for your own approval, in meetings whose agenda is open and whose date has not
passed. Other roles do not have it.

**New item by another Manager** - An alert type shown to the other Managers of a department when a Manager enters a
new item for it. The alert is read-only: the item waits for the Controller, so the Agenda Alert panel has no Approve
and no Reject, only Close and "Remove from my list". The Manager who entered the item does not get this alert. After
the Controller decides, the alert reads "Controller Approved" or "Controller Rejected".

**Notice** - The letter that tells the members the date, the time and the venue of a meeting. The Controller makes it
on the Notice screen (Reports menu): Create PDF opens the letters to print, Send Mail mails the notice to each member
who has a mail address. It is a separate stage that can be done any time after the meeting is set up, and it changes
no status.

**Proposed Resolution** - The resolution suggested with an agenda item when it is entered.

**Remove from my list** - A button in the panel that opens from an alert on the Dashboard. It takes the alert off
your own list; other people keep theirs, and the agenda item is not changed. If the item is edited later, the alert
comes back, unread. It also works on a handled alert. The panel does not show the button when it shows Approve and
Reject.

**Reopen** - The button on the Followup page with which the Controller makes a confirmed followup Pending again. BMMS
asks for a reason (it must be filled in, at most 500 characters) and records who reopened the followup, when and why.
Afterwards the action text can be changed again, the followup can be confirmed again, and on Update Minutes the
Decision of its row can be changed again. The Action Items card shows an orange "Reopened" label beside the due date
of such an item.

**Sent to the Controller** - What happens to a new item of a User when its department has no active
Manager and the Admin has chosen "Sent to the Controller" in System Settings. The item is saved and goes to
the Controllers; the message after saving and the "has been Created" mail say "Sent to the Controller: the
department had no active Manager." With the choice "Refused (default)" the item is not saved.

**Session** - The time you stay signed in, from "Log in" until you click "Logout" or BMMS ends it. After 10 minutes
without a click (the standard setting) BMMS ends your session: at your next click the sign-in page opens, with no
message, and work you had not saved is lost. BMMS also ends your session when your Admin changes your role or your
departments, makes your account inactive or resets your password, and when you change your password in another
session.

**Sign-in pause** - After 5 failed tries in a row to sign in to your account, BMMS pauses sign-in to it for 15
minutes, even with the right password. A wrong old password on "Change Password" counts as a failed try. The pause
ends after 15 minutes, or at once when the Admin resets your password.

**Special Invitee, Invitee** - People invited to a meeting. The minutes list them under
"On invitation".

**Summary cards** - The three cards at the top of the Dashboard for the Controller, Management, the
Manager and the User: Items in progress, Items rejected (both for the scheduled meetings, following the
Committee drop-down and the Manager's Department drop-down) and Unread alerts (your own count, not
filtered). A count that cannot be read shows a dash, never 0.

**Update Minutes** - The screen where the Controller records the minutes after the meeting,
including the Actual Resolution of each item.

**Waiting for me** - A column in the Scheduled list of the Dashboard for the Controller and the
Manager: how many items of that meeting wait for your own approval now. It differs from In progress,
which counts every item of the meeting that is still waiting for any approver.

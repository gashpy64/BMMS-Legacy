# BMMS Overall Manual

- Audience: Everyone who uses BMMS, and the people who decide on it
- Version: filled in at export
- Date: filled in at export

## Purpose of BMMS

BMMS (Board Minutes and Meeting Software) helps an organisation run the meetings of its board and its committees,
from the agenda to the follow-up. It keeps in one place:

- the agenda items that people propose for a meeting, and their approval: a Manager approves or rejects first, then
  the Controller;
- the committees and their meetings, with their members and their attendance;
- the minutes of each meeting, which are updated, finalised and confirmed;
- the follow-up of the decisions that someone must act on, with their due dates.

BMMS tells people what is waiting for them with alerts on the Dashboard and with mails.

Six roles use BMMS. Users and Managers enter agenda items, and Managers approve the items of their departments. The
Controller approves items after the Manager, runs the meetings and the minutes and follows up the decisions. The Admin
looks after the user accounts and the settings. Management and Executive read: Management reads the Dashboard and
three reports, and Executive reads the Dashboard and the Followup page.

## Roles and who does what

"Yes" means the role uses the screen and may change data on it. "Read" means the role may look but cannot change.
"-" means the role has no access to it.

| Task | User | Manager | Controller | Admin | Management | Executive |
|---|---|---|---|---|---|---|
| Sign in and change your own password | Yes | Yes | Yes | Yes | Yes | Yes |
| Dashboard | Yes | Yes | Yes | Read | Read | Read |
| Agenda Entry | Yes | Yes | Yes | - | - | - |
| Approve or reject agenda items (on the Dashboard) | - | Yes, the items of your departments that wait for a Manager, never your own | Yes, the items that wait for the Controller: items a Manager approved and items sent straight to the Controller | - | - | - |
| Agenda Finalize | - | - | Yes | - | - | - |
| Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag, Attendance (Master menu) | - | - | Yes | - | - | - |
| Notice and Send Mail (Reports menu) | - | - | Yes | - | - | - |
| Update Minutes, Finalize Minutes, Minutes Confirmation (Minutes menu) | - | - | Yes | - | - | - |
| Followup | - | - | Yes | - | - | Read |
| Reports (Reports menu) | - | Agenda Summary, Agenda Details, Minutes, Minutes Extract | All reports | - | Minutes, Followup, Followup Summary | - |
| Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master (Master menu) | - | - | - | Yes | - | - |
| The Admin menu: Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Reset Database | - | - | - | Yes | - | - |
| Governance Matrix | - | - | Read, in the Reports menu | Read, in the Admin menu | - | - |

For what each role is in short, see the table "Roles" in the Glossary.

### The Dashboard meeting list, by role

The Dashboard is the first screen after you sign in. Its Meetings card lists the meetings of the
committees in two parts: Scheduled (every meeting that has not been held, the earliest first, with no
limit) and Completed (last 10) (the ten latest meetings that have been held, the newest first). A meeting
dated today is still Scheduled until the end of that day. Each row shows the Meeting (the committee name
and, under it, the meeting number, for example "No 00003"), the Meeting date (with the time, for example
"10:00 Hrs."), Submit agenda by, the Status and the four counts. The Scheduled list of the Controller and the
Manager has a ninth column, "Waiting for me" (see "My approvals and Waiting for me" below). Dates are shown as
12-Nov-2026.

What each role sees:

| Role | Committee drop-down | Department drop-down | Subtitle and card title | Counts | Last column | Waiting for me column | My approvals panel | Summary cards |
|---|---|---|---|---|---|---|---|---|
| Controller | Yes | No | Title "Meetings" | Yes, every item | In progress | Yes | Yes | Yes |
| Management | Yes | No | Title "Meetings" | Yes, every item | In progress | No | No | Yes |
| Executive | Yes | No | Title "Meetings" | Yes, every item, to read only | In progress | No | No | No |
| Admin | Yes | No | Title "Meetings" | No | - | No | No | No |
| Manager | Yes | Only when you look after two or more departments | Subtitle "Departments: [list of your departments]" (or "Department: [name]" with one); title "Meetings, items of my departments", or "Meetings, [department] items" when you choose one department | Yes, the items of your departments | In progress | Yes | Yes | Yes |
| User | Yes | No | Subtitle "Department: [name]"; title "Meetings, [department] items" | Yes, the items of your department | In progress | No | No | Yes |

The counts are Items (every agenda item of the meeting), Approved (items approved by the Controller),
Rejected (items rejected by the Manager or the Controller) and the last column, "In progress": items still
waiting for approval, with the Manager or with the Controller. An item in none of those states counts in Items
only. Admin sees the meetings and their Status but no counts.

"In progress" and "Waiting for me" are not the same:

- In progress counts every item of the meeting that has not been decided finally yet: it may be waiting for the
  Manager or for the Controller, and it may belong to a meeting whose date has passed. Rest the pointer on the
  heading to read its meaning. For the Controller and the Manager it reads "Items not yet approved or rejected. For
  a Manager this includes items waiting for someone else; 'Waiting for me' is the part waiting for you." For every
  other role it reads "Items not yet approved or rejected." For the Manager, In progress counts the items of your
  departments, also the ones that wait for another Manager or for the Controller. For the Controller, it also counts
  the items that still wait for the Manager.
- Waiting for me (the Controller and the Manager only, in the Scheduled list) counts only the items that wait for
  your own approval now, in a meeting whose agenda is open and whose date has not passed. It is empty where
  nothing waits for you. It is usually smaller than In progress.

### The summary cards

Above the Meetings card the Controller, Management, the Manager and the User see three cards. Executive and
the Admin have no cards.

- Items in progress: the items of the scheduled meetings that are not yet approved or rejected. The card carries
  the same sentence about its meaning as the column heading, for your role.
- Items rejected: the items of the scheduled meetings that have been rejected.
- Unread alerts: the number of alerts you have not read. It says "Your alerts, not filtered".

The Controller and Management see the label "Items in progress" and "Items rejected". The User sees the name of the
department in it, for example "Credit items in progress". The Manager sees "Items of my departments in progress"
and "Items of my departments rejected", or the name of the department when you choose one department in the
Department drop-down. Under the two item cards a line says "Scheduled meetings, all committees", or the name of the
committee you chose. The cards count the items of the Scheduled list only (the meetings that have not been held), so
each card equals the total of its column in the Scheduled list for the same choice in the drop-downs. They follow
the Committee drop-down, and the Manager's Department drop-down. The Unread alerts card does not follow any
drop-down: it is your own count, the same as the number in the header "Alerts (n)".

A count that BMMS cannot read shows a dash, never 0. A screen reader reads it as "count not available". Where the
counts cannot be shown, a line under the cards says "The counts could not be loaded. Reload the page to try
again.", or "The server is busy and the counts could not be loaded. Wait a moment, then reload the page.". If the
choice in the drop-downs cannot be used it says "The counts cannot be shown for this choice. Choose All committees."
(a Manager with two or more departments sees "Choose All committees or All my departments.").
Executive has no cards, so a line under the lists, "In progress: Items not yet approved or rejected.", gives
the meaning of the column.

![Dashboard, the three summary cards above the Meetings card](images/controller-dashboard-summary-cards.png)

### My approvals and Waiting for me

The Controller and the Manager have a panel "My approvals (n)" above the Meetings card and the Alerts card, where n
is the number of items that wait for your approval. (If the panel cannot be loaded or the choice cannot be used,
the heading shows "My approvals (-)" with a dash instead of the number; a screen reader reads "count not
available".) The heading keeps its number when you open or close an alert or an action item. It lists those items, the newest meeting first, 10 to a page,
with the columns Item (the agenda number as a link, and the short text under it), Committee, Meeting (the meeting
number and its date) and Department. The Controller sees the items that wait for the Controller: the items that a
Manager has approved, and the items that went straight to the Controllers. The Manager sees the items of their
departments that wait for a Manager, except the items they entered themselves. A Manager sees only the items they may approve.

Who approves at the Manager step and where a new item goes: see "Where a new agenda item goes" under "From meeting to
minutes".

A Manager's departments are the departments of which they are an active Manager. The same departments apply on every screen
where a Manager chooses a department: Agenda Entry (the Department drop-down of the list and of a new item, and Edit of
a colleague's item), the Dashboard, and the reports Agenda Summary, Agenda Details, Minutes and Minutes Extract (the
Department drop-down "All my departments", then their departments). A Manager is refused an item or a report of a
department that is not theirs. A User has their own department only; the Controller has every department. When the Admin
chooses the Reporting Person of a person in User Master, the list holds the active Controllers and the active Managers
of the person's department, never the person themselves.

The panel follows the Committee drop-down, and the Manager's Department drop-down. It lists only items of a meeting
whose agenda is open and whose date has not passed. When nothing waits for you it says "Nothing is waiting for
your approval." The User, Management, Executive and the Admin have no panel.

Click the agenda number to open the item in the Agenda Alert panel, as an alert does. If you have an alert about
the item, it is marked read, and the number in the header "Alerts (n)" goes down; only your own alert is marked,
nobody else's. Approve and Reject are shown when the item waits for your approval, the agenda is open and the
meeting date has not passed. After you press Approve or Reject, the panel, the Waiting for me counts, the Alerts
card and the counts in the Meetings card are read again.

When you could decide an item but the meeting date has passed, the panel opens without Approve and Reject and says
"The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the
agenda is finalized." The message is inside the panel, just above the buttons Close and "Remove from my list". Such
an item is not listed in My approvals and is not counted in Waiting for me, but it still counts in In progress until the
agenda is finalized.

For the Controller, whenever Approve and Reject are not shown, the boxes Short Text, Proposed Resolution and
Controller's comment are greyed and cannot be changed in the panel; resting the pointer on a box shows why, for
example "The meeting date has passed: this item can no longer be changed here."

If BMMS cannot check whether you may approve an item, it opens the item read-only and says "Whether you may approve
this item could not be checked, so it is shown read-only. Close it and open it again." If it cannot check before you
press Approve or Reject, it says "The item could not be checked, so nothing was changed. Try again."

If the panel cannot be loaded, it says "The approvals could not be loaded. Reload the page to try again." or, when the
server is busy, "The server is busy and the approvals could not be loaded. Wait a moment, then reload the page." If
your account is not active it says "The approvals are not available: your account is not active. Sign in again." If a
choice in the drop-downs cannot be used (for example a committee that is no longer active) it says "The approvals
cannot be shown for this choice. Choose All committees." A Manager with two or more departments, who has the
Department drop-down, reads "Choose All committees or All my departments." instead. The Meetings card, the summary
cards and the Action Items card say the same for a choice that cannot be used, each in its own words, for example
"The action items cannot be shown for this choice. Choose All committees."

For the Manager and the User the Scheduled list shows every scheduled meeting, but a completed meeting is
listed only when it has items of your department (or one of your departments), and the counts cover only
those items. BMMS works out what you may see from your own sign-in; the drop-downs only narrow the list.
In the Committee drop-down, "All committees" comes first. In the Manager's Department drop-down, "All my
departments" comes first. After you approve or reject an item on the Dashboard, the counts are read again.

The Committee drop-down narrows the Meetings card, the summary cards, the Action Items card and, for the
Controller and the Manager, the My approvals panel. The Manager's Department drop-down narrows the same cards. It
lists the active committees only. The Alerts card is your own list for every committee, and says "Your own alerts,
for every committee. The filters at the top do not apply." The Unread alerts card follows no filter either.

The Alerts card beside the Meetings card has the links Recent | Unread | All. The one you are looking at is
in bold.

- Recent (the one you see first) shows every alert you have not read, and the alerts you have read in the
  last 7 days.
- Unread shows only the alerts you have not read.
- All shows every alert that is not removed from your list, also the older ones you have read.

The card shows 10 alerts to a page. It has two columns. "Alert" holds the link to the item, with the alert
type, the committee, the department and the person on a smaller line under it, separated by " | ", and
ending with "by [Name]". Rest the pointer on the name to see the person's login ID.
Where BMMS has no record of the person (an approval made long ago) the line ends with "by -". "Date" holds
the date of the event that the alert is about and, under it, the time (for example 14:05): for an approval
or a rejection, the day of the decision; for an item that was edited, the day it was edited. The card says
"No alerts." when there is nothing to list.

When you open an alert, its panel has the button "Remove from my list". It removes the alert from your list
only, and BMMS says "Removed from your list."; other people keep theirs. If the item is edited later, the alert comes back, unread. If the page
cannot find the alert in your list it says "This item no longer exists."

Handled alerts (Managers): when one Manager of a department approves or rejects an item, the alerts of the other
Managers of the department about that item are handled. A handled alert is listed under All only, in grey, with a line
under the alert type: "Handled by [Name (login)] on [dd-MMM-yyyy]". Two other lines mark an alert that is closed for a
Manager: "No longer Manager of the department ([dd-MMM-yyyy])", when the Manager stopped being a Manager of the
department (the role, department or status was changed) while the item was waiting, and "Item moved to another
department ([dd-MMM-yyyy])", when the Controller moved the item to another department. A handled alert is never counted
as unread, in the header or in the Unread alerts card. A "Handled by" alert never becomes live again. The other two do:
if the Controller moves the item back, or if the person becomes a Manager of the department again while the item still
waits for a Manager, the alert is listed again as an ordinary, unread alert. "Remove from my list" works on a handled
alert, and the Agenda Alert panel opened from it shows the same line. A new Manager, a Manager who is activated again,
or a Manager who is given another department gets the alerts of the items of the Manager's departments that are
waiting for a Manager.

New item by another Manager (Managers): when a Manager enters a new item, every other active Manager of the item's
department gets an unread alert "New item by another Manager". The Manager who entered the item gets no such alert.
The Agenda Alert panel opened from it is read-only, with no Approve and no Reject, because the item waits for the
Controller. After the Controller approves or rejects the item, the alert reads "Controller Approved" or "Controller
Rejected", unread. The "has been Created" mail of a Manager's new item goes to that Manager, with the Manager's
Reporting Person and the Controllers by blind copy.

The header shows "Alerts (n)", the number of alerts you have not read. The number changes by itself after
you press Approve, Reject or "Remove from my list", after you open an alert and when you click Recent, Unread
or All. If BMMS cannot read the number, the header shows "Alerts" without a number.

If the alerts cannot be loaded, the card says "The alerts could not be loaded. Reload the page to try again."
or, when the server is busy, "The server is busy and the alerts could not be loaded. Wait a moment, then
reload the page." If your account is not active it says "The alerts are not available: your account is not
active. Sign in again."

The Admin has no functional alerts: the card says "No alerts." and the header reads "Alerts (0)". BMMS no longer
writes alerts about agenda items, approvals, meetings or committees for the Admin role. The
Admin also receives no mail about agenda items, meetings or committees. Once a Controller has approved or rejected an
item, its alert leaves the list of every Controller. A Manager does not see the alerts of Manager decisions (Manager
Approved, Manager Rejected), except the handled alerts described above and "New item by another Manager".

The mail of a saved meeting or committee: see stage 1 of "From meeting to minutes".

The Action Items card is below. It lists the action items of the follow-up decisions, the newest meeting
first. Its columns include Meeting Date (for example 12-Nov-2026) and Due date. When the due date is before
today and the item is not complied with or confirmed, a red "Overdue" label stands beside the date. The
links Show All | Read | Unread narrow the list; the one you are looking at is in bold, and it stays chosen
when you open an item or go to another page of the list. An item in bold is one you have not opened yet.

Who sees which action items is decided from your own sign-in:

| Role | Action items you see | Can you change the action text |
|---|---|---|
| Controller | Every item that is not confirmed, whatever the status of its minutes | Yes, any item that is not confirmed |
| Management | The same as the Controller | No: you can open an item and read it. The panel "Action Item Details" shows Close only, with the line "You can read this action item. Your role cannot change it." |
| Manager | Items of your departments whose minutes are finalised or confirmed | Yes, for an item of your department |
| User | Items of your department whose minutes are finalised or confirmed | Yes, for an item of your department |
| Executive | No Action Items card | - |
| Admin | No Action Items card | - |

When BMMS cannot open or save an action item, it says which case it is: "This action item is not in your list: it is
not an item of your departments, or its minutes are not finalized. Nothing was changed." (when you open it), "You
cannot change this action item: it is not an item of your departments, or its minutes are not finalized. Nothing was
saved." or "You can read this action item. Your role cannot change it. Nothing was saved." (when you press Submit), and
"This action item no longer exists. Nothing was saved." when the item was removed in the meantime.

The action items given when the minutes are finalised: see stage 9 of "From meeting to minutes".

The Controller, the Manager and the User see Submit and Cancel in the Action Item Details panel. After Submit the
panel closes, the list is read again with the link and filters you had chosen, and BMMS says "The action text was
saved." If the text could not be saved, the panel stays open with the text and says so on a line inside it.

A confirmed followup is final for every role, so the card never lists one. In the Due date column a pending item
that the Controller has reopened carries an orange "Reopened" label; when its date has also passed, "Overdue" and
"Reopened" both show. A confirmed item has no label.

Under the action text, the Action Item Details panel shows one line of the Followup status, in small grey text:
"Reopened by [name (login)] on [date and time]: [reason]" for a reopened item, "Confirmed by [name (login)] on
[date and time]" for a confirmed one, or "Confirmed (before history)" for one confirmed before BMMS kept this
record. These are the same words as on the Followup page. A long reason wraps onto more lines. An item that is
not confirmed and was never reopened has no line.

If an item was confirmed after your card was read, or after you opened the panel, the item cannot be changed, for
any role. When you open it the panel shows the action text to read, the line "This followup is confirmed and can
no longer be changed.", and the button Close only (no Submit, no Cancel). If you press Submit on an item that has
just been confirmed, BMMS says "This followup is confirmed and can no longer be changed. Nothing was saved." on the
line inside the panel; the panel stays open to read, with the saved action text and the status line, and only Close
is shown. The list is read again and the item leaves it.

If the action items cannot be loaded, the card says "The action items could not be loaded. Reload the page to
try again." or "The server is busy and the action items could not be loaded. Wait a moment, then reload the
page." If your account is not active it says "The action items are not available: your account is not
active. Sign in again."

With this release some people notice changes in the Action Items card. You no longer see an item of
another department. Users and Managers no longer see items whose minutes are still open (draft). A
Controller sees each open item in bold once, because the Controller has not opened it yet.

The Meetings card takes three parts of four of the width of the page, with the Alerts card beside it. On a window
1240 pixels wide or narrower the cards stack one under the other and the cells of the Meetings lists are tighter;
from 1241 pixels wide they stand side by side. On a window narrower than 960 pixels, a list that is wider than its
card scrolls sideways inside the card, and the first column (Meeting) stays in view. No column is hidden, and the
page itself never scrolls sideways.

![Dashboard, Meetings card and Alerts card](images/controller-dashboard-meetings-alerts.png)

![Dashboard, My approvals panel above the Meetings card with the Waiting for me column](images/controller-dashboard-my-approvals-waiting.png)

![Dashboard, Action Items card with an Overdue item](images/controller-dashboard-action-items-reopened.png)

![Dashboard, Action Items card, Due date column with Overdue and Reopened](images/controller-dashboard-action-items-reopened.png)

![Dashboard, Action Item Details panel with the status line under the action text](images/controller-dashboard-action-item-status-line.png)

![Dashboard, Action Item Details panel of a confirmed item, read-only with Close](images/controller-dashboard-action-item-confirmed.png)

![Dashboard, the message "This followup is confirmed and can no longer be changed. Nothing was saved." in the panel](images/controller-dashboard-action-item-confirmed-refused.png)

## Executive and Management

Management reads reports. You sign in to the dashboard, where you
view the agenda items and alerts that concern you but do not approve them. Your menu has a Reports
menu with three items:

- Minutes - the minutes report for every committee in the list, in every minutes status. Choose
  the committee and the meeting, then View or Generate. Each meeting shows "Minutes status: [status]"
  (Draft (not finalised), Finalised or Confirmed). A draft also carries a bordered note, "DRAFT -
  not finalised; this is not the approved text of the minutes.", at the start and at the end of the
  meeting. The list on screen has a last column "Minutes status". The status line and the note stay
  in Print, Export to Pdf and Export to Word.
- Followup - the follow-up decisions of the meetings, with the minutes status of each item (a draft
  item also carries the bordered note) and the followup status of each item (see below). The Cancel
  button returns you to the same report.
- Followup Summary - the same decisions as a table with a "Followup status" column and a "Minutes
  status" column.

Each of these pages has the breadcrumb "Reports / [menu name]" and the same page title. The filter is in a box headed
"Filter", one row for each choice, with labels that have no colon. The red * inside the label Committee Name marks the
choice you must make. The buttons View (the main button) and Generate work as before. On Followup and Followup Summary
View and Generate both ask for the committee first, and the filter has no meeting dates: choose the meetings with the
other rows.

After View the list stands in a second box under the box "Filter": headed "Followups" on Followup and Followup
Summary, and "Items" on Minutes. On Followup and Followup Summary click a column heading to sort the list. The Minutes
list cannot be sorted by a heading: it shows only the items approved by the Controller, meeting by meeting in Subject No
order, the same order as the report you generate.

The Confirmed Status choice on the Followup report has three options: Both, Confirmed and Pending. In
the list on screen (View) each item has a "Followup status" column. It shows "Pending" or "Confirmed",
and under it a line that says who confirmed or reopened the item: "Confirmed by [name] ([login]) on
[date and time]" or "Reopened by [name] ([login]) on [date and time]: [reason]", the same texts as the
Followup page. An item confirmed before BMMS kept this history shows "Confirmed (before history)"; the
name of a user whose account is no longer active is marked, and a user who cannot be found shows as
"an unknown user". In the Followup Summary the column shows the word only. The generated Followup report
prints the Actual Resolution of each item and has a "FOLLOWUP STATUS" block under each item's action taken, and the printed Followup Summary has a
"Followup status" column with the word only. Your "Minutes status" column stays beside the Followup
status column. If you are not allowed to see a report you see "You are not allowed to see this report.",
and if your session has ended "Your session is no longer valid. Please log in again."; no rows are
shown, and the same applies to Export.

![Followup as Management, the list with the Followup status and Minutes status columns](images/management-report-followup-status-columns.png)

![Followup Summary, the list with the Followup status column](images/controller-report-followup-summary-status.png)

![Followup report, an item with the FOLLOWUP STATUS block](images/controller-report-followup-status-block.png)

If the committee has no meeting with minutes, the Minutes report says "No meetings with minutes for
this committee." If your session has ended you see "Your session is no longer valid. Please log in
again."; if you are not allowed to see a report you see "You are not allowed to see this report."

You have no Minutes Extract, no agenda reports and no other report. If you open another report by
its address, BMMS shows "Access denied". The Manager and every other role see finalised and
confirmed minutes only.

Executive opens the Followup page to read it, and views agenda items on the dashboard without approving
them. On the Followup page Executive cannot change anything: the line "You can read the followups. Your
role cannot change them." stands above the list (the two date boxes of the filter are filled with the calendar
buttons, as the line "Pick the dates with the calendar buttons." under them says), the Status column shows
"Pending" or "Confirmed" as text (no drop-down), there is no Submit button and no Reopen button, and each row has the button "View" in place of "Edit" in
the Action Text column. "View" opens the panel "View Action Text", which shows the text to read, with the same
line and the button Close. The button "View" in the Actual Resolution column opens the panel "View Minute Actual
Resolution", which shows the resolution as read-only text, with the button Cancel. A confirmed row shows who confirmed it and when ("Confirmed by [name (login)] on [date
and time]"), and a row that was reopened shows "Reopened by [name (login)] on [date and time]: [reason]". Only the
Controller changes, confirms and reopens followups. A confirmed followup is final: it cannot be changed until the
Controller reopens it with a reason.

![Followup as Executive, the read-only line, the list with View buttons and the Status column](images/executive-followup-read-only.png)

![Followup as Executive, the panel "View Action Text" with Close](images/executive-followup-view-action-text.png)

![Dashboard, Action Item Details panel as Management, read-only line and Close](images/management-dashboard-action-item-read-only.png)

![Dashboard, Action Item Details panel as the Controller with Submit and Cancel](images/controller-dashboard-action-item-submit.png)

![Dashboard, the message "The action text was saved." after Submit](images/controller-dashboard-action-text-saved.png)

On the Dashboard, the Meetings card of both roles has a Committee drop-down and the title "Meetings".
Both roles see the counts (Items, Approved, Rejected, In progress) over every item, to read only. Management has the
three summary cards (Items in progress, Items rejected, Unread alerts); Executive has no cards, and a line
under the lists says what "In progress" means. Neither role has the My approvals panel or the Waiting for me column.
See "The Dashboard meeting list, by role" for the columns.
Management sees every action item that is not confirmed and can open it, but cannot change it (the panel never
shows Submit, and for a confirmed item it shows the line "This followup is confirmed and can no longer be
changed."). Executive
has no Action Items card. The Committee drop-down narrows the Meetings card, and for Management the
summary cards and the Action Items card.

Executive uses three screens: the Dashboard, Followup (to read only) and Change Password. It uses no other screen.

## From meeting to minutes

This is the path of a meeting, from its set-up to the follow-up of its decisions. Two pictures show who does what
(each box names the role first): the first the agenda stages, the second the meeting and minutes stages. The numbered
stages below them name the screen of each stage and the status it leaves.

The agenda stages, from the set-up of the meeting to Agenda Finalize:

```mermaid
flowchart TB
    sSetup(["Controller: Committee Master, Meeting Master, Meeting - Member Tag / UnTag"])
    eEnter(["User, Manager or Controller: Agenda Entry, enter the agenda items"])
    mDecide(["Manager: Approve or Reject"])
    cDecide(["Controller: Approve or Reject"])
    cFinalize(["Controller: Agenda Finalize"])
    cNotice(["Controller: Notice, Create PDF or Send Mail"])

    sSetup --> eEnter
    sSetup -.->|"Notice: a separate stage, any time after the meeting is set up"| cNotice
    eEnter -->|"the item waits for the Manager"| mDecide
    eEnter -->|"the item goes straight to the Controller"| cDecide
    mDecide -->|"Manager Approved"| cDecide
    cDecide -->|"Controller Approved"| cFinalize
```

The meeting and minutes stages, from Agenda Finalize to the follow-up:

```mermaid
flowchart TB
    cFinalize(["Controller: Agenda Finalize"])
    cAttend(["Controller: the meeting is held, Attendance"])
    cUpdate(["Controller: Update Minutes"])
    cMinFin(["Controller: Finalize Minutes"])
    cConfirm(["Controller: Minutes Confirmation"])
    cFollow(["Controller: Followup, Confirm or Reopen"])
    rRead(["Executive and Management: read the Followup"])

    cFinalize --> cAttend
    cAttend --> cUpdate
    cUpdate --> cMinFin
    cMinFin --> cConfirm
    cConfirm --> cFollow
    cFollow --> rRead
```

1. Set up the committee and the meeting. The Controller saves the committee on Committee Master and the
   meeting on Meeting Master, and tags the members of the meeting on Meeting - Member Tag / UnTag (Master menu). The
   Dashboard shows the meeting as "Open for submission".

   The mail of a saved meeting or committee ("has been Created", "has been Updated") goes to the person who
   saved, and by blind copy to every other active user who is not the Admin role and has a mail address. The alert
   of it goes to the same other users, also to those without a mail address. An inactive user gets neither. After
   the save the screen says "Meeting [Meeting No] was saved." (for a committee "Committee [name] was saved."; an
   address that is not valid is skipped without a message); or,
   when no other user has a mail address, so that no mail is sent at all, not even to the person who saved, in green: "The meeting was saved. No mail was
   sent because there were no recipients." (for a committee: "The committee was saved. No mail was sent because there
   were no recipients."); or, when the mail failed, "The meeting was saved, but the mail could not be sent. If it
   happens again, tell your Admin." (for a committee: "The committee was saved, but the mail could not be sent. If it
   happens again, tell your Admin."). The meeting or committee is saved in every case.

2. Enter the agenda items. A User, a Manager or the Controller enters items on Agenda Entry. The item shows in the
   column "Agenda Status" as "Agenda Creation" when a User's item waits for the Managers of its department. A Manager's
   new item, and a User's item that goes straight to the Controller, show "Manager Approved". The Controller's new item
   shows "Controller Approved".
3. The Manager decides. A Manager of the department approves or rejects the item on the Dashboard (My approvals, or the
   alert). The item then shows "Manager Approved" or "Manager Rejected". An item that goes straight to the Controller
   skips this stage.
4. The Controller decides. The Controller approves or rejects an item that waits for the Controller, on the Dashboard.
   The item then shows "Controller Approved" or "Controller Rejected".
5. Finalize the agenda. The Controller presses Finalize on Agenda Finalize. BMMS says "Agenda Finalized". The approved
   items go to the minutes. The items still waiting are rejected and show "Controller Rejected". Until the meeting date
   has passed, the Dashboard shows the meeting as "Agenda finalised". Finalize is all or nothing: the waiting items are
   rejected and the agenda is finalized together, or nothing is changed. When items were rejected, BMMS says "Agenda
   Finalized. [n] items not yet approved were rejected." When a rejection mail could not be sent, it adds, as a
   warning, that the agenda and the rejections are saved and names the agenda numbers whose mail was not sent: tell the
   people concerned, or ask your Admin to check SMTP Configuration.
   If the items waiting for a decision changed after the Controller chose the meeting, BMMS rejects nothing, does not
   finalize the agenda and says so; the Controller checks the list and presses Finalize again.
6. Send the notice. This is a separate stage: it does not wait for the agenda and can be done any time after the meeting
   is set up. The Controller opens the Reports menu, item Notice, chooses the Committee
   and the Meeting No, and presses "Create PDF" (the notice letters open in a new window) or "Send Mail" (BMMS mails
   the notice to each member who has a mail address and says "Notice sent to [n] of [m] members."). The Reports menu also
   has "Send Mail": a screen to write a mail of your own to the members of a meeting or to other addresses. The notice
   changes no status.
7. Hold the meeting and record who attended. The Controller enters the attendance on Attendance
   (Master menu). BMMS wants the agenda finalized and the attendance recorded (a chairman and at least one member
   present) before the minutes can be finalized, and it tells you when one is missing. The attendance and the chairman
   can still be changed after the minutes are finalized, until they are confirmed. When the meeting date has passed
   and the minutes are not finalised, the Dashboard shows the meeting as "Minutes pending".
8. Update the minutes. On Update Minutes (Minutes menu) the Controller chooses Committee Name and Meeting No and presses
   the button "Update Minutes". For each item the Controller sets the Decision, the Due Date (for a Followup decision),
   the Agenda Short Text and the Actual Resolution (the Proposed Resolution of the item stays as approved), then
   presses Save minutes. BMMS says "The minutes of [Committee Name] meeting [Meeting No] were saved.". The minutes are
   still "Draft (not finalised)". A saved Update Minutes is what removes the agenda alerts of the meeting from the Alerts
   card.
9. Finalize the minutes. The Controller presses Finalize on Finalize Minutes. BMMS says "Minutes Finalized". The minutes
   status is "Finalised" and the Dashboard shows "Minutes finalised". The decisions that someone must act on become
   action items on the Dashboard.

   When the minutes of a meeting are finalised, the action items are given only to active users other than the Admin
   role: the Admin gets none. A user who is made active later does not get the action items of minutes finalised
   before. Action items given earlier to an Admin or to a user who is now inactive are kept, and no screen or count
   shows them.

10. Confirm the minutes. The Controller presses Confirm on Minutes Confirmation. BMMS says "Minutes confirmed." The minutes
    status is "Confirmed" and the Dashboard shows "Minutes confirmed". BMMS confirms only when the meeting still has a
    chairman and at least one member present; otherwise it confirms nothing and says so. After the confirmation the
    attendance and the chairman can no longer be changed.
11. Follow up. The action items show in the Action Items card of the Dashboard. On the Followup page (Minutes menu) the
    Controller sets the Status of a followup to Confirmed and presses Submit. To change a confirmed followup, the
    Controller presses Reopen, types the reason for reopening in the panel "Reopen Followup" and presses Save. A followup is "Pending"
    or "Confirmed". Executive reads the Followup page, and Management reads the Followup reports and the Action
    Items card.

For the words of the statuses see "Statuses" below.

### Where a new agenda item goes

Who approves an item at the Manager step: every active Manager of the item's department, and never the person who
entered it. Where a new item of a User goes is decided in this order. If the person the User reports to (the Reporting
Person) is not active, the item is not saved. If the Reporting Person is an active Controller, the item goes straight
to the Controllers. Otherwise, if the department has an active Manager other than the User, the item waits for all the
Managers of the department, and any one of them may approve or reject it; whoever decides first decides, and another
Manager who then tries gets "You cannot approve or reject this agenda item at its current stage ([status name]).
Reload the Dashboard to see its current state." Otherwise the Admin's System Settings ("Department without an active
Manager") decide: the item is refused with "Not saved: the department [department name] has no active Manager. Ask the
Admin to nominate a Manager for the department.", or it is saved and sent to the Controller, and the message and the
"has been Created" mail add "Sent to the Controller: the department had no active Manager." If no Controller is active,
an item that would go to the Controllers is refused. Items entered by a Manager or by the Controller keep their route.
A Manager's approve or reject after the meeting date is refused.

## Statuses

Four kinds of status appear in BMMS: the status of an agenda item, of a meeting, of minutes and of a followup. Each
table below names the screen that shows the status and uses the words of that screen, with its spelling. The screens
do not all spell the same way: you read "Finalized" on some and "Finalised" on others. This manual keeps the spelling of
the screen it speaks of.

**Agenda item: the column "Agenda Status" on Agenda Entry**

| Agenda Status | What it means |
|---|---|
| Agenda Creation | A new item of a User that waits for the Managers of its department. |
| Manager Approved | A Manager approved the item, and it waits for the Controller. A Manager's own new item and a User's item that goes straight to the Controller show this status too. |
| Controller Approved | The Controller approved the item. It goes to the minutes when the agenda is finalized. The Controller's own new item shows this status too. |
| Manager Rejected | A Manager rejected the item. |
| Controller Rejected | The Controller rejected the item, or Agenda Finalize rejected it because it was still waiting. |

After Agenda Finalize, an approved item keeps "Controller Approved", and an item that was still waiting shows "Controller Rejected".

**Meeting: the label in the Meetings card of the Dashboard**

The labels are "Minutes finalised", "Minutes confirmed", "Minutes pending", "Agenda finalised", "Submission closed" and
"Open for submission". They are in the table under "Meeting status on the Dashboard" below.

**Minutes: "Minutes status" in the Minutes report**

The Minutes report prints "Minutes status: [status]" under each meeting, and its list on screen has the last column
"Minutes status".

| Minutes status | What it means |
|---|---|
| Draft (not finalised) | The minutes are still being updated. A bordered note, "DRAFT - not finalised; this is not the approved text of the minutes.", marks a draft. |
| Finalised | The Controller has finalised the minutes (Finalize Minutes, "Minutes Finalized"). |
| Confirmed | The Controller has confirmed the minutes (Minutes Confirmation, "Minutes confirmed."). |

The Controller and Management see the Minutes report in every status. The Manager and the other roles see finalised and
confirmed minutes only.

**Agenda Summary, Agenda Details, Minutes and Minutes Extract: what they list, and in what order**

These four reports list only the items approved by the Controller, which have a Subject No. Items that wait for a
decision, items approved by the Manager only and rejected items are not listed and not printed. The list on the screen
cannot be sorted by clicking a column heading; it is in the order of the report you generate:

- Agenda Summary and Agenda Details have a "Sort by" row in the box "Filter", under Subject No.: Agenda No (chosen each
  time the page opens), Subject No, Department or Subject Type. It sets the order of the items inside each meeting, for
  the list and the report alike. Department and Subject Type follow the Display Order the Admin keeps on Department
  Master and Subject Type; items of the same department or subject type stand in Agenda No order. BMMS does not
  remember the choice. Changing Sort by hides a list already shown, with the yellow line "Sort order changed. Press View to list the items.":
  press View again.
- Agenda Summary over more than one meeting prints one page for each department, the departments in their Display
  Order; on each page the meetings follow one another, each in the Sort by order.
- Minutes and Minutes Extract have no Sort by: the items of each meeting are in Subject No order.
- Agenda No order follows the number at the end of the Agenda No (an item ending -9 comes before one ending -10).
  Items with the same Subject No, department or subject type stand in Agenda No order.

**Followup: the column "Status" on the Followup page and "Followup status" in the Followup reports**

| Followup status | What it means |
|---|---|
| Pending | The followup is not confirmed. A followup that the Controller has reopened is Pending too. |
| Confirmed | The Controller has confirmed the followup. It is final until the Controller reopens it. |

Under the word, the Followup page and the reports can show a line: "Confirmed by [name (login)] on [date and time]",
"Reopened by [name (login)] on [date and time]: [reason]", or "Confirmed (before history)" for a followup confirmed
before BMMS kept this record. On the Dashboard an orange "Reopened" label stands beside the due date of a reopened
followup.

### Meeting status on the Dashboard

Each meeting in the Meetings card carries a coloured label. The colour is never the only sign: the label
always has its words. BMMS shows the first label that fits, in this order:

| Label | Colour | When it shows |
|---|---|---|
| Minutes finalised | Grey | The minutes of the meeting are finalised |
| Minutes confirmed | Grey | The minutes of the meeting are confirmed |
| Minutes pending | Red | The meeting date has passed and the minutes are not finalised or confirmed (also when the agenda was never finalised) |
| Agenda finalised | Green | The agenda is finalised and the meeting date has not passed |
| Submission closed | Orange | The date in "Submit agenda by" has passed and the agenda is not finalised. On the date itself the submission is still open |
| Open for submission | Blue | Anything else, also a meeting with no dates |

A meeting dated today is in the Scheduled list and is never "Minutes pending" that day.

## Getting help

Ask your Admin first. If your Admin cannot solve the problem, your Admin contacts your organisation's BMMS support.

Tell your Admin:

- the screen you were on (its name in the menu or its heading);
- what you did just before the problem;
- the exact message BMMS showed, word for word;
- the BMMS version. The footer line at the foot of every page, also the sign-in page, starts with "BMMS" and the
  version number.

After a Save the message line above the screen names what was saved, for example "Department [name] was saved." or
"Agenda item [Agenda No] was updated.". Its colour tells you the outcome, and the words always say it too:

- green: it was saved;
- yellow: a prompt, such as "Choose a Committee Name." or a box that still needs filling in, or a "saved, but ..."
  note, such as "The meeting was saved, but the mail could not be sent. ...";
- red: the save was refused, or it failed; nothing was saved.

These fixed messages mean the following.

| What BMMS shows | What it means and what to do |
|---|---|
| "This action could not be completed because of an error on the server. Use Exit to return to the page and check what was saved, then try again. If it happens again, tell your Admin." | The action failed on the server. Press Exit to go back to the page. Check what was saved, then try again. If it happens again, tell your Admin. For the Admin the last sentence is "If it happens again, contact BMMS support." |
| "This action could not be completed because of an error on the server. Reload the page and check what was saved, then try again. If it happens again, tell your Admin." (in a bar at the top of the page, which stays open) | A part of the page that refreshes by itself failed. Reload the page, check what was saved and try again. If it happens again, tell your Admin. For the Admin the last sentence is "If it happens again, contact BMMS support." |
| "The server did not answer in time. Reload the page and check what was saved, then try again. If it happens again, tell your Admin." (in the same bar) | The server took too long to answer. Reload the page, check what was saved and try again. If it happens again, tell your Admin. For the Admin the last sentence is "If it happens again, contact BMMS support." |
| "Nothing was saved. The text contains characters that are not allowed, such as < or &#. Remove them and save again." | A box holds characters that BMMS does not allow, such as a "<" followed by a letter, or "&#". BMMS refuses the whole save. On most screens the message shows at the top of the same screen and what you typed stays in the boxes: remove those characters and save again. On some screens a short page "Not saved" shows the message instead: press "Go back" to return to your typed text, remove the characters and save again. |
| "Access denied" with the line "Your role does not have access to this page." and the link "Back to home" | Your role does not use that page. Press "Back to home" to return to the Dashboard. If you need the page, ask your Admin. |

The messages that belong to one screen are in the manual of your role, under that screen. The messages of the sign-in
page and of Change Password are in "Signing in and your password".

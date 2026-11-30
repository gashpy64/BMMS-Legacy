# BMMS User Manual

- Audience: User role
- Version: filled in at export
- Date: filled in at export

## What you can and cannot do

[[CONFIRM: not written yet]]

## Signing in and your password

[[CONFIRM: not written yet]]

## Screens

### Dashboard

Purpose: the first screen after you sign in. It shows the meetings with the state of your department's
agenda items, your alerts and your action items.

Fields and buttons, in the Meetings card:

- The subtitle "Department: [name]" and the card title "Meetings, [department] items". You have a
  Committee drop-down: "All committees" first, then the active committees. You have no Department
  drop-down: you always see your own department.
- Scheduled: every meeting that has not been held yet, the earliest first. A meeting dated today is
  still here until the end of the day.
- Completed (last 10): the ten latest meetings that have been held, the newest first. A completed
  meeting is listed only when it has items of your department.
- The columns are Meeting (the committee and, under it, "No" and the meeting number), Meeting date (with
  the time), Submit agenda by, Status, Items, Approved, Rejected and In progress. The four counts are for
  your department's items only: Items (all of them), Approved (approved by the Controller), Rejected
  (rejected by the Manager or the Controller) and In progress (still waiting for approval, with the Manager or with
  the Controller). Rest the pointer on the heading "In progress" to read "Items not yet approved or rejected."
  You have no "Waiting for me" column and no "My approvals" card: only the Controller and the Manager approve
  items.
- The Status label is coloured: Open for submission (blue), Submission closed (orange), Agenda finalised
  (green), Minutes pending (red), Minutes finalised and Minutes confirmed (grey). The Overall manual
  explains each label.

Summary cards: above the Meetings card are three cards.

- "[Department] items in progress" (for example "Credit items in progress"): the items of your department in
  the scheduled meetings that are not yet approved or rejected. It carries the sentence "Items not yet approved
  or rejected."
- "[Department] items rejected": the items of your department in the scheduled meetings that have been rejected.
- "Unread alerts": the alerts you have not read, with the line "Your alerts, not filtered".

Under the first two a line says "Scheduled meetings, all committees", or the name of the committee you
chose. They count the meetings in the Scheduled list only, and each equals the total of its column in the Scheduled
list. A count that BMMS cannot read shows a dash, never 0 (a screen reader says "count not available"), and a
line under the cards says "The counts could not be loaded. Reload the page to try again." or "The server is busy
and the counts could not be loaded. Wait a moment, then reload the page."

Steps: read the summary cards and the Meetings card. To look at one committee, choose it in the Committee
drop-down; the Meetings card, the first two summary cards and the Action Items card change at once. Choose "All
committees" to go back. The Alerts card is beside the Meetings card and the Action Items card is below. The counts
are read when the page loads, so reload the page to see a decision made after you opened it.

Messages and what to do:

- "No scheduled meetings." or "No completed meetings.": there is nothing in that list.
- "The meeting list could not be loaded. Reload the page to try again.": reload the page. Your alerts and
  action items are still shown.
- "The server is busy and the meeting list could not be loaded. Wait a moment, then reload the page."
- "The meeting list is not available: your account is not active. Sign in again."
- "The meeting list is not shown for this choice. Choose All committees.": the committee you chose can no longer
  be used, for example because it is no longer active. Choose "All committees". The summary cards and the Action
  Items card then say "The counts cannot be shown for this choice. Choose All committees." and "The action items
  cannot be shown for this choice. Choose All committees."

Alerts card: the links Recent | Unread | All choose what is listed; the one you are looking at is in bold.
Recent (shown first) lists every alert you have not read and the alerts you have read in the last 7 days.
Unread lists only the alerts you have not read. All lists every alert that is not removed from your list.
The card shows 10 alerts to a page. The "Alert" column holds the link, with the alert type, committee,
department and the person ("by [Name]") on a smaller line under it; rest the pointer on the name to see
the login ID. Where the person is not known the line ends with "by -". The "Date" column holds the date
of the event (the day of a decision, or of an edit) and, under it, the time. The card says "No alerts."
when there is nothing to list. The header shows "Alerts (n)", the alerts you have not read; it changes
after you open an alert, press "Remove from my list" or click one of the three links. If BMMS cannot read
the number, the header shows "Alerts" without a number. "Remove from my list" in an alert's panel removes
the alert from your list only; if the item is edited later, the alert comes back, unread. If the alerts
cannot be loaded the card says "The alerts could not be loaded. Reload the page to try again." (or "The
server is busy and the alerts could not be loaded. Wait a moment, then reload the page.", or "The alerts are
not available: your account is not active. Sign in again.").

Action Items card: the newest meeting is first. It has a "Due date" column; when the date is before today
and the item is not complied with or confirmed, a red "Overdue" label stands beside it. The links Show All |
Read | Unread narrow the list; the one you are looking at is in bold and stays chosen when you open an item
or go to another page. An item in bold is one you have not opened yet. You see the action items of your
department whose minutes are finalised or confirmed; you no longer see items of another department or
items whose minutes are still open. You can change the action text of an item of your department. If the
action items cannot be loaded the card says "The action items could not be loaded. Reload the page to try
again." (or "The server is busy and the action items could not be loaded. Wait a moment, then reload the
page.", or "The action items are not available: your account is not active. Sign in again.").

To change the action text, open the item: the Action Item Details panel shows Submit and Cancel. Press Submit to
save. The panel closes, the list is read again (the link you chose, Show All, Read or Unread, stays chosen) and
BMMS says "The action text was saved." If the item is not one of your department, BMMS says "You cannot change
this action item: your role can only read it, or it is not an item of your department. Nothing was saved." If the
text could not be saved, the panel stays open with your text and says so on a line above the buttons: "The action
text could not be saved. Nothing was saved. Try again." or "The server is busy and the action text could not be
saved. Nothing was saved. Wait a moment, then try again.", or "The text is too long. Shorten it or attach the
document as a file." Press Submit again. If your account is not active BMMS says "Your account is not active.
Nothing was saved. Sign in again."

The card never lists a confirmed followup. A pending item that the Controller reopened has an orange "Reopened"
label in the Due date column, after "Overdue" when its date has also passed. Under the action text the panel shows
one grey line: "Reopened by [name (login)] on [date and time]: [reason]", "Confirmed by [name (login)] on [date and
time]" or "Confirmed (before history)"; a long reason wraps. If an item was confirmed after the card was read or
after you opened the panel, the panel shows the text to read, the line "This followup is confirmed and can no longer
be changed." and Close only. If you press Submit on such an item, BMMS says "This followup is confirmed and can no
longer be changed. Nothing was saved." inside the panel, which stays open to read with the saved text and the status
line.

The Committee drop-down of other roles narrows their Meetings card (and, for the Controller and the Manager, their
My approvals card); your Alerts and Action Items cards do not follow any choice of a committee.

The Meetings card takes three parts of four of the width of the page, with the Alerts card beside it. On a window
1240 pixels wide or narrower the cards stack one under the other; from 1241 pixels wide they stand side by side.

![Dashboard as the User](images/user-dashboard.png)

![Dashboard as the User, Alerts card and Action Items card with an Overdue item](images/user-dashboard-alerts-action-items-overdue.png)

[[CONFIRM: the other screens are not written yet]]

## Tasks by goal

[[CONFIRM: not written yet]]

## Alerts and mails you receive

Where your new agenda item goes depends on its department, not only on the person you report to:

- If the person you report to is an active Controller, the item goes straight to the Controllers.
- Otherwise, if the department of the item has an active Manager, the item waits for the Managers of that department.
  Every one of them gets an alert and the "has been Created" mail, and any one of them may approve or reject it.
- Otherwise the Admin's System Settings decide ("Department without an active Manager"): either your item is not
  saved (see "Common problems"), or it is saved and sent to the Controller. In that case BMMS says "Successfully
  Saved. Sent to the Controller: the department had no active Manager." The "has been Created" mail adds the same
  line.

You get no alert for an item you enter yourself. You receive the "has been Created" mail for your own item: it is
addressed to you, and the people who must decide on the item (the Managers of the department, or the Controllers when
the item goes straight to them) receive it by blind copy.

How an alert reads: on the Dashboard each alert is a link, for example "Agenda ([no])", with a smaller line under it:
"[alert type] | [committee] | [department] | by [name]". A part with nothing to show is left out: an alert about a
meeting or a committee has no department. The alert types you can meet are Manager Approved, Manager Rejected,
Controller Approved, Controller Rejected, Creation and Updated (the last two are for meetings and committees).

Alerts you receive:

- When the Manager of the department approves or rejects your item, you get an alert of the type "Manager Approved"
  (the item now waits for the Controller) or "Manager Rejected", unread.
- When the Controller approves or rejects your item, the same alert reads "Controller Approved" or "Controller
  Rejected", unread. If the Controller finalises the agenda while your item is still waiting, the Controller rejects
  the item, and you get "Controller Rejected" and a mail for it.
- What you do with "Manager Rejected" or "Controller Rejected": open the alert to read the decision and the comment. If
  the item is still needed, enter a new item or ask the person who rejected it.
- When someone else changes an item you have an alert about (for example the Controller changes an item you entered,
  after the Manager approved it), the alert comes back unread. It does not come back when you save the change
  yourself, or when the saved item is the same as before.
- When a Manager or the Controller enters a new item for your home department, you get an alert about it, even though
  you did not enter it. It reads "Manager Approved" for a Manager's item (a Manager's new item is saved as approved
  by that Manager and waits for the Controller) and "Controller Approved" for an item the Controller entered. You get
  no mail at that time. When the Controller later approves or rejects the Manager's item, you get the alert
  "Controller Approved" or "Controller Rejected" and the mail of that decision, as for your own items.
- When the Controller or the Admin creates or changes a meeting or a committee, you get an alert of the type
  "Creation" or "Updated". Its link reads "Meeting ([committee code]-[meeting no])" or "Committee ([code])". The
  person who saved gets no alert.
- When the Controller saves the minutes of a meeting (Update Minutes, Save minutes), the alerts about the agenda items
  of that meeting leave your Alerts card, also under All. Finalising the agenda does not remove them.

Action items are not alerts. They are listed on the Action Items card, not on the Alerts card. A Followup decision in
the minutes gives an action item to the person who entered the agenda item (to the active Controllers when that
person is not active). When the Controller finalises the minutes of a meeting, the action items of the meeting are
given to every active user except the Admin role. Being given an action item does not decide what you see: the
Action Items card shows what your role and department allow (see "Dashboard" under "Screens").

Mails you receive (an agenda, meeting or committee mail is addressed to the person who acted, and you receive it by
blind copy; a person without a mail address gets the alert and no mail):

- "Agenda ([no]) has been approved by Manager" or "has been rejected by Manager": when you entered the item.
- "Agenda ([no]) has been approved by Controller" or "has been rejected by Controller": when you have an alert about
  the item (you entered it, or it is an item of your home department that a Manager or the Controller entered).
- "Agenda ([no]) has been rejected by Controller on agenda finalized": one for each item that was still waiting when
  the Controller finalised the agenda, when you have an alert about it.
- "Agenda ([no]) has been Updated": when someone else changes an item you have an alert about and a saved field
  changed.
- "Meeting ([no]) has been Created" or "has been Updated", and "Committee ([code]) has been Created" or "has been
  Updated": when the Controller or the Admin saves a meeting or a committee.
- "Your password has been reset to default password": when the Admin resets your password and your account is active.

BMMS sends no mail for minutes, attendance or an action item that is overdue.

What to do: click the link of an alert to read it. For an item, the Agenda Alert panel opens. Only the Controller and
the Manager approve items, so for you the panel is read-only, with the buttons Close and "Remove from my list". For a
meeting or a committee, the panel ":: Meeting Alert" or ":: Committee Alert" shows the details, with the same two
buttons. Opening an alert marks it read. "Remove from my list" takes the alert off your list only; if the item is
changed later, the alert comes back, unread. If the item no longer exists, BMMS says "This item no longer exists."

## Common problems

- "Not saved: the department [department name] has no active Manager. Ask the Admin to nominate a Manager for the
  department.": your item was not saved, because its department has no active Manager and BMMS is set to refuse such
  items. Nothing was sent. Ask the Admin to nominate a Manager for the department, then enter the item again.

[[CONFIRM: the other common problems are not written yet]]

## Quick reference

[[CONFIRM: not written yet]]

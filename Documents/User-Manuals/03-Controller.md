# BMMS Controller Manual

- Audience: Controller role
- Version: filled in at export
- Date: filled in at export

## What you can and cannot do

BMMS follows one rule for the two top roles. The Admin is superior for the technical items:
user accounts, the code masters, Reset Password, Backup Database, SMTP Configuration, System
Settings, Audit Trail and Reset Database. You, the Controller, are superior for the functional
items: the agenda, the meetings, the minutes, the follow-up and the reports. You get all of the
functional rights, and you do not use the technical items. You have no Admin menu, you cannot open
User Master, the code masters, Reset Password, Backup Database or Audit Trail, and you change
only your own password. If you open one of those screens by its address, BMMS shows "Access denied".
The one screen you share with the Admin is the Governance Matrix (Reports menu). It only shows information; it saves
nothing.

The Minutes report shows you every meeting that has minutes, in every status, drafts included.
Each meeting carries its minutes status, in the report and in the list you choose from:

- Draft (not finalised) - the minutes are still being updated. A draft also carries a bordered
  note, "DRAFT - not finalised; this is not the approved text of the minutes.", at the start and at
  the end of the meeting, so nobody takes a draft for the approved text.
- Finalised - you have finalised the minutes.
- Confirmed - the minutes are confirmed.

The status line "Minutes status: [status]" and the draft note stay in Print, Export to Pdf and
Export to Word. In the list on screen (View), the last column is "Minutes status". A meeting
whose agenda is not finalised yet has no minutes and is not listed; if the committee has no such
meeting you see "No meetings with minutes for this committee."

Minutes Extract is different: it shows finalised and confirmed minutes only, as before. Followup
and Followup Summary show no minutes status for you, but they show the followup status of each item:

- The Confirmed Status choice has three options: Both, Confirmed and Pending.
- In the list on screen (View) each item has a "Followup status" column. It shows "Pending" or "Confirmed",
  and under it a line that says who confirmed or reopened the item: "Confirmed by [name] ([login]) on
  [date and time]" (for example 17-Nov-2026 14:05) or "Reopened by [name] ([login]) on [date and time]:
  [reason]". These are the same texts as on the Followup page. A followup that was confirmed before BMMS
  kept this history shows "Confirmed (before history)". The name of a user whose account is no longer active is
  marked, and a user who cannot be found shows as "an unknown user". A Pending item that was never reopened
  shows the word only.
- In Followup Summary the column shows the word only.
- The generated Followup report has a "FOLLOWUP STATUS" block under the action taken of each item: the word in
  bold and, under it, the line. The printed Followup Summary has a "Followup status" column with the word only.
- The rows, their filters and their order are as before; items that tie on every other key are listed by agenda
  number, then by action item.
- The Followup and Followup Summary pages open from the Reports menu. The breadcrumb reads "Reports / Followup" or
  "Reports / Followup Summary", the page title is the same, and the browser tab is named after the menu item. The
  filter is in a box headed "Filter", one row for each choice, with labels that have no colon. The red * marks the
  required fields inside the label: Meeting Date From (for the date range) and Committee Name. Under the rows are the
  buttons View (the main button), Generate and Cancel. They work as before.
- If you are not allowed to see a report you see "You are not allowed to see this report.", and if your session has
  ended "Your session is no longer valid. Please log in again."; no rows are shown, and the same applies to Export.

![Followup report as the Controller, the list with the Followup status column](images/controller-report-followup-status-column.png)

![Followup Summary as the Controller, the list with the Followup status column](images/controller-report-followup-summary-status.png)

![Followup report, an item with the FOLLOWUP STATUS block, confirmed and reopened](images/controller-report-followup-status-block.png)

The Reports menu also has "Followup by Department", after Followup Summary. It is for you only: a
Manager who opens it gets "Access denied". It lists the subjects that have a follow-up item, for one
committee at a time. The breadcrumb reads "Reports / Followup by Department" and the page title is the same. The
filter is in a box headed "Filter", one row for each choice, with labels that have no colon. The red * inside the
labels Committee and Meeting No marks the two choices you must make:

1. Choose the Committee, and the Department (all departments, or one).
2. Choose the meeting: under "Meeting No. Search" pick Particular for one meeting, or Between for a
   range, and choose the meeting number in "Meeting No". You can limit the subjects the same way
   with "Subject No. Search" (All or Between) and "Subject No.".
3. Under "View Format" pick View to see the list on screen, or Print to make the report. Click
   Submit (the main button of the box).
4. With Print, a box headed "Print details" appears under the filter. Click Generate Report in it. The report opens in a
   new window, where you can Print it or use Export to Pdf or Export to Word.

The list and the report show only the meetings of the committee you chose. Each row has the meeting,
the agenda and subject numbers, the department and the agenda short text. In the list on screen (View) the last
column is "Followup status", with the word "Pending" or "Confirmed" and the line of who confirmed or reopened the
item, as in Followup. In the printed report the same word and line stand under the subject. The subject range
you choose is applied when the list is made, and the rows are listed by subject number, then by agenda number.
If you are not allowed to see the report you see "You are not allowed to see this report.", and if your session
has ended "Your session is no longer valid. Please log in again."; no rows are shown.

![Followup by Department, the list with the Followup status column](images/controller-report-followup-by-department-list-status.png)

![Followup by Department, the printed report with the status under the subject](images/controller-report-followup-by-department-print.png)

Export to Pdf cannot print Tamil or Hindi text. If the report holds such text, use Export to Word or
Print instead.

What each task of your role allows is in this table.

In the table, "Can" means you use the screen and may change data on it, "Read only" means you may look but cannot
change anything, and "Cannot" means your role has no access to it.

| Task | You | Note |
|---|---|---|
| Sign in and change your own password | Can | Change Password is in the header. You change only your own password. |
| Dashboard | Can | The meetings with the counts of every item, your alerts and your action items. |
| Agenda Entry | Can | You see every item of the meeting, choose the department of a new item, and you are the only role that can delete an item. |
| Approve or reject agenda items (on the Dashboard) | Can | The items that wait for the Controller: the items a Manager approved and the items sent straight to the Controller. |
| Agenda Finalize | Can | Agenda menu. |
| Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag, Attendance (Master menu) | Can | You share these screens with the Admin. |
| Notice and Send Mail (Reports menu) | Can | Only you use these screens. |
| Update Minutes, Finalize Minutes, Minutes Confirmation (Minutes menu) | Can | Only you use these screens. |
| Followup | Can | You set the Status of a followup, confirm it and reopen it. MD Secretariat only reads the Followup page. |
| Reports (Reports menu) | Can | All the reports. |
| Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master (Master menu) | Cannot | The Admin uses these screens. |
| The Admin menu: Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Reset Database | Cannot | The Admin uses these screens. |
| Governance Matrix | Read only | In the Reports menu. It only shows information. |

## Signing in and your password

### Sign in

Open BMMS in your browser. The sign-in page has one card, "Log in".

1. Type your User ID in "User ID". The User ID is case sensitive: type the capital and small letters exactly as your Admin gave them to you.
2. Type your password in "Password". You cannot copy, cut or paste in this box, so type the password.
3. Press "Log in".

Both boxes take at most 12 characters (the standard setting). You cannot type a space, a full stop or a semicolon in either box.

[Screenshot: Sign-in page, the empty "Log in" card (file user-sign-in-page.png) - supplied by Gashpy Software]

After you sign in, BMMS opens the Dashboard. From the Dashboard on, the header at the top of each screen shows "Name | Role" (your name and your role) and the links "Alerts", "Change Password" and "Logout". Your menu has "Home". Use it to come back to the Dashboard from any screen.

### Your first sign-in

Your Admin gives you your first password. When you sign in with the default password (a new account that the Admin gave the default password, or after the Admin has reset your password), BMMS does not open the Dashboard. It opens the screen ":: Change Password" at once.

1. Type the password you signed in with in "Old Password".
2. Type your new password in "New Password". Follow the password rules below.
3. Type the new password again in "Confirm Password".
4. Press "Submit".
5. A box says "Your password changed successfully". Press OK.
6. The sign-in page opens. Sign in with your new password.

[Screenshot: ":: Change Password" after signing in with the default password, the rules and the "Strength:" line visible (file user-change-password-first.png) - supplied by Gashpy Software]

### Change your password at any time

Click "Change Password" in the header. The screen ":: Change Password" has the same three boxes, "Old Password", "New Password" and "Confirm Password", and the button "Submit". When the change is saved, BMMS says "Successfully Saved". You stay signed in. Use the new password the next time you sign in.

### Password rules

Your new password must follow these rules:

- It has an upper-case letter, a lower-case letter, a number and a special character. The special characters that count are listed below the rules.
- It has at least 7 characters (the standard setting).
- It has at most 12 characters (the standard setting). The box does not let you type more.
- You cannot type a space, a full stop, a comma or a semicolon in the three password boxes.
- You cannot copy, cut or paste in the three password boxes.

The special characters that count are these: `` ~ ` ! @ # $ % ^ & * ( ) _ + { } [ ] : ' > < / ? | ``. Other signs, for example - = \ and ", do not count as the special character.

A list under the three boxes shows the length rule and the letters-and-numbers rule. Under "New Password" a line "Strength:" shows how strong the new password is (Poor, Weak, Good, Strong or Excellent). It is a guide only. The rules above decide whether BMMS accepts the password.

### If you forget your password

Ask your Admin. The Admin resets your password to the default password. Once your Admin has reset it, your password is reset even if the mail fails or no mail is sent. You may get a mail "Your password has been reset to default password", which says "Please change your password after login." The mail may not arrive: it cannot be sent when the mail fails, and none is sent when your account is inactive. The mail does not contain the password. Your Admin tells you the default password in any case. Then sign in with it and change your password as in "Your first sign-in".

### Sign out

Click "Logout" in the header. BMMS ends your session and opens the sign-in page.

### When your session ends

After 10 minutes without a click (the standard setting) BMMS ends your session. At your next click the sign-in page opens, with no message. Work you had not saved is lost. Sign in again.

### When BMMS signs you out because your account was changed

If your Admin changes your role or your departments, or makes your account inactive, BMMS ends your session. At your next click the sign-in page opens with one of these messages:

- "Your access has changed. Please sign in again.": your role or your departments were changed. Sign in again.
- "Your account is inactive. Contact the administrator.": your account was made inactive. Contact your Admin.

Work you had not saved is lost.

[Screenshot: Sign-in page with the message "Your access has changed. Please sign in again." (file user-sign-in-access-changed.png) - supplied by Gashpy Software]

### Messages and what to do

| Message | What to do |
|---|---|
| "Invalid User Id / Password" | The User ID or the password is not right. Both boxes are cleared. Type them again. Remember that the User ID is case sensitive. If you do not know your password, see "If you forget your password". |
| "UserName is required field" | Type your User ID in "User ID". |
| "Password is required field" | Type your password in "Password". |
| "Your account is inactive. Contact the administrator." | Your account is inactive. Contact your Admin. |
| "Your access has changed. Please sign in again." | Sign in again. |
| "Database not connected" | BMMS cannot reach its data. Contact your Admin. |
| "Old Password is required field" | Type your old password in "Old Password". |
| "New Password is required field" | Type your new password in "New Password". |
| "Confirm Password is required field" | Type the new password again in "Confirm Password". |
| "The password should contain combination of UpperCase, LowerCase, Number and Special Character" | Add what is missing. See "Password rules". |
| "Password & Confirm Password must be same" | The two new passwords differ. Both boxes are cleared. Type the new password again in both. |
| "Plese enter correct old password." | The old password is not right. Type it again in "Old Password". |
| "Password length minimum of 6 characters in length" | Use a longer password (at least 7 characters). |

## Screens

### Dashboard

Purpose: the first screen after you sign in. It shows the items that wait for your approval, every meeting with the
state of its agenda items, your alerts, your action items and the Approve and Reject buttons for the items that
wait for you.

Summary cards (at the top of the page, above My approvals): three cards.

- "Items in progress": the items of the scheduled meetings that are not yet approved or rejected. The card carries
  the sentence "Items not yet approved or rejected. For a Manager this includes items waiting for someone else;
  'Waiting for me' is the part waiting for you."
- "Items rejected": the items of the scheduled meetings that have been rejected.
- "Unread alerts": the alerts you have not read, with the line "Your alerts, not filtered".

Under the first two a line says "Scheduled meetings, all committees", or the name of the committee you chose. The
two cards count the meetings in the Scheduled list only, and each equals the total of its column in the Scheduled
list for the same choice. A count that BMMS cannot read shows a dash, never 0 (a screen reader says "count not
available"), with the line "The counts could not be loaded. Reload the page to try again." or "The server is busy
and the counts could not be loaded. Wait a moment, then reload the page."

Fields and buttons, in the My approvals card (above the Meetings and Alerts cards, the full width of the page):

- The title is "My approvals (n)", where n is the number of items that wait for your approval.
- The list holds the items that wait for your approval: the items that a Manager has approved, and the items that
  went straight to the Controllers, of meetings whose agenda is open and whose date has not passed. The newest
  meeting is first; 10 items to a page, with page links under the list.
- The columns are Item (the agenda number as a link, with the short text under it), Committee, Meeting (the meeting
  number and under it its date) and Department.
- The card follows the Committee drop-down of the Meetings card.
- When nothing waits for you it says "Nothing is waiting for your approval."

Fields and buttons, in the Meetings card:

- Committee drop-down: "All committees" first, then the active committees. It narrows both lists, the first two
  summary cards, the My approvals card and the Action Items card. You have no Department drop-down.
- The card title is "Meetings".
- Scheduled: every meeting that has not been held yet, the earliest first, with no limit. A meeting dated
  today is still here until the end of the day.
- Completed (last 10): the ten latest meetings that have been held, the newest first.
- The columns are Meeting (the committee and, under it, "No" and the meeting number), Meeting date (with
  the time), Submit agenda by, Status, Items, Approved, Rejected and In progress, and, in the Scheduled list only,
  Waiting for me. The counts cover every item of the meeting: Items (all of them), Approved (approved by a
  Controller), Rejected (rejected by the Manager or by a Controller) and In progress (still waiting for approval, with
  the Manager or with a Controller). Rest the pointer on the heading to read: "Items not yet approved or rejected.
  For a Manager this includes items waiting for someone else; 'Waiting for me' is the part waiting for you." Waiting
  for me is the number of items of that meeting that wait for your own
  approval now (in a meeting whose agenda is open and whose date has not passed); it is empty where nothing waits
  for you and it is shown in bold. In progress is larger than Waiting for me when items still wait for the Manager,
  and it also counts the items of a meeting whose date has passed.
- The Meetings card takes three parts of four of the width of the page, with the Alerts card beside it. On a window
  1240 pixels wide or narrower the cards stack one under the other and the cells of the lists are tighter. On a
  window narrower than 960 pixels, a list wider than its card scrolls sideways inside the card with the Meeting
  column kept in view. The page itself never scrolls sideways.
- The Status label is coloured: Open for submission (blue), Submission closed (orange), Agenda finalised
  (green), Minutes pending (red), Minutes finalised and Minutes confirmed (grey). The Overall manual
  explains each label.

Steps:

1. To look at one committee, choose it in the Committee drop-down. The lists, the summary cards, My approvals and
   the Action Items card change at once.
   Choose "All committees" to go back.
2. To decide an item that waits for you, click its agenda number in My approvals. The Agenda Alert panel opens. If
   you have an alert about the item, it is marked read and the number in the header "Alerts (n)" goes down (only
   your own alert is marked). Read the item, then press Approve or Reject. Approve and Reject are shown when the
   item waits for your approval, the agenda is open and the meeting date has not passed.
3. After you approve or reject an item in its panel, My approvals, the Waiting for me counts, the Alerts card and
   the counts in the Meetings card are read again, and the item leaves My approvals.

Messages and what to do:

- "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the
  agenda is finalized.": you opened an item that you could have decided, but its meeting date has passed. The
  message is inside the panel, just above the buttons Close and "Remove from my list", and Approve and Reject are
  not shown. Such an item is not listed in My approvals and is not counted in Waiting for me; it still counts in
  In progress until the agenda is finalized.
- You open an item that is still with the Manager (for example from an alert): you can read it, but Approve and
  Reject are not shown. BMMS shows them only for items that the Manager has approved and that wait for you.
- "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again.":
  press Close and open the item again.
- "The item could not be checked, so nothing was changed. Try again.": you pressed Approve or Reject and nothing was
  saved; press the button again.
- "Nothing is waiting for your approval.": nothing waits for you for your choice of committee.
- "The approvals could not be loaded. Reload the page to try again." or "The server is busy and the approvals could
  not be loaded. Wait a moment, then reload the page.": reload the page. "The approvals are not available: your
  account is not active. Sign in again. "The approvals cannot be shown for this choice. Choose All committees.": the
  committee you chose can no longer be used, for example because it is no longer active; choose "All committees".
  The summary cards and the Action Items card say the same in their own words ("The counts cannot be shown for this
  choice. Choose All committees." and "The action items cannot be shown for this choice. Choose All committees.").
- When My approvals cannot be loaded, or cannot be shown for your choice, the title reads "My approvals (-)" with a
  dash in place of the number (a screen reader says "count not available"). The title keeps its number when you
  open or close an alert or an action item.
- "No scheduled meetings." or "No completed meetings.": there is nothing in that list for your choice.
- "The meeting list is not shown for this choice. Choose All committees.": choose "All committees".
- "The meeting list could not be loaded. Reload the page to try again.": reload the page. Your alerts and
  action items are still shown, and the Committee drop-down is hidden until the list loads.
- "The server is busy and the meeting list could not be loaded. Wait a moment, then reload the page."
- "The meeting list is not available: your account is not active. Sign in again."

Alerts card: the links Recent | Unread | All choose what is listed; the one you are looking at is in bold.
Recent (shown first) lists every alert you have not read and the alerts you have read in the last 7 days.
Unread lists only the alerts you have not read. All lists every alert that is not removed from your list.
The card shows 10 alerts to a page. The "Alert" column holds the link, with the alert type, committee,
department and the person ("by [Name]") on a smaller line under it; rest the pointer on the name to see
the login ID. Where the person is not known the line ends with "by -". The "Date" column holds the date
of the event (the day of a decision, or of an edit) and, under it, the time. Once a Controller has approved or
rejected an item, its alert leaves the list of every Controller, yours too. The card says "No alerts." when there is
nothing to list. The header shows "Alerts (n)",
the alerts you have not read; it changes after you press Approve, Reject or "Remove from my list", open an
alert or click one of the three links. If BMMS cannot read the number, the header shows "Alerts" without a
number. "Remove from my list" in an alert's panel removes the alert from your list only; if the item is
edited later, the alert comes back, unread. If the alerts cannot be loaded the card says "The alerts could
not be loaded. Reload the page to try again." (or "The server is busy and the alerts could not be loaded.
Wait a moment, then reload the page.", or "The alerts are not available: your account is not active. Sign
in again.").

Action Items card: the newest meeting is first. It has a "Due date" column; when the date is before today
and the item is not complied with or confirmed, a red "Overdue" label stands beside it. The links Show All |
Read | Unread narrow the list; the one you are looking at is in bold and stays chosen when you open an item
or go to another page. An item in bold is one you have not opened yet. You see every action item that is
not confirmed, whatever the status of its minutes, and you can change the action text of any of them. On
the day this release is installed, each open item shows in bold once, because you have not opened it yet.
If the action items cannot be loaded the card says "The action items could not be loaded. Reload the page
to try again." (or "The server is busy and the action items could not be loaded. Wait a moment, then reload
the page.", or "The action items are not available: your account is not active. Sign in again.").

To change the action text, open the item: the Action Item Details panel shows Submit and Cancel (and no Close).
Press Submit to save. The panel closes, the list is read again (the link you chose, Show All, Read or Unread, and
your Committee choice stay) and BMMS says "The action text was saved." If the text could not be saved, the panel
stays open with your text and says so on a line above the buttons: "The action text could not be saved. Nothing was
saved. Try again." or "The server is busy and the action text could not be saved. Nothing was saved. Wait a
moment, then try again.", or "The text is too long. Shorten it or attach the document as a file." Press Submit
again. If your account is not active BMMS says "Your account is not active. Nothing was saved. Sign in again."

The card never lists a confirmed followup. A pending item that you reopened on the Followup page has an orange
"Reopened" label in the Due date column, after "Overdue" when its date has also passed. Under the action text the
panel shows one grey line: "Reopened by [name (login)] on [date and time]: [reason]", "Confirmed by [name (login)] on
[date and time]" or "Confirmed (before history)", the same words as on the Followup page; a long reason wraps. If
an item was confirmed after the card was read or after you opened the panel, the panel shows the text to read, the
line "This followup is confirmed and can no longer be changed." and Close only. If you press Submit on such an item,
BMMS says "This followup is confirmed and can no longer be changed. Nothing was saved." inside the panel, which stays
open to read with the saved text and the status line. To change a confirmed followup, reopen it on the Followup
page first.

The Committee drop-down narrows the Meetings card, the first two summary cards, My approvals and the Action Items
card. The Alerts card is your own list for every committee; it says "Your own alerts, for every committee. The
filters at the top do not apply." The Unread alerts card follows no drop-down either.

The Agenda Alert panel and the Action Item Details panel fit a narrow window: below about 720 pixels the
labels sit above the fields. On a window 1240 pixels wide or narrower the cards stack one under the other; from
1241 pixels wide the Meetings card and the Alerts card stand side by side.

![Dashboard as the Controller](images/controller-dashboard.png)

![Dashboard as the Controller, the three summary cards and the Committee drop-down](images/controller-dashboard-summary-cards.png)

![Dashboard as the Controller, My approvals card with items waiting and the Waiting for me column](images/controller-dashboard-my-approvals-waiting.png)

![Agenda Alert panel as the Controller, item of a meeting whose date has passed, message above the buttons](images/controller-agenda-alert-panel-date-passed.png)

### Followup

Purpose: to read the follow-up decisions of the meetings, to change the action text of a decision, to mark
decisions as Confirmed and to reopen a confirmed decision. You are the only role that can save on this screen. (MD Secretariat
opens the same screen to read it.)

Open it from the Minutes menu, item Followup. The breadcrumb reads "Minutes / Followup", the page title is
"Followup", and the browser tab is named "Followup" too.

Fields and buttons:

- The filter at the top, in a box headed "Find followups", is one column of rows, in this order:
  Meeting Date From (a from date, "to" and a to date; the * mark stands in this label), Committee Name, Department,
  Meeting No. Search (Particular or Between), Meeting No., and Confirmed Status (Both, Confirmed or Pending).
  The labels have no colon. Under the rows are the buttons View (the main button) and Cancel.
- The list shows, for each decision, the Committee Name, Meeting No, Meeting Date, Agenda No., Subject No. and
  Decision. The column Actual Resolution has a View button that opens the actual resolution to read. The column
  Action Text has an Edit button on a Pending decision and a View button on a confirmed one. The column Status
  shows where the decision stands:
  - A Pending decision has a drop-down with Pending and Confirmed. Pending is chosen when the list appears.
  - A confirmed decision is final. It has no drop-down. The Status column reads "Confirmed" and a line "Confirmed by [name (login)] on [date and time]", with the date as day, month and year and the time as hours and minutes. A decision that was confirmed before BMMS kept this record reads "Confirmed (before history)". A confirmed decision has a Reopen button.
  - A decision that was reopened is Pending again. Under its drop-down a line reads "Reopened by [name (login)] on [date and time]: [reason]", the reason shown as plain text.
- The Submit button under the list confirms the decisions you changed to Confirmed. It is hidden while the list has no Pending decision.

Steps:

1. Choose the filter and press View. The list appears.
2. To change the action text of a Pending decision, press Edit on the row. The panel ":: Edit Action Text" opens.
   Change the text and press Save, or press Cancel to leave it unchanged. After Save the panel closes and BMMS says
   "The action text was saved."
3. To mark decisions as Confirmed, choose Confirmed in the Status drop-down of each of them and press Submit. Submit saves
   only the decisions you changed to Confirmed, in one step: either all of them are saved or none. BMMS says, for
   example, "3 followups were confirmed." or "1 followup was confirmed." If another Controller confirmed some of
   them in the meantime, BMMS leaves those as they are and adds "[m] had already been confirmed." If nothing was
   confirmed now, BMMS says "No followup was confirmed. [m] had already been confirmed." Once confirmed, a decision
   can no longer be changed, except by reopening it.
4. To read a confirmed decision's action text, press View on its row. The panel ":: View Action Text" opens with the
   line "This followup is confirmed and can no longer be changed. Reopen it to change the action text." Press Close.
5. To reopen a confirmed decision, press Reopen on its row. The panel ":: Reopen Followup" opens and names the
   decision (agenda number, subject number and meeting). Type the reason for reopening (it must be filled in, at most
   500 characters) and press Save, or press Cancel. After Save BMMS says "The followup was reopened." and the decision
   is Pending again, with the line that tells who reopened it, when and why. You can then change its action text or
   confirm it again. Each confirming and each reopening is recorded with the person, the date and time.

Messages and what to do:

- "No followup was changed to Confirmed. Nothing was saved.": you pressed Submit but no decision was changed to
  Confirmed; choose Confirmed on at least one row.
- "This followup is confirmed and can no longer be changed. Nothing was saved. Click View to read the list again.":
  somebody confirmed the decision while you had its action text open; your change was not saved; press View.
- "Enter the reason for reopening.": the reason is empty, or holds only blank characters (spaces, tabs, line breaks
  and other invisible spaces); type it and press Save.
- "The reason can be at most 500 characters.": shorten the reason; the panel stays open with your text.
- "Remove the "<" or "&#" from the reason, then save again.": the reason holds a "<" followed by a letter, "!", "/"
  or "?", or the characters "&#"; BMMS does not send it. Remove them and press Save. Only this message is shown.
- "This followup is no longer confirmed. Nothing was saved. Click View to read the list again.": someone else
  reopened the decision first; press View.
- "The followup could not be reopened. Nothing was saved. Try again." or "The server is busy and the followup could
  not be reopened. Nothing was saved. Wait a moment, then try again.": the panel stays open with your reason; press
  Save again.
- "You cannot read the followups: your role has no access to them.": the list is not shown to your account.

- "You cannot change the followups: your role can only read them, or an item on the list no longer exists. Nothing
  was saved. Click View to read the list again.": nothing was saved; press View to read the list again.
- "Your account is not active. Nothing was saved. Sign in again.": sign in again.
- "The action text could not be saved. Nothing was saved. Try again." or "The server is busy and the action text
  could not be saved. Nothing was saved. Wait a moment, then try again.": the panel stays open with your text, and
  the message stands on a line inside the panel; press Save again.
- "The text is too long. Shorten it or attach the document as a file.": shorten the text; the panel stays open.
- "The confirmations could not be saved. Nothing was saved. Try again." or "The server is busy and the
  confirmations could not be saved. Nothing was saved. Wait a moment, then try again.": press Submit again.

![Followup as the Controller, the filter box "Find followups"](images/controller-followup-filter-box.png)

![Followup as the Controller, the list with the Status drop-downs, a confirmed row and Submit](images/controller-followup-list-status.png)

![Followup as the Controller, the panel ":: Edit Action Text"](images/controller-followup-edit-action-text.png)

![Followup as the Controller, the panel ":: View Action Text" of a confirmed followup](images/controller-followup-view-action-text-confirmed.png)

![Followup as the Controller, the panel ":: Reopen Followup"](images/controller-followup-reopen-panel.png)

![Followup as the Controller, a reopened row with its Reopened by line](images/controller-followup-reopened-row.png)

### Governance Matrix

Purpose: shows, as on a date, who can enter and who approves each kind of transaction in each department, who the
Controllers are, and which settings applied. A second view, the Change log, lists the changes made to users,
departments and two settings. The screen only shows information: nothing on it can be changed or saved. Only you and the
Admin can open it. Open it from the Reports menu; the breadcrumb reads "Reports / Governance Matrix".

Fields and buttons: two buttons at the top switch the view, "Matrix" and "Change log". Every time you open the screen
afresh it starts from the defaults below; your choices are kept while you stay on the screen.

In the Matrix view:

- "As on": the date, written dd-MMM-yyyy, for example 25-Nov-2026; click the box to pick a date. The default is today.
  The matrix shows the state at the end of that day.
- "Department": "All departments" (the default) or one department. A department that is not active on that date is
  marked "(inactive)".
- "Transaction": "All transactions" (the default) or one transaction.
- "Show": reads the matrix for your choices.

After Show the screen says "As on [date] (today)" or "As on [date], end of the day", and shows three blocks, with the
buttons "Print", "Export to Excel (CSV)" and "Export to PDF" above them:

- "Settings": the setting "Department without an active Manager" ("Sent to the Controller" or "Refused") and the setting
  "Controller changes the agenda after finalisation" ("Allowed" or "Not allowed"), as they were on the date. Where a
  setting was never changed the block says so, for example "Refused (not set: the default)".
- "Who enters and who approves": one row for each transaction and department; where a rule is not per department the
  department is "All departments". The columns are "Transaction", "Department", "Who enters", "Who approves",
  "Controller(s)" and "Rule note". Managers who approve are listed as "Any one of: [names]", because any one of them
  can decide.
- "Read-only access": the roles that only read, with the people who hold each role and what each can read. Management
  reads "Dashboard (read only), Minutes report, Followup report, Followup Summary report". MD Secretariat reads
  "Dashboard, Followup page (read only)". These roles approve nothing.

How to read the rows:

- People are shown as "Name (login)". A person who is inactive is never shown as able to act. On an earlier date, a
  person who was active then but is inactive now is marked "(inactive now)". The protected system account appears in
  the Admin rows only, marked "(system account)".
- The transactions are: agenda entry by a User, by a Manager and by the Controller; Manager approval or rejection;
  Controller approval or rejection; agenda finalisation; minutes update, finalisation and confirmation; Followup save,
  confirm and reopen; action items (who receives them, and who can open them on the Dashboard); meeting and committee
  create and update; attendance; User Master; Department Master; System Settings.
- The "Rule note" explains the route. For agenda entry by a User it says whether a Manager approves first and then a
  Controller, which Users go straight to the Controller (their Reporting Person is a Controller), which Users cannot
  enter new items (their Reporting Person is inactive), and, where the department has no active Manager, what the
  setting "Department without an active Manager" does. An inactive department says "Department inactive: no new agenda
  items." For the transactions that follow the rules of a page, the note names the roles of that page.

Steps for a date in the past: type the date in "As on" and press Show. Under the heading the screen adds notes:

- "As on [date], end of the day. The rules are those installed now."
- "Deleted users are not shown; see the change log."
- Where BMMS has no record for that date: "Reporting Person not recorded before [date]: the route to the Controller is
  not shown for earlier dates." and "Department status not recorded before [date]: today's status is shown."

In the Change log view you choose:

- "From" and "To": the dates. The default is the last 30 days, ending today.
- "User": "- All -" or one user. A deleted user is marked "(deleted)" and an inactive user "(inactive)".
- "Department": "All departments" or one department.
- "Change type": "All change types" or one of: User added, Role changed, Home department changed, Manager department
  added, Manager department removed, Reporting Person changed, Activated, Deactivated, Deleted, Department activated,
  Department deactivated, Setting changed.
- "Show": lists the changes. The heading reads "Changes from [date] to [date]: [number] changes", and the buttons
  "Print", "Export to Excel (CSV)" and "Export to PDF" appear.

The columns are "Changed on", "Changed by", "Change", "User", "Department or setting", "Old value", "New value" and
"Source". "Source" is "Recorded" for a change saved after the log was started, and "From history" or "From audit
trail" for a change taken from older records when the log was started. A save that changes nothing leaves no row.

Print, Export to Excel (CSV) and Export to PDF work for the view you are in, with the rows you chose. Print uses a
landscape page without the header, the menu, the filters and the buttons. In the Excel (CSV) file a cell that starts
with = + - @ or a tab gets a ' in front, so that Excel does not read it as a formula.

Messages and what to do:

- "History starts on [date]. Choose that date or a later one.": the matrix is not available for dates before the
  history starts; no rows are shown. Choose the date shown or a later one.
- "The As-on date cannot be after today. Choose today or an earlier date.": change the "As on" date.
- "Enter a valid date (dd-MMM-yyyy).": write the "As on" date, for example 25-Nov-2026.
- "Enter valid From and To dates (dd-MMM-yyyy).": write both dates in that form.
- "Choose a From date that is not after the To date, and a To date that is not after today.": change the dates.
- "No rows for the chosen filters." and "No changes for the chosen filters.": nothing matches; change the filters.
- "The governance matrix could not be loaded. Reload the page to try again." and "The change log could not be loaded.
  Reload the page to try again.": reload the screen.
- "Your account is not active. Sign in again.": sign in again.
- "You are not allowed to see this page.": your role cannot open the matrix.
- In "Changed by", "(user no longer exists)" means the person who made the change has been removed.

Notes: for an earlier date the matrix applies the rules installed now, as the notes on the screen say; it shows who
held each role on that date. If you reload the screen after Show, the browser may ask whether to send the form again;
a fresh visit starts from the defaults.

![Governance Matrix as the Controller (Reports menu), the Matrix view for today](images/controller-governance-matrix-today.png)

![Governance Matrix, an earlier date with its notes](images/controller-governance-matrix-earlier-date.png)

![Governance Matrix, the Change log view](images/controller-governance-matrix-change-log.png)

![Governance Matrix, the print preview](images/controller-governance-matrix-print-preview.png)

### Agenda Finalize

Purpose: to close the agenda of a meeting, so that the items you approved go to the minutes. The items that are still
waiting for approval are rejected. Before you press Finalize you can read, in a list, the items that will be rejected.

Open it from the Agenda menu, item Agenda Finalize. The breadcrumb reads "Agenda / Agenda Finalize" and the page title is
"Agenda Finalize". Only the Controller can open this screen; any other role gets "Access denied".

Fields and buttons:

- The box "Meeting" has Committee Name and Meeting No (both required) and the buttons Finalize (the main button) and
  Cancel. Cancel takes you to the Dashboard.
- Meeting No lists only the meetings of the committee whose agenda is still open. A meeting whose agenda is finalized is
  not listed. If the committee has no such meeting, Meeting No shows only "- Select -" and BMMS says "This committee has
  no meeting with its agenda still to finalize."
- When you have chosen a Committee Name and a Meeting No, and the meeting has items that are not yet approved (items
  that still wait for the Manager or for you), a second box headed "Pending Agenda Details" appears under the first.
  These are the items BMMS will reject when you finalize. It is a list you can only read, with the columns S.No., Agenda
  No, Subject Type Name, Short Text and Agenda Status. Click the heading of Agenda No, Subject Type Name, Short Text or
  Agenda Status to sort the list by it. The box is not shown when the meeting has no such items, and it disappears when
  you set Committee Name or Meeting No back to "- Select -" or choose another committee or meeting.
- After a successful Finalize the meeting drops out of the Meeting No list, Meeting No goes back to "- Select -", the
  Pending Agenda Details list disappears and the message stays above the boxes. If this was the last meeting of the
  committee to finalize, only the message shows. If BMMS refuses, the meeting stays chosen.

Steps:

1. Choose Committee Name, then Meeting No. If the meeting has items that are not yet approved, the Pending Agenda
   Details list appears.
2. Read the list. Every item in it will be rejected. To keep an item, it must be approved before you finalize: you
   approve it on the Dashboard (My approvals), where your list holds the items that wait for you. An item that waits
   for the Manager can be approved only by the Manager. Until the Manager acts, you cannot approve or reject it on the
   Dashboard; if it is still waiting when you finalize the agenda, Finalize rejects it with the other pending items.
3. Press Finalize. BMMS asks whether you want to go on (see the texts below). Press OK to go on, or Cancel in the
   question to stay.
4. After OK, BMMS says "Agenda Finalized", or tells you why it cannot.

The question after Finalize. When you have chosen a committee and a meeting, it tells you what is going to happen. The
numbers are counted when you choose the meeting; BMMS decides again when you press OK. The numbers can be out of date:
another window, or a Manager, may change an item after you chose the meeting. The message after OK is what counts.

- When Committee Name or Meeting No is still "- Select -": "Do you want to Finalize this Meeting Agenda?" (BMMS then
  tells you to choose, see the messages below).
- The meeting has items: "Finalize the agenda of [committee], Meeting No [no]?" followed by two sentences. The first is
  "Approved items that go to the minutes: [n]." or, when no item is approved, "No item is approved, so no item goes to the
  minutes." The second is "Items not yet approved that will be rejected, with a mail for each: [n]." or, when there is
  none, "No item will be rejected."
- The meeting has no items: "Finalize the agenda of [committee], Meeting No [no]? This meeting has no agenda items, so it
  will have no minutes."

Items that were already rejected are not counted.

What happens when you press OK:

- The items you approved go to the minutes, where you can update them (Minutes, Update Minutes). After this the items of
  the meeting can no longer be added, changed or deleted.
- Each item that is not yet approved is rejected, one by one. The item keeps its Short Text and Proposed Resolution and
  gets the Controller comment "Agenda rejected by Controller on agenda finalized." BMMS then sends a mail for that item,
  only when its rejection was saved. The mail is sent to you, and by blind copy to the active people who follow the item
  (those who still have an open alert of it); the Admin gets none. The subject is "Agenda ([agenda number]) has been
  rejected by Controller on agenda finalized".
- A meeting with no items is finalized as well. It has no minutes, and Finalize Minutes tells you so.

Messages and what to do:

- "Agenda Finalized": done. The agenda is closed, the approved items are in the minutes and the rejected items have their
  mails.
- "Agenda Finalized (no agenda items).": done; the meeting had no items and has no minutes.
- "Agenda Finalized." followed by one or two notes, in the warning colour: the agenda is finalized, but something about the
  rejections needs a look.
  - " [n] item(s) could not be rejected.": BMMS left that item as it was and sent no mail for it.
  - " [n] rejection mail(s) could not be sent. The error is in the error log.": those items are rejected; only the mail
    was not sent. Tell your Admin; the details are kept in the error log, which your organisation's BMMS support can read.
- "Please Select Committee Name": you pressed Finalize without a committee; choose one.
- "Please Select Meeting No": you pressed Finalize without a meeting; choose one.
- "Agenda already finalized": the agenda of this meeting is not open any more (for example another Controller finalized it
  a moment ago). Nothing was changed. Choose another meeting.
- "This step has already been done for this meeting (status: [status]). Reload the page to see the current state.": [status] is the current state of the
  meeting's agenda (for example Close, which is how BMMS shows a finalized agenda, when the agenda is already finalized). Another window finalized the meeting first. You did not finalize it, but the items shown in Pending Agenda Details may already
  have been rejected by you, each with its mail, before BMMS found this out. Reload the page and check the meeting. The
  message can be followed by the notes above.
- "The meeting or member no longer exists. Reload the page.": the meeting was not finalized by you, but the items shown in
  Pending Agenda Details may already have been rejected, each with its mail. Reload the page and check the meeting. The
  message can be followed by the notes above.
- "This committee has no meeting with its agenda still to finalize.": every meeting of the committee has its agenda
  finalized already. Choose another committee.

![Agenda Finalize as the Controller, a meeting chosen with the Pending Agenda Details list](images/controller-agenda-finalize-confirm.png)

### Update Minutes

Purpose: to record the decision of each item of a meeting, its due date and its short text, before you finalize the
minutes.

Open it from the Minutes menu, item Update Minutes. The breadcrumb reads "Minutes / Update Minutes".

Fields and buttons:

- Committee Name and Meeting No, and the button Update Minutes, which opens the items of the meeting in a card headed
  "Decisions".
- Each row has a Decision drop-down, a Due Date (for a Followup decision only), an Agenda Short Text and an Actual
  Resolution.
- The button Save minutes saves every row of the list at once. There is also a Cancel button.

Steps:

1. Choose Committee Name and Meeting No, and press Update Minutes.
2. Set the Decision (and, for a Followup, the Due Date) of each row, and change the Short Text where you need to.
3. Press Save minutes. BMMS saves all the rows or none of them. On success it shows "Successfully Saved".

A confirmed followup keeps its decision:

- When the followup of an item has been confirmed on the Followup page, the Decision drop-down of that row is greyed
  out and cannot be changed. The words "Followup confirmed" show under it, and the tip "Followup confirmed. Reopen it
  on the Followup page to change the decision." shows when you point at it.
- You can still change the Directions, the Actual Resolution, the Due Date and the Short Text of that row and save
  them. Saving does not change the confirmed followup.
- To change the decision, open the Followup page, press Reopen on that followup, and come back to Update Minutes and
  open the list again. After the Reopen the Decision drop-down of the row can be changed again.

Messages and what to do:

- "Nothing was saved: the followup of agenda [no] is confirmed. Reopen it on the Followup page first, then change the
  decision.": you changed the decision of an item whose followup was confirmed (for example another Controller
  confirmed it after you opened the list). Nothing in the list was saved. Reopen the followup on the Followup page,
  then change the decision and press Save minutes again.
- "Nothing was saved: the followups of agenda [no], [no] are confirmed. Reopen them on the Followup page first, then
  change the decision.": the same, for several items.
- Any other message that stops Save minutes (for example a due date before the meeting date) is followed by "Nothing
  was saved." Even the rows before the one that was refused were not saved. What you typed stays on the screen:
  correct it and press Save minutes again.
- "Your session is no longer valid. Please log in again.": sign in again. The list is not shown.
- "You are not allowed to update the minutes.": your role may not update minutes. The list is not shown.

Notes:

- The Short Text, Directions and Actual Resolution panels of a row save that one item at a time; a refusal there is
  shown as before.
- When Save minutes succeeds, the alerts about the agenda items of the meeting leave the Alerts card of every person
  (see "Alerts and mails you receive").

![Update Minutes as the Controller, a row with the Decision greyed out, "Followup confirmed" under it](images/controller-update-minutes-confirmed-decision.png)

### Finalize Minutes

Purpose: to finalize the minutes of a meeting. Before you press Finalize you can read the items of the meeting in a list.

Open it from the Minutes menu, item Finalize Minutes. The breadcrumb reads "Minutes / Finalize Minutes".

Fields and buttons:

- The box "Meeting" has Committee Name and Meeting No (both required) and the buttons Finalize (the main button) and
  Cancel.
- Meeting No lists only the meetings of the committee whose minutes are not yet finalized and not yet confirmed. A meeting
  that is not ready to be finalized yet (for example its agenda is not finalized) is still listed, and BMMS tells you why
  when you choose it or press Finalize. If the committee has no such meeting, Meeting No shows only "- Select -" and
  BMMS says "This committee has no meeting with minutes still to finalize."
- When you have chosen a Committee Name and a Meeting No, a second box headed "Minutes Items" appears under the first.
  It is a list you can only read, with the columns Agenda No, Subject No, Short Text, Decision and Actual Resolution. The
  rows are in Agenda No order; you cannot sort them. Long texts wrap onto several lines. Actual Resolution is shown as
  plain text, without its formatting.
  - Subject No shows "-" when the item has no subject number.
  - Decision and Actual Resolution show "Not yet recorded" for an item whose minutes were not saved in Update Minutes yet.
  - For an item that was saved with nothing entered, they show "Not recorded".
  - A meeting without items shows "No items in this meeting."
- The list disappears when you set Committee Name or Meeting No back to -Select-, or choose another committee or
  meeting, and when you press Cancel (which takes you to the Dashboard). After a successful Finalize the meeting drops out
  of the Meeting No list, Meeting No goes back to "- Select -", the list disappears and the message stays above the boxes.
  If BMMS refuses, the meeting stays chosen and the list is read again.

Steps:

1. Choose Committee Name, then Meeting No. The Minutes Items list appears.
2. Read the list. If an item shows "Not yet recorded", open Minutes, Update Minutes and save it first.
3. Press Finalize. BMMS asks whether you want to go on (see the texts below). Press OK to go on, or Cancel in the question to stay.
4. After OK, BMMS says "Minutes Finalized", or tells you why it cannot.

The question after Finalize shows the number of items ([n]) and the number not yet saved in Update Minutes ([m]):

- All items are saved: "Do you want to Finalize this Meeting Minutes? Items: [n]."
- Some items are not saved, on an older meeting: "Do you want to Finalize this Meeting Minutes? Items: [n]. Not yet saved
  in Update Minutes: [m]." If you press OK, BMMS finalizes the minutes unless something else stops it.
- Some items are not saved, on a newer meeting: "Items: [n]. Not yet saved in Update Minutes: [m]. These minutes cannot be
  finalized until every item is saved in Update Minutes. Nothing will be finalized." Press OK only if you want BMMS to show
  the reason; nothing is finalized.
- The meeting has no items: "This meeting has no minutes to finalize. Nothing will be finalized."

Finalize is never switched off: the question only tells you what is going to happen.

Messages and what to do:

- When you choose the meeting, BMMS can already show a warning above the boxes, in the warning colour, for a refusal it
  expects:
  - "[m] of the [n] minutes have not been updated yet. Update every item (Minutes, Update Minutes) before finalizing the
    minutes.": save the items that show "Not yet recorded" in Update Minutes, then come back.
  - "This meeting has no minutes to finalize (no agenda item was approved).": the meeting has no items to finalize.
  - "No Minutes For the selected Committee/Meeting": the meeting has no minutes.
  BMMS shows the first two only when the agenda of the meeting is finalized and its attendance is recorded. If one of
  them is missing, BMMS gives no warning in advance, and shows the reason after you press Finalize and OK. The warning
  goes away when you choose another committee or meeting, when you press Cancel and when you press Finalize (its message
  replaces it).
- "Minutes Finalized": done. The meeting is no longer in the Meeting No list and Meeting No shows "- Select -". If this was
  the last meeting of the committee to finalize, only this message shows.
- "This committee has no meeting with minutes still to finalize.": every meeting of the committee has its minutes
  finalized or confirmed already. Choose another committee.

![Finalize Minutes as the Controller, a meeting chosen with the Minutes Items list](images/controller-finalize-minutes-items.png)

![Finalize Minutes, a committee with no meeting to finalize and its message](images/controller-finalize-minutes-no-meeting.png)

### Minutes Confirmation

Purpose: the final step for the minutes of a meeting, with the Confirm button. Before you press Confirm you can read the items of the meeting in a list.

Open it from the Minutes menu, item Minutes Confirmation. The breadcrumb reads "Minutes / Minutes Confirmation".

Fields and buttons: the box "Meeting" has Committee Name and Meeting No (both required) and the buttons Confirm (the main
button) and Cancel. Meeting No lists only the meetings of the committee whose minutes are finalized and not yet
confirmed. If the committee has none, Meeting No shows only "- Select -" and BMMS says "This committee has no meeting with
finalized minutes waiting for confirmation." The box "Minutes Items" appears under it when both are chosen, with the same columns, wording and
behaviour as on Finalize Minutes (Agenda No, Subject No, Short Text, Decision, Actual Resolution; "-", "Not yet
recorded", "Not recorded", "No items in this meeting."; hidden again when you change or clear the choice, or press Cancel).

Steps:

1. Choose Committee Name, then Meeting No. The Minutes Items list appears.
2. Read the list.
3. Press Confirm. BMMS asks whether you want to go on and shows the number of items ([n]). Press OK to go on, or Cancel in the question to stay.
4. BMMS says "Minutes confirmed.", or tells you why it cannot. After "Minutes confirmed." the meeting drops out of the
   Meeting No list, Meeting No shows "- Select -", the Minutes Items list disappears and the message stays; if this was the
   last meeting waiting for confirmation, only the message shows. If BMMS cannot confirm, the meeting stays chosen and the
   list shows it again.

![Minutes Confirmation as the Controller, a meeting chosen with the Minutes Items list](images/controller-minutes-confirmation-items.png)

### Member Master

Purpose: to keep the list of members, the people you tag to committees and to meetings. You add a member, change the
details of a member, or delete a member.

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Member Master. The breadcrumb reads "Master / Member Master".

Fields and buttons:

- The card "Members" shows the list. Add opens an empty form. The columns are S.No., Member Code, Member Name,
  Designation, Email Id and Date of Join. Each row has Edit and Delete. Click a column heading to sort the list. When
  there is no member, the list says "No Members Found".
- The card "Member details" is the form. A star (*) marks a box you must fill in. It has four groups:
  - Personal: Member Code (BMMS fills it in; you cannot change it), Member Name *, Sex * ("- Select -", Male or
    Female), Designation * (the active designations), Date of Birth *, Date of Join * and Email Id *.
  - Address: Address1, Address2, Address3, City, State and Pin Code.
  - Documents: Photo Path and Resume Path. Each is a box to choose a file from your computer.
  - Directorship and status: DIN No, Date of Relieving and Status * (Active or InActive). When you add a member the
    Status is Active and greyed; when you edit a member you can change it.
- You cannot type in the three date boxes (Date of Birth, Date of Join and Date of Relieving). Press the small
  calendar picture beside the box and choose the date. The date is written as dd-MMM-yyyy, for example 25-Nov-2026.
- The form has the buttons Save and Cancel. When you edit a member, the first button reads Update.

Steps:

1. To add a member, press Add, fill in the boxes and press Save.
2. To change a member, press Edit on its row, change the boxes and press Update. If you choose no new file under Photo
   Path or Resume Path, the file saved before stays.
3. To delete a member, press Delete on its row and answer OK to "Are you sure you want to delete this Record?".
4. Cancel closes the form without saving.

After Save, Update or Delete the list is shown again with the message above it.

Messages and what to do:

- "Successfully Saved": the member was saved.
- "Record Not Saved": the member was not saved. Try again.
- "Member name is required field", "Sex is required field", "Designation name is required field", "Date of birth is
  required field", "Date of join is required field" and "Email id is required field": fill in the box that the message
  names. The form stays open.
- "Invalid E-Mail Id": the Email Id is not an address such as user@example.com. Correct it.
- "Date of Birth should not be greater than current date": choose an earlier Date of Birth.
- "Date of Join should not be greater than current date", "Date of Join should be greater than Date of Birth" and
  "Date of Relieving should be greater than Date of Join": choose another date. The form stays open.
- "Record Deleted Successfully": the member was deleted.
- "You cannot delete this record, because it has references.": the member is in use, so it cannot be deleted.

Notes: tag a member to a committee on Committee Member Tag / UnTag, and to a meeting on Meeting - Member Tag / UnTag.

[Screenshot: Member Master, the member form opened with Edit (file controller-member-master-form.png) - supplied by Gashpy Software]

### Committee Master

Purpose: to keep the committees whose meetings BMMS handles. You add a committee, change a committee, or delete a
committee. A meeting can be added for a committee only after members are tagged to it (see "Committee Member Tag /
UnTag").

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Committee Master. The breadcrumb reads "Master / Committee Master".

Fields and buttons:

- The card "Committees" shows the list. Add opens an empty form. The columns are S.No., Committee Code, Committee
  Name, Incorporation Date, Cessation Date and Status. Each row has Edit and Delete. Click a column heading to sort the
  list. When there is no committee, the list says "No such records found".
- The card "Committee details" is the form. A star (*) marks a box you must fill in:
  - Committee Code: BMMS fills it in; you cannot change it.
  - Committee Name *.
  - Is Board *: a tick box.
  - Incorporation Date *: press the small calendar picture and choose the date (dd-MMM-yyyy).
  - Meeting Start No *: digits only, at most 5. BMMS puts 1 in the box when you add a committee. Once the committee
    has a meeting, the box is greyed when you edit the committee.
  - Committee Color Code: a colour written like #FFFFFF. The button "..." opens a colour chooser. You may leave the box
    as it is.
  - Cessation Date: the same calendar picture. It is greyed when you add a committee and open when you edit one.
  - Status *: shows Active or InActive. It is greyed: you cannot change it on this screen.
- The form has the buttons Save and Cancel. When you edit a committee, the first button reads Update.

Steps:

1. To add a committee, press Add, fill in the boxes and press Save.
2. To change a committee, press Edit on its row, change the boxes and press Update.
3. To delete a committee, press Delete on its row and answer OK to "Are you sure you want to delete this Record?".
4. Cancel closes the form without saving.

After Save, Update or Delete the list is shown again with the message above it.

When a committee is saved, BMMS sends a mail "Committee ([Committee Code]) has been Created" for a new committee and
"Committee ([Committee Code]) has been Updated" for a change. The mail lists the Committee Code, Committee Name, Is
Board and Incorporation Date. It goes to you, the person who saved, and by blind copy to every other active user who is not the Admin
role and has a mail address. The alert of it goes to the same other users, also to those without a mail address. An
inactive user gets neither. When no other user has a mail address, no mail is sent at all, not even to you, and the
screen says so in green (see below). An address that is not valid is skipped without a message. The committee is saved in every case; the mail follows the save.

Messages and what to do:

- "Successfully Saved": the committee was saved and its mail was sent (an address that is not valid is skipped
  without a message).
- In green: "The committee was saved. No mail was sent because there were no recipients.": the committee is saved;
  no other user has a mail address, so no mail was sent, also not to you.
- "The committee was saved, but the mail could not be sent. The error is in the error log.": the committee is saved,
  but its mail was not sent. The mail settings are on SMTP Configuration (an Admin screen). The details are kept in the
  error log, which your organisation's BMMS support can read.
- "Committee name is required field", "Incorporation date is required field" and "Meeting starting no is required
  field": fill in the box that the message names. The form stays open.
- "Incorporation Date is required.": choose the Incorporation Date.
- "Duplicate Committee Name not allowed": another committee has this name (capital letters make no difference). Choose
  another name.
- "Meeting starting no must be greater then zero." (the screen's spelling): type 1 or more in Meeting Start No.
- "Record deleted successfully.": the committee was deleted.
- "This is master record. So you cannot delete.": this committee is a master record and cannot be deleted.
- "You cannot delete this record, because it has references.": the committee is in use, so it cannot be deleted.

[Screenshot: Committee Master, the list of the committees (file controller-committee-master-list.png) - supplied by Gashpy Software]

### Committee Member Tag / UnTag

Purpose: to tag members to a committee: who sits on it, as which member type, from which date, and whether sitting fees
apply. You can change a row, or delete it to take the member off the committee.

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Committee Member Tag / UnTag. The page is headed "Committee Member Tagging" and the
breadcrumb reads "Master / Committee Member Tagging".

Fields and buttons:

- The card "Committee members" has the drop-down "Committee Name *" ("- Select -", then the active committees) and Add.
  When you choose a committee, its members are listed at once. The columns are S.No., Committee Name, Member Name,
  Designation, Member Type, Appointment Date, Cessation Date and Is Fee Applicable (Yes or No). Each row has Edit and
  Delete. Click a column heading to sort the list. When the committee has no member, the list says "No such records
  found".
- The card "Committee member details" is the form. A star (*) marks a box you must fill in. When you choose a member, a
  panel at the right shows the details of that member: Member Code, Member Name, Designation, Date of Join and EmailId.
  - Committee Name: the committee you chose; you cannot change it.
  - Member Name *: a drop-down of the members who are not tagged to this committee yet. When you edit a row, the name
    is shown and you cannot change it.
  - Member Type *: the active member types set up for committees (Member Type Master, an Admin screen). When you edit
    a row whose type is not on that list any more, the type is added to the drop-down with " (inactive)" or " (meeting
    type)" after its name.
  - Appointment Date *: press the small calendar picture and choose the date (dd-MMM-yyyy).
  - Cessation Date: the same calendar picture. It is greyed when you add a row and open when you edit one.
  - Applicable Sitting Fees: Yes or No. It is No when you add a row.
  - Applicable Fee: the amount (digits and a point). Choosing Yes opens the box (it shows 0); choosing No greys the box
    and sets it to 0.
- The form has the buttons Save and Cancel. When you edit a row, the first button reads Update.

Steps:

1. Choose the committee in "Committee Name".
2. To add a member, press Add, choose the Member Name and the Member Type, choose the Appointment Date, set the sitting
   fee if one applies, and press Save.
3. To change a row, press Edit on it, change the boxes and press Update.
4. To take a member off the committee, press Delete on the row and answer OK to "Are you sure you want to delete this
   Record?".
5. Cancel closes the form without saving.

Messages and what to do:

- "Please Select Committee Name": you pressed Add before you chose a committee. Choose the committee first.
- "No UnTagged Members Available for this Committee": every member is tagged to this committee already. Add the new
  member on Member Master first.
- "Member name is required field", "Member type is required field" and "Appointment date is required field": fill in
  the box that the message names. The form stays open.
- "Appointment Date should be greater than Committee Incorporation Date": the Appointment Date is before the
  Incorporation Date of the committee. Choose a later date.
- "Successfully Saved": the row was saved. The list is shown again.
- "The member type [member type] cannot be used here: it is inactive or belongs to the other tagging page. Reload the
  page and choose another type.": choose another Member Type.
- "The meeting or member no longer exists. Reload the page.": reload the page.
- "Record Not Saved": the row was not saved. Try again.
- "Record Deleted Successfully": the row was deleted.
- "You cannot delete this record, because it has references.": the row is in use, so it cannot be deleted.

Notes: a meeting can be added for a committee only after members are tagged to it.

[Screenshot: Committee Member Tagging, the list of the members of a committee (file controller-committee-member-tag-list.png) - supplied by Gashpy Software]

### Meeting Master

Purpose: to create the meetings of a committee, and to change or delete a meeting while it is open for change. BMMS
gives each new meeting the next number of its committee. The Dashboard shows a new meeting as "Open for submission".

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Meeting Master. The breadcrumb reads "Master / Meeting Master".

Fields and buttons:

- The card "Meetings" has the drop-down "Committee Name" ("- Select -", then the active committees) and Add. When you
  choose a committee, its meetings are listed. The columns are S.No., Meeting No, Committee Name, Place, Venue, Meeting
  Date, MeetingTime (the time, followed by "Hrs."), Agenda Submission Date, Edit and Delete. Click a column heading to
  sort the list. When the committee has no meeting, the list says "No such records found".
- The card "Meeting details" is the form. A star (*) marks a box you must fill in:
  - Committee Name: the committee you chose; you cannot change it.
  - Meeting No: BMMS fills it in; you cannot change it.
  - Place *.
  - Venue *: a box for several lines.
  - Meeting Date *: press the small calendar picture and choose the date (dd-MMM-yyyy).
  - Meeting Time *: hours and minutes, written 00:00, followed by "Hrs.".
  - Agenda Submission Date *: the same calendar picture.
- The form has the buttons Save and Cancel. When you edit a meeting, the first button reads Update.

Steps:

1. Choose the committee in "Committee Name".
2. To add a meeting, press Add, fill in the boxes and press Save.
3. To change a meeting, press Edit on its row, change the boxes and press Update.
4. To delete a meeting, press Delete on its row and answer OK to "Are you sure you want to delete this Record?".
5. Cancel closes the form without saving.

After Save, Update or Delete the list is shown again with the message above it.

A meeting is open for change for the whole of its Meeting Date and closed from the next day. While it is open you can
Edit and Delete it. After that BMMS refuses both with "The meeting date has passed, so this meeting can no longer be
edited or deleted." The Meeting Time does not matter for this rule. When attendance is recorded for the meeting, the
Meeting Date box is greyed and has no calendar picture; the Venue, the time and the other details can still be changed.
Delete is refused when the meeting is in use (it has members, agenda items or attendance).

When a meeting is saved, BMMS sends a mail "Meeting ([Meeting No]) has been Created" for a new meeting and "Meeting
([Meeting No]) has been Updated" for a change. The mail lists the Meeting No, Committee Name, Place, Venue, Meeting
Date, Meeting Time and Agenda Submission Date. It goes to you, the person who saved, and by blind copy to every other
active user who is not the Admin role and has a mail address. The alert of it goes to the same other users, also to
those without a mail address. An inactive user gets neither. When no other user has a mail address, no mail is sent at
all, not even to you, and the screen says so in green (see below). An address that is not valid is skipped without a
message. The meeting is saved in every case; the mail follows
the save.

Messages and what to do:

- "Successfully Saved": the meeting was saved and its mail was sent (an address that is not valid is skipped
  without a message).
- In green: "The meeting was saved. No mail was sent because there were no recipients.": the meeting is saved; no other
  user has a mail address, so no mail was sent, also not to you.
- "The meeting was saved, but the mail could not be sent. The error is in the error log.": the meeting is saved, but
  its mail was not sent. The mail settings are on SMTP Configuration (an Admin screen). The details are kept in the
  error log, which your organisation's BMMS support can read.
- "Committee Name is required Field": you pressed Add before you chose a committee. Choose the committee first.
- "Member not tagged for this committee.": the committee has no member yet. Tag its members on Committee Member Tag /
  UnTag first.
- "Place is required field", "Venue is required field", "Meeting Date is required field", "Meeting Time is required
  field" and "Agenda Submission Date is required field": fill in the box that the message names. The form stays open.
- "The meeting date should be greater than the previous meeting date for the same committee": choose a later Meeting
  Date.
- "The Meeting Date cannot be before today.": choose today or a later date. When you edit a meeting, only a date you
  changed is checked.
- "The Agenda Submission Date cannot be before today.": choose today or a later date (a changed date only, on an edit).
- "The Agenda Submission Date must be on or before the Meeting Date.": change one of the two dates.
- "Attendance is recorded for this meeting, so its date and committee cannot be changed. Venue, time and the other
  details can still be changed.": BMMS shows it when you open such a meeting with Edit.
- "The meeting date has passed, so this meeting can no longer be edited or deleted.": the meeting is closed for change.
- "Record Deleted Successfully": the meeting was deleted.
- "You cannot delete this record, because it has references.": the meeting has members, agenda items or attendance, so
  it cannot be deleted.
- "The meeting could not be deleted. The error is in the error log.": nothing was deleted. The details are kept in the
  error log, which your organisation's BMMS support can read.
- "The meeting or member no longer exists. Reload the page.": reload the page.

[Screenshot: Meeting Master, the meeting form opened with Edit (file controller-meeting-master-form.png) - supplied by Gashpy Software]

### Meeting - Member Tag / UnTag

Purpose: to tag members to one meeting, with the member type that applies to meetings, and to change or delete those
rows. The members of the committee are tagged on Committee Member Tag / UnTag, not here.

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Meeting - Member Tag / UnTag. The page is headed "Meeting Member Tagging" and the
breadcrumb reads "Master / Meeting Member Tagging".

Fields and buttons:

- The card "Meeting members" has the drop-downs "Committee Name *" and "Meeting No *" and the button Add. Meeting No
  lists the meetings of the committee you chose. When you choose a meeting, its members are listed. The columns are
  S.No., Meeting No, Member Name, Designation, Member Type, Status (Active or InActive), Edit and Delete. Click a column
  heading to sort the list. When the meeting has no member, the list says "No such records found".
- The card "Meeting member details" is the form. A star (*) marks a box you must fill in. When you choose a member, a
  panel at the right shows the details of that member.
  - Committee Name and Meeting No: the ones you chose; you cannot change them.
  - Member Name *: a drop-down of the members who are not tagged to this meeting yet. When you edit a row, the name is
    shown and you cannot change it.
  - Member Type *: the active member types set up for meetings (Member Type Master, an Admin screen). When you edit a
    row whose type is not on that list any more, the type is added with " (inactive)" or " (committee type)" after its
    name.
  - Status: Active or InActive. It is greyed when you add a row and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a row, the first button reads Update.

Steps:

1. Choose the committee in "Committee Name", then the meeting in "Meeting No". The members of the meeting are listed.
2. To add a member, press Add, choose the Member Name and the Member Type, and press Save.
3. To change a row, press Edit on it, change the boxes and press Update.
4. To delete a row, press Delete on it and answer OK to "Are you sure you want to delete this Record?".
5. Cancel closes the form without saving.

Messages and what to do:

- "Committee Name is required field" and "Meeting No is required field": you pressed Add before you chose them. Choose
  the committee and the meeting first.
- "No UnTagged Members Available for this Meeting": every member is tagged to this meeting already.
- "Member Name is required field" and "Member Type is required field": fill in the box that the message names. The form
  stays open.
- "Successfully Saved": the row was saved. The list is shown again.
- "The minutes of this meeting are finalized. Members, attendance and chairman can no longer be changed.": BMMS shows
  it when you choose such a meeting. Add is greyed, and Edit and Delete are greyed on every row. Nothing can be changed.
- "This member's attendance is recorded for the meeting, so they cannot be removed.": the attendance of this member is
  recorded, so you cannot delete the row.
- "The member type [member type] cannot be used here: it is inactive or belongs to the other tagging page. Reload the
  page and choose another type.": choose another Member Type.
- "The meeting or member no longer exists. Reload the page.": reload the page.
- "Record Not Saved": the row was not saved. Try again.
- "Record Deleted Successfully": the row was deleted.
- "You cannot delete this record, because it has references.": the row is in use, so it cannot be deleted.

[Screenshot: Meeting Member Tagging, a committee and a meeting chosen (file controller-meeting-member-tag-list.png) - supplied by Gashpy Software]

### Attendance

Purpose: to record who was present at a meeting and who chaired it. The screen lists the members of the committee and
the members tagged to the meeting.

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Attendance. The screen is headed ":: Attendance" and has no breadcrumb.

Fields and buttons:

- "Committee Name :" and "Meeting No :", both drop-downs with a star (*). Meeting No lists the meetings of the
  committee you chose. When you choose a meeting, the two lists and the buttons appear.
- "Chairman Name :" (*): a drop-down ("-Select-", then the committee members). It is empty until you choose a
  meeting. The chairman saved before is shown.
- "Committee Members :" and "Meeting Members :": two lists with the columns Select, Member Name, Designation Name and
  Member Type Name. Tick Select on the row of each member who was present. The tick in the heading of Select ticks or
  unticks every row of that list. The attendance saved before is shown as ticks.
- The buttons Update and Cancel. Cancel opens the Dashboard.

Steps:

1. Choose the committee and the meeting.
2. Choose the chairman.
3. Tick every member who was present, in both lists. A member you leave unticked is saved as absent.
4. Press Update and answer OK to "Do you want to Update Attendance?".

Attendance is saved only for a meeting that is dated today or earlier. It is also tied to the other stages of the
meeting. BMMS keeps the order: agenda finalized first, then attendance, then minutes. Until the agenda of the meeting
is finalized, the chairman, the ticks and Update are greyed. Once the minutes are finalized, they are greyed again.

Messages and what to do:

- "Attendance Successfully Updated": the attendance and the chairman were saved.
- "Please select Chairman Name": choose the chairman, then press Update again.
- "Attendance cannot be marked for a meeting that has not yet taken place.": the meeting date is still to come. Come
  back on the day of the meeting.
- "The agenda of this meeting is not finalized yet. Finalize the agenda (Agenda, Agenda Finalize) first.": BMMS shows it
  when you choose the meeting. Finalize the agenda, then record the attendance.
- "The minutes of this meeting are finalized. Members, attendance and chairman can no longer be changed.": BMMS shows
  it when you choose the meeting. Nothing can be changed.
- "[name] is not a member of this committee on the meeting date.": the chairman you chose was not on the committee on
  the date of the meeting. Choose another chairman. Nothing was saved.
- "Some members are not on the committee on the meeting date, so their attendance was not saved. Reload the meeting to
  see the current list.": the attendance of those members was not saved. Choose the meeting again and check the lists.
- "Your session is no longer valid. Please log in again.": sign in again.

[Screenshot: Attendance, a meeting chosen with the chairman and the ticked members (file controller-attendance-meeting.png) - supplied by Gashpy Software]

[[CONFIRM: the other screens are not written yet]]

## Tasks by goal

[[CONFIRM: not written yet]]

## Alerts and mails you receive

How an alert reads: on the Dashboard each alert is a link, for example "Agenda ([no])", with a smaller line under it:
"[alert type] | [committee] | [department] | by [name]". A part with nothing to show is left out: an alert about a
meeting or a committee has no department. The alert types you can meet are Manager Approved, Creation and Updated (the
last two are for meetings and committees). You never see Controller Approved or Controller Rejected: once a Controller
has approved or rejected an item, its alert leaves the list of every Controller. The Admin gets no alert and no mail
about agenda items, meetings or committees.

Alerts:

- When a User's new item goes straight to the Controllers (the person the User reports to is an active Controller, or
  the User's department has no active Manager and the Admin's System Settings send such items to the Controller),
  every active Controller gets an alert and the "has been Created" mail. The alert reads "Manager Approved" although no
  Manager approved the item: BMMS uses that type for every item that waits for a Controller. When the reason is that
  the department had no active Manager, the mail says "Sent to the Controller: the department had no active Manager."
- When the department has no active Manager and the System Settings say such items are refused, the User's item is not
  saved and nobody receives an alert or a mail.
- When a Manager of the item's department approves an item, every active Controller gets an unread alert "Manager
  Approved" and the mail "Agenda ([no]) has been approved by Manager". When a Manager rejects an item, the Controllers
  get neither: the alert goes to the person who entered the item, and the mail to that person and the other Managers of
  the department. The Managers of the department who did not decide have their alerts of the item handled, and get no
  later mail of it.
- When you enter a new item, it is saved as approved by you. Everyone whose home department is the item's
  department gets an alert "Controller Approved" about it, except the Admin. You get no alert for it. The "has been Created" mail goes
  to you, and your Reporting Person gets it by blind copy.
- When you edit an item that waits for the Manager and move it to another department, the Managers of the new
  department get an alert of it, and the alerts of the Managers of the old department show "Item moved to another
  department ([dd-MMM-yyyy])" under All, except for a Manager of both departments, whose alert stays live. If you move
  the item back, those alerts become live again.
- When a Manager enters a new item, it is saved as approved by that Manager and waits for you. The "has been Created"
  mail goes to that Manager, and you and the other active Controllers get it by blind copy, with the Manager's
  Reporting Person (each address once). You also get an alert of the item, of the type "Manager Approved". The Users
  whose home department is the item's department get the same alert. The other Managers of the item's department
  (home department or not) get the alert "New item by another Manager" (they cannot approve or reject it; they open
  it read-only).
  When you approve or reject the item, those Managers and the Manager who entered it get the alert of your decision
  and its mail, as for any item. If you move the item to another department, the other Managers of the old department
  are told "Item moved to another department ([dd-MMM-yyyy])" (except a Manager of both departments) and the other
  Managers of the new department get "New item by another Manager".
- When you approve or reject an item, the person who entered it gets the alert of your decision, unread ("Controller
  Approved" or "Controller Rejected"), and so does every other person with a live alert of the item.
- When you finalise the agenda of a meeting (Agenda Finalize), each item that is still waiting is rejected by you. The
  person who entered it and the other people with a live alert of it get the alert "Controller Rejected" and the mail
  "Agenda ([no]) has been rejected by Controller on agenda finalized". The mail is addressed to you.
- When someone changes an item and a saved field changed, the people with a live alert of the item get the alert back
  unread, except the person who saved. They also get the mail "Agenda ([no]) has been Updated", addressed to the
  person who saved. You do not get it for an item whose alert has been decided by a Controller.
- When you save a meeting or a committee (Create or Update), BMMS sends a "has been Created" or "has been Updated"
  mail. It is sent to you, and to the same people who get the alert of that meeting or committee: every active user
  except you and the Admin role. The alert has the type "Creation" or "Updated" and its link reads "Meeting
  ([committee code]-[meeting no])" or "Committee ([code])". You get such an alert when another Controller or the Admin
  saves a meeting or a committee. A person without a mail address still gets the alert, and no mail.
- After you save a meeting or a committee, the screen can say:
  - "Successfully Saved": the item is saved and the mail was sent.
  - "The meeting was saved. No mail was sent because there were no recipients." (for a committee: "The committee was
    saved. No mail was sent because there were no recipients."): the item is saved, in green. No other user had a mail
    address, so no mail was sent at all, not even to you.
  - "The meeting was saved, but the mail could not be sent. The error is in the error log." (for a committee: "The
    committee was saved, but the mail could not be sent. The error is in the error log."): the item is saved. The
    mail was not sent.
- When you save the minutes of a meeting (Update Minutes, Save minutes), the alerts about the agenda items of that
  meeting leave the Alerts card of every person, also under All. Finalising the agenda does not remove them.

Action items are not alerts. They are listed on the Action Items card, not on the Alerts card. When you save a
Followup decision in Update Minutes, the action item is given to the person who entered the agenda item (to the
active Controllers when that person is not active). When you finalise the minutes of a meeting, the action items are
given to every active user except the Admin role. A user who is made active later does not get the action items of
minutes finalised before. Action items already given to an Admin, or to a user who is now inactive, are kept and shown
to nobody. Being given an action item does not decide what you see: you still see every action item that is not
confirmed.

Mails (an agenda, meeting or committee mail is addressed to the person who acted, and the other people receive it by
blind copy; a person without a mail address gets the alert and no mail):

- "Agenda ([no]) has been Created": for a User's item that goes straight to the Controllers, and for a Manager's new
  item (you receive it by blind copy).
- "Agenda ([no]) has been approved by Manager": every active Controller receives it by blind copy.
- "Agenda ([no]) has been approved by Controller" or "has been rejected by Controller": addressed to the Controller
  who decided; the people with a live alert of the item receive it by blind copy.
- "Agenda ([no]) has been rejected by Controller on agenda finalized": one for each item rejected at Agenda Finalize,
  addressed to the Controller who finalised the agenda.
- "Agenda ([no]) has been Updated", "Meeting ([no]) has been Created" or "has been Updated", and "Committee ([code])
  has been Created" or "has been Updated", as described above.
- "Your password has been reset to default password": when the Admin resets your password and your account is active.

BMMS sends no mail for minutes, attendance or an action item that is overdue.

What to do: click the link of an alert to read it. For an item, the Agenda Alert panel opens. Approve and Reject are
shown only for an item that waits for your approval, when the agenda is open and the meeting date has not passed;
then the panel has Close as well. For any other item the panel is read-only, with the buttons Close and "Remove from my
list". For a meeting or a committee, the panel ":: Meeting Alert" or ":: Committee Alert" shows the details, with the
same two buttons. Opening an alert marks it read. "Remove from my list" takes the alert off your list only; if the
item is changed later, the alert comes back, unread. If the item no longer exists, BMMS says "This item no longer
exists."

## Common problems

[[CONFIRM: not written yet]]

## Quick reference

[[CONFIRM: not written yet]]

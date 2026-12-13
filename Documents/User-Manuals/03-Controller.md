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
The committee and meeting screens of the Master menu (Member Master, Committee Master, Committee Member Tag / UnTag,
Meeting Master, Meeting - Member Tag / UnTag and Attendance) are yours only; the Admin does not use them. If no
Controller is available, the Admin creates or reactivates a Controller user. The one screen you share with the Admin is
the Governance Matrix (Reports menu). It only shows information; it saves nothing.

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

Minutes and Minutes Extract list only the items approved by the Controller, meeting by meeting in Subject No order;
the list cannot be sorted by clicking a column heading.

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
- The generated Followup report prints the Actual Resolution of each item (the resolution as recorded in the minutes)
  and has a "FOLLOWUP STATUS" block under the action taken of each item: the word in bold and, under it, the line. The printed Followup Summary has a "Followup status" column with the word only.
- The rows, their filters and their order are as before; items that tie on every other key are listed by agenda
  number, then by action item.
- The Followup and Followup Summary pages open from the Reports menu. The breadcrumb reads "Reports / Followup" or
  "Reports / Followup Summary", the page title is the same, and the browser tab ends with the name of the menu item. The
  filter is in a box headed "Filter", one row for each choice, with labels that have no colon. The red * marks the
  required field inside the label: Committee Name. Under the rows are the buttons View (the main button), Generate and
  Cancel. View and Generate both ask for the committee first: without one you see "Select committee name." and no
  list or report is made. The filter has no meeting dates; choose the meetings with the other rows.
- After View the list stands in a second box, headed "Followups", under the box "Filter". Click a column heading to
  sort the list.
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

With View the list stands in a second box, headed "Followups", under the box "Filter"; click a column heading to sort
it. The list and the report show only the meetings of the committee you chose. Each row has the meeting,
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

Every report, PDF and Word file starts with the same header: the organisation logo at the top left, the organisation
name in bold and the address to its right, and a line under them. Without a logo the name and address stand in the
same place. Followup and Followup Summary repeat the header at the start of each department. The Admin sets the logo and the address in System Settings.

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
| Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag, Attendance (Master menu) | Can | Only you use these screens. |
| Notice and Send Mail (Reports menu) | Can | Only you use these screens. |
| Update Minutes, Finalize Minutes, Minutes Confirmation (Minutes menu) | Can | Only you use these screens. |
| Followup | Can | You set the Status of a followup, confirm it and reopen it. Executive only reads the Followup page. |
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

"User ID" takes at most 12 characters and "Password" at most 64 (the standard settings). You cannot type a space, a full stop or a semicolon in either box.

![Sign-in page, the empty "Log in" card](images/user-sign-in-page.png)

After you sign in, BMMS opens the Dashboard. From the Dashboard on, the header at the top of each screen shows "Name | Role" (your name and your role) and the links "Alerts", "Change Password" and "Logout". Your menu has "Home". Use it to come back to the Dashboard from any screen.

### If you cannot sign in

When the User ID or the password is not right, BMMS says "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." Both boxes are cleared. Type them again.

After 5 failed tries in a row, sign-in to your account is paused for 15 minutes. While it is paused, BMMS shows the same message even when you type the right password. Wait 15 minutes and sign in again, or ask your Admin to reset your password: a reset ends the pause at once. A wrong old password on "Change Password" also counts as a failed try (see "Change your password at any time").

### Your first sign-in

Your Admin gives you your first password. The first time you sign in to a new account, after your password has been reset, and whenever you sign in with the default password, BMMS does not open the Dashboard. It opens the screen "Change Password" at once, with one card, "Change your password", and the line "Choose a new password before you continue. After the change, sign in again with the new password." BMMS does not let you use any other screen before you have chosen a new password.

1. Type the password you signed in with in "Old Password".
2. Type your new password in "New Password". Follow "Password rules" below.
3. Type the new password again in "Confirm Password".
4. Press "Submit".
5. The sign-in page opens with the message "Your password was changed. Sign in with your new password." Sign in with your new password.

!["Change Password" after signing in with the default password, the rules and the "Strength:" line visible](images/user-change-password-first.png)

### Change your password at any time

Click "Change Password" in the header. The screen "Change Password" (card "Change your password") has the same three boxes, "Old Password", "New Password" and "Confirm Password", and the button "Submit". When the change is saved, BMMS says "Your password was changed. Use it the next time you sign in. Any other open session of yours has ended." You stay signed in. If you were also signed in to BMMS in another browser or on another computer, that session ends at its next click and its sign-in page says "Your password was changed or reset. Please sign in again."

Each wrong old password counts as a failed sign-in try. After 5 failed tries in a row, on the sign-in page and here together, sign-in is paused for 15 minutes. While it is paused, BMMS says "Please enter the correct old password." even when the old password is right.

### Password rules

The list under the three boxes shows the rules:

- At least 8 characters (at most 64).
- At least one capital letter, one small letter, one number and one of these signs: `` ~ ` ! @ # $ % ^ & * ( ) _ + { } [ ] : ' > < ? / | ``
- No spaces, full stops, commas or semicolons.
- Not the default password, and not your current password.

The lengths are the standard settings; the box does not let you type more than 64 characters. You cannot type a space, a full stop, a comma or a semicolon in the three password boxes, and you cannot copy, cut or paste in them. Other signs, for example - = \ and ", do not count as the sign.

Under "New Password" a line "Strength:" shows how strong the new password is (Poor, Weak, Good, Strong or Excellent). It is a guide only. The rules above decide whether BMMS accepts the password.

### If you forget your password

Ask your Admin. The Admin resets your password to the default password; a reset also ends a sign-in pause. Once your Admin has reset it, your password is reset even if the mail fails or no mail is sent. You may get a mail "Your password has been reset to default password", which says "Please change your password after login." The mail may not arrive: it cannot be sent when the mail fails, and none is sent when your account is inactive. The mail does not contain the password. Your Admin tells you the default password in any case. Then sign in with it: BMMS asks you to choose a new password, as in "Your first sign-in".

### Sign out

Click "Logout" in the header. BMMS ends your session and opens the sign-in page.

### When your session ends

After 10 minutes without a click (the standard setting) BMMS ends your session. At your next click the sign-in page opens, with no message. Work you had not saved is lost. Sign in again.

### When BMMS signs you out because your account was changed

If your Admin changes your role or your departments, makes your account inactive, or resets your password, BMMS ends your session. It does the same when you change your password in another session. At your next click the sign-in page opens with one of these messages:

- "Your access has changed. Please sign in again.": your role or your departments were changed. Sign in again.
- "Your account is inactive. Contact your Admin.": your account was made inactive. Contact your Admin.
- "Your password was changed or reset. Please sign in again.": your password was reset, or you changed it in another session. Sign in with your current password; after a reset, BMMS then asks you for a new one.

Work you had not saved is lost.

![Sign-in page with the message "Your access has changed. Please sign in again."](images/user-sign-in-access-changed.png)

### Messages and what to do

| Message | What to do |
|---|---|
| "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." | The User ID or the password is not right, or sign-in is paused. Both boxes are cleared. Type them again. Remember that the User ID is case sensitive. After 5 failed tries in a row, wait 15 minutes. If you do not know your password, see "If you forget your password". |
| "UserName is required field" | Type your User ID in "User ID". |
| "Password is required field" | Type your password in "Password". |
| "The sign-in was not completed. Please sign in again." | Sign in again. If the message comes back, contact your Admin. |
| "Your password was changed. Sign in with your new password." | Sign in with the new password you have just chosen. |
| "Your password was changed or reset. Please sign in again." | Sign in with your current password. |
| "Your account is inactive. Contact your Admin." | Your account is inactive. Contact your Admin. |
| "Your access has changed. Please sign in again." | Sign in again. |
| "Database not connected" | BMMS cannot reach its data. Contact your Admin. |
| "Old Password is required field" | Type your old password in "Old Password". |
| "New Password is required field" | Type your new password in "New Password". |
| "Confirm Password is required field" | Type the new password again in "Confirm Password". |
| "The new password must have at least 8 characters." | Use a longer password. See "Password rules". |
| "The new password can have at most 64 characters." | Use a shorter password. |
| "Enter a new password." | Type your new password in "New Password". |
| "The new password cannot contain spaces, full stops, commas or semicolons." | Take out the space, full stop, comma or semicolon. |
| "The new password must contain a capital letter, a small letter, a number and one of these signs: ..." (the signs as in "Password rules") | Add what is missing. See "Password rules". |
| "Password & Confirm Password must be same" | The two new passwords differ. Both boxes are cleared. Type the new password again in both. |
| "The new password and the confirmation are not the same. Type them again." | Type the new password again in "New Password" and "Confirm Password". |
| "The new password cannot be the default password. Choose another one." | Choose another password. |
| "The new password must be different from your current password." | Choose a password you do not use now. |
| "Please enter the correct old password." | The old password is not right, or sign-in is paused. Type it again in "Old Password". Each wrong old password counts as a failed try; after 5 in a row, wait 15 minutes. |
| "Your password was not changed. Please try again." | Nothing was saved. Try again. If the message comes back, contact your Admin. |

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
- Whenever Approve and Reject are not shown, the boxes Short Text, Proposed Resolution and Controller's comment are greyed
  and cannot be changed. Rest the pointer on a box to read why: "This item is not waiting for your approval, so it
  cannot be changed here.", "The agenda is finalized: this item can no longer be changed here.", "The meeting date
  has passed: this item can no longer be changed here." or "Whether you can approve this item could not be read, so
  it cannot be changed here. Reload the page."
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
number. "Remove from my list" in an alert's panel removes the alert from your list only (BMMS says "Removed from
your list."); if the item is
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
If the item was removed in the meantime, BMMS says "This action item no longer exists. Nothing was saved."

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
decisions as Confirmed and to reopen a confirmed decision. You are the only role that can save on this screen. (Executive
opens the same screen to read it.)

Open it from the Minutes menu, item Followup. The breadcrumb reads "Minutes / Followup", the page title is
"Followup", and the browser tab reads "BMMS - Board Minutes and Meeting Software - Followup".

Fields and buttons:

- The filter at the top, in a box headed "Find followups", is one column of rows, in this order:
  Meeting Date From / To * (a from date, the word "to", and a to date), Committee Name, Department,
  Meeting No. Search (Particular or Between), Meeting No., and Confirmed Status (Both, Confirmed or Pending).
  The labels have no colon. Under the rows are the buttons View (the main button) and Cancel.
- The two date boxes take no typing. Press the small calendar picture beside each box and choose the date; the line
  "Pick the dates with the calendar buttons." stands under the boxes.
- The list stands in a second box, headed "Followups", under the filter. It shows, for each decision, the Committee
  Name, Meeting No, Meeting Date, Agenda No., Subject No. and Decision. The column Actual Resolution has a View button that opens the actual resolution to read. The column
  Action Text has an Edit button on a Pending decision and a View button on a confirmed one. The column Status
  shows where the decision stands:
  - A Pending decision has a drop-down with Pending and Confirmed. Pending is chosen when the list appears.
  - A confirmed decision is final. It has no drop-down. The Status column reads "Confirmed" and a line "Confirmed by [name (login)] on [date and time]", with the date as day, month and year and the time as hours and minutes. A decision that was confirmed before BMMS kept this record reads "Confirmed (before history)". A confirmed decision has a Reopen button.
  - A decision that was reopened is Pending again. Under its drop-down a line reads "Reopened by [name (login)] on [date and time]: [reason]", the reason shown as plain text.
- The Submit button stands under the list, inside the box "Followups". It confirms the decisions you changed to Confirmed. It is hidden while the list has no Pending decision.

Steps:

1. Choose the filter and press View. The list appears.
2. To change the action text of a Pending decision, press Edit on the row. The panel "Edit Action Text" opens.
   Change the text and press Save, or press Cancel to leave it unchanged. After Save the panel closes and BMMS says
   "The action text was saved."
3. To mark decisions as Confirmed, choose Confirmed in the Status drop-down of each of them and press Submit. Submit saves
   only the decisions you changed to Confirmed, in one step: either all of them are saved or none. BMMS says, for
   example, "3 followups were confirmed." or "1 followup was confirmed." If another Controller confirmed some of
   them in the meantime, BMMS leaves those as they are and adds "[m] had already been confirmed." If nothing was
   confirmed now, BMMS says "No followup was confirmed. [m] had already been confirmed." Once confirmed, a decision
   can no longer be changed, except by reopening it. The message stands at the top of the page, and BMMS brings it into
   view after Submit, also when you had scrolled down the list.
4. To read a confirmed decision's action text, press View on its row. The panel "View Action Text" opens with the
   line "This followup is confirmed and can no longer be changed. Reopen it to change the action text." Press Close.
5. To reopen a confirmed decision, press Reopen on its row. The panel "Reopen Followup" opens and names the
   decision (agenda number, subject number and meeting). Type the reason for reopening in its box (marked *, it must be
   filled in; the line under the box says "At most 500 characters.") and press Save, or press Cancel. After Save BMMS
   says "The followup was reopened." (BMMS brings the message into view, as after Submit) and the decision is
   Pending again, with the line that tells who reopened it, when and why. You can then change its action text or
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

![Followup as the Controller, the panel "Edit Action Text"](images/controller-followup-edit-action-text.png)

![Followup as the Controller, the panel "View Action Text" of a confirmed followup](images/controller-followup-view-action-text-confirmed.png)

![Followup as the Controller, the panel "Reopen Followup"](images/controller-followup-reopen-panel.png)

![Followup as the Controller, a reopened row with its Reopened by line](images/controller-followup-reopened-row.png)

### Governance Matrix

Purpose: shows, as on a date, who can enter and who approves each kind of transaction in each department, who the
Controllers are, and which settings applied. A second view, the Change log, lists the changes made to users,
departments and three settings. The screen only shows information: nothing on it can be changed or saved. Only you and the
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
  reads "Dashboard (read only), Minutes report, Followup report, Followup Summary report". Executive reads
  "Dashboard, Followup page (read only)". These roles approve nothing. The role names are read as they are today, so
  the matrix shows Executive for earlier dates as well, also for dates when the role was named MD Secretariat.

How to read the rows:

- People are shown as "Name (login)". A person who is inactive is never shown as able to act. On an earlier date, a
  person who was active then but is inactive now is marked "(inactive now)". The protected system account appears in
  the Admin rows only, marked "(system account)".
- The transactions are: agenda entry by a User, by a Manager and by the Controller; Manager approval or rejection;
  Controller approval or rejection; agenda finalisation; minutes update, finalisation and confirmation; Followup save,
  confirm and reopen; action items (who receives them, and who can open them on the Dashboard); "Meeting create and
  update"; "Committee create and update"; "Attendance"; User Master; Department Master; System Settings.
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
A change of the backup folder, made by the Admin, is listed as "Setting changed", with "Backup folder" under
"Department or setting" and the old and new folders as the values. An empty value means that no folder was saved
there: BMMS then used the folder from the site's configuration file, or SQL Server's own default.

Change log rows saved before the role MD Secretariat was renamed Executive keep the old name; they are not changed
afterwards.

Print, Export to Excel (CSV) and Export to PDF work for the view you are in, with the rows you chose. Print uses a
landscape page without the screen's header, the menu, the filters and the buttons; at the top of the printed page stand
the organisation logo, name and address, as on every report. In the Excel (CSV) file a cell that starts
with = + - @ or a tab gets a ' in front, so that Excel does not read it as a formula.

Messages and what to do:

- "History starts on [date]. Choose that date or a later one.": the matrix is not available for dates before the
  history starts; no rows are shown. Choose the date shown or a later one.
- "The As-on date cannot be after today. Choose today or an earlier date.": change the "As on" date.
- "Enter a valid date (dd-MMM-yyyy).": write the "As on" date, for example 25-Nov-2026.
- "Enter valid From and To dates (dd-MMM-yyyy).": write both dates in that form.
- "Choose a From date that is not after the To date, and a To date that is not after today.": change the dates.
- "No rows for the chosen filters." and "No changes for the chosen filters.": nothing matches; change the filters.
- "Tamil or Hindi text cannot be printed correctly in a PDF; use Print.": the rows or the organisation name or
  address hold Tamil or Hindi text, so no PDF is made. Use Print instead.
- "The governance matrix could not be loaded. Reload the page to try again." and "The change log could not be loaded.
  Reload the page to try again.": reload the screen.
- "Your account is not active. Sign in again.": sign in again.
- "You are not allowed to see this page.": your role cannot open the matrix.
- In "Changed by", "(user no longer exists)" means the person who made the change has been removed.

Notes: for an earlier date the matrix applies the rules installed now, as the notes on the screen say; it shows who held
each role on that date. So the rows "Meeting create and update", "Committee create and update" and "Attendance" list the
Controllers only for every date, even for a date when the Admin could still use those screens. If you reload the screen
after Show, the browser may ask whether to send the form again; a fresh visit starts from the defaults.

![Governance Matrix as the Controller (Reports menu), the Matrix view for today (part 1 of 4)](images/controller-governance-matrix-today-1.png)

![Governance Matrix as the Controller (Reports menu), the Matrix view for today (part 2 of 4; columns as in part 1: Transaction, Department, Who enters, Who approves, Controller(s), Rule note)](images/controller-governance-matrix-today-2.png)

![Governance Matrix as the Controller (Reports menu), the Matrix view for today (part 3 of 4; columns as in part 1: Transaction, Department, Who enters, Who approves, Controller(s), Rule note)](images/controller-governance-matrix-today-3.png)

![Governance Matrix as the Controller (Reports menu), the Matrix view for today (part 4 of 4; columns as in part 1: Transaction, Department, Who enters, Who approves, Controller(s), Rule note)](images/controller-governance-matrix-today-4.png)

![Governance Matrix, an earlier date with its notes](images/controller-governance-matrix-earlier-date.png)

![Governance Matrix, the Change log view](images/controller-governance-matrix-change-log.png)

![Governance Matrix, the print preview](images/controller-governance-matrix-print-preview.png)

### Agenda Finalize

Purpose: to close the agenda of a meeting, so that the items you approved go to the minutes. The items that are still
waiting for approval are rejected. Before you press Finalize you can read, in a list, the items that will be rejected.
Finalize is all or nothing: the waiting items are rejected and the agenda is finalized together, or BMMS changes nothing
and tells you why.

Open it from the Agenda menu, item Agenda Finalize. The breadcrumb reads "Agenda / Agenda Finalize" and the page title is
"Agenda Finalize". Only the Controller can open this screen; any other role gets "Access denied".

Fields and buttons:

- The box "Meeting" has Committee Name and Meeting No (both required) and the buttons Finalize (the main button) and
  Cancel. Cancel takes you to the Dashboard.
- Meeting No lists only the meetings of the committee whose agenda is still open. A meeting whose agenda is finalized is
  not listed. A meeting that has no agenda status recorded counts as open, so it is listed and can be finalized. If the
  committee has no such meeting, Meeting No shows only "- Select -" and BMMS says "This committee has no meeting with
  its agenda still to finalize."
- When you have chosen a Committee Name and a Meeting No, and the meeting has items that are not yet approved (items
  that still wait for the Manager or for you), a second box headed "Pending Agenda Details" appears under the first.
  These are the items BMMS will reject when you finalize. It is a list you can only read, with the columns S.No., Agenda
  No, Subject Type Name, Short Text and Agenda Status. Click the heading of Agenda No, Subject Type Name, Short Text or
  Agenda Status to sort the list by it. The box is not shown when the meeting has no such items, and it disappears when
  you set Committee Name or Meeting No back to "- Select -" or choose another committee or meeting.
- After a successful Finalize the meeting drops out of the Meeting No list, Meeting No goes back to "- Select -", the
  Pending Agenda Details list disappears and the message stays above the boxes. If this was the last meeting of the
  committee to finalize, only the message shows. If BMMS refuses, the meeting stays chosen, except when the agenda was
  already finalized or the meeting no longer exists: then the meeting list is read again, Meeting No goes back to
  "- Select -" and the Pending Agenda Details list disappears.

Steps:

1. Choose Committee Name, then Meeting No. If the meeting has items that are not yet approved, the Pending Agenda
   Details list appears.
2. Read the list. Every item in it will be rejected. To keep an item, it must be approved before you finalize: you
   approve it on the Dashboard (My approvals), where your list holds the items that wait for you. An item that waits
   for the Manager can be approved only by the Manager. Until the Manager acts, you cannot approve or reject it on the
   Dashboard; if it is still waiting when you finalize the agenda, Finalize rejects it with the other pending items.
3. Press Finalize. BMMS asks whether you want to go on (see the texts below). Press OK to go on, or Cancel in the
   question to stay.
4. After OK, BMMS says "Agenda Finalized", or tells you why it cannot. When it cannot, nothing was rejected and the
   agenda was not finalized.

The question after Finalize. When you have chosen a committee and a meeting, it tells you what is going to happen. The
numbers are counted when you choose the meeting; BMMS decides again when you press OK. The numbers can be out of date:
another window, or a Manager, may change an item after you chose the meeting. When you press OK, BMMS reads the items
waiting for a decision and the approved items again. If they changed since you chose the meeting, nothing is rejected
and the agenda is not finalized: the list and the question are shown again (see the messages below). The message after
OK is what counts.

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
- Each item that is not yet approved is rejected. The item keeps its Short Text and Proposed Resolution and
  gets the Controller comment "Agenda rejected by Controller on agenda finalized." The rejections and the finalized
  agenda are saved together. Only after that BMMS sends a mail for each rejected item; a mail that cannot be sent
  undoes nothing. The mail is sent to you, and by blind copy to the active people who follow the item
  (those who still have an open alert of it); the Admin gets none. The subject is "Agenda ([agenda number]) has been
  rejected by Controller on agenda finalized".
- A meeting with no items is finalized as well. It has no minutes, and Finalize Minutes tells you so.

Messages and what to do:

- "Agenda Finalized": done. The agenda is closed and the approved items are in the minutes. No item was waiting, so
  none was rejected.
- "Agenda Finalized (no agenda items).": done; the meeting had no items and has no minutes.
- "Agenda Finalized. [n] items not yet approved were rejected." (for one item: "Agenda Finalized. 1 item not yet approved
  was rejected."): done. The agenda is closed, the approved items are in the minutes and the rejected items have their
  mails.
- The same message followed by " The agenda and the rejections are saved. The rejection mail could not be sent for:
  [agenda numbers]. Tell the people concerned, or ask your BMMS Admin to check SMTP Configuration.", in the warning
  colour: the agenda is finalized and the items are rejected; only the mail of the items named was not sent. Tell the
  people who entered those items, or ask your Admin to check SMTP Configuration.
- "The items waiting for a decision changed since you chose the meeting. Nothing was rejected and the agenda was not
  finalized. Check the list, then press Finalize again.": an item was approved, rejected or added after you chose the
  meeting. Nothing was changed. Pending Agenda Details now shows the items as they are; read it and press Finalize again.
- "Nothing was rejected and the agenda was not finalized. Press Finalize again.": BMMS was busy with another change at
  that moment and could not do the Finalize. Nothing was changed. Press Finalize again. If this keeps coming back, tell
  your BMMS Admin.
- "Nothing was rejected and the agenda was not finalized." followed by a reason (for example that your role does not
  allow the change): nothing was changed. Do what the reason says.
- "Nothing was rejected or changed: this agenda was already finalized.": the agenda of this meeting is not open any more
  (for example another Controller, or you in another window, finalized it a moment ago). Nothing was changed by this
  press. Meeting No goes back to "- Select -" and the meeting is no longer in the list. Choose another meeting.
- "Nothing was rejected or changed: this meeting no longer exists.": the meeting was deleted after you chose it. Nothing
  was changed. Meeting No goes back to "- Select -". Choose another meeting.
- "Nothing was finalized. Choose a Committee Name.": you pressed Finalize without a committee; choose one.
- "Nothing was finalized. Choose a Meeting No.": you pressed Finalize without a meeting; choose one.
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
- Each row has a Decision drop-down, a Due Date (for a Followup decision only, with the calendar button beside the
  box and Clear under it), an Agenda Short Text and an Actual Resolution.
- In a narrow window, or with the browser zoomed in, the list scrolls sideways inside the card; the Actual Resolution
  column (Edit) stays at the right edge, so it is always in view.
- The button Save minutes saves every row of the list at once. There is also a Cancel button.

Steps:

1. Choose Committee Name and Meeting No, and press Update Minutes.
2. Set the Decision (and, for a Followup, the Due Date) of each row, and change the Short Text where you need to.
3. Press Save minutes. BMMS saves all the rows or none of them. On success it shows "The minutes of [Committee Name]
   meeting [Meeting No] were saved.".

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
- "Nothing was saved." followed by one line for each row with a problem: before it saves, BMMS checks every row and
  names all the problems at once. A line can be "Agenda [no]: the due date is not a valid date (dd-MMM-yyyy).",
  "Agenda [no]: the due date cannot be before the meeting date ([date])." or "The followup of agenda [no] is confirmed.
  Reopen it on the Followup page first, then change the decision." Nothing in the list was saved. Correct the rows
  named and press Save minutes again.
- Any other message that stops Save minutes is followed by "Nothing was saved." Even the rows before the one that was
  refused were not saved.
- After a message that stops Save minutes, BMMS reads the list again. What you typed stays on a row that can still be
  changed and that nobody else changed since you opened the list. Any other row shows what is saved, and the message
  adds "Reset to the saved state, because someone else changed them or they are now locked: agenda [no], [no]. Your
  changes on these rows were not kept." (for one row: "... changed it or it is now locked: agenda [no]. Your changes on
  this row were not kept."). Type those changes again if they are still needed, and press Save minutes again.
- "The minutes were saved, but the meeting's alerts were not cleared because your session or role changed. Sign in
  again and submit the minutes again to clear them.": the minutes are saved, but the alerts of the meeting's items
  still show on the Dashboards. Your session ended or your role was changed while you worked. Sign in again, open the
  meeting in Update Minutes and press Save minutes once more; then the alerts are cleared.
- "Your session is no longer valid. Please log in again.": sign in again. The list is not shown.
- "You are not allowed to update the minutes.": your role may not update minutes. The list is not shown.

Notes:

- The Short Text, Directions and Actual Resolution panels of a row save that one item at a time; a refusal there is
  shown as before.
- Edit in the Actual Resolution column opens "Edit Actual Resolution". Saving it changes the Actual Resolution of the
  minutes only; the panel says "The Proposed Resolution of this item stays as approved." The Followup report prints
  the Actual Resolution.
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

Messages and what to do:

- "Nothing was confirmed. Attendance has not been entered for this meeting. Enter the attendance (at least one member
  present) and the chairman (Master, Attendance) first.": the meeting has no chairman, or no member is saved as present
  (the attendance can still be changed after the minutes are finalized). The minutes stay finalized. Open Attendance,
  choose the chairman, tick at least one member, press Update, then come back and press Confirm again.
- "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) first.": finalize the
  minutes first.

![Minutes Confirmation as the Controller, a meeting chosen with the Minutes Items list](images/controller-minutes-confirmation-items.png)

### Member Master

Purpose: to keep the list of members, the people you tag to committees and to meetings. You add a member, change the
details of a member, or delete a member.

Who sees it: only you, the Controller.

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
   Path or Resume Path, the file saved before stays. A file you choose replaces the saved one only when BMMS saves the
   member; when the save is refused, the files saved before stay as they were.
3. To delete a member, press Delete on its row and answer OK to "Delete the member [name]? This cannot be undone.".
   Delete is greyed on the row of a member that is in use. Hold the pointer on it to see why, for example
   "In use on 2 committee member rows and 1 meeting chairman row: it cannot be deleted".
4. Cancel closes the form without saving.

After a successful Save or Update, and after Delete, the list is shown again with the message above it. When BMMS refuses a save, nothing is saved and the form stays open with what you typed, under the message: correct what the message names and save again, or press Cancel. If the row no longer exists, the list is shown again instead.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Member [name] was saved." (Add) or "Member [name] was updated." (Edit): the member was saved.
- "The member was saved, but the photo could not be stored. Edit the member, choose the file again and save." (or "the
  resume", or "the photo and the resume"): the member was saved, but the file named was not. Press Edit on the member,
  choose the file again and press Update.
- "Nothing was saved. The chosen file could not be stored on the server. Choose the file again and save. If it happens
  again, tell your Admin.": nothing was saved and the form stays open. Choose the file again and save; if the
  message comes back, tell your Admin.
- When a refused save message ends with "Choose the file again before you save.", you had chosen a photo or a resume:
  the box is empty again after the refusal. Correct what the message names, choose the file again and save.
- "Record Not Saved": the member was not saved. Try again.
- "Member name is required field", "Sex is required field", "Designation name is required field", "Date of birth is
  required field", "Date of join is required field" and "Email id is required field": fill in the box that the message
  names. The form stays open.
- "Invalid E-Mail Id": the Email Id is not an address such as user@example.com. Correct it.
- "Date of Birth should not be greater than current date": choose an earlier Date of Birth.
- "Date of Join should not be greater than current date", "Date of Join should be greater than Date of Birth" and
  "Date of Relieving should be greater than Date of Join": choose another date. The form stays open.
- "Member [name] was deleted.": the member was deleted.
- "You cannot delete this record, because it has references.": nothing was deleted; the row became in use after the list was shown, so BMMS still refused the delete.
- "Nothing was deleted. The member could not be deleted because of an error. Try again. If it happens again,
  tell your Admin.": nothing was deleted. Try again; if the message comes back, tell your Admin. The details are
  recorded for your organisation's BMMS support.

Notes: tag a member to a committee on Committee Member Tag / UnTag, and to a meeting on Meeting - Member Tag / UnTag.

![Member Master, the member form opened with Edit](images/controller-member-master-form.png)

### Committee Master

Purpose: to keep the committees whose meetings BMMS handles. You add a committee, change a committee, or delete a
committee. A meeting can be added for a committee only after members are tagged to it (see "Committee Member Tag /
UnTag").

Who sees it: only you, the Controller.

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
3. To delete a committee, press Delete on its row and answer OK to "Delete the committee [name]? This cannot be undone.".
   Delete is greyed on the row of a committee that is in use. Hold the pointer on it to see why, for example
   "In use on 3 meeting rows and 5 committee member rows: it cannot be deleted".
4. Cancel closes the form without saving.

After a successful Save or Update, and after Delete, the list is shown again with the message above it. When BMMS refuses a save, nothing is saved and the form stays open with what you typed, under the message: correct what the message names and save again, or press Cancel. If the row no longer exists, the list is shown again instead.

When a committee is saved, BMMS sends a mail "Committee ([Committee Code]) has been Created" for a new committee and
"Committee ([Committee Code]) has been Updated" for a change. The mail lists the Committee Code, Committee Name, Is
Board and Incorporation Date. It goes to you, the person who saved, and by blind copy to every other active user who is not the Admin
role and has a mail address. The alert of it goes to the same other users, also to those without a mail address. An
inactive user gets neither. When no other user has a mail address, no mail is sent at all, not even to you, and the
screen says so in green (see below). An address that is not valid is skipped without a message. The committee is saved in every case; the mail follows the save.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Committee [name] was saved." (Add) or "Committee [name] was updated." (Edit): the committee was saved and its
  mail was sent (an address that is not valid is skipped
  without a message).
- In green: "The committee was saved. No mail was sent because there were no recipients.": the committee is saved;
  no other user has a mail address, so no mail was sent, also not to you.
- "The committee was saved, but the mail could not be sent. If it happens again, tell your Admin.": the committee is
  saved, but its mail was not sent. The mail settings are on SMTP Configuration (an Admin screen). If it happens again,
  tell your Admin.
- "Committee name is required field", "Incorporation date is required field" and "Meeting starting no is required
  field": fill in the box that the message names. The form stays open.
- "Incorporation Date is required.": choose the Incorporation Date.
- "Duplicate Committee Name not allowed": another committee has this name (capital letters make no difference). Choose
  another name.
- "Meeting starting no must be greater than zero.": type 1 or more in Meeting Start No.
- "Committee [name] was deleted.": the committee was deleted.
- "This is a master record, so you cannot delete it.": this committee is a master record and cannot be deleted.
- "You cannot delete this record, because it has references.": nothing was deleted; the row became in use after the list was shown, so BMMS still refused the delete.
- "Nothing was deleted. The committee could not be deleted because of an error. Try again. If it happens again,
  tell your Admin.": nothing was deleted. Try again; if the message comes back, tell your Admin. The details are
  recorded for your organisation's BMMS support.

![Committee Master, the list of the committees](images/controller-committee-master-list.png)

[Screenshot: Committee Master, Delete greyed on a committee in use, with its tooltip (file controller-committee-master-in-use.png) - supplied by Gashpy Software]

### Committee Member Tag / UnTag

Purpose: to tag members to a committee: who sits on it, as which member type, from which date, and whether sitting fees
apply. You can change a row, or delete it to take the member off the committee.

Who sees it: only you, the Controller.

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
  - Applicable Sitting Fees: Yes or No. It is No when you add a row.  - Applicable Fee: the amount in whole rupees. Choosing Yes opens the box (it shows 0); choosing No greys the box
    and sets it to 0. When you edit a row, the box is open only if Applicable Sitting Fees is Yes.
- The form has the buttons Save and Cancel. When you edit a row, the first button reads Update.

Steps:

1. Choose the committee in "Committee Name".
2. To add a member, press Add, choose the Member Name and the Member Type, choose the Appointment Date, set the sitting
   fee if one applies, and press Save.
3. To change a row, press Edit on it, change the boxes and press Update.
4. To take a member off the committee, press Delete on the row and answer OK to "Remove [member] from the committee [committee]?".
   Delete is greyed on the row of a member whose attendance is recorded for this committee. Hold the pointer on it to
   see why, for example "In use on 1 attendance row: it cannot be deleted".
5. Cancel closes the form without saving.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Choose a Committee Name, then press Add.": you pressed Add before you chose a committee. Choose the committee first.
- "No UnTagged Members Available for this Committee": every member is tagged to this committee already. Add the new
  member on Member Master first.
- "Member name is required field", "Member type is required field" and "Appointment date is required field": fill in
  the box that the message names. The form stays open.
- "Appointment Date must be on or after the committee's Incorporation Date ([date]). Choose that date or a later
  one.": the Appointment Date is before the Incorporation Date of the committee, shown in the message. Choose that date
  or a later one. When the committee has no Incorporation Date, the message reads "Appointment Date must be on or after
  the committee's Incorporation Date. Choose a later date."
- "Nothing was saved. Applicable Fee must be a whole number of rupees.": you typed an amount with paise (for example
  2500.50). Type whole rupees.
- "Nothing was saved. Applicable Fee must be a number, 0 or more.": the amount is not a number. Correct it. (The box
  does not take a "-", so an amount below 0 cannot be typed.)
- "Committee member [member name] was saved." (Add) or "... was updated." (Edit): the row was saved. The list is shown again.
- When BMMS refuses a save, nothing is saved and the form stays open with what you typed, under the message: correct what the message names and save again, or press Cancel. If the row no longer exists, the list is shown again instead.
- "The member type [member type] cannot be used here: it is inactive or belongs to the other tagging page. Reload the
  page and choose another type.": choose another Member Type.
- "The meeting or member no longer exists. Reload the page.": reload the page.
- "Record Not Saved": the row was not saved. Try again.
- "Committee member [name] was deleted.": the row was deleted.
- "You cannot delete this record, because it has references.": nothing was deleted; the row became in use after the list was shown, so BMMS still refused the delete.
- "Nothing was deleted. The committee member could not be deleted because of an error. Try again. If it happens again,
  tell your Admin.": nothing was deleted. Try again; if the message comes back, tell your Admin. The details are
  recorded for your organisation's BMMS support.

Notes: a meeting can be added for a committee only after members are tagged to it.

![Committee Member Tagging, the list of the members of a committee](images/controller-committee-member-tag-list.png)

### Meeting Master

Purpose: to create the meetings of a committee, and to change or delete a meeting while it is open for change. BMMS
gives each new meeting the next number of its committee. The Dashboard shows a new meeting as "Open for submission".

Who sees it: only you, the Controller.

Open it from the Master menu, item Meeting Master. The breadcrumb reads "Master / Meeting Master".

Fields and buttons:

- The card "Meetings" has the drop-down "Committee Name" ("- Select -", then the active committees) and Add. When you
  choose a committee, its meetings are listed. The columns are S.No., Meeting No, Committee Name, Place, Venue, Meeting
  Date, Meeting Time (the time, followed by "Hrs."), Agenda Submission Date, Edit and Delete. Click a column heading to
  sort the list. When the committee has no meeting, the list says "No such records found".
- The card "Meeting details" is the form. A star (*) marks a box you must fill in:
  - Committee Name: the committee you chose; you cannot change it.
  - Meeting No: BMMS fills it in; you cannot change it.
  - Place *: at most 50 characters; the box takes no more.
  - Venue *: a box for several lines, at most 250 characters; the box takes no more. Each line break counts as 2
    characters.
  - Meeting Date *: press the small calendar picture and choose the date (dd-MMM-yyyy).
  - Meeting Time *: hours and minutes, written 00:00, followed by "Hrs.".
  - Agenda Submission Date *: the same calendar picture.
- The form has the buttons Save and Cancel. When you edit a meeting, the first button reads Update.

Steps:

1. Choose the committee in "Committee Name".
2. To add a meeting, press Add, fill in the boxes and press Save.
3. To change a meeting, press Edit on its row, change the boxes and press Update.
4. To delete a meeting, press Delete on its row and answer OK to "Delete meeting [meeting no] of [committee]? This cannot be undone.".
   Delete is greyed on the row of a meeting that cannot be deleted. Hold the pointer on it to see why:
   "Past meeting: it cannot be deleted", or the rows that use it, for example "In use on 4 meeting member rows
   and 2 agenda item rows: it cannot be deleted".
5. Cancel closes the form without saving.

After a successful Save or Update, and after Delete, the list is shown again with the message above it. When BMMS refuses a save, nothing is saved and the form stays open with what you typed, under the message: correct what the message names and save again, or press Cancel. If the row no longer exists, the list is shown again instead.

A meeting is open for change for the whole of its Meeting Date and closed from the next day. While it is open you can
Edit and Delete it. After that Delete is greyed on its row ("Past meeting: it cannot be deleted"), and Edit is refused
with "The meeting date has passed, so this meeting can no longer be edited or deleted." The Meeting Time does not
matter for this rule. When attendance is recorded for the meeting, the
Meeting Date box is greyed and has no calendar picture; the Venue, the time and the other details can still be changed.
Delete is also greyed when the meeting is in use (it has members, agenda items or attendance).

When a meeting is saved, BMMS sends a mail "Meeting ([Meeting No]) has been Created" for a new meeting and "Meeting
([Meeting No]) has been Updated" for a change. The mail lists the Meeting No, Committee Name, Place, Venue, Meeting
Date, Meeting Time and Agenda Submission Date. It goes to you, the person who saved, and by blind copy to every other
active user who is not the Admin role and has a mail address. The alert of it goes to the same other users, also to
those without a mail address. An inactive user gets neither. When no other user has a mail address, no mail is sent at
all, not even to you, and the screen says so in green (see below). An address that is not valid is skipped without a
message. The meeting is saved in every case; the mail follows
the save.

Messages and what to do:

- "Meeting [Meeting No] was saved." (Add) or "Meeting [Meeting No] was updated." (Edit): the meeting was saved and its
  mail was sent (an address that is not valid is skipped
  without a message).
- In green: "The meeting was saved. No mail was sent because there were no recipients.": the meeting is saved; no other
  user has a mail address, so no mail was sent, also not to you.
- "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin.": the meeting is
  saved, but its mail was not sent. The mail settings are on SMTP Configuration (an Admin screen). If it happens
  again, tell your Admin.
- "Choose a Committee Name, then press Add.": you pressed Add before you chose a committee. Choose the committee first.
- "Nothing was saved. Choose a Committee Name.": you pressed Save without a committee. Choose the committee.
- "Member not tagged for this committee.": the committee has no member yet. Tag its members on Committee Member Tag /
  UnTag first.
- "Place is required field", "Venue is required field", "Meeting Date is required field", "Meeting Time is required
  field" and "Agenda Submission Date is required field": fill in the box that the message names. The form stays open.
- "Place can have at most 50 characters; it has [n]. Shorten it and save again." and "Venue can have at most 250
  characters; it has [n]. Shorten it and save again.": the box is too long, for example a meeting saved before this
  limit. Shorten the text in the box the message names and press Save or Update again. When the Venue has line breaks,
  the message adds "(each line break counts as 2)" after the number.
- "The meeting date should be greater than the previous meeting date for the same committee": choose a later Meeting
  Date.
- "The Meeting Date cannot be before today.": choose today or a later date. When you edit a meeting, only a date you
  changed is checked.
- "The Agenda Submission Date cannot be before today.": choose today or a later date (a changed date only, on an edit).
- "The Agenda Submission Date must be on or before the Meeting Date.": change one of the two dates.
- "Attendance is recorded for this meeting, so its date and committee cannot be changed. Venue, time and the other
  details can still be changed.": BMMS shows it when you open such a meeting with Edit.
- "The meeting date has passed, so this meeting can no longer be edited or deleted.": the meeting is closed for change.
- "Meeting [Meeting No] was deleted.": the meeting was deleted.
- "You cannot delete this record, because it has references.": nothing was deleted; the row became in use after the list was shown, so BMMS still refused the delete.
- "Nothing was deleted. The meeting could not be deleted because of an error. Try again. If it happens again, tell
  your Admin.": nothing was deleted. Try again; if the message comes back, tell your Admin.
- "The meeting or member no longer exists. Reload the page.": reload the page.

![Meeting Master, the meeting form opened with Edit](images/controller-meeting-master-form.png)

### Meeting - Member Tag / UnTag

Purpose: to tag members to one meeting, with the member type that applies to meetings, and to change or delete those
rows. The members of the committee are tagged on Committee Member Tag / UnTag, not here.

Who sees it: only you, the Controller.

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
  - Member Name *: a drop-down that offers only members who can be invited to the meeting: not a member of the meeting's
    committee, not tagged to the meeting yet, and not a Chairman, Director or Managing Director. When you edit a row, the
    name is shown and you cannot change it.
  - Member Type *: the active member types set up for meetings (Member Type Master, an Admin screen). When you edit a
    row whose type is not on that list any more, the type is added with " (inactive)" or " (committee type)" after its
    name.
  - Status: Active or InActive. It is greyed when you add a row and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a row, the first button reads Update.

Steps:

1. Choose the committee in "Committee Name", then the meeting in "Meeting No". The members of the meeting are listed.
2. To add a member, press Add, choose the Member Name and the Member Type, and press Save.
3. To change a row, press Edit on it, change the boxes and press Update.
4. To delete a row, press Delete on it and answer OK to "Remove [member] from meeting [meeting no]?". Delete is greyed on
   the row of a member whose attendance is recorded. Hold the pointer on it to see why, for example
   "In use on 1 attendance row: it cannot be deleted". When the minutes of the meeting are finalized, Delete is greyed on
   every row and the pointer shows the minutes message instead; that comes first.
5. Cancel closes the form without saving.

Messages and what to do:

- "Choose a Committee Name." and "Choose a Meeting No.": you pressed Add before you chose them. Choose the committee and
  the meeting first.
- "No UnTagged Members Available for this Meeting": no member is left to invite. The committee's own members, the members
  already tagged and every Chairman, Director or Managing Director are never offered. Add the person on Member Master
  with a designation other than Chairman, Director or Managing Director, then press Add again.
- "Member Name is required field" and "Member Type is required field": fill in the box that the message names. The form
  stays open.
- "Meeting member [member name] was saved." (Add) or "... was updated." (Edit): the row was saved. The list is shown again.
- When BMMS refuses a save, nothing is saved and the form stays open with what you typed, under the message: correct what the message names and save again, or press Cancel. If the row no longer exists, the list is shown again instead.
- "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed.": BMMS shows
  it when you choose such a meeting. Add is greyed, and Edit and Delete are greyed on every row. Nothing can be changed.
- "This member's attendance is recorded for the meeting, so they cannot be removed.": the attendance of this member was
  recorded after the list was shown. Nothing was deleted.
- "The member type [member type] cannot be used here: it is inactive or belongs to the other tagging page. Reload the
  page and choose another type.": choose another Member Type.
- "The meeting or member no longer exists. Reload the page.": reload the page.
- "Record Not Saved": the row was not saved. Try again.
- "Meeting member [name] was deleted.": the row was deleted.
- "You cannot delete this record, because it has references.": nothing was deleted; the row became in use after the list was shown, so BMMS still refused the delete.

![Meeting Member Tagging, a committee and a meeting chosen](images/controller-meeting-member-tag-list.png)

### Attendance

Purpose: to record who was present at a meeting and who chaired it. The screen lists the members of the committee and
the members tagged to the meeting.

Who sees it: only you, the Controller.

Open it from the Master menu, item Attendance. The screen is headed "Attendance", with "Master / Attendance" above the
heading.

Fields and buttons:

- In the card "Meeting": "Committee Name" and "Meeting No", both drop-downs with a star (*). Meeting No lists the meetings of the
  committee you chose. When you choose a meeting, the two lists and the buttons appear.
- "Meeting Date": the date of the meeting you chose, for example 17-Nov-2026, shown only (or "Not set" if the meeting
  has no date). It is empty until you choose a meeting, and it clears when you choose another committee or "- Select -"
  in Meeting No. It stays as it is after Update, whether the attendance was saved or not.
- "Chairman Name" (*): a drop-down ("-Select-", then the committee members). It is empty until you choose a
  meeting. The chairman saved before is shown.
- The cards "Committee Members" and "Meeting Members": two lists with the columns Select, Member Name, Designation Name and
  Member Type Name. Tick Select on the row of each member who was present. The tick in the heading of Select ticks or
  unticks every row of that list. The attendance saved before is shown as ticks. When a list has nobody, the card says
  so: "This committee has no members on the meeting date." or "No members are tagged to this meeting."
- The buttons Update and Cancel, below both cards. Update saves both lists and the chairman. Cancel opens the Dashboard.

Steps:

1. Choose the committee and the meeting.
2. Choose the chairman.
3. Tick every member who was present, in both lists. A member you leave unticked is saved as absent.
4. Press Update and answer OK to "Do you want to Update Attendance?".

Attendance is saved only for a meeting that is dated today or earlier. It is also tied to the other stages of the
meeting. BMMS keeps the order: agenda finalized first, then attendance, then minutes. Until the agenda of the meeting
is finalized, the chairman, the ticks and Update are greyed. You can still change the attendance and the chairman
after the minutes are finalized, until the minutes are confirmed; once they are confirmed, the chairman, the ticks and
Update are greyed again. (The members tagged to the meeting can no longer be changed once the minutes are finalized.)
Until the minutes are confirmed, the Minutes and Sitting Fees prints of the meeting can therefore differ from an
earlier print, because the attendance and the chairman can still change.

The sitting fee of a member is stored with the attendance:

- A member saved as present for the first time gets the Applicable Fee of the member's tagging to the committee as it
  is at that moment, and only when Applicable Sitting Fees is Yes there; otherwise the fee is 0.
- A member who is already saved as present keeps the stored fee when you press Update again, even if the Applicable
  Fee was changed in the meantime.
- A member saved as absent has no fee.
- To take a changed Applicable Fee for a member who is already present: untick the member and press Update, then tick
  the member and press Update again. This works until the minutes are confirmed.

Messages and what to do:

- "The attendance of [Committee Name] meeting [Meeting No] was updated.": the attendance and the chairman were saved
  (green).
- "Please select Chairman Name": choose the chairman, then press Update again.
- "Attendance cannot be marked for a meeting that has not yet taken place.": the meeting date is still to come. Come
  back on the day of the meeting.
- "The agenda of this meeting is not finalized yet. Finalize the agenda (Agenda, Agenda Finalize) first.": BMMS shows it
  when you choose the meeting. Finalize the agenda, then record the attendance.
- "The minutes of this meeting are confirmed. Attendance and chairman can no longer be changed.": BMMS shows it
  when you choose a meeting whose minutes are confirmed. The chairman, the ticks and Update are greyed. Nothing can be
  changed. If the minutes were confirmed after you chose the meeting, Update answers with the same message followed by
  "Nothing was saved."
- "[name] is not a member of this committee on the meeting date.": the chairman you chose was not on the committee on
  the date of the meeting. Choose another chairman. Nothing was saved.
- "Some members are not on the committee on the meeting date, so their attendance was not saved. Reload the meeting to
  see the current list.": the attendance of those members was not saved. Choose the meeting again and check the lists.
- "Your session is no longer valid. Please log in again.": sign in again.

![Attendance, a meeting chosen with the chairman and the ticked members](images/controller-attendance-meeting.png)

### Agenda Entry

Purpose: you enter agenda items for a meeting of a committee, in any department, and you change or delete the items of
every user. You are the only role that deletes items.

Who sees it: the User, the Manager and the Controller. Open it from the Agenda menu, item Agenda Entry. The page is
headed "Agenda Entry" and its breadcrumb reads "Agenda / Agenda Entry".

Fields and buttons, in the list screen:

- Committee Name: "- Select -" first, then the committees. Choose the committee first.
- Meeting No: it fills when you choose a committee. It lists the meetings of the committee whose minutes are still open,
  also a meeting whose date has passed. It has no "- Select -": when you choose a committee, its first meeting is chosen
  and the list under it shows every item of that meeting. Choose another meeting to see its items.
- Add: starts a new item.
- The card "Agenda items in this meeting" shows every item of the meeting, from every department. The columns are S.No.,
  Meeting No, Agenda No, Subject No, Department Name, Subject Type Name, Entered by, Short Text and Agenda Status, and at
  the end of each row the pencil icon (Edit) and the Delete icon. Click the heading of Agenda No, Subject No, Department
  Name, Subject Type Name, Entered by, Short Text or Agenda Status to sort the list by that column. The words in Agenda
  Status are explained in the Overall manual. An item without a subject number shows Subject No empty. When nothing is
  listed the card says "No such records found".

Fields and buttons, in the form (after Add, or after Edit):

- Committee Name, Meeting No and Meeting Date: your choice, shown in boxes you cannot change.
- Agenda No: "Assigned on Save" for a new item. When you open an item with Edit, it shows the number of the item.
- Subject No: you can type the subject number of a new item. When you open an item with Edit, the box is open only when
  the item already has a subject number and its Agenda Status is not "Controller Approved". In every other case the box
  is greyed and BMMS keeps the number saved. When you leave an open box empty and press Update, BMMS keeps the number
  saved. An older item saved with the subject number 0 shows the box empty; the box is open as for any item with a
  number, and a number you type is saved.
- Department *: the drop-down of the departments, "- Select -" first, then every active department. When you open an
  item with Edit, the department of the item is chosen.
- Subject Type: choose it from the drop-down, "- Select -" first. It is required.
- Short Text: type it in the box. It is required. The hint under it reads "Shown in the agenda list and on the
  Dashboard. Plain text only."
- Agenda Type: Entry or Upload. Entry is chosen when the form opens. With Entry you write the Agenda Text in the text
  editor. With Upload the editor is replaced by the box "Agenda text file": choose a PDF there (the note beside it
  reads "Note : Attach pdf files only."). As soon as you choose the file BMMS attaches it, and the link View opens it in
  a new window. When you open an item that was saved with Upload, the link View opens the PDF saved with it, and the box
  "Agenda text file" lets you attach another PDF.
- Proposed Resolution: write it in the text editor.
- Files to be attached: each PDF already attached is listed as "Keep [file name]" with a tick, and its name opens the
  file. Remove the tick to leave a file out when you save. To attach another PDF, choose it under "Choose a PDF to
  attach" (the note reads "Note : Attach pdf files only."; the hint reads "Large text: attach the document as a file
  instead of pasting it. Limit 4 MB per upload, the text of this form included."). As soon as you choose the file BMMS
  attaches it; there is no button to press.
- Controller's comment: the box where you write your comment on the item. When a comment was saved, its caption reads
  "Controller's comment: [name], [dd-MMM-yyyy HH:mm]". A new item has this box only.
- Manager's comment: when you open an item with Edit, the comment of the Manager is shown for you to read. You cannot
  change it. When a comment was saved, its caption reads "Manager's comment: [name], [dd-MMM-yyyy HH:mm]".
- Save (a new item) or Update (an item opened with Edit), and Cancel. Cancel closes the form and saves nothing.

Steps, to add a new item:

1. Choose the Committee Name. Its first meeting is chosen; choose another Meeting No if you need it.
2. Press Add. The form opens with the committee, the meeting and the meeting date filled in, and Agenda No "Assigned on
   Save".
3. Choose the Department and the Subject Type, and type the Short Text. Type the Subject No if you want to.
4. Write the Agenda Text and the Proposed Resolution, or choose Upload and attach the agenda text as a PDF. Attach more
   PDF files under "Files to be attached" if you need them. Write your comment in "Controller's comment" if you want to.
5. Press Save. The list screen opens again with a message, and the item is in the list. A new item you enter is saved as
   approved by you: its Agenda Status shows "Controller Approved".

Steps, to change an item:

1. Choose the Committee Name and the Meeting No. The list shows every item of the meeting.
2. Click the pencil icon (Edit) in the row of the item. The form opens with the item, and the button reads Update. You
   can open an item in any Agenda Status, also after a Manager or you approved or rejected it.
3. Change what you need and press Update.

Steps, to move an item to another department:

1. Click the pencil icon (Edit) in the row of the item.
2. Choose the other department in Department.
3. Press Update.

Who is told about the move, by alert and by mail, is in "Alerts and mails you receive".

Steps, to delete an item:

1. Click the Delete icon in the row of the item.
2. Answer OK to "Are you sure you want to delete this Record?". The list is read again with the message "Agenda item
   [Agenda No] was deleted.".

What the dates and the finalised agenda mean for you:

- You cannot add an item after the meeting date. You cannot open, update or delete an item of a meeting whose date has
  passed.
- After you finalise the agenda (Agenda Finalize) you can still add, change and delete items, until the minutes of the
  meeting are finalised, while the Admin's setting "Controller can add, edit and delete agenda items after the agenda is
  finalized" is ticked on System Settings (the standard setting: ticked). When the box is not ticked, BMMS refuses with
  the message below. Once the minutes are finalised, nobody can change the agenda.

Messages and what to do:

- "Choose a Committee Name, then press Add.": you pressed Add before you chose a committee. Choose the committee, then the meeting.
- "No new meeting available for this Committee": the committee has no meeting you can add an item to. Choose another
  committee.
- "The meeting date has passed, so agenda items can no longer be added to this meeting.": you cannot add an item after
  the meeting date.
- "The meeting date has passed, so agenda items can no longer be edited or deleted.": you cannot open, update or delete
  an item of a meeting whose date has passed.
- "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted. Controller
  changes after finalization are switched off in System Settings.": the Admin has switched off the setting named above
  (System Settings is an Admin screen). Nothing was changed.
- "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed.": the minutes of
  the meeting are finalised, so its agenda is closed. Nothing was changed.
- "The meeting or member no longer exists. Reload the page.": the meeting is no longer there. Reload the page and
  choose again.
- "Your session is no longer valid. Please log in again.": sign in again.
- "Department name is required field.": choose the Department.
- "Subject Type is required field": choose the Subject Type.
- "Short Text is required field": type the Short Text.
- "The text is too long. Shorten it or attach the document as a file.": shorten the text, or attach the document as a PDF
  file.
- "An attached file name is not valid. Remove the file and attach it again.": nothing was saved and the form is closed. For a new item press Add and enter it again; for an item you were changing, open it again with Edit. Attach the file again and press Save or Update.
- "Only PDF files can be attached.": the file you chose under "Choose a PDF to attach" is not a PDF. Choose a PDF.
- "Only a PDF file can be uploaded as agenda text.": the file you chose in "Agenda text file" is not a PDF. Choose a
  PDF.
- "Record Not Saved": nothing was saved. Try again, and tell your Admin if it comes back.
- "The agenda item was saved." (a new item) or "Agenda item [Agenda No] was updated." (a change): the item is saved
  (green). The mails of the items are described in "Alerts and mails you
  receive".
- "The agenda item was saved. This item was added after the Agenda Submission Date ([date]).": the item is saved. The Agenda
  Submission Date of the meeting had passed when you saved it.
- "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin.": the item is saved
  and is in the list. Only the mail did not go out. If it happens again, tell your Admin. The sentence about the Agenda
  Submission Date can come between the first sentence and "If it happens again, tell your Admin.".
- "The agenda item was updated, but the mail could not be sent. If it happens again, tell your Admin.": your change is
  saved. Only the mail did not go out. If it happens again, tell your Admin.
- "Agenda item [Agenda No] was deleted.": the item was deleted (green).
- "Nothing was deleted. The agenda item could not be deleted because of an error. Try again. If it happens again, tell
  your Admin.": nothing was deleted. Try again; if the message comes back, tell your Admin.
- "You cannot delete this record, because it has references.": BMMS could not delete the item. Nothing was deleted.

Notes:

- The Department box of the list, which a Manager has, is not on your page: you always see every department.
- The item is saved before its mail goes out. If the mail fails, the item stays saved.
- A message about your earlier choice (for example after Add or Edit) goes away when you choose another committee or
  meeting. The message after Save, Update or Delete stays.
- After Save or Update the list screen opens again with the message, also when nothing was saved: the form is closed and what you typed in it is not kept. After Save, Update or Delete the list is read again; Cancel shows the list as it was.
- You get no alert for an item you enter yourself.

![Agenda Entry as the Controller, the form opened with Edit, with the Department drop-down and Controller's comment](images/controller-agenda-entry-edit.png)

### Send Mail

Purpose: to write a mail of your own and send it to the members of a meeting, or to other mail addresses.

Who sees it: only you, the Controller. Open it from the Reports menu, item Send Mail. The breadcrumb reads "Reports / Send
Mail".

Fields and buttons: the card "Mail" has these rows. A star (*) marks a box you must fill in.

- Committee: "- Select -" first, then the active committees.
- Meeting No: "- Select -" first, then the meetings of the committee. When you choose a meeting, BMMS fills the box To
  with the mail addresses of the committee's members, separated by commas (a member whose Cessation Date has passed is
  left out). You can change the box. When you choose "- Select -" again, the box To is emptied.
- To *: one or more mail addresses, separated by a comma or a semicolon.
- Subject: the subject of the mail.
- Body Text: write the text of the mail in the text editor.
- Attachment: choose the file to attach. As soon as you choose the file BMMS attaches it and shows its name and the link
  View. A file you choose later replaces the earlier one; a mail has one attachment. You can attach these file types
  only: PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, JPG, PNG. BMMS reads the type from the end of the file name
  (for example .pdf); a file whose name has no such ending is refused too.
- The button Send Mail.

Steps:

1. To mail the members of a meeting, choose the Committee and the Meeting No. To mail other addresses, type them in To.
2. Write the Subject and the Body Text.
3. Attach a file if you want to.
4. Press Send Mail. BMMS says "The mail was sent." in green, empties the boxes and removes the attachment.

Messages and what to do:

- "This mail address is not valid: [address]. Correct it and send again.": nothing was sent. Correct the address named.
- "Enter at least one mail address in To.": type an address in To.
- "The text is too long. Shorten it or attach the document as a file.": nothing was sent, or the file was not attached,
  and the text you typed stays. Shorten it.
- "The attachment is no longer on the server. Attach the file again.": choose the file again, then press Send Mail.
- "The mail was sent.": the mail went out (green).
- "The mail was not sent, or it reached only some of the addresses. Check the addresses in To before you send it again.
  The attachment is kept. If it happens again, tell your Admin.": the mail server refused the mail, or some of its
  addresses; BMMS cannot tell whether the others got it. Check the addresses in To, then send again. "The attachment is
  kept." shows only when the mail had an attachment. The mail settings are on SMTP Configuration (an Admin screen).
- "The file is empty or was not received. Choose the file again.": choose the file again.
- "The file was not attached: only these file types can be attached: PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, JPG, PNG. Choose another file.":
  the file you chose is of another type, or its name has no type ending, and was not attached; a file you attached
  before stays. Choose a file of one of the types named, for example save the document as PDF first.
- "The file was not attached. The file attached before is kept. Try again. If it happens again, tell your Admin.": the
  file was not attached; "The file attached before is kept." shows only when an earlier attachment stays. Try again.

![Send Mail, the empty form with no meeting chosen](images/controller-send-mail-form.png)

### Notice

Purpose: to make the notice of a meeting: the letter that tells the members the date, the time and the venue of the
meeting. You print it as a PDF or mail it to the members. Where the notice stands in the life of a meeting is in stage 6
of "From meeting to minutes" (see the Overall manual); it is not repeated here.

Who sees it: only you, the Controller. Open it from the Reports menu, item Notice. The breadcrumb reads "Reports /
Notice".

Fields and buttons:

- The card "Filter" has the drop-downs "Committee" and "Meeting No", each with "- Select -" first. Meeting No lists the
  meetings of the committee you chose.
- When you choose a meeting, the card "Notice details" opens. It shows Meeting Venue, Meeting Date and Meeting Time
  (followed by "Hrs.") as they are saved on Meeting Master. The three boxes are grey and cannot be changed here; the
  line "As saved in Meeting Master. Change the date, time or venue in Meeting Master." stands under them. BMMS reads
  the meeting again when you press Create PDF or Send Mail, so a change saved on Meeting Master in the meantime is
  used in the letters and the mails.
- The buttons Create PDF (the main button) and Send Mail.
- After Create PDF, a line under the buttons reads "The notice opened in a new window; allow pop-ups if it did not."

Steps:

1. Choose the Committee and the Meeting No.
2. To print the notice, press Create PDF. The notice letters open in a new window, one letter for each member of the
   meeting. A letter gives the date, the time and the venue, and ends with the name and designation of the company
   secretary where BMMS knows one, otherwise with "Authorized Signatory".
3. To mail the notice, press Send Mail. BMMS mails the same notice to each member who has a mail address.

You can create and send the notice up to and on the meeting date, as saved on Meeting Master when you press the
button. For a meeting whose date has passed BMMS refuses both. A meeting saved without a date is not refused.

The notice changes no status.

Messages and what to do:

- "Notice sent to [n] of [m] members.": the mail went to [n] of the [m] members who have a mail address. The message is
  green when every mail went out. When members have no address it is followed by " [k] member(s) have no e-mail
  address: [names]." and is a warning. "Notice sent to 0 of 0 members." followed by that sentence means no member of
  the meeting has an address, so nothing was sent: add the addresses on Member Master and press Send Mail again.
- "Notice sent to [s] of [m] members. [f] mail(s) could not be sent. Check those members' e-mail addresses in Member
  Master, or ask your BMMS Admin to check SMTP Configuration, then press Send Mail again; every member gets the notice
  again, including those who already have it.": a warning. [s] mails went out and [f] did not: the mail server refused
  them or could not be reached, or a member's e-mail address is not valid. Correct the addresses on Member Master, or
  ask the Admin to check SMTP Configuration, then press Send Mail again. BMMS keeps no list of who already has the
  notice, so every member with an address gets it again.
- "No notice was sent: [f] mail(s) could not be sent. Ask your BMMS Admin to check SMTP Configuration, or check the
  members' e-mail addresses in Member Master, then press Send Mail again.": red. No mail went out, for the same causes
  as above. Do the same.
- "No notice was sent. Try again. If it happens again, tell your Admin.": red. BMMS could not prepare the notice (for
  example, it could not read the meeting or its members), so no mail went out. Try once more; if it fails again, tell
  your Admin. Should such a failure ever come after some mails went out, the first sentence says instead how many
  members with an e-mail address already have the notice, and that a new Send Mail sends it to every member again; the
  message then ends "Check with the members which of them have the notice before you press Send Mail again. If it
  happens again, tell your Admin.", so do that before you send again.
- "This meeting no longer exists, so no notice was made or sent. Choose the committee and the meeting again.": the
  meeting was deleted after you chose it. Choose the committee and the meeting again.
- The pop-up "No Committee-Member or Meeting-Members Available": the meeting has no member, so no letter was made and no
  mail was sent. Tag the members first (see "Committee Member Tag / UnTag" and "Meeting - Member Tag / UnTag").
- "Tamil or Hindi text cannot be printed correctly in a PDF; use Send Mail.": the letters hold Tamil or Hindi text, so
  Create PDF makes no PDF. Use Send Mail.
- "The notice was not sent: the meeting date ([date]) has passed. A notice can be sent up to and on the meeting date.": the
  meeting date (shown as, for example, 05-Dec-2026) is before today, so no mail went out. Nothing more to do: a notice
  cannot be sent after the meeting, and a meeting whose date has passed can no longer be changed on Meeting Master.
- "The notice was not created: the meeting date ([date]) has passed. A notice can be created up to and on the meeting
  date.": the meeting date is before today, so no letter was made. Nothing more to do, as for Send Mail above.

### Reports (Agenda Summary, Agenda Details, Minutes, Minutes Extract)

Purpose: you read the agenda and the minutes of every department. Open a report from the Reports menu: Agenda Summary,
Agenda Details, Minutes or Minutes Extract.

Who sees it: the Controller and the Manager (the Manager for the Manager's departments); Management also sees Minutes.

What the Minutes report shows for you, the draft note and the Minutes status are in the first section of this manual, "What
you can and cannot do"; the Followup, Followup Summary and Followup by Department reports are described there too. This
subsection gives the filter and the list.

Each report page has the breadcrumb "Reports / [report name]" (for example "Reports / Agenda Summary") and the same page
title. The filter is in a box headed "Filter", one row for each choice, with labels that have no colon. The red * inside
the label Committee Name marks the choice you must make. Under the rows are the buttons View (the main button) and
Generate. The Print, PDF and Word versions hold the same rows as the report you generated.

Agenda Summary and Agenda Details open as a PDF; print them from the PDF viewer. Minutes and Minutes Extract open in the
report view with Print, Export to Word and Export to Pdf.

Fields and buttons, in the box "Filter":

- Committee Name: "- Select -" first, then the committees. It is required: choose it first. The choices below work
  after you have chosen a committee.
- Department: "- All -" first, then every active department. You see every department.
- Meeting No.: choose Particular for one meeting or Between for a range. With Particular, one drop-down offers "- All -"
  first and then the meetings. With Between, two drop-downs offer the meetings, the first and the last of the range, with
  " to " between them (the first drop-down starts at the first meeting and the second at the last). Agenda Summary and
  Agenda Details offer every meeting of the committee. Minutes offers every meeting that has minutes, in every status.
  Minutes Extract offers the meetings whose minutes are finalised or confirmed only.
- Subject No.: choose All, or Between and then the first and the last subject number, with "To" between them. The
  subject numbers are offered after you have chosen one meeting under Particular.
- Sort by: on Agenda Summary and Agenda Details only. It sets the order of the items inside each meeting: Agenda No
  (chosen each time the page opens), Subject No, Department or Subject Type. Department and Subject Type follow the
  Display Order the Admin keeps on Department Master and Subject Type; items of the same department or subject type
  stand in Agenda No order. BMMS does not remember your choice: the next time you open the page it is Agenda No again.
  When you change Sort by, a list already shown disappears and the yellow line "Sort order changed. Press View to list
  the items." appears: press View again to see it in the new order.
- View shows the list on the screen. Generate makes the report in a new window.

The list that View shows stands in a second box, headed "Items", under the box "Filter"; the box appears when you press
View. The list has the columns S.No., Meeting No, Meeting Date, Agenda No, Sub.No., Department Name and Agenda Short Text.
In the Minutes report it has a last column, "Minutes status". When no row fits, the list says "No such records found".
The list cannot be sorted by clicking a column heading: it shows the items in the order of the report you generate.
Agenda Summary and Agenda Details list them meeting by meeting, in the order chosen under Sort by. Minutes and Minutes
Extract have no Sort by: they list the items meeting by meeting in Subject No order. Agenda No order follows the number
at the end of the Agenda No (an item ending -9 comes before one ending -10). Items with the same Subject No, department or
subject type stand in Agenda No order.
All four reports list only the items approved by the Controller, which have a Subject No. Items that wait for a
decision, items approved by the Manager only and rejected items are not listed and not printed.
When Agenda Summary covers more than one meeting ("- All -" or Between), Generate prints one page for each department,
the departments in their Display Order; on each page the meetings follow one another, and the items of each meeting
stand in the Sort by order. The list on the screen is in the same order.

Steps:

1. Choose the Committee Name.
2. Choose the Department, "- All -" or one department.
3. Choose the meeting under Meeting No. (Particular or Between). Limit the subjects under Subject No. if you want to.
4. In Agenda Summary and Agenda Details, choose the order under Sort by if you want another order than Agenda No.
5. Press View to read the list, or Generate to make the report.

Messages and what to do:

- "Select committee name.": you pressed View or Generate before you chose a committee. Choose the committee.
- "No such records found": no row fits your choice. Generate shows this message and makes no report. An item you have
  not approved yet, or have rejected, is never listed.
- "This sort order is not available. Choose one from the Sort by list and try again.": the page sent an order that is
  not in the Sort by list. Reload the page, choose an order in Sort by and press View again.
- "No meetings with minutes for this committee.": in Minutes, the committee has no meeting with minutes.
- "No meeting of this committee has finalized minutes yet, so there are no minutes or minutes extracts to view or
  generate.": in Minutes Extract, the committee has no meeting with finalised or confirmed minutes. Finalize the minutes
  on Finalize Minutes.
- "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) before viewing or
  generating the minutes or the minutes extract.": in Minutes Extract, the meeting you chose has no finalised minutes yet.
- "Tamil or Hindi text cannot be printed correctly in a PDF; use View on this page.": Generate cannot make the PDF of
  Agenda Summary or Agenda Details when it holds Tamil or Hindi text. Press View instead.
- "The Agenda Details report was made without [n] files: [list]. Their places in the PDF say so. The rest of the report
  is complete. Have the files attached again on Agenda Entry, or ask your BMMS support to put them back.": an agenda
  text or an attachment of an item could not be added to Agenda Details, because the file is missing or is not a
  readable PDF. The PDF is still made: in place of each such file a page reads, for example, "The agenda text of agenda
  [Agenda No] could not be added: the file is missing or is not a readable PDF." The message stands above the filter
  and names each file as "agenda [Agenda No] (agenda text)" or "agenda [Agenda No] (attachment [n])"; an item without
  an Agenda No is named "agenda with Subject No [n]". For a single file the message reads "without 1 file" and "Its
  place in the PDF says so." Attach the file again on Agenda Entry, or ask your organisation's BMMS support.
- "You are not allowed to see this report." and "Your session is no longer valid. Please log in again.": as described in
  "What you can and cannot do". Sign in again if your session has ended.

[Screenshot: Reports, Agenda Summary as the Controller, the Filter box with Sort by (file controller-report-agenda-summary-sort-by.png) - supplied by Gashpy Software]

### Committee Master (Reports menu)

Purpose: to read the list of the committees. You change nothing here; the committees are kept on Committee Master in the
Master menu (see "Committee Master" above).

Who sees it: only you, the Controller. Open it from the Reports menu, item Committee Master. The breadcrumb reads
"Reports / Committee Master".

Fields and buttons:

- The card "Filter" has the drop-downs "Committee" ("- All -" first, then every committee, active or not) and "Status"
  ("- All -" first, then the statuses), and the button Submit.
- The list stands in a second card, headed "Committees", under the card "Filter". It shows every committee, active or
  not, when the page opens; choose a Status to see only the active or only the inactive ones. The columns are S.No., Committee Code, Committee Name, Incorporation Date, Cessation Date and Status
  Name. Click a column heading to sort the list. When nothing fits, the list
  says "No such records found".

Steps: choose the Committee and the Status, then press Submit. When you change the Committee or the Status, the list is
hidden until you press Submit.

The page has no Print, Word or PDF version.

### Meeting Master (Reports menu)

Purpose: to read the list of the meetings. You change nothing here; the meetings are kept on Meeting Master in the Master
menu (see "Meeting Master" above).

Who sees it: only you, the Controller. Open it from the Reports menu, item Meeting Master. The breadcrumb reads "Reports
/ Meeting Master".

Fields and buttons:

- The card "Filter" has the drop-down "Committee" ("- All -" first, then the active committees) and the button Submit.
- The list stands in a second card, headed "Meetings", under the card "Filter". It shows every meeting when the page
  opens. The columns are S.No., Committee Name, Meeting No, Meeting Date, Meeting Time (the time, followed by "Hrs."),
  Venue and Agenda Submission Date. Click a column heading to sort the list. When nothing fits, the list says "No such
  records found".

Steps: choose the Committee, then press Submit. When you change the Committee, the list is hidden until you press Submit.

The page has no Print, Word or PDF version.

### Committee Member (Reports menu)

Purpose: to read which members are tagged to which committee. You change nothing here; the members are tagged on
Committee Member Tag / UnTag in the Master menu.

Who sees it: only you, the Controller. Open it from the Reports menu, item Committee Member. The breadcrumb reads
"Reports / Committee Member".

Fields and buttons:

- The card "Filter" has the drop-down "Committee" ("- All -" first, then the active committees) and the button Submit.
- The list stands in a second card, headed "Committee members", under the card "Filter". It shows every tagged member
  when the page opens. The columns are S.No., Committee Name, Member Type, Member Name and Designation. Click a column
  heading to sort the list. When nothing fits, the list says "No such records found".

Steps: choose the Committee, then press Submit. When you change the Committee, the list is hidden until you press Submit.

The page has no Print, Word or PDF version.

### Meeting Calendar (Reports menu)

Purpose: to read the meetings of all committees that fall between two dates.

Who sees it: only you, the Controller. Open it from the Reports menu, item Meeting Calendar. The breadcrumb reads
"Reports / Meeting Calendar".

Fields and buttons:

- The card "Filter" has "From Date *" and "To Date": press the small calendar picture beside the box and choose the
  date (dd-MMM-yyyy). The Tab key reaches the boxes, but you cannot type in them; the line "Pick the dates with the
  calendar buttons." stands under the To Date box. When the page opens, both hold today's date and the list shows the
  meetings of today.
- Sort Option: Committee (chosen when the page opens) or Meeting Date. Committee lists the meetings by committee, then by
  date; Meeting Date lists them by date.
- The button Submit.
- The list stands in a second card, headed "Meetings", under the card "Filter". It shows the meetings from the From Date
  to the To Date, both days included. The columns are S.No., Committee Name (with the committee code in brackets),
  Meeting No, Meeting Date, Meeting Time (the time, followed by "Hrs.") and Venue. Click a column heading to sort the
  list. When nothing fits, the list says "No such records found".

Steps: choose the dates and the Sort Option, then press Submit.

Messages and what to do (they stand above the filter):

- "From Date is not a valid date, so nothing was listed. Pick the date with the calendar button." (or "To Date ..."):
  the box holds something that is not a date, so no list is shown. Pick the date with the calendar button and press Submit again.

The page has no Print, Word or PDF version.

### Sitting Fees Applicable

Purpose: to read, for one meeting, who attended and the sitting fee of each member.

Who sees it: only you, the Controller. Open it from the Reports menu, item Sitting Fees Applicable. The breadcrumb reads
"Reports / Sitting Fees Applicable".

Fields and buttons:

- The card "Filter" has the drop-downs "Committee" and "Meeting No", each with "- Select -" first, and the button
  Submit. Meeting No lists the meetings of the committee you chose.
- The list stands in a second card, headed "Sitting fees", under the card "Filter"; it appears after you press Submit.
  It shows the members of the meeting. The columns are S.No., Committee Name, Meeting No, Meeting Date / Time (the date,
  then the time followed by "Hrs."), Member Type, Member Name, Designation, Attendance and Sitting Fees; the fee is
  aligned on the right. Click a column heading to sort the list. When nothing fits, the list says "No such records
  found".

Steps: choose the Committee, then the Meeting No, then press Submit. Nothing is listed until you have chosen both. When
you change the Committee or the Meeting No, the list is hidden until you press Submit.

### Sitting Fees

Purpose: to make the sitting fee letters and reports of a period, as a PDF: a certificate for each member (Individual),
a letter for one designation (Designation), or one table of the meetings of a committee with the fee of each member
(Consolidated).

Who sees it: only you, the Controller. Open it from the Reports menu, item Sitting Fees. The breadcrumb reads "Reports /
Sitting Fees".

Fields and buttons:

- The card "Filter" has "From Date *" and "To Date *": press the small calendar picture beside the box and choose the
  date (dd-MMM-yyyy). The Tab key reaches the boxes, but you cannot type in them; the line "Pick the dates with the
  calendar buttons." stands under the To Date box. When the page opens they hold the financial year that contains today:
  from 01-Apr to 31-Mar.
- Report Type: Individual (chosen when the page opens), Designation or Consolidated. Each type has its own row:
  - Individual: "Member", a drop-down with "- All -" first, then the members who have attendance in the period. BMMS reads
    this list when the page opens, when you choose Individual and when you pick another From Date or To Date. A member
    you had chosen stays chosen while the member is in the list.
  - Designation: "Designation", a drop-down with "- Select -" first, then the active designations. The button Generate
    Report appears when you have chosen a designation.
  - Consolidated: "Committee", a drop-down with "- All -" first, then the active committees.
- The card "Signatory" has the boxes "Authorized Person Name" and "Authorized Person Designation" and the button Generate
  Report. What you type there is printed as the signatory of the Individual certificates and of the Designation letter.
  The Consolidated table has no signatory.

Steps:

1. Choose the From Date and the To Date.
2. Choose the Report Type and the Member, the Designation or the Committee.
3. If you want a signatory printed, type the Authorized Person Name and the Authorized Person Designation.
4. Press Generate Report. The PDF opens in a new window. Sitting Fees has no Word export and no Print view.

What each Report Type makes:

- Individual: for each member who has a sitting fee in the period, a letter to the member with a certificate of the sitting
  fees paid during the period and the total, on one page, then a page that lists the meetings of that member, the Board meetings and the
  committee meetings, with the fee of each and the totals "Board", "Committee" and "Total Sitting Fees paid". A member
  with no sitting fee in the period gets none.
- Designation: a letter "To The Chief Manager, Accounts Department." The letter's subject names the designation. Then
  a table with Sl. No., the name of each member with that designation and the
  Amount, the TOTAL, and the signatory.
- Consolidated: a table on a landscape page, headed "Committee / Board Sitting Fees from [dd.MM.yyyy] to [dd.MM.yyyy]",
  with the columns Name of the Committee, Meeting No., Date and Place, and then one column for each member, with the
  sitting fee of that member at each meeting, or "-".

Messages and what to do (they stand in the message bar above the filter):

- "No such record found": the period holds nothing to print: no member with a sitting fee (Individual), no member of the
  designation (Designation) or no meeting (Consolidated). Choose another period or choice.
- "Choose From Date and To Date within one financial year (1 April to 31 March). Nothing was generated.": Individual and
  Designation need a period inside one financial year. Choose dates from 1 April to 31 March of the same year.
- "Tamil or Hindi text cannot be printed correctly in a PDF; Sitting Fees has no Word export, so this report cannot be
  made.": what the PDF would print holds Tamil or Hindi text, so no PDF is made.
- "[name] has no sitting fee from [date] to [date], so the Member list shows - All - instead.": with Individual, you
  picked dates in which the member you had chosen has no sitting fee. Choose a member again, or keep "- All -".
- "Please select Designation Name.": with Designation, no designation is chosen. Choose the designation.
- "From Date is not a valid date, so no report was made. Pick the date with the calendar button." (or "To Date ..."):
  the box holds something that is not a date, so no PDF was made. Pick the date with the calendar button and press Generate Report again.
  When this happens while BMMS reads the Member list, the message says "so the Member list was not read." in place of
  "so no report was made.", and the list is empty until you pick a date.

![Sitting Fees, the Individual certificate of a member of the Board of Directors](images/controller-report-sitting-fees.png)

### Attendance Details

Purpose: to read who was present at a meeting and who was absent.

Who sees it: only you, the Controller. Open it from the Reports menu, item Attendance Details. The breadcrumb reads
"Reports / Attendance Details". The attendance is recorded on Attendance (Master menu).

Fields and buttons:

- The card "Filter" has the drop-downs "Committee Name *" and "Meeting No *", each with "- Select -" first, and the button
  View. Meeting No lists the meetings of the committee you chose.
- The list stands in a second card, headed "Attendance", under the card "Filter"; it appears after you press View. It
  shows the members of the meeting. The columns are S.No., Committee Name, Meeting No, Meeting Date, Member Name,
  Designation and Attendance. Click a column heading to sort the list. When nothing fits, the
  list says "No such records found".

Steps: choose the Committee Name and the Meeting No, then press View. When you change the Committee Name or the Meeting No,
the list is hidden until you press View.

Messages and what to do:

- "Select committee name.": you pressed View before you chose a committee. Choose the committee.
- "Select meeting no.": you pressed View before you chose a meeting. Choose the meeting.

### Agenda Approval

Purpose: to read the agenda items of a meeting with their status, and to print the agenda notes of every item of the
meeting as a PDF.

Who sees it: only you, the Controller. Open it from the Reports menu, item Agenda Approval. The breadcrumb reads "Reports
/ Agenda Approval".

Fields and buttons:

- The card "Filter" has the drop-downs "Committee" and "Meeting No", each with "- Select -" first, and "View Format":
  View (chosen when the page opens) or Print. Meeting No lists the meetings of the committee you chose.
- With View, the list of the items of the meeting shows as soon as you choose the meeting, in a second card headed
  "Agenda items" under the card "Filter". It holds every item of the meeting, in every status. The columns are S.No.,
  Meeting No, Meeting Date / Time (the date, then the time followed by "Hrs."), Agenda No, Subject No, Department,
  Agenda Status and Agenda Short Text. Click a column heading to sort the list. When nothing fits, the list says
  "No such records found".
- With Print, the card "Print details" opens. It shows Meeting Venue, Meeting Date and Meeting Time (followed by "Hrs.")
  as they are saved on Meeting Master, and the button Create PDF. The three boxes are grey and cannot be changed here;
  the line "As saved in Meeting Master. Change the date, time or venue in Meeting Master." stands under them. The agenda
  notes print the meeting as saved when you press Create PDF, so a change saved on Meeting Master in the meantime is
  used. The date is printed as, for example, 05-Dec-2026; a value the meeting does not have is left out of the notes.
  After a PDF was made, a line under the button reads "The agenda details opened in a new window; allow pop-ups if it
  did not." The line is not shown when no PDF was made.

Steps:

1. Choose the Committee and the Meeting No.
2. To read the items, keep the View Format View. To print, choose Print and press Create PDF.
3. The PDF opens in a new window. It has one page for each item of the meeting, whatever its Agenda Status, in Agenda No
   order. A page is headed "Note to the [committee name]" and gives the Agenda No, the Subject No (only for an item that
   has one), the Meeting Date, the Meeting Time, the Meeting Venue, the Meeting No, the Department and the Status (the
   same words as the Agenda Status column). Then come the Short Text, the Agenda Text (an agenda text uploaded as a PDF
   is added page by page) and the "Proposed Resolution :". When an agenda text file is missing or is not a readable PDF,
   a page in its place reads "The agenda text of agenda [Agenda No] could not be added: the file is missing or is not a
   readable PDF." and the rest of the PDF is made.

Messages and what to do:

- The pop-up "This meeting has no agenda items.": the meeting has no item yet, so no PDF was made. Choose another
  meeting.
- The pop-up "The agenda notes PDF was made without [n] files: [list]. Their places in the PDF say so. The rest of the
  report is complete. Have the files attached again on Agenda Entry, or ask your BMMS support to put them back.": the
  agenda text of one or more items could not be added (see the steps above); the list names each as "agenda [Agenda No]
  (agenda text)". For a single file it reads "without 1 file" and "Its place in the PDF says so." Attach the file again
  on Agenda Entry, or ask your organisation's BMMS support.
- The pop-up "This meeting no longer exists, so no PDF was made. Choose the committee and the meeting again.": the
  meeting was deleted after you chose it.
- "Tamil or Hindi text cannot be printed correctly in a PDF; choose View on this page.": the notes or the three Print
  details boxes hold Tamil or Hindi text, so no PDF is made. If the text is in the venue, change it on Meeting Master.
  If it is in an item, correct the item on Agenda Entry. Or choose View.

![Agenda Approval, the View list of a meeting with the Agenda Status column](images/controller-report-agenda-approval.png)

## Tasks by goal

Each task below is a short list of what to do, in the order of the life of a meeting. For the detail of a screen, see its section under "Screens". The path of a meeting as a whole is in "From meeting to minutes" in the Overall manual.

### Set up a committee

1. Open "Committee Master" in the Master menu. Press Add.
2. Fill in the boxes marked with a star (*): Committee Name, Is Board, Incorporation Date and Meeting Start No. BMMS fills in the Committee Code.
3. Press Save. The list is shown again with a message above it, and BMMS sends the mail of the new committee.

To change a committee, press Edit on its row, change the boxes and press Update. See "Committee Master" under "Screens" for the fields and the messages.

### Tag the committee members

1. Open "Committee Member Tag / UnTag" in the Master menu. Choose the committee in "Committee Name". Its members are listed.
2. Press Add. Choose the Member Name and the Member Type, and choose the Appointment Date. If a sitting fee applies, choose Yes under "Applicable Sitting Fees" and type the Applicable Fee.
3. Press Save. The list is shown again.

A member who is not in the Member Name list yet is added on "Member Master" first. A meeting can be added for a committee only after members are tagged to it. See "Committee Member Tag / UnTag" under "Screens".

### Create a meeting

1. Open "Meeting Master" in the Master menu. Choose the committee in "Committee Name".
2. Press Add. BMMS fills in the Meeting No. Fill in Place, Venue, Meeting Date, Meeting Time and Agenda Submission Date.
3. Press Save. BMMS says "Meeting [Meeting No] was saved." and sends the mail of the new meeting. The Dashboard shows the meeting as "Open for submission".

You can change or delete a meeting for the whole of its Meeting Date; after that Edit is refused and Delete is greyed. A meeting with members, agenda items or attendance cannot be deleted either. See "Meeting Master" under "Screens" for the fields and the messages.

### Tag the meeting members

1. Open "Meeting - Member Tag / UnTag" in the Master menu. Choose the committee in "Committee Name", then the meeting in "Meeting No". The members of the meeting are listed.
2. Press Add. Choose the Member Name and the Member Type.
3. Press Save. The list is shown again.

The members of the committee are tagged on "Committee Member Tag / UnTag", not here. See "Meeting - Member Tag / UnTag" under "Screens".

### Enter or change an item, and move it to another department

To enter a new item:

1. Open "Agenda Entry" in the Agenda menu. Choose the Committee Name. Its first meeting is chosen; choose another Meeting No if you need it.
2. Press Add.
3. Choose the Department and the Subject Type, and type the Short Text.
4. Write the Agenda Text and the Proposed Resolution, or choose Upload and attach the agenda text as a PDF.
5. Press Save. The list screen opens again with a message, and the item is in the list. A new item you enter is saved as approved by you: its Agenda Status shows "Controller Approved".

To change an item, click the pencil icon (Edit) in the row of the item, change what you need and press Update.

To move an item to another department, click the pencil icon (Edit) in the row of the item, choose the other department in Department and press Update. Who is told about the move is in "Alerts and mails you receive".

See "Agenda Entry" under "Screens" for the fields, the messages and the dates after which you cannot change an item.

### Delete an item

1. Open "Agenda Entry" in the Agenda menu. Choose the Committee Name and the Meeting No. The list shows every item of the meeting.
2. Click the Delete icon in the row of the item.
3. Answer OK to "Are you sure you want to delete this Record?". The list is read again with the message "Agenda item [Agenda No] was deleted.".

You are the only role that deletes items. You cannot delete an item of a meeting whose date has passed. See "Agenda Entry" under "Screens".

### Approve or reject items

1. Open "Home" in your menu to see the Dashboard. In the card "My approvals", click the agenda number of an item. The Agenda Alert panel opens.
2. Read the item, then press Approve or Reject.

My approvals lists the items that wait for you: the items a Manager has approved, and the items that went straight to the Controllers. Approve and Reject are shown only when the agenda is open and the meeting date has not passed. An item that waits for the Manager can be approved only by the Manager. See "Dashboard" under "Screens".

### Finalize the agenda

1. Open "Agenda Finalize" in the Agenda menu. Choose Committee Name, then Meeting No. If the meeting has items that are not yet approved, the Pending Agenda Details list appears.
2. Read the list. Every item in it will be rejected. To keep an item, approve it on the Dashboard first (see "Approve or reject items").
3. Press Finalize. BMMS asks whether you want to go on. Press OK to go on, or Cancel in the question to stay.
4. BMMS says "Agenda Finalized", or tells you why it cannot.

See "Agenda Finalize" under "Screens" for the question, what happens when you press OK and the messages.

### Send the notice

1. Open "Notice" in the Reports menu. Choose the Committee and the Meeting No.
2. To print the notice, press Create PDF. The notice letters open in a new window, one letter for each member of the meeting.
3. To mail the notice, press Send Mail. BMMS mails the same notice to each member who has a mail address and says "Notice sent to [n] of [m] members."

The notice does not wait for the agenda and changes no status. It can be created and sent up to and on the meeting date. See "Notice" under "Screens".

### Record the attendance

1. Open "Attendance" in the Master menu. Choose the committee and the meeting.
2. Choose the chairman.
3. Tick every member who was present, in both lists. A member you leave unticked is saved as absent.
4. Press Update, below both lists, and answer OK to "Do you want to Update Attendance?". BMMS says "The attendance of [Committee Name]
   meeting [Meeting No] was updated.".

A list that has nobody says so: "This committee has no members on the meeting date." or "No members are tagged to this meeting.". Attendance is saved only for a meeting that is dated today or earlier, and only after the agenda of the meeting is finalized. See "Attendance" under "Screens".

### Update the minutes

1. Open "Update Minutes" in the Minutes menu. Choose Committee Name and Meeting No, and press Update Minutes.
2. Set the Decision (and, for a Followup, the Due Date) of each row, and change the Short Text where you need to.
3. Press Save minutes. BMMS saves all the rows or none of them. On success it shows "The minutes of [Committee Name]
   meeting [Meeting No] were saved.".

See "Update Minutes" under "Screens", also for a followup that is already confirmed.

### Finalize the minutes

1. Open "Finalize Minutes" in the Minutes menu. Choose Committee Name, then Meeting No. The Minutes Items list appears.
2. Read the list. If an item shows "Not yet recorded", save it first (see "Update the minutes").
3. Press Finalize. BMMS asks whether you want to go on. Press OK to go on, or Cancel in the question to stay.
4. BMMS says "Minutes Finalized", or tells you why it cannot.

See "Finalize Minutes" under "Screens".

### Confirm the minutes

1. Open "Minutes Confirmation" in the Minutes menu. Choose Committee Name, then Meeting No. The Minutes Items list appears.
2. Read the list.
3. Press Confirm. BMMS asks whether you want to go on. Press OK to go on, or Cancel in the question to stay.
4. BMMS says "Minutes confirmed.", or tells you why it cannot.

See "Minutes Confirmation" under "Screens".

### Confirm or reopen a followup

1. Open "Followup" in the Minutes menu. Choose the filter and press View. The list appears.
2. To mark followups as confirmed, choose Confirmed in the Status drop-down of each of them and press Submit. BMMS says, for example, "3 followups were confirmed."
3. To reopen a confirmed followup, press Reopen on its row. In the panel "Reopen Followup" type the reason for reopening (it must be filled in, at most 500 characters) and press Save. BMMS says "The followup was reopened." and the followup is Pending again.

Once confirmed, a followup can no longer be changed, except by reopening it. See "Followup" under "Screens".

### Send a mail of your own

1. Open "Send Mail" in the Reports menu. To mail the members of a meeting, choose the Committee and the Meeting No. To mail other addresses, type them in To.
2. Write the Subject and the Body Text.
3. Attach a file if you want to.
4. Press Send Mail. BMMS says "The mail was sent." in green.

See "Send Mail" under "Screens".

### Print a report (Minutes, Followup, Sitting Fees, Agenda Approval)

1. Open the Reports menu and choose the report: Minutes, Followup, Sitting Fees or Agenda Approval.
2. Make your choices in the filter. For Minutes and Followup, Committee Name is required (the red *). For Sitting Fees choose the From Date, the To Date and the Report Type, and the Member, the Designation or the Committee. For Agenda Approval choose the Committee and the Meeting No, and choose Print under "View Format".
3. Press Generate (Minutes and Followup), Generate Report (Sitting Fees) or Create PDF (Agenda Approval).
4. Minutes opens in a new window with Print, Export to Word and Export to Pdf. Sitting Fees and Agenda Approval open as a PDF in a new window.

See "Reports (Agenda Summary, Agenda Details, Minutes, Minutes Extract)", "Sitting Fees" and "Agenda Approval" under "Screens", and "What you can and cannot do" for Followup.

### Look at the Governance Matrix

1. Open "Governance Matrix" in the Reports menu.
2. In the Matrix view, choose the date in "As on", the Department and the Transaction, and press Show.
3. To see the changes made to users, departments and three settings, press "Change log", choose the dates, the user, the department and the change type, and press Show.
4. Press "Print", "Export to Excel (CSV)" or "Export to PDF" to print or save what you see.

Nothing on this screen can be changed or saved. See "Governance Matrix" under "Screens".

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
  the item back, those alerts become live again. How you move an item is described under "Agenda Entry" in "Screens".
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
  mail. It goes to you, the person who saved, and by blind copy to every other active user who is not the Admin role and
  has a mail address. The alert of it goes to the same other users, also to those without a mail address. An inactive
  user gets neither. When no other user has a mail address, no mail is sent at all, not even to you, and the screen says
  so in green (see the next point). An address that is not valid is skipped without a message. The alert has the type
  "Creation" or "Updated" and its link reads "Meeting ([committee code]-[meeting no])" or "Committee ([code])". You get
  such an alert when another Controller saves a meeting or a committee.
- After you save a meeting or a committee, the screen can say:
  - "Meeting [Meeting No] was saved." or "Committee [name] was saved." ("... was updated." after an Edit): the item is
    saved and the mail was sent.
  - "The meeting was saved. No mail was sent because there were no recipients." (for a committee: "The committee was
    saved. No mail was sent because there were no recipients."): the item is saved, in green. No other user had a mail
    address, so no mail was sent at all, not even to you.
  - "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin." (for a committee:
    "The committee was saved, but the mail could not be sent. If it happens again, tell your Admin."): the item is
    saved. The mail was not sent.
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
list". For a meeting or a committee, the panel "Meeting Alert" or "Committee Alert" shows the details, with the
same two buttons. Opening an alert marks it read. "Remove from my list" takes the alert off your list only; if the
item is changed later, the alert comes back, unread. If the item no longer exists, BMMS says "This item no longer
exists."

## Common problems

| Message or symptom | Cause | What to do |
|---|---|---|
| "Agenda Finalized. [n] items not yet approved were rejected. The agenda and the rejections are saved. The rejection mail could not be sent for: [agenda numbers]. Tell the people concerned, or ask your BMMS Admin to check SMTP Configuration." | The agenda is finalized and the items are rejected. Only the mail of the items named was not sent. | Tell the people who entered those items, or ask your Admin to check SMTP Configuration. |
| "The items waiting for a decision changed since you chose the meeting. Nothing was rejected and the agenda was not finalized. Check the list, then press Finalize again." | An item was approved, rejected or added after you chose the meeting. Nothing was changed. | Read Pending Agenda Details again and press Finalize again. See "Agenda Finalize" under "Screens". |
| "Nothing was rejected or changed: this agenda was already finalized." | The agenda was finalized a moment ago, by another Controller or in another window. Nothing was changed by this press. | Choose another meeting. See "Agenda Finalize" under "Screens". |
| "Nothing was rejected or changed: this meeting no longer exists." | The meeting was deleted after you chose it. Nothing was changed. | Choose another meeting. |
| "Nothing was confirmed. Attendance has not been entered for this meeting. Enter the attendance (at least one member present) and the chairman (Master, Attendance) first." | Minutes Confirmation found no chairman, or no member saved as present, for the meeting. The minutes stay finalized. | On Attendance choose the chairman, tick at least one member and press Update; then press Confirm again. See "Minutes Confirmation" under "Screens". |
| "The minutes of this meeting are confirmed. Attendance and chairman can no longer be changed." (after Update: followed by "Nothing was saved.") | The minutes of the meeting are confirmed. Attendance is read-only from then on. | Nothing can be changed. See "Attendance" under "Screens". |
| "Nothing was saved." followed by one line per row ("Agenda [no]: the due date ..." or "The followup of agenda [no] is confirmed. ...") | Update Minutes found problems in those rows before it saved. Nothing in the list was saved. | Correct the rows named and press Save minutes again. See "Update Minutes" under "Screens". |
| "Nothing was saved: the followup of agenda [no] is confirmed. Reopen it on the Followup page first, then change the decision." (for several items: "the followups of agenda [no], [no] are confirmed. Reopen them ...") | You changed the decision of an item whose followup was confirmed, for example because another Controller confirmed it after you opened the list. Nothing in the list was saved. | Reopen the followup on the Followup page, then change the decision and press Save minutes again. See "Update Minutes" under "Screens". |
| "The meeting date should be greater than the previous meeting date for the same committee" | The Meeting Date you chose is not later than the date of the previous meeting of the committee. | Choose a later Meeting Date on Meeting Master. |
| "Attendance cannot be marked for a meeting that has not yet taken place." | The meeting date is still to come. | Come back on the day of the meeting. |
| In green: "The meeting was saved. No mail was sent because there were no recipients." (for a committee: "The committee was saved. No mail was sent because there were no recipients.") | The meeting or committee is saved. No other user has a mail address, so no mail was sent, also not to you. | Nothing is lost: the meeting or committee is saved. |
| "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin." (for a committee: "The committee was saved, but the mail could not be sent. If it happens again, tell your Admin.") | The meeting or committee is saved. Only the mail was not sent. | If it happens again, tell your Admin. The mail settings are on SMTP Configuration, an Admin screen. |
| You pressed Save or Update on Agenda Entry, the list screen opened again and what you typed is gone | After Save or Update the list screen opens again with the message, also when nothing was saved: the form is closed and what you typed in it is not kept. | Read the message above the list. If the item was not saved, press Add and enter it again, or open it again with Edit. |
| "The meeting date has passed, so agenda items can no longer be added to this meeting." or "The meeting date has passed, so agenda items can no longer be edited or deleted." | The date of the meeting has passed. | You cannot add an item after the meeting date, and you cannot open, update or delete an item of a meeting whose date has passed. |
| "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted. Controller changes after finalization are switched off in System Settings." | The Admin has switched off the setting that lets you change the agenda after it is finalized. Nothing was changed. | Ask your Admin, who keeps this setting on System Settings. |
| "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin." (or "The agenda item was updated, but ...") | The item is saved and is in the list. Only the mail did not go out. | If it happens again, tell your Admin. |
| "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." (on a delete: "Nothing was deleted: your role does not allow this change. ...") | On Agenda Entry, Agenda Finalize, Update Minutes, Finalize Minutes, Minutes Confirmation, Meeting Master, Meeting - Member Tag / UnTag, Attendance, Member Master, Committee Master or Committee Member Tag / UnTag: your role was changed while you were signed in, or your account no longer has the role that this screen needs. Nothing was changed. | Sign in again. If the message comes back, ask your Admin to check your role. |
| "Your session is no longer valid. Please log in again." after Save, Update or Delete on Member Master, Committee Master or Committee Member Tag / UnTag | Your session ended, or your account was made inactive while you were signed in. Nothing was changed. | Sign in again. If your account is inactive, ask your Admin. |
| "The notice was not sent: the meeting date ([date]) has passed. ..." or "The notice was not created: ..." | The date of the meeting is before today. | Nothing more to do: a notice can be created and sent up to and on the meeting date only, and a meeting whose date has passed can no longer be changed. |
| "Access denied" with the line "Your role does not have access to this page." | Your role does not use that page. | Press "Back to home" to return to the Dashboard. If you need the page, ask your Admin. |

For other messages, see the Messages table of the screen concerned.

## Quick reference

Your menus and screens

- Your menu has "Home" (the Dashboard), "Master", "Agenda", "Minutes" and "Reports".
- Master: Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag and Attendance.
- Agenda: Agenda Entry and Agenda Finalize.
- Minutes: Update Minutes, Finalize Minutes, Minutes Confirmation and Followup.
- Reports: Send Mail, Committee Master, Meeting Master, Committee Member, Meeting Calendar, Sitting Fees Applicable, Sitting Fees, Attendance Details, Agenda Approval, Notice, Agenda Summary, Agenda Details, Minutes, Minutes Extract, Followup, Followup Summary, Followup by Department and Governance Matrix.
- The header at the top of each screen shows "Name | Role" and the links "Alerts", "Change Password" and "Logout".

The path of a meeting

1. Set up the committee and the meeting.
2. Enter the agenda items.
3. The Manager decides on the items that wait for the Manager.
4. You decide on the items that wait for you.
5. Finalize the agenda.
6. Send the notice (any time after the meeting is set up).
7. Record the attendance.
8. Update the minutes.
9. Finalize the minutes.
10. Confirm the minutes.
11. Follow up.

Each stage is described in "From meeting to minutes" in the Overall manual.

Agenda Status words (the column "Agenda Status" on Agenda Entry)

| Agenda Status | What it means |
|---|---|
| Agenda Creation | A new item of a User that waits for the Managers of its department. |
| Manager Approved | A Manager approved the item, and it waits for the Controller. A Manager's own new item and a User's item that goes straight to the Controller show this status too. |
| Controller Approved | The Controller approved the item. It goes to the minutes when the agenda is finalized. The Controller's own new item shows this status too. |
| Manager Rejected | A Manager rejected the item. |
| Controller Rejected | The Controller rejected the item, or Agenda Finalize rejected it because it was still waiting. |

Meeting status labels on the Dashboard (the colour is never the only sign; the label always has its words)

| Label | Colour | When it shows |
|---|---|---|
| Minutes finalised | Grey | The minutes of the meeting are finalised |
| Minutes confirmed | Grey | The minutes of the meeting are confirmed |
| Minutes pending | Red | The meeting date has passed and the minutes are not finalised or confirmed |
| Agenda finalised | Green | The agenda is finalised and the meeting date has not passed |
| Submission closed | Orange | The date in "Submit agenda by" has passed and the agenda is not finalised |
| Open for submission | Blue | Anything else |

Minutes status words ("Minutes status" in the Minutes report)

| Minutes status | What it means |
|---|---|
| Draft (not finalised) | The minutes are still being updated. A bordered note marks a draft. |
| Finalised | You have finalised the minutes (Finalize Minutes, "Minutes Finalized"). |
| Confirmed | You have confirmed the minutes (Minutes Confirmation, "Minutes confirmed."). |

Followup status words and labels

| Word or label | What it means |
|---|---|
| Pending | The followup is not confirmed. A followup that you have reopened is Pending too. |
| Confirmed | You have confirmed the followup. It is final until you reopen it. The Action Items card never lists a confirmed followup. |
| Overdue (red label beside the Due date) | The due date is before today and the item is not complied with or confirmed. |
| Reopened (orange label beside the Due date) | You reopened the item. It stands after "Overdue" when the date has also passed. |

The standard settings

- User ID: at most 12 characters (the standard setting).
- Password: at least 8 and at most 64 characters (the standard setting), with a capital letter, a small letter, a number and a sign. You choose a new one at your first sign-in and after a reset.
- Session: BMMS ends it after 10 minutes without a click (the standard setting).

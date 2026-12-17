# BMMS Manager Manual

- Audience: Manager role
- Version: filled in at export
- Date: filled in at export

## What you can and cannot do

You look after the agenda items of your departments. You enter new items and change the items of your departments on
Agenda Entry, you approve or reject the items that wait for a Manager, and you read the agenda and minutes reports of
your departments. The Controller decides on the items after you, and runs the meetings and the minutes. If you open a
screen that your role does not use by its address, BMMS shows "Access denied".

In the table, "Can" means you use the screen and may change data on it, "Read only" means you may look but cannot
change anything, and "Cannot" means your role has no access to it.

| Task | You | Note |
|---|---|---|
| Sign in and change your own password | Can | Change Password is in the header. |
| Dashboard | Can | You see the meetings, the alerts and the action items of your departments, and you can change the action text of an item of your department. |
| Agenda Entry | Can | You enter items for your departments and change the items of your departments and the items you entered. Only the Controller deletes items. |
| Approve or reject agenda items (on the Dashboard) | Can | The items of your departments that wait for a Manager, never your own. |
| Agenda Finalize | Cannot | The Controller does this. |
| Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag, Attendance (Master menu) | Cannot | Only the Controller uses these screens. |
| Notice and Send Mail (Reports menu) | Cannot | The Controller uses these screens. |
| Update Minutes, Finalize Minutes, Minutes Confirmation (Minutes menu) | Cannot | The Controller uses these screens. |
| Followup | Cannot | The Controller changes followups. Executive reads them. |
| Reports (Reports menu) | Can | Agenda Summary, Agenda Details, Minutes and Minutes Extract, for your departments. The Minutes reports show finalised and confirmed minutes only. |
| Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master (Master menu) | Cannot | The Admin uses these screens. |
| The Admin menu: Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Reset Database | Cannot | The Admin uses these screens. |
| Governance Matrix | Cannot | The Controller and the Admin read it. |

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

Purpose: the first screen after you sign in. It shows the items that wait for your approval, the meetings with the
state of the agenda items of your departments, your alerts, your action items and the Approve and Reject
buttons.

Summary cards (at the top of the page, above My approvals): three cards.

- "Items of my departments in progress": the items of your departments in the scheduled meetings that are not yet
  approved or rejected. With one department, or when you choose one in the Department drop-down, the name of the
  department takes the place of "Items of my departments", for example "HRD items in progress". The card carries
  the same sentence as the In progress heading (see below).
- "Items of my departments rejected": the same, for the items that have been rejected.
- "Unread alerts": the alerts you have not read, with the line "Your alerts, not filtered".

Under the first two a line says "Scheduled meetings, all committees", or the name of the committee you chose. The
two cards count the meetings in the Scheduled list only, and each equals the total of its column in the Scheduled
list for the same choice. They follow the Committee drop-down and the Department drop-down. Because they count
every item of your departments, "Items in progress" can be larger than the number of items that wait for you. A
count that BMMS cannot read shows a dash, never 0 (a screen reader says "count not available"), with the line "The
counts could not be loaded. Reload the page to try again." or "The server is busy and the counts could not be
loaded. Wait a moment, then reload the page."

Fields and buttons, in the My approvals card (above the Meetings and Alerts cards, the full width of the page):

- The title is "My approvals (n)", where n is the number of items that wait for your approval.
- The list holds the items that wait for your approval, of meetings whose agenda is open and whose date has not
  passed: the items of your departments that wait for a Manager, except the items you entered yourself. Every active
  Manager of the department sees the same items, and any one of them may approve or reject; whoever decides first
  decides (see "Alerts and mails you receive"). It does not matter who entered the item or who that person reports to.
  You see only the items you may approve. The newest meeting is first; 10 items to a page, with page links under
  the list.
- The columns are Item (the agenda number as a link, with the short text under it), Committee, Meeting (the meeting
  number and under it its date) and Department.
- The card follows the Committee drop-down and the Department drop-down of the Meetings card.
- When nothing waits for you it says "Nothing is waiting for your approval."

Fields and buttons, in the Meetings card:

- Committee drop-down: "All committees" first, then the active committees. It narrows both lists, the first two
  summary cards, the My approvals card and the Action Items card.
- Department drop-down: shown only when you look after two or more departments. "All my departments" comes
  first, then your departments. With one department there is no drop-down. It narrows the My approvals card, the
  Action Items card, the summary cards and the counts, including Waiting for me.
- The subtitle "Departments: [list of your departments]" (with one department, "Department: [name]").
- The card title: "Meetings, items of my departments", or "Meetings, [department] items" when you have
  chosen one department (or have only one).
- Scheduled: every meeting that has not been held yet, the earliest first. A meeting dated today is
  still here until the end of the day.
- Completed (last 10): the ten latest meetings that have been held, the newest first. A completed
  meeting is listed only when it has items of your department or departments.
- The columns are Meeting (the committee and, under it, "No" and the meeting number), Meeting date (with
  the time), Submit agenda by, Status, Items, Approved, Rejected and In progress, and, in the Scheduled list only,
  Waiting for me. The counts cover the items of the departments you have chosen: Items (all of them), Approved
  (approved by the Controller), Rejected (rejected by you or the Controller) and In progress (still waiting for
  approval, with you or with the Controller). In progress counts every such item of your departments, also an item
  that waits for another Manager or for the Controller, and the items of a meeting whose date has passed. Rest the
  pointer on the heading to read: "Items not yet approved or rejected. For a Manager this includes items waiting for
  someone else; 'Waiting for me' is the part waiting for you." Waiting for me
  is the number of items of that meeting that wait for your own approval now (in a meeting whose agenda is open and
  whose date has not passed); it is empty where nothing waits for you and it is shown in bold. So In progress can be
  larger than Waiting for me.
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
2. To look at one of your departments, choose it in the Department drop-down. Choose "All my
   departments" to go back.
3. To decide an item that waits for you, click its agenda number in My approvals. The Agenda Alert panel opens. If
   you have an alert about the item, it is marked read and the number in the header "Alerts (n)" goes down (only
   your own alert is marked). Read the item, add your comment if you wish, then press Approve or Reject. Approve and
   Reject are shown only when the item waits for your approval, the agenda is open and the meeting date has not
   passed. When you open an item you may not decide (for example an item you entered yourself, or one that another
   Manager of your department has already approved or rejected), it is shown read-only, without Approve and
   Reject. If another Manager decides the item while your panel is open, pressing Approve or Reject says "You cannot
   approve or reject this agenda item at its current stage ([status name]). Reload the Dashboard to see its current
   state." and nothing is saved; reload the Dashboard.
4. After you approve or reject an item in its panel, My approvals, the Waiting for me counts, the Alerts card and
   the counts in the Meetings card are read again, and the item leaves My approvals.

Messages and what to do:

- "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the
  agenda is finalized.": you opened an item that was sent to you, but its meeting date has passed. The message is
  inside the panel, just above the buttons Close and "Remove from my list", and Approve and Reject are not shown.
  Such an item is not listed in My approvals and is not counted in Waiting for me; it still counts in In progress until
  the agenda is finalized.
- "Whether you may approve this item could not be checked, so it is shown read-only. Close it and open it again.":
  press Close and open the item again.
- "The item could not be checked, so nothing was changed. Try again.": you pressed Approve or Reject and nothing was
  saved; press the button again.
- "The item was approved. No Controller has a valid e-mail address, so no Controller was sent the mail." (the second
  sentence can also follow "The item was approved, but the mail could not be sent.", before "If it happens again, tell
  your Admin."),
  in the warning colour: the item is approved and now waits for the Controller, but none of the active Controllers
  has an e-mail address BMMS can use, so no Controller got the mail. Ask the Admin to set a valid e-mail address for
  the Controllers in User Master.
- "Nothing is waiting for your approval.": nothing was sent to you for approval for your choice of committee and
  department.
- "The approvals could not be loaded. Reload the page to try again." or "The server is busy and the approvals could
  not be loaded. Wait a moment, then reload the page.": reload the page. "The approvals are not available: your
  account is not active. Sign in again.": sign in again. "The approvals cannot be shown for this choice. Choose All
  committees." (with two or more departments: "... Choose All committees or All my departments."): the committee
  you chose can no longer be used, for example because it is no longer active; choose "All committees" (or "All my
  departments"). The summary cards, the Action Items card and the Meetings card say the same in their own words, for
  example "The counts cannot be shown for this choice. Choose All committees." and "The action items cannot be shown
  for this choice. Choose All committees."
- When My approvals cannot be loaded, or cannot be shown for your choice, the title reads "My approvals (-)" with a
  dash in place of the number (a screen reader says "count not available"). The title keeps its number when you
  open or close an alert or an action item.
- "No scheduled meetings." or "No completed meetings.": there is nothing in that list for your choice.
- "The meeting list is not shown for this choice. Choose All committees or All my departments.": choose one
  of those two entries. With one department, the text ends "Choose All committees."
- "The meeting list could not be loaded. Reload the page to try again.": reload the page. Your alerts and
  action items are still shown, and the drop-downs are hidden until the list loads.
- "The server is busy and the meeting list could not be loaded. Wait a moment, then reload the page."
- "The meeting list is not available: your account is not active. Sign in again."

Alerts card: the links Recent | Unread | All choose what is listed; the one you are looking at is in bold.
Recent (shown first) lists every alert you have not read and the alerts you have read in the last 7 days.
Unread lists only the alerts you have not read. All lists every alert that is not removed from your list.
The card shows 10 alerts to a page. The "Alert" column holds the link, with the alert type, committee,
department and the person ("by [Name]") on a smaller line under it; rest the pointer on the name to see
the login ID. Where the person is not known the line ends with "by -". The "Date" column holds the date
of the event (the day of a decision, or of an edit) and, under it, the time. You do not see the alerts of Manager
decisions (Manager Approved, Manager Rejected), except the handled alerts and "New item by another Manager" (see
below). The card says "No alerts." when there is nothing to list. The header shows "Alerts (n)",
the alerts you have not read; it changes after you press Approve, Reject or "Remove from my list", open an
alert or click one of the three links. If BMMS cannot read the number, the header shows "Alerts" without a
number. "Remove from my list" in an alert's panel removes the alert from your list only; if the item is
edited later, the alert comes back, unread. If the alerts cannot be loaded the card says "The alerts could
not be loaded. Reload the page to try again." (or "The server is busy and the alerts could not be loaded.
Wait a moment, then reload the page.", or "The alerts are not available: your account is not active. Sign
in again.").

Handled alerts: when another Manager of your department approves or rejects an item that was waiting for you too,
your alert of that item is handled. It is listed under All only (not under Recent or Unread), in grey, and under
the alert type line it says "Handled by [Name (login)] on [dd-MMM-yyyy]", with the name and login of the Manager who
decided and the day. Two other lines can stand there: "No longer Manager of the department ([dd-MMM-yyyy])", when you
stopped being a Manager of that department while the item was waiting, and "Item moved to another department
([dd-MMM-yyyy])", when the Controller moved the item to another department. The date in the Date column is the day
it was handled. A handled alert is never counted in the header "Alerts (n)" or in the Unread alerts card. You can
still open it: the Agenda Alert panel shows the same line and no Approve or Reject. "Remove from my list" works on it
as on any alert. A "Handled by" alert never becomes live again. The other two can: if the Controller moves the item
back to your department, or if you become a Manager of the department again while the item still waits for a
Manager, the alert is listed again as an ordinary, unread alert.

New item by another Manager: when another Manager of your department enters a new item, you get an unread alert of
the type "New item by another Manager". It is listed under Recent, Unread and All and counted in the header
"Alerts (n)" until you read it. Click it to open the item in the Agenda Alert panel. The panel is read-only for you:
there are no Approve and Reject buttons, because the item waits for the Controller, not for a Manager. You can press
Close, or "Remove from my list" to take the alert off your list. If the item is edited later, the alert comes back,
unread. After the Controller approves or rejects the item, the same alert reads "Controller Approved" or "Controller
Rejected", unread. The Manager who entered the item gets no "New item by another Manager" alert for it; that Manager
gets the alert of the Controller's decision. If you are no longer a Manager of the department, a "New item by another
Manager" alert of that department that you already have stays on your list until you read it or remove it from your list.

Action Items card: the newest meeting is first. It has a "Due date" column; when the date is before today
and the item is not complied with or confirmed, a red "Overdue" label stands beside it. The links Show All |
Read | Unread narrow the list; the one you are looking at is in bold and stays chosen when you open an item
or go to another page. An item in bold is one you have not opened yet. You see the action items of your
departments whose minutes are finalised or confirmed; you no longer see items of another department or
items whose minutes are still open. You can change the action text of an item of your departments. If the
action items cannot be loaded the card says "The action items could not be loaded. Reload the page to try
again." (or "The server is busy and the action items could not be loaded. Wait a moment, then reload the
page.", or "The action items are not available: your account is not active. Sign in again.").

To change the action text, open the item: the Action Item Details panel shows Submit and Cancel. Press Submit to
save. The panel closes, the list is read again (the link you chose, Show All, Read or Unread, and your Committee
and Department choices stay) and BMMS says "The action text was saved." If the item is not one of your
departments, or its minutes are no longer finalized, BMMS says "You cannot change this action item: it is not an item
of your departments, or its minutes are not finalized. Nothing was saved." If the item was removed in the meantime,
BMMS says "This action item no longer exists. Nothing was saved." If the text could not be saved, the panel stays open with your text and says
so on a line above the buttons: "The action text could not be saved. Nothing was saved. Try again." or "The server
is busy and the action text could not be saved. Nothing was saved. Wait a moment, then try again.", or "The text
is too long. Shorten it or attach the document as a file." Press Submit again. If your account is not active BMMS
says "Your account is not active. Nothing was saved. Sign in again."

The card never lists a confirmed followup. A pending item that the Controller reopened has an orange "Reopened"
label in the Due date column, after "Overdue" when its date has also passed. Under the action text the panel shows
one grey line: "Reopened by [name (login)] on [date and time]: [reason]", "Confirmed by [name (login)] on [date and
time]" or "Confirmed (before history)"; a long reason wraps. If an item was confirmed after the card was read or
after you opened the panel, the panel shows the text to read, the line "This followup is confirmed and can no longer
be changed." and Close only. If you press Submit on such an item, BMMS says "This followup is confirmed and can no
longer be changed. Nothing was saved." inside the panel, which stays open to read with the saved text and the status
line.

The Committee drop-down narrows the Meetings card, the first two summary cards, My approvals and the Action Items
card. The Department drop-down (if you have it) narrows the same four. Your Alerts card is your own list for every
committee; it says "Your own alerts, for every committee. The filters at the top do not apply." The Unread alerts
card follows no drop-down either.

The Agenda Alert panel and the Action Item Details panel fit a narrow window: below about 720 pixels the
labels sit above the fields. On a window 1240 pixels wide or narrower the cards stack one under the other; from
1241 pixels wide the Meetings card and the Alerts card stand side by side.

![Dashboard as a Manager with two departments](images/manager-dashboard-two-departments.png)

![Dashboard as a Manager, the three summary cards and the Committee and Department drop-downs](images/manager-dashboard-summary-cards.png)

![Dashboard as a Manager, My approvals card with items waiting and the Waiting for me column](images/manager-dashboard-my-approvals-waiting.png)

![Agenda Alert panel as a Manager, item of a meeting whose date has passed, message above the buttons](images/manager-agenda-alert-panel-date-passed.png)

![Dashboard as a Manager, Alerts card under All with greyed handled alerts and their lines](images/manager-dashboard-alerts-handled.png)

![Agenda Alert panel as a Manager, opened from a handled alert, the line "Handled by" and no Approve or Reject](images/manager-agenda-alert-panel-handled.png)

![Dashboard as a Manager, Alerts card with an unread "New item by another Manager" alert](images/manager-dashboard-alert-new-item-by-another-manager.png)

![Agenda Alert panel as a Manager, opened from a "New item by another Manager" alert, read-only with Close and Remove from my list, no Approve or Reject](images/manager-agenda-alert-panel-new-item-by-another-manager.png)

In this panel, for an item another Manager entered, the line under "Manager's comment" names that Manager and the time the item was saved (such an item is saved as approved by that Manager). The box is empty when that Manager wrote no comment.

### Agenda Entry (your departments)

Your departments are the departments of which you are an active Manager. If you are a Manager of one department only,
that department is yours; if you are a Manager of several, they all are. BMMS reads them every time you open or save
something, so a change made by the Admin applies at once.

Purpose: you enter agenda items for your departments and change the items of your departments.

Who sees it: the User, the Manager and the Controller. Open it with "Agenda Entry" in your menu. The page is headed
"Agenda Entry" and its breadcrumb reads "Agenda / Agenda Entry".

Fields and buttons in the strip above the list:

- Committee Name: "- Select -" first, then the committees. Choose the committee first.
- Meeting No: it fills when you choose a committee. When you choose a meeting, the list under it shows the items of
  that meeting.
- Department: "All my departments" (chosen when the page opens), then each of your departments. Your home department is
  marked "(home)" and a department that is no longer active is marked "(inactive)".
- Add: starts a new item.

The card above the list says "Items of your departments and the items you entered." When you choose one department in
Department it says "Items of [department]." instead. When a committee is chosen, the note names the meeting shown in
Meeting No, for example "Items of your departments and the items you entered for Meeting No [no] of [committee]." The
list shows the items of the
department you chose (with "All my departments", the items of all your departments) and the items you entered
yourself, with the columns Entered by and Department Name. When you choose one department, the list shows the items of that
department only; items you entered in your other departments are not listed until you choose "All my departments".

Committee Name has "- Select -" first, then the committees; choose the committee first. Meeting No fills when you choose
a committee, and when you choose a meeting the list shows the items of that meeting. The card "Agenda items in this
meeting" has the columns S.No., Meeting No, Agenda No, Subject No, Department Name, Subject Type Name, Entered by, Short
Text and Agenda Status, and at the end of each row the pencil icon (Edit). Click the heading of Agenda No, Subject No,
Department Name, Subject Type Name, Entered by, Short Text or Agenda Status to sort the list by that column. Entered by
is the name of the person who entered the item; Department Name is the department of the item. When nothing is
listed the card says "No such records found". An item without a subject number shows Subject No empty. You have no
Delete button: only the Controller deletes items.

Fields and buttons, in the form (after Add, or after Edit):

- Committee Name, Meeting No and Meeting Date: your choice, shown in boxes you cannot change.
- Agenda No: "Assigned on Save" for a new item. When you open an item with Edit, it shows the number of the item.
- Subject No: you cannot type in this box. The Controller sets the subject number.
- Department: the drop-down with your active departments, or your department shown in a box (see the third step under "Steps" below).
- Subject Type: choose it from the drop-down, "- Select -" first. It is required.
- Short Text: type it in the box. It is required. The hint under it reads "Shown in the agenda list and on the
  Dashboard. Plain text only."
- Agenda Type: Entry or Upload. Entry is chosen when the form opens. With Entry you write the Agenda Text in the text
  editor. With Upload the editor is replaced by the box "Agenda text file": choose a PDF there (the note beside it
  reads "Note : Attach pdf files only."). As soon as you choose the file BMMS attaches it, and the link View opens it in
  a new window.
- Proposed Resolution: write it in the text editor.
- Files to be attached: each PDF already attached is listed as "Keep [file name]" with a tick, and its name opens the
  file. Remove the tick to leave a file out when you save. To attach another PDF, choose it under "Choose a PDF to
  attach" (the note reads "Note : Attach pdf files only."; the hint reads "Large text: attach the document as a file
  instead of pasting it. Limit 4 MB per upload, the text of this form included."). As soon as you choose the file BMMS
  attaches it; there is no button to press.
- Manager's comment: the box where you write your comment on the item. When a comment was saved, its caption reads
  "Manager's comment: [name], [dd-MMM-yyyy HH:mm]". You do not see the Controller's comment here; read it in the Agenda
  Alert panel that an alert opens on the Dashboard.
- Save (a new item) or Update (an item opened with Edit), and Cancel. Cancel closes the form and saves nothing.

Steps in the form:

1. To enter a new item, choose the Committee Name and the Meeting No and press Add (see the third step under "Steps" below). The form opens with
   the committee, the meeting and the meeting date filled in, and Agenda No "Assigned on Save".
2. Choose the Subject Type and type the Short Text. Write the Agenda Text and the Proposed Resolution, or choose Upload
   and attach the agenda text as a PDF. Attach more PDF files under "Files to be attached" if you need them.
3. Press Save. The list screen opens again with a message, and the item is in the list. A Manager's new item waits for
   the Controller: its Agenda Status shows "Manager Approved".
4. To change an item, click the pencil icon (Edit) in its row, change what you need and press Update. You can write your
   comment in "Manager's comment" before you press Update.

The Controller deletes items; you cannot, and there is no Delete button for you. You can open an item of your departments
or an item you entered. You cannot open an item after the Controller has approved or rejected it, after the meeting date,
or after the Controller has finalised the agenda of the meeting.

Steps:

1. To see one department, choose it in Department. The list is read again.
2. To change an item of a colleague, click the pencil (Edit) icon in its row and then Update. This works for an item of any of your
   departments, also an inactive one, and for the items you entered. Update never changes the item's department, its
   status or who entered it.
3. To enter a new item, choose the Committee and the Meeting and click Add. If you are an active Manager of several
   departments, the form has a Department drop-down with your active departments, your home department chosen first. If
   you are an active Manager of one department, the department is shown and cannot be changed.

Messages and what to do:

- "You can open only the agenda items of your departments and the items you entered.": you clicked Edit on an item of a
  department you are not a Manager of, and that you did not enter. Nothing was opened.
- "Not saved: you are not a Manager of that department.": the department of the new item (or of the item you update) is
  not one of your departments. Nothing was saved. Choose another department, or ask the Admin.
- "Nothing was saved. The department [department name] is inactive, so no new agenda item can be entered for it. Ask
  your Admin to activate it.": the department you chose for the new item is one of yours, but it is inactive. Nothing
  was saved. Ask your Admin to activate the department, or choose another one. When it is your only department, the
  page also shows, from the moment it opens, "You have no active department, so you cannot add agenda items. Ask your
  Admin to activate your department, or to give you another one in User Master.", so you see both lines.
- "Your departments could not be read: you may no longer be a Manager. Reload the page.": your departments cannot be
  read, so Add is disabled. The line stays on the page while you choose a committee or a meeting. Reload the page; if
  it stays, ask the Admin.
- "You have no active department, so you cannot add agenda items. Ask your Admin to activate your department, or to
  give you another one in User Master.": shown in a line of its own when none of your departments is active. BMMS checks
  again at every step on the page (Add, Save, a change of committee or meeting): when the Admin activates a department
  of yours, the line goes away at your next step, without signing in again. You cannot save a new item. Ask your Admin to activate the department, or to give you another
  one.
- A message about your earlier choice (for example after Add or Edit) goes away when you choose another committee,
  meeting or department. The message after Save or Update stays.
- "Your session is no longer valid. Please log in again.": sign in again.
- "Choose a Committee Name, then press Add.": you pressed Add before you chose a committee. Choose the committee, then the meeting.
- "No new meeting available for this Committee": the committee has no meeting you can add an item to. Choose another
  committee.
- "The meeting date has passed, so agenda items can no longer be added to this meeting.": you cannot add an item after the
  meeting date.
- "The meeting date has passed, so agenda items can no longer be edited or deleted.": you cannot open or update an item
  of a meeting whose date has passed.
- "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted.": the Controller
  has finalised the agenda. Nothing was changed.
- "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed.": the minutes of
  the meeting are finalised, so its agenda is closed. Nothing was changed.
- "The meeting or member no longer exists. Reload the page.": the meeting is no longer there. Reload the page and
  choose again.
- "This Agenda was [Approved or Rejected] by Controller": the Controller has decided on the item, so you cannot open it
  any more. If a Manager rejected the item, you read "This Agenda was Rejected by Manager" instead.
- "Only the Controller can delete agenda items. Nothing was deleted.": ask the Controller to delete the item.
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
  (green). The mails of your items are described in "Alerts and mails you
  receive".
- "No Controller has a valid e-mail address, so no Controller was sent the mail.": this sentence follows the message
  after you save a new item (also after "The agenda item was saved, but the mail could not be sent. ..."), in the
  warning colour. The item is saved. None of the active Controllers has an e-mail address BMMS can use, so no
  Controller got the mail. Ask the Admin to set a valid e-mail address for the Controllers in User Master.
- "The agenda item was saved. This item was added after the Agenda Submission Date ([date]).": the item is saved. The Agenda
  Submission Date of the meeting had passed when you saved it.
- "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin.": the item is saved
  and is in the list. Only the mail did not go out. If it happens again, tell your Admin. The sentence about the Agenda
  Submission Date can come between the first sentence and "If it happens again, tell your Admin.".
- "The agenda item was updated, but the mail could not be sent. If it happens again, tell your Admin.": your change is
  saved. Only the mail did not go out. If it happens again, tell your Admin.
- After Save or Update the list screen opens again with the message, also when nothing was saved: the form is closed and what you typed in it is not kept.

![Agenda Entry as a Manager, the list with the Entered by and Department Name columns, All my departments chosen](images/manager-agenda-entry-list.png)

![Agenda Entry as a Manager of two departments, the Department drop-down open](images/manager-agenda-entry-department-dropdown.png)

![Agenda Entry as a Manager, the Add form with the Department drop-down](images/manager-agenda-entry-add-form.png)

### Reports (Agenda Summary, Agenda Details, Minutes, Minutes Extract)

Purpose: you read the agenda and the minutes of your departments. Open a report from the Reports menu: Agenda Summary,
Agenda Details, Minutes or Minutes Extract.

On each of these four reports the Department drop-down offers "All my departments" first (chosen when the page opens), then
each of your departments, with "(home)" and "(inactive)" as in Agenda Entry. With "All my departments" the report holds the
items of all your departments; with one department, that department only. The Controller's and Management's reports are
not changed.

Each report page has the breadcrumb "Reports / [report name]" (for example "Reports / Agenda Summary") and the same page
title. The filter is in a box headed "Filter", one row for each choice, with labels that have no colon. The red * inside the
label Committee Name marks the choice you must make. Under the rows are the buttons View (the main button) and Generate.
The Print, PDF and Word versions hold the same rows as the report you generated.

Agenda Summary and Agenda Details open as a PDF; print them from the PDF viewer. Minutes and Minutes Extract open in the
report view with Print, Export to Word and Export to Pdf.

Fields and buttons, in the box "Filter":

- Committee Name: "- Select -" first, then the committees. It is required: choose it first. The choices below work
  after you have chosen a committee.
- Department: "All my departments", then your departments (see above).
- Meeting No.: choose Particular for one meeting or Between for a range. With Particular, one drop-down offers "- All -"
  first and then the meetings. With Between, two drop-downs offer the meetings, the first and the last of the range, with
  " to " between them. Agenda Summary and Agenda Details offer every meeting of the committee. Minutes and Minutes Extract
  offer the meetings whose minutes are finalised or confirmed only.
- Subject No.: choose All, or Between and then the first and the last subject number, with "To" between them. The
  subject numbers are offered after you have chosen one meeting under Particular, and you see the subject numbers of your
  departments only.
- Sort by: on Agenda Summary and Agenda Details only. It sets the order of the items inside each meeting: Agenda No
  (chosen each time the page opens), Subject No, Department or Subject Type. Department and Subject Type follow the
  Display Order the Admin keeps on Department Master and Subject Type; items of the same department or subject type
  stand in Agenda No order. BMMS does not remember your choice: the next time you open the page it is Agenda No again.
  When you change Sort by, a list already shown disappears and the yellow line "Sort order changed. Press View to list
  the items." appears: press View again to see it in the new order.
- View shows the list on the screen. Generate makes the report in a new window.

The list that View shows stands in a second box, headed "Items", under the box "Filter"; the box appears when you press
View. The list has the columns S.No., Meeting No, Meeting Date, Agenda No, Sub.No., Department Name and Agenda Short Text.
When no row fits, the list says "No such records found".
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
In Minutes and Minutes Extract you see finalised and confirmed minutes only; the draft minutes of a meeting are not
listed for you.

Steps:

1. Choose the Committee Name.
2. Choose the Department, "All my departments" or one of your departments.
3. Choose the meeting under Meeting No. (Particular or Between). Limit the subjects under Subject No. if you want to.
4. In Agenda Summary and Agenda Details, choose the order under Sort by if you want another order than Agenda No.
5. Press View to read the list, or Generate to make the report.

Messages and what to do:

- "Select committee name.": you pressed View or Generate before you chose a committee. Choose the committee.
- "No such records found": no row fits your choice. Generate shows this message and makes no report. An item that is not
  yet approved by the Controller is never listed.
- "This sort order is not available. Choose one from the Sort by list and try again.": the page sent an order that is
  not in the Sort by list. Reload the page, choose an order in Sort by and press View again.
- "No meeting of this committee has finalized minutes yet, so there are no minutes or minutes extracts to view or generate.":
  in Minutes or Minutes Extract, the committee has no meeting with finalised or confirmed minutes. The Controller
  finalises the minutes.
- "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) before viewing or generating
  the minutes or the minutes extract.": the meeting you chose has no finalised minutes yet. Ask the Controller, who
  finalises the minutes.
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

- "You are not allowed to see this report.": the department you asked for is not one of your departments (for example the
  page was open while the Admin changed your departments). Reload the page and choose again.
- "Your session is no longer valid. Please log in again.": sign in again.
- When your departments cannot be read when the page opens, the page shows one of the two messages above and View and
  Generate are disabled. Reload the page; if it stays, ask the Admin.

![Reports, Agenda Summary as a Manager of two departments, the Department drop-down](images/manager-report-agenda-summary-department.png)

![Reports, Minutes Extract as a Manager, the Filter box](images/manager-report-minutes-extract-filter.png)

You have no other screen. Change Password is described in "Signing in and your password".

## Tasks by goal

Each task below is a short list of what to do. For the detail of a screen, see its section under "Screens".

### Sign in for the first time

1. Open BMMS in your browser. On the card "Log in", type your User ID in "User ID" and the first password that your Admin gave you in "Password".
2. Press "Log in". BMMS does not open the Dashboard. It opens the screen "Change Password" at once, with one card, "Change your password".
3. Type the password you signed in with in "Old Password", your new password in "New Password" and the new password again in "Confirm Password". Follow "Password rules".
4. Press "Submit". The sign-in page opens with the message "Your password was changed. Sign in with your new password."
5. Sign in with your new password.

See "Your first sign-in" under "Signing in and your password".

### Change your password

1. Click "Change Password" in the header.
2. Type your old password in "Old Password", your new password in "New Password" and the new password again in "Confirm Password".
3. Press "Submit". BMMS says "Your password was changed. Use it the next time you sign in. Any other open session of yours has ended." You stay signed in.
4. Use the new password the next time you sign in.

See "Change your password at any time" and "Password rules" under "Signing in and your password".

### Approve or reject an item

1. On the Dashboard, look at the card "My approvals (n)". It lists the items that wait for your approval. (You can also click the link of an alert about the item.)
2. Click the agenda number of the item. The Agenda Alert panel opens.
3. Read the item and add your comment if you wish.
4. Press Approve or Reject. The item leaves My approvals.

Approve and Reject are shown only when the item waits for your approval, the agenda is open and the meeting date has not passed. See "Dashboard" under "Screens", the steps for deciding an item.

### Look at one of your departments

1. On the Dashboard, choose the department in the Department drop-down. Choose "All my departments" to go back.
2. On Agenda Entry, or on a report, choose the department in the Department drop-down in the same way.

The Department drop-down is shown only when you look after two or more departments. See "Dashboard", "Agenda Entry (your departments)" and "Reports (Agenda Summary, Agenda Details, Minutes, Minutes
Extract)" under "Screens".

### Enter a new agenda item

1. Open "Agenda Entry" in your menu. Choose the Committee Name, then the Meeting No.
2. Press Add. If you look after several departments, choose the Department in the form.
3. Choose the Subject Type and type the Short Text. Both are required.
4. Write the Agenda Text and the Proposed Resolution, or choose Upload and attach the agenda text as a PDF.
5. Press Save. The list screen opens again with a message, and the item is in the list. A Manager's new item waits for the Controller: its Agenda Status shows "Manager Approved".

See "Agenda Entry (your departments)" under "Screens".

### Change a colleague's item or an item you entered

1. Open "Agenda Entry" in your menu. Choose the Committee Name and the Meeting No. To see one department, choose it in Department.
2. Click the pencil icon (Edit) in the row of the item.
3. Change what you need. You can write your comment in "Manager's comment". Press Update.

This works for an item of any of your departments, also an inactive one, and for the items you entered. You cannot open an item after the Controller has approved or rejected it, after the meeting date, or after the Controller has finalised the agenda of the meeting. See "Agenda Entry (your departments)" under "Screens".

### Attach a PDF to an item

1. On Agenda Entry, press Add for a new item, or click the pencil icon (Edit) for an existing item.
2. Under "Files to be attached", choose the file under "Choose a PDF to attach". It must be a PDF. As soon as you choose the file BMMS attaches it; there is no button to press.
3. Press Save (a new item) or Update (an item you opened with Edit).

To leave out a PDF that is already attached, remove the tick before "Keep [file name]" before you save. To attach the agenda text itself as a PDF, choose Upload as the Agenda Type and use the box "Agenda text file". See "Agenda Entry (your departments)" under "Screens".

### See what happened to your items

1. Open "Home" in your menu to see the Dashboard.
2. In the Meetings card, read Items, Approved, Rejected and In progress for the departments you have chosen.
3. In the Alerts card, click the link of an alert about your item, for example "Controller Approved" or "Controller Rejected". The panel shows the decision and the comment.
4. On Agenda Entry, choose the Committee Name and the Meeting No and read the column Agenda Status.

See "Dashboard" and "Agenda Entry (your departments)" under "Screens", and "Alerts and mails you receive".

### Read and remove an alert

1. On the Dashboard, choose Recent, Unread or All in the Alerts card to choose what is listed.
2. Click the link of an alert. The Agenda Alert panel (or the panel "Meeting Alert" or "Committee Alert") opens, and the alert is marked read.
3. Press Close to leave the alert on your list, or press "Remove from my list" to take it off your list.

"Remove from my list" removes the alert from your list only, and BMMS says "Removed from your list."; if the item is changed later, the alert comes back, unread. See "What to do" under "Alerts and mails you receive".

### Read a handled alert

1. On the Dashboard, choose All in the Alerts card. A handled alert is listed under All only, in grey.
2. Read the line under the alert type, for example "Handled by [Name (login)] on [dd-MMM-yyyy]". Another Manager of your department has decided the item.
3. To read the item, click the link of the alert. The Agenda Alert panel shows the same line and no Approve or Reject.
4. Press Close, or "Remove from my list" to take the alert off your list.

See "Handled alerts" under "Dashboard" in "Screens".

### Update the action text of an action item

1. On the Dashboard, find the item in the Action Items card. Use the links Show All | Read | Unread to narrow the list.
2. Open the item. The Action Item Details panel shows Submit and Cancel.
3. Change the action text and press Submit. The panel closes and BMMS says "The action text was saved."

You can change the action text of an item of your departments. See "Action Items card" under "Dashboard".

### Read a report

1. Open the Reports menu and choose Agenda Summary, Agenda Details, Minutes or Minutes Extract.
2. Choose the Committee Name, then the Department ("All my departments" or one of your departments).
3. Choose the meeting under Meeting No. (Particular or Between). Limit the subjects under Subject No. if you want to.
4. In Agenda Summary and Agenda Details, choose the order under Sort by (Agenda No, Subject No, Department or Subject Type) if you want another order than Agenda No.
5. Press View to read the list, or Generate to make the report. If you change Sort by after View, press View again.

Agenda Summary and Agenda Details open as a PDF; print them from the PDF viewer. Minutes and Minutes Extract open in the report view with Print, Export to Word and Export to Pdf. In Minutes and Minutes Extract you see finalised and confirmed minutes only, in Subject No order. The four reports list only the items approved by the Controller. See "Reports (Agenda Summary, Agenda Details, Minutes, Minutes Extract)" under "Screens".

### Sign out

Click "Logout" in the header. BMMS ends your session and opens the sign-in page. See "Sign out" under "Signing in and your password".

## Alerts and mails you receive

Approval of items is shared by all the active Managers of a department. The Reporting Person of the person who entered
the item does not decide, and the Admin does not approve items.

How an alert reads: on the Dashboard each alert is a link, for example "Agenda ([no])", with a smaller line under it:
"[alert type] | [committee] | [department] | by [name]". A part with nothing to show is left out: an alert about a
meeting or a committee has no department. The alert types you can meet are Creation (a User's new item that waits
for a Manager, or a meeting or a committee that was created), Controller Approved, Controller Rejected, New item by
another Manager and Updated (a meeting or a committee that was changed). You do not see the alerts of type Manager
Approved and Manager Rejected, except the handled ones.

Alerts:

- When a User enters a new item for your department and it waits for a Manager, every active Manager of the
  department gets an unread alert of the type "Creation". You do not get an alert for an item you entered yourself.
- When you are made a Manager, a department is added to you, or your account is activated again, you get the
  alerts of the items of your departments that are waiting for a Manager (only items of meetings whose agenda is
  open and whose date is today or later).
- When one Manager decides an item, the alerts of the other Managers of the department are handled (see "Handled
  alerts" above): they stay in the All list, in grey, with "Handled by [Name (login)] on [dd-MMM-yyyy]".
- When you approve an item, the Controllers and the person who entered the item get an unread alert "Manager
  Approved", and the item waits for the Controller. When you reject an item, the person who entered it gets an unread
  alert "Manager Rejected". You do not see these two alerts yourself.
- When you enter a new item as a Manager, the other active Managers of the item's department get an unread alert of the
  type "New item by another Manager", also those whose home department is another one. You get no alert for your own
  item; you get one when the Controller approves or rejects it. When another Manager enters a new item for your
  department, you get this alert: see "New item by another Manager" above.
- When the Controller approves or rejects an item that you decided or entered, your alert reads "Controller
  Approved" or "Controller Rejected", unread, and you get the mail of that decision. A Manager whose alert of the item
  was handled gets neither. What you do with a "Controller Rejected" alert: open it to read the decision and the
  comment. If the item is still needed, enter a new item or ask the Controller.
- When the Controller enters a new item for a department that is your home department, you get an alert "Controller
  Approved" about it (the Controller's item is saved as approved by the Controller), and no mail.
- When the Controller finalises the agenda of a meeting, each item that is still waiting is rejected by the Controller.
  Where you have a live alert of such an item, it reads "Controller Rejected", unread, and you get the mail
  "Agenda ([no]) has been rejected by Controller on agenda finalized".
- When someone else changes an item that waits for a Manager and you have a live alert of it, the alert comes back
  unread. It does not come back when you save the change yourself, or when the saved item is the same as before.
- When the Controller creates or changes a meeting or a committee, you get an alert of the type
  "Creation" or "Updated". Its link reads "Meeting ([committee code]-[meeting no])" or "Committee ([code])". The person
  who saved gets no alert.
- When the Controller saves the minutes of a meeting (Update Minutes, Save minutes), the alerts about the agenda items
  of that meeting leave your Alerts card, also under All. Finalising the agenda does not remove them.
- When you stop being a Manager of a department (the Admin changes your role, takes the department away or deactivates
  you), your waiting alerts of that department show "No longer Manager of the department ([dd-MMM-yyyy])". The Admin is
  told how many were closed and that the other Managers of the department still have them.
- When the Controller moves an item to another department (the Controller edits the item in Agenda Entry), what you
  see depends on where the item was. The difference is who may decide it afterwards.
  - (i) The item waits at the Manager step (a User's item that no Manager has decided): the alerts of the old
    department's Managers show "Item moved to another department ([dd-MMM-yyyy])", except for a Manager who is also a
    Manager of the new department, whose alert stays live. The active Managers of the new department get an ordinary
    unread alert of the type "Creation", and any one of them may approve or reject the item. If the Controller moves
    the item back, those alerts become live again.
  - (ii) The item is a Manager's new item (it waits for the Controller): the other Managers of the old department get
    the same line "Item moved to another department ([dd-MMM-yyyy])" (except a Manager of both departments), and the
    other Managers of the new department get the alert "New item by another Manager". That alert is read-only: no
    Manager decides this item, the Controller does.

Action items are not alerts. They are listed on the Action Items card, not on the Alerts card. A Followup decision in
the minutes gives an action item to the person who entered the agenda item (to the active Controllers when that
person is not active). When the Controller finalises the minutes of a meeting, the action items of the meeting are
given to every active user except the Admin role. Being given an action item does not decide what you see: the
Action Items card shows the items of your departments (see "Action Items card" under "Dashboard").

Mails (an agenda, meeting or committee mail is addressed to the person who acted, and you receive it by blind copy; a
person without a mail address gets the alert and no mail):

- When a User enters a new item that waits for a Manager, the "has been Created" mail goes to every active Manager of
  the department. If the department had no active Manager and the Admin has set System Settings to send such items
  to the Controller, the mail goes to the Controllers instead and says "Sent to the Controller: the department had
  no active Manager."
- When you enter a new item as a Manager, the "has been Created" mail goes to you; your Reporting Person and the
  Controllers get it by blind copy, each address once. The other Managers of the department get the alert, not this
  mail. If BMMS cannot read the Controllers' addresses, the item is saved and the page says "The agenda item was
  saved, but the mail could not be sent. If it happens again, tell your Admin."
- When another Manager of your department approves or rejects an item, you also get the mail of that decision
  ("Agenda ([no]) has been approved by Manager" or "has been rejected by Manager").
- When the Controller approves or rejects an item that you decided or entered, you get "Agenda ([no]) has been
  approved by Controller" or "has been rejected by Controller". After one Manager has decided, the Managers whose
  alerts were handled get no later mail about that item.
- When someone else changes an item that waits for a Manager, you get "Agenda ([no]) has been Updated". When you
  edit an item that another Manager of your department entered, or that Manager edits yours, you get no "has been
  Updated" mail for it while it waits for the Controller.
- When the Controller saves a meeting or a committee: "Meeting ([no]) has been Created" or "has been
  Updated", and "Committee ([code]) has been Created" or "has been Updated".
- When the Admin resets your password and your account is active: "Your password has been reset to default password".

BMMS sends no mail for minutes, attendance or an action item that is overdue.

What to do: click the link of an alert to read it. For an item, the Agenda Alert panel opens. Approve and Reject are
shown only when the item waits for your approval, the agenda is open and the meeting date has not passed. Otherwise
the panel is read-only, with the buttons Close and "Remove from my list". For a meeting or a committee, the panel
"Meeting Alert" or "Committee Alert" shows the details, with the same two buttons. Opening an alert marks it
read. "Remove from my list" takes the alert off your list only; if the item is changed later, the alert comes back,
unread. If the item no longer exists, BMMS says "This item no longer exists."

## Common problems

| Message or symptom | Cause | What to do |
|---|---|---|
| "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." | The User ID or the password is not right, or sign-in is paused after 5 failed tries in a row. | Both boxes are cleared. Type them again. Remember that the User ID is case sensitive. If sign-in is paused, wait 15 minutes. If you do not know your password, see "If you forget your password". |
| "Your account is inactive. Contact your Admin." or "Your access has changed. Please sign in again." | Your account was made inactive, or your role or your departments were changed. BMMS ended your session. | For the first message, contact your Admin. For the second, sign in again. |
| "Please enter the correct old password." | The old password is not right, or sign-in is paused after 5 failed tries in a row. | Type it again in "Old Password". Each wrong old password counts as a failed try; if sign-in is paused, wait 15 minutes. |
| "The new password must have at least 8 characters." | The new password is too short. | Use a longer password. See "Password rules". |
| You pressed Save or Update, the list screen opened again and what you typed is gone | After Save or Update the list screen opens again with the message, also when nothing was saved: the form is closed and what you typed in it is not kept. | Read the message above the list. If the item was not saved, press Add and enter it again, or open it again with Edit. |
| "The meeting date has passed, so agenda items can no longer be added to this meeting." or "The meeting date has passed, so agenda items can no longer be edited or deleted." | The date of the meeting has passed. | You cannot add an item after the meeting date, and you cannot open or update an item of a meeting whose date has passed. |
| "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted." | The Controller has finalised the agenda. Nothing was changed. | You cannot add, change or delete an item of this meeting now. |
| "You cannot approve or reject this agenda item at its current stage ([status name]). Reload the Dashboard to see its current state." | The item changed stage while your panel was open (for example another Manager decided it). Nothing was saved. | Reload the Dashboard. |
| "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized." | The item was sent to you, but its meeting date has passed. The message is inside the panel, just above the buttons Close and "Remove from my list", and Approve and Reject are not shown. | Nothing can be decided on the item now. It will be rejected when the agenda is finalized. |
| "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin." (or "The agenda item was updated, but ...") | The item is saved and is in the list. Only the mail did not go out. | If it happens again, tell your Admin. |
| "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." | On Agenda Entry: your role was changed while you were signed in, or your account no longer has the Manager role. Nothing was changed. | Sign in again. If the message comes back, ask your Admin to check your role. |
| "Access denied" with the line "Your role does not have access to this page." | Your role does not use that page. | Press "Back to home" to return to the Dashboard. If you need the page, ask your Admin. |

For other messages, see the Messages table of the screen concerned.

## Quick reference

Your menu and screens

- Your menu has "Home" (the Dashboard), "Agenda Entry" and "Reports". The Reports menu has Agenda Summary, Agenda Details, Minutes and Minutes Extract.
- The header at the top of each screen shows "Name | Role" and the links "Alerts", "Change Password" and "Logout".
- Your screens are the Dashboard, Agenda Entry, the four reports and Change Password. You have no other screen.

My approvals and Waiting for me

- "My approvals (n)" is a card on the Dashboard. It lists the items that wait for your approval, where n is their number: the items of your departments that wait for a Manager, never your own.
- "Waiting for me" is a column in the Scheduled list of the Meetings card: the number of items of that meeting that wait for your own approval now. It is empty where nothing waits for you.
- "In progress" counts every item of your departments that is still waiting, also an item that waits for another Manager or for the Controller. It can be larger than "Waiting for me".
- "All my departments" is the first choice of the Department drop-down (on the Dashboard, only when you look after two or more departments, and on Agenda Entry and the four reports).

Agenda Status words (the column "Agenda Status" on Agenda Entry)

| Agenda Status | What it means |
|---|---|
| Agenda Creation | A new item of a User that waits for the Managers of its department. |
| Manager Approved | A Manager approved the item, and it waits for the Controller. A Manager's own new item and a User's item that goes straight to the Controller show this status too. |
| Controller Approved | The Controller approved the item. It goes to the minutes when the agenda is finalized. |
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

Minutes status in the Minutes reports (you see finalised and confirmed minutes only; the draft minutes of a meeting are not listed for you)

| Minutes status | What it means |
|---|---|
| Finalised | The Controller has finalised the minutes. |
| Confirmed | The Controller has confirmed the minutes. |

Followup status words and labels (Action Items card)

| Word or label | What it means |
|---|---|
| Pending | The followup is not confirmed. A followup that the Controller has reopened is Pending too. |
| Confirmed | The Controller has confirmed the followup. It is final until the Controller reopens it. The Action Items card never lists a confirmed followup. |
| Overdue (red label beside the Due date) | The due date is before today and the item is not complied with or confirmed. |
| Reopened (orange label beside the Due date) | The Controller reopened the item. It stands after "Overdue" when the date has also passed. |

The standard settings

- User ID: at most 12 characters (the standard setting).
- Password: at least 8 and at most 64 characters (the standard setting), with a capital letter, a small letter, a number and a sign. You choose a new one at your first sign-in and after a reset.
- Session: BMMS ends it after 10 minutes without a click (the standard setting).

# BMMS User Manual

- Audience: User role
- Version: filled in at export
- Date: filled in at export

## What you can and cannot do

You enter agenda items for your department, change the items you entered while they still wait for approval, and read
the Dashboard. A Manager or the Controller decides on your items; you do not approve or reject items. If you open a
screen that your role does not use by its address, BMMS shows "Access denied".

In the table, "Can" means you use the screen and may change data on it, "Read only" means you may look but cannot
change anything, and "Cannot" means your role has no access to it.

| Task | You | Note |
|---|---|---|
| Sign in and change your own password | Can | Change Password is in the header. |
| Dashboard | Can | You see the meetings, the alerts and the action items of your own department, and you can change the action text of an item of your department. |
| Agenda Entry | Can | You enter items and change the items you entered, until a Manager or the Controller decides on them. Only the Controller deletes items. |
| Approve or reject agenda items (on the Dashboard) | Cannot | Only the Manager and the Controller decide. The panel of an alert is read-only for you. |
| Agenda Finalize | Cannot | The Controller does this. |
| Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag, Attendance (Master menu) | Cannot | Only the Controller uses these screens. |
| Notice and Send Mail (Reports menu) | Cannot | The Controller uses these screens. |
| Update Minutes, Finalize Minutes, Minutes Confirmation (Minutes menu) | Cannot | The Controller uses these screens. |
| Followup | Cannot | The Controller changes followups. Executive reads them. |
| Reports (Reports menu) | Cannot | You have no Reports menu. |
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
BMMS says "The action text was saved." If the item is not one of your department, or its minutes are no longer finalized, BMMS says "You cannot change this
action item: it is not an item of your departments, or its minutes are not finalized. Nothing was saved." If the item
was removed in the meantime, BMMS says "This action item no longer exists. Nothing was saved." If the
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

![Dashboard as the User, Alerts card and Action Items card with an Overdue item](images/user-dashboard.png)

### Agenda Entry

Purpose: you enter agenda items for a meeting of a committee, and you change an item you entered while it still waits
for approval. Only the Controller deletes items.

Who sees it: the User, the Manager and the Controller. Open it with "Agenda Entry" in your menu. The page is headed
"Agenda Entry" and its breadcrumb reads "Agenda / Agenda Entry".

Fields and buttons, in the list screen:

- Committee Name: "- Select -" first, then the committees. Choose the committee first.
- Meeting No: it fills when you choose a committee. When you choose a meeting, the list under it shows your items of
  that meeting.
- Add: starts a new item.
- The card "Agenda items in this meeting" says "Items you entered for Meeting No [no] of [committee].", for the meeting
  shown in Meeting No (before you choose a committee: "Items you entered."). The columns are S.No., Meeting No, Agenda No,
  Subject No, Department Name, Subject Type Name, Entered by, Short Text and Agenda Status, and at the end of each row
  the pencil icon (Edit). Click the heading of Agenda No, Subject No, Department Name, Subject Type Name, Entered by,
  Short Text or Agenda Status to sort the list by that column. An item without a subject number shows Subject No empty.
  When you have no item in the meeting the card says "No such records found".
- You have no Delete button: only the Controller deletes items.

Fields and buttons, in the form (after Add, or after Edit):

- Committee Name, Meeting No and Meeting Date: your choice, shown in boxes you cannot change.
- Agenda No: "Assigned on Save" for a new item. When you open an item with Edit, it shows the number of the item.
- Subject No: you cannot type in this box. The Controller sets the subject number.
- Department: your department. You cannot change it.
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
- You have no comment boxes. The Manager's comment and the Controller's comment are not shown to you here; read them in
  the Agenda Alert panel that an alert opens on the Dashboard.
- Save (a new item) or Update (an item opened with Edit), and Cancel. Cancel closes the form and saves nothing.

Steps, to add a new item:

1. Choose the Committee Name, then the Meeting No.
2. Press Add. The form opens with the committee, the meeting and the meeting date filled in, and Agenda No "Assigned on
   Save".
3. Choose the Subject Type and type the Short Text.
4. Write the Agenda Text and the Proposed Resolution, or choose Upload and attach the agenda text as a PDF. Attach more
   PDF files under "Files to be attached" if you need them.
5. Press Save. The list screen opens again with a message, and your item is in the list.

When you press Save, BMMS decides where the item goes.

Where your new agenda item goes depends on its department, not only on the person you report to:

- If the person you report to is inactive, the item is not saved (see the message "Your manager ([name]) is inactive, ..."
  under "Messages and what to do" below).
- If the person you report to is an active Controller, the item goes straight to the Controllers.
- Otherwise, if the department of the item has an active Manager, the item waits for the Managers of that department.
  Every one of them gets an alert and the "has been Created" mail, and any one of them may approve or reject it.
- Otherwise the Admin's System Settings decide ("Department without an active Manager"): either your item is not
  saved (see "Messages and what to do" below), or it is saved and sent to the Controller. In that case BMMS says
  "The agenda item was saved. Sent to the Controller: the department had no active Manager." The "has been Created" mail adds
  the same line.

Steps, to change an item you entered:

1. Choose the Committee Name and the Meeting No. The list shows your items.
2. Click the pencil icon (Edit) in the row of the item. The form opens with the item, and the button reads Update.
3. Change what you need and press Update. Update never changes the department of the item.

What you cannot do:

- Delete an item. The Controller does that.
- Open or change an item that you did not enter.
- Open an item after a Manager or the Controller has approved or rejected it. Read the decision and the comment in the
  alert on the Dashboard, and enter a new item if the item is still needed.
- Add, change or delete an item after the meeting date, or after the Controller has finalised the agenda of the
  meeting.

Messages and what to do (the message shows in the line above the screen; the messages that begin "The agenda item was saved." or
"Agenda item ... was updated." are green; a message that says nothing was saved is red):

| Message | What to do |
|---|---|
| "Choose a Committee Name, then press Add." | You pressed Add before you chose a committee. Choose the committee, then the meeting. |
| "No new meeting available for this Committee" | The committee has no meeting you can add an item to. Choose another committee. |
| "The meeting date has passed, so agenda items can no longer be added to this meeting." | You cannot add an item after the meeting date. |
| "The meeting date has passed, so agenda items can no longer be edited or deleted." | You cannot open or update an item of a meeting whose date has passed. |
| "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted." | The Controller has finalised the agenda. Nothing was changed. Ask the Controller if an item is still needed. |
| "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed." | The minutes of the meeting are finalised, so its agenda is closed. Nothing was changed. |
| "The meeting or member no longer exists. Reload the page." | The meeting is no longer there. Reload the page and choose again. |
| "Your session is no longer valid. Please log in again." | Sign in again. |
| "You can open only the agenda items you entered." | The item is not yours. Nothing was opened. |
| "This Agenda was [Approved or Rejected] by Manager" | A Manager has decided on the item, so you cannot open it any more. Read the decision and the comment in the alert on the Dashboard. If the item is still needed, enter a new item. |
| "This Agenda was [Approved or Rejected] by Controller" | The Controller has decided on the item, so you cannot open it any more. Read the decision and the comment in the alert on the Dashboard. If a Manager rejected the item, you read "This Agenda was Rejected by Manager" instead. |
| "Only the Controller can delete agenda items. Nothing was deleted." | Ask the Controller to delete the item. |
| "Subject Type is required field" | Choose the Subject Type. |
| "Short Text is required field" | Type the Short Text. |
| "The department does not match your department. Nothing was saved." | The department on the form is not your department. Press Cancel and start again. If the message comes back, tell your Admin. |
| "The text is too long. Shorten it or attach the document as a file." | Shorten the text, or attach the document as a PDF file. |
| "An attached file name is not valid. Remove the file and attach it again." | Nothing was saved and the form is closed. For a new item press Add and enter it again; for an item you were changing, open it again with Edit. Attach the file again and press Save or Update. |
| "Only PDF files can be attached." | The file you chose under "Choose a PDF to attach" is not a PDF. Choose a PDF. |
| "Only a PDF file can be uploaded as agenda text." | The file you chose in "Agenda text file" is not a PDF. Choose a PDF. |
| "Your manager ([name]) is inactive, so this agenda item cannot be sent for approval. Ask your Admin to assign you an active manager." | The person you report to is not active. Nothing was saved. Ask your Admin to give you an active Reporting Person. |
| "Nothing was saved. No Controller is active, so this agenda item cannot be sent for approval. Ask your Admin to activate a Controller." | Your item would go straight to the Controllers, and none is active. Nothing was saved. Ask your Admin to activate a Controller. |
| "Not saved: the department [department name] has no active Manager. Ask the Admin to nominate a Manager for the department." | Your item was not saved, because its department has no active Manager and BMMS is set to refuse such items. Nothing was sent. Ask the Admin to nominate a Manager for the department, then enter the item again. |
| "Record Not Saved" | Nothing was saved. Try again, and tell your Admin if it comes back. |
| "The agenda item was saved." | Your new item is saved. |
| "Agenda item [Agenda No] was updated." | Your change to the item is saved. |
| "The agenda item was saved. This item was added after the Agenda Submission Date ([date])." | The item is saved. The Agenda Submission Date of the meeting had passed when you saved it. |
| "The agenda item was saved. Sent to the Controller: the department had no active Manager." | The item is saved and went straight to the Controller, because its department had no active Manager. |
| "No Controller has a valid e-mail address, so no Controller was sent the mail." (after the message of a new item that goes straight to the Controllers) | The item is saved. None of the active Controllers has an e-mail address BMMS can use, so no Controller got the mail. Ask your Admin to set a valid e-mail address for the Controllers in User Master. |
| "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin." | The item is saved and is in the list. Only the mail did not go out. If it happens again, tell your Admin. The sentences about the Agenda Submission Date and about the Controller, and "No Controller has a valid e-mail address, so no Controller was sent the mail.", can come between the first sentence and "If it happens again, tell your Admin.". |
| "The agenda item was updated, but the mail could not be sent. If it happens again, tell your Admin." | Your change is saved. Only the mail did not go out. If it happens again, tell your Admin. |

Notes:

- If you save a new item after the Agenda Submission Date of the meeting, BMMS saves it and adds the sentence about the
  date to the message. You cannot add an item after the meeting date.
- The item is saved before its mail goes out. If the mail fails, the item stays saved.
- A message about your earlier choice (for example after Add or Edit) goes away when you choose another committee or
  meeting. The message after Save or Update stays.
- After Save or Update the list screen opens again with the message, also when nothing was saved: the form is closed and what you typed in it is not kept. The list is read again. Cancel shows the list as it was.
- You get no alert for an item you enter yourself. The mails of your items are described in "Alerts and mails you
  receive".

![Agenda Entry as the User, the list of the items you entered](images/user-agenda-entry-list.png)

![Agenda Entry as the User, the empty form after Add](images/user-agenda-entry-new-item.png)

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

### Enter a new agenda item

1. Open "Agenda Entry" in your menu. Choose the Committee Name, then the Meeting No.
2. Press Add.
3. Choose the Subject Type and type the Short Text. Both are required.
4. Write the Agenda Text and the Proposed Resolution, or choose Upload and attach the agenda text as a PDF.
5. Press Save. The list screen opens again with a message, and your item is in the list.

See "Agenda Entry" under "Screens" for the fields, the messages and where your item goes.

### Change an item you entered

1. Open "Agenda Entry" in your menu. Choose the Committee Name and the Meeting No. The list shows your items.
2. Click the pencil icon (Edit) in the row of the item.
3. Change what you need and press Update.

You cannot open an item after a Manager or the Controller has approved or rejected it, after the meeting date, or after the Controller has finalised the agenda of the meeting. See "What you cannot do" under "Agenda Entry".

### Attach a PDF to an item

1. On Agenda Entry, press Add for a new item, or click the pencil icon (Edit) for an item you entered.
2. Under "Files to be attached", choose the file under "Choose a PDF to attach". It must be a PDF. As soon as you choose the file BMMS attaches it; there is no button to press.
3. Press Save (a new item) or Update (an item you opened with Edit).

To leave out a PDF that is already attached, remove the tick before "Keep [file name]" before you save. To attach the agenda text itself as a PDF, choose Upload as the Agenda Type and use the box "Agenda text file". See "Agenda Entry" under "Screens".

### See what happened to your items

1. Open "Home" in your menu to see the Dashboard.
2. In the Meetings card, read Items, Approved, Rejected and In progress for each meeting. They count the items of your department.
3. In the Alerts card, click the link of an alert about your item, for example "Manager Rejected". The panel shows the decision and the comment.
4. On Agenda Entry, choose the Committee Name and the Meeting No and read the column Agenda Status of your items.

See "Dashboard" and "Agenda Entry" under "Screens", and "Alerts and mails you receive".

### Read and remove an alert

1. On the Dashboard, choose Recent, Unread or All in the Alerts card to choose what is listed.
2. Click the link of an alert. The Agenda Alert panel (or the panel "Meeting Alert" or "Committee Alert") opens, and the alert is marked read.
3. Press Close to leave the alert on your list, or press "Remove from my list" to take it off your list.

"Remove from my list" removes the alert from your list only, and BMMS says "Removed from your list."; if the item is changed later, the alert comes back, unread. See "What to do" under "Alerts and mails you receive".

### Update the action text of an action item

1. On the Dashboard, find the item in the Action Items card. Use the links Show All | Read | Unread to narrow the list.
2. Open the item. The Action Item Details panel shows Submit and Cancel.
3. Change the action text and press Submit. The panel closes and BMMS says "The action text was saved."

You can change the action text of an item of your department. See "Action Items card" under "Dashboard".

### Sign out

Click "Logout" in the header. BMMS ends your session and opens the sign-in page. See "Sign out" under "Signing in and your password".

## Alerts and mails you receive

Where your new agenda item goes: see "Agenda Entry" under "Screens".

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
- When the Controller creates or changes a meeting or a committee, you get an alert of the type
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
  Updated": when the Controller saves a meeting or a committee.
- "Your password has been reset to default password": when the Admin resets your password and your account is active.

BMMS sends no mail for minutes, attendance or an action item that is overdue.

What to do: click the link of an alert to read it. For an item, the Agenda Alert panel opens. Only the Controller and
the Manager approve items, so for you the panel is read-only, with the buttons Close and "Remove from my list". For a
meeting or a committee, the panel "Meeting Alert" or "Committee Alert" shows the details, with the same two
buttons. Opening an alert marks it read. "Remove from my list" takes the alert off your list only; if the item is
changed later, the alert comes back, unread. If the item no longer exists, BMMS says "This item no longer exists."

## Common problems

| Message or symptom | Cause | What to do |
|---|---|---|
| "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." | The User ID or the password is not right, or sign-in is paused after 5 failed tries in a row. | Both boxes are cleared. Type them again. Remember that the User ID is case sensitive. If sign-in is paused, wait 15 minutes. If you do not know your password, see "If you forget your password". |
| "Your account is inactive. Contact your Admin." or "Your access has changed. Please sign in again." | Your account was made inactive, or your role or your departments were changed. BMMS ended your session. | For the first message, contact your Admin. For the second, sign in again. |
| "Please enter the correct old password." | The old password is not right, or sign-in is paused after 5 failed tries in a row. | Type it again in "Old Password". Each wrong old password counts as a failed try; if sign-in is paused, wait 15 minutes. |
| "The new password must have at least 8 characters." | The new password is too short. | Use a longer password. See "Password rules". |
| You pressed Save or Update, the list screen opened again and what you typed is gone | After Save or Update the list screen opens again with the message, also when nothing was saved: the form is closed and what you typed in it is not kept. | Read the message above the list. If the item was not saved, press Add and enter it again, or open it again with Edit. |
| "The meeting date has passed, so agenda items can no longer be added to this meeting." or "The meeting date has passed, so agenda items can no longer be edited or deleted." | The date of the meeting has passed. | You cannot add an item after the meeting date, and you cannot open or update an item of a meeting whose date has passed. |
| "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted." | The Controller has finalised the agenda. Nothing was changed. | Ask the Controller if an item is still needed. |
| "Your manager ([name]) is inactive, so this agenda item cannot be sent for approval. Ask your Admin to assign you an active manager." | The person you report to is not active. Nothing was saved. | Ask your Admin to give you an active Reporting Person. |
| "Nothing was saved. No Controller is active, so this agenda item cannot be sent for approval. Ask your Admin to activate a Controller." | Your item would go straight to the Controllers, and none is active. Nothing was saved. | Ask your Admin to activate a Controller. |
| "No Controller has a valid e-mail address, so no Controller was sent the mail." after the save message | Your item is saved and went straight to the Controllers, but none of them has an e-mail address BMMS can use. Only the mail did not go out. | Ask your Admin to set a valid e-mail address for the Controllers in User Master. |
| "Not saved: the department [department name] has no active Manager. Ask the Admin to nominate a Manager for the department." | Your item was not saved, because its department has no active Manager and BMMS is set to refuse such items. Nothing was sent. | Ask the Admin to nominate a Manager for the department, then enter the item again. |
| "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin." (or "The agenda item was updated, but ...") | The item is saved and is in the list. Only the mail did not go out. | If it happens again, tell your Admin. |
| "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." | On Agenda Entry: your role was changed while you were signed in, or your account no longer has the User role. Nothing was changed. | Sign in again. If the message comes back, ask your Admin to check your role. |
| "Access denied" with the line "Your role does not have access to this page." | Your role does not use that page. | Press "Back to home" to return to the Dashboard. If you need the page, ask your Admin. |

For other messages, see the Messages table of the screen concerned.

## Quick reference

Your menu and screens

- Your menu has "Home" (the Dashboard) and "Agenda Entry".
- The header at the top of each screen shows "Name | Role" and the links "Alerts", "Change Password" and "Logout".
- Your screens are the Dashboard, Agenda Entry and Change Password. You have no other screen.

Agenda Status words (the column "Agenda Status" on Agenda Entry)

| Agenda Status | What it means |
|---|---|
| Agenda Creation | A new item of a User that waits for the Managers of its department. |
| Manager Approved | A Manager approved the item, and it waits for the Controller. A User's item that goes straight to the Controller shows this status too. |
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

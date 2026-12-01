# BMMS Admin Manual

- Audience: Admin role
- Version: filled in at export
- Date: filled in at export

## What you can and cannot do

BMMS follows one rule for the two top roles. You, the Admin, are superior for the technical
items: User Master, Department, Designation, Member Type, Subject Type and Decision Type (Master
menu), and Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail and
Reset Database (Admin menu). Only you use these screens; the Controller does not. The Controller
is superior for the functional items: the agenda, the meetings, the minutes, the follow-up and
the reports, and has all of the functional rights. You do not open or approve agenda items;
approvals belong to Managers and the Controller. You have no Reports menu. The one screen you share with the Controller is the
Governance Matrix (Admin menu). It only shows information; it saves nothing.

In the table, "Can" means you use the screen and may change data on it, "Read only" means you may look but cannot
change anything, and "Cannot" means your role has no access to it.

| Task | You | Note |
|---|---|---|
| Sign in and change your own password | Can | Change Password is in the header. |
| Dashboard | Read only | The meetings and their Status, with no counts. You get no alerts and have no Action Items card. |
| Agenda Entry | Cannot | The User, the Manager and the Controller use this screen. |
| Approve or reject agenda items (on the Dashboard) | Cannot | Approvals belong to Managers and the Controller. |
| Agenda Finalize | Cannot | The Controller does this. |
| Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag, Attendance (Master menu) | Can | You share these screens with the Controller. |
| Notice and Send Mail (Reports menu) | Cannot | You have no Reports menu. |
| Update Minutes, Finalize Minutes, Minutes Confirmation (Minutes menu) | Cannot | The Controller uses these screens. |
| Followup | Cannot | The Controller changes followups. MD Secretariat reads them. |
| Reports (Reports menu) | Cannot | You have no Reports menu. |
| Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master (Master menu) | Can | Only you use these screens. |
| The Admin menu: Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Reset Database | Can | Only you use these screens. |
| Governance Matrix | Read only | In the Admin menu. It only shows information. |

Your menu has no Home item. The Dashboard is still the first screen after you sign in. To come back to it, use the
"Alerts" link in the header (the link is named Alerts for every role).

## Signing in and your password

### Sign in

Open BMMS in your browser. The sign-in page has one card, "Log in".

1. Type your User ID in "User ID". The User ID is case sensitive: type the capital and small letters exactly as they were given to you by another Admin or by your organisation's BMMS support.
2. Type your password in "Password". You cannot copy, cut or paste in this box, so type the password.
3. Press "Log in".

Both boxes take at most 12 characters (the standard setting). You cannot type a space, a full stop or a semicolon in either box.

[Screenshot: Sign-in page, the empty "Log in" card (file user-sign-in-page.png) - supplied by Gashpy Software]

After you sign in, BMMS opens the Dashboard. From the Dashboard on, the header at the top of each screen shows "Name | Role" (your name and your role) and the links "Alerts", "Change Password" and "Logout". Your menu has no "Home" item. To come back to the Dashboard, use the "Alerts" link in the header. Every role has that link.

### Your first sign-in

Another Admin, or your organisation's BMMS support, gives you your first password. When you sign in with the default password (a new account that was given the default password, or after your password has been reset), BMMS does not open the Dashboard. It opens the screen ":: Change Password" at once.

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

Ask another Admin, or your organisation's BMMS support. They reset your password to the default password. Once it has been reset, your password is reset even if the mail fails or no mail is sent. You may get a mail "Your password has been reset to default password", which says "Please change your password after login." The mail may not arrive: it cannot be sent when the mail fails, and none is sent when your account is inactive. The mail does not contain the password. You are told the default password in any case. Then sign in with it and change your password as in "Your first sign-in".

To reset the password of another person, see "Reset Password" under Screens.

### Sign out

Click "Logout" in the header. BMMS ends your session and opens the sign-in page.

### When your session ends

After 10 minutes without a click (the standard setting) BMMS ends your session. At your next click the sign-in page opens, with no message. Work you had not saved is lost. Sign in again.

### When BMMS signs you out because your account was changed

If another Admin changes your role or your departments, or makes your account inactive, BMMS ends your session. At your next click the sign-in page opens with one of these messages:

- "Your access has changed. Please sign in again.": your role or your departments were changed. Sign in again.
- "Your account is inactive. Contact the administrator.": your account was made inactive. Contact another Admin, or your organisation's BMMS support.

Work you had not saved is lost.

[Screenshot: Sign-in page with the message "Your access has changed. Please sign in again." (file user-sign-in-access-changed.png) - supplied by Gashpy Software]

### Messages and what to do

| Message | What to do |
|---|---|
| "Invalid User Id / Password" | The User ID or the password is not right. Both boxes are cleared. Type them again. Remember that the User ID is case sensitive. If you do not know your password, see "If you forget your password". |
| "UserName is required field" | Type your User ID in "User ID". |
| "Password is required field" | Type your password in "Password". |
| "Your account is inactive. Contact the administrator." | Your account is inactive. Contact another Admin, or your organisation's BMMS support. |
| "Your access has changed. Please sign in again." | Sign in again. |
| "Database not connected" | BMMS cannot reach its data. Contact your organisation's BMMS support. |
| "Old Password is required field" | Type your old password in "Old Password". |
| "New Password is required field" | Type your new password in "New Password". |
| "Confirm Password is required field" | Type the new password again in "Confirm Password". |
| "The password should contain combination of UpperCase, LowerCase, Number and Special Character" | Add what is missing. See "Password rules". |
| "Password & Confirm Password must be same" | The two new passwords differ. Both boxes are cleared. Type the new password again in both. |
| "Plese enter correct old password." | The old password is not right. Type it again in "Old Password". |
| "Password length minimum of 6 characters in length" | Use a longer password (at least 7 characters). |

## Screens

### Dashboard

Purpose: the first screen after you sign in. You view the meetings. You have no functional alerts and no
action items on it, and you do not approve agenda items.

Fields and buttons, in the Meetings card:

- Committee drop-down: "All committees" first, then the committees. It narrows both lists. You have no
  Department drop-down.
- The card title is "Meetings".
- Scheduled: every meeting that has not been held yet, the earliest first, with no limit. A meeting dated
  today is still here until the end of the day.
- Completed (last 10): the ten latest meetings that have been held, the newest first.
- The columns are Meeting (the committee and, under it, "No" and the meeting number), Meeting date (with
  the time), Submit agenda by and Status. You see no counts: BMMS does not show the Items, Approved,
  Rejected and In progress columns to your role. You have no summary cards (Items in progress, Items rejected,
  Unread alerts) either.
- The Status label is coloured: Open for submission (blue), Submission closed (orange), Agenda finalised
  (green), Minutes pending (red), Minutes finalised and Minutes confirmed (grey). The Overall manual
  explains each label.

Steps: to look at one committee, choose it in the Committee drop-down. Choose "All committees" to go back.

Messages and what to do:

- "No scheduled meetings." or "No completed meetings.": there is nothing in that list for your choice.
- "The meeting list is not shown for this choice. Choose All committees.": choose "All committees".
- "The meeting list could not be loaded. Reload the page to try again.": reload the page. Your alerts and
  action items are still shown, and the Committee drop-down is hidden until the list loads.
- "The server is busy and the meeting list could not be loaded. Wait a moment, then reload the page."
- "The meeting list is not available: your account is not active. Sign in again."

Alerts and action items: as the Admin you have no functional alerts. The Alerts card says "No alerts.", the
header reads "Alerts (0)" and BMMS sends you no mail about agenda items, meetings or committees. You have
no Action Items card. The Committee drop-down narrows the Meetings card only. The Alerts card says "Your own
alerts, for every committee. The filters at the top do not apply."

You have no "My approvals" card and no "Waiting for me" column: you do not approve agenda items.

The Meetings card takes three parts of four of the width of the page, with the Alerts card beside it. On a window
1240 pixels wide or narrower the cards stack one under the other and the cells of the lists are tighter; from 1241
pixels wide they stand side by side. On a window narrower than 960 pixels a list wider than its card scrolls
sideways inside the card with the Meeting column kept in view; the page itself never scrolls sideways.

![Dashboard as the Admin](images/admin-dashboard.png)

### User Master (Managers and their departments)

Only the part about Managers is written here. The rest of User Master is not described yet.

Purpose: you nominate the Managers of each department. Any active Manager of an agenda item's department may approve or
reject the item while it waits for a Manager (never the person who entered it). The Reporting Person of the person who
entered the item no longer decides; the Reporting Person still shows where a page or a mail names that person. A department with
no active Manager cannot send a new item of a User to a Manager: see System Settings below.

Steps:

1. To make a person a Manager, or to give a Manager another department, open the person in User Master and save the
   role and the departments. The new Manager gets an unread alert for every item of those departments that is waiting for
   a Manager, on a meeting whose agenda is still open and whose date is today or later. Activating a Manager again does
   the same.
2. To change a Manager's role, to remove a department from a Manager, or to deactivate a Manager, use the same screen.
   BMMS stops you only when no other Manager of the department could decide an item that is waiting for that Manager.

3. To choose the Reporting Person of a person, set the Department first. The Reporting Person list then holds the active
   Controllers and the active Managers of that department, never the person themselves; "- Select -" is always allowed. When
   you change the Department, the Reporting Person is set to "- Select -" and you choose again. A Reporting Person who is
   saved already but is no longer one of the list (for example a Manager who left the department) is shown with
   " (not allowed now)" after the name; the Reporting Person drop-down can be changed for every role then. You cannot save
   while that person is chosen. This is checked when you create a person and on every save, also when you did not change
   the Reporting Person.

Messages and what to do:

- "Not saved: the Reporting Person must be a Manager of the user's department or a Controller. Choose another, or - Select -.":
  the chosen Reporting Person is not allowed (a person shown "(not allowed now)", or one who stopped being allowed since the
  page was opened). Nothing was saved and the form stays open. Choose another Reporting Person, or "- Select -", and save
  again.
- "Not saved: this Manager is still needed.": the change was refused and nothing was changed. One line says why: items
  still open for approval ("[n] item(s) routed to them is/are still open for approval: approve or reject it/them first."),
  items of meetings whose date has passed and whose agenda was never finalized ("the Controller should finalize the
  agenda of those meetings first (finalizing rejects the items not yet approved)."), or the department ("Last active
  Manager of [department] ([n] item(s) of the department waiting): give the department another active Manager first.").
  The last line is "Nothing was changed." Give the department another active Manager, or ask the Controller to finalize
  the agenda, then try again.
- "Saved. [n] waiting approval alerts of [departments] were closed; the other Managers of the department still have
  them." (for one alert: "Saved. 1 waiting approval alert of [department] was closed; the other Managers of the
  department still have it."): the change was saved. The Manager's own waiting alerts of the department they left were
  closed (they stay in their All list as "No longer Manager of the department ([dd-MMM-yyyy])"); the other Managers of
  the department still have theirs and can decide the items. After a Deactivate the message starts "User deactivated." instead of "Saved.". When
  department mappings were closed too, the message reads "Saved. Their department mappings were closed today:
  [departments]." and then the same sentence.

![User Master, the message after a Manager's department was removed, alerts closed](images/admin-user-master-department-removed.png)

![User Master, the Reporting Person list with an entry marked (not allowed now) and the refusal message](images/admin-user-master-reporting-person.png)

### System Settings (Department without an active Manager)

Purpose: tells BMMS what to do with a new agenda item entered by a User when the item's department has no active Manager.
It applies only to the items of a User whose Reporting Person is not an active Controller; items entered by a Manager or the
Controller are not affected.

Fields and buttons: the card "Department without an active Manager" has the choice "A new agenda item is": "Refused
(default)" or "Sent to the Controller", and a Save button for the card. The card says "Used when a new agenda item's
department has no active Manager. A change is written to the audit trail." and, once the choice has been changed, "Last
changed by [name] on [dd-MMM-yyyy HH:mm]."

Steps: choose "Refused (default)" or "Sent to the Controller" and press Save.

Messages and what to do:

- "Saved: when a department has no active Manager, a new agenda item will be sent to the Controller. The setting is now in
  use." and "Saved: when a department has no active Manager, a new agenda item will be refused. The setting is now in use.":
  the choice was saved.
- "Not saved: only an Admin can change system settings." and "Not saved: the value is not valid.": the choice was not saved.
- What the User sees: with "Refused (default)" the User is told "Not saved: the department [department name] has no active
  Manager. Ask the Admin to nominate a Manager for the department." and nothing is saved. With "Sent to the Controller" the
  item is saved, goes to the Controllers, and the User's message and the "has been Created" mail add "Sent to the
  Controller: the department had no active Manager."

![System Settings, the card Department without an active Manager](images/admin-system-settings-dept-rule.png)

### Reset Password

Purpose: sets the password of a user back to the default password and tells the user by mail. Only you use this screen.

Fields and buttons: the heading ":: Reset Password"; the drop-down "User :" and the button "Reset Password". The drop-down
lists the active and the inactive users by name and login; an inactive user is marked "(inactive)". When you choose a user, their details are shown under the drop-down and the button appears.

Steps:

1. Choose the user in the "User :" drop-down.
2. Press "Reset Password" and answer "OK" to "Are you sure to reset password?".

Messages and what to do:

- "New passward was sent through mail.": the password was reset to the default password and the user was sent a mail (the
  screen shows this text with that spelling).
- "The password was reset to the default password. No mail was sent because the user is inactive.": the user is inactive. The
  password was reset, in green, and no mail was sent.
- "The password was reset to the default password, but the mail could not be sent. The error is in the error log.": the password
  was reset, but the mail did not go out.
- "The password was not reset. Please try again.": nothing was changed; try again.

The mail goes to the address stored for the user. You cannot change it on this screen.

![Reset Password, an inactive user chosen and the message after Reset Password](images/admin-reset-password-inactive-user.png)

### Department Master (saving a department)

Only the part that changed is described here. When you save a department BMMS now checks your account first. If your
account is not active, or you are not an Admin, nothing is saved.

Messages and what to do:

- "Successfully Saved": the department was saved.
- "Not saved: your account is not active. Sign in again. Nothing was changed.": sign in again.
- "Not saved: only an Admin can change departments. Nothing was changed.": only an Admin can save a department.
- "Record Not Saved": the department was not saved; try again.

Making a department active or inactive is recorded in the change log of the Governance Matrix (below).

### Governance Matrix

Purpose: shows, as on a date, who can enter and who approves each kind of transaction in each department, who the
Controllers are, and which settings applied. A second view, the Change log, lists the changes made to users,
departments and two settings. The screen only shows information: nothing on it can be changed or saved. Only you and the
Controller can open it. Open it from the Admin menu; the breadcrumb reads "Admin / Governance Matrix".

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
trail" for a change taken from older records when the log was started. A save that changes nothing leaves no row. A
change of the setting "Department without an active Manager" or "Controller changes the agenda after finalisation" is
listed as "Setting changed".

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
  Reload the page to try again.": reload the screen. If it happens again, tell your organisation's BMMS support; the details are kept in the error log, which they can read.
- "Your account is not active. Sign in again.": sign in again.
- "You are not allowed to see this page.": your role cannot open the matrix.
- In "Changed by", "(user no longer exists)" means the person who made the change has been removed.

Notes: a user who made a recorded change cannot be deleted afterwards. For an earlier date the matrix applies the rules
installed now, as the notes on the screen say; it shows who held each role on that date. If you reload the screen after
Show, the browser may ask whether to send the form again; a fresh visit starts from the defaults.

![Governance Matrix as the Admin (Admin menu), the Matrix view for today](images/admin-governance-matrix-today.png)

![Governance Matrix, an earlier date with its notes](images/controller-governance-matrix-earlier-date.png)

![Governance Matrix, the Change log view](images/controller-governance-matrix-change-log.png)

![Governance Matrix, the print preview](images/controller-governance-matrix-print-preview.png)

[[CONFIRM: the other screens are not written yet]]

## Tasks by goal

[[CONFIRM: not written yet]]

## Alerts and mails you receive

You receive no alert and no mail about agenda items, meetings or committees. BMMS no longer even writes these alerts
for the Admin role. If you are the Reporting Person of a Manager or of the Controller, you get no copy of the "has been
Created" mail of their items.

The Admin role is not in the list of those who get the mail of a meeting or a committee another person saved, and BMMS does not
give you the action items of finalised minutes. If you save a meeting or a committee yourself (the Meeting and Committee screens
are open to you and to the Controller), the "has been Created" or "has been Updated" mail is sent to you as the person who saved,
and to the other active users. Action items given to the Admin role before are kept and shown to nobody.

The mails BMMS sends come from the mail settings you keep on SMTP Configuration:

- Every mail goes out from the address in "From Mail Id". The address in "Bcc" receives a blind copy of every mail BMMS
  sends. A mail may also have a Bcc of its own (for example the people who must decide on an agenda item); the address
  from SMTP Configuration is added to it, never replaced. An address that is not valid is skipped, and an address that
  is already in the To box of the mail is not repeated in the Bcc.
- The mail of Reset Password has the subject "Your password has been reset to default password". Its text reads "Your
  password has been reset to default password." and, on the next line, "Please change your password after login." It
  goes to the user whose password you reset, to the address stored for that user. An inactive user gets no mail. If
  another Admin resets your password, you get this mail too (your account being active). Every mail ends with the note
  "Note : This alert is generated by Board Minutes and Meeting Software for your information. Please do not reply."
- BMMS starts with mail settings that send no real mail (the standard setting). Until you enter real settings on SMTP
  Configuration, every mail fails. The screens then say that the item was saved but the mail could not be sent, and that
  the error is in the error log. For example, Agenda Entry says "The agenda item was saved, but the mail could not be
  sent. The error is in the error log." The item itself stays saved. Reset Password says "The password was reset to the
  default password, but the mail could not be sent. The error is in the error log."

## Common problems

[[CONFIRM: not written yet]]

## Quick reference

[[CONFIRM: not written yet]]

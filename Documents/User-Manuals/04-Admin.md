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
| Followup | Cannot | The Controller changes followups. Executive reads them. |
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

"User ID" takes at most 12 characters and "Password" at most 64 (the standard settings). You cannot type a space, a full stop or a semicolon in either box.

![Sign-in page, the empty "Log in" card](images/user-sign-in-page.png)

After you sign in, BMMS opens the Dashboard. From the Dashboard on, the header at the top of each screen shows "Name | Role" (your name and your role) and the links "Alerts", "Change Password" and "Logout". Your menu has no "Home" item. To come back to the Dashboard, use the "Alerts" link in the header. Every role has that link.

### If you cannot sign in

When the User ID or the password is not right, BMMS says "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." Both boxes are cleared. Type them again.

After 5 failed tries in a row, sign-in to your account is paused for 15 minutes. While it is paused, BMMS shows the same message even when you type the right password. Wait 15 minutes and sign in again, or ask another Admin, or your organisation's BMMS support, to reset your password: a reset ends the pause at once. If you use the protected system account, no Admin can reset its password: wait 15 minutes, or ask your organisation's BMMS support to end the pause. A wrong old password on "Change Password" also counts as a failed try (see "Change your password at any time").

### Your first sign-in

Another Admin, or your organisation's BMMS support, gives you your first password. The first time you sign in to a new account, after your password has been reset, and whenever you sign in with the default password, BMMS does not open the Dashboard. It opens the screen "Change Password" at once, with one card, "Change your password", and the line "Choose a new password before you continue. After the change, sign in again with the new password." BMMS does not let you use any other screen before you have chosen a new password.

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

Ask another Admin, or your organisation's BMMS support. They reset your password to the default password; a reset also ends a sign-in pause. Once it has been reset, your password is reset even if the mail fails or no mail is sent. You may get a mail "Your password has been reset to default password", which says "Please change your password after login." The mail may not arrive: it cannot be sent when the mail fails, and none is sent when your account is inactive. The mail does not contain the password. You are told the default password in any case. Then sign in with it: BMMS asks you to choose a new password, as in "Your first sign-in".

To reset the password of another person, see "Reset Password" under Screens.

### Sign out

Click "Logout" in the header. BMMS ends your session and opens the sign-in page.

### When your session ends

After 10 minutes without a click (the standard setting) BMMS ends your session. At your next click the sign-in page opens, with no message. Work you had not saved is lost. Sign in again.

### When BMMS signs you out because your account was changed

If another Admin changes your role or your departments, makes your account inactive, or resets your password, BMMS ends your session. It does the same when you change your password in another session. At your next click the sign-in page opens with one of these messages:

- "Your access has changed. Please sign in again.": your role or your departments were changed. Sign in again.
- "Your account is inactive. Contact the administrator.": your account was made inactive. Contact another Admin, or your organisation's BMMS support.
- "Your password was changed or reset. Please sign in again.": your password was reset, or you changed it in another session. Sign in with your current password; after a reset, BMMS then asks you for a new one.

Work you had not saved is lost.

![Sign-in page with the message "Your access has changed. Please sign in again."](images/user-sign-in-access-changed.png)

### Messages and what to do

| Message | What to do |
|---|---|
| "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." | The User ID or the password is not right, or sign-in is paused. Both boxes are cleared. Type them again. Remember that the User ID is case sensitive. After 5 failed tries in a row, wait 15 minutes. If you do not know your password, see "If you forget your password". |
| "UserName is required field" | Type your User ID in "User ID". |
| "Password is required field" | Type your password in "Password". |
| "The sign-in was not completed. Please sign in again." | Sign in again. If the message comes back, contact your organisation's BMMS support. |
| "Your password was changed. Sign in with your new password." | Sign in with the new password you have just chosen. |
| "Your password was changed or reset. Please sign in again." | Sign in with your current password. |
| "Your account is inactive. Contact the administrator." | Your account is inactive. Contact another Admin, or your organisation's BMMS support. |
| "Your access has changed. Please sign in again." | Sign in again. |
| "Database not connected" | BMMS cannot reach its data. Contact your organisation's BMMS support. |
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
| "Your password was not changed. Please try again." | Nothing was saved. Try again. If the message comes back, contact your organisation's BMMS support. |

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

### User Master

Purpose: to keep the people who sign in to BMMS. You add a user, change the details of a user, make a user inactive or
active again, and delete a user. For a Manager you also choose the departments the Manager decides for (see "Managers
and their departments" below).

Who sees it: only you, the Admin.

Open it from the Master menu, item User Master. The breadcrumb reads "Master / User Master".

Fields and buttons:

- The card "Users" shows the list. Add opens an empty form. The columns are S.No., User Name, Department Name,
  Designation Name, Email Id, Role Name, Login / User ID and Status. Each row has Edit, Deactivate (Activate for an
  inactive user) and Delete. Click a column heading to sort the list. An inactive user is shown greyed. For a Manager
  with several departments, Department Name lists the home department first, marked "(primary)", then the others, for
  example "Operations (primary), Finance".
- A button that is greyed cannot be used for that person. Hold the pointer on it: it says "You cannot edit this user",
  "You cannot delete this user", "You cannot deactivate this user" or "You cannot activate this user". The protected
  system account is shown greyed, with "(System account)" after its Status, and its buttons say "Protected system
  account". You cannot edit, deactivate or delete it.
- The card "User details" is the form, in two groups. A star (*) marks a box you must fill in.
  - Profile: User Name *; Department * (the box reads "Home department" when the Role is Manager); Departments managed
    (only when the Role is Manager, see below); Role * (Admin, Controller, Manager, User, Management or Executive);
    Designation * (the active designations); Reporting Person (see "Managers and their departments");
    Email Id * (letters, digits and the signs . @ _ - only, at most 50 characters).
  - Login: User ID * (1 to 12 characters (the standard setting), with no space, no full stop and no semicolon; no
    other user may have the same User ID, even with other capital or small letters); Password * and Confirm Password *
    (only when you add a user; they are not shown when you edit one). Under Password the line "Strength:" shows Poor,
    Weak, Good, Strong or Excellent as you type. It is a guide only. The password follows the rules under "Password
    rules" in "Signing in and your password": at least 8 characters and at most 64 (the standard setting), a capital
    letter, a small letter, a number and one of the signs, and not the default password. You cannot copy, cut or paste
    in the two password boxes. A note under them reads "At least 8 characters (at most 64), with a capital letter, a
    small letter, a number and one of these signs: [the signs]. No spaces, full stops, commas or semicolons; not the
    default password. The user chooses a new password at the first sign-in."
  - The password you type is for the first sign-in only: a new user must choose a new password at the first sign-in.
- When the Role is Manager, "Departments managed" lists the active departments, each with a tick box. The home
  department is always ticked and greyed (hold the pointer on it: "Home department: change it above to untick"). A note
  under the list reads "The home department is always one of them and is the primary one." When you change the
  Department, the earlier home department stays ticked until you untick it. A department the Manager has that is
  inactive now is added to the list with " (inactive)" after its name. For an inactive user the note reads "This user is
  inactive: the departments managed can be changed after Activate."
- The form has the buttons Save and Cancel. When you edit a user, the first button reads Update.

Steps:

1. To add a user, press Add, fill in the boxes and press Save. Tell the user the User ID and the password you typed;
   at the first sign-in BMMS asks the user to choose a new password.
2. To change a user, press Edit on the row, change the boxes and press Update. You cannot change the User ID or the
   password here: to give a user a new password, use Reset Password. The Role box is greyed when BMMS does not allow a
   change of role for that person (for example your own account, or the last active Admin or Controller).
3. To make a user inactive, press Deactivate on the row. BMMS asks "Deactivate [login]? They will no longer be able to
   log in. Their history is kept." When the person is the Reporting Person of active users, the question goes on: "They
   are the reporting person for [n] active user(s); those users keep them as manager, and new agenda items from those
   who are not Managers or Controllers will be refused until they get an active manager." Press OK. To make the user
   active again, press Activate: BMMS asks "Activate [login]? They will be able to log in again."
4. To delete a user, press Delete on the row and answer OK to "Delete this user? This cannot be undone.". A user
   with history cannot be deleted: deactivate the user instead.
5. Cancel closes the form without saving.

After Save, Update, Deactivate, Activate or Delete the list is shown again with the message above it.

Messages and what to do:

- "Successfully Saved": the user was saved. For a new user the message reads "Successfully Saved. The user chooses a new
  password at the next sign-in." After a change that closes alerts or department mappings of a Manager, the message
  starts with "Saved." instead: see "Managers and their departments" below.
- "Record Not Saved": the user was not saved. Try again.
- "User Name is required field", "Department Name is required field", "Role Name is required field", "Designation Name
  is required field", "EmailId is required field", "LoginName is required field", "Password is required field" and
  "Confirm Password is required field": fill in the box that the message names. The form stays open.
- "Invalid E-Mail Id": the Email Id is not an address such as user@example.com. Correct it.
- "The new password must have at least 8 characters.", "The new password cannot contain spaces, full stops, commas or
  semicolons.", "The new password must contain a capital letter, a small letter, a number and one of these signs: ...",
  "Password & Confirm Password must be same", "The new password and the confirmation are not the same. Type them
  again." and "The new password cannot be the default password. Choose another one.": see "Password rules" and
  "Messages and what to do" under "Signing in and your password". The form stays open.
- "Duplicate Login User Id not allowed": another user has this User ID. Choose another.
- "Not saved: the User ID must have 1 to 12 characters, with no spaces, full stops or semicolons. Nothing was
  changed.": correct the User ID and save again.
- "Not saved: another user already has this User ID. Choose another one. Nothing was changed.": another user, active
  or inactive, has this User ID, perhaps with other capital or small letters. Choose another User ID.
- "User activated" and "User deactivated": the status was changed. After a deactivation of a Manager the message may go
  on with the alerts that were closed: see "Managers and their departments" below.
- "Activated. Not restored (department inactive): [departments]": the user is active again, but the department named is
  inactive, so it was not given back.
- "Not activated: [department] is inactive. Reactivate it or change the user's department first.": the user stays
  inactive. Make the department active on Department Master, or choose another Department for the user.
- "Record Deleted Successfully": the user was deleted.
- "You cannot delete, deactivate or change the role of your own account.": use another Admin account.
- "This is the last active Admin. It cannot be deleted, deactivated or given another role." and "This is the last
  active Controller. It cannot be deleted, deactivated or given another role.": BMMS keeps one active Admin and one
  active Controller. Make another user an Admin or a Controller first.
- "This user cannot be deleted: these users have them as reporting person, or were created or last updated by them:
  [names].": the user is still named for other users. Deactivate the user instead.
- "This user cannot be deleted because they have history: [history].": deactivate the user instead.
- "This user cannot be deleted because other data still refers to them. The details were written to the error log.": the
  user is in use. Deactivate the user instead. The details are kept in the error log, which your organisation's BMMS
  support can read.
- "You cannot delete this record, because it has references.": the user is in use. Deactivate the user instead.
- "Not saved: the home department must be one of the departments managed. Nothing was changed.": tick the home
  department again.
- "Not saved: only a Manager can have more than one department. Nothing was changed.": check the Role and the
  Departments managed, then save again.
- "Not saved: a department you ticked is no longer active. Reload the page and try again. Nothing was changed." and "Not
  saved: a department you ticked no longer exists. Reload the page and try again. Nothing was changed.": reload the
  page, then do the change again.
- "Not saved: the departments sent were not valid. Reload the page and try again. Nothing was changed.": reload the
  page, then do the change again.
- "You are not allowed to [action]. Only an Admin can change other users' accounts.": your account is no longer an
  Admin. Sign in again.
- "This is the protected system account. It cannot be edited, deactivated, deleted, or have its role or Login ID
  changed, and only the account itself can change its password (Change Password).": the account is kept as it is.
- "Your session is no longer valid. Please log in again.": sign in again.

#### Managers and their departments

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

### System Settings

Purpose: the settings that apply to the whole of BMMS. The screen has five cards, one under the other: "Agenda",
"Department without an active Manager", "Log files", "Organisation details (printed on notices, minutes, reports and
certificates)" and "Organisation logo (printed at the top of PDFs and reports)". Each card has its own buttons: saving
one card does not save the others.

Who sees it: only you, the Admin.

Open it from the Admin menu, item System Settings. The breadcrumb reads "Admin / System Settings".

While no organisation name is set, a message at the top reads "Organisation details are not set. Notices, minutes,
reports and certificates print no organisation name or address until you fill them in below."

#### Agenda

Purpose: tells BMMS whether the Controller may still add, edit and delete agenda items after the agenda of a meeting is
finalized.

Fields and buttons: the card "Agenda" has the tick box "Controller can add, edit and delete agenda items after the
agenda is finalized", with the note "Applies until the minutes are finalized. Default: on." and, once the box has been
saved, "Last changed by [name] on [dd-MMM-yyyy HH:mm]." The card has the buttons Save and Cancel. Cancel opens the
Dashboard without saving.

Steps: tick or untick the box and press Save.

When the box is ticked (the default), the Controller can still add, change and delete agenda items after Agenda
Finalize, until the minutes of the meeting are finalized. When it is not ticked, BMMS refuses them with "The agenda for
this meeting is finalized, so agenda items can no longer be added, changed or deleted. Controller changes after
finalization are switched off in System Settings." The Governance Matrix shows the setting as "Controller changes the
agenda after finalisation" ("Allowed" or "Not allowed").

Messages and what to do:

- "Successfully updated.": the setting was saved.
- "Only an Admin can change system settings." and "The value is not valid.": the setting was not saved.
- "Your session is no longer valid. Please log in again.": sign in again.

#### Department without an active Manager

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

#### Log files

Purpose: tells BMMS how long to keep its log files on the server: the error log and the page access log. Your
organisation's BMMS support reads these files when something goes wrong. They hold names, logins and details of
errors, so BMMS does not keep them for ever.

Fields and buttons: the card "Log files" has the box "Keep log files for", followed by the word "days", and a Save
button for the card. The card says "The error log and the page access log on the server. Each day BMMS deletes the
files older than this. 30 to 730 days; recommended: 90." and, once the value has been changed, "Last changed by [name]
on [dd-MMM-yyyy HH:mm]." Until someone changes it, the box shows 90.

Steps: type a whole number of days from 30 to 730 and press Save, or press Enter in the box.

Messages and what to do:

- "Saved: log files older than [number] days are deleted from now on.": the value was saved.
- "Not saved: enter a whole number of days from 30 to 730.": nothing was saved. Type digits only, for example 90 (not
  "90 days"), and press Save again.
- "Not saved: only an Admin can change system settings.": nothing was saved.
- "Your session is no longer valid. Please log in again.": sign in again.

Notes: BMMS deletes the old files once a day, the first time it writes to the log that day. A file is deleted only when
all of its days are older than the number you set. If your organisation's BMMS support needs the logs of a longer
period, for example for a problem that is still open, ask them before you lower the number.

[Screenshot: System Settings, the card Log files (file admin-system-settings-log-files.png) - supplied by Gashpy Software]

#### Organisation details

Purpose: the name and the address of your organisation. BMMS prints them on notices, minutes, reports and certificates,
and uses the names in the headers of its mails.

Fields and buttons: the card "Organisation details (printed on notices, minutes, reports and certificates)" says "An
empty field is left out of the printed output. Letters, digits and the usual punctuation (Windows-1252 characters)
only." It has these boxes, each with a short hint on the screen:

- Organisation name: the legal name, at most 150 characters.
- Short name: used in mail headers; when it is empty, the organisation name is used. At most 100 characters.
- Organisation term: as in "the Company's Board"; letters only; when it is empty, "Company" is used. At most 30
  characters.
- Certificate sign-off: the text after "For" on a certificate; when it is empty, the organisation name is used. At most
  150 characters.
- Office label: for example Regd. & Admin. Office. At most 60 characters.
- Office address line 1: the street. At most 100 characters.
- Office address line 2: the locality. At most 100 characters.
- City: at most 60 characters. It is also the place line of the agenda summary.
- PIN code: digits, spaces and hyphens, at most 12 characters.
- Phone: for the footer of a certificate; digits, spaces and the signs + - ( ) / , at most 60 characters.
- Fax: the same signs, at most 60 characters.
- E-mail: for the footer of a certificate; one address, at most 100 characters.

The button "Save organisation details" saves all the boxes together, or none. Under the card, once they have been saved,
"Last changed by [name] on [dd-MMM-yyyy HH:mm]."

Steps: fill in the boxes and press "Save organisation details".

Messages and what to do:

- "Organisation details saved.": the details were saved.
- "Not saved: [box and its limit] is not valid. Line breaks and characters outside Windows-1252 are not allowed.": for
  example "Not saved: Organisation name (at most 150 characters) is not valid. ...". Nothing was saved. What you typed
  stays in the boxes: correct the box that the message names and press the button again.
- "Only an Admin can change system settings.": nothing was saved.
- "Your session is no longer valid. Please log in again.": sign in again.

#### Organisation logo

Purpose: the logo that BMMS prints at the top of PDFs and reports.

Fields and buttons: the card "Organisation logo (printed at the top of PDFs and reports)" shows "Current logo": the logo
itself, or, when none is set, the text "No logo is set: printed output shows the organisation name in its place." Under
"New logo" you choose an image file from your computer. A note says "PNG, JPEG or GIF, at most 500 KB and 1000 x 300
pixels. It is stored as a PNG." The buttons are "Upload logo" and "Remove logo". "Remove logo" is greyed while no logo
is set.

Steps:

1. To set or replace the logo, choose the file under "New logo" and press "Upload logo".
2. To take the logo away, press "Remove logo" and answer OK to "Remove the organisation logo?".

Messages and what to do:

- "Logo saved ([file type] [width] x [height], [size] KB).": the logo was saved. It replaces the logo before.
- "Logo removed.": the logo was removed.
- "Choose an image file first.": you pressed "Upload logo" without choosing a file.
- "The logo is larger than 500 KB.": choose a smaller file.
- "The logo must be a PNG, JPEG or GIF image.": choose a file of one of those types.
- "The logo must be at most 1000 x 300 pixels (this one is [width] x [height]).": make the image smaller.
- "The file is not a valid image (it is damaged or incomplete)." and "The file is not a valid image.": choose another
  file.
- "No logo is set.": there is no logo to remove.
- "Only an Admin can change system settings." and "Your session is no longer valid. Please log in again.": nothing was
  saved. Sign in again as an Admin.
- "Record Not Saved": nothing was saved. Try again.

### Reset Password

Purpose: sets the password of a user back to the default password and tells the user by mail. At the next sign-in the
user must choose a new password. A reset also ends a sign-in pause at once. Only you use this screen.

Fields and buttons: the heading "Reset Password", with "Admin / Reset Password" above it; in the card "Choose a user", the drop-down "User" and the button "Reset Password". The drop-down
lists the active and the inactive users by name and login; an inactive user is marked "(inactive)". When you choose a user, their details are shown under the drop-down and the button appears.
When sign-in to the user's account is paused after 5 failed tries in a row, the details end with the line "Sign-in : Paused after 5 failed tries, until [date and time]. Resetting the password ends the pause."

Steps:

1. Choose the user in the "User" drop-down.
2. Press "Reset Password" and answer "OK" to "Are you sure to reset password?".

Messages and what to do:

- "The password was reset to the default password. A mail was sent to the user. The user chooses a new password at the
  next sign-in.": the password was reset to the default password and the user was sent a mail.
- "The password was reset to the default password. No mail was sent because the user is inactive. The user chooses a new
  password at the next sign-in, once the user is active.": the user is inactive. The password was reset, in green, and
  no mail was sent.
- "The password was reset to the default password, but the mail could not be sent. The error is in the error log. The
  user chooses a new password at the next sign-in.": the password was reset, but the mail did not go out.
- "The password was not reset. Please try again.": nothing was changed; try again.

The mail goes to the address stored for the user. You cannot change it on this screen. Tell the user the default
password; the mail does not carry it. If the user is signed in when you reset the password, that session ends at the
user's next click, and the sign-in page says "Your password was changed or reset. Please sign in again."

![Reset Password, an inactive user chosen and the message after Reset Password](images/admin-reset-password-inactive-user.png)

### Department Master

Purpose: to keep the departments. Every user belongs to a department, and Managers decide for the departments they
manage. You add a department, change a department, or delete a department.

Who sees it: only you, the Admin.

Open it from the Master menu, item Department Master. The breadcrumb reads "Master / Department Master".

Fields and buttons:

- The card "Departments" shows the list. Add opens an empty form. The columns are S.No., Department Code, Department
  Name, Display Order and Status. Each row has Edit and Delete. Click a column heading to sort the list. The list shows
  10 departments on a page, with page links under it. When there is no department, the list says "No such records
  found".
- The card "Department details" is the form. A star (*) marks a box you must fill in:
  - Department Code: BMMS fills it in; you cannot change it.
  - Department Name *.
  - Display Order No *: a number from 0 to 999.
  - Status: Active or InActive. It is greyed when you add a department and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a department, the first button reads Update.

Steps:

1. To add a department, press Add, fill in the boxes and press Save.
2. To change a department, press Edit on its row, change the boxes and press Update.
3. To delete a department, press Delete on its row and answer OK to "Delete this department? This cannot be undone.".
4. Cancel closes the form without saving.

After Save, Update or Delete the list is shown again with the message above it.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Display Order must be a number from 0 to 999.": type a whole number from 0 to 999 in Display Order No. The form
  stays open.
- "Department Name is required field" and "Display Order is a required field.": fill in the box that the message names.
  The form stays open.
- "Duplicate Department not allowed": another department has this name (capital letters make no difference). Choose
  another name.
- "Record Deleted Successfully": the department was deleted.
- "This department cannot be deleted: it is mapped to [names]. Remove it from them in User Master first, or make it
  inactive.": some users still have the department. Remove it from them in User Master, or change the Status of the
  department to InActive.
- "This department cannot be deleted: it is used in the department history of users. Make it inactive instead.": change
  the Status of the department to InActive.
- "You cannot delete this record, because it has references.": the department is in use. Make it inactive instead.
- The messages of a save are in "Saving a department" below.

Notes: the other screens offer only the active departments.

![Department Master, the list of the departments](images/admin-department-master-list.png)

#### Saving a department

When you save a department BMMS checks your account first. If your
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
  reads "Dashboard (read only), Minutes report, Followup report, Followup Summary report". Executive reads
  "Dashboard, Followup page (read only)". These roles approve nothing. The role names are read as they are today, so
  the matrix shows Executive for earlier dates as well, also for dates when the role was named MD Secretariat.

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

Change log rows saved before the role MD Secretariat was renamed Executive keep the old name; they are not changed
afterwards.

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

![Governance Matrix, an earlier date with its notes](images/admin-governance-matrix-earlier-date.png)

![Governance Matrix, the Change log view](images/admin-governance-matrix-change-log.png)

![Governance Matrix, the print preview](images/controller-governance-matrix-print-preview.png)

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
3. To delete a member, press Delete on its row and answer OK to "Delete this member? This cannot be undone.".
4. Cancel closes the form without saving.

After Save, Update or Delete the list is shown again with the message above it.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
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

![Member Master, the member form opened with Edit](images/controller-member-master-form.png)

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
3. To delete a committee, press Delete on its row and answer OK to "Delete this committee? This cannot be undone.".
4. Cancel closes the form without saving.

After Save, Update or Delete the list is shown again with the message above it.

When a committee is saved, BMMS sends a mail "Committee ([Committee Code]) has been Created" for a new committee and
"Committee ([Committee Code]) has been Updated" for a change. The mail lists the Committee Code, Committee Name, Is
Board and Incorporation Date. It goes to you, the person who saved, and by blind copy to every other active user who is not the Admin
role and has a mail address. The alert of it goes to the same other users, also to those without a mail address. An
inactive user gets neither. When no other user has a mail address, no mail is sent at all, not even to you, and the
screen says so in green (see below). An address that is not valid is skipped without a message. The committee is saved in every case; the mail follows the save.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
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
- "Meeting starting no must be greater than zero.": type 1 or more in Meeting Start No.
- "Record deleted successfully.": the committee was deleted.
- "This is a master record, so you cannot delete it.": this committee is a master record and cannot be deleted.
- "You cannot delete this record, because it has references.": the committee is in use, so it cannot be deleted.

![Committee Master, the list of the committees](images/controller-committee-master-list.png)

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
4. To take a member off the committee, press Delete on the row and answer OK to "Remove this member from the committee?".
5. Cancel closes the form without saving.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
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

![Committee Member Tagging, the list of the members of a committee](images/controller-committee-member-tag-list.png)

### Meeting Master

Purpose: to create the meetings of a committee, and to change or delete a meeting while it is open for change. BMMS
gives each new meeting the next number of its committee. The Dashboard shows a new meeting as "Open for submission".

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Meeting Master. The breadcrumb reads "Master / Meeting Master".

Fields and buttons:

- The card "Meetings" has the drop-down "Committee Name" ("- Select -", then the active committees) and Add. When you
  choose a committee, its meetings are listed. The columns are S.No., Meeting No, Committee Name, Place, Venue, Meeting
  Date, Meeting Time (the time, followed by "Hrs."), Agenda Submission Date, Edit and Delete. Click a column heading to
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
4. To delete a meeting, press Delete on its row and answer OK to "Delete this meeting? This cannot be undone.".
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

![Meeting Master, the meeting form opened with Edit](images/controller-meeting-master-form.png)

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
4. To delete a row, press Delete on it and answer OK to "Remove this member from the meeting?".
5. Cancel closes the form without saving.

Messages and what to do:

- "Committee Name is required field" and "Meeting No is required field": you pressed Add before you chose them. Choose
  the committee and the meeting first.
- "No UnTagged Members Available for this Meeting": no member is left to invite. The committee's own members, the members
  already tagged and every Chairman, Director or Managing Director are never offered. Add the person on Member Master
  with a designation other than Chairman, Director or Managing Director, then press Add again.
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

![Meeting Member Tagging, a committee and a meeting chosen](images/controller-meeting-member-tag-list.png)

### Attendance

Purpose: to record who was present at a meeting and who chaired it. The screen lists the members of the committee and
the members tagged to the meeting.

Who sees it: the Controller and the Admin.

Open it from the Master menu, item Attendance. The screen is headed "Attendance", with "Master / Attendance" above the
heading.

Fields and buttons:

- In the card "Meeting": "Committee Name" and "Meeting No", both drop-downs with a star (*). Meeting No lists the meetings of the
  committee you chose. When you choose a meeting, the two lists and the buttons appear.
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

![Attendance, a meeting chosen with the chairman and the ticked members](images/controller-attendance-meeting.png)

### Designation Master

Purpose: to keep the designations, the job titles you choose for members and for users. You add a designation, change a
designation, or delete a designation.

Who sees it: only you, the Admin.

Open it from the Master menu, item Designation Master. The breadcrumb reads "Master / Designation Master".

Fields and buttons:

- The card "Designations" shows the list. Add opens an empty form. The columns are S.No., Designation Code,
  Designation Name and Status. Each row has Edit and Delete. Click a column heading to sort the list. When there is no
  designation, the list says "No such records found".
- The card "Designation details" is the form. A star (*) marks a box you must fill in:
  - Designation Code: BMMS fills it in; you cannot change it.
  - Designation Name *.
  - Status: Active or InActive. It is greyed when you add a designation and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a designation, the first button reads Update.

Steps:

1. To add a designation, press Add, type the Designation Name and press Save.
2. To change a designation, press Edit on its row, change the boxes and press Update.
3. To delete a designation, press Delete on its row and answer OK to "Delete this designation? This cannot be undone.".
4. Cancel closes the form without saving.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Successfully Saved": the designation was saved. The list is shown again.
- "Record Not Saved": the designation was not saved. Try again.
- "Designation Name is required field": type the Designation Name. The form stays open.
- "Duplicate Designation not allowed": another designation has this name (capital letters make no difference). Choose
  another name.
- "Record Deleted Successfully": the designation was deleted.
- "You cannot delete this record, because it has references.": the designation is in use, so it cannot be deleted.

Notes: Member Master and User Master offer only the active designations. To stop offering a designation, change its
Status to InActive.

![Designation Master, the list of the designations](images/admin-designation-master-list.png)

### Member Type

The menu item Member Type opens the page "Member Type Master".

Purpose: to keep the member types, the capacities in which a member is tagged (for example Chairman or Invitee). Each
type is used either on committees or on meetings. You add a member type, change one, or delete one.

Who sees it: only you, the Admin.

Open it from the Master menu, item Member Type. The page is headed "Member Type Master" and the breadcrumb reads
"Master / Member Type Master".

Fields and buttons:

- The card "Member types" shows the list. Add opens an empty form. The columns are S.No., Member Type Code, Member Type
  Name, Used On, Display Order and Status. Each row has Edit and Delete. Click a column heading to sort the list.
- "Used On" says which page offers the type: Committee (Committee Member Tag / UnTag) or Meeting (Meeting - Member Tag /
  UnTag). Each of those pages lists the active types in display order.
- A reserved type shows " (reserved)" after its name. The application uses it for the minutes and the notices, so Edit
  and Delete are greyed on its row. Hold the pointer on them to read "Reserved member type: it cannot be changed"
  (Edit) and "Reserved member type: it cannot be deleted" (Delete).
- A type that is in use cannot be deleted or moved to the other page. Delete is greyed on its row; hold the pointer on
  it to see how many committee and meeting member rows use the type. Make the type inactive instead.
- The card "Member type details" is the form. A star (*) marks a box you must fill in:
  - Member Type Code *: up to 50 characters.
  - Member Type Name *: up to 50 characters.
  - Used On *: "- Select -", Committee or Meeting. When the type is in use, the box is greyed and a note says "In use on
    [n] committee and [m] meeting member rows, so it stays on this page."
  - Display Order: a number from 0 to 9999. Lower numbers come first in the drop-downs and the minutes.
  - Status: Active or InActive. It is greyed when you add a type and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a type, the first button reads Update.

Steps:

1. To add a member type, press Add, fill in the boxes and press Save.
2. To change a member type, press Edit on its row, change the boxes and press Update.
3. To delete a member type, press Delete on its row and answer OK to "Delete this member type? This cannot be undone.".
4. Cancel closes the form without saving.

Messages and what to do:

- "Successfully Saved": the member type was saved. The list is shown again.
- "Member Type Code is required field", "Member Type Name is required field" and "Used On is required field": fill in
  the box that the message names. The form stays open.
- "Display Order must be a number from 0 to 9999.": type a whole number in that range.
- "Member Type Code must be 1 to 50 characters, without line breaks, tabs or characters the database cannot store." and
  "Member Type Name must be 1 to 50 characters, without line breaks, tabs or characters the database cannot store.":
  correct the box. The form stays open.
- "Choose where the member type is used: Committee or Meeting." and "Choose a status.": choose a value in that box.
- "Another member type already has this code." and "Another member type already has this name.": choose another code
  or name.
- "This member type is in use ([n] member rows), so it cannot be moved to the other tagging page.": keep Used On as it
  is. The form stays open.
- "This member type is in use ([n] member rows), so it cannot be deleted. You can make it inactive instead.": change its
  Status to InActive.
- "This member type no longer exists. Reload the page.": reload the page.
- "Only an Admin can change member types." and "Your session is no longer valid. Please log in again.": sign in again
  as an Admin.
- "Record Not Saved": the member type was not saved. Try again.
- "Record Deleted Successfully": the member type was deleted.

![Member Type Master, the list of the member types](images/admin-member-type-list.png)

### Subject Type

Purpose: to keep the subject types, the kinds of subject that a person chooses for a new agenda item. You add a subject
type, change one, or delete one.

Who sees it: only you, the Admin.

Open it from the Master menu, item Subject Type. The page is headed "Subject Type Master" and the breadcrumb reads
"Master / Subject Type Master".

Fields and buttons:

- The card "Subject types" shows the list. Add opens an empty form. The columns are S.No., Subject Type Code, Subject
  Type Name, Display Order and Status. Each row has Edit and Delete. The list is in display order, lower numbers first;
  click a column heading to sort it another way. When there is no subject type, the list says "No such records found".
- The card "Subject type details" is the form. A star (*) marks a box you must fill in:
  - Subject Type Code: BMMS fills it in; you cannot change it.
  - Subject Type Name *.
  - Display Order No *: a number from 0 to 999.
  - Status: Active or InActive. It is greyed when you add a subject type and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a subject type, the first button reads Update.

Steps:

1. To add a subject type, press Add, fill in the boxes and press Save.
2. To change a subject type, press Edit on its row, change the boxes and press Update.
3. To delete a subject type, press Delete on its row and answer OK to "Delete this subject type? This cannot be undone.".
4. Cancel closes the form without saving.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Successfully Saved": the subject type was saved. The list is shown again.
- "Record Not Saved": the subject type was not saved. Try again.
- "Display Order must be a number from 0 to 999.": type a whole number from 0 to 999 in Display Order No. The form
  stays open.
- "Subject Type Name is required field" and "Display Order is a required field.": fill in the box that the message names.
  The form stays open.
- "Duplicate Subject Type not allowed": another subject type has this name (capital letters make no difference). Choose
  another name.
- "Record Deleted Successfully": the subject type was deleted.
- "You cannot delete this record, because it has references.": the subject type is in use, so it cannot be deleted.

![Subject Type Master, the list of the subject types](images/admin-subject-type-list.png)

### Decision Type

Purpose: to keep the decision types, the choices offered as the Decision of a minute in Update Minutes. You add a
decision type, change one, or delete one.

Who sees it: only you, the Admin.

Open it from the Master menu, item Decision Type. The page is headed "Decision Type Master" and the breadcrumb reads
"Master / Decision Type Master".

Fields and buttons:

- The card "Decision types" shows the list. Add opens an empty form. The columns are S.No., Decision Type Code,
  Decision Type Name and Status. Each row has Edit and Delete. Click a column heading to sort the list. When there is
  no decision type, the list says "No such records found".
- The card "Decision type details" is the form. A star (*) marks a box you must fill in:
  - Decision Type Code: BMMS fills it in; you cannot change it.
  - Decision Type Name *.
  - Status: Active or InActive. It is greyed when you add a decision type and open when you edit one.
- The form has the buttons Save and Cancel. When you edit a decision type, the first button reads Update.

Steps:

1. To add a decision type, press Add, type the Decision Type Name and press Save.
2. To change a decision type, press Edit on its row, change the boxes and press Update.
3. To delete a decision type, press Delete on its row and answer OK to "Delete this decision type? This cannot be undone.".
4. Cancel closes the form without saving.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Successfully Saved": the decision type was saved. The list is shown again.
- "Record Not Saved": the decision type was not saved. Try again.
- "Decision Type Name is required field": type the Decision Type Name. The form stays open.
- "Duplicate Decision Type not allowed": another decision type has this name (capital letters make no difference).
  Choose another name.
- "Record Deleted Successfully": the decision type was deleted.
- "You cannot delete this record, because it has references.": the decision type is in use, so it cannot be deleted.

Notes: Update Minutes offers only the active decision types. To stop offering a decision type, change its Status to
InActive.

![Decision Type Master, the list of the decision types](images/admin-decision-type-list.png)

### Backup Database

Purpose: to make a backup copy of the BMMS database, and to keep a list of the backups that were made.

Who sees it: only you, the Admin.

Open it from the Admin menu, item Backup Database. The screen is headed "Backup Database", with "Admin / Backup Database"
above the heading.

Fields and buttons:

- The card "Backup": a note, "Note : Backup files are saved in the backup folder of the database server, not on this
  web server. Your database administrator can copy them from there." Under the note, the button "Backup Database".
- The card "Backups": the list of the backups made. The columns are S.No., Backup File Name, Backup By, Backup Date Time and User IP
  Address. Backup By shows the name and the login of the person who made the backup ("Name (login)"). Click a column
  heading to sort the list. When no backup was made, the list says "No such records found".

Steps:

1. Press "Backup Database".
2. Answer OK to "Do you want to back up the database now? This can take a few minutes.".
3. Wait for the message "The database was backed up to the file ...", which names the new file. The new backup is one
   more row in the list. Its file name starts with "SqlBakup-", followed by the date and the time of the backup.

Messages and what to do:

- "The database was backed up to the file ...": the backup was made; the message names the file.
- "The database could not be backed up. The error is in the error log. Try again; if it fails again, ask your BMMS
  support to check the backup folder of the database server.": no backup was made and no row was added to the list.
  You stay on the same screen. Try once more; if it fails again, tell your organisation's BMMS support.
- The note "Note : Backup is not available on this database. Ask your database administrator or hosting provider
  about backups." and the button greyed: this database cannot be backed up from BMMS (for example a database in the
  cloud). Ask your database administrator or the hosting provider how the backups are made.

Notes: the backup file stays in the backup folder of the database server; your database administrator can copy it
from there. Reset Database deletes the list but not the files: see "Reset Database". A backup holds all the data of
BMMS: keep the backup files and any copies where only authorised people can read them.

Regular backups: your organisation owns the regular backups of BMMS. Make one every day at a fixed time. Your
organisation's BMMS support can set up a daily backup on the server that runs by itself; this screen is for a backup
made by hand, for example before a big change.

### SMTP Configuration

Purpose: to keep the mail settings that BMMS uses to send every mail: the mail server, the login if the server needs
one, the sender address and an address that gets a blind copy.

Who sees it: only you, the Admin.

Open it from the Admin menu, item SMTP Configuration. The screen is headed "SMTP Configuration", with "Admin / SMTP
Configuration" above the heading. The boxes are in the card "Mail server".

Fields and buttons:

- SMTP Server * and SMTP Server Port *.
- User Name and Password. The Password is shown as stars (****************), never as the real password. When the server
  needs no login, both boxes are empty. A line under the boxes says: "User Name and Password: fill both for a mail
  server that needs a login, or leave both empty for one without login."
- From Mail Id *: the address every mail goes out from.
- Bcc: the address that gets a blind copy of every mail. See "Alerts and mails you receive".
- Use secure connection (STARTTLS): a tick box. A help line below the boxes says: "Use secure connection (STARTTLS): tick it when
  the mail server asks for it, usually on port 587. A server that only accepts SSL from the start (port 465) is not
  supported." Your mail provider tells you whether the server needs it.
- When you open the screen, the boxes and the tick box are greyed and the button is Edit. After you press Edit, the
  boxes are open and the buttons are Update and Cancel.

Steps:

1. Press Edit.
2. Change the boxes, and tick "Use secure connection (STARTTLS)" when the mail server asks for it. The saved password
   is not shown: when the server needs a login, type the Password again, even if you do not change it. The Password box
   does not take a space, a full stop, a comma or a semicolon.
3. Press Update. Cancel closes the boxes again without saving; the saved settings stay.

BMMS starts with mail settings that send no real mail (the standard setting). Until you enter real settings here, every
mail fails.

Messages and what to do:

- If your session ended, or your role may not make this change, Save, Update or Delete changes nothing and a message says so: see "Common problems" at the end of this manual.
- "Successfully updated.": the settings were saved. The boxes are greyed again.
- "SMTP Server is required field", "SMTP Server Port is required field" and "From Mail Id is required field": fill in
  the box that the message names.
- "User Name and Password go together: fill both, or leave both empty for a mail server without login": fill in both
  boxes, or empty both.
- "Invalid E-Mail Id": From Mail Id must be one plain address. A name with an address in angle brackets, or several
  addresses, are refused.

![SMTP Configuration, the saved settings with the boxes greyed](images/admin-smtp-configuration.png)

### Audit Trail

Purpose: to show the changes that BMMS recorded: what was changed, by whom and when. You read the record for a period,
for all users or for one user. Nothing on the screen can be changed.

Who sees it: only you, the Admin.

Open it from the Admin menu, item Audit Trail. The screen is headed "Audit Trail", with "Admin / Audit Trail" above the
heading. The boxes are in the card "Find changes" and the list in the card "Changes".

Fields and buttons:

- "From Date" (*) and "To Date". Both start with today's date. The Tab key reaches them, but you cannot type in them:
  press the small calendar picture beside the box and choose the date (dd-MMM-yyyy). The line "Pick the dates with the
  calendar buttons." stands under the To Date box.
- "User": "- All -", then every user, also the inactive users and the protected system account, written "Name
  (login)" (with " (inactive)" after an inactive user).
- The button Submit.
- The list under the boxes. It grows with the screen: scroll the page to see all the rows. The columns are S.No., Audit Table, Key Field, Key Value, Field Name, Update By and Update
  On. Update By shows "Name (login)", or "(unknown user)" for a user that no longer exists. Update On shows the date
  and the time, for example 30-11-2026 12:14:22 PM. Click a column heading to sort the list.
  When nothing was recorded for your choice, the list says "No such records found".

Steps:

1. When you open the screen, the list shows the records of today for all users.
2. To look at another period or one user, choose the dates and the user and press Submit.

Notes: a change of the setting "Department without an active Manager" is written to the audit trail (see System
Settings). If To Date is earlier than From Date, the list is empty.

![Audit Trail, the list for one user and two days](images/admin-audit-trail.png)

### Reset Database

Warning: Reset Database erases all the data in BMMS. It cannot be undone. Use it only on a test database, never on a
database whose data you need.

Purpose: to bring the database back to its first state, with only the default data. Only you can open it.

Open it from the Admin menu, item Reset Database. The breadcrumb reads "Admin / Reset Database".

Fields and buttons: the screen has three cards.

- "What a reset does". It names the database that will be reset (in bold). A reset permanently deletes every committee,
  meeting, agenda item, minute, action item, alert, member, user, role and master record, and the login, backup, mail and
  change audit. It then makes the default data again: one default user for each role, the default department Admin,
  the roles, designations, member, decision and subject types, and the committee Board of Directors. It keeps the
  organisation settings and logo, and the other system settings. It replaces the mail settings (SMTP Configuration) by
  the default that sends no real mail (the standard setting). Afterwards you are signed out. Sign in as admin with the
  default password: BMMS asks you to choose a new one at once. The other default users also start with the default
  password, and BMMS asks each of them for a new one at the first sign-in; they belong to the department Admin:
  before the site opens to users, sign in as each of them and choose a new password, or deactivate the ones you do
  not need. If anything goes wrong during the reset, nothing is changed.
- "Files that a reset does not remove". A reset does not remove the uploaded files. A list with the columns Folder and
  Files shows how many files each of five upload folders holds: the agenda attachments, the agenda texts, the member
  photos, the member resumes and the database backups. After a reset the agenda numbers and the member codes start
  again, so a new upload with the same number or code and file name replaces an old file. Remove these files
  separately if they must go.
- "Confirm". The box "Type the database name" and the button "Reset Database". The name to type is the one shown in
  the first card; capital letters do not matter.

Steps:

1. Read the first card. Check the database name.
2. Type the database name in "Type the database name".
3. Press "Reset Database". BMMS asks a question that repeats what the reset deletes and keeps and ends with "Continue?".
   Answer OK only if you are sure.
4. While the reset runs, a box says "Reset in progress, please wait." It can take a few minutes. Do not close or reload
   the screen. When the reset is done, the sign-in page opens.

Messages and what to do:

- "The name you typed is not the name of this database. Nothing was changed.": type the name shown on the screen.
- "The reset did not run; nothing was changed. The error is in the error log.": nothing was changed. Tell your
  organisation's BMMS support; the details are kept in the error log, which they can read.
- "The page got no answer from the server. The reset may have finished: sign in again as admin to check.": the screen
  lost the answer. Sign in again as admin.
- "Only an Admin can reset the database. Nothing was changed." and "Your session is no longer valid. Please log in
  again.": sign in again as an Admin.

Notes: after a reset only the default users exist: you (admin) and one user for each of the other roles, all in the
department Admin and all with the default password. Before anyone else uses BMMS, sign in as each of them and choose a
new password, or Deactivate on User Master the ones you do not need. Every mail fails until you enter real settings on
SMTP Configuration. Before the first meeting, the members must be created on Member Master and tagged to the Board of
Directors on Committee Member Tag / UnTag.

## Tasks by goal

Each task below is a short list of what to do. For the detail of a screen, see its section under "Screens".

### Add a user

1. Open "User Master" in the Master menu. Press Add.
2. Fill in the boxes marked with a star (*): User Name, Department, Role, Designation, Email Id, User ID, Password and Confirm Password. Choose the Reporting Person if the user has one. For a Manager, tick the departments the Manager decides for.
3. Press Save. BMMS says "Successfully Saved. The user chooses a new password at the next sign-in." and the list is shown again. Tell the user the User ID and the password you typed.

The password follows "Password rules" under "Signing in and your password". See "User Master" under "Screens" for the fields and the messages.

### Make a person a Manager, or give a Manager another department

1. Open "User Master" in the Master menu. Press Edit on the row of the person.
2. Choose the Role Manager. The list "Departments managed" appears. Tick the departments the Manager decides for. The home department is always ticked.
3. Press Update. The new Manager gets an unread alert for every item of those departments that is waiting for a Manager, on a meeting whose agenda is still open and whose date is today or later.

See "Managers and their departments" under "User Master".

### Deactivate or activate a user

1. Open "User Master" in the Master menu.
2. Press Deactivate on the row of the user (Activate for an inactive user).
3. BMMS asks "Deactivate [login]? They will no longer be able to log in. Their history is kept." (for Activate: "Activate [login]? They will be able to log in again."). Press OK.
4. BMMS says "User deactivated" or "User activated".

A user with history cannot be deleted: deactivate the user instead. See "User Master" under "Screens".

### Reset a password

1. Open "Reset Password" in the Admin menu. Choose the user in the "User" drop-down.
2. Press "Reset Password" and answer OK to "Are you sure to reset password?".
3. BMMS says "The password was reset to the default password. A mail was sent to the user. The user chooses a new password at the next sign-in." The password is now the default password, a sign-in pause of the user has ended, and the user is sent a mail.

See "Reset Password" under "Screens" for the other messages.

### Choose a Reporting Person

1. Open "User Master" in the Master menu. Press Add for a new user, or Edit on the row of the user.
2. Set the Department first. The Reporting Person list then holds the active Controllers and the active Managers of that department, never the person themselves; "- Select -" is always allowed.
3. Choose the Reporting Person and press Save (or Update).

When you change the Department, the Reporting Person is set to "- Select -" and you choose again. See "Managers and their departments" under "User Master".

### Add or change a department, designation, member type, subject type or decision type

1. Open the screen in the Master menu: Department Master, Designation Master, Member Type, Subject Type or Decision Type.
2. To add one, press Add, fill in the boxes and press Save. To change one, press Edit on its row, change the boxes and press Update.
3. The list is shown again with the message above it.

A department, designation, member type or decision type that is in use cannot be deleted: change its Status to InActive instead. See "Department Master", "Designation Master", "Member Type", "Subject Type" and "Decision Type" under "Screens".

### Set "Department without an active Manager"

1. Open "System Settings" in the Admin menu. Find the card "Department without an active Manager".
2. Under "A new agenda item is" choose "Refused (default)" or "Sent to the Controller".
3. Press Save in that card. BMMS says that the setting is now in use. Saving one card does not save the others.

See "Department without an active Manager" under "System Settings".

### Enter the organisation details and the logo

1. Open "System Settings" in the Admin menu. In the card "Organisation details (printed on notices, minutes, reports and certificates)" fill in the boxes and press "Save organisation details". BMMS says "Organisation details saved."
2. In the card "Organisation logo (printed at the top of PDFs and reports)", choose the image file under "New logo" and press "Upload logo". The file is a PNG, JPEG or GIF of at most 500 KB and 1000 x 300 pixels.
3. To take the logo away, press "Remove logo" and answer OK to "Remove the organisation logo?".

See "Organisation details" and "Organisation logo" under "System Settings".

### Enter the mail settings

1. Open "SMTP Configuration" in the Admin menu. Press Edit.
2. Change the boxes: SMTP Server, SMTP Server Port, User Name and Password (fill both for a mail server that needs a login, or leave both empty), From Mail Id and Bcc. Tick "Use secure connection (STARTTLS)" when the mail server asks for it (usually on port 587). The saved password is not shown: when the server needs a login, type the Password again.
3. Press Update. BMMS says "Successfully updated."

BMMS starts with mail settings that send no real mail (the standard setting). Until you enter real settings here, every mail fails. See "SMTP Configuration" under "Screens".

### Make a backup

1. Open "Backup Database" in the Admin menu. Press "Backup Database".
2. Answer OK to "Do you want to back up the database now? This can take a few minutes.".
3. The message "The database was backed up to the file ..." names the new file, and the list has one more row. The file name starts with "SqlBakup-", followed by the date and the time of the backup.

If the message says that the database could not be backed up, no backup was made. See "Backup Database" under "Screens".

### Read the Audit Trail

1. Open "Audit Trail" in the Admin menu. The list shows the records of today for all users.
2. To look at another period or one user, choose "From Date" and "To Date" with the small calendar picture, choose the "User" and press Submit.

Nothing on the screen can be changed. See "Audit Trail" under "Screens".

### Look at the Governance Matrix

1. Open "Governance Matrix" in the Admin menu.
2. In the Matrix view, choose the date in "As on", the Department and the Transaction, and press Show.
3. To see the changes made to users, departments and two settings, press "Change log", choose the dates, the user, the department and the change type, and press Show.
4. Press "Print", "Export to Excel (CSV)" or "Export to PDF" to print or save what you see.

Nothing on this screen can be changed or saved. See "Governance Matrix" under "Screens".

### Set up a committee or a meeting

The Admin has the same Master screens as the Controller. In the Master menu:

1. Open "Committee Master", press Add, fill in the boxes and press Save.
2. Open "Committee Member Tag / UnTag", choose the committee, press Add, choose the Member Name, the Member Type and the Appointment Date, and press Save. A member who is not in the list is added on "Member Master" first.
3. Open "Meeting Master", choose the committee, press Add, fill in the boxes and press Save. A meeting can be added for a committee only after members are tagged to it.
4. Open "Meeting - Member Tag / UnTag", choose the committee and the meeting, press Add, choose the Member Name and the Member Type, and press Save.

See "Committee Master", "Committee Member Tag / UnTag", "Meeting Master" and "Meeting - Member Tag / UnTag" under "Screens". The mail and the alert of a saved meeting or committee are in "Alerts and mails you receive".

## Alerts and mails you receive

You receive no alert and no mail about agenda items, meetings or committees. BMMS no longer even writes these alerts
for the Admin role. If you are the Reporting Person of a Manager or of the Controller, you get no copy of the "has been
Created" mail of their items.

The Admin role is not in the list of those who get the mail of a meeting or a committee another person saved, and BMMS does not
give you the action items of finalised minutes. If you save a meeting or a committee yourself (the Meeting and Committee screens
are open to you and to the Controller), the "has been Created" or "has been Updated" mail goes to you, the person who saved, and
by blind copy to every other active user who is not the Admin role and has a mail address. The alert of it goes to the same other
users, also to those without a mail address. An inactive user gets neither. When no other user has a mail address, no mail is sent
at all, not even to you, and the screen says so in green (see "Committee Master" and "Meeting Master" under Screens). An address
that is not valid is skipped without a message. Action items given to the Admin role before are kept and shown to nobody.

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
  default password, but the mail could not be sent. The error is in the error log. The user chooses a new password at
  the next sign-in."

## Common problems

| Message or symptom | Cause | What to do |
|---|---|---|
| "Not saved: this Manager is still needed." | The change was refused and nothing was changed. One line says why: items still open for approval, items of meetings whose date has passed and whose agenda was never finalized, or the last active Manager of a department. | Give the department another active Manager, or ask the Controller to finalize the agenda, then try again. See "Managers and their departments" under "User Master". |
| "This is the last active Controller. It cannot be deleted, deactivated or given another role." (the same for "the last active Admin") | BMMS keeps one active Admin and one active Controller. | Make another user an Admin or a Controller first. |
| "Not saved: the Reporting Person must be a Manager of the user's department or a Controller. Choose another, or - Select -." | The chosen Reporting Person is not allowed: a person shown "(not allowed now)", or one who stopped being allowed since the page was opened. Nothing was saved and the form stays open. | Choose another Reporting Person, or "- Select -", and save again. |
| "Duplicate Login User Id not allowed" or "Not saved: another user already has this User ID. Choose another one. Nothing was changed." | Another user, active or inactive, has this User ID, perhaps with other capital or small letters. | Choose another User ID. |
| "Not saved: the User ID must have 1 to 12 characters, with no spaces, full stops or semicolons. Nothing was changed." | The User ID is empty, too long, or has a space, a full stop or a semicolon. | Correct the User ID and save again. |
| A user cannot sign in: "The user ID or password is not correct. After 5 failed tries in a row, sign-in is paused for 15 minutes." | The user typed a wrong User ID or password, or sign-in to the account is paused after 5 failed tries in a row. Reset Password shows the line "Sign-in : Paused ..." while it lasts. | The user waits 15 minutes, or you reset the password on Reset Password: that ends the pause, and the user chooses a new password at the next sign-in. |
| "This user cannot be deleted: these users have them as reporting person, or were created or last updated by them: [names]." or "This user cannot be deleted because they have history: [history]." or "You cannot delete this record, because it has references." | The user is still named for other users, or has history, or is in use. | Deactivate the user instead. See "Deactivate or activate a user" under "Tasks by goal". |
| "This department cannot be deleted: it is mapped to [names]. Remove it from them in User Master first, or make it inactive." or "This department cannot be deleted: it is used in the department history of users. Make it inactive instead." | Some users still have the department, or it is used in the department history of users. | Remove the department from those users in User Master, or change the Status of the department to InActive. |
| "The password was reset to the default password, but the mail could not be sent. The error is in the error log. The user chooses a new password at the next sign-in." | The password was reset, but the mail did not go out. | Tell your organisation's BMMS support; the details are kept in the error log, which they can read. Tell the user the default password (see "Reset Password" under "Screens"). |
| "User Name and Password go together: fill both, or leave both empty for a mail server without login" (SMTP Configuration) | Only one of the two boxes is filled in. | Fill in both boxes, or empty both. |
| "Invalid E-Mail Id" (SMTP Configuration) | From Mail Id must be one plain address. A name with an address in angle brackets, or several addresses, are refused. | Type one plain address in From Mail Id. |
| A screen says that the item was saved but the mail could not be sent, and that the error is in the error log (for example "The agenda item was saved, but the mail could not be sent. The error is in the error log.") | BMMS starts with mail settings that send no real mail (the standard setting). Until you enter real settings on SMTP Configuration, every mail fails. The item itself stays saved. | Enter the real mail settings. See "Enter the mail settings" under "Tasks by goal". |
| Backup Database: "The database could not be backed up." | No backup was made and no row was added to the list. | Try once more. If it fails again, tell your organisation's BMMS support: they check the backup folder of the database server. |
| Backup Database: "Backup is not available on this database." and the button greyed | This database cannot be backed up from BMMS (for example a database in the cloud). | Ask your database administrator or the hosting provider how the backups are made. |
| "Nothing was saved. The text contains characters that are not allowed, such as < or &#. Remove them and save again." | A box holds characters that BMMS does not allow, such as a "<" followed by a letter, or "&#". | Remove them and save again. On a short "Not saved" page, press "Go back" first. |
| "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role." (on a delete: "Nothing was deleted: your role does not allow this change. ...") | On Meeting Master, Meeting - Member Tag / UnTag, Attendance, Member Master, Committee Master, Committee Member Tag / UnTag, Designation Master, Subject Type, Decision Type, SMTP Configuration, or a delete on Department Master: your role was changed while you were signed in, or your account no longer has the Admin role. Nothing was changed. | Sign in again. If the message comes back, ask another Admin or your organisation's BMMS support to check your role. |
| "Your session is no longer valid. Please log in again." after Save, Update or Delete on Member Master, Committee Master, Committee Member Tag / UnTag, Designation Master, Subject Type, Decision Type, Member Type or SMTP Configuration, or a delete on Department Master | Your session ended, or your account was made inactive while you were signed in. Nothing was changed. | Sign in again. If your account is inactive, ask another Admin or your organisation's BMMS support. |
| "Not saved: your account is not active. Sign in again. Nothing was changed." after Save on Department Master | Your session ended, or your account was made inactive while you were signed in. Nothing was changed. | Sign in again. If your account is inactive, ask another Admin or your organisation's BMMS support. |
| "Access denied" with the line "Your role does not have access to this page." | Your role does not use that page. | Press "Back to home" to return to the Dashboard. If you need the page, ask your organisation's BMMS support. |

For other messages, see the Messages table of the screen concerned.

## Quick reference

Your menus and screens

- Your menu has "Master" and "Admin". It has no "Home" item: to come back to the Dashboard, use the "Alerts" link in the header.
- Master: Department Master, Designation Master, Member Type, Subject Type, Decision Type, User Master, Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag and Attendance.
- Admin: Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail, Governance Matrix and Reset Database.
- The header at the top of each screen shows "Name | Role" and the links "Alerts", "Change Password" and "Logout".

The screens only you use

- In the Master menu: Department Master, Designation Master, Member Type, Subject Type, Decision Type and User Master.
- In the Admin menu: Reset Password, Backup Database, SMTP Configuration, System Settings, Audit Trail and Reset Database.
- The Governance Matrix, and Member Master, Committee Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member Tag / UnTag and Attendance, you share with the Controller.

The standard settings

- User ID: 1 to 12 characters (the standard setting), no space, full stop or semicolon, not the same as another user's, whatever the capitals.
- Password: at least 8 and at most 64 characters (the standard setting), with a capital letter, a small letter, a number and a sign. You choose a new one at your first sign-in and after a reset.
- Session: BMMS ends it after 10 minutes without a click (the standard setting).
- Mail: BMMS starts with mail settings that send no real mail (the standard setting). Until you enter real settings on SMTP Configuration, every mail fails.

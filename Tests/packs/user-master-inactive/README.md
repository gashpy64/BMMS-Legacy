# user-master-inactive pack (step SX11, database step 74)

User Master opens the Edit form of a user whose department or designation is inactive: that entry is added to its
list as "<name> (inactive)" and chosen. While it is still chosen, Update is refused for an active user and allowed for
an inactive user (the stored value is kept). Activate is refused while the user's home department or designation is
inactive. Since step 74 a department or designation that users have cannot be made inactive.

Run: `pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -Pack user-master-inactive`. About a minute.

## The fixture it reads

| Account | Status | Department | Designation |
|---|---|---|---|
| qa_closed1 | active | QA Closed Dept (D005, inactive) | Manager |
| qa_closed2 | inactive | QA Closed Dept (D005, inactive) | Manager |
| qa_closed3 | active | Credit | QA Closed Designation (DESIGN013, inactive) |
| qa_closed4 | inactive | Credit | QA Closed Designation (DESIGN013, inactive) |
| qa_admin | active (Admin) | Admin | the pack signs in as this account |

The four qa_closed accounts never sign in. The fixture saves them while D005 and DESIGN013 are active and then makes
both inactive with a direct row change (since step 74 the procedures refuse it). Credit then has 7 users (home or a
department managed, active or inactive) and the designation Manager 16 users. The fixture check
(Tests\fixture\BMMS-Quality-Fixture-Check.sql) checks D005, DESIGN013 and the four accounts.

## Checks (`expected.json`)

All as qa_admin. "Red" is the message line with the class msg-error, "green" with msg-success.

1. Edit of qa_closed1 (active, home QA Closed Dept): the form opens (before step SX11 the error page), Department
   "QA Closed Dept (inactive)" chosen, Designation "Manager", one "(inactive)" entry in the two lists, no message.
   Update: red "Nothing was saved. Department QA Closed Dept is inactive. Choose an active department, or Deactivate
   the user first."; the form stays open. Cancel.
2. Edit of qa_closed3 (active, designation QA Closed Designation): Designation "QA Closed Designation (inactive)"
   chosen, Department "Credit". Update: red, the same text for the designation; the form stays open. Cancel.
3. Edit of qa_closed2 (inactive, home QA Closed Dept): "QA Closed Dept (inactive)" chosen. Update: green "User QA
   Closed Two was updated."; the form closes; the list shows QA Closed Dept for qa_closed2. This is the pack's one
   save; nothing changes in the row.
4. Add: the Department and Designation lists offer neither QA Closed Dept nor QA Closed Designation nor any
   "(inactive)" entry. Cancel.
5. Activate of qa_closed4 (the confirmation accepted): red "Not activated: designation QA Closed Designation is
   inactive. Reactivate it or change the user's designation first."; the row's button still reads Activate.
6. Activate of qa_closed2: red "Not activated: QA Closed Dept is inactive. Reactivate it or change the user's
   department first."; the button still reads Activate.
7. Department Master, Edit of Credit, Status InActive, Update: red "Nothing was saved. Department Credit cannot be
   made inactive: 7 users have it as their department or manage it: QA Closed Four, QA Closed Three, QA Inactive,
   QA Manager, QA Manager Four and 2 more. In User Master, move them to another department, or take it off their departments managed, first."; the form stays
   open; after Cancel the list shows Credit Active.
8. Designation Master, Edit of Manager, Status InActive, Update: red "Nothing was saved. Designation Manager cannot be
   made inactive: 16 users have it: Manager, QA Admin, QA Closed One, QA Closed Two, QA Controller and 11 more. Give
   them another designation in User Master first."; the form stays open; after Cancel Manager is Active.

## What it does not do

- It posts no department or designation that a list does not offer: ASP.NET event validation refuses it before the
  page code runs (and writes to the error log). The page's own check of such a value and the procedures' Reasons 48,
  49 and 50 are checked by `Database\BMMS-Test-InactiveInUse-Step74.sql`.
- It changes no user's department or designation and activates nobody: no mail, no release rules.
- The look of the "(inactive)" entry and of the messages at other widths is an owner check.

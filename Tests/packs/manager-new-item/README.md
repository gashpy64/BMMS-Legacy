# manager-new-item pack (step SX5, item T8; database step 59)

Since step 59 (step UD1d, rules R1 and R2 in `Database\README.md`) a Manager's new agenda item, saved at AMA and
waiting for the Controller, gives every OTHER active, non-system Manager of the item's department one unread row
marked `Alert_User_Map.RowAlertTypeCode = 'AMN'`. The Dashboard lists it as "New item by another Manager"; the
Agenda Alert panel opens the item read-only, without Approve or Reject. The creator gets no row for his own new item.

Run: `pwsh -NoProfile -File Tests/_runner/Run-Tests.ps1 -Pack manager-new-item`. In a full run: after dashboard,
two-approvers, followup, followup-reports and manager-scope; before sign-in and session-check (below).

## Files

| File | What | Who changes it |
|---|---|---|
| `expected.json` | The accounts (creator, other Manager, Controller), the committee and meeting, the Department drop-down of the form, the subject type and the subject typed, the save message, the item number and its list row, the alert text and its muted line, the remove button, the delete message. | The owner, or Claude on the owner's instruction (the build report lists it under "expectations changed"). Never the tester. |
| `pack.js` | The checks, the save and the clean-up. | Claude, in a reviewed step. Never the tester. |

## The data

| Account | Role | Departments | Why |
|---|---|---|---|
| qa_manager2 | Manager | HRD (home), Secretarial | the creator of the new HRD item |
| qa_manager4 | Manager | Credit (home), HRD | the other active Manager of HRD: gets the AMN row |
| qa_ctrl | Controller | Secretarial | the clean-up: Delete in Agenda Entry is for the Controller only |

Meeting QA1 00001 of QA Test Committee: agenda open, meeting 30 days ahead, Agenda Submission Date 20 days ahead
(`Tests\fixture\BMMS-Quality-Fixture-Dates.sql`), so it takes a Manager's new item and the save message has no
"added after the Agenda Submission Date" sentence. It holds QA1-00001-001 to -006, so the new item is QA1-00001-007.
qa_manager3 is no longer a Manager of HRD and gets no row. The site copy has no mail server: the "has been Created"
mail (To qa_manager2, Bcc the active Controllers) fails, the page says so, and the product writes one error-log entry
(Mail_Mgr, SendWebEmail, the refused connection to 127.0.0.1:25). The pack declares that one entry around the Save
(`t.expectMailRefusedEntry`), as the sign-in pack declares its Reset Password mail. Nothing must listen on port 25
(smtp4dev off): with a mail server the message would be "The agenda item was saved." (since SX10) and check 2 fails.

## Checks (`expected.json`)

0. Before any change: qa_ctrl's Agenda Entry of QA1 00001 has no item "QA SX5 manager new item". Otherwise an
   earlier pack of the same run left it (the runner restores BMMS_Quality before every run); the check fails and
   the pack changes nothing.
1. qa_manager2, Agenda Entry, QA1 00001, Add: the Department drop-down is shown with "HRD (home)" and "Secretarial",
   "HRD (home)" chosen.
2. Department "HRD (home)", Subject Type "Information", Short Text "QA SX5 manager new item", Save: the message
   "The agenda item was saved, but the mail could not be sent. If it happens again, tell your Admin."
   This is the product text (BMMS/Master/Agenda.aspx.cs) since the wording batch of step SX10, which took out the
   words about the error log.
3. The list of qa_manager2: one row "QA1-00001-007 | HRD | QA Manager Two | QA SX5 manager new item | Manager
   Approved".
4. qa_manager4's header: one unread alert more than before the Save (read by the pack just before it).
5. qa_manager4, Unread: the row "Agenda (QA1-00001-007)", bold, with the line "New item by another Manager | QA Test
   Committee | HRD | by QA Manager Two", no handled line.
6. qa_manager4 opens it: the Agenda Alert panel shows QA1-00001-007 with its Short Text, read-only; no Approve, no
   Reject; "Remove from my list"; no message in the panel.
7. qa_manager2, the creator: no row "Agenda (QA1-00001-007)" under All (every page); the header as before the Save.

Finally, also after a failure (try/finally), whenever the Save was pressed:

8. Clean-up: qa_ctrl opens Agenda Entry, QA1 00001, and deletes every item with the pack's subject (Delete, the
   browser's confirmation accepted): "Agenda item QA1-00001-007 was deleted." (step SX10; before: "Record Deleted
   Successfully").
9. No item "QA SX5 manager new item" is left in QA1 00001; a problem of the clean-up is named in this check.
10. No row "Agenda (QA1-00001-007)" is left under All for qa_manager4, qa_manager2 and qa_ctrl; qa_manager4's
    header is as before the Save.

Eleven checks when the run goes through (0 to 10); check 8 is recorded once per item deleted.

## Writes and clean-up

The Save writes one Agenda row, one Alert_Master row, its Alert_User_Map rows (qa_ctrl, the seeded Controller,
qa_user2 unmarked; qa_manager4 'AMN'; none for qa_manager2) and the Audit_Trail_Master rows of the insert. Opening the
alert marks qa_manager4's row read. The clean-up is the product's own Delete (Controller only; a Manager's Delete is
refused, "Only the Controller can delete agenda items. Nothing was deleted."): spr_DeleteAgendaByAgendaId
(`Database\BMMS-Fix-ActingUser-Step65.sql`) deletes the item's Alert_Master row, and the foreign key
FK_Alert_User_Map_Alert_Master is ON DELETE CASCADE, so every Alert_User_Map row of the item, the AMN row included,
goes with it; then the Agenda row. Left behind: the Audit_Trail_Master rows of the Save (an audit record, shown by no
page) and the identity values used. BMMS_Quality is restored and dated afresh before every run.

## Run order

After dashboard, two-approvers, followup, followup-reports and manager-scope: their counts and lists are of the
fixture as it is, and this pack's item would change them if the clean-up failed (dashboard: the meeting counts of QA1
00001, qa_ctrl's My approvals and Waiting for me, the alert counts of qa_ctrl and qa_user2, the summary cards;
manager-scope: qa_manager4's Agenda Entry lists of All and HRD). Before sign-in and session-check, which read none of
it. Run session-check last, as always.

## Not in the pack

- Approve and Reject by the Controller, and what the AMN row shows after them (ACA, ACR): they send mail. Proven by
  `Database\BMMS-Test-ManagerNewItem-Step59.sql` (R7).
- The "has been Created" mail itself (R3: To the creator, Bcc his Reporting Person and the Controllers): the site copy
  has no mail server. Owner check with smtp4dev.
- A Controller's move of the item to another department (R7, Q3) and the refresh of an Update (R8): Test 59.

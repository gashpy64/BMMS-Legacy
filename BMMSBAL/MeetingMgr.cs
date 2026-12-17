using System;
using System.Collections.Generic;
using System.Text;
using System.Data;
using BMMSDAL;

namespace BMMSBAL
{
    #region MeetingAction
    // Step AF1: the page a meeting list is for (MeetingMgr.GetMeetingsToActOn)
    public enum MeetingAction
    {
        AgendaFinalize,
        MinutesFinalize,
        MinutesConfirm
    }
    #endregion

    #region MeetingChangeResult
    /// <summary>
    /// Answer of the meeting-state procedures (BMMS-Fix-MeetingLocks.sql and
    /// BMMS-Fix-MeetingLocks-Step16.sql). Result 1 = done, 0 = refused.
    /// Reason says why (see MeetingChangeReason). ReasonDetail: the meeting's
    /// current status for reason 3, Finalized / BypassOff for reason 5, the
    /// locked fields for reason 6, the member name for reason 9.
    /// </summary>
    public class MeetingChangeResult
    {
        public int Result;
        public int Reason;
        public string ReasonDetail = string.Empty;

        // Step ML1: the fields an agenda Update changed (BMMS-Fix-UpdateMail-Step37.sql), a comma list; "" when
        // nothing changed; null when not asked (a new item, other procedures) or when step 37 is not installed
        public string ChangedFields;

        public static MeetingChangeResult FromTable(DataTable dt)
        {
            if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("Reason"))
                throw new InvalidOperationException("The meeting procedure returned no Reason. Run Database/BMMS-Fix-MeetingLocks.sql and BMMS-Fix-MeetingLocks-Step16.sql.");

            MeetingChangeResult r = new MeetingChangeResult();
            r.Result = Convert.ToInt32(dt.Rows[0]["Result"]);
            r.Reason = Convert.ToInt32(dt.Rows[0]["Reason"]);
            r.ReasonDetail = dt.Rows[0]["ReasonDetail"].ToString();
            if (dt.Columns.Contains("ChangedFields") && dt.Rows[0]["ChangedFields"] != DBNull.Value)
                r.ChangedFields = dt.Rows[0]["ChangedFields"].ToString();
            return r;
        }

        /// <summary>Step SP3b3: the same for a procedure of a later step; the error names that procedure and its Fix
        /// script when the row has no Reason (the step is not installed).</summary>
        public static MeetingChangeResult FromTable(DataTable dt, string Procedure, string FixScript)
        {
            if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("Reason"))
                throw new InvalidOperationException(Procedure + " returned no Reason. Run Database/" + FixScript + ".");

            return FromTable(dt);
        }

        /// <summary>Message for the page when Result = 0.</summary>
        public string RefusalMessage()
        {
            switch (Reason)
            {
                case MeetingChangeReason.MinutesFinalized:
                    return MeetingChangeReason.MinutesFinalizedMessage;
                case MeetingChangeReason.AttendanceRecorded:
                    return "This member's attendance is recorded for the meeting, so they cannot be removed.";
                case MeetingChangeReason.WrongState:
                    // 'Open' comes only from Minutes Confirmation: the minutes are not finalized yet (step 23)
                    if (ReasonDetail == "Open")
                        return MeetingChangeReason.MinutesNotFinalizedForConfirmMessage;
                    return "This step has already been done for this meeting (status: "
                         + System.Web.HttpUtility.HtmlEncode(ReasonDetail) + "). Reload the page to see the current state.";
                case MeetingChangeReason.AgendaNotFinalized:
                    return MeetingChangeReason.AgendaNotFinalizedMessage;
                case MeetingChangeReason.AttendanceNotRecorded:
                    return MeetingChangeReason.AttendanceNotRecordedMessage;
                case MeetingChangeReason.MinutesNotUpdated:
                    return MeetingChangeReason.MinutesNotUpdatedMessage(ReasonDetail);
                case MeetingChangeReason.NotFound:
                    return "The meeting or member no longer exists. Reload the page.";
                case MeetingChangeReason.AgendaFinalized:
                    return ReasonDetail == "BypassOff"
                         ? MeetingChangeReason.AgendaFinalizedMessage + " Controller changes after finalization are switched off in System Settings."
                         : MeetingChangeReason.AgendaFinalizedMessage;
                case MeetingChangeReason.AttendanceLocksMeeting:
                    return MeetingChangeReason.AttendanceLocksMeetingMessage;
                case MeetingChangeReason.MinutesConfirmed:
                    return MeetingChangeReason.MinutesConfirmedMessage;
                case MeetingChangeReason.AttendanceAfterConfirmation:
                    return MeetingChangeReason.AttendanceAfterConfirmationSaveMessage;
                case MeetingChangeReason.ActingUserInvalid:
                    return "Your session is no longer valid. Please log in again.";
                case MeetingChangeReason.NotOnCommittee:
                    return System.Web.HttpUtility.HtmlEncode(ReasonDetail) + " is not a member of this committee on the meeting date.";
                case MeetingChangeReason.AgendaLocksCommittee:
                    return "Agenda items are recorded for this meeting, so its committee cannot be changed.";
                case MeetingChangeReason.ManagerInactive:
                    return MeetingChangeReason.ManagerInactiveMessage(ReasonDetail);
                case MeetingChangeReason.SystemAccount:
                    return MeetingChangeReason.SystemAccountMessage;
                case MeetingChangeReason.MemberTypeNotAllowed:
                    return MeetingChangeReason.MemberTypeNotAllowedMessage(ReasonDetail);
                case MeetingChangeReason.AgendaStepNotAllowed:
                    return MeetingChangeReason.AgendaStepNotAllowedMessage(ReasonDetail);
                case MeetingChangeReason.NoActiveController:
                    return MeetingChangeReason.NoActiveControllerMessage;
                case MeetingChangeReason.MeetingDateNotValid:
                    return MeetingChangeReason.MeetingDateNotValidMessage(ReasonDetail);
                case MeetingChangeReason.MeetingDatePassed:
                    return MeetingChangeReason.MeetingDatePassedMessage;
                case MeetingChangeReason.MeetingInUse:
                    return Common.GetAppSetting("delete_reference");
                case MeetingChangeReason.DueDateBeforeMeetingDate:
                    return MeetingChangeReason.DueDateBeforeMeetingDateMessage(ReasonDetail);
                case MeetingChangeReason.DecisionAfterMeetingDate:
                    return MeetingChangeReason.DecisionAfterMeetingDateMessage;
                case MeetingChangeReason.DepartmentHasNoManager:
                    return MeetingChangeReason.DepartmentHasNoManagerMessage(ReasonDetail);
                case MeetingChangeReason.NotManagerOfDepartment:
                    return MeetingChangeReason.NotManagerOfDepartmentMessage;   // step UD1c
                case MeetingChangeReason.ConfirmedFollowupDecision:
                    return MeetingChangeReason.ConfirmedFollowupDecisionMessage(new System.Collections.Generic.List<string> { ReasonDetail });   // step FU3
                case MeetingChangeReason.RoleNotAllowed:
                    return MeetingChangeReason.RoleNotAllowedMessage;   // step SP3b2
                case MeetingChangeReason.AgendaDecided:
                    return MeetingChangeReason.AgendaDecidedMessage(ReasonDetail);   // step SP3b2
                case MeetingChangeReason.NotOwnItem:
                    return MeetingChangeReason.NotOwnItemMessage;   // step SP3b2
                case MeetingChangeReason.AgendaItemsChanged:
                    return MeetingChangeReason.AgendaItemsChangedMessage;   // step SX7
                case MeetingChangeReason.DesignationInUse:
                    return MeetingChangeReason.InUseMessage(false, "", ReasonDetail);   // step SX11; the page passes the name
                default:
                    return "Record Not Saved";
            }
        }

        /// <summary>Step SP3b2: the message of a refused delete: Reason 38 says "Nothing was deleted"; every other reason as
        /// RefusalMessage().</summary>
        public string RefusalMessage(bool IsDelete)
        {
            if (IsDelete && Reason == MeetingChangeReason.RoleNotAllowed)
                return MeetingChangeReason.RoleNotAllowedDeleteMessage;

            return RefusalMessage();
        }
    }

    public static class MeetingChangeReason
    {
        public const int None = 0;
        public const int MinutesFinalized = 1;     // MinutesStatus 'F' or 'C': the meeting's members (tag, untag) and its agenda items (fn_AgendaChangeRefusal); until step 71 also attendance and chairman
        public const int AttendanceRecorded = 2;   // meeting member delete
        public const int WrongState = 3;           // agenda / minutes finalize, minutes confirm
        public const int NotFound = 4;
        public const int AgendaFinalized = 5;          // step 16: agenda add / edit / delete / approve
        public const int AttendanceLocksMeeting = 6;   // step 16: meeting date / committee
        public const int MinutesConfirmed = 7;         // step 16: minutes update
        public const int ActingUserInvalid = 8;        // step 16: acting user missing or inactive
        public const int NotOnCommittee = 9;           // step 16: chairman
        public const int AgendaLocksCommittee = 10;    // step 16: meeting committee
        public const int ManagerInactive = 11;         // step 17: the user's manager is inactive (new agenda item)
        public const int SystemAccount = 12;           // step 18: the protected system account cannot approve or reject
        public const int MemberTypeNotAllowed = 13;    // step 21: member type inactive, of the other scope or missing
        public const int AgendaStepNotAllowed = 14;    // step 20: approve / reject not allowed for you at this stage
        public const int NoActiveController = 15;      // step 20: the item would go to the Controllers and none is active
        public const int MeetingDateNotValid = 16;     // step 24: meeting / agenda submission date; ReasonDetail says which rule
        public const int AgendaNotFinalized = 17;      // step 23: attendance, minutes before the agenda is finalized
        public const int AttendanceNotRecorded = 18;   // step 23: minutes before the chairman and a member present are entered
        public const int MinutesNotUpdated = 19;       // step 23: finalize with a minute never updated; ReasonDetail 'not updated/total'
        public const int MeetingDatePassed = 20;       // step D1: meeting delete after the meeting date (database server date)
        public const int MeetingInUse = 21;            // step D1: meeting delete while it has members, agenda items or attendance; ReasonDetail names them
        public const int DueDateBeforeMeetingDate = 22; // step 38 (UN6a): a Followup due date before the meeting date; ReasonDetail the meeting date
        public const int DecisionAfterMeetingDate = 28; // step 52 (MR1): a Manager's approve or reject after the meeting date (database server date)
        public const int DepartmentHasNoManager = 29;   // step 53 (UD1b): a new item's department has no active Manager and the setting says refuse; ReasonDetail the department
        public const int NotManagerOfDepartment = 30;   // step 54 (UD1c): a Manager's new item or Update outside his departments (fn_ManagerDepartments)
        public const int ConfirmedFollowupDecision = 35; // step 58 (FU3): Update Minutes, a decision changed away from Followup while the followup is confirmed; ReasonDetail the agenda number
        public const int RoleNotAllowed = 38;  // step 65 (SP3b2): the acting user's role is not one the page allows (fn_ActingUserRefusal)
        public const int AgendaDecided = 39;   // step 65 (SP3b2): agenda Update after the Manager or Controller approved or rejected; ReasonDetail 'Manager:Rejected', 'Controller:Approved' ...
        public const int NotOwnItem = 40;      // step 65 (SP3b2): agenda Update by the User role of an item another user entered
        public const int AgendaItemsChanged = 41;      // step 71 (SX7): Agenda Finalisation, the items differ from the lists the page showed (or no list was passed); nothing written
        public const int ActionItemOutOfScope = 42;    // step 71 (SX7): Dashboard action item open or save, the item exists but is outside the acting user's scope (OUTPUT @Reason, read by DashBoard.aspx.cs)
        public const int AttendanceAfterConfirmation = 43; // step 71 (SX7): attendance or chairman save once the minutes are confirmed; nothing written
        public const int OrderAtEdge = 44;             // step 72 (SX8): Move Up of the first row or Move Down of the last row of a master list; nothing written
        public const int OrderNeighbourChanged = 45;   // step 72 (SX8): Move, the row next to it is not the one the page showed (the list changed); nothing written
        public const int OrderRowNotFound = 46;        // step 72 (SX8): Move of a row that no longer exists; nothing written
        public const int DepartmentInUse = 48;         // step 74 (SX11): a department made inactive while users have it; ReasonDetail '<n>|<first five names>'
        public const int DesignationInUse = 49;        // step 74 (SX11): a designation made inactive while users have it; ReasonDetail '<n>|<first five names>'

        /// <summary>Step SX11 (BMMS-Fix-InactiveInUse-Step74.sql, Reasons 48 and 49): "Nothing was saved. Department X cannot
        /// be made inactive: 2 users have it ...: A, B. Move them ...". Detail is '&lt;number of users&gt;|&lt;the first five user
        /// names joined with ", "&gt;'; more than five gets "and N more". Name and names are encoded here.</summary>
        public static string InUseMessage(bool IsDepartment, string Name, string Detail)
        {
            string kind = IsDepartment ? "Department" : "Designation";
            string name = System.Web.HttpUtility.HtmlEncode((Name ?? string.Empty).Trim());
            string detail = Detail ?? string.Empty;
            int bar = detail.IndexOf('|');
            int count;
            string users;

            if (bar > 0 && int.TryParse(detail.Substring(0, bar), out count) && count > 0)
            {
                users = (count == 1 ? "1 user has it" : count.ToString() + " users have it")
                      + (IsDepartment ? (count == 1 ? " as their department or manages it" : " as their department or manage it") : string.Empty)
                      + ": " + System.Web.HttpUtility.HtmlEncode(detail.Substring(bar + 1))
                      + (count > 5 ? " and " + (count - 5).ToString() + " more" : string.Empty);
            }
            else
                users = "users still have it";

            // A caller with no name (RefusalMessage) gets "This designation" rather than an empty name
            string subject = name.Length > 0 ? kind + " " + name : "This " + kind.ToLowerInvariant();
            return "Nothing was saved. " + subject + " cannot be made inactive: " + users + ". "
                 + (IsDepartment ? "In User Master, move them to another department, or take it off their departments managed, first."
                                 : "Give them another designation in User Master first.");
        }

        /// <summary>Step SX11 (reviewers): the stored name of a row, for the Reason 48 and 49 texts (nothing was saved, so
        /// a name typed in the same Update is not the one to name). Typed: the name to use when the row is not found.</summary>
        public static string StoredName(DataTable All, string IdColumn, string NameColumn, int Id, string Typed)
        {
            if (All != null && All.Columns.Contains(IdColumn) && All.Columns.Contains(NameColumn))
                foreach (DataRow row in All.Rows)
                    if (row[IdColumn] != DBNull.Value && Convert.ToInt32(row[IdColumn]) == Id)
                        return Convert.ToString(row[NameColumn]);
            return Typed;
        }

        /// <summary>Step SP3b2 (BMMS-Fix-ActingUser-Step65.sql): the procedure refused the acting user's role.</summary>
        public const string RoleNotAllowedMessage =
            "Nothing was saved: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role.";

        /// <summary>Step SP3b2: the same for a delete.</summary>
        public const string RoleNotAllowedDeleteMessage =
            "Nothing was deleted: your role does not allow this change. Sign in again; if this message comes back, ask the Admin to check your role.";

        /// <summary>Step SP3b2: an agenda Update of an item another user entered (the text of Agenda Entry's own check).</summary>
        public const string NotOwnItemMessage = "You can open only the agenda items you entered.";

        /// <summary>Step SX7 (BMMS-Fix-ProcedureFixes-Step71.sql, Reason 41; the text of step SX3): the items of the
        /// meeting are not the ones Agenda Finalisation showed. Nothing is written.</summary>
        public const string AgendaItemsChangedMessage = "The items waiting for a decision changed since you chose the meeting. Nothing was rejected and the agenda was not finalized. Check the list, then press Finalize again.";

        /// <summary>Step SP3b2: an agenda Update after the item was approved or rejected; Detail 'Manager:Rejected',
        /// 'Controller:Approved' and so on. The text of Agenda Entry's own Edit check.</summary>
        public static string AgendaDecidedMessage(string Detail)
        {
            string[] parts = (Detail ?? string.Empty).Split(':');
            if (parts.Length == 2 && (parts[0] == "Manager" || parts[0] == "Controller") && parts[1] != string.Empty)
                return "This Agenda was " + System.Web.HttpUtility.HtmlEncode(parts[1]) + " by " + parts[0];

            return "This Agenda was approved or rejected, so it can no longer be changed.";
        }

        /// <summary>Step FU3 (BMMS-Fix-ConfirmedDecision-Step58.sql): Update Minutes refused because the followup of these
        /// agenda items is confirmed; the whole Submit saved nothing. Agenda numbers HTML-encoded.</summary>
        public static string ConfirmedFollowupDecisionMessage(System.Collections.Generic.List<string> agendaNos)
        {
            return "Nothing was saved: " + ConfirmedFollowupDecisionSentence(agendaNos);
        }

        /// <summary>Step SX3 (A18): the same sentence without "Nothing was saved: ", starting with a capital, for a message
        /// that says "Nothing was saved." once above several problems (Update Minutes). Agenda numbers HTML-encoded.</summary>
        public static string ConfirmedFollowupDecisionProblem(System.Collections.Generic.List<string> agendaNos)
        {
            string sentence = ConfirmedFollowupDecisionSentence(agendaNos);
            return char.ToUpperInvariant(sentence[0]) + sentence.Substring(1);
        }

        private static string ConfirmedFollowupDecisionSentence(System.Collections.Generic.List<string> agendaNos)
        {
            string list = string.Empty;
            int count = 0;
            if (agendaNos != null)
            {
                foreach (string agendaNo in agendaNos)
                {
                    if (string.IsNullOrEmpty(agendaNo))
                        continue;
                    list += (count == 0 ? "" : ", ") + System.Web.HttpUtility.HtmlEncode(agendaNo);
                    count++;
                }
            }

            if (count > 1)
                return "the followups of agenda " + list + " are confirmed. Reopen them on the Followup page first, then change the decision.";
            if (count == 1)
                return "the followup of agenda " + list + " is confirmed. Reopen it on the Followup page first, then change the decision.";
            return "the followup of this agenda item is confirmed. Reopen it on the Followup page first, then change the decision.";
        }

        /// <summary>Step FU3: the tooltip of the disabled Decision drop-down of a minute whose followup is confirmed.</summary>
        public const string ConfirmedFollowupDecisionTooltip =
            "Followup confirmed. Reopen it on the Followup page to change the decision.";

        /// <summary>Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): a Manager's new item in a department of which he is not an
        /// active Manager (or that is inactive), or an Update of an item of such a department that he did not enter.
        /// Nothing was saved.</summary>
        public const string NotManagerOfDepartmentMessage = "Not saved: you are not a Manager of that department.";

        /// <summary>Step UD1b (BMMS-Fix-DepartmentApprovers-Step53.sql): a new agenda item of a department without an
        /// active Manager, while the System Settings say such items are refused. Nothing was saved.</summary>
        public static string DepartmentHasNoManagerMessage(string departmentName)
        {
            string name = string.IsNullOrEmpty(departmentName) ? "of this item" : System.Web.HttpUtility.HtmlEncode(departmentName);
            return "Not saved: the department " + name + " has no active Manager. Ask the Admin to nominate a Manager for the department.";
        }

        /// <summary>Step UD1b: the line added to the save message and to the "has been Created" mail when a new item went to
        /// the Controller because its department had no active Manager (Agenda.RouteNote "N").</summary>
        public const string SentToControllerNoManagerNote =
            "Sent to the Controller: the department had no active Manager.";

        /// <summary>Step MR1 (BMMS-Fix-ManagerRelease-Step52.sql): a Manager's approve or reject after the meeting date. The
        /// same text as the Dashboard's own meeting-date check (step M6a), which normally stops the request first.</summary>
        public const string DecisionAfterMeetingDateMessage =
            "The meeting date has passed, so this item can no longer be approved or rejected. It will be rejected when the agenda is finalized.";

        /// <summary>Step UN6a: Update Minutes, a Followup due date before the meeting date (BMMS-Fix-MinutesDueDate-Step38.sql).
        /// MeetingDate is the date as text (dd-MMM-yyyy); empty when it is not known.</summary>
        public static string DueDateBeforeMeetingDateMessage(string MeetingDate)
        {
            // Step UN6a1: no "Nothing was saved" here: Update Minutes adds it (step FU3: a refused Submit saves no row)
            return string.IsNullOrEmpty(MeetingDate)
                ? "The due date cannot be before the meeting date."
                : "The due date cannot be before the meeting date (" + System.Web.HttpUtility.HtmlEncode(MeetingDate) + ").";
        }

        /// <summary>Meeting Master Edit and Delete after the meeting date (step M1; the procedure since step D1).</summary>
        public const string MeetingDatePassedMessage =
            "The meeting date has passed, so this meeting can no longer be edited or deleted.";

        public const string AgendaNotFinalizedMessage =
            "The agenda of this meeting is not finalized yet. Finalize the agenda (Agenda, Agenda Finalize) first.";

        public const string AttendanceNotRecordedMessage =
            "Attendance has not been entered for this meeting. Enter the attendance (at least one member present) and the chairman (Master, Attendance) first.";

        public const string MinutesNotFinalizedForConfirmMessage =
            "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) first.";

        /// <summary>Minutes finalize refused: ReasonDetail is 'not updated/total' (BMMS-Fix-WorkflowOrder-Step23.sql).</summary>
        public static string MinutesNotUpdatedMessage(string detail)
        {
            string[] parts = (detail ?? string.Empty).Split('/');
            int notUpdated, total;

            if (parts.Length == 2 && int.TryParse(parts[0], out notUpdated) && int.TryParse(parts[1], out total))
            {
                if (total == 0)
                    return "This meeting has no minutes to finalize (no agenda item was approved).";

                return notUpdated + " of the " + total + " minutes have not been updated yet. "
                     + "Update every item (Minutes, Update Minutes) before finalizing the minutes.";
            }

            return "Some minutes have not been updated yet. Update every item (Minutes, Update Minutes) before finalizing the minutes.";
        }

        // ReasonDetail of Reason 16 (BMMS-Fix-MeetingDates-Step24.sql)
        public const string DatesMissing = "Missing";
        public const string MeetingBeforeToday = "MeetingBeforeToday";
        public const string SubmissionBeforeToday = "SubmissionBeforeToday";
        public const string SubmissionAfterMeeting = "SubmissionAfterMeeting";

        /// <summary>A meeting date or agenda submission date the rules refuse (BMMS-Fix-MeetingDates-Step24.sql).</summary>
        public static string MeetingDateNotValidMessage(string detail)
        {
            switch (detail)
            {
                case MeetingBeforeToday:
                    return "The Meeting Date cannot be before today.";
                case SubmissionBeforeToday:
                    return "The Agenda Submission Date cannot be before today.";
                case SubmissionAfterMeeting:
                    return "The Agenda Submission Date must be on or before the Meeting Date.";
                default:
                    return "Meeting Date and Agenda Submission Date are required.";
            }
        }

        /// <summary>An approve or reject the acting user may not do at the item's stage (BMMS-Fix-AgendaRouting-Step20.sql).</summary>
        public static string AgendaStepNotAllowedMessage(string statusName)
        {
            return "You cannot approve or reject this agenda item at its current stage"
                 + (string.IsNullOrEmpty(statusName) ? "" : " (" + System.Web.HttpUtility.HtmlEncode(statusName) + ")")
                 + ". Reload the Dashboard to see its current state.";
        }

        // Step SX10 (W1, D2): "your Admin"; what was saved first
        public const string NoActiveControllerMessage =
            "Nothing was saved. No Controller is active, so this agenda item cannot be sent for approval. Ask your Admin to activate a Controller.";

        /// <summary>A committee or meeting member saved with a type the page does not offer (BMMS-Fix-MemberTypes-Step21.sql).</summary>
        public static string MemberTypeNotAllowedMessage(string typeName)
        {
            return "The member type " + System.Web.HttpUtility.HtmlEncode(typeName)
                 + " cannot be used here: it is inactive or belongs to the other tagging page. Reload the page and choose another type.";
        }

        public const string SystemAccountMessage =
            "The system account takes no part in the agenda workflow and cannot approve or reject agenda items.";

        /// <summary>A user's new agenda item waits for their manager, who is inactive (BMMS-Fix-UserStatus-Stage2b.sql).</summary>
        public static string ManagerInactiveMessage(string managerName)
        {
            string who = string.IsNullOrEmpty(managerName) ? "Your manager" : "Your manager (" + System.Web.HttpUtility.HtmlEncode(managerName) + ")";
            return who + " is inactive, so this agenda item cannot be sent for approval. Ask your Admin to assign you an active manager.";   // step SX10 (W1, D2)
        }

        // Since step 71 (SX7, owner rule 2026-12-12) the members and the agenda items of the meeting are frozen from Minutes Finalisation;
        // attendance and the chairman can be changed until Minutes Confirmation (AttendanceAfterConfirmationMessage)
        public const string MinutesFinalizedMessage =
            "The minutes of this meeting are finalized. The members and agenda items of the meeting can no longer be changed.";

        // Step 71 (SX7), Attendance: read-only state of the page, and the refusal of a save (Reason 43)
        public const string AttendanceAfterConfirmationMessage =
            "The minutes of this meeting are confirmed. Attendance and chairman can no longer be changed.";

        public const string AttendanceAfterConfirmationSaveMessage =
            AttendanceAfterConfirmationMessage + " Nothing was saved.";

        public const string AgendaFinalizedMessage =
            "The agenda for this meeting is finalized, so agenda items can no longer be added, changed or deleted.";

        public const string AttendanceLocksMeetingMessage =
            "Attendance is recorded for this meeting, so its date and committee cannot be changed. Venue, time and the other details can still be changed.";

        public const string MinutesConfirmedMessage =
            "The minutes of this meeting are confirmed and can no longer be changed.";

        // Minutes and Minutes Extract reports, page messages only: the report procedures read and return no Reason (BMMS-Fix-MinutesGating-Step22.sql)
        public const string MinutesNotFinalizedMessage =
            "The minutes of this meeting are not finalized yet. Finalize them (Minutes, Finalize Minutes) before viewing or generating the minutes or the minutes extract.";

        public const string NoMinutesFinalizedMessage =
            "No meeting of this committee has finalized minutes yet, so there are no minutes or minutes extracts to view or generate.";
    }
    #endregion

    #region MeetingWorkflowState
    /// <summary>
    /// A meeting's place in the workflow order (spr_GetMeetingWorkflowState, BMMS-Fix-WorkflowOrder-Step23.sql).
    /// The order applies only when IsNew (created after step 23 was installed).
    /// </summary>
    public class MeetingWorkflowState
    {
        public bool Exists;
        public bool IsNew;
        public bool AgendaFinalized;
        public bool AttendanceRecorded;   // chairman set and at least one member present
        public int MinutesTotal;
        public int MinutesUpdated;

        /// <summary>Attendance and chairman wait for Agenda Finalisation.</summary>
        public bool AttendanceBlocked
        {
            get { return IsNew && !AgendaFinalized; }
        }
    }
    #endregion

    #region MeetingBAL
    public class MeetingBAL
    {
        #region Properties

        private string _Code;
        private int _MeetingId;
        private string _MeetingNo;
        private int _CommitteeId;
        private string _Place;
        private string _Venue;
        private DateTime _MeetingDate;
        private string _MeetingTime;
        private DateTime _AgendaSubmissionDate;
        private string _MeetingColorCode;
        private DateTime _CreatedOn;
        private int _CreatedBy;
        private DateTime _UpdatedOn;
        private int _UpdatedBy;

        public string Code
        {
            get { return _Code; }
            set { _Code = value; }
        }
        public int MeetingId
        {
            get { return _MeetingId; }
            set { _MeetingId = value; }
        }
        public string MeetingNo
        {
            get { return _MeetingNo; }
            set { _MeetingNo = value; }
        }
        public int CommitteeId
        {
            get { return _CommitteeId; }
            set { _CommitteeId = value; }
        }
        public string Place
        {
            get { return _Place; }
            set { _Place = value; }
        }
        public string Venue
        {
            get { return _Venue; }
            set { _Venue = value; }
        }

        public DateTime MeetingDate
        {
            get { return _MeetingDate; }
            set { _MeetingDate = value; }
        }
        public string MeetingTime
        {
            get { return _MeetingTime; }
            set { _MeetingTime = value; }
        }
        public DateTime AgendaSubmissionDate
        {
            get { return _AgendaSubmissionDate; }
            set { _AgendaSubmissionDate = value; }
        }
        public string MeetingColorCode
        {
            get { return _MeetingColorCode; }
            set { _MeetingColorCode = value; }
        }
        public DateTime CreatedOn
        {
            get { return _CreatedOn; }
            set { _CreatedOn = value; }
        }
        public int CreatedBy
        {
            get { return _CreatedBy; }
            set { _CreatedBy = value; }
        }
        public DateTime UpdatedOn
        {
            get { return _UpdatedOn; }
            set { _UpdatedOn = value; }
        }
        public int UpdatedBy
        {
            get { return _UpdatedBy; }
            set { _UpdatedBy = value; }
        }

        #endregion
    }
    #endregion

    #region MeetingBALList
    public class MeetingBALList : List<MeetingBAL>
    {
        #region public MeetingBALList()
        public MeetingBALList()
        {

        }
        #endregion
    }
    #endregion

    #region MeetingMgr
    public class MeetingMgr
    {

        #region GetMeetingList
        public static DataTable GetMeetingList()
        {
            return MeetingDB.GetMeetingList();
        }
        #endregion

        #region GetScheduleMeet
        public static DataTable GetScheduleMeet(string Code)
        {
            return MeetingDB.GetScheduleMeet(Code);
        }
        #endregion

        #region GetDashboardMeetings
        // Step UN6b: the Dashboard's meeting list (spr_GetDashboardMeetings); see MeetingDB.GetDashboardMeetings
        public static DataTable GetDashboardMeetings(int ActingUserId, int CommitteeId, int DepartmentId,
            out int Reason, out bool StatisticsShown, out string ActingRoleCode, out bool WaitingShown)
        {
            return MeetingDB.GetDashboardMeetings(ActingUserId, CommitteeId, DepartmentId, out Reason, out StatisticsShown, out ActingRoleCode, out WaitingShown);
        }
        #endregion

        #region GetMeetingByCommitteeId
        public static DataTable GetMeetingByCommitteeId(int CommitteeId)
        {
            return MeetingDB.GetMeetingByCommitteeId(CommitteeId);
        }
        #endregion

        #region GetMeetingListForMaster
        // Step MD1: the Meeting Master list with the use counts, IsPastMeeting and CanDelete (database step 68)
        public static DataTable GetMeetingListForMaster(int CommitteeId)
        {
            return MeetingDB.GetMeetingListForMaster(CommitteeId);
        }
        #endregion

        #region GetMeetingsToActOn
        // Step AF1 (R1 to R3): the meetings of a committee that a finalize or confirm page offers, from the rows of
        // spr_GetMeetingByCommitteeId (View_Meeting gives AgendaStatus and MinutesStatus), in the same order. The
        // values are the ones of the pages' own checks: spr_CheckAgendaFinalizeByMeetingId (AgendaStatus 'Open'),
        // spr_CheckMinutesFinalizeByMeetingId ('F') and spr_CheckMinutesConfirmByMeetingId ('C'). Compared trimmed
        // and ignoring case, as SQL Server compares them. MinutesStatus NULL counts as neither finalized nor confirmed.
        // Step SX3 (A8, owner decision): AgendaStatus NULL is offered too, as Open, the way spr_AgendaFinalizeByMeetingId
        // reads it (ISNULL(AgendaStatus, 'Open'), step 65); before SX3 it was not offered (AF1 Q2). The procedures still decide.
        public static DataTable GetMeetingsToActOn(int CommitteeId, MeetingAction Action)
        {
            DataTable all = MeetingDB.GetMeetingByCommitteeId(CommitteeId);
            DataTable kept = all.Clone();

            foreach (DataRow row in all.Rows)
            {
                string agenda = StatusValue(row, "AgendaStatus");
                string minutes = StatusValue(row, "MinutesStatus");
                bool keep;

                if (Action == MeetingAction.AgendaFinalize)
                    keep = IsAgendaOpen(row);
                else if (Action == MeetingAction.MinutesFinalize)
                    keep = minutes != "F" && minutes != "C";
                else
                    keep = minutes == "F";

                if (keep)
                    kept.ImportRow(row);
            }
            return kept;
        }

        // Step SX3 (A8): the agenda of the meeting row (View_Meeting) can be finalized: AgendaStatus 'Open' (trimmed,
        // case ignored) or NULL, as spr_AgendaFinalizeByMeetingId reads it. A blank value is not NULL and stays refused.
        public static bool IsAgendaOpen(DataRow MeetingRow)
        {
            if (MeetingRow == null || !MeetingRow.Table.Columns.Contains("AgendaStatus"))
                return false;
            object value = MeetingRow["AgendaStatus"];
            return value == DBNull.Value || StatusValue(MeetingRow, "AgendaStatus") == "OPEN";
        }

        // The column's value trimmed and in upper case; "" for NULL
        private static string StatusValue(DataRow row, string column)
        {
            object value = row[column];
            return value == DBNull.Value ? string.Empty : value.ToString().Trim().ToUpperInvariant();
        }
        #endregion

        #region GetMeetingForController
        public static DataTable GetMeetingForController(int CommitteeId)
        {
            return MeetingDB.GetMeetingForController(CommitteeId);
        }
        #endregion

        #region GetMeetingForUsers
        public static DataTable GetMeetingForUsers(int CommitteeId)
        {
            return MeetingDB.GetMeetingForUsers(CommitteeId);
        }
        #endregion

        #region GetNextMeetingByCommitteeId
        public static DataTable GetLastMeetingByCommitteeId(int CommitteeId, int MeetingId)
        {
            return MeetingDB.GetLastMeetingByCommitteeId(CommitteeId, MeetingId);
        }
        #endregion

        #region GetNextMeetingNo
        public static string GetNextMeetingNo(int CommitteeId)
        {
            return MeetingDB.GetNextMeetingNo(CommitteeId);
        }
        #endregion

        #region GetMeetingByMeetingId
        public static DataTable GetMeetingByMeetingId(int MeetingId)
        {
            return MeetingDB.GetMeetingByMeetingId(MeetingId);
        }
        #endregion

        #region GetMeetingByMeetingNoFromTo
        public static DataTable GetMeetingByMeetingNoFromTo(int CommitteeId, int MeetingIdFrom, int MeetingIdTo)
        {
            return MeetingDB.GetMeetingByMeetingNoFromTo(CommitteeId, MeetingIdFrom, MeetingIdTo);
        }
        #endregion

        #region GetMeetingByFromToDate
        public static DataTable GetMeetingByFromToDate(int CommitteeId, DateTime FromDate, DateTime ToDate)
        {
            return MeetingDB.GetMeetingByFromToDate(CommitteeId, FromDate, ToDate);
        }
        #endregion

        #region GetMeetingFullMember
        public static DataTable GetMeetingFullMember(int MeetingId, int CommitteeId)
        {
            return MeetingDB.GetMeetingFullMember(MeetingId, CommitteeId);
        }
        #endregion

        #region GetMeetingChairman
        public static DataTable GetMeetingChairman(int MeetingId)
        {
            return MeetingDB.GetMeetingChairman(MeetingId);
        }
        #endregion

        #region AddEditMeeting
        // Refused (Reason 6) when attendance is recorded and the date or committee changes,
        // and (Reason 10) when agenda items exist and the committee changes (BMMS-Fix-MeetingLocks-Step16.sql)
        public static MeetingChangeResult AddEditMeeting(MeetingBAL MeetingBAL)
        {
            MeetingDAL MeetingDAL = new MeetingDAL();
            MeetingDAL.Code = MeetingBAL.Code;
            MeetingDAL.MeetingId = MeetingBAL.MeetingId;
            MeetingDAL.MeetingNo = MeetingBAL.MeetingNo;
            MeetingDAL.CommitteeId = MeetingBAL.CommitteeId;
            MeetingDAL.Place = MeetingBAL.Place;
            MeetingDAL.Venue = MeetingBAL.Venue;
            MeetingDAL.MeetingDate = MeetingBAL.MeetingDate;
            MeetingDAL.MeetingTime = MeetingBAL.MeetingTime;
            MeetingDAL.AgendaSubmissionDate = MeetingBAL.AgendaSubmissionDate;
            MeetingDAL.MeetingColorCode = MeetingBAL.MeetingColorCode;
            MeetingDAL.CreatedOn = MeetingBAL.CreatedOn;
            MeetingDAL.CreatedBy = MeetingBAL.CreatedBy;
            MeetingDAL.UpdatedOn = MeetingBAL.UpdatedOn;
            MeetingDAL.UpdatedBy = MeetingBAL.UpdatedBy;

            return MeetingChangeResult.FromTable(MeetingDB.AddEditMeeting(MeetingDAL));
        }
        #endregion

        #region IsMeetingOpenForChange
        // Edit and Delete on Meeting Master, and a new item in Agenda Entry (step M4): open for the whole of the
        // meeting date, closed from the next day (step M1; MeetingTime is not looked at). A meeting with no date
        // stays open so that it can be corrected. Step SP3b2: the pages pass Common.BusinessToday(), the date the
        // procedures use (dbo.fn_BusinessToday), and the Notice uses the same rule.
        public static bool IsMeetingOpenForChange(object MeetingDate, DateTime Today)
        {
            if (MeetingDate == null || MeetingDate == DBNull.Value)
                return true;

            return Convert.ToDateTime(MeetingDate).Date >= Today.Date;
        }
        #endregion

        #region IsAfterAgendaSubmissionDate
        // Agenda Entry notice (step M4): true from the day after the Agenda Submission Date; false on that date,
        // before it, and for a meeting with no submission date. The submission date blocks nothing.
        public static bool IsAfterAgendaSubmissionDate(object AgendaSubmissionDate, DateTime Today)
        {
            if (AgendaSubmissionDate == null || AgendaSubmissionDate == DBNull.Value)
                return false;

            return Convert.ToDateTime(AgendaSubmissionDate).Date < Today.Date;
        }
        #endregion

        #region IsMeetingHeld
        // True when the meeting is dated today or earlier (database server date)
        public static bool IsMeetingHeld(int MeetingId)
        {
            DataTable dt = MeetingDB.GetMeetingStatusByMeetingId(MeetingId);

            return dt.Rows.Count > 0 && Convert.ToInt32(dt.Rows[0]["IsHeld"]) == 1;
        }
        #endregion

        #region IsAgendaOpen
        // True while the agenda is not finalized (NULL AgendaStatus counts as 'Open')
        public static bool IsAgendaOpen(int MeetingId)
        {
            DataTable dt = MeetingDB.GetMeetingStatusByMeetingId(MeetingId);

            return dt.Rows.Count > 0 && dt.Rows[0]["AgendaStatus"].ToString() == "Open";
        }
        #endregion

        #region HasAttendance
        // True when attendance is recorded for the meeting: its date and committee are then locked
        public static bool HasAttendance(int MeetingId)
        {
            DataTable dt = MeetingDB.GetMeetingEditLockByMeetingId(MeetingId);

            return dt.Rows.Count > 0 && Convert.ToInt32(dt.Rows[0]["HasAttendance"]) == 1;
        }
        #endregion

        #region UpdateMeetingChairman
        // Step SP3b2: ActingUserId, the session user (an active Controller only since step 67; Reason 8 or 38 otherwise)
        public static MeetingChangeResult UpdateMeetingChairman(int MeetingId, int CommitteeId, int ChairmanNameId, int ActingUserId)
        {
            return MeetingChangeResult.FromTable(MeetingDB.UpdateMeetingChairman(MeetingId, CommitteeId, ChairmanNameId, ActingUserId));
        }
        #endregion

        #region GetMeetingWorkflowState
        // The meeting's place in the workflow order (BMMS-Fix-WorkflowOrder-Step23.sql). IsNew: created after
        // step 23 was installed, so the order applies; for an older meeting the pages keep their earlier checks.
        public static MeetingWorkflowState GetMeetingWorkflowState(int MeetingId)
        {
            DataTable dt = MeetingDB.GetMeetingWorkflowState(MeetingId);
            MeetingWorkflowState state = new MeetingWorkflowState();

            if (dt.Rows.Count > 0)
            {
                state.Exists = true;
                state.IsNew = Convert.ToInt32(dt.Rows[0]["IsNew"]) == 1;
                state.AgendaFinalized = Convert.ToInt32(dt.Rows[0]["AgendaFinalized"]) == 1;
                state.AttendanceRecorded = Convert.ToInt32(dt.Rows[0]["AttendanceRecorded"]) == 1;
                state.MinutesTotal = Convert.ToInt32(dt.Rows[0]["MinutesTotal"]);
                state.MinutesUpdated = Convert.ToInt32(dt.Rows[0]["MinutesUpdated"]);
            }

            return state;
        }
        #endregion

        #region IsMinutesConfirmed
        // True once the minutes are confirmed ('C'): attendance and the chairman can no longer change
        // (BMMS-Fix-ProcedureFixes-Step71.sql; until then they can, also while the minutes are finalized)
        public static bool IsMinutesConfirmed(int MeetingId)
        {
            DataTable dt = MeetingDB.GetMeetingStatusByMeetingId(MeetingId);

            return dt.Rows.Count > 0 && dt.Rows[0]["MinutesStatus"].ToString() == "C";
        }
        #endregion

        #region IsMinutesFinalized
        // True once the minutes are finalized ('F') or confirmed ('C'): the members of the meeting can no longer
        // change (BMMS-Fix-MeetingLocks.sql). Attendance and the chairman: IsMinutesConfirmed (step 71)
        public static bool IsMinutesFinalized(int MeetingId)
        {
            DataTable dt = MeetingDB.GetMeetingStatusByMeetingId(MeetingId);

            return dt.Rows.Count > 0 && Convert.ToInt32(dt.Rows[0]["IsMinutesFinalized"]) == 1;
        }
        #endregion

        #region GetMinutesReportMeetings
        // Meetings of the committee with finalized or confirmed minutes, by MeetingNo: the lists of the
        // Minutes and Minutes Extract reports (BMMS-Fix-MinutesGating-Step22.sql)
        public static DataTable GetMinutesReportMeetings(int CommitteeId)
        {
            return MinutesDB.GetMinutesReportMeetings(CommitteeId);
        }
        #endregion

        #region DeleteMeetingByMeetingId
        // Step D1: Result, Reason (4 not found, 20 date passed, 21 in use) and ReasonDetail. Step SP3b2: ActingUserId, the
        // session user (an active Controller only since step 67; Reason 8 or 38 otherwise); the date is the business date
        public static MeetingChangeResult DeleteMeetingByMeetingId(int MeetingId, int ActingUserId)
        {
            return MeetingChangeResult.FromTable(MeetingDB.DeleteMeetingByMeetingId(MeetingId, ActingUserId));
        }
        #endregion

    }
    #endregion

}

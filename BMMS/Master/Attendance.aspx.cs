using System;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;
using System.Web.UI.HtmlControls;
using BMMSBAL;

namespace BMMS.Master
{
    public partial class Attendance : System.Web.UI.Page
    {
        private string className = "Attendance";
        private const string MeetingNotHeldMsg = "Attendance cannot be marked for a meeting that has not yet taken place.";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            // Step RA2 (owner 2026-12-10): Controller only; the Admin and the protected system account are refused
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                pnlAttendance.Visible = false;
                InitCtrlAttributes();
                LoadCommittee();
            }
        }
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            //btnFinalize.Attributes.Add("onclick", "return AgendaFinalizeValidation()");
            //ddlMemberName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlMemberName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region LoadCommittee
        private void LoadCommittee()
        {
            try
            {
                DataTable dtCommittee = new DataTable();
                dtCommittee = CommitteeMgr.GetCommitteeList(1);

                ViewState["dtCommittee"] = dtCommittee;
                Common.LoadDropdownlist(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadMeeting", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                pnlAttendance.Visible = false;
                ddlChairmanName.Items.Clear();
                ClearMeetingDate();   // step AT1: Meeting No is back at "- Select -"

                // Step SX5 (C1): a committee value that is not a whole number is read as no committee chosen (0)
                int _intCommitteeId;
                if (!Common.TryParseId(ddlCommittee.SelectedValue, out _intCommitteeId))
                    _intCommitteeId = 0;
                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingByCommitteeId(_intCommitteeId);

                ViewState["dtMeeting"] = dtMeeting;
                Common.LoadDropdownlist(ddlMeeting, dtMeeting, "MeetingNo", "MeetingId", true);

            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "ddlCommittee_SelectedIndexChanged", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region ddlMeeting_SelectedIndexChanged
        protected void ddlMeeting_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();

                int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());
                int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());

                pnlAttendance.Visible = false;
                ddlChairmanName.Items.Clear();
                ClearMeetingDate();

                if (MeetingId != 0 && CommitteeId != 0)
                {
                    pnlAttendance.Visible = true;

                    ShowMeetingDate(MeetingId);

                    DataTable dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberByCommitteeId(CommitteeId, MeetingId);

                    ddlChairmanName.DataSource = dtCommitteeMember;
                    ddlChairmanName.DataValueField = "MemberId";
                    ddlChairmanName.DataTextField = "MemberName";
                    ddlChairmanName.DataBind();
                    ddlChairmanName.Items.Insert(0, new ListItem("-Select-", "0"));

                    grvCommitteeMember.DataSource = dtCommitteeMember;
                    grvCommitteeMember.DataBind();

                    DataTable dtMeetingMember = MeetingMemberMgr.GetMeetingMemberByMeetingId(MeetingId);

                    grvMeetingMember.DataSource = dtMeetingMember;
                    grvMeetingMember.DataBind();

                    DataTable dtMeetingChairman = MeetingMgr.GetMeetingChairman(MeetingId);

                    string MeetingChairmanName = dtMeetingChairman.Rows[0]["MeetingChairman"].ToString();
                    string ChairmanNameId = dtMeetingChairman.Rows[0]["ChairmanNameId"].ToString();

                    if (MeetingChairmanName != string.Empty)
                    {
                        ddlChairmanName.Text = ChairmanNameId;
                    }

                    DataTable dtCommitteeAttendance = AttendanceMgr.GetAttendanceByMeetingId(MeetingId, "C");

                    if (dtCommitteeAttendance.Rows.Count > 0)
                    {
                        for (int i = 0; i < dtCommitteeAttendance.Rows.Count; i++)
                            foreach (GridViewRow gr in grvCommitteeMember.Rows)
                                if (gr.RowType == DataControlRowType.DataRow)
                                {
                                    Label lblMemberId = (Label)gr.FindControl("lblMemberId");
                                    CheckBox chkAttend = (CheckBox)gr.FindControl("cbMember");
                                    if (lblMemberId.Text == dtCommitteeAttendance.Rows[i]["MemberId"].ToString()
                                        && dtCommitteeAttendance.Rows[i]["Attendance"].ToString() == "P")
                                        chkAttend.Checked = true;
                                }
                    }

                    DataTable dtMeetingAttendance = AttendanceMgr.GetAttendanceByMeetingId(MeetingId, "M");

                    if (dtMeetingAttendance.Rows.Count > 0)
                    {
                        for (int i = 0; i < dtMeetingAttendance.Rows.Count; i++)
                            foreach (GridViewRow gr in grvMeetingMember.Rows)
                                if (gr.RowType == DataControlRowType.DataRow)
                                {
                                    Label lblMemberId = (Label)gr.FindControl("lblMemberId");
                                    CheckBox chkAttend = (CheckBox)gr.FindControl("cbMember");
                                    if (lblMemberId.Text == dtMeetingAttendance.Rows[i]["MemberId"].ToString()
                                        && dtMeetingAttendance.Rows[i]["Attendance"].ToString() == "P")
                                        chkAttend.Checked = true;
                                }
                    }

                    // Read only once the minutes are confirmed (BMMS-Fix-ProcedureFixes-Step71.sql, owner rule 2026-12-12;
                    // before step 71: once they were finalized), and, for a meeting created after step 23, until its
                    // agenda is finalized (BMMS-Fix-WorkflowOrder-Step23.sql)
                    bool confirmed = MeetingMgr.IsMinutesConfirmed(MeetingId);
                    bool agendaOpen = !confirmed && MeetingMgr.GetMeetingWorkflowState(MeetingId).AttendanceBlocked;
                    SetAttendanceLocked(confirmed || agendaOpen);
                    if (confirmed)
                        MsgDisplay(MeetingChangeReason.AttendanceAfterConfirmationMessage);
                    else if (agendaOpen)
                        MsgDisplay(MeetingChangeReason.AgendaNotFinalizedMessage);
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "ddlMeeting_SelectedIndexChanged", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region ShowMeetingDate
        // Step AT1: the saved date of the meeting (spr_GetMeetingByMeetingId), dd-MMM-yyyy as on Meeting Master; "Not set"
        // when the meeting has no date. Shown only: no rule of the page reads it. Kept in the label's ViewState over
        // Update, so it stays as shown after a save or a refusal.
        private const string MeetingDateNotSet = "Not set";

        private void ShowMeetingDate(int MeetingId)
        {
            DataTable dtMeetingRow = MeetingMgr.GetMeetingByMeetingId(MeetingId);
            string text = dtMeetingRow.Rows.Count > 0 ? FormatDate(dtMeetingRow.Rows[0]["MeetingDate"]) : string.Empty;

            lblMeetingDate.Text = HttpUtility.HtmlEncode(text == string.Empty ? MeetingDateNotSet : text);
        }

        private void ClearMeetingDate()
        {
            lblMeetingDate.Text = string.Empty;
        }

        // dd-MMM-yyyy, or empty when there is no date (the same as FormatDate of Meeting.aspx.cs)
        private static string FormatDate(object value)
        {
            return value == null || value == DBNull.Value ? string.Empty : Convert.ToDateTime(value).ToString("dd-MMM-yyyy");
        }
        #endregion

        #region grvCommitteeMember_RowDataBound
        protected void grvCommitteeMember_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.Header)
            {
                //Find the checkbox control in header and add an attribute
                ((CheckBox)e.Row.FindControl("cbSelectAll")).Attributes.Add("onclick", "javascript:SelectAllCommitteeMember('" +
                        ((CheckBox)e.Row.FindControl("cbSelectAll")).ClientID + "')");
            }
        }
        #endregion

        #region grvMeetingMember_RowDataBound
        protected void grvMeetingMember_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.Header)
            {
                //Find the checkbox control in header and add an attribute
                ((CheckBox)e.Row.FindControl("cbSelectAll")).Attributes.Add("onclick", "javascript:SelectAllMeetingMember('" +
                        ((CheckBox)e.Row.FindControl("cbSelectAll")).ClientID + "')");
            }
        }
        #endregion

        #region SetAttendanceLocked
        // Greys the chairman, the check boxes and Update; the procedures refuse anyway
        private void SetAttendanceLocked(bool locked)
        {
            btnUpdate.Enabled = !locked;
            ddlChairmanName.Enabled = !locked;

            foreach (GridView grv in new GridView[] { grvCommitteeMember, grvMeetingMember })
            {
                if (grv.HeaderRow != null)
                {
                    CheckBox cbSelectAll = (CheckBox)grv.HeaderRow.FindControl("cbSelectAll");
                    if (cbSelectAll != null)
                        cbSelectAll.Enabled = !locked;
                }

                foreach (GridViewRow gr in grv.Rows)
                {
                    CheckBox chkAttend = (CheckBox)gr.FindControl("cbMember");
                    if (chkAttend != null)
                        chkAttend.Enabled = !locked;
                }
            }
        }
        #endregion

        #region btnUpdate_Click
        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            // Step RA2: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("controller");
            MsgHide();
            if (PageValidation())
            {
                string sMsg = string.Empty;
                try
                {
                    int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());
                    int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());
                    int ChairmanNameId = int.Parse(ddlChairmanName.SelectedValue.ToString());

                    // Not once the minutes are confirmed (BMMS-Fix-ProcedureFixes-Step71.sql; the procedures check
                    // again under a lock, Reason 43)
                    if (MeetingMgr.IsMinutesConfirmed(MeetingId))
                    {
                        MsgDisplay(MeetingChangeReason.AttendanceAfterConfirmationSaveMessage, MessageKind.Error);   // step SX10 (G8): nothing saved = red
                        return;
                    }

                    // Attendance only for a meeting dated today or earlier (database server date)
                    if (!AttendanceMgr.IsMeetingHeld(MeetingId))
                    {
                        MsgDisplay(MeetingNotHeldMsg, MessageKind.Error);   // step SX10 (G8)
                        return;
                    }

                    // The procedure checks again under a lock; if it refuses, no attendance is saved
                    MeetingChangeResult chairman = MeetingMgr.UpdateMeetingChairman(MeetingId, CommitteeId, ChairmanNameId, Common.SessionUserId());   // step SP3b2
                    if (chairman.Result != 1)
                    {
                        MsgDisplay(chairman.RefusalMessage(), MessageKind.Error);   // step SX10 (G8)
                        return;
                    }

                    bool committeeSaved = UpdateCommitteeMember();

                    bool meetingSaved = UpdateMeetingMember();

                    bool allSaved = committeeSaved && meetingSaved;   // step SX10 (G8): the colour from this flag
                    if (allSaved)
                        // Step SX10 (G8): "The attendance of <Committee Name> meeting <Meeting No> was updated." (encoded)
                        sMsg = "The attendance of " + HttpUtility.HtmlEncode(ddlCommittee.SelectedItem.Text) + " meeting "
                             + HttpUtility.HtmlEncode(ddlMeeting.SelectedItem.Text) + " was updated.";
                    else if (actingUserRefusal != null)
                        // Step SP3b2: the procedure refused the acting user (Reason 8 or 38); the chairman is normally refused first
                        sMsg = actingUserRefusal.RefusalMessage();
                    else if (MeetingMgr.IsMinutesConfirmed(MeetingId))
                        // confirmed between the chairman's save and the rows (Reason 43 from spr_UpdateAttendance)
                        sMsg = MeetingChangeReason.AttendanceAfterConfirmationMessage + " The chairman and some attendance rows may have been saved before the minutes were confirmed. Reload the meeting to see what is stored.";
                    else if (MeetingMgr.GetMeetingWorkflowState(MeetingId).AttendanceBlocked)
                        // BMMS-Fix-WorkflowOrder-Step23.sql (the chairman is normally refused first, Reason 17)
                        sMsg = MeetingChangeReason.AgendaNotFinalizedMessage;
                    else if (MeetingMgr.IsMeetingHeld(MeetingId))
                        // a committee member not on the committee on the meeting date (BMMS-Fix-MeetingLocks-Step16.sql)
                        sMsg = "Some members are not on the committee on the meeting date, so their attendance was not saved. Reload the meeting to see the current list.";
                    else
                        sMsg = MeetingNotHeldMsg;

                    // Step SX10 (G8): all saved = green; otherwise yellow (the chairman and some rows may have been saved)
                    MsgDisplay(sMsg, allSaved ? MessageKind.Success : MessageKind.Warning);
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnUpdate_Click", ex);
                }
            }
        }
        #endregion

        #region UpdateCommitteeMember
        public bool UpdateCommitteeMember()
        {
            bool allSaved = true;
            int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());
            int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());

            foreach (GridViewRow gr in grvCommitteeMember.Rows)
            {
                if (gr.RowType == DataControlRowType.DataRow)
                {
                    AttendanceBAL myAttendance = new AttendanceBAL();

                    myAttendance.CommitteeId = CommitteeId;
                    myAttendance.MeetingId = MeetingId;
                    myAttendance.MemberOf = "C";

                    myAttendance.MemberId = int.Parse(((Label)gr.FindControl("lblMemberId")).Text);

                    CheckBox chkAttend = (CheckBox)gr.FindControl("cbMember");
                    if (chkAttend.Checked == true)
                    {
                        myAttendance.Attendance = "P";
                    }
                    else
                    {
                        myAttendance.Attendance = "A";
                    }
                    myAttendance.UpdatedBy = Common.SessionUserId();   // step SP3b2: the acting user

                    if (!SaveAttendanceRow(myAttendance))
                        allSaved = false;

                }
            }

            return allSaved;
        }
        #endregion

        #region SaveAttendanceRow
        // Step SP3b2: one row through spr_UpdateAttendance; a refusal of the acting user (Reason 8 or 38) is kept for the
        // message. False when the row was not saved.
        private MeetingChangeResult actingUserRefusal;

        private bool SaveAttendanceRow(AttendanceBAL myAttendance)
        {
            MeetingChangeResult result = AttendanceMgr.UpdateAttendance(myAttendance);

            if (result.Result != 1 && actingUserRefusal == null
                && (result.Reason == MeetingChangeReason.ActingUserInvalid || result.Reason == MeetingChangeReason.RoleNotAllowed))
                actingUserRefusal = result;

            return result.Result == 1;
        }
        #endregion

        #region UpdateMeetingMember
        public bool UpdateMeetingMember()
        {
            bool allSaved = true;
            int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());
            int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());

            foreach (GridViewRow gr in grvMeetingMember.Rows)
            {
                if (gr.RowType == DataControlRowType.DataRow)
                {
                    AttendanceBAL myAttendance = new AttendanceBAL();

                    myAttendance.CommitteeId = CommitteeId;
                    myAttendance.MeetingId = MeetingId;
                    myAttendance.MemberOf = "M";

                    myAttendance.MemberId = int.Parse(((Label)gr.FindControl("lblMemberId")).Text);

                    CheckBox chkAttend = (CheckBox)gr.FindControl("cbMember");
                    if (chkAttend.Checked == true)
                    {
                        myAttendance.Attendance = "P";
                    }
                    else
                    {
                        myAttendance.Attendance = "A";
                    }
                    myAttendance.UpdatedBy = Common.SessionUserId();   // step SP3b2: the acting user

                    if (!SaveAttendanceRow(myAttendance))
                        allSaved = false;

                }
            }

            return allSaved;
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            if (ddlChairmanName.SelectedValue.ToString() == "0")
            {
                MsgDisplay("Please select Chairman Name");

                ScriptManager.GetCurrent(this).SetFocus(ddlChairmanName.ClientID);

                return false;
            }

            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            Response.Redirect("~/DashBoard/DashBoard.aspx");
        }
        #endregion

        #region MsgDisplay
        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(kind));
            spanErrLogin.InnerHtml = errMsg;
        }
        #endregion

        #region MsgHide
        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
        }
        #endregion

    }
}

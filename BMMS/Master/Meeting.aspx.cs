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
    public partial class Meeting : System.Web.UI.Page
    {
        private string className = "Meeting";

        private const string MeetingClosedMessage = MeetingChangeReason.MeetingDatePassedMessage;
        // Step SX10 (W2, D1): no word of the error log; the delete text as GridDelete.FailedMessage (Controller page)
        private const string DeleteFailedMessage = "Nothing was deleted. The meeting could not be deleted because of an error. Try again. If it happens again, tell your Admin.";
        private const string MailNotSentMessage = "The meeting was saved, but the mail could not be sent. If it happens again, tell your Admin.";
        // Step IU1: nobody to mail (the MC / MU alert users have no address, or there are none): no mail at all
        private const string NoRecipientsMessage = "The meeting was saved. No mail was sent because there were no recipients.";
        private const string NoRecipientsResult = "NoRecipients";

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
                InitCtrlAttributes();
                pnlViewMeeting.Visible = true;
                pnlEditMeeting.Visible = false;
                LoadCommittee();

            }
        } 
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return MeetingValidation()");
            // Step SX1 (M22): the browser stops at the limit (a multi-line TextBox does not write MaxLength, so the
            // attribute is set here); PageValidation checks again on the server
            txtPlace.MaxLength = PlaceMaxLength;
            txtVenue.Attributes["maxlength"] = VenueMaxLength.ToString();
            ddlCommittee.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtPlace.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtPlace.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtVenue.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtMeetingDate.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtMeetingTime.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtMeetingTime.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtAgendaSubmissionDate.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtAgendaSubmissionDate.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + btnSave.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            //txtColor.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtColor.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region LoadCommittee
        private void LoadCommittee()
        {
            try
            {
                DataTable dtCommittee = new DataTable();
                dtCommittee = CommitteeMgr.GetCommitteeList(1);

                Common.LoadDropdownlist(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
                Common.LoadDropdownlist(ddlCommitteeSearch, dtCommittee, "CommitteeName", "CommitteeId", true);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadCommittee", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region LoadMeeting
        private void LoadMeeting()
        {
            pnlViewMeeting.Visible = true;
            pnlEditMeeting.Visible = false;

            try
            {
                int CommitteeId = int.Parse(ddlCommitteeSearch.SelectedValue);

                DataTable dtMeeting = new DataTable();
                // Step MD1: the meetings of the committee with the use counts, IsPastMeeting and CanDelete (step 68)
                dtMeeting = MeetingMgr.GetMeetingListForMaster(CommitteeId);

                ViewState["DataTable"] = dtMeeting;
                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "BindGridView", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            grvMeeting.DataSource = (DataTable)ViewState["DataTable"];
            grvMeeting.DataBind();
        }
        #endregion

        #region grvMeeting_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvMeeting_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a past meeting, or a meeting in use, shows Delete greyed out with the reason
                    // (spr_GetMeetingListForMaster, step 68, in the order of the delete procedure); visual only,
                    // spr_DeleteMeetingByMeetingId still refuses (Reason 20 or 21)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.MeetingDeleteText(drv));
                    if (GridDelete.InUse(drv))
                    {
                        Button btnDelete = (Button)e.Row.FindControl("btnDelete");
                        if (GridDelete.Count(drv, "IsPastMeeting") == "1")
                            GridDelete.Disable(btnDelete, "Past meeting: it cannot be deleted");
                        else
                            GridDelete.Disable(btnDelete, GridDelete.Reason(drv,
                                "MeetingMemberUseCount", "meeting member", "AgendaUseCount", "agenda item", "AttendanceUseCount", "attendance"));
                    }

                    //e.Row.Attributes.Add("onmouseover", "MouseEvents(this, event)");
                    //e.Row.Attributes.Add("onmouseout", "MouseEvents(this, event)");

                    //Label LblEmployeeCode = (Label)e.Row.FindControl("LblEmployeeCode");
                    //if (LblEmployeeCode.Text == string.Empty)
                    //    for (int i = 0; i < e.Row.Cells.Count; i++)
                    //        e.Row.Controls[i].Visible = false;
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvMeeting_RowDataBound", ex);
            }
        }
        #endregion

        #region grvMeeting_RowCommand
        protected void grvMeeting_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            // Step RA2: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("controller");
            // The sort headers raise RowCommand too: only Edit and Delete are handled here (step M1)
            if (e.CommandName != "EditRec" && e.CommandName != "DeleteRec")
                return;

            try
            {
                int MeetingId = Convert.ToInt32(e.CommandArgument);

                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);

                if (dtMeeting.Rows.Count == 0)
                {
                    MsgDisplay(new MeetingChangeResult { Reason = MeetingChangeReason.NotFound }.RefusalMessage());
                    LoadMeeting();
                    return;
                }

                // Open for the whole of the meeting date, closed from the next day; no date stays open (step M1)
                // Step SP3b2: the business date, the one the procedures use
                if (MeetingMgr.IsMeetingOpenForChange(dtMeeting.Rows[0]["MeetingDate"], Common.BusinessToday()))
                {

                    if (e.CommandName == "EditRec")
                    {
                        pnlViewMeeting.Visible = false;
                        pnlEditMeeting.Visible = true;
                        ddlCommittee.Enabled = false;

                        hdnMeetingId.Value = dtMeeting.Rows[0]["MeetingId"].ToString();

                        txtMeetingNo.Text = dtMeeting.Rows[0]["MeetingNo"].ToString();
                        ddlCommittee.Text = dtMeeting.Rows[0]["CommitteeId"].ToString();
                        txtPlace.Text = dtMeeting.Rows[0]["Place"].ToString();
                        txtVenue.Text = dtMeeting.Rows[0]["Venue"].ToString();
                        // A missing date gives an empty box, to be entered again
                        txtMeetingDate.Text = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);
                        hdnMeetingDate.Value = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);
                        txtMeetingTime.Text = dtMeeting.Rows[0]["MeetingTime"].ToString();
                        txtAgendaSubmissionDate.Text = FormatDate(dtMeeting.Rows[0]["AgendaSubmissionDate"]);
                        //txtColor.Value = dtMeeting.Rows[0]["MeetingColorCode"].ToString();
                        //txtColor.Attributes.Add("style", "width:80px; background-color:" + dtMeeting.Rows[0]["MeetingColorCode"].ToString() + "; text-align:center;");

                        // Attendance recorded: the date can no longer change (BMMS-Fix-MeetingLocks-Step16.sql)
                        bool dateLocked = MeetingMgr.HasAttendance(MeetingId);
                        SetMeetingDateLocked(dateLocked);

                        ScriptManager.GetCurrent(this).SetFocus(txtPlace.ClientID);
                        btnSave.Text = "Update";
                        MsgHide();

                        if (dateLocked)
                            MsgDisplay(MeetingChangeReason.AttendanceLocksMeetingMessage);
                    }
                    if (e.CommandName == "DeleteRec")
                    {
                        try
                        {

                            // The procedure checks the date again (database server date), and members, agenda
                            // items and attendance, and removes the meeting's alerts with it (step D1)
                            MeetingChangeResult result = MeetingMgr.DeleteMeetingByMeetingId(MeetingId, Common.SessionUserId());   // step SP3b2

                            if (result.Result == 1)
                                MsgDisplay(GridDelete.DeletedMessage("Meeting", GridDelete.RowLabelText(e.CommandSource, "lblMeetingNoe")), MessageKind.Success);   // step SX10 (G6): names the item
                            else
                                MsgDisplay(result.RefusalMessage(true));   // step SP3b2: Reason 38 says "Nothing was deleted"
                        }
                        catch (Exception ex)
                        {
                            Utilities.WriteErrorLog(className, "Delete", ex.ToString());
                            MsgDisplay(DeleteFailedMessage);
                        }

                        LoadMeeting();
                    }
                }
                else
                {
                    MsgDisplay(MeetingClosedMessage);
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvBranchDetails_RowCommand", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["DataTable"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["DataTable"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region btnAdd_Click
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            MsgHide();

            int CommitteeId = int.Parse(ddlCommitteeSearch.SelectedValue);

            if (CommitteeId > 0)
            {
                DataTable dtCommitteMember = CommitteeMemberMgr.GetCommitteeMemberByCommitteeId(CommitteeId, 0);

                if (dtCommitteMember.Rows.Count != 0)
                {
                    pnlViewMeeting.Visible = false;
                    pnlEditMeeting.Visible = true;
                    ClearText();

                    ddlCommittee.Text = CommitteeId.ToString();
                    txtMeetingNo.Text = MeetingMgr.GetNextMeetingNo(CommitteeId);
                    ddlCommittee.Enabled = false;

                    ScriptManager.GetCurrent(this).SetFocus(txtPlace.ClientID);
                    btnSave.Text = "Save";
                }
                else
                {
                    MsgDisplay("Member not tagged for this committee.");
                }
            }
            else
            {
                string sMsg = "Choose a Committee Name, then press Add.";   // step SX10 (W5)
                MsgDisplay(sMsg);
            }
        }
        #endregion

        #region ddlCommitteeSearch_SelectedIndexChanged
        protected void ddlCommitteeSearch_SelectedIndexChanged(object sender, EventArgs e)
        {
            MsgHide();
            LoadMeeting();
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Step RA2: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("controller");
            if (PageValidation())
            {
                // Step SX5 (C1): the ids read as whole numbers (PageValidation has refused a bad one); nothing saved
                if (!Common.TryParseId(hdnMeetingId.Value, out int postedMeetingId)
                    || !Common.TryParseId(ddlCommittee.SelectedValue, out int postedCommitteeId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                MeetingBAL myMeeting = new MeetingBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text
                bool mailFailed = false; // step SX10 (G8): saved, the mail did not go out (yellow)

                try
                {
                    if (btnSave.Text == "Save")
                        myMeeting.Code = "Save";
                    if (btnSave.Text == "Update")
                        myMeeting.Code = "Update";

                    myMeeting.MeetingId = postedMeetingId;
                    myMeeting.MeetingNo = txtMeetingNo.Text.Trim();
                    myMeeting.CommitteeId = postedCommitteeId;
                    myMeeting.Place = txtPlace.Text.Trim();
                    myMeeting.Venue = txtVenue.Text.Trim();
                    myMeeting.MeetingDate = Convert.ToDateTime(txtMeetingDate.Text.Trim());
                    myMeeting.MeetingTime = txtMeetingTime.Text.Trim();
                    myMeeting.AgendaSubmissionDate = Convert.ToDateTime(txtAgendaSubmissionDate.Text.Trim());
                    myMeeting.MeetingColorCode = ""; // txtColor.Value.Trim();

                    myMeeting.CreatedOn = System.DateTime.Now;
                    // Step SP3b2: the acting user, from the session (spr_AddEditMeeting checks an active Controller; step 67)
                    myMeeting.CreatedBy = Common.SessionUserId();
                    myMeeting.UpdatedOn = System.DateTime.Now;
                    myMeeting.UpdatedBy = Common.SessionUserId();


                    // Date / committee locked by attendance: say so without calling the procedure.
                    // The procedure checks again under a lock (BMMS-Fix-MeetingLocks-Step16.sql).
                    bool dateChanged = hdnMeetingDate.Value != string.Empty
                        && Convert.ToDateTime(hdnMeetingDate.Value).Date != myMeeting.MeetingDate.Date;

                    // The saved meeting date decides, also for a form opened before midnight (step M1)
                    if (btnSave.Text == "Update" && !IsSavedMeetingOpenForChange(myMeeting.MeetingId))
                    {
                        sMsg = MeetingClosedMessage;
                        keepOpen = true;   // step SX2 (M13)
                    }
                    else if (btnSave.Text == "Update" && dateChanged && MeetingMgr.HasAttendance(myMeeting.MeetingId))
                    {
                        sMsg = MeetingChangeReason.AttendanceLocksMeetingMessage;
                        keepOpen = true;   // step SX2 (M13)
                    }
                    else
                    {
                        // Save first; the "Meeting Created / Updated" mail goes out only when the database
                        // accepted the save (BMMS-Fix-MeetingDates-Step24.sql)
                        MeetingChangeResult result = MeetingMgr.AddEditMeeting(myMeeting);

                        if (result.Result != 1)
                        {
                            sMsg = result.RefusalMessage();
                            keepOpen = result.Reason != MeetingChangeReason.NotFound;
                        }
                        else
                        {
                            string strResult = "Success";

                            if (btnSave.Text == "Save")
                                strResult = GenerateMail("Created");
                            else if (btnSave.Text == "Update")
                                strResult = GenerateMail("Updated");

                            // The meeting is saved either way; the mail error itself is in the error log (step M1)
                            saved = true;
                        mailFailed = strResult != "Success" && strResult != NoRecipientsResult;
                        sMsg = strResult == "Success" ? SaveText.Saved("Meeting", txtMeetingNo.Text, btnSave.Text == "Save")   // step SX10 (G8)
                                 : strResult == NoRecipientsResult ? NoRecipientsMessage
                                 : MailNotSentMessage;
                        }
                    }


                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myMeeting = null;
                }

                // Step SX10 (G8): from the flags: saved = green (also "no recipients"), saved without the mail = yellow,
                // nothing saved = red (the "Error: " text test is gone: no such text reaches here)
                MsgDisplay(sMsg, !saved ? MessageKind.Error : mailFailed ? MessageKind.Warning : MessageKind.Success);

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                    return;

                pnlViewMeeting.Visible = true;
                pnlEditMeeting.Visible = false;
                LoadMeeting();
            }
        }
        #endregion

        #region PageValidation
        // Step SX1 (M22): the longest Place and Venue the procedure keeps whole
        private const int PlaceMaxLength = 50;
        private const int VenueMaxLength = 250;

        // Step SX1 (M22): false, with a message naming the box and its limit, when its trimmed text is too long.
        // lineBreaksCountTwo: a multi-line box, whose line breaks are posted and stored as two characters (CR LF), while
        // the browser's maxlength counts one; the message says so (owner F1), only when the text has a line break
        private bool LengthAllowed(TextBox box, string label, int maxLength, bool lineBreaksCountTwo = false)
        {
            string text = box.Text.Trim();
            int length = text.Length;
            if (length <= maxLength)
                return true;

            bool hasLineBreak = text.IndexOf('\n') >= 0 || text.IndexOf('\r') >= 0;
            MsgDisplay(label + " can have at most " + maxLength + " characters; it has " + length
                     + (lineBreaksCountTwo && hasLineBreak ? " (each line break counts as 2)" : string.Empty)
                     + ". Shorten it and save again.");
            ScriptManager.GetCurrent(this).SetFocus(box.ClientID);
            return false;
        }

        private bool PageValidation()
        {
            // Step SX1 (M22): the lengths of spr_AddEditMeeting's parameters (@Place VARCHAR(50), @Venue VARCHAR(250)),
            // which cut a longer text off without a word. The boxes have maxlength too; this is the check that counts
            // (a line break of the Venue box is two characters here). The trimmed text is what is saved.
            if (!LengthAllowed(txtPlace, "Place", PlaceMaxLength) || !LengthAllowed(txtVenue, "Venue", VenueMaxLength, true))
                return false;

            // Step SX5 (C1): a committee value that is not a whole number gets the "nothing chosen" refusal
            int CommitteeId;
            if (!Common.TryParseId(ddlCommittee.SelectedValue, out CommitteeId))
            {
                MsgDisplay("Nothing was saved. Choose a Committee Name.");   // step SX10 (W5)
                return false;
            }

            DateTime MeetingDate = Convert.ToDateTime(txtMeetingDate.Text.Trim());
            DateTime AgendaSubmissionDate = Convert.ToDateTime(txtAgendaSubmissionDate.Text.Trim());

            // Step SX5 (C1): a meeting id that is not a whole number stops the save
            int @MeetingId;
            if (!Common.TryParseId(hdnMeetingId.Value, out @MeetingId))
            {
                MsgDisplay(Common.FormNotValidMessage);
                return false;
            }

            DataTable dtLastMeeting = MeetingMgr.GetLastMeetingByCommitteeId(CommitteeId, MeetingId);

            if (dtLastMeeting.Rows.Count > 0)
            {
                DateTime LastMeetingDate = Convert.ToDateTime(dtLastMeeting.Rows[0]["MeetingDate"].ToString());

                if (MeetingDate <= LastMeetingDate)
                {
                    MsgDisplay("The meeting date should be greater than the previous meeting date for the same committee");
                    ScriptManager.GetCurrent(this).SetFocus(txtMeetingDate.ClientID);
                    return false;
                }
            }

            // The rules of spr_AddEditMeeting, checked here first for a quick message (BMMS-Fix-MeetingDates-Step24.sql):
            // on create neither date before today; on edit only a changed date; the submission date always
            // on or before the meeting date. The database checks again with its own date.
            bool meetingDateChanged = true;
            bool submissionDateChanged = true;

            if (btnSave.Text == "Update")
            {
                DataTable dtSaved = MeetingMgr.GetMeetingByMeetingId(MeetingId);

                if (dtSaved.Rows.Count > 0)
                {
                    meetingDateChanged = dtSaved.Rows[0]["MeetingDate"] == DBNull.Value
                        || Convert.ToDateTime(dtSaved.Rows[0]["MeetingDate"]).Date != MeetingDate.Date;
                    submissionDateChanged = dtSaved.Rows[0]["AgendaSubmissionDate"] == DBNull.Value
                        || Convert.ToDateTime(dtSaved.Rows[0]["AgendaSubmissionDate"]).Date != AgendaSubmissionDate.Date;
                }
            }

            string dateRule = string.Empty;

            DateTime today = Common.BusinessToday();   // step SP3b2: the business date, the one the procedure uses
            if (meetingDateChanged && MeetingDate.Date < today)
                dateRule = MeetingChangeReason.MeetingBeforeToday;
            else if (submissionDateChanged && AgendaSubmissionDate.Date < today)
                dateRule = MeetingChangeReason.SubmissionBeforeToday;
            else if (AgendaSubmissionDate.Date > MeetingDate.Date)
                dateRule = MeetingChangeReason.SubmissionAfterMeeting;

            if (dateRule != string.Empty)
            {
                MsgDisplay(MeetingChangeReason.MeetingDateNotValidMessage(dateRule));
                ScriptManager.GetCurrent(this).SetFocus(dateRule == MeetingChangeReason.MeetingBeforeToday
                    ? txtMeetingDate.ClientID : txtAgendaSubmissionDate.ClientID);
                return false;
            }



            return true;
        }
        #endregion

        #region GenerateMail
        // "Success", NoRecipientsResult (nothing sent), or an error: Mail_Mgr logs its own failures; anything else here
        // is logged once below (step M1)
        private string GenerateMail(string SubjectStatus)
        {
            try
            {
                string ToMailId = MailToActingUser();

                // Step IU1 (BMMS-Fix-InactiveUsers-Step55.sql): the Bcc is the users the MC / MU alert rows were written
                // for (active, not the system account, not the Admin role, not the person who saved), with an address
                int reason;
                string Bcc = AlertMgr.GetMeetingCommitteeMailId(int.Parse(Session["UserId"].ToString()), out reason);

                if (reason != 0)
                {
                    Utilities.WriteErrorLog(className, "GenerateMail", "spr_GetMeetingCommitteeMailId refused the acting user: Reason " + reason);
                    return "Error";
                }

                if (Bcc.Trim() == string.Empty)
                    return NoRecipientsResult;


                string Subject = "Meeting (" + txtMeetingNo.Text.Trim() + ") has been " + SubjectStatus;
                string BodyText = string.Empty;
                BodyText += "<table>";

                BodyText += "<tr>";
                BodyText += "<td style='text-align:left; font-weight:bold;'>";
                BodyText += "Meeting No <br /><br />";
                BodyText += "Committee Name <br /><br />";
                BodyText += "Place <br /><br />";
                BodyText += "Venue <br /><br />";
                BodyText += "Meeting Date <br /><br />";
                BodyText += "Meeting Time <br /><br />";
                BodyText += "Agenda Submission Date <br /><br />";
                BodyText += "</td>";

                BodyText += "<td style='text-align:left; font-weight:normal;'>";
                BodyText += ": " + HttpUtility.HtmlEncode(txtMeetingNo.Text.Trim()) + "<br /><br />";
                BodyText += ": " + HttpUtility.HtmlEncode(ddlCommittee.SelectedItem.Text.Trim()) + "<br /><br />";
                BodyText += ": " + HttpUtility.HtmlEncode(txtPlace.Text.Trim()) + "<br /><br />";
                BodyText += ": " + HttpUtility.HtmlEncode(txtVenue.Text.Trim()) + "<br /><br />";
                BodyText += ": " + HttpUtility.HtmlEncode(txtMeetingDate.Text.Trim()) + "<br /><br />";
                BodyText += ": " + HttpUtility.HtmlEncode(txtMeetingTime.Text.Trim()) + "  Hrs.<br /><br />";
                BodyText += ": " + HttpUtility.HtmlEncode(txtAgendaSubmissionDate.Text.Trim()) + "<br /><br />";
                BodyText += "</td>";

                BodyText += "</tr>";

                BodyText += "</table>";

                string result = Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, Bcc);

                return result;
            }
            catch (Exception ex)
            {
                // The meeting is already saved: log, and let the page say the mail was not sent
                Utilities.WriteErrorLog(className, "GenerateMail", ex.ToString());
                return "Error";
            }
        }
        #endregion

        #region MailToActingUser
        // The To of the Meeting mail: the address of the person who saved, as before step IU1 (an active user other than
        // the system account; empty otherwise)
        private string MailToActingUser()
        {
            DataTable dtUser = UserMgr.GetActiveUserList();   // active users only (stage 2a)

            foreach (DataRow row in dtUser.Rows)
                if (row["UserId"].ToString() == Session["UserId"].ToString())
                    return row["EmailId"].ToString();

            return string.Empty;
        }
        #endregion

        #region IsSavedMeetingOpenForChange
        // The rule of the grid's Edit and Delete, applied to the meeting as saved; a meeting that is gone is left
        // to the procedure (Reason 4)
        private bool IsSavedMeetingOpenForChange(int MeetingId)
        {
            DataTable dtSaved = MeetingMgr.GetMeetingByMeetingId(MeetingId);

            return dtSaved.Rows.Count == 0
                || MeetingMgr.IsMeetingOpenForChange(dtSaved.Rows[0]["MeetingDate"], Common.BusinessToday());   // step SP3b2
        }
        #endregion

        #region FormatDate
        // dd-MMM-yyyy, or empty when there is no date
        private static string FormatDate(object value)
        {
            return value == null || value == DBNull.Value ? string.Empty : Convert.ToDateTime(value).ToString("dd-MMM-yyyy");
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewMeeting.Visible = true;
            pnlEditMeeting.Visible = false;
        }
        #endregion

        #region ClearText
        private void ClearText()
        {
            hdnMeetingId.Value = "0";
            txtMeetingNo.Text = "";
            ddlCommittee.Text = "0";
            txtPlace.Text = string.Empty;
            txtVenue.Text = string.Empty;
            txtMeetingDate.Text = string.Empty;
            hdnMeetingDate.Value = string.Empty;
            txtMeetingTime.Text = string.Empty;
            txtAgendaSubmissionDate.Text = string.Empty;
            //txtColor.Value = "#FFFFFF";
            //txtColor.Attributes.Add("style", "width:80px; background-color:#FFFFFF; text-align:center;");

            SetMeetingDateLocked(false);
        }
        #endregion

        #region SetMeetingDateLocked
        private void SetMeetingDateLocked(bool locked)
        {
            txtMeetingDate.Enabled = !locked;
            imgMeetingDate.Enabled = !locked;
            imgMeetingDate.Visible = !locked;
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

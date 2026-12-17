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
using BMMS.Controls;
using BMMSBAL;

namespace BMMS.Master
{
    public partial class MinutesUpdate : System.Web.UI.Page
    {
        private string className = "MinutesUpdate";

        // Step PS1 (owner wording, gate B): the minutes were saved; the alerts procedure refused the session user
        // (Reason 8 or 38, the same text for both)
        private const string AlertsNotClearedMessage = "The minutes were saved, but the meeting's alerts were not cleared because your session or role changed. Sign in again and submit the minutes again to clear them.";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                pnlViewMinute.Visible = false;
                pnlDirections.Visible = false;
                pnlShortText.Visible = false;
                pnlProposedResolution.Visible = false;
                pnlActualResolution.Visible = false;
                InitCtrlAttributes();
                LoadCommittee();
                LoadMember();
            }
        } 
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            // Step UI3a: the onclick "return MinutesFinalizeValidation()" is gone: the function was defined nowhere, so
            // every click threw an error in the browser and posted anyway; Update Minutes posts the same without it.
            //ddlMemberName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlMemberName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                pnlViewMinute.Visible = false;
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

        #region LoadMember
        private void LoadMember()
        {

            try
            {
                DataTable dtMember = new DataTable();
                dtMember = MemberMgr.GetMemberList(1);

                ViewState["dtMember"] = dtMember;
                //Common.LoadDropdownlist(ddlMemberName, dtMember, "MemberName", "MemberId", true);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadMember", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region LoadDecisionType
        public DataTable LoadDecisionType()
        {
            DataTable dtDecisionType = new DataTable();
            try
            {
                dtDecisionType = DecisionTypeMgr.GetDecisionTypeList(1);

                DataRow dr = dtDecisionType.NewRow();

                ViewState["dtDecisionType"] = dtDecisionType;
                //Common.LoadDropdownlist(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);

            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadDecisionType", ex);
            }
            finally
            {

            }
            return dtDecisionType;
        }
        #endregion

        #region btnUpdateMinutes_Click
        protected void btnUpdateMinutes_Click(object sender, EventArgs e)
        {
            MsgHide();
            string sMsg = string.Empty;
            if (PageValidation())
            {
                try
                {
                    int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());

                    // A meeting created after step 23: the database's workflow state decides, with the same messages
                    // as the procedures (BMMS-Fix-WorkflowOrder-Step23.sql). Older meetings keep the checks below.
                    MeetingWorkflowState state = MeetingMgr.GetMeetingWorkflowState(MeetingId);

                    if (state.IsNew)
                    {
                        if (!state.AgendaFinalized)
                            MsgDisplay(MeetingChangeReason.AgendaNotFinalizedMessage);
                        else if (!state.AttendanceRecorded)
                            MsgDisplay(MeetingChangeReason.AttendanceNotRecordedMessage);
                        // Step FU3: the confirmed followups first; a refusal (Reason 8 or 4) shows its message, no list
                        else
                            BindMinutes(MeetingId);   // step SX3: with the confirmed followups and the state as read (A17)
                        return;
                    }

                    DataTable dtAgendaFinalize = new DataTable();
                    dtAgendaFinalize = AgendaMgr.CheckAgendaFinalizeByMeetingId(MeetingId); // MinutesMgr.GetMinutesByMeetingId(MeetingId);

                    if (dtAgendaFinalize.Rows.Count <= 0)
                    {
                        DataTable dtMeetingChairman = MeetingMgr.GetMeetingChairman(MeetingId);

                        string MeetingChairman = dtMeetingChairman.Rows[0]["MeetingChairman"].ToString();
                        if (MeetingChairman != string.Empty)
                        {
                            // Step FU3: the confirmed followups first; a refusal (Reason 8 or 4) shows its message, no list
                            BindMinutes(MeetingId);   // step SX3 (A17)
                        }
                        else
                        {
                            sMsg = "Attendance details not entered for this meeting.";

                            MsgDisplay(sMsg);
                        }
                    }
                    else
                    {
                        sMsg = "The agenda for this meeting is not finalized, so you cannot update the minutes.";
                        MsgDisplay(sMsg);
                    }

                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnUpdateMinutes_Click", ex);
                }
            }
        }
        #endregion

        #region LoadConfirmedFollowups
        // Step FU3 (BMMS-Fix-ConfirmedDecision-Step58.sql): the minutes of the meeting whose followup is confirmed, read
        // before the grid is bound; RowDataBound disables their Decision drop-down. Read with the acting user: on a refusal
        // (Reason 8 or 4) the message is shown and false is returned (the list is not shown).
        private System.Collections.Generic.HashSet<int> confirmedMinutesIds = new System.Collections.Generic.HashSet<int>();

        private bool LoadConfirmedFollowups(int MeetingId)
        {
            int reason;
            DataTable dtConfirmed = MinutesMgr.GetConfirmedFollowupMinutes(int.Parse(Session["UserId"].ToString()), MeetingId, out reason);

            confirmedMinutesIds.Clear();
            if (reason != 0)
            {
                pnlViewMinute.Visible = false;
                MsgDisplay(MinutesMgr.ConfirmedFollowupRefusedMessage(reason));
                return false;
            }

            foreach (DataRow dr in dtConfirmed.Rows)
                confirmedMinutesIds.Add(Convert.ToInt32(dr["MinutesId"]));
            return true;
        }
        #endregion

        #region BindMinutes, the state as read (step SX3, A17)
        // Step SX3 (A17): the list of the meeting read from the database, after the confirmed followups (they lock the
        // Decision drop-down in RowDataBound). The saved state of each row (decision, due date, short text, confirmed) is
        // kept as read, so that after a refused Submit a row can be told apart: unchanged since it was read, or changed
        // by someone else / now locked. Returns false (no list, the message shown) when the confirmed followups are refused.
        private const string LoadedStateKey = "MinutesLoadedState";

        private bool BindMinutes(int MeetingId)
        {
            if (!LoadConfirmedFollowups(MeetingId))
                return false;

            DataTable dtMinutes = MinutesMgr.GetMinutesByMeetingId(MeetingId, -1, -1);
            pnlViewMinute.Visible = true;
            grvMinutes.DataSource = dtMinutes;
            grvMinutes.DataBind();

            Hashtable state = new Hashtable();
            foreach (DataRow row in dtMinutes.Rows)
            {
                int minutesId = Convert.ToInt32(row["MinutesId"]);
                object dueDate = dtMinutes.Columns.Contains("DueDate") ? row["DueDate"] : DBNull.Value;
                state[minutesId.ToString(System.Globalization.CultureInfo.InvariantCulture)] = RowState(
                    Convert.ToString(row["DecisionTypeId"]).Trim(),
                    dueDate == DBNull.Value ? string.Empty : Convert.ToDateTime(dueDate).ToString("dd-MMM-yyyy"),
                    Convert.ToString(row["ShortText"]),
                    confirmedMinutesIds.Contains(minutesId));
            }
            ViewState[LoadedStateKey] = state;
            return true;
        }

        private static string RowState(string DecisionTypeId, string DueDate, string ShortText, bool Confirmed)
        {
            // Short Text compared trimmed and with LF line breaks, as the box posts it back and Submit saves it trimmed
            return DecisionTypeId + "\u0001" + DueDate + "\u0001" + (ShortText ?? string.Empty).Replace("\r\n", "\n").Trim()
                 + "\u0001" + (Confirmed ? "C" : "");
        }

        // The values on screen of one row, as typed (read before the list is read again)
        [Serializable]
        private class TypedRow
        {
            public string AgendaNo;
            public string DecisionTypeId;
            public string DueDate;
            public string ShortText;
        }

        private System.Collections.Generic.Dictionary<int, TypedRow> ReadTypedRows()
        {
            System.Collections.Generic.Dictionary<int, TypedRow> typed = new System.Collections.Generic.Dictionary<int, TypedRow>();
            foreach (GridViewRow gr in grvMinutes.Rows)
            {
                if (gr.RowType != DataControlRowType.DataRow)
                    continue;
                int minutesId;
                if (!int.TryParse(((Label)gr.FindControl("lblMinutesId")).Text, out minutesId))
                    continue;
                TypedRow row = new TypedRow();
                row.AgendaNo = HttpUtility.HtmlDecode(((Label)gr.FindControl("lblAgendaNo")).Text).Trim();
                row.DecisionTypeId = ((DropDownList)gr.FindControl("ddlDecisionType")).SelectedValue;
                row.DueDate = ((TextBox)gr.FindControl("txtDueDate")).Text.Trim();
                row.ShortText = ((TextBox)gr.FindControl("txtShortText")).Text;
                typed[minutesId] = row;
            }
            return typed;
        }

        // Step SX3 (A17, owner decision): after any refused Submit the list is read again from the database. The values
        // typed go back only on a row that is still editable and whose saved state is the same as when the list was
        // read; a row changed by someone else or now locked (its followup confirmed since) shows its saved state.
        // Returns the agenda numbers of the rows reset to the saved state where the typed values differed from it, or
        // null when the list could not be read again (its message is then in the message box).
        private System.Collections.Generic.List<string> RebindAfterRefusal(int MeetingId, System.Collections.Generic.Dictionary<int, TypedRow> Typed)
        {
            Hashtable before = ViewState[LoadedStateKey] as Hashtable ?? new Hashtable();
            if (!BindMinutes(MeetingId))
                return null;
            Hashtable now = ViewState[LoadedStateKey] as Hashtable ?? new Hashtable();

            System.Collections.Generic.List<string> reset = new System.Collections.Generic.List<string>();
            foreach (GridViewRow gr in grvMinutes.Rows)
            {
                if (gr.RowType != DataControlRowType.DataRow)
                    continue;
                int minutesId;
                if (!int.TryParse(((Label)gr.FindControl("lblMinutesId")).Text, out minutesId) || !Typed.ContainsKey(minutesId))
                    continue;

                string key = minutesId.ToString(System.Globalization.CultureInfo.InvariantCulture);
                TypedRow typed = Typed[minutesId];
                DropDownList ddlDecisionType = (DropDownList)gr.FindControl("ddlDecisionType");
                TextBox txtDueDate = (TextBox)gr.FindControl("txtDueDate");
                TextBox txtShortText = (TextBox)gr.FindControl("txtShortText");

                bool unchanged = before.ContainsKey(key) && now.ContainsKey(key) && (string)before[key] == (string)now[key];
                bool editable = ddlDecisionType.Enabled;
                // Step SX3 (Gate B): a typed Decision no longer in the list cannot go back: the row shows its saved
                // state and is named among the rows reset to the saved state (below)
                bool decisionListed = ddlDecisionType.Items.FindByValue(typed.DecisionTypeId) != null;

                if (unchanged && editable && decisionListed)
                {
                    ddlDecisionType.SelectedValue = typed.DecisionTypeId;
                    bool isFollowup = ddlDecisionType.SelectedValue == FollowupDecisionTypeId;
                    Button btnDirections = (Button)gr.FindControl("btnDirections");
                    btnDirections.Enabled = isFollowup;
                    btnDirections.Visible = isFollowup;
                    SetDueDateBox(gr, isFollowup);
                    if (isFollowup)
                        txtDueDate.Text = typed.DueDate;
                    txtShortText.Text = typed.ShortText;
                }
                else
                {
                    // Shown as saved now; named in the message when what was typed differs from it
                    bool sameAsSaved = ddlDecisionType.SelectedValue == typed.DecisionTypeId
                        && txtDueDate.Text.Trim() == typed.DueDate
                        && (txtShortText.Text ?? string.Empty).Replace("\r\n", "\n").Trim() == (typed.ShortText ?? string.Empty).Replace("\r\n", "\n").Trim();
                    if (!sameAsSaved)
                        reset.Add(typed.AgendaNo);
                }
            }
            return reset;
        }

        // Step SX3 (A17): the sentence that names the rows reset to the saved state (agenda numbers HTML-encoded)
        private static string ResetRowsSentence(System.Collections.Generic.List<string> Reset)
        {
            if (Reset == null || Reset.Count == 0)
                return string.Empty;
            string list = string.Empty;
            foreach (string agendaNo in Reset)
                list += (list == string.Empty ? "" : ", ") + HttpUtility.HtmlEncode(agendaNo);
            return "<br />Reset to the saved state, because someone else changed " + (Reset.Count == 1 ? "it" : "them")
                 + " or " + (Reset.Count == 1 ? "it is" : "they are") + " now locked: agenda " + list + ". Your changes on "
                 + (Reset.Count == 1 ? "this row were" : "these rows were") + " not kept.";
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            bool result = true;

            if (ddlCommittee.Text == "0")
            {
                MsgDisplay("Choose a Committee Name.");   // step SX10 (G1): the list is not opened
                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                result = false;
            }
            else if (ddlMeeting.Text == "0")
            {
                MsgDisplay("Choose a Meeting No.");   // step SX10 (W5): the list is not opened
                ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                result = false;
            }
            else
            {
                int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());

                DataTable dtMeeting = new DataTable();
                dtMeeting = AgendaMgr.CheckMinutesConfirmByMeetingId(MeetingId);

                if (dtMeeting.Rows.Count > 0)
                {
                    MsgDisplay("Minutes already confirmed");
                    ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                    result = false;
                }
            }
            return result;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            Response.Redirect("~/Master/MinutesUpdate.aspx");
        }
        #endregion


        #region grvMinutes_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvMinutes_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    //e.Row.Attributes.Add("onmouseover", "MouseEvents(this, event)");
                    //e.Row.Attributes.Add("onmouseout", "MouseEvents(this, event)");

                    DropDownList ddlDecisionType = (DropDownList)e.Row.FindControl("ddlDecisionType");
                    Label lblDecisionTypeId = (Label)e.Row.FindControl("lblDecisionTypeId");
                    Button btnDirections = (Button)e.Row.FindControl("btnDirections");

                    ddlDecisionType.Text = lblDecisionTypeId.Text.Trim();
                    if (lblDecisionTypeId.Text == "1")
                    {
                        btnDirections.Enabled = true;
                        btnDirections.Visible = true;
                    }
                    else
                    {
                        btnDirections.Enabled = false;
                        btnDirections.Visible = false;
                    }

                    // Step UN6a: the stored due date (dd-MMM-yyyy), and the box only for a Followup decision
                    TextBox txtDueDate = (TextBox)e.Row.FindControl("txtDueDate");
                    DataRowView drv = e.Row.DataItem as DataRowView;
                    object dueDate = drv == null || !drv.Row.Table.Columns.Contains("DueDate") ? null : drv["DueDate"];
                    txtDueDate.Text = dueDate == null || dueDate == DBNull.Value ? string.Empty : Convert.ToDateTime(dueDate).ToString("dd-MMM-yyyy");
                    SetDueDateBox(e.Row, lblDecisionTypeId.Text.Trim() == FollowupDecisionTypeId);

                    // Step FU3: a confirmed followup keeps its decision: the drop-down is disabled (greyed by bmms-workbench.css,
                    // select[disabled]) with the tooltip, also on its cell (a disabled select may show no tooltip). It keeps its
                    // value through ViewState, so Submit sends Followup; the procedure refuses a change anyway (Reason 35).
                    Label lblMinutesId = (Label)e.Row.FindControl("lblMinutesId");
                    int minutesId;
                    if (lblMinutesId != null && int.TryParse(lblMinutesId.Text, out minutesId) && confirmedMinutesIds.Contains(minutesId))
                    {
                        ddlDecisionType.Enabled = false;
                        ddlDecisionType.ToolTip = MeetingChangeReason.ConfirmedFollowupDecisionTooltip;
                        TableCell cell = ddlDecisionType.Parent as TableCell;
                        if (cell != null)
                            cell.ToolTip = MeetingChangeReason.ConfirmedFollowupDecisionTooltip;

                        // A visible reason too (keyboard and touch users see no tooltip), in the muted hint style of the
                        // Followup page; the drop-down names it for screen readers. Both kept through ViewState.
                        Label lblConfirmedHint = (Label)e.Row.FindControl("lblConfirmedHint");
                        if (lblConfirmedHint != null)
                        {
                            lblConfirmedHint.Visible = true;
                            ddlDecisionType.Attributes["aria-describedby"] = lblConfirmedHint.ClientID;
                        }
                    }

                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvMinutes_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                //ViewState["DataTable"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["DataTable"]);

                //BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region grvMinutes_RowCommand
        protected void grvMinutes_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                MsgHide();

                if (e.CommandName == "ViewShortText")
                {
                    int AgendaId = int.Parse(e.CommandArgument.ToString());
                    hdnAgendaId.Value = AgendaId.ToString();

                    DataTable dtAgenda = new DataTable();
                    dtAgenda = AgendaMgr.GetAgendaByAgendaId(AgendaId);

                    pnlShortText.Visible = true;
                    txtShortText.Text = dtAgenda.Rows[0]["ShortText"].ToString();

                }
                else
                {
                    int MinutesId = int.Parse(e.CommandArgument.ToString());
                    hdnMinutesId.Value = MinutesId.ToString();

                    DataTable dtMinutes = new DataTable();
                    dtMinutes = MinutesMgr.GetMinutesByMinutesId(MinutesId);

                    if (e.CommandName == "AddDirections")
                    {
                        pnlDirections.Visible = true;
                        
                        if (dtMinutes.Rows[0]["Directions"].ToString().Trim() == string.Empty)
                            ftxtDirections.Text = HtmlCleaner.Clean(dtMinutes.Rows[0]["ActualResolution"].ToString());
                        else
                            ftxtDirections.Text = HtmlCleaner.Clean(dtMinutes.Rows[0]["Directions"].ToString());

                    }
                    if (e.CommandName == "ViewProposedResolution")
                    {
                        pnlProposedResolution.Visible = true;
                        ftxtProposedResolution.Text = HtmlCleaner.Clean(dtMinutes.Rows[0]["ProposedResolution"].ToString());

                    }
                    if (e.CommandName == "EditActualResolution")
                    {
                        pnlActualResolution.Visible = true;
                        ftxtActualResolution.Text = HtmlCleaner.Clean(dtMinutes.Rows[0]["ActualResolution"].ToString());
                        //txtaActualResolution.InnerText = dtMinutes.Rows[0]["ProposedResolution"].ToString();
                    }
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvBranchDetails_RowCommand", ex);
            }
        }
        #endregion


        #region ddlDecision_SelectedIndexChanged
        protected void ddlDecision_SelectedIndexChanged(object sender, EventArgs e)
        {
            DropDownList ddl = ((DropDownList)sender);

            GridViewRow gv = (GridViewRow)(ddl.Parent.Parent);

            Button btnDirections = (Button)gv.FindControl("btnDirections");

            if (ddl.SelectedItem.Text.Equals("Followup"))
            {
                btnDirections.Enabled = true;
                btnDirections.Visible = true;
            }
            else
            {
                btnDirections.Enabled = false;
                btnDirections.Visible = false;
            }

            // Step UN6a: the due date box follows the decision (by its id: Followup = 1); another decision empties it
            SetDueDateBox(gv, ddl.SelectedValue == FollowupDecisionTypeId);
        }

        // Step UN6a: the decision id of Followup (Decision_Type, DT001); only it can have a due date
        private const string FollowupDecisionTypeId = "1";

        // Step UN6a: enables the due date box, its calendar and its Clear button for a Followup row; for any other
        // decision they are disabled and the box is emptied (the procedure stores NULL for it anyway)
        private void SetDueDateBox(GridViewRow Row, bool IsFollowup)
        {
            TextBox txtDueDate = (TextBox)Row.FindControl("txtDueDate");
            ImageButton imgCalendar = (ImageButton)Row.FindControl("imgCalendar");
            AjaxControlToolkit.CalendarExtender calDueDate = (AjaxControlToolkit.CalendarExtender)Row.FindControl("CalendarExtender1");
            System.Web.UI.HtmlControls.HtmlInputButton btnClearDueDate = (System.Web.UI.HtmlControls.HtmlInputButton)Row.FindControl("btnClearDueDate");

            if (!IsFollowup)
                txtDueDate.Text = string.Empty;

            // Step UN6a1: without step 38 the due dates cannot be saved: the boxes stay disabled (a stored date is shown)
            bool enabled = IsFollowup && DueDateSupported;

            txtDueDate.Enabled = enabled;
            imgCalendar.Enabled = enabled;
            calDueDate.Enabled = enabled;
            btnClearDueDate.Disabled = !enabled;
            btnClearDueDate.Attributes["onclick"] = "document.getElementById('" + txtDueDate.ClientID + "').value = ''; return false;";

            if (!DueDateSupported)
            {
                txtDueDate.ToolTip = DueDateNeedsStep38;
                imgCalendar.ToolTip = DueDateNeedsStep38;
                btnClearDueDate.Attributes["title"] = DueDateNeedsStep38;
            }
        }

        // Step UN6a1: whether the database has step 38 (spr_UpdateMinutes takes @DueDate), asked once per request
        private const string DueDateNeedsStep38 = "Due dates need database step 38 (BMMS-Fix-MinutesDueDate-Step38.sql)";
        private bool? dueDateSupported;
        private bool DueDateSupported
        {
            get
            {
                if (!dueDateSupported.HasValue)
                    dueDateSupported = MinutesMgr.HasDueDateParameter();
                return dueDateSupported.Value;
            }
        }
        #endregion


        #region btnDirectionsSave_Click
        protected void btnDirectionsSave_Click(object sender, EventArgs e)
        {
            // Step A2a: rich text over the limit (Web.config): nothing is saved, the editor stays open
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            MinutesBAL myMinutesBAL = new MinutesBAL();

            myMinutesBAL.Code = "Directions";
            myMinutesBAL.MinutesId = int.Parse(hdnMinutesId.Value);
            myMinutesBAL.Directions = ftxtDirections.Text.Trim();
            myMinutesBAL.ActualResolution = "";
            myMinutesBAL.UpdatedBy = Common.SessionUserId();   // step SP3b2: the acting user (an active Controller only)

            ShowRefusal(MinutesMgr.UpdateMinutes(myMinutesBAL));

            pnlDirections.Visible = false;
        }
        #endregion

        #region btnDirectionsCancel_Click
        protected void btnDirectionsCancel_Click(object sender, EventArgs e)
        {
            pnlDirections.Visible = false;
        }
        #endregion

        #region btnShortTextCancel_Click
        protected void btnShortTextCancel_Click(object sender, EventArgs e)
        {
            pnlShortText.Visible = false;
        }
        #endregion

        #region btnProposedResolutionCancel_Click
        protected void btnProposedResolutionCancel_Click(object sender, EventArgs e)
        {
            pnlProposedResolution.Visible = false;
        }
        #endregion

        #region btnActualResolutionSave_Click
        protected void btnActualResolutionSave_Click(object sender, EventArgs e)
        {
            // Step A2a: rich text over the limit (Web.config): nothing is saved, the editor stays open
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            MinutesBAL myMinutesBAL = new MinutesBAL();

            myMinutesBAL.Code = "ActualResolution";
            myMinutesBAL.MinutesId = int.Parse(hdnMinutesId.Value);
            myMinutesBAL.Directions = "";
            myMinutesBAL.ActualResolution = ftxtActualResolution.Text.Trim();
            //myMinutesBAL.ActualResolution = txtaActualResolution.InnerHtml.ToString();
            myMinutesBAL.UpdatedBy = Common.SessionUserId();   // step SP3b2: the acting user (an active Controller only)

            ShowRefusal(MinutesMgr.UpdateMinutes(myMinutesBAL));

            pnlActualResolution.Visible = false;
        }
        #endregion

        #region btnShortTextSave_Click
        protected void btnShortTextSave_Click(object sender, EventArgs e)
        {
            // Step SX5 (C1): an item id that is not a whole number saves nothing
            int postedAgendaId;
            if (!Common.TryParseId(hdnAgendaId.Value.Trim(), out postedAgendaId))
            {
                MsgDisplay(Common.FormNotValidMessage);
                ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0);", true);
                return;
            }

            AgendaBAL myAgenda = new AgendaBAL();

            myAgenda.AgendaId = postedAgendaId;
            myAgenda.ShortText = txtShortText.Text.Trim();
            myAgenda.UpdatedBy = Common.SessionUserId(); // step SP1

            ShowRefusal(AgendaMgr.UpdateAgendaShortText(myAgenda));

            pnlShortText.Visible = false;
        }
        #endregion

        #region ShowRefusal
        // Minutes confirmed in another tab since the list was shown (BMMS-Fix-MeetingLocks-Step16.sql)
        private void ShowRefusal(MeetingChangeResult result)
        {
            if (result.Result != 1)
            {
                MsgDisplay(result.RefusalMessage());
                ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0);", true);
            }
        }
        #endregion

        #region btnActualResolutionCancel_Click
        protected void btnActualResolutionCancel_Click(object sender, EventArgs e)
        {
            pnlActualResolution.Visible = false;
        }
        #endregion

        #region btnSubmit_Click
        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            MsgHide();
            string strMsg = string.Empty;
            bool minutesSaved = false;   // step SX10 (G8): saved and the alerts cleared (green)
            // Step SX5 (C1): a meeting value that is not a whole number gets the "nothing chosen" refusal; nothing is saved
            int MeetingId;
            if (!Common.TryParseId(ddlMeeting.SelectedValue, out MeetingId))
            {
                MsgDisplay("Nothing was saved. Choose a Meeting No.");   // step SX10 (W5)
                ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0);", true);
                return;
            }

            // Step SX3 (A17): the values on screen, read before anything else (the list may be read again below)
            System.Collections.Generic.Dictionary<int, TypedRow> typed = ReadTypedRows();

            // Step UN6a, first pass: every Followup due date must be a date and not before the meeting date (the procedure
            // checks the meeting date again, Reason 22). Step UN6a1: only when the database has step 38 (one check per
            // Save); without it the minutes are saved without @DueDate and the stored due dates stay as they are.
            // Step SX3 (A18): every row is checked, and so is every row whose followup is confirmed now (read again now,
            // the procedure's Reason 35), so one Submit names all of them; on any of them nothing is sent or saved.
            bool sendDueDate = DueDateSupported;
            System.Collections.Generic.Dictionary<int, DateTime?> dueDates = new System.Collections.Generic.Dictionary<int, DateTime?>();
            System.Collections.Generic.List<string> problems = new System.Collections.Generic.List<string>();
            if (sendDueDate)
                CheckDueDates(dueDates, problems);

            int confirmedReason;
            DataTable dtConfirmedNow = MinutesMgr.GetConfirmedFollowupMinutes(int.Parse(Session["UserId"].ToString()), MeetingId, out confirmedReason);
            if (confirmedReason != 0)
            {
                MsgDisplay(MinutesMgr.ConfirmedFollowupRefusedMessage(confirmedReason), MessageKind.Error);   // step SX10 (G8): nothing saved = red
                ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0);", true);
                return;
            }
            System.Collections.Generic.List<string> confirmedChanged = ConfirmedDecisionsChanged(dtConfirmedNow);
            if (confirmedChanged.Count > 0)
                problems.Add(MeetingChangeReason.ConfirmedFollowupDecisionProblem(confirmedChanged));

            if (problems.Count > 0)
            {
                strMsg = "Nothing was saved.<br />" + string.Join("<br />", problems.ToArray());
                ShowAfterRefusal(strMsg, MeetingId, typed);
                return;
            }

            // Step FU3 (BMMS-Fix-ConfirmedDecision-Step58.sql): every row is saved in ONE transaction; any refusal (a
            // confirmed followup changed away from Followup, Reason 35, included) saves nothing. Step SX3 (A17): after a
            // refusal the list is read again (RebindAfterRefusal).
            System.Collections.Generic.List<MinutesBAL> rows = new System.Collections.Generic.List<MinutesBAL>();

            foreach (GridViewRow gr in grvMinutes.Rows)
            {
                if (gr.RowType == DataControlRowType.DataRow)
                {
                    MinutesBAL myMinutesBAL = new MinutesBAL();

                    int MinutesId = int.Parse(((Label)gr.FindControl("lblMinutesId")).Text);
                    int AgendaId = int.Parse(((Label)gr.FindControl("lblAgendaId")).Text);
                    string ShortText = ((TextBox)gr.FindControl("txtShortText")).Text;
                    int DecisionTypeId = int.Parse(((DropDownList)gr.FindControl("ddlDecisionType")).SelectedValue);

                    myMinutesBAL.Code = "All";
                    myMinutesBAL.MinutesId = MinutesId;
                    myMinutesBAL.DecisionTypeId = DecisionTypeId;

                    // Step UN6a: the date checked above (null: no due date, and always null for another decision)
                    myMinutesBAL.DueDate = dueDates.ContainsKey(gr.RowIndex) ? dueDates[gr.RowIndex] : null;
                    myMinutesBAL.SendDueDate = sendDueDate;

                    myMinutesBAL.ShortText = ShortText.Trim();
                    myMinutesBAL.Directions = "";
                    myMinutesBAL.ActualResolution = "";
                    myMinutesBAL.UpdatedBy = int.Parse(Session["UserId"].ToString());

                    rows.Add(myMinutesBAL);
                }
            }

            if (rows.Count > 0)
            {
                MinutesSaveAllResult saveResult = MinutesMgr.UpdateMinutesAll(rows);

                if (saveResult.Saved)
                {
                    // Step FU3: the alerts once, after the commit (they were refreshed after every row)

                    // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): the procedure checks the session user (an active
                    // Controller); on a refusal the minutes stay saved and the alerts stay in the lists
                    MeetingChangeResult alertResult = AlertMgr.UpdateAlertByMeetingId(MeetingId, Common.SessionUserId());

                    // Step SX10 (G8): "The minutes of <Committee Name> meeting <Meeting No> were saved." (encoded)
                    minutesSaved = alertResult.Result == 1;
                    strMsg = minutesSaved ? "The minutes of " + HttpUtility.HtmlEncode(ddlCommittee.SelectedItem.Text) + " meeting "
                                            + HttpUtility.HtmlEncode(ddlMeeting.SelectedItem.Text) + " were saved."
                                          : AlertsNotClearedMessage;
                }
                else
                {
                    // Confirmed in another tab (Reason 7), a due date before the meeting date (Reason 22), a confirmed
                    // followup changed away (Reason 35) or any other refusal: nothing of the Submit was saved
                    ShowAfterRefusal(MinutesMgr.SaveAllRefusalMessage(saveResult), MeetingId, typed);
                    return;
                }
            }
            MsgDisplay(strMsg, minutesSaved ? MessageKind.Success : MessageKind.Warning);   // step SX10 (G8): from the flag
            ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0);", true);
            ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
        }

        // Step SX3 (A17): a refused Submit: the list read again (the typed values kept where the row is unchanged and
        // still editable), the refusal and the rows reset to the saved state in the message
        private void ShowAfterRefusal(string RefusalHtml, int MeetingId, System.Collections.Generic.Dictionary<int, TypedRow> Typed)
        {
            System.Collections.Generic.List<string> reset = RebindAfterRefusal(MeetingId, Typed);
            if (reset == null)
                MsgDisplay(RefusalHtml + "<br />" + spanErrLogin.InnerHtml, MessageKind.Error);   // the list could not be read again: both messages
            else
                MsgDisplay(RefusalHtml + ResetRowsSentence(reset), MessageKind.Error);   // step SX10 (G8): nothing saved = red
            ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0);", true);
            ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
        }

        // Step SX3 (A18): the agenda numbers of the rows whose followup is confirmed now (ConfirmedNow, read at Submit) and
        // whose Decision is no longer Followup (the procedure would refuse them with Reason 35)
        private System.Collections.Generic.List<string> ConfirmedDecisionsChanged(DataTable ConfirmedNow)
        {
            System.Collections.Generic.HashSet<int> confirmed = new System.Collections.Generic.HashSet<int>();
            foreach (DataRow dr in ConfirmedNow.Rows)
                confirmed.Add(Convert.ToInt32(dr["MinutesId"]));

            System.Collections.Generic.List<string> agendaNos = new System.Collections.Generic.List<string>();
            foreach (GridViewRow gr in grvMinutes.Rows)
            {
                if (gr.RowType != DataControlRowType.DataRow)
                    continue;
                int minutesId;
                if (!int.TryParse(((Label)gr.FindControl("lblMinutesId")).Text, out minutesId) || !confirmed.Contains(minutesId))
                    continue;
                if (((DropDownList)gr.FindControl("ddlDecisionType")).SelectedValue != FollowupDecisionTypeId)
                    agendaNos.Add(HttpUtility.HtmlDecode(((Label)gr.FindControl("lblAgendaNo")).Text).Trim());
            }
            return agendaNos;
        }
        #endregion

        #region CheckDueDates
        // Step UN6a: reads the due date of every row. A Followup row with a date gets it in DueDates (by row index),
        // without its time; an empty box and any other decision get null. Step SX3 (A18): every wrong row adds its
        // sentence to Problems (not a date, or before the meeting date; no limit for a meeting without a date), so one
        // Submit names them all. The page checks first; the procedure checks the meeting date again (Reason 22).
        private void CheckDueDates(System.Collections.Generic.Dictionary<int, DateTime?> DueDates, System.Collections.Generic.List<string> Problems)
        {
            int meetingId;
            DateTime? meetingDate = null;
            if (int.TryParse(ddlMeeting.SelectedValue, out meetingId))
            {
                DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(meetingId);
                DateTime md;
                if (dtMeeting.Rows.Count > 0 && dtMeeting.Rows[0]["MeetingDate"] != DBNull.Value
                    && DateTime.TryParse(dtMeeting.Rows[0]["MeetingDate"].ToString(), out md))
                    meetingDate = md.Date;
            }

            foreach (GridViewRow gr in grvMinutes.Rows)
            {
                if (gr.RowType != DataControlRowType.DataRow)
                    continue;

                string agendaNo = HttpUtility.HtmlDecode(((Label)gr.FindControl("lblAgendaNo")).Text).Trim();   // step SP2: the label is HTML-encoded
                bool isFollowup = ((DropDownList)gr.FindControl("ddlDecisionType")).SelectedValue == FollowupDecisionTypeId;
                string text = ((TextBox)gr.FindControl("txtDueDate")).Text.Trim();

                if (!isFollowup || text == string.Empty)
                {
                    DueDates[gr.RowIndex] = null;
                    continue;
                }

                DateTime dueDate;
                if (!DateTime.TryParse(text, out dueDate))
                {
                    Problems.Add("Agenda " + HttpUtility.HtmlEncode(agendaNo) + ": the due date is not a valid date (dd-MMM-yyyy).");
                    continue;
                }

                if (meetingDate.HasValue && dueDate.Date < meetingDate.Value)
                {
                    Problems.Add("Agenda " + HttpUtility.HtmlEncode(agendaNo) + ": the due date cannot be before the meeting date ("
                         + meetingDate.Value.ToString("dd-MMM-yyyy") + ").");
                    continue;
                }

                DueDates[gr.RowIndex] = dueDate.Date;
            }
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

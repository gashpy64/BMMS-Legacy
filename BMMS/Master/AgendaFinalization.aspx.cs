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
    public partial class AgendaFinalization : System.Web.UI.Page
    {
        private string className = "AgendaFinalization";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadCommittee();
                LoadMember();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            // Step UI3a: the onclick "return AgendaFinalizeValidation()" is gone: the function was defined nowhere and
            // was never reached (the confirm of OnClientClick is written first and returns). Finalize is unchanged.
            //ddlMemberName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlMemberName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();

                LoadMeetings(true);

                LoadAgenda();

                BindGridView();

                SetFinalizeConfirm();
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

                LoadAgenda();

                BindGridView();

                SetFinalizeConfirm();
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

        #region LoadMeetings
        // Step AF1 (R1, R6): only the meetings whose agenda is still Open (MeetingMgr.GetMeetingsToActOn). A committee
        // with none keeps "- Select -" alone and, when showEmpty, the message says so. Not shown after a Finalize
        // (R4: the success message stays).
        private void LoadMeetings(bool showEmpty)
        {
            // Step SX5 (C1): a committee value that is not a whole number is read as no committee chosen (0)
            int _intCommitteeId;
            if (!Common.TryParseId(ddlCommittee.SelectedValue, out _intCommitteeId))
                _intCommitteeId = 0;
            DataTable dtMeeting = MeetingMgr.GetMeetingsToActOn(_intCommitteeId, MeetingAction.AgendaFinalize);

            ViewState["dtMeeting"] = dtMeeting;
            Common.LoadDropdownlist(ddlMeeting, dtMeeting, "MeetingNo", "MeetingId", true);

            if (showEmpty && _intCommitteeId > 0 && dtMeeting.Rows.Count == 0)
                MsgDisplay(NoMeetingMessage);
        }

        private const string NoMeetingMessage = "This committee has no meeting with its agenda still to finalize.";
        #endregion

        #region SetFinalizeConfirm
        // Step AF1 (R5): the Finalize confirm, built on the server from the counts of the rows the server acts on:
        // approved = the meeting's Agenda rows (AgendaMgr.CheckAgendaByMeetingId, as btnFinalize_Click reads them)
        // with ControllerApprovedStatus 'Approved' (the rows spr_AgendaFinalizeByMeetingId copies to the minutes);
        // to be rejected = the list btnFinalize_Click rejects, each with a mail (ViewState dtAgenda, from
        // spr_CheckAgendaApprovedByMeetingId). Fixed text, the committee name, the meeting number and the counts,
        // through JavaScriptStringEncode. The markup's text when the committee or the meeting is "- Select -".
        private void SetFinalizeConfirm()
        {
            if (ddlCommittee.SelectedValue == "0" || string.IsNullOrEmpty(ddlMeeting.SelectedValue) || ddlMeeting.SelectedValue == "0")
            {
                btnFinalize.OnClientClick = ConfirmScript(DefaultConfirmText);
                return;
            }

            int MeetingId = int.Parse(ddlMeeting.SelectedValue);
            DataTable dtAll = AgendaMgr.CheckAgendaByMeetingId(MeetingId);
            DataTable dtToReject = (DataTable)ViewState["dtAgenda"];

            int approved = 0;
            System.Text.StringBuilder approvedIds = new System.Text.StringBuilder();
            foreach (DataRow row in dtAll.Rows)
            {
                if (row["ControllerApprovedStatus"] != DBNull.Value
                    && string.Equals(row["ControllerApprovedStatus"].ToString().Trim(), "Approved", StringComparison.OrdinalIgnoreCase))
                {
                    approved += 1;
                    approvedIds.Append(approvedIds.Length == 0 ? "" : ",").Append(Convert.ToInt32(row["AgendaId"]));
                }
            }
            int toReject = dtToReject == null ? 0 : dtToReject.Rows.Count;

            // Step SX7 (A7, A6): the approved items the confirm counts, by id; btnFinalize_Click passes them and the
            // list to be rejected to spr_AgendaFinalizeByMeetingId, which compares both with the items it reads under its locks
            ViewState[ConfirmApprovedIdsKey] = approvedIds.ToString();

            string text = "Finalize the agenda of " + ddlCommittee.SelectedItem.Text + ", Meeting No " + ddlMeeting.SelectedItem.Text + "?";

            if (dtAll.Rows.Count == 0)
                text += " This meeting has no agenda items, so it will have no minutes.";
            else
            {
                if (approved > 0)
                    text += " Approved items that go to the minutes: " + approved + ".";
                else
                    text += " No item is approved, so no item goes to the minutes.";

                if (toReject > 0)
                    text += " Items not yet approved that will be rejected, with a mail for each: " + toReject + ".";
                else
                    text += " No item will be rejected.";
            }

            btnFinalize.OnClientClick = ConfirmScript(text);
        }

        // Step SX7 (A7, A6): the ids of the approved items the confirm counted (ViewState; "" when none)
        private const string ConfirmApprovedIdsKey = "ConfirmApprovedIds";

        // Step SX7: nothing is written by a refused Finalize (spr_AgendaFinalizeByMeetingId, step 71)
        private const string NothingDoneText = "Nothing was rejected and the agenda was not finalized. ";
        private const string DeadlockMessage = NothingDoneText + "Press Finalize again.";

        // Step SX7 (owner test 4, a second Finalize in another tab): the agenda is no longer Open (the page's own check
        // in PageValidation, or the procedure's Reason 3), or the meeting is gone (no meeting row in the page's check, or
        // the procedure's Reason 4). These two have their own first words (owner 2026-12-12); every other refusal keeps
        // NothingDoneText
        private const string AlreadyFinalizedMessage = "Nothing was rejected or changed: this agenda was already finalized.";
        private const string MeetingGoneMessage = "Nothing was rejected or changed: this meeting no longer exists.";

        // Step SX7: after that refusal the meeting is not left selected with its old pending list: the meetings of the
        // committee are read again (the finalized one is no longer among them), Meeting No is "- Select -", the pending
        // list is hidden and the confirm is the markup's; then the message
        private void ShowAlreadyFinalized(bool meetingGone)
        {
            ReloadAfterFinalize();
            MsgDisplay(meetingGone ? MeetingGoneMessage : AlreadyFinalizedMessage);
            ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
        }

        // Step SX7: the ids of a list's rows, with commas ("" for no rows), as spr_AgendaFinalizeByMeetingId takes them
        private static string IdList(DataTable Items)
        {
            System.Text.StringBuilder ids = new System.Text.StringBuilder();
            foreach (DataRow row in Items.Rows)
                ids.Append(ids.Length == 0 ? "" : ",").Append(Convert.ToInt32(row["AgendaId"]));
            return ids.ToString();
        }

        private static DataRow RowOf(DataTable Items, int AgendaId)
        {
            if (Items != null)
                foreach (DataRow row in Items.Rows)
                    if (Convert.ToInt32(row["AgendaId"]) == AgendaId)
                        return row;
            return null;
        }

        // Step SX7: the list and the confirm as they are now (after a refused Finalize)
        private void ShowListAgain()
        {
            LoadAgenda();
            BindGridView();
            SetFinalizeConfirm();
        }

        // The text of the markup's confirm (OnClientClick of btnFinalize)
        private const string DefaultConfirmText = "Do you want to Finalize this Meeting Agenda?";

        private static string ConfirmScript(string text)
        {
            return "return confirm('" + HttpUtility.JavaScriptStringEncode(text) + "');";
        }

        // Step AF1 (R4): after a successful Finalize the meeting is no longer Open: the list of the committee is read
        // again, Meeting No is "- Select -", the pending list is hidden and the confirm is the markup's; the message stays
        private void ReloadAfterFinalize()
        {
            LoadMeetings(false);
            LoadAgenda();
            BindGridView();
            SetFinalizeConfirm();
        }
        #endregion

        #region LoadAgenda
        private void LoadAgenda()
        {
            // Step SX5 (C1): a meeting value that is not a whole number is read as no meeting chosen (0)
            int MeetingId;
            if (!Common.TryParseId(ddlMeeting.SelectedValue, out MeetingId))
                MeetingId = 0;

            int UserId = int.Parse(Session["UserId"].ToString());

            DataTable dtAgenda = new DataTable();
            dtAgenda = AgendaMgr.CheckAgendaApprovedByMeetingId(MeetingId);

            ViewState["dtAgenda"] = dtAgenda;

        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            DataTable dtAgenda = new DataTable();
            dtAgenda = (DataTable)ViewState["dtAgenda"];

            if (dtAgenda.Rows.Count <= 0)
            {
                pnlPendingAgenda.Visible = false;
            }
            else
            {
                pnlPendingAgenda.Visible = true;
                grvAgenda.DataSource = dtAgenda;
                grvAgenda.DataBind();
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

        #region btnFinalize_Click
        // Step SX7 (A7, database step 71): ALL OR NOTHING, one call. spr_AgendaFinalizeByMeetingId gets the items this
        // page showed (the list to be rejected and the approved items of the confirm, by id), compares them under its
        // locks with the items of the meeting, rejects the pending items and finalises in one transaction, or refuses
        // and writes nothing (Reason 41 when the items changed). The rejection mails go out only after that, for the
        // items the procedure says it rejected; a mail that cannot be sent undoes nothing and is named in the message.
        protected void btnFinalize_Click(object sender, EventArgs e)
        {
            if (PageValidation())
            {
                try
                {
                    int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());

                    DataTable dtShown = ViewState["dtAgenda"] as DataTable;
                    string approvedShown = ViewState[ConfirmApprovedIdsKey] as string;
                    if (dtShown == null || approvedShown == null)
                    {
                        ShowListAgain();
                        MsgDisplay(MeetingChangeReason.AgendaItemsChangedMessage);
                        return;
                    }

                    // The items as they are just before the call: the "before" rows of the mails' comment row (step ML2b)
                    DataTable dtBefore = AgendaMgr.CheckAgendaApprovedByMeetingId(MeetingId);

                    string rejectedIds;
                    MeetingChangeResult result;
                    try
                    {
                        result = AgendaMgr.AgendaFinalizeByMeetingId(MeetingId, Common.SessionUserId(), IdList(dtShown), approvedShown, out rejectedIds);
                    }
                    catch (System.Data.SqlClient.SqlException sqlEx)
                    {
                        // Chosen as the deadlock victim: the transaction was rolled back, nothing is written
                        if (sqlEx.Number != 1205)
                            throw;
                        ShowListAgain();
                        MsgDisplay(DeadlockMessage);
                        return;
                    }

                    if (result.Result != 1
                        && (result.Reason == MeetingChangeReason.WrongState || result.Reason == MeetingChangeReason.NotFound))
                    {
                        // finalized (or deleted) between the page's check and the procedure's lock
                        ShowAlreadyFinalized(result.Reason == MeetingChangeReason.NotFound);
                        return;
                    }

                    if (result.Result != 1)
                    {
                        ShowListAgain();
                        MsgDisplay(result.Reason == MeetingChangeReason.AgendaItemsChanged
                            ? result.RefusalMessage()
                            : NothingDoneText + result.RefusalMessage());
                        return;
                    }

                    // Finalized and committed. The mails of the rejected items, one by one
                    int rejected = 0;
                    string mailsFailed = string.Empty;
                    foreach (string id in rejectedIds.Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
                    {
                        int AgendaId = int.Parse(id);
                        rejected += 1;

                        DataRow listRow = RowOf(dtBefore, AgendaId) ?? RowOf(dtShown, AgendaId);
                        string mailResult = GenerateMail("rejected by Controller on agenda finalized", "ACR", AgendaId, listRow, RowOf(dtBefore, AgendaId));
                        if (mailResult != "Success")
                            mailsFailed += (mailsFailed == string.Empty ? "" : ", ")
                                // each agenda number stays on one line (no break inside "C08-00003-002")
                                + "<span style=\"white-space: nowrap;\">"
                                + (listRow != null ? HttpUtility.HtmlEncode(listRow["AgendaNo"].ToString()) : "item " + AgendaId)
                                + "</span>";
                    }

                    string sMsg;
                    if (rejected == 0)
                        sMsg = AgendaMgr.CheckAgendaByMeetingId(MeetingId).Rows.Count == 0 ? "Agenda Finalized (no agenda items)." : "Agenda Finalized";
                    else
                        sMsg = "Agenda Finalized. " + (rejected == 1 ? "1 item not yet approved was rejected." : rejected + " items not yet approved were rejected.");

                    if (mailsFailed != string.Empty)
                        MsgDisplay(sMsg + " The agenda and the rejections are saved. The rejection mail could not be sent for: " + mailsFailed
                            + ". Tell the people concerned, or ask your BMMS Admin to check SMTP Configuration.", MessageKind.Warning);
                    else
                        MsgDisplay(sMsg, MessageKind.Success);

                    ReloadAfterFinalize();      // step AF1 (R4)
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnFinalize_Click", ex);
                }
            }

        }
        #endregion

        #region GenerateMail
        // Step ML2b: the item is read again after the rejection for the details (Meeting Date dd-MMM-yyyy, Subject No
        // only when it has a value) and the Controller's comment row (AgendaMail.DecisionCommentRow, with Before,
        // the item read before the save). If that read fails, the mail still goes out from the page's list row,
        // without the comment row, and the error is logged; the rejection is saved either way.
        // Step SX7: called after the finalize is committed; listRow is the item's row of the list (it may be null:
        // then a failed read after the save means no mail, and the page names the item).
        private string GenerateMail(string AgendaStatus, string MailCode, int AgendaId, DataRow listRow, DataRow Before)
        {
            try
            {
                string ToMailId = string.Empty;
                string Bcc = string.Empty;
                int UserId = int.Parse(Session["UserId"].ToString());

                UserBAL userBal = UserMgr.GetUserByUserId(UserId);
                ToMailId = userBal.EmailId.ToString();

                Bcc = AlertMgr.GetAlertMailId(MailCode, UserId, AgendaId);

                // Step ML2c: the item as saved now, or null (logged as before; the mail then goes without the comment row)
                DataRow itemAfter = AgendaMail.ReadItemAfterSave(AgendaId, className, "the rejection");
                if (itemAfter == null && listRow == null)
                    return "Error";

                string AgendaNo = (itemAfter ?? listRow)["AgendaNo"].ToString();

                string Subject = "Agenda (" + AgendaNo + ") has been " + AgendaStatus.ToString();
                string BodyText = string.Empty;
                BodyText += "<table>";
                if (itemAfter != null)
                {
                    BodyText += AgendaMail.DetailRows(itemAfter);
                    BodyText += AgendaMail.DecisionCommentRow("controller", Before, itemAfter);
                }
                else
                    BodyText += AgendaMail.DetailRows(listRow["AgendaNo"].ToString(),
                        listRow.Table.Columns.Contains("SubjectNo") ? listRow["SubjectNo"].ToString() : string.Empty,
                        listRow["CommitteeName"].ToString(), listRow["MeetingNo"].ToString(), listRow["MeetingDate"],
                        listRow["DepartmentName"].ToString(), listRow["SubjectTypeName"].ToString(), listRow["ShortText"].ToString());
                BodyText += "</table>";

                return Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, Bcc);
            }
            catch (Exception ex)
            {
                // The rejection is already saved: log, and let the page say the mail was not sent
                Utilities.WriteErrorLog(className, "GenerateMail", ex.ToString());
                return "Error";
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            bool result = true;

            if (ddlCommittee.Text == "0")
            {
                MsgDisplay("Nothing was finalized. Choose a Committee Name.");   // step SX10 (G1)
                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                result = false;
            }
            else if (ddlMeeting.Text == "0")
            {
                MsgDisplay("Nothing was finalized. Choose a Meeting No.");   // step SX10 (W5, D2)
                ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                result = false;
            }
            else
            {
                int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());

                // Step SX3 (A8, owner decision): the meeting's agenda is Open or NULL, as spr_AgendaFinalizeByMeetingId
                // reads it (before SX3: spr_CheckAgendaFinalizeByMeetingId, 'Open' only, refused NULL)
                DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);

                if (dtMeeting.Rows.Count <= 0 || !MeetingMgr.IsAgendaOpen(dtMeeting.Rows[0]))
                {
                    ShowAlreadyFinalized(dtMeeting.Rows.Count <= 0);   // step SX7: the text, and the lists are read again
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
            Response.Redirect("~/DashBoard/DashBoard.aspx");
        }
        #endregion

        #region grvAgenda_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvAgenda_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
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
                Utilities.GoToErrPage(className, "grvAgenda_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtAgenda"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtAgenda"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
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

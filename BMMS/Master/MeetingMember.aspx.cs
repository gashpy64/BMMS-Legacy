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
    public partial class MeetingMember : System.Web.UI.Page
    {
        private string className = "MeetingMember";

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
                LoadDDLlist();
                LoadStatus();
                pnlEditMeetingMember.Visible = false;
                LoadCommittee();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnAdd.Attributes.Add("onclick", "return MeetingMemberValidation()");
            btnSave.Attributes.Add("onclick", "return MeetingMemberEditValidation()");
            ddlMemberName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlMemberName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
         
        }
        #endregion

        #region LoadDDLlist
        private void LoadDDLlist()
        {
            try
            {
                LoadMemberTypes(0);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadDDLlist", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region LoadMemberTypes
        // Active meeting types in display order; on an edit also the row's current type,
        // marked when it is inactive or a committee type (BMMS-Fix-MemberTypes-Step21.sql)
        private void LoadMemberTypes(int CurrentMemberTypeId)
        {
            DataTable dtMemberType = MemberTypeMgr.GetMemberTypeForTagging(MemberTypeMgr.MeetingScope, CurrentMemberTypeId);

            Common.LoadDropdownlist(ddlMemberType, dtMemberType, "DisplayName", "MemberTypeId", true);
        }
        #endregion

        #region ddlMeeting_SelectedIndexChanged
        protected void ddlMeeting_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                // Step SX5 (C1): a meeting value that is not a whole number is read as no meeting chosen (0)
                int _intMeetingId;
                if (!Common.TryParseId(ddlMeeting.SelectedValue, out _intMeetingId))
                    _intMeetingId = 0;
                DataTable dtMeetingMember = new DataTable();
                dtMeetingMember = MeetingMemberMgr.GetMeetingMemberByMeetingId(_intMeetingId);

                ViewState["DataTable"] = dtMeetingMember;

                // Read only once the minutes are finalized (BMMS-Fix-MeetingLocks.sql)
                bool locked = _intMeetingId > 0 && MeetingMgr.IsMinutesFinalized(_intMeetingId);
                ViewState["MeetingLocked"] = locked;
                btnAdd.Enabled = !locked;
                btnAdd.ToolTip = locked ? MeetingChangeReason.MinutesFinalizedMessage : "Add";
                if (locked)
                    MsgDisplay(MeetingChangeReason.MinutesFinalizedMessage);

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

        #region ddlMemberName_SelectedIndexChanged
        protected void ddlMemberName_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                // Step SX5 (C1): a member value that is not a whole number is read as no member chosen (0)
                int MemberId;
                if (!Common.TryParseId(ddlMemberName.SelectedValue, out MemberId))
                    MemberId = 0;
                hdnMemberId.Value = MemberId.ToString();
                ltrlMemberDetails.Text = Common.LoadMemberDetails(MemberId);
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

        #region LoadStatus
        private void LoadStatus()
        {
            try
            {
                DataTable dtStatus = new DataTable();
                dtStatus = SysCodeMgr.GetSysCodeSetting("Status");

                Common.LoadDropdownlist(ddlStatus, dtStatus, "DisplayName", "SubCode", false);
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

        #region LoadUnTagMember
        private void LoadUnTagMember()
        {

            try
            {
                // Step SX5 (C1): a value that is not a whole number is read as nothing chosen (0)
                int CommitteeId, MeetingId;
                if (!Common.TryParseId(ddlCommittee.SelectedValue, out CommitteeId))
                    CommitteeId = 0;
                if (!Common.TryParseId(ddlMeeting.SelectedValue, out MeetingId))
                    MeetingId = 0;

                DataTable dtUnTagMember = new DataTable();
                dtUnTagMember = MemberMgr.GetUnTagMemberByMeetingId(CommitteeId, MeetingId);

                ViewState["dtUnTagMember"] = dtUnTagMember;
                Common.LoadDropdownlist(ddlMemberName, dtUnTagMember, "MemberName", "MemberId", true);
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

        #region BindGridView
        private void BindGridView()
        {
            grvMeetingMember.DataSource = (DataTable)ViewState["DataTable"];
            grvMeetingMember.DataBind();
        }
        #endregion

        #region grvMeetingMember_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvMeetingMember_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.MeetingMemberRemoveText((DataRowView)e.Row.DataItem));

                    // Visual only: the procedures refuse these anyway
                    if (MeetingLocked())
                    {
                        Button btnEdit = (Button)e.Row.FindControl("btnEdit");
                        btnEdit.Enabled = false;
                        btnEdit.ToolTip = MeetingChangeReason.MinutesFinalizedMessage;

                        Button btnDelete = (Button)e.Row.FindControl("btnDelete");
                        btnDelete.Enabled = false;
                        btnDelete.ToolTip = MeetingChangeReason.MinutesFinalizedMessage;
                    }
                    else
                    {
                        // Step MD1: a meeting member whose attendance is recorded shows Delete greyed out with the reason
                        // (spr_GetMeetingMemberByMeetingId, step 68); CanDelete is also 0 when the minutes are finalized
                        // or confirmed, which keeps its own text. Visual only: the delete procedure still refuses (Reason 1 or 2)
                        DataRowView drv = (DataRowView)e.Row.DataItem;
                        if (GridDelete.InUse(drv))
                        {
                            string attendance = GridDelete.Count(drv, "AttendanceUseCount");
                            GridDelete.Disable((Button)e.Row.FindControl("btnDelete"), attendance != "0"
                                ? GridDelete.Reason(drv, "AttendanceUseCount", "attendance")
                                : MeetingChangeReason.MinutesFinalizedMessage);
                        }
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
                Utilities.GoToErrPage(className, "grvMeetingMember_RowDataBound", ex);
            }
        }
        #endregion

        #region MeetingLocked
        // Set when a meeting is chosen: minutes finalized ('F') or confirmed ('C')
        private bool MeetingLocked()
        {
            return ViewState["MeetingLocked"] != null && (bool)ViewState["MeetingLocked"];
        }
        #endregion

        #region ActingUserId
        // The logged-in user, from the server-side session only
        private int ActingUserId()
        {
            int userId;
            return (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out userId)) ? userId : 0;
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
            if (ddlMeeting.Text != "0" && MeetingMgr.IsMinutesFinalized(Convert.ToInt32(ddlMeeting.SelectedValue)))
            {
                MsgDisplay(MeetingChangeReason.MinutesFinalizedMessage);
            }
            else if (ddlMeeting.Text != "0")
            {
                ddlMemberName.Visible = true;
                LoadUnTagMember();

                if (ddlMemberName.Items.Count > 1)
                {

                    ClearText();
                    pnlViewMeetingMember.Visible = false;
                    pnlEditMeetingMember.Visible = true;

                    txtCommitteeName.Text = ddlCommittee.SelectedItem.ToString();
                    hdnCommitteeId.Value = ddlCommittee.SelectedValue;

                    txtMeetingNo.Text = ddlMeeting.SelectedItem.ToString();
                    hdnMeetingId.Value = ddlMeeting.SelectedValue;
                    hdnMeetingMemberId.Value = "0";

                    ddlMemberName.Text = "0";
                    LoadMemberTypes(0);
                    ddlMemberType.Text = "0";
                    txtMemberName.Visible = false;
                    hdnMemberId.Value = "0";
                    ddlStatus.Enabled = false;
                    ScriptManager.GetCurrent(this).SetFocus(ddlMemberName.ClientID);
                    btnSave.Text = "Save";
                }
                else
                {
                    MsgDisplay("No UnTagged Members Available for this Meeting");
                }
            }
            else
            {
                MsgDisplay("Choose a Meeting No.");   // step SX10 (W5, D2)
            }
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Step RA2: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("controller");
            if (PageValidation())
            {
                // Step SX5 (C1): the posted ids and choices read as whole numbers before the save; a bad one saves nothing
                if (!Common.TryParseId(hdnMeetingMemberId.Value, out int postedMeetingMemberId)
                    || !Common.TryParseId(hdnMeetingId.Value, out int postedMeetingId)
                    || !Common.TryParseId(hdnMemberId.Value, out int postedMemberId)
                    || !Common.TryParseId(ddlMemberType.SelectedValue, out int postedMemberTypeId)
                    || !Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                MeetingMemberMgr myMeetingMemberMgr = new MeetingMemberMgr();
                MeetingMemberBAL myMeetingMember = new MeetingMemberBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text

                try
                {
                    if (btnSave.Text == "Save")
                        myMeetingMember.Code = "Save";
                    if (btnSave.Text == "Update")
                        myMeetingMember.Code = "Update";

                    myMeetingMember.MeetingMemberId = postedMeetingMemberId;
                    myMeetingMember.MeetingId = postedMeetingId;
                    myMeetingMember.MemberId = postedMemberId;
                    myMeetingMember.MemberTypeId = postedMemberTypeId;
                    myMeetingMember.StatusId = postedStatusId;
                    myMeetingMember.CreatedOn = System.DateTime.Now;
                    myMeetingMember.CreatedBy = ActingUserId();
                    myMeetingMember.UpdatedOn = System.DateTime.Now;
                    myMeetingMember.UpdatedBy = ActingUserId();

                    // Refused once the minutes are finalized (BMMS-Fix-MeetingLocks.sql)
                    MeetingChangeResult result = myMeetingMemberMgr.AddEditMeetingMember(myMeetingMember);

                    if (result.Result == 1)
                    {
                        saved = true;
                        // Step SX10 (G8): the member chosen in the list (Add) or shown in the box (Edit)
                        sMsg = SaveText.Saved("Meeting member", ddlMemberName.Visible && ddlMemberName.SelectedItem != null
                                                    ? ddlMemberName.SelectedItem.Text : txtMemberName.Text, btnSave.Text == "Save");
                    }
                    else
                    {
                        sMsg = result.RefusalMessage();
                        keepOpen = result.Reason != MeetingChangeReason.NotFound;
                    }
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myMeetingMemberMgr = null;
                    myMeetingMember = null;
                }

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                {
                    MsgDisplay(sMsg, MessageKind.Error);   // step SX10 (G8): nothing saved = red
                    return;
                }

                ltrlMemberDetails.Text = string.Empty;
                pnlViewMeetingMember.Visible = true;
                pnlEditMeetingMember.Visible = false;
                ddlMeeting_SelectedIndexChanged(this,e);

                // After the list refresh, which hides the message
                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8)
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {




            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            ltrlMemberDetails.Text = string.Empty;
            pnlViewMeetingMember.Visible = true;
            pnlEditMeetingMember.Visible = false;
            
        }
        #endregion

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                MsgHide();
                // Step SX5 (C1): a committee value that is not a whole number is read as no committee chosen (0)
                int _intCommitteeId;
                if (!Common.TryParseId(ddlCommittee.SelectedValue, out _intCommitteeId))
                    _intCommitteeId = 0;
                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingByCommitteeId(_intCommitteeId);

                ViewState["dtMeeting"] = dtMeeting;

                Common.LoadDropdownlist(ddlMeeting, dtMeeting, "MeetingNo", "MeetingId", true);

                ddlMeeting_SelectedIndexChanged(this, e);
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

        #region grvMeetingMember_RowCommand
        protected void grvMeetingMember_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            // Step RA2: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("controller");
            try
            {
                if (e.CommandName == "EditRec")
                {
                    int MeetingMemberId = Convert.ToInt32(e.CommandArgument);

                    if (MeetingMgr.IsMinutesFinalized(Convert.ToInt32(ddlMeeting.SelectedValue)))
                    {
                        MsgDisplay(MeetingChangeReason.MinutesFinalizedMessage);
                        return;
                    }

                    pnlViewMeetingMember.Visible = false;
                    pnlEditMeetingMember.Visible = true;

                    DataTable dtMeetingMember = new DataTable();
                    dtMeetingMember = MeetingMemberMgr.GetMeetingMemberByMeetingMemberId(MeetingMemberId);


                    txtCommitteeName.Text = ddlCommittee.SelectedItem.Text.ToString();
                    hdnCommitteeId.Value = ddlCommittee.SelectedValue.ToString();

                    hdnMeetingMemberId.Value = dtMeetingMember.Rows[0]["MeetingMemberId"].ToString();
                    hdnMeetingId.Value = dtMeetingMember.Rows[0]["MeetingId"].ToString();
                    txtMeetingNo.Text = dtMeetingMember.Rows[0]["MeetingNo"].ToString();
                    
                    ddlMemberName.Visible = false;
                    txtMemberName.Visible = true;
                    txtMemberName.Text = dtMeetingMember.Rows[0]["MemberName"].ToString();
                    hdnMemberId.Value = dtMeetingMember.Rows[0]["MemberId"].ToString();
                    LoadMemberTypes(Convert.ToInt32(dtMeetingMember.Rows[0]["MemberTypeId"]));
                    ddlMemberType.Text = dtMeetingMember.Rows[0]["MemberTypeId"].ToString();

                    ddlStatus.Enabled = true;
                    ddlStatus.Text = dtMeetingMember.Rows[0]["StatusId"].ToString();

                    ScriptManager.GetCurrent(this).SetFocus(ddlMemberName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int MeetingMemberId = Convert.ToInt32(e.CommandArgument);
                    
                    // Refused once the minutes are finalized or the member's attendance is recorded
                    // (BMMS-Fix-MeetingLocks.sql). Only a foreign-key refusal (547) is "in use";
                    // any other error goes to the outer catch and the error page.
                    try
                    {
                        MeetingChangeResult result = MeetingMemberMgr.DeleteMeetingMemberByMeetingMemberId(MeetingMemberId, ActingUserId());   // step SP3b2

                        if (result.Result == 1)
                            MsgDisplay(GridDelete.DeletedMessage("Meeting member", GridDelete.RowLabelText(e.CommandSource, "lblMemberName")), MessageKind.Success);   // step SX10 (G6): names the item
                        else
                            MsgDisplay(result.RefusalMessage(true));   // step SP3b2: Reason 38 says "Nothing was deleted"
                    }
                    catch (System.Data.SqlClient.SqlException ex) when (ex.Number == 547)
                    {
                        MsgDisplay(Common.GetAppSetting("delete_reference"));
                    }

                    // Step SX5 (C1): a meeting value that is not a whole number is read as no meeting chosen (0)
                    int _intMeetingId;
                    if (!Common.TryParseId(ddlMeeting.SelectedValue, out _intMeetingId))
                        _intMeetingId = 0;
                    DataTable dtMeetingMember = new DataTable();
                    dtMeetingMember = MeetingMemberMgr.GetMeetingMemberByMeetingId(_intMeetingId);

                    ViewState["DataTable"] = dtMeetingMember;
                    BindGridView();
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvBranchDetails_RowCommand", ex);
            }
        }
        #endregion

        #region ClearText
        private void ClearText()
        {
            txtMeetingNo.Text = string.Empty;
            ddlMemberName.Text = "0";
            ddlStatus.Text = "1";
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

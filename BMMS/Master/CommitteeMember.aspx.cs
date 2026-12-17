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
    public partial class CommitteeMember : System.Web.UI.Page
    {
        private string className = "CommitteeMember";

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
                LoadDDLlist();
                LoadCommittee();
            }
        } 
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return CommitteeMemberValidation()");
            ddlMemberName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtAppointmentDate.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtAppointmentDate.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtApplicableFee.ClientID + "');GoToNxtTxtBox(event,'" + imgAppointmentDate.ClientID + "')");
            txtApplicableFee.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtApplicableFee.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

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
        // Active committee types in display order; on an edit also the row's current type,
        // marked when it is inactive or a meeting type (BMMS-Fix-MemberTypes-Step21.sql)
        private void LoadMemberTypes(int CurrentMemberTypeId)
        {
            DataTable dtMemberType = MemberTypeMgr.GetMemberTypeForTagging(MemberTypeMgr.CommitteeScope, CurrentMemberTypeId);

            Common.LoadDropdownlist(ddlMemberType, dtMemberType, "DisplayName", "MemberTypeId", true);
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

                DataTable dtCommitteeMember = new DataTable();
                // Step MD1: the list of all members of the committee with the use count and CanDelete (step 68)
                dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberForUnTag(_intCommitteeId);

                ViewState["DataTable"] = dtCommitteeMember;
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

        #region LoadCommittee
        private void LoadCommittee()
        {
            pnlViewCommitteeMember.Visible = true;
            pnlEditCommitteeMember.Visible = false;

            try
            {
                DataTable dtCommittee = new DataTable();
                dtCommittee = CommitteeMgr.GetCommitteeList(1);

                ViewState["dtCommittee"] = dtCommittee;
                Common.LoadDropdownlist(ddlCommittee, dtCommittee, "CommitteeName", "CommitteeId", true);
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

        #region LoadMember
        private void LoadUnTagMemberByCommitteeId()
        {

            try
            {
                // Step SX5 (C1): a committee value that is not a whole number is read as no committee chosen (0)
                int CommitteeId;
                if (!Common.TryParseId(ddlCommittee.Text, out CommitteeId))
                    CommitteeId = 0;
                DataTable dtMember = new DataTable();
                dtMember = MemberMgr.GetUnTagMemberByCommitteeId(CommitteeId);

                Common.LoadDropdownlist(ddlMemberName, dtMember, "MemberName", "MemberId", true);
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
            grvCommitteeMember.DataSource = (DataTable)ViewState["DataTable"];
            grvCommitteeMember.DataBind();
        }
        #endregion

        #region grvCommitteeMember_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvCommitteeMember_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a committee member with attendance for the committee shows Delete greyed out with the reason
                    // (spr_GetCommitteeMemberForUnTag, step 68); visual only, the delete procedure still refuses (Reason 21)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.CommitteeMemberRemoveText(drv));
                    if (GridDelete.InUse(drv))
                        GridDelete.Disable((Button)e.Row.FindControl("btnDelete"),
                            GridDelete.Reason(drv, "AttendanceUseCount", "attendance"));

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
                Utilities.GoToErrPage(className, "grvCommitteeMember_RowDataBound", ex);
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
            if (ddlCommittee.Text != "0")
            {
                ddlMemberName.Visible = true;
                txtMemberName.Visible = false;
                LoadUnTagMemberByCommitteeId();

                if (ddlMemberName.Items.Count > 1)
                {
                    ClearText();
                    pnlViewCommitteeMember.Visible = false;
                    pnlEditCommitteeMember.Visible = true;

                    txtCommitteeName.Text = ddlCommittee.SelectedItem.ToString();
                    hdnCommitteeId.Value = ddlCommittee.SelectedValue;
                    hdnCommitteeMemberId.Value = "0";

                    ddlMemberName.Text = "0";
                    LoadMemberTypes(0);
                    ddlMemberType.Text = "0";
                    rdoIsFeeApplicable.Text = "0";
                    txtApplicableFee.Enabled = false;
                    ScriptManager.GetCurrent(this).SetFocus(ddlMemberName.ClientID);
                    txtCessationDate.Enabled = false;
                    pnlCessationDate.Enabled = false;
                    btnSave.Text = "Save";
                }
                else
                {
                    MsgDisplay("No UnTagged Members Available for this Committee");
                }
            }
            else
            {
                MsgDisplay("Choose a Committee Name, then press Add.");   // step SX10 (G1)
            }
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request); RA2: Controller only
            BMMS.Security.PageAccessModule.RequireRole("controller");

            if (PageValidation())
            {
                // Step SX5 (C1): the posted ids and choices read as whole numbers before the save; a bad one saves nothing
                if (!Common.TryParseId(hdnCommitteeMemberId.Value, out int postedCommitteeMemberId)
                    || !Common.TryParseId(hdnCommitteeId.Value, out int postedCommitteeId)
                    || !Common.TryParseId(hdnMemberId.Value, out int postedMemberId)
                    || !Common.TryParseId(ddlMemberType.SelectedValue, out int postedMemberTypeId)
                    || !Common.TryParseId(rdoIsFeeApplicable.SelectedValue, out int postedIsFeeApplicable))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                CommitteeMemberMgr myCommitteeMemberMgr = new CommitteeMemberMgr();
                CommitteeMemberBAL myCommitteeMember = new CommitteeMemberBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text

                try
                {
                    if (btnSave.Text == "Save")
                        myCommitteeMember.Code = "Save";
                    if (btnSave.Text == "Update")
                        myCommitteeMember.Code = "Update";

                    myCommitteeMember.CommitteeMemberId = postedCommitteeMemberId;
                    myCommitteeMember.CommitteeId = postedCommitteeId;
                    myCommitteeMember.MemberId = postedMemberId;
                    myCommitteeMember.MemberTypeId = postedMemberTypeId;
                    myCommitteeMember.AppointmentDate = Convert.ToDateTime(txtAppointmentDate.Text.Trim());
                    if (txtCessationDate.Text.Trim() != string.Empty)
                        myCommitteeMember.CessationDate = Convert.ToDateTime(txtCessationDate.Text.Trim()).ToString("dd-MMM-yyyy");
                    else
                        myCommitteeMember.CessationDate = "";
                    myCommitteeMember.IsFeeApplicable = postedIsFeeApplicable;
                    if (rdoIsFeeApplicable.SelectedValue == "0" || txtApplicableFee.Text.Trim() == string.Empty)
                        myCommitteeMember.ApplicableFee = 0;
                    else
                        myCommitteeMember.ApplicableFee = Convert.ToDecimal(txtApplicableFee.Text.Trim());
                    myCommitteeMember.CreatedOn = System.DateTime.Now;
                    myCommitteeMember.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    myCommitteeMember.UpdatedOn = System.DateTime.Now;
                    myCommitteeMember.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Refused when the type is not an active committee type (BMMS-Fix-MemberTypes-Step21.sql)
                    MeetingChangeResult result = myCommitteeMemberMgr.AddEditCommitteeMember(myCommitteeMember);

                    if (result.Result == 1)
                    {
                        saved = true;
                        // Step SX10 (G8): the member chosen in the list (Add) or shown in the box (Edit)
                        sMsg = SaveText.Saved("Committee member", ddlMemberName.Visible && ddlMemberName.SelectedItem != null
                                                    ? ddlMemberName.SelectedItem.Text : txtMemberName.Text, btnSave.Text == "Save");
                    }
                    else
                    {
                        sMsg = result.RefusalMessage(false);   // step SP3b3: also Reason 8 or 38 (the session user)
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
                    myCommitteeMemberMgr = null;
                    myCommitteeMember = null;
                }

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                {
                    MsgDisplay(sMsg, MessageKind.Error);   // step SX10 (G8): nothing saved = red
                    return;
                }

                ltrlMemberDetails.Text = string.Empty;
                pnlViewCommitteeMember.Visible = true;
                pnlEditCommitteeMember.Visible = false;

                ddlCommittee_SelectedIndexChanged(this, e);

                // After the list refresh, which hides the message
                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8)
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            if (txtAppointmentDate.Text != string.Empty)
            {
                DateTime AppointmentDate = Convert.ToDateTime(txtAppointmentDate.Text.Trim());

                CommitteeBAL committeeBal = new CommitteeBAL();
                committeeBal = CommitteeMgr.GetCommitteeByCommitteeId(int.Parse(ddlCommittee.SelectedValue));

                DateTime CommitteeIncorporationDate = Convert.ToDateTime(committeeBal.IncorporationDate.ToString("dd-MMM-yyyy"));

                if (CommitteeIncorporationDate > AppointmentDate)
                {
                    // Step SX1 (M2): the rule is unchanged (the same date is accepted); the text now says so and names
                    // the date. A committee without an Incorporation Date (DateTime.MinValue) never reaches this
                    // line, but its text has no empty date (owner A2)
                    if (committeeBal.IncorporationDate == DateTime.MinValue)
                        MsgDisplay("Appointment Date must be on or after the committee's Incorporation Date. Choose a later date.");
                    else
                        MsgDisplay("Appointment Date must be on or after the committee's Incorporation Date ("
                                 + committeeBal.IncorporationDate.ToString("dd-MMM-yyyy")
                                 + "). Choose that date or a later one.");
                    ScriptManager.GetCurrent(this).SetFocus(txtCommitteeName.ClientID);
                    return false;
                }
            }

            // Step SX7 (F2): the sitting fee is whole rupees, checked on the server whatever the browser sent (the
            // box's filter lets a decimal point through). Only when the fee applies; otherwise the fee saved is 0.
            if (rdoIsFeeApplicable.SelectedValue == "1" && txtApplicableFee.Text.Trim() != string.Empty)
            {
                decimal fee;
                // Not a number, or below 0: its own text (before SX7 the page had none: a text that is not a number
                // went to the error page and a negative fee was saved). The whole-rupee text only for a number with paise.
                bool isNumber = decimal.TryParse(txtApplicableFee.Text.Trim(), out fee);
                if (!isNumber || fee < 0 || fee != Math.Truncate(fee))
                {
                    MsgDisplay(!isNumber || fee < 0 ? SittingFeeNotANumberMessage : SittingFeeWholeRupeesMessage);
                    ScriptManager.GetCurrent(this).SetFocus(txtApplicableFee.ClientID);
                    return false;
                }
            }

            return true;
        }

        // Step SX7 (F2)
        // Step SX10 (W6): the check returns before the save, so "Nothing was saved." is true
        private const string SittingFeeWholeRupeesMessage = "Nothing was saved. Applicable Fee must be a whole number of rupees.";
        private const string SittingFeeNotANumberMessage = "Nothing was saved. Applicable Fee must be a number, 0 or more.";
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            ltrlMemberDetails.Text = string.Empty;
            pnlViewCommitteeMember.Visible = true;
            pnlEditCommitteeMember.Visible = false;
            MsgHide();
        }
        #endregion

        #region grvCommitteeMember_RowCommand
        protected void grvCommitteeMember_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            // Step SP3a: checked again before the row command (Delete among them), outside any try (RequireRole ends the request); RA2: Controller only
            BMMS.Security.PageAccessModule.RequireRole("controller");

            try
            {
                if (e.CommandName == "EditRec")
                {
                    int CommitteeMemberId = Convert.ToInt32(e.CommandArgument);

                    pnlViewCommitteeMember.Visible = false;
                    pnlEditCommitteeMember.Visible = true;

                    DataTable dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberByCommitteeMemberId(CommitteeMemberId);

                    hdnCommitteeMemberId.Value = dtCommitteeMember.Rows[0]["CommitteeMemberId"].ToString();
                    hdnCommitteeId.Value = dtCommitteeMember.Rows[0]["CommitteeId"].ToString();
                    txtCommitteeName.Text = dtCommitteeMember.Rows[0]["CommitteeName"].ToString();
                    ddlMemberName.Visible = false;
                    txtMemberName.Visible = true;
                    txtMemberName.Text = dtCommitteeMember.Rows[0]["MemberName"].ToString();
                    hdnMemberId.Value = dtCommitteeMember.Rows[0]["MemberId"].ToString();
                    LoadMemberTypes(Convert.ToInt32(dtCommitteeMember.Rows[0]["MemberTypeId"]));
                    ddlMemberType.Text = dtCommitteeMember.Rows[0]["MemberTypeId"].ToString();
                    txtAppointmentDate.Text = Convert.ToDateTime(dtCommitteeMember.Rows[0]["AppointmentDate"].ToString()).ToString("dd-MMM-yyyy");
                    txtCessationDate.Enabled = true;
                    pnlCessationDate.Enabled = true;
                    txtCessationDate.Text = dtCommitteeMember.Rows[0]["CessationDate"].ToString();
                    rdoIsFeeApplicable.Text = dtCommitteeMember.Rows[0]["IsFeeApplicable"].ToString();
                    txtApplicableFee.Text = dtCommitteeMember.Rows[0]["ApplicableFee"].ToString();
                    // Step SX1 (M1): the box is open only when the fee applies, the rule of Add and of the Yes/No
                    // choice; before, it kept the state of an earlier Add (greyed) through ViewState
                    txtApplicableFee.Enabled = rdoIsFeeApplicable.SelectedValue == "1";

                    ScriptManager.GetCurrent(this).SetFocus(ddlMemberName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int CommitteeMemberId = Convert.ToInt32(e.CommandArgument);
                    string DeleteMsg;
                    MessageKind DeleteKind = MessageKind.Warning;

                    try
                    {
                        // Step SP3b3: the procedure checks the session user (Reason 8 or 38), then the references (21)
                        MeetingChangeResult Result = CommitteeMemberMgr.DeleteCommitteeMemberByCommitteeMemberId(CommitteeMemberId, Common.SessionUserId());

                        if (Result.Result == 1)
                        {
                            DeleteMsg = GridDelete.DeletedMessage("Committee member", GridDelete.RowLabelText(e.CommandSource, "lblMemberName"));   // step SX10 (G6): names the item
                            DeleteKind = MessageKind.Success;
                        }
                        else
                            DeleteMsg = Result.RefusalMessage(true);
                    }
                    // Step SX1 (M9): "in use" is Reason 21 above; only a foreign-key conflict (547) that the procedure's
                    // check did not foresee is still "in use" here. Every error is logged; no exception text is shown.
                    catch (System.Data.SqlClient.SqlException ex) when (ex.Number == 547)
                    {
                        Utilities.WriteErrorLog(className, "Delete", ex.ToString());
                        DeleteMsg = Common.GetAppSetting("delete_reference");
                    }
                    catch (Exception ex)
                    {
                        Utilities.WriteErrorLog(className, "Delete", ex.ToString());
                        DeleteMsg = GridDelete.FailedMessage("committee member");
                    }

                    // Step SP3b3: reload the grid first, then show the message, as the Save does: the reload
                    // (ddlCommittee_SelectedIndexChanged) hides the message area, so a message shown before it was never seen
                    ddlCommittee_SelectedIndexChanged(this, e);
                    MsgDisplay(DeleteMsg, DeleteKind);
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
            txtCommitteeName.Text = string.Empty;
            txtAppointmentDate.Text = string.Empty;
            txtCessationDate.Text = string.Empty;
            rdoIsFeeApplicable.Text = null;
            txtApplicableFee.Text = string.Empty;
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

        #region rdoIsFeeApplicable_SelectedIndexChanged
        protected void rdoIsFeeApplicable_SelectedIndexChanged(object sender, EventArgs e)
        {
            txtApplicableFee.Text = "0";
            if (rdoIsFeeApplicable.Text == "0")
                txtApplicableFee.Enabled = false;
            if (rdoIsFeeApplicable.Text == "1")
                txtApplicableFee.Enabled = true;

        }
        #endregion

    }
}

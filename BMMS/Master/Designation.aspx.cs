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
    public partial class Designation : System.Web.UI.Page
    {
        private string className = "Designation";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadDesignation();
                LoadStatus();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return DesignationValidation()");
            txtDesignationCode.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtDesignationName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtDesignationName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            ddlStatus.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
           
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

        #region LoadDesignation
        private void LoadDesignation()
        {
            pnlViewDesignation.Visible = true;
            pnlEditDesignation.Visible = false;

            try
            {
                DataTable dtDesignation = new DataTable();
                dtDesignation = DesignationMgr.GetDesignationList(-1);

                ViewState["dtDesignation"] = dtDesignation;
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
            grvDesignation.DataSource = (DataTable)ViewState["dtDesignation"];
            grvDesignation.DataBind();
        }
        #endregion

        #region grvDesignation_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvDesignation_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a designation in use shows Delete greyed out with the reason (spr_GetDesignation, step 68);
                    // visual only, spr_DeleteDesignationByDesignationId still refuses (Reason 21)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("designation", GridDelete.Text(drv, "DesignationName")));
                    if (GridDelete.InUse(drv))
                        GridDelete.Disable((Button)e.Row.FindControl("btnDelete"),
                            GridDelete.Reason(drv, "UserUseCount", "user", "MemberUseCount", "member"));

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
                Utilities.GoToErrPage(className, "grvDesignation_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtDesignation"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtDesignation"]);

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
            ClearText();
            hdnDesignationId.Value = "0";
            pnlViewDesignation.Visible = false;
            pnlEditDesignation.Visible = true;
            txtDesignationCode.Text = DesignationMgr.GetNextDesignationCode();
            ScriptManager.GetCurrent(this).SetFocus(txtDesignationName.ClientID);
            ddlStatus.Enabled = false;
            btnSave.Text = "Save";
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (PageValidation())
            {
                // Step SX5 (C1): the posted id and status read as whole numbers before the save; a bad one saves nothing
                if (!Common.TryParseId(hdnDesignationId.Value, out int postedId)
                    || !Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                DesignationMgr myDesignationMgr = new DesignationMgr();
                DesignationBAL myDesignation = new DesignationBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text

                try
                {
                    if (btnSave.Text == "Save")
                        myDesignation.Code = "Save";
                    if (btnSave.Text == "Update")
                        myDesignation.Code = "Update";

                    myDesignation.DesignationId = postedId;
                    myDesignation.DesignationCode = txtDesignationCode.Text.Trim();
                    myDesignation.DesignationName = txtDesignationName.Text.Trim();
                    myDesignation.StatusId = postedStatusId;
                    myDesignation.CreatedOn = System.DateTime.Now;
                    myDesignation.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    myDesignation.UpdatedOn = System.DateTime.Now;
                    myDesignation.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Step SP3b3: the procedure checks the session user (Reason 8 or 38: nothing saved, its own message)
                    MeetingChangeResult result = myDesignationMgr.AddEditDesignation(myDesignation);

                    if (result.Result == 1)
                    {
                        saved = true;
                        sMsg = SaveText.Saved("Designation", txtDesignationName.Text, btnSave.Text == "Save");   // step SX10 (G8)
                    }
                    else
                    {
                        // Step SX11 (BMMS-Fix-InactiveInUse-Step74.sql): made inactive while users have it (Reason 49)
                        sMsg = result.Reason == MeetingChangeReason.DesignationInUse
                            ? MeetingChangeReason.InUseMessage(false, MeetingChangeReason.StoredName(DesignationMgr.GetDesignationList(-1),
                                "DesignationId", "DesignationName", myDesignation.DesignationId, txtDesignationName.Text), result.ReasonDetail)
                            : result.RefusalMessage(false);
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
                    myDesignationMgr = null;
                    myDesignation = null;
                }

                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8): nothing saved = red

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                    return;

                pnlViewDesignation.Visible = true;
                pnlEditDesignation.Visible = false;
                LoadDesignation();
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {

            DataTable dtDesignation = (DataTable)ViewState["dtDesignation"];

            DataView dv = new DataView(dtDesignation);

            dtDesignation.CaseSensitive = false;

            if (btnSave.Text == "Save")
                dv.RowFilter = " DesignationName = '" + txtDesignationName.Text.Trim().ToLower().Replace("'", "''") + "'";
            if (btnSave.Text == "Update")
                dv.RowFilter = " DesignationName = '" + txtDesignationName.Text.Trim().ToLower().Replace("'", "''") + "' and DesignationId <> " + hdnDesignationId.Value;

            
            DataTable dtFilter = dv.ToTable("dtDesignation");

            if (dtFilter.Rows.Count > 0)
            {
                MsgDisplay("Duplicate Designation not allowed");
                ScriptManager.GetCurrent(this).SetFocus(txtDesignationName.ClientID);
                return false;
            }


            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewDesignation.Visible = true;
            pnlEditDesignation.Visible = false;
        }
        #endregion

        #region grvDesignation_RowCommand
        protected void grvDesignation_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "EditRec")
                {
                    int DesignationId = Convert.ToInt32(e.CommandArgument);

                    pnlViewDesignation.Visible = false;
                    pnlEditDesignation.Visible = true;
                    
                    DesignationBAL myDesignation = new DesignationBAL();
                    myDesignation = DesignationMgr.GetDesignationByDesignationId(DesignationId);

                    hdnDesignationId.Value = myDesignation.DesignationId.ToString();
                    txtDesignationCode.Text = myDesignation.DesignationCode;
                    txtDesignationName.Text = myDesignation.DesignationName;
                    ddlStatus.Enabled = true;
                    ddlStatus.Text = myDesignation.StatusId.ToString();
                    
                    ScriptManager.GetCurrent(this).SetFocus(txtDesignationName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int DesignationId = Convert.ToInt32(e.CommandArgument);

                    try
                    {
                        // Step SP3b3: the procedure checks the session user (Reason 8 or 38), then the references (21)
                        MeetingChangeResult Result = DesignationMgr.DeleteDesignationByDesignationId(DesignationId, Common.SessionUserId());

                        if (Result.Result == 1)
                            MsgDisplay(GridDelete.DeletedMessage("Designation", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
                        else
                            MsgDisplay(Result.RefusalMessage(true));
                    }
                    // Step SX1 (M9): "in use" is the refusal above; only a foreign-key conflict (547) that the procedure's
                    // check did not foresee is still "in use" here. Every error is logged; no exception text is shown.
                    catch (System.Data.SqlClient.SqlException ex) when (ex.Number == 547)
                    {
                        Utilities.WriteErrorLog(className, "Delete", ex.ToString());
                        MsgDisplay(Common.GetAppSetting("delete_reference"));
                    }
                    catch (Exception ex)
                    {
                        Utilities.WriteErrorLog(className, "Delete", ex.ToString());
                        MsgDisplay(GridDelete.FailedMessage("designation"));
                    }

                    LoadDesignation();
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
            txtDesignationCode.Text = string.Empty;
            txtDesignationName.Text = string.Empty;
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

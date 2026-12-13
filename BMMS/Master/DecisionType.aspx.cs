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
    public partial class DecisionType : System.Web.UI.Page
    {
        private string className = "DecisionType";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadDecisionType();
                LoadStatus();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return DecisionTypeValidation()");
            txtDecisionTypeCode.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtDecisionTypeName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtDecisionTypeName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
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

        #region LoadDecisionType
        private void LoadDecisionType()
        {
            pnlViewDecisionType.Visible = true;
            pnlEditDecisionType.Visible = false;

            try
            {
                DataTable dtDecisionType = new DataTable();
                dtDecisionType = DecisionTypeMgr.GetDecisionTypeList(-1);

                ViewState["dtDecisionType"] = dtDecisionType;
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
            grvDecisionType.DataSource = (DataTable)ViewState["dtDecisionType"];
            grvDecisionType.DataBind();
        }
        #endregion

        #region grvDecisionType_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvDecisionType_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a decision type in use shows Delete greyed out with the reason (spr_GetDecisionType, step 68);
                    // visual only, spr_DeleteDecisionTypeByDecisionTypeId still refuses (Reason 21)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("decision type", GridDelete.Text(drv, "DecisionTypeName")));
                    if (GridDelete.InUse(drv))
                        GridDelete.Disable((Button)e.Row.FindControl("btnDelete"),
                            GridDelete.Reason(drv, "MinutesUseCount", "minutes"));

                    //e.Row.Attributes.Add("onmouseover", "MouseEvents(this, event)");
                    //e.Row.Attributes.Add("onmouseout", "MouseEvents(this, event)");
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvDecisionType_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtDecisionType"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtDecisionType"]);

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
            hdnDecisionTypeId.Value = "0";
            pnlViewDecisionType.Visible = false;
            pnlEditDecisionType.Visible = true;
            txtDecisionTypeCode.Text = DecisionTypeMgr.GetNextDecisionTypeCode();
            ScriptManager.GetCurrent(this).SetFocus(txtDecisionTypeName.ClientID);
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
                if (!Common.TryParseId(hdnDecisionTypeId.Value, out int postedId)
                    || !Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                DecisionTypeMgr myDecisionTypeMgr = new DecisionTypeMgr();
                DecisionTypeBAL myDecisionType = new DecisionTypeBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text

                try
                {
                    if (btnSave.Text == "Save")
                        myDecisionType.Code = "Save";
                    if (btnSave.Text == "Update")
                        myDecisionType.Code = "Update";

                    myDecisionType.DecisionTypeId = postedId;
                    myDecisionType.DecisionTypeCode = txtDecisionTypeCode.Text.Trim();
                    myDecisionType.DecisionTypeName = txtDecisionTypeName.Text.Trim();
                    myDecisionType.StatusId = postedStatusId;
                    myDecisionType.CreatedOn = System.DateTime.Now;
                    myDecisionType.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    myDecisionType.UpdatedOn = System.DateTime.Now;
                    myDecisionType.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Step SP3b3: the procedure checks the session user (Reason 8 or 38: nothing saved, its own message)
                    MeetingChangeResult result = myDecisionTypeMgr.AddEditDecisionType(myDecisionType);

                    if (result.Result == 1)
                    {
                        saved = true;
                        sMsg = SaveText.Saved("Decision type", txtDecisionTypeName.Text, btnSave.Text == "Save");   // step SX10 (G8)
                    }
                    else
                    {
                        sMsg = result.RefusalMessage(false);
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
                    myDecisionTypeMgr = null;
                    myDecisionType = null;
                }

                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8): nothing saved = red

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                    return;

                pnlViewDecisionType.Visible = true;
                pnlEditDecisionType.Visible = false;
                LoadDecisionType();
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {

            DataTable dtDecisionType = (DataTable)ViewState["dtDecisionType"];

            DataView dv = new DataView(dtDecisionType);

            dtDecisionType.CaseSensitive = false;

            if (btnSave.Text == "Save")
                dv.RowFilter = " DecisionTypeName = '" + txtDecisionTypeName.Text.Trim().ToLower().Replace("'", "''") + "'";
            if (btnSave.Text == "Update")
                dv.RowFilter = " DecisionTypeName = '" + txtDecisionTypeName.Text.Trim().ToLower().Replace("'", "''") + "' and DecisionTypeId <> " + hdnDecisionTypeId.Value;


            DataTable dtFilter = dv.ToTable("dtDecisionType");

            if (dtFilter.Rows.Count > 0)
            {
                MsgDisplay("Duplicate Decision Type not allowed");
                ScriptManager.GetCurrent(this).SetFocus(txtDecisionTypeName.ClientID);
                return false;
            }


            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewDecisionType.Visible = true;
            pnlEditDecisionType.Visible = false;
        }
        #endregion

        #region grvDecisionType_RowCommand
        protected void grvDecisionType_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "EditRec")
                {
                    int DecisionTypeId = Convert.ToInt32(e.CommandArgument);

                    pnlViewDecisionType.Visible = false;
                    pnlEditDecisionType.Visible = true;
                    
                    DecisionTypeBAL myDecisionType = new DecisionTypeBAL();
                    myDecisionType = DecisionTypeMgr.GetDecisionTypeByDecisionTypeId(DecisionTypeId);

                    hdnDecisionTypeId.Value = myDecisionType.DecisionTypeId.ToString();
                    txtDecisionTypeCode.Text = myDecisionType.DecisionTypeCode;
                    txtDecisionTypeName.Text = myDecisionType.DecisionTypeName;
                    ddlStatus.Enabled = true;
                    ddlStatus.Text = myDecisionType.StatusId.ToString();
                    
                    ScriptManager.GetCurrent(this).SetFocus(txtDecisionTypeName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int DecisionTypeId = Convert.ToInt32(e.CommandArgument);

                    try
                    {
                        // Step SP3b3: the procedure checks the session user (Reason 8 or 38), then the references (21)
                        MeetingChangeResult Result = DecisionTypeMgr.DeleteDecisionTypeByDecisionTypeId(DecisionTypeId, Common.SessionUserId());

                        if (Result.Result == 1)
                            MsgDisplay(GridDelete.DeletedMessage("Decision type", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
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
                        MsgDisplay(GridDelete.FailedMessage("decision type"));
                    }

                    LoadDecisionType();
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
            txtDecisionTypeCode.Text = string.Empty;
            txtDecisionTypeName.Text = string.Empty;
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

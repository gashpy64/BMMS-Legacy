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
    public partial class SubjectType : System.Web.UI.Page
    {
        private string className = "SubjectType";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadSubjectType();
                LoadStatus();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return SubjectTypeValidation()");
            txtSubjectTypeCode.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtSubjectTypeName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtSubjectTypeName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtOrderNo.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtOrderNo.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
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

        #region LoadSubjectType
        private void LoadSubjectType()
        {
            pnlViewSubjectType.Visible = true;
            pnlEditSubjectType.Visible = false;

            try
            {
                DataTable dtSubjectType = new DataTable();
                dtSubjectType = SubjectTypeMgr.GetSubjectTypeList();

                ViewState["dtSubjectType"] = dtSubjectType;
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
            grvSubjectType.DataSource = (DataTable)ViewState["dtSubjectType"];
            grvSubjectType.DataBind();
        }
        #endregion

        #region grvSubjectType_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvSubjectType_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a subject type in use shows Delete greyed out with the reason (spr_GetSubjectType, step 68);
                    // visual only, spr_DeleteSubjectTypeBySubjectTypeId still refuses (Reason 21)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("subject type", GridDelete.Text(drv, "SubjectTypeName")));
                    if (GridDelete.InUse(drv))
                        GridDelete.Disable((Button)e.Row.FindControl("btnDelete"),
                            GridDelete.Reason(drv, "AgendaUseCount", "agenda item"));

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
                Utilities.GoToErrPage(className, "grvSubjectType_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtSubjectType"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtSubjectType"]);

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
            hdnSubjectTypeId.Value = "0";
            pnlViewSubjectType.Visible = false;
            pnlEditSubjectType.Visible = true;
            txtSubjectTypeCode.Text = SubjectTypeMgr.GetNextSubjectTypeCode();
            ScriptManager.GetCurrent(this).SetFocus(txtSubjectTypeName.ClientID);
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
                if (!Common.TryParseId(hdnSubjectTypeId.Value, out int postedId)
                    || !Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                SubjectTypeMgr mySubjectTypeMgr = new SubjectTypeMgr();
                SubjectTypeBAL mySubjectType = new SubjectTypeBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)

                try
                {
                    if (btnSave.Text == "Save")
                        mySubjectType.Code = "Save";
                    if (btnSave.Text == "Update")
                        mySubjectType.Code = "Update";

                    mySubjectType.SubjectTypeId = postedId;
                    mySubjectType.SubjectTypeCode = txtSubjectTypeCode.Text.Trim();
                    mySubjectType.SubjectTypeName = txtSubjectTypeName.Text.Trim();
                    // Step SF3: PageValidation has refused an empty or wrong Display Order; no 0 for an empty box
                    int orderNo;
                    Common.DisplayOrderRefusal(txtOrderNo.Text, out orderNo);
                    mySubjectType.OrderNo = orderNo;
                    mySubjectType.StatusId = postedStatusId;
                    mySubjectType.CreatedOn = System.DateTime.Now;
                    mySubjectType.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    mySubjectType.UpdatedOn = System.DateTime.Now;
                    mySubjectType.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Step SP3b3: the procedure checks the session user (Reason 8 or 38: nothing saved, its own message)
                    MeetingChangeResult result = mySubjectTypeMgr.AddEditSubjectType(mySubjectType);

                    if (result.Result == 1)
                        sMsg = "Successfully Saved";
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
                    mySubjectTypeMgr = null;
                    mySubjectType = null;
                }

                MsgDisplay(sMsg, sMsg == "Successfully Saved" ? MessageKind.Success : sMsg == "Record Not Saved" ? MessageKind.Error : MessageKind.Warning);

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                    return;

                pnlViewSubjectType.Visible = true;
                pnlEditSubjectType.Visible = false;
                LoadSubjectType();
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            // Step SF3: the Display Order rule on the server too (the browser checks only that the box is filled)
            int orderNo;
            string orderRefusal = Common.DisplayOrderRefusal(txtOrderNo.Text, out orderNo);
            if (orderRefusal != null)
            {
                MsgDisplay(orderRefusal);
                ScriptManager.GetCurrent(this).SetFocus(txtOrderNo.ClientID);
                return false;
            }

            DataTable dtSubjectType = (DataTable)ViewState["dtSubjectType"];

            DataView dv = new DataView(dtSubjectType);

            dtSubjectType.CaseSensitive = false;

            if (btnSave.Text == "Save")
                dv.RowFilter = " SubjectTypeName = '" + txtSubjectTypeName.Text.Trim().ToLower().Replace("'", "''") + "'";
            if (btnSave.Text == "Update")
                dv.RowFilter = " SubjectTypeName = '" + txtSubjectTypeName.Text.Trim().ToLower().Replace("'", "''") + "' and SubjectTypeId <> " + hdnSubjectTypeId.Value;


            DataTable dtFilter = dv.ToTable("dtSubjectType");

            if (dtFilter.Rows.Count > 0)
            {
                MsgDisplay("Duplicate Subject Type not allowed");
                ScriptManager.GetCurrent(this).SetFocus(txtSubjectTypeName.ClientID);
                return false;
            }


            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewSubjectType.Visible = true;
            pnlEditSubjectType.Visible = false;
        }
        #endregion

        #region grvSubjectType_RowCommand
        protected void grvSubjectType_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "EditRec")
                {
                    int SubjectTypeId = Convert.ToInt32(e.CommandArgument);

                    pnlViewSubjectType.Visible = false;
                    pnlEditSubjectType.Visible = true;
                    
                    SubjectTypeBAL mySubjectType = new SubjectTypeBAL();
                    mySubjectType = SubjectTypeMgr.GetSubjectTypeBySubjectTypeId(SubjectTypeId);

                    hdnSubjectTypeId.Value = mySubjectType.SubjectTypeId.ToString();
                    txtSubjectTypeCode.Text = mySubjectType.SubjectTypeCode;
                    txtSubjectTypeName.Text = mySubjectType.SubjectTypeName;
                    txtOrderNo.Text = mySubjectType.OrderNo.ToString();
                    ddlStatus.Enabled = true;
                    ddlStatus.Text = mySubjectType.StatusId.ToString();
                    
                    ScriptManager.GetCurrent(this).SetFocus(txtSubjectTypeName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int SubjectTypeId = Convert.ToInt32(e.CommandArgument);
                    
                    try
                    {
                        // Step SP3b3: the procedure checks the session user (Reason 8 or 38), then the references (21)
                        MeetingChangeResult Result = SubjectTypeMgr.DeleteSubjectTypeBySubjectTypeId(SubjectTypeId, Common.SessionUserId());

                        if (Result.Result == 1)
                            MsgDisplay(Common.GetAppSetting("delete_msg"), MessageKind.Success);   // step SX1 (M10): one success text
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
                        MsgDisplay(GridDelete.FailedMessage("subject type"));
                    }
                    LoadSubjectType();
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
            txtSubjectTypeCode.Text = string.Empty;
            txtSubjectTypeName.Text = string.Empty;
            txtOrderNo.Text = string.Empty;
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

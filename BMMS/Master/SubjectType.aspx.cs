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
            txtSubjectTypeName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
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
                GridMove.ClearSortArrows(grvSubjectType);   // step SX10 (W7): the list is in Display Order again
                GridMove.ClampPage(grvSubjectType, dtSubjectType);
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
        // Step SX8: true while the list, as it is bound, is in Display Order (Up and Down are greyed out otherwise)
        private bool listInDisplayOrder;

        private void BindGridView()
        {
            DataTable dtSubjectType = (DataTable)ViewState["dtSubjectType"];
            listInDisplayOrder = dtSubjectType != null && GridMove.InDisplayOrder(dtSubjectType.DefaultView, "OrderNo");
            grvSubjectType.DataSource = dtSubjectType;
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

                    // Step SX8: Up and Down, by the row's place in the whole list; greyed out on the first / last row
                    // and while the list is sorted by another heading. Visual only: spr_MoveSubjectType checks again.
                    GridMove.SetButtons((Button)e.Row.FindControl("btnUp"), (Button)e.Row.FindControl("btnDown"),
                        e.Row.DataItemIndex, drv.DataView.Count, listInDisplayOrder, GridDelete.Text(drv, "SubjectTypeName"));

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
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text
                bool isNew = btnSave.Text == "Save";   // step SX8: an Add says where the new row went

                try
                {
                    if (btnSave.Text == "Save")
                        mySubjectType.Code = "Save";
                    if (btnSave.Text == "Update")
                        mySubjectType.Code = "Update";

                    mySubjectType.SubjectTypeId = postedId;
                    mySubjectType.SubjectTypeCode = txtSubjectTypeCode.Text.Trim();
                    mySubjectType.SubjectTypeName = txtSubjectTypeName.Text.Trim();
                    // Step SX8 (database step 72): the Display Order is not typed; spr_AddEditSubjectType puts a new
                    // subject type at the end and does not write the order on an Update (the parameter is ignored)
                    mySubjectType.OrderNo = 0;
                    mySubjectType.StatusId = postedStatusId;
                    mySubjectType.CreatedOn = System.DateTime.Now;
                    mySubjectType.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    mySubjectType.UpdatedOn = System.DateTime.Now;
                    mySubjectType.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Step SP3b3: the procedure checks the session user (Reason 8 or 38: nothing saved, its own message)
                    MeetingChangeResult result = mySubjectTypeMgr.AddEditSubjectType(mySubjectType);

                    if (result.Result == 1)
                    {
                        saved = true;
                        sMsg = SaveText.Saved("Subject type", txtSubjectTypeName.Text, btnSave.Text == "Save");   // step SX10 (G8)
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
                    mySubjectTypeMgr = null;
                    mySubjectType = null;
                }

                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8): nothing saved = red

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                    return;

                pnlViewSubjectType.Visible = true;
                pnlEditSubjectType.Visible = false;
                LoadSubjectType();

                // Step SX8 (ux-reviewer): a new subject type goes to the end of the list; the message says so
                if (isNew && saved)   // step SX10 (G8): from the flag
                    MsgDisplay(sMsg + GridMove.NewRowText("subject type", (DataTable)ViewState["dtSubjectType"]), MessageKind.Success);
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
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
                // Step SX8: Up / Down
                if (e.CommandName == GridMove.UpCommand || e.CommandName == GridMove.DownCommand)
                {
                    MoveRow(Convert.ToInt32(e.CommandArgument), e.CommandName == GridMove.UpCommand);
                    return;
                }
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
                            MsgDisplay(GridDelete.DeletedMessage("Subject type", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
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

        #region MoveRow
        // Step SX8 (database step 72): one subject type one place up or down. The neighbour is the row next to it in
        // the list this page showed, and spr_MoveSubjectType moves nothing when the neighbour is another row by then.
        // Moved: no message, the list is read again and the focus goes to the same button of that row. Refused: the
        // reason, and the list is read again.
        private void MoveRow(int subjectTypeId, bool up)
        {
            MsgHide();

            DataTable shown = (DataTable)ViewState["dtSubjectType"];
            if (shown == null || !GridMove.InDisplayOrder(shown.DefaultView, "OrderNo"))
            {
                // A posted Up / Down although the buttons were greyed out
                LoadSubjectType();
                MsgDisplay(GridMove.SortFirstMessage);
                return;
            }

            MeetingChangeResult result = SubjectTypeMgr.MoveSubjectType(subjectTypeId,
                GridMove.NeighbourId(shown.DefaultView, "SubjectTypeId", subjectTypeId, up), up, Common.SessionUserId());

            LoadSubjectType();

            if (result.Result != 1)
            {
                MsgDisplay(GridMove.RefusalMessage(result, "subject type", up));
                return;
            }

            Button focus = GridMove.ButtonToFocus(grvSubjectType, subjectTypeId, up, "btnUp", "btnDown");
            if (focus != null)
                ScriptManager.GetCurrent(this).SetFocus(focus);
        }
        #endregion

        #region ClearText
        private void ClearText()
        {
            txtSubjectTypeCode.Text = string.Empty;
            txtSubjectTypeName.Text = string.Empty;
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

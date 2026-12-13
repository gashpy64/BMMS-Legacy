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
    public partial class Department : System.Web.UI.Page
    {
        private string className = "Department";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadDepartment();
                LoadStatus();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return DeptValidation()");
            txtDeptCode.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtDeptName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtDeptName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            ddlStatus.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + btnSave.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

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

        #region LoadDepartment
        private void LoadDepartment()
        {
            pnlViewDept.Visible = true;
            pnlEditDept.Visible = false;

            try
            {
                DataTable dtDept = new DataTable();
                dtDept = DepartmentMgr.GetDepartmentList(-1);

                ViewState["dtDepartment"] = dtDept;
                GridMove.ClearSortArrows(grvDepartment);   // step SX10 (W7): the list is in Display Order again
                GridMove.ClampPage(grvDepartment, dtDept);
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
            DataTable dtDept = (DataTable)ViewState["dtDepartment"];
            listInDisplayOrder = dtDept != null && GridMove.InDisplayOrder(dtDept.DefaultView, "OrderNo");
            grvDepartment.DataSource = dtDept;
            grvDepartment.DataBind();
        }
        #endregion

        #region grvDepartment_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvDepartment_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a department in use shows Delete greyed out with the reason (spr_GetDepartment, step 68);
                    // visual only, spr_DeleteDepartmentByDeptId still refuses (Reason 5 or 25)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("department", GridDelete.Text(drv, "DepartmentName")));
                    if (GridDelete.InUse(drv))
                        GridDelete.Disable((Button)e.Row.FindControl("btnDelete"),
                            GridDelete.Reason(drv, "AgendaUseCount", "agenda item", "UserUseCount", "user", "MappingUseCount", "department mapping"));

                    // Step SX8: Up and Down, by the row's place in the whole list (not in the page of the grid); greyed
                    // out on the first / last row and while the list is sorted by another heading. Visual only:
                    // spr_MoveDepartment checks again.
                    GridMove.SetButtons((Button)e.Row.FindControl("btnUp"), (Button)e.Row.FindControl("btnDown"),
                        e.Row.DataItemIndex, drv.DataView.Count, listInDisplayOrder, GridDelete.Text(drv, "DepartmentName"));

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
                Utilities.GoToErrPage(className, "grvDepartment_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtDepartment"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtDepartment"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region OnPaging
        protected void OnPaging(object sender, GridViewPageEventArgs e)
        {
            grvDepartment.PageIndex = e.NewPageIndex;
            BindGridView();   // step SX8: one bind for every case (it also sets the Up / Down state)
        }
        #endregion

        #region btnAdd_Click
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            MsgHide();
            ClearText();
            hdnDeptId.Value = "0";
            pnlViewDept.Visible = false;
            pnlEditDept.Visible = true;
            txtDeptCode.Text = DepartmentMgr.GetNextDeptCode();
            ScriptManager.GetCurrent(this).SetFocus(txtDeptName.ClientID);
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
                if (!Common.TryParseId(hdnDeptId.Value, out int postedId)
                    || !Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                DepartmentMgr myDeptMgr = new DepartmentMgr();
                DepartmentBAL myDept = new DepartmentBAL();
                string sMsg = string.Empty;
                bool isNew = btnSave.Text == "Save";   // step SX8: an Add says where the new row went
                bool saved = false;                    // step SX10 (G8): the colour and the flow from this flag

                try
                {
                    if (btnSave.Text == "Save")
                        myDept.Code = "Save";
                    if (btnSave.Text == "Update")
                        myDept.Code = "Update";

                    myDept.DepartmentId = postedId;
                    myDept.DepartmentCode = txtDeptCode.Text.Trim();
                    myDept.DepartmentName = txtDeptName.Text.Trim();
                    // Step SX8 (database step 72): the Display Order is not typed; spr_AddEditDepartment puts a new
                    // department at the end and does not write the order on an Update (the parameter is ignored)
                    myDept.OrderNo = 0;
                    myDept.StatusId = postedStatusId;
                    myDept.CreatedOn = System.DateTime.Now;
                    myDept.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    myDept.UpdatedOn = System.DateTime.Now;
                    myDept.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Step GM1a: the signed-in user is the acting user; the procedure refuses any role but Admin (Reason 4)
                    // and an inactive account (Reason 8) before anything is changed
                    string refusal;
                    int result = myDeptMgr.AddEditDepartment(myDept, Common.SessionUserId(), out refusal);

                    if (result == 1)
                    {
                        saved = true;
                        sMsg = SaveText.Saved("Department", txtDeptName.Text, isNew);   // step SX10 (G8)
                    }
                    else
                        sMsg = refusal ?? "Record Not Saved";
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myDeptMgr = null;
                    myDept = null;
                }

                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8): nothing saved = red

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. (This save has no "no longer exists" reason of its own: every refusal keeps it open.)
                if (!saved)
                    return;

                pnlViewDept.Visible = true;
                pnlEditDept.Visible = false;
                LoadDepartment();

                // Step SX8 (ux-reviewer): a new department goes to the end of the list; the message says so and the
                // list shows the page that holds it
                if (isNew)
                {
                    DataTable list = (DataTable)ViewState["dtDepartment"];
                    GridMove.ShowLastPage(grvDepartment, list);
                    BindGridView();
                    MsgDisplay(sMsg + GridMove.NewRowText("department", list), MessageKind.Success);
                }
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            DataTable dtDepartment = (DataTable)ViewState["dtDepartment"];

            DataView dv = new DataView(dtDepartment);

            dtDepartment.CaseSensitive = false;

            if (btnSave.Text == "Save")
                dv.RowFilter = " DepartmentName = '" + txtDeptName.Text.Trim().ToLower().Replace("'", "''") + "'";
            if (btnSave.Text == "Update")
                dv.RowFilter = " DepartmentName = '" + txtDeptName.Text.Trim().ToLower().Replace("'", "''") + "' and DepartmentId <> " + hdnDeptId.Value;


            DataTable dtFilter = dv.ToTable("dtDepartment");

            if (dtFilter.Rows.Count > 0)
            {
                MsgDisplay("Duplicate Department not allowed");
                ScriptManager.GetCurrent(this).SetFocus(txtDeptName.ClientID);
                return false;
            }


            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewDept.Visible = true;
            pnlEditDept.Visible = false;
        }
        #endregion

        #region grvDepartment_RowCommand
        protected void grvDepartment_RowCommand(object sender, GridViewCommandEventArgs e)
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
                    int DeptId = Convert.ToInt32(e.CommandArgument);

                    pnlViewDept.Visible = false;
                    pnlEditDept.Visible = true;

                    DepartmentBAL myDept = new DepartmentBAL();
                    myDept = DepartmentMgr.GetDepartmentByDeptId(DeptId);

                    hdnDeptId.Value = myDept.DepartmentId.ToString();
                    txtDeptCode.Text = myDept.DepartmentCode;
                    txtDeptName.Text = myDept.DepartmentName;
                    ddlStatus.Enabled = true;
                    ddlStatus.Text = myDept.StatusId.ToString();

                    ScriptManager.GetCurrent(this).SetFocus(txtDeptName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int DeptId = Convert.ToInt32(e.CommandArgument);

                    try
                    {
                        // Step UD1a: a department mapped to users, or in their history, gets its own message
                        // Step SP3b3: the procedure checks the session user first (Reason 8 or 38)
                        string refusal = DepartmentMgr.DeleteDepartment(DeptId, Common.SessionUserId());

                        if (refusal == null)
                            MsgDisplay(GridDelete.DeletedMessage("Department", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
                        else
                            MsgDisplay(refusal);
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
                        MsgDisplay(GridDelete.FailedMessage("department"));
                    }
                    
                    LoadDepartment();
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvBranchDetails_RowCommand", ex);
            }
        }
        #endregion

        #region MoveRow
        // Step SX8 (database step 72): one department one place up or down. The neighbour is the row next to it in the
        // whole list this page showed (not in the page of the grid), and spr_MoveDepartment moves nothing when the
        // neighbour is another row by then. Moved: no message, the list is read again, the grid shows the page that
        // holds the row and the focus goes to the same button of that row. Refused: the reason, and the list is read
        // again.
        private void MoveRow(int deptId, bool up)
        {
            MsgHide();

            DataTable shown = (DataTable)ViewState["dtDepartment"];
            if (shown == null || !GridMove.InDisplayOrder(shown.DefaultView, "OrderNo"))
            {
                // A posted Up / Down although the buttons were greyed out
                LoadDepartment();
                MsgDisplay(GridMove.SortFirstMessage);
                return;
            }

            MeetingChangeResult result = DepartmentMgr.MoveDepartment(deptId,
                GridMove.NeighbourId(shown.DefaultView, "DepartmentId", deptId, up), up, Common.SessionUserId());

            DataTable dtDept = DepartmentMgr.GetDepartmentList(-1);
            ViewState["dtDepartment"] = dtDept;
            GridMove.ClearSortArrows(grvDepartment);   // step SX10 (W7)
            if (result.Result == 1)
                GridMove.ShowPageOf(grvDepartment, dtDept.DefaultView, "DepartmentId", deptId);
            else
                GridMove.ClampPage(grvDepartment, dtDept);   // step SX10 (W7): a refused move
            BindGridView();

            if (result.Result != 1)
            {
                MsgDisplay(GridMove.RefusalMessage(result, "department", up));
                return;
            }

            Button focus = GridMove.ButtonToFocus(grvDepartment, deptId, up, "btnUp", "btnDown");
            if (focus != null)
                ScriptManager.GetCurrent(this).SetFocus(focus);
        }
        #endregion

        #region ClearText
        private void ClearText()
        {
            txtDeptCode.Text = string.Empty;
            txtDeptName.Text = string.Empty;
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

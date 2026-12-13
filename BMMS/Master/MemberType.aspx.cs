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
    public partial class MemberType : System.Web.UI.Page
    {
        private string className = "MemberType";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadMemberType();
                LoadStatus();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return MemberTypeValidation()");
            txtMemberTypeCode.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtMemberTypeName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtMemberTypeName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlMemberScope.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            ddlMemberScope.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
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

        #region LoadMemberType
        private void LoadMemberType()
        {
            pnlViewMemberType.Visible = true;
            pnlEditMemberType.Visible = false;

            try
            {
                DataTable dtMemberType = new DataTable();
                dtMemberType = MemberTypeMgr.GetMemberTypeList(-1);

                ViewState["DataTable"] = dtMemberType;
                GridMove.ClearSortArrows(grvMemberType);   // step SX10 (W7): the list is in Display Order again
                GridMove.ClampPage(grvMemberType, dtMemberType);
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
            DataTable dtMemberType = (DataTable)ViewState["DataTable"];
            listInDisplayOrder = dtMemberType != null && GridMove.InDisplayOrder(dtMemberType.DefaultView, "DisplayOrder");
            grvMemberType.DataSource = dtMemberType;
            grvMemberType.DataBind();
        }
        #endregion

        #region ActingUserId
        private int ActingUserId()
        {
            int userId;
            return (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out userId)) ? userId : 0;
        }
        #endregion

        #region grvMemberType_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvMemberType_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Visual only: the procedures refuse these anyway (BMMS-Fix-MemberTypes-Step21.sql)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("member type", GridDelete.Text(drv, "MemberTypeName")));
                    Button btnEdit = (Button)e.Row.FindControl("btnEdit");
                    Button btnDelete = (Button)e.Row.FindControl("btnDelete");

                    if (Convert.ToInt32(drv["IsReserved"]) == 1)
                    {
                        ((Label)e.Row.FindControl("lblReserved")).Visible = true;

                        btnEdit.Enabled = false;
                        btnEdit.ToolTip = "Reserved member type: it cannot be changed";
                        btnDelete.Enabled = false;
                        btnDelete.ToolTip = "Reserved member type: it cannot be deleted";
                    }
                    else if (Convert.ToInt32(drv["CanDelete"]) != 1)
                    {
                        // Step SX1 (M12): the tooltip of the other masters (GridDelete.Reason): only the counts above
                        // 0, "row" for 1 and "rows" otherwise
                        GridDelete.Disable(btnDelete, GridDelete.Reason(drv,
                            "CommitteeUseCount", "committee member", "MeetingUseCount", "meeting member"));
                    }

                    if (Convert.ToInt32(drv["StatusId"]) != 1)
                        e.Row.CssClass = (e.Row.CssClass + " wb-row-inactive").Trim();

                    // Step SX8: Up and Down, by the row's place in the whole list; greyed out on the first / last row
                    // and while the list is sorted by another heading. A reserved type can be moved (the order only).
                    // Visual only: spr_MoveMemberType checks again.
                    GridMove.SetButtons((Button)e.Row.FindControl("btnUp"), (Button)e.Row.FindControl("btnDown"),
                        e.Row.DataItemIndex, drv.DataView.Count, listInDisplayOrder, GridDelete.Text(drv, "MemberTypeName"));
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvMemberType_RowDataBound", ex);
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
            ClearText();
            hdnMemberTypeId.Value = "0";
            pnlViewMemberType.Visible = false;
            pnlEditMemberType.Visible = true;
            // Step SX8 (database step 72): the code is generated by spr_AddEditMemberType when the type is saved; the
            // greyed box shows the code it would get now (a preview: the saved code is named in the success message)
            string nextCode = MemberTypeMgr.GetNextMemberTypeCode();
            txtMemberTypeCode.Text = nextCode;
            lblCodeNote.Visible = true;
            lblCodeNote.Text = nextCode == string.Empty
                ? "No code is left (MT001 to MT999 are used): a new member type cannot be saved."
                : "Given by BMMS when you save; the message after Save names the code that was saved.";
            ScriptManager.GetCurrent(this).SetFocus(txtMemberTypeName.ClientID);
            ddlStatus.Enabled = false;
            btnSave.Text = "Save";
            // Step SX10 (W7, SX8 ux Low): with no code left Save is greyed, its reason as the tooltip (the procedure
            // still refuses a posted Save: the "no Member Type Code is left" text)
            SetSaveForNewType(nextCode != string.Empty);
        }

        // Step SX10 (W7): Save live, or greyed with the reason when no Member Type Code is left (Add only; Edit and
        // Cancel make it live again)
        private void SetSaveForNewType(bool codeLeft)
        {
            btnSave.Enabled = codeLeft;
            btnSave.ToolTip = codeLeft ? string.Empty : "No code is left (MT001 to MT999 are used)";
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (PageValidation())
            {
                // Step SX5 (C1): the status read as a whole number before the save; a bad one saves nothing
                if (!Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                MemberTypeMgr myMemberTypeMgr = new MemberTypeMgr();
                MemberTypeBAL myMemberType = new MemberTypeBAL();
                MeetingChangeResult result = null;
                bool isNew = btnSave.Text == "Save";               // step SX8
                string savedName = txtMemberTypeName.Text.Trim();   // step SX8: to find the saved row and its code

                try
                {
                    if (btnSave.Text == "Save")
                        myMemberType.Code = "Save";
                    if (btnSave.Text == "Update")
                        myMemberType.Code = "Update";

                    myMemberType.MemberTypeId = Convert.ToInt32(hdnMemberTypeId.Value);
                    myMemberType.MemberTypeCode = txtMemberTypeCode.Text.Trim();
                    myMemberType.MemberTypeName = txtMemberTypeName.Text.Trim();
                    myMemberType.MemberScope = ddlMemberScope.SelectedValue;
                    // Step SX8 (database step 72): the Display Order is not typed; spr_AddEditMemberType puts a new type
                    // at the end and does not write the order on an Update (the parameter is ignored). On a Save it
                    // also ignores the code sent here and generates it.
                    myMemberType.DisplayOrder = 0;
                    myMemberType.StatusId = postedStatusId;
                    myMemberType.CreatedOn = System.DateTime.Now;
                    myMemberType.CreatedBy = ActingUserId();
                    myMemberType.UpdatedOn = System.DateTime.Now;
                    myMemberType.UpdatedBy = ActingUserId();
                    myMemberType.ActingUserId = ActingUserId();

                    // Refused for a reserved type, a duplicate or a bad value (BMMS-Fix-MemberTypes-Step21.sql)
                    result = myMemberTypeMgr.AddEditMemberType(myMemberType);
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myMemberTypeMgr = null;
                    myMemberType = null;
                }

                if (result == null)
                    return;

                if (result.Result == 1)
                {
                    LoadMemberType();
                    // Step SX8 (owner C3): the message of an Add names the code that was saved, read from the list
                    // (ux-reviewer) and where the new row went: the end of the list
                    // Step SX10 (G8): "Member type <name> was saved. Member Type Code: MT007. The new member type is ..." or
                    // "Member type <name> was updated."
                    MsgDisplay(isNew ? SaveText.Saved("Member type", savedName, true).TrimEnd('.') + SavedCodeText(savedName)
                                       + GridMove.NewRowText("member type", (DataTable)ViewState["DataTable"])
                                     : SaveText.Saved("Member type", savedName, false), MessageKind.Success);
                }
                else
                {
                    MsgDisplay(MemberTypeMgr.RefusalMessage(result, false), MessageKind.Error);   // step SX10 (G8): nothing saved = red

                    // Step SX2 (M13; was: only a value the user can correct, Reasons 3 and 5): every refusal keeps the
                    // form open with the values typed, except a member type that no longer exists (Reason 3 "NotFound",
                    // this procedure's not-found), which closes it and reloads the list
                    if (!(result.Reason == 3 && result.ReasonDetail == "NotFound"))
                        return;

                    LoadMemberType();
                }
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            if (ddlMemberScope.SelectedValue != MemberTypeMgr.CommitteeScope && ddlMemberScope.SelectedValue != MemberTypeMgr.MeetingScope)
            {
                MsgDisplay("Used On is required field");
                return false;
            }

            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewMemberType.Visible = true;
            pnlEditMemberType.Visible = false;
            SetSaveForNewType(true);   // step SX10 (W7)
        }
        #endregion

        #region grvMemberType_RowCommand
        protected void grvMemberType_RowCommand(object sender, GridViewCommandEventArgs e)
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
                    int MemberTypeId = Convert.ToInt32(e.CommandArgument);

                    MemberTypeBAL myMemberType = new MemberTypeBAL();
                    myMemberType = MemberTypeMgr.GetMemberTypeByMemberTypeId(MemberTypeId);

                    if (myMemberType.IsReserved == 1)
                    {
                        MsgDisplay(MemberTypeMgr.ReservedMessage);
                        return;
                    }

                    pnlViewMemberType.Visible = false;
                    pnlEditMemberType.Visible = true;

                    hdnMemberTypeId.Value = myMemberType.MemberTypeId.ToString();
                    txtMemberTypeCode.Text = myMemberType.MemberTypeCode;
                    txtMemberTypeName.Text = myMemberType.MemberTypeName;
                    ddlMemberScope.SelectedValue = myMemberType.MemberScope;
                    lblCodeNote.Visible = false;
                    ddlStatus.Enabled = true;
                    ddlStatus.Text = myMemberType.StatusId.ToString();

                    // A type in use keeps its scope: its rows would be on the wrong page
                    int inUse = myMemberType.CommitteeUseCount + myMemberType.MeetingUseCount;
                    ddlMemberScope.Enabled = (inUse == 0);
                    lblScopeNote.Visible = (inUse > 0);
                    lblScopeNote.Text = "In use on " + myMemberType.CommitteeUseCount + " committee and "
                                      + myMemberType.MeetingUseCount + " meeting member rows, so it stays on this page.";

                    ScriptManager.GetCurrent(this).SetFocus(txtMemberTypeName.ClientID);
                    btnSave.Text = "Update";
                    SetSaveForNewType(true);   // step SX10 (W7): an Update needs no new code
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int MemberTypeId = Convert.ToInt32(e.CommandArgument);

                    // Refused for a reserved type or a type in use (BMMS-Fix-MemberTypes-Step21.sql)
                    MeetingChangeResult Result = MemberTypeMgr.DeleteMemberTypeByMemberTypeId(MemberTypeId, ActingUserId());

                    if (Result.Result == 1)
                        MsgDisplay(GridDelete.DeletedMessage("Member type", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
                    else
                        MsgDisplay(MemberTypeMgr.RefusalMessage(Result, true));

                    LoadMemberType();
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvMemberType_RowCommand", ex);
            }
        }
        #endregion

        #region MoveRow
        // Step SX8 (database step 72): one member type one place up or down (one order over committee and meeting
        // types). The neighbour is the row next to it in the list this page showed, and spr_MoveMemberType moves
        // nothing when the neighbour is another row by then. Moved: no message, the list is read again and the focus
        // goes to the same button of that row. Refused: the reason, and the list is read again.
        private void MoveRow(int memberTypeId, bool up)
        {
            MsgHide();

            DataTable shown = (DataTable)ViewState["DataTable"];
            if (shown == null || !GridMove.InDisplayOrder(shown.DefaultView, "DisplayOrder"))
            {
                // A posted Up / Down although the buttons were greyed out
                LoadMemberType();
                MsgDisplay(GridMove.SortFirstMessage);
                return;
            }

            MeetingChangeResult result = MemberTypeMgr.MoveMemberType(memberTypeId,
                GridMove.NeighbourId(shown.DefaultView, "MemberTypeId", memberTypeId, up), up, ActingUserId());

            LoadMemberType();

            if (result.Result != 1)
            {
                MsgDisplay(GridMove.RefusalMessage(result, "member type", up));
                return;
            }

            Button focus = GridMove.ButtonToFocus(grvMemberType, memberTypeId, up, "btnUp", "btnDown");
            if (focus != null)
                ScriptManager.GetCurrent(this).SetFocus(focus);
        }
        #endregion

        #region SavedCodeText
        // Step SX8 (owner C3): ". Member Type Code: MT007." for the member type just added, read from the list that
        // was loaded after the save (names are unique, whatever the case); "" when the row is not found. Encoded.
        private string SavedCodeText(string name)
        {
            DataTable list = (DataTable)ViewState["DataTable"];
            if (list == null)
                return ".";

            foreach (DataRow row in list.Rows)
                if (string.Equals(Convert.ToString(row["MemberTypeName"]).Trim(), name, StringComparison.OrdinalIgnoreCase))
                    return ". Member Type Code: " + HttpUtility.HtmlEncode(Convert.ToString(row["MemberTypeCode"]).Trim()) + ".";

            return ".";
        }
        #endregion

        #region ClearText
        private void ClearText()
        {
            txtMemberTypeCode.Text = string.Empty;
            txtMemberTypeName.Text = string.Empty;
            ddlMemberScope.SelectedValue = "0";
            ddlMemberScope.Enabled = true;
            lblScopeNote.Visible = false;
            lblCodeNote.Visible = false;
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

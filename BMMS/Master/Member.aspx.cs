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
    public partial class Member : System.Web.UI.Page
    {
        private string className = "Member";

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
                LoadMember();
            }
        } 
        #endregion


        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            btnSave.Attributes.Add("onclick", "return MemberValidation()");
            txtMemberName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlSex.ClientID + "');GoToNxtTxtBox(event,'" + ddlSex.ClientID + "')");
            ddlSex.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlDesignation.ClientID + "');GoToNxtTxtBox(event,'" + ddlDesignation.ClientID + "')");
            ddlDesignation.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtAddress1.ClientID + "');GoToNxtTxtBox(event,'" + txtAddress1.ClientID + "')");
            txtAddress1.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtAddress2.ClientID + "');GoToNxtTxtBox(event,'" + txtAddress2.ClientID + "')");
            txtAddress2.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtAddress3.ClientID + "');GoToNxtTxtBox(event,'" + txtAddress3.ClientID + "')");
            txtAddress3.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtCityName.ClientID + "');GoToNxtTxtBox(event,'" + txtCityName.ClientID + "')");
            txtCityName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlState.ClientID + "');GoToNxtTxtBox(event,'" + ddlState.ClientID + "')");
            ddlState.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtPinCode.ClientID + "');GoToNxtTxtBox(event,'" + txtPinCode.ClientID + "')");
            txtPinCode.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtDinNo.ClientID + "');GoToNxtTxtBox(event,'" + txtDinNo.ClientID + "')");
            txtEmailId.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtEmailId.ClientID + "');GoToNxtTxtBox(event,'" + txtEmailId.ClientID + "')");
            txtDinNo.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtPhotoPath.ClientID + "');GoToNxtTxtBox(event,'" + txtPhotoPath.ClientID + "')");
            txtPhotoPath.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtResumePath.ClientID + "');GoToNxtTxtBox(event,'" + txtResumePath.ClientID + "')");
            txtResumePath.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + ddlStatus.ClientID + "')");
            ddlStatus.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + ddlStatus.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region LoadDDLlist
        private void LoadDDLlist()
        {
            try
            {
                DataTable dtState = new DataTable();
                dtState = Utilities.GetStateMaster();

                DataTable dtStatus = new DataTable();
                dtStatus = SysCodeMgr.GetSysCodeSetting("Status");

                DataTable dtSex = new DataTable();
                dtSex = SysCodeMgr.GetSysCodeSetting("Sex");

                DataTable dtDesignation = DesignationMgr.GetDesignationList(1);
                DataTable dtRole = RoleMgr.GetRoleList();

                Common.LoadDropdownlist(ddlDesignation, dtDesignation, "DesignationName", "DesignationId", true);
                Common.LoadDropdownlist(ddlSex, dtSex, "DisplayName", "SysCodeId", true);
                Common.LoadDropdownlist(ddlStatus, dtStatus, "DisplayName", "SubCode", false);
                Common.LoadDropdownlist(ddlState, dtState, "State_Name", "State_Id", true);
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

        #region LoadMember
        private void LoadMember()
        {
            pnlViewMember.Visible = true;
            pnlEditMember.Visible = false;

            try
            {
                DataTable dtMember = new DataTable();
                dtMember = MemberMgr.GetMemberList(-1);

                ViewState["DataTable"] = dtMember;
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
            grvMember.DataSource = (DataTable)ViewState["DataTable"];
            grvMember.DataBind();
        }
        #endregion

        #region grvMember_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvMember_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Step MD1: a member in use shows Delete greyed out with the reason (spr_GetMember, step 68);
                    // visual only, spr_DeleteMemberByMemberId still refuses (Reason 21)
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("member", GridDelete.Text(drv, "MemberName")));
                    if (GridDelete.InUse(drv))
                        GridDelete.Disable((Button)e.Row.FindControl("btnDelete"),
                            GridDelete.Reason(drv, "CommitteeUseCount", "committee member", "MeetingUseCount", "meeting member", "ChairmanUseCount", "meeting chairman"));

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
                Utilities.GoToErrPage(className, "grvMember_RowDataBound", ex);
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
            LoadDDLlist();
            ClearText();
            hdnMemberId.Value = "0";
            pnlViewMember.Visible = false;
            pnlEditMember.Visible = true;
            txtMemberCode.Text = MemberMgr.GetNextMemberCode();
            ddlStatus.Enabled = false;
            ScriptManager.GetCurrent(this).SetFocus(txtMemberName.ClientID);
            btnSave.Text = "Save";
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request); RA2: Controller only
            BMMS.Security.PageAccessModule.RequireRole("controller");

            if (PageValidation())
            {
                // Step SX5 (C1): the posted id and choices read as whole numbers before the save; a bad one saves nothing
                if (!Common.TryParseId(hdnMemberId.Value, out int postedMemberId)
                    || !Common.TryParseId(ddlDesignation.SelectedValue, out int postedDesignationId)
                    || !Common.TryParseId(ddlSex.SelectedValue, out int postedSexId)
                    || !Common.TryParseId(ddlState.SelectedValue.Trim(), out int postedStateId)
                    || !Common.TryParseId(ddlStatus.SelectedValue, out int postedStatusId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                MemberMgr myMemberMgr = new MemberMgr();
                MemberBAL myMember = new MemberBAL();
                string sMsg = string.Empty;
                bool keepOpen = false;   // step SX2 (M13)
                bool saved = false;      // step SX10 (G8): the colour from this flag, not from the text
                bool filesNotStored = false; // step SX10 (G8): saved, a file not stored (yellow)
                string photoTemp = null, resumeTemp = null;   // step SX2 (M14): the uploads' temporary files

                try
                {
                    if (btnSave.Text == "Save")
                        myMember.Code = "Save";
                    if (btnSave.Text == "Update")
                        myMember.Code = "Update";

                    myMember.MemberId = postedMemberId;
                    myMember.MemberCode = txtMemberCode.Text.Trim();
                    myMember.MemberName = txtMemberName.Text.Trim();
                    myMember.DesignationId = postedDesignationId;
                    myMember.SexId = postedSexId;
                    myMember.DOB = txtDOB.Text.Trim();
                    myMember.Address1 = txtAddress1.Text.Trim();
                    myMember.Address2 = txtAddress2.Text.Trim();
                    myMember.Address3 = txtAddress3.Text.Trim();
                    myMember.CityName = txtCityName.Text.Trim();
                    myMember.State_Id = postedStateId;
                    myMember.PinCode = txtPinCode.Text.Trim();
                    myMember.DOJ = txtDOJ.Text.Trim();
                    myMember.EmailId = txtEmailId.Text.Trim();
                    myMember.DinNo = txtDinNo.Text.Trim();

                    // Step SX2 (M14): the file names are worked out here (the member code is the page's own, from
                    // GetNextMemberCode on Add, stored by the procedure as given). An uploaded file is first written to
                    // a temporary file beside its place (StageUpload), before the save: if that fails, nothing is saved.
                    // Only after the database has accepted the save does it replace the member's file (CommitUpload);
                    // a refused save removes the temporary file and leaves the member's existing photo and resume as
                    // they were (before, SaveAs ran first and overwrote them).
                    string photoPath = txtPhotoPath.Text.Trim();
                    if (photoPath == string.Empty)
                        photoPath = "~/Files/MemberPhoto/MalePhoto.png";
                    if (fileUploadPhotoPath.HasFile)
                        photoPath = "~/Files/MemberPhoto/" + txtMemberCode.Text + "-Photo.jpg";
                    myMember.PhotoPath = photoPath;

                    string resumePath = txtResumePath.Text.Trim();
                    if (fileUploadReasumePath.HasFile)
                        resumePath = "~/Files/MemberResume/" + txtMemberCode.Text + "-Resume.Doc";
                    myMember.ResumePath = resumePath;

                    myMember.RelievingDate = txtRelievingDate.Text.Trim();
                    myMember.StatusId = postedStatusId;
                    myMember.CreatedOn = System.DateTime.Now;
                    myMember.CreatedBy = Common.SessionUserId();   // step SP3b3: the acting user of a Save, from the session only
                    myMember.UpdatedOn = System.DateTime.Now;
                    myMember.UpdatedBy = Common.SessionUserId();   // step SP3b3: the acting user of an Update, from the session only

                    // Step SX2 (M14): the uploads to their temporary files first; a failure saves nothing
                    if ((fileUploadPhotoPath.HasFile && (photoTemp = StageUpload(fileUploadPhotoPath, photoPath)) == null)
                        || (fileUploadReasumePath.HasFile && (resumeTemp = StageUpload(fileUploadReasumePath, resumePath)) == null))
                    {
                        DiscardUpload(photoTemp);
                        sMsg = UploadNotStoredMessage;
                        keepOpen = true;
                    }
                    else
                    {
                        // Step SP3b3: the procedure checks the session user (Reason 8 or 38: nothing saved, its own message)
                        MeetingChangeResult result = myMemberMgr.AddEditMember(myMember);

                        if (result.Result == 1)
                        {
                            saved = true;
                            sMsg = SaveText.Saved("Member", txtMemberName.Text, btnSave.Text == "Save");   // step SX10 (G8)

                            // Step SX2 (M14): the files now replace the member's, after the database accepted the save. A
                            // replace that fails (rare: the file was already written beside it) leaves the member saved;
                            // the error goes to the error log and the page says so.
                            string notStored = string.Empty;
                            if (photoTemp != null && !CommitUpload(photoTemp, photoPath))
                                notStored = "photo";
                            if (resumeTemp != null && !CommitUpload(resumeTemp, resumePath))
                                notStored = notStored.Length > 0 ? "photo and the resume" : "resume";
                            filesNotStored = notStored.Length > 0;
                            if (notStored.Length > 0)
                                sMsg = "The member was saved, but the " + notStored + " could not be stored. Edit the member, choose the file again and save.";
                        }
                        else
                        {
                            DiscardUpload(photoTemp);
                            DiscardUpload(resumeTemp);

                            sMsg = result.RefusalMessage(false);
                            keepOpen = result.Reason != MeetingChangeReason.NotFound;

                            // Step SX2 (M13): the browser does not keep a chosen file after the postback
                            if (keepOpen && (fileUploadPhotoPath.HasFile || fileUploadReasumePath.HasFile))
                                sMsg += " Choose the file again before you save.";
                        }
                    }
                }
                catch (System.Threading.ThreadAbortException)
                {
                    throw;
                }
                catch (Exception ex)
                {
                    DiscardUpload(photoTemp);   // step SX2 (M14): no temporary file stays after an error
                    DiscardUpload(resumeTemp);
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myMemberMgr = null;
                    myMember = null;
                }

                MsgDisplay(sMsg, !saved ? MessageKind.Error : filesNotStored ? MessageKind.Warning : MessageKind.Success);   // step SX10 (G8)

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. Only an Update of a row that no longer exists (Reason 4) closes it and reloads the list.
                if (keepOpen)
                    return;

                pnlViewMember.Visible = true;
                pnlEditMember.Visible = false;
                LoadMember();
            }
        }
        #endregion

        #region Uploads (step SX2, M14)
        // Step SX10 (W1): "your Admin" (a Controller page)
        private const string UploadNotStoredMessage = "Nothing was saved. The chosen file could not be stored on the server. "
            + "Choose the file again and save. If it happens again, tell your Admin.";

        // Writes the upload to a temporary file beside its place ("<file>.upload-<guid>.tmp"); returns its full path,
        // or null when it fails (the error goes to the error log)
        private string StageUpload(FileUpload upload, string virtualPath)
        {
            string temp = MapPath(virtualPath) + ".upload-" + Guid.NewGuid().ToString("N") + ".tmp";
            try
            {
                upload.SaveAs(temp);
                return temp;
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "StageUpload", ex.ToString());
                DiscardUpload(temp);
                return null;
            }
        }

        // Replaces the member's file with the temporary one; false when it fails (the error goes to the error log)
        private bool CommitUpload(string temp, string virtualPath)
        {
            try
            {
                System.IO.File.Copy(temp, MapPath(virtualPath), true);
                return true;
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "CommitUpload", ex.ToString());
                return false;
            }
            finally
            {
                DiscardUpload(temp);
            }
        }

        // Removes a temporary file. A delete that fails is written to the error log and leaves the .tmp file in the
        // folder (no row points to it; it can be deleted by hand)
        private void DiscardUpload(string temp)
        {
            if (temp == null)
                return;
            try
            {
                if (System.IO.File.Exists(temp))
                    System.IO.File.Delete(temp);
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "DiscardUpload", ex.ToString());
            }
        }
        #endregion

        #region PageValidation
        private bool PageValidation()
        {
            if (txtDOB.Text != string.Empty && txtDOJ.Text != string.Empty)
            {
                DateTime dob = Convert.ToDateTime(txtDOB.Text.Trim());
                DateTime doj = Convert.ToDateTime(txtDOJ.Text.Trim());

                if (dob >= System.DateTime.Now)
                {
                    MsgDisplay("Date of Birth should not be greater than current date");
                    ScriptManager.GetCurrent(this).SetFocus(imgDOB.ClientID);
                    return false;
                }
                else if (doj > System.DateTime.Now)
                {
                    MsgDisplay("Date of Join should not be greater than current date");
                    ScriptManager.GetCurrent(this).SetFocus(imgDOJ.ClientID);
                    return false;
                }
                else if (doj <= dob)
                {
                    MsgDisplay("Date of Join should be greater than Date of Birth");
                    ScriptManager.GetCurrent(this).SetFocus(imgDOJ.ClientID);
                    return false;
                }
            }

            if (txtDOJ.Text != string.Empty && txtRelievingDate.Text != string.Empty)
            {
                DateTime doj = Convert.ToDateTime(txtDOJ.Text.Trim());
                DateTime dor = Convert.ToDateTime(txtRelievingDate.Text.Trim());

                if (dor <= doj)
                {
                    MsgDisplay("Date of Relieving should be greater than Date of Join");
                    ScriptManager.GetCurrent(this).SetFocus(imgRelievingDate.ClientID);
                    return false;
                }
            }

            return true;
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewMember.Visible = true;
            pnlEditMember.Visible = false;
        }
        #endregion

        #region grvMember_RowCommand
        protected void grvMember_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            // Step SP3a: checked again before the row command (Delete among them), outside any try (RequireRole ends the request); RA2: Controller only
            BMMS.Security.PageAccessModule.RequireRole("controller");

            try
            {
                if (e.CommandName == "EditRec")
                {
                    int MemberId = Convert.ToInt32(e.CommandArgument);

                    pnlViewMember.Visible = false;
                    pnlEditMember.Visible = true;
                    LoadDDLlist();
                    MemberBAL myMember = new MemberBAL();
                    myMember = MemberMgr.GetMemberByMemberId(MemberId);

                    hdnMemberId.Value = myMember.MemberId.ToString();
                    txtMemberCode.Text = myMember.MemberCode;
                    txtMemberName.Text = myMember.MemberName;
                    ddlSex.Text = myMember.SexId.ToString();
                    ddlDesignation.Text = myMember.DesignationId.ToString();
                    txtDOB.Text = myMember.DOB;
                    txtAddress1.Text = myMember.Address1;
                    txtAddress2.Text = myMember.Address2;
                    txtAddress3.Text = myMember.Address3;
                    txtCityName.Text = myMember.CityName;
                    ddlState.Text = myMember.State_Id.ToString();
                    txtPinCode.Text = myMember.PinCode;
                    txtDOJ.Text = myMember.DOJ;
                    txtEmailId.Text = myMember.EmailId;
                    txtDinNo.Text = myMember.DinNo;
                    txtPhotoPath.Text = myMember.PhotoPath;
                    txtResumePath.Text = myMember.ResumePath;
                    txtRelievingDate.Text = myMember.RelievingDate;
                    ddlStatus.Enabled = true;
                    ddlStatus.Text = myMember.StatusId.ToString();

                    ScriptManager.GetCurrent(this).SetFocus(txtMemberName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int MemberId = Convert.ToInt32(e.CommandArgument);

                    try
                    {
                        // Step SP3b3: the procedure checks the session user (Reason 8 or 38), then the references (21)
                        MeetingChangeResult Result = MemberMgr.DeleteMemberByMemberId(MemberId, Common.SessionUserId());

                        if (Result.Result == 1)
                            MsgDisplay(GridDelete.DeletedMessage("Member", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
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
                        MsgDisplay(GridDelete.FailedMessage("member"));
                    }
                    LoadMember();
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
            txtMemberCode.Text = string.Empty;
            txtMemberName.Text = string.Empty;
            ddlSex.Text = "0";
            ddlDesignation.Text = "0";
            txtDOB.Text = string.Empty;
            txtAddress1.Text = string.Empty;
            txtAddress2.Text = string.Empty;
            txtAddress3.Text = string.Empty;
            txtCityName.Text = string.Empty;
            ddlState.Text = "0";
            txtPinCode.Text = string.Empty;
            txtDOJ.Text = string.Empty;
            txtEmailId.Text = string.Empty;
            txtDinNo.Text = string.Empty;
            txtPhotoPath.Text = string.Empty;
            txtResumePath.Text = string.Empty;
            txtRelievingDate.Text = string.Empty;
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

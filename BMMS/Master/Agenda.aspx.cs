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
using BMMS.Controls;
using BMMSBAL;

namespace BMMS.Master
{
    public partial class Agenda : System.Web.UI.Page
    {
        private string className = "Agenda";

        // A new item only up to the whole meeting date (step M4, the rule of step M1)
        private const string MeetingDatePassedMessage = "The meeting date has passed, so agenda items can no longer be added to this meeting.";

        // Edit, Update and Delete of an item only up to the whole meeting date, for every role (step M5)
        private const string ItemMeetingDatePassedMessage = "The meeting date has passed, so agenda items can no longer be edited or deleted.";

        // The item is saved before the mail goes out (step M2); the mail error itself is in the error log
        // Step N2: a saved attachment or agenda text name that is not a plain file name
        private const string FileNameNotValidMessage = "An attached file name is not valid. Remove the file and attach it again.";

        // Step N2: the agenda text file name the server set (Edit or upload), not the posted text box
        private const string AgendaTextPathKey = "AgendaTextPath";

        private const string MailNotSentMessage ="The agenda item was saved, but the mail could not be sent.";   // step SX10 (W2, D1): the notes, then ErrorEnding.TellAdmin, follow

        // Step ML1: the update mail failed (or step 37 is not installed); the Update itself is saved
        private const string UpdateMailNotSentMessage = "The agenda item was updated, but the mail could not be sent. If it happens again, tell your Admin.";   // step SX10 (W2, D1)

        // Step C2: Edit and Update by the rule of the list (BMMS-Fix-ManagerDepartment-Step33.sql); Delete for the
        // Controller only. Nothing is opened, saved or deleted on a refusal.
        private const string ItemNotOwnMessage = "You can open only the agenda items you entered.";
        // Step UD1c (owner answer 4): "departments", a Manager may have several
        private const string ItemNotInDepartmentMessage = "You can open only the agenda items of your departments and the items you entered.";
        private const string DeleteControllerOnlyMessage = "Only the Controller can delete agenda items. Nothing was deleted.";

        // Step C2: a new item of a User or Manager takes the department from the user master, read at Save
        private const string DepartmentMismatchMessage = "The department does not match your department. Nothing was saved.";

        // Step SX3 (A5): early help for a Manager without an active department; Save still refuses (Reason 30)
        private const string NoActiveDepartmentNote = "You have no active department, so you cannot add agenda items. Ask your Admin to activate your department, or to give you another one in User Master.";

        // Step SX3 (A2): the message on screen is about the committee or meeting chosen before (an Add or Edit refusal),
        // so a new choice clears it; every other message (Save, Update, Delete results) stays
        private const string ChoiceMessageKey = "MsgChoiceBound";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("controller", "manager", "user");

            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadDDLlist();
                LoadListDepartments();   // step SX3: also the note about the user (A2, A5)
                LoadSubjectType();
                LoadCommittee();
            }
            else
                RefreshManagerNote();   // step SX10 (G7)
        }
        #endregion

        #region Manager's departments (step UD1c)
        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): a Manager's departments, read from the database on every call
        // (spr_GetManagerDepartments: fn_ManagerDepartments, home first; IsHome, IsActive); empty for another role.
        private DataTable ManagerDepartments()
        {
            int reason;
            return ManagerDepartments(out reason);
        }

        // Reason 0 when read; 8 (session no longer valid) or 4 (no longer a Manager), then an empty table
        private DataTable ManagerDepartments(out int Reason)
        {
            DataTable dt = DepartmentMgr.GetManagerDepartments(int.Parse(Session["UserId"].ToString()), out Reason);
            return Reason == 0 && dt != null ? dt : new DataTable();
        }

        // Step UD1c review: the departments could not be read; the page says so instead of an empty choice
        private static string DepartmentsRefusedMessage(int Reason)
        {
            return Reason == 8 ? "Your session is no longer valid. Please log in again."
                               : "Your departments could not be read: you may no longer be a Manager. Reload the page.";
        }

        private static bool ListsDepartment(DataTable Departments, int DepartmentId, bool ActiveOnly)
        {
            foreach (DataRow row in Departments.Rows)
                if (Convert.ToInt32(row["DepartmentId"]) == DepartmentId && (!ActiveOnly || Convert.ToBoolean(row["IsActive"])))
                    return true;
            return false;
        }

        private static string DepartmentNameOf(DataTable Departments, int DepartmentId)
        {
            foreach (DataRow row in Departments.Rows)
                if (Convert.ToInt32(row["DepartmentId"]) == DepartmentId)
                    return Convert.ToString(row["DepartmentName"]);
            return string.Empty;
        }

        // The list filter of a Manager: "All my departments" (0), then his departments (home marked, an inactive one marked)
        private void LoadListDepartments()
        {
            pnlListDepartment.Visible = Session["RoleCode"].ToString() == "manager";
            if (!pnlListDepartment.Visible)
                return;

            int reason;
            DataTable dtMine = ManagerDepartments(out reason);
            if (reason != 0)
            {
                // Step SX3 (A2): a note of its own, kept while the committee or the meeting changes (Add stays disabled)
                ShowPageNote(DepartmentsRefusedMessage(reason));
                btnAdd.Enabled = false;
            }
            else
            {
                // Step SX3 (A5): no active department: said when the page opens; Add stays, Save refuses as before
                bool anyActive = false;
                foreach (DataRow row in dtMine.Rows)
                    if (Convert.ToBoolean(row["IsActive"]))
                        anyActive = true;
                if (!anyActive)
                    ShowPageNote(NoActiveDepartmentNote);
            }

            ddlListDepartment.Items.Clear();
            ddlListDepartment.Items.Add(new ListItem(DepartmentMgr.AllMyDepartmentsText, "0"));
            foreach (DataRow row in dtMine.Rows)
                ddlListDepartment.Items.Add(new ListItem(DepartmentMgr.ManagerDepartmentText(row), Convert.ToString(row["DepartmentId"])));
            ddlListDepartment.SelectedIndex = 0;
        }

        // Step SX10 (G7): on every postback (Add, Save, a change of committee, meeting or filter) the departments are read
        // again: the "no active department" note is shown or cleared by that read, and the "(inactive)" marks of the list
        // filter follow it. Before, the note decided when the page opened stayed (ViewState) until the page was opened
        // again. The refusal note of a failed read is kept, as at page open (also while Add stays disabled by it); a read
        // that throws goes to the error log and leaves the note and the marks as they are, so the postback's own work
        // goes on. Save checks the department itself as before.
        private void RefreshManagerNote()
        {
            if (!pnlListDepartment.Visible || !btnAdd.Enabled)
                return;

            int reason;
            DataTable dtMine;
            try
            {
                dtMine = ManagerDepartments(out reason);
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "RefreshManagerNote", ex.ToString());
                return;
            }
            if (reason != 0)
            {
                ShowPageNote(DepartmentsRefusedMessage(reason));
                btnAdd.Enabled = false;
                return;
            }

            bool anyActive = false;
            foreach (DataRow row in dtMine.Rows)
                if (Convert.ToBoolean(row["IsActive"]))
                    anyActive = true;
            if (anyActive)
                HidePageNote();
            else
                ShowPageNote(NoActiveDepartmentNote);
            DepartmentMgr.RefreshManagerDepartmentTexts(ddlListDepartment, dtMine);
        }

        // The department chosen in the list filter; 0 = all (also for every other role)
        private int ListDepartmentId()
        {
            int departmentId;
            if (!pnlListDepartment.Visible || ddlListDepartment.SelectedItem == null
                || !int.TryParse(ddlListDepartment.SelectedValue, out departmentId) || departmentId < 0)
                return 0;
            return departmentId;
        }

        protected void ddlListDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                ClearChoiceMessage();   // step SX3 (A2)
                LoadAgenda();
                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "ddlListDepartment_SelectedIndexChanged", ex);
            }
        }
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            FileUploadAgendaText.Attributes.Add("onchange", "javascript:return UploadClick('" + btnAddAgentaText.ClientID + "')");
            fuAttachment.Attributes.Add("onchange", "javascript:return UploadClick('" + btnAddFile.ClientID + "')");

            btnSave.Attributes.Add("onclick", "return AgendaValidation()");
            ddlSubjectType.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtShortText.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            //txtShortText.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtShortText.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region LoadDDLlist
        private void LoadDDLlist()
        {
            try
            {
                DataTable dtDept = DepartmentMgr.GetDepartmentList(1);

                pnlDepartment.Visible = true;

                Common.LoadDropdownlist(ddlDepartment, dtDept, "DepartmentName", "DepartmentId", true);

                pnlDepartment.Visible = false;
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

        #region ddlCommittee_SelectedIndexChanged
        protected void ddlCommittee_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                ClearChoiceMessage();   // step SX3 (A2)
                int CommitteeId = int.Parse(ddlCommittee.SelectedValue.ToString());
                DataTable dtNextMeeting = new DataTable();

                switch (Session["RoleCode"].ToString())
                {
                    case "controller":
                        dtNextMeeting = MeetingMgr.GetMeetingForController(CommitteeId);
                        break;
                    default:
                        dtNextMeeting = MeetingMgr.GetMeetingForUsers(CommitteeId);
                        break;
                }


                Common.LoadDropdownlist(ddlMeeting, dtNextMeeting, "MeetingNo", "MeetingId", false);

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

        #region ddlMeeting_SelectedIndexChanged
        protected void ddlMeeting_SelectedIndexChanged(object sender, EventArgs e)
        {
            try
            {
                ClearChoiceMessage();   // step SX3 (A2)

                LoadAgenda();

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

        #region LoadSubjectType
        private void LoadSubjectType()
        {
            try
            {
                DataTable dtSubjectType = new DataTable();
                dtSubjectType = SubjectTypeMgr.GetSubjectTypeList();

                Common.LoadDropdownlist(ddlSubjectType, dtSubjectType, "SubjectTypeName", "SubjectTypeId", true);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadSubjectType", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region LoadCommittee
        private void LoadCommittee()
        {
            pnlViewAgenda.Visible = true;
            pnlEditAgenda.Visible = false;

            try
            {
                DataTable dtCommittee = new DataTable();
                dtCommittee = CommitteeMgr.GetCommitteeList(1);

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


        #region LoadAgenda
        private void LoadAgenda()
        {
            int MeetingId = 0;
            // Step SX5 (C1): a meeting value that is not a whole number is read as no meeting chosen
            if (ddlMeeting.Items.Count > 0 && !Common.TryParseId(ddlMeeting.SelectedValue, out MeetingId))
                MeetingId = 0;

            int UserId = int.Parse(Session["UserId"].ToString());

            DataTable dtAgenda = new DataTable();

            switch (Session["RoleCode"].ToString())
            {
                case "controller":
                    dtAgenda = AgendaMgr.GetAgendaByMeetingId(MeetingId);
                    break;
                default:
                    // Step UD1c: a Manager's list filter; the procedure reads his departments itself
                    dtAgenda = AgendaMgr.GetAgendaByMeetingIdDeptId(MeetingId, UserId, ListDepartmentId());
                    break;
            }

            ViewState["dtAgenda"] = dtAgenda;
        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            grvAgenda.DataSource = (DataTable)ViewState["dtAgenda"];
            grvAgenda.DataBind();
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

        #region grvAgenda_RowCommand
        protected void grvAgenda_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());
                int ActingUserId = int.Parse(Session["UserId"].ToString());

                // Finalized agenda: only the Controller, with the System Settings option on, until the
                // minutes are finalized (BMMS-Fix-MeetingLocks-Step16.sql)
                MeetingChangeResult agendaLock = AgendaMgr.GetAgendaLock(MeetingId, ActingUserId);

                if (agendaLock.Result != 1)
                {
                    MsgDisplayChoice(agendaLock.RefusalMessage());   // step SX3 (A2): about this meeting
                    ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                }
                else
                {
                    if (e.CommandName == "EditRec")
                    {

                        int AgendaId = Convert.ToInt32(e.CommandArgument);

                        DataTable dtAgendaEdit = new DataTable();
                        dtAgendaEdit = AgendaMgr.GetAgendaByAgendaId(AgendaId);


                        string accessMsg = dtAgendaEdit.Rows.Count > 0 ? CheckItemAccess(dtAgendaEdit.Rows[0]) : "Success";

                        if (accessMsg != "Success")
                        {
                            // Step C2: not an item of this user's list; the form is not opened
                            MsgDisplayChoice(accessMsg);
                            ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                        }
                        else if (dtAgendaEdit.Rows.Count > 0 && !MeetingMgr.IsMeetingOpenForChange(dtAgendaEdit.Rows[0]["MeetingDate"], Common.BusinessToday()))
                        {
                            // Every role; Update checks again (step M5)
                            MsgDisplayChoice(ItemMeetingDatePassedMessage);
                            ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                        }
                        else if ((Session["RoleCode"].ToString() == "user" || Session["RoleCode"].ToString() == "manager") &&
                            (dtAgendaEdit.Rows[0]["ControllerApprovedStatus"].ToString() == "Approved" ||
                            dtAgendaEdit.Rows[0]["ControllerApprovedStatus"].ToString() == "Rejected"))
                        {
                            if (dtAgendaEdit.Rows[0]["MgrApprovedStatus"].ToString() == "Rejected")
                            {
                                MsgDisplayChoice("This Agenda was " + HttpUtility.HtmlEncode(dtAgendaEdit.Rows[0]["MgrApprovedStatus"].ToString()) + " by Manager");
                                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                            }
                            else
                            {
                                MsgDisplayChoice("This Agenda was " + HttpUtility.HtmlEncode(dtAgendaEdit.Rows[0]["ControllerApprovedStatus"].ToString()) + " by Controller");
                                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                            }
                        }
                        else if (Session["RoleCode"].ToString() == "user" &&
                                (dtAgendaEdit.Rows[0]["MgrApprovedStatus"].ToString() == "Approved" ||
                                dtAgendaEdit.Rows[0]["MgrApprovedStatus"].ToString() == "Rejected"))
                        {
                            MsgDisplayChoice("This Agenda was " + HttpUtility.HtmlEncode(dtAgendaEdit.Rows[0]["MgrApprovedStatus"].ToString()) + " by Manager");
                            ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                        }
                        else
                        {
                            pnlViewAgenda.Visible = false;
                            pnlEditAgenda.Visible = true;

                            txtAgendaNo.Text = dtAgendaEdit.Rows[0]["AgendaNo"].ToString();
                            txtSubjectNo.Text = AgendaMgr.SubjectNoText(dtAgendaEdit.Rows[0]["SubjectNo"]);   // step SX3 (A1): an old 0 shows blank
                            hdnAgendaId.Value = dtAgendaEdit.Rows[0]["AgendaId"].ToString();
                            txtCommittee.Text = dtAgendaEdit.Rows[0]["CommitteeName"].ToString();
                            hdnCommitteeId.Value = dtAgendaEdit.Rows[0]["CommitteeId"].ToString();
                            txtMeetingNo.Text = dtAgendaEdit.Rows[0]["MeetingNo"].ToString();
                            hdnMeetingId.Value = dtAgendaEdit.Rows[0]["MeetingId"].ToString();
                            txtDateOfMeeting.Text = FormatDate(dtAgendaEdit.Rows[0]["MeetingDate"]);   // a meeting with no date is open (step M5)


                            if (Session["RoleCode"].ToString() == "controller")
                            {
                                pnlDepartment.Visible = true;
                                txtDepartment.Visible = false;
                                ddlDepartment.Text = dtAgendaEdit.Rows[0]["DepartmentId"].ToString();
                            }
                            else
                            {
                                pnlDepartment.Visible = false;
                                txtDepartment.Visible = true;
                                txtDepartment.Text = dtAgendaEdit.Rows[0]["DepartmentName"].ToString();
                            }

                            hdnDepartmentId.Value = dtAgendaEdit.Rows[0]["DepartmentId"].ToString();
                            ddlSubjectType.Text = dtAgendaEdit.Rows[0]["SubjectTypeId"].ToString();
                            txtShortText.Text = dtAgendaEdit.Rows[0]["ShortText"].ToString();
                            rdoAgendaType.Text = dtAgendaEdit.Rows[0]["AgendaType"].ToString();

                            if (dtAgendaEdit.Rows[0]["AgendaType"].ToString() == "Entry")
                            {
                                ftxtAgendaText.Visible = true;
                                aAgendaText.Visible = false;
                                pnlUploadAgendaText.Visible = false;
                            }
                            else
                            {
                                ftxtAgendaText.Visible = false;
                                aAgendaText.Visible = true;
                                pnlUploadAgendaText.Visible = true;
                                aAgendaText.Attributes.Add("href", "../Files/AgendaText/" + Uri.EscapeDataString(dtAgendaEdit.Rows[0]["AgendaTextPath"].ToString()));
                            }

                            ftxtAgendaText.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["AgendaText"].ToString());
                            txtAgendaTextPath.Text = dtAgendaEdit.Rows[0]["AgendaTextPath"].ToString();
                            ViewState[AgendaTextPathKey] = txtAgendaTextPath.Text;
                            ftxtProposedResolution.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["ProposedResolution"].ToString());

                            string[] attFiles = dtAgendaEdit.Rows[0]["FilePath"].ToString().Split(',');
                            DataTable dtAttFiles = new DataTable();
                            dtAttFiles.Columns.Add("FilePathOrg");
                            dtAttFiles.Columns.Add("FilePath");
                            dtAttFiles.Columns.Add("DisplayName");

                            for (int i = 0; i < attFiles.Length; i++)
                            {
                                if (attFiles[i].ToString() != string.Empty)
                                {
                                    DataRow dr = dtAttFiles.NewRow();
                                    dr["FilePathOrg"] = attFiles[i].ToString();
                                    dr["FilePath"] = "../Files/AgendaAttach/" + Uri.EscapeDataString(attFiles[i].ToString());
                                    dr["DisplayName"] = attFiles[i].ToString();
                                    dtAttFiles.Rows.Add(dr);
                                }
                            }

                            ViewState["dtAttFiles"] = dtAttFiles;

                            grvAttachedFiles.DataSource = dtAttFiles;
                            grvAttachedFiles.DataBind();

                            if (Session["RoleCode"].ToString() == "user")
                            {
                                pnlManagerComments.Visible = false;
                                pnlControllerComments.Visible = false;
                                txtSubjectNo.ReadOnly = true;
                            }

                            if (Session["RoleCode"].ToString() == "manager")
                            {
                                pnlManagerComments.Visible = true;
                                pnlControllerComments.Visible = false;
                                txtSubjectNo.ReadOnly = true;
                                ftxtManagerComments.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["MgrComments"].ToString());
                            }

                            if (Session["RoleCode"].ToString() == "controller")
                            {
                                pnlManagerComments.Visible = true;
                                pnlControllerComments.Visible = true;
                                
                                // Step N5: the number of a Controller-approved item cannot be changed.
                                // Step SX3 (A1, Gate B): editable or not is decided by the STORED value, as before SX3
                                // (an old 0 shows blank but stays editable); the box only shows it blank
                                if (dtAgendaEdit.Rows[0]["ControllerApprovedStatus"].ToString() == "Approved")
                                    txtSubjectNo.ReadOnly = true;
                                else if (Convert.ToString(dtAgendaEdit.Rows[0]["SubjectNo"]).Trim() != string.Empty)
                                    txtSubjectNo.ReadOnly = false;
                                else
                                    txtSubjectNo.ReadOnly = true;

                                ftxtManagerComments.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["MgrComments"].ToString());
                                ftxtControllerComments.Text = HtmlCleaner.Clean(dtAgendaEdit.Rows[0]["ControllerComments"].ToString());
                            }

                            ApplyCommentRoles();   // step C1
                            ShowCommentCaptions(dtAgendaEdit.Rows[0]);   // step UN4



                            ScriptManager.GetCurrent(this).SetFocus(txtShortText.ClientID);
                            btnSave.Text = "Update";
                            MsgHide();
                        }

                    }
                    if (e.CommandName == "DeleteRec")
                    {
                        int AgendaId = Convert.ToInt32(e.CommandArgument);

                        if (Session["RoleCode"].ToString() != "controller")
                        {
                            // Step C2: the button is shown to the Controller only; a forged post is refused here
                            MsgDisplay(DeleteControllerOnlyMessage);
                        }
                        else if (!IsItemMeetingOpen(AgendaId))
                        {
                            // Every role; nothing is deleted (step M5)
                            MsgDisplay(ItemMeetingDatePassedMessage);
                        }
                        else
                        {
                            try
                            {
                                // Step SX10 (W3): the Agenda No for the message, read before the delete ("" when it cannot be read)
                                string deletedAgendaNo = DeletedItemAgendaNo(AgendaId);

                                MeetingChangeResult deleteResult = AgendaMgr.DeleteAgendaByAgendaId(AgendaId, Common.SessionUserId());   // step SP3b2


                                /// Subject no auto regeneration based on Department

                                //DataTable dt = AgendaMgr.GetAgendaApprovedByMeetingId(MeetingId, -1);

                                //for (int i = 0; i < dt.Rows.Count; i++)
                                //{
                                //    int AgendaIdTemp = int.Parse(dt.Rows[i]["AgendaId"].ToString());
                                //    int SubjectNo = i + 1;
                                //    AgendaMgr.UpdateSubjectNoByAgendaId(AgendaIdTemp, SubjectNo);
                                //}

                                // Step SP3b2: the procedure's meeting-date refusal (Reason 20) in the page's words; Reason 38 "Nothing was deleted"
                                // Step SX10 (W3): the masters' success colour, naming the Agenda No (HTML-encoded: InnerHtml)
                                MsgDisplay(deleteResult.Result == 1 ? DeletedMessage(deletedAgendaNo)
                                           : deleteResult.Reason == MeetingChangeReason.MeetingDatePassed ? ItemMeetingDatePassedMessage
                                           : deleteResult.RefusalMessage(true), deleteResult.Result == 1 ? MessageKind.Success : MessageKind.Warning);
                            }
                            // Step SX10 (owner C1): spr_DeleteAgendaByAgendaId deletes the item's alerts, action items and
                            // minutes itself (the rest cascades), so no "in use" conflict reaches this catch today. A
                            // foreign-key conflict (547) that a later table could add still gets the "in use" text, as on
                            // the masters; every other error is a true error and gets GridDelete.FailedMessage.
                            catch (System.Data.SqlClient.SqlException ex) when (ex.Number == 547)
                            {
                                Utilities.WriteErrorLog(className, "grvAgenda_RowCommand", ex.ToString());
                                MsgDisplay(Common.GetAppSetting("delete_reference"));
                            }
                            catch (Exception ex)
                            {
                                Utilities.WriteErrorLog(className, "grvAgenda_RowCommand", ex.ToString());
                                MsgDisplay(GridDelete.FailedMessage("agenda item"));
                            }
                        }

                        LoadAgenda();
                        BindGridView();
                    }
                }
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvBranchDetails_RowCommand", ex);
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


        #region btnAdd_Click
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            MsgHide();
            if (ddlCommittee.Text == "0")
            {
                MsgDisplayChoice("Choose a Committee Name, then press Add.");   // step SX3 (A2): Add refusals are about the choice; SX10 (G1) wording
                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
            }
            else if (ddlMeeting.Items.Count <= 0)
            {
                MsgDisplayChoice("No new meeting available for this Committee");
                ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
            }
            else
            {
                int CommitteeId = int.Parse(ddlCommittee.SelectedValue);
                int MeetingId = int.Parse(ddlMeeting.SelectedValue.ToString());

                // Same rule as the agenda procedures (BMMS-Fix-MeetingLocks-Step16.sql)
                MeetingChangeResult agendaLock = AgendaMgr.GetAgendaLock(MeetingId, int.Parse(Session["UserId"].ToString()));

                DataTable dtMeeting = new DataTable();
                dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);

                if (agendaLock.Result != 1)
                {
                    MsgDisplayChoice(agendaLock.RefusalMessage());
                    ScriptManager.GetCurrent(this).SetFocus(ddlCommittee.ClientID);
                }
                else if (!MeetingMgr.IsMeetingOpenForChange(dtMeeting.Rows[0]["MeetingDate"], Common.BusinessToday()))
                {
                    // The Agenda Submission Date blocks nothing; Save checks the meeting date again (step M4)
                    MsgDisplayChoice(MeetingDatePassedMessage);
                    ScriptManager.GetCurrent(this).SetFocus(ddlMeeting.ClientID);
                }
                else
                {
                    ClearText();

                    pnlViewAgenda.Visible = false;
                    pnlEditAgenda.Visible = true;

                    string nextAgendaNo = AgendaMgr.GetNextAgendaNo(CommitteeId, MeetingId);

                    txtAgendaNo.Text = nextAgendaNo;
                    txtSubjectNo.Text = string.Empty;
                    txtCommittee.Text = ddlCommittee.SelectedItem.Text.ToString();
                    hdnCommitteeId.Value = ddlCommittee.SelectedValue;
                    txtMeetingNo.Text  = ddlMeeting.SelectedItem.Text;
                    hdnMeetingId.Value = ddlMeeting.SelectedValue;
                    txtDateOfMeeting.Text = FormatDate(dtMeeting.Rows[0]["MeetingDate"]);   // a meeting with no date is open (step M4)

                    UserBAL userBal = new UserBAL();
                    userBal = UserMgr.GetUserByUserId(int.Parse(Session["UserId"].ToString()));

                    if (Session["RoleCode"].ToString() == "controller")
                    {
                        pnlDepartment.Visible = true;
                        txtDepartment.Visible = false;
                        hdnDepartmentId.Value = string.Empty;
                        ddlDepartment.SelectedIndex = 0;
                        txtSubjectNo.ReadOnly = false;
                        pnlManagerComments.Visible = false;
                        pnlControllerComments.Visible = true;
                    }
                    if (Session["RoleCode"].ToString() == "manager")
                    {
                        // Step UD1c: a Manager with several active departments chooses one (his home department first and
                        // chosen); with one it is fixed. Save checks the department again (and spr_AddEditAgendaByManager:
                        // Reason 30). A Manager without an active department keeps the home department, which Save refuses.
                        int departmentReason;
                        DataTable dtMine = ManagerDepartments(out departmentReason);
                        if (departmentReason != 0)
                        {
                            // Step UD1c review: nothing to offer; the form is not opened
                            MsgDisplayChoice(DepartmentsRefusedMessage(departmentReason));
                            pnlViewAgenda.Visible = true;
                            pnlEditAgenda.Visible = false;
                            return;
                        }
                        DataTable dtActive = dtMine.Clone();
                        foreach (DataRow row in dtMine.Rows)
                            if (Convert.ToBoolean(row["IsActive"]))
                                dtActive.ImportRow(row);

                        if (dtActive.Rows.Count > 1)
                        {
                            pnlDepartment.Visible = true;
                            txtDepartment.Visible = false;
                            ddlDepartment.Items.Clear();
                            foreach (DataRow row in dtActive.Rows)
                                ddlDepartment.Items.Add(new ListItem(DepartmentMgr.ManagerDepartmentText(row), Convert.ToString(row["DepartmentId"])));
                            ddlDepartment.SelectedIndex = 0;
                            hdnDepartmentId.Value = ddlDepartment.SelectedValue;
                        }
                        else
                        {
                            pnlDepartment.Visible = false;
                            txtDepartment.Visible = true;
                            txtDepartment.Text = dtActive.Rows.Count == 1 ? Convert.ToString(dtActive.Rows[0]["DepartmentName"]) : userBal.DepartmentName.ToString();
                            hdnDepartmentId.Value = dtActive.Rows.Count == 1 ? Convert.ToString(dtActive.Rows[0]["DepartmentId"]) : userBal.DepartmentId.ToString();
                        }
                        txtSubjectNo.ReadOnly = true;
                        pnlControllerComments.Visible = false;
                        pnlManagerComments.Visible = true;
                    }
                    if (Session["RoleCode"].ToString() == "user")
                    {
                        pnlManagerComments.Visible = false;
                        pnlControllerComments.Visible = false;
                        pnlDepartment.Visible = false;
                        txtDepartment.Visible = true;
                        txtDepartment.Text = userBal.DepartmentName.ToString();
                        hdnDepartmentId.Value = userBal.DepartmentId.ToString();
                        txtSubjectNo.ReadOnly = true;
                    }

                    txtShortText.Text = string.Empty;
                    rdoAgendaType.Text = "Entry";
                    aAgendaText.Visible = false;
                    pnlUploadAgendaText.Visible = false;
                    ftxtAgendaText.Text = string.Empty;
                    ftxtProposedResolution.Text = string.Empty;
                    ftxtControllerComments.Text = string.Empty;
                    ftxtManagerComments.Text = string.Empty;
                    ApplyCommentRoles();   // step C1
                    ShowCommentCaptions(null);   // step UN4: a new item has no who and when

                    ViewState["dtAttFiles"] = null;

                    // Step N2: a new item starts without an agenda text file (before, the name of an item opened
                    // earlier stayed in the hidden box)
                    ViewState[AgendaTextPathKey] = string.Empty;
                    txtAgendaTextPath.Text = string.Empty;

                    DataTable dtAttFiles = new DataTable();
                    dtAttFiles.Columns.Add("FilePathOrg");
                    dtAttFiles.Columns.Add("FilePath");
                    dtAttFiles.Columns.Add("DisplayName");

                    grvAttachedFiles.DataSource = dtAttFiles;
                    grvAttachedFiles.DataBind();

                    hdnAgendaId.Value = "0";
                    ScriptManager.GetCurrent(this).SetFocus(ddlSubjectType.ClientID);
                    btnSave.Text = "Save";
                }
            }

        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Step A2a: rich text over the limit (Web.config): nothing is saved
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            if (PageValidation())
            {
                // Step SX5 (C1): the posted ids read as whole numbers before the save; a bad one saves nothing
                if (!Common.TryParseId(hdnAgendaId.Value, out int postedAgendaId)
                    || !Common.TryParseId(hdnCommitteeId.Value, out int postedCommitteeId)
                    || !Common.TryParseId(ddlMeeting.SelectedValue, out int postedMeetingId)
                    || !Common.TryParseId(ddlSubjectType.SelectedValue, out int postedSubjectTypeId))
                {
                    MsgDisplay(Common.FormNotValidMessage);
                    return;
                }

                AgendaMgr myAgendaMgr = new AgendaMgr();
                AgendaBAL myAgenda = new AgendaBAL();
                string sMsg = string.Empty;
                bool saved = false;
                bool mailFailed = false;
                string submissionNotice = string.Empty;
                bool sentToControllerNote = false;   // step UD1b: the user's new item went to the Controller (no active Manager)
                bool mailToControllers = false;      // step SX3 (A24): the new item's mail was meant for the Controllers
                bool noControllerMail = false;       // step SX3 (A24): ... and none of them has a valid address

                try
                {
                    if (btnSave.Text == "Save")
                        myAgenda.Code = "Save";
                    if (btnSave.Text == "Update")
                        myAgenda.Code = "Update";

                    myAgenda.AgendaId = postedAgendaId;
                    myAgenda.AgendaNo = txtAgendaNo.Text.Trim();

                    myAgenda.SubjectNo = txtSubjectNo.Text.Trim();

                    // Step C1: the comments as saved now (empty on a new item); the column of another role is
                    // written back unchanged
                    string savedMgrComments = string.Empty;
                    string savedControllerComments = string.Empty;

                    // Step N5, Update, every role: a Controller-approved item always keeps its saved Subject No,
                    // whatever was posted (also when it was approved after this form was opened). For other
                    // items an empty box keeps the saved value (NULL stays NULL, an old 0 stays 0); a typed number is used.
                    if (btnSave.Text == "Update")
                    {
                        DataTable dtSaved = AgendaMgr.GetAgendaByAgendaId(myAgenda.AgendaId);
                        if (dtSaved.Rows.Count > 0 &&
                            (dtSaved.Rows[0]["ControllerApprovedStatus"].ToString() == "Approved" || myAgenda.SubjectNo == string.Empty))
                            myAgenda.SubjectNo = dtSaved.Rows[0]["SubjectNo"].ToString().Trim();

                        if (dtSaved.Rows.Count > 0)
                        {
                            savedMgrComments = dtSaved.Rows[0]["MgrComments"].ToString();
                            savedControllerComments = dtSaved.Rows[0]["ControllerComments"].ToString();
                        }
                    }

                    myAgenda.CommitteeId = postedCommitteeId;
                    myAgenda.MeetingId = postedMeetingId;

                    // Step C2: the Controller chooses the department. For every other role a new item (Save) takes the
                    // department of the user master, read now (as the Edit check does), never the posted hidden field
                    // hdnDepartmentId; a posted value that differs is refused (departmentRefusal) and nothing is saved.
                    // An Update of a User or Manager does not write the department (spr_AddEditAgenda and
                    // spr_AddEditAgendaByManager leave Agenda.DepartmentId unchanged), so the posted value is passed
                    // as before, read without an error for a value that is not a number.
                    string departmentRefusal = "Success";

                    if (Session["RoleCode"].ToString() == "controller")
                        myAgenda.DepartmentId = int.Parse(ddlDepartment.SelectedValue.ToString());
                    else
                    {
                        int postedDepartmentId;
                        bool postedDepartmentValid = int.TryParse(hdnDepartmentId.Value, out postedDepartmentId);

                        if (btnSave.Text == "Save" && Session["RoleCode"].ToString() == "manager")
                        {
                            // Step UD1c: a Manager's new item takes the department chosen (several departments) or the fixed
                            // one, which must be one of his active departments, read now from the database; otherwise
                            // nothing is saved (spr_AddEditAgendaByManager checks again: Reason 30)
                            int chosenDepartmentId = 0;
                            if (pnlDepartment.Visible)
                            {
                                if (!int.TryParse(ddlDepartment.SelectedValue, out chosenDepartmentId))
                                    chosenDepartmentId = 0;
                            }
                            else if (postedDepartmentValid)
                                chosenDepartmentId = postedDepartmentId;

                            myAgenda.DepartmentId = chosenDepartmentId;
                            if (!ListsDepartment(ManagerDepartments(), chosenDepartmentId, true))
                                departmentRefusal = ManagerDepartmentRefusal(chosenDepartmentId);   // step SX10 (W4)
                        }
                        else if (btnSave.Text == "Save")
                        {
                            UserBAL actingUserForDepartment = UserMgr.GetUserByUserId(int.Parse(Session["UserId"].ToString()));
                            myAgenda.DepartmentId = actingUserForDepartment.DepartmentId;

                            if (!postedDepartmentValid || postedDepartmentId != actingUserForDepartment.DepartmentId)
                                departmentRefusal = DepartmentMismatchMessage;
                        }
                        else
                            myAgenda.DepartmentId = postedDepartmentValid ? postedDepartmentId : 0;
                    }

                    myAgenda.SubjectTypeId = postedSubjectTypeId;
                    myAgenda.ShortText = txtShortText.Text.Trim();

                    myAgenda.AgendaType = rdoAgendaType.SelectedValue.ToString();

                    string strAgendaText = ftxtAgendaText.Text.Trim();
                    myAgenda.AgendaText = strAgendaText;

                    // Step N2: the file names the server set, never the posted hidden fields
                    // Step ML1b: an Entry item keeps no agenda text file name (the file stays on disk, as for a replaced file)
                    myAgenda.AgendaTextPath = rdoAgendaType.SelectedValue == "Entry" || ViewState[AgendaTextPathKey] == null
                        ? string.Empty : ViewState[AgendaTextPathKey].ToString();

                    myAgenda.ProposedResolution = HTML_Report.ReplaceRichTextFont(ftxtProposedResolution.Text.Trim());

                    myAgenda.FilePath = GetFilePathList();

                    bool fileNamesValid = myAgenda.FilePath != null &&
                        (myAgenda.AgendaTextPath == string.Empty || SafeFileName.IsPlainName(myAgenda.AgendaTextPath));

                    // Step C1: each comment only from the editor of the role that writes it (Manager Comments by the
                    // Manager, Controller Comments by the Controller); every other role, the User included, keeps
                    // the saved text. Before, a Manager's Update blanked the Controller comment, a User's both.
                    string roleCode = Session["RoleCode"].ToString();
                    myAgenda.MgrComments = roleCode == "manager" ? ftxtManagerComments.Text.Trim() : savedMgrComments;
                    myAgenda.ControllerComments = roleCode == "controller" ? ftxtControllerComments.Text.Trim() : savedControllerComments;

                    myAgenda.CurrentStatus = "New";
                    myAgenda.CreatedOn = System.DateTime.Now;
                    myAgenda.CreatedBy = int.Parse(Session["UserId"].ToString());
                    myAgenda.UpdatedOn = System.DateTime.Now;
                    myAgenda.UpdatedBy = int.Parse(Session["UserId"].ToString());

                    string strResult = "Success";

                    // Another tab may have finalized the agenda since the form opened: check before
                    // saving. The procedure checks again (BMMS-Fix-MeetingLocks-Step16.sql).
                    int ActingUserId = Common.SessionUserId();   // step SP3b2: the acting user the procedures check
                    MeetingChangeResult agendaLock = AgendaMgr.GetAgendaLock(myAgenda.MeetingId, ActingUserId);

                    // Step C2: Update only of an item of this user's list (Save is a new item)
                    string updateAccess = btnSave.Text == "Update" ? CheckItemAccessById(myAgenda.AgendaId) : "Success";

                    if (!fileNamesValid)
                        strResult = FileNameNotValidMessage;   // nothing is saved (step N2)
                    else if (agendaLock.Result != 1)
                        strResult = agendaLock.RefusalMessage();
                    else if (departmentRefusal != "Success")
                        strResult = departmentRefusal;   // step C2: before the date and route checks and the mail
                    else if (btnSave.Text == "Save")
                    {
                        strResult = CheckNewItemMeetingDate(myAgenda.MeetingId, out submissionNotice);

                        if (strResult == "Success")
                            strResult = CheckNewItemRoute(myAgenda.DepartmentId);
                    }
                    else if (updateAccess != "Success")
                    {
                        // Step C2: the id comes from the hidden field hdnAgendaId, so the item is checked again by
                        // its saved creator and department; nothing is saved
                        strResult = updateAccess;
                    }
                    else if (btnSave.Text == "Update" && !IsItemMeetingOpen(myAgenda.AgendaId))
                    {
                        // The item's own saved meeting date, not the dropdown or the form (step M5); nothing is saved
                        strResult = ItemMeetingDatePassedMessage;
                    }

                    if (strResult == "Success")
                    {
                        MeetingChangeResult result;

                        switch (Session["RoleCode"].ToString())
                        {
                            case "controller":

                                result = myAgendaMgr.AddEditAgendaByController(myAgenda, ActingUserId);

                                break;

                            case "manager":

                                result = myAgendaMgr.AddEditAgendaByManager(myAgenda, ActingUserId);

                                break;

                            default:
                                result = myAgendaMgr.AddEditAgenda(myAgenda, ActingUserId);
                                break;
                        }

                        saved = result.Result == 1;
                        // Step UD1b: the save itself says the item went to the Controller (the department had no active Manager)
                        sentToControllerNote = saved && btnSave.Text == "Save" && result.ReasonDetail == "SentToController";

                        // Save first; the "Agenda Created" mail goes out only when the database accepted the new
                        // item, and the item stays saved when the mail fails (step M2)
                        if (!saved)
                            // Step SP3b2: the procedure's meeting-date refusal (Reason 20) in the page's words
                            sMsg = result.Reason == MeetingChangeReason.MeetingDatePassed
                                 ? (btnSave.Text == "Save" ? MeetingDatePassedMessage : ItemMeetingDatePassedMessage)
                                 : result.Reason == MeetingChangeReason.NotManagerOfDepartment
                                 ? ManagerDepartmentRefusal(myAgenda.DepartmentId)   // step SX10 (W4)
                                 : result.RefusalMessage();
                        else if (btnSave.Text == "Save" && GenerateMail(myAgenda.DepartmentId, sentToControllerNote, out mailToControllers) != "Success")
                        {
                            mailFailed = true;
                            sMsg = MailNotSentMessage + submissionNotice
                                 + (sentToControllerNote ? " " + MeetingChangeReason.SentToControllerNoManagerNote : "")   // step UD1b
                                 + NoControllerMailNote(mailToControllers)   // step SX3 (A24)
                                 + " " + ErrorEnding.TellAdmin;   // step SX10 (W2, D1): the last sentence
                        }
                        else if (btnSave.Text == "Update" && GenerateUpdateMail(myAgenda.AgendaId, ActingUserId, result.ChangedFields) != "Success")
                        {
                            // Step ML1: the Update is saved; the page says the mail did not go out
                            mailFailed = true;
                            sMsg = UpdateMailNotSentMessage;
                        }
                        else
                        {
                            // Step SX10 (G8): "The agenda item was saved." for a new item (the number is given by the save
                            // procedure and not returned: Known item), "Agenda item <Agenda No> was updated." for an Update;
                            // the notes follow as before
                            string controllerNote = btnSave.Text == "Save" ? NoControllerMailNote(mailToControllers) : string.Empty;   // step SX3 (A24)
                            sMsg = (btnSave.Text == "Save" ? SaveText.Saved("Agenda item", string.Empty, true)
                                                           : SaveText.Saved("Agenda item", myAgenda.AgendaNo, false))
                                 + submissionNotice
                                 + (sentToControllerNote ? " " + MeetingChangeReason.SentToControllerNoManagerNote : "")   // step UD1b
                                 + controllerNote;
                            noControllerMail = controllerNote != string.Empty;   // the warning look: saved, but no Controller got the mail
                        }
                    }
                    else
                    {
                        sMsg = strResult;
                    }

                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myAgendaMgr = null;
                    myAgenda = null;
                }

                // Step SX10 (G8): the colour from the flags only: saved = green; saved with a mail or Controller note to
                // read = yellow; nothing saved = red (was yellow; the "Error: " text test is gone, no such text reaches here)
                MsgDisplay(sMsg, !saved ? MessageKind.Error : mailFailed || noControllerMail ? MessageKind.Warning : MessageKind.Success);

                pnlViewAgenda.Visible = true;
                pnlEditAgenda.Visible = false;

                LoadAgenda();
                BindGridView();
            }
        }
        #endregion

        #region CheckNewItemMeetingDate
        // A new item: the meeting date is read again at Save, so a form left open past the meeting date cannot
        // add (step M4); checked before the mail goes out. Returns "Success" or the refusal. The Agenda Submission
        // Date blocks nothing: after it, Notice holds the sentence added to the saved message; otherwise it is empty.
        private string CheckNewItemMeetingDate(int MeetingId, out string Notice)
        {
            Notice = string.Empty;

            DataTable dtMeeting = MeetingMgr.GetMeetingByMeetingId(MeetingId);
            if (dtMeeting.Rows.Count == 0)
                return "Success";   // an unknown meeting is refused by the procedure

            // Step SP3b2: the business date, the one the procedures use
            if (!MeetingMgr.IsMeetingOpenForChange(dtMeeting.Rows[0]["MeetingDate"], Common.BusinessToday()))
                return MeetingDatePassedMessage;

            if (MeetingMgr.IsAfterAgendaSubmissionDate(dtMeeting.Rows[0]["AgendaSubmissionDate"], Common.BusinessToday()))
                Notice = " This item was added after the Agenda Submission Date (" + FormatDate(dtMeeting.Rows[0]["AgendaSubmissionDate"]) + ").";

            return "Success";
        }
        #endregion

        #region IsItemMeetingOpen
        // Delete and Update (step M5): the rule of step M1 on the meeting date of the item as saved, read by the
        // item's id. An item that no longer exists is left to the procedure.
        // Step SX10 (W4, owner C4): a Manager's new item refused for its department (the page's check or Reason 30). The
        // database gives one reason for both cases, so the page reads the Manager's own departments now (active or
        // not, spr_GetManagerDepartments): one of them that is inactive is named; any other id (a posted value that is
        // not his, security review), or a failed read, keeps the old text. Nothing was saved either way.
        private string ManagerDepartmentRefusal(int DepartmentId)
        {
            try
            {
                if (DepartmentId > 0)
                {
                    DataTable mine = ManagerDepartments();
                    if (ListsDepartment(mine, DepartmentId, false) && !ListsDepartment(mine, DepartmentId, true))
                        return "Nothing was saved. The department " + HttpUtility.HtmlEncode(DepartmentNameOf(mine, DepartmentId))
                            + " is inactive, so no new agenda item can be entered for it. Ask your Admin to activate it.";
                }
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "ManagerDepartmentRefusal", ex.ToString());
            }
            return MeetingChangeReason.NotManagerOfDepartmentMessage;
        }

        // Step SX10 (W3): the Agenda No of an item about to be deleted; "" when it cannot be read (the delete itself
        // refuses a missing item). A read failure is not the delete's failure, so it is caught here.
        private string DeletedItemAgendaNo(int AgendaId)
        {
            try
            {
                DataTable dtItem = AgendaMgr.GetAgendaByAgendaId(AgendaId);
                if (dtItem != null && dtItem.Rows.Count > 0 && dtItem.Columns.Contains("AgendaNo"))
                    return Convert.ToString(dtItem.Rows[0]["AgendaNo"]).Trim();
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "DeletedItemAgendaNo", ex.ToString());
            }
            return string.Empty;
        }

        // Step SX10 (W3): "Agenda item <Agenda No> was deleted." (the success colour; the masters name the item the same way
        // since G6, GridDelete.DeletedMessage)
        private static string DeletedMessage(string agendaNo)
        {
            return agendaNo == string.Empty ? "The agenda item was deleted."
                : "Agenda item " + HttpUtility.HtmlEncode(agendaNo) + " was deleted.";
        }

        private bool IsItemMeetingOpen(int AgendaId)
        {
            DataTable dtItem = AgendaMgr.GetAgendaByAgendaId(AgendaId);
            if (dtItem.Rows.Count == 0)
                return true;

            return MeetingMgr.IsMeetingOpenForChange(dtItem.Rows[0]["MeetingDate"], Common.BusinessToday());   // step SP3b2
        }
        #endregion

        #region CheckItemAccess
        // Step C2: may the acting user open and update this item? The rule of the list
        // (spr_GetAgendaByMeetingIdDeptId, BMMS-Fix-ManagerDepartment-Step33.sql): the Controller every item; a
        // Manager the items of their department (the item's Agenda.DepartmentId) and the items they entered; every
        // other role only the items it entered. The Manager's department is read from the database, not from the
        // session or the form. Returns "Success" or the refusal.
        private string CheckItemAccess(DataRow item)
        {
            string roleCode = Session["RoleCode"].ToString();
            if (roleCode == "controller")
                return "Success";

            int userId = int.Parse(Session["UserId"].ToString());

            int createdBy;
            if (int.TryParse(item["CreatedBy"].ToString(), out createdBy) && createdBy == userId)
                return "Success";

            if (roleCode == "manager")
            {
                // Step UD1c: any of his departments (fn_ManagerDepartments, read now), an inactive one too, as the list
                // shows them; spr_AddEditAgendaByManager checks an Update again (Reason 30)
                int itemDepartmentId;
                if (int.TryParse(item["DepartmentId"].ToString(), out itemDepartmentId)
                    && ListsDepartment(ManagerDepartments(), itemDepartmentId, false))
                    return "Success";

                return ItemNotInDepartmentMessage;
            }

            return ItemNotOwnMessage;
        }

        // The same, by the item's id as saved; an item that no longer exists is left to the procedure, as in
        // IsItemMeetingOpen
        private string CheckItemAccessById(int AgendaId)
        {
            DataTable dtItem = AgendaMgr.GetAgendaByAgendaId(AgendaId);
            if (dtItem.Rows.Count == 0)
                return "Success";

            return CheckItemAccess(dtItem.Rows[0]);
        }
        #endregion

        #region EnteredBy
        // Step C2: the "Entered by" column; empty when the list procedure has no EnteredByName column (step 33 not
        // installed, or rolled back), so the grid still shows
        protected string EnteredBy(object dataItem)
        {
            DataRowView row = dataItem as DataRowView;
            if (row == null || !row.Row.Table.Columns.Contains("EnteredByName"))
                return string.Empty;

            return row["EnteredByName"].ToString();
        }
        #endregion

        #region FormatDate
        // dd-MMM-yyyy, or empty when there is no date
        private static string FormatDate(object value)
        {
            return value == null || value == DBNull.Value ? string.Empty : Convert.ToDateTime(value).ToString("dd-MMM-yyyy");
        }
        #endregion

        #region GetFilePathList()
        // Step N2: the names come from the server's own list (ViewState["dtAttFiles"], filled on Edit from the
        // database and on each upload; the grid is always bound from it, row for row), not from the posted hidden
        // field hdnFilePath. Returns null when a ticked name is not a plain file name.
        private string GetFilePathList()
        {
            string strFilePath = string.Empty;
            DataTable dtAttFiles = ViewState["dtAttFiles"] as DataTable;

            foreach (GridViewRow gr in grvAttachedFiles.Rows)
            {
                if (gr.RowType == DataControlRowType.DataRow)
                {
                    CheckBox cbAttach = (CheckBox)gr.FindControl("cbAttach");

                    if (cbAttach.Checked == true && dtAttFiles != null && gr.RowIndex < dtAttFiles.Rows.Count)
                    {
                        string name = dtAttFiles.Rows[gr.RowIndex]["FilePathOrg"].ToString();

                        if (!SafeFileName.IsPlainName(name))
                            return null;

                        strFilePath += name + ",";
                    }
                }
            }

            return strFilePath;
        }
        #endregion


        #region PageValidation
        private bool PageValidation()
        {

            if (pnlDepartment.Visible == true)
            {
                if (ddlDepartment.Text == "0")
                {
                    MsgDisplay("Department name is required field.");
                    ScriptManager.GetCurrent(this).SetFocus(ddlDepartment.ClientID);
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0); document.getElementById('divProgress').style.visibility = 'hidden'", true);
                    return false;
                }
            }


            return true;
        }
        #endregion

        #region CheckNewItemRoute
        // A user's new item, before it is saved: refused while the manager is inactive (BMMS-Fix-UserStatus-Stage2b.sql)
        // or when it would go to the Controllers and none is active (BMMS-Fix-AgendaRouting-Step20.sql). Returns
        // "Success" or the refusal; nothing is saved and no mail goes out on a refusal. The procedure checks again.
        // Step UD1b: the route is read for the item's department (BMMS-Fix-DepartmentApprovers-Step53.sql); route R
        // (no active Manager in the department, setting "refuse") is refused with Reason 29's message.
        private string CheckNewItemRoute(int DepartmentId)
        {
            string roleCode = Session["RoleCode"].ToString();
            if (roleCode == "controller" || roleCode == "manager")
                return "Success";

            DataTable dtRoute = AgendaMgr.GetAgendaCreationMailId(int.Parse(Session["UserId"].ToString()), DepartmentId);

            // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): no row when the session user is no longer an active user of
            // Agenda Entry's roles (Reason 8 or 38 in the procedure): nothing is saved.
            // Step SX2 (U16): the user is read again now (not the read the access module made at the start of this
            // request): an active user whose role is no longer one of Agenda Entry's gets the Reason 38 text; anything
            // else (missing, inactive, the read failed) the Reason 8 text, as before
            if (dtRoute.Rows.Count == 0)
                return new MeetingChangeResult { Result = 0, Reason = RouteRefusalReason() }.RefusalMessage();

            string route = dtRoute.Rows[0]["Route"].ToString();

            if (route == "I")
                return MeetingChangeReason.ManagerInactiveMessage(dtRoute.Rows[0]["ManagerName"].ToString());

            if (route == "C" && Convert.ToInt32(dtRoute.Rows[0]["ActiveControllers"]) == 0)
                return MeetingChangeReason.NoActiveControllerMessage;

            if (route == "R")
                return MeetingChangeReason.DepartmentHasNoManagerMessage(dtRoute.Rows[0]["DepartmentName"].ToString());

            return "Success";
        }

        // Step SX2 (U16): Reason 38 (RoleNotAllowed) when the session user is active and the role is not one of Agenda
        // Entry's (the roles of RequireRole above and of @AllowedRoles in spr_GetAgendaCreationMailId); otherwise
        // Reason 8 (ActingUserInvalid). A failed read is written to the error log and gives Reason 8.
        private int RouteRefusalReason()
        {
            try
            {
                int userId = Common.SessionUserId();
                DataTable dtUser = userId > 0 ? UserMgr.GetUserDataTableByUserId(userId) : null;
                if (dtUser != null && dtUser.Rows.Count > 0
                    && dtUser.Columns.Contains("RoleCode") && dtUser.Columns.Contains("AccountStatus")
                    && Convert.ToString(dtUser.Rows[0]["AccountStatus"]) == "1")
                {
                    string role = Convert.ToString(dtUser.Rows[0]["RoleCode"]).Trim().ToLowerInvariant();
                    if (role != "controller" && role != "manager" && role != "user")
                        return MeetingChangeReason.RoleNotAllowed;
                }
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "RouteRefusalReason", ex.ToString());
            }
            return MeetingChangeReason.ActingUserInvalid;
        }
        #endregion

        #region GenerateMail
        // Step UD1b: DepartmentId is the new item's department (the route and the Bcc of BMMS-Fix-DepartmentApprovers-Step53.sql);
        // SentToControllerNote is true when the save said the user's item went to the Controller because the department had no
        // active Manager (BMMS-Fix-DepartmentApprovers-Step53.sql, ReasonDetail "SentToController"); the mail body says so too.
        // Step SX3 (A24): ToControllers is true when the mail is meant for the Controllers: a User's item on route C (straight
        // to the Controllers) and every Manager's new item (step UD1d).
        private string GenerateMail(int DepartmentId, bool SentToControllerNote, out bool ToControllers)
        {
            ToControllers = false;
            try
            {
                string ToMailId = string.Empty;
                string Bcc = string.Empty;

                int mgrUserId = 0;

                DataTable dtUser = UserMgr.GetActiveUserList();   // active users only (stage 2a)
                if (dtUser.Rows.Count > 0)
                {
                    for (int i = 0; i <= dtUser.Rows.Count - 1; i++)
                    {
                        if (dtUser.Rows[i]["UserId"].ToString() == Session["UserId"].ToString())
                        {
                            ToMailId = dtUser.Rows[i]["EmailId"].ToString();
                            // ManagerId is NULL when the user has no manager
                            if (!int.TryParse(dtUser.Rows[i]["ManagerId"].ToString(), out mgrUserId))
                                mgrUserId = 0;
                            break;
                        }
                    }
                }
                if (dtUser.Rows.Count > 0)
                {
                    for (int i = 0; i <= dtUser.Rows.Count - 1; i++)
                    {
                        // Step UD1b: a Reporting Person of the Admin role gets no functional mail
                        if (dtUser.Rows[i]["UserId"].ToString() == mgrUserId.ToString()
                            && dtUser.Rows[i]["RoleCode"].ToString() != "admin")
                        {
                            Bcc += dtUser.Rows[i]["EmailId"].ToString();
                            break;
                        }
                    }
                }

                // A user's new item follows the route of BMMS-Fix-AgendaRouting-Step20.sql: it waits for an active
                // Manager (Bcc the manager), or goes straight to the Controllers (Bcc the active Controllers). The
                // refusals of the route are checked before saving (CheckNewItemRoute).
                string roleCode = Session["RoleCode"].ToString();
                if (roleCode != "controller" && roleCode != "manager")
                {
                    DataTable dtRoute = AgendaMgr.GetAgendaCreationMailId(int.Parse(Session["UserId"].ToString()), DepartmentId);
                    ToControllers = dtRoute.Rows.Count > 0 && dtRoute.Rows[0]["Route"].ToString() == "C";   // step SX3 (A24)

                    Bcc = string.Empty;
                    for (int i = 0; i <= dtRoute.Rows.Count - 1; i++)
                    {
                        string emailId = dtRoute.Rows[i]["EmailId"].ToString().Trim();
                        if (emailId != string.Empty)
                            Bcc += (Bcc == string.Empty ? "" : ", ") + emailId;
                    }
                }
                else if (roleCode == "manager")
                {
                    // Step UD1d (BMMS-Fix-ManagerNewItem-Step59.sql): a Manager's new item waits for the Controller: the
                    // Bcc is his Reporting Person (above) and the active Controllers, each address once (also not the To)
                    int reason;
                    System.Collections.Generic.List<string> controllerMailIds = AgendaMgr.GetManagerItemCreationMailId(int.Parse(Session["UserId"].ToString()), out reason);
                    if (reason != 0)
                    {
                        // The item is saved; the page says the mail was not sent (no "no Controller" note: the read was refused)
                        Utilities.WriteErrorLog(className, "GenerateMail", "spr_GetManagerItemCreationMailId refused, Reason " + reason);
                        return "Error";
                    }
                    ToControllers = true;   // step SX3 (A24, Gate B): only once the read of the Controllers succeeded
                    Bcc = AgendaMail.AddressListOnce(ToMailId, Bcc, controllerMailIds);
                }

                string Subject = "Agenda (" + txtAgendaNo.Text.Trim() + ") has been Created";
                // Step ML2b: the detail rows shared by every agenda mail (Subject No only when it has a value)
                string BodyText = string.Empty;
                BodyText += "<table>";
                // Step UD1c: a Manager's chosen department by its name (the drop-down text marks the home department)
                string departmentText = roleCode == "controller" ? ddlDepartment.SelectedItem.Text.ToString()
                    : roleCode == "manager" && pnlDepartment.Visible ? DepartmentNameOf(ManagerDepartments(), DepartmentId)
                    : txtDepartment.Text;
                BodyText += AgendaMail.DetailRows(txtAgendaNo.Text, txtSubjectNo.Text, txtCommittee.Text, txtMeetingNo.Text,
                    txtDateOfMeeting.Text, departmentText, ddlSubjectType.SelectedItem.Text, txtShortText.Text);
                BodyText += "</table>";
                if (SentToControllerNote)
                    BodyText += "<p>" + HttpUtility.HtmlEncode(MeetingChangeReason.SentToControllerNoManagerNote) + "</p>";   // step UD1b

                string result = Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, Bcc);



                return result;
            }
            catch (Exception ex)
            {
                // The item is already saved: log, and let the page say the mail was not sent
                Utilities.WriteErrorLog(className, "GenerateMail", ex.ToString());
                return "Error";
            }
        }
        #endregion

        #region GenerateUpdateMail
        // Step ML1: the mail after an Update the database accepted. ChangedFields comes from the procedure
        // (BMMS-Fix-UpdateMail-Step37.sql): "" = nothing changed, no mail; null = step 37 is not installed (logged;
        // the page says the mail was not sent). It goes to the users the refreshed alert is shown to (Bcc;
        // spr_GetAgendaUpdateMailId), To the person who saved; nobody in Bcc with an address = no mail.
        // The body has the details of the "has been Created" mail as saved now, then one line per changed field,
        // never the text of a field (Agenda Text and Proposed Resolution can be rich text or files).
        // Returns "Success" or an error.
        private string GenerateUpdateMail(int AgendaId, int ActingUserId, string ChangedFields)
        {
            try
            {
                if (ChangedFields == null)
                {
                    Utilities.WriteErrorLog(className, "GenerateUpdateMail", "The procedure returned no list of changed fields: step 37 (BMMS-Fix-UpdateMail-Step37.sql) is not installed. Agenda " + AgendaId + " was saved; no mail was sent.");
                    return "Error";
                }
                if (ChangedFields == string.Empty)
                    return "Success";

                string Bcc = AgendaMgr.GetAgendaUpdateMailId(AgendaId, ActingUserId);
                if (Bcc == string.Empty)
                    return "Success";

                DataTable dtItem = AgendaMgr.GetAgendaByAgendaId(AgendaId);
                if (dtItem.Rows.Count == 0)
                {
                    Utilities.WriteErrorLog(className, "GenerateUpdateMail", "Agenda " + AgendaId + " could not be read; no mail was sent.");
                    return "Error";
                }
                DataRow item = dtItem.Rows[0];

                // To: the person who saved, as in the "has been Created" and the approve / reject mails
                UserBAL actingUser = UserMgr.GetUserByUserId(ActingUserId);
                string ToMailId = actingUser.EmailId == null ? string.Empty : actingUser.EmailId.Trim();

                string Subject = "Agenda (" + item["AgendaNo"].ToString().Trim() + ") has been Updated";
                // Step ML2b: the detail rows shared by every agenda mail (Subject No only when it has a value)
                string BodyText = string.Empty;
                BodyText += "<table>";
                BodyText += AgendaMail.DetailRows(item);

                BodyText += "<tr>";
                BodyText += "<td style='text-align:left; font-weight:bold; width:150px; vertical-align:top;'>";
                BodyText += "Changes";
                BodyText += "</td>";

                BodyText += "<td style='text-align:left; font-weight:normal;'>";
                foreach (string code in ChangedFields.Split(','))
                {
                    if (code.Trim() != string.Empty)
                        BodyText += ": " + HttpUtility.HtmlEncode(ChangeLine(code.Trim(), item)) + "<br />";
                }
                BodyText += "</td>";

                BodyText += "</tr>";

                BodyText += "</table>";

                return Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, Bcc);
            }
            catch (Exception ex)
            {
                // The Update is already saved: log, and let the page say the mail was not sent
                Utilities.WriteErrorLog(className, "GenerateUpdateMail", ex.ToString());
                return "Error";
            }
        }

        // Step ML1: one line of the update mail for a code of @ChangedFields, from the item as saved now; plain text
        // (the caller encodes it); no text of a field, no file name
        private static string ChangeLine(string Code, DataRow Item)
        {
            switch (Code)
            {
                case "SubjectType":
                    return "Subject Type - Updated";
                case "ShortText":
                    return "Short Text - Updated";
                case "AgendaType":
                    return "Agenda Type - Updated";
                case "AgendaText":
                    return "Agenda Text - Updated";
                case "AgendaTextFile:Attached":
                    return "Agenda Text file - Attached";
                case "AgendaTextFile:Removed":
                    return "Agenda Text file - Removed";
                case "AgendaTextFile:Replaced":
                    return "Agenda Text file - Replaced";
                case "ProposedResolution":
                    return "Proposed Resolution - Updated";
                case "Attachments":
                    int files = 0;
                    foreach (string name in Item["FilePath"].ToString().Split(','))
                    {
                        if (name.Trim() != string.Empty)
                            files++;
                    }
                    return files == 0 ? "Attachments - Removed" : "Attachments - Updated (" + files + (files == 1 ? " file now)" : " files now)");
                case "MgrComments":
                    return CommentLine("Manager's Comments", Item["MgrComments"], Item["MgrApprovedBy"], Item["MgrApprovedDate"]);
                case "ControllerComments":
                    return CommentLine("Controller's Comments", Item["ControllerComments"], Item["ControllerApprovedBy"], Item["ControllerApprovedDate"]);
                case "Department":
                    return "Department - Updated";
                case "SubjectNo":
                    string subjectNo = AgendaMgr.SubjectNoText(Item["SubjectNo"]);   // step SX3 (A1): an old 0 reads as no number
                    return subjectNo == string.Empty ? "Subject No - Removed" : "Subject No - " + subjectNo;
                default:
                    return Code + " - Updated";
            }
        }

        // Step ML1: "Manager's Comments - Updated (Venkat, 11-Oct-2026 16:49)": who and when of step 35, never the text
        private static string CommentLine(string Label, object Comment, object ById, object On)
        {
            string author = AgendaMgr.CommentAuthor(ById, On);
            string line = Label + (Comment == DBNull.Value || Comment.ToString().Trim() == string.Empty ? " - Removed" : " - Updated");
            return author == string.Empty ? line : line + " (" + author + ")";
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewAgenda.Visible = true;
            pnlEditAgenda.Visible = false;
        }
        #endregion

        #region ClearText
        private void ClearText()
        {
            txtAgendaNo.Text = string.Empty;
            txtSubjectNo.Text = string.Empty;
            txtCommittee.Text = string.Empty;
            txtMeetingNo.Text = string.Empty;
            txtDateOfMeeting.Text = string.Empty;
            txtDepartment.Text = string.Empty;
            hdnDepartmentId.Value = string.Empty;
            ddlSubjectType.Text = "0";
            txtShortText.Text = string.Empty;
            ftxtAgendaText.Text = string.Empty;
            ftxtProposedResolution.Text = string.Empty;
        }
        #endregion

        #region ApplyCommentRoles
        // Step C1: each comment editor is editable only by the role that writes it; for every other role it is
        // read-only (no toolbar, its text kept in view state, a posted value ignored). Which panels show is unchanged.
        private void ApplyCommentRoles()
        {
            string roleCode = Session["RoleCode"].ToString();
            ftxtManagerComments.ReadOnly = roleCode != "manager";
            ftxtControllerComments.ReadOnly = roleCode != "controller";
        }
        #endregion

        #region ShowCommentCaptions
        // Step UN4: who wrote each comment and when, after its caption ("Manager's comment: MohanKumar, 11-Oct-2026 16:49";
        // the label alone for a new item and for a comment saved before step 35). The name is HTML-encoded here.
        // The editor's accessible name is the same text. Item = the saved row, or null for a new item.
        private void ShowCommentCaptions(DataRow Item)
        {
            string mgrBy = Item == null ? string.Empty : AgendaMgr.CommentAuthor(Item["MgrApprovedBy"], Item["MgrApprovedDate"]);
            string ctlBy = Item == null ? string.Empty : AgendaMgr.CommentAuthor(Item["ControllerApprovedBy"], Item["ControllerApprovedDate"]);

            lblManagerCommentBy.Text = mgrBy.Length == 0 ? string.Empty : ": " + HttpUtility.HtmlEncode(mgrBy);
            lblManagerCommentBy.Visible = mgrBy.Length > 0;
            ftxtManagerComments.Label = AgendaMgr.CommentCaption(AgendaMgr.ManagerCommentLabel, mgrBy);

            lblControllerCommentBy.Text = ctlBy.Length == 0 ? string.Empty : ": " + HttpUtility.HtmlEncode(ctlBy);
            lblControllerCommentBy.Visible = ctlBy.Length > 0;
            ftxtControllerComments.Label = AgendaMgr.CommentCaption(AgendaMgr.ControllerCommentLabel, ctlBy);
        }
        #endregion

        #region rdoAgendaType_SelectedIndexChanged
        protected void rdoAgendaType_SelectedIndexChanged(object sender, EventArgs e)
        {
            // Step SF3: a message of the earlier choice (for example the PDF-only refusal) does not stay on screen
            MsgHide();

            if (rdoAgendaType.Text == "Entry")
            {
                ftxtAgendaText.Visible = true;
                aAgendaText.Visible = false;
                pnlUploadAgendaText.Visible = false;
            }
            if (rdoAgendaType.Text == "Upload")
            {
                ftxtAgendaText.Visible = false;
                aAgendaText.Visible = false;
                pnlUploadAgendaText.Visible = true;
            }
        }
        #endregion

        #region MsgDisplay
        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(kind));
            spanErrLogin.InnerHtml = errMsg;
            ViewState[ChoiceMessageKey] = false;
        }

        // Step SX3 (A2): a message about the committee or meeting chosen now (an Add or Edit refusal); the next change
        // of the committee, the meeting or the department filter clears it
        private void MsgDisplayChoice(string errMsg)
        {
            MsgDisplay(errMsg);
            ViewState[ChoiceMessageKey] = true;
        }
        #endregion

        #region MsgHide
        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
            ViewState[ChoiceMessageKey] = false;
        }

        // Step SX3 (A2): on a change of the committee, the meeting or the department filter only a message about the
        // earlier choice is cleared; a Save, Update or Delete result stays (it says what happened and is still true)
        private void ClearChoiceMessage()
        {
            if (Convert.ToBoolean(ViewState[ChoiceMessageKey] ?? false))
                MsgHide();
        }
        #endregion

        #region Page note (step SX3, A2 and A5)
        // A note about the user, shown when the page opens and kept on every postback (the control keeps it in ViewState)
        private void ShowPageNote(string note)
        {
            divPageNote.Attributes.Add("class", Common.MessageCss(MessageKind.Warning));
            spanPageNote.InnerText = note;
        }

        // Step SX10 (G7): the note cleared (a later read found an active department)
        private void HidePageNote()
        {
            divPageNote.Attributes.Add("class", "divErrorHide");
            spanPageNote.InnerText = string.Empty;
        }
        #endregion

        #region NoControllerMailNote (step SX3, A24)
        // " No Controller has a valid e-mail address, so no Controller was sent the mail." when the mail was meant for the
        // Controllers and none of the active Controllers has a valid address; otherwise empty. The item is saved either way.
        private static string NoControllerMailNote(bool MailToControllers)
        {
            return MailToControllers && !AgendaMail.AnyControllerHasValidMail() ? " " + AgendaMail.NoControllerMailNote : string.Empty;
        }
        #endregion

        #region SetCardNote (step SX3, A3)
        // The note of the list card, set on every request before the page is drawn: what the list holds for the role and
        // the Department filter, and for which meeting. The Controller has no note (step C2). Plain text (InnerText encodes).
        protected void Page_PreRender(object sender, EventArgs e)
        {
            SetCardNote();
        }

        private void SetCardNote()
        {
            string role = Convert.ToString(Session["RoleCode"]);
            string text;
            if (role == "user")
                text = "Items you entered";
            else if (role == "manager")
            {
                int departmentId = ListDepartmentId();
                string departmentName = departmentId > 0 ? DepartmentNameOf(ManagerDepartments(), departmentId) : string.Empty;
                text = departmentId > 0 && departmentName != string.Empty
                     ? "Items of " + departmentName
                     : "Items of your departments and the items you entered";
            }
            else
            {
                pCardNote.Visible = false;
                return;
            }

            if (ddlCommittee.SelectedItem != null && ddlCommittee.SelectedValue != "0" && ddlMeeting.SelectedItem != null)
                text += " for Meeting No " + ddlMeeting.SelectedItem.Text + " of " + ddlCommittee.SelectedItem.Text;

            pCardNote.InnerText = text + ".";
            pCardNote.Visible = true;
        }
        #endregion

        #region btnAddFile_Click
        protected void btnAddFile_Click(object sender, EventArgs e)
        {
            // Step A2a: rich text over the limit (Web.config): the whole post is refused, no file is kept
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            // Step SF3: a newly chosen file clears the earlier message (as the agenda text file does)
            MsgHide();

            if (fuAttachment.HasFile)
            {

                string fName = string.Empty;
                string fNameWithPath = string.Empty;

                // Safe name, not yet used in the folder (step N1)
                fName = SafeFileName.MakeUnique(MapPath("~/Files/AgendaAttach/"),
                    "Attach-" + txtAgendaNo.Text + "-" + SafeFileName.Clean(fuAttachment.FileName));
                fNameWithPath = MapPath("~/Files/AgendaAttach/" + fName);

                string strExt = System.IO.Path.GetExtension(fNameWithPath).ToLower();

                if (strExt.Equals(".pdf"))
                {

                    DataTable dtAttFiles = new DataTable();

                    if (ViewState["dtAttFiles"] == null)
                    {
                        dtAttFiles = new DataTable();
                        dtAttFiles.Columns.Add("FilePathOrg");
                        dtAttFiles.Columns.Add("FilePath");
                        dtAttFiles.Columns.Add("DisplayName");
                    }
                    else
                    {
                        dtAttFiles = (DataTable)ViewState["dtAttFiles"];
                    }

                    fuAttachment.SaveAs(fNameWithPath);

                    DataRow dr = dtAttFiles.NewRow();
                    dr["FilePathOrg"] = fName;
                    dr["FilePath"] = "../Files/AgendaAttach/" + Uri.EscapeDataString(fName);
                    dr["DisplayName"] = fName;
                    dtAttFiles.Rows.Add(dr);

                    ViewState["dtAttFiles"] = dtAttFiles;

                    grvAttachedFiles.DataSource = dtAttFiles;
                    grvAttachedFiles.DataBind();
                }
                else
                {
                    MsgDisplay("Only PDF files can be attached.");
                    ScriptManager.GetCurrent(this).SetFocus(fuAttachment.ClientID);
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0); document.getElementById('divProgress').style.visibility = 'hidden'", true);
                }
            }

        }
        #endregion

        #region btnAddAgentaText_Click
        protected void btnAddAgentaText_Click(object sender, EventArgs e)
        {
            // Step A2a: rich text over the limit (Web.config): the whole post is refused, no file is kept
            if (RichTextEditor.IsTooLong(this)) { MsgDisplay(RichTextLimits.TooLongMessage); return; }

            MsgHide();

            if (FileUploadAgendaText.HasFile)
            {

                string fName = string.Empty;
                string fPath = string.Empty;
                string fNameWithPath = string.Empty;

                fPath = MapPath("~/Files/AgendaText/");
                // Safe name, not yet used in the folder (step N1)
                fName = SafeFileName.MakeUnique(fPath, txtAgendaNo.Text + "-" + SafeFileName.Clean(FileUploadAgendaText.FileName));
                fNameWithPath = fPath + fName;

                //string[] strSep = fName.Split('.');
                //int arrLength = strSep.Length - 1;
                string strExt = System.IO.Path.GetExtension(fNameWithPath).ToLower(); // strSep[arrLength].ToString().ToUpper();

                if (strExt.Equals(".pdf"))
                {
                    FileUploadAgendaText.SaveAs(fNameWithPath);

                    //string strPathToConvert = fName + ".htm";
                    aAgendaText.Attributes.Add("href", "../Files/AgendaText/" + Uri.EscapeDataString(fName));
                    txtAgendaTextPath.Text = fName; // strPathToConvert;
                    ViewState[AgendaTextPathKey] = fName;   // step N2: this is what Save and Update store

                    aAgendaText.Visible = true;

                    ftxtAgendaText.Visible = false;
                    //ftxtAgendaText.Text = DocToString.ConvertDocToString(fName, fPath);
                }
                else
                {
                    aAgendaText.Visible = false;

                    ftxtAgendaText.Visible = false;

                    MsgDisplay("Only a PDF file can be uploaded as agenda text.");
                    ScriptManager.GetCurrent(this).SetFocus(FileUploadAgendaText.ClientID);
                    ScriptManager.RegisterStartupScript(this, this.GetType(), "scroll", "window.scrollTo(0,0); document.getElementById('divProgress').style.visibility = 'hidden'", true);
                }

            }

        }
        #endregion
    }
}

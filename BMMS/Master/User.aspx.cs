using System;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Collections.Generic;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;
using System.Web.UI.HtmlControls;
using BMMSBAL;

namespace BMMS.Master
{
    public partial class User : System.Web.UI.Page
    {
        private string className = "User";

        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            Common.InitSetup(className);

            // Step SX3 (A4): the Reporting Person names the "cleared" note only on the request that shows it
            ddlManager.Attributes.Remove("aria-describedby");

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                LoadUser();
            }
        }

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            txtLoginName.Attributes.Add("MaxLength", Common.GetAppSetting("LoginIdMaxLength"));
            // Step SP1: the one maximum of the server rule (Common.PasswordMaxLength)
            txtPassword.Attributes.Add("MaxLength", Common.PasswordMaxLength().ToString());
            txtConfirmPassword.Attributes.Add("MaxLength", Common.PasswordMaxLength().ToString());

            btnSave.Attributes.Add("onclick", "return UserValidation()");
            txtUserName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + ddlDepartment.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            ddlDepartment.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + ddlRole.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            ddlRole.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + ddlDesignation.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            ddlDesignation.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtEmailId.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtEmailId.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtLoginName.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtLoginName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtPassword.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtPassword.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtConfirmPassword.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");
            txtConfirmPassword.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtConfirmPassword.ClientID + "');GoToNxtTxtBox(event,'" + btnSave.ClientID + "')");

        }
        #endregion

        #region LoadDDLlist
        private void LoadDDLlist()
        {
            try
            {
                //DataTable dtStatus = new DataTable();
                //dtStatus = SysCodeMgr.GetSysCodeSetting("Status");

                DataTable dtDept = DepartmentMgr.GetDepartmentList(1);
                DataTable dtDesignation = DesignationMgr.GetDesignationList(1);
                //DataTable dtMgrController = UserMgr.GetMgrController();
                DataTable dtRole = RoleMgr.GetRoleList();

                Common.LoadDropdownlist(ddlDepartment, dtDept, "DepartmentName", "DepartmentId", true);
                Common.LoadDropdownlist(ddlDesignation, dtDesignation, "DesignationName", "DesignationId", true);
                //Common.LoadDropdownlist(ddlManager, dtMgrController, "UserName", "UserId", true);
                Common.LoadDropdownlist(ddlRole, dtRole, "RoleName", "RoleId", true);

                // Step UD1a: the Manager role (by RoleCode; RoleName when the list has no RoleCode) and the active
                // departments for "Departments managed". CheckBoxList does not encode its item text: encoded here.
                int managerRoleId = 0;
                foreach (DataRow row in dtRole.Rows)
                {
                    string code = dtRole.Columns.Contains("RoleCode") ? Convert.ToString(row["RoleCode"]).Trim() : string.Empty;
                    bool isManager = code.Length > 0
                        ? string.Equals(code, "manager", StringComparison.OrdinalIgnoreCase)
                        : string.Equals(Convert.ToString(row["RoleName"]).Trim(), "manager", StringComparison.OrdinalIgnoreCase);
                    if (isManager)
                    {
                        managerRoleId = Convert.ToInt32(row["RoleId"]);
                        break;
                    }
                }
                ViewState["ManagerRoleId"] = managerRoleId;

                cblDepartments.Items.Clear();
                if (HasUserHistory())
                {
                    foreach (DataRow row in dtDept.Rows)
                        cblDepartments.Items.Add(new ListItem(HttpUtility.HtmlEncode(Convert.ToString(row["DepartmentName"])),
                                                              Convert.ToString(row["DepartmentId"])));
                }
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

        #region LoadUser
        private void LoadUser()
        {
            pnlViewUser.Visible = true;
            pnlEditUser.Visible = false;

            try
            {
                DataTable dtUser = new DataTable();
                // Same rows as GetUserList, plus CanEdit / CanChangeRole / CanDelete for the logged-in user
                dtUser = UserMgr.GetUserListForUserPage(ActingUserId());
                AddDepartmentText(dtUser);

                ViewState["dtUser"] = dtUser;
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

        #region Departments (step UD1a, BMMS-Fix-UserHistory-Step39.sql)
        // True when step 39 is installed; read once per page visit. Without it the page keeps one department per user.
        private bool HasUserHistory()
        {
            if (ViewState["HasUserHistory"] == null)
                ViewState["HasUserHistory"] = UserMgr.HasUserHistory();

            return (bool)ViewState["HasUserHistory"];
        }

        private bool ManagerRoleSelected()
        {
            int managerRoleId = ViewState["ManagerRoleId"] == null ? 0 : (int)ViewState["ManagerRoleId"];
            return HasUserHistory() && managerRoleId > 0 && ddlRole.SelectedValue == managerRoleId.ToString();
        }

        private bool EditedUserInactive()
        {
            return ViewState["EditedUserInactive"] != null && (bool)ViewState["EditedUserInactive"];
        }

        // Grid column DepartmentText: the department, or for a user with several one per line, the home department
        // first: "HRD (primary)", "Credit", "Admin". Step SX1 (M17): a line break between the departments; .wb-dept-list
        // (white-space: pre) breaks only there, so no line breaks inside; the no-break space before "(primary)" keeps
        // it with its name in any other style too. Before, "HRD (primary), Credit, Admin" could break after "HRD".
        private void AddDepartmentText(DataTable dtUser)
        {
            if (!dtUser.Columns.Contains("DepartmentText"))
                dtUser.Columns.Add("DepartmentText", typeof(string));

            Dictionary<int, List<string>> others = new Dictionary<int, List<string>>();
            Dictionary<int, string> homes = new Dictionary<int, string>();

            if (HasUserHistory())
            {
                foreach (DataRow map in UserMgr.GetUserDepartmentMap(0).Rows)
                {
                    int userId = Convert.ToInt32(map["UserId"]);
                    string name = Convert.ToString(map["DepartmentName"]);

                    if (Convert.ToInt32(map["IsHome"]) == 1)
                        homes[userId] = name;
                    else
                    {
                        if (!others.ContainsKey(userId))
                            others[userId] = new List<string>();
                        others[userId].Add(name);
                    }
                }
            }

            foreach (DataRow row in dtUser.Rows)
            {
                int userId = Convert.ToInt32(row["UserId"]);
                string home = homes.ContainsKey(userId) ? homes[userId] : Convert.ToString(row["DepartmentName"]);

                row["DepartmentText"] = others.ContainsKey(userId)
                    ? home + "\u00A0(primary)\n" + string.Join("\n", others[userId].ToArray())
                    : Convert.ToString(row["DepartmentName"]);
            }
        }

        // Ticks the user's open mappings; a mapped department that is inactive now is added as "(inactive)"
        private void LoadUserDepartments(int UserId)
        {
            if (!HasUserHistory())
                return;

            foreach (DataRow map in UserMgr.GetUserDepartmentMap(UserId).Rows)
            {
                string id = Convert.ToString(map["DepartmentId"]);
                ListItem item = cblDepartments.Items.FindByValue(id);

                if (item == null)
                {
                    item = new ListItem(HttpUtility.HtmlEncode(Convert.ToString(map["DepartmentName"])) + " (inactive)", id);
                    cblDepartments.Items.Add(item);
                }

                item.Selected = true;
            }
        }

        // Shown for the Manager role only. The home department is ticked and cannot be unticked here (the procedure
        // refuses a list without it, Reason 23). An inactive user's departments are shown but not changed.
        private void ShowDepartments()
        {
            bool manager = ManagerRoleSelected();

            pnlDepartments.Visible = manager;
            litDepartmentLabel.Text = manager ? "Home department" : "Department";

            if (!manager)
                return;

            bool editable = !EditedUserInactive();
            string home = ddlDepartment.SelectedValue;

            foreach (ListItem item in cblDepartments.Items)
            {
                if (item.Value == home)
                {
                    item.Selected = true;
                    item.Enabled = false;
                    item.Attributes["title"] = "Home department: change it above to untick";
                }
                else
                {
                    item.Enabled = editable;
                    item.Attributes.Remove("title");
                }
            }

            litDepartmentsNote.Text = editable
                ? "The home department is always one of them and is the primary one."
                : "This user is inactive: the departments managed can be changed after Activate.";
        }

        // @DepartmentIds: built on the server from the list items (the browser posts only which are ticked) with the
        // home department first; null when step 39 is not installed or the user is inactive (the procedure keeps the rows)
        private string DepartmentIdsToSave()
        {
            if (!HasUserHistory() || EditedUserInactive())
                return null;

            int home;
            if (!int.TryParse(ddlDepartment.SelectedValue, out home) || home <= 0)
                return null;

            List<string> ids = new List<string>();
            ids.Add(home.ToString());

            if (ManagerRoleSelected())
            {
                foreach (ListItem item in cblDepartments.Items)
                {
                    int id;
                    if (item.Selected && int.TryParse(item.Value, out id) && id > 0 && !ids.Contains(id.ToString()))
                        ids.Add(id.ToString());
                }
            }

            return string.Join(",", ids.ToArray());
        }

        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);

            if (pnlEditUser.Visible)
            {
                ShowDepartments();
                ViewState["HomeDepartment"] = ddlDepartment.SelectedValue;
            }
        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            grvUser.DataSource = (DataTable)ViewState["dtUser"];
            grvUser.DataBind();
        }
        #endregion

        #region grvUser_RowDataBound(object sender, GridViewRowEventArgs e)
        protected void grvUser_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            try
            {
                if (e.Row.RowType == DataControlRowType.DataRow)
                {
                    // Visual only: the procedures refuse these anyway
                    DataRowView drv = (DataRowView)e.Row.DataItem;
                    // Step SX2 (M11): the confirm names the row
                    GridDelete.SetConfirm((Button)e.Row.FindControl("btnDelete"), GridDelete.DeleteText("user", GridDelete.UserRowName(drv)));

                    if (Convert.ToInt32(drv["CanEdit"]) != 1)
                    {
                        Button btnEdit = (Button)e.Row.FindControl("btnEdit");
                        btnEdit.Enabled = false;
                        btnEdit.ToolTip = "You cannot edit this user";
                    }

                    if (Convert.ToInt32(drv["CanDelete"]) != 1)
                    {
                        Button btnDelete = (Button)e.Row.FindControl("btnDelete");
                        btnDelete.Enabled = false;
                        btnDelete.ToolTip = "You cannot delete this user";
                    }

                    // Status (BMMS-Fix-UserStatus-Stage2a.sql): one button, Deactivate or Activate
                    Button btnStatus = (Button)e.Row.FindControl("btnStatus");
                    string login = HttpUtility.JavaScriptStringEncode(drv["LoginName"].ToString());

                    if (Convert.ToInt32(drv["AccountStatus"]) == 1)
                    {
                        int managed = Convert.ToInt32(drv["ManagedCount"]);
                        string confirmText = "Deactivate " + login + "? They will no longer be able to log in. Their history is kept.";
                        if (managed > 0)
                            confirmText += " They are the reporting person for " + managed + " active user" + (managed == 1 ? "" : "s")
                                         + "; those users keep them as manager, and new agenda items from those who are not Managers or Controllers will be refused until they get an active manager.";

                        btnStatus.Text = "Deactivate";
                        btnStatus.ToolTip = "Deactivate";
                        btnStatus.CommandName = "DeactivateRec";
                        btnStatus.OnClientClick = "return confirm('" + confirmText + "');";

                        if (Convert.ToInt32(drv["CanDeactivate"]) != 1)
                        {
                            btnStatus.Enabled = false;
                            btnStatus.ToolTip = "You cannot deactivate this user";
                        }
                    }
                    else
                    {
                        e.Row.CssClass = (e.Row.CssClass + " wb-row-inactive").Trim();

                        btnStatus.Text = "Activate";
                        btnStatus.ToolTip = "Activate";
                        btnStatus.CommandName = "ActivateRec";
                        btnStatus.OnClientClick = "return confirm('Activate " + login + "? They will be able to log in again.');";

                        if (Convert.ToInt32(drv["CanActivate"]) != 1)
                        {
                            btnStatus.Enabled = false;
                            btnStatus.ToolTip = "You cannot activate this user";
                        }
                    }

                    // The protected system account (BMMS-Fix-SystemAccount-Stage3.sql): shown greyed with a label;
                    // the flags above are already 0, and the procedures refuse it anyway (Reason 7)
                    if (Common.IsSystemAccountRow(drv.Row))
                    {
                        e.Row.CssClass = (e.Row.CssClass + " wb-row-inactive").Trim();

                        Label lblStatus = (Label)e.Row.FindControl("lblStatus");
                        lblStatus.Text = HttpUtility.HtmlEncode(drv["Status"].ToString()) + " (System account)";

                        string tip = "Protected system account";
                        ((Button)e.Row.FindControl("btnEdit")).ToolTip = tip;
                        ((Button)e.Row.FindControl("btnDelete")).ToolTip = tip;
                        btnStatus.ToolTip = tip;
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
                Utilities.GoToErrPage(className, "grvUser_RowDataBound", ex);
            }
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["dtUser"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["dtUser"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion

        #region ActingUserId
        // The logged-in user, from the server-side session only (0 when missing; the procedures refuse 0)
        private int ActingUserId()
        {
            int userId;
            return (Session["UserId"] != null && int.TryParse(Session["UserId"].ToString(), out userId)) ? userId : 0;
        }
        #endregion

        #region btnAdd_Click
        protected void btnAdd_Click(object sender, EventArgs e)
        {
            MsgHide();
            LoadDDLlist();
            ClearText();
            ddlRole.Enabled = true;
            hdnUserId.Value = "0";
            ViewState["CurrentManagerId"] = 0;
            ViewState["NotAllowedManagerIds"] = null;   // step UD1c
            ViewState["EditedUserInactive"] = false;
            pnlViewUser.Visible = false;
            pnlEditUser.Visible = true;
            pnlPwd.Visible = true;
            ScriptManager.GetCurrent(this).SetFocus(txtUserName.ClientID);
            ddlManager.Enabled = false;
            txtLoginName.Enabled = true;
            btnSave.Text = "Save";
        }
        #endregion

        // Step SP1 (owner 2026-12-08): added to the saved message of a new user
        private const string NewUserNextSignInSentence = " The user chooses a new password at the next sign-in.";

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (PageValidation())
            {
                UserMgr myUserMgr = new UserMgr();
                UserBAL myUser = new UserBAL();
                string sMsg = string.Empty;
                bool saved = false;

                try
                {
                    if (btnSave.Text == "Save")
                        myUser.Code = "Save";
                    if (btnSave.Text == "Update")
                        myUser.Code = "Update";

                    // Step SP1: the ids checked in PageValidation (was Convert.ToInt16)
                    myUser.UserId = postedUserId;
                    myUser.UserName = txtUserName.Text.Trim();
                    myUser.DepartmentId = postedDepartmentId;   // step SX5 (C1): checked in PageValidation
                    myUser.DesignationId = postedDesignationId;
                    myUser.ManagerId = postedManagerId;
                    myUser.RoleId = postedRoleId;
                    myUser.EmailId = txtEmailId.Text.Trim();
                    myUser.LoginName = txtLoginName.Text.Trim();

                    myUser.Password = (btnSave.Text == "Save") ? Common.HashPassword(txtPassword.Text) : string.Empty;

                    // Step UD1a: the departments (home first); null keeps the stored mappings
                    myUser.DepartmentIds = DepartmentIdsToSave();


                    // Acting user: the server-side session only
                    myUser.CreatedOn = System.DateTime.Now;
                    myUser.CreatedBy = ActingUserId();
                    myUser.UpdatedOn = System.DateTime.Now;
                    myUser.UpdatedBy = ActingUserId();

                    UserChangeResult result = myUserMgr.AddEditUser(myUser);

                    string closed = result.SuccessDetail(UserChangeReason.MappingsClosedPrefix);
                    string released = result.ReleasedMessage();   // step UD1b, already encoded

                    // Step SX10 (G8): "User <name> was saved." or "User <name> was updated.", then what else happened
                    string savedText = SaveText.Saved("User", txtUserName.Text, myUser.Code == "Save");
                    if (result.Result == 1 && closed.Length > 0)
                        // Step SX1 (M16): the cause and "departments" named, so a department called Admin is not read
                        // as the role
                        sMsg = savedText + " The role changed, so these departments are no longer mapped to the user from today: "
                             + HttpUtility.HtmlEncode(closed) + "."
                             + (released.Length > 0 ? " " + released : "");
                    else if (result.Result == 1 && released.Length > 0)
                        sMsg = savedText + " " + released;
                    else if (result.Result == 1)
                        sMsg = savedText;
                    else if (result.Reason != UserChangeReason.None)
                        sMsg = result.RefusalMessage(myUser.Code == "Save" ? "create a user with this role" : "make this change to this user", className);
                    else
                        sMsg = "Record Not Saved";

                    // Step SP1 (owner 2026-12-08): a new user must choose a new password at the first sign-in; the saved
                    // message says so
                    saved = result.Result == 1;
                    if (saved && myUser.Code == "Save")
                        sMsg += NewUserNextSignInSentence;   // step SX10 (G8): the text always ends with a full stop
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "btnSave_Click", ex);
                    return;   // Step SX5 (C1, K2): after the error-page redirect nothing below runs
                }
                finally
                {
                    myUserMgr = null;
                    myUser = null;
                }

                MsgDisplay(sMsg, saved ? MessageKind.Success : MessageKind.Error);   // step SX10 (G8): nothing saved = red

                // Step SX2 (M13): a refused save keeps the form open with the values typed and the message; nothing
                // was saved. (This save has no "no longer exists" reason of its own: every refusal keeps it open.)
                if (!saved)
                    return;

                pnlViewUser.Visible = true;
                pnlEditUser.Visible = false;
                LoadUser();
            }
        }
        #endregion

        #region PageValidation
        // Step SP1: the posted user id and Reporting Person, parsed once in PageValidation
        private int postedUserId;
        private int postedManagerId;
        // Step SX5 (C1): the department, designation and role, parsed there too; the message is Common.FormNotValidMessage
        private int postedDepartmentId;
        private int postedDesignationId;
        private int postedRoleId;

        private bool PageValidation()
        {
            // Step SP1: a posted id that is not a whole number stops the save (was Convert.ToInt16 in btnSave_Click)
            if (!Common.TryParseId(hdnUserId.Value, out postedUserId) || !Common.TryParseId(ddlManager.SelectedValue, out postedManagerId)
                || !Common.TryParseId(ddlDepartment.SelectedValue, out postedDepartmentId)
                || !Common.TryParseId(ddlDesignation.SelectedValue, out postedDesignationId)
                || !Common.TryParseId(ddlRole.SelectedValue, out postedRoleId))
            {
                MsgDisplay(Common.FormNotValidMessage);
                return false;
            }

            DataTable dtUser = (DataTable)ViewState["dtUser"];

            DataView dv = new DataView(dtUser);

            dtUser.CaseSensitive = false;

            if (btnSave.Text == "Save")
            {
                dv.RowFilter = " LoginName = '" + txtLoginName.Text.Trim().ToLower().Replace("'", "''") + "'";

                // Step SP1: the one server password rule (length 8 to 64, signs, confirmation, not the default)
                string passwordProblem = Common.CheckNewPassword(txtPassword.Text, txtConfirmPassword.Text, null);
                if (passwordProblem != null)
                {
                    MsgDisplay(HttpUtility.HtmlEncode(passwordProblem));
                    ScriptManager.GetCurrent(this).SetFocus(txtPassword.ClientID);
                    return false;
                }
            }
            if (btnSave.Text == "Update")
                dv.RowFilter = " LoginName = '" + txtLoginName.Text.Trim().ToLower().Replace("'", "''") + "' and UserId <> " + postedUserId.ToString();


            DataTable dtFilter = dv.ToTable("dtDepartment");

            if (dtFilter.Rows.Count > 0)
            {
                MsgDisplay("Duplicate Login User Id not allowed");
                ScriptManager.GetCurrent(this).SetFocus(txtLoginName.ClientID);
                return false;
            }

            // Step SX11 (R2, R3, R5): the department and designation chosen, from a fresh read (never from the list text)
            string inactiveRefusal = InactiveChoiceRefusal();
            if (inactiveRefusal != null)
            {
                MsgDisplay(inactiveRefusal, MessageKind.Error);   // a refused save: red
                return false;
            }

            // Step UD1c: not saved while a Reporting Person "(not allowed now)" is chosen; the form stays open
            // (spr_AddEditUser refuses it too, Reason 31)
            if (NotAllowedManagerChosen())
            {
                MsgDisplay(HttpUtility.HtmlEncode(UserChangeReason.ReportingPersonNotAllowedMessage));
                ddlManager.Enabled = true;
                ScriptManager.GetCurrent(this).SetFocus(ddlManager.ClientID);
                return false;
            }


            return true;
        }
        #endregion

        #region Inactive department or designation (step SX11)
        // Step SX11 (R1): "(inactive)" after the name of the user's own entry that is inactive now
        private const string InactiveSuffix = " (inactive)";

        // Step SX11 (R1): adds the stored entry to its list when it is not there (it is inactive now): "<name> (inactive)".
        // Nothing else inactive is offered. The DropDownList encodes the text itself. All: every row with its status.
        private static void AddStoredInactive(DropDownList List, DataTable All, string IdColumn, string NameColumn, int StoredId)
        {
            if (StoredId <= 0 || List.Items.FindByValue(StoredId.ToString()) != null)
                return;

            DataRow row = FindRow(All, IdColumn, StoredId);
            if (row != null)
                List.Items.Add(new ListItem(Convert.ToString(row[NameColumn]).Trim() + InactiveSuffix, StoredId.ToString()));
        }

        private static DataRow FindRow(DataTable All, string IdColumn, int Id)
        {
            if (All == null || Id <= 0)
                return null;
            foreach (DataRow row in All.Rows)
                if (row[IdColumn] != DBNull.Value && Convert.ToInt32(row[IdColumn]) == Id)
                    return row;
            return null;
        }

        private static bool IsActiveRow(DataRow Row)
        {
            return Row.Table.Columns.Contains("StatusId") && Row["StatusId"] != DBNull.Value && Convert.ToInt32(Row["StatusId"]) == 1;
        }

        // Step SX11 (R2, R3, R5): null when the department and designation chosen may be saved, else the red message.
        // Read fresh at Save, never from the "(inactive)" text: the edited user's status and stored values, and the status
        // of every department and designation. On Add (no user yet) and on Update:
        //   an active entry: allowed;
        //   the user's own stored entry, inactive now: refused while the user is active (R2), kept for an inactive user (R3);
        //   any other inactive entry: refused; an id that is no entry (or "- Select -" that is not stored): the form is not valid.
        private string InactiveChoiceRefusal()
        {
            int storedDepartment = -1, storedDesignation = -1;   // Add: nothing is stored, so "- Select -" is not valid
            bool userActive = false;

            if (postedUserId > 0)
            {
                UserAccessState state = UserMgr.GetUserAccessState(postedUserId);
                if (state == null)
                    return null;   // the user no longer exists: spr_AddEditUser refuses the save
                userActive = state.IsActive;
                UserBAL stored = UserMgr.GetUserByUserId(postedUserId);
                storedDepartment = stored.DepartmentId;
                storedDesignation = stored.DesignationId;
            }

            string refusal = ChoiceRefusal("Department", "department", DepartmentMgr.GetDepartmentList(-1), "DepartmentId", "DepartmentName",
                                           postedDepartmentId, storedDepartment, userActive);
            if (refusal != null)
            {
                ScriptManager.GetCurrent(this).SetFocus(ddlDepartment.ClientID);
                return refusal;
            }

            refusal = ChoiceRefusal("Designation", "designation", DesignationMgr.GetDesignationList(-1), "DesignationId", "DesignationName",
                                    postedDesignationId, storedDesignation, userActive);
            if (refusal != null)
                ScriptManager.GetCurrent(this).SetFocus(ddlDesignation.ClientID);
            return refusal;
        }

        private static string ChoiceRefusal(string Kind, string KindLower, DataTable All, string IdColumn, string NameColumn,
                                            int Posted, int Stored, bool UserActive)
        {
            DataRow row = FindRow(All, IdColumn, Posted);
            bool isStored = Posted == Stored;

            if (row == null)
                return isStored ? null : Common.FormNotValidMessage;   // a stored empty or old value is kept as before
            if (IsActiveRow(row))
                return null;

            string name = HttpUtility.HtmlEncode(Convert.ToString(row[NameColumn]).Trim());
            if (!isStored)
                return "Nothing was saved. " + Kind + " " + name + " is inactive. Choose an active " + KindLower + ".";
            if (UserActive)
                return "Nothing was saved. " + Kind + " " + name + " is inactive. Choose an active " + KindLower
                     + ", or Deactivate the user first.";
            return null;   // R3: an inactive user keeps the stored entry
        }

        // Step SX11 (R4): Activate is refused while the user's designation is inactive (spr_SetUserStatusByUserId checks the
        // home department itself). Null when allowed, or when the user no longer exists (the procedure refuses then).
        private static string ActivateDesignationRefusal(int UserId)
        {
            if (UserMgr.GetUserAccessState(UserId) == null)
                return null;

            DataRow row = FindRow(DesignationMgr.GetDesignationList(-1), "DesignationId", UserMgr.GetUserByUserId(UserId).DesignationId);
            if (row == null || IsActiveRow(row))
                return null;

            return "Not activated: designation " + HttpUtility.HtmlEncode(Convert.ToString(row["DesignationName"]).Trim())
                 + " is inactive. Reactivate it or change the user's designation first.";
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            MsgHide();
            pnlViewUser.Visible = true;
            pnlEditUser.Visible = false;
        }
        #endregion

        #region grvUser_RowCommand
        protected void grvUser_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (e.CommandName == "EditRec")
                {
                    int UserId = Convert.ToInt32(e.CommandArgument);

                    UserChangeResult canEdit = UserMgr.CheckUserChange(ActingUserId(), UserId, "Edit", 0);
                    if (canEdit.Result != 1)
                    {
                        MsgDisplay(canEdit.RefusalMessage("edit this user", className));
                        return;
                    }

                    pnlViewUser.Visible = false;
                    pnlEditUser.Visible = true;
                    LoadDDLlist();
                    UserBAL myUser = new UserBAL();
                    myUser = UserMgr.GetUserByUserId(UserId);

                    hdnUserId.Value = myUser.UserId.ToString();
                    txtUserName.Text = myUser.UserName;
                    // Step SX11 (R1): the lists hold active entries only; the user's own department or designation that is
                    // inactive now is added as "<name> (inactive)" and chosen (it threw here before: a value not in the list)
                    AddStoredInactive(ddlDepartment, DepartmentMgr.GetDepartmentList(-1), "DepartmentId", "DepartmentName", myUser.DepartmentId);
                    AddStoredInactive(ddlDesignation, DesignationMgr.GetDesignationList(-1), "DesignationId", "DesignationName", myUser.DesignationId);
                    ddlDepartment.Text = myUser.DepartmentId.ToString();

                    // Step UD1a: the departments managed; an inactive user's are shown but not changed
                    DataRow[] listed = ((DataTable)ViewState["dtUser"]).Select("UserId = " + UserId.ToString());
                    ViewState["EditedUserInactive"] = listed.Length > 0 && Convert.ToInt32(listed[0]["AccountStatus"]) != 1;
                    LoadUserDepartments(UserId);
                    // keep the current manager in the list even if inactive (stage 2a)
                    ViewState["CurrentManagerId"] = myUser.ManagerId;
                    LoadMgrController(myUser.DepartmentId);
                    ddlDesignation.Text = myUser.DesignationId.ToString();
                    ddlManager.Text = myUser.ManagerId.ToString();
                    
                    ddlRole.Text = myUser.RoleId.ToString();
                    // Step UD1c: a Reporting Person "(not allowed now)" can be changed whatever the role (Save is refused while it is chosen)
                    if (ddlRole.SelectedItem.Text.ToLower() == "user" || NotAllowedManagerChosen())
                        ddlManager.Enabled = true;
                    else
                        ddlManager.Enabled = false;

                    // Visual only: spr_AddEditUser refuses a role change anyway
                    ddlRole.Enabled = UserMgr.CheckUserChange(ActingUserId(), UserId, "RoleChange", 0).Result == 1;

                    txtEmailId.Text = myUser.EmailId;
                    txtLoginName.Text = myUser.LoginName;
                    txtLoginName.Enabled = false;
                    txtPassword.Text = string.Empty;
                    txtConfirmPassword.Text = string.Empty;
                    pnlPwd.Visible = false;

                    ScriptManager.GetCurrent(this).SetFocus(txtUserName.ClientID);
                    btnSave.Text = "Update";
                    MsgHide();
                }
                if (e.CommandName == "DeleteRec")
                {
                    int UserId = Convert.ToInt32(e.CommandArgument);

                    // An unexpected error is not "in use": it goes to the outer catch and the error page
                    UserChangeResult result = UserMgr.DeleteUserByUserId(UserId, ActingUserId());

                    if (result.Result == 1)
                        MsgDisplay(GridDelete.DeletedMessage("User", GridDelete.RowLabelText(e.CommandSource, "lblEmployeName")), MessageKind.Success);   // step SX10 (G6): names the item
                    else
                        MsgDisplay(result.RefusalMessage("delete this user", className));

                    LoadUser();
                }
                if (e.CommandName == "DeactivateRec" || e.CommandName == "ActivateRec")
                {
                    int UserId = Convert.ToInt32(e.CommandArgument);
                    bool activate = e.CommandName == "ActivateRec";

                    // Step SX11 (R4): not activated while the user's designation is inactive (red: a refusal)
                    string designationRefusal = activate ? ActivateDesignationRefusal(UserId) : null;
                    if (designationRefusal != null)
                    {
                        MsgDisplay(designationRefusal, MessageKind.Error);
                        LoadUser();
                        return;
                    }

                    // spr_SetUserStatusByUserId checks the rules again under its lock
                    UserChangeResult result = UserMgr.SetUserStatusByUserId(UserId, activate ? 1 : 0, ActingUserId());

                    string notRestored = result.SuccessDetail(UserChangeReason.NotRestoredPrefix);

                    if (result.Result == 1 && activate && notRestored.Length > 0)
                        // Activated, but not completely: a warning, so the department left out is noticed
                        MsgDisplay("Activated. Not restored (department inactive): " + HttpUtility.HtmlEncode(notRestored), MessageKind.Warning);
                    else if (result.Result == 1 && !activate && result.ReleasedMessage().Length > 0)
                        MsgDisplay("User deactivated. " + result.ReleasedMessage(), MessageKind.Success);   // step UD1b
                    else if (result.Result == 1)
                        MsgDisplay(activate ? "User activated" : "User deactivated", MessageKind.Success);
                    else
                        // Step SX11 (owner D): an Activate refusal is red; a Deactivate refusal as before
                        MsgDisplay(result.RefusalMessage(activate ? "activate this user" : "deactivate this user", className),
                                   activate ? MessageKind.Error : MessageKind.Warning);

                    LoadUser();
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
            txtUserName.Text = string.Empty;
            ddlDepartment.Text = "0";
            ddlDesignation.Text = "0";
            ddlManager.Text = "0";
            ddlRole.Text = "0";
            txtEmailId.Text = string.Empty;
            txtLoginName.Text = string.Empty;
            txtPassword.Text = string.Empty;
            txtConfirmPassword.Text = string.Empty;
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

        #region ddlRole_SelectedIndexChanged
        protected void ddlRole_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (ddlRole.SelectedItem.Text.ToLower() == "user")
            {
                ddlManager.Enabled = true;
            }
            else
            {
                // Step UD1c: a Reporting Person "(not allowed now)" stays changeable for every role
                ddlManager.Enabled = NotAllowedManagerChosen();
            }
        }
        #endregion

        #region ddlDepartment_SelectedIndexChanged
        protected void ddlDepartment_SelectedIndexChanged(object sender, EventArgs e)
        {
            int DepartmentId = int.Parse(ddlDepartment.SelectedValue.ToString());

            // Step SX3 (A4): a Reporting Person chosen before the change is cleared (UD1c); the field says so
            bool hadManager = ddlManager.SelectedItem != null && ddlManager.SelectedValue != "0" && ddlManager.SelectedValue != string.Empty;

            LoadMgrController(DepartmentId);
            // Step UD1c: a new department clears the Reporting Person; one of the new department's list is chosen again
            ddlManager.SelectedIndex = 0;

            spanManagerCleared.Visible = hadManager;
            if (hadManager)
                ddlManager.Attributes["aria-describedby"] = spanManagerCleared.ClientID;

            // Step UD1a: the previous home department stays ticked (it is still managed until it is unticked)
            string previousHome = ViewState["HomeDepartment"] as string;
            ListItem previous = previousHome == null ? null : cblDepartments.Items.FindByValue(previousHome);
            if (previous != null && ManagerRoleSelected() && !EditedUserInactive())
                previous.Selected = true;
        }
        #endregion


        #region LoadMgrController
        private void LoadMgrController(int DepartmentId)
        {
            // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): the active Controllers and the active Managers of the chosen
            // department (spr_GetReportingPersonList), never the user himself, plus the user's current Reporting Person
            // when he is none of them, shown "(not allowed now)"; Save is refused while that one is chosen (PageValidation,
            // and spr_AddEditUser with Reason 31). Before, the Managers and Controllers of the department.
            // Step UN3: the text is "Name (login)", sorted by name, then login; the value stays UserId.
            int currentManagerId = ViewState["CurrentManagerId"] == null ? 0 : (int)ViewState["CurrentManagerId"];
            int editedUserId;
            if (!int.TryParse(hdnUserId.Value, out editedUserId) || editedUserId < 0)
                editedUserId = 0;

            int reason;
            DataTable dtMgrController = UserMgr.WithUserDisplayName(
                UserMgr.GetReportingPersonList(ActingUserId(), DepartmentId, editedUserId, currentManagerId, out reason));

            string notAllowed = string.Empty;
            foreach (DataRow row in dtMgrController.Rows)
            {
                if (Convert.ToBoolean(row["Allowed"]))
                    continue;
                row[UserMgr.UserDisplayNameColumn] = Common.UserDisplayName(Convert.ToString(row["UserName"]).Trim(),
                    Convert.ToString(row["LoginName"]).Trim(), true) + UserMgr.NotAllowedNowText;
                notAllowed += "," + Convert.ToString(row["UserId"]);
            }
            ViewState["NotAllowedManagerIds"] = notAllowed + ",";

            Common.LoadDropdownlist(ddlManager, dtMgrController, UserMgr.UserDisplayNameColumn, "UserId", true);
        }

        // Step UD1c: the chosen Reporting Person is listed "(not allowed now)"
        private bool NotAllowedManagerChosen()
        {
            string ids = ViewState["NotAllowedManagerIds"] as string;
            return ids != null && ddlManager.SelectedItem != null && ddlManager.SelectedValue != "0"
                && ids.Contains("," + ddlManager.SelectedValue + ",");
        }
        #endregion
        
    }
}

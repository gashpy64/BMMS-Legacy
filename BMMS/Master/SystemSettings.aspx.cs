using System;
using System.Data;
using System.Globalization;
using System.Web;
using System.Web.UI;
using System.Web.UI.HtmlControls;
using System.Web.UI.WebControls;
using BMMSBAL;

namespace BMMS.Master
{
    /// <summary>
    /// Admin options kept in the database (App_Setting, BMMS-Fix-MeetingLocks-Step16.sql), the
    /// organisation details and logo printed on the output (BMMS-Fix-OrganisationSettings-Step19.sql).
    /// Admin only (XML/PageAccess.xml); the procedures refuse anyone else as well.
    /// </summary>
    public partial class SystemSettings : System.Web.UI.Page
    {
        private string className = "SystemSettings";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step SP3a: the roles of PageAccess.xml, written here (role read from the database; ends the request
            // otherwise), so the page does not rely on PageAccess.xml alone
            BMMS.Security.PageAccessModule.RequireRole("admin");

            // Step UI3c: the tab title from PageSettings.xml (the tab kept the previous page's title before)
            Common.InitSetup(className);

            if (!IsPostBack)
            {
                try
                {
                    MsgHide();
                    LoadSettings();
                    LoadDeptRule();
                    LoadLogRetention();
                    LoadBackupFolder();
                    LoadOrganisation();
                    LoadLogo();
                }
                catch (Exception ex)
                {
                    Utilities.GoToErrPage(className, "Page_Load", ex);
                }
            }
        }
        #endregion

        #region LoadSettings
        private void LoadSettings()
        {
            DataTable dt = Utilities.GetAppSetting(Utilities.AgendaControllerBypass);

            // No row: the procedures treat the option as on
            chkAgendaControllerBypass.Checked = dt.Rows.Count == 0 || dt.Rows[0]["SettingValue"].ToString() == "1";

            litLastChanged.Text = string.Empty;
            if (dt.Rows.Count > 0 && dt.Rows[0]["LastChangedOn"] != DBNull.Value)
            {
                litLastChanged.Text = "Last changed by " + HttpUtility.HtmlEncode(dt.Rows[0]["LastChangedBy"].ToString())
                    + " on " + Convert.ToDateTime(dt.Rows[0]["LastChangedOn"]).ToString("dd-MMM-yyyy HH:mm") + ".";
            }
        }
        #endregion

        #region LoadDeptRule
        // Step UD1a (BMMS-Fix-UserHistory-Step39.sql): rule 6, stored only. The card is shown only when step 39
        // has added the setting row; a value other than "controller" shows as the default "refuse".
        private void LoadDeptRule()
        {
            DataTable dt = Utilities.GetAppSetting(Utilities.DeptNoManagerAction);

            pnlDeptRule.Visible = dt.Rows.Count > 0;
            if (dt.Rows.Count == 0)
                return;

            rblDeptNoManagerAction.SelectedValue = dt.Rows[0]["SettingValue"].ToString() == "controller" ? "controller" : "refuse";

            litDeptRuleLastChanged.Text = string.Empty;
            if (dt.Rows[0]["LastChangedOn"] != DBNull.Value)
            {
                litDeptRuleLastChanged.Text = "Last changed by " + HttpUtility.HtmlEncode(dt.Rows[0]["LastChangedBy"].ToString())
                    + " on " + Convert.ToDateTime(dt.Rows[0]["LastChangedOn"]).ToString("dd-MMM-yyyy HH:mm") + ".";
            }
        }
        #endregion

        #region btnSaveDeptRule_Click
        protected void btnSaveDeptRule_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgDeptRule, spanMsgDeptRule);   // step SX2 (LR1-2)

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());

                // Only the two values are sent; the procedure refuses anything else (Reason 3)
                string value = rblDeptNoManagerAction.SelectedValue == "controller" ? "controller" : "refuse";

                MeetingChangeResult result = Utilities.SetDepartmentManagerRule(value, ActingUserId);

                if (result.Result == 1)
                    MsgDisplay(value == "controller"
                        ? "Saved: when a department has no active Manager, a new agenda item will be sent to the Controller. The setting is now in use."
                        : "Saved: when a department has no active Manager, a new agenda item will be refused. The setting is now in use.",
                        MessageKind.Success);
                else if (result.Reason == MeetingChangeReason.ActingUserInvalid)
                    MsgDisplay(result.RefusalMessage());
                else if (result.Reason == MeetingChangeReason.NotFound)
                    MsgDisplay("Not saved: only an Admin can change system settings.");
                else
                    MsgDisplay("Not saved: the value is not valid.");

                LoadDeptRule();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "btnSaveDeptRule_Click", ex);
            }
        }
        #endregion

        #region LoadLogRetention
        // Step LR1 (BMMS-Fix-LogRetention-Step60.sql): the card is shown only when step 60 has added the setting
        // row. The box shows the value BMMS uses (a value that is not 30 to 730 is used as 90).
        private void LoadLogRetention()
        {
            DataTable dt = Utilities.GetAppSetting(LogRetention.SettingCode);

            pnlLogRetention.Visible = dt.Rows.Count > 0;
            if (dt.Rows.Count == 0)
                return;

            txtLogRetentionDays.Text = LogRetention.ParseOrDefault(dt.Rows[0]["SettingValue"].ToString()).ToString(CultureInfo.InvariantCulture);

            litLogRetentionLastChanged.Text = string.Empty;
            if (dt.Rows[0]["LastChangedOn"] != DBNull.Value)
            {
                litLogRetentionLastChanged.Text = "Last changed by " + HttpUtility.HtmlEncode(dt.Rows[0]["LastChangedBy"].ToString())
                    + " on " + Convert.ToDateTime(dt.Rows[0]["LastChangedOn"]).ToString("dd-MMM-yyyy HH:mm") + ".";
            }
        }
        #endregion

        #region btnSaveLogRetention_Click
        protected void btnSaveLogRetention_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgLogRetention, spanMsgLogRetention);   // step SX2 (LR1-2)

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());

                // A whole number from 30 to 730 only (digits, no sign); spr_SetLogRetentionDays checks again (Reason 3)
                int days;
                if (!int.TryParse(txtLogRetentionDays.Text.Trim(), NumberStyles.None, CultureInfo.InvariantCulture, out days)
                    || !LogRetention.IsValid(days))
                {
                    MsgDisplay(RetentionNotValidMessage(txtLogRetentionDays.Text.Trim()));   // step SX2 (LR1-3)
                    return;
                }

                MeetingChangeResult result = Utilities.SetLogRetentionDays(days, ActingUserId);

                if (result.Result == 1)
                {
                    // The log writers use the new value from now on (they never read the database)
                    LogRetention.Set(days);
                    MsgDisplay("Saved: log files older than " + days + " days are deleted from now on.", MessageKind.Success);
                    LoadLogRetention();
                }
                else if (result.Reason == MeetingChangeReason.ActingUserInvalid)
                    MsgDisplay(result.RefusalMessage());
                else if (result.Reason == MeetingChangeReason.NotFound)
                    MsgDisplay("Not saved: only an Admin can change system settings.");
                else
                    MsgDisplay(RetentionNotValidMessage(txtLogRetentionDays.Text.Trim()));   // step SX2 (LR1-3; ux-reviewer Low)
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "btnSaveLogRetention_Click", ex);
            }
        }
        #endregion

        #region Backup folder
        // Step SX8 (database step 72, BMMS-Fix-MasterOrder-Step72.sql): the folder Backup Database writes to. The card is
        // shown only when step 72 has added the setting row. The box shows the value saved here ("" when none: BMMS
        // then uses the BackupFolder key of Web.config, else SQL Server's default folder; neither is shown). At page
        // open the saved value is checked against the site's folder (a value saved by BMMS-Set-BackupFolder.sql was
        // not: a script does not know the site's folder); a value that fails shows the warning of the card.
        private void LoadBackupFolder()
        {
            DataTable dt = Utilities.GetAppSetting(Sql_Backup_Mgr.SettingCode);

            pnlBackupFolder.Visible = dt.Rows.Count > 0;
            if (dt.Rows.Count == 0)
                return;

            string saved = dt.Rows[0]["SettingValue"].ToString().Trim();
            txtBackupFolder.Text = saved;
            // Owner (C9): a network folder can only have been set with BMMS-Set-BackupFolder.sql. It is shown (the box
            // encodes it) with the note of the card; the page never asks SQL Server to look for it.
            spanBackupFolderNetwork.Visible = Sql_Backup_Mgr.IsNetworkFolder(saved);
            divBackupFolderWarn.Visible = saved != string.Empty && Sql_Backup_Mgr.StoredFolderProblem(saved) != string.Empty;

            litBackupFolderLastChanged.Text = string.Empty;
            if (dt.Rows[0]["LastChangedOn"] != DBNull.Value)
            {
                litBackupFolderLastChanged.Text = "Last changed by " + HttpUtility.HtmlEncode(dt.Rows[0]["LastChangedBy"].ToString())
                    + " on " + Convert.ToDateTime(dt.Rows[0]["LastChangedOn"]).ToString("dd-MMM-yyyy HH:mm") + ".";
            }
        }

        protected void btnCheckBackupFolder_Click(object sender, EventArgs e)
        {
            BackupFolderAction(true);
        }

        protected void btnSaveBackupFolder_Click(object sender, EventArgs e)
        {
            BackupFolderAction(false);
        }

        // Check folder (checkOnly) and Save: the same checks, on the server, in the same order. 1. Here: length,
        // characters, full folder path, outside the site's folder (Sql_Backup_Mgr.TypedFolderProblem; fail closed).
        // 2. spr_SetBackupFolder: the acting user (active, Admin), the format again, and whether SQL Server sees the
        // folder. Check folder saves nothing; Save saves only a folder that passed, and writes the audit and
        // governance rows (old and new value). An empty box: nothing to check; saved, it clears the setting.
        private void BackupFolderAction(bool checkOnly)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgBackupFolder, spanMsgBackupFolder);

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());
                string typed = txtBackupFolder.Text.Trim();
                string notDone = checkOnly ? "Not accepted (nothing was saved): " : "Not saved: ";

                if (checkOnly && typed.Length == 0)
                {
                    MsgDisplay("Nothing to check: the box is empty. Nothing was saved. " + BackupFolderEmptyNote);
                    return;
                }

                string problem = Sql_Backup_Mgr.TypedFolderProblem(typed);
                if (problem == Sql_Backup_Mgr.ProblemNetwork)
                {
                    MsgDisplay(BackupFolderNetworkText);
                    return;
                }
                if (problem != string.Empty)
                {
                    MsgDisplay(notDone + BackupFolderProblemText(problem, typed));
                    return;
                }

                MeetingChangeResult result = Utilities.SetBackupFolder(typed, ActingUserId, checkOnly);

                if (result.Result == 1 && checkOnly)
                    MsgDisplay("Folder found: SQL Server sees the folder " + ShownFolder(typed)
                        + ". Nothing was saved yet: press Save to use it. " + BackupFolderFirstBackupNote, MessageKind.Success);
                else if (result.Result == 1)
                {
                    LoadBackupFolder();
                    MsgDisplay(typed.Length == 0
                        ? "Saved: no backup folder is set here now. " + BackupFolderEmptyNote
                        : "Saved: backups go to the folder " + ShownFolder(typed) + " from the next backup on. " + BackupFolderFirstBackupNote,
                        MessageKind.Success);
                }
                else if (result.Reason == MeetingChangeReason.ActingUserInvalid)
                    MsgDisplay(result.RefusalMessage());
                else if (result.Reason == MeetingChangeReason.NotFound)
                    MsgDisplay(notDone + "only an Admin can change system settings.");
                else if (result.ReasonDetail == Sql_Backup_Mgr.ProblemNetwork)
                    MsgDisplay(BackupFolderNetworkText);
                else
                    MsgDisplay(notDone + BackupFolderProblemText(result.ReasonDetail, typed));
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, checkOnly ? "btnCheckBackupFolder_Click" : "btnSaveBackupFolder_Click", ex);
            }
        }

        // Owner's text (C9): the whole message of a network folder typed on the page, on Check folder and on Save
        private const string BackupFolderNetworkText = "Enter a folder on a drive of the SQL Server machine, for example "
            + "D:\\BMMS-Backups. A network folder can be set only by the server administrator. Nothing was saved.";
        private const string BackupFolderFirstBackupNote = "The first backup shows whether SQL Server can write to this folder.";
        private const string BackupFolderEmptyNote = "With the box empty BMMS uses the folder set in the site's Web.config file, "
            + "or else SQL Server's own default backup folder.";

        // The folder as typed, in quotes: at most 200 characters, HTML-encoded. No other path is ever shown.
        private static string ShownFolder(string typed)
        {
            string shown = typed.Length > Sql_Backup_Mgr.MaxFolderLength ? typed.Substring(0, Sql_Backup_Mgr.MaxFolderLength) + "..." : typed;
            return "\"" + HttpUtility.HtmlEncode(shown) + "\"";
        }

        // Why the folder typed was not accepted, by the code of Sql_Backup_Mgr.TypedFolderProblem or the ReasonDetail of
        // spr_SetBackupFolder (never by a message text)
        private static string BackupFolderProblemText(string problem, string typed)
        {
            switch (problem)
            {
                case Sql_Backup_Mgr.ProblemLength:
                    return "the folder path is longer than " + Sql_Backup_Mgr.MaxFolderLength + " characters. Choose a folder with a shorter path.";
                case Sql_Backup_Mgr.ProblemCharacters:
                    return ShownFolder(typed) + " has a character that a folder path cannot have (&lt; &gt; &quot; | ? *, a tab or a "
                         + "line break) or that the database cannot store. Type the path again without it.";
                case Sql_Backup_Mgr.ProblemNotFullPath:
                    return ShownFolder(typed) + " is not a full folder path. Start with a drive, as in D:\\BMMS-Backups; "
                         + "a part \".\" or \"..\" is not accepted.";
                case Sql_Backup_Mgr.ProblemInsideSite:
                    return ShownFolder(typed) + " is inside the web site's folder, where a backup file could be downloaded. "
                         + "Choose a folder outside the web site.";
                case "NotFound":
                    return "SQL Server does not see a folder " + ShownFolder(typed) + " on the database server: it does not exist "
                         + "there, or the SQL Server service may not open it. Create the folder there first (or give the SQL Server "
                         + "service the right to it), or check the spelling, then press Check folder again.";
                case "NotChecked":
                    // Owner's test D: no answer from the lookup (it needs SQL Server 2017 or later; Azure SQL Database has
                    // none). Never shown as "not found".
                    return "BMMS could not look for folders on this database server (this needs SQL Server 2017 or later, and "
                         + "is not available on Azure SQL Database), so the folder could not be checked. Leave the box empty to "
                         + "use the default backup folder, or ask your database administrator.";
                default:
                    return "the folder was not accepted. Check the path and try again.";
            }
        }
        #endregion

        #region Organisation details
        // The text boxes in the order of OrganisationDetails.SettingCodes
        private TextBox[] OrganisationBoxes()
        {
            return new TextBox[] { txtOrganisationName, txtOrganisationShortName, txtOrganisationTerm, txtCertificateSignOff,
                                   txtRegisteredOfficeLabel, txtRegisteredOfficeLine1, txtRegisteredOfficeLine2, txtRegisteredOfficeCity,
                                   txtRegisteredOfficePinCode, txtOrganisationPhone, txtOrganisationFax, txtOrganisationEmail };
        }

        private void LoadOrganisation()
        {
            DataTable dt = OrganisationDetails.GetSettings();
            TextBox[] boxes = OrganisationBoxes();

            DateTime lastOn = DateTime.MinValue;
            string lastBy = string.Empty;

            foreach (DataRow row in dt.Rows)
            {
                int index = Array.IndexOf(OrganisationDetails.SettingCodes, row["SettingCode"].ToString());
                if (index >= 0)
                    boxes[index].Text = row["SettingValue"].ToString();

                if (row["LastChangedOn"] != DBNull.Value && Convert.ToDateTime(row["LastChangedOn"]) > lastOn)
                {
                    lastOn = Convert.ToDateTime(row["LastChangedOn"]);
                    lastBy = row["LastChangedBy"].ToString();
                }
            }

            divOrgNotSet.Visible = txtOrganisationName.Text.Trim() == string.Empty;

            litOrgLastChanged.Text = string.Empty;
            if (lastOn > DateTime.MinValue)
                litOrgLastChanged.Text = "Last changed by " + HttpUtility.HtmlEncode(lastBy) + " on " + lastOn.ToString("dd-MMM-yyyy HH:mm") + ".";
        }

        private void LoadLogo()
        {
            bool hasLogo = OrganisationDetails.HasLogo;

            imgLogo.Visible = hasLogo;
            litNoLogo.Visible = !hasLogo;
            btnRemoveLogo.Enabled = hasLogo;

            // The file name is fixed: the query string makes the browser fetch a new upload
            if (hasLogo)
                imgLogo.ImageUrl = OrganisationDetails.LogoVirtualPath + "?v="
                    + System.IO.File.GetLastWriteTimeUtc(OrganisationDetails.LogoFilePath).Ticks;
        }

        private static string FieldLabel(string SettingCode)
        {
            switch (SettingCode)
            {
                case "OrganisationName": return "Organisation name (at most 150 characters)";
                case "OrganisationShortName": return "Short name (at most 100 characters)";
                case "OrganisationTerm": return "Organisation term (letters and spaces, at most 30)";
                case "CertificateSignOff": return "Certificate sign-off (at most 150 characters)";
                case "RegisteredOfficeLabel": return "Office label (at most 60 characters)";
                case "RegisteredOfficeLine1": return "Office address line 1 (at most 100 characters)";
                case "RegisteredOfficeLine2": return "Office address line 2 (at most 100 characters)";
                case "RegisteredOfficeCity": return "City (at most 60 characters)";
                case "RegisteredOfficePinCode": return "PIN code (digits, spaces and hyphens, at most 12)";
                case "OrganisationPhone": return "Phone (digits, spaces and + - ( ) / , at most 60)";
                case "OrganisationFax": return "Fax (digits, spaces and + - ( ) / , at most 60)";
                case "OrganisationEmail": return "E-mail (one address, at most 100 characters)";
                default: return SettingCode;
            }
        }
        #endregion

        #region btnSave_Click
        protected void btnSave_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgAgenda, spanMsgAgenda);   // step SX2 (LR1-2)

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());
                string value = chkAgendaControllerBypass.Checked ? "1" : "0";

                MeetingChangeResult result = Utilities.SetAppSetting(Utilities.AgendaControllerBypass, value, ActingUserId);

                // Step SX10 (G8): the setting of the card named, with its new value; nothing saved = red
                if (result.Result == 1)
                    MsgDisplay("The setting \"" + HttpUtility.HtmlEncode(chkAgendaControllerBypass.Text) + "\" was updated (now "
                               + (chkAgendaControllerBypass.Checked ? "on" : "off") + ").", MessageKind.Success);
                else if (result.Reason == MeetingChangeReason.ActingUserInvalid)
                    MsgDisplay(result.RefusalMessage(), MessageKind.Error);
                else if (result.Reason == MeetingChangeReason.NotFound)
                    MsgDisplay("Only an Admin can change system settings.", MessageKind.Error);
                else
                    MsgDisplay("The value is not valid.", MessageKind.Error);

                LoadSettings();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "btnSave_Click", ex);
            }
        }
        #endregion

        #region btnSaveOrganisation_Click
        protected void btnSaveOrganisation_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgOrganisation, spanMsgOrganisation);   // step SX2 (LR1-2)

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());

                TextBox[] boxes = OrganisationBoxes();
                string[] values = new string[boxes.Length];
                for (int i = 0; i < boxes.Length; i++)
                    values[i] = boxes[i].Text.Trim();

                MeetingChangeResult result = OrganisationDetails.Save(values, ActingUserId);

                if (result.Result == 1)
                {
                    MsgDisplay("Organisation details saved.", MessageKind.Success);
                    LoadOrganisation();
                }
                else if (result.Reason == MeetingChangeReason.ActingUserInvalid)
                    MsgDisplay(result.RefusalMessage());
                else if (result.Reason == MeetingChangeReason.NotFound)
                    MsgDisplay("Only an Admin can change system settings.");
                else
                    // Nothing was saved; the typed values stay in the boxes for correction
                    MsgDisplay("Not saved: " + HttpUtility.HtmlEncode(FieldLabel(result.ReasonDetail))
                        + " is not valid. Line breaks and characters outside Windows-1252 are not allowed.");
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "btnSaveOrganisation_Click", ex);
            }
        }
        #endregion

        #region btnUploadLogo_Click
        protected void btnUploadLogo_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgLogo, spanMsgLogo);   // step SX2 (LR1-2)

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());

                if (!fuLogo.HasFile)
                {
                    MsgDisplay("Choose an image file first.");
                    return;
                }

                // Only the bytes are used: the file name and the type the browser sends are ignored
                bool saved;
                string message = OrganisationDetails.UploadLogo(fuLogo.FileBytes, ActingUserId, out saved);
                MsgDisplay(HttpUtility.HtmlEncode(message), saved ? MessageKind.Success : MessageKind.Warning);

                LoadLogo();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "btnUploadLogo_Click", ex);
            }
        }
        #endregion

        #region btnRemoveLogo_Click
        protected void btnRemoveLogo_Click(object sender, EventArgs e)
        {
            // Step SP3a: checked again before the action, outside any try (RequireRole ends the request)
            BMMS.Security.PageAccessModule.RequireRole("admin");
            UseCardMessage(divMsgLogo, spanMsgLogo);   // step SX2 (LR1-2)

            try
            {
                int ActingUserId = int.Parse(Session["UserId"].ToString());

                bool removed;
                string message = OrganisationDetails.RemoveLogo(ActingUserId, out removed);
                MsgDisplay(HttpUtility.HtmlEncode(message), removed ? MessageKind.Success : MessageKind.Warning);

                LoadLogo();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "btnRemoveLogo_Click", ex);
            }
        }
        #endregion

        #region btnCancel_Click
        protected void btnCancel_Click(object sender, EventArgs e)
        {
            Response.Redirect("~/DashBoard/DashBoard.aspx");
        }
        #endregion

        #region RetentionNotValidMessage
        // Step SX2 (LR1-3): the value typed (at most 20 characters shown, HTML-encoded) and the range
        private static string RetentionNotValidMessage(string typed)
        {
            string range = LogRetention.MinDays + " to " + LogRetention.MaxDays;
            if (typed.Length == 0)
                return "Not saved: enter the number of days to keep the log files, from " + range + ".";
            string shown = typed.Length > 20 ? typed.Substring(0, 20) + "..." : typed;
            return "Not saved: \"" + HttpUtility.HtmlEncode(shown) + "\" is not a whole number of days from " + range
                 + ". Enter a number from " + range + ".";
        }
        #endregion

        #region MsgDisplay
        // Step SX2 (LR1-2): a save shows its message in its own card (UseCardMessage); the bar above the cards keeps
        // the page's own messages. Only one card has a message after a postback.
        private HtmlGenericControl msgDiv, msgSpan;

        private void UseCardMessage(HtmlGenericControl div, HtmlGenericControl span)
        {
            MsgHide();
            msgDiv = div;
            msgSpan = span;
        }

        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            (msgDiv ?? divErrLogin).Attributes.Add("class", Common.MessageCss(kind));
            (msgSpan ?? spanErrLogin).InnerHtml = errMsg;
        }
        #endregion

        #region MsgHide
        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
            foreach (HtmlGenericControl div in new HtmlGenericControl[] { divMsgAgenda, divMsgDeptRule, divMsgLogRetention, divMsgBackupFolder, divMsgOrganisation, divMsgLogo })
                div.Attributes.Add("class", "divErrorHide");
        }
        #endregion
    }
}

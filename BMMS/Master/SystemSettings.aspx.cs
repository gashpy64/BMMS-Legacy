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

                if (result.Result == 1)
                    MsgDisplay("Successfully updated.", MessageKind.Success);
                else if (result.Reason == MeetingChangeReason.ActingUserInvalid)
                    MsgDisplay(result.RefusalMessage());
                else if (result.Reason == MeetingChangeReason.NotFound)
                    MsgDisplay("Only an Admin can change system settings.");
                else
                    MsgDisplay("The value is not valid.");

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
            foreach (HtmlGenericControl div in new HtmlGenericControl[] { divMsgAgenda, divMsgDeptRule, divMsgLogRetention, divMsgOrganisation, divMsgLogo })
                div.Attributes.Add("class", "divErrorHide");
        }
        #endregion
    }
}

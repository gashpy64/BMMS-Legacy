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
    public partial class ResetPassword : System.Web.UI.Page
    {
        private string className = "ResetPassword";

        // Step SP1 (owner 2026-12-08): every text of a done reset says what the user does next
        private const string NextSignInSentence = " The user chooses a new password at the next sign-in.";
        // Step IU1: the reset of an inactive user (no mail); the mail failure text of step M1
        private const string InactiveNoMailMessage = "The password was reset to the default password. No mail was sent because the user is inactive."
            + " The user chooses a new password at the next sign-in, once the user is active.";
        private const string MailNotSentMessage = "The password was reset to the default password, but the mail could not be sent. The error is in the error log."
            + NextSignInSentence;
        // Step SF3: the success text (was "New passward was sent through mail.")
        private const string MailSentMessage = "The password was reset to the default password. A mail was sent to the user." + NextSignInSentence;
        // Step SP1
        private const string FormNotValidMessage = "The form was not valid. Reload the page and try again.";
        private const string SignInPausedText = "Paused after 5 failed tries, until {0}. Resetting the password ends the pause.";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            // Step UI3b: the tab title from PageSettings.xml
            Common.InitSetup(className);

            if (!IsPostBack)
            {
                pnlResetPassword.Visible = false;
                ltrlUserDetails.Text = string.Empty;
                MsgHide();
                LoadLoginUser();
            }
        }
        #endregion


        #region LoadLoginUser
        private void LoadLoginUser()
        {
            try
            {
                DataTable dtUser = new DataTable();
                dtUser = UserMgr.GetUserList();

                // The protected system account changes its own password only (BMMS-Fix-SystemAccount-Stage3.sql)
                for (int i = dtUser.Rows.Count - 1; i >= 0; i--)
                    if (Common.IsSystemAccountRow(dtUser.Rows[i]))
                        dtUser.Rows.RemoveAt(i);

                // Step UN3: "Name (login)" (" (inactive)" added), sorted by name, then login; the value stays UserId
                Common.LoadDropdownlist(ddlLoginUser, UserMgr.WithUserDisplayName(dtUser), UserMgr.UserDisplayNameColumn, "UserId", true);
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "LoadLoginUser", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region ddlLoginUser_SelectedIndexChanged
        protected void ddlLoginUser_SelectedIndexChanged(object sender, EventArgs e)
        {
            MsgHide();

            if (ddlLoginUser.Text == "0")
            {
                pnlResetPassword.Visible = false;
                ltrlUserDetails.Text = string.Empty;
            }
            else
            {
                // Step SP1: the posted id parsed safely (was Convert.ToInt16)
                int UserId;
                if (!Common.TryParseId(ddlLoginUser.SelectedValue, out UserId) || UserId <= 0)
                {
                    pnlResetPassword.Visible = false;
                    ltrlUserDetails.Text = string.Empty;
                    MsgDisplay(FormNotValidMessage);
                    return;
                }

                pnlResetPassword.Visible = true;

                DataTable dtUser = new DataTable();
                dtUser = UserMgr.GetUserDataTableByUserId(UserId);

                ltrlUserDetails.Text = Common.LoadUserDetails(dtUser) + SignInPausedLine(dtUser);
            }
        }
        #endregion

        #region SignInPausedLine
        // Step SP1: a line under the user details while the user's sign-in is paused after 5 failed tries
        // (Users.LockedUntil, read with spr_GetUserByLoginName); the reset below ends the pause. Empty otherwise,
        // and empty when the read fails (the details still show; the failure goes to the error log).
        private string SignInPausedLine(DataTable dtUser)
        {
            try
            {
                if (dtUser == null || dtUser.Rows.Count == 0 || !dtUser.Columns.Contains("LoginName"))
                    return string.Empty;

                DataTable dtLogin = UserMgr.GetUserByLoginName(dtUser.Rows[0]["LoginName"].ToString(), string.Empty, string.Empty, string.Empty);
                if (dtLogin.Rows.Count == 0 || !dtLogin.Columns.Contains("IsLocked") || Convert.ToString(dtLogin.Rows[0]["IsLocked"]) != "1")
                    return string.Empty;

                DateTime until = Convert.ToDateTime(dtLogin.Rows[0]["LockedUntil"]);
                return "<br /><b>Sign-in       : </b>" + HttpUtility.HtmlEncode(string.Format(SignInPausedText, until.ToString("dd-MMM-yyyy HH:mm")));
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "SignInPausedLine", ex.ToString());
                return string.Empty;
            }
        }
        #endregion

        #region btnResetPassword_Click
        protected void btnResetPassword_Click(object sender, EventArgs e)
        {
            // Step RA1a: checked again before the action
            BMMS.Security.PageAccessModule.RequireRole("admin");

            int PasswordLength = 8; // Convert.ToInt16(Common.GetAppSetting("PasswordMaxLength"));
            string NewPassword = Common.DefaultPassword; // Common.CreateRandomPassword(PasswordLength);

            string Subject = "Your password has been reset to default password";
            string BodyText = "Your password has been reset to default password. <br />";
            BodyText += "Please change your password after login.";

            string result = string.Empty;
            string errMsg = string.Empty;

            // Step SP1: the posted id parsed safely (was Convert.ToInt16)
            int UserId;
            if (!Common.TryParseId(ddlLoginUser.SelectedValue, out UserId) || UserId <= 0)
            {
                MsgDisplay(FormNotValidMessage);
                pnlResetPassword.Visible = false;
                return;
            }
            // Acting user: the server-side session only (step SP1: Common.SessionUserId, 0 when missing)
            int UpdatedBy = Common.SessionUserId();

            // Check the rule, reset, and only then send the mail
            UserChangeResult check = UserMgr.CheckUserChange(UpdatedBy, UserId, "ResetPassword", 0);

            if (check.Result != 1)
            {
                errMsg = check.RefusalMessage("reset this user's password", className);
            }
            else if (UserMgr.ResetPasswordByUserId(UserId, Common.HashPassword(NewPassword), UpdatedBy) != 1)
            {
                errMsg = "The password was not reset. Please try again.";
            }
            else
            {
                // Step IU1 (BMMS-Fix-InactiveUsers-Step55.sql): the address and the status of the chosen user come from
                // the database, under the rule of the reset itself; nothing the page holds is used for the mail
                int mailReason;
                string ToMailId;
                bool isActive;

                if (!UserMgr.GetResetPasswordMail(UpdatedBy, UserId, out mailReason, out ToMailId, out isActive))
                {
                    Utilities.WriteErrorLog(className, "btnResetPassword_Click", "spr_GetResetPasswordMail refused after the reset: Reason " + mailReason);
                    errMsg = MailNotSentMessage;
                }
                else if (!isActive)
                {
                    // An inactive user receives no mail (BMMS-Fix-UserStatus-Stage2b.sql)
                    errMsg = InactiveNoMailMessage;
                }
                else
                {
                    // Step ML2c: ToRequired: the mail is for this user; without a valid To address it fails (no Bcc-only mail)
                    result = Mail_Mgr.SendWebEmail(ToMailId, Subject, BodyText, null, null, true);

                    if (result == "Success")
                        errMsg = MailSentMessage;
                    else
                        errMsg = MailNotSentMessage;   // step M1
                }
            }

            MsgDisplay(errMsg, (errMsg == MailSentMessage || errMsg == InactiveNoMailMessage) ? MessageKind.Success
                    : errMsg == "The password was not reset. Please try again." ? MessageKind.Error : MessageKind.Warning);
            pnlResetPassword.Visible = false;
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

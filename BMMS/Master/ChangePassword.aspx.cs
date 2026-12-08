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
    public partial class ChangePassword : System.Web.UI.Page
    {
        private string className = "ChangePassword";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                InitCtrlAttributes();
                ScriptManager.GetCurrent(this).SetFocus(txtOldPassword.ClientID);
            }
        }
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            // Step SP1: the longest password the rule allows (old passwords are shorter)
            string maxLength = Common.PasswordMaxLength().ToString();
            txtOldPassword.Attributes.Add("MaxLength", maxLength);
            txtNewPassword.Attributes.Add("MaxLength", maxLength);
            txtConfirmPassword.Attributes.Add("MaxLength", maxLength);

            btnChangePwd.Attributes.Add("onclick", "return ChangePasswordValidation()");

            txtOldPassword.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtOldPassword.ClientID + "');GoToNxtTxtBox(event,'" + txtOldPassword.ClientID + "')");
            txtNewPassword.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtNewPassword.ClientID + "');GoToNxtTxtBox(event,'" + txtNewPassword.ClientID + "')");
            txtConfirmPassword.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID +
                "','" + txtConfirmPassword.ClientID + "');GoToNxtTxtBox(event,'" + txtConfirmPassword.ClientID + "')");

        }
        #endregion

        #region btnChangePwd_Click
        // Step SP1: the rule of the server (Common.CheckNewPassword: at least 8 characters, the complexity rule, the
        // confirmation, not the default password, not the current one); the result of the save is used (a refused save
        // says so, never "saved").
        private const string NotChangedMessage = "Your password was not changed. Please try again.";
        private const string OldPasswordMessage = "Please enter the correct old password.";
        private const string ChangedMessage = "Your password was changed. Use it the next time you sign in. Any other open session of yours has ended.";

        protected void btnChangePwd_Click(object sender, EventArgs e)
        {
            MsgHide();

            int userId = Common.SessionUserId();
            if (userId <= 0)
            {
                Response.Redirect("~/Default.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            DataTable dtUser = UserMgr.GetUserDataTableByUserId(userId);
            if (dtUser == null || dtUser.Rows.Count == 0 || !dtUser.Columns.Contains("Password"))
            {
                MsgDisplay(NotChangedMessage);
                return;
            }
            string stored = Convert.ToString(dtUser.Rows[0]["Password"]);

            // Step SP1 (owner 2026-12-08): a wrong old password counts toward the pause after 5 failed tries, and the
            // change is refused while sign-in is paused, with the same text (Common.OldPasswordAccepted)
            if (!Common.OldPasswordAccepted(dtUser.Rows[0], txtOldPassword.Text.Trim()))
            {
                MsgDisplay(OldPasswordMessage);
                ScriptManager.GetCurrent(this).SetFocus(txtOldPassword.ClientID);
                return;
            }

            string refusal = Common.CheckNewPassword(txtNewPassword.Text, txtConfirmPassword.Text, stored);
            if (refusal != null)
            {
                MsgDisplay(HttpUtility.HtmlEncode(refusal));
                ScriptManager.GetCurrent(this).SetFocus(txtNewPassword.ClientID);
                return;
            }

            if (UserMgr.ResetPasswordByUserId(userId, Common.HashPassword(txtNewPassword.Text), userId) != 1)
            {
                MsgDisplay(NotChangedMessage);
                return;
            }

            // Step SP1: this session goes on with the new stamp; the user's other sessions end at their next click.
            // Step SP1 (ux-reviewer): when the new stamp cannot be read, this session could not go on; it ends now as at
            // the first sign-in, and the sign-in page says the password was changed (no success text that would hide it)
            bool stampRead = false;
            try
            {
                UserAccessState access = UserMgr.GetUserAccessState(userId);
                if (access != null)
                {
                    Session[BMMS.Security.PageAccessModule.SessionStampKey] = access.SignInStamp;
                    stampRead = true;
                }
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog(className, "btnChangePwd_Click", "Reading the new sign-in stamp: " + ex);
            }

            if (!stampRead)
            {
                BMMS.Security.PageAccessModule.EndSessionAfterPasswordChange();
                return;
            }

            MsgDisplay(ChangedMessage, MessageKind.Success);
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

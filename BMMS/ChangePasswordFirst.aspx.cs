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

namespace BMMS
{
    public partial class ChangePasswordFirst : System.Web.UI.Page
    {
        private string className = "ChangePasswordFirst";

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
        // Step SP1: the change at the first sign-in (and after Reset Password). The rule of the server (Common.CheckNewPassword:
        // at least 8 characters, the complexity rule, the confirmation, not the default password, not the current one);
        // the old password is asked again; the result of the save is used (a refused save says so). After the change the
        // session ends and the sign-in page asks for the new password (the user's other sessions end too: the new stamp).
        private const string NotChangedMessage = "Your password was not changed. Please try again.";
        private const string OldPasswordMessage = "Please enter the correct old password.";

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

            // Step SP1: the session ends; the user signs in with the new password, which sets the session up in full
            BMMS.Security.PageAccessModule.EndSessionAfterPasswordChange();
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

#region Assembly
using System;
using System.Collections.Generic;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Security.Cryptography;
using System.Web;
using System.Web.Caching;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;
using System.Web.UI.HtmlControls;
using BMMSBAL;
#endregion

namespace BMMS
{
    public partial class _Default : System.Web.UI.Page
    {
        private string className = "Login";


        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            InitSetup();

            // Step UN6e: ?v=<stamp> on the stylesheet links of the header (AssetVersion.cs)
            AssetVersion.Register(this);
            // Step SP2: and on the script that shows the message bar of a failed UpdatePanel postback
            AssetVersion.StampScript(ScriptManager1, "~/JScript/AsyncPostBackError.js");
            // Step SX1 (owner A1): Validation.js changed in SX1, so it gets the same ?v=<stamp> (the SP2 rule)
            AssetVersion.StampScript(ScriptManager1, "~/JScript/Validation.js");

            if (!Page.IsPostBack)
            {
                // Step SP1: the second half of a sign-in (see CompleteSignIn); ends this request when it applies
                if (CompleteSignIn())
                    return;

                InitCtrlAttributes();
                ScriptManager.GetCurrent(this).SetFocus(txtLoginName.ClientID);

                // Sent here by PageAccessModule: the account was deactivated while logged in, or (step RA1d) the role
                // or the departments changed, or (step SP1) the password was changed at the first sign-in. The value is
                // only compared with the fixed codes and never shown.
                string status = Request.QueryString["status"];
                if (status == BMMS.Security.PageAccessModule.StatusInactive)
                    MsgDisplay(InactiveMessage);
                else if (status == BMMS.Security.PageAccessModule.StatusChanged)
                    MsgDisplay(AccessChangedMessage);
                else if (status == BMMS.Security.PageAccessModule.StatusPasswordChanged)
                    MsgDisplay(PasswordChangedMessage, MessageKind.Success);
                else if (status == BMMS.Security.PageAccessModule.StatusSignInAgain)
                    MsgDisplay(SignInAgainMessage);
            }
        }
        #endregion

        private const string InactiveMessage = "Your account is inactive. Contact your Admin.";   // step SX10 (W1, D2)
        // Step RA1d: the session was ended because the role or the departments changed
        private const string AccessChangedMessage = "Your access has changed. Please sign in again.";
        // Step SP1: one text for a name that is no user, a wrong password and a paused sign-in (it never says which)
        private const string SignInFailedMessage = "The user ID or password is not correct. "
                                                 + "After 5 failed tries in a row, sign-in is paused for 15 minutes.";
        private const string PasswordChangedMessage = "Your password was changed. Sign in with your new password.";
        // Step SP1 (ux-reviewer): a session ended because the password was changed (in another session) or reset
        private const string SignInAgainMessage = "Your password was changed or reset. Please sign in again.";
        private const string SignInExpiredMessage = "The sign-in was not completed. Please sign in again.";
        private const string DatabaseErrorMessage = "Database not connected";

        #region InitSetup()
        private void InitSetup()
        {
            Page.Title = Common.GetAppSetting("PageTitle") + " - Login";
            // the footer line of the other pages (step B3)
            lblFooter.Text = Common.ProductFooter(typeof(_Default).Assembly);
            txtLoginName.Attributes.Add("MaxLength", Common.GetAppSetting("LoginIdMaxLength"));
            txtPassword.Attributes.Add("MaxLength", Common.PasswordMaxLength().ToString());
        }
        #endregion

        #region InitCtrlAttributes
        private void InitCtrlAttributes()
        {
            txtLoginName.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtLoginName.ClientID + "');GoToNxtTxtBox(event,'" + txtPassword.ClientID + "')");
            txtPassword.Attributes.Add("onkeydown", "javascript:ClearErrMsg('" + divErrLogin.ClientID + "','" + txtPassword.ClientID + "');GoToNxtTxtBox(event,'" + btnLogin.ClientID + "')");
            btnLogin.Attributes.Add("onclick", "return LoginValidation()");
        }
        #endregion

        #region btnLogin_Click
        // Step SP1: a name that is no user, a wrong password and a paused sign-in get one text and are recorded
        // (spr_RecordSignInFailure: 5 in a row pause sign-in for 15 minutes). The password is checked against a hash
        // in every case, so the time taken does not tell whether the name exists. The pause is checked before the
        // account status, so a paused account never shows "inactive". A correct sign-in does not fill this session:
        // see StartSignIn.
        protected void btnLogin_Click(object sender, ImageClickEventArgs e)
        {
            string errMsg = string.Empty;

            string sLoginName = txtLoginName.Text.Trim();
            string sPasswordInput = txtPassword.Text.Trim();
            string clientAddress = Utilities.GetClientAddress();
            string Server_Url = Request.Url.AbsoluteUri.ToString();

            try
            {
                DataTable dtUser = UserMgr.GetUserByLoginName(sLoginName, string.Empty, clientAddress, Server_Url);

                if (dtUser.Rows.Count <= 0)
                {
                    Common.VerifyPassword(sPasswordInput, DummyHash.Value);
                    UserMgr.RecordSignInFailure(0, clientAddress);
                    errMsg = SignInFailedMessage;
                }
                else
                {
                    DataRow row = dtUser.Rows[0];
                    if (!dtUser.Columns.Contains("IsLocked"))
                        throw new InvalidOperationException("spr_GetUserByLoginName returned no IsLocked. Run Database/BMMS-Fix-SignIn-Step63.sql.");

                    int userId = Convert.ToInt32(row["UserId"]);
                    bool passwordOk = Common.VerifyPassword(sPasswordInput, Convert.ToString(row["Password"]));
                    bool paused = Convert.ToString(row["IsLocked"]) == "1";

                    if (paused || !passwordOk)
                    {
                        UserMgr.RecordSignInFailure(userId, clientAddress);
                        errMsg = SignInFailedMessage;
                    }
                    else if (Convert.ToString(row["AccountStatus"]) != "1")
                    {
                        // Checked after the password, so the message does not tell a stranger the login exists
                        errMsg = InactiveMessage;
                    }
                    else
                    {
                        // Step RA1d: what PageAccessModule compares on every request (spr_GetUserAccessState), read before
                        // anything is recorded. A database error is "Database not connected" (the catch below).
                        UserAccessState access = UserMgr.GetUserAccessState(userId);
                        if (access == null || !access.IsActive)
                        {
                            errMsg = InactiveMessage;
                        }
                        else if (!UserMgr.RecordLogin(userId, clientAddress, Server_Url))
                        {
                            // Step SP1: paused meanwhile by another sign-in of the same user (read again under a lock);
                            // the procedure has recorded the try
                            errMsg = SignInFailedMessage;
                        }
                        else
                        {

                            // Step SP1: signing in with the default password always asks for a new one (marked in the
                            // database, so every later request asks too)
                            bool mustChange = access.MustChangePassword;
                            if (string.Equals(sPasswordInput, Common.DefaultPassword, StringComparison.Ordinal))
                            {
                                if (!mustChange)
                                    UserMgr.SetMustChangePassword(userId);
                                mustChange = true;
                            }

                            StartSignIn(row, access, mustChange);
                            return;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                errMsg = DatabaseErrorMessage;
                Utilities.WriteErrorLog(className, "btnLogin_Click", ex.ToString());
            }

            txtLoginName.Text = string.Empty;
            txtPassword.Text = string.Empty;
            ScriptManager.GetCurrent(this).SetFocus(txtLoginName.ClientID);
            MsgDisplay(errMsg, errMsg == DatabaseErrorMessage ? MessageKind.Error : MessageKind.Warning);
        }
        #endregion

        #region StartSignIn / CompleteSignIn (step SP1: a new session id at sign-in)
        // Step SP1 (session fixation): the session of the sign-in page is never the signed-in session. A correct sign-in
        // keeps what the session will hold in a one-time entry of the server cache under a random key (32 bytes), valid
        // 60 seconds; puts the key in its own cookie (HttpOnly, SameSite=Lax, Secure on https); ends the current session
        // and expires its cookie; and sends the browser back to this page. That request arrives without a session id,
        // so ASP.NET gives the session a new one; CompleteSignIn takes the entry (removed on use: it works once), fills
        // the session and goes on to the page the sign-in leads to: the Dashboard, or ChangePasswordFirst for a user who
        // must choose a new password. The entry holds only what the session gets; never the password.
        // Note: the entry lives in this web server's memory (as the sessions do: InProc); a web farm would need a shared
        // store for both (Known items).
        private const string SignInCookieName = "BMMS_SignIn";
        private const string SignInCachePrefix = "BMMS.SignIn.";
        private const int SignInSeconds = 60;

        private static readonly Lazy<string> DummyHash = new Lazy<string>(() => Common.HashPassword(Guid.NewGuid().ToString("N")));

        [Serializable]
        private sealed class SignInEntry
        {
            public Dictionary<string, string> Values = new Dictionary<string, string>();
            public string Target;
            public int Tries;
        }

        private void StartSignIn(DataRow row, UserAccessState access, bool mustChange)
        {
            SignInEntry entry = new SignInEntry();
            entry.Values["UserId"] = Convert.ToString(row["UserId"]);
            // UserName is the person's name (shown); LoginName is the login ID (header tooltip, logs; step UN2)
            entry.Values["UserName"] = Convert.ToString(row["UserName"]);
            entry.Values["LoginName"] = Convert.ToString(row["LoginName"]);
            entry.Values[BMMS.Security.PageAccessModule.SessionStampKey] = access.SignInStamp;

            if (mustChange)
            {
                // Step SP1: no role and no department set until the user signs in with the new password
                entry.Values[BMMS.Security.PageAccessModule.SessionPendingKey] = "1";
                entry.Target = "~/ChangePasswordFirst.aspx";
            }
            else
            {
                entry.Values["DesignName"] = Convert.ToString(row["DesignationName"]);
                // Step RA1d: the role and the department set from the same read the module compares with
                entry.Values["RoleCode"] = access.RoleCode;
                entry.Values["RoleName"] = access.RoleName;
                entry.Values[BMMS.Security.PageAccessModule.SessionDepartmentSetKey] = access.DepartmentSet;
                entry.Values["NoRecord"] = Common.GetAppSetting("NoRecord");
                // The protected system account (BMMS-Fix-SystemAccount-Stage3.sql): "1" or "0"
                entry.Values["IsSystem"] = row.Table.Columns.Contains("IsSystem") && Convert.ToBoolean(row["IsSystem"]) ? "1" : "0";
                entry.Target = "~/DashBoard/Dashboard.aspx";
            }

            // A different user signed in before in this browser: close that user's open login row now (the session
            // is cleared below, so Session_End no longer knows the user)
            int previousUserId = Common.SessionUserId();
            if (previousUserId > 0 && previousUserId != access.UserId)
            {
                try
                {
                    Utilities.AddEditAuditTrialLogin(previousUserId);
                }
                catch (Exception ex)
                {
                    Utilities.WriteErrorLog(className, "StartSignIn", "Closing the earlier login row: " + ex);
                }
            }

            HandOver(entry);
        }

        // Keeps the entry under a new key, ends the current session, and sends the browser back to this page
        private void HandOver(SignInEntry entry)
        {
            string key = NewSignInKey();
            Cache.Insert(SignInCachePrefix + key, entry, null, DateTime.UtcNow.AddSeconds(SignInSeconds),
                         Cache.NoSlidingExpiration, CacheItemPriority.NotRemovable, null);

            Session.Clear();
            Session.Abandon();
            BMMS.Security.PageAccessModule.ExpireSessionCookie(Context);
            Response.Cookies.Add(SignInCookie(key, false));
            Response.Redirect("~/Default.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        // True when this request carried a sign-in key (the request is then answered here)
        private bool CompleteSignIn()
        {
            HttpCookie cookie = Request.Cookies[SignInCookieName];
            if (cookie == null || string.IsNullOrEmpty(cookie.Value))
                return false;

            // Used once: the key cookie is expired and the entry removed whatever happens next
            Response.Cookies.Add(SignInCookie(string.Empty, true));
            SignInEntry entry = cookie.Value.Length <= 64 ? Cache.Remove(SignInCachePrefix + cookie.Value) as SignInEntry : null;

            if (entry == null)
            {
                InitCtrlAttributes();
                ScriptManager.GetCurrent(this).SetFocus(txtLoginName.ClientID);
                MsgDisplay(SignInExpiredMessage);
                return true;
            }

            // The session id must be one this server made in this request: the browser sent no session cookie. A cookie
            // that came anyway (one the expiry did not remove) is refused: once more with a new key, then not at all.
            if (RequestHasSessionCookie())
            {
                if (entry.Tries >= 1)
                {
                    Utilities.WriteErrorLog(className, "CompleteSignIn", "The browser kept sending a session cookie after it was expired; sign-in refused.");
                    InitCtrlAttributes();
                    MsgDisplay(SignInExpiredMessage);
                    return true;
                }
                entry.Tries++;
                HandOver(entry);
                return true;
            }

            foreach (KeyValuePair<string, string> value in entry.Values)
                Session[value.Key] = value.Value;

            Response.Redirect(entry.Target, false);
            Context.ApplicationInstance.CompleteRequest();
            return true;
        }

        // The Cookie header as the browser sent it (Request.Cookies also lists the cookies this response sets)
        private bool RequestHasSessionCookie()
        {
            string header = Request.Headers["Cookie"];
            if (string.IsNullOrEmpty(header))
                return false;

            string name = BMMS.Security.PageAccessModule.SessionCookieName();
            foreach (string part in header.Split(';'))
            {
                string p = part.Trim();
                if (p.StartsWith(name + "=", StringComparison.OrdinalIgnoreCase) && p.Length > name.Length + 1)
                    return true;
            }
            return false;
        }

        private HttpCookie SignInCookie(string value, bool expire)
        {
            HttpCookie cookie = new HttpCookie(SignInCookieName, value);
            cookie.HttpOnly = true;
            cookie.Secure = Request.IsSecureConnection;
            cookie.SameSite = SameSiteMode.Lax;
            // "/" as the session cookie: a path is matched with its capitals, and the address may differ in capitals
            cookie.Path = "/";
            if (expire)
                cookie.Expires = new DateTime(2000, 1, 1, 0, 0, 0, DateTimeKind.Utc);
            return cookie;
        }

        private static string NewSignInKey()
        {
            byte[] bytes = new byte[32];
            using (RNGCryptoServiceProvider rng = new RNGCryptoServiceProvider())
                rng.GetBytes(bytes);
            return Convert.ToBase64String(bytes).TrimEnd('=').Replace('+', '-').Replace('/', '_');
        }
        #endregion

        #region MsgDisplay
        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(kind));
            spanErrLogin.InnerHtml = errMsg;
        }
        #endregion

        #region ScriptManager1_AsyncPostBackError
        // An unhandled error in an UpdatePanel postback: written to the error log, and the browser gets a fixed
        // text instead of the exception (JScript/AsyncPostBackError.js shows the message bar; step E1)
        protected void ScriptManager1_AsyncPostBackError(object sender, AsyncPostBackErrorEventArgs e)
        {
            ScriptManager1.AsyncPostBackErrorMessage = Utilities.AsyncPostBackErrorMessage;
            Utilities.LogAsyncPostBackError(Page, e.Exception, ScriptManager1.AsyncPostBackSourceElementID);
        }
        #endregion


    }
}

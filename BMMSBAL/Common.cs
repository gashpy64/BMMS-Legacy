using System;
using System.Collections.Generic;
using System.Text;
using System.Security.Cryptography;
using System.Web.UI.WebControls;
using System.Data;
using System.Web;
using System.Xml;
using BMMSDAL;
using System.Data.SqlClient;

namespace BMMSBAL
{
    // The look of a page message (step B3): Warning (the default) for refusals, "please select" and checks,
    // Success when the action was done, Error when it failed on the server. Shown with the icons and tints
    // of the palette (CSS classes divError, msg-success, msg-error in bmms-workbench.css).
    public enum MessageKind
    {
        Warning,
        Success,
        Error
    }

    public class Common
    {
        #region MessageCss
        // The class attribute of a page's message box (divErrLogin) for a message of this kind (step B3)
        public static string MessageCss(MessageKind Kind)
        {
            switch (Kind)
            {
                case MessageKind.Success:
                    return "divError msg-success";
                case MessageKind.Error:
                    return "divError msg-error";
                default:
                    return "divError";
            }
        }
        #endregion

        private static string lscryptoKey = "";
        private static byte[] lbtVector = { 240, 3, 45, 29, 0, 76, 173, 59 };

        #region DecryptVal
        // Step SP2: read only, for an SMTP password saved before DPAPI (Common.UnprotectSecret). Kept through
        // v1.1.0 (Known item): remove it, the key and the vector when no database has an old-format password.
        // The routine that wrote that format (EncryptVal) was removed in step SP2.
        public static string DecryptVal(string sEncryptVal)
        {
            byte[] buffer;
            TripleDESCryptoServiceProvider loCryptoClass = new TripleDESCryptoServiceProvider();
            MD5CryptoServiceProvider loCryptoProvider = new MD5CryptoServiceProvider();
            try
            {
                buffer = Convert.FromBase64String(sEncryptVal);
                loCryptoClass.Key = loCryptoProvider.ComputeHash(ASCIIEncoding.ASCII.GetBytes(lscryptoKey));
                loCryptoClass.IV = lbtVector;
                return Encoding.ASCII.GetString(loCryptoClass.CreateDecryptor().TransformFinalBlock(buffer, 0, buffer.Length));
            }
            catch (Exception)
            {
                throw;
            }
            finally
            {
                loCryptoClass.Clear();
                loCryptoProvider.Clear();
                loCryptoClass = null;
                loCryptoProvider = null;
            }
        }
        #endregion


        #region ProductFooter
        // The product footer of every master page and the login page (step F1): "BMMS <version>, <product>.
        // <copyright>", all three read from the web application's assembly (BMMS/Properties/AssemblyInfo.cs):
        // AssemblyInformationalVersion (when missing: AssemblyVersion, three parts, 1.1.0.0 -> 1.1.0),
        // AssemblyProduct and AssemblyCopyright (when missing: the text the footer had before step F1)
        public static string ProductFooter(System.Reflection.Assembly WebAssembly)
        {
            string version = null;
            System.Reflection.AssemblyInformationalVersionAttribute informational =
                (System.Reflection.AssemblyInformationalVersionAttribute)Attribute.GetCustomAttribute(
                    WebAssembly, typeof(System.Reflection.AssemblyInformationalVersionAttribute));
            if (informational != null && !string.IsNullOrEmpty(informational.InformationalVersion))
                version = informational.InformationalVersion;
            else
            {
                Version assemblyVersion = WebAssembly.GetName().Version;
                version = assemblyVersion.Major + "." + assemblyVersion.Minor + "." + assemblyVersion.Build;
            }

            System.Reflection.AssemblyProductAttribute product =
                (System.Reflection.AssemblyProductAttribute)Attribute.GetCustomAttribute(
                    WebAssembly, typeof(System.Reflection.AssemblyProductAttribute));
            string productName = product != null && !string.IsNullOrEmpty(product.Product)
                ? product.Product : "Board Minutes and Meeting Software";

            System.Reflection.AssemblyCopyrightAttribute copyright =
                (System.Reflection.AssemblyCopyrightAttribute)Attribute.GetCustomAttribute(
                    WebAssembly, typeof(System.Reflection.AssemblyCopyrightAttribute));
            string copyrightText = copyright != null && !string.IsNullOrEmpty(copyright.Copyright)
                ? copyright.Copyright : "Copyright © 2026 Gashpy Software. All Rights Reserved.";

            return "BMMS " + version + ", " + productName + ". " + copyrightText;
        }
        #endregion


        #region FooterDatabaseName
        // Step F1: the name of the database the application is connected to, for the footer line "Database: <name>"
        // of the master pages. Only for a logged-in Admin or Controller (by RoleCode); null for every other role,
        // for a visitor who is not logged in, and when the name cannot be read. Never the server name.
        // The name comes from the open connection (ConnectDB.GetConnectedDatabaseName, SqlConnection.Database),
        // not from the connection string text, and is kept for the application's lifetime: a change to
        // connectionStrings.config restarts the application and so reads it again. Returned HTML-encoded.
        // A connection that cannot be opened: written to the error log, null (the footer shows the version line
        // only, the page goes on), and the next try waits 60 seconds so a database that is down does not add a
        // connect timeout to every page. Never throws.
        private const string FooterDatabaseRoleAdmin = "admin";
        private const string FooterDatabaseRoleController = "controller";
        private static readonly object FooterDatabaseLock = new object();
        private static volatile string footerDatabaseName;              // HTML-encoded; null until read
        private static DateTime footerDatabaseRetryAfterUtc = DateTime.MinValue;

        public static string FooterDatabaseName(string RoleCode)
        {
            if (!string.Equals(RoleCode, FooterDatabaseRoleAdmin, StringComparison.Ordinal)
                && !string.Equals(RoleCode, FooterDatabaseRoleController, StringComparison.Ordinal))
                return null;

            if (!IsLoggedIn())
                return null;

            string name = footerDatabaseName;
            if (name != null)
                return name;

            lock (FooterDatabaseLock)
            {
                if (footerDatabaseName != null)
                    return footerDatabaseName;

                if (DateTime.UtcNow < footerDatabaseRetryAfterUtc)
                    return null;

                try
                {
                    string raw = ConnectDB.GetConnectedDatabaseName();
                    if (string.IsNullOrEmpty(raw))
                    {
                        footerDatabaseRetryAfterUtc = DateTime.UtcNow.AddSeconds(60);
                        return null;
                    }

                    footerDatabaseName = HttpUtility.HtmlEncode(raw);
                    return footerDatabaseName;
                }
                catch (Exception ex)
                {
                    footerDatabaseRetryAfterUtc = DateTime.UtcNow.AddSeconds(60);
                    Utilities.WriteErrorLog("Common", "FooterDatabaseName", ex.ToString());
                    return null;
                }
            }
        }
        #endregion


        #region GetAppSetting
        public static string GetAppSetting(string KeyName)
        {
            string strOutput = string.Empty;
            string XMLFileName = HttpContext.Current.Server.MapPath("~/XML") + @"\AppSettings.xml";

            XmlDocument xmlDocument = new XmlDocument();

            xmlDocument.Load(XMLFileName);

            XmlNode xmlNode = xmlDocument.SelectSingleNode("appSettings");

            foreach (XmlNode childNode in xmlNode)
            {
                if (childNode.Attributes["key"].Value == KeyName)
                {
                    strOutput = childNode.Attributes["value"].Value;

                    break;
                }
            }

            return strOutput;

            //return System.Configuration.ConfigurationManager.AppSettings.Get(KeyName);
        }
        #endregion

        #region GetReportSettings
        public static string GetReportSettings(string KeyName)
        {
            string strOutput = string.Empty;
            string XMLFileName = HttpContext.Current.Server.MapPath("~/XML") + @"\ReportSettings.xml";

            XmlDocument xmlDocument = new XmlDocument();

            xmlDocument.Load(XMLFileName);

            XmlNode xmlNode = xmlDocument.SelectSingleNode("repoSettings");

            foreach (XmlNode childNode in xmlNode)
            {
                if (childNode.Attributes["key"].Value == KeyName)
                {
                    strOutput = childNode.Attributes["value"].Value;

                    break;
                }
            }

            return strOutput;
        }
        #endregion

        #region InitSetup
        public static void InitSetup(string className)
        {
            if (!IsLoggedIn())
            {
                HttpContext.Current.Response.Redirect("~/", true);
            }
            else
            {
                string XMLFileName = HttpContext.Current.Server.MapPath("~/XML") + @"\PageSettings.xml";

                XmlDocument xmlDocument = new XmlDocument();

                xmlDocument.Load(XMLFileName);

                XmlNode xmlNode = xmlDocument.SelectSingleNode("pageSettings");

                foreach (XmlNode childNode in xmlNode)
                {
                    if (childNode.Attributes["Name"].Value == className)
                    {
                        XmlNode childNoteInner = null;

                        childNoteInner = childNode.SelectSingleNode("pageTitle");
                        // Step UI3c: " - " between the product name and the page title (it was "...SoftwareFollowup")
                        HttpContext.Current.Session["PageTitle"] = Common.GetAppSetting("PageTitle") + " - " + childNoteInner.InnerText;

                        childNoteInner = childNode.SelectSingleNode("pageURL");
                        HttpContext.Current.Session["PageURL"] = childNoteInner.InnerText;

                        break;
                    }
                }


                //HttpContext.Current.Session["PageURL"] =

            }
        }
        #endregion





        #region GetFinStartDate
        public static string GetFinStartDate()
        {
            if (int.Parse(DateTime.Now.ToString("MM")) <= 3)
                return "01-Apr-" + DateTime.Now.AddYears(-1).ToString("yyyy");
            else
                return "01-Apr-" + DateTime.Now.ToString("yyyy");
        }
        #endregion




        #region LoadDropdownlist
        public static void LoadDropdownlist(DropDownList ddl, DataTable dt, string _DataTextField, string _DataValueField, bool SetDefaultValue)
        {
            ddl.Items.Clear();
            ddl.DataSource = dt;
            ddl.DataTextField = _DataTextField;
            ddl.DataValueField = _DataValueField;
            ddl.DataBind();

            if (SetDefaultValue == true)
            {
                ListItem lst = new ListItem("- Select -", "0");
                ddl.Items.Insert(0, lst);
            }
        }
        #endregion

        #region LoadDDLwithAll
        public static void LoadDDLwithAll(DropDownList ddl, DataTable dt, string _DataTextField, string _DataValueField, bool SetDefaultValue)
        {
            ddl.Items.Clear();
            ddl.DataSource = dt;
            ddl.DataTextField = _DataTextField;
            ddl.DataValueField = _DataValueField;
            ddl.DataBind();

            if (SetDefaultValue == true)
            {
                ListItem lst = new ListItem("- All -", "All");
                ddl.Items.Insert(0, lst);
            }
        }
        #endregion

        #region LoadDDLwithAllNew
        public static void LoadDDLwithAllNew(DropDownList ddl, DataTable dt, string _DataTextField, string _DataValueField, bool SetDefaultValue)
        {
            ddl.Items.Clear();
            ddl.DataSource = dt;
            ddl.DataTextField = _DataTextField;
            ddl.DataValueField = _DataValueField;
            ddl.DataBind();

            if (SetDefaultValue == true)
            {
                ListItem lst = new ListItem("- All -", "-1");
                ddl.Items.Insert(0, lst);
            }
        }
        #endregion

        #region LoadMemberDetails
        public static string LoadMemberDetails(int MemberId)
        {
            DataTable dtMember = new DataTable();
            dtMember = MemberMgr.GetMemberDTbyMemberId(MemberId);

            string MemberDetails = string.Empty;

            if (dtMember.Rows.Count > 0)
            {
                MemberDetails += "<u><b>Member Details :</b></u>";
                MemberDetails += "<br /><b>Member Code  : </b>" + HttpUtility.HtmlEncode(dtMember.Rows[0]["MemberCode"].ToString());
                MemberDetails += "<br /><b>Member Name  : </b>" + HttpUtility.HtmlEncode(dtMember.Rows[0]["MemberName"].ToString());
                MemberDetails += "<br /><b>Designation  : </b>" + HttpUtility.HtmlEncode(dtMember.Rows[0]["DesignationName"].ToString());
                MemberDetails += "<br /><b>Date of Join : </b>" + HttpUtility.HtmlEncode(dtMember.Rows[0]["DOJ"].ToString());
                MemberDetails += "<br /><b>EmailId : </b>" + HttpUtility.HtmlEncode(dtMember.Rows[0]["EmailId"].ToString());
            }
            return MemberDetails;
        }
        #endregion

        #region SaveSendMail
        // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): the mail log row is written as the acting user (the session user
        // of the page that sent the mail). The mail has already gone, so a refusal (Reason 8 or 38: no row written) is
        // not shown on the page: one error-log line with the procedure, the Reason and the user id only (no address,
        // no subject). No signed-in user (ActingUserId 0): no call, and the same one error-log line with user id 0.
        public static void SaveSendMail(string Mail_To, string Mail_Subject, string Mail_Body_Text, string Mail_Attachment_Path, int ActingUserId)
        {
            if (ActingUserId <= 0)
            {
                Utilities.WriteErrorLog("Common", "SaveSendMail",
                    "spr_SaveSendMail not called: no signed-in user, user id 0. The mail was sent; no log row was written.");
                return;
            }

            SqlParameter[] parameter = new SqlParameter[5];
            parameter[0] = new SqlParameter("@Mail_To", Mail_To);
            parameter[1] = new SqlParameter("@Mail_Subject", Mail_Subject);
            parameter[2] = new SqlParameter("@Mail_Body_Text", Mail_Body_Text);
            if (Mail_Attachment_Path != null)
                parameter[3] = new SqlParameter("@Mail_Attachment_Path", Mail_Attachment_Path);
            else
                parameter[3] = new SqlParameter("@Mail_Attachment_Path", "-");
            parameter[4] = new SqlParameter("@ActingUserId", ActingUserId);

            // Step PS1 (ux-reviewer Medium, owner 2026-12-11): a database error or a missing step 69 is written to the
            // error log and not passed on, so the caller still reports the mail (already sent) as sent
            MeetingChangeResult result;
            try
            {
                result = MeetingChangeResult.FromTable(CommonDB.GetDataTable("spr_SaveSendMail", parameter),
                    "spr_SaveSendMail", "BMMS-Fix-ProcedureSweep-Step69.sql");
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.WriteErrorLog("Common", "SaveSendMail",
                    "spr_SaveSendMail failed: user id " + ActingUserId + ", " + ex.GetType().FullName + ": " + ex.Message
                    + " The mail was sent; no log row was written.");
                return;
            }
            if (result.Result != 1)
                Utilities.WriteErrorLog("Common", "SaveSendMail",
                    "spr_SaveSendMail refused: Reason " + result.Reason + ", user id " + ActingUserId + ". The mail was sent; no log row was written.");
        }
        #endregion

        #region GetCommitteeMemberMailId
        public static string GetCommitteeMemberMailId(int CommitteeId, int MeetingId)
        {
            DataTable dtCommitteeMember = new DataTable();
            dtCommitteeMember = CommitteeMemberMgr.GetCommitteeMemberByCommitteeId(CommitteeId, MeetingId);

            string MailId = string.Empty;

            for (int i = 0; i < dtCommitteeMember.Rows.Count; i++)
            {
                if (dtCommitteeMember.Rows[i]["CessationDate"].ToString().Trim() == string.Empty)
                {
                    if (i == dtCommitteeMember.Rows.Count - 1)
                        MailId += dtCommitteeMember.Rows[i]["EmailId"].ToString();
                    else
                        MailId += dtCommitteeMember.Rows[i]["EmailId"].ToString() + ", ";
                }
                else
                {
                    try
                    {
                        DateTime CessationDate = Convert.ToDateTime(dtCommitteeMember.Rows[i]["CessationDate"].ToString());
                        if (CessationDate >= System.DateTime.Now)
                        {
                            if (i == dtCommitteeMember.Rows.Count - 1)
                                MailId += dtCommitteeMember.Rows[i]["EmailId"].ToString();
                            else
                                MailId += dtCommitteeMember.Rows[i]["EmailId"].ToString() + ", ";
                        }
                    }
                    catch (Exception ex)
                    {

                    }
                }

            }

            return MailId;

        }
        #endregion

        #region LoadUserDetails
        public static string LoadUserDetails(DataTable dtUser)
        {
            string UserDetails = string.Empty;

            if (dtUser.Rows.Count > 0)
            {
                UserDetails += "<u><b>User Details :</b></u>";
                UserDetails += "<br /><b>User Name     : </b>" + HttpUtility.HtmlEncode(dtUser.Rows[0]["UserName"].ToString());
                UserDetails += "<br /><b>Department    : </b>" + HttpUtility.HtmlEncode(dtUser.Rows[0]["DepartmentName"].ToString());
                UserDetails += "<br /><b>Designation   : </b>" + HttpUtility.HtmlEncode(dtUser.Rows[0]["DesignationName"].ToString());
                UserDetails += "<br /><b>Date of Birth : </b>" + HttpUtility.HtmlEncode(dtUser.Rows[0]["DOB"].ToString());
                UserDetails += "<br /><b>Email Id      : </b>" + HttpUtility.HtmlEncode(dtUser.Rows[0]["EmailId"].ToString());
            }
            return UserDetails;
        }
        #endregion

        #region UserDisplayName
        // Step UN3: the one format for a specific account, where it is chosen from a list or recorded for audit:
        // "Name (login)", for example "MohanKumar (mgruser)"; a name equal to the login is shown in full
        // ("admin (admin)"). A blank name gives the login alone, a blank login the name alone. " (inactive)" is
        // added for an inactive account. Plain text: the page encodes it (a Label with HttpUtility.HtmlEncode;
        // a DropDownList encodes its item texts itself, so they are not encoded again).
        public static string UserDisplayName(string UserName, string LoginName, bool IsActive)
        {
            string name = (UserName ?? string.Empty).Trim();
            string login = (LoginName ?? string.Empty).Trim();

            string text;
            if (name.Length == 0)
                text = login;
            else if (login.Length == 0)
                text = name;
            else
                text = name + " (" + login + ")";

            return IsActive ? text : text + " (inactive)";
        }
        #endregion

        #region UserCaptionName
        // Step UN4: a person in a caption or a grid: the name alone, for example "MohanKumar"; the login only when
        // the name is blank. " (inactive)" is added for an inactive account. "Name (login)" (UserDisplayName) stays
        // for the pickers and the Audit Trail. Plain text: the page encodes it (HttpUtility.HtmlEncode).
        public static string UserCaptionName(string UserName, string LoginName, bool IsActive)
        {
            string name = (UserName ?? string.Empty).Trim();
            if (name.Length == 0)
                name = (LoginName ?? string.Empty).Trim();

            return IsActive ? name : name + " (inactive)";
        }
        #endregion

        #region IsLoggedIn
        // Step UN2: a user is logged in when the session holds a UserId (set at login, Default.aspx). Until step UN2
        // the pages tested Session["UserName"], the person's name, which is display text and not an identity.
        public static bool IsLoggedIn()
        {
            HttpContext context = HttpContext.Current;
            if (context == null || context.Session == null)
                return false;

            int userId;
            return int.TryParse(Convert.ToString(context.Session["UserId"]), out userId) && userId > 0;
        }
        #endregion

        #region IsServerBusy
        // Steps UN6b and UN6c1: a load failed because the server did not answer in time or had no memory: a
        // SqlException -2 (command or connection timeout), 8645 (a wait for query memory that timed out) or 701 (not
        // enough system memory on the database server); no free connection in the pool in time
        // (InvalidOperationException "Timeout expired ..."); or no memory on the web server (OutOfMemoryException).
        // The Dashboard then says the server is busy instead of "could not be loaded".
        public static bool IsServerBusy(Exception ex)
        {
            SqlException sqlEx = ex as SqlException;
            if (sqlEx != null)
            {
                foreach (SqlError error in sqlEx.Errors)
                {
                    if (error.Number == -2 || error.Number == 8645 || error.Number == 701)
                        return true;
                }
                return false;
            }
            if (ex is OutOfMemoryException)
                return true;
            return ex is InvalidOperationException && ex.Message.StartsWith("Timeout expired", StringComparison.Ordinal);
        }
        #endregion

        #region IsSystemAccountSession / IsSystemAccountRow
        // The protected system account (BMMS-Fix-SystemAccount-Stage3.sql): Session["IsSystem"] is set at login
        public static bool IsSystemAccountSession()
        {
            object flag = HttpContext.Current == null || HttpContext.Current.Session == null ? null : HttpContext.Current.Session["IsSystem"];
            return flag != null && flag.ToString() == "1";
        }

        // A row of View_Users (or a list built on it); false when the column is not there
        public static bool IsSystemAccountRow(DataRow row)
        {
            return row.Table.Columns.Contains("IsSystem") && row["IsSystem"] != DBNull.Value && Convert.ToBoolean(row["IsSystem"]);
        }
        #endregion

        #region CreateRandomPassword
        public static string CreateRandomPassword(int PasswordLength)
        {
            string _allowedChars = "abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNOPQRSTUVWXYZ0123456789";
            Random randNum = new Random();
            char[] chars = new char[PasswordLength];
            int allowedCharCount = _allowedChars.Length;

            for (int i = 0; i < PasswordLength; i++)
            {
                chars[i] = _allowedChars[(int)((_allowedChars.Length) * randNum.NextDouble())];
            }

            return new string(chars);
        }
        #endregion

        #region HashPassword / VerifyPassword
        // PBKDF2 (RFC 2898), 100,000 iterations, 16-byte random salt per password.
        // Stored format: "100000.<base64 salt>.<base64 hash>" — self-describing,
        // so the iteration count can be raised later without breaking old hashes.
        private const int HashIterations = 100000;
        private const int HashSaltSize = 16;
        private const int HashKeySize = 32;

        // The default password: given by Reset Password and seeded by Reset Database
        // (BMMS-Fix-ResetDatabase-Step29.sql holds its hashes). Signing in with it opens
        // ChangePasswordFirst.
        public const string DefaultPassword = "gashpy@123";

        public static string HashPassword(string plainPassword)
        {
            using (var rng = new RNGCryptoServiceProvider())
            {
                byte[] salt = new byte[HashSaltSize];
                rng.GetBytes(salt);
                using (var pbkdf2 = new Rfc2898DeriveBytes(plainPassword, salt, HashIterations))
                {
                    return HashIterations + "." + Convert.ToBase64String(salt) + "." +
                           Convert.ToBase64String(pbkdf2.GetBytes(HashKeySize));
                }
            }
        }
        // Old format = a single base64 blob. New format = "iterations.salt.hash".
        public static bool IsLegacyFormat(string stored)
        {
            if (string.IsNullOrEmpty(stored)) return false;
            string[] parts = stored.Split('.');
            int n;
            return !(parts.Length == 3 && int.TryParse(parts[0], out n));
        }
        public static bool VerifyPassword(string plainPassword, string stored)
        {
            if (string.IsNullOrEmpty(stored)) return false;

            if (IsLegacyFormat(stored)) return false;
           
            string[] parts = stored.Split('.');
            int iterations;
            byte[] salt, expected;
            try
            {
                iterations = int.Parse(parts[0]);
                salt = Convert.FromBase64String(parts[1]);
                expected = Convert.FromBase64String(parts[2]);
            }
            catch (FormatException) { return false; }

            using (var pbkdf2 = new Rfc2898DeriveBytes(plainPassword, salt, iterations))
            {
                byte[] actual = pbkdf2.GetBytes(expected.Length);
                if (actual.Length != expected.Length) return false;
                int diff = 0;                       // constant-time compare
                for (int i = 0; i < actual.Length; i++) diff |= actual[i] ^ expected[i];
                return diff == 0;
            }
        }

        // Step SP1 (owner 2026-12-08): the old password on Change Password and ChangePasswordFirst is a sign-in try. A
        // wrong one is counted as a failed sign-in (spr_RecordSignInFailure: 5 in a row pause sign-in for 15 minutes),
        // and while the pause lasts the old password is refused even when it is right (the database records kind L, not
        // counted). The page shows its one plain "old password" text either way, so it never says the account is paused.
        // userRow: the user's row of spr_GetUserByUserId (UserId, LoginName, Password). The pause is judged by the
        // database's clock (spr_GetUserByLoginName, IsLocked), as at the sign-in.
        public static bool OldPasswordAccepted(DataRow userRow, string typedOldPassword)
        {
            int userId = Convert.ToInt32(userRow["UserId"]);
            bool passwordOk = VerifyPassword(typedOldPassword ?? string.Empty, Convert.ToString(userRow["Password"]));

            DataTable dtLogin = UserMgr.GetUserByLoginName(Convert.ToString(userRow["LoginName"]), string.Empty, string.Empty, string.Empty);
            if (dtLogin == null || !dtLogin.Columns.Contains("IsLocked"))
                throw new InvalidOperationException("spr_GetUserByLoginName returned no IsLocked. Run Database/BMMS-Fix-SignIn-Step63.sql.");
            bool paused = dtLogin.Rows.Count == 0 || Convert.ToString(dtLogin.Rows[0]["IsLocked"]) == "1";

            if (passwordOk && !paused)
                return true;

            UserMgr.RecordSignInFailure(userId, Utilities.GetClientAddress());
            return false;
        }

        // Constant-time comparison — a plain == or SequenceEqual leaks timing
        // information about how many leading bytes matched, which is the kind
        // of side channel password-verification code should avoid.
        private static bool FixedTimeEquals(byte[] a, byte[] b)
        {
            if (a.Length != b.Length) return false;
            int diff = 0;
            for (int i = 0; i < a.Length; i++)
                diff |= a[i] ^ b[i];
            return diff == 0;
        }


        #endregion

        #region CheckNewPassword (step SP1)
        // Step SP1: the one password rule of the server, used by Change Password, the change at first sign-in
        // (ChangePasswordFirst) and a new user's password on the User page. The page's own browser check
        // (ChkPasswordRules in JScript/Validation.js) and its rule list say the same; this check is the one that counts.
        // Existing passwords keep working: the rule applies at the next change.
        //   1. at least PasswordMinLength characters (AppSettings.xml; never fewer than 8, owner decision) and at most
        //      PasswordMaxLength (AppSettings.xml, 64)
        //   2. no space, full stop, comma, semicolon or control character (the password boxes refuse them too)
        //   3. a capital letter, a small letter, a number and one of the signs PasswordSigns
        //   4. the confirmation is the same
        //   5. not the default password; not the current password (when StoredHash is given)
        // Returns null when the password may be saved, otherwise the message for the page (plain text).
        public const int PasswordMinimumLength = 8;
        public const string PasswordSigns = "~`!@#$%^&*()_+{}[]:'><?/|";
        public const string PasswordSignsShown = "~ ` ! @ # $ % ^ & * ( ) _ + { } [ ] : ' > < ? / |";

        public static int PasswordMinLength()
        {
            int n;
            return int.TryParse(GetAppSetting("PasswordMinLength"), out n) && n > PasswordMinimumLength ? n : PasswordMinimumLength;
        }

        public static int PasswordMaxLength()
        {
            int n;
            int min = PasswordMinLength();
            return int.TryParse(GetAppSetting("PasswordMaxLength"), out n) && n >= min ? n : Math.Max(64, min);
        }

        public static string CheckNewPassword(string NewPassword, string ConfirmPassword, string StoredHash)
        {
            string password = NewPassword ?? string.Empty;
            int min = PasswordMinLength();
            int max = PasswordMaxLength();

            if (password.Length == 0)
                return "Enter a new password.";
            if (password.Length < min)
                return "The new password must have at least " + min + " characters.";
            if (password.Length > max)
                return "The new password can have at most " + max + " characters.";

            bool upper = false, lower = false, digit = false, sign = false;
            foreach (char c in password)
            {
                if (c == ' ' || c == '.' || c == ',' || c == ';' || char.IsControl(c) || char.IsWhiteSpace(c))
                    return "The new password cannot contain spaces, full stops, commas or semicolons.";
                if (c >= 'A' && c <= 'Z') upper = true;
                else if (c >= 'a' && c <= 'z') lower = true;
                else if (c >= '0' && c <= '9') digit = true;
                else if (PasswordSigns.IndexOf(c) >= 0) sign = true;
            }
            if (!(upper && lower && digit && sign))
                return "The new password must contain a capital letter, a small letter, a number and one of these signs: " + PasswordSignsShown;

            if (!string.Equals(password, ConfirmPassword ?? string.Empty, StringComparison.Ordinal))
                return "The new password and the confirmation are not the same. Type them again.";
            if (string.Equals(password, DefaultPassword, StringComparison.Ordinal))
                return "The new password cannot be the default password. Choose another one.";
            if (!string.IsNullOrEmpty(StoredHash) && VerifyPassword(password, StoredHash))
                return "The new password must be different from your current password.";

            return null;
        }
        #endregion

        #region BusinessToday (step SP3b2)
        // Step SP3b2: "today" of the meeting and agenda rules and the Notice: the business date of the database
        // (dbo.fn_BusinessToday: UTC plus App_Setting BusinessUtcOffsetMinutes, 330 = India), the same date the
        // procedures use, also on Azure where the web and database clocks are UTC. Read once per request.
        public static DateTime BusinessToday()
        {
            const string key = "BMMS.BusinessToday";
            HttpContext context = HttpContext.Current;

            if (context != null && context.Items[key] is DateTime)
                return (DateTime)context.Items[key];

            DateTime today = BMMSDAL.UtilitiesDB.GetBusinessToday();
            if (context != null)
                context.Items[key] = today;

            return today;
        }
        #endregion

        #region SessionUserId / TryParseId (step SP1)
        // Step SP1: the signed-in user's id from the session (Session["UserId"], set at sign-in), parsed as a whole
        // number; 0 when there is none or it is not a whole number above 0. Replaces Convert.ToInt16, which failed above
        // 32767. A procedure given 0 refuses (Reason 8, acting user missing).
        public static int SessionUserId()
        {
            HttpContext context = HttpContext.Current;
            if (context == null || context.Session == null)
                return 0;

            int userId;
            return int.TryParse(Convert.ToString(context.Session["UserId"]), out userId) && userId > 0 ? userId : 0;
        }

        // Step SP1: a posted id (a list value, a hidden field) parsed as a whole number from 0 up; false otherwise.
        // Step SX5 (C1): the refusal when a posted id (a hidden field) is not a whole number; the page saves nothing.
        public const string FormNotValidMessage = "The form was not valid. Reload the page and try again.";

        public static bool TryParseId(string Value, out int Id)
        {
            return int.TryParse(Value, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out Id);
        }
        #endregion

        #region TryReadDate / DateNotValidMessage (step SX4, R17)
        // Step SX4 (R17): a report date box read without an exception. The calendar writes dd-MMM-yyyy; any value the
        // earlier Convert.ToDateTime accepted (the server culture) is still accepted, so no valid choice is refused.
        // False for an empty or unreadable value; the page then shows DateNotValidMessage and reads nothing.
        public static bool TryReadDate(string Text, out DateTime Value)
        {
            string text = (Text ?? string.Empty).Trim();
            if (text == string.Empty)
            {
                Value = DateTime.MinValue;
                return false;
            }
            if (DateTime.TryParseExact(text, new[] { "dd-MMM-yyyy", "d-MMM-yyyy" }, System.Globalization.CultureInfo.InvariantCulture,
                                       System.Globalization.DateTimeStyles.None, out Value))
                return true;
            return DateTime.TryParse(text, out Value);
        }

        // Step SX4 (R17): "[field] is not a valid date, so [outcome]. Pick the date with the calendar button." Plain text
        // (the field names are fixed words of the pages); the caller shows it in the page's message block.
        public static string DateNotValidMessage(string FieldName, string Outcome)
        {
            return FieldName + " is not a valid date, so " + Outcome + ". Pick the date with the calendar button.";
        }
        #endregion

        #region ProtectSecret / UnprotectSecret
        // For secrets that must stay recoverable (e.g. the SMTP password).
        // Windows DPAPI, machine scope: no key in code or config. The stored value
        // can only be decrypted on this machine, so after restoring the database on
        // another server the SMTP password must be re-entered once.
        private static readonly byte[] SecretEntropy = Encoding.UTF8.GetBytes("BMMS.Secret.v1");
        private const string SecretPrefix = "dpapi:";

        public static string ProtectSecret(string plainText)
        {
            byte[] data = Encoding.UTF8.GetBytes(plainText);
            byte[] enc = ProtectedData.Protect(data, SecretEntropy, DataProtectionScope.LocalMachine);
            return SecretPrefix + Convert.ToBase64String(enc);
        }

        public static string UnprotectSecret(string stored)
        {
            if (string.IsNullOrEmpty(stored)) return stored;

            // TRANSITIONAL: a value saved before this change has no prefix. Remove
            // this line once the SMTP password has been re-saved.
            if (!stored.StartsWith(SecretPrefix)) return DecryptVal(stored);

            byte[] enc = Convert.FromBase64String(stored.Substring(SecretPrefix.Length));
            byte[] data = ProtectedData.Unprotect(enc, SecretEntropy, DataProtectionScope.LocalMachine);
            return Encoding.UTF8.GetString(data);
        }
        #endregion
    }

    // Step MD1: Delete on a master grid row, the Member Type way (step 21). The list procedure gives CanDelete and the
    // use counts (database step 68, BMMS-Fix-MastersInUse-Step68.sql); a row in use shows Delete greyed out with the
    // reason as its tooltip. Visual only: the delete procedure still checks and refuses with its own message.
    // Step SX10 (owner W-D1): the ending of an error message. The Admin is told to contact BMMS support; every other
    // reader, and a reader whose role cannot be read (no session, an error page), is told to tell the Admin. Reading
    // the role never throws (owner C3): any failure gives the "tell your Admin" ending. No text names the error log.
    public static class ErrorEnding
    {
        public const string TellAdmin = "If it happens again, tell your Admin.";
        public const string ContactSupport = "If it happens again, contact BMMS support.";

        // True only when the session can be read and names the Admin role
        public static bool ReaderIsAdmin()
        {
            try
            {
                HttpContext context = HttpContext.Current;
                if (context == null || context.Session == null)
                    return false;
                return string.Equals(Convert.ToString(context.Session["RoleCode"]), "admin", StringComparison.Ordinal);
            }
            catch
            {
                return false;
            }
        }

        // "If it happens again, ..." by the reader's role (a text after a save whose mail failed uses TellAdmin)
        public static string Ending()
        {
            return ReaderIsAdmin() ? ContactSupport : TellAdmin;
        }

        // "Try again. If it happens again, ..." by the reader's role
        public static string TryAgain()
        {
            return "Try again. " + Ending();
        }
    }

    // Step SX10 (G8): the success text of a Save names what was saved, as the Delete texts do (G6, W3):
    // "Department HRD was saved." for a new record, "Department HRD was updated." for an Update; "The department was
    // saved." when the name is empty. noun: the item with a capital first letter. The name is HTML-encoded (MsgDisplay
    // sets InnerHtml). The page decides the message colour from its own saved flag, never from this text.
    public static class SaveText
    {
        public static string Saved(string noun, string name, bool isNew)
        {
            string verb = isNew ? " was saved." : " was updated.";
            if (string.IsNullOrEmpty(name) || name.Trim().Length == 0)
                return "The " + noun.ToLowerInvariant() + verb;
            return noun + " " + HttpUtility.HtmlEncode(name.Trim()) + verb;
        }
    }

    public static class GridDelete
    {
        // True when the list has CanDelete and it is not 1. A list without the column (database step 68 not installed
        // or rolled back) gives false, so Delete shows on every row as before.
        public static bool InUse(DataRowView row)
        {
            return row != null
                && row.DataView.Table.Columns.Contains("CanDelete")
                && Convert.ToInt32(row["CanDelete"]) != 1;
        }

        // The count of one column as text ("0" when the column is missing or empty)
        public static string Count(DataRowView row, string column)
        {
            if (row == null || !row.DataView.Table.Columns.Contains(column) || row[column] == DBNull.Value)
                return "0";
            return Convert.ToInt32(row[column]).ToString();
        }

        // The in-use reason from the counts: only the counts above 0, each with "row" for 1 and "rows" otherwise,
        // for example "In use on 2 committee member rows and 1 meeting member row: it cannot be deleted".
        // Give pairs of column name and what it counts: "AgendaUseCount", "agenda item", "UserUseCount", "user", ...
        // With no count above 0 the text is "In use: it cannot be deleted".
        public static string Reason(DataRowView row, params string[] columnAndNoun)
        {
            List<string> parts = new List<string>();
            for (int i = 0; i + 1 < columnAndNoun.Length; i += 2)
            {
                int n = Convert.ToInt32(Count(row, columnAndNoun[i]));
                if (n > 0)
                    parts.Add(n + " " + columnAndNoun[i + 1] + (n == 1 ? " row" : " rows"));
            }
            if (parts.Count == 0)
                return "In use: it cannot be deleted";

            string list = parts[0];
            for (int i = 1; i < parts.Count; i++)
                list += (i == parts.Count - 1 ? " and " : ", ") + parts[i];
            return "In use on " + list + ": it cannot be deleted";
        }

        // Step SX1 (M9): the text after a Delete that failed with an error other than "in use" (the error itself is in
        // the error log, never on the screen). noun: what the page deletes, for example "decision type".
        // Step SX10 (W1): what was deleted first, the ending by the acting user's role (ErrorEnding).
        public static string FailedMessage(string noun)
        {
            return "Nothing was deleted. The " + noun + " could not be deleted because of an error. "
                 + ErrorEnding.TryAgain();
        }

        // Step SX10 (G6): the success text of a master Delete names the item, as Agenda Entry does (W3):
        // "Department HRD was deleted."; "The department was deleted." when the name cannot be read. noun: the
        // item with a capital first letter, for example "Decision type". The name is HTML-encoded (MsgDisplay sets
        // InnerHtml).
        public static string DeletedMessage(string noun, string name)
        {
            if (string.IsNullOrEmpty(name))
                return "The " + noun.ToLowerInvariant() + " was deleted.";
            return noun + " " + HttpUtility.HtmlEncode(name) + " was deleted.";
        }

        // Step SX10 (G6): the text of a label in the grid row of the pressed button (read before the list is bound
        // again). The labels hold HTML-encoded text (HttpUtility.HtmlEncode(Eval(...))), so it is decoded here and
        // encoded again by DeletedMessage. Empty on any failure.
        public static string RowLabelText(object commandSource, string labelId)
        {
            try
            {
                System.Web.UI.Control source = commandSource as System.Web.UI.Control;
                GridViewRow row = source == null ? null : source.NamingContainer as GridViewRow;
                Label label = row == null ? null : row.FindControl(labelId) as Label;
                return label == null ? string.Empty : HttpUtility.HtmlDecode(label.Text).Trim();
            }
            catch (Exception)
            {
                return string.Empty;
            }
        }

        // Delete greyed out (not clickable), the reason as its tooltip; the CSS is .wb-link-btn[disabled]
        public static void Disable(Button btnDelete, string reason)
        {
            if (btnDelete == null)
                return;
            btnDelete.Enabled = false;
            btnDelete.ToolTip = reason;
        }

        // Step SX2 (M11): the text of one column of the row, trimmed ("" when the column is missing or empty)
        public static string Text(DataRowView row, string column)
        {
            if (row == null || !row.DataView.Table.Columns.Contains(column) || row[column] == DBNull.Value)
                return string.Empty;
            return Convert.ToString(row[column]).Trim();
        }

        // Step SX2 (M11): "Delete the [noun] [name]? This cannot be undone."; without a name the text of step UI3c,
        // "Delete this [noun]? This cannot be undone."
        public static string DeleteText(string noun, string name)
        {
            return string.IsNullOrEmpty(name)
                ? "Delete this " + noun + "? This cannot be undone."
                : "Delete the " + noun + " " + name + "? This cannot be undone.";
        }

        // Step SX2 (M11): "Name (login)" of a User Master row; the login alone when the name is empty
        public static string UserRowName(DataRowView row)
        {
            string name = Text(row, "UserName"), login = Text(row, "LoginName");
            if (name.Length == 0) return login;
            return login.Length == 0 ? name : name + " (" + login + ")";
        }

        // Step SX2 (M11): "Delete meeting [Meeting No] of [Committee]? This cannot be undone."
        public static string MeetingDeleteText(DataRowView row)
        {
            string no = Text(row, "MeetingNo"), committee = Text(row, "CommitteeName");
            if (no.Length == 0) return DeleteText("meeting", null);
            return "Delete meeting " + no + (committee.Length > 0 ? " of " + committee : string.Empty) + "? This cannot be undone.";
        }

        // Step SX2 (M11): "Remove [member] from the committee [Committee]?" (Committee Member Tag / UnTag)
        public static string CommitteeMemberRemoveText(DataRowView row)
        {
            string member = Text(row, "MemberName"), committee = Text(row, "CommitteeName");
            if (member.Length == 0) return "Remove this member from the committee?";
            return "Remove " + member + " from the committee" + (committee.Length > 0 ? " " + committee : string.Empty) + "?";
        }

        // Step SX2 (M11): "Remove [member] from meeting [Meeting No]?" (Meeting - Member Tag / UnTag)
        public static string MeetingMemberRemoveText(DataRowView row)
        {
            string member = Text(row, "MemberName"), no = Text(row, "MeetingNo");
            if (member.Length == 0) return "Remove this member from the meeting?";
            return "Remove " + member + (no.Length > 0 ? " from meeting " + no : " from the meeting") + "?";
        }

        // Step SX2 (M11): the confirm of the row's Delete, built on the server from the row's own values and encoded
        // for a JavaScript string (an apostrophe, a quote or "<" in a name cannot end the string or the attribute)
        public static void SetConfirm(Button btnDelete, string text)
        {
            if (btnDelete == null)
                return;
            btnDelete.OnClientClick = "return confirm('" + HttpUtility.JavaScriptStringEncode(text) + "');";
        }
    }

    // Step SX8 (database step 72, BMMS-Fix-MasterOrder-Step72.sql): Up and Down on a master list (Department, Subject
    // Type, Member Type). The Display Order is not typed any more: BMMS keeps 1..n and a row moves one place at a time.
    // The buttons work on the list as the page shows it: they are greyed out while the list is sorted by another
    // heading. The neighbour is read from the whole list, not from the page of the grid, and passed to the move
    // procedure, which moves nothing when the neighbour is another row by then (Reason 45).
    public static class GridMove
    {
        public const string UpCommand = "MoveUp";
        public const string DownCommand = "MoveDown";
        public const string SortFirstTooltip = "Sort by Display Order to move rows";
        public const string SortFirstMessage =
            "Nothing was moved: the list is not in Display Order. Click the Display Order heading, then use Up or Down.";

        // True when the list, as it is shown (its sort included), is in display order: the order column rises row by row
        public static bool InDisplayOrder(DataView list, string orderColumn)
        {
            if (list == null || !list.Table.Columns.Contains(orderColumn))
                return false;

            int last = int.MinValue;
            foreach (DataRowView row in list)
            {
                if (row[orderColumn] == DBNull.Value)
                    return false;
                int order = Convert.ToInt32(row[orderColumn]);
                if (order <= last)
                    return false;
                last = order;
            }
            return true;
        }

        // The place of the row in the list as shown (0 = first); -1 when it is not there
        public static int IndexOf(DataView list, string idColumn, int id)
        {
            if (list == null)
                return -1;
            for (int i = 0; i < list.Count; i++)
                if (list[i][idColumn] != DBNull.Value && Convert.ToInt32(list[i][idColumn]) == id)
                    return i;
            return -1;
        }

        // The id of the row above (up) or below the row in the whole list as shown; 0 when there is none
        public static int NeighbourId(DataView list, string idColumn, int id, bool up)
        {
            int index = IndexOf(list, idColumn, id);
            int other = up ? index - 1 : index + 1;
            if (index < 0 || other < 0 || other >= list.Count)
                return 0;
            return Convert.ToInt32(list[other][idColumn]);
        }

        // The two buttons of one row. index: the row's place in the whole list (GridViewRow.DataItemIndex); count: the
        // rows of the whole list. Greyed out (not clickable) with the reason as tooltip: both after a sort by another
        // heading, Up on the first row, Down on the last row. name: the row's name, plain text (a ToolTip is encoded
        // when the button is written).
        public static void SetButtons(Button up, Button down, int index, int count, bool inDisplayOrder, string name)
        {
            if (up == null || down == null)
                return;

            string what = string.IsNullOrEmpty(name) ? "this row" : name;
            up.ToolTip = "Move " + what + " up one place";
            down.ToolTip = "Move " + what + " down one place";
            // Step SX10 (W7, SX8 ux Low): a screen reader hears the row's name, not "Up, Up, Up" (the attribute is
            // encoded by ASP.NET when the button renders)
            up.Attributes["aria-label"] = "Move " + what + " up";
            down.Attributes["aria-label"] = "Move " + what + " down";

            if (!inDisplayOrder)
            {
                GridDelete.Disable(up, SortFirstTooltip);
                GridDelete.Disable(down, SortFirstTooltip);
                return;
            }
            if (index <= 0)
                GridDelete.Disable(up, "This is the first row: it cannot move up");
            if (index >= count - 1)
                GridDelete.Disable(down, "This is the last row: it cannot move down");
        }

        // Step SX10 (W7, SX8 ux Low): before the grid is bound again after the list was read anew: a page index past
        // the last page (another Admin deleted rows meanwhile) goes back to the last page, so the page number shown and
        // the page index agree (a grid without paging: nothing)
        public static void ClampPage(GridView grid, DataTable list)
        {
            if (grid == null || !grid.AllowPaging || grid.PageSize <= 0)
                return;
            int rows = list == null ? 0 : list.Rows.Count;
            int lastPage = rows <= 0 ? 0 : (rows - 1) / grid.PageSize;
            if (grid.PageIndex > lastPage)
                grid.PageIndex = lastPage;
        }

        // Step SX10 (W7, SX8 ux Low): the list read anew is in Display Order, so no heading keeps the sort arrow of
        // an earlier heading click (Utilities.GridViewDataTableSorting sets the header class "ascending" or
        // "descending"; the columns keep it in ViewState)
        public static void ClearSortArrows(GridView grid)
        {
            if (grid == null)
                return;
            for (int i = 0; i < grid.Columns.Count; i++)
                grid.Columns[i].HeaderStyle.CssClass = string.Empty;
        }

        // Before the grid is bound again: the page of the grid that holds the row (a grid without paging: nothing)
        public static void ShowPageOf(GridView grid, DataView list, string idColumn, int id)
        {
            if (grid == null || !grid.AllowPaging || grid.PageSize <= 0)
                return;
            int index = IndexOf(list, idColumn, id);
            if (index >= 0)
                grid.PageIndex = index / grid.PageSize;
        }

        // After an Add (ux-reviewer, step SX8): where the new row went. A new row goes to the end of the list, so its
        // place is the number of rows of the list as it was loaded again. Starts with a space: it follows a sentence.
        public static string NewRowText(string noun, DataTable list)
        {
            int count = list == null ? 0 : list.Rows.Count;
            if (count <= 0)
                return string.Empty;
            return " The new " + noun + " is at the end of the list (place " + count.ToString() + ").";
        }

        // After an Add, before the grid is bound again: the last page of the grid, where the new row is (a grid
        // without paging: nothing)
        public static void ShowLastPage(GridView grid, DataTable list)
        {
            if (grid == null || !grid.AllowPaging || grid.PageSize <= 0 || list == null || list.Rows.Count == 0)
                return;
            grid.PageIndex = (list.Rows.Count - 1) / grid.PageSize;
        }

        // After the grid is bound again: the button of the moved row to put the focus on: the one that was pressed, or
        // the other one when that one is greyed out now (the row reached the top or the bottom); null when the row is
        // not on the page shown
        public static Button ButtonToFocus(GridView grid, int id, bool up, string upButtonId, string downButtonId)
        {
            if (grid == null)
                return null;
            foreach (GridViewRow row in grid.Rows)
            {
                if (row.RowType != DataControlRowType.DataRow || Convert.ToInt32(grid.DataKeys[row.RowIndex].Value) != id)
                    continue;
                Button pressed = row.FindControl(up ? upButtonId : downButtonId) as Button;
                Button other = row.FindControl(up ? downButtonId : upButtonId) as Button;
                if (pressed != null && pressed.Enabled)
                    return pressed;
                return other != null && other.Enabled ? other : null;
            }
            return null;
        }

        // The text for the page when a move was refused, chosen by the Reason number (never by a message text). Every
        // text says that nothing was moved; the page reloads the list. noun: "department", "subject type", "member type".
        // Reason 4 is "not an Admin" in spr_MoveDepartment and spr_MoveMemberType (as in their save procedures), 38 in
        // spr_MoveSubjectType (fn_ActingUserRefusal).
        public static string RefusalMessage(MeetingChangeResult result, string noun, bool up)
        {
            switch (result == null ? -1 : result.Reason)
            {
                case MeetingChangeReason.OrderAtEdge:
                    return up ? "Nothing was moved: this " + noun + " is already the first in the list."
                              : "Nothing was moved: this " + noun + " is already the last in the list.";
                case MeetingChangeReason.OrderNeighbourChanged:
                    return "Nothing was moved: the list was changed by someone else in the meantime. The list was reloaded; check the order and press Up or Down again.";
                case MeetingChangeReason.OrderRowNotFound:
                    return "Nothing was moved: this " + noun + " no longer exists. The list was reloaded.";
                case MeetingChangeReason.ActingUserInvalid:
                    return "Nothing was moved: your account is not active. Sign in again.";
                case 4:
                case MeetingChangeReason.RoleNotAllowed:
                    return "Nothing was moved: only an Admin can change the Display Order.";
                default:
                    return "Nothing was moved. The list was reloaded; try again.";
            }
        }
    }
}

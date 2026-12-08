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

        #region DisplayOrderRefusal
        // Step SF3: the server check of a "Display Order No *" box (Subject Type and Department Master; the box takes
        // 3 digits). Returns null and the order for digits only, 0 to 999; otherwise the message for the page. Before
        // SF3 an empty box was saved as 0 and a text that was not a number reached the error page.
        public const string DisplayOrderRequiredMessage = "Display Order is a required field.";
        public const string DisplayOrderRangeMessage = "Display Order must be a number from 0 to 999.";

        public static string DisplayOrderRefusal(string Text, out int Order)
        {
            Order = 0;
            string value = (Text ?? string.Empty).Trim();

            if (value == string.Empty)
                return DisplayOrderRequiredMessage;

            if (!int.TryParse(value, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out Order)
                || Order > 999)
            {
                Order = 0;
                return DisplayOrderRangeMessage;
            }

            return null;
        }
        #endregion

        private static string lscryptoKey = "";
        private static byte[] lbtVector = { 240, 3, 45, 29, 0, 76, 173, 59 };

        #region DecryptVal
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
            catch (Exception ex)
            {
                throw ex;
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

        #region EncryptVal
        public static string EncryptVal(string sInputVal)
        {
            TripleDESCryptoServiceProvider loCryptoClass = new TripleDESCryptoServiceProvider();
            MD5CryptoServiceProvider loCryptoProvider = new MD5CryptoServiceProvider();
            byte[] lbtBuffer;
            try
            {
                lbtBuffer = System.Text.Encoding.ASCII.GetBytes(sInputVal);
                loCryptoClass.Key = loCryptoProvider.ComputeHash(ASCIIEncoding.ASCII.GetBytes(lscryptoKey));
                loCryptoClass.IV = lbtVector;
                sInputVal = Convert.ToBase64String(loCryptoClass.CreateEncryptor().TransformFinalBlock(lbtBuffer, 0, lbtBuffer.Length));
                return sInputVal;
            }
            catch (CryptographicException ex)
            {
                throw ex;
            }
            catch (FormatException ex)
            { throw ex; }
            catch (Exception ex)
            { throw ex; }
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
        public static int SaveSendMail(string Mail_To, string Mail_Subject, string Mail_Body_Text, string Mail_Attachment_Path, int Mail_Send_By)
        {
            SqlParameter[] parameter = new SqlParameter[5];
            parameter[0] = new SqlParameter("@Mail_To", Mail_To);
            parameter[1] = new SqlParameter("@Mail_Subject", Mail_Subject);
            parameter[2] = new SqlParameter("@Mail_Body_Text", Mail_Body_Text);
            if (Mail_Attachment_Path != null)
                parameter[3] = new SqlParameter("@Mail_Attachment_Path", Mail_Attachment_Path);
            else
                parameter[3] = new SqlParameter("@Mail_Attachment_Path", "-");
            parameter[4] = new SqlParameter("@Mail_Send_By", Mail_Send_By);

            return CommonDB.ExecuteProcedure("spr_SaveSendMail", parameter);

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

        #region MondifyAppSettings
        public static string MondifyAppSettings(string KeyName, string NewValue)
        {
            try
            {
                string xmlFileWithPath = HttpContext.Current.Server.MapPath("~/XML") + @"\AppSettings.xml";

                XmlDocument xmlDoc = new XmlDocument();

                xmlDoc.Load(xmlFileWithPath);

                XmlNode appSettingsNode = xmlDoc.SelectSingleNode("appSettings");

                foreach (XmlNode childNode in appSettingsNode)
                {
                    if (childNode.Attributes["key"] != null)
                    {
                        if (childNode.Attributes["key"].Value == KeyName)
                            childNode.Attributes["value"].Value = NewValue;
                    }
                }

                xmlDoc.Save(xmlFileWithPath);

                return ("Success");
            }
            catch (Exception ex)
            {
                return "Error : " + ex.ToString();
            }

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
        public static bool TryParseId(string Value, out int Id)
        {
            return int.TryParse(Value, System.Globalization.NumberStyles.None, System.Globalization.CultureInfo.InvariantCulture, out Id);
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
}

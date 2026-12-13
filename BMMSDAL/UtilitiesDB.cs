using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;

namespace BMMSDAL
{
    #region UtilitiesDB
    public class UtilitiesDB
    {

        #region ResetDatabase
        // One row: Result, Reason, ReasonDetail; only an active Admin who names the current database
        // (BMMS-Fix-ResetDatabase-Step29.sql). Its own command with a 300-second timeout: the reset
        // runs in one transaction, and a timeout rolls all of it back.
        public static DataTable ResetDatabase(int ActingUserId, string ConfirmDatabaseName)
        {
            DataTable dt = new DataTable();

            using (SqlConnection conn = new SqlConnection(ConnectDB.GetConnectionString()))
            using (SqlCommand cmd = new SqlCommand("spr_sys_ResetDatabase", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.CommandTimeout = 300;
                cmd.Parameters.Add(new SqlParameter("@ActingUserId", ActingUserId));
                cmd.Parameters.Add(new SqlParameter("@ConfirmDatabaseName", SqlDbType.NVarChar, 128)).Value = ConfirmDatabaseName ?? string.Empty;

                conn.Open();

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }

            return dt;
        }
        #endregion

        #region GetDatabaseName
        // The database the application is connected to (Reset Database asks the Admin to type it)
        public static string GetDatabaseName()
        {
            DataTable dt = CommonDB.GetDataTableFromQuery("SELECT DB_NAME() AS DatabaseName");

            return dt.Rows.Count == 0 ? string.Empty : dt.Rows[0]["DatabaseName"].ToString();
        }
        #endregion

        #region GetBusinessToday
        // Step SP3b2: the business date of the meeting and agenda rules (spr_GetBusinessToday, dbo.fn_BusinessToday,
        // BMMS-Fix-ActingUser-Step65.sql): UTC plus App_Setting BusinessUtcOffsetMinutes (330, India time)
        public static DateTime GetBusinessToday()
        {
            DataTable dt = CommonDB.GetDataTable("spr_GetBusinessToday", null);

            if (dt.Rows.Count == 0 || dt.Rows[0]["BusinessToday"] == DBNull.Value)
                throw new InvalidOperationException("spr_GetBusinessToday returned no date. Run Database/BMMS-Fix-ActingUser-Step65.sql.");

            return Convert.ToDateTime(dt.Rows[0]["BusinessToday"]).Date;
        }
        #endregion

        #region GetSMTPMaster
        public static DataTable GetSMTPMaster()
        {
            return CommonDB.GetDataTable("spr_GetSMTPMaster", null); ;
        }
        #endregion

        #region GetStateMaster
        public static DataTable GetStateMaster()
        {
            return CommonDB.GetDataTable("spr_GetStateMaster", null); ;
        }
        #endregion

        #region UpdateSMTPMaster
        public static DataTable UpdateSMTPMaster(string SMTPServer, string SMTPServerPort,
            string UserName, string Password, string FromMailId, string Bcc, bool EnableSsl, int ActingUserId)
        {
            // Step SP2: @EnableSsl (database step 64; install Fix 64 before this build)
            // Step SP3b3: @ActingUserId, the session user (database step 66); one row Result, Reason, ReasonDetail
            SqlParameter[] parameter = new SqlParameter[8];
            parameter[0] = new SqlParameter("@SMTPServer", SMTPServer);
            parameter[1] = new SqlParameter("@SMTPServerPort", SMTPServerPort);
            parameter[2] = new SqlParameter("@UserName", UserName);
            parameter[3] = new SqlParameter("@Password", Password);
            parameter[4] = new SqlParameter("@FromMailId", FromMailId);
            parameter[5] = new SqlParameter("@Bcc", Bcc);
            parameter[6] = new SqlParameter("@EnableSsl", SqlDbType.Bit) { Value = EnableSsl };
            parameter[7] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_UpdateSMTPMaster", parameter); ;
        }
        #endregion

        #region AddEditAuditTrialLogin
        public static int AddEditAuditTrialLogin(int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            return CommonDB.ExecuteProcedure("spr_AddEditAuditTrialLogin", parameter); ;
        }
        #endregion

        #region GetAppSetting
        // SettingCode, SettingValue, Description, LastChangedOn, LastChangedBy; no row if the
        // setting is not stored (BMMS-Fix-MeetingLocks-Step16.sql)
        public static DataTable GetAppSetting(string SettingCode)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@SettingCode", SettingCode);

            return CommonDB.GetDataTable("spr_GetAppSetting", parameter);
        }
        #endregion

        #region SetAppSetting
        // One row: Result, Reason, ReasonDetail; only an active Admin may change a setting
        public static DataTable SetAppSetting(string SettingCode, string SettingValue, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@SettingCode", SettingCode);
            parameter[1] = new SqlParameter("@SettingValue", SettingValue);
            parameter[2] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_SetAppSetting", parameter);
        }
        #endregion

        #region SetDepartmentManagerRule
        // Step UD1a (BMMS-Fix-UserHistory-Step39.sql): the setting DeptNoManagerAction, 'refuse' or 'controller'.
        // One row: Result, Reason, ReasonDetail; only an active Admin; a change is written to Audit_Trail_Master
        public static DataTable SetDepartmentManagerRule(string SettingValue, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@SettingValue", SettingValue);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_SetDepartmentManagerRule", parameter);
        }
        #endregion

        #region SetLogRetentionDays
        // Step LR1 (BMMS-Fix-LogRetention-Step60.sql): the setting LogRetentionDays, 30 to 730.
        // One row: Result, Reason, ReasonDetail; only an active Admin; a change is written to Audit_Trail_Master
        public static DataTable SetLogRetentionDays(int Days, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@Days", Days);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_SetLogRetentionDays", parameter);
        }
        #endregion

        #region SetBackupFolder
        // Step SX8 (BMMS-Fix-MasterOrder-Step72.sql): the setting BackupFolder, a full folder path on the database
        // server, or '' to clear it. CheckOnly: the checks only, nothing saved. One row: Result, Reason, ReasonDetail
        // (Reason 8 or 4: refused; 3 with Length, Characters, Network, NotFullPath, NotFound or NotChecked: not
        // accepted; Network: a network folder, which only BMMS-Set-BackupFolder.sql run by a sysadmin can set). Only
        // an active Admin; a change writes Audit_Trail_Master and the governance log. The folder is a parameter only.
        public static DataTable SetBackupFolder(string Folder, int ActingUserId, bool CheckOnly)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@Folder", SqlDbType.NVarChar, 400);
            parameter[0].Value = Folder ?? string.Empty;
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[2] = new SqlParameter("@CheckOnly", CheckOnly);

            return CommonDB.GetDataTable("spr_SetBackupFolder", parameter);
        }
        #endregion

        #region GetOrganisationSettings
        // Seq, SettingCode, SettingValue, LastChangedOn, LastChangedBy; always the 12 rows in a fixed
        // order, '' for a setting that is not stored (BMMS-Fix-OrganisationSettings-Step19.sql)
        public static DataTable GetOrganisationSettings()
        {
            return CommonDB.GetDataTable("spr_GetOrganisationSettings", null);
        }
        #endregion

        #region SetOrganisationSettings
        // One row: Result, Reason, ReasonDetail; all 12 saved or none; only an active Admin.
        // Values holds the 12 settings in the order of spr_GetOrganisationSettings.
        public static DataTable SetOrganisationSettings(string[] Values, int ActingUserId)
        {
            string[] names = { "@OrganisationName", "@OrganisationShortName", "@OrganisationTerm", "@CertificateSignOff",
                               "@RegisteredOfficeLabel", "@RegisteredOfficeLine1", "@RegisteredOfficeLine2", "@RegisteredOfficeCity",
                               "@RegisteredOfficePinCode", "@OrganisationPhone", "@OrganisationFax", "@OrganisationEmail" };

            SqlParameter[] parameter = new SqlParameter[13];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            for (int i = 0; i < names.Length; i++)
            {
                parameter[i + 1] = new SqlParameter(names[i], SqlDbType.NVarChar, 400);
                parameter[i + 1].Value = Values[i] ?? string.Empty;
            }

            return CommonDB.GetDataTable("spr_SetOrganisationSettings", parameter);
        }
        #endregion

        #region RecordOrganisationLogo
        // One row: Result, Reason, ReasonDetail; Action 'Upload' or 'Remove'; only an active Admin
        public static DataTable RecordOrganisationLogo(string Action, string FileDetail, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@Action", Action);
            parameter[2] = new SqlParameter("@FileDetail", FileDetail);

            return CommonDB.GetDataTable("spr_RecordOrganisationLogo", parameter);
        }
        #endregion

    }
    #endregion
    
}

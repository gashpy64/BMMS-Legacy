using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.IO;

namespace BMMSBAL
{
    public class Sql_Backup_Mgr
    {
        #region BackupDatabase
        // Plain T-SQL backup; no SMO needed. SQL Server itself writes the .bak file, on the database server, as its
        // service account (step SP2: never under the web root; no folder is created or read on the web server).
        //   folder empty: BACKUP DATABASE gets the file name only, so SQL Server writes it to its own default backup
        //   folder.
        //   folder set: a folder on the SQL Server machine, joined with Path.Combine.
        // Step SX8: the folder is given by the caller, which has read it for this backup (GetBackupFolder) and checked
        // it (StoredFolderProblem), so the folder checked is the folder used. It goes to SQL Server as a parameter only.
        public static void BackupDatabase(string fileName, string folder)
        {
            folder = folder == null ? string.Empty : folder.Trim();
            string path = folder == string.Empty ? fileName : Path.Combine(folder, fileName);

            using (SqlConnection con = new SqlConnection(BMMSDAL.ConnectDB.GetConnectionString()))
            {
                con.Open();
                string db = con.Database.Replace("]", "]]");
                string sql = "BACKUP DATABASE [" + db + "] TO DISK = @path " +
                             "WITH INIT, CHECKSUM, NAME = N'BMMS Archive'";
                using (SqlCommand cmd = new SqlCommand(sql, con))
                {
                    cmd.CommandTimeout = 600;
                    cmd.Parameters.AddWithValue("@path", path);
                    cmd.ExecuteNonQuery();
                }
            }
        }
        #endregion

        #region IsBackupSupported
        // Step SP2: BACKUP DATABASE TO DISK only on an on-premises SQL Server (EngineEdition 1 Personal/Desktop,
        // 2 Standard, 3 Enterprise/Developer, 4 Express). Azure SQL Database (5), Azure SQL Managed Instance (8,
        // BACKUP TO URL only) and the other cloud editions refuse it: the page shows a sentence and sends no BACKUP.
        // A fixed text with no input, like the BACKUP command above (accepted exception to the stored-procedure rule,
        // System Manual 08).
        public static bool IsBackupSupported()
        {
            using (SqlConnection con = new SqlConnection(BMMSDAL.ConnectDB.GetConnectionString()))
            {
                con.Open();
                using (SqlCommand cmd = new SqlCommand("SELECT CAST(SERVERPROPERTY('EngineEdition') AS int)", con))
                {
                    object value = cmd.ExecuteScalar();
                    return value != null && value != DBNull.Value && IsBackupSupported(Convert.ToInt32(value));
                }
            }
        }

        public static bool IsBackupSupported(int engineEdition)
        {
            return engineEdition >= 1 && engineEdition <= 4;
        }
        #endregion

        #region GetBackupFolder
        // Step SX8 (database step 72, BMMS-Fix-MasterOrder-Step72.sql): the backup folder, read on every backup, in
        // this order: 1. the setting BackupFolder of System Settings (App_Setting; an Admin saves it on the page, an
        // installer with Database/BMMS-Set-BackupFolder.sql); 2. when that is empty or not stored, the BackupFolder key
        // of Web.config; 3. when that is empty too, "" = SQL Server's own default backup folder. Source says which one:
        // SourceSetting, SourceConfig or SourceDefault. A database error is not caught here.
        public const string SettingCode = "BackupFolder";
        public const string SourceSetting = "setting";
        public const string SourceConfig = "config";
        public const string SourceDefault = "default";

        public static string GetBackupFolder(out string source)
        {
            string value = string.Empty;
            DataTable dt = BMMSDAL.UtilitiesDB.GetAppSetting(SettingCode);
            if (dt != null && dt.Rows.Count > 0 && dt.Rows[0]["SettingValue"] != DBNull.Value)
                value = dt.Rows[0]["SettingValue"].ToString().Trim();

            if (value != string.Empty)
            {
                source = SourceSetting;
                return value;
            }

            value = ReadConfigFolder();
            source = value == string.Empty ? SourceDefault : SourceConfig;
            return value;
        }
        #endregion

        #region Folder checks
        // Step SX8: why a backup folder is not accepted; "" when it is.
        public const string ProblemLength = "Length";
        public const string ProblemCharacters = "Characters";
        public const string ProblemNotFullPath = "NotFullPath";
        public const string ProblemInsideSite = "InsideSite";
        public const string ProblemNetwork = "Network";   // also the ReasonDetail of spr_SetBackupFolder
        public const int MaxFolderLength = 200;

        // The folder in use (GetBackupFolder), checked when System Settings and Backup Database open, before every
        // BACKUP and at Application_Start: not a full folder path (owner G7, checked first), or the web site's own
        // folder or a folder inside it, where a .bak file could be downloaded (step SX5, C7). The site's folder is known
        // only here, not to a procedure or to BMMS-Set-BackupFolder.sql, so a value saved by the script is checked
        // here as well. Empty: SQL Server's default folder, accepted.
        public static string StoredFolderProblem(string folder)
        {
            if (!IsFullFolderPath(folder))
                return ProblemNotFullPath;
            if (IsFolderInside(folder, System.Web.HttpRuntime.AppDomainAppPath))
                return ProblemInsideSite;
            return string.Empty;
        }

        // A folder typed on System Settings, for Check folder and for Save, before spr_SetBackupFolder (which checks the
        // format again and asks SQL Server whether the folder exists): at most 200 characters; no control character
        // and none of < > " | ? *; a drive path (D:\...), not a network folder (\\server\share...: ProblemNetwork,
        // owner C9), with no other ":" and no part "." or ".."; not the site's folder or inside it (fail closed).
        // Empty: accepted (it clears the setting).
        // A network (UNC) folder: a path that starts with two slashes, \\ or // (or one of each)
        public static bool IsNetworkFolder(string folder)
        {
            string trimmed = (folder ?? string.Empty).Trim().Replace('/', '\\');
            return trimmed.StartsWith("\\\\", StringComparison.Ordinal);
        }

        public static string TypedFolderProblem(string folder)
        {
            if (string.IsNullOrEmpty(folder))
                return string.Empty;
            if (folder.Length > MaxFolderLength)
                return ProblemLength;
            foreach (char c in folder)
                if (c < 32 || c == 127 || "<>\"|?*".IndexOf(c) >= 0)
                    return ProblemCharacters;

            // Owner (step SX8, C9): the pages take a folder on a drive only. A network folder is refused here, before
            // the database is asked, so SQL Server never looks for a host a page named; spr_SetBackupFolder refuses
            // it again for every caller but BMMS-Set-BackupFolder.sql run by a sysadmin.
            if (IsNetworkFolder(folder))
                return ProblemNetwork;

            string slashes = folder.Replace('/', '\\');
            string parts = "\\" + slashes + "\\";
            if (!IsFullFolderPath(folder) || slashes.IndexOf(':', 2) >= 0
                || parts.Contains("\\..\\") || parts.Contains("\\.\\"))
                return ProblemNotFullPath;
            if (IsFolderInside(folder, System.Web.HttpRuntime.AppDomainAppPath))
                return ProblemInsideSite;
            return string.Empty;
        }
        #endregion

        #region IsFolderInside
        // Step SX5 (C7): true when the folder is the web site's own physical folder or a folder inside it, where a .bak
        // file could be downloaded. Empty: SQL Server's default folder, not inside. A folder that is not a full path is
        // refused before this check (IsFullFolderPath, owner G7); here it only returns false. The comparison is exact
        // only when SQL Server and the site run on the same machine, and it compares the paths as text: a UNC path to the web
        // server, an 8.3 short name, a junction, symlink or mapped drive that leads into the site are not
        // detected (security review Low, Known item). A device path (\\?\, \\.\, \??\), and a folder that cannot be read as a
        // path (Path.GetFullPath throws), count as inside (owner G3: fail closed). A UNC share (\\server\share) is
        // allowed: a SQL Server on another machine may back up to one.
        public static bool IsFolderInside(string folder, string siteFolder)
        {
            if (string.IsNullOrEmpty(folder) || string.IsNullOrEmpty(siteFolder))
                return false;
            try
            {
                // Step SX5 (G3): a device path (\\?\, \\.\, \??\, also written with / as //?/ or \\?/) counts as inside
                // whatever the runtime's path handling (with httpRuntime targetFramework 4.6.2 or later GetFullPath would
                // accept it without an error)
                string slashes = folder.Replace('/', '\\');
                if (slashes.StartsWith(@"\\?\", StringComparison.Ordinal) || slashes.StartsWith(@"\\.\", StringComparison.Ordinal)
                    || slashes.StartsWith(@"\??\", StringComparison.Ordinal))
                    return true;
                if (!Path.IsPathRooted(folder))
                    return false;
                string site = Path.GetFullPath(siteFolder).TrimEnd('\\') + "\\";
                string full = Path.GetFullPath(folder).TrimEnd('\\') + "\\";
                return full.StartsWith(site, StringComparison.OrdinalIgnoreCase);
            }
            catch (Exception)
            {
                return true;   // Step SX5 (G3): not readable as a path, so treated as inside (fail closed)
            }
        }
        #endregion

        #region IsFullFolderPath
        // Step SX5 (owner G7): false when the folder is not empty and not a full folder path. SQL Server resolves a
        // relative value against its own default backup folder, and one with ..\ parts could lead into the web site.
        // A full path is a drive path (C:\...) or a UNC path (\\server\share...); / counts as \. Drive-relative
        // forms ("C:folder", "\folder") and a value that cannot be checked count as not full. Empty: SQL Server's
        // default folder, allowed. Checked before IsFolderInside.
        public static bool IsFullFolderPath(string folder)
        {
            if (string.IsNullOrEmpty(folder))
                return true;   // empty: SQL Server's default folder, allowed
            try
            {
                string slashes = folder.Replace('/', '\\');
                bool drive = slashes.Length >= 3 && char.IsLetter(slashes[0]) && slashes[0] < 128 && slashes[1] == ':' && slashes[2] == '\\';
                bool unc = slashes.StartsWith(@"\\", StringComparison.Ordinal) && slashes.Length > 2 && slashes[2] != '\\';
                return drive || unc;   // a full path with ..\ parts is resolved by IsFolderInside
            }
            catch (Exception)
            {
                return false;   // cannot be checked: not full (fail closed)
            }
        }
        #endregion

        #region ReadConfigFolder
        // The BackupFolder key of Web.config (appSettings): the fallback when System Settings has no backup folder
        private static string ReadConfigFolder()
        {
            string value;
            try
            {
                value = ConfigurationManager.AppSettings["BackupFolder"];
            }
            catch (ConfigurationErrorsException)
            {
                value = null;
            }
            return value == null ? string.Empty : value.Trim();
        }
        #endregion
    }
}

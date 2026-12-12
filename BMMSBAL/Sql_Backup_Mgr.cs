using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;

namespace BMMSBAL
{
    public class Sql_Backup_Mgr
    {
        #region BackupDatabase
        // Plain T-SQL backup; no SMO needed. SQL Server itself writes the .bak file, on the database server, as its
        // service account (step SP2: never under the web root; no folder is created or read on the web server).
        //   BackupFolder (Web.config appSettings) empty: BACKUP DATABASE gets the file name only, so SQL Server writes
        //   it to its own default backup folder.
        //   BackupFolder set: a folder on the SQL Server machine, joined with Path.Combine.
        // The setting comes from Web.config only; no page can change it.
        public static void BackupDatabase(string fileName)
        {
            string folder = ReadBackupFolder();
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

        #region IsBackupFolderInsideSite
        // Step SX5 (C7): true when the BackupFolder setting names the web site's own physical folder or a folder inside
        // it, where a .bak file could be downloaded. Backup Database then refuses (at page open and again before
        // BACKUP), and Application_Start writes one error-log line. Empty: SQL Server's default folder, not inside. A
        // folder that is not a full path is refused before this check (IsBackupFolderNotFullPath, owner G7); here it
        // only returns false. The comparison is exact
        // only when SQL Server and the site run on the same machine, and it compares the paths as text: a UNC path to the web
        // server, an 8.3 short name, a junction, symlink or mapped drive that leads into the site are not
        // detected (security review Low, Known item). A device path (\\?\, \\.\, \??\), and a folder that cannot be read as a
        // path (Path.GetFullPath throws), count as inside (owner G3: fail closed), so Backup is turned off with the same note
        // and refusal. A UNC share (\\server\share) is allowed: a SQL Server on another machine may back up to one.
        public static bool IsBackupFolderInsideSite()
        {
            return IsFolderInside(ReadBackupFolder(), System.Web.HttpRuntime.AppDomainAppPath);
        }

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

        #region IsBackupFolderNotFullPath
        // Step SX5 (owner G7): true when the BackupFolder setting is not empty and not a full folder path. SQL Server
        // resolves a relative value against its own default backup folder, and one with ..\ parts could lead into the
        // web site, so Backup Database refuses it (at page open and again before BACKUP) and Application_Start writes one
        // error-log line, without the value. A full path is a drive path (C:\...) or a UNC path (\\server\share...);
        // / counts as \. Drive-relative forms ("C:folder", "\folder") and a value that cannot be checked count as not
        // full. Empty: SQL Server's default folder, allowed. Checked before IsBackupFolderInsideSite.
        public static bool IsBackupFolderNotFullPath()
        {
            return !IsFullFolderPath(ReadBackupFolder());
        }

        public static bool IsFullFolderPath(string folder)
        {
            if (string.IsNullOrEmpty(folder))
                return true;   // empty: SQL Server's default folder, allowed
            try
            {
                string slashes = folder.Replace('/', '\\');
                bool drive = slashes.Length >= 3 && char.IsLetter(slashes[0]) && slashes[0] < 128 && slashes[1] == ':' && slashes[2] == '\\';
                bool unc = slashes.StartsWith(@"\\", StringComparison.Ordinal) && slashes.Length > 2 && slashes[2] != '\\';
                return drive || unc;   // a full path with ..\ parts is resolved by IsBackupFolderInsideSite
            }
            catch (Exception)
            {
                return false;   // cannot be checked: not full (fail closed)
            }
        }
        #endregion

        #region ReadBackupFolder
        private static string ReadBackupFolder()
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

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

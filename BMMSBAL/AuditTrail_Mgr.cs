using System;
using System.Collections.Generic;
using System.Text;
using System.IO;
using System.Web;
using System.Web.UI.WebControls;
using System.Data;
using BMMSDAL;

namespace BMMSBAL
{
    public class AuditTrail_Mgr
    {

        #region AddEditAuditTrailSqlBackup
        // Step PS1: the audit row of a backup, written as the acting user; Result 0 with Reason 8 or 38 when refused
        public static MeetingChangeResult AddEditAuditTrailSqlBackup(string Backup_File_Name, string User_IP_Address, string Server_Url, int ActingUserId)
        {
            return MeetingChangeResult.FromTable(AuditTrail_DB.AddEditAuditTrailSqlBackup(Backup_File_Name, User_IP_Address, Server_Url, ActingUserId),
                "spr_AddEditAuditTrailSqlBackup", "BMMS-Fix-ProcedureSweep-Step69.sql");
        }
        #endregion

        #region GetAuditTrailSqlBackup
        public static DataTable GetAuditTrailSqlBackup()
        {
            return AuditTrail_DB.GetAuditTrailSqlBackup();
        }
        #endregion

        #region GetAuditTrailMasterByUserId
        public static DataTable GetAuditTrailMasterByUserId(int UserId, DateTime From_Date, DateTime To_Date, int ActingUserId)
        {
            return AuditTrail_DB.GetAuditTrailMasterByUserId(UserId, From_Date, To_Date, ActingUserId);
        }
        #endregion
    }
}

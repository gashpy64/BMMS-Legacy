using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region AuditTrail_DB
    public class AuditTrail_DB
    {

        #region AddEditAuditTrailSqlBackup
        // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): the acting user replaces @User_Id; one row Result, Reason,
        // ReasonDetail (Reason 8 or 38 when the acting user is not an active Admin, and then no row is written)
        public static DataTable AddEditAuditTrailSqlBackup(string Backup_File_Name, string User_IP_Address, string Server_Url, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@Backup_File_Name", Backup_File_Name);
            parameter[1] = new SqlParameter("@User_IP_Address", User_IP_Address);
            parameter[2] = new SqlParameter("@Server_Url", Server_Url);
            parameter[3] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_AddEditAuditTrailSqlBackup", parameter);
        }
        #endregion

        #region GetAuditTrailSqlBackup
        public static DataTable GetAuditTrailSqlBackup()
        {
            return CommonDB.GetDataTable("spr_GetAuditTrailSqlBackup", null); ;
        }
        #endregion

        #region GetAuditTrailMasterByUserId
        // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): no rows unless the acting user is an active Admin
        public static DataTable GetAuditTrailMasterByUserId(int UserId, DateTime From_Date, DateTime To_Date, int ActingUserId)
        {

            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@UserId", UserId);
            parameter[1] = new SqlParameter("@From_Date", From_Date);
            parameter[2] = new SqlParameter("@To_Date", To_Date);
            parameter[3] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_GetAuditTrailMasterByUserId", parameter); ;
        }
        #endregion
    }
    #endregion
    
}

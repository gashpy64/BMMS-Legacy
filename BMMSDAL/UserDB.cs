using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region UserDAL
    public class UserDAL
    {
        #region Properties

        private string _Code;
        private int _UserId;
        private string _UserName;
        private int _DepartmentId;
        private string _DepartmentName;
        private int _DesignationId;
        private int _ManagerId;
        private int _RoleId;
        private string _DOB;
        private string _EmailId;
        private string _LoginName;
        private string _Password;
        private DateTime _CreatedOn;
        private int _CreatedBy;
        private DateTime _UpdatedOn;
        private int _UpdatedBy;

        public string Code
        {
            get { return _Code; }
            set { _Code = value; }
        }
        public int UserId
        {
            get { return _UserId; }
            set { _UserId = value; }
        }
        public string UserName
        {
            get { return _UserName; }
            set { _UserName = value; }
        }
        public int DepartmentId
        {
            get { return _DepartmentId; }
            set { _DepartmentId = value; }
        }
        public string DepartmentName
        {
            get { return _DepartmentName; }
            set { _DepartmentName = value; }
        }
        public int DesignationId
        {
            get { return _DesignationId; }
            set { _DesignationId = value; }
        }
        public int ManagerId
        {
            get { return _ManagerId; }
            set { _ManagerId = value; }
        }
        public int RoleId
        {
            get { return _RoleId; }
            set { _RoleId = value; }
        }
        public string DOB
        {
            get { return _DOB; }
            set { _DOB = value; }
        }
        public string EmailId
        {
            get { return _EmailId; }
            set { _EmailId = value; }
        }
        public string LoginName
        {
            get { return _LoginName; }
            set { _LoginName = value; }
        }
        public string Password
        {
            get { return _Password; }
            set { _Password = value; }
        }
        public DateTime CreatedOn
        {
            get { return _CreatedOn; }
            set { _CreatedOn = value; }
        }
        public int CreatedBy
        {
            get { return _CreatedBy; }
            set { _CreatedBy = value; }
        }
        public DateTime UpdatedOn
        {
            get { return _UpdatedOn; }
            set { _UpdatedOn = value; }
        }
        public int UpdatedBy
        {
            get { return _UpdatedBy; }
            set { _UpdatedBy = value; }
        }

        // Step UD1a (BMMS-Fix-UserHistory-Step39.sql): the user's departments as a comma list of ids;
        // null = not passed (the procedure keeps the mappings, or gives a new user the home department)
        public string DepartmentIds { get; set; }

        #endregion
    }
    #endregion

    #region UserDALList
    public class UserDALList : List<UserDAL>
    {
        #region UserDALList
        public UserDALList()
        {

        }
        #endregion
    }
    #endregion

    #region UserDB
    public class UserDB
    {

        #region GetUserByLoginName
        public static DataTable GetUserByLoginName(string LoginName, string Password, string User_IP_Address, string Server_Url)
        {
            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@LoginName", LoginName);
            parameter[1] = new SqlParameter("@Password", Password);
            parameter[2] = new SqlParameter("@User_IP_Address", User_IP_Address);
            parameter[3] = new SqlParameter("@Server_Url", Server_Url);

            dt = CommonDB.GetDataTable("spr_GetUserByLoginName", parameter);
            return dt;
        }
        #endregion

        #region RecordLogin
        // Step SP1: true when the login row was written; false when sign-in is paused for the user (Result 0, read
        // under a lock with the pause, BMMS-Fix-SignIn-Step63.sql). No Result column (step 63 not installed) throws.
        public static bool RecordLogin(int UserId, string User_IP_Address, string Server_Url)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@UserId", UserId);
            parameter[1] = new SqlParameter("@User_IP_Address", User_IP_Address);
            parameter[2] = new SqlParameter("@Server_Url", Server_Url);

            DataTable dt = CommonDB.GetDataTable("spr_RecordLoginByUserId", parameter);
            if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("Result"))
                throw new InvalidOperationException("spr_RecordLoginByUserId returned no Result. Run Database/BMMS-Fix-SignIn-Step63.sql.");
            return Convert.ToString(dt.Rows[0]["Result"]) == "1";
        }
        #endregion

        #region RecordSignInFailure / SetMustChangePassword (step SP1)
        // Step SP1 (BMMS-Fix-SignIn-Step63.sql): UserId 0 is passed as NULL (the name typed is no user)
        public static void RecordSignInFailure(int UserId, string ClientAddress)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@UserId", UserId > 0 ? (object)UserId : DBNull.Value);
            parameter[1] = new SqlParameter("@ClientAddress", (object)(ClientAddress ?? string.Empty));

            CommonDB.GetDataTable("spr_RecordSignInFailure", parameter);
        }

        public static void SetMustChangePassword(int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            CommonDB.ExecuteProcedure("spr_SetMustChangePassword", parameter);
        }
        #endregion
        #region GetUserList
        public static DataTable GetUserList()
        {
            return CommonDB.GetDataTable("spr_GetUser", null); ;
        }
        #endregion

        #region GetActiveUserList
        // Same rows as GetUserList, active users only (BMMS-Fix-UserStatus-Stage2a.sql)
        public static DataTable GetActiveUserList()
        {
            return CommonDB.GetDataTable("spr_GetActiveUserList", null);
        }
        #endregion

        #region GetReportingPersonList
        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): the Reporting Person list of User Master (it replaces the call of
        // spr_GetMgrControllerByDeptId, which stays in the database unused): the active Controllers and the active Managers
        // of the department (Allowed 1), never the user himself (UserId, 0 for a new user), and the current Reporting
        // Person with Allowed 0 when it is none of them. Columns UserId, UserName, LoginName, AccountStatus, RoleCode,
        // Allowed. Reason 0 when allowed, otherwise 8 (acting user missing or inactive) or 4 (not an Admin), then no rows.
        public static DataTable GetReportingPersonList(int ActingUserId, int DepartmentId, int UserId, int CurrentManagerId, out int Reason)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[6];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@DepartmentId", DepartmentId);
            parameter[2] = new SqlParameter("@UserId", UserId);
            parameter[3] = new SqlParameter("@CurrentManagerId", CurrentManagerId <= 0 ? (object)DBNull.Value : CurrentManagerId);
            parameter[4] = result;
            parameter[5] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_GetReportingPersonList", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            return dt;
        }
        #endregion

        #region GetUserStatusByUserId
        // AccountStatus of the user (1 active, 0 inactive), or -1 if the user does not exist
        public static int GetUserStatusByUserId(int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            DataTable dt = CommonDB.GetDataTable("spr_GetUserStatusByUserId", parameter);

            if (dt.Rows.Count == 0)
                return -1;

            return ToInt(dt.Rows[0]["AccountStatus"]);
        }
        #endregion

        #region GetResetPasswordMail
        // Step IU1 (BMMS-Fix-InactiveUsers-Step55.sql): the stored address and the status of the user whose password
        // is reset, under the rule of the reset itself (spr_GetResetPasswordMail); the page never supplies an address.
        // Returns true and fills EmailId and IsActive when allowed (Reason 0); otherwise false, Reason the refusal
        // (8, 4 or 7), EmailId empty and IsActive false.
        public static bool GetResetPasswordMail(int ActingUserId, int UserId, out int Reason, out string EmailId, out bool IsActive)
        {
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@UserId", UserId);
            parameter[2] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_GetResetPasswordMail", parameter);
            Reason = reason.Value == null || reason.Value == DBNull.Value ? 8 : Convert.ToInt32(reason.Value);

            EmailId = string.Empty;
            IsActive = false;

            if (Reason != 0 || dt.Rows.Count == 0)
            {
                if (Reason == 0)
                    Reason = 4;
                return false;
            }

            EmailId = Convert.ToString(dt.Rows[0]["EmailId"]).Trim();
            IsActive = ToInt(dt.Rows[0]["IsActive"]) == 1;
            return true;
        }
        #endregion

        #region GetUserAccessState
        // Step RA1d (BMMS-Fix-SessionCheck-Step51.sql): what a signed-in session is compared with on every request.
        // No row: the user is not in View_Users. One row: UserId, RoleCode, RoleName, AccountStatus, IsSystem,
        // DepartmentSet (Users.DepartmentId, "|", the open User_Department rows, the home row marked "h").
        public static DataTable GetUserAccessState(int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            return CommonDB.GetDataTable("spr_GetUserAccessState", parameter);
        }
        #endregion

        #region SetUserStatusByUserId
        public static DataTable SetUserStatusByUserId(int UserId, int AccountStatus, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@UserId", UserId);
            parameter[1] = new SqlParameter("@AccountStatus", AccountStatus);
            parameter[2] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail
            return CommonDB.GetDataTable("spr_SetUserStatusByUserId", parameter);
        }
        #endregion

        #region GetUserByUserId
        public static UserDAL GetUserByUserId(int UserId)
        {
            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            dt = CommonDB.GetDataTable("spr_GetUserByUserId", parameter);

            UserDAL UserDAL = new UserDAL();
            UserDAL.UserId = ToInt(dt.Rows[0]["UserId"]);
            UserDAL.UserName = dt.Rows[0]["UserName"].ToString();
            UserDAL.DepartmentId = ToInt(dt.Rows[0]["DepartmentId"]);
            UserDAL.DepartmentName = dt.Rows[0]["DepartmentName"].ToString();
            UserDAL.DesignationId = ToInt(dt.Rows[0]["DesignationId"]);
            UserDAL.ManagerId = ToInt(dt.Rows[0]["ManagerId"]);   // NULL = no manager = 0
            UserDAL.RoleId = ToInt(dt.Rows[0]["RoleId"]);
            UserDAL.EmailId = dt.Rows[0]["EmailId"].ToString();
            UserDAL.LoginName = dt.Rows[0]["LoginName"].ToString();
            UserDAL.Password = dt.Rows[0]["Password"].ToString();

            return UserDAL;
        }
        #endregion
        private static int ToInt(object value)
        {
            int result;
            return (value != null && int.TryParse(value.ToString(), out result)) ? result : 0;
        }
        #region GetUserDataTableByUserId
        public static DataTable GetUserDataTableByUserId(int UserId)
        {
            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            dt = CommonDB.GetDataTable("spr_GetUserByUserId", parameter);

            return dt;
        }
        #endregion

        #region GetCompanySecretary
        public static DataTable GetCompanySecretary(int MeetingId)
        {
            string CompanySecretary = string.Empty;

            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetCompanySecretary", parameter);
        }
        #endregion

        #region AddEditUser
        public static DataTable AddEditUser(UserDAL UserDAL)
        {
            // Step UD1a: @DepartmentIds only when the caller gives a list (UserMgr does so only when step 39 is installed)
            SqlParameter[] parameter = new SqlParameter[UserDAL.DepartmentIds != null ? 15 : 14];
            parameter[0] = new SqlParameter("@Code", UserDAL.Code);
            parameter[1] = new SqlParameter("@UserId", UserDAL.UserId);
            parameter[2] = new SqlParameter("@UserName", UserDAL.UserName);
            parameter[3] = new SqlParameter("@DepartmentId", UserDAL.DepartmentId);
            parameter[4] = new SqlParameter("@DesignationId", UserDAL.DesignationId);
            // No manager is stored as NULL. DBNull.Value, not null: a null value means "parameter not supplied".
            parameter[5] = new SqlParameter("@ManagerId", UserDAL.ManagerId <= 0 ? (object)DBNull.Value : UserDAL.ManagerId);
            parameter[6] = new SqlParameter("@RoleId", UserDAL.RoleId);
            parameter[7] = new SqlParameter("@EmailId", UserDAL.EmailId);
            parameter[8] = new SqlParameter("@LoginName", UserDAL.LoginName);
            parameter[9] = new SqlParameter("@Password", UserDAL.Password);
            parameter[10] = new SqlParameter("@CreatedOn", UserDAL.CreatedOn);
            parameter[11] = new SqlParameter("@CreatedBy", UserDAL.CreatedBy);
            parameter[12] = new SqlParameter("@UpdatedOn", UserDAL.UpdatedOn);
            parameter[13] = new SqlParameter("@UpdatedBy", UserDAL.UpdatedBy);

            if (UserDAL.DepartmentIds != null)
            {
                parameter[14] = new SqlParameter("@DepartmentIds", SqlDbType.VarChar, -1);
                parameter[14].Value = UserDAL.DepartmentIds;
            }

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-UserProtection-Stage1.sql)
            return CommonDB.GetDataTable("spr_AddEditUser", parameter);
        }
        #endregion

        #region HasUserHistory
        // Step UD1a: true when step 39 is installed (BMMS-Fix-UserHistory-Step39.sql): spr_AddEditUser has
        // @DepartmentIds and spr_GetUserDepartmentMap exists. Without it the page works as before.
        public static bool HasUserHistory()
        {
            DataTable dt = CommonDB.GetDataTableFromQuery(
                "SELECT CASE WHEN OBJECT_ID('dbo.spr_GetUserDepartmentMap', 'P') IS NOT NULL"
              + " AND EXISTS (SELECT 1 FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_AddEditUser') AND name = '@DepartmentIds')"
              + " THEN 1 ELSE 0 END AS n");
            return dt.Rows.Count > 0 && Convert.ToInt32(dt.Rows[0]["n"]) == 1;
        }
        #endregion

        #region GetUserDepartmentMap
        // Step UD1a: the open department mappings (UserId, DepartmentId, DepartmentName, IsHome, DepartmentActive),
        // home department first; UserId 0 = every user
        public static DataTable GetUserDepartmentMap(int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId <= 0 ? (object)DBNull.Value : UserId);

            return CommonDB.GetDataTable("spr_GetUserDepartmentMap", parameter);
        }
        #endregion

        #region DeleteUserByUserId
        public static DataTable DeleteUserByUserId(int UserId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@UserId", UserId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail
            return CommonDB.GetDataTable("spr_DeleteUserByUserId", parameter);
        }
        #endregion

        #region ResetPasswordByUserId
        public static int ResetPasswordByUserId(int UserId, string Password, int UpdatedBy)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@UserId", UserId);
            parameter[1] = new SqlParameter("@Password", Password);
            parameter[2] = new SqlParameter("@UpdatedBy", UpdatedBy);

            DataTable dtResult = CommonDB.GetDataTable("spr_ResetPasswordByUserId", parameter);

            // No row: the procedure from before BMMS-Fix-UserProtection-Stage1.sql, which has
            // already updated the password. Keeps login and Change Password working until it is run.
            if (dtResult.Rows.Count == 0)
                return 1;

            return Convert.ToInt32(dtResult.Rows[0]["Result"]);
        }
        #endregion

        #region CheckUserChange
        public static DataTable CheckUserChange(int ActingUserId, int TargetUserId, string Action, int NewRoleId)
        {
            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@TargetUserId", TargetUserId);
            parameter[2] = new SqlParameter("@Action", Action);
            parameter[3] = new SqlParameter("@NewRoleId", NewRoleId <= 0 ? (object)DBNull.Value : NewRoleId);

            // One row: Result, Reason, ReasonDetail
            return CommonDB.GetDataTable("spr_CheckUserChange", parameter);
        }
        #endregion

        #region GetUserListForUserPage
        public static DataTable GetUserListForUserPage(int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_GetUserListForUserPage", parameter);
        }
        #endregion

        #region LockUserByUserId
        // Retired: spr_LockUserByUserId raises error 50002 (BMMS-Fix-UserStatus-Stage2a.sql).
        // Use SetUserStatusByUserId, which applies the user protection rules.
        public static int LockUserByUserId(int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@UserId", UserId);

            return CommonDB.ExecuteProcedure("spr_LockUserByUserId", parameter); ;
        }
        #endregion
    }
    #endregion
    
}

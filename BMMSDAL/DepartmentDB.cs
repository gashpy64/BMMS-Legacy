using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region DepartmentDAL
    public class DepartmentDAL
    {
        #region Properties

        private string _Code;
        private int _DepartmentId;
        private string _DepartmentCode;
        private string _DepartmentName;
        private int _OrderNo;
        private int _StatusId;
        private DateTime _CreatedOn;
        private int _CreatedBy;
        private DateTime _UpdatedOn;
        private int _UpdatedBy;

        public string Code
        {
            get { return _Code; }
            set { _Code = value; }
        }
        public int DepartmentId
        {
            get { return _DepartmentId; }
            set { _DepartmentId = value; }
        }
        public string DepartmentCode
        {
            get { return _DepartmentCode; }
            set { _DepartmentCode = value; }
        }
        public string DepartmentName
        {
            get { return _DepartmentName; }
            set { _DepartmentName = value; }
        }
        public int OrderNo
        {
            get { return _OrderNo; }
            set { _OrderNo = value; }
        }
        public int StatusId
        {
            get { return _StatusId; }
            set { _StatusId = value; }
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

        #endregion
    }
    #endregion

    #region DepartmentDALList
    public class DepartmentDALList : List<DepartmentDAL>
    {
        #region DepartmentDALList
        public DepartmentDALList()
        {

        }
        #endregion
    }
    #endregion

    #region DepartmentDB
    public class DepartmentDB
    {

        #region GetDepartmentList
        public static DataTable GetDepartmentList(int StatusId)
        {
            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@StatusId", StatusId);

            return CommonDB.GetDataTable("spr_GetDepartment", parameter);;
        }
        #endregion

        #region GetDashboardDepartments
        // Step UN6b (BMMS-Fix-DashboardMeetings-Step42.sql): the departments of a Manager or a User, home first
        // (DepartmentId, DepartmentName, IsHome), read by the procedure from the acting user id. Reason 0 when
        // allowed, otherwise 8 (user missing or inactive) or 4 (another role), and then no rows.
        public static DataTable GetDashboardDepartments(int ActingUserId, out int Reason)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = result;
            parameter[2] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_GetDashboardDepartments", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            return dt;
        }
        #endregion

        #region GetManagerDepartments
        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): the departments of the acting Manager (fn_ManagerDepartments), home
        // first (DepartmentId, DepartmentName, IsHome, IsActive), read by the procedure from the acting user id. Reason 0
        // when allowed, otherwise 8 (user missing, inactive or the system account) or 4 (not a Manager), and then no rows.
        public static DataTable GetManagerDepartments(int ActingUserId, out int Reason)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = result;
            parameter[2] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_GetManagerDepartments", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            return dt;
        }
        #endregion

        #region GetNextDeptCode
        public static string GetNextDeptCode()
        {
            DataTable dt = new DataTable();
            dt = CommonDB.GetDataTable("spr_GetNextDeptCode", null);

            return dt.Rows[0]["NextDeptCode"].ToString();
        }
        #endregion

        #region GetDepartmentByDeptId
        public static DepartmentDAL GetDepartmentByDeptId(int DeptId)
        {
            DataTable dt = new DataTable();
            
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@DeptId", DeptId);

            dt = CommonDB.GetDataTable("spr_GetDepartmentByDeptId", parameter);

            DepartmentDAL deptDAL = new DepartmentDAL();
            deptDAL.DepartmentId = Convert.ToInt32(dt.Rows[0]["DepartmentId"].ToString());
            deptDAL.DepartmentCode = dt.Rows[0]["DepartmentCode"].ToString();
            deptDAL.DepartmentName = dt.Rows[0]["DepartmentName"].ToString();
            deptDAL.OrderNo = Convert.ToInt32(dt.Rows[0]["OrderNo"].ToString());
            deptDAL.StatusId = Convert.ToInt32(dt.Rows[0]["StatusId"].ToString());

            return deptDAL;
        }
        #endregion

        #region AddEditDepartment
        // Step GM1a (BMMS-Fix-GovernanceLog-Step56.sql): the acting user is passed and checked by the procedure (Reason 8
        // missing or inactive, 4 not an Admin; nothing saved); Result 1 when saved. Reason 0 when saved.
        // Step SX11 (BMMS-Fix-InactiveInUse-Step74.sql): ReasonDetail from the row the procedure returns (Reason 48:
        // '<number of users>|<the first five user names>'); "" when there is none.
        public static int AddEditDepartment(DepartmentDAL deptDAL, int ActingUserId, out int Reason, out string ReasonDetail)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[13];
            parameter[0] = new SqlParameter("@Code", deptDAL.Code);
            parameter[1] = new SqlParameter("@DepartmentId", deptDAL.DepartmentId);
            parameter[2] = new SqlParameter("@DepartmentCode", deptDAL.DepartmentCode);
            parameter[3] = new SqlParameter("@DepartmentName", deptDAL.DepartmentName);
            parameter[4] = new SqlParameter("@OrderNo", deptDAL.OrderNo);
            parameter[5] = new SqlParameter("@StatusId", deptDAL.StatusId);
            parameter[6] = new SqlParameter("@CreatedOn", deptDAL.CreatedOn);
            parameter[7] = new SqlParameter("@CreatedBy", deptDAL.CreatedBy);
            parameter[8] = new SqlParameter("@UpdatedOn", deptDAL.UpdatedOn);
            parameter[9] = new SqlParameter("@UpdatedBy", deptDAL.UpdatedBy);
            parameter[10] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[11] = result;
            parameter[12] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_AddEditDepartment", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            ReasonDetail = (dt != null && dt.Rows.Count > 0 && dt.Columns.Contains("ReasonDetail") && dt.Rows[0]["ReasonDetail"] != DBNull.Value)
                ? dt.Rows[0]["ReasonDetail"].ToString() : string.Empty;
            return Reason == 0 ? 1 : 0;
        }
        #endregion

        #region MoveDepartment
        // Step SX8 (BMMS-Fix-MasterOrder-Step72.sql): one department one place up ('U') or down ('D') in the Display
        // Order, past NeighbourId, the row the page showed next to it (0: none). One row Result, Reason, ReasonDetail
        // (Reason 8 or 4: refused; 44 already first / last; 45 the neighbour is another row now; 46 no longer exists).
        public static DataTable MoveDepartment(int DepartmentId, int NeighbourId, bool Up, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@DepartmentId", DepartmentId);
            parameter[1] = new SqlParameter("@NeighbourId", NeighbourId > 0 ? (object)NeighbourId : DBNull.Value);
            parameter[2] = new SqlParameter("@Direction", Up ? "U" : "D");
            parameter[3] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_MoveDepartment", parameter);
        }
        #endregion

        #region DeleteDepartmentByDeptId
        // Step SP3b3 (BMMS-Fix-MastersActingUser-Step66.sql): @ActingUserId, the session user; one row Result, Reason,
        // ReasonDetail (Reason 8 or 38: refused, 21: in use; nothing deleted).
        public static DataTable DeleteDepartmentByDeptId(int DeptId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@DeptId", DeptId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_DeleteDepartmentByDeptId", parameter);
        }
        #endregion

        #region DeleteDepartment
        // Step UD1a: the whole row, Result plus (with BMMS-Fix-UserHistory-Step39.sql) Reason and ReasonDetail
        // Step SP3b3 (BMMS-Fix-MastersActingUser-Step66.sql): @ActingUserId, the session user (Reason 8 or 38: refused)
        public static DataTable DeleteDepartment(int DeptId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@DeptId", DeptId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_DeleteDepartmentByDeptId", parameter);
        }
        #endregion
    }
    #endregion
    
}

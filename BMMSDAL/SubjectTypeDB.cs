using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region SubjectTypeDAL
    public class SubjectTypeDAL
    {
        #region Properties

        private string _Code;
        private int _SubjectTypeId;
        private string _SubjectTypeCode;
        private string _SubjectTypeName;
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
        public int SubjectTypeId
        {
            get { return _SubjectTypeId; }
            set { _SubjectTypeId = value; }
        }
        public string SubjectTypeCode
        {
            get { return _SubjectTypeCode; }
            set { _SubjectTypeCode = value; }
        }
        public string SubjectTypeName
        {
            get { return _SubjectTypeName; }
            set { _SubjectTypeName = value; }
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

    #region SubjectTypeDALList
    public class SubjectTypeDALList : List<SubjectTypeDAL>
    {
        #region SubjectTypeDALList
        public SubjectTypeDALList()
        {

        }
        #endregion
    }
    #endregion

    #region SubjectTypeDB
    public class SubjectTypeDB
    {

        #region GetSubjectTypeList
        public static DataTable GetSubjectTypeList()
        {
            return CommonDB.GetDataTable("spr_GetSubjectType", null);;
        }
        #endregion

        #region GetNextSubjectTypeCode
        public static string GetNextSubjectTypeCode()
        {
            DataTable dt = new DataTable();
            dt = CommonDB.GetDataTable("spr_GetNextSubjectTypeCode", null);

            return dt.Rows[0]["NextSubjectTypeCode"].ToString();
        }
        #endregion

        #region GetSubjectTypeBySubjectTypeId
        public static SubjectTypeDAL GetSubjectTypeBySubjectTypeId(int SubjectTypeId)
        {
            DataTable dt = new DataTable();
            
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@SubjectTypeId", SubjectTypeId);

            dt = CommonDB.GetDataTable("spr_GetSubjectTypeBySubjectTypeId", parameter);

            SubjectTypeDAL SubjectTypeDAL = new SubjectTypeDAL();
            SubjectTypeDAL.SubjectTypeId = Convert.ToInt32(dt.Rows[0]["SubjectTypeId"].ToString());
            SubjectTypeDAL.SubjectTypeCode = dt.Rows[0]["SubjectTypeCode"].ToString();
            SubjectTypeDAL.SubjectTypeName = dt.Rows[0]["SubjectTypeName"].ToString();
            SubjectTypeDAL.OrderNo = Convert.ToInt32(dt.Rows[0]["OrderNo"].ToString());
            SubjectTypeDAL.StatusId = Convert.ToInt32(dt.Rows[0]["StatusId"].ToString());

            return SubjectTypeDAL;
        }
        #endregion

        #region AddEditSubjectType
        // Step SP3b3 (BMMS-Fix-MastersActingUser-Step66.sql): one row Result, Reason, ReasonDetail. The acting user is
        // @CreatedBy (Save) / @UpdatedBy (Update), the session user; Reason 8 or 38 when refused, nothing saved.
        public static DataTable AddEditSubjectType(SubjectTypeDAL SubjectTypeDAL)
        {
            SqlParameter[] parameter = new SqlParameter[10];
            parameter[0] = new SqlParameter("@Code", SubjectTypeDAL.Code);
            parameter[1] = new SqlParameter("@SubjectTypeId", SubjectTypeDAL.SubjectTypeId);
            parameter[2] = new SqlParameter("@SubjectTypeCode", SubjectTypeDAL.SubjectTypeCode);
            parameter[3] = new SqlParameter("@SubjectTypeName", SubjectTypeDAL.SubjectTypeName);
            parameter[4] = new SqlParameter("@OrderNo", SubjectTypeDAL.OrderNo);
            parameter[5] = new SqlParameter("@StatusId", SubjectTypeDAL.StatusId);
            parameter[6] = new SqlParameter("@CreatedOn", SubjectTypeDAL.CreatedOn);
            parameter[7] = new SqlParameter("@CreatedBy", SubjectTypeDAL.CreatedBy);
            parameter[8] = new SqlParameter("@UpdatedOn", SubjectTypeDAL.UpdatedOn);
            parameter[9] = new SqlParameter("@UpdatedBy", SubjectTypeDAL.UpdatedBy);

            return CommonDB.GetDataTable("spr_AddEditSubjectType", parameter);
        }
        #endregion

        #region MoveSubjectType
        // Step SX8 (BMMS-Fix-MasterOrder-Step72.sql): one subject type one place up ('U') or down ('D') in the Display
        // Order, past NeighbourId, the row the page showed next to it (0: none). One row Result, Reason, ReasonDetail
        // (Reason 8 or 38: refused; 44 already first / last; 45 the neighbour is another row now; 46 no longer exists).
        public static DataTable MoveSubjectType(int SubjectTypeId, int NeighbourId, bool Up, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@SubjectTypeId", SubjectTypeId);
            parameter[1] = new SqlParameter("@NeighbourId", NeighbourId > 0 ? (object)NeighbourId : DBNull.Value);
            parameter[2] = new SqlParameter("@Direction", Up ? "U" : "D");
            parameter[3] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_MoveSubjectType", parameter);
        }
        #endregion

        #region DeleteSubjectTypeBySubjectTypeId
        // Step SP3b3 (BMMS-Fix-MastersActingUser-Step66.sql): @ActingUserId, the session user; one row Result, Reason,
        // ReasonDetail (Reason 8 or 38: refused, 21: in use; nothing deleted).
        public static DataTable DeleteSubjectTypeBySubjectTypeId(int SubjectTypeId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@SubjectTypeId", SubjectTypeId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_DeleteSubjectTypeBySubjectTypeId", parameter);
        }
        #endregion
    }
    #endregion
    
}

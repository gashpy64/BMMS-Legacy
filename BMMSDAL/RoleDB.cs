using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region RoleDAL
    public class RoleDAL
    {
        #region Properties

        private string _Code;
        private int _RoleId;
        private string _RoleCode;
        private string _RoleName;
        private string _RoleDescription;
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
        public int RoleId
        {
            get { return _RoleId; }
            set { _RoleId = value; }
        }
        public string RoleCode
        {
            get { return _RoleCode; }
            set { _RoleCode = value; }
        }
        public string RoleName
        {
            get { return _RoleName; }
            set { _RoleName = value; }
        }
        public string RoleDescription
        {
            get { return _RoleDescription; }
            set { _RoleDescription = value; }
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

    #region RoleDALList
    public class RoleDALList : List<RoleDAL>
    {
        #region RoleDALList
        public RoleDALList()
        {

        }
        #endregion
    }
    #endregion

    #region RoleDB
    public class RoleDB
    {

        #region GetRoleList
        public static DataTable GetRoleList()
        {
            return CommonDB.GetDataTable("spr_GetRole", null);;
        }
        #endregion

    }
    #endregion
    
}

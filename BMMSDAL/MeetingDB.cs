using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region MeetingDAL
    public class MeetingDAL
    {
        #region Properties

        private string _Code;
        private int _MeetingId;
        private string _MeetingNo;
        private int _CommitteeId;
        private string _Place;
        private string _Venue;
        private DateTime _MeetingDate;
        private string _MeetingTime;
        private DateTime _AgendaSubmissionDate;
        private string _MeetingColorCode;
        private DateTime _CreatedOn;
        private int _CreatedBy;
        private DateTime _UpdatedOn;
        private int _UpdatedBy;

        public string Code
        {
            get { return _Code; }
            set { _Code = value; }
        }
        public int MeetingId
        {
            get { return _MeetingId; }
            set { _MeetingId = value; }
        }
        public string MeetingNo
        {
            get { return _MeetingNo; }
            set { _MeetingNo = value; }
        }
        public int CommitteeId
        {
            get { return _CommitteeId; }
            set { _CommitteeId = value; }
        }
        public string Place
        {
            get { return _Place; }
            set { _Place = value; }
        }
        public string Venue
        {
            get { return _Venue; }
            set { _Venue = value; }
        }

        public DateTime MeetingDate
        {
            get { return _MeetingDate; }
            set { _MeetingDate = value; }
        }
        public string MeetingTime
        {
            get { return _MeetingTime; }
            set { _MeetingTime = value; }
        }
        public DateTime AgendaSubmissionDate
        {
            get { return _AgendaSubmissionDate; }
            set { _AgendaSubmissionDate = value; }
        }
        public string MeetingColorCode
        {
            get { return _MeetingColorCode; }
            set { _MeetingColorCode = value; }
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

    #region MeetingDALList
    public class MeetingDALList : List<MeetingDAL>
    {
        #region MeetingDALList
        public MeetingDALList()
        {

        }
        #endregion
    }
    #endregion

    #region MeetingDB
    public class MeetingDB
    {

        #region GetMeetingList
        public static DataTable GetMeetingList()
        {
            return CommonDB.GetDataTable("spr_GetMeeting", null); ;
        }
        #endregion

        #region GetScheduleMeet
        public static DataTable GetScheduleMeet(string Code)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@Code", Code);

            return CommonDB.GetDataTable("spr_GetScheduleMeet", parameter); ;
        }
        #endregion

        #region GetDashboardMeetings
        // Step UN6b (BMMS-Fix-DashboardMeetings-Step42.sql): the Dashboard's meeting list. The procedure reads the role
        // and the departments of the acting user from the database and checks the two filters against them
        // (CommitteeId 0 = all committees, DepartmentId 0 = all the user's departments). Reason 0 when allowed,
        // otherwise 8 (user missing or inactive) or 4 (role or filter not allowed), and then no rows.
        // StatisticsShown and ActingRoleCode come from the procedure, never from the session.
        // Step UN6c2a (BMMS-Fix-AgendaWaitingFor-Step44.sql): WaitingShown and the column WaitingForMe: for a Controller
        // and a Manager the items of a scheduled meeting that wait for this person's approval.
        public static DataTable GetDashboardMeetings(int ActingUserId, int CommitteeId, int DepartmentId,
            out int Reason, out bool StatisticsShown, out string ActingRoleCode, out bool WaitingShown)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;
            SqlParameter shown = new SqlParameter("@StatisticsShown", SqlDbType.Int);
            shown.Direction = ParameterDirection.Output;
            SqlParameter role = new SqlParameter("@ActingRoleCode", SqlDbType.VarChar, 50);
            role.Direction = ParameterDirection.Output;

            SqlParameter waiting = new SqlParameter("@WaitingShown", SqlDbType.Int);
            waiting.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[8];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[2] = new SqlParameter("@DepartmentId", DepartmentId);
            parameter[3] = result;
            parameter[4] = reason;
            parameter[5] = shown;
            parameter[6] = role;
            parameter[7] = waiting;

            DataTable dt = CommonDB.GetDataTable("spr_GetDashboardMeetings", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            StatisticsShown = Reason == 0 && shown.Value != null && shown.Value != DBNull.Value && Convert.ToInt32(shown.Value) == 1;
            WaitingShown = Reason == 0 && waiting.Value != null && waiting.Value != DBNull.Value && Convert.ToInt32(waiting.Value) == 1;
            ActingRoleCode = role.Value == null || role.Value == DBNull.Value ? string.Empty : role.Value.ToString();
            return dt;
        }
        #endregion

        #region GetMeetingByCommitteeId
        public static DataTable GetMeetingByCommitteeId(int CommitteeId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);

            return CommonDB.GetDataTable("spr_GetMeetingByCommitteeId", parameter); ;
        }
        #endregion

        #region GetMeetingListForMaster
        // Step MD1: the meetings of a committee for Meeting Master, with the use counts, IsPastMeeting and CanDelete
        // (spr_GetMeetingListForMaster, database step 68)
        public static DataTable GetMeetingListForMaster(int CommitteeId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);

            return CommonDB.GetDataTable("spr_GetMeetingListForMaster", parameter);
        }
        #endregion

        #region GetMeetingForController
        public static DataTable GetMeetingForController(int CommitteeId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);

            return CommonDB.GetDataTable("spr_GetMeetingForController", parameter); ;
        }
        #endregion

        #region GetMeetingForUsers
        public static DataTable GetMeetingForUsers(int CommitteeId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);

            return CommonDB.GetDataTable("spr_GetMeetingForUsers", parameter); ;
        }
        #endregion

        #region GetLastMeetingByCommitteeId
        public static DataTable GetLastMeetingByCommitteeId(int CommitteeId, int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[1] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetLastMeetingByCommitteeId", parameter); ;
        }
        #endregion

        #region GetMeetingFullMember
        public static DataTable GetMeetingFullMember(int MeetingId, int CommitteeId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@CommitteeId", CommitteeId);

            return CommonDB.GetDataTable("spr_GetMeetingFullMember", parameter); ;
        }
        #endregion

        #region GetNextMeetingNo
        public static string GetNextMeetingNo(int CommitteeId)
        {
            DataTable dt = new DataTable();
            
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);

            dt = CommonDB.GetDataTable("spr_GetNextMeetingNo", parameter);

            return dt.Rows[0]["NextMeetingNo"].ToString();
        }
        #endregion

        #region GetMeetingByMeetingId
        public static DataTable GetMeetingByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetMeetingByMeetingId", parameter);
        }
        #endregion

        #region GetMeetingByMeetingNoFromTo
        public static DataTable GetMeetingByMeetingNoFromTo(int CommitteeId, int MeetingIdFrom, int MeetingIdTo)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[1] = new SqlParameter("@MeetingIdFrom", MeetingIdFrom);
            parameter[2] = new SqlParameter("@MeetingIdTo", MeetingIdTo);

            return CommonDB.GetDataTable("spr_GetMeetingByMeetingNoFromTo", parameter);
        }
        #endregion

        #region GetMeetingByFromToDate
        public static DataTable GetMeetingByFromToDate(int CommitteeId, DateTime FromDate, DateTime ToDate)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[1] = new SqlParameter("@FromDate", FromDate);
            parameter[2] = new SqlParameter("@ToDate", ToDate);

            return CommonDB.GetDataTable("spr_GetMeetingByFromToDate", parameter);
        }
        #endregion

        #region GetMeetingChairman
        public static DataTable GetMeetingChairman(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetMeetingChairman", parameter);

        }
        #endregion

        #region AddEditMeeting
        public static DataTable AddEditMeeting(MeetingDAL MeetingDAL)
        {
            SqlParameter[] parameter = new SqlParameter[14];
            parameter[0] = new SqlParameter("@Code", MeetingDAL.Code);
            parameter[1] = new SqlParameter("@MeetingId", MeetingDAL.MeetingId);
            parameter[2] = new SqlParameter("@MeetingNo", MeetingDAL.MeetingNo);
            parameter[3] = new SqlParameter("@CommitteeId", MeetingDAL.CommitteeId);
            parameter[4] = new SqlParameter("@Place", MeetingDAL.Place);
            parameter[5] = new SqlParameter("@Venue", MeetingDAL.Venue);
            parameter[6] = new SqlParameter("@MeetingDate", MeetingDAL.MeetingDate);
            parameter[7] = new SqlParameter("@MeetingTime", MeetingDAL.MeetingTime);
            parameter[8] = new SqlParameter("@AgendaSubmissionDate", MeetingDAL.AgendaSubmissionDate);
            parameter[9] = new SqlParameter("@MeetingColorCode", MeetingDAL.MeetingColorCode);
            parameter[10] = new SqlParameter("@CreatedOn", MeetingDAL.CreatedOn);
            parameter[11] = new SqlParameter("@CreatedBy", MeetingDAL.CreatedBy);
            parameter[12] = new SqlParameter("@UpdatedOn", MeetingDAL.UpdatedOn);
            parameter[13] = new SqlParameter("@UpdatedBy", MeetingDAL.UpdatedBy);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            return CommonDB.GetDataTable("spr_AddEditMeeting", parameter);
        }
        #endregion

        #region UpdateMeetingChairman
        // Step SP3b2: ActingUserId, the session user (BMMS-Fix-ActingUser-Step65.sql; Controller only since BMMS-Fix-ControllerMasters-Step67.sql)
        public static DataTable UpdateMeetingChairman(int MeetingId, int CommitteeId, int ChairmanNameId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[4];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[2] = new SqlParameter("@ChairmanNameId", ChairmanNameId);
            parameter[3] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks.sql)
            return CommonDB.GetDataTable("spr_UpdateMeetingChairman", parameter);
        }
        #endregion

        #region GetMeetingStatusByMeetingId
        // AgendaStatus, MinutesStatus, IsHeld, IsMinutesFinalized; no row if the meeting does not exist
        public static DataTable GetMeetingStatusByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetMeetingStatusByMeetingId", parameter);
        }
        #endregion

        #region GetMeetingWorkflowState
        // IsNew, AgendaFinalized, AttendanceRecorded, MinutesTotal, MinutesUpdated; no row if the meeting
        // does not exist (BMMS-Fix-WorkflowOrder-Step23.sql)
        public static DataTable GetMeetingWorkflowState(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetMeetingWorkflowState", parameter);
        }
        #endregion

        #region GetMeetingEditLockByMeetingId
        // HasAttendance, HasAgenda; no row if the meeting does not exist (BMMS-Fix-MeetingLocks-Step16.sql)
        public static DataTable GetMeetingEditLockByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetMeetingEditLockByMeetingId", parameter);
        }
        #endregion

        #region DeleteMeetingByMeetingId
        // Step D1: Result, Reason, ReasonDetail (BMMS-Fix-MeetingDelete-D1.sql)
        // Step SP3b2: ActingUserId, the session user (BMMS-Fix-ActingUser-Step65.sql; Controller only since BMMS-Fix-ControllerMasters-Step67.sql)
        public static DataTable DeleteMeetingByMeetingId(int MeetingId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_DeleteMeetingByMeetingId", parameter);
        }
        #endregion
    }
    #endregion

}

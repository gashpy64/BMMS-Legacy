using System;
using System.Collections.Generic;
using System.Text;
using System.Data.SqlClient;
using System.Data;


namespace BMMSDAL
{
    #region AgendaDAL
    public class AgendaDAL
    {
        #region Properties

        private string _Code;
        private int _AgendaId;
        private string _AgendaNo;
        private string _SubjectNo;
        private int _CommitteeId;
        private int _MeetingId;
        private int _DepartmentId;
        private int _SubjectTypeId;
        private string _ShortText;
        private string _AgendaType;
        private string _AgendaText;
        private string _AgendaTextPath;
        private string _ProposedResolution;
        private string _FilePath;
        private string _MgrComments;
        private string _ControllerComments;
        private string _MgrApprovedStatus;
        private string _ControllerApprovedStatus;
        private string _CurrentStatus;
        private int _MgrApprovedBy;
        private DateTime _MgrApprovedDate;

        private DateTime _CreatedOn;
        private int _CreatedBy;
        private DateTime _UpdatedOn;
        private int _UpdatedBy;

        public string Code
        {
            get { return _Code; }
            set { _Code = value; }
        }
        public int AgendaId
        {
            get { return _AgendaId; }
            set { _AgendaId = value; }
        }
        public string AgendaNo
        {
            get { return _AgendaNo; }
            set { _AgendaNo = value; }
        }

        public string SubjectNo
        {
            get { return _SubjectNo; }
            set { _SubjectNo = value; }
        }
        public int CommitteeId
        {
            get { return _CommitteeId; }
            set { _CommitteeId = value; }
        }
        public int MeetingId
        {
            get { return _MeetingId; }
            set { _MeetingId = value; }
        }
        public int DepartmentId
        {
            get { return _DepartmentId; }
            set { _DepartmentId = value; }
        }
        public int SubjectTypeId
        {
            get { return _SubjectTypeId; }
            set { _SubjectTypeId = value; }
        }
        public string ShortText
        {
            get { return _ShortText; }
            set { _ShortText = value; }
        }
        public string AgendaType
        {
            get { return _AgendaType; }
            set { _AgendaType = value; }
        }
        public string AgendaText
        {
            get { return _AgendaText; }
            set { _AgendaText = value; }
        }
        public string AgendaTextPath
        {
            get { return _AgendaTextPath; }
            set { _AgendaTextPath = value; }
        }
        public string ProposedResolution
        {
            get { return _ProposedResolution; }
            set { _ProposedResolution = value; }
        }
        public string FilePath
        {
            get { return _FilePath; }
            set { _FilePath = value; }
        }
        public string MgrComments
        {
            get { return _MgrComments; }
            set { _MgrComments = value; }
        }
        public string ControllerComments
        {
            get { return _ControllerComments; }
            set { _ControllerComments = value; }
        }
        public string MgrApprovedStatus
        {
            get { return _MgrApprovedStatus; }
            set { _MgrApprovedStatus = value; }
        }
        public string ControllerApprovedStatus
        {
            get { return _ControllerApprovedStatus; }
            set { _ControllerApprovedStatus = value; }
        }
        public string CurrentStatus
        {
            get { return _CurrentStatus; }
            set { _CurrentStatus = value; }
        }
        public int MgrApprovedBy
        {
            get { return _MgrApprovedBy; }
            set { _MgrApprovedBy = value; }
        }
        public DateTime MgrApprovedDate
        {
            get { return _MgrApprovedDate; }
            set { _MgrApprovedDate = value; }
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

    #region AgendaDALList
    public class AgendaDALList : List<AgendaDAL>
    {
        #region AgendaDALList
        public AgendaDALList()
        {

        }
        #endregion
    }
    #endregion

    #region AgendaDB
    public class AgendaDB
    {

        #region GetAgendaByMeetingId
        public static DataTable GetAgendaByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_GetAgendaByMeetingId", parameter); ;
        }
        #endregion

        #region GetAgendaByMeetingIdDeptId
        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): @DepartmentId 0 = every item the user may see
        public static DataTable GetAgendaByMeetingIdDeptId(int MeetingId, int UserId, int DepartmentId)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@UserId", UserId);
            parameter[2] = new SqlParameter("@DepartmentId", DepartmentId);

            return CommonDB.GetDataTable("spr_GetAgendaByMeetingIdDeptId", parameter); ;
        }
        #endregion

        #region GetAgendaReport
        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): Agenda Summary and Agenda Details read spr_GetAgendaReport with the
        // acting user (before, the page built the query as SQL text). OrderBy 1: committee, meeting, subject number;
        // 2: department, meeting, subject number. The procedure reads the role and the Manager's departments in the
        // database: Reason 8 (acting user missing or inactive) or 4 (another role, or a department that is not his),
        // then no rows; 0 when allowed.
        // Step SX9 (BMMS-Fix-ReportSort-Step73.sql): only Controller-approved items with a Subject No; SortBy, inside each
        // meeting: 1 Agenda No, 2 Subject No, 3 Department, 4 Subject Type. Another value: Reason 47, no rows.
        public static DataTable GetAgendaReport(int ActingUserId, int CommitteeId, int DepartmentId, int MeetingNoSearch, int MeetingId,
            int FromMeetingId, int ToMeetingId, int SubjectNoSearch, int FromSubjectNo, int ToSubjectNo, int OrderBy, int SortBy, out int Reason)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[14];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[2] = new SqlParameter("@DepartmentId", DepartmentId);
            parameter[3] = new SqlParameter("@MeetingNoSearch", MeetingNoSearch);
            parameter[4] = new SqlParameter("@MeetingId", MeetingId);
            parameter[5] = new SqlParameter("@FromMeetingId", FromMeetingId);
            parameter[6] = new SqlParameter("@ToMeetingId", ToMeetingId);
            parameter[7] = new SqlParameter("@SubjectNoSearch", SubjectNoSearch);
            parameter[8] = new SqlParameter("@FromSubjectNo", FromSubjectNo);
            parameter[9] = new SqlParameter("@ToSubjectNo", ToSubjectNo);
            parameter[10] = new SqlParameter("@OrderBy", OrderBy);
            parameter[11] = new SqlParameter("@SortBy", SortBy);
            parameter[12] = result;
            parameter[13] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_GetAgendaReport", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            return dt;
        }
        #endregion


        #region GetAgendaApprovedByMeetingId
        public static DataTable GetAgendaApprovedByMeetingId(int MeetingId, int DepartmentId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@DepartmentId", DepartmentId);

            return CommonDB.GetDataTable("spr_GetAgendaApprovedByMeetingId", parameter); ;
        }
        #endregion

        #region GetAgendaBySubjectNo
        public static DataTable GetAgendaBySubjectNo(int MeetingId, int DepartmentId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@DepartmentId", DepartmentId);

            return CommonDB.GetDataTable("spr_GetAgendaBySubjectNo", parameter); ;
        }
        #endregion

        #region GetNextAgendaNo
        public static string GetNextAgendaNo(int CommitteeId, int MeetingId)
        {
            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[1] = new SqlParameter("@MeetingId", MeetingId);

            dt = CommonDB.GetDataTable("spr_GetNextAgendaNo", parameter);

            return dt.Rows[0]["NextAgendaNo"].ToString();
        }
        #endregion

        #region GetAgendaByAgendaId
        public static DataTable GetAgendaByAgendaId(int AgendaId)
        {
            DataTable dt = new DataTable();

            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@AgendaId", AgendaId);

            return CommonDB.GetDataTable("spr_GetAgendaByAgendaId", parameter);

        }
        #endregion

        #region SaveAgendaRow
        // Step ML1 (BMMS-Fix-UpdateMail-Step37.sql): an Update also asks the procedure for @ChangedFields, the
        // fields it changed. The returned row gets a column ChangedFields: the list ("" when nothing changed), or
        // DBNull for a new item (Save) and when step 37 is not installed (the procedure has no such parameter;
        // the Update is then saved as before and the page reports that the mail could not be sent).
        private static DataTable SaveAgendaRow(string ProcedureName, SqlParameter[] Parameters, string Code)
        {
            SqlParameter changedFields = null;
            if (Code == "Update" && HasChangedFieldsParameter(ProcedureName))
            {
                changedFields = new SqlParameter("@ChangedFields", SqlDbType.VarChar, 400);
                changedFields.Direction = ParameterDirection.Output;

                SqlParameter[] withOutput = new SqlParameter[Parameters.Length + 1];
                Parameters.CopyTo(withOutput, 0);
                withOutput[Parameters.Length] = changedFields;
                Parameters = withOutput;
            }

            DataTable dt = CommonDB.GetDataTable(ProcedureName, Parameters);

            dt.Columns.Add("ChangedFields", typeof(string));
            if (dt.Rows.Count > 0)
                dt.Rows[0]["ChangedFields"] = changedFields == null || changedFields.Value == null || changedFields.Value == DBNull.Value
                    ? (object)DBNull.Value : changedFields.Value.ToString();

            return dt;
        }

        // Step ML1: true when the procedure has the step 37 parameter @ChangedFields (ProcedureName is one of the
        // three fixed agenda procedure names, never user input)
        private static bool HasChangedFieldsParameter(string ProcedureName)
        {
            DataTable dt = CommonDB.GetDataTableFromQuery(
                "SELECT COUNT(*) AS n FROM sys.parameters WHERE object_id = OBJECT_ID('dbo." + ProcedureName + "') AND name = '@ChangedFields'");
            return dt.Rows.Count > 0 && Convert.ToInt32(dt.Rows[0]["n"]) > 0;
        }
        #endregion

        #region GetAgendaUpdateMailId
        // Step ML1: the addresses of the update mail (spr_GetAgendaUpdateMailId, step 37): the users the
        // refreshed alert is shown to, except the acting user; one column EmailId
        public static DataTable GetAgendaUpdateMailId(int AgendaId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@AgendaId", AgendaId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_GetAgendaUpdateMailId", parameter);
        }
        #endregion

        #region GetManagerItemCreationMailId
        // Step UD1d (BMMS-Fix-ManagerNewItem-Step59.sql): the Controllers' addresses for the Bcc of the "has been Created" mail
        // of a Manager's new item (the active Controllers other than the system account, with an address; one column
        // EmailId), read with the acting user. Reason 8 (missing or inactive) or 4 (a role other than Manager, or the
        // system account), then no rows; 0 when allowed.
        public static DataTable GetManagerItemCreationMailId(int ActingUserId, out int Reason)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = result;
            parameter[2] = reason;

            DataTable dt = CommonDB.GetDataTable("spr_GetManagerItemCreationMailId", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            return dt;
        }
        #endregion

        #region AddEditAgenda
        public static DataTable AddEditAgenda(AgendaDAL AgendaDAL, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[22];
            parameter[0] = new SqlParameter("@Code", AgendaDAL.Code);
            parameter[1] = new SqlParameter("@AgendaId", AgendaDAL.AgendaId);
            parameter[2] = new SqlParameter("@AgendaNo", AgendaDAL.AgendaNo);
            parameter[3] = new SqlParameter("@CommitteeId", AgendaDAL.CommitteeId);
            parameter[4] = new SqlParameter("@MeetingId", AgendaDAL.MeetingId);
            parameter[5] = new SqlParameter("@DepartmentId", AgendaDAL.DepartmentId);
            parameter[6] = new SqlParameter("@SubjectTypeId", AgendaDAL.SubjectTypeId);
            parameter[7] = new SqlParameter("@ShortText", AgendaDAL.ShortText);
            parameter[8] = new SqlParameter("@AgendaType", AgendaDAL.AgendaType);
            parameter[9] = new SqlParameter("@AgendaText", AgendaDAL.AgendaText);
            parameter[10] = new SqlParameter("@AgendaTextPath", AgendaDAL.AgendaTextPath);
            parameter[11] = new SqlParameter("@ProposedResolution", AgendaDAL.ProposedResolution);
            parameter[12] = new SqlParameter("@FilePath", AgendaDAL.FilePath);
            parameter[13] = new SqlParameter("@MgrComments", AgendaDAL.MgrComments);
            parameter[14] = new SqlParameter("@ControllerComments", AgendaDAL.ControllerComments);
            parameter[15] = new SqlParameter("@CurrentStatus", AgendaDAL.CurrentStatus);
            parameter[16] = new SqlParameter("@CreatedOn", AgendaDAL.CreatedOn);
            parameter[17] = new SqlParameter("@CreatedBy", AgendaDAL.CreatedBy);
            parameter[18] = new SqlParameter("@UpdatedOn", AgendaDAL.UpdatedOn);
            parameter[19] = new SqlParameter("@UpdatedBy", AgendaDAL.UpdatedBy);
            // Step N5: an empty Subject No is NULL, not '' (which the INT parameter turned into 0)
            parameter[20] = new SqlParameter("@SubjectNo", string.IsNullOrEmpty(AgendaDAL.SubjectNo) ? (object)DBNull.Value : AgendaDAL.SubjectNo);

            parameter[21] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            // Step ML1: plus ChangedFields on an Update (SaveAgendaRow)
            return SaveAgendaRow("spr_AddEditAgenda", parameter, AgendaDAL.Code);
        }
        #endregion

        #region AddEditAgendaByController
        public static DataTable AddEditAgendaByController(AgendaDAL AgendaDAL, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[22];
            parameter[0] = new SqlParameter("@Code", AgendaDAL.Code);
            parameter[1] = new SqlParameter("@AgendaId", AgendaDAL.AgendaId);
            parameter[2] = new SqlParameter("@AgendaNo", AgendaDAL.AgendaNo);
            parameter[3] = new SqlParameter("@CommitteeId", AgendaDAL.CommitteeId);
            parameter[4] = new SqlParameter("@MeetingId", AgendaDAL.MeetingId);
            parameter[5] = new SqlParameter("@DepartmentId", AgendaDAL.DepartmentId);
            parameter[6] = new SqlParameter("@SubjectTypeId", AgendaDAL.SubjectTypeId);
            parameter[7] = new SqlParameter("@ShortText", AgendaDAL.ShortText);
            parameter[8] = new SqlParameter("@AgendaType", AgendaDAL.AgendaType);
            parameter[9] = new SqlParameter("@AgendaText", AgendaDAL.AgendaText);
            parameter[10] = new SqlParameter("@AgendaTextPath", AgendaDAL.AgendaTextPath);
            parameter[11] = new SqlParameter("@ProposedResolution", AgendaDAL.ProposedResolution);
            parameter[12] = new SqlParameter("@FilePath", AgendaDAL.FilePath);
            parameter[13] = new SqlParameter("@MgrComments", AgendaDAL.MgrComments);
            parameter[14] = new SqlParameter("@ControllerComments", AgendaDAL.ControllerComments);
            parameter[15] = new SqlParameter("@CurrentStatus", AgendaDAL.CurrentStatus);
            parameter[16] = new SqlParameter("@CreatedOn", AgendaDAL.CreatedOn);
            parameter[17] = new SqlParameter("@CreatedBy", AgendaDAL.CreatedBy);
            parameter[18] = new SqlParameter("@UpdatedOn", AgendaDAL.UpdatedOn);
            parameter[19] = new SqlParameter("@UpdatedBy", AgendaDAL.UpdatedBy);
            // Step N5: an empty Subject No is NULL, not '' (which the INT parameter turned into 0)
            parameter[20] = new SqlParameter("@SubjectNo", string.IsNullOrEmpty(AgendaDAL.SubjectNo) ? (object)DBNull.Value : AgendaDAL.SubjectNo);

            parameter[21] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            // Step ML1: plus ChangedFields on an Update (SaveAgendaRow)
            return SaveAgendaRow("spr_AddEditAgendaByController", parameter, AgendaDAL.Code);
        }
        #endregion

        #region AddEditAgendaByManager
        public static DataTable AddEditAgendaByManager(AgendaDAL AgendaDAL, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[22];
            parameter[0] = new SqlParameter("@Code", AgendaDAL.Code);
            parameter[1] = new SqlParameter("@AgendaId", AgendaDAL.AgendaId);
            parameter[2] = new SqlParameter("@AgendaNo", AgendaDAL.AgendaNo);
            parameter[3] = new SqlParameter("@CommitteeId", AgendaDAL.CommitteeId);
            parameter[4] = new SqlParameter("@MeetingId", AgendaDAL.MeetingId);
            parameter[5] = new SqlParameter("@DepartmentId", AgendaDAL.DepartmentId);
            parameter[6] = new SqlParameter("@SubjectTypeId", AgendaDAL.SubjectTypeId);
            parameter[7] = new SqlParameter("@ShortText", AgendaDAL.ShortText);
            parameter[8] = new SqlParameter("@AgendaType", AgendaDAL.AgendaType);
            parameter[9] = new SqlParameter("@AgendaText", AgendaDAL.AgendaText);
            parameter[10] = new SqlParameter("@AgendaTextPath", AgendaDAL.AgendaTextPath);
            parameter[11] = new SqlParameter("@ProposedResolution", AgendaDAL.ProposedResolution);
            parameter[12] = new SqlParameter("@FilePath", AgendaDAL.FilePath);
            parameter[13] = new SqlParameter("@MgrComments", AgendaDAL.MgrComments);
            parameter[14] = new SqlParameter("@ControllerComments", AgendaDAL.ControllerComments);
            parameter[15] = new SqlParameter("@CurrentStatus", AgendaDAL.CurrentStatus);
            parameter[16] = new SqlParameter("@CreatedOn", AgendaDAL.CreatedOn);
            parameter[17] = new SqlParameter("@CreatedBy", AgendaDAL.CreatedBy);
            parameter[18] = new SqlParameter("@UpdatedOn", AgendaDAL.UpdatedOn);
            parameter[19] = new SqlParameter("@UpdatedBy", AgendaDAL.UpdatedBy);
            // Step N5: an empty Subject No is NULL, not '' (which the INT parameter turned into 0)
            parameter[20] = new SqlParameter("@SubjectNo", string.IsNullOrEmpty(AgendaDAL.SubjectNo) ? (object)DBNull.Value : AgendaDAL.SubjectNo);

            parameter[21] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            // Step ML1: plus ChangedFields on an Update (SaveAgendaRow)
            return SaveAgendaRow("spr_AddEditAgendaByManager", parameter, AgendaDAL.Code);
        }
        #endregion

        #region DeleteAgendaByAgendaId
        public static DataTable DeleteAgendaByAgendaId(int AgendaId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@AgendaId", AgendaId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            return CommonDB.GetDataTable("spr_DeleteAgendaByAgendaId", parameter);
        }
        #endregion

        #region UpdateAgendaByAgendaId
        public static DataTable UpdateAgendaByAgendaId(AgendaDAL AgendaDAL)  //int AgendaId, string MgrComments, string ControllerComments, string MgrApprovedStatus, string ControllerApprovedStatus, int UpdatedBy)
        {
            SqlParameter[] parameter = new SqlParameter[8];
            parameter[0] = new SqlParameter("@AgendaId", AgendaDAL.AgendaId);
            parameter[1] = new SqlParameter("@ShortText", AgendaDAL.ShortText);
            parameter[2] = new SqlParameter("@ProposedResolution", AgendaDAL.ProposedResolution);
            parameter[3] = new SqlParameter("@MgrComments", AgendaDAL.MgrComments);
            parameter[4] = new SqlParameter("@ControllerComments", AgendaDAL.ControllerComments);
            parameter[5] = new SqlParameter("@MgrApprovedStatus", AgendaDAL.MgrApprovedStatus);
            parameter[6] = new SqlParameter("@ControllerApprovedStatus", AgendaDAL.ControllerApprovedStatus);
            parameter[7] = new SqlParameter("@UpdatedBy", AgendaDAL.UpdatedBy);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            return CommonDB.GetDataTable("spr_UpdateAgendaByAgendaId", parameter);
        }
        #endregion

        #region GetAgendaApprovalState
        // Step UN6c2a (BMMS-Fix-AgendaWaitingFor-Step44.sql): what the acting user may do with one agenda item, from
        // the one rule of the database (fn_AgendaWaitingFor): the Agenda Alert panel shows Approve and Reject from this
        // answer. AgendaOpen: the meeting's agenda is still Open. DateOpen: the meeting date has not passed, by the
        // DATABASE server's date. Reason 0 when answered; 12 (the system account), 8 (user missing or inactive) or 4
        // (the item does not exist), and then every flag is false.
        public static int GetAgendaApprovalState(int ActingUserId, int AgendaId, out bool CanApprove, out bool CanReject,
            out bool AgendaOpen, out bool DateOpen)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;
            SqlParameter canApprove = new SqlParameter("@CanApprove", SqlDbType.Int);
            canApprove.Direction = ParameterDirection.Output;
            SqlParameter canReject = new SqlParameter("@CanReject", SqlDbType.Int);
            canReject.Direction = ParameterDirection.Output;
            SqlParameter agendaOpen = new SqlParameter("@AgendaOpen", SqlDbType.Int);
            agendaOpen.Direction = ParameterDirection.Output;
            SqlParameter dateOpen = new SqlParameter("@DateOpen", SqlDbType.Int);
            dateOpen.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[8];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@AgendaId", AgendaId);
            parameter[2] = result;
            parameter[3] = reason;
            parameter[4] = canApprove;
            parameter[5] = canReject;
            parameter[6] = agendaOpen;
            parameter[7] = dateOpen;

            CommonDB.ExecuteProcedure("spr_GetAgendaApprovalState", parameter);
            int Reason = MinutesDB.RefusalReason(result, reason);
            CanApprove = Reason == 0 && IsOne(canApprove);
            CanReject = Reason == 0 && IsOne(canReject);
            AgendaOpen = Reason == 0 && IsOne(agendaOpen);
            DateOpen = Reason == 0 && IsOne(dateOpen);
            return Reason;
        }

        private static bool IsOne(SqlParameter Parameter)
        {
            return Parameter.Value != null && Parameter.Value != DBNull.Value && Convert.ToInt32(Parameter.Value) == 1;
        }
        #endregion

        #region GetDashboardApprovals
        // Step UN6c2a (step 44): the Dashboard's My approvals panel: the items that wait for the acting user's approval
        // (a Controller: at AMA; a Manager: at AC and routed to him), of meetings whose agenda is open and whose date
        // has not passed, newest meeting first, one page of 10. CommitteeId 0 = every committee, DepartmentId 0 = no
        // department filter (a Manager's own department otherwise). Reason 0 when allowed; 12, 8 or 4 (a role without
        // the panel, a filter that is not allowed, a page below 1), and then no rows.
        public static DataTable GetDashboardApprovals(int ActingUserId, int CommitteeId, int DepartmentId, int PageNo,
            out int Reason, out int TotalRows, out int PageShown)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;
            SqlParameter total = new SqlParameter("@TotalRows", SqlDbType.Int);
            total.Direction = ParameterDirection.Output;
            SqlParameter page = new SqlParameter("@PageShown", SqlDbType.Int);
            page.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[8];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[2] = new SqlParameter("@DepartmentId", DepartmentId);
            parameter[3] = new SqlParameter("@PageNo", PageNo);
            parameter[4] = result;
            parameter[5] = reason;
            parameter[6] = total;
            parameter[7] = page;

            DataTable dt = CommonDB.GetDataTable("spr_GetDashboardApprovals", parameter);
            Reason = MinutesDB.RefusalReason(result, reason);
            TotalRows = total.Value == null || total.Value == DBNull.Value ? 0 : Convert.ToInt32(total.Value);
            PageShown = page.Value == null || page.Value == DBNull.Value ? 1 : Convert.ToInt32(page.Value);
            return dt;
        }
        #endregion

        #region GetDashboardSummary
        // Step UN6c2b (BMMS-Fix-DashboardSummary-Step45.sql): the two summary cards of the Dashboard, the items of
        // scheduled meetings in progress and rejected (fn_AgendaStatusGroup), for the Committee and Department filters
        // chosen. Reason 0 when allowed, with both counts; 12, 8 or 4 (a role without the cards: Executive, Admin;
        // a committee that is not active; a department outside the scope), and then both counts null.
        public static int GetDashboardSummary(int ActingUserId, int CommitteeId, int DepartmentId, out int? InProgress, out int? Rejected)
        {
            SqlParameter result = new SqlParameter("@Result", SqlDbType.Int);
            result.Direction = ParameterDirection.Output;
            SqlParameter reason = new SqlParameter("@Reason", SqlDbType.Int);
            reason.Direction = ParameterDirection.Output;
            SqlParameter inProgress = new SqlParameter("@InProgress", SqlDbType.Int);
            inProgress.Direction = ParameterDirection.Output;
            SqlParameter rejected = new SqlParameter("@Rejected", SqlDbType.Int);
            rejected.Direction = ParameterDirection.Output;

            SqlParameter[] parameter = new SqlParameter[7];
            parameter[0] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[1] = new SqlParameter("@CommitteeId", CommitteeId);
            parameter[2] = new SqlParameter("@DepartmentId", DepartmentId);
            parameter[3] = result;
            parameter[4] = reason;
            parameter[5] = inProgress;
            parameter[6] = rejected;

            CommonDB.ExecuteProcedure("spr_GetDashboardSummary", parameter);
            int Reason = MinutesDB.RefusalReason(result, reason);
            InProgress = Reason == 0 && inProgress.Value != null && inProgress.Value != DBNull.Value ? (int?)Convert.ToInt32(inProgress.Value) : null;
            Rejected = Reason == 0 && rejected.Value != null && rejected.Value != DBNull.Value ? (int?)Convert.ToInt32(rejected.Value) : null;
            return Reason;
        }
        #endregion

        #region UpdateAgendaShortText
        public static DataTable UpdateAgendaShortText(AgendaDAL AgendaDAL)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@AgendaId", AgendaDAL.AgendaId);
            parameter[1] = new SqlParameter("@ShortText", AgendaDAL.ShortText);
            parameter[2] = new SqlParameter("@UpdatedBy", AgendaDAL.UpdatedBy);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            return CommonDB.GetDataTable("spr_UpdateAgendaShortText", parameter);
        }
        #endregion

        #region AgendaFinalizeByMeetingId
        // Step SP3b2: ActingUserId, the session user (BMMS-Fix-ActingUser-Step65.sql: an active Controller only)
        // Step SX7 (BMMS-Fix-ProcedureFixes-Step71.sql): all or nothing. ShownPendingIds and ShownApprovedIds are the
        // item ids the page showed (digits and commas; "" = none shown, null = not passed); RejectedIds the items the
        // procedure rejected in the same transaction ("" when none or refused).
        public static DataTable AgendaFinalizeByMeetingId(int MeetingId, int ActingUserId, string ShownPendingIds, string ShownApprovedIds, out string RejectedIds)
        {
            SqlParameter[] parameter = new SqlParameter[5];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);
            parameter[2] = new SqlParameter("@ShownPendingIds", SqlDbType.VarChar, -1);
            parameter[2].Value = ShownPendingIds == null ? (object)DBNull.Value : ShownPendingIds;
            parameter[3] = new SqlParameter("@ShownApprovedIds", SqlDbType.VarChar, -1);
            parameter[3].Value = ShownApprovedIds == null ? (object)DBNull.Value : ShownApprovedIds;
            parameter[4] = new SqlParameter("@RejectedIds", SqlDbType.VarChar, -1);
            parameter[4].Direction = ParameterDirection.Output;

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks.sql)
            DataTable dt = CommonDB.GetDataTable("spr_AgendaFinalizeByMeetingId", parameter);

            RejectedIds = parameter[4].Value == null || parameter[4].Value == DBNull.Value ? string.Empty : parameter[4].Value.ToString();
            return dt;
        }
        #endregion

        #region GenerateSubjectNoByMeetingId
        public static int GenerateSubjectNoByMeetingId(int MeetingId, int AgendaId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@AgendaId", AgendaId);

            return CommonDB.ExecuteProcedure("spr_GenerateSubjectNoByMeetingId", parameter); ;
        }
        #endregion

        #region UpdateSubjectNoByAgendaId
        public static DataTable UpdateSubjectNoByAgendaId(int AgendaId, int SubjectNo, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[3];
            parameter[0] = new SqlParameter("@AgendaId", AgendaId);
            parameter[1] = new SqlParameter("@SubjectNo", SubjectNo);
            parameter[2] = new SqlParameter("@ActingUserId", ActingUserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks-Step16.sql)
            return CommonDB.GetDataTable("spr_UpdateSubjectNoByAgendaId", parameter);
        }
        #endregion

        #region GetAgendaCreationMailId
        // The creator's route and the Bcc of the "agenda created" mail: Route, ManagerName,
        // ActiveControllers, EmailId; at least one row (BMMS-Fix-AgendaRouting-Step20.sql)
        // Step UD1b (BMMS-Fix-DepartmentApprovers-Step53.sql): the route of a new item of DepartmentId; also
        // DepartmentManagers, RouteNote and DepartmentName
        public static DataTable GetAgendaCreationMailId(int UserId, int DepartmentId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@UserId", UserId);
            parameter[1] = new SqlParameter("@DepartmentId", DepartmentId);

            return CommonDB.GetDataTable("spr_GetAgendaCreationMailId", parameter);
        }
        #endregion

        #region GetAgendaLockByMeetingId
        // One row: AllowChange, Reason, ReasonDetail - may the acting user add / edit / delete
        // agenda items of the meeting (BMMS-Fix-MeetingLocks-Step16.sql)
        public static DataTable GetAgendaLockByMeetingId(int MeetingId, int ActingUserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@ActingUserId", ActingUserId);

            return CommonDB.GetDataTable("spr_GetAgendaLockByMeetingId", parameter);
        }
        #endregion

        #region MinutesFinalizeByMeetingId
        public static DataTable MinutesFinalizeByMeetingId(int MeetingId, int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@UserId", UserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks.sql)
            return CommonDB.GetDataTable("spr_MinutesFinalizeByMeetingId", parameter);
        }
        #endregion

        #region MinutesConfirmByMeetingId
        public static DataTable MinutesConfirmByMeetingId(int MeetingId, int UserId)
        {
            SqlParameter[] parameter = new SqlParameter[2];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);
            parameter[1] = new SqlParameter("@UserId", UserId);

            // One row: Result, Reason, ReasonDetail (BMMS-Fix-MeetingLocks.sql)
            return CommonDB.GetDataTable("spr_MinutesConfirmByMeetingId", parameter);
        }
        #endregion

        #region CheckAgendaFinalizeByMeetingId
        public static DataTable CheckAgendaFinalizeByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckAgendaFinalizeByMeetingId", parameter); ;
        }
        #endregion

        #region CheckAgendaByMeetingId
        public static DataTable CheckAgendaByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckAgendaByMeetingId", parameter); ;
        }
        #endregion

        #region CheckMinutesByMeetingId
        public static DataTable CheckMinutesByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckMinutesByMeetingId", parameter); ;
        }
        #endregion

        #region CheckAgendaApprovedByMeetingId
        public static DataTable CheckAgendaApprovedByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckAgendaApprovedByMeetingId", parameter); ;
        }
        #endregion

        #region CheckSubjectNoByMeetingId
        public static DataTable CheckSubjectNoByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckSubjectNoByMeetingId", parameter); ;
        }
        #endregion

        #region CheckMinutesFinalizeByMeetingId
        public static DataTable CheckMinutesFinalizeByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckMinutesFinalizeByMeetingId", parameter); ;
        }
        #endregion

        #region CheckMinutesConfirmByMeetingId
        public static DataTable CheckMinutesConfirmByMeetingId(int MeetingId)
        {
            SqlParameter[] parameter = new SqlParameter[1];
            parameter[0] = new SqlParameter("@MeetingId", MeetingId);

            return CommonDB.GetDataTable("spr_CheckMinutesConfirmByMeetingId", parameter); ;
        }
        #endregion

    }
    #endregion

}

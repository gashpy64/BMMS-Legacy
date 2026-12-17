using System;
using System.Collections.Generic;
using System.Text;
using System.Data;
using BMMSDAL;

namespace BMMSBAL
{
    #region AgendaBAL
    public class AgendaBAL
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

    #region AgendaBALList
    public class AgendaBALList : List<AgendaBAL>
    {
        #region public AgendaBALList()
        public AgendaBALList()
        {

        }
        #endregion
    }
    #endregion

    #region AgendaMgr
    public class AgendaMgr
    {

        #region GetAgendaByMeetingId
        public static DataTable GetAgendaByMeetingId(int MeetingId)
        {
            return AgendaDB.GetAgendaByMeetingId(MeetingId);
        }
        #endregion

        #region GetAgendaByMeetingIdDeptId
        // Step UD1c (BMMS-Fix-ManagerScope-Step54.sql): DepartmentId 0 = every item the user may see (a Manager's
        // "All my departments"); otherwise only that department's items. The Manager's departments are read in the
        // database (fn_ManagerDepartments), never from the page.
        public static DataTable GetAgendaByMeetingIdDeptId(int MeetingId, int UserId, int DepartmentId)
        {
            return AgendaDB.GetAgendaByMeetingIdDeptId(MeetingId, UserId, DepartmentId);
        }
        #endregion

        #region GetAgendaApprovedByMeetingId
        public static DataTable GetAgendaApprovedByMeetingId(int MeetingId, int DepartmentId)
        {
            return AgendaDB.GetAgendaApprovedByMeetingId(MeetingId, DepartmentId);
        }
        #endregion


        #region GetAgendaBySubjectNo
        public static DataTable GetAgendaBySubjectNo(int MeetingId, int DepartmentId)
        {
            return AgendaDB.GetAgendaBySubjectNo(MeetingId, DepartmentId);
        }
        #endregion

        #region GetNextAgendaNo
        public static string GetNextAgendaNo(int CommitteeId, int MeetingId)
        {
            return AgendaDB.GetNextAgendaNo(CommitteeId, MeetingId);
        }
        #endregion

        #region GetAgendaByAgendaId
        public static DataTable GetAgendaByAgendaId(int AgendaId)
        {
            return AgendaDB.GetAgendaByAgendaId(AgendaId);
        }
        #endregion

        #region SubjectNoText (step SX3, A1)
        /// <summary>
        /// Step SX3 (A1): the Subject No as the pages and the agenda mails show it. An item without a number (NULL, blank,
        /// or the 0 that older data holds) shows blank, never 0; any other value is shown trimmed. Plain text: the caller
        /// encodes it. The stored value is not changed.
        /// </summary>
        public static string SubjectNoText(object value)
        {
            if (value == null || value == DBNull.Value)
                return string.Empty;
            string text = Convert.ToString(value).Trim();
            int number;
            if (int.TryParse(text, out number) && number == 0)
                return string.Empty;
            return text;
        }
        #endregion

        #region Comment captions (step UN4)
        /// <summary>Caption of the Manager's comment (Agenda Entry, Dashboard).</summary>
        public const string ManagerCommentLabel = "Manager's comment";

        /// <summary>Caption of the Controller's comment (Agenda Entry, Dashboard).</summary>
        public const string ControllerCommentLabel = "Controller's comment";

        /// <summary>Date and time of a comment, as System Settings shows "Last changed by ... on ...".</summary>
        public const string CommentDateFormat = "dd-MMM-yyyy HH:mm";

        /// <summary>
        /// Step UN4: who wrote an agenda comment and when, for its caption, for example "Venkat, 11-Oct-2026 16:49".
        /// The values are Agenda.MgrApprovedBy / MgrApprovedDate or ControllerApprovedBy / ControllerApprovedDate:
        /// whoever last saved the comment or recorded the decision (step 35). The name alone (Common.UserCaptionName),
        /// " (inactive)" for an inactive account, "(unknown user)" for an id with no user row. Empty for a comment
        /// saved before step 35 (no who and no when): the caption then shows its label alone. Plain text: the page
        /// encodes it.
        /// </summary>
        public static string CommentAuthor(object ById, object On)
        {
            string who = string.Empty;
            int userId;
            if (ById != null && ById != DBNull.Value && int.TryParse(Convert.ToString(ById), out userId) && userId > 0)
            {
                DataTable dtUser = UserMgr.GetUserDataTableByUserId(userId);
                if (dtUser.Rows.Count > 0)
                {
                    DataRow user = dtUser.Rows[0];
                    // AccountStatus 1 = active (UserStatus-Stage2a); a row without the value counts as active
                    bool isActive = !dtUser.Columns.Contains("AccountStatus") || user["AccountStatus"] == DBNull.Value
                        || Convert.ToInt32(user["AccountStatus"]) == 1;
                    who = Common.UserCaptionName(Convert.ToString(user["UserName"]), Convert.ToString(user["LoginName"]), isActive);
                }

                if (who.Trim().Length == 0)
                    who = UserMgr.UnknownUserText;
            }

            string when = string.Empty;
            if (On != null && On != DBNull.Value)
                when = Convert.ToDateTime(On).ToString(CommentDateFormat, System.Globalization.CultureInfo.InvariantCulture);

            if (who.Length > 0 && when.Length > 0)
                return who + ", " + when;

            return who + when;
        }

        /// <summary>Step UN4: the whole caption on one line, "Manager's comment: Venkat, 11-Oct-2026 16:49", or the label alone.</summary>
        public static string CommentCaption(string Label, string Author)
        {
            return string.IsNullOrEmpty(Author) ? Label : Label + ": " + Author;
        }
        #endregion

        #region AddEditAgenda
        // acting user = the logged-in user; the procedure reads the role from the database
        public MeetingChangeResult AddEditAgenda(AgendaBAL agendaBAL, int ActingUserId)
        {
            AgendaDAL agendaDAL = new AgendaDAL();
            agendaDAL.Code = agendaBAL.Code;
            agendaDAL.AgendaId = agendaBAL.AgendaId;
            agendaDAL.AgendaNo = agendaBAL.AgendaNo;
            agendaDAL.CommitteeId = agendaBAL.CommitteeId;
            agendaDAL.MeetingId = agendaBAL.MeetingId;
            agendaDAL.DepartmentId = agendaBAL.DepartmentId;
            agendaDAL.SubjectTypeId = agendaBAL.SubjectTypeId;
            agendaDAL.ShortText = agendaBAL.ShortText;
            agendaDAL.AgendaType = agendaBAL.AgendaType;
            agendaDAL.AgendaText = HtmlCleaner.Clean(agendaBAL.AgendaText);   // step A1a
            agendaDAL.AgendaTextPath = agendaBAL.AgendaTextPath;
            agendaDAL.ProposedResolution = HtmlCleaner.Clean(agendaBAL.ProposedResolution);   // step A1a
            agendaDAL.FilePath = agendaBAL.FilePath;
            agendaDAL.MgrComments = HtmlCleaner.Clean(agendaBAL.MgrComments);   // step A1a
            agendaDAL.ControllerComments = HtmlCleaner.Clean(agendaBAL.ControllerComments);   // step A1a
            agendaDAL.CurrentStatus = agendaBAL.CurrentStatus;
            agendaDAL.CreatedOn = agendaBAL.CreatedOn;
            agendaDAL.CreatedBy = agendaBAL.CreatedBy;
            agendaDAL.UpdatedOn = agendaBAL.UpdatedOn;
            agendaDAL.UpdatedBy = agendaBAL.UpdatedBy;
            agendaDAL.SubjectNo = agendaBAL.SubjectNo;

            return MeetingChangeResult.FromTable(AgendaDB.AddEditAgenda(agendaDAL, ActingUserId));
        }
        #endregion

        #region AddEditAgendaByController
        // acting user = the logged-in user; the procedure reads the role from the database
        public MeetingChangeResult AddEditAgendaByController(AgendaBAL agendaBAL, int ActingUserId)
        {
            AgendaDAL agendaDAL = new AgendaDAL();
            agendaDAL.Code = agendaBAL.Code;
            agendaDAL.AgendaId = agendaBAL.AgendaId;
            agendaDAL.AgendaNo = agendaBAL.AgendaNo;
            agendaDAL.CommitteeId = agendaBAL.CommitteeId;
            agendaDAL.MeetingId = agendaBAL.MeetingId;
            agendaDAL.DepartmentId = agendaBAL.DepartmentId;
            agendaDAL.SubjectTypeId = agendaBAL.SubjectTypeId;
            agendaDAL.ShortText = agendaBAL.ShortText;
            agendaDAL.AgendaType = agendaBAL.AgendaType;
            agendaDAL.AgendaText = HtmlCleaner.Clean(agendaBAL.AgendaText);   // step A1a
            agendaDAL.AgendaTextPath = agendaBAL.AgendaTextPath;
            agendaDAL.ProposedResolution = HtmlCleaner.Clean(agendaBAL.ProposedResolution);   // step A1a
            agendaDAL.FilePath = agendaBAL.FilePath;
            agendaDAL.MgrComments = HtmlCleaner.Clean(agendaBAL.MgrComments);   // step A1a
            agendaDAL.ControllerComments = HtmlCleaner.Clean(agendaBAL.ControllerComments);   // step A1a
            agendaDAL.CurrentStatus = agendaBAL.CurrentStatus;
            agendaDAL.CreatedOn = agendaBAL.CreatedOn;
            agendaDAL.CreatedBy = agendaBAL.CreatedBy;
            agendaDAL.UpdatedOn = agendaBAL.UpdatedOn;
            agendaDAL.UpdatedBy = agendaBAL.UpdatedBy;
            agendaDAL.SubjectNo = agendaBAL.SubjectNo;

            return MeetingChangeResult.FromTable(AgendaDB.AddEditAgendaByController(agendaDAL, ActingUserId));
        }
        #endregion

        #region AddEditAgendaByManager
        // acting user = the logged-in user; the procedure reads the role from the database
        public MeetingChangeResult AddEditAgendaByManager(AgendaBAL agendaBAL, int ActingUserId)
        {
            AgendaDAL agendaDAL = new AgendaDAL();
            agendaDAL.Code = agendaBAL.Code;
            agendaDAL.AgendaId = agendaBAL.AgendaId;
            agendaDAL.AgendaNo = agendaBAL.AgendaNo;
            agendaDAL.CommitteeId = agendaBAL.CommitteeId;
            agendaDAL.MeetingId = agendaBAL.MeetingId;
            agendaDAL.DepartmentId = agendaBAL.DepartmentId;
            agendaDAL.SubjectTypeId = agendaBAL.SubjectTypeId;
            agendaDAL.ShortText = agendaBAL.ShortText;
            agendaDAL.AgendaType = agendaBAL.AgendaType;
            agendaDAL.AgendaText = HtmlCleaner.Clean(agendaBAL.AgendaText);   // step A1a
            agendaDAL.AgendaTextPath = agendaBAL.AgendaTextPath;
            agendaDAL.ProposedResolution = HtmlCleaner.Clean(agendaBAL.ProposedResolution);   // step A1a
            agendaDAL.FilePath = agendaBAL.FilePath;
            agendaDAL.MgrComments = HtmlCleaner.Clean(agendaBAL.MgrComments);   // step A1a
            agendaDAL.ControllerComments = HtmlCleaner.Clean(agendaBAL.ControllerComments);   // step A1a
            agendaDAL.CurrentStatus = agendaBAL.CurrentStatus;
            agendaDAL.CreatedOn = agendaBAL.CreatedOn;
            agendaDAL.CreatedBy = agendaBAL.CreatedBy;
            agendaDAL.UpdatedOn = agendaBAL.UpdatedOn;
            agendaDAL.UpdatedBy = agendaBAL.UpdatedBy;
            agendaDAL.SubjectNo = agendaBAL.SubjectNo;

            return MeetingChangeResult.FromTable(AgendaDB.AddEditAgendaByManager(agendaDAL, ActingUserId));
        }
        #endregion

        #region GetAgendaUpdateMailId
        // Step ML1: the addresses of the update mail, separated by ", " (empty when nobody has an address)
        public static string GetAgendaUpdateMailId(int AgendaId, int ActingUserId)
        {
            DataTable dt = AgendaDB.GetAgendaUpdateMailId(AgendaId, ActingUserId);

            string mailIds = string.Empty;
            foreach (DataRow row in dt.Rows)
            {
                string emailId = row["EmailId"].ToString().Trim();
                if (emailId != string.Empty)
                    mailIds += (mailIds == string.Empty ? "" : ", ") + emailId;
            }
            return mailIds;
        }
        #endregion

        #region GetManagerItemCreationMailId
        // Step UD1d (BMMS-Fix-ManagerNewItem-Step59.sql): the active Controllers' addresses for the Bcc of the "has been
        // Created" mail of a Manager's new item. Reason 0 when allowed; 8 or 4 when refused (then the list is empty).
        public static List<string> GetManagerItemCreationMailId(int ActingUserId, out int Reason)
        {
            DataTable dt = AgendaDB.GetManagerItemCreationMailId(ActingUserId, out Reason);

            List<string> mailIds = new List<string>();
            if (Reason == 0 && dt != null)
            {
                foreach (DataRow row in dt.Rows)
                {
                    string emailId = row["EmailId"].ToString().Trim();
                    if (emailId != string.Empty)
                        mailIds.Add(emailId);
                }
            }
            return mailIds;
        }
        #endregion

        #region DeleteAgendaByAgendaId
        public static MeetingChangeResult DeleteAgendaByAgendaId(int AgendaId, int ActingUserId)
        {
            return MeetingChangeResult.FromTable(AgendaDB.DeleteAgendaByAgendaId(AgendaId, ActingUserId));
        }
        #endregion

        #region UpdateAgendaByAgendaId
        public static MeetingChangeResult UpdateAgendaByAgendaId(AgendaBAL agendaBAL)
        {
            AgendaDAL agendaDAL = new AgendaDAL();
            agendaDAL.AgendaId = agendaBAL.AgendaId;
            agendaDAL.ShortText = agendaBAL.ShortText;
            agendaDAL.ProposedResolution = HtmlCleaner.Clean(agendaBAL.ProposedResolution);   // step A1a
            agendaDAL.MgrComments = HtmlCleaner.Clean(agendaBAL.MgrComments);   // step A1a
            agendaDAL.ControllerComments = HtmlCleaner.Clean(agendaBAL.ControllerComments);   // step A1a
            agendaDAL.MgrApprovedStatus = agendaBAL.MgrApprovedStatus;
            agendaDAL.ControllerApprovedStatus = agendaBAL.ControllerApprovedStatus;
            agendaDAL.UpdatedBy = agendaBAL.UpdatedBy;

            return MeetingChangeResult.FromTable(AgendaDB.UpdateAgendaByAgendaId(agendaDAL));
            //return AgendaDB.UpdateAgendaByAgendaId(AgendaId, MgrComments, ControllerComments, MgrApprovedStatus, ControllerApprovedStatus, UpdatedBy);
        }
        #endregion

        #region UpdateAgendaShortText
        public static MeetingChangeResult UpdateAgendaShortText(AgendaBAL agendaBAL)
        {
            AgendaDAL agendaDAL = new AgendaDAL();
            agendaDAL.AgendaId = agendaBAL.AgendaId;
            agendaDAL.ShortText = agendaBAL.ShortText;
            agendaDAL.UpdatedBy = agendaBAL.UpdatedBy;

            return MeetingChangeResult.FromTable(AgendaDB.UpdateAgendaShortText(agendaDAL));
        }
        #endregion

        #region AgendaFinalizeByMeetingId
        // Step SP3b2: ActingUserId, the session user (an active Controller only; Reason 8 or 38 otherwise)
        // Step SX7 (database step 71): all or nothing, with the items the page showed; RejectedIds are the items rejected
        // with the finalize (ids with commas, "" when none or refused: Reason 41 when the items changed, nothing written)
        public static MeetingChangeResult AgendaFinalizeByMeetingId(int MeetingId, int ActingUserId, string ShownPendingIds, string ShownApprovedIds, out string RejectedIds)
        {
            return MeetingChangeResult.FromTable(
                AgendaDB.AgendaFinalizeByMeetingId(MeetingId, ActingUserId, ShownPendingIds, ShownApprovedIds, out RejectedIds),
                "spr_AgendaFinalizeByMeetingId", "BMMS-Fix-ProcedureFixes-Step71.sql");
        }
        #endregion

        #region GetAgendaApprovalState
        // Step UN6c2a (step 44): see AgendaDB
        public static int GetAgendaApprovalState(int ActingUserId, int AgendaId, out bool CanApprove, out bool CanReject,
            out bool AgendaOpen, out bool DateOpen)
        {
            return AgendaDB.GetAgendaApprovalState(ActingUserId, AgendaId, out CanApprove, out CanReject, out AgendaOpen, out DateOpen);
        }
        #endregion

        #region GetDashboardApprovals
        // Step UN6c2a (step 44): see AgendaDB
        public static DataTable GetDashboardApprovals(int ActingUserId, int CommitteeId, int DepartmentId, int PageNo,
            out int Reason, out int TotalRows, out int PageShown)
        {
            return AgendaDB.GetDashboardApprovals(ActingUserId, CommitteeId, DepartmentId, PageNo, out Reason, out TotalRows, out PageShown);
        }
        #endregion

        #region GetDashboardSummary
        // Step UN6c2b (step 45): see AgendaDB
        public static int GetDashboardSummary(int ActingUserId, int CommitteeId, int DepartmentId, out int? InProgress, out int? Rejected)
        {
            return AgendaDB.GetDashboardSummary(ActingUserId, CommitteeId, DepartmentId, out InProgress, out Rejected);
        }
        #endregion

        #region GenerateSubjectNoByMeetingId
        public static int GenerateSubjectNoByMeetingId(int MeetingId, int AgendaId)
        {
            return AgendaDB.GenerateSubjectNoByMeetingId(MeetingId, AgendaId);
        }
        #endregion

        #region UpdateSubjectNoByAgendaId
        public static MeetingChangeResult UpdateSubjectNoByAgendaId(int AgendaId, int SubjectNo, int ActingUserId)
        {
            return MeetingChangeResult.FromTable(AgendaDB.UpdateSubjectNoByAgendaId(AgendaId, SubjectNo, ActingUserId));
        }
        #endregion

        #region GetAgendaCreationMailId
        // Route M (the manager step), C (straight to the Controllers) or I (manager inactive: refused),
        // with the Bcc addresses of the "agenda created" mail (BMMS-Fix-AgendaRouting-Step20.sql)
        // Step UD1b: for a new item of DepartmentId; route M Bcc every active Manager of the department, R refused
        // (no active Manager, setting "refuse"); RouteNote "N" on route C when the department had no active Manager
        // (BMMS-Fix-DepartmentApprovers-Step53.sql)
        public static DataTable GetAgendaCreationMailId(int UserId, int DepartmentId)
        {
            DataTable dt = AgendaDB.GetAgendaCreationMailId(UserId, DepartmentId);

            if (dt == null || !dt.Columns.Contains("Route"))
                throw new InvalidOperationException("spr_GetAgendaCreationMailId returned no row. Run Database/BMMS-Fix-AgendaRouting-Step20.sql.");

            // Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): no row at all when the acting user (UserId) is refused;
            // the callers read that as "no route" (CheckNewItemRoute refuses the save, the mail has no Bcc)
            if (dt.Rows.Count == 0)
                return dt;

            if (!dt.Columns.Contains("RouteNote"))
                throw new InvalidOperationException("spr_GetAgendaCreationMailId has no RouteNote column. Run Database/BMMS-Fix-DepartmentApprovers-Step53.sql.");

            return dt;
        }
        #endregion

        #region GetAgendaLock
        // May the acting user add / edit / delete agenda items of this meeting? Result 1 = yes;
        // otherwise Reason / ReasonDetail as the agenda procedures would refuse (BMMS-Fix-MeetingLocks-Step16.sql)
        public static MeetingChangeResult GetAgendaLock(int MeetingId, int ActingUserId)
        {
            DataTable dt = AgendaDB.GetAgendaLockByMeetingId(MeetingId, ActingUserId);

            if (dt == null || dt.Rows.Count == 0 || !dt.Columns.Contains("AllowChange"))
                throw new InvalidOperationException("spr_GetAgendaLockByMeetingId returned no row. Run Database/BMMS-Fix-MeetingLocks-Step16.sql.");

            MeetingChangeResult r = new MeetingChangeResult();
            r.Result = Convert.ToInt32(dt.Rows[0]["AllowChange"]);
            r.Reason = Convert.ToInt32(dt.Rows[0]["Reason"]);
            r.ReasonDetail = dt.Rows[0]["ReasonDetail"].ToString();
            return r;
        }
        #endregion


        #region MinutesFinalizeByMeetingId
        public static MeetingChangeResult MinutesFinalizeByMeetingId(int MeetingId, int UserId)
        {
            return MeetingChangeResult.FromTable(AgendaDB.MinutesFinalizeByMeetingId(MeetingId, UserId));
        }
        #endregion

        #region MinutesConfirmByMeetingId
        public static MeetingChangeResult MinutesConfirmByMeetingId(int MeetingId, int UserId)
        {
            return MeetingChangeResult.FromTable(AgendaDB.MinutesConfirmByMeetingId(MeetingId, UserId));
        }
        #endregion

        #region CheckAgendaFinalizeByMeetingId
        public static DataTable CheckAgendaFinalizeByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckAgendaFinalizeByMeetingId(MeetingId);
        }
        #endregion 

        #region CheckAgendaByMeetingId
        public static DataTable CheckAgendaByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckAgendaByMeetingId(MeetingId);
        }
        #endregion 

        #region CheckMinutesByMeetingId
        public static DataTable CheckMinutesByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckMinutesByMeetingId(MeetingId);
        }
        #endregion 

        #region CheckAgendaApprovedByMeetingId
        public static DataTable CheckAgendaApprovedByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckAgendaApprovedByMeetingId(MeetingId);
        }
        #endregion 
 
        #region CheckSubjectNoByMeetingId
        public static DataTable CheckSubjectNoByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckSubjectNoByMeetingId(MeetingId);
        }
        #endregion 
      
        #region CheckMinutesFinalizeByMeetingId
        public static DataTable CheckMinutesFinalizeByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckMinutesFinalizeByMeetingId(MeetingId);
        }
        #endregion 
 
        #region CheckMinutesConfirmByMeetingId
        public static DataTable CheckMinutesConfirmByMeetingId(int MeetingId)
        {
            return AgendaDB.CheckMinutesConfirmByMeetingId(MeetingId);
        }
        #endregion 
    }
    #endregion

}

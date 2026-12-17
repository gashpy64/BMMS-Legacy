using System;
using System.Collections.Generic;
using System.Text;
using System.Data;
using BMMSDAL;

namespace BMMSBAL
{
    #region AlertBAL
    public class AlertBAL
    {
        #region Properties

        #endregion
    }
    #endregion

    #region AlertBALList
    public class AlertBALList : List<AlertBAL>
    {
        #region public AlertBALList()
        public AlertBALList()
        {

        }
        #endregion
    }
    #endregion

    #region AlertMgr
    public class AlertMgr
    {

        #region GetAlertByUserId
        public static DataTable GetAlertByUserId(string RoleName, int UserId)
        {
            return AlertDB.GetAlertByUserId(RoleName, UserId);
        }
        #endregion

        #region GetAlertMailId
        public static string GetAlertMailId(string Code, int UserId, int AgendaId)
        {
            return AlertDB.GetAlertMailId(Code, UserId, AgendaId);
        }
        #endregion

        #region GetMeetingCommitteeMailId
        // Step IU1 (step 55): the Bcc of the Meeting and Committee mails; see AlertDB
        public static string GetMeetingCommitteeMailId(int ActingUserId, out int Reason)
        {
            return AlertDB.GetMeetingCommitteeMailId(ActingUserId, out Reason);
        }
        #endregion

        #region GetDashboardAlerts / GetAlertCount / RemoveAlertForUser
        // Step UN6c1 (step 43): see AlertDB
        public static DataTable GetDashboardAlerts(int ActingUserId, string Mode, int PageNo,
            out int Reason, out int TotalRows, out int UnreadCount, out int PageShown)
        {
            return AlertDB.GetDashboardAlerts(ActingUserId, Mode, PageNo, out Reason, out TotalRows, out UnreadCount, out PageShown);
        }

        public static int GetAlertCount(int ActingUserId, out int Reason)
        {
            return AlertDB.GetAlertCount(ActingUserId, out Reason);
        }

        // Step PS1: the result row of step 69 (Result 0 with Reason 8, 38 or 4 when refused)
        public static MeetingChangeResult RemoveAlertForUser(int ActingUserId, int AlertUserId)
        {
            return MeetingChangeResult.FromTable(AlertDB.RemoveAlertForUser(ActingUserId, AlertUserId),
                "spr_RemoveAlertForUser", "BMMS-Fix-ProcedureSweep-Step69.sql");
        }
        #endregion

        #region UpdateAlertByUserId
        // Step PS1: the acting user's own rows of the alert only (Result 0 with Reason 8, 38 or 4 when refused)
        public static MeetingChangeResult UpdateAlertByUserId(int ActingUserId, int AlertId)
        {
            return MeetingChangeResult.FromTable(AlertDB.UpdateAlertByUserId(ActingUserId, AlertId),
                "spr_UpdateAlertByUserId", "BMMS-Fix-ProcedureSweep-Step69.sql");
        }
        #endregion

        #region UpdateAlertByAlertUserId
        public static void UpdateAlertByAlertUserId(int AlertUserId)
        {
            AlertDB.UpdateAlertByAlertUserId(AlertUserId);
        }
        #endregion

        #region UpdateAlertByMeetingId
        // Step PS1: only an active Controller (Result 0 with Reason 8, 38 or 4 when refused)
        public static MeetingChangeResult UpdateAlertByMeetingId(int MeetingId, int ActingUserId)
        {
            return MeetingChangeResult.FromTable(AlertDB.UpdateAlertByMeetingId(MeetingId, ActingUserId),
                "spr_UpdateAlertByMeetingId", "BMMS-Fix-ProcedureSweep-Step69.sql");
        }
        #endregion        
    }
    #endregion

}

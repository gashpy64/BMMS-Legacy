using System;
using System.Data;
using System.Configuration;
using System.Collections;
using System.Web;
using System.Web.Security;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Web.UI.WebControls.WebParts;
using System.Web.UI.HtmlControls;
using BMMSBAL;

namespace BMMS.Master
{
    public partial class BackupDatabase : System.Web.UI.Page
    {
        private string className = "BackupDatabase";

        #region Page_Load
        protected void Page_Load(object sender, EventArgs e)
        {
            // Step RA1a: Admin only (role read from the database; ends the request otherwise)
            BMMS.Security.PageAccessModule.RequireRole("admin");

            // Step UI3b: the tab title from PageSettings.xml
            Common.InitSetup(className);

            if (!IsPostBack)
            {
                MsgHide();
                BindSqlBackup();
                ShowBackupAvailability();
            }
        }
        #endregion

        #region ShowBackupAvailability
        // Step SP2: the note names no folder (D6). On a database that cannot be backed up from here (Azure SQL and
        // the other cloud editions, Sql_Backup_Mgr.IsBackupSupported) the note says so and the button is disabled.
        private void ShowBackupAvailability()
        {
            bool supported;
            try
            {
                supported = Sql_Backup_Mgr.IsBackupSupported();
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "ShowBackupAvailability", ex);
                return;
            }

            ltrlNote.Text = supported ? BackupNote : BackupNotAvailableNote;
            btnBackupDatabase.Enabled = supported;
        }
        #endregion
        
        #region btnBackupDatabase_Click
        protected void btnBackupDatabase_Click(object sender, EventArgs e)
        {
            // Step RA1a: checked again before the action. Step UI3b: outside the try below, so a refused
            // request still ends with the refusal (RequireRole ends the request) and never with the failure message
            BMMS.Security.PageAccessModule.RequireRole("admin");

            MsgHide();

            // The prefix "SqlBakup-" is kept as it is (step UI3b, owner decision D2; Known item)
            string Backup_File_Name = "SqlBakup-" + System.DateTime.Now.ToString("yyyy-MM-dd-HH-mm-ss")  + ".bak";

            // Step UI3b (D1): a failed backup (folder access, the 600-second timeout) is written to the error log and
            // shown on the page, instead of the general error page. Only the backup itself is inside the try; no
            // Audit_Trail_SqlBackup row is written for a failed backup, as before. Step SP2: the file goes to the
            // database server's backup folder (Sql_Backup_Mgr), and the edition is checked again before BACKUP, so a
            // posted click on a database that cannot be backed up from here sends no BACKUP statement.
            try
            {
                if (!Sql_Backup_Mgr.IsBackupSupported())
                {
                    ltrlNote.Text = BackupNotAvailableNote;
                    btnBackupDatabase.Enabled = false;
                    return;
                }

                Sql_Backup_Mgr.BackupDatabase(Backup_File_Name);
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.LogUnhandledError(Context, className, "btnBackupDatabase_Click", ex);
                MsgDisplay(BackupFailedMessage);
                return;
            }

            // Step SP1: the client's address in place of the server's. Step PS1 (BMMS-Fix-ProcedureSweep-Step69.sql): the
            // audit row is written as the session user, an active Admin; on a refusal the file stays and has no row
            string User_IP_Address = Utilities.GetClientAddress();
            string Server_Url = Request.Url.AbsoluteUri.ToString();

            // The file is written: a failed log call (a database error, or step 69 missing) is written to the error log
            // and shown with the same text, never as the general error page (ux-reviewer, step PS1)
            string notRecordedMessage = null;
            try
            {
                MeetingChangeResult auditResult = AuditTrail_Mgr.AddEditAuditTrailSqlBackup(Backup_File_Name, User_IP_Address, Server_Url, Common.SessionUserId());
                if (auditResult.Result != 1)
                    notRecordedMessage = BackupNotRecordedMessage;   // Reason 8 or 38, the same text for both
            }
            catch (System.Threading.ThreadAbortException)
            {
                throw;
            }
            catch (Exception ex)
            {
                Utilities.LogUnhandledError(Context, className, "btnBackupDatabase_Click", ex);
                notRecordedMessage = BackupNotRecordedErrorMessage;
            }

            BindSqlBackup();
            if (notRecordedMessage == null)
                MsgDisplay(string.Format(BackupSavedMessage, HttpUtility.HtmlEncode(Backup_File_Name)), MessageKind.Success);
            else
                MsgDisplay(string.Format(notRecordedMessage, HttpUtility.HtmlEncode(Backup_File_Name)));
        }
        #endregion

        #region Messages
        // Step UI3b (owner decision D1): the file name only, not the folder
        private const string BackupSavedMessage = "The database was backed up to the file {0}.";
        // Step PS1 (owner wording, gate B): the file was written, the audit row not ({0}: the HtmlEncoded file name only,
        // never the path, SP2 rule). Refused by the procedure, then a database error.
        private const string BackupNotRecordedMessage = "The backup file {0} was written, but it was not recorded because your session or role changed. Sign in again.";
        private const string BackupNotRecordedErrorMessage = "The backup file {0} was written, but it was not recorded; the details are in the error log.";
        private const string BackupFailedMessage = "The database could not be backed up. The error is in the error log. "
            + "Try again; if it fails again, ask your BMMS support to check the backup folder of the database server.";

        // Step SP2 (owner's wording, Q5): no folder path (D6)
        private const string BackupNote = "<b>Note :</b> Backup files are saved in the backup folder of the database server, "
            + "not on this web server. Your database administrator can copy them from there.";
        private const string BackupNotAvailableNote = "<b>Note :</b> Backup is not available on this database. "
            + "Ask your database administrator or hosting provider about backups.";

        private void MsgDisplay(string errMsg, MessageKind kind = MessageKind.Warning)
        {
            divErrLogin.Attributes.Add("class", Common.MessageCss(kind));
            spanErrLogin.InnerHtml = errMsg;
        }

        private void MsgHide()
        {
            divErrLogin.Attributes.Add("class", "divErrorHide");
        }
        #endregion

        #region BindSqlBackup
        private void BindSqlBackup()
        {
            try
            {
                DataTable dtSqlBackup = new DataTable();

                dtSqlBackup = AuditTrail_Mgr.GetAuditTrailSqlBackup();

                // "Backup By": "Name (login)" by User_Id, " (inactive)" added (step UN3); the procedure returns
                // UserName and LoginName but not AccountStatus
                UserMgr.AddUserDisplayColumn(dtSqlBackup, "User_Id");

                // Kept for the header sort (step A1b-1)
                ViewState["DataTable"] = dtSqlBackup;
                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "BindSqlBackup", ex);
            }
            finally
            {

            }
        }
        #endregion

        #region BindGridView
        private void BindGridView()
        {
            grvSqlBackup.DataSource = (DataTable)ViewState["DataTable"];
            grvSqlBackup.DataBind();
        }
        #endregion

        #region grvRecord_Sorting
        protected void grvRecord_Sorting(object sender, GridViewSortEventArgs e)
        {
            try
            {
                ViewState["DataTable"] = Utilities.GridViewDataTableSorting(sender, e, (DataTable)ViewState["DataTable"]);

                BindGridView();
            }
            catch (Exception ex)
            {
                Utilities.GoToErrPage(className, "grvRecord_Sorting", ex);
            }
        }
        #endregion
        

    } 
}

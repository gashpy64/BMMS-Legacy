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

        // Step SX2 (U9): one backup at a time in this application. BackupGate is taken with Monitor.TryEnter (no wait)
        // and released in finally; a press while it is held is refused. BackupSequence counts the backups made; the
        // page keeps the value it was shown with (ViewState, set in OnPreRender), so a press from a page shown before
        // the last backup (a second tab of the same session, whose request waited for the first) is refused too.
        // Both live in this application only: not across a web farm or web garden, nor over a pool recycle.
        private static readonly object BackupGate = new object();
        private static volatile int BackupSequence;
        private static volatile string LastBackupFile = string.Empty;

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
            string problem = string.Empty;
            try
            {
                supported = Sql_Backup_Mgr.IsBackupSupported();

                // Step SX8: the folder in use now (System Settings, else Web.config, else SQL Server's default)
                if (supported)
                {
                    string source;
                    problem = Sql_Backup_Mgr.StoredFolderProblem(Sql_Backup_Mgr.GetBackupFolder(out source));
                }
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

            // Step SX5 (C7): a backup folder inside the web site's folder turns Backup off; owner G7: so does a backup
            // folder that is not a full folder path (checked first)
            bool folderNotFull = problem == Sql_Backup_Mgr.ProblemNotFullPath;
            bool folderInSite = problem == Sql_Backup_Mgr.ProblemInsideSite;
            ltrlNote.Text = !supported ? BackupNotAvailableNote : folderNotFull ? BackupFolderNotFullNote
                : folderInSite ? BackupFolderInSiteNote : BackupNote;
            btnBackupDatabase.Enabled = supported && !folderNotFull && !folderInSite;
        }
        #endregion
        
        #region btnBackupDatabase_Click
        protected void btnBackupDatabase_Click(object sender, EventArgs e)
        {
            // Step RA1a: checked again before the action. Step UI3b: outside the try below, so a refused
            // request still ends with the refusal (RequireRole ends the request) and never with the failure message
            BMMS.Security.PageAccessModule.RequireRole("admin");

            MsgHide();

            // Step SX2 (U9): refused, with nothing written (no file, no audit row), while another backup runs, or when
            // a backup was made after this page was shown
            int shownSequence = ViewState["BackupSequence"] is int ? (int)ViewState["BackupSequence"] : -1;
            if (!System.Threading.Monitor.TryEnter(BackupGate))
            {
                MsgDisplay(BackupRunningMessage);
                return;
            }
            try
            {
                if (shownSequence != BackupSequence)
                {
                    BindSqlBackup();
                    MsgDisplay(string.Format(BackupMadeSinceMessage, HttpUtility.HtmlEncode(LastBackupFile)));
                    return;
                }
                RunBackup();
            }
            finally
            {
                System.Threading.Monitor.Exit(BackupGate);
            }
        }

        // The backup itself, inside BackupGate (step SX2: was the body of btnBackupDatabase_Click)
        private void RunBackup()
        {
            // Step SX2 (U8, owner 2026-12-11): the prefix "SqlBackup-" (was "SqlBakup-"); older files and their audit
            // rows keep their names
            string Backup_File_Name = "SqlBackup-" + System.DateTime.Now.ToString("yyyy-MM-dd-HH-mm-ss")  + ".bak";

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

                // Step SX5 (C7, owner G7): checked again before BACKUP (the setting may have changed since the page was
                // shown); nothing is written. Step SX8: the folder is read here, for this backup (System Settings, else
                // Web.config, else SQL Server's default), and the folder checked is the folder BACKUP gets.
                string source;
                string folder = Sql_Backup_Mgr.GetBackupFolder(out source);
                string problem = Sql_Backup_Mgr.StoredFolderProblem(folder);
                if (problem == Sql_Backup_Mgr.ProblemNotFullPath)
                {
                    ltrlNote.Text = BackupFolderNotFullNote;
                    btnBackupDatabase.Enabled = false;
                    MsgDisplay(BackupFolderNotFullMessage);
                    return;
                }
                if (problem == Sql_Backup_Mgr.ProblemInsideSite)
                {
                    ltrlNote.Text = BackupFolderInSiteNote;
                    btnBackupDatabase.Enabled = false;
                    MsgDisplay(BackupFolderInSiteMessage);
                    return;
                }

                Sql_Backup_Mgr.BackupDatabase(Backup_File_Name, folder);

                // Step SX2 (U9): a backup was made: pages shown before now are stale (a failed backup changes nothing)
                LastBackupFile = Backup_File_Name;
                BackupSequence++;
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

        #region OnPreRender
        // Step SX2 (U9): the page remembers how many backups had been made when it was shown
        protected override void OnPreRender(EventArgs e)
        {
            base.OnPreRender(e);
            ViewState["BackupSequence"] = BackupSequence;
        }
        #endregion

        #region Messages
        // Step SX2 (U9): a press refused (nothing started, no file, no audit row)
        private const string BackupRunningMessage = "A backup is already running. Nothing new was started. "
            + "Wait until it has finished; its file then shows in the list below.";
        private const string BackupMadeSinceMessage = "A backup was made after this page was opened (the file {0}). "
            + "Nothing new was started. If you still need another backup, press Backup Database again.";
        // Step UI3b (owner decision D1): the file name only, not the folder
        private const string BackupSavedMessage = "The database was backed up to the file {0}.";
        // Step PS1 (owner wording, gate B): the file was written, the audit row not ({0}: the HtmlEncoded file name only,
        // never the path, SP2 rule). Refused by the procedure, then a database error.
        private const string BackupNotRecordedMessage = "The backup file {0} was written, but it was not recorded because your session or role changed. Sign in again.";
        // Step SX2 (owner gate B, SX1 lesson): no "error log" in the Admin's text; the error is still written there
        private const string BackupNotRecordedErrorMessage = "The backup file {0} was written, but it could not be recorded in the list; the file stays in the backup folder. "
            + "Try again later; if it happens again, tell BMMS support.";
        private const string BackupFailedMessage = "The database could not be backed up. "
            + "Try again; if it happens again, tell BMMS support.";

        // Step SP2 (owner's wording, Q5): no folder path (D6)
        // Step SX8: the folder is set in System Settings (still not named here)
        private const string BackupNote = "<b>Note :</b> Backup files are saved in the backup folder of the database server, "
            + "not on this web server. Your database administrator can copy them from there. "
            + "The folder is set in System Settings, under Backup folder.";
        private const string BackupNotAvailableNote = "<b>Note :</b> Backup is not available on this database. "
            + "Ask your database administrator or hosting provider about backups.";
        // Step SX5 (C7, owner K6): the backup folder is inside the web site's folder; no path shown (D6). Step SX8: the
        // Admin sets another one in System Settings (a folder saved there is used before the one of Web.config)
        private const string BackupFolderInSiteNote = "<b>Note :</b> Backup is turned off: the backup folder set for BMMS is "
            + "inside the web site's folder, where a backup file could be downloaded. Save a backup folder outside the web "
            + "site in System Settings, under Backup folder.";
        private const string BackupFolderInSiteMessage = "The database was not backed up: the backup folder set for BMMS is "
            + "inside the web site's folder. Nothing was written. Save a backup folder outside the web site in System "
            + "Settings, under Backup folder.";
        // Step SX5 (owner G7): the backup folder is not a full folder path; no value shown (D6)
        private const string BackupFolderNotFullNote = "<b>Note :</b> Backup is turned off: the backup folder set for BMMS is "
            + "not a full folder path. Save a full folder path outside the web site in System Settings, under Backup folder.";
        private const string BackupFolderNotFullMessage = "The database was not backed up: the backup folder set for BMMS is "
            + "not a full folder path. Nothing was written. Save a full folder path outside the web site in System Settings, "
            + "under Backup folder.";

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

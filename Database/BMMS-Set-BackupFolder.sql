/* ============================================================================
   BMMS - Set the backup folder from a script (step SX8, database step 72)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   For the person who installs BMMS (a sysadmin of the SQL Server), for a
   server where the System Settings page cannot look the folder up (the page
   then says so and saves nothing), and for a network folder: this script is
   the only way to set one.

   It saves the backup folder of Backup Database through spr_SetBackupFolder,
   the procedure the System Settings page uses, as the protected system
   account. The governance change log row has the source "script" followed by
   the login that ran this script (ORIGINAL_LOGIN, cut to the 64 characters
   of the column), so the log says who set the folder. The same
   checks apply: a full folder path, no part that is . or .., at most 200
   characters, and SQL Server must see a folder there. The path is a folder
   on a drive of the database server (D:\BMMS-Backups) or a network folder
   (\\server\share\Folder). A network folder is accepted only from this
   script, run by a login that is a member of the sysadmin server role; the
   System Settings page of BMMS takes folders on a drive of the database
   server only. An empty value clears the setting: Backup
   Database then uses the Web.config BackupFolder key, else SQL Server's
   default backup folder.

   NOT checked here, because a script cannot know it: that the folder is
   outside the folder of the BMMS web site. Do not choose a folder inside
   the site. The System Settings page and the Backup Database page check
   this when they open, and Backup Database refuses a folder inside the
   site.
   NOT proved here: that the SQL Server service account can WRITE to the
   folder. Take one backup from Backup Database afterwards.

   How to run it (SQLCMD variables):
     sqlcmd -S <server> -d <database> -E -C -I -b -v BackupFolder="D:\BMMS-Backups" -i BMMS-Set-BackupFolder.sql
     To clear the setting: -v BackupFolder=""
   In SSMS: Query > SQLCMD Mode, add a first line
     :setvar BackupFolder "D:\BMMS-Backups"
   and select the database.
   The path: type it yourself, do not paste it from a message or a ticket
   (sqlcmd puts the value into the script as text). It must not hold a quote
   mark (') and must not end with a backslash (write D:\BMMS-Backups, not
   D:\BMMS-Backups\).

   It has no USE line. It stops if the current database name does not start
   with "BMMS", if step 72 is not installed, or if a transaction is open.
   Written for compatibility level 100. The file is plain ASCII, LF.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Folder NVARCHAR(400) = N'$(BackupFolder)';
DECLARE @Sys INT, @Result INT, @Reason INT, @Detail NVARCHAR(2000), @Now VARCHAR(250);

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    RETURN;
END
IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    RETURN;
END
IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetBackupFolder')), '') NOT LIKE '%MasterOrder-Step72%')
BEGIN
    RAISERROR('Step 72 (BMMS-Fix-MasterOrder-Step72.sql) is not installed in "%s". Install it first. Nothing was changed.', 16, 1, @CurrentDatabase);
    RETURN;
END
-- Without SQLCMD mode the variable is not replaced and its own name arrives here (written in two parts, so that
-- sqlcmd does not read this line as a variable)
IF (@Folder = N'$' + N'(BackupFolder)')
BEGIN
    RAISERROR('The SQLCMD variable BackupFolder was not filled in. Run this script with sqlcmd -v BackupFolder="..." or in SSMS with SQLCMD Mode on (see the top of the script). Nothing was changed.', 16, 1);
    RETURN;
END

SET @Sys = (SELECT TOP 1 UserId FROM dbo.Users WHERE IsSystem = 1 AND AccountStatus = 1 ORDER BY UserId);
IF (@Sys IS NULL)
BEGIN
    RAISERROR('The protected system account was not found, or it is not active, in "%s". Nothing was changed.', 16, 1, @CurrentDatabase);
    RETURN;
END

EXEC dbo.spr_SetBackupFolder @Folder = @Folder, @ActingUserId = @Sys, @CheckOnly = 0, @FromScript = 1, @ReturnRow = 0,
     @Result = @Result OUTPUT, @Reason = @Reason OUTPUT, @ReasonDetail = @Detail OUTPUT;

SET @Now = (SELECT SettingValue FROM dbo.App_Setting WHERE SettingCode = 'BackupFolder');

IF (@Result = 1)
BEGIN
    PRINT 'Database: ' + @CurrentDatabase;
    PRINT 'Run by the login: ' + CAST(ORIGINAL_LOGIN() AS VARCHAR(128)) + ' (written to the governance change log with the change).';
    IF (ISNULL(@Now, '') = '')
        PRINT 'The backup folder setting was cleared. Backup Database now uses the Web.config BackupFolder key, else SQL Server''s default backup folder.';
    ELSE
    BEGIN
        PRINT 'The backup folder is now: ' + @Now;
        PRINT 'Not checked by this script: that the folder is outside the folder of the BMMS web site, and that SQL Server can write to it.';
        PRINT 'Open System Settings in BMMS, then take one backup from Backup Database.';
    END
END
ELSE
BEGIN
    SET @Detail = CASE WHEN @Reason = 3 AND @Detail = N'Length' THEN N'the path is longer than 200 characters'
                       WHEN @Reason = 3 AND @Detail = N'Characters' THEN N'the path holds a character that is not allowed (a control character, a character outside the database code page, or one of < > " | ? *)'
                       WHEN @Reason = 3 AND @Detail = N'NotFullPath' THEN N'it is not a full folder path: give a drive path (D:\Folder) or a UNC path (\\server\share\Folder); a part "." or ".." is not accepted'
                       WHEN @Reason = 3 AND @Detail = N'Network' THEN N'a network folder (\\server\share\Folder) can be set only by a login that is a member of the sysadmin server role. Run this script as such a login, or give a folder on a drive of the database server'
                       WHEN @Reason = 3 AND @Detail = N'NotFound' THEN N'SQL Server does not see a folder there: it does not exist, or the SQL Server service may not open it. Create the folder on the database server first, or give the service the right to it'
                       WHEN @Reason = 3 AND @Detail = N'NotChecked' THEN N'SQL Server could not look the folder up (sys.dm_os_file_exists is not available or not allowed on this server: it needs SQL Server 2017 or later; Azure SQL Database has no backup folder)'
                       ELSE N'reason ' + CAST(ISNULL(@Reason, 0) AS NVARCHAR(12)) + N' ' + ISNULL(@Detail, N'') END;
    RAISERROR('The backup folder was NOT saved: %s. The setting is unchanged.', 16, 1, @Detail);
END
GO

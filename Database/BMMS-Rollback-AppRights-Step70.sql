/* ============================================================================
   BMMS - Rollback of BMMS-Fix-AppRights-Step70.sql (step 70, step AR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the standard rights from before step 70, in one transaction,
   and nothing more (the Fix does not record what it found, so a role that
   bmms_app lacked before the Fix is given too):
     1. bmms_app joins db_datareader and db_datawriter again;
     2. the DENY EXECUTE of bmms_app on the 26 no-caller procedures is
        removed (REVOKE: the procedures are then reached through EXECUTE on
        schema dbo again, as before the Fix; a DENY on one of them that
        was there before the Fix is removed too);
     3. the marker BMMS-Step70 (database extended property) is dropped.
     On BMMS_Quality only, the same 1 and 2 for bmms_site, when it exists.
   Not touched: CONNECT, EXECUTE on schema dbo, db_backupoperator, the object
   grant on spr_GetDashboardApprovals, the step 56 DENYs to public, any other
   user.

   After it, BMMS-Check-InstalledSteps.sql shows step 70 Missing. It is safe
   to run again (each part says Done or Already so). Roll back step 70 before
   step 69.

   It stops, changing nothing, when the database name does not start with
   BMMS or is exactly BMMS, when a transaction is open in the window, when
   step 69 is not installed, when bmms_app is missing or (SQL Server) not
   linked to its login (it prints the relink line), or when step 70 is not
   installed (no marker and no DENY on the list: nothing to roll back).

   It has no USE line: select the database in SSMS first (the test copy).
   Written for compatibility level 100. The file is plain ASCII, LF.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Edition INT = CAST(SERVERPROPERTY('EngineEdition') AS INT);
DECLARE @Step69 INT;
DECLARE @AppId INT = DATABASE_PRINCIPAL_ID(N'bmms_app');
DECLARE @Linked INT;

SELECT @Step69 = COUNT(*)
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId'), ('spr_UpdateAlertByMeetingId'), ('spr_AddEditAuditTrailSqlBackup'),
             ('spr_UpdateAlertByUserId'), ('spr_RemoveAlertForUser'), ('spr_SaveSendMail'), ('spr_GetAuditTrailMasterByUserId'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaCreationMailId'), ('spr_GetAgendaUpdateMailId')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ProcedureSweep-Step69%';

SET @Linked = CASE WHEN @AppId IS NULL THEN 0
                   WHEN @Edition = 5 THEN 1   -- Azure: the login is in master and not visible here
                   WHEN ISNULL(SUSER_SNAME((SELECT sid FROM sys.database_principals WHERE principal_id = @AppId)), N'') = N'bmms_app' THEN 1
                   ELSE 0 END;

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the test copy of the BMMS database and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@CurrentDatabase = 'BMMS')
BEGIN
    RAISERROR('Current database is "%s". Step 70 is not run on the live database (owner decision AR1). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
ELSE IF (@Step69 <> 10)
BEGIN
    RAISERROR('Step 69 is not installed in "%s" (%d of 10 procedures). Roll back step 70 before step 69. Nothing was changed.', 16, 1, @CurrentDatabase, @Step69);
    SET NOEXEC ON;
END
ELSE IF (@AppId IS NULL)
BEGIN
    RAISERROR('The database user bmms_app does not exist in "%s". Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Linked = 0)
BEGIN
    RAISERROR('The database user bmms_app is not linked to its login (after a restore). Run ALTER USER bmms_app WITH LOGIN = bmms_app; and then this script again. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
ELSE IF (NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70')
         AND NOT EXISTS (SELECT 1 FROM sys.database_permissions p
                         WHERE p.grantee_principal_id = @AppId AND p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state = 'D'
                           AND OBJECT_NAME(p.major_id) IN ('GetCommitteeMemberByMeetingId', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram',
                             'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams',
                             'spr_GetActionItemByActionItemIdUserId', 'spr_GetActionItemByMeetingIdDeptId', 'spr_GetActionItemByUserId',
                             'spr_GetAlertByUserId', 'spr_GetFollowupReportForManagement', 'spr_GetMgrControllerByDeptId', 'spr_GetMinutesReport',
                             'spr_GetScheduleMeet', 'spr_GetUserStatusByUserId', 'spr_LockUserByUserId', 'spr_RerouteWaitingAgendas',
                             'spr_UpdateActionItem', 'spr_UpdateActionItemByUserId', 'spr_UpdateAlertByAlertUserId', 'spr_UpdateSubjectNoByAgendaId',
                             'spr_GetAgendaApprovedByMeetingId', 'spr_GetAgendaBySubjectNo', 'spr_GetMinutesByMeetingNoFromTo')))
BEGIN
    RAISERROR('Step 70 is not installed in "%s" (no marker BMMS-Step70 and no DENY on the no-caller procedures): there is nothing to roll back. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME() + ' (engine edition ' + CAST(SERVERPROPERTY('EngineEdition') AS VARCHAR(5)) + ')';
GO

SET XACT_ABORT ON;

DECLARE @L TABLE (Name SYSNAME PRIMARY KEY);
INSERT INTO @L VALUES ('GetCommitteeMemberByMeetingId'), ('sp_alterdiagram'), ('sp_creatediagram'), ('sp_dropdiagram'),
    ('sp_helpdiagramdefinition'), ('sp_helpdiagrams'), ('sp_renamediagram'), ('sp_upgraddiagrams'),
    ('spr_GetActionItemByActionItemIdUserId'), ('spr_GetActionItemByMeetingIdDeptId'), ('spr_GetActionItemByUserId'),
    ('spr_GetAlertByUserId'), ('spr_GetFollowupReportForManagement'), ('spr_GetMgrControllerByDeptId'), ('spr_GetMinutesReport'),
    ('spr_GetScheduleMeet'), ('spr_GetUserStatusByUserId'), ('spr_LockUserByUserId'), ('spr_RerouteWaitingAgendas'),
    ('spr_UpdateActionItem'), ('spr_UpdateActionItemByUserId'), ('spr_UpdateAlertByAlertUserId'), ('spr_UpdateSubjectNoByAgendaId'),
    ('spr_GetAgendaApprovedByMeetingId'), ('spr_GetAgendaBySubjectNo'), ('spr_GetMinutesByMeetingNoFromTo');
-- The 7 SSMS diagram procedures (sp_...diagram...) are denied where they exist: a copy made by BACPAC (the SSMS task
-- "Deploy Database to Microsoft Azure SQL Database") has none of them. The other 19 must all be there.
DELETE FROM @L WHERE Name LIKE 'sp[_]%diagram%' AND OBJECT_ID('dbo.' + QUOTENAME(Name), 'P') IS NULL;

DECLARE @Users TABLE (Name SYSNAME PRIMARY KEY);
INSERT INTO @Users VALUES (N'bmms_app');
IF (DB_NAME() = N'BMMS_Quality' AND DATABASE_PRINCIPAL_ID(N'bmms_site') IS NOT NULL)
    INSERT INTO @Users VALUES (N'bmms_site');

DECLARE @Log TABLE (LogNo INT IDENTITY(1, 1), Line VARCHAR(400));
DECLARE @u SYSNAME, @p SYSNAME, @sql NVARCHAR(400), @Revoked INT;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE UserCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @Users ORDER BY Name;
    OPEN UserCursor;
    FETCH NEXT FROM UserCursor INTO @u;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        IF (IS_ROLEMEMBER(N'db_datareader', @u) = 0)
        BEGIN
            SET @sql = N'ALTER ROLE db_datareader ADD MEMBER ' + QUOTENAME(@u) + N';';
            EXEC sp_executesql @sql;
            INSERT INTO @Log VALUES ('Done: ' + @u + ' is in db_datareader again.');
        END
        ELSE
            INSERT INTO @Log VALUES ('Already so: ' + @u + ' is in db_datareader.');

        IF (IS_ROLEMEMBER(N'db_datawriter', @u) = 0)
        BEGIN
            SET @sql = N'ALTER ROLE db_datawriter ADD MEMBER ' + QUOTENAME(@u) + N';';
            EXEC sp_executesql @sql;
            INSERT INTO @Log VALUES ('Done: ' + @u + ' is in db_datawriter again.');
        END
        ELSE
            INSERT INTO @Log VALUES ('Already so: ' + @u + ' is in db_datawriter.');

        SET @Revoked = 0;
        DECLARE ProcCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT l.Name FROM @L l
            WHERE EXISTS (SELECT 1 FROM sys.database_permissions p
                          WHERE p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') AND p.minor_id = 0
                            AND p.grantee_principal_id = DATABASE_PRINCIPAL_ID(@u) AND p.permission_name = 'EXECUTE' AND p.state = 'D')
            ORDER BY l.Name;
        OPEN ProcCursor;
        FETCH NEXT FROM ProcCursor INTO @p;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @sql = N'REVOKE EXECUTE ON OBJECT::dbo.' + QUOTENAME(@p) + N' FROM ' + QUOTENAME(@u) + N';';
            EXEC sp_executesql @sql;
            SET @Revoked = @Revoked + 1;
            FETCH NEXT FROM ProcCursor INTO @p;
        END
        CLOSE ProcCursor;
        DEALLOCATE ProcCursor;
        INSERT INTO @Log VALUES (CASE WHEN @Revoked > 0 THEN 'Done: ' ELSE 'Already so: ' END + @u + ': the DENY on the no-caller procedures removed ('
                                 + CAST(@Revoked AS VARCHAR(4)) + ' removed).');

        FETCH NEXT FROM UserCursor INTO @u;
    END
    CLOSE UserCursor;
    DEALLOCATE UserCursor;

    IF EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70')
    BEGIN
        EXEC sp_dropextendedproperty @name = N'BMMS-Step70';
        INSERT INTO @Log VALUES ('Done: marker BMMS-Step70 dropped.');
    END
    ELSE
        INSERT INTO @Log VALUES ('Already so: no marker BMMS-Step70.');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    DECLARE @ErrNumber INT = ERROR_NUMBER();
    DECLARE @ErrText NVARCHAR(2048) = ERROR_MESSAGE();
    IF (XACT_STATE() <> 0)
        ROLLBACK TRANSACTION;
    DELETE FROM @Log;
    RAISERROR('Rollback of step 70 failed; nothing was changed (all rolled back): error %d: %s', 16, 1, @ErrNumber, @ErrText);
END CATCH

DECLARE @Line VARCHAR(400);
DECLARE LogCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Line FROM @Log ORDER BY LogNo;
OPEN LogCursor;
FETCH NEXT FROM LogCursor INTO @Line;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    PRINT @Line;
    FETCH NEXT FROM LogCursor INTO @Line;
END
CLOSE LogCursor;
DEALLOCATE LogCursor;

SET XACT_ABORT OFF;
GO

IF (IS_ROLEMEMBER(N'db_datareader', N'bmms_app') = 1 AND IS_ROLEMEMBER(N'db_datawriter', N'bmms_app') = 1
    AND (DB_NAME() <> N'BMMS_Quality' OR DATABASE_PRINCIPAL_ID(N'bmms_site') IS NULL
         OR (IS_ROLEMEMBER(N'db_datareader', N'bmms_site') = 1 AND IS_ROLEMEMBER(N'db_datawriter', N'bmms_site') = 1
             AND NOT EXISTS (SELECT 1 FROM sys.database_permissions p WHERE p.grantee_principal_id = DATABASE_PRINCIPAL_ID(N'bmms_site')
                             AND p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state = 'D')))
    AND NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70')
    AND NOT EXISTS (SELECT 1 FROM sys.database_permissions p
                    WHERE p.grantee_principal_id = DATABASE_PRINCIPAL_ID(N'bmms_app') AND p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state = 'D'
                      AND OBJECT_NAME(p.major_id) IN ('GetCommitteeMemberByMeetingId', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram',
                        'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams',
                        'spr_GetActionItemByActionItemIdUserId', 'spr_GetActionItemByMeetingIdDeptId', 'spr_GetActionItemByUserId',
                        'spr_GetAlertByUserId', 'spr_GetFollowupReportForManagement', 'spr_GetMgrControllerByDeptId', 'spr_GetMinutesReport',
                        'spr_GetScheduleMeet', 'spr_GetUserStatusByUserId', 'spr_LockUserByUserId', 'spr_RerouteWaitingAgendas',
                        'spr_UpdateActionItem', 'spr_UpdateActionItemByUserId', 'spr_UpdateAlertByAlertUserId', 'spr_UpdateSubjectNoByAgendaId',
                        'spr_GetAgendaApprovedByMeetingId', 'spr_GetAgendaBySubjectNo', 'spr_GetMinutesByMeetingNoFromTo')))
    PRINT 'Step 70 rolled back: bmms_app has db_datareader and db_datawriter again; the DENYs and the marker are gone. Run BMMS-Check-InstalledSteps.sql (step 70 Missing).';
ELSE
    RAISERROR('The rollback of step 70 is not complete: check the messages above.', 16, 1);
GO

SET NOEXEC OFF;
GO

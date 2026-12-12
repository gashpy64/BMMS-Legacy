/* ============================================================================
   BMMS - Tests for BMMS-Fix-AppRights-Step70.sql (step 70, step AR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-AppRights-Step70.sql, on the test
   copy (BMMS_Test; also BMMS_Quality and the Azure copy), in a NEW query
   window. It stops if step 70 is not installed, and on a database named
   BMMS. It changes no right: it only acts AS the application's user.

   Part 1, read only (as dbo): the marker; bmms_app in no role but
   db_backupoperator (SQL Server: db_backupoperator kept); its permissions
   exactly CONNECT, EXECUTE on schema dbo, the DENY on the 26 no-caller
   procedures and at most the object grant on spr_GetDashboardApprovals; the
   step 56 DENYs to public in place; on BMMS_Quality the same set for
   bmms_site.

   Part 2, in one transaction that is ROLLED BACK, AS bmms_app (EXECUTE AS
   USER = 'bmms_app'; REVERT on every path, checked at the end):
     * SELECT, INSERT, UPDATE and DELETE on four tables, and SELECT on one
       view, refused with error 229 (the statements carry WHERE 1 = 0, so
       nothing could change even if one were allowed);
     * these work as before: the session check spr_GetUserAccessState (every
       signed-in page), the lookup spr_GetDesignation, the two step 68 lists
       spr_GetCommitteeMemberForUnTag and spr_GetMeetingListForMaster,
       spr_GetCommitteeMemberByMeetingId (Notice; not the denied
       GetCommitteeMemberByMeetingId), and the write spr_AddEditDesignation
       by the system account (it calls fn_ActingUserRefusal);
     * the SQL text the code sends works: HasUserHistory, HasDueDateParameter,
       HasChangedFieldsParameter (the three agenda procedures), DB_NAME()
       and SERVERPROPERTY('EngineEdition');
     * SQL Server only (SKIPPED on Azure, engine edition 5, where Backup
       Database is not offered): bmms_app may BACKUP DATABASE;
     * each of the 26 no-caller procedures: no EXECUTE permission, and a
       call is refused with error 229.
   Afterwards: Designation and Users as before, every identity counter put
   back, no ZZ70 row left, and the session is the original login again.

   Result: one grid, one row per check. Status should be PASS for every row
   (SKIPPED where a check does not apply).

   It has no USE line: select the database in SSMS first (the test copy). It
   stops if the current database name does not start with "BMMS", or is
   BMMS. Written for compatibility level 100. Plain ASCII, LF.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

-- Step SX5 (T4/K5): the two test copies only, BMMS_Test (also the Azure copy, named BMMS_Test) and BMMS_Quality,
-- where this test is documented to run (System Manual 10, step 70); was: any BMMS% name but BMMS
IF (@CurrentDatabase NOT IN (N'BMMS_Test', N'BMMS_Quality'))
BEGIN
    RAISERROR('Current database is "%s". This test runs only on BMMS_Test or BMMS_Quality. Select one of them and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70')
BEGIN
    RAISERROR('Step 70 is not installed in "%s". Run BMMS-Fix-AppRights-Step70.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (DATABASE_PRINCIPAL_ID(N'bmms_app') IS NULL)
BEGIN
    RAISERROR('The database user bmms_app does not exist in "%s". Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
ELSE IF (USER_NAME() <> 'dbo')
BEGIN
    RAISERROR('This window does not run as dbo (an EXECUTE AS is still in effect?). Open a new query window. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#L') IS NOT NULL DROP TABLE #L;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Before') IS NOT NULL DROP TABLE #Before;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
CREATE TABLE #L (Name SYSNAME PRIMARY KEY, CallSql NVARCHAR(1000) NULL);
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(600));

-- The 26 procedures with no page caller (step PS1); the same list as the Fix
INSERT INTO #L (Name) VALUES ('GetCommitteeMemberByMeetingId'), ('sp_alterdiagram'), ('sp_creatediagram'), ('sp_dropdiagram'),
    ('sp_helpdiagramdefinition'), ('sp_helpdiagrams'), ('sp_renamediagram'), ('sp_upgraddiagrams'),
    ('spr_GetActionItemByActionItemIdUserId'), ('spr_GetActionItemByMeetingIdDeptId'), ('spr_GetActionItemByUserId'),
    ('spr_GetAlertByUserId'), ('spr_GetFollowupReportForManagement'), ('spr_GetMgrControllerByDeptId'), ('spr_GetMinutesReport'),
    ('spr_GetScheduleMeet'), ('spr_GetUserStatusByUserId'), ('spr_LockUserByUserId'), ('spr_RerouteWaitingAgendas'),
    ('spr_UpdateActionItem'), ('spr_UpdateActionItemByUserId'), ('spr_UpdateAlertByAlertUserId'), ('spr_UpdateSubjectNoByAgendaId'),
    ('spr_GetAgendaApprovedByMeetingId'), ('spr_GetAgendaBySubjectNo'), ('spr_GetMinutesByMeetingNoFromTo');
-- The 7 SSMS diagram procedures (sp_...diagram...) are denied where they exist: a copy made by BACPAC (the SSMS task
-- "Deploy Database to Microsoft Azure SQL Database") has none of them. The other 19 must all be there.
DELETE FROM #L WHERE Name LIKE 'sp[_]%diagram%' AND OBJECT_ID('dbo.' + QUOTENAME(Name), 'P') IS NULL;

-- A call of each with NULL for every parameter (built here, as dbo, from the parameter list)
UPDATE l SET CallSql = N'EXEC dbo.' + QUOTENAME(l.Name)
    + ISNULL(N' ' + STUFF((SELECT N', ' + p.name + N' = NULL' FROM sys.parameters p
                          WHERE p.object_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') ORDER BY p.parameter_id
                          FOR XML PATH('')), 1, 2, N''), N'')
FROM #L l;

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

INSERT INTO #Before
SELECT 'Designation', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Designation;
INSERT INTO #Before
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
GO

-------------------------------------------------------------------------------
-- Part 1: the rights, read as dbo
-------------------------------------------------------------------------------
DECLARE @Edition INT = CAST(SERVERPROPERTY('EngineEdition') AS INT);
DECLARE @App INT = DATABASE_PRINCIPAL_ID(N'bmms_app');
DECLARE @Site INT = CASE WHEN DB_NAME() = N'BMMS_Quality' THEN DATABASE_PRINCIPAL_ID(N'bmms_site') ELSE NULL END;
DECLARE @Roles VARCHAR(400), @Perms VARCHAR(2000);

INSERT INTO #T SELECT 'Marker: database extended property BMMS-Step70 = AppRights-Step70', 'AppRights-Step70',
       ISNULL((SELECT CAST(value AS VARCHAR(100)) FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70'), 'none');

SET @Roles = NULL;
SELECT @Roles = ISNULL(@Roles + ', ', '') + r.name
FROM sys.database_role_members m JOIN sys.database_principals r ON r.principal_id = m.role_principal_id
WHERE m.member_principal_id = @App AND r.name <> N'db_backupoperator'
ORDER BY r.name;
INSERT INTO #T SELECT 'bmms_app is in no role but db_backupoperator (no db_datareader, no db_datawriter)', 'none', ISNULL(@Roles, 'none');

IF (@Edition = 5)
    INSERT INTO #T VALUES ('SQL Server only: bmms_app keeps db_backupoperator (Backup Database). Azure SQL Database: not checked (step SP3a)', 'yes', 'SKIPPED');
ELSE
    INSERT INTO #T SELECT 'SQL Server: bmms_app keeps db_backupoperator (Backup Database)', 'yes',
           CASE WHEN IS_ROLEMEMBER(N'db_backupoperator', N'bmms_app') = 1 THEN 'yes' ELSE 'no' END;

INSERT INTO #T SELECT 'bmms_app holds CONNECT and EXECUTE on schema dbo (granted)', '1 1',
       CAST((SELECT COUNT(*) FROM sys.database_permissions WHERE grantee_principal_id = @App AND class = 0 AND permission_name = 'CONNECT' AND state IN ('G', 'W')) AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.database_permissions WHERE grantee_principal_id = @App AND class = 3 AND major_id = SCHEMA_ID('dbo') AND permission_name = 'EXECUTE' AND state IN ('G', 'W')) AS VARCHAR(4));

INSERT INTO #T SELECT 'bmms_app: DENY EXECUTE on each of the 26 no-caller procedures (on a BACPAC copy without the 7 SSMS diagram procedures: 19)',
       CAST((SELECT COUNT(*) FROM #L) AS VARCHAR(4)) + ' of ' + CAST((SELECT COUNT(*) FROM #L) AS VARCHAR(4)),
       CAST((SELECT COUNT(*) FROM #L l JOIN sys.database_permissions p ON p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') AND p.minor_id = 0
             WHERE p.grantee_principal_id = @App AND p.permission_name = 'EXECUTE' AND p.state = 'D') AS VARCHAR(4)) + ' of ' + CAST((SELECT COUNT(*) FROM #L) AS VARCHAR(4));
INSERT INTO #T SELECT 'public (which bmms_app is in) holds no data right on the database, the schema dbo or an object in it', '0',
       CAST((SELECT COUNT(*) FROM sys.database_permissions p WHERE p.grantee_principal_id = 0 AND p.state IN ('G', 'W')
               AND p.permission_name IN ('SELECT', 'INSERT', 'UPDATE', 'DELETE', 'ALTER', 'CONTROL', 'TAKE OWNERSHIP', 'REFERENCES')
               AND (p.class = 0 OR (p.class = 3 AND p.major_id = SCHEMA_ID('dbo'))
                    OR (p.class = 1 AND OBJECT_SCHEMA_NAME(p.major_id) = 'dbo' AND OBJECTPROPERTY(p.major_id, 'IsMSShipped') = 0))) AS VARCHAR(12));
INSERT INTO #T SELECT 'The 19 no-caller procedures that are not SSMS diagram procedures are all there', '19',
       CAST((SELECT COUNT(*) FROM #L WHERE Name NOT LIKE 'sp[_]%diagram%' AND OBJECT_ID('dbo.' + QUOTENAME(Name), 'P') IS NOT NULL) AS VARCHAR(4));

SET @Perms = NULL;
SELECT @Perms = ISNULL(@Perms + ', ', '') + p.state_desc + ' ' + p.permission_name + ' ' + p.class_desc
       + CASE WHEN p.class = 1 THEN ' ' + ISNULL(OBJECT_NAME(p.major_id), '?') WHEN p.class = 3 THEN ' ' + ISNULL(SCHEMA_NAME(p.major_id), '?') ELSE '' END
FROM sys.database_permissions p
WHERE p.grantee_principal_id = @App
  AND NOT (p.class = 0 AND p.permission_name = 'CONNECT' AND p.state IN ('G', 'W'))
  AND NOT (p.class = 3 AND p.major_id = SCHEMA_ID('dbo') AND p.permission_name = 'EXECUTE' AND p.state IN ('G', 'W'))
  AND NOT (p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state = 'D' AND OBJECT_NAME(p.major_id) IN (SELECT Name FROM #L))
  AND NOT (p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state IN ('G', 'W') AND p.major_id = OBJECT_ID('dbo.spr_GetDashboardApprovals'));
INSERT INTO #T SELECT 'bmms_app holds no other permission (the object grant on spr_GetDashboardApprovals of step 44 may stay)', 'none', ISNULL(@Perms, 'none');

INSERT INTO #T SELECT 'Step 56 unchanged: public denied INSERT, UPDATE, DELETE on Governance_Change_Log and EXECUTE on the two internal procedures', '5',
       CAST((SELECT COUNT(*) FROM sys.database_permissions p
             WHERE p.grantee_principal_id = DATABASE_PRINCIPAL_ID('public') AND p.class = 1 AND p.state = 'D'
               AND ((p.major_id = OBJECT_ID('dbo.Governance_Change_Log') AND p.permission_name IN ('INSERT', 'UPDATE', 'DELETE'))
                 OR (p.major_id IN (OBJECT_ID('dbo.spr_WriteGovernanceChange'), OBJECT_ID('dbo.spr_WriteGovernanceUserChanges')) AND p.permission_name = 'EXECUTE'))) AS VARCHAR(4));

IF (@Site IS NULL)
    INSERT INTO #T VALUES ('BMMS_Quality only: bmms_site has the same set as bmms_app', 'same', 'SKIPPED');
ELSE
BEGIN
    SET @Roles = NULL;
    SELECT @Roles = ISNULL(@Roles + ',', '') + r.name
    FROM sys.database_role_members m JOIN sys.database_principals r ON r.principal_id = m.role_principal_id
    WHERE m.member_principal_id = @Site ORDER BY r.name;
    SET @Perms = NULL;
    SELECT @Perms = ISNULL(@Perms + ', ', '') + p.state_desc + ' ' + p.permission_name + ' ' + p.class_desc
    FROM sys.database_permissions p
    WHERE p.grantee_principal_id = @Site
      AND NOT (p.class = 0 AND p.permission_name = 'CONNECT' AND p.state = 'G')
      AND NOT (p.class = 3 AND p.major_id = SCHEMA_ID('dbo') AND p.permission_name = 'EXECUTE' AND p.state = 'G')
      AND NOT (p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state = 'D' AND OBJECT_NAME(p.major_id) IN (SELECT Name FROM #L));
    INSERT INTO #T SELECT 'BMMS_Quality: bmms_site has role db_backupoperator only, CONNECT, EXECUTE on schema dbo and the 26 DENYs, nothing else',
           'db_backupoperator; ' + CAST((SELECT COUNT(*) FROM #L) AS VARCHAR(4)) + '; none',
           ISNULL(@Roles, 'none') + '; '
         + CAST((SELECT COUNT(*) FROM #L l JOIN sys.database_permissions p ON p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P')
                 WHERE p.grantee_principal_id = @Site AND p.permission_name = 'EXECUTE' AND p.state = 'D') AS VARCHAR(4)) + '; '
         + ISNULL(@Perms, 'none');
END
GO

-------------------------------------------------------------------------------
-- Part 2: as bmms_app, in one transaction that is rolled back
-------------------------------------------------------------------------------
SET XACT_ABORT OFF;

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
DECLARE @Edition INT = CAST(SERVERPROPERTY('EngineEdition') AS INT);
DECLARE @Sys INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                    WHERE u.IsSystem = 1 AND u.AccountStatus = 1 AND r.RoleCode = 'admin' ORDER BY u.UserId);
DECLARE @Committee INT = ISNULL((SELECT TOP 1 CommitteeId FROM Committee ORDER BY CommitteeId), 0);
DECLARE @Meeting INT = ISNULL((SELECT TOP 1 MeetingId FROM Meeting ORDER BY MeetingId), 0);
DECLARE @Sql NVARCHAR(1000), @Label VARCHAR(300), @Err INT, @Out VARCHAR(1000), @n INT, @Name SYSNAME, @Bad VARCHAR(2000);
DECLARE @Q TABLE (No INT IDENTITY(1,1), Label VARCHAR(300), Sql NVARCHAR(1000));
DECLARE @Impersonated INT = 0;

-- Table and view statements (WHERE 1 = 0: nothing could change even if one were allowed)
INSERT INTO @Q (Label, Sql) VALUES
('SELECT from Users', N'SELECT TOP 1 UserId FROM dbo.Users WHERE 1 = 0'),
('INSERT into Designation', N'INSERT INTO dbo.Designation (DesignationCode, DesignationName) SELECT DesignationCode, DesignationName FROM dbo.Designation WHERE 1 = 0'),
('UPDATE Users', N'UPDATE dbo.Users SET AccountStatus = AccountStatus WHERE 1 = 0'),
('DELETE from Agenda', N'DELETE FROM dbo.Agenda WHERE 1 = 0'),
('SELECT from App_Setting', N'SELECT TOP 1 SettingCode FROM dbo.App_Setting WHERE 1 = 0'),
('INSERT into Governance_Change_Log', N'INSERT INTO dbo.Governance_Change_Log (ChangedOn, EffectiveOn, ChangeType, Source) SELECT ChangedOn, EffectiveOn, ChangeType, Source FROM dbo.Governance_Change_Log WHERE 1 = 0'),
('SELECT from the view View_Users', N'SELECT TOP 1 UserId FROM dbo.View_Users WHERE 1 = 0');

IF OBJECT_ID('tempdb..#S8') IS NOT NULL DROP TABLE #S8;
IF OBJECT_ID('tempdb..#S24') IS NOT NULL DROP TABLE #S24;
IF OBJECT_ID('tempdb..#S25') IS NOT NULL DROP TABLE #S25;
IF OBJECT_ID('tempdb..#R') IS NOT NULL DROP TABLE #R;
IF OBJECT_ID('tempdb..#N') IS NOT NULL DROP TABLE #N;
CREATE TABLE #S8 (C1 NVARCHAR(MAX), C2 NVARCHAR(MAX), C3 NVARCHAR(MAX), C4 NVARCHAR(MAX), C5 NVARCHAR(MAX), C6 NVARCHAR(MAX), C7 NVARCHAR(MAX), C8 NVARCHAR(MAX));
CREATE TABLE #S24 (C1 NVARCHAR(MAX), C2 NVARCHAR(MAX), C3 NVARCHAR(MAX), C4 NVARCHAR(MAX), C5 NVARCHAR(MAX), C6 NVARCHAR(MAX), C7 NVARCHAR(MAX), C8 NVARCHAR(MAX),
                   C9 NVARCHAR(MAX), C10 NVARCHAR(MAX), C11 NVARCHAR(MAX), C12 NVARCHAR(MAX), C13 NVARCHAR(MAX), C14 NVARCHAR(MAX), C15 NVARCHAR(MAX), C16 NVARCHAR(MAX),
                   C17 NVARCHAR(MAX), C18 NVARCHAR(MAX), C19 NVARCHAR(MAX), C20 NVARCHAR(MAX), C21 NVARCHAR(MAX), C22 NVARCHAR(MAX), C23 NVARCHAR(MAX), C24 NVARCHAR(MAX));
CREATE TABLE #S25 (C1 NVARCHAR(MAX), C2 NVARCHAR(MAX), C3 NVARCHAR(MAX), C4 NVARCHAR(MAX), C5 NVARCHAR(MAX), C6 NVARCHAR(MAX), C7 NVARCHAR(MAX), C8 NVARCHAR(MAX),
                   C9 NVARCHAR(MAX), C10 NVARCHAR(MAX), C11 NVARCHAR(MAX), C12 NVARCHAR(MAX), C13 NVARCHAR(MAX), C14 NVARCHAR(MAX), C15 NVARCHAR(MAX), C16 NVARCHAR(MAX),
                   C17 NVARCHAR(MAX), C18 NVARCHAR(MAX), C19 NVARCHAR(MAX), C20 NVARCHAR(MAX), C21 NVARCHAR(MAX), C22 NVARCHAR(MAX), C23 NVARCHAR(MAX), C24 NVARCHAR(MAX), C25 NVARCHAR(MAX));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
CREATE TABLE #N (n NVARCHAR(200));

BEGIN TRANSACTION;

EXECUTE AS USER = 'bmms_app';
SET @Impersonated = 1;

BEGIN TRY
    INSERT INTO @T SELECT 'The checks below run as the database user bmms_app', 'bmms_app', USER_NAME();

    -- Tables and a view: error 229 (permission denied)
    DECLARE QCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Label, Sql FROM @Q ORDER BY No;
    OPEN QCursor;
    FETCH NEXT FROM QCursor INTO @Label, @Sql;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        SET @Err = 0;
        BEGIN TRY
            EXEC sp_executesql @Sql;
        END TRY
        BEGIN CATCH
            SET @Err = ERROR_NUMBER();
        END CATCH
        INSERT INTO @T SELECT 'As bmms_app: ' + @Label + ' refused (error 229)', 'error 229', 'error ' + CAST(@Err AS VARCHAR(12));
        FETCH NEXT FROM QCursor INTO @Label, @Sql;
    END
    CLOSE QCursor;
    DEALLOCATE QCursor;

    -- The procedures the pages call still work
    SET @Out = 'ok';
    BEGIN TRY
        INSERT INTO #S8 EXEC dbo.spr_GetUserAccessState @UserId = @Sys;
        SET @Out = 'ok, ' + CAST((SELECT COUNT(*) FROM #S8) AS VARCHAR(12)) + ' row';
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: spr_GetUserAccessState (the session check of every signed-in page) runs, one row for the system account', 'ok, 1 row', @Out;

    DELETE FROM #S8;
    BEGIN TRY
        INSERT INTO #S8 EXEC dbo.spr_GetDesignation @StatusId = -1;
        SET @Out = CASE WHEN (SELECT COUNT(*) FROM #S8) > 0 THEN 'ok, rows' ELSE 'ok, no rows' END;
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: the lookup spr_GetDesignation runs and returns the designations', 'ok, rows', @Out;

    BEGIN TRY
        INSERT INTO #S25 EXEC dbo.spr_GetCommitteeMemberForUnTag @CommitteeId = @Committee;
        SET @Out = 'ok';
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: spr_GetCommitteeMemberForUnTag (step 68, Committee Member Tag / UnTag) runs', 'ok', @Out;

    BEGIN TRY
        INSERT INTO #S24 EXEC dbo.spr_GetMeetingListForMaster @CommitteeId = @Committee;
        SET @Out = 'ok';
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: spr_GetMeetingListForMaster (step 68, Meeting Master) runs', 'ok', @Out;

    DELETE FROM #S24;
    BEGIN TRY
        INSERT INTO #S24 EXEC dbo.spr_GetCommitteeMemberByMeetingId @MeetingId = @Meeting;
        SET @Out = 'ok';
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: spr_GetCommitteeMemberByMeetingId (Notice, Reports) runs; only GetCommitteeMemberByMeetingId is denied', 'ok', @Out;

    -- A write through a procedure that calls fn_ActingUserRefusal (rolled back at the end)
    BEGIN TRY
        INSERT INTO #R (Result, Reason, ReasonDetail)
        EXEC dbo.spr_AddEditDesignation @Code = 'Save', @DesignationId = 0, @DesignationCode = 'ZZ70', @DesignationName = 'ZZ70 designation',
             @StatusId = 1, @CreatedOn = '20261211', @CreatedBy = @Sys, @UpdatedOn = '20261211', @UpdatedBy = @Sys;
        SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM #R), 'no row');
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: spr_AddEditDesignation Save by the system account (fn_ActingUserRefusal inside) writes the row', 'Result 1, Reason 0', @Out;

    -- The SQL text the code sends (BMMSDAL UserDB.HasUserHistory, MinutesDB.HasDueDateParameter, AgendaDB.HasChangedFieldsParameter, UtilitiesDB)
    DELETE FROM #N;
    BEGIN TRY
        INSERT INTO #N EXEC sp_executesql N'SELECT CASE WHEN OBJECT_ID(''dbo.spr_GetUserDepartmentMap'', ''P'') IS NOT NULL AND EXISTS (SELECT 1 FROM sys.parameters WHERE object_id = OBJECT_ID(''dbo.spr_AddEditUser'') AND name = ''@DepartmentIds'') THEN 1 ELSE 0 END AS n';
        INSERT INTO #N EXEC sp_executesql N'SELECT COUNT(*) AS n FROM sys.parameters WHERE object_id = OBJECT_ID(''dbo.spr_UpdateMinutes'') AND name = ''@DueDate''';
        INSERT INTO #N EXEC sp_executesql N'SELECT COUNT(*) AS n FROM sys.parameters WHERE object_id = OBJECT_ID(''dbo.spr_AddEditAgenda'') AND name = ''@ChangedFields''';
        INSERT INTO #N EXEC sp_executesql N'SELECT COUNT(*) AS n FROM sys.parameters WHERE object_id = OBJECT_ID(''dbo.spr_AddEditAgendaByController'') AND name = ''@ChangedFields''';
        INSERT INTO #N EXEC sp_executesql N'SELECT COUNT(*) AS n FROM sys.parameters WHERE object_id = OBJECT_ID(''dbo.spr_AddEditAgendaByManager'') AND name = ''@ChangedFields''';
        SET @Out = NULL;
        SELECT @Out = ISNULL(@Out + ' ', '') + CAST(n AS VARCHAR(10)) FROM #N;
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: the text checks of the code see the procedures: HasUserHistory, HasDueDateParameter, HasChangedFieldsParameter (3 agenda procedures)',
           '1 1 1 1 1', ISNULL(@Out, 'none');

    DELETE FROM #N;
    BEGIN TRY
        INSERT INTO #N EXEC sp_executesql N'SELECT DB_NAME() AS DatabaseName';
        INSERT INTO #N EXEC sp_executesql N'SELECT CAST(SERVERPROPERTY(''EngineEdition'') AS int)';
        SET @Out = CASE WHEN (SELECT COUNT(*) FROM #N WHERE n = DB_NAME()) = 1 AND (SELECT COUNT(*) FROM #N WHERE n = CAST(@Edition AS NVARCHAR(10))) = 1 THEN 'ok' ELSE 'unexpected' END;
    END TRY
    BEGIN CATCH
        SET @Out = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
    END CATCH
    INSERT INTO @T SELECT 'As bmms_app: SELECT DB_NAME() (Reset Database page) and SERVERPROPERTY(''EngineEdition'') (Backup Database page) work', 'ok', @Out;

    IF (@Edition = 5)
        INSERT INTO @T VALUES ('SQL Server only: as bmms_app, BACKUP DATABASE is allowed. Azure SQL Database (edition 5): skipped, Backup Database is not offered there', 'yes', 'SKIPPED');
    ELSE
        INSERT INTO @T SELECT 'SQL Server: as bmms_app, BACKUP DATABASE is allowed (Backup Database page)', 'yes',
               CASE WHEN HAS_PERMS_BY_NAME(DB_NAME(), 'DATABASE', 'BACKUP DATABASE') = 1 THEN 'yes' ELSE 'no' END;

    -- The 26 no-caller procedures: no permission, and a call is refused
    SET @Bad = NULL;
    SELECT @Bad = ISNULL(@Bad + ', ', '') + Name FROM #L WHERE ISNULL(HAS_PERMS_BY_NAME('dbo.' + QUOTENAME(Name), 'OBJECT', 'EXECUTE'), 0) <> 0;
    INSERT INTO @T SELECT 'As bmms_app: no EXECUTE permission on any of the 26 no-caller procedures', 'none', ISNULL(@Bad, 'none');

    SET @Bad = NULL;
    SET @n = 0;
    DECLARE LCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name, CallSql FROM #L ORDER BY Name;
    OPEN LCursor;
    FETCH NEXT FROM LCursor INTO @Name, @Sql;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        SET @Err = 0;
        BEGIN TRY
            EXEC sp_executesql @Sql;
        END TRY
        BEGIN CATCH
            SET @Err = ERROR_NUMBER();
        END CATCH
        IF (@Err = 229)
            SET @n = @n + 1;
        ELSE
            SET @Bad = LEFT(ISNULL(@Bad + ', ', '') + @Name + ' (' + CASE WHEN @Err = 0 THEN 'ran' ELSE 'error ' + CAST(@Err AS VARCHAR(12)) END + ')', 2000);
        FETCH NEXT FROM LCursor INTO @Name, @Sql;
    END
    CLOSE LCursor;
    DEALLOCATE LCursor;
    INSERT INTO @T SELECT 'As bmms_app: a call of each of the 26 no-caller procedures is refused (error 229)', CAST((SELECT COUNT(*) FROM #L) AS VARCHAR(4)) + ' refused; none other',
           CAST(@n AS VARCHAR(4)) + ' refused; ' + ISNULL(@Bad, 'none other');
END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error - tests after this point did not run', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ' line ' + CAST(ERROR_LINE() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 300));
END CATCH

-- Back to the original user on every path
IF (@Impersonated = 1 AND USER_NAME() = 'bmms_app')
    REVERT;

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;

DROP TABLE #S8;
DROP TABLE #S24;
DROP TABLE #S25;
DROP TABLE #R;
DROP TABLE #N;
GO

-- A batch that stopped before its REVERT leaves the impersonation in the session: end it here
IF (USER_NAME() = 'bmms_app')
    REVERT;
IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;
GO

-- Every identity counter as before the test (a rolled-back insert still moves it)
DECLARE @TableName SYSNAME, @SavedValue BIGINT, @SeedValue BIGINT, @IncrementValue BIGINT, @Sql NVARCHAR(400);
DECLARE IdentCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT TableName, SavedValue, SeedValue, IncrementValue FROM #Ident;

OPEN IdentCursor;
FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;

WHILE (@@FETCH_STATUS = 0)
BEGIN
    IF (@SavedValue IS NOT NULL
        OR EXISTS (SELECT 1 FROM sys.identity_columns ic
                   WHERE ic.object_id = OBJECT_ID('dbo.' + QUOTENAME(@TableName)) AND ic.last_value IS NOT NULL))
    BEGIN
        SET @Sql = N'DBCC CHECKIDENT (''dbo.' + QUOTENAME(@TableName) + N''', RESEED, '
                 + CAST(ISNULL(@SavedValue, @SeedValue - @IncrementValue) AS NVARCHAR(20)) + N') WITH NO_INFOMSGS';
        EXEC sp_executesql @Sql;
    END

    FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
END

CLOSE IdentCursor;
DEALLOCATE IdentCursor;

DECLARE @After TABLE (Name VARCHAR(100), Value VARCHAR(600));
INSERT INTO @After
SELECT 'Designation', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Designation;
INSERT INTO @After
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before (count and checksum)', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: every identity counter that had a value is as before the test', '0 differ',
       CAST((SELECT COUNT(*) FROM #Ident i
             JOIN sys.tables t ON t.name = i.TableName
             JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12)) + ' differ';

DECLARE @TranNow INT = @@TRANCOUNT;   -- read here: inside an INSERT, @@TRANCOUNT counts the statement's own transaction
INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the test: no ZZ70 designation left; the session runs as dbo again, no transaction open', '0 dbo 0',
       CAST((SELECT COUNT(*) FROM Designation WHERE DesignationCode = 'ZZ70') AS VARCHAR(12)) + ' ' + USER_NAME() + ' ' + CAST(@TranNow AS VARCHAR(4));

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = 'SKIPPED' THEN 'SKIPPED'
            WHEN Actual = Expected THEN 'PASS'
            ELSE 'FAIL' END AS Status
FROM #T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND (Actual <> Expected OR Actual IS NULL) THEN 1 ELSE 0 END) AS Failed,
       SUM(CASE WHEN Actual = 'SKIPPED' THEN 1 ELSE 0 END) AS Skipped
FROM #T;

DROP TABLE #T;
DROP TABLE #L;
DROP TABLE #Ident;
DROP TABLE #Before;
GO

SET NOEXEC OFF;
GO

/* ============================================================================
   BMMS - The application user reaches data only through procedures
   (step 70, step AR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner requirement AR1 (plan approved 2026-12-11 with Q1 to Q5 and
   changes C1 to C6). Every data access of the site is a stored procedure
   owned by dbo (step SP3a, A4; checked again for AR1), so the application's
   database user bmms_app needs no table right: the procedures reach the
   tables through ownership chaining. Until this step bmms_app also had
   db_datareader and db_datawriter, so a stolen connection string could read
   and change every table directly.

   What it does (one transaction):
     1. bmms_app leaves db_datareader and db_datawriter.
     2. DENY EXECUTE to bmms_app on the 26 procedures that no page calls (the
        list of step PS1, Database/README.md; owner decision D1: they are
        dropped in a later clean-up step). The 7 SSMS diagram procedures
        among them are denied where they exist: a copy made by BACPAC (the
        SSMS task "Deploy Database to Microsoft Azure SQL Database") has
        none of them, and then 19 DENYs are the whole of it.
     3. The marker: the database extended property BMMS-Step70 with the value
        AppRights-Step70 (no procedure changes in this step, so the marker
        cannot be in a procedure text).
     On BMMS_Quality only (the tester's database, owner Q1) the same 1 and 2
     for the site copy's user bmms_site, when it exists.
   What stays: CONNECT; EXECUTE on schema dbo; db_backupoperator on SQL
   Server (Backup Database); the object grant on spr_GetDashboardApprovals;
   the step 56 DENYs to public. On Azure SQL Database (engine edition 5)
   db_backupoperator is not touched (step SP3a has its own script).

   Reset Database (owner decision D2): it fails as bmms_app before and after
   this step at its first DBCC CHECKIDENT (error 2557; DBCC needs table
   ownership). Before this step the first is the dynamic reseed of
   ActionItem_User_Map; after it bmms_app sees no table in the catalog views,
   so the first is the fixed reseed of Audit_Trail_Master. Either way the
   reset is rolled back and nothing is changed (BMMS-Test-ResetAsApp-Step70.sql).

   It stops, changing nothing, when:
     - the database name does not start with BMMS, or is exactly BMMS (owner
       decision AR1: not run on the live database in this step);
     - a transaction is open in the window;
     - step 69 is not installed (its 10 markers);
     - bmms_app is missing, or (SQL Server) not linked to its login: then it
       prints the relink line;
     - bmms_app has no EXECUTE on schema dbo (the site would stop), or is in
       a role other than db_backupoperator, db_datareader, db_datawriter;
     - bmms_app (or bmms_site) holds another grant that reaches tables, or
       public holds a data right on the database, the schema dbo or an
       object in it (take it away by hand first);
     - one of the 19 that are not diagram procedures is missing, or one of
       the 26 has an explicit GRANT to bmms_app (or
       bmms_site) that the Rollback could not put back;
     - a module other than spr_sys_ResetDatabase runs dynamic SQL, a module
       has an owner other than the schema owner or a schema other than dbo,
       or a module runs EXECUTE AS other than the SSMS diagram objects (as
       dbo): each would need a table right that bmms_app no longer has.

   It is safe to run again (each part says Done or Already so).
   BMMS-Rollback-AppRights-Step70.sql puts back the standard rights from
   before step 70 (see its header).
   Install: after step 69, on every database (BMMS_Test, BMMS_Quality through
   Tests/_runner/Update-Baseline.ps1, the Base Laptop, Azure). No build goes
   with it: the code is unchanged. After a restore, relink bmms_app first.

   It has no USE line: select the database in SSMS first (the test copy).
   Written for compatibility level 100. The file is plain ASCII, LF.
   If you install from the command line, use sqlcmd -I (quoted identifiers ON);
   installing from SSMS already does this.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Edition INT = CAST(SERVERPROPERTY('EngineEdition') AS INT);
DECLARE @Step69 INT;
DECLARE @AppId INT = DATABASE_PRINCIPAL_ID(N'bmms_app');
DECLARE @SiteId INT = CASE WHEN DB_NAME() = N'BMMS_Quality' THEN DATABASE_PRINCIPAL_ID(N'bmms_site') ELSE NULL END;
DECLARE @Linked INT;
DECLARE @SchemaExec INT;
DECLARE @OtherRoles NVARCHAR(1000);
DECLARE @Missing NVARCHAR(2000);
DECLARE @Granted NVARCHAR(2000);
DECLARE @Dynamic NVARCHAR(2000);
DECLARE @Owners NVARCHAR(2000);
DECLARE @ExecAs NVARCHAR(2000);

-- The 26 procedures with no page caller (step PS1)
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

SELECT @Step69 = COUNT(*)
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId'), ('spr_UpdateAlertByMeetingId'), ('spr_AddEditAuditTrailSqlBackup'),
             ('spr_UpdateAlertByUserId'), ('spr_RemoveAlertForUser'), ('spr_SaveSendMail'), ('spr_GetAuditTrailMasterByUserId'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaCreationMailId'), ('spr_GetAgendaUpdateMailId')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ProcedureSweep-Step69%';

SET @Linked = CASE WHEN @AppId IS NULL THEN 0
                   WHEN @Edition = 5 THEN 1   -- Azure: the login is in master and not visible here; the site's sign-in proves the link
                   WHEN ISNULL(SUSER_SNAME((SELECT sid FROM sys.database_principals WHERE principal_id = @AppId)), N'') = N'bmms_app' THEN 1
                   ELSE 0 END;

SET @SchemaExec = (SELECT COUNT(*) FROM sys.database_permissions
                   WHERE grantee_principal_id = @AppId AND class = 3 AND major_id = SCHEMA_ID('dbo')
                     AND permission_name = 'EXECUTE' AND state IN ('G', 'W'));

SELECT @OtherRoles = ISNULL(@OtherRoles + ', ', '') + USER_NAME(m.member_principal_id) + ' in ' + r.name
FROM sys.database_role_members m
JOIN sys.database_principals r ON r.principal_id = m.role_principal_id
WHERE m.member_principal_id IN (@AppId, ISNULL(@SiteId, -1))
  AND r.name NOT IN (N'db_backupoperator', N'db_datareader', N'db_datawriter');

SELECT @Missing = ISNULL(@Missing + ', ', '') + l.Name FROM @L l WHERE OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') IS NULL;

SELECT @Granted = ISNULL(@Granted + ', ', '') + USER_NAME(p.grantee_principal_id) + ': ' + l.Name
FROM @L l
JOIN sys.database_permissions p ON p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P')
WHERE p.grantee_principal_id IN (@AppId, ISNULL(@SiteId, -1)) AND p.state IN ('G', 'W');

-- Dynamic SQL: sp_executesql, or EXEC / EXECUTE followed by "(" (also after spaces, tabs or line breaks)
SELECT @Dynamic = ISNULL(@Dynamic + ', ', '') + OBJECT_NAME(m.object_id)
FROM sys.sql_modules m
WHERE m.object_id <> ISNULL(OBJECT_ID('dbo.spr_sys_ResetDatabase'), 0)
  AND (m.definition LIKE '%sp[_]executesql%'
       OR REPLACE(REPLACE(REPLACE(REPLACE(UPPER(m.definition), CHAR(13), ''), CHAR(10), ''), CHAR(9), ''), ' ', '') LIKE '%EXEC(%'
       OR REPLACE(REPLACE(REPLACE(REPLACE(UPPER(m.definition), CHAR(13), ''), CHAR(10), ''), CHAR(9), ''), ' ', '') LIKE '%EXECUTE(%')
  AND OBJECT_NAME(m.object_id) NOT IN ('fn_diagramobjects', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram',
                                       'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams');

SELECT @Owners = ISNULL(@Owners + ', ', '') + SCHEMA_NAME(o.schema_id) + '.' + o.name
FROM sys.objects o
WHERE o.is_ms_shipped = 0 AND o.type IN ('P', 'FN', 'IF', 'TF', 'V', 'U', 'TR')
  AND (o.principal_id IS NOT NULL OR o.schema_id <> SCHEMA_ID('dbo'));
IF ((SELECT principal_id FROM sys.schemas WHERE name = 'dbo') <> 1)
    SET @Owners = ISNULL(@Owners + ', ', '') + 'the schema dbo is not owned by dbo';

-- A right that reaches tables besides the two roles: any grant to bmms_app (or bmms_site) but CONNECT, EXECUTE on schema
-- dbo and EXECUTE on spr_GetDashboardApprovals (step 44); a data right of public on the database, the schema dbo or an
-- object in it (bmms_app holds what public holds)
DECLARE @Wider NVARCHAR(2000);
SELECT @Wider = LEFT(ISNULL(@Wider + ', ', '') + USER_NAME(p.grantee_principal_id) + ': ' + p.state_desc + ' ' + p.permission_name
       + CASE p.class WHEN 1 THEN ' on ' + ISNULL(OBJECT_NAME(p.major_id), '?') WHEN 3 THEN ' on schema ' + ISNULL(SCHEMA_NAME(p.major_id), '?')
                      WHEN 0 THEN ' on the database' ELSE ' (' + p.class_desc + ')' END, 2000)
FROM sys.database_permissions p
WHERE (p.grantee_principal_id IN (@AppId, ISNULL(@SiteId, -1)) AND p.state IN ('G', 'W')
       AND NOT (p.class = 0 AND p.permission_name = 'CONNECT')
       AND NOT (p.class = 3 AND p.major_id = SCHEMA_ID('dbo') AND p.permission_name = 'EXECUTE')
       AND NOT (p.class = 1 AND p.minor_id = 0 AND p.major_id = ISNULL(OBJECT_ID('dbo.spr_GetDashboardApprovals', 'P'), -1) AND p.permission_name = 'EXECUTE')
       AND NOT (p.class = 1 AND p.state IN ('G', 'W') AND p.permission_name = 'EXECUTE' AND OBJECT_NAME(p.major_id) IN (SELECT Name FROM @L)))
   OR (p.grantee_principal_id = 0 AND p.state IN ('G', 'W')
  AND p.permission_name IN ('SELECT', 'INSERT', 'UPDATE', 'DELETE', 'ALTER', 'CONTROL', 'TAKE OWNERSHIP', 'REFERENCES')
  AND (p.class = 0 OR (p.class = 3 AND p.major_id = SCHEMA_ID('dbo'))
       OR (p.class = 1 AND OBJECT_SCHEMA_NAME(p.major_id) = 'dbo' AND OBJECTPROPERTY(p.major_id, 'IsMSShipped') = 0)));

SELECT @ExecAs = ISNULL(@ExecAs + ', ', '') + OBJECT_NAME(m.object_id)
FROM sys.sql_modules m
WHERE m.execute_as_principal_id IS NOT NULL
  AND NOT (m.execute_as_principal_id = 1
           AND OBJECT_NAME(m.object_id) IN ('fn_diagramobjects', 'sp_alterdiagram', 'sp_creatediagram', 'sp_dropdiagram',
                                            'sp_helpdiagramdefinition', 'sp_helpdiagrams', 'sp_renamediagram', 'sp_upgraddiagrams'));

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the test copy of the BMMS database and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@CurrentDatabase = 'BMMS')
BEGIN
    RAISERROR('Current database is "%s". Step 70 is not run on the live database (owner decision AR1); use the test copy. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
ELSE IF (@Step69 <> 10)
BEGIN
    RAISERROR('Step 69 (BMMS-Fix-ProcedureSweep-Step69.sql) is not installed in "%s" (%d of 10 procedures). The steps are installed in order: run step 69 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase, @Step69);
    SET NOEXEC ON;
END
ELSE IF (@AppId IS NULL)
BEGIN
    RAISERROR('The database user bmms_app does not exist in "%s". This step changes the rights of that user only. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Linked = 0)
BEGIN
    RAISERROR('The database user bmms_app is not linked to its login (after a restore). Run ALTER USER bmms_app WITH LOGIN = bmms_app; and then this script again. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
ELSE IF (@SchemaExec = 0)
BEGIN
    RAISERROR('bmms_app has no EXECUTE on schema dbo in "%s": without the two roles the site could not run. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@OtherRoles IS NOT NULL)
BEGIN
    RAISERROR('A role other than db_backupoperator, db_datareader and db_datawriter: %s. Take it away first (it gives more than this step leaves). Nothing was changed.', 16, 1, @OtherRoles);
    SET NOEXEC ON;
END
ELSE IF (@Missing IS NOT NULL)
BEGIN
    RAISERROR('These procedures of the no-caller list are missing in "%s": %s. Nothing was changed.', 16, 1, @CurrentDatabase, @Missing);
    SET NOEXEC ON;
END
ELSE IF (@Granted IS NOT NULL)
BEGIN
    RAISERROR('An explicit GRANT on a no-caller procedure (%s): the Rollback could not put it back after the DENY. Revoke it first. Nothing was changed.', 16, 1, @Granted);
    SET NOEXEC ON;
END
ELSE IF (@Wider IS NOT NULL)
BEGIN
    RAISERROR('A right that reaches tables besides db_datareader and db_datawriter: %s. This step would leave it in place. Take it away by hand first (REVOKE), then run this script again; ask the developer if it is needed. Nothing was changed.', 16, 1, @Wider);
    SET NOEXEC ON;
END
ELSE IF (@Dynamic IS NOT NULL)
BEGIN
    RAISERROR('Dynamic SQL in %s: it runs with the caller''s rights and would need a table right. Do not install step 70; give this message to the developer. Nothing was changed.', 16, 1, @Dynamic);
    SET NOEXEC ON;
END
ELSE IF (@Owners IS NOT NULL)
BEGIN
    RAISERROR('Objects outside the schema dbo or with an owner of their own (%s): ownership chaining would break. Do not install step 70; give this message to the developer. Nothing was changed.', 16, 1, @Owners);
    SET NOEXEC ON;
END
ELSE IF (@ExecAs IS NOT NULL)
BEGIN
    RAISERROR('EXECUTE AS in %s: not expected (the module runs as another user). Do not install step 70; give this message to the developer. Nothing was changed.', 16, 1, @ExecAs);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME() + ' (engine edition ' + CAST(SERVERPROPERTY('EngineEdition') AS VARCHAR(5)) + ')';
GO

-------------------------------------------------------------------------------
-- The change, in one transaction
-------------------------------------------------------------------------------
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
DECLARE @u SYSNAME, @p SYSNAME, @sql NVARCHAR(400), @Denied INT, @Already INT;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE UserCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @Users ORDER BY Name;
    OPEN UserCursor;
    FETCH NEXT FROM UserCursor INTO @u;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        IF (IS_ROLEMEMBER(N'db_datareader', @u) = 1)
        BEGIN
            SET @sql = N'ALTER ROLE db_datareader DROP MEMBER ' + QUOTENAME(@u) + N';';
            EXEC sp_executesql @sql;
            INSERT INTO @Log VALUES ('Done: ' + @u + ' left db_datareader.');
        END
        ELSE
            INSERT INTO @Log VALUES ('Already so: ' + @u + ' is not in db_datareader.');

        IF (IS_ROLEMEMBER(N'db_datawriter', @u) = 1)
        BEGIN
            SET @sql = N'ALTER ROLE db_datawriter DROP MEMBER ' + QUOTENAME(@u) + N';';
            EXEC sp_executesql @sql;
            INSERT INTO @Log VALUES ('Done: ' + @u + ' left db_datawriter.');
        END
        ELSE
            INSERT INTO @Log VALUES ('Already so: ' + @u + ' is not in db_datawriter.');

        SET @Denied = 0;
        SET @Already = 0;
        DECLARE ProcCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM @L ORDER BY Name;
        OPEN ProcCursor;
        FETCH NEXT FROM ProcCursor INTO @p;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            IF EXISTS (SELECT 1 FROM sys.database_permissions
                       WHERE class = 1 AND major_id = OBJECT_ID('dbo.' + QUOTENAME(@p), 'P') AND minor_id = 0
                         AND grantee_principal_id = DATABASE_PRINCIPAL_ID(@u) AND permission_name = 'EXECUTE' AND state = 'D')
                SET @Already = @Already + 1;
            ELSE
            BEGIN
                SET @sql = N'DENY EXECUTE ON OBJECT::dbo.' + QUOTENAME(@p) + N' TO ' + QUOTENAME(@u) + N';';
                EXEC sp_executesql @sql;
                SET @Denied = @Denied + 1;
            END
            FETCH NEXT FROM ProcCursor INTO @p;
        END
        CLOSE ProcCursor;
        DEALLOCATE ProcCursor;
        INSERT INTO @Log VALUES (CASE WHEN @Denied > 0 THEN 'Done: ' ELSE 'Already so: ' END + @u + ': DENY EXECUTE on the '
                                 + CAST(@Denied + @Already AS VARCHAR(4)) + ' no-caller procedures of this database ('
                                 + CAST(@Denied AS VARCHAR(4)) + ' added, ' + CAST(@Already AS VARCHAR(4)) + ' already there).');

        FETCH NEXT FROM UserCursor INTO @u;
    END
    CLOSE UserCursor;
    DEALLOCATE UserCursor;

    IF NOT EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70')
    BEGIN
        EXEC sp_addextendedproperty @name = N'BMMS-Step70', @value = N'AppRights-Step70';
        INSERT INTO @Log VALUES ('Done: marker BMMS-Step70 = AppRights-Step70 (database extended property).');
    END
    ELSE IF ((SELECT CAST(value AS NVARCHAR(100)) FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70') <> N'AppRights-Step70')
    BEGIN
        EXEC sp_updateextendedproperty @name = N'BMMS-Step70', @value = N'AppRights-Step70';
        INSERT INTO @Log VALUES ('Done: marker BMMS-Step70 set to AppRights-Step70.');
    END
    ELSE
        INSERT INTO @Log VALUES ('Already so: marker BMMS-Step70 = AppRights-Step70.');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    DECLARE @ErrNumber INT = ERROR_NUMBER();
    DECLARE @ErrText NVARCHAR(2048) = ERROR_MESSAGE();
    IF (XACT_STATE() <> 0)
        ROLLBACK TRANSACTION;
    DELETE FROM @Log;
    RAISERROR('Step 70 failed; nothing was changed (all rolled back): error %d: %s', 16, 1, @ErrNumber, @ErrText);
END CATCH

-- Printed after the commit, so a line says only what was kept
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

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @App INT = DATABASE_PRINCIPAL_ID(N'bmms_app');
DECLARE @L TABLE (Name SYSNAME PRIMARY KEY);
INSERT INTO @L VALUES ('GetCommitteeMemberByMeetingId'), ('sp_alterdiagram'), ('sp_creatediagram'), ('sp_dropdiagram'),
    ('sp_helpdiagramdefinition'), ('sp_helpdiagrams'), ('sp_renamediagram'), ('sp_upgraddiagrams'),
    ('spr_GetActionItemByActionItemIdUserId'), ('spr_GetActionItemByMeetingIdDeptId'), ('spr_GetActionItemByUserId'),
    ('spr_GetAlertByUserId'), ('spr_GetFollowupReportForManagement'), ('spr_GetMgrControllerByDeptId'), ('spr_GetMinutesReport'),
    ('spr_GetScheduleMeet'), ('spr_GetUserStatusByUserId'), ('spr_LockUserByUserId'), ('spr_RerouteWaitingAgendas'),
    ('spr_UpdateActionItem'), ('spr_UpdateActionItemByUserId'), ('spr_UpdateAlertByAlertUserId'), ('spr_UpdateSubjectNoByAgendaId'),
    ('spr_GetAgendaApprovedByMeetingId'), ('spr_GetAgendaBySubjectNo'), ('spr_GetMinutesByMeetingNoFromTo');
DELETE FROM @L WHERE Name LIKE 'sp[_]%diagram%' AND OBJECT_ID('dbo.' + QUOTENAME(Name), 'P') IS NULL;
DECLARE @Want INT = (SELECT COUNT(*) FROM @L);
DECLARE @Deny INT;
SELECT @Deny = COUNT(*)
FROM @L l
JOIN sys.database_permissions p ON p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') AND p.minor_id = 0
WHERE p.grantee_principal_id = @App AND p.permission_name = 'EXECUTE' AND p.state = 'D';
DECLARE @Done VARCHAR(300) = 'Step 70 installed: bmms_app has no db_datareader and no db_datawriter, and is denied the '
      + CAST(@Want AS VARCHAR(4)) + ' no-caller procedures of this database'
      + CASE WHEN @Want < 26 THEN ' (the 26 less the ' + CAST(26 - @Want AS VARCHAR(4)) + ' SSMS diagram procedures it does not have).' ELSE '.' END;

-- On BMMS_Quality the same for bmms_site
DECLARE @Site INT = CASE WHEN DB_NAME() = N'BMMS_Quality' THEN DATABASE_PRINCIPAL_ID(N'bmms_site') ELSE NULL END;
DECLARE @SiteOk INT = CASE WHEN @Site IS NULL THEN 1
                           WHEN IS_ROLEMEMBER(N'db_datareader', N'bmms_site') = 0 AND IS_ROLEMEMBER(N'db_datawriter', N'bmms_site') = 0
                                AND (SELECT COUNT(*) FROM @L l JOIN sys.database_permissions p ON p.class = 1 AND p.major_id = OBJECT_ID('dbo.' + QUOTENAME(l.Name), 'P') AND p.minor_id = 0
                                     WHERE p.grantee_principal_id = @Site AND p.permission_name = 'EXECUTE' AND p.state = 'D') = @Want THEN 1
                           ELSE 0 END;
IF (IS_ROLEMEMBER(N'db_datareader', N'bmms_app') = 0 AND IS_ROLEMEMBER(N'db_datawriter', N'bmms_app') = 0 AND @Deny = @Want AND @Want >= 19 AND @SiteOk = 1
    AND EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70' AND CAST(value AS NVARCHAR(100)) = N'AppRights-Step70'))
BEGIN
    PRINT @Done;
    IF (CAST(SERVERPROPERTY('EngineEdition') AS INT) = 5)
        PRINT 'Azure SQL Database: db_backupoperator was not touched (step SP3a).';
    ELSE
        PRINT 'SQL Server: db_backupoperator kept (Backup Database).';
END
ELSE
    RAISERROR('Step 70 is not complete: check the messages above.', 16, 1);
GO

SET NOEXEC OFF;
GO

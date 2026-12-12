/* ============================================================================
   BMMS - Reset Database as the application user: the proof of owner
   decision D2 (step 70, step AR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASES ONLY: it runs on BMMS_Test and BMMS_Quality and stops on
   any other name. Run it BEFORE and AFTER BMMS-Fix-AppRights-Step70.sql, in
   a NEW query window each time. It changes no right and keeps no change.

   Owner decision D2: Reset Database is not fixed in step AR1. As bmms_app it
   fails at its first DBCC CHECKIDENT (error 2557: DBCC needs table
   ownership) and rolls everything back. This script calls
   spr_sys_ResetDatabase AS bmms_app (EXECUTE AS USER = 'bmms_app'; REVERT on
   every path) with the active system account and the database's own name,
   exactly as the Reset Database page does, and checks:
     * the call is refused with error 50000 whose text holds error 2557;
     * the table named in it: before step 70 one of the tables of the
       dynamic reseed (on the databases seen so far ActionItem_User_Map);
       after step 70 Audit_Trail_Master, the first fixed reseed (bmms_app
       then sees no table in sys.identity_columns, so the dynamic reseed has
       nothing to do);
     * no transaction is left open;
     * every table has the same number of rows, and every identity counter
       the same value, as before the call.
   Safety net: the call runs inside an outer transaction that is rolled
   back, so even an unexpected success would be undone; an identity counter
   found changed afterwards is put back and reported.

   Result: one grid, one row per check. Status should be PASS for every row.

   It has no USE line: select the database in SSMS first. Written for
   compatibility level 100. Plain ASCII, LF.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase NOT IN (N'BMMS_Test', N'BMMS_Quality'))
BEGIN
    RAISERROR('Current database is "%s". This proof runs on BMMS_Test or BMMS_Quality only. Nothing was changed.', 16, 1, @CurrentDatabase);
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
ELSE IF (DATABASE_PRINCIPAL_ID(N'bmms_app') IS NULL OR OBJECT_ID('dbo.spr_sys_ResetDatabase', 'P') IS NULL)
BEGIN
    RAISERROR('The user bmms_app or the procedure spr_sys_ResetDatabase is missing in "%s". Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF NOT EXISTS (SELECT 1 FROM Users u JOIN Roles r ON r.RoleId = u.RoleId WHERE u.IsSystem = 1 AND u.AccountStatus = 1 AND r.RoleCode = 'admin')
BEGIN
    RAISERROR('No active system account with the Admin role in "%s": the reset would be refused before it starts. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Snap') IS NOT NULL DROP TABLE #Snap;
CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
CREATE TABLE #Snap (TableName SYSNAME PRIMARY KEY, RowsBefore BIGINT, IdentBefore BIGINT NULL, RowsAfter BIGINT NULL, IdentAfter BIGINT NULL);

-- Every user table: rows and the identity counter, as dbo, before the call
INSERT INTO #Snap (TableName, RowsBefore, IdentBefore)
SELECT t.name,
       (SELECT SUM(ps.row_count) FROM sys.dm_db_partition_stats ps WHERE ps.object_id = t.object_id AND ps.index_id IN (0, 1)),
       CAST(ic.last_value AS BIGINT)
FROM sys.tables t
LEFT JOIN sys.identity_columns ic ON ic.object_id = t.object_id
WHERE t.is_ms_shipped = 0;
GO

SET XACT_ABORT OFF;

DECLARE @Step70 INT = CASE WHEN EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70') THEN 1 ELSE 0 END;
DECLARE @Sys INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                    WHERE u.IsSystem = 1 AND u.AccountStatus = 1 AND r.RoleCode = 'admin' ORDER BY u.UserId);
DECLARE @Db NVARCHAR(128) = DB_NAME();
DECLARE @Result INT, @Reason INT, @Err INT = 0, @Msg NVARCHAR(2048) = N'', @AsUser SYSNAME, @TranAfter INT, @Impersonated INT = 0;
DECLARE @Object NVARCHAR(256), @i INT;

BEGIN TRANSACTION;   -- safety net: an unexpected success is undone too

EXECUTE AS USER = 'bmms_app';
SET @Impersonated = 1;
SET @AsUser = USER_NAME();
BEGIN TRY
    EXEC dbo.spr_sys_ResetDatabase @ActingUserId = @Sys, @ConfirmDatabaseName = @Db, @Result = @Result OUTPUT, @Reason = @Reason OUTPUT;
END TRY
BEGIN CATCH
    SET @Err = ERROR_NUMBER();
    SET @Msg = ERROR_MESSAGE();
END CATCH

IF (@Impersonated = 1 AND USER_NAME() = 'bmms_app')
    REVERT;

SET @TranAfter = @@TRANCOUNT;   -- 0: the reset's own rollback ended the outer transaction too
IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

-- The table named in "... DBCC CHECKIDENT for object 'X'."
SET @i = CHARINDEX(N'for object ''', @Msg);
SET @Object = CASE WHEN @i > 0 THEN SUBSTRING(@Msg, @i + 12, CHARINDEX(N'''', @Msg + N'''', @i + 12) - @i - 12) ELSE N'none' END;

INSERT INTO #T SELECT 'The call ran as the database user bmms_app', 'bmms_app', ISNULL(@AsUser, 'none');
INSERT INTO #T SELECT 'Reset Database as bmms_app is refused: error 50000 whose text holds error 2557 (DBCC CHECKIDENT permission)', 'error 50000 with 2557',
       CASE WHEN @Err = 0 THEN 'no error (Result ' + ISNULL(CAST(@Result AS VARCHAR(4)), 'NULL') + ', Reason ' + ISNULL(CAST(@Reason AS VARCHAR(4)), 'NULL') + ')'
            WHEN @Err = 50000 AND @Msg LIKE N'%error 2557%' THEN 'error 50000 with 2557'
            ELSE 'error ' + CAST(@Err AS VARCHAR(12)) + ': ' + LEFT(CAST(@Msg AS VARCHAR(2048)), 300) END;
IF (@Step70 = 1)
    INSERT INTO #T SELECT 'Step 70 installed: the table named is Audit_Trail_Master (the first fixed reseed)', 'Audit_Trail_Master', CAST(@Object AS VARCHAR(256));
ELSE
    INSERT INTO #T SELECT 'Step 70 not installed: the table named is one of the dynamic reseed (here: ' + CAST(@Object AS VARCHAR(256)) + ')', 'a dynamic reseed table',
           CASE WHEN @Object IN (N'ActionItem_User_Map', N'Alert_User_Map', N'Meeting_Member', N'Committee_Member', N'Attendance',
                                 N'User_Role', N'User_Department', N'Governance_Change_Log') THEN 'a dynamic reseed table'
                ELSE 'table named: ' + CAST(@Object AS VARCHAR(256)) + ' (not in the list of this script; check by eye that it is a table with an identity column)' END;
DECLARE @TranNow INT = @@TRANCOUNT;   -- read here: inside an INSERT, @@TRANCOUNT counts the statement's own transaction
INSERT INTO #T SELECT 'No transaction is left open afterwards', '0', CAST(@TranNow AS VARCHAR(4));
INSERT INTO #T SELECT 'The reset rolled back its own transaction (the outer one ended with it)', '0', CAST(@TranAfter AS VARCHAR(4));
INSERT INTO #T SELECT 'The session runs as dbo again', 'dbo', USER_NAME();
GO

-- A batch that stopped before its REVERT leaves the impersonation in the session: end it here
IF (USER_NAME() = 'bmms_app')
    REVERT;
IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;
GO

UPDATE s SET RowsAfter = (SELECT SUM(ps.row_count) FROM sys.dm_db_partition_stats ps WHERE ps.object_id = t.object_id AND ps.index_id IN (0, 1)),
             IdentAfter = CAST(ic.last_value AS BIGINT)
FROM #Snap s
JOIN sys.tables t ON t.name = s.TableName AND t.is_ms_shipped = 0
LEFT JOIN sys.identity_columns ic ON ic.object_id = t.object_id;

INSERT INTO #T SELECT 'Every table has the same number of rows as before the call', '0 differ',
       CAST((SELECT COUNT(*) FROM #Snap WHERE ISNULL(RowsAfter, -1) <> RowsBefore) AS VARCHAR(12)) + ' differ';
INSERT INTO #T SELECT 'Every identity counter is as before the call', '0 differ',
       CAST((SELECT COUNT(*) FROM #Snap WHERE ISNULL(IdentAfter, -1) <> ISNULL(IdentBefore, -1)) AS VARCHAR(12)) + ' differ';

-- Safety net: a counter found changed is put back (and reported above as a FAIL)
DECLARE @TableName SYSNAME, @Value BIGINT, @Sql NVARCHAR(400);
DECLARE FixCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT TableName, IdentBefore FROM #Snap WHERE IdentBefore IS NOT NULL AND ISNULL(IdentAfter, -1) <> IdentBefore;
OPEN FixCursor;
FETCH NEXT FROM FixCursor INTO @TableName, @Value;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    SET @Sql = N'DBCC CHECKIDENT (''dbo.' + QUOTENAME(@TableName) + N''', RESEED, ' + CAST(@Value AS NVARCHAR(20)) + N') WITH NO_INFOMSGS';
    EXEC sp_executesql @Sql;
    FETCH NEXT FROM FixCursor INTO @TableName, @Value;
END
CLOSE FixCursor;
DEALLOCATE FixCursor;

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = Expected THEN 'PASS' ELSE 'FAIL' END AS Status
FROM #T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       CASE WHEN EXISTS (SELECT 1 FROM sys.extended_properties WHERE class = 0 AND name = N'BMMS-Step70') THEN 'step 70 installed' ELSE 'step 70 not installed' END AS Step70,
       SUM(CASE WHEN Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> Expected OR Actual IS NULL THEN 1 ELSE 0 END) AS Failed
FROM #T;

DROP TABLE #T;
DROP TABLE #Snap;
GO

SET NOEXEC OFF;
GO

/* ============================================================================
   BMMS - Test of step 61 (step RD1): Reset Database seeds one default login
   per role and the default department "Admin"
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY (BMMS_Test; the guard below lets any "BMMS..." copy
   through except "BMMS" itself, so pick the database with care). This script EXECUTES spr_sys_ResetDatabase,
   the procedure that wipes every table and seeds the default rows, but never
   lets the reset stay:
     * it refuses a database named exactly "BMMS" (and any name that does not
       start with "BMMS");
     * the reset runs inside a transaction that is ROLLED BACK, so all rows
       come back (the procedure's own transaction is nested in it);
     * identity counters are not reliably covered by a rollback, so every
       table's counter is saved before the reset and reseeded afterwards
       (the method of BMMS-Test-ResetDatabase.sql);
     * the last rows confirm that row counts and identity counters are the
       same as before the test.
   Run it as dbo (the owner's Windows login in SSMS): the reset needs DBCC
   CHECKIDENT, which the application login cannot run. While it runs, the
   test copy is locked for a few seconds: run it when nobody uses the test
   site.

   Checks
     * the procedure text: the marker DefaultLogins-Step61, the markers of
       steps 18 to 59, no THROW, the four parameters
     * after the (rolled-back) reset: Result 1; six users, UserId 1 to 6 in
       role order (admin, controller, manager, user, management, executive),
       the admin the only system account, all active, all of department
       D001; their designations; only the User has a Reporting Person, the
       Manager
     * each seed user: one User_Role row, open, of his role; one
       User_Department row, open, home, department D001
     * one department (D001 Admin, active); the Manager is its only active
       Manager (fn_DepartmentManagers); the Manager is an allowed Reporting
       Person of the User (fn_ReportingPersonAllowed); the route of a new
       item of the User in Admin is M (fn_AgendaRoute)
     * six distinct password strings of the hash form, six distinct salts
       (the hashes are checked against the default password in C#, outside
       SQL, at the build); mail placeholders of example.invalid
     * the kept seed rows: SysCodeSetting 4, Agenda_Status 6, Alert_Type 12
       with AMN, Roles 1 to 6, Member_Type 6 (2, 3 and 6 reserved),
       Decision_Type 3 (Followup id 1), Subject_Type 3, Designation 12; one
       committee, C01 Board of Directors (Board, protected); the reset's one
       audit row by user 1
     * afterwards: no open transaction, row counts and identity counters as
       before the test

   Result: one grid, one row per check. Status should be PASS for every row.
   The procedure's own Result row appears as a small grid above it.

   It has no USE line: select the TEST database in SSMS first.
   Written for compatibility level 100. The file is plain ASCII.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase = 'BMMS' OR @CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". This test runs spr_sys_ResetDatabase (rolled back) and is only allowed in a test copy whose name starts with "BMMS" but is not "BMMS" (BMMS_Test). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') NOT LIKE '%DefaultLogins-Step61%')
BEGIN
    RAISERROR('Step 61 (BMMS-Fix-DefaultLogins-Step61.sql) is not installed in "%s". Install it first. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT <> 0)
BEGIN
    RAISERROR('A transaction is already open in this session. Run the test in a new session. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Counts') IS NOT NULL DROP TABLE #Counts;
IF OBJECT_ID('tempdb..#ZZ61_PutCountersBack') IS NOT NULL DROP PROCEDURE #ZZ61_PutCountersBack;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(400), Actual VARCHAR(400));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Counts (TableName SYSNAME, RowsBefore INT, RowsAfter INT NULL);

DECLARE @Sql NVARCHAR(MAX);
DECLARE @TableName SYSNAME;
DECLARE @Rows INT;

-------------------------------------------------------------------------------
-- Before: identity counters and row counts of every table
-------------------------------------------------------------------------------
INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

DECLARE TableCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT name FROM sys.tables WHERE is_ms_shipped = 0 AND name <> 'sysdiagrams' ORDER BY name;

OPEN TableCursor;
FETCH NEXT FROM TableCursor INTO @TableName;

WHILE (@@FETCH_STATUS = 0)
BEGIN
    SET @Sql = N'SELECT @n = COUNT(*) FROM dbo.' + QUOTENAME(@TableName);
    EXEC sp_executesql @Sql, N'@n INT OUTPUT', @n = @Rows OUTPUT;
    INSERT INTO #Counts (TableName, RowsBefore) VALUES (@TableName, @Rows);
    FETCH NEXT FROM TableCursor INTO @TableName;
END

CLOSE TableCursor;
DEALLOCATE TableCursor;
GO

-------------------------------------------------------------------------------
-- Put the identity counters back: every counter that has ever been used is
-- reseeded to its saved value (as BMMS-Test-ResetDatabase.sql)
-------------------------------------------------------------------------------
CREATE PROCEDURE #ZZ61_PutCountersBack
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @TableName SYSNAME;
    DECLARE @SavedValue BIGINT;
    DECLARE @SeedValue BIGINT;
    DECLARE @IncrementValue BIGINT;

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
END
GO

-------------------------------------------------------------------------------
-- The procedure text (read only)
-------------------------------------------------------------------------------
DECLARE @Def NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), N'');

INSERT INTO #T SELECT 'Procedure text: marker DefaultLogins-Step61', '1',
       CASE WHEN @Def LIKE N'%DefaultLogins-Step61%' THEN '1' ELSE '0' END;

INSERT INTO #T SELECT 'Procedure text: earlier markers kept (FK#5, 18, 21, 29 twice, 30, 39, 56, 59)', '9',
       CAST((SELECT COUNT(*) FROM (VALUES ('FK#5-ManagerId-NULL'), ('SystemAccount3-Step18'), ('MemberTypes-Step21'),
             ('ResetSafe-Step29'), ('DefaultPassword-Step29'), ('SmtpDefault-Step30'), ('UserHistory-Step39'),
             ('GovernanceLog-Step56'), ('ManagerNewItem-Step59')) m(Marker)
             WHERE @Def LIKE N'%' + m.Marker + N'%') AS VARCHAR(4));

INSERT INTO #T SELECT 'Procedure text: no THROW (house rule; RAISERROR instead)', '0',
       CASE WHEN @Def LIKE N'%THROW%' THEN '1' ELSE '0' END;

INSERT INTO #T SELECT 'Procedure parameters (@ActingUserId, @ConfirmDatabaseName, @Result, @Reason)', '4',
       CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_sys_ResetDatabase')
             AND name IN ('@ActingUserId', '@ConfirmDatabaseName', '@Result', '@Reason')) AS VARCHAR(4));
GO

-------------------------------------------------------------------------------
-- The reset, inside a transaction that is rolled back
-------------------------------------------------------------------------------
-- Checks made inside the transaction go into a table variable (it survives the rollback).
DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(400), Actual VARCHAR(400));
DECLARE @AdminId INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                        WHERE r.RoleCode = 'admin' AND u.AccountStatus = 1 ORDER BY u.UserId);
DECLARE @DbName NVARCHAR(128) = DB_NAME();
DECLARE @ResetResult INT;
DECLARE @ResetReason INT;
DECLARE @ErrNo INT = 0;
DECLARE @ErrMsg NVARCHAR(400) = N'';
DECLARE @Dept INT;
DECLARE @MgrId INT;
DECLARE @UsrId INT;
DECLARE @S VARCHAR(400);

BEGIN TRANSACTION;

BEGIN TRY
    EXEC spr_sys_ResetDatabase @ActingUserId = @AdminId, @ConfirmDatabaseName = @DbName,
         @Result = @ResetResult OUTPUT, @Reason = @ResetReason OUTPUT;

    INSERT INTO @T SELECT 'Reset: Result, Reason', '1 0', CAST(ISNULL(@ResetResult, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@ResetReason, -1) AS VARCHAR(4));

    SET @Dept = (SELECT DepartmentId FROM Department WHERE DepartmentCode = 'D001');
    SET @MgrId = (SELECT UserId FROM Users WHERE LoginName = 'manager');
    SET @UsrId = (SELECT UserId FROM Users WHERE LoginName = 'user');

    -- R1: the six logins, in UserId order: id, login, role code, IsSystem, AccountStatus, department code
    SET @S = STUFF((SELECT '|' + CAST(u.UserId AS VARCHAR(12)) + ' ' + CAST(u.LoginName AS VARCHAR(50)) + ' ' + RTRIM(r.RoleCode) + ' '
                           + CAST(CAST(u.IsSystem AS INT) AS VARCHAR(1)) + ' ' + CAST(u.AccountStatus AS VARCHAR(4)) + ' '
                           + ISNULL(d.DepartmentCode, '-')
                    FROM Users u JOIN Roles r ON r.RoleId = u.RoleId LEFT JOIN Department d ON d.DepartmentId = u.DepartmentId
                    ORDER BY u.UserId FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, '');
    INSERT INTO @T SELECT 'Seed users: id, login, role, IsSystem, status, department (one per role, in order)',
           '1 admin admin 1 1 D001|2 controller controller 0 1 D001|3 manager manager 0 1 D001|4 user user 0 1 D001|5 management mgmt 0 1 D001|6 executive executive 0 1 D001',
           ISNULL(@S, 'none');

    SET @S = STUFF((SELECT '|' + CAST(u.UserId AS VARCHAR(12)) + ' ' + CAST(u.UserName AS VARCHAR(50)) + ' / ' + g.DesignationName
                    FROM Users u JOIN Designation g ON g.DesignationId = u.DesignationId
                    ORDER BY u.UserId FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, '');
    INSERT INTO @T SELECT 'Seed users: name and designation',
           '1 admin / Administrator|2 Controller / Company Secretary|3 Manager / Manager|4 User / Assistant Manager|5 Management / Managing Director|6 Executive / Assistant General Manager',
           ISNULL(@S, 'none');

    INSERT INTO @T SELECT 'Seed users: Reporting Person (only the User has one: the Manager)', '1 user -> manager',
           CAST((SELECT COUNT(*) FROM Users WHERE ManagerId IS NOT NULL) AS VARCHAR(4)) + ' '
         + ISNULL((SELECT TOP 1 CAST(u.LoginName AS VARCHAR(50)) + ' -> ' + CAST(m.LoginName AS VARCHAR(50))
                   FROM Users u JOIN Users m ON m.UserId = u.ManagerId ORDER BY u.UserId), 'none');

    -- History rows (step 39 rule)
    INSERT INTO @T SELECT 'User_Role: rows, open rows; users without exactly one open row of their role', '6 6 0',
           CAST((SELECT COUNT(*) FROM User_Role) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM User_Role WHERE EffectiveTo IS NULL) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Users u
                 WHERE (SELECT COUNT(*) FROM User_Role x WHERE x.UserId = u.UserId AND x.RoleId = u.RoleId AND x.EffectiveTo IS NULL) <> 1) AS VARCHAR(4));

    INSERT INTO @T SELECT 'User_Department: rows, open home rows of D001; users without exactly one open home row of D001', '6 6 0',
           CAST((SELECT COUNT(*) FROM User_Department) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM User_Department WHERE EffectiveTo IS NULL AND IsHome = 1 AND DepartmentId = @Dept) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Users u
                 WHERE (SELECT COUNT(*) FROM User_Department x WHERE x.UserId = u.UserId AND x.DepartmentId = @Dept
                        AND x.IsHome = 1 AND x.EffectiveTo IS NULL) <> 1) AS VARCHAR(4));

    -- R3: the department and the routing of a new item of the User
    SET @S = STUFF((SELECT '|' + DepartmentCode + ' ' + DepartmentName + ' ' + CAST(StatusId AS VARCHAR(4))
                    FROM Department ORDER BY DepartmentId FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, '');
    INSERT INTO @T SELECT 'Department: one row, D001 Admin, active', 'D001 Admin 1', ISNULL(@S, 'none');

    INSERT INTO @T SELECT 'fn_DepartmentManagers(Admin): the Manager only', '1 manager',
           CAST((SELECT COUNT(*) FROM dbo.fn_DepartmentManagers(@Dept)) AS VARCHAR(4)) + ' '
         + ISNULL((SELECT TOP 1 CAST(u.LoginName AS VARCHAR(50)) FROM dbo.fn_DepartmentManagers(@Dept) dm JOIN Users u ON u.UserId = dm.UserId), 'none');

    INSERT INTO @T SELECT 'fn_ReportingPersonAllowed(Admin, User) holds the Manager', '1',
           CASE WHEN EXISTS (SELECT 1 FROM dbo.fn_ReportingPersonAllowed(@Dept, @UsrId) rp WHERE rp.UserId = @MgrId) THEN '1' ELSE '0' END;

    INSERT INTO @T SELECT 'fn_AgendaRoute(User, Admin): route M (waits for the Manager)', 'M',
           ISNULL((SELECT Route FROM dbo.fn_AgendaRoute(@UsrId, @Dept)), 'none');

    -- R2: the password strings (hash form, distinct, distinct salts) and the mail placeholders
    INSERT INTO @T SELECT 'Passwords: of the hash form, distinct strings, distinct salts', '6 6 6',
           CAST((SELECT COUNT(*) FROM Users WHERE CAST([Password] AS VARCHAR(200)) LIKE '100000.%.%') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(DISTINCT CAST([Password] AS VARCHAR(200)) COLLATE Latin1_General_BIN2) FROM Users) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(DISTINCT SUBSTRING(CAST([Password] AS VARCHAR(200)), 8,
                        CHARINDEX('.', CAST([Password] AS VARCHAR(200)), 8) - 8) COLLATE Latin1_General_BIN2)
                 FROM Users WHERE CAST([Password] AS VARCHAR(200)) LIKE '100000.%.%') AS VARCHAR(4));

    INSERT INTO @T SELECT 'Mail: admin empty, the five others an example.invalid placeholder', '1 5',
           CAST((SELECT COUNT(*) FROM Users WHERE IsSystem = 1 AND ISNULL(EmailId, '') = '') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Users WHERE IsSystem = 0 AND EmailId LIKE '%_@example.invalid') AS VARCHAR(4));

    -- R4 and R5: the other seed rows
    INSERT INTO @T SELECT 'Kept: SysCodeSetting, Agenda_Status, Alert_Type (with AMN) rows', '4 6 12 1',
           CAST((SELECT COUNT(*) FROM SysCodeSetting) AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM Agenda_Status) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Alert_Type) AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM Alert_Type WHERE AlertTypeCode = 'AMN') AS VARCHAR(4));

    SET @S = STUFF((SELECT '|' + CAST(RoleId AS VARCHAR(4)) + ' ' + RTRIM(RoleCode) FROM Roles ORDER BY RoleId
                    FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, '');
    INSERT INTO @T SELECT 'Kept: Roles with their ids', '1 admin|2 controller|3 manager|4 user|5 mgmt|6 executive', ISNULL(@S, 'none');

    INSERT INTO @T SELECT 'Kept: Member_Type rows; reserved ids', '6 2,3,6',
           CAST((SELECT COUNT(*) FROM Member_Type) AS VARCHAR(4)) + ' '
         + ISNULL(STUFF((SELECT ',' + CAST(MemberTypeId AS VARCHAR(4)) FROM Member_Type WHERE IsReserved = 1 ORDER BY MemberTypeId
                         FOR XML PATH(''), TYPE).value('.', 'VARCHAR(100)'), 1, 1, ''), 'none');

    INSERT INTO @T SELECT 'Kept: Decision_Type rows; id 1 (Update Minutes treats it as Followup)', '3 Followup',
           CAST((SELECT COUNT(*) FROM Decision_Type) AS VARCHAR(4)) + ' '
         + ISNULL((SELECT DecisionTypeName FROM Decision_Type WHERE DecisionTypeId = 1), 'none');

    INSERT INTO @T SELECT 'Kept: Subject_Type, Designation rows', '3 12',
           CAST((SELECT COUNT(*) FROM Subject_Type) AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM Designation) AS VARCHAR(4));

    SET @S = STUFF((SELECT '|' + CommitteeCode + ' ' + CommitteeName + ' ' + CAST(Board AS VARCHAR(4)) + ' ' + CAST(IsDelete AS VARCHAR(4))
                    FROM Committee ORDER BY CommitteeId FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, '');
    INSERT INTO @T SELECT 'Committee: one row, C01 Board of Directors, Board, protected from Delete', 'C01 Board of Directors 1 1', ISNULL(@S, 'none');

    INSERT INTO @T SELECT 'Audit: one reset row, written by user 1', '1 1',
           CAST((SELECT COUNT(*) FROM Audit_Trail_Master) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Database' AND Field_Name = 'Reset' AND Update_By = 1) AS VARCHAR(4));
END TRY
BEGIN CATCH
    SET @ErrNo = ERROR_NUMBER();
    SET @ErrMsg = LEFT(ERROR_MESSAGE(), 400);
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

IF (@ErrNo <> 0)
    INSERT INTO @T VALUES ('Unexpected error - the checks after it did not run', 'No error',
                           'Error ' + CAST(@ErrNo AS VARCHAR(12)) + ': ' + LEFT(@ErrMsg, 300));

INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

EXEC #ZZ61_PutCountersBack;
GO

-------------------------------------------------------------------------------
-- After: the test copy must look exactly as it did before
-------------------------------------------------------------------------------
DECLARE @Sql NVARCHAR(MAX);
DECLARE @TableName SYSNAME;
DECLARE @Rows INT;
DECLARE @OpenTran INT;

-- Read before any other statement: inside an INSERT, @@TRANCOUNT also counts that statement's own
-- transaction.
SET @OpenTran = @@TRANCOUNT;

DECLARE CountCursor CURSOR LOCAL FAST_FORWARD FOR SELECT TableName FROM #Counts;

OPEN CountCursor;
FETCH NEXT FROM CountCursor INTO @TableName;

WHILE (@@FETCH_STATUS = 0)
BEGIN
    SET @Sql = N'SELECT @n = COUNT(*) FROM dbo.' + QUOTENAME(@TableName);
    EXEC sp_executesql @Sql, N'@n INT OUTPUT', @n = @Rows OUTPUT;
    UPDATE #Counts SET RowsAfter = @Rows WHERE TableName = @TableName;
    FETCH NEXT FROM CountCursor INTO @TableName;
END

CLOSE CountCursor;
DEALLOCATE CountCursor;

INSERT INTO #T SELECT 'After the test: open transactions', '0', CAST(@OpenTran AS VARCHAR(12));

INSERT INTO #T
SELECT 'After the test: tables whose row count changed', '0', CAST(COUNT(*) AS VARCHAR(12))
FROM #Counts WHERE RowsBefore <> ISNULL(RowsAfter, -1);

INSERT INTO #T
SELECT 'After the test: identity counters that changed', '0', CAST(COUNT(*) AS VARCHAR(12))
FROM #Ident i
WHERE i.SavedValue IS NOT NULL
AND CAST(IDENT_CURRENT('dbo.' + QUOTENAME(i.TableName)) AS BIGINT) <> i.SavedValue;

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = Expected THEN 'PASS' ELSE 'FAIL' END AS Status
FROM #T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> Expected THEN 1 ELSE 0 END) AS Failed
FROM #T;

DROP TABLE #T;
DROP TABLE #Ident;
DROP TABLE #Counts;
DROP PROCEDURE #ZZ61_PutCountersBack;
GO

SET NOEXEC OFF;
GO

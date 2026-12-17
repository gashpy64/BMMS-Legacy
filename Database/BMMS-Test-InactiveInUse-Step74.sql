/* ============================================================================
   BMMS - Tests for BMMS-Fix-InactiveInUse-Step74.sql (step 74, step SX11)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-InactiveInUse-Step74.sql, on the
   TEST COPY (BMMS_Test), in a NEW query window. It stops if step 74 is not
   installed, and on any database not named BMMS_Test.

   Part 1, read only: the marker InactiveInUse-Step74 on the 3 procedures;
   the 9 earlier markers kept; the 2 indexes on the right columns; the
   parameters of the 3 procedures unchanged; each text is the step 74 text
   (SHA-1 as in the Fix script: a second run of the Fix leaves the same
   text); no TRY_CONVERT, IIF, CONCAT, FORMAT, OFFSET or THROW statement;
   Reason 48 only in spr_AddEditDepartment, 49 only in
   spr_AddEditDesignation, 50 only in spr_AddEditUser.

   Part 2, ONE batch with XACT_ABORT ON, in one transaction that is ROLLED
   BACK, with made-up rows only (ZZ74): six departments, four designations
   and eleven users.
     R8  Department made inactive: refused (Reason 48, nothing saved, no
         governance row) for a home department of active users, of an
         inactive user only, and for an open "Departments managed" row
         only; saved (one KD row) when only a closed row is left; six users:
         the number 6 and the first five names by name; an inactive
         department renamed: saved; made active: saved (KA), then inactive
         again: refused; another role (the Controller): Reason 4 first.
     R9  Designation made inactive: refused (Reason 49) for active users
         (nine users: 9 and the first five names) and for an inactive user
         only; saved with no user; a rename keeping it active: saved;
         another role: Reason 38 first.
     R10 spr_AddEditUser: Save with an inactive designation refused (Reason
         50, no row); Save with an active one saved; Save with an inactive
         home department and no department list refused (Reason 23,
         DepartmentInactive); Update to an inactive designation refused
         (Reason 50, the stored one kept); Update keeping a stored inactive
         designation saved; Update to an active one saved.
   Afterwards: the tables as before, every identity counter put back.

   Not covered here: the pages (User Master, Department Master, Designation
   Master: the user-master-inactive test pack and the owner's steps), and the
   waits between two sessions (the locks; read in the procedure texts).

   Result: one grid, one row per check. Status should be PASS for every row.

   It has no USE line: select the database in SSMS first (the test copy).
   Written for compatibility level 100. Plain ASCII, LF.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase <> N'BMMS_Test')
BEGIN
    RAISERROR('Current database is "%s". This test runs only on BMMS_Test. Select BMMS_Test and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditDepartment')), '') NOT LIKE '%InactiveInUse-Step74%')
BEGIN
    RAISERROR('Step 74 is not installed in "%s". Run BMMS-Fix-InactiveInUse-Step74.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

-------------------------------------------------------------------------------
-- #Bmms74T_TextHash: the SHA-1 of a procedure's text, as in the Fix script (#Bmms74_TextHash)
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#Bmms74T_TextHash') IS NOT NULL DROP PROCEDURE #Bmms74T_TextHash;
GO
CREATE PROCEDURE #Bmms74T_TextHash
@Name SYSNAME,
@Hash VARCHAR(42) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @T NVARCHAR(MAX), @H VARBINARY(MAX), @I INT, @L INT;

    SET @T = OBJECT_DEFINITION(OBJECT_ID('dbo.' + @Name));
    IF (@T IS NULL)
    BEGIN
        SET @Hash = 'missing';
        RETURN;
    END

    SET @T = REPLACE(@T, NCHAR(13), N'');
    WHILE (CHARINDEX(N' ' + NCHAR(10), @T) > 0 OR CHARINDEX(NCHAR(9) + NCHAR(10), @T) > 0)
        SET @T = REPLACE(REPLACE(@T, N' ' + NCHAR(10), NCHAR(10)), NCHAR(9) + NCHAR(10), NCHAR(10));
    WHILE (DATALENGTH(@T) > 0 AND UNICODE(SUBSTRING(@T, DATALENGTH(@T) / 2, 1)) IN (10, 9, 32))
        SET @T = SUBSTRING(@T, 1, DATALENGTH(@T) / 2 - 1);

    SET @H = 0x;
    SET @I = 1;
    SET @L = DATALENGTH(@T) / 2;
    WHILE (@I <= @L)
    BEGIN
        SET @H = @H + HASHBYTES('SHA1', CAST(SUBSTRING(@T, @I, 4000) AS NVARCHAR(4000)));
        SET @I = @I + 4000;
    END

    SET @Hash = CONVERT(VARCHAR(42), HASHBYTES('SHA1', @H), 1);
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Before') IS NOT NULL DROP TABLE #Before;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(1000));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-------------------------------------------------------------------------------
-- Part 1: reads only
-------------------------------------------------------------------------------
DECLARE @Got VARCHAR(42), @Hashes VARCHAR(400);

INSERT INTO #T (Test, Expected, Actual)
SELECT 'The marker InactiveInUse-Step74 in the 3 procedures', '3',
       CAST((SELECT COUNT(*) FROM (VALUES ('spr_AddEditDepartment'), ('spr_AddEditDesignation'), ('spr_AddEditUser')) o(Name)
             WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%InactiveInUse-Step74%') AS VARCHAR(12));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'The 9 earlier markers kept in the texts (steps 72, 56, 66, 63, 54, 53, 52, 39)', '9',
       CAST((SELECT COUNT(*)
             FROM (VALUES ('spr_AddEditDepartment', 'MasterOrder-Step72'), ('spr_AddEditDepartment', 'GovernanceLog-Step56'),
                          ('spr_AddEditDesignation', 'MastersActingUser-Step66'),
                          ('spr_AddEditUser', 'SignIn-Step63'), ('spr_AddEditUser', 'GovernanceLog-Step56'),
                          ('spr_AddEditUser', 'ManagerScope-Step54'), ('spr_AddEditUser', 'DepartmentApprovers-Step53'),
                          ('spr_AddEditUser', 'ManagerRelease-Step52'), ('spr_AddEditUser', 'UserHistory-Step39')) k(Name, Marker)
             WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') LIKE '%' + k.Marker + '%') AS VARCHAR(12));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'The 2 indexes of step 74 on Users (index, first key column)', 'IX_Users_DepartmentId DepartmentId; IX_Users_DesignationId DesignationId',
       ISNULL(STUFF((SELECT '; ' + i.name + ' ' + COL_NAME(ic.object_id, ic.column_id)
                     FROM sys.indexes i JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id AND ic.key_ordinal = 1
                     WHERE i.object_id = OBJECT_ID('dbo.Users') AND i.name IN ('IX_Users_DepartmentId', 'IX_Users_DesignationId')
                     ORDER BY i.name FOR XML PATH('')), 1, 2, ''), 'none');

INSERT INTO #T (Test, Expected, Actual)
SELECT 'The parameters of the 3 procedures unchanged',
       'spr_AddEditDepartment: @Code,@DepartmentId,@DepartmentCode,@DepartmentName,@OrderNo,@StatusId,@CreatedOn,@CreatedBy,@UpdatedOn,@UpdatedBy,@ActingUserId,@Result,@Reason'
       + ' | spr_AddEditDesignation: @Code,@DesignationId,@DesignationCode,@DesignationName,@StatusId,@CreatedOn,@CreatedBy,@UpdatedOn,@UpdatedBy'
       + ' | spr_AddEditUser: @Code,@UserId,@UserName,@DepartmentId,@DesignationId,@ManagerId,@RoleId,@EmailId,@LoginName,@Password,@CreatedOn,@CreatedBy,@UpdatedOn,@UpdatedBy,@OutResult,@OutReason,@DepartmentIds',
       STUFF((SELECT ' | ' + o.name + ': ' + STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = o.object_id
                                                    ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '')
              FROM sys.objects o WHERE o.object_id IN (OBJECT_ID('dbo.spr_AddEditDepartment'), OBJECT_ID('dbo.spr_AddEditDesignation'),
                                                       OBJECT_ID('dbo.spr_AddEditUser'))
              ORDER BY o.name FOR XML PATH('')), 1, 3, '');

-- Each text is the step 74 text (SHA-1 taken from BMMS_Test after the Fix on 2026-12-13)
EXEC #Bmms74T_TextHash 'spr_AddEditDepartment', @Got OUTPUT;
SET @Hashes = 'Department ' + @Got;
EXEC #Bmms74T_TextHash 'spr_AddEditDesignation', @Got OUTPUT;
SET @Hashes = @Hashes + ', Designation ' + @Got;
EXEC #Bmms74T_TextHash 'spr_AddEditUser', @Got OUTPUT;
SET @Hashes = @Hashes + ', User ' + @Got;
INSERT INTO #T (Test, Expected, Actual)
SELECT 'Each text is the step 74 text (SHA-1; a second run of the Fix leaves the same text)',
       'Department 0xB10A10EE6668587B9103FC9919CF393840E25D3F, Designation 0xAA66751CD7FE84BD7DABE4A1BE124BF328B069AC, User 0xBE34726D22BA2C83800285E161E3C8F97F77A8E1', @Hashes;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT, OFFSET or THROW statement in the 3 texts (compatibility level 100)', '0',
       CAST((SELECT COUNT(*) FROM (VALUES ('spr_AddEditDepartment'), ('spr_AddEditDesignation'), ('spr_AddEditUser')) o(Name)
             WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY_CONVERT(%'
                OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
                OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%'
                OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
                OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '% OFFSET %'
                OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%' + NCHAR(9) + 'THROW%') AS VARCHAR(12));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'Reason 48 only in spr_AddEditDepartment, 49 only in spr_AddEditDesignation, 50 only in spr_AddEditUser',
       'spr_AddEditDepartment 48; spr_AddEditDesignation 49; spr_AddEditUser 50',
       ISNULL(STUFF((SELECT '; ' + o.Name + ' ' + r.Code
                     FROM (VALUES ('spr_AddEditDepartment'), ('spr_AddEditDesignation'), ('spr_AddEditUser')) o(Name)
                     CROSS JOIN (VALUES ('48'), ('49'), ('50')) r(Code)
                     WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%SET @Reason = ' + r.Code + ';%'
                     ORDER BY o.Name, r.Code FOR XML PATH('')), 1, 2, ''), 'none');
GO

-------------------------------------------------------------------------------
-- What must be as before after the rollback
-------------------------------------------------------------------------------
INSERT INTO #Before (Name, Value)
SELECT 'Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Department;
INSERT INTO #Before (Name, Value)
SELECT 'Designation', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Designation;
INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, UserName, DepartmentId, DesignationId, RoleId, AccountStatus)), 0) AS VARCHAR(12)) FROM Users;
INSERT INTO #Before (Name, Value)
SELECT 'User_Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM User_Department;
INSERT INTO #Before (Name, Value)
SELECT 'User_Role', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM User_Role;
INSERT INTO #Before (Name, Value)
SELECT 'Governance_Change_Log', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(GovChangeId), 0) AS VARCHAR(12)) FROM Governance_Change_Log;
GO

-------------------------------------------------------------------------------
-- Part 2, ONE batch, XACT_ABORT ON, one transaction, ROLLED BACK
-------------------------------------------------------------------------------
SET XACT_ABORT ON;

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
DECLARE @Adm INT, @Ctl INT, @Top INT, @Now DATETIME = GETDATE(), @Yesterday DATE = DATEADD(DAY, -1, CAST(GETDATE() AS DATE));
DECLARE @DA INT, @DB INT, @DC INT, @DD INT, @DE INT, @DF INT;
DECLARE @GA INT, @GB INT, @GC INT, @GD INT;
DECLARE @U1 INT, @U3 INT, @G0 INT, @k INT, @List VARCHAR(100);
DECLARE @Got VARCHAR(4000);
DECLARE @Msg NVARCHAR(2048);

SET @Adm = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
            WHERE r.RoleCode = 'admin' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
SET @Ctl = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
            WHERE r.RoleCode = 'controller' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);

IF (@Adm IS NULL OR @Ctl IS NULL)
BEGIN
    INSERT INTO #T (Test, Expected, Actual)
    VALUES ('Part 2: an active Admin and an active Controller (not the system account) are needed', 'found', 'SKIPPED');
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        -- The made-up rows
        SET @Top = ISNULL((SELECT MAX(OrderNo) FROM Department), 0);
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74A', 'ZZ74 Dept A', @Top + 1, 1, @Now, @Adm);
        SET @DA = SCOPE_IDENTITY();
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74B', 'ZZ74 Dept B', @Top + 2, 1, @Now, @Adm);
        SET @DB = SCOPE_IDENTITY();
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74C', 'ZZ74 Dept C', @Top + 3, 1, @Now, @Adm);
        SET @DC = SCOPE_IDENTITY();
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74D', 'ZZ74 Dept D', @Top + 4, 1, @Now, @Adm);
        SET @DD = SCOPE_IDENTITY();
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74E', 'ZZ74 Dept E', @Top + 5, 1, @Now, @Adm);
        SET @DE = SCOPE_IDENTITY();
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74F', 'ZZ74 Dept F', @Top + 6, 0, @Now, @Adm);
        SET @DF = SCOPE_IDENTITY();

        INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74A', 'ZZ74 Desig A', 1, @Now, @Adm);
        SET @GA = SCOPE_IDENTITY();
        INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74B', 'ZZ74 Desig B', 1, @Now, @Adm);
        SET @GB = SCOPE_IDENTITY();
        INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74C', 'ZZ74 Desig C', 0, @Now, @Adm);
        SET @GC = SCOPE_IDENTITY();
        INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ74D', 'ZZ74 Desig D', 1, @Now, @Adm);
        SET @GD = SCOPE_IDENTITY();

        -- a: active User, home A; c: active Manager, home A, an open row for C; d: active User, home A, a closed row for D;
        -- b: inactive User, home B; f: active User, home F (inactive); six: active Users, home E
        INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
        VALUES ('ZZ74 user a', @DA, @GA, NULL, 4, 'zz74a@example.com', 'zz74a', 'x', 1, @Now);
        SET @U1 = SCOPE_IDENTITY();
        INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
        VALUES ('ZZ74 user b', @DB, @GB, NULL, 4, 'zz74b@example.com', 'zz74b', 'x', 0, @Now);
        INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
        VALUES ('ZZ74 user c', @DA, @GA, NULL, 3, 'zz74c@example.com', 'zz74c', 'x', 1, @Now);
        SET @U3 = SCOPE_IDENTITY();
        INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy) VALUES (@U3, @DA, 1, @Yesterday, @Now, @Adm);
        INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy) VALUES (@U3, @DC, 0, @Yesterday, @Now, @Adm);
        INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
        VALUES ('ZZ74 user d', @DA, @GA, NULL, 4, 'zz74d@example.com', 'zz74d', 'x', 1, @Now);
        INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, EffectiveTo, ClosedOn, ClosedBy, CloseReason, CreatedOn, CreatedBy)
        VALUES (SCOPE_IDENTITY(), @DD, 0, @Yesterday, @Yesterday, @Now, @Adm, 'R', @Now, @Adm);
        INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
        VALUES ('ZZ74 user f', @DF, @GD, NULL, 4, 'zz74f@example.com', 'zz74f', 'x', 1, @Now);
        SET @k = 1;
        WHILE (@k <= 6)
        BEGIN
            INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
            VALUES ('ZZ74 six ' + CAST(@k AS VARCHAR(2)), @DE, @GA, NULL, 4, 'zz74s' + CAST(@k AS VARCHAR(2)) + '@example.com',
                    'zz74s' + CAST(@k AS VARCHAR(2)), 'x', 1, @Now);
            SET @k = @k + 1;
        END
        -- user f is the only user of designation D until the check of an unused designation: moved to A there

        -----------------------------------------------------------------------
        -- R8: Department
        -----------------------------------------------------------------------
        SET @G0 = ISNULL((SELECT MAX(GovChangeId) FROM Governance_Change_Log), 0);

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DA, @DepartmentCode = 'ZZ74A', @DepartmentName = 'ZZ74 Dept A', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 home department of 3 active users made inactive: refused, Reason 48, the number and the names; still active',
               'Result 0, Reason 48, 3|ZZ74 user a, ZZ74 user c, ZZ74 user d; status 1',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Department WHERE DepartmentId = @DA) AS VARCHAR(4));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DB, @DepartmentCode = 'ZZ74B', @DepartmentName = 'ZZ74 Dept B', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 home department of an inactive user only: refused, Reason 48',
               'Result 0, Reason 48, 1|ZZ74 user b; status 1',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Department WHERE DepartmentId = @DB) AS VARCHAR(4));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DC, @DepartmentCode = 'ZZ74C', @DepartmentName = 'ZZ74 Dept C', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 an open "Departments managed" row only (no home user): refused, Reason 48',
               'Result 0, Reason 48, 1|ZZ74 user c; status 1',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Department WHERE DepartmentId = @DC) AS VARCHAR(4));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DE, @DepartmentCode = 'ZZ74E', @DepartmentName = 'ZZ74 Dept E', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 six users: the number 6 and the first five names by name',
               'Result 0, Reason 48, 6|ZZ74 six 1, ZZ74 six 2, ZZ74 six 3, ZZ74 six 4, ZZ74 six 5',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none');

        INSERT INTO @T SELECT 'R8 the refused changes wrote no governance row', '0',
               CAST((SELECT COUNT(*) FROM Governance_Change_Log WHERE GovChangeId > @G0) AS VARCHAR(12));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DA, @DepartmentCode = 'ZZ74A', @DepartmentName = 'ZZ74 Dept A', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Ctl, @UpdatedOn = @Now, @UpdatedBy = @Ctl, @ActingUserId = @Ctl;
        INSERT INTO @T SELECT 'R8 another role (the Controller): Reason 4 before Reason 48', 'Result 0, Reason 4',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none');

        SET @G0 = ISNULL((SELECT MAX(GovChangeId) FROM Governance_Change_Log), 0);
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DD, @DepartmentCode = 'ZZ74D', @DepartmentName = 'ZZ74 Dept D', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 only a closed "Departments managed" row: saved, one KD row', 'Result 1, Reason 0; status 0; 1 KD',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Department WHERE DepartmentId = @DD) AS VARCHAR(4))
               + '; ' + CAST((SELECT COUNT(*) FROM Governance_Change_Log WHERE GovChangeId > @G0) AS VARCHAR(12))
               + ISNULL((SELECT TOP 1 ' ' + ChangeType FROM Governance_Change_Log WHERE GovChangeId > @G0), '');

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DF, @DepartmentCode = 'ZZ74F', @DepartmentName = 'ZZ74 Dept F renamed', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 an inactive department that a user has, renamed and kept inactive: saved (owner E)', 'Result 1; ZZ74 Dept F renamed 0',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + (SELECT DepartmentName + ' ' + CAST(StatusId AS VARCHAR(4)) FROM Department WHERE DepartmentId = @DF);

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DF, @DepartmentCode = 'ZZ74F', @DepartmentName = 'ZZ74 Dept F', @OrderNo = 0,
             @StatusId = 1, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DF, @DepartmentCode = 'ZZ74F', @DepartmentName = 'ZZ74 Dept F', @OrderNo = 0,
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'R8 made active (a user has it): saved; then inactive again: refused, Reason 48', '1/0 0/48 1|ZZ74 user f; status 1',
               ISNULL(STUFF((SELECT ' ' + CAST(Result AS VARCHAR(4)) + '/' + CAST(Reason AS VARCHAR(4))
                                    + CASE WHEN ReasonDetail <> N'' THEN ' ' + CAST(ReasonDetail AS VARCHAR(2000)) ELSE '' END
                             FROM @R FOR XML PATH('')), 1, 1, ''), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Department WHERE DepartmentId = @DF) AS VARCHAR(4));

        -----------------------------------------------------------------------
        -- R9: Designation
        -----------------------------------------------------------------------
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDesignation @Code = 'Update', @DesignationId = @GA, @DesignationCode = 'ZZ74A', @DesignationName = 'ZZ74 Desig A',
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm;
        INSERT INTO @T SELECT 'R9 designation of 9 active users made inactive: refused, Reason 49, the number and the first five names; still active',
               'Result 0, Reason 49, 9|ZZ74 six 1, ZZ74 six 2, ZZ74 six 3, ZZ74 six 4, ZZ74 six 5; status 1',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Designation WHERE DesignationId = @GA) AS VARCHAR(4));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDesignation @Code = 'Update', @DesignationId = @GB, @DesignationCode = 'ZZ74B', @DesignationName = 'ZZ74 Desig B',
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm;
        INSERT INTO @T SELECT 'R9 designation of an inactive user only: refused, Reason 49', 'Result 0, Reason 49, 1|ZZ74 user b; status 1',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Designation WHERE DesignationId = @GB) AS VARCHAR(4));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDesignation @Code = 'Update', @DesignationId = @GA, @DesignationCode = 'ZZ74A', @DesignationName = 'ZZ74 Desig A',
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Ctl, @UpdatedOn = @Now, @UpdatedBy = @Ctl;
        INSERT INTO @T SELECT 'R9 another role (the Controller): Reason 38 before Reason 49', 'Result 0, Reason 38',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none');

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDesignation @Code = 'Update', @DesignationId = @GA, @DesignationCode = 'ZZ74A', @DesignationName = 'ZZ74 Desig A renamed',
             @StatusId = 1, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm;
        INSERT INTO @T SELECT 'R9 a designation users have, renamed and kept active: saved', 'Result 1; ZZ74 Desig A renamed 1',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + (SELECT DesignationName + ' ' + CAST(StatusId AS VARCHAR(4)) FROM Designation WHERE DesignationId = @GA);

        UPDATE Users SET DesignationId = @GA WHERE LoginName = 'zz74f';
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditDesignation @Code = 'Update', @DesignationId = @GD, @DesignationCode = 'ZZ74D', @DesignationName = 'ZZ74 Desig D',
             @StatusId = 0, @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm;
        INSERT INTO @T SELECT 'R9 a designation no user has, made inactive: saved', 'Result 1, Reason 0; status 0',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; status ' + CAST((SELECT StatusId FROM Designation WHERE DesignationId = @GD) AS VARCHAR(4));

        -----------------------------------------------------------------------
        -- R10: spr_AddEditUser
        -----------------------------------------------------------------------
        SET @List = CAST(@DA AS VARCHAR(12));

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ74 new 1', @DepartmentId = @DA, @DesignationId = @GC,
             @ManagerId = NULL, @RoleId = 4, @EmailId = 'zz74n1@example.com', @LoginName = 'zz74n1', @Password = 'x',
             @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @DepartmentIds = @List;
        INSERT INTO @T SELECT 'R10 Save with an inactive designation: refused, Reason 50, no user row', 'Result 0, Reason 50; 0 rows',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + CAST((SELECT COUNT(*) FROM Users WHERE LoginName = 'zz74n1') AS VARCHAR(12)) + ' rows';

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ74 new 2', @DepartmentId = @DA, @DesignationId = @GA,
             @ManagerId = NULL, @RoleId = 4, @EmailId = 'zz74n2@example.com', @LoginName = 'zz74n2', @Password = 'x',
             @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @DepartmentIds = @List;
        INSERT INTO @T SELECT 'R10 Save with an active designation: saved', 'Result 1, Reason 0; 1 rows',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + CAST((SELECT COUNT(*) FROM Users WHERE LoginName = 'zz74n2') AS VARCHAR(12)) + ' rows';

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ74 new 3', @DepartmentId = @DD, @DesignationId = @GA,
             @ManagerId = NULL, @RoleId = 4, @EmailId = 'zz74n3@example.com', @LoginName = 'zz74n3', @Password = 'x',
             @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @DepartmentIds = NULL;
        INSERT INTO @T SELECT 'R10 Save with an inactive home department and no department list: refused, Reason 23 DepartmentInactive',
               'Result 0, Reason 23, DepartmentInactive; 0 rows',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + CAST(ReasonDetail AS VARCHAR(2000)) FROM @R), 'none')
               + '; ' + CAST((SELECT COUNT(*) FROM Users WHERE LoginName = 'zz74n3') AS VARCHAR(12)) + ' rows';

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Update', @UserId = @U1, @UserName = 'ZZ74 user a', @DepartmentId = @DA, @DesignationId = @GC,
             @ManagerId = NULL, @RoleId = 4, @EmailId = 'zz74a@example.com', @LoginName = 'zz74a', @Password = '',
             @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @DepartmentIds = @List;
        INSERT INTO @T SELECT 'R10 Update changing to an inactive designation: refused, Reason 50, the stored one kept', 'Result 0, Reason 50; designation kept',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + CASE WHEN (SELECT DesignationId FROM Users WHERE UserId = @U1) = @GA THEN 'designation kept' ELSE 'designation changed' END;

        UPDATE Users SET DesignationId = @GC WHERE UserId = @U1;
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Update', @UserId = @U1, @UserName = 'ZZ74 user a2', @DepartmentId = @DA, @DesignationId = @GC,
             @ManagerId = NULL, @RoleId = 4, @EmailId = 'zz74a@example.com', @LoginName = 'zz74a', @Password = '',
             @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @DepartmentIds = @List;
        INSERT INTO @T SELECT 'R10 Update keeping the stored inactive designation: saved (the page refuses it for an active user)', 'Result 1, Reason 0; ZZ74 user a2',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + (SELECT UserName FROM Users WHERE UserId = @U1);

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Update', @UserId = @U1, @UserName = 'ZZ74 user a', @DepartmentId = @DA, @DesignationId = @GA,
             @ManagerId = NULL, @RoleId = 4, @EmailId = 'zz74a@example.com', @LoginName = 'zz74a', @Password = '',
             @CreatedOn = @Now, @CreatedBy = @Adm, @UpdatedOn = @Now, @UpdatedBy = @Adm, @DepartmentIds = @List;
        INSERT INTO @T SELECT 'R10 Update to an active designation: saved', 'Result 1, Reason 0; designation A',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'none')
               + '; ' + CASE WHEN (SELECT DesignationId FROM Users WHERE UserId = @U1) = @GA THEN 'designation A' ELSE 'other' END;

        ROLLBACK TRANSACTION;
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        SET @Msg = ERROR_MESSAGE();
        INSERT INTO @T VALUES ('Part 2 ran without an error', 'no error', LEFT('ERROR: ' + @Msg, 4000));
    END CATCH
END

INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

SET XACT_ABORT OFF;
GO

-- If an error ended the batch above before its ROLLBACK, the transaction is still open here: it is rolled back now,
-- so that nothing below runs inside it and the window holds no locks.
IF (@@TRANCOUNT > 0)
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'The test batch ended on an error before its ROLLBACK; the transaction was rolled back here. Nothing was kept.';
END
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

DECLARE @After TABLE (Name VARCHAR(100), Value VARCHAR(1000));
INSERT INTO @After (Name, Value)
SELECT 'Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Department;
INSERT INTO @After (Name, Value)
SELECT 'Designation', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Designation;
INSERT INTO @After (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, UserName, DepartmentId, DesignationId, RoleId, AccountStatus)), 0) AS VARCHAR(12)) FROM Users;
INSERT INTO @After (Name, Value)
SELECT 'User_Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM User_Department;
INSERT INTO @After (Name, Value)
SELECT 'User_Role', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM User_Role;
INSERT INTO @After (Name, Value)
SELECT 'Governance_Change_Log', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(GovChangeId), 0) AS VARCHAR(12)) FROM Governance_Change_Log;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: no ZZ74 row is left (departments, designations, users)', '0',
       CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ74%') + (SELECT COUNT(*) FROM Designation WHERE DesignationCode LIKE 'ZZ74%')
          + (SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz74%') AS VARCHAR(12));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: every identity counter that had a value is as before the test', '0 differ',
       CAST((SELECT COUNT(*) FROM #Ident i
             JOIN sys.tables t ON t.name = i.TableName
             JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12)) + ' differ';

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
DROP TABLE #Ident;
DROP TABLE #Before;
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Bmms74T_TextHash') IS NOT NULL DROP PROCEDURE #Bmms74T_TextHash;
GO

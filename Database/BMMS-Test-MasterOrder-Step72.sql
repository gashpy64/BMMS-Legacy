/* ============================================================================
   BMMS - Tests for BMMS-Fix-MasterOrder-Step72.sql (step 72, step SX8)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-MasterOrder-Step72.sql, on the
   TEST COPY (BMMS_Test), in a NEW query window. It stops if step 72 is not
   installed, and on any database not named BMMS_Test.

   Part 1, read only: the marker MasterOrder-Step72 on the 14 objects; the
   earlier markers kept; the parameters of the three save procedures
   unchanged; spr_GetDepartment and spr_GetSubjectType not touched; no THROW,
   TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET and no dynamic SQL; the reasons
   44, 45 and 46 only in the three move procedures; no right given on a new
   object itself; the keep table; the renumber result (1..n, no gaps, no
   duplicates, in each of the three tables; the order as before the step, as
   long as no row was changed after the Fix); the setting row BackupFolder.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ72), the same checks for Department, Subject Type and Member Type:
     Add       a new row goes to the end (last + 1), whatever order is
               posted, active or inactive; refused for a wrong role or an
               inactive acting user, nothing written.
     Edit      does not write the order, whatever order is posted.
     Move      up and down past the neighbour (an inactive row counts); the
               moved row is stamped, the neighbour is not; no audit row and
               no governance row. Refused: first row up and last row down
               (Reason 44), a neighbour that is not the one posted (45), a
               row that does not exist (46), another direction (3), a wrong
               role, an inactive or missing acting user: nothing written.
     Delete    closes the gap; a move with the deleted neighbour is refused
               (45), a move of the deleted row too (46); refused for a wrong
               role, nothing written.
     Forced error (a check constraint that exists only inside the
               transaction): a move and a delete whose gap closing fails
               write nothing, and the open transaction stays usable.
     1..n      no gaps and no duplicates after every block.
     Paging    Department: the 11th row moves up past the 10th and back (the
               neighbour is taken from the whole order, not from a page).
   Member Type code: the preview and the saved code (MT + 3 digits, one more
     than the highest such code, letters in either case; other codes are not
     read; none: MT001); a posted code is ignored on Add; MT999 used: the
     Add is refused (Reason 3, CodesUsedUp); an Edit still checks the code
     (control character, duplicate); the duplicate name check stays; a
     reserved type can be moved and keeps its id, code and name; the list of
     spr_GetMemberType is in display order.
   Backup folder (spr_SetBackupFolder): Check folder writes nothing; a save
     writes the setting, one audit row and one governance row (old, new,
     source page or script); the same value again writes none; clearing;
     the refusals (not a full path, a part . or .., a device path, a second
     colon, a character not allowed, too long, not found, a file) and the
     role and acting-user refusals write nothing; a forced error writes
     nothing. The folder used is SQL Server's own default backup folder
     (it exists on every server). No UNC path is tried (the SQL Server
     service would connect to that host).
   Afterwards: the tables as before, every identity counter put back.

   Not covered here: the checks the pages make (the folder of the web site,
   Sql_Backup_Mgr.IsFolderInside), the page's paging and focus, and two
   sessions at once (the table lock); see the README section.

   Result: one grid, one row per check. Status should be PASS for every row.
   SKIPPED: a lookup row is missing, or (one row) the order was changed after
   the Fix.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_MoveDepartment')), '') NOT LIKE '%MasterOrder-Step72%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetBackupFolder')), '') NOT LIKE '%MasterOrder-Step72%')
BEGIN
    RAISERROR('Step 72 is not installed in "%s". Run BMMS-Fix-MasterOrder-Step72.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Before') IS NOT NULL DROP TABLE #Before;
IF OBJECT_ID('tempdb..#R') IS NOT NULL DROP TABLE #R;
IF OBJECT_ID('tempdb..#ZZ72_Seq') IS NOT NULL DROP PROCEDURE #ZZ72_Seq;
IF OBJECT_ID('tempdb..#ZZ72_Pos') IS NOT NULL DROP PROCEDURE #ZZ72_Pos;
IF OBJECT_ID('tempdb..#ZZ72_Snap') IS NOT NULL DROP PROCEDURE #ZZ72_Snap;
IF OBJECT_ID('tempdb..#ZZ72_Add') IS NOT NULL DROP PROCEDURE #ZZ72_Add;
IF OBJECT_ID('tempdb..#ZZ72_Upd') IS NOT NULL DROP PROCEDURE #ZZ72_Upd;
IF OBJECT_ID('tempdb..#ZZ72_Move') IS NOT NULL DROP PROCEDURE #ZZ72_Move;
IF OBJECT_ID('tempdb..#ZZ72_Del') IS NOT NULL DROP PROCEDURE #ZZ72_Del;
IF OBJECT_ID('tempdb..#ZZ72_Stamp') IS NOT NULL DROP PROCEDURE #ZZ72_Stamp;
IF OBJECT_ID('tempdb..#ZZ72_Bk') IS NOT NULL DROP PROCEDURE #ZZ72_Bk;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(1000));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- @Tb: 'D' Department, 'S' Subject_Type, 'M' Member_Type

-- '1..n' when the order numbers of the table are 1..n with no gap, no duplicate and no empty number
CREATE PROCEDURE #ZZ72_Seq
    @Tb CHAR(1),
    @Out VARCHAR(100) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Bad INT;
    IF (@Tb = 'D')
        SET @Bad = (SELECT COUNT(*) FROM (SELECT OrderNo AS O, ROW_NUMBER() OVER (ORDER BY OrderNo, DepartmentId) AS N FROM Department) x WHERE x.O IS NULL OR x.O <> x.N);
    ELSE IF (@Tb = 'S')
        SET @Bad = (SELECT COUNT(*) FROM (SELECT OrderNo AS O, ROW_NUMBER() OVER (ORDER BY OrderNo, SubjectTypeId) AS N FROM Subject_Type) x WHERE x.O IS NULL OR x.O <> x.N);
    ELSE
        SET @Bad = (SELECT COUNT(*) FROM (SELECT DisplayOrder AS O, ROW_NUMBER() OVER (ORDER BY DisplayOrder, MemberTypeId) AS N FROM Member_Type) x WHERE x.O IS NULL OR x.O <> x.N);
    SET @Out = CASE WHEN @Bad = 0 THEN '1..n' ELSE 'BROKEN: ' + CAST(@Bad AS VARCHAR(12)) + ' row(s) out of place' END;
END
GO

-- The order number of one row (NULL when the row does not exist)
CREATE PROCEDURE #ZZ72_Pos
    @Tb CHAR(1),
    @Id INT,
    @Pos INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Pos = NULL;
    IF (@Tb = 'D') SELECT @Pos = OrderNo FROM Department WHERE DepartmentId = @Id;
    ELSE IF (@Tb = 'S') SELECT @Pos = OrderNo FROM Subject_Type WHERE SubjectTypeId = @Id;
    ELSE SELECT @Pos = DisplayOrder FROM Member_Type WHERE MemberTypeId = @Id;
END
GO

-- The table as one string: count, checksum of every column, and a plain sum of id x order (CHECKSUM_AGG is an XOR,
-- two rows changed the same way would cancel out)
CREATE PROCEDURE #ZZ72_Snap
    @Tb CHAR(1),
    @S VARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    IF (@Tb = 'D')
        SELECT @S = CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) + ' '
                  + CAST(ISNULL(SUM(CAST(DepartmentId AS BIGINT) * ISNULL(OrderNo, 0)), 0) AS VARCHAR(30)) FROM Department;
    ELSE IF (@Tb = 'S')
        SELECT @S = CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) + ' '
                  + CAST(ISNULL(SUM(CAST(SubjectTypeId AS BIGINT) * ISNULL(OrderNo, 0)), 0) AS VARCHAR(30)) FROM Subject_Type;
    ELSE
        SELECT @S = CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) + ' '
                  + CAST(ISNULL(SUM(CAST(MemberTypeId AS BIGINT) * ISNULL(DisplayOrder, 0)), 0) AS VARCHAR(30)) FROM Member_Type;
END
GO

-- Add through the save procedure of the master; @Out 'Result r, Reason n[, detail]' or 'Error n'; @Id the row with that name
CREATE PROCEDURE #ZZ72_Add
    @Tb CHAR(1),
    @Cd VARCHAR(10),
    @Name VARCHAR(50),
    @Status INT,
    @User INT,
    @PostOrder INT,
    @Out VARCHAR(400) OUTPUT,
    @Id INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Now DATETIME = GETDATE();
    DELETE FROM #R;
    BEGIN TRY
        IF (@Tb = 'D')
            INSERT INTO #R EXEC spr_AddEditDepartment @Code = 'Save', @DepartmentId = 0, @DepartmentCode = @Cd, @DepartmentName = @Name,
                @OrderNo = @PostOrder, @StatusId = @Status, @CreatedOn = @Now, @CreatedBy = @User, @UpdatedOn = NULL, @UpdatedBy = NULL, @ActingUserId = @User;
        ELSE IF (@Tb = 'S')
            INSERT INTO #R EXEC spr_AddEditSubjectType @Code = 'Save', @SubjectTypeId = 0, @SubjectTypeCode = @Cd, @SubjectTypeName = @Name,
                @OrderNo = @PostOrder, @StatusId = @Status, @CreatedOn = @Now, @CreatedBy = @User, @UpdatedOn = NULL, @UpdatedBy = NULL;
        ELSE
            INSERT INTO #R EXEC spr_AddEditMemberType @Code = 'Save', @MemberTypeId = 0, @MemberTypeCode = @Cd, @MemberTypeName = @Name,
                @StatusId = @Status, @MemberScope = 'C', @DisplayOrder = @PostOrder, @ActingUserId = @User;
        SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                                  + CASE WHEN ISNULL(ReasonDetail, N'') <> N'' THEN ', ' + CAST(ReasonDetail AS VARCHAR(200)) ELSE '' END FROM #R), 'no result');
    END TRY
    BEGIN CATCH
        SET @Out = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
    SET @Id = NULL;
    IF (@Tb = 'D') SELECT @Id = DepartmentId FROM Department WHERE DepartmentName = @Name;
    ELSE IF (@Tb = 'S') SELECT @Id = SubjectTypeId FROM Subject_Type WHERE SubjectTypeName = @Name;
    ELSE SELECT @Id = MemberTypeId FROM Member_Type WHERE MemberTypeName = @Name;
END
GO

-- Edit through the save procedure: a new name, the status 1, a posted order
CREATE PROCEDURE #ZZ72_Upd
    @Tb CHAR(1),
    @Id INT,
    @Cd VARCHAR(50),
    @Name VARCHAR(50),
    @User INT,
    @PostOrder INT,
    @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Now DATETIME = GETDATE();
    DELETE FROM #R;
    BEGIN TRY
        IF (@Tb = 'D')
            INSERT INTO #R EXEC spr_AddEditDepartment @Code = 'Update', @DepartmentId = @Id, @DepartmentCode = @Cd, @DepartmentName = @Name,
                @OrderNo = @PostOrder, @StatusId = 1, @CreatedOn = NULL, @CreatedBy = NULL, @UpdatedOn = @Now, @UpdatedBy = @User, @ActingUserId = @User;
        ELSE IF (@Tb = 'S')
            INSERT INTO #R EXEC spr_AddEditSubjectType @Code = 'Update', @SubjectTypeId = @Id, @SubjectTypeCode = @Cd, @SubjectTypeName = @Name,
                @OrderNo = @PostOrder, @StatusId = 1, @CreatedOn = NULL, @CreatedBy = NULL, @UpdatedOn = @Now, @UpdatedBy = @User;
        ELSE
            INSERT INTO #R EXEC spr_AddEditMemberType @Code = 'Update', @MemberTypeId = @Id, @MemberTypeCode = @Cd, @MemberTypeName = @Name,
                @StatusId = 1, @MemberScope = 'C', @DisplayOrder = @PostOrder, @ActingUserId = @User;
        SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                                  + CASE WHEN ISNULL(ReasonDetail, N'') <> N'' THEN ', ' + CAST(ReasonDetail AS VARCHAR(200)) ELSE '' END FROM #R), 'no result');
    END TRY
    BEGIN CATCH
        SET @Out = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
END
GO

-- Move through the move procedure of the master.
-- @Plain = 1 (the forced-error cases): the procedure is called without INSERT ... EXEC, because a procedure that
-- rolls back to its savepoint cannot do so inside an INSERT ... EXEC (error 3915); @Out is then 'Error n', or
-- 'no error' when the call did not fail (its result row then shows as a grid of its own).
CREATE PROCEDURE #ZZ72_Move
    @Tb CHAR(1),
    @Id INT,
    @Nb INT,
    @Dir CHAR(1),
    @User INT,
    @Out VARCHAR(400) OUTPUT,
    @Plain BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM #R;
    BEGIN TRY
        IF (@Plain = 1)
        BEGIN
            IF (@Tb = 'D') EXEC spr_MoveDepartment @DepartmentId = @Id, @NeighbourId = @Nb, @Direction = @Dir, @ActingUserId = @User;
            ELSE IF (@Tb = 'S') EXEC spr_MoveSubjectType @SubjectTypeId = @Id, @NeighbourId = @Nb, @Direction = @Dir, @ActingUserId = @User;
            ELSE EXEC spr_MoveMemberType @MemberTypeId = @Id, @NeighbourId = @Nb, @Direction = @Dir, @ActingUserId = @User;
            SET @Out = 'no error';
            RETURN;
        END
        IF (@Tb = 'D')
            INSERT INTO #R EXEC spr_MoveDepartment @DepartmentId = @Id, @NeighbourId = @Nb, @Direction = @Dir, @ActingUserId = @User;
        ELSE IF (@Tb = 'S')
            INSERT INTO #R EXEC spr_MoveSubjectType @SubjectTypeId = @Id, @NeighbourId = @Nb, @Direction = @Dir, @ActingUserId = @User;
        ELSE
            INSERT INTO #R EXEC spr_MoveMemberType @MemberTypeId = @Id, @NeighbourId = @Nb, @Direction = @Dir, @ActingUserId = @User;
        SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                                  + CASE WHEN ISNULL(ReasonDetail, N'') <> N'' THEN ', ' + CAST(ReasonDetail AS VARCHAR(200)) ELSE '' END FROM #R), 'no result');
    END TRY
    BEGIN CATCH
        SET @Out = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
END
GO

-- Delete through the delete procedure of the master; @Plain as in #ZZ72_Move
CREATE PROCEDURE #ZZ72_Del
    @Tb CHAR(1),
    @Id INT,
    @User INT,
    @Out VARCHAR(400) OUTPUT,
    @Plain BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM #R;
    BEGIN TRY
        IF (@Plain = 1)
        BEGIN
            IF (@Tb = 'D') EXEC spr_DeleteDepartmentByDeptId @DeptId = @Id, @ActingUserId = @User;
            ELSE IF (@Tb = 'S') EXEC spr_DeleteSubjectTypeBySubjectTypeId @SubjectTypeId = @Id, @ActingUserId = @User;
            ELSE EXEC spr_DeleteMemberTypeByMemberTypeId @MemberTypeId = @Id, @ActingUserId = @User;
            SET @Out = 'no error';
            RETURN;
        END
        IF (@Tb = 'D')
            INSERT INTO #R EXEC spr_DeleteDepartmentByDeptId @DeptId = @Id, @ActingUserId = @User;
        ELSE IF (@Tb = 'S')
            INSERT INTO #R EXEC spr_DeleteSubjectTypeBySubjectTypeId @SubjectTypeId = @Id, @ActingUserId = @User;
        ELSE
            INSERT INTO #R EXEC spr_DeleteMemberTypeByMemberTypeId @MemberTypeId = @Id, @ActingUserId = @User;
        SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                                  + CASE WHEN ISNULL(ReasonDetail, N'') <> N'' THEN ', ' + CAST(ReasonDetail AS VARCHAR(200)) ELSE '' END FROM #R), 'no result');
    END TRY
    BEGIN CATCH
        SET @Out = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
END
GO

-- Who last changed the row, and when
CREATE PROCEDURE #ZZ72_Stamp
    @Tb CHAR(1),
    @Id INT,
    @By INT OUTPUT,
    @Out VARCHAR(100) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @On DATETIME;
    SELECT @By = NULL, @On = NULL;
    IF (@Tb = 'D') SELECT @By = UpdatedBy, @On = UpdatedOn FROM Department WHERE DepartmentId = @Id;
    ELSE IF (@Tb = 'S') SELECT @By = UpdatedBy, @On = UpdatedOn FROM Subject_Type WHERE SubjectTypeId = @Id;
    ELSE SELECT @By = UpdatedBy, @On = UpdatedOn FROM Member_Type WHERE MemberTypeId = @Id;
    SET @Out = ISNULL(CAST(@By AS VARCHAR(12)), 'null') + ' ' + ISNULL(CONVERT(VARCHAR(30), @On, 121), 'null');
END
GO

-- spr_SetBackupFolder, called as the pages and the script call it but without its result row (@ReturnRow = 0), so
-- that the written rows can be counted around the call.
-- @Out 'Result r, Reason n[, detail]; setting unchanged|changed; audit a, log g' (rows written by this call)
CREATE PROCEDURE #ZZ72_Bk
    @Folder NVARCHAR(400),
    @User INT,
    @CheckOnly BIT,
    @FromScript BIT,
    @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @bR INT, @bN INT, @bD NVARCHAR(2000);
    DECLARE @V0 VARCHAR(250) = (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder');
    DECLARE @A0 INT = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);
    DECLARE @G0 INT = ISNULL((SELECT MAX(GovChangeId) FROM Governance_Change_Log), 0);
    BEGIN TRY
        EXEC spr_SetBackupFolder @Folder = @Folder, @ActingUserId = @User, @CheckOnly = @CheckOnly, @FromScript = @FromScript, @ReturnRow = 0,
             @Result = @bR OUTPUT, @Reason = @bN OUTPUT, @ReasonDetail = @bD OUTPUT;
        SET @Out = 'Result ' + ISNULL(CAST(@bR AS VARCHAR(4)), 'null') + ', Reason ' + ISNULL(CAST(@bN AS VARCHAR(4)), 'null')
                 + CASE WHEN ISNULL(@bD, N'') <> N'' THEN ', ' + CAST(@bD AS VARCHAR(200)) ELSE '' END;
    END TRY
    BEGIN CATCH
        SET @Out = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
    SET @Out = @Out
             + CASE WHEN ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder'), '<none>') COLLATE Latin1_General_BIN
                         = ISNULL(@V0, '<none>') COLLATE Latin1_General_BIN THEN '; setting unchanged' ELSE '; setting changed' END
             + '; audit ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @A0) AS VARCHAR(12))
             + ', log ' + CAST((SELECT COUNT(*) FROM Governance_Change_Log WHERE GovChangeId > @G0) AS VARCHAR(12));
END
GO

DECLARE @S VARCHAR(200);
EXEC #ZZ72_Snap 'D', @S OUTPUT; INSERT INTO #Before (Name, Value) VALUES ('Department', @S);
EXEC #ZZ72_Snap 'S', @S OUTPUT; INSERT INTO #Before (Name, Value) VALUES ('Subject_Type', @S);
EXEC #ZZ72_Snap 'M', @S OUTPUT; INSERT INTO #Before (Name, Value) VALUES ('Member_Type', @S);
INSERT INTO #Before (Name, Value)
SELECT 'App_Setting', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM App_Setting;
INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
INSERT INTO #Before (Name, Value)
SELECT 'Audit_Trail_Master', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master;
INSERT INTO #Before (Name, Value)
SELECT 'Governance_Change_Log', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(GovChangeId), 0) AS VARCHAR(12)) FROM Governance_Change_Log;
INSERT INTO #Before (Name, Value)
SELECT 'Check constraints named ZZ72', CAST(COUNT(*) AS VARCHAR(12)) FROM sys.check_constraints WHERE name LIKE 'ZZ72%';
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
DECLARE @Out VARCHAR(400), @Out2 VARCHAR(400), @Sql NVARCHAR(MAX), @Bad VARCHAR(1000), @Txt VARCHAR(4000);
DECLARE @S1 VARCHAR(200), @S2 VARCHAR(200), @St1 VARCHAR(100), @St2 VARCHAR(100), @By INT;
DECLARE @Now DATETIME = GETDATE();
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @Dept INT = (SELECT TOP 1 DepartmentId FROM Department ORDER BY DepartmentId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @Adm INT, @Adm2 INT, @AdmOff INT, @Ctl INT, @Unknown INT;
DECLARE @i INT, @Tb CHAR(1), @Lb VARCHAR(20), @RoleNo VARCHAR(4), @DelRoleNo VARCHAR(4);
DECLARE @n0 INT, @n INT, @p INT, @p2 INT, @p3 INT, @p4 INT, @k INT;
DECLARE @A1 INT, @A2 INT, @A3 INT, @A4 INT, @X INT, @First INT, @Missing INT, @P10 INT, @P11 INT;
DECLARE @Au0 INT, @Gv0 INT;
DECLARE @Nm VARCHAR(50), @Cd VARCHAR(10);
DECLARE @Next VARCHAR(50), @Want VARCHAR(50), @M1 INT, @M2 INT, @M3 INT, @Res INT, @ResSnap VARCHAR(400);
DECLARE @L TABLE (Seq INT IDENTITY(1,1), MemberTypeId INT, MemberTypeCode VARCHAR(50), MemberTypeName VARCHAR(50), StatusId INT, StatusName VARCHAR(100),
                  MemberScope CHAR(1), ScopeName VARCHAR(20), DisplayOrder INT, IsReserved INT,
                  CommitteeUseCount INT, MeetingUseCount INT, CanEdit INT, CanDelete INT);
DECLARE @N1 TABLE (NextMemberTypeCode VARCHAR(50));
DECLARE @Good NVARCHAR(400) = CAST(SERVERPROPERTY('InstanceDefaultBackupPath') AS NVARCHAR(400));
DECLARE @File NVARCHAR(400) = (SELECT TOP 1 physical_name FROM sys.database_files WHERE type = 0 ORDER BY file_id);
DECLARE @Folder NVARCHAR(400), @V VARCHAR(250);

-------------------------------------------------------------------------------
-- 1. Installation (read only)
-------------------------------------------------------------------------------
INSERT INTO @T SELECT 'Marker MasterOrder-Step72 on the 14 objects', '14',
       CAST(COUNT(*) AS VARCHAR(4))
FROM (VALUES ('fn_NextMemberTypeCode'), ('spr_GetNextMemberTypeCode'), ('spr_GetMemberType'), ('spr_AddEditMemberType'),
             ('spr_DeleteMemberTypeByMemberTypeId'), ('spr_AddEditDepartment'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'), ('spr_MoveDepartment'),
             ('spr_MoveSubjectType'), ('spr_MoveMemberType'), ('spr_SetBackupFolder'),
             ('spr_GetBackupFolderSeen')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MasterOrder-Step72%';

INSERT INTO @T SELECT 'The earlier markers are kept (steps 21, 39, 40, 56, 57, 66)', '11',
       CAST(COUNT(*) AS VARCHAR(4))
FROM (VALUES ('spr_GetMemberType', 'MemberTypes-Step21'),
             ('spr_AddEditMemberType', 'MemberTypes-Step21'), ('spr_AddEditMemberType', 'RoleAccess-Step40'),
             ('spr_AddEditMemberType', 'DatabaseLocal-Step57'),
             ('spr_DeleteMemberTypeByMemberTypeId', 'MemberTypes-Step21'), ('spr_DeleteMemberTypeByMemberTypeId', 'RoleAccess-Step40'),
             ('spr_AddEditDepartment', 'GovernanceLog-Step56'),
             ('spr_DeleteDepartmentByDeptId', 'UserHistory-Step39'), ('spr_DeleteDepartmentByDeptId', 'MastersActingUser-Step66'),
             ('spr_AddEditSubjectType', 'MastersActingUser-Step66'),
             ('spr_DeleteSubjectTypeBySubjectTypeId', 'MastersActingUser-Step66')) k(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') LIKE '%' + k.Marker + '%';

INSERT INTO @T SELECT 'spr_AddEditDepartment: parameters unchanged (the order parameter is kept for the older callers)',
       '@Code,@DepartmentId,@DepartmentCode,@DepartmentName,@OrderNo,@StatusId,@CreatedOn,@CreatedBy,@UpdatedOn,@UpdatedBy,@ActingUserId,@Result,@Reason',
       STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_AddEditDepartment')
              ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '');
INSERT INTO @T SELECT 'spr_AddEditSubjectType: parameters unchanged',
       '@Code,@SubjectTypeId,@SubjectTypeCode,@SubjectTypeName,@OrderNo,@StatusId,@CreatedOn,@CreatedBy,@UpdatedOn,@UpdatedBy',
       STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_AddEditSubjectType')
              ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '');
INSERT INTO @T SELECT 'spr_AddEditMemberType: parameters unchanged',
       '@Code,@MemberTypeId,@MemberTypeCode,@MemberTypeName,@StatusId,@CreatedOn,@CreatedBy,@UpdatedOn,@UpdatedBy,@MemberScope,@DisplayOrder,@ActingUserId',
       STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_AddEditMemberType')
              ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '');
INSERT INTO @T SELECT 'The three delete procedures: parameters unchanged',
       '@DeptId,@ActingUserId|@SubjectTypeId,@ActingUserId|@MemberTypeId,@ActingUserId',
       STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_DeleteDepartmentByDeptId') ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '') + '|'
     + STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_DeleteSubjectTypeBySubjectTypeId') ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '') + '|'
     + STUFF((SELECT ',' + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_DeleteMemberTypeByMemberTypeId') ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, '');

INSERT INTO @T SELECT 'spr_GetDepartment and spr_GetSubjectType are not touched (no step 72 marker; they read OrderNo as before)', '0 1 1',
       CAST((SELECT COUNT(*) FROM sys.sql_modules WHERE object_id IN (OBJECT_ID('dbo.spr_GetDepartment'), OBJECT_ID('dbo.spr_GetSubjectType'))
               AND definition LIKE '%MasterOrder-Step72%') AS VARCHAR(4)) + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetDepartment')) LIKE '%OrderNo%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetSubjectType')) LIKE '%OrderNo%' THEN '1' ELSE '0' END;

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('fn_NextMemberTypeCode'), ('spr_GetNextMemberTypeCode'), ('spr_GetMemberType'), ('spr_AddEditMemberType'),
             ('spr_DeleteMemberTypeByMemberTypeId'), ('spr_AddEditDepartment'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'), ('spr_MoveDepartment'),
             ('spr_MoveSubjectType'), ('spr_MoveMemberType'), ('spr_SetBackupFolder'),
             ('spr_GetBackupFolderSeen')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%THROW;%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%THROW [0-9]%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%sp[_]executesql%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%EXEC(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%EXEC (%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%EXECUTE(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%EXECUTE (%';
INSERT INTO @T SELECT 'No THROW, TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET, and no dynamic SQL, in the 14 objects', 'none', ISNULL(@Bad, 'none');

INSERT INTO @T SELECT 'No object of the database calls xp_fileexist (it answers 0 to a login that is not a sysadmin, without looking)', 'none',
       ISNULL(STUFF((SELECT ' ' + OBJECT_NAME(m.object_id) FROM sys.sql_modules m
                     WHERE m.definition LIKE '%EXEC%xp[_]fileexist @%' OR m.definition LIKE '%EXEC%xp[_]fileexist N%'
                        OR m.definition LIKE '%EXEC%.xp[_]fileexist%'
                     ORDER BY OBJECT_NAME(m.object_id) FOR XML PATH('')), 1, 1, ''), 'none');
INSERT INTO @T SELECT 'The folder reaches sys.dm_os_file_exists as a parameter only, in spr_GetBackupFolderSeen only; spr_SetBackupFolder calls it', 'spr_GetBackupFolderSeen 1 1',
       ISNULL(STUFF((SELECT ' ' + OBJECT_NAME(m.object_id) FROM sys.sql_modules m WHERE m.definition LIKE '%FROM sys.dm[_]os[_]file[_]exists(%'
                     ORDER BY OBJECT_NAME(m.object_id) FOR XML PATH('')), 1, 1, ''), 'none') + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetBackupFolderSeen')) LIKE '%FROM sys.dm[_]os[_]file[_]exists(@Folder) f;%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetBackupFolder')) LIKE '%EXEC dbo.spr[_]GetBackupFolderSeen @Folder = @New, @ActingUserId = @ActingUserId, @IsFolder = @IsFolder OUTPUT;%' THEN '1' ELSE '0' END;

INSERT INTO @T SELECT 'spr_SetBackupFolder lets a network folder through only with @FromScript = 1 and a sysadmin login together', '1',
       CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetBackupFolder'))
                 LIKE '%WHEN ISNULL(@FromScript, 0) = 1 AND ISNULL(IS[_]SRVROLEMEMBER(''sysadmin''), 0) = 1 THEN 1 ELSE 0 END%'
             AND OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetBackupFolder')) LIKE '%AND @NetworkAllowed = 0%' THEN '1' ELSE '0' END;

-- The rule of step 57 (BMMS-Check-InstalledSteps.sql reads it as a marker of step 57)
INSERT INTO @T SELECT 'None of the 14 objects names another database or server (the rule of step 57)', 'none',
       ISNULL(STUFF((SELECT DISTINCT ' ' + OBJECT_NAME(d.referencing_id) FROM sys.sql_expression_dependencies d
                     WHERE (d.referenced_database_name IS NOT NULL OR d.referenced_server_name IS NOT NULL)
                       AND OBJECT_DEFINITION(d.referencing_id) LIKE '%MasterOrder-Step72%'
                     FOR XML PATH('')), 1, 1, ''), 'none');

INSERT INTO @T SELECT 'Reasons 44, 45 and 46 are set only by the three move procedures',
       'spr_MoveDepartment spr_MoveMemberType spr_MoveSubjectType',
       ISNULL(STUFF((SELECT ' ' + OBJECT_NAME(m.object_id) FROM sys.sql_modules m
                     WHERE m.definition LIKE '%@Reason = 44%' OR m.definition LIKE '%@Reason = 45%' OR m.definition LIKE '%@Reason = 46%'
                     ORDER BY OBJECT_NAME(m.object_id) FOR XML PATH('')), 1, 1, ''), 'none');

INSERT INTO @T SELECT 'No right is given or denied on a new object itself (they are reached through EXECUTE on schema dbo)', '0',
       CAST(COUNT(*) AS VARCHAR(12)) FROM sys.database_permissions dp
WHERE dp.class = 1 AND dp.major_id IN (OBJECT_ID('dbo.fn_NextMemberTypeCode'), OBJECT_ID('dbo.spr_MoveDepartment'), OBJECT_ID('dbo.spr_MoveSubjectType'),
                                       OBJECT_ID('dbo.spr_MoveMemberType'), OBJECT_ID('dbo.spr_SetBackupFolder'), OBJECT_ID('dbo.Step72_Order_Keep'),
                                       OBJECT_ID('dbo.spr_GetBackupFolderSeen'));

INSERT INTO @T SELECT 'The keep table dbo.Step72_Order_Keep is there, with its columns', 'TableName,RowId,OldOrder,KeptOn',
       ISNULL(STUFF((SELECT ',' + c.name FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.Step72_Order_Keep')
                     ORDER BY c.column_id FOR XML PATH('')), 1, 1, ''), 'none');

EXEC #ZZ72_Seq 'D', @Out OUTPUT;
INSERT INTO @T SELECT 'Renumber: Department is numbered 1..n, no gap, no duplicate, no empty number', '1..n', @Out;
EXEC #ZZ72_Seq 'S', @Out OUTPUT;
INSERT INTO @T SELECT 'Renumber: Subject_Type is numbered 1..n, no gap, no duplicate, no empty number', '1..n', @Out;
EXEC #ZZ72_Seq 'M', @Out OUTPUT;
INSERT INTO @T SELECT 'Renumber: Member_Type is numbered 1..n in one sequence over the whole table', '1..n', @Out;

-- The order as before the step. Only while no row was added, deleted, edited or moved after the Fix: a row changed
-- since (or a kept row that is gone, or a row that is not kept) makes this row SKIPPED.
IF (OBJECT_ID('dbo.Step72_Order_Keep') IS NULL)
    INSERT INTO @T VALUES ('Renumber: the order is the order before the step', 'same order', 'the keep table is missing');
ELSE
BEGIN
    SET @Sql = N'
    DECLARE @KeptOn DATETIME = (SELECT MAX(KeptOn) FROM dbo.Step72_Order_Keep);
    DECLARE @Changed INT, @Wrong INT;
    DECLARE @Now TABLE (Tb VARCHAR(20), Id INT, O INT, Nm VARCHAR(50), C DATETIME, U DATETIME);
    INSERT INTO @Now SELECT ''Department'', DepartmentId, OrderNo, DepartmentName, CreatedOn, UpdatedOn FROM Department
               UNION ALL SELECT ''Subject_Type'', SubjectTypeId, OrderNo, SubjectTypeName, CreatedOn, UpdatedOn FROM Subject_Type
               UNION ALL SELECT ''Member_Type'', MemberTypeId, DisplayOrder, MemberTypeName, CreatedOn, UpdatedOn FROM Member_Type;
    SET @Changed = (SELECT COUNT(*) FROM @Now n FULL JOIN dbo.Step72_Order_Keep k ON k.TableName = n.Tb AND k.RowId = n.Id
                    WHERE n.Id IS NULL OR k.RowId IS NULL OR n.C > @KeptOn OR n.U > @KeptOn);
    SET @Wrong = (SELECT COUNT(*) FROM (SELECT n.O,
                         ROW_NUMBER() OVER (PARTITION BY n.Tb ORDER BY CASE WHEN k.OldOrder IS NULL THEN 1 ELSE 0 END, k.OldOrder, n.Nm, n.Id) AS Want
                         FROM @Now n JOIN dbo.Step72_Order_Keep k ON k.TableName = n.Tb AND k.RowId = n.Id) x WHERE x.O <> x.Want);
    SET @Out = CASE WHEN @Changed > 0 THEN ''SKIPPED'' WHEN @Wrong = 0 THEN ''same order'' ELSE CAST(@Wrong AS VARCHAR(12)) + '' row(s) in another place'' END;';
    EXEC sp_executesql @Sql, N'@Out VARCHAR(400) OUTPUT', @Out = @Out OUTPUT;
    INSERT INTO @T SELECT 'Renumber: the order is the order before the step (old number, then name, then id; SKIPPED once a row was changed after the Fix)',
           'same order', @Out;
END

INSERT INTO @T SELECT 'The setting row BackupFolder is there', '1', CAST(COUNT(*) AS VARCHAR(4)) FROM App_Setting WHERE SettingCode = 'BackupFolder';

IF (@Sys IS NULL OR @Desig IS NULL OR @Dept IS NULL OR @rAdm IS NULL OR @rCtl IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, a department, the roles admin and controller', 'PASS', 'SKIPPED');
    GOTO Report;
END

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ72 admin', @Dept, @Desig, NULL, @rAdm, 'zz72adm@example.invalid', 'zz72adm', 'not-a-login', 1, @Now, @Sys, @Now, @Sys);
    SET @Adm = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ72 admin two', @Dept, @Desig, NULL, @rAdm, 'zz72adm2@example.invalid', 'zz72adm2', 'not-a-login', 1, @Now, @Sys, @Now, @Sys);
    SET @Adm2 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ72 admin off', @Dept, @Desig, NULL, @rAdm, 'zz72off@example.invalid', 'zz72off', 'not-a-login', 0, @Now, @Sys, @Now, @Sys);
    SET @AdmOff = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ72 controller', @Dept, @Desig, NULL, @rCtl, 'zz72ctl@example.invalid', 'zz72ctl', 'not-a-login', 1, @Now, @Sys, @Now, @Sys);
    SET @Ctl = SCOPE_IDENTITY();
    SET @Unknown = ISNULL((SELECT MAX(UserId) FROM Users), 0) + 100000;

    ---------------------------------------------------------------------------
    -- 3. The same checks for the three masters
    ---------------------------------------------------------------------------
    SET @i = 1;
    WHILE (@i <= 3)
    BEGIN
        SET @Tb = SUBSTRING('DSM', @i, 1);
        SET @Lb = CASE @Tb WHEN 'D' THEN 'Department: ' WHEN 'S' THEN 'Subject Type: ' ELSE 'Member Type: ' END;
        -- The refusal of a Controller: Department and Member Type save and move 4, Subject Type 38 (fn_ActingUserRefusal);
        -- the Department and Subject Type deletes 38, the Member Type delete 4. As the step 71 procedures.
        SET @RoleNo = CASE @Tb WHEN 'S' THEN '38' ELSE '4' END;
        SET @DelRoleNo = CASE @Tb WHEN 'M' THEN '4' ELSE '38' END;
        SET @Au0 = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);
        SET @Gv0 = ISNULL((SELECT MAX(GovChangeId) FROM Governance_Change_Log), 0);

        SET @n0 = CASE @Tb WHEN 'D' THEN (SELECT COUNT(*) FROM Department) WHEN 'S' THEN (SELECT COUNT(*) FROM Subject_Type)
                           ELSE (SELECT COUNT(*) FROM Member_Type) END;
        SET @First = CASE @Tb WHEN 'D' THEN (SELECT DepartmentId FROM Department WHERE OrderNo = 1)
                              WHEN 'S' THEN (SELECT SubjectTypeId FROM Subject_Type WHERE OrderNo = 1)
                              ELSE (SELECT MemberTypeId FROM Member_Type WHERE DisplayOrder = 1) END;
        SET @Missing = CASE @Tb WHEN 'D' THEN (SELECT ISNULL(MAX(DepartmentId), 0) FROM Department)
                                WHEN 'S' THEN (SELECT ISNULL(MAX(SubjectTypeId), 0) FROM Subject_Type)
                                ELSE (SELECT ISNULL(MAX(MemberTypeId), 0) FROM Member_Type) END + 100000;

        -- Add: to the end, whatever order is posted
        SET @Nm = 'ZZ72 ' + @Tb + ' one'; SET @Cd = 'ZZ72' + @Tb + '1';
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @Adm, 1, @Out OUTPUT, @A1 OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A1, @p OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add by an Admin, order 1 posted: saved at the end (last + 1)',
               'Result 1, Reason 0 / ' + CAST(@n0 + 1 AS VARCHAR(12)), @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none');

        SET @Nm = 'ZZ72 ' + @Tb + ' two'; SET @Cd = 'ZZ72' + @Tb + '2';
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 0, @Adm, NULL, @Out OUTPUT, @A2 OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A2, @p OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add of an inactive row, no order posted: at the end',
               'Result 1, Reason 0 / ' + CAST(@n0 + 2 AS VARCHAR(12)), @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none');

        SET @Nm = 'ZZ72 ' + @Tb + ' three'; SET @Cd = 'ZZ72' + @Tb + '3';
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @Sys, 9999, @Out OUTPUT, @A3 OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A3, @p OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add by the system account, order 9999 posted: at the end',
               'Result 1, Reason 0 / ' + CAST(@n0 + 3 AS VARCHAR(12)), @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none');

        SET @Nm = 'ZZ72 ' + @Tb + ' four'; SET @Cd = 'ZZ72' + @Tb + '4';
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @Adm, -5, @Out OUTPUT, @A4 OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A4, @p OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add, order -5 posted: at the end',
               'Result 1, Reason 0 / ' + CAST(@n0 + 4 AS VARCHAR(12)), @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none');

        EXEC #ZZ72_Seq @Tb, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'After four adds: 1..n, no gap, no duplicate', '1..n', @Out;

        -- Add refused: nothing written
        EXEC #ZZ72_Snap @Tb, @S1 OUTPUT;
        SET @Nm = 'ZZ72 ' + @Tb + ' no'; SET @Cd = 'ZZ72' + @Tb + 'N';
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @Ctl, 1, @Out OUTPUT, @X OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add by a Controller refused', 'Result 0, Reason ' + @RoleNo, @Out;
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @AdmOff, 1, @Out OUTPUT, @X OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add by an inactive Admin refused', 'Result 0, Reason 8', @Out;
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @Unknown, 1, @Out OUTPUT, @X OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Add by an unknown acting user refused', 'Result 0, Reason 8', @Out;
        EXEC #ZZ72_Snap @Tb, @S2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'After the refused adds: the table is unchanged', 'unchanged', CASE WHEN @S1 = @S2 THEN 'unchanged' ELSE 'CHANGED' END;

        -- Edit: the order is not written
        SET @Nm = 'ZZ72 ' + @Tb + ' one renamed'; SET @Cd = 'ZZ72' + @Tb + '1';
        EXEC #ZZ72_Upd @Tb, @A1, @Cd, @Nm, @Adm, 1, @Out OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A1, @p OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Edit (new name), order 1 posted: saved, the order is not written',
               'Result 1, Reason 0 / ' + CAST(@n0 + 1 AS VARCHAR(12)), @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none');

        -- Move up past an inactive neighbour, by another Admin
        EXEC #ZZ72_Stamp @Tb, @A2, @By OUTPUT, @St1 OUTPUT;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', @Adm2, @Out OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A1, @p OUTPUT; EXEC #ZZ72_Pos @Tb, @A2, @p2 OUTPUT; EXEC #ZZ72_Pos @Tb, @A3, @p3 OUTPUT; EXEC #ZZ72_Pos @Tb, @A4, @p4 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Up past the inactive neighbour: the two rows swap, the others stay (places of one, two, three, four)',
               'Result 1, Reason 0 / ' + CAST(@n0 + 1 AS VARCHAR(12)) + ' ' + CAST(@n0 + 3 AS VARCHAR(12)) + ' ' + CAST(@n0 + 2 AS VARCHAR(12)) + ' ' + CAST(@n0 + 4 AS VARCHAR(12)),
               @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none') + ' ' + ISNULL(CAST(@p2 AS VARCHAR(12)), 'none') + ' '
                    + ISNULL(CAST(@p3 AS VARCHAR(12)), 'none') + ' ' + ISNULL(CAST(@p4 AS VARCHAR(12)), 'none');
        EXEC #ZZ72_Stamp @Tb, @A3, @By OUTPUT, @Out OUTPUT;
        EXEC #ZZ72_Stamp @Tb, @A2, @k OUTPUT, @St2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'The moved row is stamped with the acting Admin; the neighbour''s stamp is not changed',
               'moved by the acting Admin, neighbour as before',
               CASE WHEN @By = @Adm2 THEN 'moved by the acting Admin' ELSE 'moved row stamped ' + ISNULL(CAST(@By AS VARCHAR(12)), 'null') END
             + CASE WHEN @St1 = @St2 THEN ', neighbour as before' ELSE ', neighbour CHANGED' END;
        EXEC #ZZ72_Seq @Tb, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'After the move: 1..n, no gap, no duplicate', '1..n', @Out;

        -- Move down: back
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'D', @Adm, @Out OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A2, @p2 OUTPUT; EXEC #ZZ72_Pos @Tb, @A3, @p3 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Down past the same neighbour: back in place (places of two, three)',
               'Result 1, Reason 0 / ' + CAST(@n0 + 2 AS VARCHAR(12)) + ' ' + CAST(@n0 + 3 AS VARCHAR(12)),
               @Out + ' / ' + ISNULL(CAST(@p2 AS VARCHAR(12)), 'none') + ' ' + ISNULL(CAST(@p3 AS VARCHAR(12)), 'none');

        -- Refusals: nothing written
        EXEC #ZZ72_Snap @Tb, @S1 OUTPUT;
        EXEC #ZZ72_Move @Tb, @First, NULL, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Up of the first row refused (Reason 44, Top)', 'Result 0, Reason 44, Top', @Out;
        EXEC #ZZ72_Move @Tb, @First, @A1, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Up of the first row with a neighbour posted: still Reason 44', 'Result 0, Reason 44, Top', @Out;
        EXEC #ZZ72_Move @Tb, @A4, NULL, 'D', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Down of the last row refused (Reason 44, Bottom)', 'Result 0, Reason 44, Bottom', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A1, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Up with a neighbour that is not the row above refused (Reason 45)', 'Result 0, Reason 45', @Out;
        EXEC #ZZ72_Move @Tb, @A3, NULL, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Up with no neighbour posted refused (Reason 45)', 'Result 0, Reason 45', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'D', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Down with the row above posted as neighbour refused (Reason 45)', 'Result 0, Reason 45', @Out;
        EXEC #ZZ72_Move @Tb, @Missing, @A2, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move of a row that does not exist refused (Reason 46)', 'Result 0, Reason 46', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'X', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move with direction X refused (Reason 3, Direction)', 'Result 0, Reason 3, Direction', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, NULL, @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move with no direction refused (Reason 3, Direction)', 'Result 0, Reason 3, Direction', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', @Ctl, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move by a Controller refused', 'Result 0, Reason ' + @RoleNo, @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', @AdmOff, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move by an inactive Admin refused', 'Result 0, Reason 8', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', NULL, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move with no acting user refused', 'Result 0, Reason 8', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', 0, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move with acting user 0 refused', 'Result 0, Reason 8', @Out;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', @Unknown, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move by an unknown acting user refused', 'Result 0, Reason 8', @Out;
        EXEC #ZZ72_Snap @Tb, @S2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'After the 14 refused moves: the table is unchanged', 'unchanged', CASE WHEN @S1 = @S2 THEN 'unchanged' ELSE 'CHANGED' END;

        -- A forced error in a move: nothing written, the open transaction stays usable
        SET @Sql = N'ALTER TABLE dbo.' + CASE @Tb WHEN 'D' THEN N'Department' WHEN 'S' THEN N'Subject_Type' ELSE N'Member_Type' END
                 + N' WITH NOCHECK ADD CONSTRAINT ZZ72_CK_Move CHECK (NOT ('
                 + CASE @Tb WHEN 'D' THEN N'DepartmentId' WHEN 'S' THEN N'SubjectTypeId' ELSE N'MemberTypeId' END + N' = ' + CAST(@A2 AS NVARCHAR(12))
                 + N' AND ' + CASE @Tb WHEN 'M' THEN N'DisplayOrder' ELSE N'OrderNo' END + N' = ' + CAST(@n0 + 3 AS NVARCHAR(12)) + N'))';
        EXEC sp_executesql @Sql;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', @Adm, @Out OUTPUT, 1;
        EXEC #ZZ72_Snap @Tb, @S2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Forced error in a move (a check constraint of the test): the error is raised again (RAISERROR, 50000), nothing written, the transaction still open',
               'Error 50000; unchanged; open',
               @Out + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; CHANGED' END + CASE WHEN XACT_STATE() = 1 THEN '; open' ELSE '; NOT open' END;
        SET @Sql = N'ALTER TABLE dbo.' + CASE @Tb WHEN 'D' THEN N'Department' WHEN 'S' THEN N'Subject_Type' ELSE N'Member_Type' END + N' DROP CONSTRAINT ZZ72_CK_Move';
        EXEC sp_executesql @Sql;

        -- No audit row and no governance row by the adds, the edit and the moves (an Edit of these masters writes none)
        INSERT INTO @T SELECT @Lb + 'The adds, the edit and the moves wrote no audit row and no governance row (as an Edit of this master)', '0 0',
               CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @Au0) AS VARCHAR(12)) + ' '
             + CAST((SELECT COUNT(*) FROM Governance_Change_Log WHERE GovChangeId > @Gv0) AS VARCHAR(12));

        -- Delete refused: nothing written
        EXEC #ZZ72_Del @Tb, @A2, @Ctl, @Out OUTPUT;
        EXEC #ZZ72_Snap @Tb, @S2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Delete by a Controller refused, nothing written', 'Result 0, Reason ' + @DelRoleNo + '; unchanged',
               @Out + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; CHANGED' END;

        -- A forced error while the gap is closed: the delete is undone too
        EXEC #ZZ72_Pos @Tb, @A4, @p4 OUTPUT;
        SET @Sql = N'ALTER TABLE dbo.' + CASE @Tb WHEN 'D' THEN N'Department' WHEN 'S' THEN N'Subject_Type' ELSE N'Member_Type' END
                 + N' WITH NOCHECK ADD CONSTRAINT ZZ72_CK_Gap CHECK (NOT ('
                 + CASE @Tb WHEN 'D' THEN N'DepartmentId' WHEN 'S' THEN N'SubjectTypeId' ELSE N'MemberTypeId' END + N' = ' + CAST(@A4 AS NVARCHAR(12))
                 + N' AND ' + CASE @Tb WHEN 'M' THEN N'DisplayOrder' ELSE N'OrderNo' END + N' = ' + CAST(@p4 - 1 AS NVARCHAR(12)) + N'))';
        EXEC sp_executesql @Sql;
        EXEC #ZZ72_Del @Tb, @A2, @Adm, @Out OUTPUT, 1;
        EXEC #ZZ72_Snap @Tb, @S2 OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A2, @p2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Forced error while the gap is closed: the error is raised again, the delete is undone, nothing written, the transaction still open',
               'Error 50000; unchanged; row still at ' + CAST(@n0 + 2 AS VARCHAR(12)) + '; open',
               @Out + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; CHANGED' END + '; row still at ' + ISNULL(CAST(@p2 AS VARCHAR(12)), 'none')
                    + CASE WHEN XACT_STATE() = 1 THEN '; open' ELSE '; NOT open' END;
        SET @Sql = N'ALTER TABLE dbo.' + CASE @Tb WHEN 'D' THEN N'Department' WHEN 'S' THEN N'Subject_Type' ELSE N'Member_Type' END + N' DROP CONSTRAINT ZZ72_CK_Gap';
        EXEC sp_executesql @Sql;

        -- Delete: the gap is closed
        EXEC #ZZ72_Del @Tb, @A2, @Adm, @Out OUTPUT;
        EXEC #ZZ72_Pos @Tb, @A1, @p OUTPUT; EXEC #ZZ72_Pos @Tb, @A2, @p2 OUTPUT; EXEC #ZZ72_Pos @Tb, @A3, @p3 OUTPUT; EXEC #ZZ72_Pos @Tb, @A4, @p4 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Delete by an Admin: the rows below move up one place (places of one, two, three, four)',
               'Result 1, Reason 0 / ' + CAST(@n0 + 1 AS VARCHAR(12)) + ' gone ' + CAST(@n0 + 2 AS VARCHAR(12)) + ' ' + CAST(@n0 + 3 AS VARCHAR(12)),
               @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'gone') + ' ' + ISNULL(CAST(@p2 AS VARCHAR(12)), 'gone') + ' '
                    + ISNULL(CAST(@p3 AS VARCHAR(12)), 'gone') + ' ' + ISNULL(CAST(@p4 AS VARCHAR(12)), 'gone');
        EXEC #ZZ72_Seq @Tb, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'After the delete: 1..n, no gap, no duplicate', '1..n', @Out;

        -- The page still shows the deleted row
        EXEC #ZZ72_Snap @Tb, @S1 OUTPUT;
        EXEC #ZZ72_Move @Tb, @A3, @A2, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move Up with the deleted row as neighbour (a list that was not reloaded) refused (Reason 45)', 'Result 0, Reason 45', @Out;
        EXEC #ZZ72_Move @Tb, @A2, @A1, 'U', @Adm, @Out OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Move of the deleted row refused (Reason 46)', 'Result 0, Reason 46', @Out;
        EXEC #ZZ72_Snap @Tb, @S2 OUTPUT;
        INSERT INTO @T SELECT @Lb + 'After these two refusals: the table is unchanged', 'unchanged', CASE WHEN @S1 = @S2 THEN 'unchanged' ELSE 'CHANGED' END;

        -- Delete the last row, then add again: last + 1
        EXEC #ZZ72_Del @Tb, @A4, @Adm, @Out OUTPUT;
        SET @Nm = 'ZZ72 ' + @Tb + ' five'; SET @Cd = 'ZZ72' + @Tb + '5';
        EXEC #ZZ72_Add @Tb, @Cd, @Nm, 1, @Adm, 2, @Out2 OUTPUT, @X OUTPUT;
        EXEC #ZZ72_Pos @Tb, @X, @p OUTPUT;
        EXEC #ZZ72_Seq @Tb, @Txt OUTPUT;
        INSERT INTO @T SELECT @Lb + 'Delete of the last row, then an add: the new row takes the freed last place; 1..n',
               'Result 1, Reason 0 / Result 1, Reason 0 / ' + CAST(@n0 + 3 AS VARCHAR(12)) + ' / 1..n',
               @Out + ' / ' + @Out2 + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none') + ' / ' + @Txt;

        SET @i = @i + 1;
    END

    ---------------------------------------------------------------------------
    -- 4. Department paging (owner C5): the grid shows 10 rows a page. The first row of page 2 moves up past the
    --    last row of page 1, and back: the neighbour is the row next to it in the whole order.
    ---------------------------------------------------------------------------
    SET @k = 1;
    WHILE ((SELECT COUNT(*) FROM Department) < 12 AND @k <= 12)
    BEGIN
        SET @Nm = 'ZZ72 D pad ' + CAST(@k AS VARCHAR(4)); SET @Cd = 'ZZ72P' + CAST(@k AS VARCHAR(4));
        EXEC #ZZ72_Add 'D', @Cd, @Nm, 1, @Adm, NULL, @Out OUTPUT, @X OUTPUT;
        SET @k = @k + 1;
    END
    SET @P10 = (SELECT DepartmentId FROM Department WHERE OrderNo = 10);
    SET @P11 = (SELECT DepartmentId FROM Department WHERE OrderNo = 11);
    EXEC #ZZ72_Move 'D', @P11, @P10, 'U', @Adm, @Out OUTPUT;
    EXEC #ZZ72_Pos 'D', @P10, @p OUTPUT; EXEC #ZZ72_Pos 'D', @P11, @p2 OUTPUT;
    INSERT INTO @T SELECT 'Department paging: Up on the 11th row (first row of page 2) with the 10th row as neighbour: they swap (places of the two)',
           'Result 1, Reason 0 / 11 10', @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none') + ' ' + ISNULL(CAST(@p2 AS VARCHAR(12)), 'none');
    EXEC #ZZ72_Move 'D', @P11, @P10, 'D', @Adm, @Out OUTPUT;
    EXEC #ZZ72_Pos 'D', @P10, @p OUTPUT; EXEC #ZZ72_Pos 'D', @P11, @p2 OUTPUT;
    INSERT INTO @T SELECT 'Department paging: Down on the 10th row (last row of page 1) with the 11th row as neighbour: they swap back',
           'Result 1, Reason 0 / 10 11', @Out + ' / ' + ISNULL(CAST(@p AS VARCHAR(12)), 'none') + ' ' + ISNULL(CAST(@p2 AS VARCHAR(12)), 'none');
    EXEC #ZZ72_Seq 'D', @Out OUTPUT;
    INSERT INTO @T SELECT 'Department paging: 1..n afterwards', '1..n', @Out;

    ---------------------------------------------------------------------------
    -- 5. Member Type code (owner D2, C3)
    ---------------------------------------------------------------------------
    -- The types of this test so far got generated codes; they and any real MT + 3 digits code are renamed here
    -- (inside the transaction), so the cases start from "no such code"
    UPDATE Member_Type SET MemberTypeCode = 'ZZ72R' + CAST(MemberTypeId AS VARCHAR(12))
    WHERE UPPER(LTRIM(RTRIM(MemberTypeCode))) COLLATE Latin1_General_BIN LIKE 'MT[0-9][0-9][0-9]';

    DELETE FROM @N1; INSERT INTO @N1 EXEC spr_GetNextMemberTypeCode;
    INSERT INTO @T SELECT 'Member Type code: no code of the form MT + 3 digits: the preview is MT001', 'MT001 / 1 row',
           ISNULL((SELECT TOP 1 NextMemberTypeCode FROM @N1), 'none') + ' / ' + CAST((SELECT COUNT(*) FROM @N1) AS VARCHAR(4)) + ' row';

    EXEC #ZZ72_Add 'M', 'ZZ72POSTED', 'ZZ72 M code one', 1, @Adm, NULL, @Out OUTPUT, @M1 OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Add with the code ZZ72POSTED posted: the posted code is ignored, MT001 is saved',
           'Result 1, Reason 0 / MT001 / 0', @Out + ' / ' + ISNULL((SELECT MemberTypeCode FROM Member_Type WHERE MemberTypeId = @M1), 'none')
         + ' / ' + CAST((SELECT COUNT(*) FROM Member_Type WHERE MemberTypeCode = 'ZZ72POSTED') AS VARCHAR(4));
    EXEC #ZZ72_Add 'M', '', 'ZZ72 M code two', 1, @Adm, NULL, @Out OUTPUT, @M2 OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Add with an empty code posted: MT002 is saved',
           'Result 1, Reason 0 / MT002', @Out + ' / ' + ISNULL((SELECT MemberTypeCode FROM Member_Type WHERE MemberTypeId = @M2), 'none');
    EXEC #ZZ72_Add 'M', 'MT001', 'ZZ72 M code three', 1, @Adm, NULL, @Out OUTPUT, @M3 OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Add with the used code MT001 posted: not a duplicate, MT003 is saved',
           'Result 1, Reason 0 / MT003', @Out + ' / ' + ISNULL((SELECT MemberTypeCode FROM Member_Type WHERE MemberTypeId = @M3), 'none');

    -- Codes that are not read: 4 digits, letters after MT, MT inside another code. A code in small letters is read.
    INSERT INTO Member_Type (MemberTypeCode, MemberTypeName, StatusId, IsDelete, MemberScope, DisplayOrder, IsReserved, CreatedOn, CreatedBy)
    SELECT v.Cd, v.Nm, 1, 0, 'C', (SELECT MAX(DisplayOrder) FROM Member_Type) + v.No, 0, @Now, @Adm
    FROM (VALUES (1, 'MT4000', 'ZZ72 M four digits'), (2, 'MTABC', 'ZZ72 M letters'), (3, 'ZZMT777', 'ZZ72 M inside'), (4, 'MT 88', 'ZZ72 M space')) v(No, Cd, Nm);
    DELETE FROM @N1; INSERT INTO @N1 EXEC spr_GetNextMemberTypeCode;
    INSERT INTO @T SELECT 'Member Type code: the codes MT4000, MTABC, ZZMT777 and "MT 88" are not read: the preview is MT004', 'MT004',
           ISNULL((SELECT TOP 1 NextMemberTypeCode FROM @N1), 'none');
    INSERT INTO Member_Type (MemberTypeCode, MemberTypeName, StatusId, IsDelete, MemberScope, DisplayOrder, IsReserved, CreatedOn, CreatedBy)
    VALUES ('mt500', 'ZZ72 M small letters', 0, 0, 'M', (SELECT MAX(DisplayOrder) FROM Member_Type) + 1, 0, @Now, @Adm);
    DELETE FROM @N1; INSERT INTO @N1 EXEC spr_GetNextMemberTypeCode;
    EXEC #ZZ72_Add 'M', NULL, 'ZZ72 M code four', 1, @Adm, NULL, @Out OUTPUT, @X OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: the code mt500 (small letters, an inactive meeting type) is read: preview and saved code MT501',
           'MT501 / Result 1, Reason 0 / MT501',
           ISNULL((SELECT TOP 1 NextMemberTypeCode FROM @N1), 'none') + ' / ' + @Out + ' / ' + ISNULL((SELECT MemberTypeCode FROM Member_Type WHERE MemberTypeId = @X), 'none');

    -- The duplicate name check stays; nothing written
    EXEC #ZZ72_Snap 'M', @S1 OUTPUT;
    EXEC #ZZ72_Add 'M', NULL, '  zz72 m CODE one ', 1, @Adm, NULL, @Out OUTPUT, @X OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Add with a name already used (other case, spaces) refused', 'Result 0, Reason 3, DuplicateName', @Out;

    -- An Edit still checks the code
    EXEC #ZZ72_Upd 'M', @M2, 'MT001', 'ZZ72 M code two', @Adm, NULL, @Out OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Edit to the code of another type refused', 'Result 0, Reason 3, DuplicateCode', @Out;
    EXEC #ZZ72_Upd 'M', @M2, '', 'ZZ72 M code two', @Adm, NULL, @Out OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Edit to an empty code refused', 'Result 0, Reason 3, MemberTypeCode', @Out;
    SET @Txt = 'MT' + CHAR(9) + '2';
    EXEC #ZZ72_Upd 'M', @M2, @Txt, 'ZZ72 M code two', @Adm, NULL, @Out OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Edit to a code with a tab refused', 'Result 0, Reason 3, MemberTypeCode', @Out;
    EXEC #ZZ72_Snap 'M', @S2 OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: after these four refusals the table is unchanged', 'unchanged', CASE WHEN @S1 = @S2 THEN 'unchanged' ELSE 'CHANGED' END;
    EXEC #ZZ72_Pos 'M', @M2, @p OUTPUT;
    EXEC #ZZ72_Upd 'M', @M2, 'mt002', 'ZZ72 M code two', @Adm, 1, @Out OUTPUT;
    EXEC #ZZ72_Pos 'M', @M2, @p2 OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: Edit keeping its own code (other case), order 1 posted: saved, the order is not written',
           'Result 1, Reason 0 / same place', @Out + CASE WHEN @p = @p2 THEN ' / same place' ELSE ' / MOVED' END;

    -- MT999 used: no code is left
    UPDATE Member_Type SET MemberTypeCode = 'MT999' WHERE MemberTypeId = @M3;
    DELETE FROM @N1; INSERT INTO @N1 EXEC spr_GetNextMemberTypeCode;
    EXEC #ZZ72_Snap 'M', @S1 OUTPUT;
    EXEC #ZZ72_Add 'M', 'ZZ72FULL', 'ZZ72 M code full', 1, @Adm, NULL, @Out OUTPUT, @X OUTPUT;
    EXEC #ZZ72_Snap 'M', @S2 OUTPUT;
    INSERT INTO @T SELECT 'Member Type code: MT999 is used: the preview is empty and the Add is refused (Reason 3, CodesUsedUp), nothing written',
           '[] / Result 0, Reason 3, CodesUsedUp; unchanged',
           '[' + ISNULL((SELECT TOP 1 NextMemberTypeCode FROM @N1), 'none') + '] / ' + @Out + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; CHANGED' END;

    -- A reserved type: it can be moved; its id, code, name, scope and status stay
    SET @Res = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE IsReserved = 1 AND DisplayOrder > 1 ORDER BY DisplayOrder);
    IF (@Res IS NULL)
        INSERT INTO @T VALUES ('Member Type: a reserved type below the first row', 'PASS', 'SKIPPED');
    ELSE
    BEGIN
        SELECT @ResSnap = CAST(MemberTypeId AS VARCHAR(12)) + '|' + MemberTypeCode + '|' + MemberTypeName + '|' + MemberScope + '|' + CAST(StatusId AS VARCHAR(4))
                        + '|' + CAST(CAST(IsReserved AS INT) AS VARCHAR(1)), @p = DisplayOrder FROM Member_Type WHERE MemberTypeId = @Res;
        SET @X = (SELECT MemberTypeId FROM Member_Type WHERE DisplayOrder = @p - 1);
        EXEC #ZZ72_Move 'M', @Res, @X, 'U', @Adm, @Out OUTPUT;
        EXEC #ZZ72_Pos 'M', @Res, @p2 OUTPUT;
        INSERT INTO @T SELECT 'Member Type: a reserved type moves up one place; its id, code, name, scope and status stay',
               'Result 1, Reason 0 / up one / ' + @ResSnap,
               @Out + CASE WHEN @p2 = @p - 1 THEN ' / up one / ' ELSE ' / NOT up one / ' END
             + ISNULL((SELECT CAST(MemberTypeId AS VARCHAR(12)) + '|' + MemberTypeCode + '|' + MemberTypeName + '|' + MemberScope + '|' + CAST(StatusId AS VARCHAR(4))
                              + '|' + CAST(CAST(IsReserved AS INT) AS VARCHAR(1)) FROM Member_Type WHERE MemberTypeId = @Res), 'none');
    END

    -- The master list is in display order, one sequence
    DELETE FROM @L;
    INSERT INTO @L (MemberTypeId, MemberTypeCode, MemberTypeName, StatusId, StatusName, MemberScope, ScopeName, DisplayOrder, IsReserved,
                    CommitteeUseCount, MeetingUseCount, CanEdit, CanDelete)
    EXEC spr_GetMemberType @StatusId = -1;
    INSERT INTO @T SELECT 'Member Type: the master list is in display order (committee and meeting types in one sequence), every type listed',
           '0 out of place, ' + CAST((SELECT COUNT(*) FROM Member_Type) AS VARCHAR(12)) + ' rows',
           CAST((SELECT COUNT(*) FROM @L l JOIN (SELECT MemberTypeId, ROW_NUMBER() OVER (ORDER BY DisplayOrder, MemberTypeId) AS N FROM Member_Type) o
                 ON o.MemberTypeId = l.MemberTypeId WHERE o.N <> l.Seq - (SELECT MIN(Seq) FROM @L) + 1) AS VARCHAR(12)) + ' out of place, '
         + CAST((SELECT COUNT(*) FROM @L) AS VARCHAR(12)) + ' rows';
    EXEC #ZZ72_Seq 'M', @Out OUTPUT;
    INSERT INTO @T SELECT 'Member Type: 1..n after the code cases (the rows the test inserted directly were put at the end)', '1..n', @Out;

    ---------------------------------------------------------------------------
    -- 6. Backup folder (owner D4, D5)
    ---------------------------------------------------------------------------
    IF (ISNULL(@Good, N'') = N'' OR @File IS NULL)
        INSERT INTO @T VALUES ('Backup folder: SQL Server''s default backup folder (InstanceDefaultBackupPath) and a database file', 'PASS', 'SKIPPED');
    ELSE
    BEGIN
        -- Start from "not set" (inside the transaction)
        UPDATE App_Setting SET SettingValue = '' WHERE SettingCode = 'BackupFolder';

        EXEC #ZZ72_Bk @Good, @Adm, 1, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: Check folder on SQL Server''s default backup folder: found, nothing written',
               'Result 1, Reason 0, Checked; setting unchanged; audit 0, log 0', @Out;
        SET @Folder = N'  ' + LOWER(LEFT(@Good, 1)) + REPLACE(SUBSTRING(@Good, 2, 400), N'\', N'/') + N'  ';
        EXEC #ZZ72_Bk @Folder, @Adm, 1, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: Check folder on the same folder typed with spaces around, a small drive letter and /: found',
               'Result 1, Reason 0, Checked; setting unchanged; audit 0, log 0', @Out;

        -- The internal lookup refuses a direct call (nothing is looked up)
        DECLARE @lR INT, @lN INT, @lD NVARCHAR(2000), @lF INT, @lOut VARCHAR(1000);
        BEGIN TRY
            EXEC spr_GetBackupFolderSeen @Folder = @Good, @ActingUserId = @Adm, @IsFolder = @lF OUTPUT;
            SET @lOut = 'no error, answer ' + ISNULL(CAST(@lF AS VARCHAR(4)), 'null');
        END TRY
        BEGIN CATCH
            SET @lOut = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ', answer ' + ISNULL(CAST(@lF AS VARCHAR(4)), 'null');
        END CATCH
        INSERT INTO @T SELECT 'Backup folder: spr_GetBackupFolderSeen called directly (not from spr_SetBackupFolder): refused, nothing looked up', 'Error 50000, answer null', @lOut;

        -- Wrapped calls (nest level 2) as the site's login with paths that are not a drive path: refused too, nothing
        -- looked up (security review: an allow-list, not a deny-list)
        IF (SUSER_ID('bmms_app') IS NULL OR DATABASE_PRINCIPAL_ID('bmms_app') IS NULL)
            INSERT INTO @T VALUES ('Backup folder: spr_GetBackupFolderSeen wrapped, as the login bmms_app, paths that are not a drive path (no such login or user here)', 'PASS', 'SKIPPED');
        ELSE
        BEGIN
            DECLARE @Wrapped TABLE (Seq INT IDENTITY(1,1), Label VARCHAR(40), Folder NVARCHAR(400));
            INSERT INTO @Wrapped (Label, Folder) VALUES
                ('\\host', N'\\localhost\c$'), ('//host', N'//localhost/c$'), ('\??\UNC', N'\??\UNC\localhost\c$'),
                ('/??/UNC', N'/??/UNC/localhost/c$'), ('tab + \\host', NCHAR(9) + N'\\localhost\c$'), ('C:\x:y', N'C:\x:y');
            DECLARE @wI INT, @wN INT, @wF NVARCHAR(400), @wAll VARCHAR(1000);
            SELECT @wI = 1, @wN = COUNT(*), @wAll = '' FROM @Wrapped;
            WHILE (@wI <= @wN)
            BEGIN
                SELECT @wF = Folder FROM @Wrapped WHERE Seq = @wI;
                SET @lF = NULL;
                BEGIN TRY
                    EXECUTE AS LOGIN = 'bmms_app';
                    EXEC sp_executesql N'EXEC dbo.spr_GetBackupFolderSeen @Folder = @f, @ActingUserId = @a, @IsFolder = @x OUTPUT;',
                         N'@f NVARCHAR(400), @a INT, @x INT OUTPUT', @f = @wF, @a = @Adm, @x = @lF OUTPUT;
                    REVERT;
                    SET @lOut = 'looked up, answer ' + ISNULL(CAST(@lF AS VARCHAR(4)), 'null');
                END TRY
                BEGIN CATCH
                    IF (SUSER_SNAME() = 'bmms_app') REVERT;
                    SET @lOut = CASE WHEN ERROR_MESSAGE() LIKE '%only a folder on a drive is looked up%' AND @lF IS NULL THEN 'refused'
                                     ELSE 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ' ' + LEFT(ERROR_MESSAGE(), 100) END;
                END CATCH
                SET @wAll = @wAll + CASE WHEN @wI > 1 THEN ' | ' ELSE '' END + (SELECT Label FROM @Wrapped WHERE Seq = @wI) + ' ' + @lOut;
                SET @wI = @wI + 1;
            END
            INSERT INTO @T SELECT 'Backup folder: spr_GetBackupFolderSeen wrapped in sp_executesql (nest level 2) as the login bmms_app: every path that is not a drive path refused, nothing looked up',
                   '\\host refused | //host refused | \??\UNC refused | /??/UNC refused | tab + \\host refused | C:\x:y refused', @wAll;
        END

        -- As the site's login (owner's test D). EXECUTE AS LOGIN = 'bmms_app' takes the login's own server token (not a
        -- sysadmin). This script cannot open a connection of its own; the proof with a real connection as bmms_app
        -- is in the README of step SX8 (on that server EXECUTE AS LOGIN did not show the wrong answer xp_fileexist
        -- gave to the real connection, which is why the procedure no longer calls it). Check folder found and not
        -- found, then Save, all as bmms_app; the setting is set back to empty afterwards.
        IF (SUSER_ID('bmms_app') IS NULL OR DATABASE_PRINCIPAL_ID('bmms_app') IS NULL)
            INSERT INTO @T VALUES ('Backup folder: Check folder and Save as the site''s login bmms_app (no such login or user here)', 'PASS', 'SKIPPED');
        ELSE
        BEGIN
            BEGIN TRY
                EXECUTE AS LOGIN = 'bmms_app';
                SET @lOut = SUSER_SNAME() + ', sysadmin ' + CAST(ISNULL(IS_SRVROLEMEMBER('sysadmin'), 0) AS VARCHAR(2));
                EXEC spr_SetBackupFolder @Folder = @Good, @ActingUserId = @Adm, @CheckOnly = 1, @ReturnRow = 0,
                     @Result = @lR OUTPUT, @Reason = @lN OUTPUT, @ReasonDetail = @lD OUTPUT;
                SET @lOut = @lOut + ' | Result ' + CAST(@lR AS VARCHAR(4)) + ', Reason ' + CAST(@lN AS VARCHAR(4)) + ', ' + CAST(@lD AS VARCHAR(100));
                EXEC spr_SetBackupFolder @Folder = N'C:\ZZ72-no-such-folder-5f3c1b', @ActingUserId = @Adm, @CheckOnly = 1, @ReturnRow = 0,
                     @Result = @lR OUTPUT, @Reason = @lN OUTPUT, @ReasonDetail = @lD OUTPUT;
                SET @lOut = @lOut + ' | Result ' + CAST(@lR AS VARCHAR(4)) + ', Reason ' + CAST(@lN AS VARCHAR(4)) + ', ' + CAST(@lD AS VARCHAR(100));
                EXEC spr_SetBackupFolder @Folder = @Good, @ActingUserId = @Adm, @CheckOnly = 0, @ReturnRow = 0,
                     @Result = @lR OUTPUT, @Reason = @lN OUTPUT, @ReasonDetail = @lD OUTPUT;
                REVERT;
                SET @lOut = @lOut + ' | Result ' + CAST(@lR AS VARCHAR(4)) + ', Reason ' + CAST(@lN AS VARCHAR(4))
                          + '; setting ' + CASE WHEN (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder') = CAST(@Good AS VARCHAR(250)) THEN 'the folder' ELSE 'other' END;
            END TRY
            BEGIN CATCH
                SET @lOut = ISNULL(@lOut, '') + ' | Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
                IF (SUSER_SNAME() = 'bmms_app') REVERT;
            END CATCH
            INSERT INTO @T SELECT 'Backup folder: as the site''s login bmms_app (EXECUTE AS LOGIN, not a sysadmin): Check folder finds SQL Server''s default backup folder, does not find a missing one; Save saves',
                   'bmms_app, sysadmin 0 | Result 1, Reason 0, Checked | Result 0, Reason 3, NotFound | Result 1, Reason 0; setting the folder', @lOut;
            UPDATE App_Setting SET SettingValue = '' WHERE SettingCode = 'BackupFolder';
        END

        -- Refusals: Check folder and Save, nothing written
        DECLARE @BadF TABLE (No INT IDENTITY(1,1), Label VARCHAR(120), Folder NVARCHAR(400), Detail VARCHAR(20));
        INSERT INTO @BadF (Label, Folder, Detail) VALUES
        ('a folder name only (Backup)', N'Backup', 'NotFullPath'),
        ('a path from the current folder (..\Backup)', N'..\Backup', 'NotFullPath'),
        ('a drive with no \ (C:Backup)', N'C:Backup', 'NotFullPath'),
        ('a path from the root of the current drive (\Backup)', N'\Backup', 'NotFullPath'),
        ('two \ only (read as a network folder; the page takes drive folders only)', N'\\', 'Network'),
        ('a device path (\\.\C:\Backup)', N'\\.\C:\Backup', 'Network'),
        ('a network folder from the page (\\server\share\BMMS); SQL Server does not look for it', N'\\server\share\BMMS', 'Network'),
        ('a network folder typed with / from the page (//server/share/BMMS)', N'//server/share/BMMS', 'Network'),
        ('a device path (\\?\C:\Backup)', N'\\?\C:\Backup', 'Characters'),
        ('a part that is .. (C:\Backup\..\Windows)', N'C:\Backup\..\Windows', 'NotFullPath'),
        ('a part that is . (C:\Backup\.\x)', N'C:\Backup\.\x', 'NotFullPath'),
        ('a part that is .. typed with / (C:/Backup/../Windows)', N'C:/Backup/../Windows', 'NotFullPath'),
        ('a second colon (C:\Backup:stream)', N'C:\Backup:stream', 'NotFullPath'),
        ('a web address (http://example.invalid/x)', N'http://example.invalid/x', 'NotFullPath'),
        ('the character | (C:\Back|up)', N'C:\Back|up', 'Characters'),
        ('the character * (C:\Backup\*)', N'C:\Backup\*', 'Characters'),
        ('a quote mark (C:\"Backup")', N'C:\"Backup"', 'Characters'),
        ('a tab inside', N'C:\Back' + NCHAR(9) + N'up', 'Characters'),
        ('a line break inside', N'C:\Backup' + NCHAR(13) + NCHAR(10) + N'x', 'Characters'),
        ('a letter outside the database code page (a with macron)', N'C:\Backup' + NCHAR(257), 'Characters'),
        ('201 characters', N'C:\' + REPLICATE(N'a', 198), 'Length'),
        ('a folder that does not exist', N'C:\ZZ72-no-such-folder-5f3c1b', 'NotFound'),
        ('a file, not a folder (a file of this database)', @File, 'NotFound');

        DECLARE @bNo INT = 1, @bMax INT = (SELECT MAX(No) FROM @BadF), @bLabel VARCHAR(120), @bDetail VARCHAR(20);
        WHILE (@bNo <= @bMax)
        BEGIN
            SELECT @bLabel = Label, @Folder = Folder, @bDetail = Detail FROM @BadF WHERE No = @bNo;
            EXEC #ZZ72_Bk @Folder, @Adm, 1, 0, @Out OUTPUT;
            EXEC #ZZ72_Bk @Folder, @Adm, 0, 0, @Out2 OUTPUT;
            INSERT INTO @T SELECT 'Backup folder refused on Check folder and on Save, nothing written: ' + @bLabel,
                   'Result 0, Reason 3, ' + @bDetail + '; setting unchanged; audit 0, log 0 | Result 0, Reason 3, ' + @bDetail + '; setting unchanged; audit 0, log 0',
                   @Out + ' | ' + @Out2;
            SET @bNo = @bNo + 1;
        END

        SET @Folder = N'C:\' + REPLICATE(N'a', 197);
        EXEC #ZZ72_Bk @Folder, @Adm, 1, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: exactly 200 characters passes the length check (the folder does not exist: NotFound)',
               'Result 0, Reason 3, NotFound; setting unchanged; audit 0, log 0', @Out;

        -- Role and acting user, on Check folder and on Save
        EXEC #ZZ72_Bk @Good, @Ctl, 1, 0, @Out OUTPUT; EXEC #ZZ72_Bk @Good, @Ctl, 0, 0, @Out2 OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: a Controller is refused on Check folder and on Save (Reason 4)',
               'Result 0, Reason 4; setting unchanged; audit 0, log 0 | Result 0, Reason 4; setting unchanged; audit 0, log 0', @Out + ' | ' + @Out2;
        EXEC #ZZ72_Bk @Good, @AdmOff, 1, 0, @Out OUTPUT; EXEC #ZZ72_Bk @Good, @AdmOff, 0, 0, @Out2 OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: an inactive Admin is refused on Check folder and on Save (Reason 8)',
               'Result 0, Reason 8; setting unchanged; audit 0, log 0 | Result 0, Reason 8; setting unchanged; audit 0, log 0', @Out + ' | ' + @Out2;
        EXEC #ZZ72_Bk @Good, NULL, 0, 0, @Out OUTPUT; EXEC #ZZ72_Bk @Good, @Unknown, 0, 1, @Out2 OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: no acting user, and an unknown acting user from the script, refused (Reason 8)',
               'Result 0, Reason 8; setting unchanged; audit 0, log 0 | Result 0, Reason 8; setting unchanged; audit 0, log 0', @Out + ' | ' + @Out2;
        EXEC #ZZ72_Bk N'', @Ctl, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: clearing by a Controller refused (Reason 4)', 'Result 0, Reason 4; setting unchanged; audit 0, log 0', @Out;

        -- A forced error while the log row is written: nothing is saved
        ALTER TABLE dbo.Governance_Change_Log WITH NOCHECK ADD CONSTRAINT ZZ72_CK_Log CHECK (ISNULL(SettingCode, '') <> 'BackupFolder');
        EXEC #ZZ72_Bk @Good, @Adm, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: forced error while the governance row is written (a check constraint of the test): the error is raised again, nothing saved, the transaction still open',
               'Error 50000; setting unchanged; audit 0, log 0; open', @Out + CASE WHEN XACT_STATE() = 1 THEN '; open' ELSE '; NOT open' END;
        ALTER TABLE dbo.Governance_Change_Log DROP CONSTRAINT ZZ72_CK_Log;

        -- Save
        SET @Folder = N'  ' + @Good + N'  ';
        EXEC #ZZ72_Bk @Folder, @Adm, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: Save by an Admin (spaces around): saved, one audit row, one governance row',
               'Result 1, Reason 0; setting changed; audit 1, log 1', @Out;
        INSERT INTO @T SELECT 'Backup folder: the setting holds the folder, trimmed', CAST(@Good AS VARCHAR(250)),
               (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder');
        INSERT INTO @T SELECT 'Backup folder: the audit row (table, key, field, old value empty, new value, by the Admin)',
               'UP|App_Setting|SettingCode|BackupFolder|SettingValue|[]|' + CAST(@Good AS VARCHAR(250)) + '|1',
               ISNULL((SELECT TOP 1 Audit_Type + '|' + Audit_Table + '|' + Key_Field + '|' + Key_Value + '|' + Field_Name + '|[' + CAST(Old_Value AS VARCHAR(250)) + ']|'
                              + CAST(New_Value AS VARCHAR(250)) + '|' + CASE WHEN Update_By = @Adm THEN '1' ELSE '0' END
                       FROM Audit_Trail_Master ORDER BY Audit_Trail_Maser_Id DESC), 'none');
        INSERT INTO @T SELECT 'Backup folder: the governance row (ST, BackupFolder, old value empty, new value, source page, by the Admin)',
               'ST|BackupFolder|[]|' + CAST(@Good AS VARCHAR(250)) + '|spr_SetBackupFolder/page|1',
               ISNULL((SELECT TOP 1 ChangeType + '|' + SettingCode + '|[' + CAST(ISNULL(OldValue, N'null') AS VARCHAR(250)) + ']|' + CAST(NewValue AS VARCHAR(250)) + '|' + Source
                              + '|' + CASE WHEN ChangedBy = @Adm THEN '1' ELSE '0' END
                       FROM Governance_Change_Log ORDER BY GovChangeId DESC), 'none');

        EXEC #ZZ72_Bk @Good, @Adm2, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: the same folder saved again: saved, no audit row, no governance row',
               'Result 1, Reason 0; setting unchanged; audit 0, log 0', @Out;

        -- A refused save keeps the folder that is set
        EXEC #ZZ72_Bk N'C:\ZZ72-no-such-folder-5f3c1b', @Adm, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: a refused Save keeps the folder that is set',
               'Result 0, Reason 3, NotFound; setting unchanged; audit 0, log 0 / ' + CAST(@Good AS VARCHAR(250)),
               @Out + ' / ' + (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder');

        -- Clear, from the script, by the system account
        EXEC #ZZ72_Bk N'   ', @Sys, 0, 1, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: cleared from the script by the system account: one audit row, one governance row',
               'Result 1, Reason 0; setting changed; audit 1, log 1 / []',
               @Out + ' / [' + (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder') + ']';
        INSERT INTO @T SELECT 'Backup folder: the governance row of the clearing (old value the folder, new value empty, source script with the login of this window, by the system account)',
               'ST|BackupFolder|' + CAST(@Good AS VARCHAR(250)) + '|[]|' + LEFT('spr_SetBackupFolder/script:' + CAST(ORIGINAL_LOGIN() AS VARCHAR(128)), 64) + '|1',
               ISNULL((SELECT TOP 1 ChangeType + '|' + SettingCode + '|' + CAST(OldValue AS VARCHAR(250)) + '|[' + CAST(ISNULL(NewValue, N'null') AS VARCHAR(250)) + ']|' + Source
                              + '|' + CASE WHEN ChangedBy = @Sys THEN '1' ELSE '0' END
                       FROM Governance_Change_Log ORDER BY GovChangeId DESC), 'none');
        EXEC #ZZ72_Bk NULL, @Adm, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: clearing a folder that is not set: saved, no row', 'Result 1, Reason 0; setting unchanged; audit 0, log 0', @Out;

        -- A network folder (owner, C9): refused from the page, saved from the script run by a sysadmin. The folder
        -- is SQL Server's default backup folder through the administrative share of the server itself
        -- (\\localhost\C$\...), so no other host is named. The setting is empty here.
        DECLARE @Unc NVARCHAR(400) = N'\\localhost\' + LEFT(@Good, 1) + N'$' + SUBSTRING(@Good, 3, 400);
        DECLARE @UncSeen TABLE (FileExists INT, IsFolder INT, ParentExists INT);
        DECLARE @uR INT, @uN INT, @uD NVARCHAR(2000);

        EXEC #ZZ72_Bk @Unc, @Adm, 1, 0, @Out OUTPUT; EXEC #ZZ72_Bk @Unc, @Adm, 0, 0, @Out2 OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: a network folder from the page (the default backup folder as \\localhost\X$\...) refused on Check folder and on Save, nothing written',
               'Result 0, Reason 3, Network; setting unchanged; audit 0, log 0 | Result 0, Reason 3, Network; setting unchanged; audit 0, log 0', @Out + ' | ' + @Out2;

        -- The flag alone is not trusted: @FromScript = 1 sent as the site's login (EXECUTE AS LOGIN: the login's own
        -- server token, so IS_SRVROLEMEMBER reads the roles of bmms_app itself)
        IF (SUSER_ID('bmms_app') IS NULL OR DATABASE_PRINCIPAL_ID('bmms_app') IS NULL)
            INSERT INTO @T VALUES ('Backup folder: a network folder with the script flag sent by the site''s login bmms_app (no such login or user here)', 'PASS', 'SKIPPED');
        ELSE
        BEGIN
            BEGIN TRY
                EXECUTE AS LOGIN = 'bmms_app';
                EXEC spr_SetBackupFolder @Folder = @Unc, @ActingUserId = @Sys, @CheckOnly = 0, @FromScript = 1, @ReturnRow = 0,
                     @Result = @uR OUTPUT, @Reason = @uN OUTPUT, @ReasonDetail = @uD OUTPUT;
                REVERT;
                SET @Out = 'Result ' + ISNULL(CAST(@uR AS VARCHAR(4)), 'null') + ', Reason ' + ISNULL(CAST(@uN AS VARCHAR(4)), 'null') + ', ' + CAST(ISNULL(@uD, N'') AS VARCHAR(200));
            END TRY
            BEGIN CATCH
                SET @Out = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
                IF (SUSER_SNAME() = 'bmms_app') REVERT;
            END CATCH
            INSERT INTO @T SELECT 'Backup folder: a network folder with the script flag (@FromScript = 1) sent as the site''s login bmms_app (EXECUTE AS LOGIN, not a sysadmin): refused, the setting still empty',
                   'Result 0, Reason 3, Network / []',
                   @Out + ' / [' + ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder'), '<none>') + ']';
        END

        BEGIN TRY
            INSERT INTO @UncSeen (FileExists, IsFolder, ParentExists)
            SELECT f.file_exists, f.file_is_a_directory, f.parent_directory_exists FROM sys.dm_os_file_exists(@Unc) f;
        END TRY
        BEGIN CATCH
            DELETE FROM @UncSeen;
        END CATCH

        IF (ISNULL(IS_SRVROLEMEMBER('sysadmin'), 0) <> 1 OR @Good NOT LIKE N'[A-Za-z]:\%' OR LEN(@Unc) > 200
            OR NOT EXISTS (SELECT 1 FROM @UncSeen WHERE IsFolder = 1))
            INSERT INTO @T VALUES ('Backup folder: a network folder from the script (this window is not a sysadmin, or SQL Server does not see \\localhost\X$\... here)', 'PASS', 'SKIPPED');
        ELSE
        BEGIN
            EXEC #ZZ72_Bk @Unc, @Sys, 0, 1, @Out OUTPUT;
            INSERT INTO @T SELECT 'Backup folder: a network folder from the script, run by a sysadmin: saved, one audit row, one governance row (source script with the login of this window)',
                   'Result 1, Reason 0; setting changed; audit 1, log 1 / ' + CAST(@Unc AS VARCHAR(250)) + ' / ' + LEFT('spr_SetBackupFolder/script:' + CAST(ORIGINAL_LOGIN() AS VARCHAR(128)), 64),
                   @Out + ' / ' + (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder')
                        + ' / ' + ISNULL((SELECT TOP 1 Source FROM Governance_Change_Log ORDER BY GovChangeId DESC), 'none');

            EXEC #ZZ72_Bk @Unc, @Adm, 1, 0, @Out OUTPUT; EXEC #ZZ72_Bk @Unc, @Adm, 0, 0, @Out2 OUTPUT;
            INSERT INTO @T SELECT 'Backup folder: the page sends the network folder that is set (Check folder and Save): refused, the setting keeps it',
                   'Result 0, Reason 3, Network; setting unchanged; audit 0, log 0 | Result 0, Reason 3, Network; setting unchanged; audit 0, log 0 / ' + CAST(@Unc AS VARCHAR(250)),
                   @Out + ' | ' + @Out2 + ' / ' + (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder');

            EXEC #ZZ72_Bk @Good, @Adm, 1, 0, @Out OUTPUT; EXEC #ZZ72_Bk @Good, @Adm, 0, 0, @Out2 OUTPUT;
            INSERT INTO @T SELECT 'Backup folder: with a network folder set, the page still checks and saves a drive folder (old value the network folder)',
                   'Result 1, Reason 0, Checked; setting unchanged; audit 0, log 0 | Result 1, Reason 0; setting changed; audit 1, log 1 / ' + CAST(@Good AS VARCHAR(250))
                   + ' / ' + CAST(@Unc AS VARCHAR(250)) + '|spr_SetBackupFolder/page',
                   @Out + ' | ' + @Out2 + ' / ' + (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder')
                        + ' / ' + ISNULL((SELECT TOP 1 CAST(OldValue AS VARCHAR(250)) + '|' + Source FROM Governance_Change_Log ORDER BY GovChangeId DESC), 'none');

            EXEC #ZZ72_Bk @Unc, @Sys, 0, 1, @Out OUTPUT;
            EXEC #ZZ72_Bk N'', @Adm, 0, 0, @Out2 OUTPUT;
            INSERT INTO @T SELECT 'Backup folder: with a network folder set again from the script, the page still clears the setting',
                   'Result 1, Reason 0; setting changed; audit 1, log 1 | Result 1, Reason 0; setting changed; audit 1, log 1 / []',
                   @Out + ' | ' + @Out2 + ' / [' + (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'BackupFolder') + ']';
        END

        -- Whatever ran above: start the next cases from "not set"
        UPDATE App_Setting SET SettingValue = '' WHERE SettingCode = 'BackupFolder';

        -- The result row of the procedure (the pages read it); with an empty folder no folder is looked up
        DELETE FROM #R;
        INSERT INTO #R EXEC spr_SetBackupFolder @Folder = N'', @ActingUserId = @Adm;
        INSERT INTO @T SELECT 'Backup folder: the procedure returns one row Result, Reason, ReasonDetail', '1 row: Result 1, Reason 0, []',
               CAST((SELECT COUNT(*) FROM #R) AS VARCHAR(4)) + ' row: '
             + ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', [' + CAST(ReasonDetail AS VARCHAR(200)) + ']' FROM #R), 'none');

        -- The setting row is missing (a database where it was deleted by hand): the save adds it
        DELETE FROM App_Setting WHERE SettingCode = 'BackupFolder';
        EXEC #ZZ72_Bk @Good, @Adm, 0, 0, @Out OUTPUT;
        INSERT INTO @T SELECT 'Backup folder: the setting row is missing: the Save adds it, with its audit and governance rows',
               'Result 1, Reason 0; setting changed; audit 1, log 1 / 1',
               @Out + ' / ' + CAST((SELECT COUNT(*) FROM App_Setting WHERE SettingCode = 'BackupFolder' AND SettingValue = CAST(@Good AS VARCHAR(250))) AS VARCHAR(4));
    END

END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error - tests after this point did not run', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ' line ' + CAST(ERROR_LINE() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 300));
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

Report:
INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

-- If an error ended the batch above before its ROLLBACK (one that TRY / CATCH cannot catch), the transaction is
-- still open here: it is rolled back now, so that nothing below runs inside it and the window holds no locks.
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
DECLARE @S VARCHAR(200);
EXEC #ZZ72_Snap 'D', @S OUTPUT; INSERT INTO @After (Name, Value) VALUES ('Department', @S);
EXEC #ZZ72_Snap 'S', @S OUTPUT; INSERT INTO @After (Name, Value) VALUES ('Subject_Type', @S);
EXEC #ZZ72_Snap 'M', @S OUTPUT; INSERT INTO @After (Name, Value) VALUES ('Member_Type', @S);
INSERT INTO @After (Name, Value)
SELECT 'App_Setting', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM App_Setting;
INSERT INTO @After (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
INSERT INTO @After (Name, Value)
SELECT 'Audit_Trail_Master', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master;
INSERT INTO @After (Name, Value)
SELECT 'Governance_Change_Log', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(GovChangeId), 0) AS VARCHAR(12)) FROM Governance_Change_Log;
INSERT INTO @After (Name, Value)
SELECT 'Check constraints named ZZ72', CAST(COUNT(*) AS VARCHAR(12)) FROM sys.check_constraints WHERE name LIKE 'ZZ72%';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: no ZZ72 row is left (departments, subject types, member types, users)', '0',
       CAST((SELECT COUNT(*) FROM Department WHERE DepartmentName LIKE 'ZZ72%') + (SELECT COUNT(*) FROM Subject_Type WHERE SubjectTypeName LIKE 'ZZ72%')
          + (SELECT COUNT(*) FROM Member_Type WHERE MemberTypeName LIKE 'ZZ72%' OR MemberTypeCode LIKE 'ZZ72%')
          + (SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz72%') AS VARCHAR(12));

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
DROP TABLE #R;
DROP PROCEDURE #ZZ72_Seq;
DROP PROCEDURE #ZZ72_Pos;
DROP PROCEDURE #ZZ72_Snap;
DROP PROCEDURE #ZZ72_Add;
DROP PROCEDURE #ZZ72_Upd;
DROP PROCEDURE #ZZ72_Move;
DROP PROCEDURE #ZZ72_Del;
DROP PROCEDURE #ZZ72_Stamp;
DROP PROCEDURE #ZZ72_Bk;
GO

SET NOEXEC OFF;
GO

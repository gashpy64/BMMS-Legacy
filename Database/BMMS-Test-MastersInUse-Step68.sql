/* ============================================================================
   BMMS - Tests for BMMS-Fix-MastersInUse-Step68.sql (step 68, step MD1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-MastersInUse-Step68.sql, on the
   TEST COPY (BMMS_Test), in a NEW query window. It stops if step 68 is not
   installed, and on a database named BMMS.

   Part 1, read only: the marker MastersInUse-Step68 on the 9 procedures;
   the parameters of the 7 replaced procedures unchanged; each result keeps
   its columns before step 68 in the same order and adds the use counts and
   CanDelete at the end; the delete procedures, spr_GetMemberType,
   spr_GetCommitteeMemberByCommitteeId and spr_GetMeetingByCommitteeId not
   changed; no TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows (ZZ68)
   for each rule (a department with a closed mapping row only, a member who
   is only a chairman, a past meeting, a meeting with no date, attendance,
   finalized minutes, rows not in use) and their expected counts and
   CanDelete. Then the sweep: every row of the 9 grids (all departments,
   designations, subject types, decision types, members, committees, the
   committee members and meetings of every committee, the meeting members
   of every meeting, the ZZ68 rows included) is deleted with the real delete
   procedure as the page calls it (the ZZ68 Admin for the four Admin
   masters, the ZZ68 Controller for the five Controller pages), each call in
   its own savepoint that is rolled back at once. CanDelete must be 1
   exactly when the procedure deletes (Result 1), and 0 exactly when it
   refuses for a reference (Department Reason 5 or 25; Reason 21; Meeting
   Reason 20 or 21; Meeting Member Reason 1 or 2).
   Guard: after each call the test checks @@TRANCOUNT = 1 and XACT_STATE() =
   1. If the outer transaction is gone or doomed, the sweep stops at once
   with a FAIL line naming the procedure and the row, and everything is
   rolled back. A server error inside a call is counted (expected 0).
   The two new procedures list the same rows as the procedures they copy.
   Afterwards: the tables as before (count and checksum), no ZZ68 row left,
   every identity counter put back.

   Result: one grid, one row per check. Status should be PASS for every row.

   It has no USE line: select the database in SSMS first (the test copy). It
   stops if the current database name does not start with "BMMS", or is
   BMMS. Written for compatibility level 100. Plain ASCII, LF.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the test copy of the BMMS database and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@CurrentDatabase = 'BMMS')
BEGIN
    RAISERROR('Current database is "%s". This test runs on the test copy only (for example BMMS_Test). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF ((SELECT COUNT(*) FROM (VALUES ('spr_GetDepartment'), ('spr_GetDesignation'), ('spr_GetSubjectType'), ('spr_GetDecisionType'),
                                       ('spr_GetMember'), ('spr_GetCommittee'), ('spr_GetMeetingMemberByMeetingId'),
                                       ('spr_GetCommitteeMemberForUnTag'), ('spr_GetMeetingListForMaster')) o(Name)
          WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersInUse-Step68%') <> 9)
BEGIN
    RAISERROR('Step 68 is not installed in "%s". Run BMMS-Fix-MastersInUse-Step68.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
IF OBJECT_ID('tempdb..#Rows') IS NOT NULL DROP TABLE #Rows;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(1000));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
-- One row per grid row: the grid, the row id, CanDelete from the list, the counts as text
CREATE TABLE #Rows (Grid VARCHAR(30), Id INT, CanDelete INT, Counts VARCHAR(100));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- The tables a delete can touch, as one string (count and checksum per table)
CREATE PROCEDURE #ZZ68_Snap
    @S VARCHAR(1000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = 'Dept ' + CAST((SELECT COUNT(*) FROM Department) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Department) AS VARCHAR(12))
           + '|Desig ' + CAST((SELECT COUNT(*) FROM Designation) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Designation) AS VARCHAR(12))
           + '|Subj ' + CAST((SELECT COUNT(*) FROM Subject_Type) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Subject_Type) AS VARCHAR(12))
           + '|Dec ' + CAST((SELECT COUNT(*) FROM Decision_Type) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Decision_Type) AS VARCHAR(12))
           + '|Mem ' + CAST((SELECT COUNT(*) FROM Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Member) AS VARCHAR(12))
           + '|Com ' + CAST((SELECT COUNT(*) FROM Committee) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Committee) AS VARCHAR(12))
           + '|CM ' + CAST((SELECT COUNT(*) FROM Committee_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Committee_Member) AS VARCHAR(12))
           + '|Mtg ' + CAST((SELECT COUNT(*) FROM Meeting) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting) AS VARCHAR(12))
           + '|MM ' + CAST((SELECT COUNT(*) FROM Meeting_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting_Member) AS VARCHAR(12))
           + '|Att ' + CAST((SELECT COUNT(*) FROM Attendance) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Attendance) AS VARCHAR(12))
           + '|Agd ' + CAST((SELECT COUNT(*) FROM Agenda) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Agenda) AS VARCHAR(12))
           + '|Min ' + CAST((SELECT COUNT(*) FROM Minutes) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Minutes) AS VARCHAR(12))
           + '|Usr ' + CAST((SELECT COUNT(*) FROM Users) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Users) AS VARCHAR(12))
           + '|UD ' + CAST((SELECT COUNT(*) FROM User_Department) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM User_Department) AS VARCHAR(12))
           + '|AM ' + CAST((SELECT COUNT(*) FROM Alert_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_Master) AS VARCHAR(12))
           + '|AU ' + CAST((SELECT COUNT(*) FROM Alert_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_User_Map) AS VARCHAR(12));
END
GO

-- Gives an empty #table the result columns of a procedure (so that INSERT ... EXEC fits it exactly)
CREATE PROCEDURE #ZZ68_Shape
    @Table SYSNAME, @Proc SYSNAME
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Sql NVARCHAR(MAX);
    SET @Sql = N'';
    SELECT @Sql = @Sql + N'ALTER TABLE ' + @Table + N' ADD ' + QUOTENAME(d.name) + N' ' + d.system_type_name + N' NULL; '
    FROM sys.dm_exec_describe_first_result_set_for_object(OBJECT_ID('dbo.' + @Proc), 0) d
    WHERE d.is_hidden = 0
    ORDER BY d.column_ordinal;
    SET @Sql = @Sql + N'ALTER TABLE ' + @Table + N' DROP COLUMN ZZ68Dummy;';
    EXEC sp_executesql @Sql;
END
GO

-- The result columns of a procedure as one comma list
CREATE PROCEDURE #ZZ68_Cols
    @Proc SYSNAME, @Cols VARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Cols = STUFF((SELECT ',' + d.name
                       FROM sys.dm_exec_describe_first_result_set_for_object(OBJECT_ID('dbo.' + @Proc), 0) d
                       WHERE d.is_hidden = 0
                       ORDER BY d.column_ordinal
                       FOR XML PATH('')), 1, 1, '');
END
GO

DECLARE @S0 VARCHAR(1000);
EXEC #ZZ68_Snap @S0 OUTPUT;
INSERT INTO #Before (Name, Value) VALUES ('Masters, members, committees, meetings, attendance, agenda, minutes, users, mappings, alerts', @S0);
GO

-- The list results (the shape of each procedure)
IF OBJECT_ID('tempdb..#LDept') IS NOT NULL DROP TABLE #LDept;
IF OBJECT_ID('tempdb..#LDesig') IS NOT NULL DROP TABLE #LDesig;
IF OBJECT_ID('tempdb..#LSubj') IS NOT NULL DROP TABLE #LSubj;
IF OBJECT_ID('tempdb..#LDec') IS NOT NULL DROP TABLE #LDec;
IF OBJECT_ID('tempdb..#LMem') IS NOT NULL DROP TABLE #LMem;
IF OBJECT_ID('tempdb..#LCom') IS NOT NULL DROP TABLE #LCom;
IF OBJECT_ID('tempdb..#LCM') IS NOT NULL DROP TABLE #LCM;
IF OBJECT_ID('tempdb..#LMtg') IS NOT NULL DROP TABLE #LMtg;
IF OBJECT_ID('tempdb..#LMM') IS NOT NULL DROP TABLE #LMM;
IF OBJECT_ID('tempdb..#OldCM') IS NOT NULL DROP TABLE #OldCM;
IF OBJECT_ID('tempdb..#OldMtg') IS NOT NULL DROP TABLE #OldMtg;
CREATE TABLE #LDept (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LDept', 'spr_GetDepartment';
CREATE TABLE #LDesig (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LDesig', 'spr_GetDesignation';
CREATE TABLE #LSubj (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LSubj', 'spr_GetSubjectType';
CREATE TABLE #LDec (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LDec', 'spr_GetDecisionType';
CREATE TABLE #LMem (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LMem', 'spr_GetMember';
CREATE TABLE #LCom (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LCom', 'spr_GetCommittee';
CREATE TABLE #LCM (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LCM', 'spr_GetCommitteeMemberForUnTag';
CREATE TABLE #LMtg (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LMtg', 'spr_GetMeetingListForMaster';
CREATE TABLE #LMM (ZZ68Dummy INT); EXEC #ZZ68_Shape '#LMM', 'spr_GetMeetingMemberByMeetingId';
CREATE TABLE #OldCM (ZZ68Dummy INT); EXEC #ZZ68_Shape '#OldCM', 'spr_GetCommitteeMemberByCommitteeId';
CREATE TABLE #OldMtg (ZZ68Dummy INT); EXEC #ZZ68_Shape '#OldMtg', 'spr_GetMeetingByCommitteeId';
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
DECLARE @Bad VARCHAR(2000), @Cols VARCHAR(4000), @Exp VARCHAR(4000), @Txt VARCHAR(1000), @Sql NVARCHAR(MAX);
DECLARE @Now DATETIME = GETDATE();
DECLARE @BT DATE = dbo.fn_BusinessToday();
DECLARE @Yesterday DATETIME = DATEADD(DAY, -1, CAST(@BT AS DATETIME));
DECLARE @Tomorrow DATETIME = DATEADD(DAY, 1, CAST(@BT AS DATETIME));
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @CType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'C' AND StatusId = 1 ORDER BY MemberTypeId);
DECLARE @MType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'M' AND StatusId = 1 ORDER BY MemberTypeId);
DECLARE @D INT, @DFree INT, @DHist INT, @AD INT, @CT INT, @DgFree INT, @DgMem INT, @DgFix INT;
DECLARE @MFree INT, @MChair INT, @MCM INT, @MAtt INT, @MMM INT, @MMM2 INT;
DECLARE @C INT, @CFree INT, @CCm INT, @CMFree INT, @CMAtt INT;
DECLARE @MtPast INT, @MtFuture INT, @MtNoDate INT, @MtAtt INT, @MtMM INT, @MtFin INT, @MMFree INT, @MMAtt INT, @MMFin INT;
DECLARE @Grid VARCHAR(30), @Id INT, @Can INT, @Ctx INT, @Actor INT, @Tmpl NVARCHAR(400), @InUse VARCHAR(20);
DECLARE @Err INT, @ErrText VARCHAR(400), @Res INT, @Reason INT, @Lost VARCHAR(400), @Outcome VARCHAR(20);
DECLARE @Mismatch VARCHAR(2000), @Errors INT, @Total INT, @Agree INT, @Unexpected VARCHAR(2000);
DECLARE @Grids TABLE (Ord INT, Grid VARCHAR(30), Tmpl NVARCHAR(400), Actor CHAR(1), InUse VARCHAR(20));
DECLARE @Sweep TABLE (Grid VARCHAR(30), Id INT, CanDelete INT, Outcome VARCHAR(20), Detail VARCHAR(400));

IF (@Sys IS NULL OR @Desig IS NULL OR @rAdm IS NULL OR @rCtl IS NULL OR @CType IS NULL OR @MType IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, the Admin and Controller roles, an active committee and meeting member type', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
-- Parameters: as before step 68 for the 7 replaced; @CommitteeId INT for the 2 new
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_GetDepartment', '@StatusId int'), ('spr_GetDesignation', '@StatusId int'), ('spr_GetSubjectType', ''),
             ('spr_GetDecisionType', '@StatusId int'), ('spr_GetMember', '@StatusId int'), ('spr_GetCommittee', '@StatusId int'),
             ('spr_GetMeetingMemberByMeetingId', '@MeetingId int'), ('spr_GetCommitteeMemberForUnTag', '@CommitteeId int'),
             ('spr_GetMeetingListForMaster', '@CommitteeId int')) o(Name, Params)
WHERE ISNULL(STUFF((SELECT ',' + p.name + ' ' + TYPE_NAME(p.user_type_id) FROM sys.parameters p
                    WHERE p.object_id = OBJECT_ID('dbo.' + o.Name) ORDER BY p.parameter_id FOR XML PATH('')), 1, 1, ''), '') <> o.Params;
INSERT INTO @T SELECT 'Parameters: the 7 replaced procedures as before step 68; the 2 new take @CommitteeId INT', 'none wrong', ISNULL('wrong: ' + @Bad, 'none wrong');

-- Result columns: the columns before step 68, in their order, then the new ones
EXEC #ZZ68_Cols 'spr_GetDepartment', @Cols OUTPUT;
INSERT INTO @T SELECT 'spr_GetDepartment: the columns before step 68, then AgendaUseCount, UserUseCount, MappingUseCount, CanDelete',
       'DepartmentId,DepartmentCode,DepartmentName,OrderNo,StatusId,StatusName,AgendaUseCount,UserUseCount,MappingUseCount,CanDelete', @Cols;
EXEC #ZZ68_Cols 'spr_GetDesignation', @Cols OUTPUT;
INSERT INTO @T SELECT 'spr_GetDesignation: the columns before step 68, then UserUseCount, MemberUseCount, CanDelete',
       'DesignationId,DesignationCode,DesignationName,StatusId,StatusName,UserUseCount,MemberUseCount,CanDelete', @Cols;
EXEC #ZZ68_Cols 'spr_GetSubjectType', @Cols OUTPUT;
INSERT INTO @T SELECT 'spr_GetSubjectType: the columns before step 68, then AgendaUseCount, CanDelete',
       'SubjectTypeId,SubjectTypeCode,SubjectTypeName,OrderNo,StatusId,StatusName,AgendaUseCount,CanDelete', @Cols;
EXEC #ZZ68_Cols 'spr_GetDecisionType', @Cols OUTPUT;
INSERT INTO @T SELECT 'spr_GetDecisionType: the columns before step 68, then MinutesUseCount, CanDelete',
       'DecisionTypeId,DecisionTypeCode,DecisionTypeName,StatusId,StatusName,MinutesUseCount,CanDelete', @Cols;
EXEC #ZZ68_Cols 'spr_GetMember', @Cols OUTPUT;
SET @Exp = STUFF((SELECT ',' + name FROM sys.columns WHERE object_id = OBJECT_ID('dbo.View_Member') ORDER BY column_id FOR XML PATH('')), 1, 1, '')
         + ',CommitteeUseCount,MeetingUseCount,ChairmanUseCount,CanDelete';
INSERT INTO @T SELECT 'spr_GetMember: the View_Member columns, then CommitteeUseCount, MeetingUseCount, ChairmanUseCount, CanDelete', @Exp, @Cols;
EXEC #ZZ68_Cols 'spr_GetCommittee', @Cols OUTPUT;
SET @Exp = STUFF((SELECT ',' + name FROM sys.columns WHERE object_id = OBJECT_ID('dbo.Committee') ORDER BY column_id FOR XML PATH('')), 1, 1, '')
         + ',StatusName,MeetingUseCount,CommitteeMemberUseCount,CanDelete';
INSERT INTO @T SELECT 'spr_GetCommittee: the Committee columns and StatusName, then MeetingUseCount, CommitteeMemberUseCount, CanDelete', @Exp, @Cols;
EXEC #ZZ68_Cols 'spr_GetMeetingMemberByMeetingId', @Cols OUTPUT;
SET @Exp = STUFF((SELECT ',' + name FROM sys.columns WHERE object_id = OBJECT_ID('dbo.View_Meeting_Member') ORDER BY column_id FOR XML PATH('')), 1, 1, '')
         + ',AttendanceUseCount,CanDelete';
INSERT INTO @T SELECT 'spr_GetMeetingMemberByMeetingId: the View_Meeting_Member columns, then AttendanceUseCount, CanDelete', @Exp, @Cols;
EXEC #ZZ68_Cols 'spr_GetCommitteeMemberForUnTag', @Cols OUTPUT;
EXEC #ZZ68_Cols 'spr_GetCommitteeMemberByCommitteeId', @Exp OUTPUT;
SET @Exp = @Exp + ',AttendanceUseCount,CanDelete';
INSERT INTO @T SELECT 'spr_GetCommitteeMemberForUnTag: the columns of spr_GetCommitteeMemberByCommitteeId, then AttendanceUseCount, CanDelete', @Exp, @Cols;
EXEC #ZZ68_Cols 'spr_GetMeetingListForMaster', @Cols OUTPUT;
EXEC #ZZ68_Cols 'spr_GetMeetingByCommitteeId', @Exp OUTPUT;
SET @Exp = @Exp + ',MeetingMemberUseCount,AgendaUseCount,AttendanceUseCount,IsPastMeeting,CanDelete';
INSERT INTO @T SELECT 'spr_GetMeetingListForMaster: the columns of spr_GetMeetingByCommitteeId, then the 3 counts, IsPastMeeting, CanDelete', @Exp, @Cols;

-- Not changed by step 68
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_DeleteDepartmentByDeptId', 'MastersActingUser-Step66'), ('spr_DeleteDesignationByDesignationId', 'MastersActingUser-Step66'),
             ('spr_DeleteSubjectTypeBySubjectTypeId', 'MastersActingUser-Step66'), ('spr_DeleteDecisionTypeByDecisionTypeId', 'MastersActingUser-Step66'),
             ('spr_DeleteMemberByMemberId', 'ControllerMasters-Step67'), ('spr_DeleteCommitteeByCommitteeId', 'ControllerMasters-Step67'),
             ('spr_DeleteCommitteeMemberByCommitteeMemberId', 'ControllerMasters-Step67'), ('spr_DeleteMeetingByMeetingId', 'ControllerMasters-Step67'),
             ('spr_DeleteMeetingMemberByMeetingMemberId', 'ControllerMasters-Step67'), ('spr_DeleteMemberTypeByMemberTypeId', 'RoleAccess-Step40'),
             ('spr_GetMemberType', 'MemberTypes-Step21'), ('spr_GetCommitteeMemberByCommitteeId', 'MeetingLocks-Step16')) o(Name, Phrase)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersInUse-Step68%'
   OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%' + o.Phrase + '%';
IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetMeetingByCommitteeId')), 'MastersInUse-Step68') LIKE '%MastersInUse-Step68%')
    SET @Bad = ISNULL(@Bad + ' ', '') + 'spr_GetMeetingByCommitteeId';
INSERT INTO @T SELECT 'Not changed: the 10 delete procedures (their step 66 / 67 / 40 text), spr_GetMemberType, spr_GetCommitteeMemberByCommitteeId, spr_GetMeetingByCommitteeId',
       'none changed', ISNULL('changed: ' + @Bad, 'none changed');

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_GetDepartment'), ('spr_GetDesignation'), ('spr_GetSubjectType'), ('spr_GetDecisionType'), ('spr_GetMember'),
             ('spr_GetCommittee'), ('spr_GetMeetingMemberByMeetingId'), ('spr_GetCommitteeMemberForUnTag'), ('spr_GetMeetingListForMaster')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%THROW%';
INSERT INTO @T SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT, OFFSET or THROW in the 9 procedures', 'none', ISNULL(@Bad, 'none');

-- The drop-down calls: @StatusId 1 lists the active rows only; -2 gives no row (as before)
DELETE FROM #LDept; INSERT INTO #LDept EXEC spr_GetDepartment @StatusId = 1;
SET @Txt = CAST((SELECT COUNT(*) FROM #LDept) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM #LDept WHERE StatusId <> 1) AS VARCHAR(12));
DELETE FROM #LDept; INSERT INTO #LDept EXEC spr_GetDepartment @StatusId = -2;
SET @Txt = @Txt + ' ' + CAST((SELECT COUNT(*) FROM #LDept) AS VARCHAR(12));
INSERT INTO @T SELECT 'spr_GetDepartment @StatusId 1: the active departments only; @StatusId -2: no row', CAST((SELECT COUNT(*) FROM Department WHERE StatusId = 1) AS VARCHAR(12)) + ' 0 0', @Txt;
DELETE FROM #LCom; INSERT INTO #LCom EXEC spr_GetCommittee @StatusId = 1;
INSERT INTO @T SELECT 'spr_GetCommittee @StatusId 1: the active committees only, as before', CAST((SELECT COUNT(*) FROM Committee WHERE StatusId = 1) AS VARCHAR(12)) + ' 0',
       CAST((SELECT COUNT(*) FROM #LCom) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM #LCom WHERE StatusId <> 1) AS VARCHAR(12));

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names, ZZ68)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ68', 'ZZ step 68 department', 996, 1, @Now, @Sys);
    SET @D = SCOPE_IDENTITY();
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ68F', 'ZZ step 68 free', 997, 1, @Now, @Sys);
    SET @DFree = SCOPE_IDENTITY();
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ68H', 'ZZ step 68 history', 998, 0, @Now, @Sys);
    SET @DHist = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ68 admin', @D, @Desig, NULL, @rAdm, '', 'zz68ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ68 controller', @D, @Desig, NULL, @rCtl, '', 'zz68ct', 'not-a-login', 1, @Now);
    SET @CT = SCOPE_IDENTITY();
    -- A closed mapping row only (history): Reason 25 'History'
    INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, EffectiveTo, CreatedOn, CreatedBy, ClosedOn, ClosedBy)
    VALUES (@CT, @DHist, 0, '20200101', '20200201', @Now, @Sys, @Now, @Sys);

    INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ68F', 'ZZ step 68 free', 1, @Now, @Sys);
    SET @DgFree = SCOPE_IDENTITY();
    INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ68M', 'ZZ step 68 member', 1, @Now, @Sys);
    SET @DgMem = SCOPE_IDENTITY();
    -- The member views join Designation: every ZZ68 member has one (this one, or ZZ68M)
    INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ68X', 'ZZ step 68 members', 1, @Now, @Sys);
    SET @DgFix = SCOPE_IDENTITY();

    INSERT INTO Member (MemberCode, MemberName, StatusId, DesignationId, CreatedOn, CreatedBy) VALUES ('ZZ68A', 'ZZ68 free', 1, @DgFix, @Now, @Sys);
    SET @MFree = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, DesignationId, CreatedOn, CreatedBy) VALUES ('ZZ68B', 'ZZ68 chairman', 1, @DgFix, @Now, @Sys);
    SET @MChair = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, DesignationId, CreatedOn, CreatedBy) VALUES ('ZZ68C', 'ZZ68 committee member', 1, @DgMem, @Now, @Sys);
    SET @MCM = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, DesignationId, CreatedOn, CreatedBy) VALUES ('ZZ68D', 'ZZ68 attendance', 1, @DgFix, @Now, @Sys);
    SET @MAtt = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, DesignationId, CreatedOn, CreatedBy) VALUES ('ZZ68E', 'ZZ68 meeting member', 1, @DgFix, @Now, @Sys);
    SET @MMM = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, DesignationId, CreatedOn, CreatedBy) VALUES ('ZZ68F', 'ZZ68 meeting member 2', 1, @DgFix, @Now, @Sys);
    SET @MMM2 = SCOPE_IDENTITY();

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z68', 'ZZ step 68 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z68F', 'ZZ step 68 free', '2000-01-01', 1, 0);
    SET @CFree = SCOPE_IDENTITY();
    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z68M', 'ZZ step 68 members only', '2000-01-01', 1, 0);
    SET @CCm = SCOPE_IDENTITY();

    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@CCm, @MCM, @CType, '2001-01-01', '', 0, 0, @Now, @Sys);
    SET @CMFree = SCOPE_IDENTITY();
    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@C, @MAtt, @CType, '2001-01-01', '', 0, 0, @Now, @Sys);
    SET @CMAtt = SCOPE_IDENTITY();

    -- Meetings of committee Z68 (no CreatedOn: the workflow order of step 23 does not apply to them)
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('68P', @C, 'ZZ68 test', 'ZZ', @Yesterday, '10:00', @Yesterday, 'Open', 'Open', NULL);
    SET @MtPast = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('68F', @C, 'ZZ68 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open', @MChair);
    SET @MtFuture = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('68N', @C, 'ZZ68 test', 'ZZ', NULL, '10:00', NULL, 'Open', 'Open', NULL);
    SET @MtNoDate = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('68A', @C, 'ZZ68 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open', NULL);
    SET @MtAtt = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('68M', @C, 'ZZ68 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open', NULL);
    SET @MtMM = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('68Z', @C, 'ZZ68 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'F', NULL);
    SET @MtFin = SCOPE_IDENTITY();

    INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId, CreatedOn, CreatedBy) VALUES (@MtMM, @MMM, @MType, 1, @Now, @Sys);
    SET @MMFree = SCOPE_IDENTITY();
    INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId, CreatedOn, CreatedBy) VALUES (@MtAtt, @MAtt, @MType, 1, @Now, @Sys);
    SET @MMAtt = SCOPE_IDENTITY();
    INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId, CreatedOn, CreatedBy) VALUES (@MtFin, @MMM2, @MType, 1, @Now, @Sys);
    SET @MMFin = SCOPE_IDENTITY();
    INSERT INTO Attendance (CommitteeId, MeetingId, MemberOf, MemberId, Attendance, UpdatedOn, UpdatedBy) VALUES (@C, @MtAtt, 'C', @MAtt, 'P', @Now, @Sys);

    ---------------------------------------------------------------------------
    -- 3. The lists (all rows), as the grids call them
    ---------------------------------------------------------------------------
    DELETE FROM #LDept; INSERT INTO #LDept EXEC spr_GetDepartment @StatusId = -1;
    DELETE FROM #LDesig; INSERT INTO #LDesig EXEC spr_GetDesignation @StatusId = -1;
    DELETE FROM #LSubj; INSERT INTO #LSubj EXEC spr_GetSubjectType;
    DELETE FROM #LDec; INSERT INTO #LDec EXEC spr_GetDecisionType @StatusId = -1;
    DELETE FROM #LMem; INSERT INTO #LMem EXEC spr_GetMember @StatusId = -1;
    DELETE FROM #LCom; INSERT INTO #LCom EXEC spr_GetCommittee @StatusId = -1;
    DELETE FROM #LCM; DELETE FROM #LMtg; DELETE FROM #OldCM; DELETE FROM #OldMtg;
    DECLARE ComCursor CURSOR LOCAL FAST_FORWARD FOR SELECT CommitteeId FROM Committee ORDER BY CommitteeId;
    OPEN ComCursor;
    FETCH NEXT FROM ComCursor INTO @Ctx;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        INSERT INTO #LCM EXEC spr_GetCommitteeMemberForUnTag @CommitteeId = @Ctx;
        INSERT INTO #OldCM EXEC spr_GetCommitteeMemberByCommitteeId @CommitteeId = @Ctx, @MeetingId = -1;
        INSERT INTO #LMtg EXEC spr_GetMeetingListForMaster @CommitteeId = @Ctx;
        INSERT INTO #OldMtg EXEC spr_GetMeetingByCommitteeId @CommitteeId = @Ctx;
        FETCH NEXT FROM ComCursor INTO @Ctx;
    END
    CLOSE ComCursor; DEALLOCATE ComCursor;
    DELETE FROM #LMM;
    DECLARE MtgCursor CURSOR LOCAL FAST_FORWARD FOR SELECT MeetingId FROM Meeting ORDER BY MeetingId;
    OPEN MtgCursor;
    FETCH NEXT FROM MtgCursor INTO @Ctx;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        INSERT INTO #LMM EXEC spr_GetMeetingMemberByMeetingId @MeetingId = @Ctx;
        FETCH NEXT FROM MtgCursor INTO @Ctx;
    END
    CLOSE MtgCursor; DEALLOCATE MtgCursor;

    INSERT INTO #Rows SELECT 'Department', DepartmentId, CanDelete, CAST(AgendaUseCount AS VARCHAR(12)) + ' ' + CAST(UserUseCount AS VARCHAR(12)) + ' ' + CAST(MappingUseCount AS VARCHAR(12)) FROM #LDept;
    INSERT INTO #Rows SELECT 'Designation', DesignationId, CanDelete, CAST(UserUseCount AS VARCHAR(12)) + ' ' + CAST(MemberUseCount AS VARCHAR(12)) FROM #LDesig;
    INSERT INTO #Rows SELECT 'Subject Type', SubjectTypeId, CanDelete, CAST(AgendaUseCount AS VARCHAR(12)) FROM #LSubj;
    INSERT INTO #Rows SELECT 'Decision Type', DecisionTypeId, CanDelete, CAST(MinutesUseCount AS VARCHAR(12)) FROM #LDec;
    INSERT INTO #Rows SELECT 'Member', MemberId, CanDelete, CAST(CommitteeUseCount AS VARCHAR(12)) + ' ' + CAST(MeetingUseCount AS VARCHAR(12)) + ' ' + CAST(ChairmanUseCount AS VARCHAR(12)) FROM #LMem;
    INSERT INTO #Rows SELECT 'Committee', CommitteeId, CanDelete, CAST(MeetingUseCount AS VARCHAR(12)) + ' ' + CAST(CommitteeMemberUseCount AS VARCHAR(12)) FROM #LCom;
    INSERT INTO #Rows SELECT 'Committee Member', CommitteeMemberId, CanDelete, CAST(AttendanceUseCount AS VARCHAR(12)) FROM #LCM;
    INSERT INTO #Rows SELECT 'Meeting', MeetingId, CanDelete, CAST(MeetingMemberUseCount AS VARCHAR(12)) + ' ' + CAST(AgendaUseCount AS VARCHAR(12)) + ' ' + CAST(AttendanceUseCount AS VARCHAR(12)) + ' ' + CAST(IsPastMeeting AS VARCHAR(12)) FROM #LMtg;
    INSERT INTO #Rows SELECT 'Meeting Member', MeetingMemberId, CanDelete, CAST(AttendanceUseCount AS VARCHAR(12)) FROM #LMM;

    INSERT INTO @T SELECT 'Every row of the 9 grids is listed once (departments, designations, subject types, decision types, members, committees, committee members, meetings, meeting members)',
           CAST((SELECT COUNT(*) FROM Department) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM Designation) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM Subject_Type) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM Decision_Type) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM Member) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM Committee) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM Committee_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM Meeting) AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(*) FROM Meeting_Member) AS VARCHAR(12)),
           CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Department') AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Designation') AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Subject Type') AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Decision Type') AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Member') AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Committee') AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Committee Member') AS VARCHAR(12)) + ' ' + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Meeting') AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(DISTINCT Id) FROM #Rows WHERE Grid = 'Meeting Member') AS VARCHAR(12));

    -- The two copies list the same rows as the procedures they copy
    INSERT INTO @T SELECT 'spr_GetCommitteeMemberForUnTag lists the same rows as spr_GetCommitteeMemberByCommitteeId @MeetingId -1, for every committee', '0 0',
           CAST((SELECT COUNT(*) FROM (SELECT CommitteeMemberId FROM #LCM EXCEPT SELECT CommitteeMemberId FROM #OldCM) x) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM (SELECT CommitteeMemberId FROM #OldCM EXCEPT SELECT CommitteeMemberId FROM #LCM) x) AS VARCHAR(12));
    INSERT INTO @T SELECT 'spr_GetMeetingListForMaster lists the same rows as spr_GetMeetingByCommitteeId, for every committee', '0 0',
           CAST((SELECT COUNT(*) FROM (SELECT MeetingId FROM #LMtg EXCEPT SELECT MeetingId FROM #OldMtg) x) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM (SELECT MeetingId FROM #OldMtg EXCEPT SELECT MeetingId FROM #LMtg) x) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- 4. The rules, on the ZZ68 rows: counts, then CanDelete
    ---------------------------------------------------------------------------
    INSERT INTO @T SELECT 'Department not in use: agenda 0, users 0, mappings 0; CanDelete 1', '0 0 0 1',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Department' AND Id = @DFree), 'not listed');
    INSERT INTO @T SELECT 'Department with a closed mapping row only (Reason 25, History): mappings 1; CanDelete 0', '0 0 1 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Department' AND Id = @DHist), 'not listed');
    INSERT INTO @T SELECT 'Department of two users (Reason 5): users 2; CanDelete 0', '2 0',
           ISNULL((SELECT CAST(UserUseCount AS VARCHAR(12)) + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #LDept WHERE DepartmentId = @D), 'not listed');
    INSERT INTO @T SELECT 'Designation not in use: users 0, members 0; CanDelete 1', '0 0 1',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Designation' AND Id = @DgFree), 'not listed');
    INSERT INTO @T SELECT 'Designation of a member only: members 1; CanDelete 0', '0 1 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Designation' AND Id = @DgMem), 'not listed');
    INSERT INTO @T SELECT 'Member not in use: committee 0, meeting 0, chairman 0; CanDelete 1', '0 0 0 1',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Member' AND Id = @MFree), 'not listed');
    INSERT INTO @T SELECT 'Member who is only the chairman of a meeting: chairman 1; CanDelete 0', '0 0 1 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Member' AND Id = @MChair), 'not listed');
    INSERT INTO @T SELECT 'Member of a committee only: committee 1; CanDelete 0', '1 0 0 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Member' AND Id = @MCM), 'not listed');
    INSERT INTO @T SELECT 'Committee not in use: meetings 0, committee members 0; CanDelete 1', '0 0 1',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Committee' AND Id = @CFree), 'not listed');
    INSERT INTO @T SELECT 'Committee with a committee member only: committee members 1; CanDelete 0', '0 1 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Committee' AND Id = @CCm), 'not listed');
    INSERT INTO @T SELECT 'Committee member without attendance: 0; CanDelete 1. With attendance for the committee: 1; CanDelete 0', '0 1 | 1 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Committee Member' AND Id = @CMFree), 'not listed') + ' | '
         + ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Committee Member' AND Id = @CMAtt), 'not listed');
    INSERT INTO @T SELECT 'Meeting yesterday, nothing tagged (Reason 20): members 0, agenda 0, attendance 0, past 1; CanDelete 0', '0 0 0 1 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting' AND Id = @MtPast), 'not listed');
    INSERT INTO @T SELECT 'Meeting tomorrow with a chairman and nothing else: past 0; CanDelete 1', '0 0 0 0 1',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting' AND Id = @MtFuture), 'not listed');
    INSERT INTO @T SELECT 'Meeting with no date (open), nothing tagged: past 0; CanDelete 1', '0 0 0 0 1',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting' AND Id = @MtNoDate), 'not listed');
    INSERT INTO @T SELECT 'Meeting tomorrow with a member and attendance (Reason 21): members 1, attendance 1; CanDelete 0', '1 0 1 0 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting' AND Id = @MtAtt), 'not listed');
    INSERT INTO @T SELECT 'Meeting member: no attendance, minutes open: 0, CanDelete 1 | attendance recorded (Reason 2): 1, 0 | minutes finalized (Reason 1): 0, 0', '0 1 | 1 0 | 0 0',
           ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting Member' AND Id = @MMFree), 'not listed') + ' | '
         + ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting Member' AND Id = @MMAtt), 'not listed') + ' | '
         + ISNULL((SELECT Counts + ' ' + CAST(CanDelete AS VARCHAR(4)) FROM #Rows WHERE Grid = 'Meeting Member' AND Id = @MMFin), 'not listed');

    ---------------------------------------------------------------------------
    -- 5. The sweep: every listed row deleted with the real procedure, each call in its own savepoint, rolled back at once
    ---------------------------------------------------------------------------
    INSERT INTO @Grids VALUES
    (1, 'Department', N'EXEC spr_DeleteDepartmentByDeptId @DeptId = {T}, @ActingUserId = {A}', 'A', ',5,25,'),
    (2, 'Designation', N'EXEC spr_DeleteDesignationByDesignationId @DesignationId = {T}, @ActingUserId = {A}', 'A', ',21,'),
    (3, 'Subject Type', N'EXEC spr_DeleteSubjectTypeBySubjectTypeId @SubjectTypeId = {T}, @ActingUserId = {A}', 'A', ',21,'),
    (4, 'Decision Type', N'EXEC spr_DeleteDecisionTypeByDecisionTypeId @DecisionTypeId = {T}, @ActingUserId = {A}', 'A', ',21,'),
    (5, 'Member', N'EXEC spr_DeleteMemberByMemberId @MemberId = {T}, @ActingUserId = {A}', 'C', ',21,'),
    (6, 'Committee', N'EXEC spr_DeleteCommitteeByCommitteeId @CommitteeId = {T}, @ActingUserId = {A}', 'C', ',21,'),
    (7, 'Committee Member', N'EXEC spr_DeleteCommitteeMemberByCommitteeMemberId @CommitteeMemberId = {T}, @ActingUserId = {A}', 'C', ',21,'),
    (8, 'Meeting', N'EXEC spr_DeleteMeetingByMeetingId @MeetingId = {T}, @ActingUserId = {A}', 'C', ',20,21,'),
    (9, 'Meeting Member', N'EXEC spr_DeleteMeetingMemberByMeetingMemberId @MeetingMemberId = {T}, @ActingUserId = {A}', 'C', ',1,2,');

    SET @Lost = NULL;
    DECLARE SweepCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT r.Grid, r.Id, r.CanDelete, g.Tmpl, CASE g.Actor WHEN 'A' THEN @AD ELSE @CT END, g.InUse
        FROM #Rows r JOIN @Grids g ON g.Grid = r.Grid
        ORDER BY g.Ord, r.Id;
    OPEN SweepCursor;
    FETCH NEXT FROM SweepCursor INTO @Grid, @Id, @Can, @Tmpl, @Actor, @InUse;
    WHILE (@@FETCH_STATUS = 0 AND @Lost IS NULL)
    BEGIN
        SET @Sql = REPLACE(REPLACE(@Tmpl, N'{T}', CAST(@Id AS NVARCHAR(12))), N'{A}', CAST(@Actor AS NVARCHAR(12)));
        SAVE TRANSACTION ZZ68Row;
        DELETE FROM #R;
        SET @Err = NULL; SET @ErrText = NULL;
        BEGIN TRY
            INSERT INTO #R (Result, Reason, ReasonDetail) EXEC sp_executesql @Sql;
        END TRY
        BEGIN CATCH
            SET @Err = ERROR_NUMBER();
            SET @ErrText = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 200);
        END CATCH

        -- Guard: the outer transaction must still be open and usable
        IF (@@TRANCOUNT <> 1 OR XACT_STATE() <> 1)
        BEGIN
            SET @Lost = @Grid + ' ' + CAST(@Id AS VARCHAR(12)) + ' (@@TRANCOUNT ' + CAST(@@TRANCOUNT AS VARCHAR(4))
                      + ', XACT_STATE ' + CAST(XACT_STATE() AS VARCHAR(4)) + ISNULL(', ' + @ErrText, '') + ')';
        END
        ELSE
        BEGIN
            -- #R first: a #table is rolled back with the savepoint, the table variable @Sweep is not
            SET @Res = NULL; SET @Reason = NULL;
            SELECT TOP 1 @Res = Result, @Reason = Reason FROM #R;
            ROLLBACK TRANSACTION ZZ68Row;
            IF (@Err IS NOT NULL)
                SET @Outcome = 'error';
            ELSE IF (@Res IS NULL)
                SET @Outcome = 'no row';
            ELSE IF (@Res = 1)
                SET @Outcome = 'deleted';
            ELSE IF (@InUse LIKE '%,' + CAST(@Reason AS VARCHAR(4)) + ',%')
                SET @Outcome = 'in use';
            ELSE
                SET @Outcome = 'reason ' + CAST(@Reason AS VARCHAR(4));
            INSERT INTO @Sweep VALUES (@Grid, @Id, @Can, @Outcome, @ErrText);
        END
        FETCH NEXT FROM SweepCursor INTO @Grid, @Id, @Can, @Tmpl, @Actor, @InUse;
    END
    CLOSE SweepCursor; DEALLOCATE SweepCursor;

    IF (@Lost IS NOT NULL)
    BEGIN
        -- Roll back first: a doomed transaction takes no write, not even to a table variable
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        INSERT INTO @T SELECT 'Sweep: the test transaction is still open and usable after every delete call', 'kept', 'LOST at ' + @Lost + '; the sweep stopped, everything is rolled back';
    END
    ELSE
    BEGIN
        INSERT INTO @T SELECT 'Sweep: the test transaction is still open and usable after every delete call', 'kept', 'kept';

        DECLARE GridCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Grid FROM @Grids ORDER BY Ord;
        OPEN GridCursor;
        FETCH NEXT FROM GridCursor INTO @Grid;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SELECT @Total = COUNT(*),
                   @Agree = SUM(CASE WHEN (CanDelete = 1 AND Outcome = 'deleted') OR (CanDelete = 0 AND Outcome = 'in use') THEN 1 ELSE 0 END)
            FROM @Sweep WHERE Grid = @Grid;
            SET @Mismatch = NULL;
            SELECT @Mismatch = ISNULL(@Mismatch + '; ', '') + CAST(Id AS VARCHAR(12)) + ' CanDelete ' + CAST(CanDelete AS VARCHAR(4)) + ' but ' + Outcome
            FROM @Sweep
            WHERE Grid = @Grid AND NOT ((CanDelete = 1 AND Outcome = 'deleted') OR (CanDelete = 0 AND Outcome = 'in use'));
            INSERT INTO @T SELECT 'Sweep, ' + @Grid + ': CanDelete 1 exactly when the delete procedure deletes, 0 exactly when it refuses for a reference',
                   CAST(@Total AS VARCHAR(12)) + ' of ' + CAST(@Total AS VARCHAR(12)) + ' agree',
                   CAST(ISNULL(@Agree, 0) AS VARCHAR(12)) + ' of ' + CAST(@Total AS VARCHAR(12)) + ' agree' + ISNULL(' (' + LEFT(@Mismatch, 600) + ')', '');
            FETCH NEXT FROM GridCursor INTO @Grid;
        END
        CLOSE GridCursor; DEALLOCATE GridCursor;

        SET @Unexpected = NULL;
        SELECT @Unexpected = ISNULL(@Unexpected + '; ', '') + Grid + ' ' + CAST(Id AS VARCHAR(12)) + ' ' + Outcome + ISNULL(' ' + Detail, '')
        FROM @Sweep WHERE Outcome NOT IN ('deleted', 'in use');
        INSERT INTO @T SELECT 'Sweep: no server error and no other refusal (the ZZ68 Admin and Controller are allowed)', 'none', ISNULL(LEFT(@Unexpected, 900), 'none');
        INSERT INTO @T SELECT 'Sweep: rows deleted and rows refused for a reference (both kinds seen)', 'yes',
               CASE WHEN EXISTS (SELECT 1 FROM @Sweep WHERE Outcome = 'deleted') AND EXISTS (SELECT 1 FROM @Sweep WHERE Outcome = 'in use') THEN 'yes' ELSE 'no' END;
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

-- Read here: inside an INSERT into a #table @@TRANCOUNT counts the statement's own transaction
DECLARE @OpenTran INT = @@TRANCOUNT;
DECLARE @S1 VARCHAR(1000);
EXEC #ZZ68_Snap @S1 OUTPUT;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before (count and checksum)', b.Value, ISNULL(@S1, 'none')
FROM #Before b;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: no transaction left open', '0', CAST(@OpenTran AS VARCHAR(4));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: every identity counter that had a value is as before the test', '0 differ',
       CAST((SELECT COUNT(*) FROM #Ident i
             JOIN sys.tables t ON t.name = i.TableName
             JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12)) + ' differ';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the test: no ZZ68 user, department, designation, committee, member or meeting left', '0 0 0 0 0 0',
       CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz68%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ68%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Designation WHERE DesignationCode LIKE 'ZZ68%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode LIKE 'Z68%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Member WHERE MemberCode LIKE 'ZZ68%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Meeting WHERE Place LIKE 'ZZ68%') AS VARCHAR(12));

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
DROP TABLE #Rows;
DROP TABLE #LDept;
DROP TABLE #LDesig;
DROP TABLE #LSubj;
DROP TABLE #LDec;
DROP TABLE #LMem;
DROP TABLE #LCom;
DROP TABLE #LCM;
DROP TABLE #LMtg;
DROP TABLE #LMM;
DROP TABLE #OldCM;
DROP TABLE #OldMtg;
GO

SET NOEXEC OFF;
GO

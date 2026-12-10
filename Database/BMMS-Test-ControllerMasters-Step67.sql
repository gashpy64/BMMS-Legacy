/* ============================================================================
   BMMS - Tests for BMMS-Fix-ControllerMasters-Step67.sql (step 67, step RA2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-ControllerMasters-Step67.sql, on
   the TEST COPY (BMMS_Test), in a NEW query window. It stops if step 67 is
   not installed, and on a database named BMMS.

   Part 1, read only: the marker ControllerMasters-Step67 on the 13
   procedures; the earlier markers kept; the one role line 'controller' and
   one fn_ActingUserRefusal call in each of the twelve save and delete
   procedures, and no 'admin,controller' left; the mail list procedure
   checks the Controller only; the THROW count as before step 67; no
   TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ67): an Admin, an inactive Admin, a Controller, an inactive
   Controller, a Manager, a User, a Management user and an Executive;
   committees Z67 and Z67B; members; meetings 67T (today) and 67F
   (tomorrow). For each of the twelve procedures, called directly as the
   page calls it:
     * refused, with nothing written (members, committees, committee
       members, meetings, meeting members, attendance and alerts compared
       before and after each call): the Admin and the protected system
       account (Reason 38, new in step 67), the Manager, the User,
       Management and the Executive (Reason 38, as before); an inactive
       Controller, an inactive Admin, user id 0, NULL and an unknown id
       (Reason 8). A save puts the refused user in the acting parameter
       (@CreatedBy for a Save, @UpdatedBy for an Update) and the Controller
       in the other one, so the acting parameter decides.
     * allowed: the Controller, Result 1, a change.
   The mail list of Committee Master and Meeting Master
   (spr_GetMeetingCommitteeMailId): Reason 0 and rows for the Controller;
   Reason 4 and no rows for the Admin, the system account and the other
   roles; Reason 8 for an inactive or missing user.
   Afterwards: the tables as before, no ZZ67 row left, every identity
   counter put back.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditMember')), '') NOT LIKE '%ControllerMasters-Step67%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateAttendance')), '') NOT LIKE '%ControllerMasters-Step67%')
BEGIN
    RAISERROR('Step 67 is not installed in "%s". Run BMMS-Fix-ControllerMasters-Step67.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
IF OBJECT_ID('tempdb..#Mail') IS NOT NULL DROP TABLE #Mail;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(600));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
CREATE TABLE #Mail (EmailId VARCHAR(200));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- The tables the 12 procedures write, as one string (count and checksum per table)
CREATE PROCEDURE #ZZ67_Snap
    @S VARCHAR(600) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = 'Mem ' + CAST((SELECT COUNT(*) FROM Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Member) AS VARCHAR(12))
           + '|Com ' + CAST((SELECT COUNT(*) FROM Committee) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Committee) AS VARCHAR(12))
           + '|CM ' + CAST((SELECT COUNT(*) FROM Committee_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Committee_Member) AS VARCHAR(12))
           + '|Mtg ' + CAST((SELECT COUNT(*) FROM Meeting) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting) AS VARCHAR(12))
           + '|MM ' + CAST((SELECT COUNT(*) FROM Meeting_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting_Member) AS VARCHAR(12))
           + '|Att ' + CAST((SELECT COUNT(*) FROM Attendance) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Attendance) AS VARCHAR(12))
           + '|AM ' + CAST((SELECT COUNT(*) FROM Alert_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_Master) AS VARCHAR(12))
           + '|AU ' + CAST((SELECT COUNT(*) FROM Alert_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_User_Map) AS VARCHAR(12));
END
GO

-- One call: 'Result r, Reason x[, detail]; unchanged' or '...; changed'
CREATE PROCEDURE #ZZ67_Call
    @Sql NVARCHAR(MAX), @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @S1 VARCHAR(600), @S2 VARCHAR(600);
    EXEC #ZZ67_Snap @S1 OUTPUT;
    DELETE FROM #R;
    INSERT INTO #R (Result, Reason, ReasonDetail) EXEC sp_executesql @Sql;
    EXEC #ZZ67_Snap @S2 OUTPUT;
    SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                              + CASE WHEN ISNULL(ReasonDetail, N'') IN (N'', N'SentToController') THEN '' ELSE ', ' + CAST(ReasonDetail AS VARCHAR(100)) END
                       FROM #R), 'no row')
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
DECLARE @S0 VARCHAR(600);
EXEC #ZZ67_Snap @S0 OUTPUT;
INSERT INTO #Before (Name, Value) VALUES ('Members, committees, committee members, meetings, meeting members, attendance, alerts', @S0);
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
DECLARE @Out VARCHAR(400), @Txt VARCHAR(1000), @Sql NVARCHAR(MAX), @n INT, @Bad VARCHAR(1000), @Throws VARCHAR(400), @r INT;
DECLARE @Now DATETIME = GETDATE();
DECLARE @BT DATE = dbo.fn_BusinessToday();
DECLARE @Today DATETIME = CAST(@BT AS DATETIME);
DECLARE @Tomorrow DATETIME = DATEADD(DAY, 1, CAST(@BT AS DATETIME));
DECLARE @TomorrowTxt NVARCHAR(8) = CONVERT(NVARCHAR(8), DATEADD(DAY, 1, CAST(@BT AS DATETIME)), 112);
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @rMgr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'manager');
DECLARE @rUsr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @rMgmt INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'mgmt');
DECLARE @rExe INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'executive');
DECLARE @CType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'C' AND StatusId = 1 ORDER BY MemberTypeId);
DECLARE @MType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'M' AND StatusId = 1 ORDER BY MemberTypeId);
DECLARE @D INT, @AD INT, @ADOFF INT, @CT INT, @CTOFF INT, @MG INT, @US INT, @MM INT, @EX INT, @Unknown INT;
DECLARE @C INT, @C2 INT, @Mem INT, @Mem2 INT, @Mem3 INT, @CM INT, @MT INT, @MF INT, @MMRow INT, @Id INT, @k INT;
DECLARE @Case VARCHAR(100), @Tmpl NVARCHAR(MAX), @Prep NVARCHAR(MAX), @Target INT, @Seq INT;
DECLARE @Label VARCHAR(40), @Exp VARCHAR(400), @Fails VARCHAR(1000);
DECLARE @Cases TABLE (Ord INT, Name VARCHAR(100), Tmpl NVARCHAR(MAX), Prep NVARCHAR(MAX));
DECLARE @Refused TABLE (Ord INT, Label VARCHAR(40), ActorId INT NULL, Reason INT);

IF (@Sys IS NULL OR @Desig IS NULL OR @rAdm IS NULL OR @rCtl IS NULL OR @rMgr IS NULL OR @rUsr IS NULL OR @rMgmt IS NULL
    OR @rExe IS NULL OR @CType IS NULL OR @MType IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, the six roles, an active committee and an active meeting member type', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name + '(' + o.Phrase + ')'
FROM (VALUES ('spr_AddEditMeeting', 'ActingUser-Step65'), ('spr_AddEditMeeting', 'InactiveUsers-Step55'),
             ('spr_DeleteMeetingByMeetingId', 'ActingUser-Step65'), ('spr_DeleteMeetingByMeetingId', 'MeetingDelete-D1'),
             ('spr_AddEditMeetingMember', 'ActingUser-Step65'), ('spr_AddEditMeetingMember', 'MemberTypes-Step21'),
             ('spr_DeleteMeetingMemberByMeetingMemberId', 'ActingUser-Step65'), ('spr_DeleteMeetingMemberByMeetingMemberId', 'MeetingLocks-Step15'),
             ('spr_UpdateMeetingChairman', 'ActingUser-Step65'), ('spr_UpdateMeetingChairman', 'WorkflowOrder-Step23'),
             ('spr_UpdateAttendance', 'ActingUser-Step65'), ('spr_UpdateAttendance', 'WorkflowOrder-Step23'),
             ('spr_AddEditMember', 'MastersActingUser-Step66'), ('spr_DeleteMemberByMemberId', 'MastersActingUser-Step66'),
             ('spr_AddEditCommittee', 'MastersActingUser-Step66'), ('spr_AddEditCommittee', 'InactiveUsers-Step55'),
             ('spr_DeleteCommitteeByCommitteeId', 'MastersActingUser-Step66'), ('spr_AddEditCommitteeMember', 'MastersActingUser-Step66'),
             ('spr_AddEditCommitteeMember', 'MemberTypes-Step21'), ('spr_DeleteCommitteeMemberByCommitteeMemberId', 'MastersActingUser-Step66'),
             ('spr_GetMeetingCommitteeMailId', 'InactiveUsers-Step55')) o(Name, Phrase)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%ControllerMasters-Step67%'
   OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%' + o.Phrase + '%';
INSERT INTO @T SELECT 'Marker ControllerMasters-Step67 on the 13 procedures; each keeps the markers of its earlier steps',
       'none missing', ISNULL('missing: ' + @Bad, 'none missing');

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'), ('spr_DeleteMeetingMemberByMeetingMemberId'),
             ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'), ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'),
             ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'), ('spr_AddEditCommitteeMember'),
             ('spr_DeleteCommitteeMemberByCommitteeMemberId')) o(Name)
CROSS APPLY (SELECT ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def) d
WHERE d.Def NOT LIKE '%DECLARE @AllowedRoles VARCHAR(100) = ''controller'';%'
   OR d.Def LIKE '%''admin,controller''%'
   OR (LEN(d.Def) - LEN(REPLACE(d.Def, 'DECLARE @AllowedRoles', ''))) / LEN('DECLARE @AllowedRoles') <> 1
   OR (LEN(d.Def) - LEN(REPLACE(d.Def, 'fn_ActingUserRefusal(', ''))) / LEN('fn_ActingUserRefusal(') <> 1
   OR d.Def NOT LIKE '%fn_ActingUserRefusal(%@AllowedRoles))%';
INSERT INTO @T SELECT 'One role line ''controller'' per procedure (the twelve saves and deletes), read by its one fn_ActingUserRefusal call; no ''admin,controller'' left',
       'none wrong', ISNULL('wrong: ' + @Bad, 'none wrong');

INSERT INTO @T SELECT 'spr_GetMeetingCommitteeMailId: the role check is "@Role <> ''controller''" (the old NOT IN check gone)', 'yes',
       CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetMeetingCommitteeMailId')) LIKE '%ELSE IF (@Role <> ''controller'')%'
             AND OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetMeetingCommitteeMailId')) NOT LIKE '%ELSE IF (@Role NOT IN%' THEN 'yes' ELSE 'no' END;

-- THROW statements ("THROW;"): as before step 67
SET @Throws = NULL;
SELECT @Throws = ISNULL(@Throws + ' ', '') + CAST((LEN(d.Def) - LEN(REPLACE(d.Def, 'THROW;', ''))) / 6 AS VARCHAR(4))
FROM (SELECT o.Ord, ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def
      FROM (VALUES (1, 'spr_AddEditMeeting'), (2, 'spr_DeleteMeetingByMeetingId'), (3, 'spr_AddEditMeetingMember'),
                   (4, 'spr_DeleteMeetingMemberByMeetingMemberId'), (5, 'spr_UpdateMeetingChairman'), (6, 'spr_UpdateAttendance'),
                   (7, 'spr_AddEditMember'), (8, 'spr_DeleteMemberByMemberId'), (9, 'spr_AddEditCommittee'),
                   (10, 'spr_DeleteCommitteeByCommitteeId'), (11, 'spr_AddEditCommitteeMember'),
                   (12, 'spr_DeleteCommitteeMemberByCommitteeMemberId'), (13, 'spr_GetMeetingCommitteeMailId')) o(Ord, Name)) d
ORDER BY d.Ord;
INSERT INTO @T SELECT 'No new THROW: "THROW;" per procedure, in the order of the Fix script (as before step 67)', '1 0 1 1 1 1 0 0 0 0 1 0 0', @Throws;

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'), ('spr_DeleteMeetingMemberByMeetingMemberId'),
             ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'), ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'),
             ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'), ('spr_AddEditCommitteeMember'),
             ('spr_DeleteCommitteeMemberByCommitteeMemberId'), ('spr_GetMeetingCommitteeMailId')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %';
INSERT INTO @T SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET in the 13 procedures', 'none', ISNULL(@Bad, 'none');

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ67', 'ZZ step 67 department', 994, 1, @Now, @Sys);
    SET @D = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 admin', @D, @Desig, NULL, @rAdm, 'zz67ad@example.invalid', 'zz67ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 admin off', @D, @Desig, NULL, @rAdm, '', 'zz67adoff', 'not-a-login', 0, @Now);
    SET @ADOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 controller', @D, @Desig, NULL, @rCtl, 'zz67ct@example.invalid', 'zz67ct', 'not-a-login', 1, @Now);
    SET @CT = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 controller off', @D, @Desig, NULL, @rCtl, '', 'zz67ctoff', 'not-a-login', 0, @Now);
    SET @CTOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 manager', @D, @Desig, NULL, @rMgr, 'zz67mg@example.invalid', 'zz67mg', 'not-a-login', 1, @Now);
    SET @MG = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 user', @D, @Desig, @MG, @rUsr, '', 'zz67us', 'not-a-login', 1, @Now);
    SET @US = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 management', @D, @Desig, NULL, @rMgmt, '', 'zz67mm', 'not-a-login', 1, @Now);
    SET @MM = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ67 executive', @D, @Desig, NULL, @rExe, '', 'zz67ex', 'not-a-login', 1, @Now);
    SET @EX = SCOPE_IDENTITY();
    SET @Unknown = (SELECT MAX(UserId) FROM Users) + 1000;

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z67', 'ZZ step 67 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z67B', 'ZZ step 67 committee B', '2000-01-01', 1, 0);
    SET @C2 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ67M', 'ZZ67 member', 1, @Now, @Sys);
    SET @Mem = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ67M2', 'ZZ67 member 2', 1, @Now, @Sys);
    SET @Mem2 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ67M3', 'ZZ67 member 3', 1, @Now, @Sys);
    SET @Mem3 = SCOPE_IDENTITY();
    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@C2, @Mem, @CType, '2001-01-01', '', 0, 0, @Now, @Sys);
    SET @CM = SCOPE_IDENTITY();
    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@C, @Mem, @CType, '2001-01-01', '', 0, 0, @Now, @Sys);

    -- Meetings without CreatedOn: the workflow order of step 23 does not apply to them
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('67T', @C, 'ZZ67 test', 'ZZ', @Today, '10:00', @Today, 'Open', 'Open');
    SET @MT = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('67F', @C, 'ZZ67 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @MF = SCOPE_IDENTITY();
    INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId, CreatedOn, CreatedBy) VALUES (@MF, @Mem, @MType, 1, @Now, @Sys);
    SET @MMRow = SCOPE_IDENTITY();
    INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId, CreatedOn, CreatedBy) VALUES (@MT, @Mem, @MType, 1, @Now, @Sys);

    -- Refused for every procedure; allowed: the Controller only
    INSERT INTO @Refused VALUES
        (1, 'admin', @AD, 38), (2, 'system account', @Sys, 38), (3, 'manager', @MG, 38), (4, 'user', @US, 38),
        (5, 'management', @MM, 38), (6, 'executive', @EX, 38), (7, 'inactive controller', @CTOFF, 8), (8, 'inactive admin', @ADOFF, 8),
        (9, 'user id 0', 0, 8), (10, 'NULL', NULL, 8), (11, 'unknown id', @Unknown, 8);

    ---------------------------------------------------------------------------
    -- 3. The calls, as the pages make them. {A} is the acting user, {N} a running number, {T} the target row
    --    (made by Prep for a delete, so that the allowed delete has its own row). A save puts {A} in its acting
    --    parameter and the Controller in the other one.
    ---------------------------------------------------------------------------
    INSERT INTO @Cases (Ord, Name, Tmpl, Prep) VALUES
    (1, 'Meeting Master: spr_AddEditMeeting Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditMeeting @Code = ''Save'', @MeetingId = 0, @MeetingNo = ''67S{N}'', @CommitteeId = ' + CAST(@C AS NVARCHAR(12))
     + N', @Place = ''ZZ67 test'', @Venue = ''ZZ'', @MeetingDate = ''' + @TomorrowTxt + N''', @MeetingTime = ''10:00'', @AgendaSubmissionDate = ''' + @TomorrowTxt
     + N''', @MeetingColorCode = '''', @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12)), NULL),
    (2, 'Meeting Master: spr_AddEditMeeting Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditMeeting @Code = ''Update'', @MeetingId = ' + CAST(@MF AS NVARCHAR(12)) + N', @MeetingNo = ''67F'', @CommitteeId = ' + CAST(@C AS NVARCHAR(12))
     + N', @Place = ''ZZ67 u{N}'', @Venue = ''ZZ'', @MeetingDate = ''' + @TomorrowTxt + N''', @MeetingTime = ''10:00'', @AgendaSubmissionDate = ''' + @TomorrowTxt
     + N''', @MeetingColorCode = '''', @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (3, 'Meeting Master: spr_DeleteMeetingByMeetingId',
     N'EXEC spr_DeleteMeetingByMeetingId @MeetingId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus) VALUES (''67D{N}'', '
     + CAST(@C AS NVARCHAR(12)) + N', ''ZZ67 test'', ''ZZ'', ''' + @TomorrowTxt + N''', ''10:00'', ''' + @TomorrowTxt + N''', ''Open'', ''Open''); SET @Id = SCOPE_IDENTITY();'),
    (4, 'Meeting - Member Tag: spr_AddEditMeetingMember Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditMeetingMember @Code = ''Save'', @MeetingMemberId = 0, @MeetingId = ' + CAST(@MF AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem2 AS NVARCHAR(12))
     + N', @MemberTypeId = ' + CAST(@MType AS NVARCHAR(12)) + N', @StatusId = 1, @CreatedOn = NULL, @CreatedBy = {A}, @UpdatedOn = NULL, @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12)), NULL),
    (5, 'Meeting - Member Tag: spr_AddEditMeetingMember Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditMeetingMember @Code = ''Update'', @MeetingMemberId = ' + CAST(@MMRow AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MF AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12))
     + N', @MemberTypeId = ' + CAST(@MType AS NVARCHAR(12)) + N', @StatusId = 1, @CreatedOn = NULL, @CreatedBy = ' + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = NULL, @UpdatedBy = {A}', NULL),
    (6, 'Meeting - Member UnTag: spr_DeleteMeetingMemberByMeetingMemberId',
     N'EXEC spr_DeleteMeetingMemberByMeetingMemberId @MeetingMemberId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Member (MemberCode, MemberName, StatusId) VALUES (''Z67D{N}'', ''ZZ67 delete {N}'', 1); INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId) VALUES ('
     + CAST(@MF AS NVARCHAR(12)) + N', SCOPE_IDENTITY(), ' + CAST(@MType AS NVARCHAR(12)) + N', 1); SET @Id = SCOPE_IDENTITY();'),
    (7, 'Attendance: spr_UpdateMeetingChairman',
     N'EXEC spr_UpdateMeetingChairman @MeetingId = ' + CAST(@MT AS NVARCHAR(12)) + N', @CommitteeId = ' + CAST(@C AS NVARCHAR(12))
     + N', @ChairmanNameId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @ActingUserId = {A}', NULL),
    (8, 'Attendance: spr_UpdateAttendance (acting user @UpdatedBy)',
     N'EXEC spr_UpdateAttendance @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MT AS NVARCHAR(12))
     + N', @MemberOf = ''M'', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @Attendance = ''P'', @UpdatedBy = {A}', NULL),
    (9, 'Member Master: spr_AddEditMember Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditMember @Code = ''Save'', @MemberId = 0, @MemberCode = ''Z67S{N}'', @MemberName = ''ZZ67 save {N}'', @SexId = 3, @DesignationId = ' + CAST(@Desig AS NVARCHAR(12))
     + N', @DOB = '''', @Address1 = '''', @Address2 = '''', @Address3 = '''', @CityName = '''', @State_Id = ''0'', @PinCode = '''', @DOJ = '''', @EmailId = '''', @DinNo = '''', @PhotoPath = '''', @ResumePath = '''', @RelievingDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12)), NULL),
    (10, 'Member Master: spr_AddEditMember Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditMember @Code = ''Update'', @MemberId = ' + CAST(@Mem3 AS NVARCHAR(12)) + N', @MemberCode = ''ZZ67M3'', @MemberName = ''ZZ67 member 3 u{N}'', @SexId = 3, @DesignationId = ' + CAST(@Desig AS NVARCHAR(12))
     + N', @DOB = '''', @Address1 = '''', @Address2 = '''', @Address3 = '''', @CityName = '''', @State_Id = ''0'', @PinCode = '''', @DOJ = '''', @EmailId = '''', @DinNo = '''', @PhotoPath = '''', @ResumePath = '''', @RelievingDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (11, 'Member Master: spr_DeleteMemberByMemberId',
     N'EXEC spr_DeleteMemberByMemberId @MemberId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Member (MemberCode, MemberName, StatusId) VALUES (''Z67E{N}'', ''ZZ67 delete {N}'', 1); SET @Id = SCOPE_IDENTITY();'),
    (12, 'Committee Master: spr_AddEditCommittee Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditCommittee @Code = ''Save'', @CommitteeId = 0, @CommitteeCode = ''Z67S{N}'', @CommitteeName = ''ZZ67 save {N}'', @Board = 0, @IncorporationDate = ''20000101'', @MeetingStartNo = 1, @CommitteeColorCode = '''', @CessationDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12)), NULL),
    (13, 'Committee Master: spr_AddEditCommittee Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditCommittee @Code = ''Update'', @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @CommitteeCode = ''Z67B'', @CommitteeName = ''ZZ67 committee B u{N}'', @Board = 0, @IncorporationDate = ''20000101'', @MeetingStartNo = 1, @CommitteeColorCode = '''', @CessationDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (14, 'Committee Master: spr_DeleteCommitteeByCommitteeId',
     N'EXEC spr_DeleteCommitteeByCommitteeId @CommitteeId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES (''Z67D{N}'', ''ZZ67 delete {N}'', ''20000101'', 1, 0); SET @Id = SCOPE_IDENTITY();'),
    (15, 'Committee Member Tag: spr_AddEditCommitteeMember Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditCommitteeMember @Code = ''Save'', @CommitteeMemberId = 0, @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem2 AS NVARCHAR(12)) + N', @MemberTypeId = ' + CAST(@CType AS NVARCHAR(12))
     + N', @AppointmentDate = ''20010101'', @CessationDate = '''', @IsFeeApplicable = 0, @ApplicableFee = 0, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12)), NULL),
    (16, 'Committee Member Tag: spr_AddEditCommitteeMember Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditCommitteeMember @Code = ''Update'', @CommitteeMemberId = ' + CAST(@CM AS NVARCHAR(12)) + N', @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @MemberTypeId = ' + CAST(@CType AS NVARCHAR(12))
     + N', @AppointmentDate = ''20010101'', @CessationDate = '''', @IsFeeApplicable = 1, @ApplicableFee = {N}, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (17, 'Committee Member UnTag: spr_DeleteCommitteeMemberByCommitteeMemberId',
     N'EXEC spr_DeleteCommitteeMemberByCommitteeMemberId @CommitteeMemberId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Member (MemberCode, MemberName, StatusId) VALUES (''Z67F{N}'', ''ZZ67 untag {N}'', 1); INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee) VALUES ('
     + CAST(@C2 AS NVARCHAR(12)) + N', SCOPE_IDENTITY(), ' + CAST(@CType AS NVARCHAR(12)) + N', ''20010101'', '''', 0, 0); SET @Id = SCOPE_IDENTITY();');

    SET @Seq = 0;
    DECLARE CaseCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Ord, Name, Tmpl, Prep FROM @Cases ORDER BY Ord;
    OPEN CaseCursor;
    FETCH NEXT FROM CaseCursor INTO @k, @Case, @Tmpl, @Prep;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        -- Refused: one target row for all refused calls of a delete
        SET @Target = NULL;
        IF (@Prep IS NOT NULL)
        BEGIN
            SET @Seq = @Seq + 1;
            SET @Sql = REPLACE(@Prep, N'{N}', CAST(@Seq AS NVARCHAR(12)));
            EXEC sp_executesql @Sql, N'@Id INT OUTPUT', @Id = @Target OUTPUT;
        END

        SET @Fails = NULL; SET @n = 0;
        DECLARE RefCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Label, ActorId, Reason FROM @Refused ORDER BY Ord;
        OPEN RefCursor;
        FETCH NEXT FROM RefCursor INTO @Label, @Id, @Exp;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @Seq = @Seq + 1; SET @n = @n + 1;
            SET @Sql = REPLACE(REPLACE(REPLACE(@Tmpl, N'{A}', ISNULL(CAST(@Id AS NVARCHAR(12)), N'NULL')), N'{N}', CAST(@Seq AS NVARCHAR(12))),
                               N'{T}', ISNULL(CAST(@Target AS NVARCHAR(12)), N'0'));
            EXEC #ZZ67_Call @Sql, @Out OUTPUT;
            IF (@Out <> 'Result 0, Reason ' + @Exp + '; unchanged')
                SET @Fails = ISNULL(@Fails + '; ', '') + @Label + ': ' + @Out;
            FETCH NEXT FROM RefCursor INTO @Label, @Id, @Exp;
        END
        CLOSE RefCursor; DEALLOCATE RefCursor;
        INSERT INTO @T SELECT @Case + ': refused for the Admin and the system account (38, new), the Manager, User, Management, Executive (38) and an inactive, 0, NULL or unknown user (8); nothing written',
               CAST(@n AS VARCHAR(4)) + ' refused, nothing written', ISNULL(@Fails, CAST(@n AS VARCHAR(4)) + ' refused, nothing written');

        -- Allowed: the Controller; a delete gets its own row
        IF (@Prep IS NOT NULL)
        BEGIN
            SET @Seq = @Seq + 1;
            SET @Sql = REPLACE(@Prep, N'{N}', CAST(@Seq AS NVARCHAR(12)));
            EXEC sp_executesql @Sql, N'@Id INT OUTPUT', @Id = @Target OUTPUT;
        END
        SET @Seq = @Seq + 1;
        SET @Sql = REPLACE(REPLACE(REPLACE(@Tmpl, N'{A}', CAST(@CT AS NVARCHAR(12))), N'{N}', CAST(@Seq AS NVARCHAR(12))),
                           N'{T}', ISNULL(CAST(@Target AS NVARCHAR(12)), N'0'));
        EXEC #ZZ67_Call @Sql, @Out OUTPUT;
        INSERT INTO @T SELECT @Case + ': allowed for the Controller (Result 1, written)', 'Result 1, Reason 0; changed', @Out;

        FETCH NEXT FROM CaseCursor INTO @k, @Case, @Tmpl, @Prep;
    END
    CLOSE CaseCursor; DEALLOCATE CaseCursor;

    ---------------------------------------------------------------------------
    -- 4. The mail list of Committee Master and Meeting Master (its own Reason 4)
    ---------------------------------------------------------------------------
    SET @Txt = '';
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @CT, @Reason = @r OUTPUT;
    SET @Txt = 'controller ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CASE WHEN EXISTS (SELECT 1 FROM #Mail) THEN 'rows' ELSE 'no rows' END;
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @AD, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | admin ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @Sys, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | system account ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    INSERT INTO @T SELECT 'Mail list: the Controller gets Reason 0 and the addresses; the Admin and the system account Reason 4 and no rows',
           'controller 0 rows | admin 4 0 | system account 4 0', @Txt;

    SET @Txt = '';
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @MG, @Reason = @r OUTPUT;
    SET @Txt = ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @US, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @MM, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @EX, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    INSERT INTO @T SELECT 'Mail list: Manager, User, Management, Executive: Reason 4, no rows (as before)', '4 0 | 4 0 | 4 0 | 4 0', @Txt;

    SET @Txt = '';
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @CTOFF, @Reason = @r OUTPUT;
    SET @Txt = ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @ADOFF, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = 0, @Reason = @r OUTPUT;
    SET @Txt = @Txt + ' | ' + ISNULL(CAST(@r AS VARCHAR(4)), 'none') + ' ' + CAST((SELECT COUNT(*) FROM #Mail) AS VARCHAR(4));
    INSERT INTO @T SELECT 'Mail list: inactive Controller, inactive Admin, user id 0: Reason 8, no rows (as before)', '8 0 | 8 0 | 8 0', @Txt;

    DELETE FROM #Mail; SET @r = NULL;
    INSERT INTO #Mail EXEC spr_GetMeetingCommitteeMailId @ActingUserId = @CT, @Reason = @r OUTPUT;
    INSERT INTO @T SELECT 'Mail list for the Controller: the active ZZ67 Manager is in it, the Controller (the person who saved) is not', '1 0',
           CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz67mg@example.invalid') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz67ct@example.invalid') AS VARCHAR(4));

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

DECLARE @After TABLE (Name VARCHAR(100), Value VARCHAR(600));
INSERT INTO @After
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
DECLARE @S1 VARCHAR(600);
EXEC #ZZ67_Snap @S1 OUTPUT;
INSERT INTO @After VALUES ('Members, committees, committee members, meetings, meeting members, attendance, alerts', @S1);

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

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the test: no ZZ67 user, department, committee, member or meeting left', '0 0 0 0 0',
       CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz67%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ67%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode LIKE 'Z67%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Member WHERE MemberCode LIKE 'Z%67%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Meeting WHERE Place LIKE 'ZZ67%') AS VARCHAR(12));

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
DROP TABLE #Mail;
GO

SET NOEXEC OFF;
GO

/* ============================================================================
   BMMS - Tests for BMMS-Fix-ActingUser-Step65.sql (step 65, step SP3b2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-ActingUser-Step65.sql, on the TEST
   COPY (BMMS_Test), in a NEW query window. It stops if step 65 is not
   installed, and on a database named BMMS.

   Part 1, read only: the marker ActingUser-Step65 on the 20 objects, the
   earlier markers kept, the THROW count of each procedure unchanged (no new
   THROW), the new @ActingUserId parameters, no TRY_CONVERT, IIF, CONCAT,
   FORMAT or OFFSET in the new objects, the setting row.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ65): a department; an Admin, a Controller, an inactive Controller, a
   Manager, two Users and a Management user; committee Z65 with one member;
   meetings dated yesterday, today and tomorrow (business date) and one with
   no date; agenda items in each state the rules need. It checks:
     * fn_ActingUserRefusal (missing, inactive, wrong role, the system
       account) and fn_BusinessToday (the setting 330, a bad value, another
       offset, no row) and spr_GetBusinessToday
     * every changed procedure called directly: refused for no user (0), an
       inactive user, a wrong role (the system account where the page does
       not allow the Admin), with the tables unchanged; allowed for the role
       of the page
     * the business rules at their edges: meeting Update and Delete, a new
       agenda item, agenda Update and Delete for yesterday, today, tomorrow
       and no date; the agenda owner (Reason 40) and the approval status
       (Reason 39) for the User and the Manager; none for the Controller
     * afterwards the tables as before, no ZZ65 row left, every identity
       counter put back

   Rows are named as on screen: committee Z65, meeting numbers 65P
   (yesterday), 65T (today), 65F (tomorrow), 65N (no date), agenda items by
   their Short Text.

   With step 67 installed (ControllerMasters-Step67, step RA2) Meeting
   Master, Meeting Member and Attendance are Controller only: the four
   checks where the Admin or the system account saved there expect Reason 38
   for them, and the Controller then does the same action (same rows).

   Result: one grid, one row per check. Status should be PASS for every row.

   It has no USE line: select the database in SSMS first (the test copy). It
   stops if the current database name does not start with "BMMS", or is
   BMMS. Written for compatibility level 100. Plain ASCII.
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.fn_ActingUserRefusal')), '') NOT LIKE '%ActingUser-Step65%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgenda')), '') NOT LIKE '%ActingUser-Step65%')
BEGIN
    RAISERROR('Step 65 is not installed in "%s". Run BMMS-Fix-ActingUser-Step65.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
IF OBJECT_ID('tempdb..#GA') IS NOT NULL DROP TABLE #GA;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(400));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(600));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
SELECT TOP 0 va.*, CAST('' AS VARCHAR(80)) AS EnteredByName INTO #GA FROM dbo.View_Agenda va;

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- The tables the procedures write, as one string (count and checksum per table)
CREATE PROCEDURE #ZZ65_Snap
    @S VARCHAR(600) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = 'Meeting ' + CAST((SELECT COUNT(*) FROM Meeting) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting) AS VARCHAR(12))
           + '|MM ' + CAST((SELECT COUNT(*) FROM Meeting_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting_Member) AS VARCHAR(12))
           + '|Att ' + CAST((SELECT COUNT(*) FROM Attendance) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Attendance) AS VARCHAR(12))
           + '|Ag ' + CAST((SELECT COUNT(*) FROM Agenda) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Agenda) AS VARCHAR(12))
           + '|Mi ' + CAST((SELECT COUNT(*) FROM Minutes) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Minutes) AS VARCHAR(12))
           + '|AI ' + CAST((SELECT COUNT(*) FROM Action_Item) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Action_Item) AS VARCHAR(12))
           + '|AIU ' + CAST((SELECT COUNT(*) FROM ActionItem_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM ActionItem_User_Map) AS VARCHAR(12))
           + '|AM ' + CAST((SELECT COUNT(*) FROM Alert_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_Master) AS VARCHAR(12))
           + '|AU ' + CAST((SELECT COUNT(*) FROM Alert_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_User_Map) AS VARCHAR(12))
           + '|Au ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master) AS VARCHAR(12));
END
GO

-- One call: 'Result r, Reason x[, detail]; unchanged' or '...; changed'
CREATE PROCEDURE #ZZ65_Call
    @Sql NVARCHAR(MAX), @Out VARCHAR(400) OUTPUT, @Actor INT = NULL, @Suffix NVARCHAR(400) = N''
AS
BEGIN
    SET NOCOUNT ON;
    IF (@Actor IS NOT NULL)
        SET @Sql = @Sql + CAST(@Actor AS NVARCHAR(12)) + @Suffix;
    DECLARE @S1 VARCHAR(600), @S2 VARCHAR(600);
    EXEC #ZZ65_Snap @S1 OUTPUT;
    DELETE FROM #R;
    INSERT INTO #R (Result, Reason, ReasonDetail) EXEC sp_executesql @Sql;
    EXEC #ZZ65_Snap @S2 OUTPUT;
    SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                              + CASE WHEN ISNULL(ReasonDetail, N'') IN (N'', N'SentToController') THEN '' ELSE ', ' + CAST(ReasonDetail AS VARCHAR(100)) END
                       FROM #R), 'no row')
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

-- Agenda Entry's save, as the page calls it (Save or Update)
CREATE PROCEDURE #ZZ65_Agenda
    @Proc SYSNAME, @Code VARCHAR(10), @AgendaId INT, @MeetingId INT, @DepartmentId INT, @Actor INT, @ShortText NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Now DATETIME = GETDATE();
    DECLARE @E NVARCHAR(10) = N'';
    DECLARE @CommitteeId INT = (SELECT CommitteeId FROM Meeting WHERE MeetingId = @MeetingId);
    DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);
    IF (@Code = 'Update')
        SELECT @CommitteeId = CommitteeId, @MeetingId = MeetingId FROM Agenda WHERE AgendaId = @AgendaId;

    IF (@Proc = 'spr_AddEditAgenda')
        EXEC spr_AddEditAgenda @Code = @Code, @AgendaId = @AgendaId, @AgendaNo = '', @CommitteeId = @CommitteeId, @MeetingId = @MeetingId,
             @DepartmentId = @DepartmentId, @SubjectTypeId = @SubjectTypeId, @ShortText = @ShortText, @AgendaType = 'Entry', @AgendaText = N'ZZ',
             @AgendaTextPath = @E, @ProposedResolution = N'ZZ', @FilePath = @E, @MgrComments = @E, @ControllerComments = @E,
             @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @Actor, @UpdatedOn = @Now, @UpdatedBy = @Actor, @SubjectNo = NULL,
             @ActingUserId = @Actor;
    ELSE IF (@Proc = 'spr_AddEditAgendaByManager')
        EXEC spr_AddEditAgendaByManager @Code = @Code, @AgendaId = @AgendaId, @AgendaNo = '', @CommitteeId = @CommitteeId, @MeetingId = @MeetingId,
             @DepartmentId = @DepartmentId, @SubjectTypeId = @SubjectTypeId, @ShortText = @ShortText, @AgendaType = 'Entry', @AgendaText = N'ZZ',
             @AgendaTextPath = @E, @ProposedResolution = N'ZZ', @FilePath = @E, @MgrComments = @E, @ControllerComments = @E,
             @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @Actor, @UpdatedOn = @Now, @UpdatedBy = @Actor, @SubjectNo = NULL,
             @ActingUserId = @Actor;
    ELSE
        EXEC spr_AddEditAgendaByController @Code = @Code, @AgendaId = @AgendaId, @AgendaNo = '', @CommitteeId = @CommitteeId, @MeetingId = @MeetingId,
             @DepartmentId = @DepartmentId, @SubjectTypeId = @SubjectTypeId, @ShortText = @ShortText, @AgendaType = 'Entry', @AgendaText = N'ZZ',
             @AgendaTextPath = @E, @ProposedResolution = N'ZZ', @FilePath = @E, @MgrComments = @E, @ControllerComments = @E,
             @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @Actor, @UpdatedOn = @Now, @UpdatedBy = @Actor, @SubjectNo = NULL,
             @ActingUserId = @Actor;
END
GO

-- Meeting Master's save, as the page calls it
CREATE PROCEDURE #ZZ65_Meeting
    @Code VARCHAR(10), @MeetingId INT, @MeetingNo VARCHAR(10), @CommitteeId INT, @MeetingDate DATETIME, @SubmissionDate DATETIME, @Actor INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Now DATETIME = GETDATE();
    EXEC spr_AddEditMeeting @Code = @Code, @MeetingId = @MeetingId, @MeetingNo = @MeetingNo, @CommitteeId = @CommitteeId, @Place = 'ZZ65 test',
         @Venue = 'ZZ', @MeetingDate = @MeetingDate, @MeetingTime = '10:00', @AgendaSubmissionDate = @SubmissionDate, @MeetingColorCode = '',
         @CreatedOn = @Now, @CreatedBy = @Actor, @UpdatedOn = @Now, @UpdatedBy = @Actor;
END
GO

INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users
UNION ALL
SELECT 'App_Setting', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(SettingCode, SettingValue)), 0) AS VARCHAR(12)) FROM App_Setting;
DECLARE @S0 VARCHAR(600);
EXEC #ZZ65_Snap @S0 OUTPUT;
INSERT INTO #Before (Name, Value) VALUES ('Meeting, members, attendance, agenda, minutes, action items, alerts, audit', @S0);
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(400));
DECLARE @Out VARCHAR(400), @Txt VARCHAR(400), @Sql NVARCHAR(MAX), @n INT;
DECLARE @Now DATETIME = GETDATE();
DECLARE @BT DATE = dbo.fn_BusinessToday();
DECLARE @Yesterday DATETIME = DATEADD(DAY, -1, CAST(@BT AS DATETIME));
DECLARE @Today DATETIME = CAST(@BT AS DATETIME);
DECLARE @Tomorrow DATETIME = DATEADD(DAY, 1, CAST(@BT AS DATETIME));
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @rMgr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'manager');
DECLARE @rUsr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @rMgmt INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'mgmt');
DECLARE @MemberType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'M' AND StatusId = 1 ORDER BY MemberTypeId);
DECLARE @D INT, @AD INT, @CT INT, @CTOFF INT, @MG INT, @US INT, @US2 INT, @MM INT, @C INT, @Mem INT;
DECLARE @MP INT, @MT INT, @MF INT, @MN INT, @MFin INT, @MDP INT, @MDT INT, @MDF INT, @MDN INT, @MMRow INT, @Min INT;
DECLARE @IUS INT, @IUS2 INT, @IMA INT, @ICA INT, @IMR INT, @IP INT, @IN INT, @IT INT;
DECLARE @Def NVARCHAR(MAX), @Bad VARCHAR(400), @Throws VARCHAR(400);
-- Step 67 (ControllerMasters-Step67, step RA2): Meeting Master, Meeting Member and Attendance are Controller only;
-- the Admin and the system account are refused there (Reason 38), and the Controller does the same action instead
DECLARE @Step67 INT = CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditMeeting')), '') LIKE '%ControllerMasters-Step67%' THEN 1 ELSE 0 END;

IF (@Sys IS NULL OR @Desig IS NULL OR @SubjectTypeId IS NULL OR @rAdm IS NULL OR @rCtl IS NULL OR @rMgr IS NULL OR @rUsr IS NULL
    OR @rMgmt IS NULL OR @MemberType IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, a subject type, the six roles and an active meeting member type', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_AgendaFinalizeByMeetingId', 'MeetingLocks-Step15'), ('spr_UpdateMinutes', 'ConfirmedDecision-Step58'),
             ('spr_MinutesFinalizeByMeetingId', 'InactiveUsers-Step55'), ('spr_MinutesConfirmByMeetingId', 'MeetingLocks-Step15'),
             ('spr_UpdateAgendaShortText', 'UnicodeText-Step31'), ('spr_AddEditMeeting', 'InactiveUsers-Step55'),
             ('spr_DeleteMeetingByMeetingId', 'MeetingDelete-D1'), ('spr_AddEditMeetingMember', 'MemberTypes-Step21'),
             ('spr_DeleteMeetingMemberByMeetingMemberId', 'MeetingLocks-Step15'), ('spr_UpdateMeetingChairman', 'WorkflowOrder-Step23'),
             ('spr_UpdateAttendance', 'WorkflowOrder-Step23'), ('spr_GetAgendaByMeetingIdDeptId', 'ManagerScope-Step54'),
             ('spr_AddEditAgenda', 'DepartmentApprovers-Step53'), ('spr_AddEditAgendaByManager', 'ManagerNewItem-Step59'),
             ('spr_AddEditAgendaByController', 'ManagerNewItem-Step59'), ('spr_DeleteAgendaByAgendaId', 'MeetingLocks-Step16'),
             ('fn_BusinessToday', 'ActingUser-Step65'), ('spr_GetBusinessToday', 'ActingUser-Step65'),
             ('fn_ActingUserRefusal', 'ActingUser-Step65'), ('fn_AgendaItemRefusal', 'ActingUser-Step65')) o(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%ActingUser-Step65%'
   OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%' + o.Marker + '%';
INSERT INTO @T SELECT 'Marker ActingUser-Step65 on the 16 procedures and the 4 new objects; each procedure keeps the marker of its earlier step',
       'none missing', ISNULL('missing: ' + @Bad, 'none missing');

-- THROW statements ("THROW;") per procedure: 1 in each of 14, none in spr_DeleteMeetingByMeetingId and spr_GetAgendaByMeetingIdDeptId
SELECT @Throws = ISNULL(@Throws + ' ', '') + CAST((LEN(d.Def) - LEN(REPLACE(d.Def, 'THROW;', ''))) / 6 AS VARCHAR(4))
FROM (SELECT o.Ord, ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def
      FROM (VALUES (1, 'spr_AgendaFinalizeByMeetingId'), (2, 'spr_UpdateMinutes'), (3, 'spr_MinutesFinalizeByMeetingId'),
                   (4, 'spr_MinutesConfirmByMeetingId'), (5, 'spr_UpdateAgendaShortText'), (6, 'spr_AddEditMeeting'),
                   (7, 'spr_DeleteMeetingByMeetingId'), (8, 'spr_AddEditMeetingMember'), (9, 'spr_DeleteMeetingMemberByMeetingMemberId'),
                   (10, 'spr_UpdateMeetingChairman'), (11, 'spr_UpdateAttendance'), (12, 'spr_GetAgendaByMeetingIdDeptId'),
                   (13, 'spr_AddEditAgenda'), (14, 'spr_AddEditAgendaByManager'), (15, 'spr_AddEditAgendaByController'),
                   (16, 'spr_DeleteAgendaByAgendaId')) o(Ord, Name)) d
ORDER BY d.Ord;
INSERT INTO @T SELECT 'No new THROW: "THROW;" per procedure, in the order of the Fix script (as before step 65)',
       '1 1 1 1 1 1 0 1 1 1 1 0 1 1 1 1', @Throws;

INSERT INTO @T SELECT 'New @ActingUserId on spr_AgendaFinalizeByMeetingId, spr_DeleteMeetingByMeetingId, spr_DeleteMeetingMemberByMeetingMemberId, spr_UpdateMeetingChairman (last parameter)',
       '2 2 2 4',
       CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_AgendaFinalizeByMeetingId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteMeetingByMeetingId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteMeetingMemberByMeetingMemberId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_UpdateMeetingChairman') AND name = '@ActingUserId'), 0) AS VARCHAR(4));

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('fn_BusinessToday'), ('spr_GetBusinessToday'), ('fn_ActingUserRefusal'), ('fn_AgendaItemRefusal')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%THROW%';
INSERT INTO @T SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT, OFFSET or THROW in the four new objects', 'none', ISNULL(@Bad, 'none');

INSERT INTO @T SELECT 'App_Setting BusinessUtcOffsetMinutes exists (value as installed: 330 unless changed by hand)', '1',
       CAST((SELECT COUNT(*) FROM App_Setting WHERE SettingCode = 'BusinessUtcOffsetMinutes') AS VARCHAR(4));

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. The business date
    ---------------------------------------------------------------------------
    UPDATE App_Setting SET SettingValue = '330' WHERE SettingCode = 'BusinessUtcOffsetMinutes';
    SET @Txt = CASE WHEN dbo.fn_BusinessToday() = CAST(DATEADD(MINUTE, 330, GETUTCDATE()) AS DATE) THEN 'yes' ELSE 'no' END;
    UPDATE App_Setting SET SettingValue = 'abc' WHERE SettingCode = 'BusinessUtcOffsetMinutes';
    SET @Txt = @Txt + ' ' + CASE WHEN dbo.fn_BusinessToday() = CAST(DATEADD(MINUTE, 330, GETUTCDATE()) AS DATE) THEN 'yes' ELSE 'no' END;
    UPDATE App_Setting SET SettingValue = '900' WHERE SettingCode = 'BusinessUtcOffsetMinutes';
    SET @Txt = @Txt + ' ' + CASE WHEN dbo.fn_BusinessToday() = CAST(DATEADD(MINUTE, 330, GETUTCDATE()) AS DATE) THEN 'yes' ELSE 'no' END;
    UPDATE App_Setting SET SettingValue = '-300' WHERE SettingCode = 'BusinessUtcOffsetMinutes';
    SET @Txt = @Txt + ' ' + CASE WHEN dbo.fn_BusinessToday() = CAST(DATEADD(MINUTE, -300, GETUTCDATE()) AS DATE) THEN 'yes' ELSE 'no' END;
    DELETE FROM App_Setting WHERE SettingCode = 'BusinessUtcOffsetMinutes';
    SET @Txt = @Txt + ' ' + CASE WHEN dbo.fn_BusinessToday() = CAST(DATEADD(MINUTE, 330, GETUTCDATE()) AS DATE) THEN 'yes' ELSE 'no' END;
    INSERT INTO @T SELECT 'fn_BusinessToday = UTC + offset: 330; "abc" counts as 330; 900 (out of range) as 330; -300 used; no row as 330', 'yes yes yes yes yes', @Txt;
    INSERT INTO App_Setting (SettingCode, SettingValue, [Description]) VALUES ('BusinessUtcOffsetMinutes', '330', 'ZZ65');

    DECLARE @GB TABLE (BusinessToday DATE);
    INSERT INTO @GB EXEC dbo.spr_GetBusinessToday;
    INSERT INTO @T SELECT 'spr_GetBusinessToday returns one row, the same date as fn_BusinessToday', '1 yes',
           CAST((SELECT COUNT(*) FROM @GB) AS VARCHAR(4)) + ' ' + CASE WHEN (SELECT MAX(BusinessToday) FROM @GB) = dbo.fn_BusinessToday() THEN 'yes' ELSE 'no' END;

    ---------------------------------------------------------------------------
    -- 3. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ65', 'ZZ step 65 department', 995, 1, @Now, @Sys);
    SET @D = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 admin', @D, @Desig, NULL, @rAdm, '', 'zz65ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 controller', @D, @Desig, NULL, @rCtl, '', 'zz65ct', 'not-a-login', 1, @Now);
    SET @CT = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 controller off', @D, @Desig, NULL, @rCtl, '', 'zz65ctoff', 'not-a-login', 0, @Now);
    SET @CTOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 manager', @D, @Desig, NULL, @rMgr, '', 'zz65mg', 'not-a-login', 1, @Now);
    SET @MG = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 user', @D, @Desig, @MG, @rUsr, '', 'zz65us', 'not-a-login', 1, @Now);
    SET @US = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 user 2', @D, @Desig, @MG, @rUsr, '', 'zz65us2', 'not-a-login', 1, @Now);
    SET @US2 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ65 management', @D, @Desig, NULL, @rMgmt, '', 'zz65mm', 'not-a-login', 1, @Now);
    SET @MM = SCOPE_IDENTITY();

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z65', 'ZZ step 65 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ65M', 'ZZ65 member', 1, @Now, @Sys);
    SET @Mem = SCOPE_IDENTITY();

    -- Meetings without CreatedOn: the workflow order of step 23 does not apply to them
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('65P', @C, 'ZZ65 test', 'ZZ', @Yesterday, '10:00', @Yesterday, 'Open', 'Open', @Mem);
    SET @MP = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('65T', @C, 'ZZ65 test', 'ZZ', @Today, '10:00', @Today, 'Open', 'Open', @Mem);
    SET @MT = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('65F', @C, 'ZZ65 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open', @Mem);
    SET @MF = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId)
    VALUES ('65N', @C, 'ZZ65 test', 'ZZ', NULL, '10:00', NULL, 'Open', 'Open', @Mem);
    SET @MN = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('65W', @C, 'ZZ65 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @MFin = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('65DP', @C, 'ZZ65 test', 'ZZ', @Yesterday, '10:00', @Yesterday, 'Open', 'Open');
    SET @MDP = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('65DT', @C, 'ZZ65 test', 'ZZ', @Today, '10:00', @Today, 'Open', 'Open');
    SET @MDT = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('65DF', @C, 'ZZ65 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @MDF = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('65DN', @C, 'ZZ65 test', 'ZZ', NULL, '10:00', NULL, 'Open', 'Open');
    SET @MDN = SCOPE_IDENTITY();

    INSERT INTO Meeting_Member (MeetingId, MemberId, MemberTypeId, StatusId, CreatedOn, CreatedBy) VALUES (@MF, @Mem, @MemberType, 1, @Now, @Sys);
    SET @MMRow = SCOPE_IDENTITY();

    -- Agenda items (Short Text as on screen)
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65F-001', @C, @MF, @D, @SubjectTypeId, N'ZZ65 own item', 'Entry', N'ZZ', N'ZZ', N'', 'AC', 'New', @Now, @US, NULL, NULL);
    SET @IUS = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65F-002', @C, @MF, @D, @SubjectTypeId, N'ZZ65 item of user 2', 'Entry', N'ZZ', N'ZZ', N'', 'AC', 'New', @Now, @US2, NULL, NULL);
    SET @IUS2 = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65F-003', @C, @MF, @D, @SubjectTypeId, N'ZZ65 manager approved', 'Entry', N'ZZ', N'ZZ', N'', 'AMA', 'New', @Now, @US, 'Approved', NULL);
    SET @IMA = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65F-004', @C, @MF, @D, @SubjectTypeId, N'ZZ65 controller approved', 'Entry', N'ZZ', N'ZZ', N'', 'ACA', 'New', @Now, @US, 'Approved', 'Approved');
    SET @ICA = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65F-005', @C, @MF, @D, @SubjectTypeId, N'ZZ65 manager rejected', 'Entry', N'ZZ', N'ZZ', N'', 'ACR', 'New', @Now, @US, 'Rejected', 'Rejected');
    SET @IMR = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65P-001', @C, @MP, @D, @SubjectTypeId, N'ZZ65 item of yesterday', 'Entry', N'ZZ', N'ZZ', N'', 'AC', 'New', @Now, @US, NULL, NULL);
    SET @IP = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65N-001', @C, @MN, @D, @SubjectTypeId, N'ZZ65 item without date', 'Entry', N'ZZ', N'ZZ', N'', 'AC', 'New', @Now, @US, NULL, NULL);
    SET @IN = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution, FilePath,
                        AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrApprovedStatus, ControllerApprovedStatus)
    VALUES ('Z65-65T-001', @C, @MT, @D, @SubjectTypeId, N'ZZ65 item of today', 'Entry', N'ZZ', N'ZZ', N'', 'AC', 'New', @Now, @US, NULL, NULL);
    SET @IT = SCOPE_IDENTITY();

    INSERT INTO Minutes (AgendaId, DecisionTypeId, Directions, ActualResolution, StatusId, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES (@IUS2, 3, N' ', N'ZZ', 0, @Now, @Sys, @Now, @Sys);
    SET @Min = SCOPE_IDENTITY();

    INSERT INTO @T SELECT 'Fixture: the ZZ65 Manager is an active Manager of the ZZ65 department (fn_DepartmentManagers)', '1',
           CAST((SELECT COUNT(*) FROM dbo.fn_DepartmentManagers(@D) WHERE UserId = @MG) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 4. fn_ActingUserRefusal
    ---------------------------------------------------------------------------
    SET @Txt = CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(0, 'controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(NULL, 'controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(2147483647, 'controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@CTOFF, 'controller')) AS VARCHAR(4)) + ' | '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@CT, 'controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@CT, 'admin,controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@US, 'controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@MM, 'admin,controller')) AS VARCHAR(4)) + ' | '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@Sys, 'admin,controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@Sys, 'controller')) AS VARCHAR(4)) + ' '
             + CAST((SELECT Reason FROM dbo.fn_ActingUserRefusal(@Sys, 'manager,user')) AS VARCHAR(4));
    INSERT INTO @T SELECT 'fn_ActingUserRefusal: 0, NULL, unknown, inactive -> 8 | Controller allowed, User 38, Management 38 | system account: Admin pages 0, Controller 38, Manager/User 38',
           '8 8 8 8 | 0 0 38 38 | 0 38 38', @Txt;

    INSERT INTO @T SELECT 'Notice rule (C# uses the same date): open for 65P / 65T / 65F / 65N (date on or after the business date, or no date)', 'no yes yes yes',
           (SELECT CASE WHEN MeetingDate IS NULL OR CAST(MeetingDate AS DATE) >= dbo.fn_BusinessToday() THEN 'yes' ELSE 'no' END FROM Meeting WHERE MeetingId = @MP) + ' '
         + (SELECT CASE WHEN MeetingDate IS NULL OR CAST(MeetingDate AS DATE) >= dbo.fn_BusinessToday() THEN 'yes' ELSE 'no' END FROM Meeting WHERE MeetingId = @MT) + ' '
         + (SELECT CASE WHEN MeetingDate IS NULL OR CAST(MeetingDate AS DATE) >= dbo.fn_BusinessToday() THEN 'yes' ELSE 'no' END FROM Meeting WHERE MeetingId = @MF) + ' '
         + (SELECT CASE WHEN MeetingDate IS NULL OR CAST(MeetingDate AS DATE) >= dbo.fn_BusinessToday() THEN 'yes' ELSE 'no' END FROM Meeting WHERE MeetingId = @MN);

    ---------------------------------------------------------------------------
    -- 5. Controller procedures (Agenda Finalization, Minutes Finalization and Confirmation, Update Minutes)
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC spr_AgendaFinalizeByMeetingId @MeetingId = ' + CAST(@MFin AS NVARCHAR(12)) + N', @ActingUserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @Sys, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Finalization, meeting 65W: no user, inactive Controller, system account, Manager',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged', @Txt;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT;
    INSERT INTO @T SELECT 'Agenda Finalization, meeting 65W: the Controller', 'Result 1, Reason 0; changed', @Out;

    SET @Sql = N'EXEC spr_MinutesFinalizeByMeetingId @MeetingId = ' + CAST(@MFin AS NVARCHAR(12)) + N', @UserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @Sys, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Minutes Finalization, meeting 65W: no user, inactive Controller, system account; then the Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;

    SET @Sql = N'EXEC spr_MinutesConfirmByMeetingId @MeetingId = ' + CAST(@MFin AS NVARCHAR(12)) + N', @UserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Minutes Confirmation, meeting 65W: no user, inactive Controller, User; then the Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;

    SET @Sql = N'EXEC spr_UpdateMinutes @Code = ''Directions'', @MinutesId = ' + CAST(@Min AS NVARCHAR(12))
             + N', @DecisionTypeId = 3, @Directions = N''ZZ65 directions'', @ActualResolution = N'''', @ShortText = N'''', @CreatedBy = 0, @UpdatedBy = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @Sys, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Update Minutes (Directions), item "ZZ65 item of user 2": no user, inactive Controller, system account, User; then the Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;

    SET @Sql = N'EXEC spr_UpdateAgendaShortText @AgendaId = ' + CAST(@IUS2 AS NVARCHAR(12)) + N', @ShortText = N''ZZ65 item of user 2 (edited)'', @UpdatedBy = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Update Minutes (Short Text), item "ZZ65 item of user 2": no user, inactive Controller, Manager; then the Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;
    UPDATE Agenda SET ShortText = N'ZZ65 item of user 2' WHERE AgendaId = @IUS2;

    ---------------------------------------------------------------------------
    -- 6. Admin or Controller procedures (Meeting Master, Meeting Member, Attendance)
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC #ZZ65_Meeting ''Save'', 0, ''65S'', ' + CAST(@C AS NVARCHAR(12)) + N', ''' + CONVERT(NVARCHAR(10), @Tomorrow, 120)
             + N''', ''' + CONVERT(NVARCHAR(10), @Tomorrow, 120) + N''', ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MM, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Master, new meeting 65S (tomorrow): no user, inactive Controller, Manager, Management',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged', @Txt;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @AD, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @Sys, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    IF (@Step67 = 1)
    BEGIN
        EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    END
    INSERT INTO @T SELECT CASE WHEN @Step67 = 1 THEN 'Meeting Master, new meeting 65S: the Admin; the system account (refused since step 67); then the Controller'
                               ELSE 'Meeting Master, new meeting 65S: the Admin; the system account (Admin role, as the page allows)' END,
           CASE WHEN @Step67 = 1 THEN 'Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed'
                ELSE 'Result 1, Reason 0; changed | Result 1, Reason 0; changed' END, @Txt;

    SET @Sql = N'EXEC #ZZ65_Meeting ''Update'', ' + CAST(@MP AS NVARCHAR(12)) + N', ''65P'', ' + CAST(@C AS NVARCHAR(12)) + N', '''
             + CONVERT(NVARCHAR(10), @Yesterday, 120) + N''', ''' + CONVERT(NVARCHAR(10), @Yesterday, 120) + N''', ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Meeting ''Update'', ' + CAST(@MT AS NVARCHAR(12)) + N', ''65T'', ' + CAST(@C AS NVARCHAR(12)) + N', '''
             + CONVERT(NVARCHAR(10), @Today, 120) + N''', ''' + CONVERT(NVARCHAR(10), @Today, 120) + N''', ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Meeting ''Update'', ' + CAST(@MF AS NVARCHAR(12)) + N', ''65F'', ' + CAST(@C AS NVARCHAR(12)) + N', '''
             + CONVERT(NVARCHAR(10), @Tomorrow, 120) + N''', ''' + CONVERT(NVARCHAR(10), @Tomorrow, 120) + N''', ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Master, Update by the Controller: 65P (yesterday) refused (Reason 20); 65T (today) and 65F (tomorrow) saved',
           'Result 0, Reason 20; unchanged | Result 1, Reason 0; changed | Result 1, Reason 0; changed', @Txt;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Master, Update of 65F: Manager, no user', 'Result 0, Reason 38; unchanged | Result 0, Reason 8; unchanged', @Txt;

    SET @Sql = N'EXEC #ZZ65_Meeting ''Update'', ' + CAST(@MN AS NVARCHAR(12)) + N', ''65N'', ' + CAST(@C AS NVARCHAR(12)) + N', NULL, NULL, ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Meeting ''Update'', ' + CAST(@MN AS NVARCHAR(12)) + N', ''65N'', ' + CAST(@C AS NVARCHAR(12)) + N', '''
             + CONVERT(NVARCHAR(10), @Tomorrow, 120) + N''', ''' + CONVERT(NVARCHAR(10), @Tomorrow, 120) + N''', ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Master, 65N (no date) stays open: saved again without a date refused (Reason 16 Missing); with a date tomorrow saved',
           'Result 0, Reason 16, Missing; unchanged | Result 1, Reason 0; changed', @Txt;
    UPDATE Meeting SET MeetingDate = NULL, AgendaSubmissionDate = NULL WHERE MeetingId = @MN;

    SET @Sql = N'EXEC spr_DeleteMeetingByMeetingId @MeetingId = ' + CAST(@MDF AS NVARCHAR(12)) + N', @ActingUserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @AD, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    IF (@Step67 = 1)
    BEGIN
        EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    END
    INSERT INTO @T SELECT CASE WHEN @Step67 = 1 THEN 'Meeting Master, Delete of 65DF (tomorrow): no user, inactive Controller, User; the Admin (refused since step 67); then the Controller'
                               ELSE 'Meeting Master, Delete of 65DF (tomorrow): no user, inactive Controller, User; then the Admin' END,
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | '
           + CASE WHEN @Step67 = 1 THEN 'Result 0, Reason 38; unchanged | Result 1, Reason 0; changed' ELSE 'Result 1, Reason 0; changed' END, @Txt;
    SET @Sql = N'EXEC spr_DeleteMeetingByMeetingId @MeetingId = ' + CAST(@MDP AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC spr_DeleteMeetingByMeetingId @MeetingId = ' + CAST(@MDT AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC spr_DeleteMeetingByMeetingId @MeetingId = ' + CAST(@MDN AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Master, Delete by the Controller: 65DP (yesterday) refused (Reason 20); 65DT (today) and 65DN (no date) deleted',
           'Result 0, Reason 20; unchanged | Result 1, Reason 0; changed | Result 1, Reason 0; changed', @Txt;

    SET @Sql = N'EXEC spr_AddEditMeetingMember @Code = ''Save'', @MeetingMemberId = 0, @MeetingId = ' + CAST(@MT AS NVARCHAR(12))
             + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @MemberTypeId = ' + CAST(@MemberType AS NVARCHAR(12))
             + N', @StatusId = 1, @CreatedOn = NULL, @UpdatedOn = NULL, @UpdatedBy = 0, @CreatedBy = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Member, tag ZZ65 member to 65T: no user, inactive Controller, User; then the Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;
    SET @Sql = N'EXEC spr_AddEditMeetingMember @Code = ''Update'', @MeetingMemberId = ' + CAST(@MMRow AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MF AS NVARCHAR(12))
             + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @MemberTypeId = ' + CAST(@MemberType AS NVARCHAR(12))
             + N', @StatusId = 1, @CreatedOn = NULL, @CreatedBy = 0, @UpdatedOn = NULL, @UpdatedBy = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @AD, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    IF (@Step67 = 1)
    BEGIN
        EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    END
    INSERT INTO @T SELECT CASE WHEN @Step67 = 1 THEN 'Meeting Member, edit the ZZ65 member of 65F: Manager; the Admin (refused since step 67); then the Controller'
                               ELSE 'Meeting Member, edit the ZZ65 member of 65F: Manager; then the Admin' END,
           'Result 0, Reason 38; unchanged | '
           + CASE WHEN @Step67 = 1 THEN 'Result 0, Reason 38; unchanged | Result 1, Reason 0; changed' ELSE 'Result 1, Reason 0; changed' END, @Txt;

    SET @Sql = N'EXEC spr_DeleteMeetingMemberByMeetingMemberId @MeetingMemberId = ' + CAST(@MMRow AS NVARCHAR(12)) + N', @ActingUserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Meeting Member, untag the ZZ65 member of 65F: no user, User; then the Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;

    SET @Sql = N'EXEC spr_UpdateMeetingChairman @MeetingId = ' + CAST(@MT AS NVARCHAR(12)) + N', @CommitteeId = ' + CAST(@C AS NVARCHAR(12))
             + N', @ChairmanNameId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @ActingUserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Attendance, chairman of 65T: no user, inactive Controller, User (nothing written)',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged', @Txt;
    UPDATE Meeting SET ChairmanNameId = NULL WHERE MeetingId = @MT;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Out;
    UPDATE Meeting SET ChairmanNameId = @Mem WHERE MeetingId = @MT;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @AD, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    IF (@Step67 = 1)
    BEGIN
        EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    END
    INSERT INTO @T SELECT CASE WHEN @Step67 = 1 THEN 'Attendance, chairman of 65T: Manager (chairman not set, still not set); the Admin (refused since step 67); the Controller (same chairman, saved)'
                               ELSE 'Attendance, chairman of 65T: Manager (chairman not set, still not set); the Admin (same chairman, saved)' END,
           'Result 0, Reason 38; unchanged | '
           + CASE WHEN @Step67 = 1 THEN 'Result 0, Reason 38; unchanged | Result 1, Reason 0; unchanged' ELSE 'Result 1, Reason 0; unchanged' END, @Txt;

    SET @Sql = N'EXEC spr_UpdateAttendance @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MT AS NVARCHAR(12))
             + N', @MemberOf = ''M'', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @Attendance = ''P'', @UpdatedBy = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Attendance, ZZ65 member present at 65T: no user, inactive Controller, Manager; then the Controller (Reason and ReasonDetail in the row)',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 1, Reason 0; changed', @Txt;
    SET @Sql = N'EXEC spr_UpdateAttendance @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MF AS NVARCHAR(12))
             + N', @MemberOf = ''M'', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @Attendance = ''P'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT;
    INSERT INTO @T SELECT 'Attendance at 65F (tomorrow) by the Controller: refused as before (Result 0, Reason 0)', 'Result 0, Reason 0; unchanged', @Out;

    ---------------------------------------------------------------------------
    -- 7. Agenda Entry list (Manager and User)
    ---------------------------------------------------------------------------
    DELETE FROM #GA; INSERT INTO #GA EXEC spr_GetAgendaByMeetingIdDeptId @MeetingId = @MF, @UserId = @US; SET @Txt = CAST((SELECT COUNT(*) FROM #GA) AS VARCHAR(4));
    DELETE FROM #GA; INSERT INTO #GA EXEC spr_GetAgendaByMeetingIdDeptId @MeetingId = @MF, @UserId = @MG; SET @Txt = @Txt + ' ' + CAST((SELECT COUNT(*) FROM #GA) AS VARCHAR(4));
    DELETE FROM #GA; INSERT INTO #GA EXEC spr_GetAgendaByMeetingIdDeptId @MeetingId = @MF, @UserId = @CT; SET @Txt = @Txt + ' ' + CAST((SELECT COUNT(*) FROM #GA) AS VARCHAR(4));
    DELETE FROM #GA; INSERT INTO #GA EXEC spr_GetAgendaByMeetingIdDeptId @MeetingId = @MF, @UserId = @Sys; SET @Txt = @Txt + ' ' + CAST((SELECT COUNT(*) FROM #GA) AS VARCHAR(4));
    DELETE FROM #GA; INSERT INTO #GA EXEC spr_GetAgendaByMeetingIdDeptId @MeetingId = @MF, @UserId = 0; SET @Txt = @Txt + ' ' + CAST((SELECT COUNT(*) FROM #GA) AS VARCHAR(4));
    UPDATE Users SET AccountStatus = 0 WHERE UserId = @US;
    DELETE FROM #GA; INSERT INTO #GA EXEC spr_GetAgendaByMeetingIdDeptId @MeetingId = @MF, @UserId = @US; SET @Txt = @Txt + ' ' + CAST((SELECT COUNT(*) FROM #GA) AS VARCHAR(4));
    UPDATE Users SET AccountStatus = 1 WHERE UserId = @US;
    INSERT INTO @T SELECT 'Agenda Entry list of 65F (rows): User (own 4), Manager (department 5), Controller, system account, no user, the User made inactive', '4 5 0 0 0 0', @Txt;

    ---------------------------------------------------------------------------
    -- 8. Agenda Entry, User (spr_AddEditAgenda)
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Save'', 0, ' + CAST(@MF AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry (User procedure), new item on 65F: no user, inactive Controller, Manager, Controller',
           'Result 0, Reason 8; unchanged | Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged', @Txt;

    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Save'', 0, ' + CAST(@MP AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 new''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Save'', 0, ' + CAST(@MT AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 new''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Save'', 0, ' + CAST(@MF AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 new''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Save'', 0, ' + CAST(@MN AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 new''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, the User''s new item on 65P (yesterday), 65T (today), 65F (tomorrow), 65N (no date)',
           'Result 0, Reason 20; unchanged | Result 1, Reason 0; changed | Result 1, Reason 0; changed | Result 1, Reason 0; changed', @Txt;

    SET @Txt = '';
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IUS2 AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IMA AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@ICA AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IMR AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, User Update: "item of user 2" (not his, 40); "manager approved", "controller approved", "manager rejected" (39)',
           'Result 0, Reason 40; unchanged | Result 0, Reason 39, Manager:Approved; unchanged | Result 0, Reason 39, Controller:Approved; unchanged | Result 0, Reason 39, Manager:Rejected; unchanged', @Txt;

    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IP AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IT AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 item of today (edited)''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IUS AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 own item (edited)''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgenda'', ''Update'', ' + CAST(@IN AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@US AS NVARCHAR(12)) + N', N''ZZ65 item without date (edited)''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, User Update of his own items: yesterday (20), today, tomorrow, no date (saved)',
           'Result 0, Reason 20; unchanged | Result 1, Reason 0; changed | Result 1, Reason 0; changed | Result 1, Reason 0; changed', @Txt;

    ---------------------------------------------------------------------------
    -- 9. Agenda Entry, Manager (spr_AddEditAgendaByManager)
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByManager'', ''Save'', 0, ' + CAST(@MF AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByManager'', ''Save'', 0, ' + CAST(@MP AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@MG AS NVARCHAR(12)) + N', N''ZZ65 new''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry (Manager procedure), new item: User, no user (refused); the Manager on 65F (saved), on 65P (yesterday, 20)',
           'Result 0, Reason 38; unchanged | Result 0, Reason 8; unchanged | Result 1, Reason 0; changed | Result 0, Reason 20; unchanged', @Txt;

    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByManager'', ''Update'', ' + CAST(@ICA AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@MG AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByManager'', ''Update'', ' + CAST(@IMR AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@MG AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByManager'', ''Update'', ' + CAST(@IP AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@MG AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByManager'', ''Update'', ' + CAST(@IMA AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@MG AS NVARCHAR(12)) + N', N''ZZ65 manager approved (edited)''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, Manager Update: "controller approved" (39), "manager rejected" (39), "item of yesterday" (20), "manager approved" (the Controller has not decided: saved)',
           'Result 0, Reason 39, Controller:Approved; unchanged | Result 0, Reason 39, Manager:Rejected; unchanged | Result 0, Reason 20; unchanged | Result 1, Reason 0; changed', @Txt;

    ---------------------------------------------------------------------------
    -- 10. Agenda Entry, Controller (spr_AddEditAgendaByController) and delete
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByController'', ''Save'', 0, ' + CAST(@MF AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @Sys, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CTOFF, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @CT, @Suffix = N', N''ZZ65 new''', @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByController'', ''Save'', 0, ' + CAST(@MP AS NVARCHAR(12)) + N', ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@CT AS NVARCHAR(12)) + N', N''ZZ65 new''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry (Controller procedure), new item: Manager, system account, inactive Controller (refused); the Controller on 65F (saved), on 65P (20)',
           'Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged | Result 0, Reason 8; unchanged | Result 1, Reason 0; changed | Result 0, Reason 20; unchanged', @Txt;

    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByController'', ''Update'', ' + CAST(@ICA AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@CT AS NVARCHAR(12)) + N', N''ZZ65 controller approved (edited)''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByController'', ''Update'', ' + CAST(@IUS2 AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@CT AS NVARCHAR(12)) + N', N''ZZ65 item of user 2 (edited)''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC #ZZ65_Agenda ''spr_AddEditAgendaByController'', ''Update'', ' + CAST(@IP AS NVARCHAR(12)) + N', 0, ' + CAST(@D AS NVARCHAR(12)) + N', ' + CAST(@CT AS NVARCHAR(12)) + N', N''ZZ65 x''';
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, Controller Update: "controller approved" and another user''s item (no owner or status rule: saved); "item of yesterday" (20)',
           'Result 1, Reason 0; changed | Result 1, Reason 0; changed | Result 0, Reason 20; unchanged', @Txt;

    SET @Sql = N'EXEC spr_DeleteAgendaByAgendaId @AgendaId = ' + CAST(@IT AS NVARCHAR(12)) + N', @ActingUserId = ';
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = 0, @Out = @Out OUTPUT; SET @Txt = @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @MG, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    EXEC #ZZ65_Call @Sql = @Sql, @Actor = @US, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, Delete "item of today": no user, Manager, User',
           'Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged | Result 0, Reason 38; unchanged', @Txt;
    SET @Sql = N'EXEC spr_DeleteAgendaByAgendaId @AgendaId = ' + CAST(@IP AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Out;
    SET @Sql = N'EXEC spr_DeleteAgendaByAgendaId @AgendaId = ' + CAST(@IT AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC spr_DeleteAgendaByAgendaId @AgendaId = ' + CAST(@IN AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ65_Call @Sql = @Sql, @Out = @Out OUTPUT; SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Agenda Entry, Delete by the Controller: "item of yesterday" (20); "item of today" and "item without date" (deleted)',
           'Result 0, Reason 20; unchanged | Result 1, Reason 0; changed | Result 1, Reason 0; changed', @Txt;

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
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users
UNION ALL
SELECT 'App_Setting', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(SettingCode, SettingValue)), 0) AS VARCHAR(12)) FROM App_Setting;
DECLARE @S1 VARCHAR(600);
EXEC #ZZ65_Snap @S1 OUTPUT;
INSERT INTO @After VALUES ('Meeting, members, attendance, agenda, minutes, action items, alerts, audit', @S1);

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
SELECT 'After the test: no ZZ65 user, department, committee, member, meeting or agenda item left', '0 0 0 0 0 0',
       CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz65%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode = 'ZZ65') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode = 'Z65') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Member WHERE MemberCode = 'ZZ65M') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Meeting WHERE Place = 'ZZ65 test') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Agenda WHERE ShortText LIKE N'ZZ65%') AS VARCHAR(12));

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
DROP TABLE #GA;
GO

SET NOEXEC OFF;
GO

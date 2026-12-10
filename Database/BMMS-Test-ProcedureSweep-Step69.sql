/* ============================================================================
   BMMS - Tests for BMMS-Fix-ProcedureSweep-Step69.sql (step 69, step PS1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-ProcedureSweep-Step69.sql, on the
   TEST COPY (BMMS_Test), in a NEW query window. It stops if step 69 is not
   installed, and on a database named BMMS.

   Part 1, read only: the marker ProcedureSweep-Step69 on the 10
   procedures; the earlier markers kept; one role line per checked
   procedure with the roles of its pages, read by one fn_ActingUserRefusal
   call; the acting user parameter without a default; the subject number
   without any of them (owner decision D7 revised: covered by the approval),
   with its two parameters, the meeting row lock and the item rule;
   spr_RemoveAlertForUser without its OUTPUT parameters; the old @User_Id
   and @Mail_Send_By gone; no THROW, TRY_CONVERT, IIF, CONCAT, FORMAT or
   OFFSET.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ69): an Admin, an inactive Admin, a Controller, an inactive
   Controller, a Manager, a User, a Management user and an Executive, the
   protected system account, user id 0, NULL and an unknown id; a meeting
   with an item approved by the Controller, one approved by the Manager
   only, and alerts. For each of the 9 checked procedures, called directly
   as the page calls it:
     * the five writes: refused with Reason 8 (inactive, 0, NULL, unknown)
       or 38 (a role the procedure's pages do not allow; the system account
       counts as the Admin), and nothing written (agenda, meetings, alerts
       and the three audit tables compared before and after each call);
       allowed for each role of its pages, Result 1 and a change;
     * the four reads: no rows for a refused user, rows for an allowed one;
     * another user's row, or a row that does not exist, is "not found"
       (Reason 4) and nothing is written.
   The subject number: a Manager-only approval numbers nothing; the
   Controller's approval numbers once (a second call keeps the number); a
   meeting that does not exist writes nothing.
   Afterwards: the tables as before, no ZZ69 row left, every identity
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SaveSendMail')), '') NOT LIKE '%ProcedureSweep-Step69%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_RemoveAlertForUser')), '') NOT LIKE '%ProcedureSweep-Step69%')
BEGIN
    RAISERROR('Step 69 is not installed in "%s". Run BMMS-Fix-ProcedureSweep-Step69.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
IF OBJECT_ID('tempdb..#Route') IS NOT NULL DROP TABLE #Route;
IF OBJECT_ID('tempdb..#AT') IS NOT NULL DROP TABLE #AT;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(600));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
CREATE TABLE #Mail (EmailId NVARCHAR(400));
CREATE TABLE #Route (Route NVARCHAR(MAX), ManagerName NVARCHAR(MAX), ActiveControllers NVARCHAR(MAX), EmailId NVARCHAR(MAX),
                     DepartmentManagers NVARCHAR(MAX), RouteNote NVARCHAR(MAX), DepartmentName NVARCHAR(MAX));
CREATE TABLE #AT (C1 NVARCHAR(MAX), C2 NVARCHAR(MAX), C3 NVARCHAR(MAX), C4 NVARCHAR(MAX), C5 NVARCHAR(MAX), C6 NVARCHAR(MAX),
                  C7 NVARCHAR(MAX), C8 NVARCHAR(MAX), C9 NVARCHAR(MAX), C10 NVARCHAR(MAX), C11 NVARCHAR(MAX));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- The tables the 6 write procedures write, as one string (count and checksum per table)
CREATE PROCEDURE #ZZ69_Snap
    @S VARCHAR(600) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = 'Ag ' + CAST((SELECT COUNT(*) FROM Agenda) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Agenda) AS VARCHAR(12))
           + '|Mtg ' + CAST((SELECT COUNT(*) FROM Meeting) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting) AS VARCHAR(12))
           + '|AM ' + CAST((SELECT COUNT(*) FROM Alert_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_Master) AS VARCHAR(12))
           + '|AU ' + CAST((SELECT COUNT(*) FROM Alert_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_User_Map) AS VARCHAR(12))
           -- plain sums too: CHECKSUM_AGG is an XOR, so two rows changed the same way would cancel out
           + ' ' + CAST((SELECT ISNULL(SUM(CAST(ReadStatus AS BIGINT)), 0) FROM Alert_User_Map) AS VARCHAR(20))
           + ' ' + CAST((SELECT ISNULL(SUM(CAST(StatusId AS BIGINT)), 0) FROM Alert_User_Map) AS VARCHAR(20))
           + '|Bak ' + CAST((SELECT COUNT(*) FROM Audit_Trail_SqlBackup) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Audit_Trail_SqlBackup) AS VARCHAR(12))
           + '|Mail ' + CAST((SELECT COUNT(*) FROM Audit_Trail_SendMail) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Audit_Trail_SendMail) AS VARCHAR(12))
           + '|ATM ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Audit_Trail_Master) AS VARCHAR(12));
END
GO

-- One write call: 'Result r, Reason x; unchanged' or '...; changed'
CREATE PROCEDURE #ZZ69_Call
    @Sql NVARCHAR(MAX), @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @S1 VARCHAR(600), @S2 VARCHAR(600);
    EXEC #ZZ69_Snap @S1 OUTPUT;
    DELETE FROM #R;
    INSERT INTO #R (Result, Reason, ReasonDetail) EXEC sp_executesql @Sql;
    EXEC #ZZ69_Snap @S2 OUTPUT;
    SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                              + CASE WHEN ISNULL(ReasonDetail, N'') = N'' THEN '' ELSE ', ' + CAST(ReasonDetail AS VARCHAR(100)) END
                       FROM #R), 'no row')
             + CASE WHEN (SELECT COUNT(*) FROM #R) > 1 THEN ' (more than one row)' ELSE '' END
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

-- One read call (its Sql fills #Mail, #Route or #AT): 'rows; unchanged' or 'no rows; ...'
CREATE PROCEDURE #ZZ69_Read
    @Sql NVARCHAR(MAX), @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @S1 VARCHAR(600), @S2 VARCHAR(600);
    EXEC #ZZ69_Snap @S1 OUTPUT;
    DELETE FROM #Mail; DELETE FROM #Route; DELETE FROM #AT;
    EXEC sp_executesql @Sql;
    EXEC #ZZ69_Snap @S2 OUTPUT;
    SET @Out = CASE WHEN EXISTS (SELECT 1 FROM #Mail) OR EXISTS (SELECT 1 FROM #Route) OR EXISTS (SELECT 1 FROM #AT) THEN 'rows' ELSE 'no rows' END
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
DECLARE @S0 VARCHAR(600);
EXEC #ZZ69_Snap @S0 OUTPUT;
INSERT INTO #Before (Name, Value) VALUES ('Agenda, meetings, alerts, backup log, mail log, audit trail', @S0);
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
DECLARE @Out VARCHAR(400), @Txt VARCHAR(1000), @Sql NVARCHAR(MAX), @n INT, @m INT, @Bad VARCHAR(1000);
DECLARE @Now DATETIME = GETDATE();
DECLARE @BT DATE = dbo.fn_BusinessToday();
DECLARE @Today DATETIME = CAST(@BT AS DATETIME);
DECLARE @Tomorrow DATETIME = DATEADD(DAY, 1, CAST(@BT AS DATETIME));
DECLARE @TodayTxt NVARCHAR(8) = CONVERT(NVARCHAR(8), @Now, 112);
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @rMgr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'manager');
DECLARE @rUsr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @rMgmt INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'mgmt');
DECLARE @rExe INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'executive');
DECLARE @D INT, @AD INT, @ADOFF INT, @CT INT, @CTOFF INT, @MG INT, @US INT, @MM INT, @EX INT, @Unknown INT;
DECLARE @C INT, @MT INT, @AG INT, @AG2 INT, @AlA INT, @AlB INT, @AlC INT, @AlD INT, @UsRowD INT, @Id INT, @k INT, @Target INT, @Seq INT;
DECLARE @Case VARCHAR(200), @Kind CHAR(1), @Tmpl NVARCHAR(MAX), @Allowed VARCHAR(100), @OwnRow BIT;
DECLARE @Label VARCHAR(40), @Role VARCHAR(20), @Active BIT, @Exp VARCHAR(400), @Fails VARCHAR(1000), @AFails VARCHAR(1000);
DECLARE @Cases TABLE (Ord INT, Name VARCHAR(200), Kind CHAR(1), Tmpl NVARCHAR(MAX), Allowed VARCHAR(100), OwnRow BIT);
DECLARE @Actors TABLE (Ord INT, Label VARCHAR(40), ActorId INT NULL, RoleCode VARCHAR(20), Active BIT);

IF (@Sys IS NULL OR @Desig IS NULL OR @SubjectTypeId IS NULL OR @rAdm IS NULL OR @rCtl IS NULL OR @rMgr IS NULL OR @rUsr IS NULL
    OR @rMgmt IS NULL OR @rExe IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, a subject type and the six roles', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name + '(' + o.Phrase + ')'
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId', 'ProcedureSweep-Step69'), ('spr_UpdateAlertByMeetingId', 'ProcedureSweep-Step69'),
             ('spr_AddEditAuditTrailSqlBackup', 'ProcedureSweep-Step69'), ('spr_UpdateAlertByUserId', 'ProcedureSweep-Step69'),
             ('spr_RemoveAlertForUser', 'DashboardAlerts-Step43'), ('spr_SaveSendMail', 'ProcedureSweep-Step69'),
             ('spr_GetAuditTrailMasterByUserId', 'ProcedureSweep-Step69'),
             ('spr_GetAlertMailId', 'DepartmentApprovers-Step53'), ('spr_GetAlertMailId', 'DashboardAlerts-Step43'),
             ('spr_GetAlertMailId', 'SystemAccount3-Step18'),
             ('spr_GetAgendaCreationMailId', 'DepartmentApprovers-Step53'), ('spr_GetAgendaCreationMailId', 'AgendaRouting-Step20'),
             ('spr_GetAgendaUpdateMailId', 'UpdateMail-Step37'), ('spr_GetAgendaUpdateMailId', 'DepartmentApprovers-Step53'),
             ('spr_GetAgendaUpdateMailId', 'DashboardAlerts-Step43')) o(Name, Phrase)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%ProcedureSweep-Step69%'
   OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%' + o.Phrase + '%';
INSERT INTO @T SELECT 'Marker ProcedureSweep-Step69 on the 10 procedures; each keeps the markers of its earlier steps',
       'none missing', ISNULL('missing: ' + @Bad, 'none missing');

-- One role line per procedure, the roles of its pages (PageAccess.xml after step RA2), read by one fn_ActingUserRefusal call
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_UpdateAlertByMeetingId', 'controller'),
             ('spr_AddEditAuditTrailSqlBackup', 'admin'), ('spr_UpdateAlertByUserId', 'admin,controller,manager,user,mgmt,executive'),
             ('spr_RemoveAlertForUser', 'admin,controller,manager,user,mgmt,executive'), ('spr_SaveSendMail', 'admin,controller,manager,user,mgmt,executive'),
             ('spr_GetAuditTrailMasterByUserId', 'admin'), ('spr_GetAlertMailId', 'admin,controller,manager,user,mgmt,executive'),
             ('spr_GetAgendaCreationMailId', 'controller,manager,user'), ('spr_GetAgendaUpdateMailId', 'controller,manager,user')) o(Name, Roles)
CROSS APPLY (SELECT ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def) d
WHERE d.Def NOT LIKE '%DECLARE @AllowedRoles VARCHAR(100) = ''' + o.Roles + ''';%'
   OR (LEN(d.Def) - LEN(REPLACE(d.Def, 'DECLARE @AllowedRoles', ''))) / LEN('DECLARE @AllowedRoles') <> 1
   OR d.Def NOT LIKE '%fn_ActingUserRefusal(@%, @AllowedRoles)%';
INSERT INTO @T SELECT 'One role line per procedure with the roles of its pages, read by fn_ActingUserRefusal (the nine checked procedures)',
       'none wrong', ISNULL('wrong: ' + @Bad, 'none wrong');

-- The acting user parameter has no default (the text after the parameter name is not "INT =")
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_UpdateAlertByMeetingId', '@ActingUserId'),
             ('spr_AddEditAuditTrailSqlBackup', '@ActingUserId'), ('spr_UpdateAlertByUserId', '@ActingUserId'),
             ('spr_RemoveAlertForUser', '@ActingUserId'), ('spr_SaveSendMail', '@ActingUserId'),
             ('spr_GetAuditTrailMasterByUserId', '@ActingUserId'), ('spr_GetAlertMailId', '@UserId'),
             ('spr_GetAgendaCreationMailId', '@UserId'), ('spr_GetAgendaUpdateMailId', '@ActingUserId')) o(Name, Param)
CROSS APPLY (SELECT ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def) d
WHERE NOT EXISTS (SELECT 1 FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.' + o.Name) AND p.name = o.Param AND p.is_output = 0)
   OR d.Def LIKE '%' + o.Param + ' INT =%' OR d.Def LIKE '%' + o.Param + ' INT=%';
INSERT INTO @T SELECT 'The acting user parameter is there, not OUTPUT, and has no default (@UserId in the two mail reads that already took the session user)',
       'none wrong', ISNULL('wrong: ' + @Bad, 'none wrong');

-- Owner decision D7 revised: the subject number is covered by the approval: its two parameters as before step 69,
-- no acting-user check, no result row; the meeting row is locked and an item that has its number keeps it
INSERT INTO @T SELECT 'spr_GenerateSubjectNoByMeetingId (D7): parameters @MeetingId, @AgendaId only; no role line, no fn_ActingUserRefusal, no result row; meeting row UPDLOCK; only an item without a Subject No',
       '2 0 0 0 1 1',
       CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')
             AND name IN ('@MeetingId', '@AgendaId') AND is_output = 0) + (SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')
             AND name NOT IN ('@MeetingId', '@AgendaId')) * 10 AS VARCHAR(4)) + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')) LIKE '%@AllowedRoles%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')) LIKE '%fn_ActingUserRefusal%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')) LIKE '%AS Result%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')) LIKE '%FROM Meeting WITH (UPDLOCK, HOLDLOCK)%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GenerateSubjectNoByMeetingId')) LIKE '%AND ISNULL(SubjectNo, 0) = 0%' THEN '1' ELSE '0' END;

INSERT INTO @T SELECT 'spr_RemoveAlertForUser: two parameters, none OUTPUT (the result row replaces @Result and @Reason)', '2 0',
       CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_RemoveAlertForUser')) AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_RemoveAlertForUser') AND is_output = 1) AS VARCHAR(4));

INSERT INTO @T SELECT 'The old acting parameters are gone: @User_Id (backup log), @Mail_Send_By (mail log), @UserId (alert read)', '0 0 0',
       CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_AddEditAuditTrailSqlBackup') AND name = '@User_Id') AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_SaveSendMail') AND name = '@Mail_Send_By') AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_UpdateAlertByUserId') AND name = '@UserId') AS VARCHAR(4));

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId'), ('spr_UpdateAlertByMeetingId'), ('spr_AddEditAuditTrailSqlBackup'),
             ('spr_UpdateAlertByUserId'), ('spr_RemoveAlertForUser'), ('spr_SaveSendMail'), ('spr_GetAuditTrailMasterByUserId'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaCreationMailId'), ('spr_GetAgendaUpdateMailId')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%THROW%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %';
INSERT INTO @T SELECT 'No THROW, TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET in the 10 procedures', 'none', ISNULL(@Bad, 'none');

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ69', 'ZZ step 69 department', 993, 1, @Now, @Sys);
    SET @D = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 admin', @D, @Desig, NULL, @rAdm, 'zz69ad@example.invalid', 'zz69ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 admin off', @D, @Desig, NULL, @rAdm, '', 'zz69adoff', 'not-a-login', 0, @Now);
    SET @ADOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 controller', @D, @Desig, NULL, @rCtl, 'zz69ct@example.invalid', 'zz69ct', 'not-a-login', 1, @Now);
    SET @CT = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 controller off', @D, @Desig, NULL, @rCtl, '', 'zz69ctoff', 'not-a-login', 0, @Now);
    SET @CTOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 manager', @D, @Desig, NULL, @rMgr, 'zz69mg@example.invalid', 'zz69mg', 'not-a-login', 1, @Now);
    SET @MG = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 user', @D, @Desig, @MG, @rUsr, 'zz69us@example.invalid', 'zz69us', 'not-a-login', 1, @Now);
    SET @US = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 management', @D, @Desig, NULL, @rMgmt, '', 'zz69mm', 'not-a-login', 1, @Now);
    SET @MM = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ69 executive', @D, @Desig, NULL, @rExe, '', 'zz69ex', 'not-a-login', 1, @Now);
    SET @EX = SCOPE_IDENTITY();
    SET @Unknown = (SELECT MAX(UserId) FROM Users) + 1000;

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z69', 'ZZ step 69 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('69F', @C, 'ZZ69 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @MT = SCOPE_IDENTITY();

    -- One agenda item approved by the Controller (the subject number procedure numbers it), and one approved by the
    -- Manager only (it numbers nothing)
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaStatusCode, CurrentStatus,
                        ControllerApprovedStatus, CreatedOn, CreatedBy)
    VALUES ('Z69-00001-001', @C, @MT, @D, @SubjectTypeId, 'ZZ69 item', 'Entry', 'ACA', 'Approved', 'Approved', @Now, @US);
    SET @AG = SCOPE_IDENTITY();
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaStatusCode, CurrentStatus,
                        MgrApprovedStatus, CreatedOn, CreatedBy)
    VALUES ('Z69-00001-002', @C, @MT, @D, @SubjectTypeId, 'ZZ69 item 2', 'Entry', 'AMA', 'Approved', 'Approved', @Now, @US);
    SET @AG2 = SCOPE_IDENTITY();

    -- Alerts A (read) and B (remove): a row, unread and shown, for every ZZ69 user and the system account. They are
    -- meeting alerts, so the meeting alert procedure does not touch them.
    INSERT INTO Alert_Master (SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
    VALUES ('Meeting', @MT, @D, 'ZZ69 alert A', 'MC', 3, @C, @Now, @CT);
    SET @AlA = SCOPE_IDENTITY();
    INSERT INTO Alert_Master (SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
    VALUES ('Meeting', @MT, @D, 'ZZ69 alert B', 'MC', 3, @C, @Now, @CT);
    SET @AlB = SCOPE_IDENTITY();
    INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId)
    SELECT a.AlertId, u.UserId, 0, 1
    FROM (SELECT @AlA AS AlertId UNION ALL SELECT @AlB) a
    CROSS JOIN (SELECT UserId FROM Users WHERE LoginName LIKE 'zz69%' OR UserId = @Sys) u;

    -- Alert C: the agenda alert of the item (the Controller's and the Manager's rows): the meeting alert procedure
    -- clears it, the update mail reads it
    INSERT INTO Alert_Master (SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
    VALUES ('Agenda', @AG, @D, 'Agenda (Z69-00001-001)', 'AC', 3, @C, @Now, @US);
    SET @AlC = SCOPE_IDENTITY();
    INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId) VALUES (@AlC, @CT, 0, 1);
    INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId) VALUES (@AlC, @MG, 0, 1);

    -- Alert D: the User's row only (another user's row for everyone else)
    INSERT INTO Alert_Master (SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
    VALUES ('Meeting', @MT, @D, 'ZZ69 alert D', 'MC', 3, @C, @Now, @CT);
    SET @AlD = SCOPE_IDENTITY();
    INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId) VALUES (@AlD, @US, 0, 1);
    SET @UsRowD = SCOPE_IDENTITY();

    -- One audit trail row of today by the Controller (the Audit Trail page reads it)
    INSERT INTO Audit_Trail_Master (Audit_Type, Audit_Table, Key_Field, Key_Value, Field_Name, Old_Value, New_Value, Update_By, Update_On)
    VALUES ('UP', 'ZZ69', 'ZZ69', @D, 'ZZ69', 'ZZ old', 'ZZ new', @CT, @Now);

    INSERT INTO @Actors VALUES
        (1, 'admin', @AD, 'admin', 1), (2, 'system account', @Sys, 'admin', 1), (3, 'controller', @CT, 'controller', 1),
        (4, 'manager', @MG, 'manager', 1), (5, 'user', @US, 'user', 1), (6, 'management', @MM, 'mgmt', 1),
        (7, 'executive', @EX, 'executive', 1), (8, 'inactive controller', @CTOFF, 'controller', 0),
        (9, 'inactive admin', @ADOFF, 'admin', 0), (10, 'user id 0', 0, '', 0), (11, 'NULL', NULL, '', 0),
        (12, 'unknown id', @Unknown, '', 0);

    ---------------------------------------------------------------------------
    -- 3. The calls, as the pages make them. {A} is the acting user, {N} a running number, {T} the acting user's own
    --    row of alert B (the User's row of alert B for 0, NULL and an unknown id). Kind W: a write (result row);
    --    R: a read (rows or none).
    ---------------------------------------------------------------------------
    INSERT INTO @Cases (Ord, Name, Kind, Tmpl, Allowed, OwnRow) VALUES
    (2, 'Update Minutes: spr_UpdateAlertByMeetingId', 'W',
     N'EXEC spr_UpdateAlertByMeetingId @MeetingId = ' + CAST(@MT AS NVARCHAR(12)) + N', @ActingUserId = {A}',
     'controller', 0),
    (3, 'Backup Database: spr_AddEditAuditTrailSqlBackup', 'W',
     N'EXEC spr_AddEditAuditTrailSqlBackup @Backup_File_Name = ''ZZ69-{N}.bak'', @User_IP_Address = ''127.0.0.1'', @Server_Url = ''http://localhost/zz69'', @ActingUserId = {A}',
     'admin', 0),
    (4, 'Dashboard alert read: spr_UpdateAlertByUserId (own row of alert A)', 'W',
     N'EXEC spr_UpdateAlertByUserId @AlertId = ' + CAST(@AlA AS NVARCHAR(12)) + N', @ActingUserId = {A}',
     'admin,controller,manager,user,mgmt,executive', 0),
    (5, 'Dashboard Remove from my list: spr_RemoveAlertForUser (own row of alert B)', 'W',
     N'EXEC spr_RemoveAlertForUser @ActingUserId = {A}, @AlertUserId = {T}',
     'admin,controller,manager,user,mgmt,executive', 1),
    (6, 'Mail log of the nine mail pages: spr_SaveSendMail', 'W',
     N'EXEC spr_SaveSendMail @Mail_To = ''zz69@example.invalid'', @Mail_Subject = ''ZZ69 {N}'', @Mail_Body_Text = ''ZZ69'', @Mail_Attachment_Path = ''-'', @ActingUserId = {A}',
     'admin,controller,manager,user,mgmt,executive', 0),
    (7, 'Audit Trail report, all users: spr_GetAuditTrailMasterByUserId @UserId 0', 'R',
     N'INSERT INTO #AT EXEC spr_GetAuditTrailMasterByUserId @UserId = 0, @From_Date = ''' + @TodayTxt + N''', @To_Date = ''' + @TodayTxt + N''', @ActingUserId = {A}',
     'admin', 0),
    (8, 'Audit Trail report, one user: spr_GetAuditTrailMasterByUserId @UserId the ZZ69 Controller', 'R',
     N'INSERT INTO #AT EXEC spr_GetAuditTrailMasterByUserId @UserId = ' + CAST(@CT AS NVARCHAR(12)) + N', @From_Date = ''' + @TodayTxt + N''', @To_Date = ''' + @TodayTxt + N''', @ActingUserId = {A}',
     'admin', 0),
    (9, 'Dashboard approve mail: spr_GetAlertMailId AMA', 'R',
     N'INSERT INTO #Mail EXEC spr_GetAlertMailId @Code = ''AMA'', @UserId = {A}, @AgendaId = ' + CAST(@AG AS NVARCHAR(12)),
     'admin,controller,manager,user,mgmt,executive', 0),
    (10, 'Agenda Entry new item: spr_GetAgendaCreationMailId', 'R',
     N'INSERT INTO #Route EXEC spr_GetAgendaCreationMailId @UserId = {A}, @DepartmentId = ' + CAST(@D AS NVARCHAR(12)),
     'controller,manager,user', 0),
    (11, 'Agenda Entry update mail: spr_GetAgendaUpdateMailId', 'R',
     N'INSERT INTO #Mail EXEC spr_GetAgendaUpdateMailId @AgendaId = ' + CAST(@AG AS NVARCHAR(12)) + N', @ActingUserId = {A}',
     'controller,manager,user', 0);

    SET @Seq = 0;
    DECLARE CaseCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Ord, Name, Kind, Tmpl, Allowed, OwnRow FROM @Cases ORDER BY Ord;
    OPEN CaseCursor;
    FETCH NEXT FROM CaseCursor INTO @k, @Case, @Kind, @Tmpl, @Allowed, @OwnRow;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        -- Refused first (nothing may change), then the allowed roles
        SET @Fails = NULL; SET @AFails = NULL; SET @n = 0; SET @m = 0;
        DECLARE ActCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT Label, ActorId, RoleCode, Active FROM @Actors
            ORDER BY CASE WHEN Active = 1 AND CHARINDEX(',' + RoleCode + ',', ',' + @Allowed + ',') > 0 THEN 1 ELSE 0 END, Ord;
        OPEN ActCursor;
        FETCH NEXT FROM ActCursor INTO @Label, @Id, @Role, @Active;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @Seq = @Seq + 1;
            SET @Target = ISNULL((SELECT AlertUserId FROM Alert_User_Map WHERE AlertId = @AlB AND UserId = @Id),
                                 (SELECT AlertUserId FROM Alert_User_Map WHERE AlertId = @AlB AND UserId = @US));
            SET @Sql = REPLACE(REPLACE(REPLACE(@Tmpl, N'{A}', ISNULL(CAST(@Id AS NVARCHAR(12)), N'NULL')), N'{N}', CAST(@Seq AS NVARCHAR(12))),
                               N'{T}', CAST(@Target AS NVARCHAR(12)));
            IF (@Kind = 'W')
                EXEC #ZZ69_Call @Sql, @Out OUTPUT;
            ELSE
                EXEC #ZZ69_Read @Sql, @Out OUTPUT;

            IF (@Active = 1 AND CHARINDEX(',' + @Role + ',', ',' + @Allowed + ',') > 0)
            BEGIN
                SET @m = @m + 1;
                SET @Exp = CASE WHEN @Kind = 'W' THEN 'Result 1, Reason 0; changed' ELSE 'rows; unchanged' END;
                IF (@Out <> @Exp)
                    SET @AFails = ISNULL(@AFails + '; ', '') + @Label + ': ' + @Out;
            END
            ELSE
            BEGIN
                SET @n = @n + 1;
                SET @Exp = CASE WHEN @Kind = 'R' THEN 'no rows; unchanged'
                                ELSE 'Result 0, Reason ' + CASE WHEN @Active = 0 THEN '8' ELSE '38' END + '; unchanged' END;
                IF (@Out <> @Exp)
                    SET @Fails = ISNULL(@Fails + '; ', '') + @Label + ': ' + @Out;
            END
            FETCH NEXT FROM ActCursor INTO @Label, @Id, @Role, @Active;
        END
        CLOSE ActCursor; DEALLOCATE ActCursor;

        INSERT INTO @T SELECT @Case + ': refused for the roles outside ''' + @Allowed + ''' (38' + CASE WHEN @Kind = 'R' THEN ', no rows' ELSE '' END
                            + ') and an inactive, 0, NULL or unknown user (8' + CASE WHEN @Kind = 'R' THEN ', no rows' ELSE '' END + '); nothing written',
               CAST(@n AS VARCHAR(4)) + ' refused, nothing written', ISNULL(@Fails, CAST(@n AS VARCHAR(4)) + ' refused, nothing written');
        INSERT INTO @T SELECT @Case + ': allowed for each role of ''' + @Allowed + '''' + CASE WHEN @Allowed LIKE 'admin%' THEN ' (the system account as the Admin)' ELSE '' END
                            + CASE WHEN @Kind = 'W' THEN ' (Result 1, written)' ELSE ' (rows)' END,
               CAST(@m AS VARCHAR(4)) + ' allowed', ISNULL(@AFails, CAST(@m AS VARCHAR(4)) + ' allowed');

        FETCH NEXT FROM CaseCursor INTO @k, @Case, @Kind, @Tmpl, @Allowed, @OwnRow;
    END
    CLOSE CaseCursor; DEALLOCATE CaseCursor;

    ---------------------------------------------------------------------------
    -- 4. What the allowed calls wrote
    ---------------------------------------------------------------------------
    INSERT INTO @T SELECT 'Backup log: the rows of the allowed calls carry the acting user (the Admin, the system account)', '1 1 0',
           CAST((SELECT COUNT(*) FROM Audit_Trail_SqlBackup WHERE Backup_File_Name LIKE 'ZZ69-%' AND User_Id = @AD) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_SqlBackup WHERE Backup_File_Name LIKE 'ZZ69-%' AND User_Id = @Sys) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_SqlBackup WHERE Backup_File_Name LIKE 'ZZ69-%' AND ISNULL(User_Id, -1) NOT IN (@AD, @Sys)) AS VARCHAR(4));

    INSERT INTO @T SELECT 'Mail log: one row per allowed role (7 with the system account), each with its acting user as Mail_Send_By', '7 7',
           CAST((SELECT COUNT(*) FROM Audit_Trail_SendMail WHERE Mail_Subject LIKE 'ZZ69 %') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(DISTINCT Mail_Send_By) FROM Audit_Trail_SendMail WHERE Mail_Subject LIKE 'ZZ69 %' AND Mail_Send_By IN (@AD, @Sys, @CT, @MG, @US, @MM, @EX)) AS VARCHAR(4));

    INSERT INTO @T SELECT 'Alert read: only the allowed users'' own rows of alert A are read (7 of 9); the inactive users'' rows stay unread', '7 2',
           CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @AlA AND ReadStatus = 1) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @AlA AND ReadStatus = 0 AND UserId IN (@CTOFF, @ADOFF)) AS VARCHAR(4));

    INSERT INTO @T SELECT 'Remove from my list: only the allowed users'' own rows of alert B are hidden (7 of 9)', '7 2',
           CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @AlB AND StatusId = 0) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @AlB AND StatusId = 1 AND UserId IN (@CTOFF, @ADOFF)) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 4b. The subject number (owner decision D7 revised: covered by the approval, no acting user; called as the
    --     Dashboard calls it after a saved approval)
    ---------------------------------------------------------------------------
    EXEC spr_GenerateSubjectNoByMeetingId @MeetingId = @MT, @AgendaId = @AG2;
    INSERT INTO @T SELECT 'Subject number after a Manager''s approval (item approved by the Manager only): no number', 'none',
           ISNULL(CAST((SELECT SubjectNo FROM Agenda WHERE AgendaId = @AG2) AS VARCHAR(12)), 'none');

    EXEC spr_GenerateSubjectNoByMeetingId @MeetingId = @MT, @AgendaId = @AG;
    SET @Txt = ISNULL(CAST((SELECT SubjectNo FROM Agenda WHERE AgendaId = @AG) AS VARCHAR(12)), 'none');
    EXEC spr_GenerateSubjectNoByMeetingId @MeetingId = @MT, @AgendaId = @AG;
    INSERT INTO @T SELECT 'Subject number after the Controller''s approval: numbered once (1); a second call keeps 1, no other item numbered; the meeting marked Close',
           '1 1 0 Close',
           @Txt + ' ' + ISNULL(CAST((SELECT SubjectNo FROM Agenda WHERE AgendaId = @AG) AS VARCHAR(12)), 'none') + ' '
         + CAST((SELECT COUNT(*) FROM Agenda WHERE MeetingId = @MT AND SubjectNo IS NOT NULL AND AgendaId <> @AG) AS VARCHAR(4)) + ' '
         + ISNULL((SELECT SubjectStatus FROM Meeting WHERE MeetingId = @MT), 'none');

    EXEC #ZZ69_Snap @Out OUTPUT;
    EXEC spr_GenerateSubjectNoByMeetingId @MeetingId = @Unknown, @AgendaId = @AG;
    EXEC #ZZ69_Snap @Txt OUTPUT;
    INSERT INTO @T SELECT 'Subject number for a meeting that does not exist: nothing written', 'unchanged',
           CASE WHEN @Out = @Txt THEN 'unchanged' ELSE 'changed' END;

    INSERT INTO @T SELECT 'Meeting alerts: the agenda alert of the meeting cleared by the Controller (2 rows StatusId 0)', '2',
           CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @AlC AND StatusId = 0) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 5. Another user's row, or no such row: "not found" (Reason 4), nothing written
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC spr_UpdateAlertByUserId @AlertId = ' + CAST(@AlD AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@MG AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Out;
    SET @Sql = N'EXEC spr_UpdateAlertByUserId @AlertId = ' + CAST(@AlD AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Alert read of an alert the acting user has no row of (the User''s alert D, as the Manager and as the Admin): not found',
           'Result 0, Reason 4; unchanged | Result 0, Reason 4; unchanged', @Txt;

    SET @Sql = N'EXEC spr_RemoveAlertForUser @ActingUserId = ' + CAST(@MG AS NVARCHAR(12)) + N', @AlertUserId = ' + CAST(@UsRowD AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Out;
    SET @Sql = N'EXEC spr_RemoveAlertForUser @ActingUserId = ' + CAST(@AD AS NVARCHAR(12)) + N', @AlertUserId = ' + CAST(@UsRowD AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Txt + ' | ' + @Out;
    SET @Sql = N'EXEC spr_RemoveAlertForUser @ActingUserId = ' + CAST(@CT AS NVARCHAR(12)) + N', @AlertUserId = NULL';
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'Remove from my list with the User''s row id (as the Manager, as the Admin) and with no row id: not found; the User''s row still shown',
           'Result 0, Reason 4; unchanged | Result 0, Reason 4; unchanged | Result 0, Reason 4; unchanged | 1 0',
           @Txt + ' | ' + CAST((SELECT StatusId FROM Alert_User_Map WHERE AlertUserId = @UsRowD) AS VARCHAR(4)) + ' '
                        + CAST((SELECT ReadStatus FROM Alert_User_Map WHERE AlertUserId = @UsRowD) AS VARCHAR(4));

    SET @Sql = N'EXEC spr_UpdateAlertByMeetingId @MeetingId = ' + CAST(@Unknown AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Meeting alerts for a meeting that does not exist (as the Controller): not found',
           'Result 0, Reason 4; unchanged', @Out;

    -- The refusal comes before "not found": an inactive user on a missing row is Reason 8, a wrong role Reason 38
    SET @Sql = N'EXEC spr_RemoveAlertForUser @ActingUserId = ' + CAST(@CTOFF AS NVARCHAR(12)) + N', @AlertUserId = ' + CAST(@UsRowD AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Out;
    SET @Sql = N'EXEC spr_UpdateAlertByMeetingId @MeetingId = ' + CAST(@Unknown AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@US AS NVARCHAR(12));
    EXEC #ZZ69_Call @Sql, @Out OUTPUT;
    SET @Txt = @Txt + ' | ' + @Out;
    INSERT INTO @T SELECT 'The user check comes first: an inactive Controller on another user''s row (8), a User on a missing meeting (38)',
           'Result 0, Reason 8; unchanged | Result 0, Reason 38; unchanged', @Txt;

    ---------------------------------------------------------------------------
    -- 6. The mail reads keep their recipient rules for an allowed user
    ---------------------------------------------------------------------------
    DELETE FROM #Mail;
    INSERT INTO #Mail EXEC spr_GetAgendaUpdateMailId @AgendaId = @AG, @ActingUserId = @CT;
    INSERT INTO @T SELECT 'Update mail as the Controller: the Manager of the alert is in it, the Controller (the acting user) is not', '1 0',
           CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz69mg@example.invalid') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz69ct@example.invalid') AS VARCHAR(4));

    DELETE FROM #Mail;
    INSERT INTO #Mail EXEC spr_GetAlertMailId @Code = 'AMA', @UserId = @MG, @AgendaId = @AG;
    INSERT INTO @T SELECT 'Approve mail (AMA) as the Manager: the ZZ69 Controller and the creator are in it, the Admin is not', '1 1 0',
           CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz69ct@example.invalid') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz69us@example.invalid') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz69ad@example.invalid') AS VARCHAR(4));

    DELETE FROM #Route;
    INSERT INTO #Route EXEC spr_GetAgendaCreationMailId @UserId = @US, @DepartmentId = @D;
    INSERT INTO @T SELECT 'New item mail as the User: at least the one route row (the route of step 53 unchanged)', 'yes',
           CASE WHEN EXISTS (SELECT 1 FROM #Route WHERE ISNULL(Route, '') <> '') THEN 'yes' ELSE 'no' END;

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
EXEC #ZZ69_Snap @S1 OUTPUT;
INSERT INTO @After VALUES ('Agenda, meetings, alerts, backup log, mail log, audit trail', @S1);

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
SELECT 'After the test: no ZZ69 user, department, committee, meeting, backup or mail log row left', '0 0 0 0 0 0',
       CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz69%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ69%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode LIKE 'Z69%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Meeting WHERE Place LIKE 'ZZ69%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Audit_Trail_SqlBackup WHERE Backup_File_Name LIKE 'ZZ69-%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Audit_Trail_SendMail WHERE Mail_Subject LIKE 'ZZ69 %') AS VARCHAR(12));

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
DROP TABLE #Route;
DROP TABLE #AT;
GO

SET NOEXEC OFF;
GO

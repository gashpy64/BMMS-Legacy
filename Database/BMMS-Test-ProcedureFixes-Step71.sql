/* ============================================================================
   BMMS - Tests for BMMS-Fix-ProcedureFixes-Step71.sql (step 71, step SX7)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-ProcedureFixes-Step71.sql, on the
   TEST COPY (BMMS_Test), in a NEW query window. It stops if step 71 is not
   installed, and on any database not named BMMS_Test.

   Part 1, read only: the marker ProcedureFixes-Step71 on the 11 procedures;
   the earlier markers kept; the parameters of spr_AgendaFinalizeByMeetingId
   and spr_UpdateMinutes; no RoleId = 2 left in the three RL2 procedures and
   the same users by the old and the new rule; the Proposed Resolution line
   gone from spr_UpdateMinutes; no new THROW and no TRY_CONVERT, IIF, CONCAT,
   FORMAT or OFFSET.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ71):
     A7  Agenda finalize, all or nothing: two meetings with the same items;
         in the first the pending items are rejected one by one with
         spr_UpdateAgendaByAgendaId (the Controller's reject), in the second
         by the finalize: the same Agenda columns, alert type, alert rows
         with their read states, and audit rows. Reason 41 for a pending or
         approved list that differs, a list not passed while items are
         pending and nine lists that are not valid; the acting-user refusals
         (8, 38); Reason 4 and 3; a forced error half way (a check
         constraint that exists only inside the transaction): every time
         nothing is written. The call without the new parameters still
         finalises a meeting with no pending item.
     A12, A13, A11  Update Minutes: the Actual Resolution alone is saved; one
         audit row when the Short Text changes, none when it does not; the
         call without @CreatedBy and with it.
     R4  Dashboard action item, open and save: 8, 38, 4, 42 and 26, nothing
         written on a refusal.
     RL2 the Controllers by role code: the mail addresses and the alert rows
         of a Manager's approval hold both Controllers.
     F   Attendance: the six rows of the owner's fee table; a member in both
         grids keeps one row and the stored fee; two valid taggings, no valid
         tagging, no tagging, IsFeeApplicable = 0; a save after Minutes
         Finalisation is allowed (the fee rule still applies); a save after
         Confirmation is refused (Reason 43) and writes nothing.
     Chairman  saved while the minutes are open or finalised; refused
         after Confirmation (Reason 43), nothing written.
     Minutes Confirmation  a meeting created after step 23 with no chairman
         or nobody present: refused (Reason 18), nothing written; with a
         chairman and a member present: confirmed; an older meeting is
         confirmed as before.
     F5  the fee total leaves out a row that is not a committee-member row.
   Afterwards: the tables as before, every identity counter put back.

   Not covered here (two sessions are needed): the lock order and the
   deadlock victim message of Agenda Finalisation; see the README section.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AgendaFinalizeByMeetingId')), '') NOT LIKE '%ProcedureFixes-Step71%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateAttendance')), '') NOT LIKE '%ProcedureFixes-Step71%')
BEGIN
    RAISERROR('Step 71 is not installed in "%s". Run BMMS-Fix-ProcedureFixes-Step71.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
IF OBJECT_ID('tempdb..#Tot') IS NOT NULL DROP TABLE #Tot;
IF OBJECT_ID('tempdb..#AI') IS NOT NULL DROP TABLE #AI;
IF OBJECT_ID('tempdb..#ZZ71_Snap') IS NOT NULL DROP PROCEDURE #ZZ71_Snap;
IF OBJECT_ID('tempdb..#ZZ71_Call') IS NOT NULL DROP PROCEDURE #ZZ71_Call;
IF OBJECT_ID('tempdb..#ZZ71_Item') IS NOT NULL DROP PROCEDURE #ZZ71_Item;
IF OBJECT_ID('tempdb..#ZZ71_Dash') IS NOT NULL DROP PROCEDURE #ZZ71_Dash;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(1000));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
CREATE TABLE #Mail (EmailId NVARCHAR(400));
CREATE TABLE #Tot (TOTAMT DECIMAL(18,2) NULL);
CREATE TABLE #AI (ActionItemId INT, MinutesId INT, ActionText NVARCHAR(MAX), ActionStatus VARCHAR(50), AgendaId INT, DecisionTypeId INT,
                  DueDate DATETIME, AgendaNo VARCHAR(50), CommitteeId INT, MeetingId INT, DecisionTypeCode VARCHAR(50),
                  DecisionTypeName NVARCHAR(200), SubjectNo NVARCHAR(50), DepartmentCode VARCHAR(50), DepartmentName NVARCHAR(200),
                  ActualResolution NVARCHAR(MAX), CommitteeName NVARCHAR(200), CommitteeCode VARCHAR(50), MeetingDate DATETIME,
                  MeetingTime VARCHAR(50), Venue NVARCHAR(500), UserId INT, ReadStatus INT, DepartmentId INT, Directions NVARCHAR(MAX),
                  IsComplied INT, IsConfirmed INT, IsOverdue INT, IsReopened INT, StatusAction VARCHAR(10), StatusReason NVARCHAR(500),
                  StatusOn DATETIME, StatusByName NVARCHAR(200), StatusByLogin NVARCHAR(200), StatusByActive INT);

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- The tables the 11 procedures write, as one string (count and checksum per table; plain sums too, because
-- CHECKSUM_AGG is an XOR and two rows changed the same way would cancel out)
CREATE PROCEDURE #ZZ71_Snap
    @S VARCHAR(1000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = 'Ag ' + CAST((SELECT COUNT(*) FROM Agenda) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Agenda) AS VARCHAR(12))
           + '|Mtg ' + CAST((SELECT COUNT(*) FROM Meeting) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Meeting) AS VARCHAR(12))
           + '|AM ' + CAST((SELECT COUNT(*) FROM Alert_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_Master) AS VARCHAR(12))
           + '|AU ' + CAST((SELECT COUNT(*) FROM Alert_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_User_Map) AS VARCHAR(12))
           + ' ' + CAST((SELECT ISNULL(SUM(CAST(ReadStatus AS BIGINT)), 0) FROM Alert_User_Map) AS VARCHAR(20))
           + '|Min ' + CAST((SELECT COUNT(*) FROM Minutes) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Minutes) AS VARCHAR(12))
           + '|AI ' + CAST((SELECT COUNT(*) FROM Action_Item) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Action_Item) AS VARCHAR(12))
           + '|AIU ' + CAST((SELECT COUNT(*) FROM ActionItem_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM ActionItem_User_Map) AS VARCHAR(12))
           + ' ' + CAST((SELECT ISNULL(SUM(CAST(ReadStatus AS BIGINT)), 0) FROM ActionItem_User_Map) AS VARCHAR(20))
           + '|Att ' + CAST((SELECT COUNT(*) FROM Attendance) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Attendance) AS VARCHAR(12))
           + ' ' + CAST((SELECT ISNULL(SUM(ISNULL(SittingFees, 0)), 0) FROM Attendance) AS VARCHAR(30))
           + '|ATM ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Audit_Trail_Master) AS VARCHAR(12));
END
GO

-- One call that returns the result row: 'Result r, Reason x[, detail]; unchanged' or '...; changed';
-- 'Error n; ...' when the call raised an error
CREATE PROCEDURE #ZZ71_Call
    @Sql NVARCHAR(MAX), @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @S1 VARCHAR(1000), @S2 VARCHAR(1000), @Err VARCHAR(100);
    EXEC #ZZ71_Snap @S1 OUTPUT;
    DELETE FROM #R;
    BEGIN TRY
        INSERT INTO #R (Result, Reason, ReasonDetail) EXEC sp_executesql @Sql;
    END TRY
    BEGIN CATCH
        SET @Err = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
    EXEC #ZZ71_Snap @S2 OUTPUT;
    SET @Out = ISNULL(@Err, ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                              + CASE WHEN ISNULL(ReasonDetail, N'') = N'' THEN '' ELSE ', ' + CAST(ReasonDetail AS VARCHAR(100)) END
                       FROM #R), 'no row'))
             + CASE WHEN (SELECT COUNT(*) FROM #R) > 1 THEN ' (more than one row)' ELSE '' END
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

-- What a rejection leaves on one agenda item, as one string: the Agenda columns, the alert's type, the alert rows
-- (user, read state, status, handled, row type) and the audit rows of the item
CREATE PROCEDURE #ZZ71_Item
    @AgendaId INT, @S VARCHAR(4000) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @AgendaNo VARCHAR(50) = (SELECT AgendaNo FROM Agenda WHERE AgendaId = @AgendaId);
    DECLARE @AlertId INT = (SELECT AlertId FROM Alert_Master WHERE SourceType = 'Agenda' AND SourceTypeId = @AgendaId);
    SET @S = (SELECT 'Ag[' + ISNULL(AgendaStatusCode, 'null') + '|' + ISNULL(CurrentStatus, 'null') + '|' + ISNULL(MgrApprovedStatus, 'null')
                   + '|' + ISNULL(ControllerApprovedStatus, 'null') + '|' + ISNULL(CAST(ControllerComments AS VARCHAR(200)), 'null')
                   + '|' + ISNULL(CAST(ShortText AS VARCHAR(100)), 'null') + '|' + ISNULL(CAST(ProposedResolution AS VARCHAR(100)), 'null')
                   + '|by ' + ISNULL(CAST(ControllerApprovedBy AS VARCHAR(12)), 'null')
                   + '|on ' + CASE WHEN ControllerApprovedDate IS NULL THEN 'null' WHEN ControllerApprovedDate >= DATEADD(MINUTE, -10, GETDATE()) THEN 'now' ELSE 'old' END
                   + '|upd ' + ISNULL(CAST(UpdatedBy AS VARCHAR(12)), 'null')
                   + ' ' + CASE WHEN UpdatedOn IS NULL THEN 'null' WHEN UpdatedOn >= DATEADD(MINUTE, -10, GETDATE()) THEN 'now' ELSE 'old' END
                   + '|mgr ' + ISNULL(CAST(MgrApprovedBy AS VARCHAR(12)), 'null') + ']'
              FROM Agenda WHERE AgendaId = @AgendaId)
           + ' Al[' + ISNULL((SELECT AlertTypeCode FROM Alert_Master WHERE AlertId = @AlertId), 'none') + ']'
           + ' Map[' + ISNULL((SELECT CAST(m.UserId AS VARCHAR(12)) + ':' + ISNULL(CAST(m.ReadStatus AS VARCHAR(4)), 'n') + ':' + ISNULL(CAST(m.StatusId AS VARCHAR(4)), 'n')
                                    + ':' + ISNULL(m.HandledReason, '-') + ':' + ISNULL(m.RowAlertTypeCode, '-') + ';'
                             FROM Alert_User_Map m WHERE m.AlertId = @AlertId ORDER BY m.UserId, m.AlertUserId FOR XML PATH('')), '') + ']'
           + ' Aud[' + ISNULL((SELECT a.Audit_Type + ':' + a.Field_Name + ':' + CAST(a.Old_Value AS VARCHAR(100)) + ':' + CAST(a.New_Value AS VARCHAR(100))
                                    + ':' + CAST(a.Update_By AS VARCHAR(12)) + ';'
                             FROM Audit_Trail_Master a WHERE a.Audit_Table = 'Agenda' AND a.Key_Field = 'AgendaNo' AND a.Key_Value = @AgendaNo
                             ORDER BY a.Field_Name, a.Audit_Trail_Maser_Id FOR XML PATH('')), '') + ']';
END
GO

-- One Dashboard action item call (Kind O = open, S = save): 'Result r, Reason x, n row(s); unchanged' or '...; changed'
CREATE PROCEDURE #ZZ71_Dash
    @Kind CHAR(1), @UserId INT, @ItemId INT, @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @S1 VARCHAR(1000), @S2 VARCHAR(1000), @Result INT, @Reason INT;
    EXEC #ZZ71_Snap @S1 OUTPUT;
    DELETE FROM #AI;
    IF (@Kind = 'O')
        INSERT INTO #AI EXEC spr_OpenDashboardActionItem @ActingUserId = @UserId, @ActionItemId = @ItemId, @Result = @Result OUTPUT, @Reason = @Reason OUTPUT;
    ELSE
        EXEC spr_SaveDashboardActionText @ActingUserId = @UserId, @ActionItemId = @ItemId, @ActionText = N'ZZ71 saved text',
             @Result = @Result OUTPUT, @Reason = @Reason OUTPUT;
    EXEC #ZZ71_Snap @S2 OUTPUT;
    SET @Out = 'Result ' + ISNULL(CAST(@Result AS VARCHAR(4)), 'null') + ', Reason ' + ISNULL(CAST(@Reason AS VARCHAR(4)), 'null')
             + CASE WHEN @Kind = 'O' THEN ', ' + CAST((SELECT COUNT(*) FROM #AI) AS VARCHAR(4)) + ' row(s)' ELSE '' END
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
INSERT INTO #Before (Name, Value)
SELECT 'Committee_Member', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Committee_Member;
INSERT INTO #Before (Name, Value)
SELECT 'Check constraints named ZZ71', CAST(COUNT(*) AS VARCHAR(12)) FROM sys.check_constraints WHERE name LIKE 'ZZ71%';
DECLARE @S0 VARCHAR(1000);
EXEC #ZZ71_Snap @S0 OUTPUT;
INSERT INTO #Before (Name, Value) VALUES ('Agenda, meetings, alerts, minutes, action items, attendance, audit trail', @S0);
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
DECLARE @Out VARCHAR(400), @Sql NVARCHAR(MAX), @Bad VARCHAR(1000), @Txt VARCHAR(4000), @S1 VARCHAR(4000), @S2 VARCHAR(4000);
DECLARE @SnapA VARCHAR(1000), @SnapB VARCHAR(1000), @Err VARCHAR(200), @Rej VARCHAR(MAX), @n INT;
DECLARE @Now DATETIME = GETDATE();
DECLARE @Today DATETIME = CAST(CAST(GETDATE() AS DATE) AS DATETIME);
DECLARE @Tomorrow DATETIME = DATEADD(DAY, 1, @Today);
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @rMgr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'manager');
DECLARE @rUsr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @rMgmt INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'mgmt');
DECLARE @rExe INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'executive');
DECLARE @Followup INT = (SELECT DecisionTypeId FROM Decision_Type WHERE DecisionTypeCode = 'DT001');
DECLARE @Sanctioned INT = (SELECT DecisionTypeId FROM Decision_Type WHERE DecisionTypeCode = 'DT003');
DECLARE @DA INT, @DB INT, @AD INT, @CT INT, @CT2 INT, @CTOFF INT, @MG INT, @MG2 INT, @US INT, @MM INT, @EX INT, @Unknown INT;
DECLARE @C INT, @M1 INT, @M2 INT, @M3 INT, @M4 INT, @MF INT, @MO INT, @MA INT, @MB INT;
DECLARE @A1 INT, @A2 INT, @A3 INT, @A4 INT, @B1 INT, @B2 INT, @B3 INT, @B4 INT, @P1 INT, @P2 INT, @P3 INT, @Q1 INT;
DECLARE @MinB3 INT, @IA INT, @IB INT, @IO INT, @IC INT, @IUnknown INT;
DECLARE @Mem1 INT, @Mem2 INT, @Mem3 INT, @Mem4 INT, @Mem5 INT, @Mem6 INT, @Mem7 INT, @CM1 INT;
DECLARE @Ceased VARCHAR(20) = REPLACE(CONVERT(VARCHAR(11), DATEADD(DAY, -10, @Today), 106), ' ', '-');
DECLARE @RejectText NVARCHAR(200) = N'Agenda rejected by Controller on agenda finalized.';

IF (@Sys IS NULL OR @Desig IS NULL OR @SubjectTypeId IS NULL OR @rAdm IS NULL OR @rCtl IS NULL OR @rMgr IS NULL OR @rUsr IS NULL
    OR @rMgmt IS NULL OR @rExe IS NULL OR @Followup IS NULL OR @Sanctioned IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, a subject type, the six roles and the decision types DT001 and DT003', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
INSERT INTO @T SELECT 'Marker ProcedureFixes-Step71 on the 11 procedures', '11',
       CAST((SELECT COUNT(*) FROM (VALUES ('spr_AgendaFinalizeByMeetingId'), ('spr_UpdateMinutes'), ('spr_OpenDashboardActionItem'),
                                          ('spr_SaveDashboardActionText'), ('spr_UpdateAgendaByAgendaId'), ('spr_GetAlertMailId'),
                                          ('spr_AddEditAgendaByManager'), ('spr_UpdateAttendance'), ('spr_GetTotAmtByMemberId'),
                                          ('spr_UpdateMeetingChairman'), ('spr_MinutesConfirmByMeetingId')) o(Name)
             WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ProcedureFixes-Step71%') AS VARCHAR(12));

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + k.Name + '(' + k.Marker + ')'
FROM (VALUES ('spr_AgendaFinalizeByMeetingId', 'ActingUser-Step65'), ('spr_AgendaFinalizeByMeetingId', 'MeetingLocks-Step15'),
             ('spr_UpdateMinutes', 'ActingUser-Step65'), ('spr_UpdateMinutes', 'ConfirmedDecision-Step58'),
             ('spr_UpdateMinutes', 'MinutesDueDate-Step38'), ('spr_UpdateMinutes', 'WorkflowOrder-Step23'),
             ('spr_OpenDashboardActionItem', 'RoleExecutive-Step62'), ('spr_OpenDashboardActionItem', 'DashboardFollowupFinal-Step48'),
             ('spr_OpenDashboardActionItem', 'DashboardAlerts-Step43'),
             ('spr_SaveDashboardActionText', 'DashboardFollowupFinal-Step48'), ('spr_SaveDashboardActionText', 'DashboardAlerts-Step43'),
             ('spr_UpdateAgendaByAgendaId', 'DepartmentApprovers-Step53'), ('spr_UpdateAgendaByAgendaId', 'ManagerRelease-Step52'),
             ('spr_UpdateAgendaByAgendaId', 'AgendaWaitingFor-Step44'), ('spr_UpdateAgendaByAgendaId', 'CommentAuthor-Step35'),
             ('spr_GetAlertMailId', 'ProcedureSweep-Step69'), ('spr_GetAlertMailId', 'DepartmentApprovers-Step53'),
             ('spr_GetAlertMailId', 'DashboardAlerts-Step43'),
             ('spr_AddEditAgendaByManager', 'ActingUser-Step65'), ('spr_AddEditAgendaByManager', 'ManagerNewItem-Step59'),
             ('spr_AddEditAgendaByManager', 'ManagerScope-Step54'),
             ('spr_UpdateAttendance', 'ControllerMasters-Step67'), ('spr_UpdateAttendance', 'ActingUser-Step65'),
             ('spr_UpdateAttendance', 'WorkflowOrder-Step23'), ('spr_UpdateAttendance', 'MeetingLocks-Step16'),
             ('spr_UpdateMeetingChairman', 'ControllerMasters-Step67'), ('spr_UpdateMeetingChairman', 'ActingUser-Step65'),
             ('spr_UpdateMeetingChairman', 'WorkflowOrder-Step23'), ('spr_UpdateMeetingChairman', 'MeetingLocks-Step16'),
             ('spr_MinutesConfirmByMeetingId', 'ActingUser-Step65'), ('spr_MinutesConfirmByMeetingId', 'MeetingLocks-Step15')) k(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') NOT LIKE '%' + k.Marker + '%';
INSERT INTO @T SELECT 'The earlier markers are kept (31 checked)', 'all kept', ISNULL('missing: ' + @Bad, 'all kept');

SET @Txt = NULL;
SELECT @Txt = ISNULL(@Txt + ', ', '') + p.name + ' ' + TYPE_NAME(p.user_type_id) + CASE WHEN p.max_length = -1 THEN '(max)' ELSE '' END
            + CASE WHEN p.is_output = 1 THEN ' OUTPUT' ELSE '' END
FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_AgendaFinalizeByMeetingId') ORDER BY p.parameter_id;
INSERT INTO @T SELECT 'spr_AgendaFinalizeByMeetingId: the two old parameters first, then the two lists and the OUTPUT list',
       '@MeetingId int, @ActingUserId int, @ShownPendingIds varchar(max), @ShownApprovedIds varchar(max), @RejectedIds varchar(max) OUTPUT', ISNULL(@Txt, 'none');

SET @Txt = NULL;
SELECT @Txt = ISNULL(@Txt + ', ', '') + p.name FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_UpdateMinutes') ORDER BY p.parameter_id;
INSERT INTO @T SELECT 'spr_UpdateMinutes: the same 9 parameters in the same order (@CreatedBy kept, optional)',
       '@Code, @MinutesId, @DecisionTypeId, @Directions, @ActualResolution, @ShortText, @CreatedBy, @UpdatedBy, @DueDate', ISNULL(@Txt, 'none');

INSERT INTO @T SELECT 'spr_UpdateMinutes no longer writes Agenda.ProposedResolution (the word is gone from its statements)', '0',
       CAST((LEN(d.Def) - LEN(REPLACE(d.Def, 'SET ProposedResolution', ''))) / LEN('SET ProposedResolution') AS VARCHAR(12))
FROM (SELECT ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') AS Def) d;

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_UpdateAgendaByAgendaId'), ('spr_GetAlertMailId'), ('spr_AddEditAgendaByManager')) o(Name)
CROSS APPLY (SELECT ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def) d
WHERE REPLACE(d.Def, 'was RoleId = 2', '') LIKE '%RoleId = 2%'
   OR d.Def NOT LIKE '%RoleId IN (SELECT cr.RoleId FROM Roles cr WHERE cr.RoleCode = ''controller'')%';
INSERT INTO @T SELECT 'RL2: no RoleId = 2 left in the three procedures (only in the comment); the Controllers are read by role code', 'none', ISNULL(@Bad, 'none');

-- RL2, the same rows: the users the old rule (RoleId = 2) and the new rule (role code controller) pick, in this database
INSERT INTO @T SELECT 'RL2: users picked by only one of the two rules (RoleId = 2 / role code controller), in this database', '0',
       CAST((SELECT COUNT(*) FROM Users u
             WHERE (CASE WHEN u.RoleId = 2 THEN 1 ELSE 0 END)
                <> (CASE WHEN u.RoleId IN (SELECT cr.RoleId FROM Roles cr WHERE cr.RoleCode = 'controller') THEN 1 ELSE 0 END)) AS VARCHAR(12));
INSERT INTO @T SELECT 'RL2: the users both rules pick are the same number (old rule / new rule), and there is at least one',
       'same, some',
       CASE WHEN (SELECT COUNT(*) FROM Users WHERE RoleId = 2)
               = (SELECT COUNT(*) FROM Users WHERE RoleId IN (SELECT cr.RoleId FROM Roles cr WHERE cr.RoleCode = 'controller')) THEN 'same' ELSE 'differ' END
       + CASE WHEN EXISTS (SELECT 1 FROM Users WHERE RoleId = 2) THEN ', some' ELSE ', none' END;

SET @Txt = NULL;
SELECT @Txt = ISNULL(@Txt + ' ', '') + CAST((LEN(d.Def) - LEN(REPLACE(d.Def, 'THROW;', ''))) / 6 AS VARCHAR(4))
FROM (SELECT o.Ord, ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def
      FROM (VALUES (1, 'spr_AgendaFinalizeByMeetingId'), (2, 'spr_UpdateMinutes'), (3, 'spr_OpenDashboardActionItem'),
                   (4, 'spr_SaveDashboardActionText'), (5, 'spr_UpdateAgendaByAgendaId'), (6, 'spr_GetAlertMailId'),
                   (7, 'spr_AddEditAgendaByManager'), (8, 'spr_UpdateAttendance'), (9, 'spr_UpdateMeetingChairman'),
                   (10, 'spr_MinutesConfirmByMeetingId'), (11, 'spr_GetTotAmtByMemberId')) o(Ord, Name)) d
ORDER BY d.Ord;
INSERT INTO @T SELECT 'No new THROW: "THROW;" per procedure, in the order of the Fix script (as at step 70)', '1 1 0 0 1 0 1 1 1 1 0', @Txt;

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_AgendaFinalizeByMeetingId'), ('spr_UpdateMinutes'), ('spr_OpenDashboardActionItem'),
             ('spr_SaveDashboardActionText'), ('spr_UpdateAgendaByAgendaId'), ('spr_GetAlertMailId'),
             ('spr_AddEditAgendaByManager'), ('spr_UpdateAttendance'), ('spr_GetTotAmtByMemberId'),
             ('spr_UpdateMeetingChairman'), ('spr_MinutesConfirmByMeetingId')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%sp[_]executesql%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%EXEC(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%EXEC (%';
INSERT INTO @T SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET, and no dynamic SQL, in the 11 procedures', 'none', ISNULL(@Bad, 'none');

INSERT INTO @T SELECT 'Reasons 41 and 42 are set only by the three procedures of this step (modules with "@Reason = 41" or "= 42")',
       'spr_AgendaFinalizeByMeetingId spr_OpenDashboardActionItem spr_SaveDashboardActionText',
       ISNULL(STUFF((SELECT ' ' + OBJECT_NAME(m.object_id) FROM sys.sql_modules m
                     WHERE m.definition LIKE '%@Reason = 41%' OR m.definition LIKE '%@Reason = 42%'
                     ORDER BY OBJECT_NAME(m.object_id) FOR XML PATH('')), 1, 1, ''), 'none');

INSERT INTO @T SELECT 'Reason 43 is set only by the attendance save and the chairman save (modules with "@Reason = 43")',
       'spr_UpdateAttendance spr_UpdateMeetingChairman',
       ISNULL(STUFF((SELECT ' ' + OBJECT_NAME(m.object_id) FROM sys.sql_modules m
                     WHERE m.definition LIKE '%@Reason = 43%'
                     ORDER BY OBJECT_NAME(m.object_id) FOR XML PATH('')), 1, 1, ''), 'none');

INSERT INTO @T SELECT 'Tagging and untagging the meeting''s members is not changed: both procedures keep Reason 1 from Minutes Finalisation and carry no step 71 marker',
       'spr_AddEditMeetingMember spr_DeleteMeetingMemberByMeetingMemberId',
       ISNULL(STUFF((SELECT ' ' + OBJECT_NAME(m.object_id) FROM sys.sql_modules m
                     WHERE m.definition LIKE '%(@MinutesStatus IN (''F'', ''C''))%' AND m.definition LIKE '%@Reason = 1;%'
                       AND m.definition NOT LIKE '%ProcedureFixes-Step71%'
                     ORDER BY OBJECT_NAME(m.object_id) FOR XML PATH('')), 1, 1, ''), 'none');

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71A', 'ZZ step 71 department A', 991, 1, @Now, @Sys);
    SET @DA = SCOPE_IDENTITY();
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71B', 'ZZ step 71 department B', 992, 1, @Now, @Sys);
    SET @DB = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 admin', @DA, @Desig, NULL, @rAdm, 'zz71ad@example.invalid', 'zz71ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 controller', @DA, @Desig, NULL, @rCtl, 'zz71ct@example.invalid', 'zz71ct', 'not-a-login', 1, @Now);
    SET @CT = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 controller 2', @DA, @Desig, NULL, @rCtl, 'zz71ct2@example.invalid', 'zz71ct2', 'not-a-login', 1, @Now);
    SET @CT2 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 controller off', @DA, @Desig, NULL, @rCtl, 'zz71ctoff@example.invalid', 'zz71ctoff', 'not-a-login', 0, @Now);
    SET @CTOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 manager', @DA, @Desig, NULL, @rMgr, 'zz71mg@example.invalid', 'zz71mg', 'not-a-login', 1, @Now);
    SET @MG = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 manager 2', @DA, @Desig, NULL, @rMgr, 'zz71mg2@example.invalid', 'zz71mg2', 'not-a-login', 1, @Now);
    SET @MG2 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 user', @DA, @Desig, @MG, @rUsr, 'zz71us@example.invalid', 'zz71us', 'not-a-login', 1, @Now);
    SET @US = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 management', @DA, @Desig, NULL, @rMgmt, 'zz71mm@example.invalid', 'zz71mm', 'not-a-login', 1, @Now);
    SET @MM = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ71 executive', @DA, @Desig, NULL, @rExe, 'zz71ex@example.invalid', 'zz71ex', 'not-a-login', 1, @Now);
    SET @EX = SCOPE_IDENTITY();
    SET @Unknown = (SELECT MAX(UserId) FROM Users) + 1000;

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z71', 'ZZ step 71 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();

    -- Meetings 1 and 2: the same four items each (1 = waiting for the Controller after the Manager's approval, 2 = waiting
    -- for the Controller, the Manager's own item, 3 = approved, 4 = rejected earlier). Meeting 3: two pending, one approved
    -- (the refusals). Meeting 4: one approved item only (the call without the new parameters).
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71A', @C, 'ZZ71 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @M1 = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71B', @C, 'ZZ71 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @M2 = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71C', @C, 'ZZ71 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, 'Open', 'Open');
    SET @M3 = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71D', @C, 'ZZ71 test', 'ZZ', @Tomorrow, '10:00', @Tomorrow, NULL, 'Open');
    SET @M4 = SCOPE_IDENTITY();

    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, ProposedResolution, AgendaType, AgendaStatusCode, CurrentStatus,
                        MgrApprovedStatus, MgrApprovedBy, MgrComments, ControllerApprovedStatus, ControllerComments, CreatedOn, CreatedBy)
    SELECT 'Z71-' + x.Mt + '-00' + x.No, @C, x.MeetingId, @DA, @SubjectTypeId, N'ZZ71 item ' + x.No, N'ZZ71 proposed ' + x.No, 'Entry', x.Code, 'New',
           x.Mgr, CASE WHEN x.Mgr IS NULL THEN NULL ELSE @MG END, CASE WHEN x.Mgr IS NULL THEN NULL ELSE N'ZZ71 manager comment' END,
           x.Ctl, CASE WHEN x.Ctl = 'Rejected' THEN N'ZZ71 rejected earlier' ELSE NULL END, @Now, x.Creator
    FROM (SELECT 'A' AS Mt, @M1 AS MeetingId, '1' AS No, 'AMA' AS Code, 'Approved' AS Mgr, CAST(NULL AS VARCHAR(50)) AS Ctl, @US AS Creator
          UNION ALL SELECT 'A', @M1, '2', 'AC', NULL, NULL, @MG
          UNION ALL SELECT 'A', @M1, '3', 'ACA', 'Approved', 'Approved', @US
          UNION ALL SELECT 'A', @M1, '4', 'ACR', 'Approved', 'Rejected', @US
          UNION ALL SELECT 'B', @M2, '1', 'AMA', 'Approved', NULL, @US
          UNION ALL SELECT 'B', @M2, '2', 'AC', NULL, NULL, @MG
          UNION ALL SELECT 'B', @M2, '3', 'ACA', 'Approved', 'Approved', @US
          UNION ALL SELECT 'B', @M2, '4', 'ACR', 'Approved', 'Rejected', @US
          UNION ALL SELECT 'C', @M3, '1', 'AMA', 'Approved', NULL, @US
          UNION ALL SELECT 'C', @M3, '2', 'AC', NULL, NULL, @MG
          UNION ALL SELECT 'C', @M3, '3', 'ACA', 'Approved', 'Approved', @US
          UNION ALL SELECT 'D', @M4, '1', 'ACA', 'Approved', 'Approved', @US) x;

    SELECT @A1 = MAX(CASE WHEN AgendaNo = 'Z71-A-001' THEN AgendaId END), @A2 = MAX(CASE WHEN AgendaNo = 'Z71-A-002' THEN AgendaId END),
           @A3 = MAX(CASE WHEN AgendaNo = 'Z71-A-003' THEN AgendaId END), @A4 = MAX(CASE WHEN AgendaNo = 'Z71-A-004' THEN AgendaId END),
           @B1 = MAX(CASE WHEN AgendaNo = 'Z71-B-001' THEN AgendaId END), @B2 = MAX(CASE WHEN AgendaNo = 'Z71-B-002' THEN AgendaId END),
           @B3 = MAX(CASE WHEN AgendaNo = 'Z71-B-003' THEN AgendaId END), @B4 = MAX(CASE WHEN AgendaNo = 'Z71-B-004' THEN AgendaId END),
           @P1 = MAX(CASE WHEN AgendaNo = 'Z71-C-001' THEN AgendaId END), @P2 = MAX(CASE WHEN AgendaNo = 'Z71-C-002' THEN AgendaId END),
           @P3 = MAX(CASE WHEN AgendaNo = 'Z71-C-003' THEN AgendaId END), @Q1 = MAX(CASE WHEN AgendaNo = 'Z71-D-001' THEN AgendaId END)
    FROM Agenda WHERE CommitteeId = @C;

    -- The alert of every item, with the rows a workflow leaves: both Controllers (the second has read it), the Manager,
    -- the second Manager's row handled by the Manager's decision, and the creator's own old row (read)
    INSERT INTO Alert_Master (SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
    SELECT 'Agenda', a.AgendaId, @DA, 'Agenda (' + a.AgendaNo + ')', a.AgendaStatusCode, 3, @C, @Now, a.CreatedBy
    FROM Agenda a WHERE a.CommitteeId = @C;

    INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId, HandledReason, HandledBy, HandledOn)
    SELECT am.AlertId, x.UserId, x.ReadStatus, 1, x.Handled, CASE WHEN x.Handled IS NULL THEN NULL ELSE @MG END, CASE WHEN x.Handled IS NULL THEN NULL ELSE @Now END
    FROM Alert_Master am
    JOIN Agenda a ON a.AgendaId = am.SourceTypeId AND am.SourceType = 'Agenda' AND a.CommitteeId = @C
    CROSS JOIN (SELECT @CT AS UserId, 0 AS ReadStatus, CAST(NULL AS VARCHAR(10)) AS Handled
                UNION ALL SELECT @CT2, 1, NULL
                UNION ALL SELECT @MG, 1, NULL
                UNION ALL SELECT @MG2, 1, 'H'
                UNION ALL SELECT @US, 1, NULL) x
    WHERE NOT (x.UserId = @US AND a.CreatedBy <> @US);

    ---------------------------------------------------------------------------
    -- 3. A7: the refusals on meeting 3 (two pending, one approved): nothing written each time
    ---------------------------------------------------------------------------
    SET @Sql = N'DECLARE @r VARCHAR(MAX); EXEC spr_AgendaFinalizeByMeetingId @MeetingId = ' + CAST(@M3 AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));

    EXEC #ZZ71_Call @Sql, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: the call without the lists while items are pending (Reason 41, NoList)', 'Result 0, Reason 41, NoList; unchanged', @Out);

    SET @Txt = @Sql + N', @ShownPendingIds = NULL, @ShownApprovedIds = ''' + CAST(@P3 AS VARCHAR(12)) + N'''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: the pending list NULL (not passed) with the approved list right (Reason 41, NoList)', 'Result 0, Reason 41, NoList; unchanged', @Out);

    SET @Txt = @Sql + N', @ShownPendingIds = '''', @ShownApprovedIds = ''' + CAST(@P3 AS VARCHAR(12)) + N'''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: the pending list empty (none shown) while two are pending (Reason 41, Pending)', 'Result 0, Reason 41, Pending; unchanged', @Out);

    SET @Txt = @Sql + N', @ShownPendingIds = ''' + CAST(@P1 AS VARCHAR(12)) + N''', @ShownApprovedIds = ''' + CAST(@P3 AS VARCHAR(12)) + N'''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: one pending item was not shown (an item became pending meanwhile) (Reason 41, Pending)', 'Result 0, Reason 41, Pending; unchanged', @Out);

    SET @Txt = @Sql + N', @ShownPendingIds = ''' + CAST(@P1 AS VARCHAR(12)) + N',' + CAST(@P2 AS VARCHAR(12)) + N',' + CAST(@P3 AS VARCHAR(12))
             + N''', @ShownApprovedIds = ''' + CAST(@P3 AS VARCHAR(12)) + N'''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: an item shown as pending is no longer pending (it was approved meanwhile) (Reason 41, Pending)', 'Result 0, Reason 41, Pending; unchanged', @Out);

    SET @Txt = @Sql + N', @ShownPendingIds = ''' + CAST(@P2 AS VARCHAR(12)) + N',' + CAST(@P1 AS VARCHAR(12)) + N''', @ShownApprovedIds = ''''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: the pending list right (any order), the approved list empty while one is approved (Reason 41, Approved)', 'Result 0, Reason 41, Approved; unchanged', @Out);

    SET @Txt = @Sql + N', @ShownPendingIds = ''' + CAST(@P1 AS VARCHAR(12)) + N',' + CAST(@P2 AS VARCHAR(12))
             + N''', @ShownApprovedIds = ''' + CAST(@P3 AS VARCHAR(12)) + N',' + CAST(@A3 AS VARCHAR(12)) + N'''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: the approved list holds an item of another meeting (Reason 41, Approved)', 'Result 0, Reason 41, Approved; unchanged', @Out);

    -- Lists that are not valid: Reason 41, List, whatever the items are
    SET @Bad = NULL;
    DECLARE @Lists TABLE (Ord INT, Name VARCHAR(60), Val VARCHAR(200));
    INSERT INTO @Lists VALUES
        (1, 'letters', 'abc'), (2, 'an empty entry', CAST(@P1 AS VARCHAR(12)) + ',,' + CAST(@P2 AS VARCHAR(12))),
        (3, 'a leading comma', ',' + CAST(@P1 AS VARCHAR(12)) + ',' + CAST(@P2 AS VARCHAR(12))),
        (4, 'a trailing comma', CAST(@P1 AS VARCHAR(12)) + ',' + CAST(@P2 AS VARCHAR(12)) + ','),
        (5, 'a semicolon', CAST(@P1 AS VARCHAR(12)) + ';' + CAST(@P2 AS VARCHAR(12))),
        (6, 'a space', CAST(@P1 AS VARCHAR(12)) + ', ' + CAST(@P2 AS VARCHAR(12))),
        (7, 'the same id twice', CAST(@P1 AS VARCHAR(12)) + ',' + CAST(@P2 AS VARCHAR(12)) + ',' + CAST(@P1 AS VARCHAR(12))),
        (8, 'ten digits', CAST(@P1 AS VARCHAR(12)) + ',1234567890'),
        (9, 'a quote and SQL', CAST(@P1 AS VARCHAR(12)) + ''' OR 1=1 --'),
        (10, 'a minus sign', '-' + CAST(@P1 AS VARCHAR(12)));
    DECLARE @LOrd INT = 1, @LName VARCHAR(60), @LVal VARCHAR(200), @Which INT;
    WHILE (@LOrd <= 10)
    BEGIN
        SELECT @LName = Name, @LVal = Val FROM @Lists WHERE Ord = @LOrd;
        SET @Which = 1;
        WHILE (@Which <= 2)
        BEGIN
            -- 1: the pending list is the bad one; 2: the approved list is
            SET @Txt = @Sql + N', @ShownPendingIds = ''' + CASE WHEN @Which = 1 THEN REPLACE(@LVal, '''', '''''') ELSE CAST(@P1 AS VARCHAR(12)) + ',' + CAST(@P2 AS VARCHAR(12)) END
                     + N''', @ShownApprovedIds = ''' + CASE WHEN @Which = 2 THEN REPLACE(@LVal, '''', '''''') ELSE CAST(@P3 AS VARCHAR(12)) END + N'''';
            EXEC #ZZ71_Call @Txt, @Out OUTPUT;
            IF (@Out <> 'Result 0, Reason 41, List; unchanged')
                SET @Bad = ISNULL(@Bad + ' | ', '') + @LName + CASE WHEN @Which = 1 THEN ' (pending)' ELSE ' (approved)' END + ': ' + @Out;
            SET @Which = @Which + 1;
        END
        SET @LOrd = @LOrd + 1;
    END
    INSERT INTO @T VALUES ('A7: ten lists that are not valid, as the pending and as the approved list (20 calls): Reason 41, List, nothing written', 'all refused', ISNULL(@Bad, 'all refused'));

    -- The acting user (the right lists)
    SET @Bad = NULL;
    DECLARE @Actors TABLE (Ord INT, Label VARCHAR(40), ActorId INT NULL, Expected VARCHAR(100));
    INSERT INTO @Actors VALUES
        (1, 'inactive controller', @CTOFF, 'Result 0, Reason 8; unchanged'), (2, 'user id 0', 0, 'Result 0, Reason 8; unchanged'),
        (3, 'NULL', NULL, 'Result 0, Reason 8; unchanged'), (4, 'unknown id', @Unknown, 'Result 0, Reason 8; unchanged'),
        (5, 'admin', @AD, 'Result 0, Reason 38; unchanged'), (6, 'system account', @Sys, 'Result 0, Reason 38; unchanged'),
        (7, 'manager', @MG, 'Result 0, Reason 38; unchanged'), (8, 'user', @US, 'Result 0, Reason 38; unchanged'),
        (9, 'management', @MM, 'Result 0, Reason 38; unchanged'), (10, 'executive', @EX, 'Result 0, Reason 38; unchanged');
    DECLARE @AOrd INT = 1, @ALabel VARCHAR(40), @AId INT, @AExp VARCHAR(100);
    WHILE (@AOrd <= 10)
    BEGIN
        SELECT @ALabel = Label, @AId = ActorId, @AExp = Expected FROM @Actors WHERE Ord = @AOrd;
        SET @Txt = N'DECLARE @r VARCHAR(MAX); EXEC spr_AgendaFinalizeByMeetingId @MeetingId = ' + CAST(@M3 AS NVARCHAR(12))
                 + N', @ActingUserId = ' + ISNULL(CAST(@AId AS NVARCHAR(12)), N'NULL')
                 + N', @ShownPendingIds = ''' + CAST(@P1 AS VARCHAR(12)) + N',' + CAST(@P2 AS VARCHAR(12))
                 + N''', @ShownApprovedIds = ''' + CAST(@P3 AS VARCHAR(12)) + N'''';
        EXEC #ZZ71_Call @Txt, @Out OUTPUT;
        IF (@Out <> @AExp)
            SET @Bad = ISNULL(@Bad + ' | ', '') + @ALabel + ': ' + @Out;
        SET @AOrd = @AOrd + 1;
    END
    INSERT INTO @T VALUES ('A7: the acting user with the right lists: inactive, 0, NULL and unknown Reason 8; every role but the Controller Reason 38; nothing written (10 calls)',
                           'all refused', ISNULL(@Bad, 'all refused'));

    SET @Txt = N'EXEC spr_AgendaFinalizeByMeetingId @MeetingId = 2000000000, @ActingUserId = ' + CAST(@CT AS NVARCHAR(12)) + N', @ShownPendingIds = '''', @ShownApprovedIds = ''''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A7: a meeting that does not exist (Reason 4, as before)', 'Result 0, Reason 4; unchanged', @Out);

    -- A forced error half way: a check constraint on Minutes that exists only inside this transaction. The finalize
    -- rejects the two pending items, deletes the minutes and then fails on the insert of the approved item's minute.
    UPDATE Agenda SET ProposedResolution = N'ZZ71 fail' WHERE AgendaId = @P3;
    ALTER TABLE Minutes WITH NOCHECK ADD CONSTRAINT ZZ71_Minutes_Fail CHECK (CAST(ActualResolution AS NVARCHAR(50)) <> N'ZZ71 fail');
    EXEC #ZZ71_Snap @SnapA OUTPUT;
    SET @Err = 'no error';
    SET @Rej = 'not set';
    BEGIN TRY
        SET @Txt = CAST(@P1 AS VARCHAR(12)) + ',' + CAST(@P2 AS VARCHAR(12));
        SET @S1 = CAST(@P3 AS VARCHAR(12));
        EXEC spr_AgendaFinalizeByMeetingId @MeetingId = @M3, @ActingUserId = @CT, @ShownPendingIds = @Txt, @ShownApprovedIds = @S1, @RejectedIds = @Rej OUTPUT;
    END TRY
    BEGIN CATCH
        SET @Err = 'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
    EXEC #ZZ71_Snap @SnapB OUTPUT;
    INSERT INTO @T VALUES ('A7: an error half way (after the rejections, at the minutes): the error is raised, the transaction is still usable and nothing is written',
                           'Error 547; transaction usable; unchanged',
                           @Err + CASE WHEN XACT_STATE() = 1 THEN '; transaction usable' ELSE '; transaction NOT usable' END
                           + CASE WHEN @SnapA = @SnapB THEN '; unchanged' ELSE '; changed' END);
    ALTER TABLE Minutes DROP CONSTRAINT ZZ71_Minutes_Fail;
    UPDATE Agenda SET ProposedResolution = N'ZZ71 proposed 3' WHERE AgendaId = @P3;

    ---------------------------------------------------------------------------
    -- 4. A7: reject with spr_UpdateAgendaByAgendaId (meeting 1) and with the finalize (meeting 2): the same rows
    ---------------------------------------------------------------------------
    SET @Txt = N'EXEC spr_UpdateAgendaByAgendaId @AgendaId = ' + CAST(@A1 AS NVARCHAR(12)) + N', @ShortText = N''ZZ71 item 1'', @ProposedResolution = N''ZZ71 proposed 1'', '
             + N'@MgrComments = N'''', @ControllerComments = N''' + @RejectText + N''', @ControllerApprovedStatus = ''Rejected'', @MgrApprovedStatus = '''', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('Meeting 1, item 1 (waiting after the Manager''s approval): the Controller''s reject, as the page did before SX7', 'Result 1, Reason 0; changed', @Out);
    SET @Txt = N'EXEC spr_UpdateAgendaByAgendaId @AgendaId = ' + CAST(@A2 AS NVARCHAR(12)) + N', @ShortText = N''ZZ71 item 2'', @ProposedResolution = N''ZZ71 proposed 2'', '
             + N'@MgrComments = N'''', @ControllerComments = N''' + @RejectText + N''', @ControllerApprovedStatus = ''Rejected'', @MgrApprovedStatus = '''', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('Meeting 1, item 2 (waiting for the Controller): the Controller''s reject', 'Result 1, Reason 0; changed', @Out);

    DELETE FROM #R;
    SET @Txt = CAST(@B2 AS VARCHAR(12)) + ',' + CAST(@B1 AS VARCHAR(12));
    SET @S1 = CAST(@B3 AS VARCHAR(12));
    SET @Rej = 'not set';
    INSERT INTO #R EXEC spr_AgendaFinalizeByMeetingId @MeetingId = @M2, @ActingUserId = @CT, @ShownPendingIds = @Txt, @ShownApprovedIds = @S1, @RejectedIds = @Rej OUTPUT;
    INSERT INTO @T SELECT 'Meeting 2: the finalize with the lists the page showed: done, and the two pending items come back as rejected (ascending)',
           'Result 1, Reason 0; rejected ' + CAST(@B1 AS VARCHAR(12)) + ',' + CAST(@B2 AS VARCHAR(12)),
           ISNULL((SELECT 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM #R), 'no row') + '; rejected ' + ISNULL(@Rej, 'NULL');

    EXEC #ZZ71_Item @A1, @S1 OUTPUT;
    EXEC #ZZ71_Item @B1, @S2 OUTPUT;
    INSERT INTO @T VALUES ('Item 1: the same Agenda columns, alert type, alert rows and audit rows by both ways', 'same', CASE WHEN @S1 = @S2 THEN 'same' ELSE 'differ: ' + ISNULL(@S1, 'NULL') + ' / ' + ISNULL(@S2, 'NULL') END);
    INSERT INTO @T VALUES ('Item 1 after the finalize, in full (user ids as letters: C the Controller, D Controller 2, M the Manager, N Manager 2, U the creator)',
           'Ag[ACR|New|Approved|Rejected|Agenda rejected by Controller on agenda finalized.|ZZ71 item 1|ZZ71 proposed 1|by C|on now|upd C now|mgr M] Al[ACR] '
           + 'Map[C:1:1:-:-;D:0:1:-:-;M:0:1:-:-;N:1:1:H:-;U:0:1:-:-;] '
           + 'Aud[UP:ControllerApprovedStatus::Rejected:C;UP:ControllerComments::Agenda rejected by Controller on agenda finalized.:C;]',
           REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(@S2,
               'by ' + CAST(@CT AS VARCHAR(12)) + '|', 'by C|'), 'upd ' + CAST(@CT AS VARCHAR(12)) + ' ', 'upd C '), 'mgr ' + CAST(@MG AS VARCHAR(12)) + ']', 'mgr M]'),
               '[' + CAST(@CT AS VARCHAR(12)) + ':', '[C:'), ';' + CAST(@CT2 AS VARCHAR(12)) + ':', ';D:'), ';' + CAST(@MG AS VARCHAR(12)) + ':', ';M:'),
               ';' + CAST(@MG2 AS VARCHAR(12)) + ':', ';N:'), ';' + CAST(@US AS VARCHAR(12)) + ':', ';U:'),
               ':Rejected:' + CAST(@CT AS VARCHAR(12)) + ';', ':Rejected:C;'), 'finalized.:' + CAST(@CT AS VARCHAR(12)) + ';', 'finalized.:C;'), '&#x20;', ' '), '&amp;', '&'));

    EXEC #ZZ71_Item @A2, @S1 OUTPUT;
    EXEC #ZZ71_Item @B2, @S2 OUTPUT;
    INSERT INTO @T VALUES ('Item 2 (the Manager''s own item): the same Agenda columns, alert type, alert rows and audit rows by both ways', 'same', CASE WHEN @S1 = @S2 THEN 'same' ELSE 'differ: ' + ISNULL(@S1, 'NULL') + ' / ' + ISNULL(@S2, 'NULL') END);

    EXEC #ZZ71_Item @A3, @S1 OUTPUT;
    EXEC #ZZ71_Item @B3, @S2 OUTPUT;
    INSERT INTO @T VALUES ('Item 3 (approved): untouched by both ways', 'same', CASE WHEN @S1 = @S2 THEN 'same' ELSE 'differ: ' + ISNULL(@S1, 'NULL') + ' / ' + ISNULL(@S2, 'NULL') END);
    EXEC #ZZ71_Item @A4, @S1 OUTPUT;
    EXEC #ZZ71_Item @B4, @S2 OUTPUT;
    INSERT INTO @T VALUES ('Item 4 (rejected earlier): untouched by both ways, its earlier comment kept',
           'same, ZZ71 rejected earlier',
           CASE WHEN @S1 = @S2 THEN 'same' ELSE 'differ: ' + ISNULL(@S1, 'NULL') + ' / ' + ISNULL(@S2, 'NULL') END
           + ISNULL((SELECT ', ' + CAST(ControllerComments AS VARCHAR(100)) FROM Agenda WHERE AgendaId = @B4), ', NULL'));

    INSERT INTO @T SELECT 'Meeting 2 after the finalize: agenda Close; one minute, of the approved item, its Actual Resolution the proposed text, decision Sanctioned',
           'Close; 1 minute(s); item 3: ZZ71 proposed 3, decision ' + CAST(@Sanctioned AS VARCHAR(12)),
           ISNULL((SELECT AgendaStatus FROM Meeting WHERE MeetingId = @M2), 'NULL')
           + '; ' + CAST((SELECT COUNT(*) FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId WHERE a.MeetingId = @M2) AS VARCHAR(12)) + ' minute(s)'
           + ISNULL((SELECT '; item 3: ' + CAST(mi.ActualResolution AS VARCHAR(100)) + ', decision ' + CAST(mi.DecisionTypeId AS VARCHAR(12))
                     FROM Minutes mi WHERE mi.AgendaId = @B3), '; no minute of item 3');
    SET @MinB3 = (SELECT MinutesId FROM Minutes WHERE AgendaId = @B3);

    SET @Txt = N'EXEC spr_AgendaFinalizeByMeetingId @MeetingId = ' + CAST(@M2 AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12))
             + N', @ShownPendingIds = '''', @ShownApprovedIds = ''' + CAST(@B3 AS VARCHAR(12)) + N'''';
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('Meeting 2, a second finalize (another tab): refused, not Open (Reason 3, Close, as before); nothing written', 'Result 0, Reason 3, Close; unchanged', @Out);

    -- Meeting 1 (its pending items rejected one by one above): the finalize with nothing pending
    DELETE FROM #R;
    SET @S1 = CAST(@A3 AS VARCHAR(12));
    SET @Rej = 'not set';
    INSERT INTO #R EXEC spr_AgendaFinalizeByMeetingId @MeetingId = @M1, @ActingUserId = @CT, @ShownPendingIds = '', @ShownApprovedIds = @S1, @RejectedIds = @Rej OUTPUT;
    INSERT INTO @T SELECT 'Meeting 1: the finalize with an empty pending list and nothing pending: done, nothing rejected (the list comes back empty)',
           'Result 1, Reason 0; rejected []; Close',
           ISNULL((SELECT 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM #R), 'no row') + '; rejected [' + ISNULL(@Rej, 'NULL') + ']; '
           + ISNULL((SELECT AgendaStatus FROM Meeting WHERE MeetingId = @M1), 'NULL');

    -- Meeting 4 (agenda status NULL, one approved item): the call of an older build, without the new parameters
    SET @Txt = N'EXEC spr_AgendaFinalizeByMeetingId @MeetingId = ' + CAST(@M4 AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T SELECT 'Meeting 4: the call without the new parameters, nothing pending: done as before (agenda Close, one minute)',
           'Result 1, Reason 0; changed; Close; 1 minute(s)',
           @Out + '; ' + ISNULL((SELECT AgendaStatus FROM Meeting WHERE MeetingId = @M4), 'NULL')
           + '; ' + CAST((SELECT COUNT(*) FROM Minutes WHERE AgendaId = @Q1) AS VARCHAR(12)) + ' minute(s)';

    ---------------------------------------------------------------------------
    -- 5. A12, A13, A11: Update Minutes on the minute of meeting 2, item 3
    ---------------------------------------------------------------------------
    SET @Txt = N'EXEC spr_UpdateMinutes @Code = ''ActualResolution'', @MinutesId = ' + CAST(@MinB3 AS NVARCHAR(12))
             + N', @DecisionTypeId = 0, @Directions = N'''', @ActualResolution = N''ZZ71 actual resolution'', @ShortText = N'''', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T SELECT 'A12 and A11: Code ActualResolution without @CreatedBy: saved; the minute has the new text, the agenda item keeps its Proposed Resolution',
           'Result 1, Reason 0; changed; actual ZZ71 actual resolution; proposed ZZ71 proposed 3',
           @Out + ISNULL((SELECT '; actual ' + CAST(ActualResolution AS VARCHAR(100)) FROM Minutes WHERE MinutesId = @MinB3), '; no minute')
           + ISNULL((SELECT '; proposed ' + CAST(ProposedResolution AS VARCHAR(100)) FROM Agenda WHERE AgendaId = @B3), '; no item');

    SET @Txt = N'EXEC spr_UpdateMinutes @Code = ''All'', @MinutesId = ' + CAST(@MinB3 AS NVARCHAR(12)) + N', @DecisionTypeId = ' + CAST(@Sanctioned AS NVARCHAR(12))
             + N', @Directions = N'''', @ActualResolution = N'''', @ShortText = N''ZZ71 new short text'', @CreatedBy = 0, @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T SELECT 'A13: Code All with a new Short Text (and @CreatedBy as an older build sends it): saved, one audit row UP / Agenda / AgendaNo / ShortText with the old and the new text, by the acting user',
           'Result 1, Reason 0; changed; 1 row(s): UP|Agenda|AgendaNo|Z71-B-003|ShortText|ZZ71 item 3|ZZ71 new short text|by the Controller',
           @Out + '; ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Agenda' AND Key_Value = 'Z71-B-003' AND Field_Name = 'ShortText') AS VARCHAR(12)) + ' row(s)'
           + ISNULL((SELECT TOP 1 ': ' + Audit_Type + '|' + Audit_Table + '|' + Key_Field + '|' + Key_Value + '|' + Field_Name + '|' + CAST(Old_Value AS VARCHAR(100)) + '|' + CAST(New_Value AS VARCHAR(100))
                            + CASE WHEN Update_By = @CT THEN '|by the Controller' ELSE '|by ' + CAST(Update_By AS VARCHAR(12)) END
                     FROM Audit_Trail_Master WHERE Audit_Table = 'Agenda' AND Key_Value = 'Z71-B-003' AND Field_Name = 'ShortText' ORDER BY Audit_Trail_Maser_Id DESC), '');

    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T SELECT 'A13: the same save again (the Short Text did not change): saved, no second audit row',
           'Result 1, Reason 0; 1 row(s)',
           LEFT(@Out, CHARINDEX(';', @Out) - 1) + '; ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Agenda' AND Key_Value = 'Z71-B-003' AND Field_Name = 'ShortText') AS VARCHAR(12)) + ' row(s)';

    SET @Txt = REPLACE(@Txt, N'ZZ71 new short text', N'ZZ71 NEW short text');
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T SELECT 'A13: a change of capital letters only is a change: a second audit row',
           'Result 1, Reason 0; 2 row(s); stored ZZ71 NEW short text',
           LEFT(@Out, CHARINDEX(';', @Out) - 1) + '; ' + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Agenda' AND Key_Value = 'Z71-B-003' AND Field_Name = 'ShortText') AS VARCHAR(12)) + ' row(s)'
           + ISNULL((SELECT '; stored ' + CAST(ShortText AS VARCHAR(100)) COLLATE Latin1_General_BIN FROM Agenda WHERE AgendaId = @B3), '');

    SET @Txt = REPLACE(REPLACE(@Txt, N'ZZ71 NEW short text', N'ZZ71 refused'), N'@UpdatedBy = ' + CAST(@CT AS NVARCHAR(12)), N'@UpdatedBy = ' + CAST(@MG AS NVARCHAR(12)));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T VALUES ('A13: a Manager is refused as before (Reason 38): nothing written, no audit row', 'Result 0, Reason 38; unchanged', @Out);

    ---------------------------------------------------------------------------
    -- 6. RL2: the Controllers by role code
    ---------------------------------------------------------------------------
    DELETE FROM #Mail;
    INSERT INTO #Mail EXEC spr_GetAlertMailId @Code = 'AMA', @UserId = @MG, @AgendaId = @P1;
    INSERT INTO @T SELECT 'RL2, spr_GetAlertMailId AMA (meeting 3, item 1, as the Manager): both active Controllers and the creator; not the inactive Controller',
           'ct 1, ct2 1, creator 1, inactive 0',
           'ct ' + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz71ct@example.invalid') AS VARCHAR(4))
           + ', ct2 ' + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz71ct2@example.invalid') AS VARCHAR(4))
           + ', creator ' + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz71us@example.invalid') AS VARCHAR(4))
           + ', inactive ' + CAST((SELECT COUNT(*) FROM #Mail WHERE EmailId = 'zz71ctoff@example.invalid') AS VARCHAR(4));
    INSERT INTO @T SELECT 'RL2, spr_GetAlertMailId AMA: the addresses are those of the old rule (RoleId = 2) for this item, both ways', '0 differ',
           CAST((SELECT COUNT(*) FROM
                 (SELECT u.EmailId, COUNT(*) AS n FROM Users u
                  WHERE (u.RoleId = 2 OR u.UserId = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @P1)
                         OR (u.UserId <> @MG AND u.UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm WHERE ag.AgendaId = @P1)))
                    AND u.AccountStatus = 1 AND u.IsSystem = 0
                    AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = u.RoleId AND ar.RoleCode = 'admin')
                  GROUP BY u.EmailId) o
                 FULL JOIN (SELECT EmailId, COUNT(*) AS n FROM #Mail GROUP BY EmailId) m ON m.EmailId = o.EmailId AND m.n = o.n
                 WHERE o.EmailId IS NULL OR m.EmailId IS NULL) AS VARCHAR(12)) + ' differ';

    -- A Manager's approval of an item waiting for the Manager: a new item of the User in meeting 3
    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, ProposedResolution, AgendaType, AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy)
    VALUES ('Z71-C-009', @C, @M3, @DA, @SubjectTypeId, N'ZZ71 item 9', N'ZZ71 proposed 9', 'Entry', 'AC', 'New', @Now, @US);
    SET @n = SCOPE_IDENTITY();
    INSERT INTO Alert_Master (SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
    VALUES ('Agenda', @n, @DA, 'Agenda (Z71-C-009)', 'AC', 3, @C, @Now, @US);
    INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId) VALUES (SCOPE_IDENTITY(), @MG, 0, 1);
    SET @Txt = N'EXEC spr_UpdateAgendaByAgendaId @AgendaId = ' + CAST(@n AS NVARCHAR(12)) + N', @ShortText = N''ZZ71 item 9'', @ProposedResolution = N''ZZ71 proposed 9'', '
             + N'@MgrComments = N''ZZ71 ok'', @ControllerComments = N'''', @ControllerApprovedStatus = '''', @MgrApprovedStatus = ''Approved'', @UpdatedBy = ' + CAST(@MG AS NVARCHAR(12));
    EXEC #ZZ71_Call @Txt, @Out OUTPUT;
    INSERT INTO @T SELECT 'RL2, spr_UpdateAgendaByAgendaId, the Manager''s approval: an unread alert row for each active Controller, none for the inactive Controller or the Admin',
           'Result 1, Reason 0; changed; ct 1, ct2 1, inactive 0, admin 0',
           @Out + '; ct ' + CAST((SELECT COUNT(*) FROM Alert_User_Map m JOIN Alert_Master am ON am.AlertId = m.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @n AND m.UserId = @CT AND m.ReadStatus = 0) AS VARCHAR(4))
           + ', ct2 ' + CAST((SELECT COUNT(*) FROM Alert_User_Map m JOIN Alert_Master am ON am.AlertId = m.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @n AND m.UserId = @CT2 AND m.ReadStatus = 0) AS VARCHAR(4))
           + ', inactive ' + CAST((SELECT COUNT(*) FROM Alert_User_Map m JOIN Alert_Master am ON am.AlertId = m.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @n AND m.UserId = @CTOFF) AS VARCHAR(4))
           + ', admin ' + CAST((SELECT COUNT(*) FROM Alert_User_Map m JOIN Alert_Master am ON am.AlertId = m.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @n AND m.UserId = @AD) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 7. R4: the Dashboard action item. Meeting F (minutes finalized) with an item of department A (pending), one of
    --    department B (pending) and one of department A that is confirmed; meeting O (minutes open) with an item of
    --    department A. The User and the Manager are of department A.
    ---------------------------------------------------------------------------
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71F', @C, 'ZZ71 test', 'ZZ', DATEADD(DAY, -20, @Today), '10:00', DATEADD(DAY, -25, @Today), 'Close', 'F');
    SET @MF = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71O', @C, 'ZZ71 test', 'ZZ', DATEADD(DAY, -15, @Today), '10:00', DATEADD(DAY, -20, @Today), 'Close', 'Open');
    SET @MO = SCOPE_IDENTITY();

    INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy)
    SELECT 'Z71-R-' + x.No, @C, x.MeetingId, x.DepartmentId, @SubjectTypeId, 'ZZ71 dashboard item ' + x.No, 'Entry', 'ACA', 'New', @Now, @US
    FROM (SELECT 'A' AS No, @MF AS MeetingId, @DA AS DepartmentId
          UNION ALL SELECT 'B', @MF, @DB
          UNION ALL SELECT 'C', @MF, @DA
          UNION ALL SELECT 'O', @MO, @DA) x;
    INSERT INTO Minutes (AgendaId, DecisionTypeId, DueDate, StatusId, CreatedOn, CreatedBy)
    SELECT a.AgendaId, @Followup, DATEADD(DAY, 5, @Today), 0, @Now, @Sys FROM Agenda a WHERE a.AgendaNo LIKE 'Z71-R-%' AND a.CommitteeId = @C;
    INSERT INTO Action_Item (MinutesId, Directions, ActionText, ActionStatus, IsComplied, IsConfirmed, UpdatedOn, UpdatedBy)
    SELECT mi.MinutesId, N'ZZ71', N'ZZ71 text ' + RIGHT(a.AgendaNo, 1), '', 0, CASE WHEN a.AgendaNo = 'Z71-R-C' THEN 1 ELSE 0 END, @Now, @Sys
    FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId WHERE a.AgendaNo LIKE 'Z71-R-%' AND a.CommitteeId = @C;
    SELECT @IA = MAX(CASE WHEN ai.ActionText = N'ZZ71 text A' THEN ai.ActionItemId END), @IB = MAX(CASE WHEN ai.ActionText = N'ZZ71 text B' THEN ai.ActionItemId END),
           @IC = MAX(CASE WHEN ai.ActionText = N'ZZ71 text C' THEN ai.ActionItemId END), @IO = MAX(CASE WHEN ai.ActionText = N'ZZ71 text O' THEN ai.ActionItemId END)
    FROM Action_Item ai WHERE ai.Directions = N'ZZ71';
    SET @IUnknown = (SELECT MAX(ActionItemId) FROM Action_Item) + 1000;

    SET @Bad = NULL;
    DECLARE @Dash TABLE (Ord INT IDENTITY(1,1), Kind CHAR(1), Label VARCHAR(120), UserId INT NULL, ItemId INT NULL, Expected VARCHAR(100));
    INSERT INTO @Dash (Kind, Label, UserId, ItemId, Expected) VALUES
        ('O', 'open, inactive Controller, own-scope item', @CTOFF, @IA, 'Result 0, Reason 8, 0 row(s); unchanged'),
        ('O', 'open, user NULL', NULL, @IA, 'Result 0, Reason 8, 0 row(s); unchanged'),
        ('O', 'open, unknown user', @Unknown, @IA, 'Result 0, Reason 8, 0 row(s); unchanged'),
        ('O', 'open, Executive (no card)', @EX, @IA, 'Result 0, Reason 38, 0 row(s); unchanged'),
        ('O', 'open, Admin (no card)', @AD, @IA, 'Result 0, Reason 38, 0 row(s); unchanged'),
        ('O', 'open, Executive, an item that does not exist (the role first)', @EX, @IUnknown, 'Result 0, Reason 38, 0 row(s); unchanged'),
        ('O', 'open, User, an item that does not exist', @US, @IUnknown, 'Result 0, Reason 4, 0 row(s); unchanged'),
        ('O', 'open, User, item NULL', @US, NULL, 'Result 0, Reason 4, 0 row(s); unchanged'),
        ('O', 'open, Controller, an item that does not exist', @CT, @IUnknown, 'Result 0, Reason 4, 0 row(s); unchanged'),
        ('O', 'open, User, an item of another department', @US, @IB, 'Result 0, Reason 42, 0 row(s); unchanged'),
        ('O', 'open, Manager, an item of another department', @MG, @IB, 'Result 0, Reason 42, 0 row(s); unchanged'),
        ('O', 'open, User, an item whose minutes are not finalized', @US, @IO, 'Result 0, Reason 42, 0 row(s); unchanged'),
        ('O', 'open, User, an item of the own department (the read row is created)', @US, @IA, 'Result 1, Reason 0, 1 row(s); changed'),
        ('O', 'open, User, the same item again', @US, @IA, 'Result 1, Reason 0, 1 row(s); unchanged'),
        ('O', 'open, Management (reads every item)', @MM, @IB, 'Result 1, Reason 0, 1 row(s); changed'),
        ('O', 'open, User, a confirmed item of the own department (read-only on the page)', @US, @IC, 'Result 1, Reason 0, 1 row(s); changed'),
        ('S', 'save, inactive Controller', @CTOFF, @IA, 'Result 0, Reason 8; unchanged'),
        ('S', 'save, user 0', 0, @IA, 'Result 0, Reason 8; unchanged'),
        ('S', 'save, Management (reads only)', @MM, @IA, 'Result 0, Reason 38; unchanged'),
        ('S', 'save, Executive', @EX, @IA, 'Result 0, Reason 38; unchanged'),
        ('S', 'save, Admin', @AD, @IA, 'Result 0, Reason 38; unchanged'),
        ('S', 'save, Management, an item that does not exist (the role first)', @MM, @IUnknown, 'Result 0, Reason 38; unchanged'),
        ('S', 'save, User, an item that does not exist', @US, @IUnknown, 'Result 0, Reason 4; unchanged'),
        ('S', 'save, User, item NULL', @US, NULL, 'Result 0, Reason 4; unchanged'),
        ('S', 'save, User, an item of another department', @US, @IB, 'Result 0, Reason 42; unchanged'),
        ('S', 'save, Manager, an item whose minutes are not finalized', @MG, @IO, 'Result 0, Reason 42; unchanged'),
        ('S', 'save, User, a confirmed item of the own department', @US, @IC, 'Result 0, Reason 26; unchanged'),
        ('S', 'save, Controller, a confirmed item', @CT, @IC, 'Result 0, Reason 26; unchanged'),
        ('S', 'save, User, an item of the own department', @US, @IA, 'Result 1, Reason 0; changed'),
        ('S', 'save, Controller, an item of another department', @CT, @IB, 'Result 1, Reason 0; changed');
    DECLARE @DOrd INT = 1, @DMax INT = (SELECT MAX(Ord) FROM @Dash), @DKind CHAR(1), @DLabel VARCHAR(120), @DUser INT, @DItem INT, @DExp VARCHAR(100);
    WHILE (@DOrd <= @DMax)
    BEGIN
        SELECT @DKind = Kind, @DLabel = Label, @DUser = UserId, @DItem = ItemId, @DExp = Expected FROM @Dash WHERE Ord = @DOrd;
        EXEC #ZZ71_Dash @DKind, @DUser, @DItem, @Out OUTPUT;
        INSERT INTO @T VALUES ('R4: ' + @DLabel, @DExp, @Out);
        SET @DOrd = @DOrd + 1;
    END
    INSERT INTO @T SELECT 'R4: the texts after the calls: only the two allowed saves wrote (items A and B); the confirmed item and the open-minutes item keep theirs',
           'A ZZ71 saved text; B ZZ71 saved text; C ZZ71 text C; O ZZ71 text O',
           'A ' + (SELECT CAST(ActionText AS VARCHAR(50)) FROM Action_Item WHERE ActionItemId = @IA) + '; B ' + (SELECT CAST(ActionText AS VARCHAR(50)) FROM Action_Item WHERE ActionItemId = @IB)
           + '; C ' + (SELECT CAST(ActionText AS VARCHAR(50)) FROM Action_Item WHERE ActionItemId = @IC) + '; O ' + (SELECT CAST(ActionText AS VARCHAR(50)) FROM Action_Item WHERE ActionItemId = @IO);

    ---------------------------------------------------------------------------
    -- 8. Sitting fees (F1, F3, F4) and attendance until Confirmation: meeting 71T, held today, agenda finalized,
    --    minutes open, then finalised (F), then confirmed (C)
    ---------------------------------------------------------------------------
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71T', @C, 'ZZ71 test', 'ZZ', @Today, '10:00', @Today, 'Close', 'Open');
    SET @MA = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71U', @C, 'ZZ71 test', 'ZZ', @Today, '11:00', @Today, 'Close', 'Open');
    SET @MB = SCOPE_IDENTITY();

    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M1', 'ZZ71 member 1', @Desig, 1, @Now, @Sys);
    SET @Mem1 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M2', 'ZZ71 member 2', @Desig, 1, @Now, @Sys);
    SET @Mem2 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M3', 'ZZ71 member 3', @Desig, 1, @Now, @Sys);
    SET @Mem3 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M4', 'ZZ71 member 4', @Desig, 1, @Now, @Sys);
    SET @Mem4 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M5', 'ZZ71 member 5', @Desig, 1, @Now, @Sys);
    SET @Mem5 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M6', 'ZZ71 member 6', @Desig, 1, @Now, @Sys);
    SET @Mem6 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ71M7', 'ZZ71 member 7', @Desig, 1, @Now, @Sys);
    SET @Mem7 = SCOPE_IDENTITY();

    -- Member 1 and 2: one valid tagging, fee 5,000. Member 3: two valid taggings, 1,000 (the older row) and 2,000.
    -- Member 4: one tagging that ended ten days ago (3,000) and an older one that ended too (2,500). Member 5: a valid
    -- tagging whose fee is not applicable but holds 4,000. Member 6: no tagging. Member 7: a valid tagging with fee 0
    -- applicable, and a ceased one with 9,000 (a valid row comes before a ceased row with a higher id).
    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@C, @Mem1, NULL, '2001-01-01', '', 1, 5000, @Now, @Sys);
    SET @CM1 = SCOPE_IDENTITY();
    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@C, @Mem2, NULL, '2001-01-01', '', 1, 5000, @Now, @Sys),
           (@C, @Mem3, NULL, '2001-01-01', '', 1, 1000, @Now, @Sys),
           (@C, @Mem3, NULL, '2002-01-01', '', 1, 2000, @Now, @Sys),
           (@C, @Mem4, NULL, '2001-01-01', @Ceased, 1, 2500, @Now, @Sys),
           (@C, @Mem4, NULL, '2002-01-01', @Ceased, 1, 3000, @Now, @Sys),
           (@C, @Mem5, NULL, '2001-01-01', '', 0, 4000, @Now, @Sys),
           (@C, @Mem7, NULL, '2001-01-01', '', 1, 0, @Now, @Sys),
           (@C, @Mem7, NULL, '2002-01-01', @Ceased, 1, 9000, @Now, @Sys);

    DECLARE @Att TABLE (Ord INT IDENTITY(1,1), Label VARCHAR(200), MemberId INT, MemberOf VARCHAR(5), Att VARCHAR(5), Pre VARCHAR(20) NULL, Expected VARCHAR(200));
    INSERT INTO @Att (Label, MemberId, MemberOf, Att, Pre, Expected) VALUES
        ('fee table row 1: no row, Present: the tagging fee', @Mem1, 'C', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) C P 5000.00'),
        ('the tagging fee is raised to 7,000, then fee table row 3: stored Present, Present again: the stored fee is kept', @Mem1, 'C', 'P', 'fee7000', 'Result 1, Reason 0; unchanged; 1 row(s) C P 5000.00'),
        ('a member in both grids: the same member saved from the meeting-member grid, Present: still one row, a committee-member row, the stored fee kept', @Mem1, 'M', 'P', NULL, 'Result 1, Reason 0; unchanged; 1 row(s) C P 5000.00'),
        ('fee table row 5: stored Present, Absent: 0', @Mem1, 'C', 'A', NULL, 'Result 1, Reason 0; changed; 1 row(s) C A 0.00'),
        ('fee table row 6: stored Absent, Absent again: 0', @Mem1, 'C', 'A', NULL, 'Result 1, Reason 0; unchanged; 1 row(s) C A 0.00'),
        ('fee table row 4: stored Absent, Present: the tagging fee as it is now (7,000)', @Mem1, 'C', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) C P 7000.00'),
        ('fee table row 2: no row, Absent: 0', @Mem2, 'C', 'A', NULL, 'Result 1, Reason 0; changed; 1 row(s) C A 0.00'),
        ('two valid taggings (1,000 and 2,000): saved (no error), the fee of the row with the highest id', @Mem3, 'C', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) C P 2000.00'),
        ('no valid tagging, a new committee-member row: refused as before (step 16), nothing written', @Mem4, 'C', 'P', NULL, 'Result 0, Reason 0; unchanged; 0 row(s)'),
        ('no valid tagging, saved from the meeting-member grid: the fee of the latest tagging row (3,000)', @Mem4, 'M', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) M P 3000.00'),
        ('IsFeeApplicable = 0 with a fee of 4,000 in the row: 0', @Mem5, 'C', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) C P 0.00'),
        ('no tagging at all, from the meeting-member grid, Present: 0 (not NULL)', @Mem6, 'M', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) M P 0.00'),
        ('a valid tagging (fee 0) and a ceased one with a higher id (9,000): the valid row', @Mem7, 'C', 'P', NULL, 'Result 1, Reason 0; changed; 1 row(s) C P 0.00'),
        ('a Manager as the acting user: refused as before (Reason 38), nothing written', @Mem2, 'C', 'P', 'manager', 'Result 0, Reason 38; unchanged; 1 row(s) C A 0.00'),
        ('after Minutes Finalisation (minutes status F), stored Absent, Present: saved, the tagging fee', @Mem2, 'C', 'P', 'statusF', 'Result 1, Reason 0; changed; 1 row(s) C P 5000.00'),
        ('after Minutes Finalisation, the tagging fee is raised to 6,000, then Present again: the stored fee is kept', @Mem2, 'C', 'P', 'fee6000', 'Result 1, Reason 0; unchanged; 1 row(s) C P 5000.00'),
        ('after Minutes Finalisation, Present to Absent: saved, 0', @Mem2, 'C', 'A', NULL, 'Result 1, Reason 0; changed; 1 row(s) C A 0.00'),
        ('after Minutes Finalisation, a member with no row yet (meeting-member grid): saved, a new row', @Mem6, 'M', 'P', 'nomem6', 'Result 1, Reason 0; changed; 1 row(s) M P 0.00'),
        ('after Minutes Finalisation, a Manager as the acting user: refused (Reason 38), nothing written', @Mem2, 'C', 'P', 'manager', 'Result 0, Reason 38; unchanged; 1 row(s) C A 0.00'),
        ('after Confirmation (minutes status C), Present to Absent: refused (Reason 43), nothing written', @Mem1, 'C', 'A', 'statusC', 'Result 0, Reason 43; unchanged; 1 row(s) C P 7000.00'),
        ('after Confirmation, Present to Present: refused (Reason 43), nothing written', @Mem3, 'C', 'P', NULL, 'Result 0, Reason 43; unchanged; 1 row(s) C P 2000.00'),
        ('after Confirmation, Absent to Present: refused (Reason 43), nothing written, no fee set', @Mem2, 'C', 'P', NULL, 'Result 0, Reason 43; unchanged; 1 row(s) C A 0.00'),
        ('after Confirmation, a member with no row yet: refused (Reason 43), no row', @Mem6, 'M', 'P', 'nomem6', 'Result 0, Reason 43; unchanged; 0 row(s)'),
        ('after Confirmation, a Manager as the acting user: the acting user is refused first (Reason 38), nothing written', @Mem1, 'C', 'A', 'manager', 'Result 0, Reason 38; unchanged; 1 row(s) C P 7000.00');
    DECLARE @TOrd INT = 1, @TMax INT = (SELECT MAX(Ord) FROM @Att), @TLabel VARCHAR(200), @TMem INT, @TOf VARCHAR(5), @TAtt VARCHAR(5), @TPre VARCHAR(20), @TExp VARCHAR(200), @TBy INT;
    WHILE (@TOrd <= @TMax)
    BEGIN
        SELECT @TLabel = Label, @TMem = MemberId, @TOf = MemberOf, @TAtt = Att, @TPre = Pre, @TExp = Expected FROM @Att WHERE Ord = @TOrd;
        SET @TBy = @CT;
        IF (@TPre = 'fee7000') UPDATE Committee_Member SET ApplicableFee = 7000 WHERE CommitteeMemberId = @CM1;
        IF (@TPre = 'fee6000') UPDATE Committee_Member SET ApplicableFee = 6000 WHERE CommitteeId = @C AND MemberId = @Mem2;
        IF (@TPre = 'manager') SET @TBy = @MG;
        IF (@TPre = 'statusF') UPDATE Meeting SET MinutesStatus = 'F' WHERE MeetingId = @MA;
        IF (@TPre = 'nomem6') DELETE FROM Attendance WHERE MeetingId = @MA AND MemberId = @Mem6;
        IF (@TPre = 'statusC') UPDATE Meeting SET MinutesStatus = 'C' WHERE MeetingId = @MA;
        SET @Txt = N'EXEC spr_UpdateAttendance @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MA AS NVARCHAR(12))
                 + N', @MemberOf = ''' + @TOf + N''', @MemberId = ' + CAST(@TMem AS NVARCHAR(12)) + N', @Attendance = ''' + @TAtt + N''', @UpdatedBy = ' + CAST(@TBy AS NVARCHAR(12));
        EXEC #ZZ71_Call @Txt, @Out OUTPUT;
        INSERT INTO @T SELECT 'Fees: ' + @TLabel, @TExp,
               @Out + '; ' + CAST((SELECT COUNT(*) FROM Attendance WHERE MeetingId = @MA AND MemberId = @TMem) AS VARCHAR(4)) + ' row(s)'
               + ISNULL((SELECT TOP 1 ' ' + MemberOf + ' ' + Attendance + ' ' + ISNULL(CAST(SittingFees AS VARCHAR(30)), 'NULL')
                         FROM Attendance WHERE MeetingId = @MA AND MemberId = @TMem ORDER BY AttendanceId), '');
        SET @TOrd = @TOrd + 1;
    END

    ---------------------------------------------------------------------------
    -- 9. F5: the fee total of member 1 (7,000 as a committee member) with a row of another meeting that is not a
    --    committee-member row (999)
    ---------------------------------------------------------------------------
    INSERT INTO Attendance (CommitteeId, MeetingId, MemberOf, MemberId, Attendance, SittingFees, UpdatedOn, UpdatedBy)
    VALUES (@C, @MB, 'M', @Mem1, 'P', 999, @Now, @CT);
    DELETE FROM #Tot;
    INSERT INTO #Tot EXEC spr_GetTotAmtByMemberId @MemberId = @Mem1, @FromDate = @Today, @ToDate = @Tomorrow;
    INSERT INTO @T SELECT 'F5: the total of member 1 counts the committee-member row only (the view holds both rows: 7,999 in all)',
           'total 7000.00; all rows of the view 7999.00; committee-member rows 7000.00',
           'total ' + ISNULL((SELECT CAST(TOTAMT AS VARCHAR(30)) FROM #Tot), 'NULL')
           + '; all rows of the view ' + ISNULL(CAST((SELECT SUM(SittingFees) FROM View_Attendance WHERE MemberId = @Mem1 AND MeetingDate BETWEEN @Today AND @Tomorrow) AS VARCHAR(30)), 'NULL')
           + '; committee-member rows ' + ISNULL(CAST((SELECT SUM(SittingFees) FROM View_Attendance WHERE MemberId = @Mem1 AND MemberOf = 'C' AND MeetingDate BETWEEN @Today AND @Tomorrow) AS VARCHAR(30)), 'NULL');
    DELETE FROM #Tot;
    INSERT INTO #Tot EXEC spr_GetTotAmtByMemberId @MemberId = @Mem6, @FromDate = @Today, @ToDate = @Tomorrow;
    INSERT INTO @T SELECT 'F5: a member with no committee-member row in the period: one row, no amount (as before for a member without rows)', '1 row(s), NULL',
           CAST((SELECT COUNT(*) FROM #Tot) AS VARCHAR(4)) + ' row(s), ' + ISNULL((SELECT CAST(TOTAMT AS VARCHAR(30)) FROM #Tot), 'NULL');

    ---------------------------------------------------------------------------
    -- 10. The chairman until Minutes Confirmation (owner rule 2026-12-12): meeting 71U, held today, agenda finalized
    ---------------------------------------------------------------------------
    DECLARE @Ch TABLE (Ord INT IDENTITY(1,1), Label VARCHAR(200), ChairId INT, Pre VARCHAR(20) NULL, Expected VARCHAR(200));
    INSERT INTO @Ch (Label, ChairId, Pre, Expected) VALUES
        ('minutes open: saved (as before)', @Mem1, NULL, 'Result 1, Reason 0; changed; chairman member 1'),
        ('after Minutes Finalisation (minutes status F): saved', @Mem2, 'statusF', 'Result 1, Reason 0; changed; chairman member 2'),
        ('after Minutes Finalisation, a member not on the committee on the meeting date: refused as before (Reason 9), nothing written', @Mem4, NULL, 'Result 0, Reason 9, ZZ71 member 4; unchanged; chairman member 2'),
        ('after Minutes Finalisation, a Manager as the acting user: refused (Reason 38), nothing written', @Mem1, 'manager', 'Result 0, Reason 38; unchanged; chairman member 2'),
        ('after Confirmation (minutes status C): refused (Reason 43), nothing written', @Mem1, 'statusC', 'Result 0, Reason 43; unchanged; chairman member 2'),
        ('after Confirmation, the same chairman again: refused (Reason 43), nothing written', @Mem2, NULL, 'Result 0, Reason 43; unchanged; chairman member 2'),
        ('after Confirmation, a Manager as the acting user: the acting user is refused first (Reason 38), nothing written', @Mem1, 'manager', 'Result 0, Reason 38; unchanged; chairman member 2');
    DECLARE @COrd INT = 1, @CMax INT = (SELECT MAX(Ord) FROM @Ch), @CLabel VARCHAR(200), @CChair INT, @CPre VARCHAR(20), @CExp VARCHAR(200), @CBy INT;
    WHILE (@COrd <= @CMax)
    BEGIN
        SELECT @CLabel = Label, @CChair = ChairId, @CPre = Pre, @CExp = Expected FROM @Ch WHERE Ord = @COrd;
        SET @CBy = @CT;
        IF (@CPre = 'manager') SET @CBy = @MG;
        IF (@CPre = 'statusF') UPDATE Meeting SET MinutesStatus = 'F' WHERE MeetingId = @MB;
        IF (@CPre = 'statusC') UPDATE Meeting SET MinutesStatus = 'C' WHERE MeetingId = @MB;
        SET @Txt = N'EXEC spr_UpdateMeetingChairman @MeetingId = ' + CAST(@MB AS NVARCHAR(12)) + N', @CommitteeId = ' + CAST(@C AS NVARCHAR(12))
                 + N', @ChairmanNameId = ' + CAST(@CChair AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CBy AS NVARCHAR(12));
        EXEC #ZZ71_Call @Txt, @Out OUTPUT;
        INSERT INTO @T SELECT 'Chairman: ' + @CLabel, @CExp,
               @Out + '; chairman ' + ISNULL((SELECT CASE m.ChairmanNameId WHEN @Mem1 THEN 'member 1' WHEN @Mem2 THEN 'member 2' ELSE 'another' END
                                              FROM Meeting m WHERE m.MeetingId = @MB AND m.ChairmanNameId IS NOT NULL), 'none');
        SET @COrd = @COrd + 1;
    END

    ---------------------------------------------------------------------------
    -- 11. Minutes Confirmation and the attendance rule of Minutes Finalisation (owner 2026-12-12): meeting 71V, created
    --     now (after step 23), minutes finalised, chairman member 1, no attendance; meeting 71W, an older meeting
    --     (no CreatedOn), minutes finalised, no chairman and no attendance
    ---------------------------------------------------------------------------
    DECLARE @MV INT, @MW INT;
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus, ChairmanNameId, CreatedOn, CreatedBy)
    VALUES ('71V', @C, 'ZZ71 test', 'ZZ', @Today, '12:00', @Today, 'Close', 'F', @Mem1, @Now, @CT);
    SET @MV = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('71W', @C, 'ZZ71 test', 'ZZ', @Today, '13:00', @Today, 'Close', 'F');
    SET @MW = SCOPE_IDENTITY();

    INSERT INTO @T SELECT 'Confirmation: the two meetings as the workflow state reads them (new, attendance entered): 71V new and not entered, 71W older',
           '71V 1,0; 71W 0,0',
           '71V ' + ISNULL((SELECT CAST(IsNew AS VARCHAR(2)) + ',' + CAST(AttendanceRecorded AS VARCHAR(2)) FROM dbo.fn_WorkflowState(@MV)), 'none')
           + '; 71W ' + ISNULL((SELECT CAST(IsNew AS VARCHAR(2)) + ',' + CAST(AttendanceRecorded AS VARCHAR(2)) FROM dbo.fn_WorkflowState(@MW)), 'none');

    DECLARE @Cf TABLE (Ord INT IDENTITY(1,1), Label VARCHAR(200), Mtg CHAR(1), Pre VARCHAR(20) NULL, Expected VARCHAR(200));
    INSERT INTO @Cf (Label, Mtg, Pre, Expected) VALUES
        ('a chairman but no attendance row: refused (Reason 18), nothing written', 'V', NULL, 'Result 0, Reason 18; unchanged; minutes F'),
        ('every member saved Absent after Finalisation (the attendance save allows it): refused (Reason 18), nothing written', 'V', 'absent', 'Result 0, Reason 18; unchanged; minutes F'),
        ('a member present but no chairman: refused (Reason 18), nothing written', 'V', 'nochair', 'Result 0, Reason 18; unchanged; minutes F'),
        ('the rule not met and a Manager as the acting user: the acting user is refused first (Reason 38), nothing written', 'V', 'manager', 'Result 0, Reason 38; unchanged; minutes F'),
        ('a chairman and one member present: confirmed', 'V', 'chair', 'Result 1, Reason 0; changed; minutes C'),
        ('confirmed again (another tab): refused as before (Reason 3, C), nothing written', 'V', NULL, 'Result 0, Reason 3, C; unchanged; minutes C'),
        ('an older meeting (created before step 23) with no chairman and no attendance: confirmed as before', 'W', NULL, 'Result 1, Reason 0; changed; minutes C');
    DECLARE @FOrd INT = 1, @FMax INT = (SELECT MAX(Ord) FROM @Cf), @FLabel VARCHAR(200), @FMtg CHAR(1), @FPre VARCHAR(20), @FExp VARCHAR(200), @FBy INT, @FId INT;
    WHILE (@FOrd <= @FMax)
    BEGIN
        SELECT @FLabel = Label, @FMtg = Mtg, @FPre = Pre, @FExp = Expected FROM @Cf WHERE Ord = @FOrd;
        SET @FBy = @CT;
        SET @FId = CASE WHEN @FMtg = 'V' THEN @MV ELSE @MW END;
        IF (@FPre = 'manager') SET @FBy = @MG;
        IF (@FPre = 'absent')
        BEGIN
            -- through the procedure, as the Attendance page saves it (minutes finalised): member 1 Present, then Absent
            SET @Txt = N'EXEC spr_UpdateAttendance @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MeetingId = ' + CAST(@MV AS NVARCHAR(12))
                     + N', @MemberOf = ''C'', @MemberId = ' + CAST(@Mem1 AS NVARCHAR(12)) + N', @Attendance = ''P'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
            EXEC #ZZ71_Call @Txt, @Out OUTPUT;
            SET @Txt = REPLACE(@Txt, N'@Attendance = ''P''', N'@Attendance = ''A''');
            EXEC #ZZ71_Call @Txt, @Out OUTPUT;
        END
        IF (@FPre = 'nochair')
        BEGIN
            UPDATE Attendance SET Attendance = 'P' WHERE MeetingId = @MV AND MemberId = @Mem1;
            UPDATE Meeting SET ChairmanNameId = NULL WHERE MeetingId = @MV;
        END
        IF (@FPre = 'chair') UPDATE Meeting SET ChairmanNameId = @Mem1 WHERE MeetingId = @MV;
        SET @Txt = N'EXEC spr_MinutesConfirmByMeetingId @MeetingId = ' + CAST(@FId AS NVARCHAR(12)) + N', @UserId = ' + CAST(@FBy AS NVARCHAR(12));
        EXEC #ZZ71_Call @Txt, @Out OUTPUT;
        INSERT INTO @T SELECT 'Confirmation: ' + @FLabel, @FExp,
               @Out + '; minutes ' + ISNULL((SELECT ISNULL(MinutesStatus, 'Open') FROM Meeting WHERE MeetingId = @FId), 'none');
        SET @FOrd = @FOrd + 1;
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
INSERT INTO @After
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
INSERT INTO @After
SELECT 'Committee_Member', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Committee_Member;
INSERT INTO @After
SELECT 'Check constraints named ZZ71', CAST(COUNT(*) AS VARCHAR(12)) FROM sys.check_constraints WHERE name LIKE 'ZZ71%';
DECLARE @S1 VARCHAR(1000);
EXEC #ZZ71_Snap @S1 OUTPUT;
INSERT INTO @After VALUES ('Agenda, meetings, alerts, minutes, action items, attendance, audit trail', @S1);

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before (count and checksum)', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: no ZZ71 row is left (departments, users, committees, members)', '0',
       CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ71%') + (SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz71%')
          + (SELECT COUNT(*) FROM Committee WHERE CommitteeCode = 'Z71') + (SELECT COUNT(*) FROM Member WHERE MemberCode LIKE 'ZZ71%') AS VARCHAR(12));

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
DROP TABLE #Mail;
DROP TABLE #Tot;
DROP TABLE #AI;
DROP PROCEDURE #ZZ71_Snap;
DROP PROCEDURE #ZZ71_Call;
DROP PROCEDURE #ZZ71_Item;
DROP PROCEDURE #ZZ71_Dash;
GO

SET NOEXEC OFF;
GO

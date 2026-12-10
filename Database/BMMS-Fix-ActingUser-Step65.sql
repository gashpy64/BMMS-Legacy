/* ============================================================================
   BMMS - Acting-user checks and business rules in the meeting, agenda and
   minutes procedures; one business date (step 65, step SP3b2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner requirement SP3, items 2, 3 and 4 (plan approved 2026-12-09;
   SP3b was split into SP3b1 (no database step), SP3b2 = step 65 and
   SP3b3 = step 66). These procedures trusted the page alone: a direct call
   with any user id (or none) changed meetings, members, attendance, agenda
   items and minutes. The page rules on the agenda (owner, approval status,
   meeting date) and on a past meeting were not checked on the server. The
   pages used the web server's clock and the procedures the database
   server's; on Azure both are UTC, so "today" stayed yesterday in India
   until 05:30.

   Objects (marker ActingUser-Step65)
     App_Setting BusinessUtcOffsetMinutes  NEW row, 330 (India); added only
                             when missing.
     fn_BusinessToday        NEW scalar function: UTC plus that offset, as
                             a date.
     spr_GetBusinessToday    NEW: the business date for the pages.
     fn_ActingUserRefusal    NEW inline function: Reason 8 (acting user
                             missing or inactive), 38 (role not allowed), 0.
     fn_AgendaItemRefusal    NEW inline function: the Agenda Entry rules,
                             Reason 40 (not your item), 20 (meeting date
                             passed), 39 (approved or rejected), 0.
     16 procedures REPLACED, each keeping its earlier markers:
       Controller: spr_AgendaFinalizeByMeetingId (new @ActingUserId),
         spr_UpdateMinutes (@UpdatedBy), spr_MinutesFinalizeByMeetingId
         (@UserId), spr_MinutesConfirmByMeetingId (@UserId),
         spr_UpdateAgendaShortText (@UpdatedBy).
       Admin or Controller: spr_AddEditMeeting (@CreatedBy / @UpdatedBy;
         Update of a past meeting refused, Reason 20; business date),
         spr_DeleteMeetingByMeetingId (new @ActingUserId; business date),
         spr_AddEditMeetingMember (@CreatedBy / @UpdatedBy),
         spr_DeleteMeetingMemberByMeetingMemberId (new @ActingUserId),
         spr_UpdateMeetingChairman (new @ActingUserId),
         spr_UpdateAttendance (@UpdatedBy; the result row gains Reason and
         ReasonDetail).
       Manager or User: spr_GetAgendaByMeetingIdDeptId (@UserId; no rows
         otherwise).
       Agenda Entry: spr_AddEditAgenda (User), spr_AddEditAgendaByManager
         (Manager), spr_AddEditAgendaByController (Controller),
         spr_DeleteAgendaByAgendaId (Controller): role, meeting date, and
         for the User and the Manager the owner and approval-status rules.
     A new @ActingUserId has no default: a build before SP3b2 fails on these
     calls (fail closed). Install step 65 and the SP3b2 build together.
   Not changed: the THROW in the CATCH of 14 of these procedures stays as it
   was (no new THROW; Known item SP3b2).

   Re-run rule: the earlier steps whose Fix script also creates one of the 16
   procedures (re-running one brings back the text without the check):
     spr_AgendaFinalizeByMeetingId              6, 15
     spr_UpdateMinutes                          6, 16, 17, 18, 23, 31, 38, 58 (Rollback 38, 58)
     spr_MinutesFinalizeByMeetingId             8, 15, 17, 18, 23, 55 (Rollback 55)
     spr_MinutesConfirmByMeetingId              15
     spr_UpdateAgendaShortText                  16, 23, 31
     spr_AddEditMeeting                         16, 17, 18, 24, 53, 55 (Rollback 53, 55)
     spr_DeleteMeetingByMeetingId               D1
     spr_AddEditMeetingMember                   15, 21
     spr_DeleteMeetingMemberByMeetingMemberId   15
     spr_UpdateMeetingChairman                  6, 15, 16, 23
     spr_UpdateAttendance                       12, 15, 16, 23
     spr_GetAgendaByMeetingIdDeptId             33, 54 (Rollback 33, 54)
     spr_AddEditAgenda                          16, 17, 18, 20, 31, 36, 37, 53 (Rollback 36, 37, 53)
     spr_AddEditAgendaByManager                 16, 17, 18, 31, 35, 36, 37, 53, 54, 59 (Rollback 35, 36, 37, 53, 54, 59)
     spr_AddEditAgendaByController              16, 17, 18, 31, 35, 36, 37, 53, 59 (Rollback 35, 36, 37, 53, 59)
     spr_DeleteAgendaByAgendaId                 6, 16
   After such a re-run BMMS-Check-InstalledSteps.sql reads step 65 Partly:
   run this script again (after step 64).

   Order: installed after step 64, together with the SP3b2 build. Needs the
   16 procedures at their latest earlier text (the markers listed in the
   guard below); it stops otherwise. Safe to run again.

   BMMS-Rollback-ActingUser-Step65.sql puts back the earlier text of the 16
   procedures letter for letter and drops the four new objects and the
   setting row.

   It has no USE line: select the database in SSMS first (the test copy, then
   BMMS). It stops if the current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII.
   If you install from the command line, use sqlcmd -I (quoted identifiers ON);
   installing from SSMS already does this.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Missing NVARCHAR(2000);

SELECT @Missing = ISNULL(@Missing + ', ', '') + g.Name
FROM (VALUES
        ('spr_AgendaFinalizeByMeetingId', 'MeetingLocks-Step15'),
        ('spr_UpdateMinutes', 'ConfirmedDecision-Step58'),
        ('spr_MinutesFinalizeByMeetingId', 'InactiveUsers-Step55'),
        ('spr_MinutesConfirmByMeetingId', 'MeetingLocks-Step15'),
        ('spr_UpdateAgendaShortText', 'UnicodeText-Step31'),
        ('spr_AddEditMeeting', 'InactiveUsers-Step55'),
        ('spr_DeleteMeetingByMeetingId', 'MeetingDelete-D1'),
        ('spr_AddEditMeetingMember', 'MemberTypes-Step21'),
        ('spr_DeleteMeetingMemberByMeetingMemberId', 'MeetingLocks-Step15'),
        ('spr_UpdateMeetingChairman', 'WorkflowOrder-Step23'),
        ('spr_UpdateAttendance', 'WorkflowOrder-Step23'),
        ('spr_GetAgendaByMeetingIdDeptId', 'ManagerScope-Step54'),
        ('spr_AddEditAgenda', 'DepartmentApprovers-Step53'),
        ('spr_AddEditAgendaByManager', 'ManagerNewItem-Step59'),
        ('spr_AddEditAgendaByController', 'ManagerNewItem-Step59'),
        ('spr_DeleteAgendaByAgendaId', 'MeetingLocks-Step16')
     ) g(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + g.Name)), '') NOT LIKE '%' + g.Marker + '%';

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%SmtpTls-Step64%')
BEGIN
    RAISERROR('Step 64 (BMMS-Fix-SmtpTls-Step64.sql) is not installed in "%s". The steps are installed in order: run step 64 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Missing IS NOT NULL)
BEGIN
    RAISERROR('These procedures are not at their earlier step text in "%s": %s. Run BMMS-Check-InstalledSteps.sql and install the missing steps first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase, @Missing);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- The setting BusinessUtcOffsetMinutes (added only when it is missing; a re-run keeps the value)
-------------------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'BusinessUtcOffsetMinutes')
BEGIN
    INSERT INTO dbo.App_Setting (SettingCode, SettingValue, [Description])
    VALUES ('BusinessUtcOffsetMinutes', '330',
            'ActingUser-Step65: minutes added to UTC for the business date of the meeting and agenda rules (330 = India, UTC+05:30). Whole minutes from -840 to 840; any other value counts as 330.');
    PRINT 'Setting BusinessUtcOffsetMinutes added with 330 (India time).';
END
ELSE
    PRINT 'Setting BusinessUtcOffsetMinutes already there; its value is kept.';
GO

-------------------------------------------------------------------------------
-- fn_BusinessToday (new): the business date, one source for the rules of this step
-------------------------------------------------------------------------------
-- ActingUser-Step65 (step SP3b2): the date of "today" for the meeting and agenda rules and the Notice: UTC plus the
-- minutes of App_Setting BusinessUtcOffsetMinutes (default 330, India time, which has no daylight saving). The same
-- date locally and on Azure (Azure SQL GETDATE() and the App Service clock are UTC), so a meeting dated yesterday in
-- India is closed from 00:00 India time, not from 05:30. A missing or unreadable setting, or one outside -840 to 840,
-- counts as 330. The page reads the same date through spr_GetBusinessToday.
CREATE OR ALTER FUNCTION [dbo].[fn_BusinessToday]()
RETURNS DATE
AS
BEGIN
    DECLARE @Text VARCHAR(250);
    DECLARE @Minutes INT;

    SET @Text = (SELECT LTRIM(RTRIM(SettingValue)) FROM dbo.App_Setting WHERE SettingCode = 'BusinessUtcOffsetMinutes');
    SET @Minutes = 330;

    IF (@Text IS NOT NULL AND LEN(@Text) BETWEEN 1 AND 4
        AND ((LEFT(@Text, 1) = '-' AND LEN(@Text) > 1 AND SUBSTRING(@Text, 2, 3) NOT LIKE '%[^0-9]%')
             OR @Text NOT LIKE '%[^0-9]%'))
    BEGIN
        IF (CAST(@Text AS INT) BETWEEN -840 AND 840)
            SET @Minutes = CAST(@Text AS INT);
    END

    RETURN CAST(DATEADD(MINUTE, @Minutes, GETUTCDATE()) AS DATE);
END
GO

-------------------------------------------------------------------------------
-- spr_GetBusinessToday (new): the business date for the pages
-------------------------------------------------------------------------------
-- ActingUser-Step65 (step SP3b2): one row, BusinessToday (date). Common.BusinessToday() reads it once per request, so
-- the page rules and the procedures use the same date.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetBusinessToday]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT dbo.fn_BusinessToday() AS BusinessToday;
END
GO

-------------------------------------------------------------------------------
-- fn_ActingUserRefusal (new): is the acting user active and of one of the page's roles?
-------------------------------------------------------------------------------
-- ActingUser-Step65 (step SP3b2): one row, Reason: 8 the acting user is missing, 0, NULL or inactive; 38 the user's role
-- is not in @Roles (role codes separated by commas, for example 'admin,controller'); 0 allowed. The role is read from
-- Users.RoleId now (AccountStatus = 1), the rule of fn_AgendaChangeRefusal and fn_GovernanceRefusal. The protected
-- system account has the Admin role: it is allowed where the page allows the Admin and refused (38) elsewhere.
CREATE OR ALTER FUNCTION [dbo].[fn_ActingUserRefusal]
(
@ActingUserId INT,
@Roles VARCHAR(100)
)
RETURNS TABLE
AS
RETURN
SELECT
CAST(CASE WHEN a.RoleCode IS NULL THEN 8
          WHEN CHARINDEX(',' + a.RoleCode + ',', ',' + REPLACE(ISNULL(@Roles, ''), ' ', '') + ',') = 0 THEN 38   -- an exact match (no LIKE wildcards from a role code)
          ELSE 0 END AS INT) AS Reason
FROM (SELECT 1 AS One) d
LEFT JOIN (SELECT r.RoleCode FROM dbo.Users u INNER JOIN dbo.Roles r ON r.RoleId = u.RoleId
           WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1) a ON 1 = 1;
GO

-------------------------------------------------------------------------------
-- fn_AgendaItemRefusal (new): the rules of Agenda Entry for a new item, an Update and a delete
-------------------------------------------------------------------------------
-- ActingUser-Step65 (step SP3b2): one row, Reason and ReasonDetail, the rules the Agenda Entry page applies (page rule
-- MeetingMgr.IsMeetingOpenForChange, CheckItemAccess and the Edit check of the approval status):
--   40  an Update by the User role of an item another user entered (ReasonDetail empty);
--   20  the meeting date is before the business date (dbo.fn_BusinessToday); a meeting with no date stays open;
--   39  an Update the role may no longer make: the User once the Manager or the Controller approved or rejected the
--       item, the Manager once the Controller approved or rejected it. ReasonDetail who and what, as the page says it:
--       'Manager:Rejected' when the Manager rejected it, otherwise 'Controller:<status>' when the Controller decided,
--       otherwise 'Manager:<status>';
--   0   allowed. The Controller (and a delete) has the meeting-date rule only.
-- @AgendaId NULL for a new item (the meeting-date rule only). The caller locks the agenda and meeting rows first.
CREATE OR ALTER FUNCTION [dbo].[fn_AgendaItemRefusal]
(
@MeetingId INT,
@AgendaId INT,
@ActingUserId INT,
@RoleCode VARCHAR(20)
)
RETURNS TABLE
AS
RETURN
SELECT
x.Reason,
CAST(CASE WHEN x.Reason <> 39 THEN ''
          WHEN x.Ctrl IN ('Approved', 'Rejected') AND x.Mgr = 'Rejected' THEN 'Manager:Rejected'
          WHEN x.Ctrl IN ('Approved', 'Rejected') THEN 'Controller:' + x.Ctrl
          ELSE 'Manager:' + x.Mgr END AS NVARCHAR(2000)) AS ReasonDetail
FROM
(
    SELECT
    CAST(CASE WHEN a.AgendaId IS NOT NULL AND @RoleCode = 'user' AND ISNULL(a.CreatedBy, -1) <> ISNULL(@ActingUserId, -2) THEN 40
              WHEN m.MeetingDate IS NOT NULL AND CAST(m.MeetingDate AS DATE) < dbo.fn_BusinessToday() THEN 20
              WHEN a.AgendaId IS NOT NULL AND @RoleCode IN ('user', 'manager')
                   AND ISNULL(a.ControllerApprovedStatus, '') IN ('Approved', 'Rejected') THEN 39
              WHEN a.AgendaId IS NOT NULL AND @RoleCode = 'user'
                   AND ISNULL(a.MgrApprovedStatus, '') IN ('Approved', 'Rejected') THEN 39
              ELSE 0 END AS INT) AS Reason,
    ISNULL(a.ControllerApprovedStatus, '') AS Ctrl,
    ISNULL(a.MgrApprovedStatus, '') AS Mgr
    FROM (SELECT 1 AS One) d
    LEFT JOIN dbo.Meeting m ON m.MeetingId = @MeetingId
    LEFT JOIN dbo.Agenda a ON a.AgendaId = @AgendaId
) x;
GO

-------------------------------------------------------------------------------
-- spr_AgendaFinalizeByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Agenda finalize - only from AgendaStatus 'Open' (MeetingLocks-Step15). The minutes of
-- the meeting are deleted and re-created, so their action items go first (FK #5).
-- ActingUser-Step65 (step SP3b2): @ActingUserId (new, no default; the session user of Agenda Finalization):
-- refused unless an active Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_AgendaFinalizeByMeetingId]
@MeetingId INT,
@ActingUserId INT   -- ActingUser-Step65
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @AgendaStatus VARCHAR(50);
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaFinalize;

		SELECT @AgendaStatus = ISNULL(AgendaStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@AgendaStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@AgendaStatus <> 'Open')
		BEGIN
			SET @Reason = 3;
			SET @Detail = @AgendaStatus;
		END
		ELSE
		BEGIN
			-- FK #5
			DELETE FROM Action_Item WHERE
			MinutesId IN (SELECT MinutesId FROM Minutes WHERE
				AgendaId IN (SELECT AgendaId FROM Agenda WHERE MeetingId = @MeetingId));

			DELETE FROM Minutes WHERE
			AgendaId IN (SELECT AgendaId FROM Agenda WHERE MeetingId = @MeetingId);

			INSERT INTO Minutes
			(
			AgendaId, DecisionTypeId, Directions, ActualResolution,
			CreatedOn, CreatedBy, UpdatedOn, UpdatedBy
			)
			(
			SELECT
			AgendaId, 3, ' ', ProposedResolution,
			GETDATE(), 1, GETDATE(), 1
			FROM Agenda
			WHERE MeetingId = @MeetingId
			AND
			ControllerApprovedStatus = 'Approved'
			);

			UPDATE Meeting SET
			AgendaStatus = 'Close'
			WHERE MeetingId = @MeetingId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AgendaFinalize;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateMinutes (replaced)
-------------------------------------------------------------------------------
GO


-- Minutes update - refused once the minutes are confirmed (MeetingLocks-Step16). The new action item is
-- mapped to the agenda creator only if that user still exists (FK #5, step 6). An inactive creator gets
-- no new row and the item goes to the active Controllers instead (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- WorkflowOrder-Step23: a meeting created after step 23 needs the agenda finalized (17) and attendance entered (18).
-- UnicodeText-Step31: @Directions, @ActualResolution and @ShortText are NVARCHAR(MAX) (were TEXT)
-- MinutesDueDate-Step38: @DueDate (optional, last). Code 'All': any decision other than Followup (DecisionTypeId 1) stores NULL;
-- a Followup stores a passed date without its time, clears the date for an explicit NULL, and refuses a date before
-- the meeting date (Reason 22, ReasonDetail the meeting date dd-Mon-yyyy; nothing is saved); a change of the stored
-- due date writes one Audit_Trail_Master row (Minutes, DueDate). Codes 'Directions' and 'ActualResolution' leave it
-- DueDateKeep-Step38: @DueDate not passed (the default 9999-12-31) keeps the stored date of a Followup, so a caller that does not
-- know the parameter (an older build, the older tests) never clears it; an explicit 9999-12-31 counts as not passed
-- ConfirmedDecision-Step58 (step FU3): Code 'All' reads the minute's action item under UPDLOCK, HOLDLOCK. A decision other than
-- Followup (also NULL) for a minute whose action item is confirmed is refused (Reason 35, ReasonDetail the AgendaNo; nothing is
-- written). A minute that stays Followup with a confirmed item saves the Minutes row and the Short Text as before but writes
-- nothing to Action_Item or ActionItem_User_Map. A Pending or reopened item is handled as before
-- ActingUser-Step65 (step SP3b2): @UpdatedBy is the acting user (the session user of Update Minutes): refused unless
-- an active Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateMinutes]
@Code VARCHAR(50),
@MinutesId INT,
@DecisionTypeId INT,
@Directions NVARCHAR(MAX),
@ActualResolution NVARCHAR(MAX),
@ShortText NVARCHAR(MAX),
@CreatedBy INT,
@UpdatedBy INT,
@DueDate DATETIME = '99991231'   -- MinutesDueDate-Step38; DueDateKeep-Step38: the default means not passed
AS
	DECLARE @ActionItemId INT;
	DECLARE @CountActionItemId INT;
	DECLARE @AgendaId INT;
	DECLARE @UserId INT;
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @MinutesStatus VARCHAR(50);
	DECLARE @WfNew INT;
	DECLARE @WfAgenda INT;
	DECLARE @WfAttendance INT;
	DECLARE @WfTotal INT;
	DECLARE @WfUpdated INT;
	DECLARE @DdNew DATETIME;   -- MinutesDueDate-Step38: the due date to store
	DECLARE @DdOld DATETIME;
	DECLARE @DdGiven INT;
	DECLARE @DdMeetingDate DATETIME;
	DECLARE @DdAgendaNo VARCHAR(50);
	DECLARE @CfConfirmed INT;   -- ConfirmedDecision-Step58: 1 when the minute's action item is confirmed
	DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @CfConfirmed = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MinutesUpdate;

		SET @LockMeetingId = (SELECT a.MeetingId FROM Minutes mi WITH (UPDLOCK, HOLDLOCK)
		                      JOIN Agenda a ON a.AgendaId = mi.AgendaId
		                      WHERE mi.MinutesId = @MinutesId);

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @LockMeetingId;

		-- Workflow order (WorkflowOrder-Step23): the meeting's state; the order applies only to a meeting
		-- created after step 23 was installed (fn_WorkflowState.IsNew)
		SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
		       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
		FROM dbo.fn_WorkflowState(@LockMeetingId);

		-- ConfirmedDecision-Step58: the action item of the minute, locked until the end of the transaction (a Confirm waits)
		IF (@Code = 'All')
			IF EXISTS (SELECT 1 FROM Action_Item WITH (UPDLOCK, HOLDLOCK)
			           WHERE MinutesId = @MinutesId AND ISNULL(IsConfirmed, 0) = 1)
				SET @CfConfirmed = 1;

		-- MinutesDueDate-Step38: the due date to store (Code 'All' only); DueDateKeep-Step38: not passed keeps the stored date of a Followup
		SET @DdGiven = CASE WHEN @DueDate IS NULL OR @DueDate <> '99991231' THEN 1 ELSE 0 END;
		SET @DdOld = (SELECT DueDate FROM Minutes WHERE MinutesId = @MinutesId);
		SET @DdNew = CASE WHEN @Code <> 'All' OR ISNULL(@DecisionTypeId, 0) <> 1 THEN NULL
		                  WHEN @DdGiven = 0 THEN @DdOld
		                  WHEN @DueDate IS NULL THEN NULL
		                  ELSE DATEADD(DAY, DATEDIFF(DAY, 0, @DueDate), 0) END;
		SET @DdMeetingDate = (SELECT DATEADD(DAY, DATEDIFF(DAY, 0, MeetingDate), 0) FROM Meeting WHERE MeetingId = @LockMeetingId);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UpdatedBy, 'controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus = 'C')
			SET @Reason = 7;
		-- WorkflowOrder-Step23: a meeting created after step 23 updates its minutes only once the agenda
		-- is finalized and the attendance is entered (chairman and at least one member present)
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0)
			SET @Reason = 17;
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAttendance, 0) = 0)
			SET @Reason = 18;
		-- ConfirmedDecision-Step58: the decision of a minute whose followup is confirmed cannot leave Followup (nothing is written)
		ELSE IF (@Code = 'All' AND ISNULL(@DecisionTypeId, 0) <> 1 AND @CfConfirmed = 1)
		BEGIN
			SET @Reason = 35;
			SET @Detail = ISNULL((SELECT CAST(a.AgendaNo AS NVARCHAR(2000)) FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId
			                      WHERE mi.MinutesId = @MinutesId), N'');
		END
		-- MinutesDueDate-Step38: a Followup due date passed before the meeting date (a kept date and a meeting without a date: no check)
		ELSE IF (@Code = 'All' AND @DdGiven = 1 AND @DdNew IS NOT NULL AND @DdMeetingDate IS NOT NULL AND @DdNew < @DdMeetingDate)
		BEGIN
			SET @Reason = 22;
			SET @Detail = REPLACE(CONVERT(VARCHAR(11), @DdMeetingDate, 106), ' ', '-');
		END
		ELSE
		BEGIN
			IF (@Code = 'All')
			BEGIN
				-- MinutesDueDate-Step38: the due date (NULL for a decision other than Followup); one audit row when it changes
				UPDATE Minutes SET DueDate = @DdNew WHERE MinutesId = @MinutesId;
				IF (@DdOld <> @DdNew OR (@DdOld IS NULL AND @DdNew IS NOT NULL) OR (@DdOld IS NOT NULL AND @DdNew IS NULL))
				BEGIN
					SET @DdAgendaNo = (SELECT a.AgendaNo FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId WHERE mi.MinutesId = @MinutesId);
					INSERT INTO [Audit_Trail_Master]
					   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
					VALUES
						('UP', 'Minutes', 'AgendaNo', @DdAgendaNo, 'DueDate',
						 ISNULL(REPLACE(CONVERT(VARCHAR(11), @DdOld, 106), ' ', '-'), ''),
						 ISNULL(REPLACE(CONVERT(VARCHAR(11), @DdNew, 106), ' ', '-'), ''),
						 @UpdatedBy, GETDATE());
				END

				UPDATE Minutes SET
				DecisionTypeId = @DecisionTypeId,
				StatusId = 1,
				UpdatedOn = GETDATE(),
				UpdatedBy = @UpdatedBy
				WHERE
				MinutesId = @MinutesId;

				SET @AgendaId = (SELECT AgendaId FROM View_Minute WHERE MinutesId = @MinutesId);

				UPDATE Agenda SET ShortText = @ShortText WHERE AgendaId = @AgendaId;

				SET @Directions = (SELECT Directions FROM Minutes WHERE MinutesId = @MinutesId);

				IF (@DecisionTypeId != 1)
				BEGIN
					DELETE FROM Action_Item WHERE MinutesId = @MinutesId;
				END

				IF (@DecisionTypeId = 1)
				BEGIN
					SET @CountActionItemId = (SELECT COUNT(ActionItemId) FROM Action_Item WHERE MinutesId = @MinutesId);
					SET @ActionItemId = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @MinutesId);

					-- ConfirmedDecision-Step58: a confirmed item is final: no Directions copy, no UpdatedOn, no ReadStatus change
					IF (@CountActionItemId >= 1 AND @CfConfirmed = 0)
					BEGIN
						UPDATE [Action_Item] SET
						Directions = @Directions, UpdatedOn = GETDATE()
						WHERE ActionItemId = @ActionItemId;

						UPDATE ActionItem_User_Map SET
						ReadStatus = 1
						WHERE ActionItemId = @ActionItemId;
					END

					IF (@CountActionItemId <= 0)
					BEGIN
						INSERT INTO [Action_Item]
							([MinutesId],[Directions],[ActionText],[ActionStatus],[UpdatedOn],[UpdatedBy])
						VALUES
							(@MinutesId, @Directions, '','',GETDATE(),@UpdatedBy);

						SET @AgendaId = (SELECT AgendaId FROM View_Minute WHERE MinutesId = @MinutesId);
						SET @UserId = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId);
						SET @ActionItemId = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @MinutesId);

						-- FK #5: was INSERT ... VALUES (@ActionItemId, @UserId, 0, 1)
						INSERT INTO ActionItem_User_Map
							(ActionItemId, UserId, ReadStatus, StatusId)
						SELECT @ActionItemId, UserId, 0, 1
						FROM Users
						WHERE UserId = @UserId AND AccountStatus = 1 AND IsSystem = 0;

						-- Creator inactive: the active Controllers see the item (UserStatus2b-Step17).
						-- A creator who no longer exists is unchanged (no row, FK #5).
						IF EXISTS (SELECT 1 FROM Users WHERE UserId = @UserId AND (AccountStatus <> 1 OR IsSystem = 1))
							INSERT INTO ActionItem_User_Map
								(ActionItemId, UserId, ReadStatus, StatusId)
							SELECT @ActionItemId, u.UserId, 0, 1
							FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
							WHERE r.RoleCode = 'controller' AND u.AccountStatus = 1 AND u.IsSystem = 0;
					END
				END
			END

			IF (@Code = 'Directions')
			BEGIN
				UPDATE Minutes SET
				Directions = @Directions, StatusId = 1, UpdatedOn = GETDATE(), UpdatedBy = @UpdatedBy
				WHERE MinutesId = @MinutesId;
			END

			IF (@Code = 'ActualResolution')
			BEGIN
				SET @AgendaId = (SELECT AgendaId FROM View_Minute WHERE MinutesId = @MinutesId);

				UPDATE Minutes SET
				ActualResolution = @ActualResolution, StatusId = 1,	UpdatedOn = GETDATE(), 	UpdatedBy = @UpdatedBy
				WHERE MinutesId = @MinutesId;

				UPDATE Agenda SET ProposedResolution = @ActualResolution
				WHERE AgendaId = @AgendaId;
			END

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MinutesUpdate;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_MinutesFinalizeByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Minutes finalize - only from MinutesStatus 'Open' (MeetingLocks-Step15). Action items are
-- not duplicated and users are mapped only to this meeting's items (MinutesFinalize fix, step 8).
-- Only active users are mapped; rows already saved are kept (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- WorkflowOrder-Step23: a meeting created after step 23 needs the agenda finalized (17), attendance entered (18)
-- and every minute updated (19, ReasonDetail 'not updated/total'; '0/0' when it has no minutes).
-- InactiveUsers-Step55 (step IU1): the action item rows of a finalisation go to fn_FunctionalUsers only (active, not
-- the system account, not the Admin role). Rows already saved are kept; a user made active later gets no row.
-- ActingUser-Step65 (step SP3b2): @UserId is the acting user (the session user of Minutes Finalization): refused
-- unless an active Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_MinutesFinalizeByMeetingId]
@MeetingId INT,
@UserId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @MinutesStatus VARCHAR(50);
DECLARE @WfNew INT;
DECLARE @WfAgenda INT;
DECLARE @WfAttendance INT;
DECLARE @WfTotal INT;
DECLARE @WfUpdated INT;
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MinutesFinalize;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- Workflow order (WorkflowOrder-Step23): the meeting's state; the order applies only to a meeting
		-- created after step 23 was installed (fn_WorkflowState.IsNew)
		SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
		       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
		FROM dbo.fn_WorkflowState(@MeetingId);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UserId, 'controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus <> 'Open')
		BEGIN
			SET @Reason = 3;
			SET @Detail = @MinutesStatus;
		END
		-- WorkflowOrder-Step23
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0)
			SET @Reason = 17;
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAttendance, 0) = 0)
			SET @Reason = 18;
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND (ISNULL(@WfTotal, 0) = 0 OR ISNULL(@WfUpdated, 0) < ISNULL(@WfTotal, 0)))
		BEGIN
			SET @Reason = 19;
			SET @Detail = CAST(ISNULL(@WfTotal, 0) - ISNULL(@WfUpdated, 0) AS VARCHAR(12)) + '/' + CAST(ISNULL(@WfTotal, 0) AS VARCHAR(12));
		END
		ELSE
		BEGIN
			UPDATE Meeting SET
			MinutesStatus = 'F',
			UpdatedOn = GETDATE(),
			UpdatedBy = @UserId
			WHERE MeetingId = @MeetingId;

			INSERT INTO Action_Item
				([MinutesId], Directions, ActionText, ActionStatus, UpdatedOn, UpdatedBy)
				(SELECT m.[MinutesId], ' ', ' ', 'Pending', GETDATE(), @UserId
					FROM Minutes m WHERE
						m.AgendaId IN (SELECT AgendaId FROM Agenda WHERE MeetingId = @MeetingId) AND
						m.DecisionTypeId = 1 AND
						NOT EXISTS (SELECT 1 FROM Action_Item x WHERE x.MinutesId = m.MinutesId))

			INSERT INTO ActionItem_User_Map
				(ActionItemId, [UserId], ReadStatus, StatusId)
				(SELECT b.ActionItemId, a.UserId,0,1 FROM dbo.fn_FunctionalUsers() a, Action_Item b   -- InactiveUsers-Step55
					WHERE
						b.MinutesId IN (SELECT MinutesId FROM Minutes WHERE
							AgendaId IN (SELECT AgendaId FROM Agenda WHERE MeetingId = @MeetingId)) AND
						NOT EXISTS (SELECT 1 FROM ActionItem_User_Map x
							WHERE x.ActionItemId = b.ActionItemId AND x.UserId = a.UserId))

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MinutesFinalize;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_MinutesConfirmByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Minutes confirm - only from MinutesStatus 'F' (MeetingLocks-Step15)
-- ActingUser-Step65 (step SP3b2): @UserId is the acting user (the session user of Minutes Confirmation): refused
-- unless an active Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_MinutesConfirmByMeetingId]
@MeetingId INT,
@UserId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @MinutesStatus VARCHAR(50);
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MinutesConfirm;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UserId, 'controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus <> 'F')
		BEGIN
			SET @Reason = 3;
			SET @Detail = @MinutesStatus;
		END
		ELSE
		BEGIN
			UPDATE Meeting SET
			MinutesStatus = 'C',
			UpdatedOn = GETDATE(),
			UpdatedBy = @UserId
			WHERE MeetingId = @MeetingId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MinutesConfirm;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateAgendaShortText (replaced)
-------------------------------------------------------------------------------
GO


-- Agenda short text (edited on the minutes page) - refused once the minutes are confirmed (MeetingLocks-Step16)
-- WorkflowOrder-Step23: a meeting created after step 23 needs the agenda finalized (17) and attendance entered (18).
-- UnicodeText-Step31: @ShortText and @ShortTextOld are NVARCHAR(MAX) (were VARCHAR(MAX))
-- ActingUser-Step65 (step SP3b2): @UpdatedBy is the acting user (the session user of Update Minutes): refused unless
-- an active Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateAgendaShortText]
@AgendaId INT,
@ShortText NVARCHAR(MAX),
@UpdatedBy INT
AS
	DECLARE @ShortTextOld NVARCHAR(MAX)
	DECLARE @AgendaNo VARCHAR(50)
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @MinutesStatus VARCHAR(50);
	DECLARE @WfNew INT;
	DECLARE @WfAgenda INT;
	DECLARE @WfAttendance INT;
	DECLARE @WfTotal INT;
	DECLARE @WfUpdated INT;
	DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaShortText;

		SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @LockMeetingId;

		-- Workflow order (WorkflowOrder-Step23): the meeting's state; the order applies only to a meeting
		-- created after step 23 was installed (fn_WorkflowState.IsNew)
		SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
		       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
		FROM dbo.fn_WorkflowState(@LockMeetingId);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UpdatedBy, 'controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus = 'C')
			SET @Reason = 7;
		-- WorkflowOrder-Step23: a meeting created after step 23 updates its minutes only once the agenda
		-- is finalized and the attendance is entered (chairman and at least one member present)
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0)
			SET @Reason = 17;
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAttendance, 0) = 0)
			SET @Reason = 18;
		ELSE
		BEGIN
			SET @ShortTextOld = (SELECT ShortText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaNo = (SELECT AgendaNo FROM Agenda WHERE AgendaId = @AgendaId);

			UPDATE Agenda SET
			ShortText = @ShortText
			WHERE
			AgendaId = @AgendaId;

			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AgendaShortText;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditMeeting (replaced)
-------------------------------------------------------------------------------
GO

-- Meeting - add / edit; date and committee locked by attendance, committee by agenda items (MeetingLocks-Step16).
-- The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- Dates (MeetingDates-Step24): both required; on create the meeting date and the agenda submission date not
-- before today; on edit a changed date not before today; the submission date always on or before the meeting
-- date. Today is the database server date; dates are compared as dates. Refused with Reason 16, ReasonDetail
-- Missing, MeetingBeforeToday, SubmissionBeforeToday or SubmissionAfterMeeting.
-- DepartmentApprovers-Step53 (step UD1b): the MC and MU alerts no longer go to the Admin role.
-- InactiveUsers-Step55 (step IU1): the MC and MU alert rows are written for fn_FunctionalUsers (active, not the
-- system account, not the Admin role) other than the creator, the rule the Meeting mail reads too
-- (spr_GetMeetingCommitteeMailId). The same users as the step 53 filter.
-- ActingUser-Step65 (step SP3b2): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user of
-- Meeting Master: refused unless an active Admin or Controller (Reason 8 or 38). An Update of a meeting whose saved
-- date is before today is refused (Reason 20, as Meeting Master's Edit; a meeting with no date stays open). Today is
-- the business date dbo.fn_BusinessToday() (was the database server date). Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditMeeting]
(@Code VARCHAR(50),
@MeetingId INT,
@MeetingNo VARCHAR(10),
@CommitteeId INT,
@Place VARCHAR(50),
@Venue VARCHAR(250),
@MeetingDate DATETIME,
@MeetingTime VARCHAR(10),
@AgendaSubmissionDate DATETIME,
@MeetingColorCode VARCHAR(10),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT)
AS
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @meeting_id INT
	DECLARE @DepartmentId INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @Found INT;
	DECLARE @OldMeetingDate DATETIME;
	DECLARE @OldCommitteeId INT;
	DECLARE @DateChanged INT;
	DECLARE @CommitteeChanged INT;
	DECLARE @Today DATE;
	DECLARE @OldSubmissionDate DATETIME;
	DECLARE @SubmissionChanged INT;
	DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @Today = dbo.fn_BusinessToday();   -- ActingUser-Step65: the business date (was CAST(GETDATE() AS date))

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingSave;

		SET @DepartmentId = (SELECT DepartmentId FROM Users WHERE UserId = @CreatedBy);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, 'admin,controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;

		IF (@ActRefusal = 0 AND @Code = 'Save')
		BEGIN
			-- MeetingDates-Step24
			IF (@MeetingDate IS NULL OR @AgendaSubmissionDate IS NULL)
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'Missing';
			END
			ELSE IF (CAST(@MeetingDate AS date) < @Today)
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'MeetingBeforeToday';
			END
			ELSE IF (CAST(@AgendaSubmissionDate AS date) < @Today)
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'SubmissionBeforeToday';
			END
			ELSE IF (CAST(@AgendaSubmissionDate AS date) > CAST(@MeetingDate AS date))
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'SubmissionAfterMeeting';
			END
			ELSE
			BEGIN
				INSERT INTO Meeting
				(MeetingNo, CommitteeId, Place, Venue, MeetingDate,
				MeetingTime, AgendaSubmissionDate, MeetingColorCode, CreatedOn, CreatedBy)
				VALUES
				(@MeetingNo, @CommitteeId, @Place, @Venue,@MeetingDate,
				@MeetingTime, @AgendaSubmissionDate, @MeetingColorCode, @CreatedOn, @CreatedBy);

				SET @meeting_id = @@identity;

				SET @SourceType = 'Meeting'
				SET @DisplayText = 'Meeting (' + (SELECT CommitteeCode FROM Committee WHERE
					 CommitteeId = @CommitteeId) + '-' + @MeetingNo + ')';

				INSERT INTO Alert_Master
				(SourceType, DepartmentId, SourceTypeId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
				VALUES
				(@SourceType, 0, @meeting_id, @DisplayText, 'MC', 3, @CommitteeId, @CreatedOn, @CreatedBy);

				SET @alert_id = @@identity;

				INSERT INTO Alert_User_Map
				(AlertId, [UserId], ReadStatus, StatusId)
				(SELECT @alert_id, fu.[UserId],0,1 FROM dbo.fn_FunctionalUsers() fu WHERE fu.UserId <> @CreatedBy);   -- InactiveUsers-Step55

				SET @Result = 1;
			END
		END

		IF (@ActRefusal = 0 AND @Code = 'Update')
		BEGIN
			SELECT @Found = 1, @OldMeetingDate = MeetingDate, @OldCommitteeId = CommitteeId, @OldSubmissionDate = AgendaSubmissionDate
			FROM Meeting WITH (UPDLOCK, HOLDLOCK)
			WHERE MeetingId = @MeetingId;

			-- Dates compared as dates: the page sends the date only
			SET @DateChanged = CASE WHEN @OldMeetingDate IS NULL AND @MeetingDate IS NULL THEN 0
			                        WHEN @OldMeetingDate IS NULL OR @MeetingDate IS NULL THEN 1
			                        WHEN CAST(@OldMeetingDate AS date) <> CAST(@MeetingDate AS date) THEN 1
			                        ELSE 0 END;
			SET @SubmissionChanged = CASE WHEN @OldSubmissionDate IS NULL AND @AgendaSubmissionDate IS NULL THEN 0
			                             WHEN @OldSubmissionDate IS NULL OR @AgendaSubmissionDate IS NULL THEN 1
			                             WHEN CAST(@OldSubmissionDate AS date) <> CAST(@AgendaSubmissionDate AS date) THEN 1
			                             ELSE 0 END;
			SET @CommitteeChanged = CASE WHEN ISNULL(@OldCommitteeId, -1) <> ISNULL(@CommitteeId, -1) THEN 1 ELSE 0 END;

			IF (@Found IS NULL)
				SET @Reason = 4;
			-- ActingUser-Step65: the saved meeting date before today (no date: open), the rule of Meeting Master's Edit
			ELSE IF (@OldMeetingDate IS NOT NULL AND CAST(@OldMeetingDate AS date) < @Today)
				SET @Reason = 20;
			ELSE IF ((@DateChanged = 1 OR @CommitteeChanged = 1)
			         AND EXISTS (SELECT 1 FROM Attendance WHERE MeetingId = @MeetingId))
			BEGIN
				SET @Reason = 6;
				SET @Detail = CASE WHEN @DateChanged = 1 AND @CommitteeChanged = 1 THEN 'MeetingDate,CommitteeId'
				                   WHEN @DateChanged = 1 THEN 'MeetingDate'
				                   ELSE 'CommitteeId' END;
			END
			ELSE IF (@CommitteeChanged = 1 AND EXISTS (SELECT 1 FROM Agenda WHERE MeetingId = @MeetingId))
			BEGIN
				SET @Reason = 10;
				SET @Detail = 'CommitteeId';
			END
			-- MeetingDates-Step24: after the locks; "not before today" only for a date that changes
			ELSE IF (@MeetingDate IS NULL OR @AgendaSubmissionDate IS NULL)
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'Missing';
			END
			ELSE IF (@DateChanged = 1 AND CAST(@MeetingDate AS date) < @Today)
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'MeetingBeforeToday';
			END
			ELSE IF (@SubmissionChanged = 1 AND CAST(@AgendaSubmissionDate AS date) < @Today)
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'SubmissionBeforeToday';
			END
			ELSE IF (CAST(@AgendaSubmissionDate AS date) > CAST(@MeetingDate AS date))
			BEGIN
				SET @Reason = 16;
				SET @Detail = 'SubmissionAfterMeeting';
			END
			ELSE
			BEGIN
				UPDATE Meeting SET
				CommitteeId = @CommitteeId,
				Place = @Place,
				Venue = @Venue,
				MeetingDate = @MeetingDate,
				MeetingTime = @MeetingTime,
				AgendaSubmissionDate = @AgendaSubmissionDate,
				MeetingColorCode = @MeetingColorCode,
				UpdatedOn = @UpdatedOn,
				UpdatedBy = @UpdatedBy
				WHERE
				MeetingId = @MeetingId;

				SET @SourceType = 'Meeting'
				SET @DisplayText = 'Meeting (' + (SELECT CommitteeCode FROM Committee WHERE
					 CommitteeId = @CommitteeId) + '-' + @MeetingNo + ')';

				INSERT INTO Alert_Master
				(SourceType, DepartmentId, SourceTypeId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
				VALUES
				(@SourceType, 0, @MeetingId, @DisplayText, 'MU', 3, @CommitteeId, @CreatedOn, @CreatedBy);

				SET @alert_id = @@identity;

				INSERT INTO Alert_User_Map
				(AlertId, [UserId], ReadStatus, StatusId)
				(SELECT @alert_id, fu.[UserId],0,1 FROM dbo.fn_FunctionalUsers() fu WHERE fu.UserId <> @CreatedBy);   -- InactiveUsers-Step55

				SET @Result = 1;
			END
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MeetingSave;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteMeetingByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Meeting - delete (MeetingDelete-D1). Refused, in this order, under an update lock on the meeting row:
-- Reason 4 the meeting does not exist; Reason 20 the meeting date is before today (database server date,
-- compared as dates; no date = open); Reason 21 the meeting has meeting members or agenda items (baseline) or
-- attendance, ReasonDetail names them. When allowed, one transaction removes the Alert_User_Map rows and the
-- Alert_Master rows of the meeting's own alerts (SourceType 'Meeting', SourceTypeId = MeetingId: MC and MU of
-- spr_AddEditMeeting), then the meeting. Result 1 deleted, 0 refused (baseline column); Reason; ReasonDetail.
-- ActingUser-Step65 (step SP3b2): @ActingUserId (new, no default; the session user of Meeting Master): refused first
-- unless an active Admin or Controller (Reason 8 or 38). Today is the business date dbo.fn_BusinessToday() (was the
-- database server date). Nothing is deleted on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteMeetingByMeetingId]
@MeetingId INT,
@ActingUserId INT   -- ActingUser-Step65
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail VARCHAR(200);
DECLARE @OwnTransaction INT;
DECLARE @Found INT;
DECLARE @MeetingDate DATETIME;
DECLARE @Today DATE;
DECLARE @ErrorMessage NVARCHAR(2048);
DECLARE @ErrorSeverity INT;
DECLARE @ErrorState INT;
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @Today = dbo.fn_BusinessToday();   -- ActingUser-Step65: the business date (was CAST(GETDATE() AS date))

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingDelete;

		SELECT @Found = MeetingId, @MeetingDate = MeetingDate
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'admin,controller'));

		IF (@ActRefusal <> 0)
		BEGIN
			SET @Reason = @ActRefusal;
		END
		ELSE IF (@Found IS NULL)
		BEGIN
			SET @Reason = 4;
		END
		ELSE IF (@MeetingDate IS NOT NULL AND CAST(@MeetingDate AS date) < @Today)
		BEGIN
			SET @Reason = 20;
		END
		ELSE
		BEGIN
			-- Baseline checks: meeting members, agenda items. MeetingDelete-D1: attendance as well
			IF EXISTS (SELECT 1 FROM Meeting_Member WHERE MeetingId = @MeetingId)
				SET @Detail = @Detail + 'Members';

			IF EXISTS (SELECT 1 FROM Agenda WHERE MeetingId = @MeetingId)
				SET @Detail = @Detail + CASE WHEN @Detail = '' THEN '' ELSE ', ' END + 'Agenda items';

			IF EXISTS (SELECT 1 FROM Attendance WHERE MeetingId = @MeetingId)
				SET @Detail = @Detail + CASE WHEN @Detail = '' THEN '' ELSE ', ' END + 'Attendance';

			IF (@Detail <> '')
			BEGIN
				SET @Reason = 21;
			END
			ELSE
			BEGIN
				-- The meeting's own alerts: map rows first (foreign key to Alert_Master), then the alerts
				DELETE m
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				WHERE am.SourceType = 'Meeting' AND am.SourceTypeId = @MeetingId;

				DELETE FROM Alert_Master
				WHERE SourceType = 'Meeting' AND SourceTypeId = @MeetingId;

				DELETE FROM Meeting WHERE MeetingId = @MeetingId;

				SET @Result = 1;
			END
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		SET @ErrorMessage = ERROR_MESSAGE();
		SET @ErrorSeverity = ERROR_SEVERITY();
		SET @ErrorState = ERROR_STATE();

		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MeetingDelete;

		-- No THROW at compatibility level 100: raise the message again (severity at most 16, no WITH LOG needed)
		IF (@ErrorSeverity IS NULL OR @ErrorSeverity > 16)
			SET @ErrorSeverity = 16;
		IF (@ErrorState IS NULL OR @ErrorState < 1)
			SET @ErrorState = 1;

		RAISERROR('spr_DeleteMeetingByMeetingId failed and was rolled back: %s', @ErrorSeverity, @ErrorState, @ErrorMessage);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditMeetingMember (replaced)
-------------------------------------------------------------------------------
GO

-- Meeting_Member - add / edit, refused once the minutes are finalized (MeetingLocks-Step15)
-- The type must be an active meeting type, unless an edit keeps the row's current type (Reason 13) (MemberTypes-Step21)
-- ActingUser-Step65 (step SP3b2): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user of
-- Meeting Member: refused unless an active Admin or Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditMeetingMember]
@Code VARCHAR(50),
@MeetingMemberId INT,
@MeetingId INT,
@MemberId INT,
@MemberTypeId INT,
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @LockMeetingId INT;
DECLARE @MinutesStatus VARCHAR(50);
DECLARE @OldMemberTypeId INT;
DECLARE @TypeScope CHAR(1);
DECLARE @TypeStatus INT;
DECLARE @TypeName VARCHAR(50);
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingMemberSave;

		-- An edit stays on the meeting of the existing row
		IF (@Code = 'Update')
			SELECT @LockMeetingId = MeetingId, @OldMemberTypeId = MemberTypeId
			FROM Meeting_Member WITH (UPDLOCK, HOLDLOCK)
			WHERE MeetingMemberId = @MeetingMemberId;
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @LockMeetingId;

		-- The type row is locked, so the Member Type Master cannot change its scope meanwhile
		SELECT @TypeScope = MemberScope, @TypeStatus = StatusId, @TypeName = MemberTypeName
		FROM Member_Type WITH (UPDLOCK, HOLDLOCK)
		WHERE MemberTypeId = @MemberTypeId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, 'admin,controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus IN ('F', 'C'))
			SET @Reason = 1;
		ELSE IF (NOT (@Code = 'Update' AND @OldMemberTypeId = @MemberTypeId)
		         AND (@TypeScope IS NULL OR @TypeScope <> 'M' OR @TypeStatus <> 1))
		BEGIN
			SET @Reason = 13;
			SET @Detail = ISNULL(@TypeName, CAST(@MemberTypeId AS VARCHAR(12)));
		END
		ELSE IF (@Code = 'Save')
		BEGIN
			INSERT INTO Meeting_Member
			(MeetingId, MemberId, MemberTypeId,  StatusId, CreatedOn, CreatedBy)
			VALUES
			(@MeetingId, @MemberId, @MemberTypeId, @StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Code = 'Update')
		BEGIN
			UPDATE Meeting_Member SET
			MemberId = @MemberId,
			MemberTypeId = @MemberTypeId,
			StatusId = @StatusId,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			MeetingMemberId = @MeetingMemberId;
			SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MeetingMemberSave;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteMeetingMemberByMeetingMemberId (replaced)
-------------------------------------------------------------------------------
GO

-- Meeting_Member - delete, refused once the minutes are finalized or the member's attendance is recorded (MeetingLocks-Step15)
-- ActingUser-Step65 (step SP3b2): @ActingUserId (new, no default; the session user of Meeting Member): refused first
-- unless an active Admin or Controller (Reason 8 or 38); nothing is deleted.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteMeetingMemberByMeetingMemberId]
@MeetingMemberId INT,
@ActingUserId INT   -- ActingUser-Step65
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @MeetingId INT;
DECLARE @MemberId INT;
DECLARE @MinutesStatus VARCHAR(50);
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingMemberDelete;

		SELECT @MeetingId = MeetingId, @MemberId = MemberId
		FROM Meeting_Member WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingMemberId = @MeetingMemberId;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'admin,controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MeetingId IS NULL OR @MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus IN ('F', 'C'))
			SET @Reason = 1;
		ELSE IF EXISTS (SELECT 1 FROM Attendance WITH (UPDLOCK, HOLDLOCK)
		                WHERE MeetingId = @MeetingId AND MemberId = @MemberId)
			SET @Reason = 2;
		ELSE
		BEGIN
			DELETE FROM Meeting_Member WHERE MeetingMemberId = @MeetingMemberId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MeetingMemberDelete;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateMeetingChairman (replaced)
-------------------------------------------------------------------------------
GO

-- Meeting chairman (MeetingLocks-Step16): a changed chairman must be on the committee on the meeting date.
-- Kept from step 15 (MeetingLocks-Step15): refused once the minutes are finalized.
-- WorkflowOrder-Step23: a meeting created after step 23 takes a chairman only once its agenda is finalized (Reason 17).
-- ActingUser-Step65 (step SP3b2): @ActingUserId (new, no default; the session user of Attendance): refused first
-- unless an active Admin or Controller (Reason 8 or 38); nothing is written.
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateMeetingChairman]
(
@MeetingId INT,
@CommitteeId INT,
@ChairmanNameId INT,
@ActingUserId INT   -- ActingUser-Step65
)
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @MinutesStatus VARCHAR(50);
DECLARE @MeetingDate DATETIME;
DECLARE @CurrentChairmanId INT;
DECLARE @WfNew INT;
DECLARE @WfAgenda INT;
DECLARE @WfAttendance INT;
DECLARE @WfTotal INT;
DECLARE @WfUpdated INT;
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingChairman;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, 'Open'), @MeetingDate = MeetingDate, @CurrentChairmanId = ChairmanNameId
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId AND CommitteeId = @CommitteeId;

		-- Workflow order (WorkflowOrder-Step23): the meeting's state; the order applies only to a meeting
		-- created after step 23 was installed (fn_WorkflowState.IsNew)
		SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
		       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
		FROM dbo.fn_WorkflowState(@MeetingId);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'admin,controller'));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus IN ('F', 'C'))
			SET @Reason = 1;
		-- WorkflowOrder-Step23
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0)
			SET @Reason = 17;
		ELSE IF NOT EXISTS (SELECT 1 FROM Member WHERE MemberId = @ChairmanNameId)
			SET @Reason = 4;
		ELSE IF (@ChairmanNameId <> ISNULL(@CurrentChairmanId, -1)
		         AND NOT EXISTS (SELECT 1 FROM Committee_Member cm
		                         WHERE cm.CommitteeId = @CommitteeId AND cm.MemberId = @ChairmanNameId
		                         AND dbo.fn_CommitteeMemberDateCheck(cm.AppointmentDate, cm.CessationDate, @MeetingDate, 'B') = 1))
		BEGIN
			SET @Reason = 9;
			SET @Detail = ISNULL((SELECT MemberName FROM Member WHERE MemberId = @ChairmanNameId), '');
		END
		ELSE
		BEGIN
			UPDATE Meeting SET
			ChairmanNameId = @ChairmanNameId
			WHERE
			MeetingId = @MeetingId AND
			CommitteeId = @CommitteeId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MeetingChairman;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateAttendance (replaced)
-------------------------------------------------------------------------------
GO

-- Attendance - save one member (MeetingLocks-Step16): a NEW committee-member row only for a member on the
-- committee on the meeting date. Kept from step 15 (MeetingLocks-Step15) and step 12 (Attendance-FutureMeeting).
-- WorkflowOrder-Step23: a meeting created after step 23 takes attendance only once its agenda is finalized
-- (Result 0; the chairman is saved first and refused with Reason 17).
-- ActingUser-Step65 (step SP3b2): @UpdatedBy is the acting user (the session user of Attendance): refused first unless
-- an active Admin or Controller (Result 0 with Reason 8 or 38; nothing is written). The result row now also has
-- Reason and ReasonDetail (Reason 0 for every other refusal, as before). The meeting-date rule keeps the database
-- server date, as the Attendance page's own check (spr_CheckMeetingHeldByMeetingId); both move together later.
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateAttendance]
@CommitteeId INT,
@MeetingId INT,
@MemberOf varchar(50),
@MemberId INT,
@Attendance varchar(50),
@UpdatedBy INT
AS
DECLARE @Cnt INT
DECLARE @SittingFees DECIMAL(18,2)
DECLARE @Result INT
DECLARE @OwnTransaction INT
DECLARE @MeetingDate DATETIME
DECLARE @MinutesStatus VARCHAR(50)
DECLARE @WfNew INT;
DECLARE @WfAgenda INT;
DECLARE @WfAttendance INT;
DECLARE @WfTotal INT;
DECLARE @WfUpdated INT;
DECLARE @Reason INT;   -- ActingUser-Step65
DECLARE @Detail NVARCHAR(2000);   -- ActingUser-Step65
BEGIN
SET NOCOUNT ON;

SET @Result = 0;
SET @Reason = 0;
SET @Detail = '';

IF (@@TRANCOUNT = 0)
	SET @OwnTransaction = 1;
ELSE
	SET @OwnTransaction = 0;

BEGIN TRY
	IF (@OwnTransaction = 1)
		BEGIN TRANSACTION;
	ELSE
		SAVE TRANSACTION AttendanceSave;

	SELECT @MeetingDate = MeetingDate, @MinutesStatus = ISNULL(MinutesStatus, 'Open')
	FROM Meeting WITH (UPDLOCK, HOLDLOCK)
	WHERE MeetingId = @MeetingId;

	-- Workflow order (WorkflowOrder-Step23): the meeting's state; the order applies only to a meeting
	-- created after step 23 was installed (fn_WorkflowState.IsNew)
	SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
	       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
	FROM dbo.fn_WorkflowState(@MeetingId);

	-- Attendance-FutureMeeting: only a meeting dated today or earlier (database server date).
	-- MeetingLocks-Step15: not once the minutes are finalized.
	-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page's
	-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
	SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UpdatedBy, 'admin,controller'));

	IF (@Reason = 0
	    AND @MinutesStatus IS NOT NULL
	    AND @MeetingDate IS NOT NULL
	    AND CAST(@MeetingDate AS date) <= CAST(GETDATE() AS date)
	    AND @MinutesStatus NOT IN ('F', 'C')
	    -- WorkflowOrder-Step23: not before the agenda is finalized (a meeting created after step 23)
	    AND NOT (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0))
	BEGIN
		SET @Cnt = (SELECT COUNT(*) FROM Attendance WHERE
			CommitteeId = @CommitteeId AND
			MeetingId = @MeetingId AND
			MemberId = @MemberId);

		SET @Cnt = ISNULL(@Cnt,0);

		-- MeetingLocks-Step16: a new committee-member row only for a member on the committee on the
		-- meeting date. Rows saved earlier can still be edited.
		IF (@Cnt > 0
		    OR @MemberOf <> 'C'
		    OR EXISTS (SELECT 1 FROM Committee_Member cm
		               WHERE cm.CommitteeId = @CommitteeId AND cm.MemberId = @MemberId
		               AND dbo.fn_CommitteeMemberDateCheck(cm.AppointmentDate, cm.CessationDate, @MeetingDate, 'B') = 1))
		BEGIN
			SET @SittingFees = 0;

			IF (@Attendance = 'P')
			BEGIN
				SET @SittingFees = (SELECT ApplicableFee FROM Committee_Member WHERE
					CommitteeId = @CommitteeId AND
					MemberId = @MemberId);
			END

			IF (@Cnt <= 0)
			BEGIN
				INSERT INTO Attendance
				(CommitteeId, MeetingId, MemberOf, MemberId, Attendance, SittingFees, UpdatedOn, UpdatedBy)
				VALUES
				(@CommitteeId, @MeetingId, @MemberOf, @MemberId, @Attendance, @SittingFees, GETDATE(), @UpdatedBy);
			END

			IF (@Cnt > 0)
			BEGIN
				UPDATE Attendance SET
				Attendance = @Attendance,
				SittingFees = @SittingFees
				WHERE
				CommitteeId = @CommitteeId AND
				MeetingId = @MeetingId AND
				MemberId = @MemberId;
			END

			SET @Result = 1;
		END
	END

	IF (@OwnTransaction = 1)
		COMMIT TRANSACTION;
END TRY
BEGIN CATCH
	IF (@OwnTransaction = 1)
	BEGIN
		IF (@@TRANCOUNT > 0)
			ROLLBACK TRANSACTION;
	END
	ELSE IF (XACT_STATE() = 1)
		ROLLBACK TRANSACTION AttendanceSave;

	THROW;
END CATCH

SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;   -- ActingUser-Step65
END
GO

-------------------------------------------------------------------------------
-- spr_GetAgendaByMeetingIdDeptId (replaced)
-------------------------------------------------------------------------------
GO

-- Agenda Entry list of every role but the Controller (ManagerDepartment-Step33): the items of the meeting that
-- the user entered (CreatedBy = @UserId) and, for a Manager (Roles.RoleCode 'manager'), every item of the
-- Manager's department (Agenda.DepartmentId = Users.DepartmentId of @UserId). EnteredByName: the creator's
-- User Name, " (inactive)" added when the account is inactive, "(unknown user)" when no user row exists.
-- ManagerScope-Step54 (step UD1c): a Manager's departments are those of fn_ManagerDepartments (every department of
-- which he is an active Manager, fn_DepartmentManagers of step 53), no longer Users.DepartmentId alone; a user who is
-- not an active Manager sees the items he entered. @DepartmentId (optional, last): 0 or less = every item the user may
-- see (the Manager's "All my departments"); otherwise only the items of that department.
-- ActingUser-Step65 (step SP3b2): @UserId is the acting user (the session user of Agenda Entry, Manager and User):
-- no rows unless an active Manager or User (fn_ActingUserRefusal); the list keeps its columns, so the page shows
-- an empty list. The Controller's list is another procedure.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetAgendaByMeetingIdDeptId]
@MeetingId INT,
@UserId INT,
@DepartmentId INT = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	va.*,
	CAST(CASE WHEN u.UserId IS NULL THEN '(unknown user)'
	          WHEN u.AccountStatus = 1 THEN u.UserName
	          ELSE u.UserName + ' (inactive)' END AS VARCHAR(80)) AS EnteredByName
	FROM View_Agenda va
	LEFT JOIN Users u ON u.UserId = va.CreatedBy
	WHERE va.MeetingId = @MeetingId
	AND (ISNULL(@DepartmentId, 0) <= 0 OR va.DepartmentId = @DepartmentId)
	AND (va.CreatedBy = @UserId
	     OR va.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@UserId) md))
	AND EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@UserId, 'manager,user') ar WHERE ar.Reason = 0)   -- ActingUser-Step65
	ORDER BY va.AgendaStatusCode, va.SubjectNo;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditAgenda (replaced)
-------------------------------------------------------------------------------
GO


-------------------------------------------------------------------------------
-- The two agenda procedures
-------------------------------------------------------------------------------

-- Agenda - add / edit by a user, refused once the agenda is finalized (MeetingLocks-Step16).
-- A new item is refused when the creator's manager is set but inactive (Reason 11); no manager
-- (NULL) was unchanged until step 20 (see below). The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- A new item waits for the manager (AC) only when the manager is active and a Manager; otherwise it goes
-- straight to the Controllers (AMA, manager fields empty) and the active Controllers get the alert;
-- refused when no Controller is active (Reason 15) (AgendaRouting-Step20)
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX); @FilePath
-- VARCHAR(255)); a change of the Proposed Resolution is audited as 'ProposedResolution' (was 'ShortText')
-- AlertRefresh-Step36: an Update that changes a saved field marks the item's alert unread again (ReadStatus 0)
-- and shown again (StatusId 1) for every recipient except the acting user; no alert row is added, and
-- Alert_Master (CreatedOn, AlertTypeCode) is not changed. Text is compared exactly (case and trailing spaces
-- count; NULL and empty text are the same); for a number a change from NULL or to NULL counts
-- UpdateMail-Step37: @ChangedFields (OUTPUT, optional) returns the fields an Update changed, by the comparison of
-- AlertRefresh-Step36, as a comma list of codes in a fixed order; empty for a new item, a refusal or an Update
-- that changes nothing. Agenda Entry sends the update mail from it; nothing else changes
-- DepartmentApprovers-Step53 (step UD1b): the route is fn_AgendaRoute(creator, the item's department): M when the
-- department has an active Manager (the item waits at AC and every active Manager of the department gets an unread
-- row, spr_SetManagerAlertRows), C when the creator's Reporting Person is an active Controller or, under the setting
-- 'controller', when the department has no active Manager (Agenda.RouteNote 'N'); R is refused (Reason 29,
-- ReasonDetail the department's name); a new item saved with RouteNote 'N' returns ReasonDetail 'SentToController'
-- (Result 1). Reason 11 and Reason 15 are unchanged. No row goes to the Admin role. The
-- refresh of an Update leaves rows marked as handled and rows of inactive users as they are.
-- ActingUser-Step65 (step SP3b2): Agenda Entry calls this procedure for the User role only. Refused first unless the
-- acting user is an active User (Reason 8 or 38). Then, after the agenda lock rule: the meeting date before today
-- (business date, dbo.fn_BusinessToday; a meeting with no date stays open) refuses a new item and an Update
-- (Reason 20); an Update only of an item the acting user entered (Reason 40), and not once the Manager or the
-- Controller approved or rejected it (Reason 39, ReasonDetail 'Manager:Approved' and so on): fn_AgendaItemRefusal,
-- the rules of the page. Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditAgenda]
(@Code VARCHAR(50),
@AgendaId INT,
@AgendaNo VARCHAR(50),
@CommitteeId INT,
@MeetingId INT,
@DepartmentId INT,
@SubjectTypeId INT,
@ShortText NVARCHAR(MAX),
@AgendaType VARCHAR(50),
@AgendaText NVARCHAR(MAX),
@AgendaTextPath NVARCHAR(MAX),
@ProposedResolution NVARCHAR(MAX),
@FilePath NVARCHAR(MAX),
@MgrComments NVARCHAR(MAX),
@ControllerComments NVARCHAR(MAX),
@CurrentStatus VARCHAR(50),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@SubjectNo INT,
@ActingUserId INT,
@ChangedFields VARCHAR(400) = NULL OUTPUT)   -- UpdateMail-Step37
AS
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @agenda_id INT
	DECLARE @Mgr_Id INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @SubjectTypeName VARCHAR(50)
	DECLARE @SubjectTypeNameOld VARCHAR(50)
	DECLARE @SubjectTypeIdOld INT
	DECLARE @ShortTextOld NVARCHAR(MAX)
	DECLARE @AgendaTypeOld VARCHAR(50)
	DECLARE @AgendaTextOld NVARCHAR(MAX)
	DECLARE @AgendaTextPathOld NVARCHAR(MAX)
	DECLARE @ProposedResolutionOld NVARCHAR(MAX)
	DECLARE @MinutesId INT
	DECLARE @NextAgendaNo AS VARCHAR(50);
	DECLARE @Prefix1 AS VARCHAR(50);
	DECLARE @Prefix2 AS VARCHAR(50);
	DECLARE @Prefix AS VARCHAR(50);
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @Locked INT;
	DECLARE @Route CHAR(1);
	DECLARE @ManagerName NVARCHAR(200);
	DECLARE @ActiveControllers INT;
	DECLARE @StatusCode VARCHAR(10);
	DECLARE @RouteNote CHAR(1);   -- DepartmentApprovers-Step53
	DECLARE @DepartmentName NVARCHAR(200);
	DECLARE @RfSubjectTypeId INT;   -- AlertRefresh-Step36: the saved values before an Update
	DECLARE @RfShortText NVARCHAR(MAX);
	DECLARE @RfAgendaType VARCHAR(50);
	DECLARE @RfAgendaText NVARCHAR(MAX);
	DECLARE @RfAgendaTextPath NVARCHAR(MAX);
	DECLARE @RfProposedResolution NVARCHAR(MAX);
	DECLARE @RfFilePath NVARCHAR(MAX);
	DECLARE @RfMgrComments NVARCHAR(MAX);
	DECLARE @RfControllerComments NVARCHAR(MAX);
	DECLARE @RfSubjectNo INT;
	DECLARE @RfChanged INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @ChangedFields = '';   -- UpdateMail-Step37

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaSave;

		-- An edit stays on the meeting of the existing row
		IF (@Code = 'Update')
			SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first: active and of the page's role (Reason 8 or 38)
		SELECT @Reason = Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'user');

		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 0);

		-- ActingUser-Step65 (step SP3b2): the rules of Agenda Entry (fn_AgendaItemRefusal): the meeting date (business date;
		-- a meeting with no date stays open), and on an Update the owner and the approval status of the role
		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail
			FROM dbo.fn_AgendaItemRefusal(@LockMeetingId, CASE WHEN @Code = 'Update' THEN @AgendaId ELSE NULL END, @ActingUserId, 'user');

		-- The new item waits for the creator's manager (AC): refused while that manager is inactive,
		-- since nobody else can approve it on the Dashboard (UserStatus2b-Step17).
		-- The creator's route (AgendaRouting-Step20): M the manager step (AC); C straight to the Controllers
		-- (AMA): no manager, or the manager is a Controller or has another role; I refused while the manager
		-- is inactive (Reason 11). C with no active Controller is refused (Reason 15): nobody could approve it.
		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			SELECT @Route = Route, @ManagerName = ManagerName, @ActiveControllers = ActiveControllers,
			       @RouteNote = RouteNote, @DepartmentName = DepartmentName
			FROM dbo.fn_AgendaRoute(@CreatedBy, @DepartmentId);   -- DepartmentApprovers-Step53

			IF (@Route = 'I')
			BEGIN
				SET @Reason = 11;
				SET @Detail = ISNULL(@ManagerName, '');
			END
			ELSE IF (@Route = 'C' AND @ActiveControllers = 0)
				SET @Reason = 15;
			ELSE IF (@Route = 'R')
			BEGIN
				-- DepartmentApprovers-Step53: no active Manager in the department and the setting says refuse
				SET @Reason = 29;
				SET @Detail = ISNULL(@DepartmentName, '');
			END

			SET @StatusCode = CASE WHEN @Route = 'C' THEN 'AMA' ELSE 'AC' END;
		END

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			SET @Prefix1 = (SELECT CommitteeCode FROM Committee WHERE CommitteeId = @CommitteeId)
			SET @Prefix2 = (SELECT MeetingNo FROM Meeting WHERE MeetingId = @MeetingId)
			SET @Prefix = @Prefix1 + '-' + @Prefix2 + '-';

			SET @NextAgendaNo = (SELECT MAX(AgendaNo) FROM Agenda
						WHERE MeetingId = @MeetingId);

			SET @AgendaNo = SUBSTRING(ISNULL(@NextAgendaNo,0),11,13);
			SET @AgendaNo = @AgendaNo + 1;

			IF (@AgendaNo <= 0)
			BEGIN
				SET @NextAgendaNo = @Prefix + '001';
			END
			IF (@AgendaNo >= 1 AND @AgendaNo <= 9)
			BEGIN
				SET @NextAgendaNo = @Prefix + '00' + CONVERT(VARCHAR(50),@AgendaNo);
			END
			IF (@AgendaNo >= 10 AND @AgendaNo <= 99)
			BEGIN
				SET @NextAgendaNo = @Prefix + '0' + CONVERT(VARCHAR(50),@AgendaNo);
			END

			SET @AgendaNo = @NextAgendaNo;

			INSERT INTO Agenda
			(AgendaNo, CommitteeId, MeetingId, DepartmentId,
			SubjectTypeId, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath,
			AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, RouteNote)
			VALUES
			(@AgendaNo, @CommitteeId, @MeetingId, @DepartmentId,
			@SubjectTypeId, @ShortText, @AgendaType, @AgendaText, @AgendaTextPath, @ProposedResolution, @FilePath,
			@StatusCode, @CurrentStatus, @CreatedOn, @CreatedBy, @RouteNote);   -- DepartmentApprovers-Step53: RouteNote

			IF (@RouteNote = 'N')
				SET @Detail = 'SentToController';   -- DepartmentApprovers-Step53: the page says so, also when the mail fails

			SET @agenda_id = @@identity

			SET @SourceType = 'Agenda'
			SET @DisplayText = 'Agenda (' + @AgendaNo + ')'

			INSERT INTO Alert_Master
			(SourceType, DepartmentId, SourceTypeId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, @DepartmentId, @agenda_id, @DisplayText, @StatusCode, 3, @CommitteeId, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			SET @Mgr_Id = (SELECT ManagerId FROM Users WHERE UserId = @CreatedBy)

			-- Route M: the Admins and the manager; route C: the Admins and the active Controllers (AgendaRouting-Step20)
			-- DepartmentApprovers-Step53: route C the active Controllers; route M every active Manager of the department
			-- (the creator left out); no Admin
			IF (@Route = 'C')
				INSERT INTO Alert_User_Map
				(AlertId, [UserId], ReadStatus, StatusId)
				(SELECT @alert_id, u.[UserId],0,1 FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
				 WHERE r.RoleCode = 'controller' AND u.AccountStatus = 1 AND u.IsSystem = 0);
			ELSE
				EXEC dbo.spr_SetManagerAlertRows @AlertId = @alert_id, @ActingUserId = @ActingUserId;

			SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

			INSERT INTO [Audit_Trail_Master]
	           ([Audit_Type], [Audit_Table], [Key_Field], [Key_Value], [Field_Name],
				[Old_Value], [New_Value], [Update_By], [Update_On])
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', '', @SubjectTypeName, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', '', @ShortText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', '', @AgendaType, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', '', @AgendaText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', '', @AgendaTextPath, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', '', @ProposedResolution, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'FilePath', '', @FilePath, @UpdatedBy, GETDATE();

			SET @Result = 1;
		END

		IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			-- AlertRefresh-Step36: the saved values, to see below whether this Update changes anything
			SELECT @RfSubjectTypeId = SubjectTypeId, @RfShortText = ShortText, @RfAgendaType = AgendaType,
			       @RfAgendaText = AgendaText, @RfAgendaTextPath = AgendaTextPath, @RfProposedResolution = ProposedResolution,
			       @RfFilePath = FilePath, @RfMgrComments = MgrComments, @RfControllerComments = ControllerComments,
			       @RfSubjectNo = SubjectNo
			FROM Agenda WHERE AgendaId = @AgendaId;

			SET @SubjectTypeIdOld = (SELECT SubjectTypeId FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ShortTextOld = (SELECT ShortText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTypeOld = (SELECT AgendaType FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextOld = (SELECT AgendaText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextPathOld = (SELECT AgendaTextPath FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ProposedResolutionOld = (SELECT ProposedResolution FROM Agenda WHERE AgendaId = @AgendaId);

			UPDATE Agenda SET
			SubjectTypeId = @SubjectTypeId,
			ShortText = @ShortText,
			AgendaType = @AgendaType,
			AgendaText = @AgendaText,
			AgendaTextPath = @AgendaTextPath,
			ProposedResolution = @ProposedResolution,
			FilePath = @FilePath,
			MgrComments = @MgrComments,
			ControllerComments = @ControllerComments,
			CurrentStatus = @CurrentStatus,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy,
			SubjectNo = @SubjectNo
			WHERE
			AgendaId = @AgendaId;

			SET @MinutesId = 0;
			SET @MinutesId = (SELECT MinutesId FROM View_Minute WHERE AgendaId = @AgendaId);

			UPDATE Minutes SET
			ActualResolution = @ProposedResolution
			WHERE MinutesId = @MinutesId;

			IF (@SubjectTypeIdOld != @SubjectTypeId)
			BEGIN
				SET @SubjectTypeNameOld = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeIdOld);
				SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', @SubjectTypeNameOld, @SubjectTypeName, @UpdatedBy, GETDATE());
			END
			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTypeOld != @AgendaType)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', @AgendaTypeOld, @AgendaType, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextOld != @AgendaText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', @AgendaTextOld, @AgendaText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextPathOld != @AgendaTextPath)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', @AgendaTextPathOld, @AgendaTextPath, @UpdatedBy, GETDATE());
			END
			IF (@ProposedResolutionOld != @ProposedResolution)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', @ProposedResolutionOld, @ProposedResolution, @UpdatedBy, GETDATE());
			END

			-- AlertRefresh-Step36: a change marks the item's alert unread again, and shown again if it was removed, for
			-- every recipient except the acting user; an Update that changes nothing leaves the alert as it is
			SET @RfChanged = CASE
				WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL) THEN 1
				WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL) THEN 1
				WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, '')) THEN 1
				WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N'')) THEN 1
				WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N'')) THEN 1
				WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N'')) THEN 1
				WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')) THEN 1
				WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')) THEN 1
				ELSE 0 END;

			-- DepartmentApprovers-Step53: rows marked as handled ('H', 'N' or 'M') and rows of inactive users are left as they are
			IF (@RfChanged = 1)
				UPDATE m SET ReadStatus = 0, StatusId = 1
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				JOIN Users ru ON ru.UserId = m.UserId
				WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId
				  AND m.UserId <> @ActingUserId
				  AND m.HandledReason IS NULL
				  AND ru.AccountStatus = 1;

			-- UpdateMail-Step37: the changed fields for the update mail (the comparisons above, one per field: the list is
			-- empty exactly when @RfChanged is 0)
			SET @ChangedFields =
				CASE WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL)
				       THEN ',SubjectType' ELSE '' END
				+ CASE WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N''))
				       THEN ',ShortText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, ''))
				       THEN ',AgendaType' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N''))
				       THEN ',AgendaText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N''))
				       THEN CASE WHEN DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Attached'
				                 WHEN DATALENGTH(ISNULL(@AgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Removed'
				                 ELSE ',AgendaTextFile:Replaced' END
				       ELSE '' END
				+ CASE WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N''))
				       THEN ',ProposedResolution' ELSE '' END
				+ CASE WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N''))
				       THEN ',Attachments' ELSE '' END
				+ CASE WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N''))
				       THEN ',MgrComments' ELSE '' END
				+ CASE WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N''))
				       THEN ',ControllerComments' ELSE '' END
				+ CASE WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL)
				       THEN ',SubjectNo' ELSE '' END
				+ '';
			IF (LEN(@ChangedFields) > 0)
				SET @ChangedFields = STUFF(@ChangedFields, 1, 1, '');

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AgendaSave;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditAgendaByManager (replaced)
-------------------------------------------------------------------------------
GO


-- Agenda - add / edit by a manager, refused once the agenda is finalized (MeetingLocks-Step16).
-- The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX); @FilePath
-- VARCHAR(255)); a change of the Proposed Resolution is audited as 'ProposedResolution' (was 'ShortText')
-- CommentAuthor-Step35: MgrApprovedBy and MgrApprovedDate are the acting user and GETDATE() when the Manager saves a new
-- item (it is saved as approved by the Manager) and, on an edit, only when the text of MgrComments changes
-- AlertRefresh-Step36: an Update that changes a saved field marks the item's alert unread again (ReadStatus 0)
-- and shown again (StatusId 1) for every recipient except the acting user; no alert row is added, and
-- Alert_Master (CreatedOn, AlertTypeCode) is not changed. Text is compared exactly (case and trailing spaces
-- count; NULL and empty text are the same); for a number a change from NULL or to NULL counts
-- UpdateMail-Step37: @ChangedFields (OUTPUT, optional) returns the fields an Update changed, by the comparison of
-- AlertRefresh-Step36, as a comma list of codes in a fixed order; empty for a new item, a refusal or an Update
-- that changes nothing. Agenda Entry sends the update mail from it; nothing else changes
-- DepartmentApprovers-Step53 (step UD1b): the new item's alert goes to the active Controllers and to the active users
-- whose home department is the item's department, never to the Admin role; the refresh of an Update leaves rows
-- marked as handled and rows of inactive users as they are. The route is unchanged (AMA, approved by himself).
-- ManagerScope-Step54 (step UD1c): a new item is saved only in an active department of which the acting user is an
-- active Manager (fn_ManagerDepartments), an Update only of an item he entered or of one of his departments; otherwise
-- Reason 30 and nothing is saved. An Update still never writes the department, the status or the creator. The new
-- item's alert also goes to the other active Managers of the item's department (fn_DepartmentManagers), whatever
-- their home department.
-- ManagerNewItem-Step59 (step UD1d): the new item's alert leaves out its creator (he entered it), and each other active
-- Manager of the item's department (fn_DepartmentManagers) gets his row with RowAlertTypeCode 'AMN' (new item entered by
-- another Manager), which the Dashboard shows him while the alert is AMA (fn_DashboardAlerts); the item still waits for
-- the Controller. The active Controllers and the users whose home department is the item's department get their rows
-- as before; inactive users and the system account get none.
-- ActingUser-Step65 (step SP3b2): refused first unless the acting user is an active Manager (Reason 8 or 38). Then,
-- after the agenda lock rule and Reason 30: the meeting date before today (business date, dbo.fn_BusinessToday; a
-- meeting with no date stays open) refuses a new item and an Update (Reason 20); an Update not once the Controller
-- approved or rejected the item (Reason 39, ReasonDetail 'Controller:Approved' and so on; 'Manager:Rejected' when the
-- Manager had rejected it): fn_AgendaItemRefusal, the rules of the page. Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditAgendaByManager]
(@Code VARCHAR(50),
@AgendaId INT,
@AgendaNo VARCHAR(50),
@CommitteeId INT,
@MeetingId INT,
@DepartmentId INT,
@SubjectTypeId INT,
@ShortText NVARCHAR(MAX),
@AgendaType VARCHAR(50),
@AgendaText NVARCHAR(MAX),
@AgendaTextPath NVARCHAR(MAX),
@ProposedResolution NVARCHAR(MAX),
@FilePath NVARCHAR(MAX),
@MgrComments NVARCHAR(MAX),
@ControllerComments NVARCHAR(MAX),
@CurrentStatus VARCHAR(50),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@SubjectNo INT,
@ActingUserId INT,
@ChangedFields VARCHAR(400) = NULL OUTPUT)   -- UpdateMail-Step37
AS
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @agenda_id INT
	DECLARE @Mgr_Id INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @SubNo INT
	DECLARE @SubjectTypeName VARCHAR(50)
	DECLARE @SubjectTypeNameOld VARCHAR(50)
	DECLARE @SubjectTypeIdOld INT
	DECLARE @ShortTextOld NVARCHAR(MAX)
	DECLARE @AgendaTypeOld VARCHAR(50)
	DECLARE @AgendaTextOld NVARCHAR(MAX)
	DECLARE @AgendaTextPathOld NVARCHAR(MAX)
	DECLARE @ProposedResolutionOld NVARCHAR(MAX)
	DECLARE @MgrCommentsOld NVARCHAR(MAX)
	DECLARE @MinutesId INT
	DECLARE @NextAgendaNo AS VARCHAR(50);
	DECLARE @Prefix1 AS VARCHAR(50);
	DECLARE @Prefix2 AS VARCHAR(50);
	DECLARE @Prefix AS VARCHAR(50);
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @Locked INT;
	DECLARE @RfSubjectTypeId INT;   -- AlertRefresh-Step36: the saved values before an Update
	DECLARE @RfShortText NVARCHAR(MAX);
	DECLARE @RfAgendaType VARCHAR(50);
	DECLARE @RfAgendaText NVARCHAR(MAX);
	DECLARE @RfAgendaTextPath NVARCHAR(MAX);
	DECLARE @RfProposedResolution NVARCHAR(MAX);
	DECLARE @RfFilePath NVARCHAR(MAX);
	DECLARE @RfMgrComments NVARCHAR(MAX);
	DECLARE @RfControllerComments NVARCHAR(MAX);
	DECLARE @RfSubjectNo INT;
	DECLARE @RfChanged INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @ChangedFields = '';   -- UpdateMail-Step37

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaSaveManager;

		IF (@Code = 'Update')
			SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first: active and of the page's role (Reason 8 or 38)
		SELECT @Reason = Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'manager');

		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 0);

		-- ManagerScope-Step54: the department of a new item, the item of an Update (Reason 30, nothing saved)
		IF (@Reason = 0 AND @Code = 'Save'
		    AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md
		                    JOIN Department dd ON dd.DepartmentId = md.DepartmentId
		                    WHERE md.DepartmentId = @DepartmentId AND dd.StatusId = 1))
		BEGIN
			SET @Reason = 30;
			SET @Detail = N'';
		END
		IF (@Reason = 0 AND @Code = 'Update'
		    AND EXISTS (SELECT 1 FROM Agenda ag WHERE ag.AgendaId = @AgendaId)
		    AND NOT EXISTS (SELECT 1 FROM Agenda ag
		                    WHERE ag.AgendaId = @AgendaId
		                      AND (ag.CreatedBy = @ActingUserId
		                           OR ag.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))))
		BEGIN
			SET @Reason = 30;
			SET @Detail = N'';
		END

		-- ActingUser-Step65 (step SP3b2): the rules of Agenda Entry (fn_AgendaItemRefusal): the meeting date (business date;
		-- a meeting with no date stays open), and on an Update the owner and the approval status of the role
		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail
			FROM dbo.fn_AgendaItemRefusal(@LockMeetingId, CASE WHEN @Code = 'Update' THEN @AgendaId ELSE NULL END, @ActingUserId, 'manager');

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			SET @Prefix1 = (SELECT CommitteeCode FROM Committee WHERE CommitteeId = @CommitteeId)
			SET @Prefix2 = (SELECT MeetingNo FROM Meeting WHERE MeetingId = @MeetingId)
			SET @Prefix = @Prefix1 + '-' + @Prefix2 + '-';

			SET @NextAgendaNo = (SELECT MAX(AgendaNo) FROM Agenda
						WHERE MeetingId = @MeetingId);

			SET @AgendaNo = SUBSTRING(ISNULL(@NextAgendaNo,0),11,13);
			SET @AgendaNo = @AgendaNo + 1;

			IF (@AgendaNo <= 0)
			BEGIN
				SET @NextAgendaNo = @Prefix + '001';
			END
			IF (@AgendaNo >= 1 AND @AgendaNo <= 9)
			BEGIN
				SET @NextAgendaNo = @Prefix + '00' + CONVERT(VARCHAR(50),@AgendaNo);
			END
			IF (@AgendaNo >= 10 AND @AgendaNo <= 99)
			BEGIN
				SET @NextAgendaNo = @Prefix + '0' + CONVERT(VARCHAR(50),@AgendaNo);
			END

			SET @AgendaNo = @NextAgendaNo;

			INSERT INTO Agenda
			(AgendaNo, CommitteeId, MeetingId, DepartmentId,
			SubjectTypeId, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath,
			AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrComments, MgrApprovedStatus)
			VALUES
			(@AgendaNo, @CommitteeId, @MeetingId, @DepartmentId,
			@SubjectTypeId, @ShortText, @AgendaType, @AgendaText, @AgendaTextPath, @ProposedResolution, @FilePath,
			'AMA', @CurrentStatus, @CreatedOn, @CreatedBy, @MgrComments, 'Approved');

			SET @agenda_id = @@identity

			-- CommentAuthor-Step35: the new item is saved as approved by the Manager: who and when
			UPDATE Agenda SET MgrApprovedBy = @ActingUserId, MgrApprovedDate = GETDATE() WHERE AgendaId = @agenda_id;

			SET @SourceType = 'Agenda'
			SET @DisplayText = 'Agenda (' + @AgendaNo + ')'

			INSERT INTO Alert_Master
			(SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, @agenda_id, @DepartmentId, @DisplayText, 'AMA', 3, @CommitteeId, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			-- ManagerNewItem-Step59: no row for the creator; the other Managers of the department get the AMN row
			INSERT INTO Alert_User_Map
			(AlertId, [UserId], ReadStatus, StatusId, RowAlertTypeCode)
			(SELECT @alert_id, [UserId],0,1,
				CASE WHEN UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm) THEN 'AMN' ELSE NULL END
				FROM Users WHERE (RoleId = 2 OR
				UserId IN (SELECT Users.UserId FROM Users WHERE Users.DepartmentId = @DepartmentId)
				OR UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm))   -- ManagerScope-Step54
				AND AccountStatus = 1 AND IsSystem = 0
				AND UserId <> ISNULL(@CreatedBy, 0)   -- ManagerNewItem-Step59
				AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin'));   -- DepartmentApprovers-Step53

			SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

			INSERT INTO [Audit_Trail_Master]
	           ([Audit_Type], [Audit_Table], [Key_Field], [Key_Value], [Field_Name],
				[Old_Value], [New_Value], [Update_By], [Update_On])
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', '', @SubjectTypeName, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', '', @ShortText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', '', @AgendaType, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', '', @AgendaText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', '', @AgendaTextPath, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', '', @ProposedResolution, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'FilePath', '', @FilePath, @UpdatedBy, GETDATE();

			SET @Result = 1;
		END

		IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			-- AlertRefresh-Step36: the saved values, to see below whether this Update changes anything
			SELECT @RfSubjectTypeId = SubjectTypeId, @RfShortText = ShortText, @RfAgendaType = AgendaType,
			       @RfAgendaText = AgendaText, @RfAgendaTextPath = AgendaTextPath, @RfProposedResolution = ProposedResolution,
			       @RfFilePath = FilePath, @RfMgrComments = MgrComments, @RfControllerComments = ControllerComments,
			       @RfSubjectNo = SubjectNo
			FROM Agenda WHERE AgendaId = @AgendaId;

			SET @SubjectTypeIdOld = (SELECT SubjectTypeId FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ShortTextOld = (SELECT ShortText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTypeOld = (SELECT AgendaType FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextOld = (SELECT AgendaText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextPathOld = (SELECT AgendaTextPath FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ProposedResolutionOld = (SELECT ProposedResolution FROM Agenda WHERE AgendaId = @AgendaId);
			SET @MgrCommentsOld = (SELECT MgrComments FROM Agenda WHERE AgendaId = @AgendaId);   -- CommentAuthor-Step35

			UPDATE Agenda SET
			SubjectTypeId = @SubjectTypeId,
			ShortText = @ShortText,
			AgendaType = @AgendaType,
			AgendaText = @AgendaText,
			AgendaTextPath = @AgendaTextPath,
			ProposedResolution = @ProposedResolution,
			FilePath = @FilePath,
			MgrComments = @MgrComments,
			ControllerComments = @ControllerComments,
			CurrentStatus = @CurrentStatus,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy,
			SubjectNo = @SubjectNo
			WHERE
			AgendaId = @AgendaId;

			-- CommentAuthor-Step35: who and when of the Manager's comment, only when its text changed (an exact comparison:
			-- case and trailing spaces count; NULL and empty text are the same)
			IF (ISNULL(@MgrCommentsOld, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
			    OR DATALENGTH(ISNULL(@MgrCommentsOld, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')))
				UPDATE Agenda SET MgrApprovedBy = @ActingUserId, MgrApprovedDate = GETDATE() WHERE AgendaId = @AgendaId;

			SET @MinutesId = 0;
			SET @MinutesId = (SELECT MinutesId FROM View_Minute WHERE AgendaId = @AgendaId);

			UPDATE Minutes SET
			ActualResolution = @ProposedResolution
			WHERE MinutesId = @MinutesId;

			IF (@SubjectTypeIdOld != @SubjectTypeId)
			BEGIN
				SET @SubjectTypeNameOld = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeIdOld);
				SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', @SubjectTypeNameOld, @SubjectTypeName, @UpdatedBy, GETDATE());
			END
			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTypeOld != @AgendaType)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', @AgendaTypeOld, @AgendaType, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextOld != @AgendaText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', @AgendaTextOld, @AgendaText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextPathOld != @AgendaTextPath)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', @AgendaTextPathOld, @AgendaTextPath, @UpdatedBy, GETDATE());
			END
			IF (@ProposedResolutionOld != @ProposedResolution)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', @ProposedResolutionOld, @ProposedResolution, @UpdatedBy, GETDATE());
			END

			-- AlertRefresh-Step36: a change marks the item's alert unread again, and shown again if it was removed, for
			-- every recipient except the acting user; an Update that changes nothing leaves the alert as it is
			SET @RfChanged = CASE
				WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL) THEN 1
				WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL) THEN 1
				WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, '')) THEN 1
				WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N'')) THEN 1
				WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N'')) THEN 1
				WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N'')) THEN 1
				WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')) THEN 1
				WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')) THEN 1
				ELSE 0 END;

			-- DepartmentApprovers-Step53: rows marked as handled ('H', 'N' or 'M') and rows of inactive users are left as they are
			IF (@RfChanged = 1)
				UPDATE m SET ReadStatus = 0, StatusId = 1
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				JOIN Users ru ON ru.UserId = m.UserId
				WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId
				  AND m.UserId <> @ActingUserId
				  AND m.HandledReason IS NULL
				  AND ru.AccountStatus = 1;

			-- UpdateMail-Step37: the changed fields for the update mail (the comparisons above, one per field: the list is
			-- empty exactly when @RfChanged is 0)
			SET @ChangedFields =
				CASE WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL)
				       THEN ',SubjectType' ELSE '' END
				+ CASE WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N''))
				       THEN ',ShortText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, ''))
				       THEN ',AgendaType' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N''))
				       THEN ',AgendaText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N''))
				       THEN CASE WHEN DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Attached'
				                 WHEN DATALENGTH(ISNULL(@AgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Removed'
				                 ELSE ',AgendaTextFile:Replaced' END
				       ELSE '' END
				+ CASE WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N''))
				       THEN ',ProposedResolution' ELSE '' END
				+ CASE WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N''))
				       THEN ',Attachments' ELSE '' END
				+ CASE WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N''))
				       THEN ',MgrComments' ELSE '' END
				+ CASE WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N''))
				       THEN ',ControllerComments' ELSE '' END
				+ CASE WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL)
				       THEN ',SubjectNo' ELSE '' END
				+ '';
			IF (LEN(@ChangedFields) > 0)
				SET @ChangedFields = STUFF(@ChangedFields, 1, 1, '');

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AgendaSaveManager;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditAgendaByController (replaced)
-------------------------------------------------------------------------------
GO


-- Agenda - add / edit by the Controller; after the agenda is finalized only with the Admin option on (MeetingLocks-Step16).
-- The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX); @FilePath
-- VARCHAR(255)); a change of the Proposed Resolution is audited as 'ProposedResolution' (was 'ShortText')
-- CommentAuthor-Step35: ControllerApprovedBy and ControllerApprovedDate are the acting user and GETDATE() when the Controller saves a new
-- item (it is saved as approved by the Controller) and, on an edit, only when the text of ControllerComments changes
-- AlertRefresh-Step36: an Update that changes a saved field marks the item's alert unread again (ReadStatus 0)
-- and shown again (StatusId 1) for every recipient except the acting user; no alert row is added, and
-- Alert_Master (CreatedOn, AlertTypeCode) is not changed. Text is compared exactly (case and trailing spaces
-- count; NULL and empty text are the same); for a number a change from NULL or to NULL counts
-- UpdateMail-Step37: @ChangedFields (OUTPUT, optional) returns the fields an Update changed, by the comparison of
-- AlertRefresh-Step36, as a comma list of codes in a fixed order; empty for a new item, a refusal or an Update
-- that changes nothing. Agenda Entry sends the update mail from it; nothing else changes
-- DepartmentApprovers-Step53 (step UD1b): the new item's alert goes to the active users whose home department is the
-- item's department, never to the Admin role; the refresh of an Update leaves rows marked as handled and rows of
-- inactive users as they are. An Update that moves an item waiting at AC to another department gives every active
-- Manager of the new department his row (spr_SetManagerAlertRows), as for a new item, and marks the unmarked rows of the
-- other Managers (not Managers of the item's new department) 'M' (item moved to another department), by the Controller.
-- ManagerNewItem-Step59 (step UD1d): an Update that moves a Manager's new item (at AMA; its creator held the Manager role on
-- the day he entered it, fn_UserRoleOn of step 56, which a comment edit does not change) to another department marks its unmarked AMN rows of the users who are not Managers of the new department 'M' (item
-- moved to another department), by the Controller, and gives every other active Manager of the new department an
-- unread AMN row (his row marked 'M' or unmarked is used again; a row marked 'H' or 'N' is left).
-- ActingUser-Step65 (step SP3b2): refused first unless the acting user is an active Controller (Reason 8 or 38). Then,
-- after the agenda lock rule: the meeting date before today (business date, dbo.fn_BusinessToday; a meeting with no
-- date stays open) refuses a new item and an Update (Reason 20). No owner or approval-status rule: the Controller may
-- edit any item, as the page allows. Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditAgendaByController]
(@Code VARCHAR(50),
@AgendaId INT,
@AgendaNo VARCHAR(50),
@CommitteeId INT,
@MeetingId INT,
@DepartmentId INT,
@SubjectTypeId INT,
@ShortText NVARCHAR(MAX),
@AgendaType VARCHAR(50),
@AgendaText NVARCHAR(MAX),
@AgendaTextPath NVARCHAR(MAX),
@ProposedResolution NVARCHAR(MAX),
@FilePath NVARCHAR(MAX),
@MgrComments NVARCHAR(MAX),
@ControllerComments NVARCHAR(MAX),
@CurrentStatus VARCHAR(50),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@SubjectNo INT,
@ActingUserId INT,
@ChangedFields VARCHAR(400) = NULL OUTPUT)   -- UpdateMail-Step37
AS
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @agenda_id INT
	DECLARE @Mgr_Id INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @SubNo INT
	DECLARE @SubjectTypeName VARCHAR(50)
	DECLARE @SubjectTypeNameOld VARCHAR(50)
	DECLARE @SubjectTypeIdOld INT
	DECLARE @ShortTextOld NVARCHAR(MAX)
	DECLARE @AgendaTypeOld VARCHAR(50)
	DECLARE @AgendaTextOld NVARCHAR(MAX)
	DECLARE @AgendaTextPathOld NVARCHAR(MAX)
	DECLARE @ProposedResolutionOld NVARCHAR(MAX)
	DECLARE @ControllerCommentsOld NVARCHAR(MAX)
	DECLARE @AgendaStatus VARCHAR(50)
	DECLARE @MinutesId INT
	DECLARE @NextAgendaNo AS VARCHAR(50);
	DECLARE @Prefix1 AS VARCHAR(50);
	DECLARE @Prefix2 AS VARCHAR(50);
	DECLARE @Prefix AS VARCHAR(50);
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @Locked INT;
	DECLARE @RfSubjectTypeId INT;   -- AlertRefresh-Step36: the saved values before an Update
	DECLARE @RfShortText NVARCHAR(MAX);
	DECLARE @RfAgendaType VARCHAR(50);
	DECLARE @RfAgendaText NVARCHAR(MAX);
	DECLARE @RfAgendaTextPath NVARCHAR(MAX);
	DECLARE @RfProposedResolution NVARCHAR(MAX);
	DECLARE @RfFilePath NVARCHAR(MAX);
	DECLARE @RfMgrComments NVARCHAR(MAX);
	DECLARE @RfControllerComments NVARCHAR(MAX);
	DECLARE @RfSubjectNo INT;
	DECLARE @RfDepartmentId INT;
	DECLARE @NiCreator INT;   -- ManagerNewItem-Step59
	DECLARE @RfChanged INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @ChangedFields = '';   -- UpdateMail-Step37

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaSaveController;

		IF (@Code = 'Update')
			SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first: active and of the page's role (Reason 8 or 38)
		SELECT @Reason = Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'controller');

		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 1);

		-- ActingUser-Step65 (step SP3b2): the rules of Agenda Entry (fn_AgendaItemRefusal): the meeting date (business date;
		-- a meeting with no date stays open), and on an Update the owner and the approval status of the role
		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail
			FROM dbo.fn_AgendaItemRefusal(@LockMeetingId, CASE WHEN @Code = 'Update' THEN @AgendaId ELSE NULL END, @ActingUserId, 'controller');

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			SET @Prefix1 = (SELECT CommitteeCode FROM Committee WHERE CommitteeId = @CommitteeId)
			SET @Prefix2 = (SELECT MeetingNo FROM Meeting WHERE MeetingId = @MeetingId)
			SET @Prefix = @Prefix1 + '-' + @Prefix2 + '-';

			SET @NextAgendaNo = (SELECT MAX(AgendaNo) FROM Agenda
						WHERE MeetingId = @MeetingId);

			SET @AgendaNo = SUBSTRING(ISNULL(@NextAgendaNo,0),11,13);
			SET @AgendaNo = @AgendaNo + 1;

			IF (@AgendaNo <= 0)
			BEGIN
				SET @NextAgendaNo = @Prefix + '001';
			END
			IF (@AgendaNo >= 1 AND @AgendaNo <= 9)
			BEGIN
				SET @NextAgendaNo = @Prefix + '00' + CONVERT(VARCHAR(50),@AgendaNo);
			END
			IF (@AgendaNo >= 10 AND @AgendaNo <= 99)
			BEGIN
				SET @NextAgendaNo = @Prefix + '0' + CONVERT(VARCHAR(50),@AgendaNo);
			END

			SET @AgendaNo = @NextAgendaNo;

			INSERT INTO Agenda
			(AgendaNo, CommitteeId, MeetingId, DepartmentId,
			SubjectTypeId, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath,
			AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, ControllerComments, ControllerApprovedStatus)
			VALUES
			(@AgendaNo, @CommitteeId, @MeetingId, @DepartmentId,
			@SubjectTypeId, @ShortText, @AgendaType, @AgendaText, @AgendaTextPath, @ProposedResolution, @FilePath,
			'ACA', @CurrentStatus, @CreatedOn, @CreatedBy, @ControllerComments, 'Approved');

			SET @agenda_id = @@identity

			-- CommentAuthor-Step35: the new item is saved as approved by the Controller: who and when
			UPDATE Agenda SET ControllerApprovedBy = @ActingUserId, ControllerApprovedDate = GETDATE() WHERE AgendaId = @agenda_id;

			SET @SourceType = 'Agenda'
			SET @DisplayText = 'Agenda (' + @AgendaNo + ')'

			INSERT INTO Alert_Master
			(SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, @agenda_id, @DepartmentId, @DisplayText, 'ACA', 3, @CommitteeId, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			INSERT INTO Alert_User_Map
			(AlertId, [UserId], ReadStatus, StatusId)
			(SELECT @alert_id, [UserId],0,1 FROM Users WHERE (
				UserId IN (SELECT Users.UserId FROM Users WHERE Users.DepartmentId = @DepartmentId))
				AND AccountStatus = 1 AND IsSystem = 0
				AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin'));   -- DepartmentApprovers-Step53

			SET @SubNo = (SELECT MAX(SubjectNo) FROM Agenda WHERE MeetingId = @MeetingId
								AND ControllerApprovedStatus = 'Approved');
			SET @SubNo = ISNULL(@SubNo,0);
			SET @SubNo = @SubNo + 1;

			UPDATE Agenda SET
			SubjectNo = @SubNo
			WHERE MeetingId = @MeetingId
			AND ControllerApprovedStatus = 'Approved'
			AND AgendaId = @agenda_id;

			-- An agenda added after the agenda was finalized gets its Minutes row here
			SET @AgendaStatus = (SELECT AgendaStatus FROM Meeting WHERE MeetingId = @MeetingId);

			IF (@AgendaStatus = 'Close')
			BEGIN
				INSERT INTO Minutes
				(
				AgendaId, DecisionTypeId, Directions, ActualResolution,
				CreatedOn, CreatedBy, UpdatedOn, UpdatedBy
				)
				VALUES
				(@agenda_id, 3, ' ', @ProposedResolution, GETDATE(), 1, GETDATE(), 1);
			END

			SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

			INSERT INTO [Audit_Trail_Master]
	           ([Audit_Type], [Audit_Table], [Key_Field], [Key_Value], [Field_Name],
				[Old_Value], [New_Value], [Update_By], [Update_On])
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', '', @SubjectTypeName, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', '', @ShortText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', '', @AgendaType, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', '', @AgendaText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', '', @AgendaTextPath, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', '', @ProposedResolution, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'FilePath', '', @FilePath, @UpdatedBy, GETDATE();

			SET @Result = 1;
		END

		IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			-- AlertRefresh-Step36: the saved values, to see below whether this Update changes anything
			SELECT @RfSubjectTypeId = SubjectTypeId, @RfShortText = ShortText, @RfAgendaType = AgendaType,
			       @RfAgendaText = AgendaText, @RfAgendaTextPath = AgendaTextPath, @RfProposedResolution = ProposedResolution,
			       @RfFilePath = FilePath, @RfMgrComments = MgrComments, @RfControllerComments = ControllerComments,
			       @RfSubjectNo = SubjectNo, @RfDepartmentId = DepartmentId
			FROM Agenda WHERE AgendaId = @AgendaId;

			SET @SubjectTypeIdOld = (SELECT SubjectTypeId FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ShortTextOld = (SELECT ShortText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTypeOld = (SELECT AgendaType FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextOld = (SELECT AgendaText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextPathOld = (SELECT AgendaTextPath FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ProposedResolutionOld = (SELECT ProposedResolution FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ControllerCommentsOld = (SELECT ControllerComments FROM Agenda WHERE AgendaId = @AgendaId);   -- CommentAuthor-Step35

			UPDATE Agenda SET
			DepartmentId = @DepartmentId,
			SubjectTypeId = @SubjectTypeId,
			ShortText = @ShortText,
			AgendaType = @AgendaType,
			AgendaText = @AgendaText,
			AgendaTextPath = @AgendaTextPath,
			ProposedResolution = @ProposedResolution,
			FilePath = @FilePath,
			MgrComments = @MgrComments,
			ControllerComments = @ControllerComments,
			CurrentStatus = @CurrentStatus,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy,
			SubjectNo = @SubjectNo
			WHERE
			AgendaId = @AgendaId;

			-- CommentAuthor-Step35: who and when of the Controller's comment, only when its text changed (an exact comparison:
			-- case and trailing spaces count; NULL and empty text are the same)
			IF (ISNULL(@ControllerCommentsOld, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
			    OR DATALENGTH(ISNULL(@ControllerCommentsOld, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')))
				UPDATE Agenda SET ControllerApprovedBy = @ActingUserId, ControllerApprovedDate = GETDATE() WHERE AgendaId = @AgendaId;

			SET @MinutesId = 0;
			SET @MinutesId = (SELECT MinutesId FROM View_Minute WHERE AgendaId = @AgendaId);

			UPDATE Minutes SET
			ActualResolution = @ProposedResolution
			WHERE MinutesId = @MinutesId;

			IF (@SubjectTypeIdOld != @SubjectTypeId)
			BEGIN
				SET @SubjectTypeNameOld = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeIdOld);
				SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', @SubjectTypeNameOld, @SubjectTypeName, @UpdatedBy, GETDATE());
			END
			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTypeOld != @AgendaType)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', @AgendaTypeOld, @AgendaType, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextOld != @AgendaText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', @AgendaTextOld, @AgendaText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextPathOld != @AgendaTextPath)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', @AgendaTextPathOld, @AgendaTextPath, @UpdatedBy, GETDATE());
			END
			IF (@ProposedResolutionOld != @ProposedResolution)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', @ProposedResolutionOld, @ProposedResolution, @UpdatedBy, GETDATE());
			END

			-- AlertRefresh-Step36: a change marks the item's alert unread again, and shown again if it was removed, for
			-- every recipient except the acting user; an Update that changes nothing leaves the alert as it is
			SET @RfChanged = CASE
				WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL) THEN 1
				WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL) THEN 1
				WHEN @RfDepartmentId <> @DepartmentId OR (@RfDepartmentId IS NULL AND @DepartmentId IS NOT NULL) OR (@RfDepartmentId IS NOT NULL AND @DepartmentId IS NULL) THEN 1
				WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, '')) THEN 1
				WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N'')) THEN 1
				WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N'')) THEN 1
				WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N'')) THEN 1
				WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')) THEN 1
				WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')) THEN 1
				ELSE 0 END;

			-- DepartmentApprovers-Step53: rows marked as handled ('H', 'N' or 'M') and rows of inactive users are left as they are
			IF (@RfChanged = 1)
				UPDATE m SET ReadStatus = 0, StatusId = 1
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				JOIN Users ru ON ru.UserId = m.UserId
				WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId
				  AND m.UserId <> @ActingUserId
				  AND m.HandledReason IS NULL
				  AND ru.AccountStatus = 1;

			-- DepartmentApprovers-Step53: an item at AC moved to another department waits for that department's Managers
			IF (@RfDepartmentId <> @DepartmentId
			    AND EXISTS (SELECT 1 FROM Agenda WHERE AgendaId = @AgendaId AND AgendaStatusCode = 'AC'))
			BEGIN
				SET @alert_id = (SELECT TOP 1 am.AlertId FROM Alert_Master am
				                 WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId ORDER BY am.AlertId DESC);
				IF (@alert_id IS NOT NULL)
				BEGIN
					UPDATE m SET HandledReason = 'M', HandledBy = @ActingUserId, HandledOn = GETDATE(), ReadStatus = 1
					FROM Alert_User_Map m
					INNER JOIN Users hu ON hu.UserId = m.UserId
					INNER JOIN Roles hr ON hr.RoleId = hu.RoleId
					WHERE m.AlertId = @alert_id AND m.HandledReason IS NULL AND hr.RoleCode = 'manager'
					  AND m.UserId NOT IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm);

					EXEC dbo.spr_SetManagerAlertRows @AlertId = @alert_id, @ActingUserId = @ActingUserId;
				END
			END

			-- ManagerNewItem-Step59: a Manager's new item at AMA moved to another department: the AMN rows follow the department
			IF (@RfDepartmentId <> @DepartmentId
			    AND EXISTS (SELECT 1 FROM Agenda ag WHERE ag.AgendaId = @AgendaId AND ag.AgendaStatusCode = 'AMA'
			                AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(ag.CreatedOn AS DATE)) ro
			                            WHERE ro.UserId = ag.CreatedBy AND ro.RoleCode = 'manager')))
			BEGIN
				SET @alert_id = (SELECT TOP 1 am.AlertId FROM Alert_Master am
				                 WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId ORDER BY am.AlertId DESC);
				SET @NiCreator = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId);
				IF (@alert_id IS NOT NULL)
				BEGIN
					UPDATE m SET HandledReason = 'M', HandledBy = @ActingUserId, HandledOn = GETDATE(), ReadStatus = 1
					FROM Alert_User_Map m
					WHERE m.AlertId = @alert_id AND m.HandledReason IS NULL AND m.RowAlertTypeCode = 'AMN'
					  AND m.UserId NOT IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm);

					UPDATE m SET HandledReason = NULL, HandledBy = NULL, HandledOn = NULL, ReadStatus = 0, StatusId = 1, RowAlertTypeCode = 'AMN'
					FROM Alert_User_Map m
					WHERE m.AlertId = @alert_id AND m.UserId <> ISNULL(@NiCreator, 0)
					  AND (m.HandledReason IS NULL OR m.HandledReason = 'M')
					  AND m.UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm);

					INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId, RowAlertTypeCode)
					SELECT DISTINCT @alert_id, dm.UserId, 0, 1, 'AMN'
					FROM dbo.fn_DepartmentManagers(@DepartmentId) dm
					WHERE dm.UserId <> ISNULL(@NiCreator, 0)
					  AND NOT EXISTS (SELECT 1 FROM Alert_User_Map x WHERE x.AlertId = @alert_id AND x.UserId = dm.UserId);
				END
			END

			-- UpdateMail-Step37: the changed fields for the update mail (the comparisons above, one per field: the list is
			-- empty exactly when @RfChanged is 0)
			SET @ChangedFields =
				CASE WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL)
				       THEN ',SubjectType' ELSE '' END
				+ CASE WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N''))
				       THEN ',ShortText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, ''))
				       THEN ',AgendaType' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N''))
				       THEN ',AgendaText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N''))
				       THEN CASE WHEN DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Attached'
				                 WHEN DATALENGTH(ISNULL(@AgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Removed'
				                 ELSE ',AgendaTextFile:Replaced' END
				       ELSE '' END
				+ CASE WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N''))
				       THEN ',ProposedResolution' ELSE '' END
				+ CASE WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N''))
				       THEN ',Attachments' ELSE '' END
				+ CASE WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N''))
				       THEN ',MgrComments' ELSE '' END
				+ CASE WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N''))
				       THEN ',ControllerComments' ELSE '' END
				+ CASE WHEN @RfDepartmentId <> @DepartmentId OR (@RfDepartmentId IS NULL AND @DepartmentId IS NOT NULL) OR (@RfDepartmentId IS NOT NULL AND @DepartmentId IS NULL)
				       THEN ',Department' ELSE '' END
				+ CASE WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL)
				       THEN ',SubjectNo' ELSE '' END
				+ '';
			IF (LEN(@ChangedFields) > 0)
				SET @ChangedFields = STUFF(@ChangedFields, 1, 1, '');

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AgendaSaveController;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteAgendaByAgendaId (replaced)
-------------------------------------------------------------------------------
GO

-- Agenda - delete; after the agenda is finalized only the Controller with the Admin option on,
-- never once the minutes are finalized (MeetingLocks-Step16). Action items go first (FK #5, step 6).
-- ActingUser-Step65 (step SP3b2): Agenda Entry deletes for the Controller only: refused first unless the acting user
-- is an active Controller (Reason 8 or 38); after the agenda lock rule, the item's meeting date before today
-- (business date; a meeting with no date stays open) refuses (Reason 20). Nothing is deleted on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteAgendaByAgendaId]
@AgendaId INT,
@ActingUserId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @LockMeetingId INT;
DECLARE @Locked INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaDelete;

		SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first: active and of the page's role (Reason 8 or 38)
		SELECT @Reason = Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, 'controller');

		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 1);

		-- ActingUser-Step65: the item's meeting date (business date; no date: open)
		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail
			FROM dbo.fn_AgendaItemRefusal(@LockMeetingId, @AgendaId, @ActingUserId, 'controller');

		IF (@Reason = 0)
		BEGIN
			DELETE FROM Alert_Master
				WHERE SourceType = 'Agenda'
				AND SourceTypeId = @AgendaId;

			-- FK #5
			DELETE FROM Action_Item WHERE
			MinutesId IN (SELECT MinutesId FROM Minutes WHERE AgendaId = @AgendaId);

			DELETE FROM Minutes WHERE AgendaId = @AgendaId;

			DELETE FROM Agenda WHERE AgendaId = @AgendaId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AgendaDelete;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Count INT;
SELECT @Count = COUNT(*)
FROM (VALUES ('spr_AgendaFinalizeByMeetingId'), ('spr_UpdateMinutes'), ('spr_MinutesFinalizeByMeetingId'), ('spr_MinutesConfirmByMeetingId'), ('spr_UpdateAgendaShortText'), ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'), ('spr_DeleteMeetingMemberByMeetingMemberId'), ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'), ('spr_GetAgendaByMeetingIdDeptId'), ('spr_AddEditAgenda'), ('spr_AddEditAgendaByManager'), ('spr_AddEditAgendaByController'), ('spr_DeleteAgendaByAgendaId'),
             ('fn_BusinessToday'), ('spr_GetBusinessToday'), ('fn_ActingUserRefusal'), ('fn_AgendaItemRefusal')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ActingUser-Step65%';

IF (@Count = 20 AND EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'BusinessUtcOffsetMinutes'))
    PRINT 'Step 65 installed (20 objects, the setting row). Business date: ' + CONVERT(VARCHAR(10), dbo.fn_BusinessToday(), 120)
        + '; database server date: ' + CONVERT(VARCHAR(10), GETDATE(), 120) + '.';
ELSE
    RAISERROR('Step 65 is not complete: check the messages above.', 16, 1);
GO

SET NOEXEC OFF;
GO

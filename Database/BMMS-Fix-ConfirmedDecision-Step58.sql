/* ============================================================================
   BMMS - A confirmed Followup keeps its action item through Update Minutes
   (step 58, step FU3)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Owner decision FU3 (2026-11-28, plan approved with answers D1 to D6 and
   one addition). FU1 R6: a confirmed followup is final. Before this step a
   Save minutes (Code 'All') that changed the decision of such a minute away
   from Followup deleted its Action_Item, and the keys deleted its mapping
   and history rows with it.

   Objects
     spr_UpdateMinutes   REPLACED (text of step 38; every line of it kept).
                         Code 'All' reads the action item of the minute
                         under UPDLOCK, HOLDLOCK inside the save's own
                         transaction (or the caller's), so a Confirm made
                         since the page was loaded is seen:
                           - a decision other than Followup (DecisionTypeId
                             1; also NULL) for a minute whose action item is
                             confirmed is refused: Result 0, Reason 35,
                             ReasonDetail the AgendaNo; nothing is written.
                             Checked after Reasons 4, 7, 17 and 18 and before
                             Reason 22;
                           - a minute that stays Followup and whose action
                             item is confirmed: the Minutes row and the
                             agenda's Short Text save as before, but nothing
                             is written to Action_Item or ActionItem_User_Map
                             (no Directions copy, no UpdatedOn, no ReadStatus
                             change; owner answer D5);
                           - a Pending (not confirmed) item, a reopened item
                             and a minute without an item: as before.
                         Codes 'Directions' and 'ActualResolution' are
                         unchanged (they never write the action item). The
                         CATCH block and its THROW are unchanged (answer D6).
     spr_GetConfirmedFollowupMinutes   NEW, read only. @ActingUserId,
                         @MeetingId; OUTPUT @Result, @Reason. The minutes of
                         the meeting whose action item is confirmed
                         (MinutesId, AgendaNo), for the Update Minutes page
                         (the Decision drop-down of those rows is disabled).
                         Reason 8: the acting user is missing, inactive or
                         the system account; Reason 4: a role other than
                         Controller. A refused call returns no rows.

   The application build of step FU3 saves every row of a Submit in one
   transaction: any refusal (Reason 35 included) saves nothing.

   Marker ConfirmedDecision-Step58 in both objects. spr_UpdateMinutes keeps
   the texts of steps 6 (FK #5), 16, 17, 18, 23, 31 and 38, so those steps
   still read Installed in BMMS-Check-InstalledSteps.sql.

   Order: steps 38 and 47 must be installed first; the script stops if they
   are not. Re-running step 6, 16, 17, 18, 23, 31 or 38 after this step
   brings back an older spr_UpdateMinutes: step 58 reads Partly (1 of 2);
   run step 58 again.

   EXECUTE permission: as steps 42 to 57, the script grants nothing; the
   application login holds EXECUTE on the schema dbo.

   Changes no data. Safe to re-run. BMMS-Rollback-ConfirmedDecision-Step58.sql
   restores the step 38 text letter for letter and drops the new procedure.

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

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') NOT LIKE '%MinutesDueDate-Step38%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') NOT LIKE '%DueDateKeep-Step38%')
BEGIN
    RAISERROR('Step 38 is not installed in "%s" (spr_UpdateMinutes needs the markers MinutesDueDate-Step38 and DueDateKeep-Step38). The steps are installed in order: run BMMS-Fix-MinutesDueDate-Step38.sql first (BMMS-Check-InstalledSteps.sql shows which steps are installed), then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_ReopenFollowup')), '') NOT LIKE '%FollowupFinal-Step47%'
         OR OBJECT_ID('dbo.Action_Item_Status_History', 'U') IS NULL
         OR COL_LENGTH('dbo.Action_Item', 'IsConfirmed') IS NULL)
BEGIN
    RAISERROR('Step 47 is not installed in "%s" (spr_ReopenFollowup with the marker FollowupFinal-Step47 and the table Action_Item_Status_History are needed). Run BMMS-Fix-FollowupFinal-Step47.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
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

		IF (@MinutesStatus IS NULL)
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


-- ConfirmedDecision-Step58 (step FU3): the minutes of a meeting whose action item is confirmed, for the Update Minutes page
-- (their Decision drop-down is disabled). Read with the acting user: Reason 8 when missing, inactive or the system account,
-- Reason 4 for a role other than Controller; a refused call returns no rows. Writes nothing.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetConfirmedFollowupMinutes]
@ActingUserId INT = NULL,
@MeetingId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @ActingRole VARCHAR(50);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1 AND u.IsSystem = 0);

	IF (@ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole <> 'controller')
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT mi.MinutesId, a.AgendaNo
	FROM Minutes mi
	INNER JOIN Agenda a ON a.AgendaId = mi.AgendaId
	WHERE @Result = 1
	AND a.MeetingId = @MeetingId
	AND EXISTS (SELECT 1 FROM Action_Item ai WHERE ai.MinutesId = mi.MinutesId AND ISNULL(ai.IsConfirmed, 0) = 1)
	ORDER BY mi.MinutesId;
END
GO

IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') LIKE '%ConfirmedDecision-Step58%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') LIKE '%DueDateKeep-Step38%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes')), '') LIKE '%ConfirmedDecision-Step58%')
    PRINT 'Step 58 installed: spr_UpdateMinutes and spr_GetConfirmedFollowupMinutes (ConfirmedDecision-Step58). No data was changed.';
ELSE
    RAISERROR('Step 58 is not complete: spr_UpdateMinutes or spr_GetConfirmedFollowupMinutes does not carry the marker ConfirmedDecision-Step58. Read the messages above and run the script again.', 16, 1);
GO

SET NOEXEC OFF;
GO

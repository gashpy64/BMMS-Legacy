/* ============================================================================
   BMMS - Roll back step 58 (a confirmed Followup keeps its action item through
   Update Minutes, step FU3)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back spr_UpdateMinutes letter for letter as step 38 installed it (a
   decision changed away from Followup deletes the action item again, also a
   confirmed one; a Save minutes of a confirmed Followup copies the Directions
   into the item again) and drops spr_GetConfirmedFollowupMinutes. At its end
   the script compares the restored text with the text step 58 was built from
   (SHA-1, carriage returns left out, in pieces of 4,000 characters) and says
   so.

   Roll back the application build of step FU3 first or at the same time:
   that build reads spr_GetConfirmedFollowupMinutes when Update Minutes shows
   the minutes of a meeting, and stops with an error page without it.

   Changes no data. A second run refuses (step 58 is not installed: nothing
   to roll back). BMMS-Check-InstalledSteps.sql then shows step 58 Missing.

   It has no USE line: select the database in SSMS first. It stops if the
   current database name does not start with "BMMS". Plain ASCII. From the
   command line use sqlcmd -I.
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') NOT LIKE '%ConfirmedDecision-Step58%'
         AND OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes', 'P') IS NULL)
BEGIN
    RAISERROR('Step 58 is not installed in "%s" (spr_UpdateMinutes does not carry ConfirmedDecision-Step58 and spr_GetConfirmedFollowupMinutes does not exist): nothing to roll back. Nothing was changed.', 16, 1, @CurrentDatabase);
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

					IF (@CountActionItemId >= 1)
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

IF (OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes', 'P') IS NOT NULL)
    DROP PROCEDURE [dbo].[spr_GetConfirmedFollowupMinutes];
GO

DECLARE @D NVARCHAR(MAX), @I INT, @HUm VARCHAR(400);

-- spr_UpdateMinutes as it is now
SET @D = REPLACE(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), CHAR(13), ''); SET @HUm = ''; SET @I = 1;
WHILE (@D IS NOT NULL AND @I <= DATALENGTH(@D) / 2)
BEGIN
    SET @HUm = @HUm + CONVERT(VARCHAR(40), HASHBYTES('SHA1', CAST(SUBSTRING(@D, @I, 4000) AS NVARCHAR(4000))), 2);
    SET @I = @I + 4000;
END

IF (ISNULL(@HUm, '') <> 'A52EBE08A35FB657311FD1ABBA868BE0B36EFB4D3A07967D8F43DEC76F69BE24E508A9532274FD9A3F286C57C60559D94B980629473CB055EAC60589'
    OR OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes', 'P') IS NOT NULL)
    RAISERROR('Step 58: spr_UpdateMinutes was put back, but it is NOT letter for letter the text of step 38 (SHA-1 differs), or spr_GetConfirmedFollowupMinutes still exists. Tell the Consultant.', 16, 1);
ELSE
    PRINT 'Step 58 rolled back: spr_UpdateMinutes is again the text of step 38, letter for letter (SHA-1 compared); spr_GetConfirmedFollowupMinutes was dropped. No data was changed.';
GO

SET NOEXEC OFF;
GO

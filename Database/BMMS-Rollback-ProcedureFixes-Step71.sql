/* ============================================================================
   BMMS - Rollback of step 71 (step SX7, procedure fixes held back from
   SX2 to SX6)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the text each of the 11 procedures had at step 70, before
   BMMS-Fix-ProcedureFixes-Step71.sql replaced it:
     step 65 text (BMMS-Fix-ActingUser-Step65.sql)
                spr_AgendaFinalizeByMeetingId, spr_UpdateMinutes,
                spr_AddEditAgendaByManager, spr_MinutesConfirmByMeetingId
     step 62 text (BMMS-Fix-RoleExecutive-Step62.sql)
                spr_OpenDashboardActionItem
     step 48 text (BMMS-Fix-DashboardFollowupFinal-Step48.sql)
                spr_SaveDashboardActionText
     step 53 text (BMMS-Fix-DepartmentApprovers-Step53.sql)
                spr_UpdateAgendaByAgendaId
     step 69 text (BMMS-Fix-ProcedureSweep-Step69.sql)
                spr_GetAlertMailId
     step 67 text (BMMS-Fix-ControllerMasters-Step67.sql)
                spr_UpdateAttendance, spr_UpdateMeetingChairman
     baseline text (no earlier script creates it)
                spr_GetTotAmtByMemberId

   The texts are in this file, read from BMMS_Test at step 70 on 2026-12-12.
   Each is put back with ALTER PROCEDURE, which keeps the permissions and
   stores the text as before (SQL Server stores an ALTER as CREATE), but
   for spr_GetTotAmtByMemberId: its baseline text spells "create" in small
   letters, which an ALTER would store as "CREATE", so it is dropped and
   created inside the transaction and the rights given or denied on the
   procedure itself are written again. The
   file is LF and has no trailing spaces: the script turns each ~s~ and ~t~
   back into the space or tab that ended a line, each LF back into CR LF for
   a text that was stored with CR LF (column Crlf), then checks the SHA-1 of
   every text put back. The SHA-1 is taken as in the Fix script: CR, the
   spaces and tabs at the end of every line and the blank lines at the end
   of the text removed. A text that step 71 did not change is left as it is.

   Put back the step 70 site (the SX6 build) FIRST: the SX7 pages pass the
   new parameters of spr_AgendaFinalizeByMeetingId, which the step 70 text
   does not have.

   It stops, changing nothing, when none of the 11 carries the step 71 marker
   (step 71 is not installed, or it was already rolled back), or when one of
   the 11 neither carries the step 71 marker nor is at its step 70 text. All changes
   are made in one transaction.

   Data written while step 71 was installed stays: agenda items rejected by
   a finalize, the audit rows of a changed Short Text, sitting fees stored.

   It has no USE line: select the database in SSMS first. It stops if the
   current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII, LF.
   If you run it from the command line, use sqlcmd -I (quoted identifiers ON).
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
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- #Bmms71_TextHash (a temporary procedure of this window only; dropped at the end): the SHA-1 of a procedure's text
-- after CR is removed, the spaces and tabs at the end of every line are removed and the blank lines and whitespace
-- at the end of the text are removed (the rule for every SX batch: a BACPAC deploy to Azure drops the blank lines
-- after END). The text is hashed in pieces of 4,000 characters and the piece hashes are hashed again, so it also
-- runs where HASHBYTES takes no more than 8,000 bytes. 'missing' when the procedure does not exist.
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#Bmms71_TextHash') IS NOT NULL DROP PROCEDURE #Bmms71_TextHash;
GO
CREATE PROCEDURE #Bmms71_TextHash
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
IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
CREATE TABLE #Base (Name SYSNAME, Hash VARCHAR(42), Crlf INT, Def NVARCHAR(MAX), Now VARCHAR(42) NULL);
GO

-------------------------------------------------------------------------------
-- The step 70 texts (LF, a line-ending space written as ~s~, a line-ending tab as ~t~)
-------------------------------------------------------------------------------
-- spr_AgendaFinalizeByMeetingId (step 65 text), SHA-1 0xD6CB6D292C9CF6ADF9E3EE1D146801E7D0586447
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_AgendaFinalizeByMeetingId', '0xD6CB6D292C9CF6ADF9E3EE1D146801E7D0586447', 0, N'
-- Agenda finalize - only from AgendaStatus ''Open'' (MeetingLocks-Step15). The minutes of
-- the meeting are deleted and re-created, so their action items go first (FK #5).
-- ActingUser-Step65 (step SP3b2): @ActingUserId (new, no default; the session user of Agenda Finalization):
-- refused unless an active Controller (Reason 8 or 38); nothing is written.
CREATE   PROCEDURE [dbo].[spr_AgendaFinalizeByMeetingId]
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
	SET @Detail = '''';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaFinalize;

		SELECT @AgendaStatus = ISNULL(AgendaStatus, ''Open'')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page''s
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, ''controller''));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@AgendaStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@AgendaStatus <> ''Open'')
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
			AgendaId, 3, '' '', ProposedResolution,
			GETDATE(), 1, GETDATE(), 1
			FROM Agenda
			WHERE MeetingId = @MeetingId
			AND
			ControllerApprovedStatus = ''Approved''
			);

			UPDATE Meeting SET
			AgendaStatus = ''Close''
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
');
GO

-- spr_UpdateMinutes (step 65 text), SHA-1 0x21D2F22B8FF4093A38B34FAB1326F7FF4E04A841
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_UpdateMinutes', '0x21D2F22B8FF4093A38B34FAB1326F7FF4E04A841', 0, N'

-- Minutes update - refused once the minutes are confirmed (MeetingLocks-Step16). The new action item is
-- mapped to the agenda creator only if that user still exists (FK #5, step 6). An inactive creator gets
-- no new row and the item goes to the active Controllers instead (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- WorkflowOrder-Step23: a meeting created after step 23 needs the agenda finalized (17) and attendance entered (18).
-- UnicodeText-Step31: @Directions, @ActualResolution and @ShortText are NVARCHAR(MAX) (were TEXT)
-- MinutesDueDate-Step38: @DueDate (optional, last). Code ''All'': any decision other than Followup (DecisionTypeId 1) stores NULL;
-- a Followup stores a passed date without its time, clears the date for an explicit NULL, and refuses a date before
-- the meeting date (Reason 22, ReasonDetail the meeting date dd-Mon-yyyy; nothing is saved); a change of the stored
-- due date writes one Audit_Trail_Master row (Minutes, DueDate). Codes ''Directions'' and ''ActualResolution'' leave it
-- DueDateKeep-Step38: @DueDate not passed (the default 9999-12-31) keeps the stored date of a Followup, so a caller that does not
-- know the parameter (an older build, the older tests) never clears it; an explicit 9999-12-31 counts as not passed
-- ConfirmedDecision-Step58 (step FU3): Code ''All'' reads the minute''s action item under UPDLOCK, HOLDLOCK. A decision other than
-- Followup (also NULL) for a minute whose action item is confirmed is refused (Reason 35, ReasonDetail the AgendaNo; nothing is
-- written). A minute that stays Followup with a confirmed item saves the Minutes row and the Short Text as before but writes
-- nothing to Action_Item or ActionItem_User_Map. A Pending or reopened item is handled as before
-- ActingUser-Step65 (step SP3b2): @UpdatedBy is the acting user (the session user of Update Minutes): refused unless
-- an active Controller (Reason 8 or 38); nothing is written.
CREATE   PROCEDURE [dbo].[spr_UpdateMinutes]
@Code VARCHAR(50),
@MinutesId INT,
@DecisionTypeId INT,
@Directions NVARCHAR(MAX),
@ActualResolution NVARCHAR(MAX),
@ShortText NVARCHAR(MAX),
@CreatedBy INT,
@UpdatedBy INT,
@DueDate DATETIME = ''99991231''   -- MinutesDueDate-Step38; DueDateKeep-Step38: the default means not passed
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
	DECLARE @CfConfirmed INT;   -- ConfirmedDecision-Step58: 1 when the minute''s action item is confirmed
	DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '''';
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

		SELECT @MinutesStatus = ISNULL(MinutesStatus, ''Open'')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @LockMeetingId;

		-- Workflow order (WorkflowOrder-Step23): the meeting''s state; the order applies only to a meeting
		-- created after step 23 was installed (fn_WorkflowState.IsNew)
		SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
		       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
		FROM dbo.fn_WorkflowState(@LockMeetingId);

		-- ConfirmedDecision-Step58: the action item of the minute, locked until the end of the transaction (a Confirm waits)
		IF (@Code = ''All'')
			IF EXISTS (SELECT 1 FROM Action_Item WITH (UPDLOCK, HOLDLOCK)
			           WHERE MinutesId = @MinutesId AND ISNULL(IsConfirmed, 0) = 1)
				SET @CfConfirmed = 1;

		-- MinutesDueDate-Step38: the due date to store (Code ''All'' only); DueDateKeep-Step38: not passed keeps the stored date of a Followup
		SET @DdGiven = CASE WHEN @DueDate IS NULL OR @DueDate <> ''99991231'' THEN 1 ELSE 0 END;
		SET @DdOld = (SELECT DueDate FROM Minutes WHERE MinutesId = @MinutesId);
		SET @DdNew = CASE WHEN @Code <> ''All'' OR ISNULL(@DecisionTypeId, 0) <> 1 THEN NULL
		                  WHEN @DdGiven = 0 THEN @DdOld
		                  WHEN @DueDate IS NULL THEN NULL
		                  ELSE DATEADD(DAY, DATEDIFF(DAY, 0, @DueDate), 0) END;
		SET @DdMeetingDate = (SELECT DATEADD(DAY, DATEDIFF(DAY, 0, MeetingDate), 0) FROM Meeting WHERE MeetingId = @LockMeetingId);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page''s
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UpdatedBy, ''controller''));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus = ''C'')
			SET @Reason = 7;
		-- WorkflowOrder-Step23: a meeting created after step 23 updates its minutes only once the agenda
		-- is finalized and the attendance is entered (chairman and at least one member present)
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0)
			SET @Reason = 17;
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAttendance, 0) = 0)
			SET @Reason = 18;
		-- ConfirmedDecision-Step58: the decision of a minute whose followup is confirmed cannot leave Followup (nothing is written)
		ELSE IF (@Code = ''All'' AND ISNULL(@DecisionTypeId, 0) <> 1 AND @CfConfirmed = 1)
		BEGIN
			SET @Reason = 35;
			SET @Detail = ISNULL((SELECT CAST(a.AgendaNo AS NVARCHAR(2000)) FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId
			                      WHERE mi.MinutesId = @MinutesId), N'''');
		END
		-- MinutesDueDate-Step38: a Followup due date passed before the meeting date (a kept date and a meeting without a date: no check)
		ELSE IF (@Code = ''All'' AND @DdGiven = 1 AND @DdNew IS NOT NULL AND @DdMeetingDate IS NOT NULL AND @DdNew < @DdMeetingDate)
		BEGIN
			SET @Reason = 22;
			SET @Detail = REPLACE(CONVERT(VARCHAR(11), @DdMeetingDate, 106), '' '', ''-'');
		END
		ELSE
		BEGIN
			IF (@Code = ''All'')
			BEGIN
				-- MinutesDueDate-Step38: the due date (NULL for a decision other than Followup); one audit row when it changes
				UPDATE Minutes SET DueDate = @DdNew WHERE MinutesId = @MinutesId;
				IF (@DdOld <> @DdNew OR (@DdOld IS NULL AND @DdNew IS NOT NULL) OR (@DdOld IS NOT NULL AND @DdNew IS NULL))
				BEGIN
					SET @DdAgendaNo = (SELECT a.AgendaNo FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId WHERE mi.MinutesId = @MinutesId);
					INSERT INTO [Audit_Trail_Master]
					   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
					VALUES
						(''UP'', ''Minutes'', ''AgendaNo'', @DdAgendaNo, ''DueDate'',
						 ISNULL(REPLACE(CONVERT(VARCHAR(11), @DdOld, 106), '' '', ''-''), ''''),
						 ISNULL(REPLACE(CONVERT(VARCHAR(11), @DdNew, 106), '' '', ''-''), ''''),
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
							(@MinutesId, @Directions, '''','''',GETDATE(),@UpdatedBy);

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
							WHERE r.RoleCode = ''controller'' AND u.AccountStatus = 1 AND u.IsSystem = 0;
					END
				END
			END

			IF (@Code = ''Directions'')
			BEGIN
				UPDATE Minutes SET
				Directions = @Directions, StatusId = 1, UpdatedOn = GETDATE(), UpdatedBy = @UpdatedBy
				WHERE MinutesId = @MinutesId;
			END

			IF (@Code = ''ActualResolution'')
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
');
GO

-- spr_OpenDashboardActionItem (step 62 text), SHA-1 0x009F51F92FA29883BA4206249FB813F33EA30D04
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_OpenDashboardActionItem', '0x009F51F92FA29883BA4206249FB813F33EA30D04', 0, N'
-- Opening an action item from the Dashboard (DashboardAlerts-Step43, step UN6c1): it marks the acting user''s own
-- read row (ActionItem_User_Map) as read and creates that row when the person has none (the check and the insert are
-- one statement under an update lock that is held, so two calls at once cannot create two rows; the table has no
-- unique index). Nothing of the action item itself is changed, so Management opens read-only. Returns the item''s row
-- (the columns of the list). Reason 8: acting user missing, 0 or inactive.
-- DashboardFollowupFinal-Step48 (step FU2a): allowed for an item in the acting user''s scope by
-- fn_DashboardActionItemScope, confirmed or not: a confirmed item (a stale row of the card, or a panel opened before
-- the confirm) is returned with IsConfirmed 1 and marked read, and the page opens it read-only. A read row created
-- for a confirmed item gets StatusId 0, as a Confirm writes for every row of the item. The row has the seven status
-- columns. Reason 4: a role without the card (Executive, Admin), an item outside the acting user''s scope or
-- unknown; then no row is returned and nothing is written.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE   PROCEDURE [dbo].[spr_OpenDashboardActionItem]
@ActingUserId INT = NULL,
@ActionItemId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @Today DATE;
DECLARE @RoleCode VARCHAR(50);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Today = CAST(GETDATE() AS DATE);

	SELECT @RoleCode = r.RoleCode
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF (ISNULL(@RoleCode, '''') NOT IN (''controller'', ''mgmt'', ''manager'', ''user''))
		SET @Reason = 4;
	ELSE IF NOT EXISTS (SELECT 1 FROM dbo.fn_DashboardActionItemScope(@ActingUserId, @Today) f WHERE f.ActionItemId = @ActionItemId)
		SET @Reason = 4;
	ELSE
	BEGIN
		INSERT INTO ActionItem_User_Map (ActionItemId, UserId, ReadStatus, StatusId)
		SELECT @ActionItemId, @ActingUserId, 1, CASE WHEN ISNULL(ai.IsConfirmed, 0) = 0 THEN 1 ELSE 0 END
		FROM Action_Item ai
		WHERE ai.ActionItemId = @ActionItemId
		AND NOT EXISTS (SELECT 1 FROM ActionItem_User_Map m WITH (UPDLOCK, HOLDLOCK)
		                WHERE m.ActionItemId = @ActionItemId AND m.UserId = @ActingUserId);

		UPDATE ActionItem_User_Map SET
		ReadStatus = 1
		WHERE ActionItemId = @ActionItemId
		AND UserId = @ActingUserId
		AND ISNULL(ReadStatus, 0) <> 1;

		SET @Result = 1;
	END

	SELECT
	f.ActionItemId,
	f.MinutesId,
	f.ActionText,
	f.ActionStatus,
	f.AgendaId,
	f.DecisionTypeId,
	f.DueDate,
	f.AgendaNo,
	f.CommitteeId,
	f.MeetingId,
	f.DecisionTypeCode,
	f.DecisionTypeName,
	f.SubjectNo,
	f.DepartmentCode,
	f.DepartmentName,
	f.ActualResolution,
	f.CommitteeName,
	f.CommitteeCode,
	f.MeetingDate,
	f.MeetingTime,
	f.Venue,
	f.UserId,
	f.ReadStatus,
	f.DepartmentId,
	f.Directions,
	f.IsComplied,
	f.IsConfirmed,
	f.IsOverdue,
	f.IsReopened,
	f.StatusAction,
	f.StatusReason,
	f.StatusOn,
	f.StatusByName,
	f.StatusByLogin,
	f.StatusByActive
	FROM dbo.fn_DashboardActionItemScope(@ActingUserId, @Today) f
	WHERE @Result = 1
	AND f.ActionItemId = @ActionItemId;
END
');
GO

-- spr_SaveDashboardActionText (step 48 text), SHA-1 0x1D374351517913325E08C2B2CF14E7539AB98BC7
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_SaveDashboardActionText', '0x1D374351517913325E08C2B2CF14E7539AB98BC7', 0, N'
-- Saving the action text from the Dashboard''s Action Item Details panel (DashboardAlerts-Step43, step UN6c1). The
-- check is here, on the server, whatever the page sends: only a Controller, a Manager or a User (the roles whose
-- panel has an editable action text). It writes what spr_UpdateActionItem writes for the code ''ActionText'':
-- Action_Item.ActionText, nothing else. Reason 8: acting user missing, 0 or inactive. Reason 4: Management, MD
-- Secretariat, Admin.
-- DashboardFollowupFinal-Step48 (step FU2a): a confirmed followup is final for every role. After the role checks, in
-- one transaction (its own only when the caller has none; inside a caller''s transaction it writes in that one and
-- never ends it), the item is read under an update lock that is held, together with the scope rule
-- (fn_DashboardActionItemScope): an item outside the acting user''s scope or unknown, Reason 4; a confirmed item,
-- Reason 26; then nothing is saved. Otherwise the action text is written. A Confirm or a Reopen on the Followup page
-- waits for the lock, so it cannot change the item in between.
CREATE   PROCEDURE [dbo].[spr_SaveDashboardActionText]
@ActingUserId INT = NULL,
@ActionItemId INT = NULL,
@ActionText NVARCHAR(MAX) = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @Today DATE;
DECLARE @RoleCode VARCHAR(50);
DECLARE @OwnTran INT = 0;
DECLARE @Confirmed INT;
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Today = CAST(GETDATE() AS DATE);

	SELECT @RoleCode = r.RoleCode
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF (ISNULL(@RoleCode, '''') NOT IN (''controller'', ''manager'', ''user''))
		SET @Reason = 4;

	IF (@Reason <> 0)
		RETURN;

	IF (@@TRANCOUNT = 0)
	BEGIN
		BEGIN TRANSACTION;
		SET @OwnTran = 1;
	END

	SELECT @Confirmed = CASE WHEN ISNULL(a.IsConfirmed, 0) = 0 THEN 0 ELSE 1 END
	FROM Action_Item a WITH (UPDLOCK, HOLDLOCK)
	WHERE a.ActionItemId = @ActionItemId
	AND EXISTS (SELECT 1 FROM dbo.fn_DashboardActionItemScope(@ActingUserId, @Today) f WHERE f.ActionItemId = @ActionItemId);

	IF (@Confirmed IS NULL)
		SET @Reason = 4;
	ELSE IF (@Confirmed = 1)
		SET @Reason = 26;
	ELSE
	BEGIN
		UPDATE Action_Item SET
		ActionText = @ActionText
		WHERE ActionItemId = @ActionItemId;

		SET @Result = 1;
	END

	IF (@OwnTran = 1)
		COMMIT TRANSACTION;
END
');
GO

-- spr_UpdateAgendaByAgendaId (step 53 text), SHA-1 0xFECC112042799CBA913516923F4758AB2E1EE327
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_UpdateAgendaByAgendaId', '0xFECC112042799CBA913516923F4758AB2E1EE327', 0, N'

-- Agenda - manager / controller approve or reject; refused once the agenda is finalized,
-- for every role: no Minutes row would be created for it (MeetingLocks-Step16). New alert rows go to
-- active users only; an inactive creator''s saved row is left as it is (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account; the system account cannot
-- approve or reject (Reason 12) (SystemAccount3-Step18)
-- Who may act at which stage (AgendaRouting-Step20): a Manager approves or rejects at AC an item routed
-- to them (or of whom they are the creator''s manager); a Controller approves at AMA and rejects at AC or
-- AMA; anything else is refused (Reason 14, ReasonDetail the status name). An inactive or unknown acting
-- user is refused (Reason 8). A Controller may approve an item they created.
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX))
-- CommentAuthor-Step35: Approve and Reject record who decided and when, also with an empty comment: MgrApprovedBy and
-- MgrApprovedDate (Manager), ControllerApprovedBy and ControllerApprovedDate (Controller) are @UpdatedBy and GETDATE()
-- AgendaWaitingFor-Step44 (step UN6c2a): who may act on the item is read from fn_AgendaWaitingFor, the one rule for
-- this check, the Dashboard''s My approvals panel, its Waiting for me column and the Approve and Reject buttons. The
-- rules are those of step 20, unchanged; the order of the refusals and everything that is written are unchanged.
-- The meeting date is NOT checked here (the page checks it, step M6a), as before.
-- ManagerRelease-Step52 (step MR1): a Manager''s approve or reject is refused once the meeting date has passed, as
-- fn_AgendaWaitingFor says (DateOpen 0, the database server''s date): Reason 28, after Reason 14, nothing saved and
-- no alert row written (the page sends no mail on a refusal). The Controller is not checked for the date: the
-- Controller''s reject at AC or AMA (Agenda Finalization rejects every item not yet approved) stays possible.
-- DepartmentApprovers-Step53 (step UD1b): every active Manager of the item''s department may decide it
-- (fn_AgendaWaitingFor); the checks and their order are unchanged (12, 8, 4, 5, 14, 28), under the lock on the item
-- taken first, so the first decision wins and a second Manager then gets Reason 14. When a Manager approves or
-- rejects, the rows of the other Managers on the item''s alert are marked handled in the same transaction
-- (HandledReason ''H'', HandledBy the deciding Manager, HandledOn now, read). A marked row (''H'', ''N'' or ''M'') is never made
-- unread again, by this decision or by a later one. No new row goes to a user of the Admin role.
CREATE   PROCEDURE [dbo].[spr_UpdateAgendaByAgendaId]
@AgendaId INT,
@ShortText NVARCHAR(MAX),
@ProposedResolution NVARCHAR(MAX),
@MgrComments NVARCHAR(MAX),
@ControllerComments NVARCHAR(MAX),
@ControllerApprovedStatus varchar(50),
@MgrApprovedStatus varchar(50),
@UpdatedBy INT
AS
	DECLARE @AlertId INT
	DECLARE @User_Id INT
	DECLARE @MgrCommentsOld NVARCHAR(MAX)
	DECLARE @ControllerCommentsOld NVARCHAR(MAX)
	DECLARE @AgendaNo VARCHAR(50)
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @AgendaStatus VARCHAR(50);
	DECLARE @ActingRole VARCHAR(50);
	DECLARE @StatusCode VARCHAR(50);
	DECLARE @StatusName VARCHAR(100);
	DECLARE @CreatorManagerId INT;
	DECLARE @MgrAction INT;
	DECLARE @CtlAction INT;
	DECLARE @Allowed INT;
	DECLARE @Today DATE;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '''';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaApprove;

		SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);

		SELECT @AgendaStatus = ISNULL(AgendaStatus, ''Open'')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @LockMeetingId;

		-- The protected system account takes no part in the workflow (SystemAccount3-Step18)
		IF EXISTS (SELECT 1 FROM Users WHERE UserId = @UpdatedBy AND IsSystem = 1)
			SET @Reason = 12;
		-- Acting user missing or inactive (AgendaRouting-Step20)
		ELSE IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @UpdatedBy AND AccountStatus = 1)
			SET @Reason = 8;
		ELSE IF (@AgendaStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@AgendaStatus <> ''Open'')
		BEGIN
			SET @Reason = 5;
			SET @Detail = ''Finalized'';
		END
		ELSE
		BEGIN
			-- Who may act at which stage (AgendaRouting-Step20)
			SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId WHERE u.UserId = @UpdatedBy);

			SELECT @StatusCode = a.AgendaStatusCode, @CreatorManagerId = c.ManagerId,
			       @StatusName = ISNULL(st.AgendaStatusName, ISNULL(a.AgendaStatusCode, ''''))
			FROM Agenda a
			LEFT JOIN Users c ON c.UserId = a.CreatedBy
			LEFT JOIN Agenda_Status st ON st.AgendaStatusCode = a.AgendaStatusCode
			WHERE a.AgendaId = @AgendaId;

			SET @MgrAction = CASE WHEN ISNULL(@MgrApprovedStatus, '''') IN (''Approved'', ''Rejected'') THEN 1 ELSE 0 END;
			SET @CtlAction = CASE WHEN ISNULL(@ControllerApprovedStatus, '''') IN (''Approved'', ''Rejected'') THEN 1 ELSE 0 END;

			-- Allowed only when the rule says so (AgendaWaitingFor-Step44: the rule is fn_AgendaWaitingFor; a Manager''s
			-- row there may approve and reject; a Controller''s row may approve at AMA and reject at AC or AMA)
			SET @Today = CAST(GETDATE() AS DATE);
			SET @Allowed = CASE
				WHEN @MgrAction = 1 AND @CtlAction = 0 AND ISNULL(@ActingRole, '''') = ''manager''
				     AND EXISTS (SELECT 1 FROM dbo.fn_AgendaWaitingFor(@UpdatedBy, @Today) w
				                 WHERE w.AgendaId = @AgendaId AND w.CanApprove = 1)
				THEN 1
				WHEN @CtlAction = 1 AND @MgrAction = 0 AND ISNULL(@ActingRole, '''') = ''controller''
				     AND EXISTS (SELECT 1 FROM dbo.fn_AgendaWaitingFor(@UpdatedBy, @Today) w
				                 WHERE w.AgendaId = @AgendaId
				                 AND ((@ControllerApprovedStatus = ''Approved'' AND w.CanApprove = 1)
				                      OR (@ControllerApprovedStatus = ''Rejected'' AND w.CanReject = 1)))
				THEN 1
				ELSE 0 END;

			IF (@Allowed = 0)
			BEGIN
				SET @Reason = 14;
				SET @Detail = ISNULL(@StatusName, '''');
			END
			-- ManagerRelease-Step52: a Manager''s decision after the meeting date
			ELSE IF (@MgrAction = 1
			         AND NOT EXISTS (SELECT 1 FROM dbo.fn_AgendaWaitingFor(@UpdatedBy, @Today) w
			                         WHERE w.AgendaId = @AgendaId AND w.CanApprove = 1 AND w.DateOpen = 1))
				SET @Reason = 28;
		END

		IF (@Reason = 0)
		BEGIN
			SET @AgendaNo = (SELECT AgendaNo FROM Agenda WHERE AgendaId = @AgendaId);

			IF @MgrApprovedStatus = ''Rejected''
			BEGIN
				UPDATE Agenda SET MgrComments = @MgrComments, MgrApprovedStatus = @MgrApprovedStatus,
					MgrApprovedBy = @UpdatedBy, MgrApprovedDate = GETDATE(),   -- CommentAuthor-Step35
					UpdatedBy = @UpdatedBy, UpdatedOn = GETDATE()
					WHERE AgendaId = @AgendaId;

				SET @AlertId = (SELECT AlertId FROM Alert_Master WHERE SourceType = ''Agenda'' AND SourceTypeId = @AgendaId);
				SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)

				UPDATE Alert_Master SET AlertTypeCode = ''AMR'' WHERE AlertId = @AlertId;
				UPDATE Agenda SET AgendaStatusCode = ''AMR'' WHERE AgendaId = @AgendaId;
				-- DepartmentApprovers-Step53: the other Managers'' rows are handled by this decision
				UPDATE m SET HandledReason = ''H'', HandledBy = @UpdatedBy, HandledOn = GETDATE(), ReadStatus = 1
				FROM Alert_User_Map m
				INNER JOIN Users hu ON hu.UserId = m.UserId
				INNER JOIN Roles hr ON hr.RoleId = hu.RoleId
				WHERE m.AlertId = @AlertId AND m.UserId <> @UpdatedBy AND m.UserId <> ISNULL(@User_Id, 0)
				  AND m.HandledReason IS NULL AND hr.RoleCode = ''manager'';

				UPDATE Alert_User_Map SET ReadStatus = 0 WHERE AlertId = @AlertId AND HandledReason IS NULL;

				INSERT INTO Alert_User_Map
					(AlertId, [UserId], ReadStatus, StatusId)
					(SELECT @AlertId, [UserId],0,1 FROM Users WHERE UserId = @User_Id AND AccountStatus = 1 AND IsSystem = 0
					 AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin''));   -- DepartmentApprovers-Step53

				UPDATE Alert_User_Map SET ReadStatus = 1 WHERE AlertId = @AlertId AND UserId = @UpdatedBy;

				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				SELECT ''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''MgrComments'', '''', @MgrComments, @UpdatedBy, GETDATE()
				UNION ALL
				SELECT ''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''MgrApprovedStatus'', '''', @MgrApprovedStatus, @UpdatedBy, GETDATE();
			END

			IF @MgrApprovedStatus = ''Approved''
			BEGIN
				UPDATE Agenda SET MgrComments = @MgrComments, MgrApprovedStatus = @MgrApprovedStatus,
					MgrApprovedBy = @UpdatedBy, MgrApprovedDate = GETDATE(),   -- CommentAuthor-Step35
					UpdatedBy = @UpdatedBy, UpdatedOn = GETDATE()
					WHERE AgendaId = @AgendaId;

				SET @AlertId = (SELECT AlertId FROM Alert_Master WHERE SourceType = ''Agenda'' AND SourceTypeId = @AgendaId);
				SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)

				UPDATE Alert_Master SET AlertTypeCode = ''AMA'' WHERE AlertId = @AlertId;
				UPDATE Agenda SET AgendaStatusCode = ''AMA'' WHERE AgendaId = @AgendaId;
				-- DepartmentApprovers-Step53: the other Managers'' rows are handled by this decision
				UPDATE m SET HandledReason = ''H'', HandledBy = @UpdatedBy, HandledOn = GETDATE(), ReadStatus = 1
				FROM Alert_User_Map m
				INNER JOIN Users hu ON hu.UserId = m.UserId
				INNER JOIN Roles hr ON hr.RoleId = hu.RoleId
				WHERE m.AlertId = @AlertId AND m.UserId <> @UpdatedBy AND m.UserId <> ISNULL(@User_Id, 0)
				  AND m.HandledReason IS NULL AND hr.RoleCode = ''manager'';

				UPDATE Alert_User_Map SET ReadStatus = 0 WHERE AlertId = @AlertId AND HandledReason IS NULL;

				INSERT INTO Alert_User_Map
					(AlertId, [UserId], ReadStatus, StatusId)
					(SELECT @AlertId, [UserId],0,1 FROM Users WHERE (RoleId = 2 OR UserId = @User_Id) AND AccountStatus = 1 AND IsSystem = 0
					 AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin''));   -- DepartmentApprovers-Step53

				UPDATE Alert_User_Map SET ReadStatus = 1 WHERE AlertId = @AlertId AND UserId = @UpdatedBy;

				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				SELECT ''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''MgrComments'', '''', @MgrComments, @UpdatedBy, GETDATE()
				UNION ALL
				SELECT ''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''MgrApprovedStatus'', '''', @MgrApprovedStatus, @UpdatedBy, GETDATE();
			END

			IF @ControllerApprovedStatus = ''Approved'' OR @ControllerApprovedStatus = ''Rejected''
			BEGIN
				UPDATE Agenda SET
					ShortText = @ShortText, ProposedResolution = @ProposedResolution,
					ControllerComments = @ControllerComments, ControllerApprovedStatus = @ControllerApprovedStatus,
					ControllerApprovedBy = @UpdatedBy, ControllerApprovedDate = GETDATE(),   -- CommentAuthor-Step35
					UpdatedBy = @UpdatedBy, UpdatedOn = GETDATE()
					WHERE AgendaId = @AgendaId;

				SET @AlertId = (SELECT AlertId FROM Alert_Master WHERE SourceType = ''Agenda'' AND SourceTypeId = @AgendaId);
				SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)

				IF @ControllerApprovedStatus = ''Approved''
				BEGIN
					UPDATE Alert_Master SET AlertTypeCode = ''ACA'' WHERE AlertId = @AlertId;
					UPDATE Agenda SET AgendaStatusCode = ''ACA'' WHERE AgendaId = @AgendaId;
				END
				IF @ControllerApprovedStatus = ''Rejected''
				BEGIN
					UPDATE Alert_Master SET AlertTypeCode = ''ACR'' WHERE AlertId = @AlertId;
					UPDATE Agenda SET AgendaStatusCode = ''ACR'' WHERE AgendaId = @AgendaId;
				END

				-- The creator''s row is renewed only while the creator is active (UserStatus2b-Step17)
				-- DepartmentApprovers-Step53: and not of the Admin role
				IF EXISTS (SELECT 1 FROM Users WHERE UserId = @User_Id AND AccountStatus = 1 AND IsSystem = 0
				           AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin''))
				BEGIN
					DELETE FROM Alert_User_Map WHERE UserId = @User_Id AND AlertId = @AlertId;

					INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId)
						VALUES (@AlertId, @User_Id, 0, 1);
				END

				UPDATE Alert_User_Map SET ReadStatus = 0 WHERE AlertId = @AlertId AND HandledReason IS NULL;   -- DepartmentApprovers-Step53
				UPDATE Alert_User_Map SET ReadStatus = 1 WHERE AlertId = @AlertId AND UserId = @UpdatedBy;

				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				SELECT ''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''ControllerApprovedStatus'', '''', @ControllerApprovedStatus, @UpdatedBy, GETDATE()
				UNION ALL
				SELECT ''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''ControllerComments'', '''', @ControllerComments, @UpdatedBy, GETDATE();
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
			ROLLBACK TRANSACTION AgendaApprove;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
');
GO

-- spr_GetAlertMailId (step 69 text), SHA-1 0xBAC0646F44F00CD3E3B5C91C09B619009E9B9709
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetAlertMailId', '0xBAC0646F44F00CD3E3B5C91C09B619009E9B9709', 0, N'
-- Agenda alert mail addresses (Bcc of the approve / reject mails): active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- DashboardAlerts-Step43 (step UN6c1): the Admin role is left out in every branch (AMR, AMA, ACA / ACR); the
-- Controller is the superior for functional items
-- DepartmentApprovers-Step53 (step UD1b): AMA and AMR also go to every other active Manager of the item''s department
-- (fn_DepartmentManagers; @UserId, the Manager who decided, is left out); ACA and ACR leave out the rows marked as
-- handled (''H'', ''N'' or ''M''), so a Manager whose row another Manager handled is not mailed the Controller''s decision.
-- ProcedureSweep-Step69 (step PS1): @UserId is the acting user (the session user the Dashboard and Agenda
-- Finalisation pass): no rows unless an active user of one of the roles of those two pages, every role since the
-- Dashboard is open to every role (fn_ActingUserRefusal). The recipient rules are unchanged.
CREATE   PROCEDURE [dbo].[spr_GetAlertMailId]
@Code varchar(50),
@UserId INT,
@AgendaId INT
AS
	DECLARE @AllowedRoles VARCHAR(100) = ''admin,controller,manager,user,mgmt,executive'';   -- the roles of the Dashboard and Agenda Finalisation, one line (ProcedureSweep-Step69)
	DECLARE @AlertId INT
	DECLARE @User_Id INT
BEGIN
-- ProcedureSweep-Step69: no rows for a refused acting user (the one EmailId column, as every branch returns)
IF NOT EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@UserId, @AllowedRoles) ar WHERE ar.Reason = 0)
BEGIN
	SELECT EmailId FROM Users WHERE 1 = 0;
	RETURN;
END
IF @Code = ''AMR''
BEGIN
    SELECT EmailId FROM Users WHERE (UserId IN (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
		OR (UserId <> ISNULL(@UserId, 0)
		    AND UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm
		                   WHERE ag.AgendaId = @AgendaId)))   -- DepartmentApprovers-Step53
		AND AccountStatus = 1 AND IsSystem = 0
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin'');   -- DashboardAlerts-Step43
END
IF @Code = ''AMA''
BEGIN
	SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
	SELECT EmailId FROM Users WHERE (RoleId = 2 OR UserId = @User_Id
		OR (UserId <> ISNULL(@UserId, 0)
		    AND UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm
		                   WHERE ag.AgendaId = @AgendaId)))   -- DepartmentApprovers-Step53
		AND AccountStatus = 1 AND IsSystem = 0
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin'');   -- DashboardAlerts-Step43
END
IF @Code = ''ACA'' OR @Code = ''ACR''
BEGIN
	SET @AlertId = (SELECT AlertId FROM Alert_Master WHERE SourceType = ''Agenda'' AND SourceTypeId = @AgendaId);
	SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
	SELECT EmailId FROM Users WHERE UserId IN
		(SELECT UserId FROM Alert_User_Map WHERE AlertId = @AlertId AND HandledReason IS NULL) AND AccountStatus = 1 AND IsSystem = 0   -- DepartmentApprovers-Step53
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin'');   -- DashboardAlerts-Step43
END
END
');
GO

-- spr_AddEditAgendaByManager (step 65 text), SHA-1 0x12D08B5C3D7D808707B323BD6F44B554EBEBCDED
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_AddEditAgendaByManager', '0x12D08B5C3D7D808707B323BD6F44B554EBEBCDED', 0, N'

-- Agenda - add / edit by a manager, refused once the agenda is finalized (MeetingLocks-Step16).
-- The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX); @FilePath
-- VARCHAR(255)); a change of the Proposed Resolution is audited as ''ProposedResolution'' (was ''ShortText'')
-- CommentAuthor-Step35: MgrApprovedBy and MgrApprovedDate are the acting user and GETDATE() when the Manager saves a new
-- item (it is saved as approved by the Manager) and, on an edit, only when the text of MgrComments changes
-- AlertRefresh-Step36: an Update that changes a saved field marks the item''s alert unread again (ReadStatus 0)
-- and shown again (StatusId 1) for every recipient except the acting user; no alert row is added, and
-- Alert_Master (CreatedOn, AlertTypeCode) is not changed. Text is compared exactly (case and trailing spaces
-- count; NULL and empty text are the same); for a number a change from NULL or to NULL counts
-- UpdateMail-Step37: @ChangedFields (OUTPUT, optional) returns the fields an Update changed, by the comparison of
-- AlertRefresh-Step36, as a comma list of codes in a fixed order; empty for a new item, a refusal or an Update
-- that changes nothing. Agenda Entry sends the update mail from it; nothing else changes
-- DepartmentApprovers-Step53 (step UD1b): the new item''s alert goes to the active Controllers and to the active users
-- whose home department is the item''s department, never to the Admin role; the refresh of an Update leaves rows
-- marked as handled and rows of inactive users as they are. The route is unchanged (AMA, approved by himself).
-- ManagerScope-Step54 (step UD1c): a new item is saved only in an active department of which the acting user is an
-- active Manager (fn_ManagerDepartments), an Update only of an item he entered or of one of his departments; otherwise
-- Reason 30 and nothing is saved. An Update still never writes the department, the status or the creator. The new
-- item''s alert also goes to the other active Managers of the item''s department (fn_DepartmentManagers), whatever
-- their home department.
-- ManagerNewItem-Step59 (step UD1d): the new item''s alert leaves out its creator (he entered it), and each other active
-- Manager of the item''s department (fn_DepartmentManagers) gets his row with RowAlertTypeCode ''AMN'' (new item entered by
-- another Manager), which the Dashboard shows him while the alert is AMA (fn_DashboardAlerts); the item still waits for
-- the Controller. The active Controllers and the users whose home department is the item''s department get their rows
-- as before; inactive users and the system account get none.
-- ActingUser-Step65 (step SP3b2): refused first unless the acting user is an active Manager (Reason 8 or 38). Then,
-- after the agenda lock rule and Reason 30: the meeting date before today (business date, dbo.fn_BusinessToday; a
-- meeting with no date stays open) refuses a new item and an Update (Reason 20); an Update not once the Controller
-- approved or rejected the item (Reason 39, ReasonDetail ''Controller:Approved'' and so on; ''Manager:Rejected'' when the
-- Manager had rejected it): fn_AgendaItemRefusal, the rules of the page. Nothing is written on a refusal.
CREATE   PROCEDURE [dbo].[spr_AddEditAgendaByManager]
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
	SET @Detail = '''';
	SET @ChangedFields = '''';   -- UpdateMail-Step37

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaSaveManager;

		IF (@Code = ''Update'')
			SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first: active and of the page''s role (Reason 8 or 38)
		SELECT @Reason = Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, ''manager'');

		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 0);

		-- ManagerScope-Step54: the department of a new item, the item of an Update (Reason 30, nothing saved)
		IF (@Reason = 0 AND @Code = ''Save''
		    AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md
		                    JOIN Department dd ON dd.DepartmentId = md.DepartmentId
		                    WHERE md.DepartmentId = @DepartmentId AND dd.StatusId = 1))
		BEGIN
			SET @Reason = 30;
			SET @Detail = N'''';
		END
		IF (@Reason = 0 AND @Code = ''Update''
		    AND EXISTS (SELECT 1 FROM Agenda ag WHERE ag.AgendaId = @AgendaId)
		    AND NOT EXISTS (SELECT 1 FROM Agenda ag
		                    WHERE ag.AgendaId = @AgendaId
		                      AND (ag.CreatedBy = @ActingUserId
		                           OR ag.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))))
		BEGIN
			SET @Reason = 30;
			SET @Detail = N'''';
		END

		-- ActingUser-Step65 (step SP3b2): the rules of Agenda Entry (fn_AgendaItemRefusal): the meeting date (business date;
		-- a meeting with no date stays open), and on an Update the owner and the approval status of the role
		IF (@Reason = 0)
			SELECT @Reason = Reason, @Detail = ReasonDetail
			FROM dbo.fn_AgendaItemRefusal(@LockMeetingId, CASE WHEN @Code = ''Update'' THEN @AgendaId ELSE NULL END, @ActingUserId, ''manager'');

		IF (@Reason = 0 AND @Code = ''Save'')
		BEGIN
			SET @Prefix1 = (SELECT CommitteeCode FROM Committee WHERE CommitteeId = @CommitteeId)
			SET @Prefix2 = (SELECT MeetingNo FROM Meeting WHERE MeetingId = @MeetingId)
			SET @Prefix = @Prefix1 + ''-'' + @Prefix2 + ''-'';

			SET @NextAgendaNo = (SELECT MAX(AgendaNo) FROM Agenda
						WHERE MeetingId = @MeetingId);

			SET @AgendaNo = SUBSTRING(ISNULL(@NextAgendaNo,0),11,13);
			SET @AgendaNo = @AgendaNo + 1;

			IF (@AgendaNo <= 0)
			BEGIN
				SET @NextAgendaNo = @Prefix + ''001'';
			END
			IF (@AgendaNo >= 1 AND @AgendaNo <= 9)
			BEGIN
				SET @NextAgendaNo = @Prefix + ''00'' + CONVERT(VARCHAR(50),@AgendaNo);
			END
			IF (@AgendaNo >= 10 AND @AgendaNo <= 99)
			BEGIN
				SET @NextAgendaNo = @Prefix + ''0'' + CONVERT(VARCHAR(50),@AgendaNo);
			END

			SET @AgendaNo = @NextAgendaNo;

			INSERT INTO Agenda
			(AgendaNo, CommitteeId, MeetingId, DepartmentId,
			SubjectTypeId, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath,
			AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrComments, MgrApprovedStatus)
			VALUES
			(@AgendaNo, @CommitteeId, @MeetingId, @DepartmentId,
			@SubjectTypeId, @ShortText, @AgendaType, @AgendaText, @AgendaTextPath, @ProposedResolution, @FilePath,
			''AMA'', @CurrentStatus, @CreatedOn, @CreatedBy, @MgrComments, ''Approved'');

			SET @agenda_id = @@identity

			-- CommentAuthor-Step35: the new item is saved as approved by the Manager: who and when
			UPDATE Agenda SET MgrApprovedBy = @ActingUserId, MgrApprovedDate = GETDATE() WHERE AgendaId = @agenda_id;

			SET @SourceType = ''Agenda''
			SET @DisplayText = ''Agenda ('' + @AgendaNo + '')''

			INSERT INTO Alert_Master
			(SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, @agenda_id, @DepartmentId, @DisplayText, ''AMA'', 3, @CommitteeId, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			-- ManagerNewItem-Step59: no row for the creator; the other Managers of the department get the AMN row
			INSERT INTO Alert_User_Map
			(AlertId, [UserId], ReadStatus, StatusId, RowAlertTypeCode)
			(SELECT @alert_id, [UserId],0,1,
				CASE WHEN UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm) THEN ''AMN'' ELSE NULL END
				FROM Users WHERE (RoleId = 2 OR
				UserId IN (SELECT Users.UserId FROM Users WHERE Users.DepartmentId = @DepartmentId)
				OR UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm))   -- ManagerScope-Step54
				AND AccountStatus = 1 AND IsSystem = 0
				AND UserId <> ISNULL(@CreatedBy, 0)   -- ManagerNewItem-Step59
				AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin''));   -- DepartmentApprovers-Step53

			SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

			INSERT INTO [Audit_Trail_Master]
	           ([Audit_Type], [Audit_Table], [Key_Field], [Key_Value], [Field_Name],
				[Old_Value], [New_Value], [Update_By], [Update_On])
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''SubjectTypeName'', '''', @SubjectTypeName, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''ShortText'', '''', @ShortText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''AgendaType'', '''', @AgendaType, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''AgendaText'', '''', @AgendaText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''AgendaTextPath'', '''', @AgendaTextPath, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''ProposedResolution'', '''', @ProposedResolution, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT ''IN'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''FilePath'', '''', @FilePath, @UpdatedBy, GETDATE();

			SET @Result = 1;
		END

		IF (@Reason = 0 AND @Code = ''Update'')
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

			-- CommentAuthor-Step35: who and when of the Manager''s comment, only when its text changed (an exact comparison:
			-- case and trailing spaces count; NULL and empty text are the same)
			IF (ISNULL(@MgrCommentsOld, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'''') COLLATE Latin1_General_BIN2
			    OR DATALENGTH(ISNULL(@MgrCommentsOld, N'''')) <> DATALENGTH(ISNULL(@MgrComments, N'''')))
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
					(''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''SubjectTypeName'', @SubjectTypeNameOld, @SubjectTypeName, @UpdatedBy, GETDATE());
			END
			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					(''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''ShortText'', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTypeOld != @AgendaType)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					(''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''AgendaType'', @AgendaTypeOld, @AgendaType, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextOld != @AgendaText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					(''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''AgendaText'', @AgendaTextOld, @AgendaText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextPathOld != @AgendaTextPath)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					(''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''AgendaTextPath'', @AgendaTextPathOld, @AgendaTextPath, @UpdatedBy, GETDATE());
			END
			IF (@ProposedResolutionOld != @ProposedResolution)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					(''UP'', ''Agenda'', ''AgendaNo'', @AgendaNo, ''ProposedResolution'', @ProposedResolutionOld, @ProposedResolution, @UpdatedBy, GETDATE());
			END

			-- AlertRefresh-Step36: a change marks the item''s alert unread again, and shown again if it was removed, for
			-- every recipient except the acting user; an Update that changes nothing leaves the alert as it is
			SET @RfChanged = CASE
				WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL) THEN 1
				WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL) THEN 1
				WHEN ISNULL(@RfShortText, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'''')) <> DATALENGTH(ISNULL(@ShortText, N'''')) THEN 1
				WHEN ISNULL(@RfAgendaType, '''') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '''')) <> DATALENGTH(ISNULL(@AgendaType, '''')) THEN 1
				WHEN ISNULL(@RfAgendaText, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'''')) <> DATALENGTH(ISNULL(@AgendaText, N'''')) THEN 1
				WHEN ISNULL(@RfAgendaTextPath, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'''')) <> DATALENGTH(ISNULL(@AgendaTextPath, N'''')) THEN 1
				WHEN ISNULL(@RfProposedResolution, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'''')) <> DATALENGTH(ISNULL(@ProposedResolution, N'''')) THEN 1
				WHEN ISNULL(@RfFilePath, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'''')) <> DATALENGTH(ISNULL(@FilePath, N'''')) THEN 1
				WHEN ISNULL(@RfMgrComments, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'''')) <> DATALENGTH(ISNULL(@MgrComments, N'''')) THEN 1
				WHEN ISNULL(@RfControllerComments, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'''')) <> DATALENGTH(ISNULL(@ControllerComments, N'''')) THEN 1
				ELSE 0 END;

			-- DepartmentApprovers-Step53: rows marked as handled (''H'', ''N'' or ''M'') and rows of inactive users are left as they are
			IF (@RfChanged = 1)
				UPDATE m SET ReadStatus = 0, StatusId = 1
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				JOIN Users ru ON ru.UserId = m.UserId
				WHERE am.SourceType = ''Agenda'' AND am.SourceTypeId = @AgendaId
				  AND m.UserId <> @ActingUserId
				  AND m.HandledReason IS NULL
				  AND ru.AccountStatus = 1;

			-- UpdateMail-Step37: the changed fields for the update mail (the comparisons above, one per field: the list is
			-- empty exactly when @RfChanged is 0)
			SET @ChangedFields =
				CASE WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL)
				       THEN '',SubjectType'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfShortText, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'''')) <> DATALENGTH(ISNULL(@ShortText, N''''))
				       THEN '',ShortText'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfAgendaType, '''') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '''')) <> DATALENGTH(ISNULL(@AgendaType, ''''))
				       THEN '',AgendaType'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfAgendaText, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'''')) <> DATALENGTH(ISNULL(@AgendaText, N''''))
				       THEN '',AgendaText'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfAgendaTextPath, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'''')) <> DATALENGTH(ISNULL(@AgendaTextPath, N''''))
				       THEN CASE WHEN DATALENGTH(ISNULL(@RfAgendaTextPath, N'''')) = 0 THEN '',AgendaTextFile:Attached''
				                 WHEN DATALENGTH(ISNULL(@AgendaTextPath, N'''')) = 0 THEN '',AgendaTextFile:Removed''
				                 ELSE '',AgendaTextFile:Replaced'' END
				       ELSE '''' END
				+ CASE WHEN ISNULL(@RfProposedResolution, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'''')) <> DATALENGTH(ISNULL(@ProposedResolution, N''''))
				       THEN '',ProposedResolution'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfFilePath, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'''')) <> DATALENGTH(ISNULL(@FilePath, N''''))
				       THEN '',Attachments'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfMgrComments, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'''')) <> DATALENGTH(ISNULL(@MgrComments, N''''))
				       THEN '',MgrComments'' ELSE '''' END
				+ CASE WHEN ISNULL(@RfControllerComments, N'''') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'''') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'''')) <> DATALENGTH(ISNULL(@ControllerComments, N''''))
				       THEN '',ControllerComments'' ELSE '''' END
				+ CASE WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL)
				       THEN '',SubjectNo'' ELSE '''' END
				+ '''';
			IF (LEN(@ChangedFields) > 0)
				SET @ChangedFields = STUFF(@ChangedFields, 1, 1, '''');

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
');
GO

-- spr_UpdateAttendance (step 67 text), SHA-1 0xAE1C0D6BF94F912E362295B72F2A525380000BF7
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_UpdateAttendance', '0xAE1C0D6BF94F912E362295B72F2A525380000BF7', 0, N'
-- Attendance - save one member (MeetingLocks-Step16): a NEW committee-member row only for a member on the
-- committee on the meeting date. Kept from step 15 (MeetingLocks-Step15) and step 12 (Attendance-FutureMeeting).
-- WorkflowOrder-Step23: a meeting created after step 23 takes attendance only once its agenda is finalized
-- (Result 0; the chairman is saved first and refused with Reason 17).
-- ActingUser-Step65 (step SP3b2): @UpdatedBy is the acting user (the session user of Attendance): refused first unless
-- an active Admin or Controller (Result 0 with Reason 8 or 38; nothing is written). The result row now also has
-- Reason and ReasonDetail (Reason 0 for every other refusal, as before). The meeting-date rule keeps the database
-- server date, as the Attendance page''s own check (spr_CheckMeetingHeldByMeetingId); both move together later.
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE   PROCEDURE [dbo].[spr_UpdateAttendance]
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
DECLARE @AllowedRoles VARCHAR(100) = ''controller'';   -- RA2: the roles of Attendance, one line (ControllerMasters-Step67)
DECLARE @Reason INT;   -- ActingUser-Step65
DECLARE @Detail NVARCHAR(2000);   -- ActingUser-Step65
BEGIN
SET NOCOUNT ON;

SET @Result = 0;
SET @Reason = 0;
SET @Detail = '''';

IF (@@TRANCOUNT = 0)
	SET @OwnTransaction = 1;
ELSE
	SET @OwnTransaction = 0;

BEGIN TRY
	IF (@OwnTransaction = 1)
		BEGIN TRANSACTION;
	ELSE
		SAVE TRANSACTION AttendanceSave;

	SELECT @MeetingDate = MeetingDate, @MinutesStatus = ISNULL(MinutesStatus, ''Open'')
	FROM Meeting WITH (UPDLOCK, HOLDLOCK)
	WHERE MeetingId = @MeetingId;

	-- Workflow order (WorkflowOrder-Step23): the meeting''s state; the order applies only to a meeting
	-- created after step 23 was installed (fn_WorkflowState.IsNew)
	SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
	       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
	FROM dbo.fn_WorkflowState(@MeetingId);

	-- Attendance-FutureMeeting: only a meeting dated today or earlier (database server date).
	-- MeetingLocks-Step15: not once the minutes are finalized.
	-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page''s
	-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
	SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UpdatedBy, @AllowedRoles));

	IF (@Reason = 0
	    AND @MinutesStatus IS NOT NULL
	    AND @MeetingDate IS NOT NULL
	    AND CAST(@MeetingDate AS date) <= CAST(GETDATE() AS date)
	    AND @MinutesStatus NOT IN (''F'', ''C'')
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
		    OR @MemberOf <> ''C''
		    OR EXISTS (SELECT 1 FROM Committee_Member cm
		               WHERE cm.CommitteeId = @CommitteeId AND cm.MemberId = @MemberId
		               AND dbo.fn_CommitteeMemberDateCheck(cm.AppointmentDate, cm.CessationDate, @MeetingDate, ''B'') = 1))
		BEGIN
			SET @SittingFees = 0;

			IF (@Attendance = ''P'')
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
');
GO

-- spr_UpdateMeetingChairman (step 67 text), SHA-1 0x63EAB0D58D7F6937467C3AAE0E491C1E83374639
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_UpdateMeetingChairman', '0x63EAB0D58D7F6937467C3AAE0E491C1E83374639', 0, N'
-- Meeting chairman (MeetingLocks-Step16): a changed chairman must be on the committee on the meeting date.
-- Kept from step 15 (MeetingLocks-Step15): refused once the minutes are finalized.
-- WorkflowOrder-Step23: a meeting created after step 23 takes a chairman only once its agenda is finalized (Reason 17).
-- ActingUser-Step65 (step SP3b2): @ActingUserId (new, no default; the session user of Attendance): refused first
-- unless an active Admin or Controller (Reason 8 or 38); nothing is written.
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE   PROCEDURE [dbo].[spr_UpdateMeetingChairman]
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
DECLARE @AllowedRoles VARCHAR(100) = ''controller'';   -- RA2: the roles of Attendance, one line (ControllerMasters-Step67)
DECLARE @ActRefusal INT;   -- ActingUser-Step65
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '''';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingChairman;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, ''Open''), @MeetingDate = MeetingDate, @CurrentChairmanId = ChairmanNameId
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId AND CommitteeId = @CommitteeId;

		-- Workflow order (WorkflowOrder-Step23): the meeting''s state; the order applies only to a meeting
		-- created after step 23 was installed (fn_WorkflowState.IsNew)
		SELECT @WfNew = IsNew, @WfAgenda = AgendaFinalized, @WfAttendance = AttendanceRecorded,
		       @WfTotal = MinutesTotal, @WfUpdated = MinutesUpdated
		FROM dbo.fn_WorkflowState(@MeetingId);

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page''s
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus IN (''F'', ''C''))
			SET @Reason = 1;
		-- WorkflowOrder-Step23
		ELSE IF (ISNULL(@WfNew, 0) = 1 AND ISNULL(@WfAgenda, 0) = 0)
			SET @Reason = 17;
		ELSE IF NOT EXISTS (SELECT 1 FROM Member WHERE MemberId = @ChairmanNameId)
			SET @Reason = 4;
		ELSE IF (@ChairmanNameId <> ISNULL(@CurrentChairmanId, -1)
		         AND NOT EXISTS (SELECT 1 FROM Committee_Member cm
		                         WHERE cm.CommitteeId = @CommitteeId AND cm.MemberId = @ChairmanNameId
		                         AND dbo.fn_CommitteeMemberDateCheck(cm.AppointmentDate, cm.CessationDate, @MeetingDate, ''B'') = 1))
		BEGIN
			SET @Reason = 9;
			SET @Detail = ISNULL((SELECT MemberName FROM Member WHERE MemberId = @ChairmanNameId), '''');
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
');
GO

-- spr_MinutesConfirmByMeetingId (step 65 text), SHA-1 0x605A52014EB93CD326387D55E0F8C4CB1A1B08C0
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_MinutesConfirmByMeetingId', '0x605A52014EB93CD326387D55E0F8C4CB1A1B08C0', 0, N'
-- Minutes confirm - only from MinutesStatus ''F'' (MeetingLocks-Step15)
-- ActingUser-Step65 (step SP3b2): @UserId is the acting user (the session user of Minutes Confirmation): refused
-- unless an active Controller (Reason 8 or 38); nothing is written.
CREATE   PROCEDURE [dbo].[spr_MinutesConfirmByMeetingId]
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
	SET @Detail = '''';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MinutesConfirm;

		SELECT @MinutesStatus = ISNULL(MinutesStatus, ''Open'')
		FROM Meeting WITH (UPDLOCK, HOLDLOCK)
		WHERE MeetingId = @MeetingId;

		-- ActingUser-Step65 (step SP3b2): the acting user first, after the locks above: active and of the page''s
		-- role (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UserId, ''controller''));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (@MinutesStatus IS NULL)
			SET @Reason = 4;
		ELSE IF (@MinutesStatus <> ''F'')
		BEGIN
			SET @Reason = 3;
			SET @Detail = @MinutesStatus;
		END
		ELSE
		BEGIN
			UPDATE Meeting SET
			MinutesStatus = ''C'',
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
');
GO

-- spr_GetTotAmtByMemberId (baseline text), SHA-1 0x3B9222DF4CF3708A234341A3DBF0E828C8FEBB30
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetTotAmtByMemberId', '0x3B9222DF4CF3708A234341A3DBF0E828C8FEBB30', 1, N'
create PROCEDURE [dbo].[spr_GetTotAmtByMemberId]
@MemberId INT,
@FromDate DATETIME,
@ToDate DATETIME
AS
BEGIN
	SELECT SUM(SittingFees) AS ''TOTAMT''~s~
	FROM View_Attendance~t~
	WHERE MemberId = @MemberId
	AND (MeetingDate BETWEEN @FromDate AND @ToDate);
~t~
END

');
GO

-------------------------------------------------------------------------------
-- Checks, then the rollback in one transaction
-------------------------------------------------------------------------------
DECLARE @Bad NVARCHAR(2000), @Name SYSNAME, @Def NVARCHAR(MAX), @Crlf INT, @At INT, @Head INT, @Got VARCHAR(42),
        @Perm NVARCHAR(MAX), @Drop NVARCHAR(300);
DECLARE @Restored INT = 0, @Wrong NVARCHAR(2000), @Db SYSNAME = DB_NAME(), @BaseCount INT, @Marked INT;

-- The SHA-1 of each text as it is now
DECLARE NowCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM #Base;
OPEN NowCursor;
FETCH NEXT FROM NowCursor INTO @Name;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    EXEC #Bmms71_TextHash @Name, @Got OUTPUT;
    UPDATE #Base SET Now = @Got WHERE Name = @Name;
    FETCH NEXT FROM NowCursor INTO @Name;
END
CLOSE NowCursor;
DEALLOCATE NowCursor;

SELECT @Bad = ISNULL(@Bad + ', ', '') + b.Name
FROM #Base b
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%ProcedureFixes-Step71%'
  AND ISNULL(b.Now, 'missing') <> b.Hash;

SET @BaseCount = (SELECT COUNT(*) FROM #Base);
SET @Marked = (SELECT COUNT(*) FROM #Base b
               WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') LIKE '%ProcedureFixes-Step71%');

IF (@BaseCount <> 11)
BEGIN
    RAISERROR('The step 70 texts of this file are not complete (%d of 11). Nothing was changed.', 16, 1, @BaseCount);
END
ELSE IF (@Bad IS NOT NULL)
BEGIN
    RAISERROR('These procedures neither carry the step 71 marker nor are at their step 70 text in "%s": %s. Nothing was changed.', 16, 1, @Db, @Bad);
END
ELSE IF (@Marked = 0)
BEGIN
    RAISERROR('Step 71 is not installed in "%s" (no procedure carries the marker ProcedureFixes-Step71): it was not installed or was already rolled back. Nothing was changed.', 16, 1, @Db);
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT Name, Def, Crlf FROM #Base
            WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + Name)), '') LIKE '%ProcedureFixes-Step71%'
            ORDER BY Name;
        OPEN BaseCursor;
        FETCH NEXT FROM BaseCursor INTO @Name, @Def, @Crlf;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @Def = REPLACE(REPLACE(@Def, N'~s~', N' '), N'~t~', NCHAR(9));
            IF (@Crlf = 1)
                SET @Def = REPLACE(@Def, NCHAR(10), NCHAR(13) + NCHAR(10));
            -- The CREATE of "CREATE PROCEDURE [dbo].[name]": the last CREATE before the procedure's name, with
            -- only blanks between it and PROCEDURE (a comment above it may hold the word "create")
            SET @Head = CHARINDEX(N'PROCEDURE [dbo].[' + @Name + N']', @Def);
            SET @At = 0;
            IF (@Head > 6)
                SET @At = CHARINDEX(N'ETAERC', REVERSE(LEFT(@Def, @Head - 1)));
            IF (@At > 0)
                SET @At = @Head - @At - 5;
            IF (@Head = 0 OR @At <= 0
                OR LTRIM(REPLACE(REPLACE(REPLACE(SUBSTRING(@Def, @At + 6, @Head - @At - 6), NCHAR(9), N' '), NCHAR(13), N' '), NCHAR(10), N' ')) <> N'')
                RAISERROR('The step 70 text of %s has no CREATE PROCEDURE [dbo].[name].', 16, 1, @Name);
            IF (SUBSTRING(@Def, @At, 6) COLLATE Latin1_General_BIN2 = N'CREATE')
            BEGIN
                SET @Def = STUFF(@Def, @At, 6, N'ALTER');
                EXEC sp_executesql @Def;
            END
            ELSE
            BEGIN
                -- The stored text does not spell CREATE in capitals (spr_GetTotAmtByMemberId: "create"). SQL Server
                -- stores an ALTER as "CREATE" in capitals, so an ALTER cannot put this text back letter for letter:
                -- the procedure is dropped and created from the text as it is, inside this transaction, and the
                -- rights given or denied on the procedure itself are written again (a DROP removes them).
                SET @Perm = N'';
                SELECT @Perm = @Perm
                     + CASE dp.state WHEN 'W' THEN N'GRANT' ELSE dp.state_desc COLLATE DATABASE_DEFAULT END + N' '
                     + dp.permission_name COLLATE DATABASE_DEFAULT
                     + N' ON OBJECT::dbo.' + QUOTENAME(@Name) + N' TO ' + QUOTENAME(pr.name COLLATE DATABASE_DEFAULT)
                     + CASE dp.state WHEN 'W' THEN N' WITH GRANT OPTION' ELSE N'' END + N'; '
                FROM sys.database_permissions dp
                JOIN sys.database_principals pr ON pr.principal_id = dp.grantee_principal_id
                WHERE dp.class = 1 AND dp.major_id = OBJECT_ID(N'dbo.' + @Name) AND dp.minor_id = 0;
                SET @Drop = N'DROP PROCEDURE dbo.' + QUOTENAME(@Name) + N';';
                EXEC sp_executesql @Drop;
                EXEC sp_executesql @Def;
                IF (@Perm <> N'')
                    EXEC sp_executesql @Perm;
            END
            SET @Restored = @Restored + 1;
            FETCH NEXT FROM BaseCursor INTO @Name, @Def, @Crlf;
        END
        CLOSE BaseCursor;
        DEALLOCATE BaseCursor;

        -- Every text the step 70 text (SHA-1), or nothing is kept
        DECLARE CheckCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM #Base;
        OPEN CheckCursor;
        FETCH NEXT FROM CheckCursor INTO @Name;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            EXEC #Bmms71_TextHash @Name, @Got OUTPUT;
            IF NOT EXISTS (SELECT 1 FROM #Base WHERE Name = @Name AND Hash = @Got)
                SET @Wrong = ISNULL(@Wrong + ', ', '') + @Name;
            FETCH NEXT FROM CheckCursor INTO @Name;
        END
        CLOSE CheckCursor;
        DEALLOCATE CheckCursor;

        IF (@Wrong IS NOT NULL)
            RAISERROR('Not identical to the step 70 text after the rollback: %s.', 16, 1, @Wrong);

        COMMIT TRANSACTION;
        PRINT 'Step 71 rolled back: ' + CAST(@Restored AS VARCHAR(4))
            + ' procedures put back; the 11 texts are identical to their step 70 texts (SHA-1).';
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR('Step 71 rollback failed and was undone, nothing was changed: %s', 16, 1, @Msg);
    END CATCH
END
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
IF OBJECT_ID('tempdb..#Bmms71_TextHash') IS NOT NULL DROP PROCEDURE #Bmms71_TextHash;
GO

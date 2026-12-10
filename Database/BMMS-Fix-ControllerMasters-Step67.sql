/* ============================================================================
   BMMS - Controller only on the six functional masters (step 67, step RA2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner requirement RA2 (plan approved 2026-12-10). The Admin keeps the
   setup masters (Department, Designation, Member Type, Subject Type,
   Decision Type, User Master) and the Admin menu; Member Master, Committee
   Master, Committee Member Tag / UnTag, Meeting Master, Meeting - Member
   Tag / UnTag and Attendance become Controller only (decision D1: no access
   for the Admin, no read-only mode). The protected system account has the
   Admin role and follows the Admin (decision D2: no special case). Steps 65
   and 66 allowed 'admin,controller' in the procedures of these pages; this
   step allows 'controller' only, so a direct call by an Admin or the system
   account is refused as every other role is.

   Objects (marker ControllerMasters-Step67): 13 procedures REPLACED, each
   keeping its earlier text and markers; only the role list changes:
     Meeting Master                  spr_AddEditMeeting,
                                     spr_DeleteMeetingByMeetingId
     Meeting - Member Tag / UnTag    spr_AddEditMeetingMember,
                                     spr_DeleteMeetingMemberByMeetingMemberId
     Attendance                      spr_UpdateMeetingChairman,
                                     spr_UpdateAttendance
       (step 65: the literal 'admin,controller' in the fn_ActingUserRefusal
       call becomes the one line DECLARE @AllowedRoles ... = 'controller',
       the step 66 pattern)
     Member Master                   spr_AddEditMember,
                                     spr_DeleteMemberByMemberId
     Committee Master                spr_AddEditCommittee,
                                     spr_DeleteCommitteeByCommitteeId
     Committee Member Tag / UnTag    spr_AddEditCommitteeMember,
                                     spr_DeleteCommitteeMemberByCommitteeMemberId
       (step 66: the @AllowedRoles line becomes 'controller')
     Committee Master, Meeting Master (the mail list after a save)
                                     spr_GetMeetingCommitteeMailId
       (step 55: its own role check; Reason 4 for every role but the
       Controller now, the Admin and the system account included)
   The refusal of the twelve is the existing Reason 38 of fn_ActingUserRefusal
   (the role is not in the list; nothing is written); Reason 8 (missing or
   inactive user) is unchanged. No parameter changes: the SP3b3 build and the
   RA2 build call these procedures the same way.

   Re-run rule: the earlier scripts that also create one of the 13
   procedures (re-running one brings back a text without the step 67 role
   list, that is with the Admin allowed again):
     spr_AddEditMeeting                     16, 17, 18, 24, 53, 55, 65
                                            (Rollback 53, 55, 65)
     spr_DeleteMeetingByMeetingId           D1, 65 (Rollback 65)
     spr_AddEditMeetingMember               15, 21, 65 (Rollback 65)
     spr_DeleteMeetingMemberByMeetingMemberId  15, 65 (Rollback 65)
     spr_UpdateMeetingChairman              6, 15, 16, 23, 65 (Rollback 65)
     spr_UpdateAttendance                   12, 15, 16, 23, 65 (Rollback 65)
     spr_AddEditMember,
     spr_DeleteMemberByMemberId             6, 66 (Rollback 66)
     spr_AddEditCommittee                   17, 18, 53, 55, 66
                                            (Rollback 53, 55, 66)
     spr_DeleteCommitteeByCommitteeId,
     spr_DeleteCommitteeMemberByCommitteeMemberId  2, 66 (Rollback 66)
     spr_AddEditCommitteeMember             21, 66 (Rollback 66)
     spr_GetMeetingCommitteeMailId          55
   After such a re-run BMMS-Check-InstalledSteps.sql reads step 67 Partly
   (or Missing when all 13 lost the marker): run this script again (after
   steps 65 and 66). A later step that re-creates one of the 13 (MD1, the
   procedure sweep) keeps the role list 'controller'.

   Order: installed after step 66, BEFORE the RA2 build is put in place, on
   every database (BMMS_Test, BMMS_Quality, the Base Laptop restore, Azure).
   The RA2 build also works on step 66 (its pages only narrow the roles).
   Needs step 65 (fn_ActingUserRefusal), step 66 and the 13 procedures at
   their step 65, 66 and 55 text, each recognised by its marker; it stops
   otherwise. Safe to run again.

   BMMS-Rollback-ControllerMasters-Step67.sql puts back the step 66 text of
   the 13 procedures.

   It has no USE line: select the database in SSMS first (the test copy, then
   BMMS). It stops if the current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII, LF.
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
        ('spr_AddEditMeeting', 'ActingUser-Step65'),
        ('spr_DeleteMeetingByMeetingId', 'ActingUser-Step65'),
        ('spr_AddEditMeetingMember', 'ActingUser-Step65'),
        ('spr_DeleteMeetingMemberByMeetingMemberId', 'ActingUser-Step65'),
        ('spr_UpdateMeetingChairman', 'ActingUser-Step65'),
        ('spr_UpdateAttendance', 'ActingUser-Step65'),
        ('spr_AddEditMember', 'MastersActingUser-Step66'),
        ('spr_DeleteMemberByMemberId', 'MastersActingUser-Step66'),
        ('spr_AddEditCommittee', 'MastersActingUser-Step66'),
        ('spr_DeleteCommitteeByCommitteeId', 'MastersActingUser-Step66'),
        ('spr_AddEditCommitteeMember', 'MastersActingUser-Step66'),
        ('spr_DeleteCommitteeMemberByCommitteeMemberId', 'MastersActingUser-Step66'),
        ('spr_GetMeetingCommitteeMailId', 'InactiveUsers-Step55')
     ) g(Name, Phrase)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + g.Name)), '') NOT LIKE '%' + g.Phrase + '%';

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.fn_ActingUserRefusal')), '') NOT LIKE '%ActingUser-Step65%')
BEGIN
    RAISERROR('Step 65 (BMMS-Fix-ActingUser-Step65.sql) is not installed in "%s". The steps are installed in order: run steps 65 and 66 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%MastersActingUser-Step66%')
BEGIN
    RAISERROR('Step 66 (BMMS-Fix-MastersActingUser-Step66.sql) is not installed in "%s". The steps are installed in order: run step 66 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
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
	DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Meeting Master, one line (ControllerMasters-Step67)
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
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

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
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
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
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Meeting Master, one line (ControllerMasters-Step67)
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
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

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
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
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
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Meeting - Member Tag / UnTag, one line (ControllerMasters-Step67)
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
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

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
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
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
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Meeting - Member Tag / UnTag, one line (ControllerMasters-Step67)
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
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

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
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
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
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Attendance, one line (ControllerMasters-Step67)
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
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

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
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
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
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Attendance, one line (ControllerMasters-Step67)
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
	SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@UpdatedBy, @AllowedRoles));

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
-- spr_AddEditMember (replaced)
-------------------------------------------------------------------------------
GO

-- 1. Member - State_Id: "- Select -" (0) or blank is stored as NULL
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of Member Master: refused unless an active Admin or Controller (Reason 8 or 38); nothing is written. One transaction;
-- one row Result, Reason, ReasonDetail (Result 1 when the member row was written; before, no row).
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditMember]
@Code VARCHAR(50),
@MemberId INT,
@MemberCode VARCHAR(10),
@MemberName VARCHAR(50),
@SexId INT,
@DesignationId INT,
@DOB VARCHAR(50),
@Address1 VARCHAR(150),
@Address2 VARCHAR(150),
@Address3 VARCHAR(150),
@CityName VARCHAR(150),
@State_Id VARCHAR(50),
@PinCode VARCHAR(50),
@DOJ VARCHAR(50),
@EmailId VARCHAR(50),
@DinNo VARCHAR(50),
@PhotoPath VARCHAR(50),
@ResumePath VARCHAR(50),
@RelievingDate VARCHAR(50),
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Member Master, one line (MastersActingUser-Step66; ControllerMasters-Step67)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	-- FK #5: no state selected
	IF (LTRIM(RTRIM(ISNULL(@State_Id, ''))) IN ('', '0'))
	BEGIN
		SET @State_Id = NULL;
	END

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MemberSave;

		-- MastersActingUser-Step66: the acting user first (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			INSERT INTO Member
			(MemberCode, MemberName, SexId, DesignationId,
				DOB, Address1, Address2, Address3, CityName, State_Id, PinCode,
				DOJ, EmailId, DinNo, PhotoPath, ResumePath, RelievingDate,
				StatusId, CreatedOn, CreatedBy)
			VALUES
			(@MemberCode, @MemberName, @SexId, @DesignationId,
				@DOB, @Address1, @Address2, @Address3, @CityName, @State_Id, @PinCode,
				@DOJ, @EmailId, @DinNo, @PhotoPath, @ResumePath, @RelievingDate,
				@StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			UPDATE Member SET
			MemberCode = @MemberCode,
			MemberName = @MemberName,
			SexId = @SexId,
			DesignationId = @DesignationId,
			DOB = @DOB,
			Address1 = @Address1,
			Address2 = @Address2,
			Address3 = @Address3,
			CityName = @CityName,
			State_Id = @State_Id,
			PinCode = @PinCode,
			DOJ = @DOJ,
			EmailId = @EmailId,
			DinNo = @DinNo,
			PhotoPath = @PhotoPath,
			ResumePath = @ResumePath,
			RelievingDate = @RelievingDate,
			StatusId = @StatusId,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			MemberId = @MemberId;
			SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;

			IF (@Result = 1 AND @RelievingDate != '')
			BEGIN
				UPDATE Committee_Member SET
				CessationDate = @RelievingDate
				WHERE MemberId = @MemberId
				AND CessationDate = '';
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
			ROLLBACK TRANSACTION MemberSave;

		-- MastersActingUser-Step66: the error is raised again with RAISERROR (no THROW)
		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteMemberByMemberId (replaced)
-------------------------------------------------------------------------------
GO

-- 3. Member - referenced by Committee_Member, Meeting_Member and
--    Meeting (as chairman)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of Member Master): refused
-- first unless an active Admin or Controller (Reason 8 or 38); nothing is deleted. The member row is locked first; a
-- member still in use is refused with Reason 21 (Result 0, as before).
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteMemberByMemberId]
@MemberId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Member Master, one line (MastersActingUser-Step66; ControllerMasters-Step67)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @CountRec INT;
DECLARE @LockId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MemberDelete;

		SELECT @LockId = MemberId FROM Member WITH (UPDLOCK, HOLDLOCK) WHERE MemberId = @MemberId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Committee_Member WHERE MemberId = @MemberId);

			IF (@CountRec <= 0)
			BEGIN
				SET @CountRec = (SELECT COUNT(*) FROM Meeting_Member WHERE MemberId = @MemberId);

				IF (@CountRec <= 0)
				BEGIN
					-- FK #5
					SET @CountRec = (SELECT COUNT(*) FROM Meeting WHERE ChairmanNameId = @MemberId);

					IF (@CountRec <= 0)
					BEGIN
						SET @Result = 1;
					END
				END
			END

			IF (@Result = 1)
				DELETE FROM Member WHERE MemberId = @MemberId;
			ELSE
				SET @Reason = 21;   -- in use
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
			ROLLBACK TRANSACTION MemberDelete;

		-- MastersActingUser-Step66: the error is raised again with RAISERROR (no THROW)
		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditCommittee (replaced)
-------------------------------------------------------------------------------
GO

-- Committee - add / edit; the alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- DepartmentApprovers-Step53 (step UD1b): the CC and CU alerts no longer go to the Admin role.
-- InactiveUsers-Step55 (step IU1): the CC and CU alert rows are written for fn_FunctionalUsers (active, not the
-- system account, not the Admin role) other than the creator, the rule the Committee mail reads too
-- (spr_GetMeetingCommitteeMailId). The same users as the step 53 filter.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of Committee Master: refused unless an active Admin or Controller (Reason 8 or 38); nothing is written, no alert.
-- One transaction; one row Result, Reason, ReasonDetail (before, no row). An Update of a committee that does not exist
-- writes no alert (Result 0). The CC / CU alert rows are written by the checked user and leave that user out (on an
-- Update @UpdatedBy; before, @CreatedBy, which the page fills with the same session user).
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditCommittee]
@Code VARCHAR(50),
@CommitteeId INT,
@CommitteeCode VARCHAR(10),
@CommitteeName VARCHAR(50),
@Board INT,
@IncorporationDate DATETIME,
@MeetingStartNo INT,
@CommitteeColorCode VARCHAR(50),
@CessationDate VARCHAR(50),
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
	DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Committee Master, one line (MastersActingUser-Step66; ControllerMasters-Step67)
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @committee_id INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @Result INT
	DECLARE @Reason INT
	DECLARE @OwnTransaction INT
	DECLARE @ErrMsg NVARCHAR(4000)
	DECLARE @ErrSev INT
	DECLARE @ErrState INT
	DECLARE @ActingUser INT
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	-- MastersActingUser-Step66: the user checked below; the alert rows are written by and leave out this user
	SET @ActingUser = CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION CommitteeSave;

		-- MastersActingUser-Step66: the acting user first (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUser, @AllowedRoles));

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			INSERT INTO Committee
			(CommitteeCode, CommitteeName, Board, IncorporationDate, MeetingStartNo, CommitteeColorCode,
				CessationDate, StatusId, CreatedOn, CreatedBy)
			VALUES
			(@CommitteeCode, @CommitteeName, @Board, @IncorporationDate, @MeetingStartNo, @CommitteeColorCode,
				@CessationDate, @StatusId, @CreatedOn, @CreatedBy);

			SET @committee_id = @@identity

			SET @SourceType = 'Committee'
			SET @DisplayText = 'Committee (' + @CommitteeCode + ')'

			INSERT INTO Alert_Master
			(SourceType, DepartmentId, SourceTypeId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, 0, @committee_id, @DisplayText, 'CC', 3, @committee_id, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			INSERT INTO Alert_User_Map
			(AlertId, [UserId], ReadStatus, StatusId)
			(SELECT @alert_id, fu.[UserId],0,1 FROM dbo.fn_FunctionalUsers() fu WHERE fu.UserId <> @ActingUser)   -- InactiveUsers-Step55

			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			UPDATE Committee SET
			CommitteeCode = @CommitteeCode,
			CommitteeName = @CommitteeName,
			Board = @Board,
			IncorporationDate = @IncorporationDate,
			MeetingStartNo = @MeetingStartNo,
			CommitteeColorCode = @CommitteeColorCode,
			CessationDate = @CessationDate,
			StatusId = @StatusId,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			CommitteeId = @CommitteeId;
			SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;

			IF (@Result = 1)
			BEGIN
				SET @SourceType = 'Committee'
				SET @DisplayText = 'Committee (' + @CommitteeCode + ')'

				INSERT INTO Alert_Master
				(SourceType, DepartmentId, SourceTypeId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
				VALUES
				(@SourceType, 0, @CommitteeId, @DisplayText, 'CU', 3, @CommitteeId, @CreatedOn, @ActingUser)

				SET @alert_id = @@identity

				INSERT INTO Alert_User_Map
				(AlertId, [UserId], ReadStatus, StatusId)
				(SELECT @alert_id, fu.[UserId],0,1 FROM dbo.fn_FunctionalUsers() fu WHERE fu.UserId <> @ActingUser)   -- InactiveUsers-Step55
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
			ROLLBACK TRANSACTION CommitteeSave;

		-- MastersActingUser-Step66: the error is raised again with RAISERROR (no THROW)
		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteCommitteeByCommitteeId (replaced)
-------------------------------------------------------------------------------
GO

-- 1. Committee - referenced by Meeting and Committee_Member (step 2)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of Committee Master): refused
-- first unless an active Admin or Controller (Reason 8 or 38); nothing is deleted. The committee row is locked first; a
-- committee still in use is refused with Reason 21 (Result 0, as before).
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteCommitteeByCommitteeId]
@CommitteeId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Committee Master, one line (MastersActingUser-Step66; ControllerMasters-Step67)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @CountRec INT;
DECLARE @LockId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION CommitteeDelete;

		SELECT @LockId = CommitteeId FROM Committee WITH (UPDLOCK, HOLDLOCK) WHERE CommitteeId = @CommitteeId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Meeting WHERE CommitteeId = @CommitteeId);

			IF (@CountRec <= 0)
			BEGIN
				SET @CountRec = (SELECT COUNT(*) FROM Committee_Member WHERE CommitteeId = @CommitteeId);

				IF (@CountRec <= 0)
				BEGIN
					SET @Result = 1;
				END
			END

			IF (@Result = 1)
				DELETE FROM Committee WHERE CommitteeId = @CommitteeId;
			ELSE
				SET @Reason = 21;   -- in use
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
			ROLLBACK TRANSACTION CommitteeDelete;

		-- MastersActingUser-Step66: the error is raised again with RAISERROR (no THROW)
		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditCommitteeMember (replaced)
-------------------------------------------------------------------------------
GO

-- Committee_Member - add / edit; the type must be an active committee type, unless an edit keeps the
-- row's current type (Reason 13) (MemberTypes-Step21). NOCOUNT stays OFF: the build before step 21 reads
-- the row count of the insert / update.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of Committee Member Tag: refused unless an active Admin or Controller (Reason 8 or 38), after the two locks and before
-- Reasons 4 and 13; nothing is written.
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditCommitteeMember]
@Code VARCHAR(50),
@CommitteeMemberId INT,
@CommitteeId INT,
@MemberId INT,
@MemberTypeId INT,
@AppointmentDate DATETIME,
@CessationDate VARCHAR(50),
@IsFeeApplicable INT,
@ApplicableFee DECIMAL,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Committee Member Tag / UnTag, one line (MastersActingUser-Step66; ControllerMasters-Step67)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @OldMemberTypeId INT;
DECLARE @RowFound INT;
DECLARE @TypeScope CHAR(1);
DECLARE @TypeStatus INT;
DECLARE @TypeName VARCHAR(50);
DECLARE @ActRefusal INT;   -- MastersActingUser-Step66
BEGIN
	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @RowFound = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION CommitteeMemberSave;

		IF (@Code = 'Update')
			SELECT @OldMemberTypeId = MemberTypeId, @RowFound = 1
			FROM Committee_Member WITH (UPDLOCK, HOLDLOCK)
			WHERE CommitteeMemberId = @CommitteeMemberId;

		-- The type row is locked, so the Member Type Master cannot change its scope meanwhile
		SELECT @TypeScope = MemberScope, @TypeStatus = StatusId, @TypeName = MemberTypeName
		FROM Member_Type WITH (UPDLOCK, HOLDLOCK)
		WHERE MemberTypeId = @MemberTypeId;

		-- MastersActingUser-Step66: the acting user first, after the locks above (Reason 8 or 38); a refusal writes nothing
		SET @ActRefusal = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

		IF (@ActRefusal <> 0)
			SET @Reason = @ActRefusal;
		ELSE IF (ISNULL(@Code, '') NOT IN ('Save', 'Update') OR (@Code = 'Update' AND @RowFound = 0))
			SET @Reason = 4;
		ELSE IF (NOT (@Code = 'Update' AND @OldMemberTypeId = @MemberTypeId)
		         AND (@TypeScope IS NULL OR @TypeScope <> 'C' OR @TypeStatus <> 1))
		BEGIN
			SET @Reason = 13;
			SET @Detail = ISNULL(@TypeName, CAST(@MemberTypeId AS VARCHAR(12)));
		END
		ELSE IF (@Code = 'Save')
		BEGIN
			INSERT INTO Committee_Member
			(CommitteeId, MemberId, MemberTypeId, AppointmentDate, IsFeeApplicable,
				ApplicableFee, CessationDate, CreatedOn, CreatedBy)
			VALUES
			(@CommitteeId, @MemberId, @MemberTypeId, @AppointmentDate, @IsFeeApplicable,
				@ApplicableFee, @CessationDate, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE
		BEGIN
			UPDATE Committee_Member SET
			MemberId = @MemberId,
			MemberTypeId = @MemberTypeId,
			AppointmentDate = @AppointmentDate,
			CessationDate = @CessationDate,
			IsFeeApplicable = @IsFeeApplicable,
			ApplicableFee = @ApplicableFee,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			CommitteeMemberId = @CommitteeMemberId;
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
			ROLLBACK TRANSACTION CommitteeMemberSave;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteCommitteeMemberByCommitteeMemberId (replaced)
-------------------------------------------------------------------------------
GO

-- 2. Committee_Member - checked against Attendance for the same
--    Committee+Member combination (no CommitteeMemberId FK exists anywhere,
--    so this is the closest real reference the schema actually has)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of Committee Member UnTag):
-- refused first unless an active Admin or Controller (Reason 8 or 38); nothing is deleted. The row is locked first; a
-- member with attendance for the committee is refused with Reason 21 (Result 0, as before).
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only. The Admin and the protected system account (Admin role)
-- are refused now (Reason 38, nothing written), as every role but the Controller; the roles are the @AllowedRoles line.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteCommitteeMemberByCommitteeMemberId]
@CommitteeMemberId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- RA2: the roles of Committee Member Tag / UnTag, one line (MastersActingUser-Step66; ControllerMasters-Step67)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @CountRec INT;
DECLARE @CommitteeId INT;
DECLARE @MemberId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION CommitteeMemberDelete;

		SELECT @CommitteeId = CommitteeId, @MemberId = MemberId
		FROM Committee_Member WITH (UPDLOCK, HOLDLOCK)
		WHERE CommitteeMemberId = @CommitteeMemberId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Attendance
			                 WHERE CommitteeId = @CommitteeId AND MemberId = @MemberId);

			IF (@CountRec <= 0)
			BEGIN
				SET @Result = 1;
			END

			IF (@Result = 1)
				DELETE FROM Committee_Member WHERE CommitteeMemberId = @CommitteeMemberId;
			ELSE
				SET @Reason = 21;   -- in use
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
			ROLLBACK TRANSACTION CommitteeMemberDelete;

		-- MastersActingUser-Step66: the error is raised again with RAISERROR (no THROW)
		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_GetMeetingCommitteeMailId (replaced)
-------------------------------------------------------------------------------
GO

-------------------------------------------------------------------------------
-- The Bcc of the Meeting and Committee Created / Updated mails (InactiveUsers-Step55, step IU1)
-------------------------------------------------------------------------------
-- The addresses of fn_FunctionalUsers other than the acting user (the person who saved, who is the To of the mail):
-- the users the MC / MU / CC / CU alert rows are written for, those with an address (blank left out), one row per
-- user, by UserId. Reads only. Called right after a successful save. @Reason (OUTPUT): 0 and the rows when allowed;
-- 8 when the acting user is missing, 0 or inactive; 4 for a role other than Admin and Controller (the two roles of
-- the Meeting and Committee pages); then no rows. The protected system account has the Admin role and is allowed,
-- as for the save itself.
-- ControllerMasters-Step67 (step RA2, owner 2026-12-10): Controller only, the one role of the Meeting and Committee pages now.
-- Reason 4 for every other role, the Admin and the protected system account included (its own Reason 4, kept).
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMeetingCommitteeMailId]
@ActingUserId INT = NULL,
@Reason INT = NULL OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @Role VARCHAR(50);

	SET @Role = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	             WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

	IF (ISNULL(@ActingUserId, 0) = 0 OR @Role IS NULL)
		SET @Reason = 8;
	ELSE IF (@Role <> 'controller')   -- ControllerMasters-Step67 (was: NOT IN ('admin', 'controller'))
		SET @Reason = 4;
	ELSE
		SET @Reason = 0;

	SELECT fu.EmailId
	FROM dbo.fn_FunctionalUsers() fu
	WHERE @Reason = 0
	  AND fu.UserId <> @ActingUserId
	  AND LTRIM(RTRIM(ISNULL(fu.EmailId, ''))) <> ''
	ORDER BY fu.UserId;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Count INT;
SELECT @Count = COUNT(*)
FROM (VALUES ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'),
             ('spr_DeleteMeetingMemberByMeetingMemberId'), ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'),
             ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'),
             ('spr_GetMeetingCommitteeMailId')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ControllerMasters-Step67%';

IF (@Count = 13)
    PRINT 'Step 67 installed (13 procedures).';
ELSE
    RAISERROR('Step 67 is not complete (%d of 13 procedures): check the messages above.', 16, 1, @Count);
GO

SET NOEXEC OFF;
GO

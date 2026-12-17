/* ============================================================================
   BMMS - Acting-user checks in the master and SMTP procedures (step 66,
   step SP3b3)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner requirement SP3, items 2 and 4 (remainder) (plan approved
   2026-12-10). These procedures trusted the page alone: a direct call with
   any user id (or none) saved or deleted members, committees, committee
   members, designations, subject types, decision types and departments and
   changed the mail settings. Only PageAccess.xml and the page check kept
   another role out. Step 65 did the same for the meeting, agenda and minutes
   procedures; this step reuses its function dbo.fn_ActingUserRefusal and
   its messages (Reason 8, Reason 38).

   Objects (marker MastersActingUser-Step66): 14 procedures REPLACED, each
   keeping its earlier markers. Each has its page's roles on ONE line
   (DECLARE @AllowedRoles ... -- RA2 ...), so step RA2 changes one line per
   procedure:
     Admin or Controller (Member Master, Committee Master, Committee Member
     Tag / UnTag):
       spr_AddEditMember              acting user @CreatedBy (Save) /
                                      @UpdatedBy (Update); now returns
                                      Result, Reason, ReasonDetail
       spr_DeleteMemberByMemberId     new @ActingUserId
       spr_AddEditCommittee           @CreatedBy / @UpdatedBy; now returns
                                      Result, Reason, ReasonDetail
       spr_DeleteCommitteeByCommitteeId              new @ActingUserId
       spr_AddEditCommitteeMember     @CreatedBy / @UpdatedBy
       spr_DeleteCommitteeMemberByCommitteeMemberId  new @ActingUserId
     Admin (Designation, Subject Type, Decision Type, Department, SMTP
     Configuration):
       spr_AddEditDesignation, spr_AddEditSubjectType, spr_AddEditDecisionType
                                      @CreatedBy / @UpdatedBy; now return
                                      Result, Reason, ReasonDetail
       spr_DeleteDesignationByDesignationId, spr_DeleteSubjectTypeBySubjectTypeId,
       spr_DeleteDecisionTypeByDecisionTypeId, spr_DeleteDepartmentByDeptId
                                      new @ActingUserId
       spr_UpdateSMTPMaster           new @ActingUserId (after @EnableSsl);
                                      now returns Result, Reason, ReasonDetail
   The check (Reason 8: the acting user is 0, NULL, unknown or inactive;
   Reason 38: the role is not in the list) comes after the locks, inside
   the transaction, before every other rule; a refusal writes nothing. The
   protected system account has the Admin role: allowed, because every page
   of this group allows the Admin. A delete that is refused because the row
   is in use returns Reason 21 (the existing "in use" message on the page);
   the Department delete keeps its Reasons 5 and 25. A new @ActingUserId has
   no default: a build before SP3b3 fails on these calls (fail closed).
   Install step 66 and the SP3b3 build together.

   Not changed: the THROW in the CATCH of spr_AddEditCommitteeMember stays as
   it was (step 21; Known item SP3b2). The procedures that get a CATCH in this
   step re-raise the error with RAISERROR (no THROW).

   Re-run rule: the earlier steps whose Fix script also creates one of the 14
   procedures (re-running one brings back the text without the check):
     spr_AddEditMember, spr_DeleteMemberByMemberId   6
     spr_AddEditCommittee                            17, 18, 53, 55 (Rollback 53, 55)
     spr_DeleteCommitteeByCommitteeId                2
     spr_AddEditCommitteeMember                      21
     spr_DeleteCommitteeMemberByCommitteeMemberId    2
     spr_DeleteDesignationByDesignationId,
     spr_DeleteSubjectTypeBySubjectTypeId,
     spr_DeleteDecisionTypeByDecisionTypeId          2
     spr_DeleteDepartmentByDeptId                    2, 39 (Rollback 39)
     spr_UpdateSMTPMaster                            30, 64 (Rollback 64)
     spr_AddEditDesignation, spr_AddEditSubjectType,
     spr_AddEditDecisionType                         none (the original
                                                     database text; no script)
   After such a re-run BMMS-Check-InstalledSteps.sql reads step 66 Partly:
   run this script again (after step 65).

   Order: installed after step 65, together with the SP3b3 build. Needs step
   65 (fn_ActingUserRefusal) and the 14 procedures at their latest earlier
   text, each recognised by a phrase of its text (listed in the guard below;
   the three original save procedures and the step 2 delete procedures have
   no marker, so a phrase of their code is used, never of their comments); it
   stops otherwise. Safe to run again.

   BMMS-Rollback-MastersActingUser-Step66.sql puts back the earlier text of
   the 14 procedures.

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
        ('spr_AddEditMember', 'FK #5: no state selected'),
        ('spr_DeleteMemberByMemberId', 'FROM Meeting WHERE ChairmanNameId = @MemberId'),
        ('spr_AddEditCommittee', 'InactiveUsers-Step55'),
        ('spr_DeleteCommitteeByCommitteeId', 'FROM Committee_Member WHERE CommitteeId = @CommitteeId'),
        ('spr_AddEditCommitteeMember', 'MemberTypes-Step21'),
        ('spr_DeleteCommitteeMemberByCommitteeMemberId', 'WHERE CommitteeId = @CommitteeId AND MemberId = @MemberId'),
        ('spr_AddEditDesignation', 'UPDATE Designation SET'),
        ('spr_DeleteDesignationByDesignationId', 'FROM Member WHERE DesignationId = @DesignationId'),
        ('spr_AddEditSubjectType', 'UPDATE Subject_Type SET'),
        ('spr_DeleteSubjectTypeBySubjectTypeId', 'FROM Agenda WHERE SubjectTypeId = @SubjectTypeId'),
        ('spr_AddEditDecisionType', 'UPDATE Decision_Type SET'),
        ('spr_DeleteDecisionTypeByDecisionTypeId', 'FROM Minutes WHERE DecisionTypeId = @DecisionTypeId'),
        ('spr_DeleteDepartmentByDeptId', 'UserHistory-Step39'),
        ('spr_UpdateSMTPMaster', 'SmtpTls-Step64')
     ) g(Name, Phrase)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + g.Name)), '') NOT LIKE '%' + g.Phrase + '%';

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.fn_ActingUserRefusal')), '') NOT LIKE '%ActingUser-Step65%')
BEGIN
    RAISERROR('Step 65 (BMMS-Fix-ActingUser-Step65.sql) is not installed in "%s". The steps are installed in order: run step 65 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
-- spr_AddEditMember (replaced)
-------------------------------------------------------------------------------
GO

-- 1. Member - State_Id: "- Select -" (0) or blank is stored as NULL
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of Member Master: refused unless an active Admin or Controller (Reason 8 or 38); nothing is written. One transaction;
-- one row Result, Reason, ReasonDetail (Result 1 when the member row was written; before, no row).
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
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller';   -- RA2: the roles of Member Master, one line (MastersActingUser-Step66)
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
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteMemberByMemberId]
@MemberId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller';   -- RA2: the roles of Member Master, one line (MastersActingUser-Step66)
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
	DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller';   -- RA2: the roles of Committee Master, one line (MastersActingUser-Step66)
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
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteCommitteeByCommitteeId]
@CommitteeId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller';   -- RA2: the roles of Committee Master, one line (MastersActingUser-Step66)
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
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller';   -- RA2: the roles of Committee Member Tag / UnTag, one line (MastersActingUser-Step66)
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
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteCommitteeMemberByCommitteeMemberId]
@CommitteeMemberId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller';   -- RA2: the roles of Committee Member Tag / UnTag, one line (MastersActingUser-Step66)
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
-- spr_AddEditDesignation (replaced; the original database text had no step)
-------------------------------------------------------------------------------
GO

-- Designation - add / edit.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of the Designation page: refused unless an active Admin (Reason 8 or 38); nothing is written. One transaction; one
-- row Result, Reason, ReasonDetail (before, no row).
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditDesignation]
@Code VARCHAR(50),
@DesignationId INT,
@DesignationCode VARCHAR(10),
@DesignationName VARCHAR(50),
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Designation page, one line (MastersActingUser-Step66)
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

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION DesignationSave;

		-- MastersActingUser-Step66: the acting user first (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			INSERT INTO Designation
			(DesignationCode, DesignationName,
				StatusId, CreatedOn, CreatedBy)
			VALUES
			(@DesignationCode, @DesignationName,
				@StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			UPDATE Designation SET
			DesignationCode = @DesignationCode,
			DesignationName = @DesignationName,
			StatusId = @StatusId,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			DesignationId = @DesignationId;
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
			ROLLBACK TRANSACTION DesignationSave;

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
-- spr_DeleteDesignationByDesignationId (replaced)
-------------------------------------------------------------------------------
GO

-- 4. Designation - referenced by Users and Member (step 2)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of the Designation page):
-- refused first unless an active Admin (Reason 8 or 38); nothing is deleted. The row is locked first; a designation
-- still in use is refused with Reason 21 (Result 0, as before).
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteDesignationByDesignationId]
@DesignationId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Designation page, one line (MastersActingUser-Step66)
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
			SAVE TRANSACTION DesignationDelete;

		SELECT @LockId = DesignationId FROM Designation WITH (UPDLOCK, HOLDLOCK) WHERE DesignationId = @DesignationId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Users WHERE DesignationId = @DesignationId);

			IF (@CountRec <= 0)
			BEGIN
				SET @CountRec = (SELECT COUNT(*) FROM Member WHERE DesignationId = @DesignationId);

				IF (@CountRec <= 0)
				BEGIN
					SET @Result = 1;
				END
			END

			IF (@Result = 1)
				DELETE FROM Designation WHERE DesignationId = @DesignationId;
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
			ROLLBACK TRANSACTION DesignationDelete;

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
-- spr_AddEditSubjectType (replaced; the original database text had no step)
-------------------------------------------------------------------------------
GO

-- Subject_Type - add / edit.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of the Subject Type page: refused unless an active Admin (Reason 8 or 38); nothing is written. One transaction; one
-- row Result, Reason, ReasonDetail (before, no row).
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditSubjectType]
@Code VARCHAR(50),
@SubjectTypeId INT,
@SubjectTypeCode VARCHAR(10),
@SubjectTypeName VARCHAR(50),
@OrderNo INT,
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Subject Type page, one line (MastersActingUser-Step66)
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

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION SubjectTypeSave;

		-- MastersActingUser-Step66: the acting user first (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			INSERT INTO Subject_Type
			(SubjectTypeCode, SubjectTypeName, OrderNo,
				StatusId, CreatedOn, CreatedBy)
			VALUES
			(@SubjectTypeCode, @SubjectTypeName, @OrderNo,
				@StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			UPDATE Subject_Type SET
			SubjectTypeCode = @SubjectTypeCode,
			SubjectTypeName = @SubjectTypeName,
			OrderNo = @OrderNo,
			StatusId = @StatusId,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			SubjectTypeId = @SubjectTypeId;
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
			ROLLBACK TRANSACTION SubjectTypeSave;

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
-- spr_DeleteSubjectTypeBySubjectTypeId (replaced)
-------------------------------------------------------------------------------
GO

-- 6. Subject_Type - referenced by Agenda (step 2)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of the Subject Type page):
-- refused first unless an active Admin (Reason 8 or 38); nothing is deleted. The row is locked first; a subject type
-- still in use is refused with Reason 21 (Result 0, as before).
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteSubjectTypeBySubjectTypeId]
@SubjectTypeId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Subject Type page, one line (MastersActingUser-Step66)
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
			SAVE TRANSACTION SubjectTypeDelete;

		SELECT @LockId = SubjectTypeId FROM Subject_Type WITH (UPDLOCK, HOLDLOCK) WHERE SubjectTypeId = @SubjectTypeId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Agenda WHERE SubjectTypeId = @SubjectTypeId);

			IF (@CountRec <= 0)
			BEGIN
				SET @Result = 1;
			END

			IF (@Result = 1)
				DELETE FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId;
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
			ROLLBACK TRANSACTION SubjectTypeDelete;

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
-- spr_AddEditDecisionType (replaced; the original database text had no step)
-------------------------------------------------------------------------------
GO

-- Decision_Type - add / edit.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of the Decision Type page: refused unless an active Admin (Reason 8 or 38); nothing is written. One transaction; one
-- row Result, Reason, ReasonDetail (before, no row).
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditDecisionType]
@Code VARCHAR(50),
@DecisionTypeId INT,
@DecisionTypeCode VARCHAR(10),
@DecisionTypeName VARCHAR(50),
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Decision Type page, one line (MastersActingUser-Step66)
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

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION DecisionTypeSave;

		-- MastersActingUser-Step66: the acting user first (fn_ActingUserRefusal: Reason 8 or 38); a refusal writes nothing
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = 'Update' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			INSERT INTO Decision_Type
			(DecisionTypeCode, DecisionTypeName,
				StatusId, CreatedOn, CreatedBy)
			VALUES
			(@DecisionTypeCode, @DecisionTypeName,
				@StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			UPDATE Decision_Type SET
			DecisionTypeCode = @DecisionTypeCode,
			DecisionTypeName = @DecisionTypeName,
			StatusId = @StatusId,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy
			WHERE
			DecisionTypeId = @DecisionTypeId;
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
			ROLLBACK TRANSACTION DecisionTypeSave;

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
-- spr_DeleteDecisionTypeByDecisionTypeId (replaced)
-------------------------------------------------------------------------------
GO

-- 7. Decision_Type - referenced by Minutes (step 2)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of the Decision Type page):
-- refused first unless an active Admin (Reason 8 or 38); nothing is deleted. The row is locked first; a decision type
-- still in use is refused with Reason 21 (Result 0, as before).
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteDecisionTypeByDecisionTypeId]
@DecisionTypeId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Decision Type page, one line (MastersActingUser-Step66)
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
			SAVE TRANSACTION DecisionTypeDelete;

		SELECT @LockId = DecisionTypeId FROM Decision_Type WITH (UPDLOCK, HOLDLOCK) WHERE DecisionTypeId = @DecisionTypeId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Minutes WHERE DecisionTypeId = @DecisionTypeId);

			IF (@CountRec <= 0)
			BEGIN
				SET @Result = 1;
			END

			IF (@Result = 1)
				DELETE FROM Decision_Type WHERE DecisionTypeId = @DecisionTypeId;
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
			ROLLBACK TRANSACTION DecisionTypeDelete;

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
-- spr_DeleteDepartmentByDeptId (replaced)
-------------------------------------------------------------------------------
GO

-------------------------------------------------------------------------------
-- Department - delete, referenced by Agenda and Users (step 2); UserHistory-Step39: also refused
-- while a user has an open mapping to it (Reason 25, 'Mapped:<names>') or when only closed mappings
-- exist (Reason 25, 'History'). Result as before; Reason and ReasonDetail added after it
-- (Reason 5 = used by agenda items or users, as before).
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of the Department page):
-- refused first unless an active Admin (Reason 8 or 38); nothing is deleted. One transaction; the department row is
-- locked first.
-------------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteDepartmentByDeptId]
@DeptId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Department page, one line (MastersActingUser-Step66)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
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
	SET @Detail = N'';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION DepartmentDelete;

		SELECT @LockId = DepartmentId FROM Department WITH (UPDLOCK, HOLDLOCK) WHERE DepartmentId = @DeptId;

		-- MastersActingUser-Step66: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			SET @CountRec = (SELECT COUNT(*) FROM Agenda WHERE DepartmentId = @DeptId);

			IF (@CountRec <= 0)
			BEGIN
				SET @CountRec = (SELECT COUNT(*) FROM Users WHERE DepartmentId = @DeptId);

				IF (@CountRec <= 0)
				BEGIN
					SET @Result = 1;
				END
			END

			IF (@Result = 0)
				SET @Reason = 5;

			IF (@Result = 1 AND EXISTS (SELECT 1 FROM User_Department WHERE DepartmentId = @DeptId AND EffectiveTo IS NULL))
			BEGIN
				SET @Result = 0;
				SET @Reason = 25;
				SET @Detail = LEFT(N'Mapped:' + ISNULL(STUFF((SELECT N', ' + CAST(u.UserName AS NVARCHAR(100))
				                                               FROM User_Department ud JOIN Users u ON u.UserId = ud.UserId
				                                               WHERE ud.DepartmentId = @DeptId AND ud.EffectiveTo IS NULL
				                                               ORDER BY u.UserName
				                                               FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N''), 2000);
			END
			ELSE IF (@Result = 1 AND EXISTS (SELECT 1 FROM User_Department WHERE DepartmentId = @DeptId))
			BEGIN
				SET @Result = 0;
				SET @Reason = 25;
				SET @Detail = N'History';
			END

			IF (@Result = 1)
			BEGIN
				DELETE FROM Department WHERE DepartmentId = @DeptId;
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
			ROLLBACK TRANSACTION DepartmentDelete;

		-- MastersActingUser-Step66: the error is raised again with RAISERROR (no THROW)
		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, @Detail AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateSMTPMaster (replaced)
-------------------------------------------------------------------------------
GO

-------------------------------------------------------------------------------
-- spr_UpdateSMTPMaster (replaced; the step 30 text plus @EnableSsl)
-------------------------------------------------------------------------------
-- SMTP Configuration page, Update: saves the mail settings. Inserts the row when the table is empty
-- (SmtpDefault-Step30; before, an empty table saved nothing and the page still said "Successfully
-- updated."). With several rows every row is updated, as before. Parameter sizes unchanged: a From or
-- Bcc longer than 50 characters is cut (known item). An empty password is saved as empty (the page
-- protects a non-empty one).
-- SmtpTls-Step64 (step SP2): @EnableSsl, the check box "Use secure connection (STARTTLS)". NULL keeps the
-- stored value (a save from a build before SP2); a new row gets ISNULL(@EnableSsl, 0).
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of SMTP Configuration):
-- the table is locked first (TABLOCKX until COMMIT, as before), then the acting user is checked: refused unless an
-- active Admin (Reason 8 or 38); nothing is written. One row Result, Reason, ReasonDetail (before, no row).
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateSMTPMaster]
(
@SMTPServer VARCHAR(50),
@SMTPServerPort VARCHAR(50),
@UserName VARCHAR(50),
@Password VARCHAR(MAX),
@FromMailId VARCHAR(50),
@Bcc VARCHAR(50),
@EnableSsl BIT = NULL,
@ActingUserId INT   -- MastersActingUser-Step66
)
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of SMTP Configuration, one line (MastersActingUser-Step66)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Rows INT;
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

SET @Result = 0;
SET @Reason = 0;

BEGIN TRANSACTION;

	-- TABLOCKX until COMMIT: two saves at the same time on an empty table cannot both insert
	SELECT @Rows = COUNT(*) FROM SMTP_Master WITH (TABLOCKX, HOLDLOCK);

	-- MastersActingUser-Step66: the acting user, after the lock (fn_ActingUserRefusal: Reason 8 or 38)
	SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

	IF (@Reason = 0)
	BEGIN
		UPDATE SMTP_Master WITH (TABLOCKX) SET
		SMTPServer = @SMTPServer,
		SMTPServerPort = @SMTPServerPort,
		UserName = @UserName,
		Password = @Password,
		FromMailId = @FromMailId,
		Bcc = @Bcc,
		EnableSsl = ISNULL(@EnableSsl, EnableSsl);

		IF (@@ROWCOUNT = 0)
			INSERT INTO SMTP_Master (SMTPServer, SMTPServerPort, UserName, [Password], FromMailId, Bcc, EnableSsl)
			VALUES (@SMTPServer, @SMTPServerPort, @UserName, @Password, @FromMailId, @Bcc, ISNULL(@EnableSsl, 0));

		SET @Result = 1;
	END

COMMIT TRANSACTION;

SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Count INT;
SELECT @Count = COUNT(*)
FROM (VALUES ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'), ('spr_AddEditDesignation'),
             ('spr_DeleteDesignationByDesignationId'), ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'),
             ('spr_AddEditDecisionType'), ('spr_DeleteDecisionTypeByDecisionTypeId'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_UpdateSMTPMaster')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersActingUser-Step66%';

IF (@Count = 14)
    PRINT 'Step 66 installed (14 procedures).';
ELSE
    RAISERROR('Step 66 is not complete (%d of 14 procedures): check the messages above.', 16, 1, @Count);
GO

SET NOEXEC OFF;
GO

/* ============================================================================
   BMMS - Roll back step 66 (BMMS-Fix-MastersActingUser-Step66.sql, step SP3b3)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the text each of the 14 procedures had before step 66:
     spr_AddEditMember, spr_DeleteMemberByMemberId      step 6 (FK-Procedures)
     spr_AddEditCommittee                               step 55 (InactiveUsers)
     spr_DeleteCommitteeByCommitteeId,
     spr_DeleteCommitteeMemberByCommitteeMemberId,
     spr_DeleteDesignationByDesignationId,
     spr_DeleteSubjectTypeBySubjectTypeId,
     spr_DeleteDecisionTypeByDecisionTypeId             step 2 (Delete-Procedures)
     spr_AddEditCommitteeMember                         step 21 (MemberTypes)
     spr_DeleteDepartmentByDeptId                       step 39 (UserHistory)
     spr_UpdateSMTPMaster                               step 64 (SmtpTls)
     spr_AddEditDesignation, spr_AddEditSubjectType,
     spr_AddEditDecisionType                            the original database
                                                        text (no earlier
                                                        script; copied from
                                                        BMMS_Test, identical
                                                        on BMMS_Quality,
                                                        2026-12-10)
   Each text as it was installed, with two differences that do not change
   what the procedure does: line ends LF, and the dash in the step 2
   comments written as "-" (plain ASCII; the step 2 script has an em dash
   there, as Rollback 39 already did for the Department delete).
   fn_ActingUserRefusal belongs to step 65 and stays.

   Order: roll back the SP3b3 build FIRST (it calls the new parameters), then
   run this script, then BMMS-Check-InstalledSteps.sql (step 66 Missing).
   Safe to run again.

   It has no USE line: select the database in SSMS first. It stops if the
   current database name does not start with "BMMS", or when step 66 is not
   installed. Written for compatibility level 100. Plain ASCII, LF.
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
ELSE IF NOT EXISTS (SELECT 1 FROM sys.sql_modules WHERE definition LIKE '%MastersActingUser-Step66%')
BEGIN
    RAISERROR('Step 66 is not installed in "%s" (no object has the marker MastersActingUser-Step66). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO
-------------------------------------------------------------------------------
-- spr_AddEditMember (the step 6 text (BMMS-Fix-FK-Procedures.sql))
-------------------------------------------------------------------------------
GO

-- 1. Member - State_Id: "- Select -" (0) or blank is stored as NULL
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
BEGIN
	-- FK #5: no state selected
	IF (LTRIM(RTRIM(ISNULL(@State_Id, ''))) IN ('', '0'))
	BEGIN
		SET @State_Id = NULL;
	END

	IF (@Code = 'Save')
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

	END
	IF (@Code = 'Update')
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

		IF (@RelievingDate != '')
		BEGIN
			UPDATE Committee_Member SET
			CessationDate = @RelievingDate
			WHERE MemberId = @MemberId
			AND CessationDate = '';
		END

	END

END
GO

-------------------------------------------------------------------------------
-- spr_DeleteMemberByMemberId (the step 6 text (BMMS-Fix-FK-Procedures.sql))
-------------------------------------------------------------------------------
GO

-- 3. Member - referenced by Committee_Member, Meeting_Member and
--    Meeting (as chairman)
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteMemberByMemberId]
@MemberId INT
AS
DECLARE @Result INT;
DECLARE @CountRec INT;
BEGIN

	SET @Result = 0;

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
	BEGIN
		DELETE FROM Member WHERE MemberId = @MemberId;
	END

	SELECT @Result AS Result;

END
GO

-------------------------------------------------------------------------------
-- spr_AddEditCommittee (the step 55 text (BMMS-Fix-InactiveUsers-Step55.sql))
-------------------------------------------------------------------------------
GO

-- Committee - add / edit; the alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- DepartmentApprovers-Step53 (step UD1b): the CC and CU alerts no longer go to the Admin role.
-- InactiveUsers-Step55 (step IU1): the CC and CU alert rows are written for fn_FunctionalUsers (active, not the
-- system account, not the Admin role) other than the creator, the rule the Committee mail reads too
-- (spr_GetMeetingCommitteeMailId). The same users as the step 53 filter.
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
	DECLARE @alert_id INT 
	DECLARE @alert_type_id INT
	DECLARE @committee_id INT
	DECLARE @DepartmentId INT 
	DECLARE @SourceType VARCHAR(150)	
	DECLARE @DisplayText VARCHAR(150)	
BEGIN

SET @DepartmentId = (SELECT DepartmentId FROM Users WHERE UserId = @CreatedBy);

	IF (@Code = 'Save') 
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
		(SELECT @alert_id, fu.[UserId],0,1 FROM dbo.fn_FunctionalUsers() fu WHERE fu.UserId <> @CreatedBy)   -- InactiveUsers-Step55

	END
	IF (@Code = 'Update') 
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

		SET @SourceType = 'Committee'
		SET @DisplayText = 'Committee (' + @CommitteeCode + ')'		

		INSERT INTO Alert_Master
		(SourceType, DepartmentId, SourceTypeId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
		VALUES
		(@SourceType, 0, @CommitteeId, @DisplayText, 'CU', 3, @CommitteeId, @CreatedOn, @CreatedBy)
		
		SET @alert_id = @@identity

		INSERT INTO Alert_User_Map
		(AlertId, [UserId], ReadStatus, StatusId)
		(SELECT @alert_id, fu.[UserId],0,1 FROM dbo.fn_FunctionalUsers() fu WHERE fu.UserId <> @CreatedBy)   -- InactiveUsers-Step55
	END

END
GO

-------------------------------------------------------------------------------
-- spr_DeleteCommitteeByCommitteeId (the step 2 text (BMMS-Fix-Delete-Procedures.sql))
-------------------------------------------------------------------------------
GO
/* ============================================================================
   BMMS - Fix #3/#4: Add reference-integrity checks to 8 delete procedures
   ----------------------------------------------------------------------------
   These 8 procedures currently do an unconditional DELETE with no check at
   all (confirmed by reading the live schema export). This script brings them
   in line with the pattern already used correctly by
   spr_DeleteMemberByMemberId and spr_DeleteMeetingByMeetingId:
     - count referencing rows in each dependent table
     - only delete if every count is zero
     - return a Result flag (1 = deleted, 0 = blocked) via SELECT

   Run this against the BMMS database (not a copy with a different schema -
   it assumes the table/column names confirmed in the verified schema doc).
   Safe to re-run: each uses CREATE OR ALTER, so running twice just
   re-applies the same definition.
   ============================================================================ */

-- 1. Committee - referenced by Meeting and Committee_Member
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteCommitteeByCommitteeId]
@CommitteeId INT
AS
DECLARE @Result INT;
DECLARE @CountRec INT;
BEGIN
	SET @Result = 0;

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
	BEGIN
		DELETE FROM Committee WHERE CommitteeId = @CommitteeId;
	END

	SELECT @Result AS Result;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditCommitteeMember (the step 21 text (BMMS-Fix-MemberTypes-Step21.sql))
-------------------------------------------------------------------------------
GO

-- Committee_Member - add / edit; the type must be an active committee type, unless an edit keeps the
-- row's current type (Reason 13) (MemberTypes-Step21). NOCOUNT stays OFF: the build before step 21 reads
-- the row count of the insert / update.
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
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @OldMemberTypeId INT;
DECLARE @RowFound INT;
DECLARE @TypeScope CHAR(1);
DECLARE @TypeStatus INT;
DECLARE @TypeName VARCHAR(50);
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

		IF (ISNULL(@Code, '') NOT IN ('Save', 'Update') OR (@Code = 'Update' AND @RowFound = 0))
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
-- spr_DeleteCommitteeMemberByCommitteeMemberId (the step 2 text (BMMS-Fix-Delete-Procedures.sql))
-------------------------------------------------------------------------------
GO

-- 2. Committee_Member - checked against Attendance for the same
--    Committee+Member combination (no CommitteeMemberId FK exists anywhere,
--    so this is the closest real reference the schema actually has)
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteCommitteeMemberByCommitteeMemberId]
@CommitteeMemberId INT
AS
DECLARE @Result INT;
DECLARE @CountRec INT;
DECLARE @CommitteeId INT;
DECLARE @MemberId INT;
BEGIN
	SET @Result = 0;

	SELECT @CommitteeId = CommitteeId, @MemberId = MemberId
	FROM Committee_Member
	WHERE CommitteeMemberId = @CommitteeMemberId;

	SET @CountRec = (SELECT COUNT(*) FROM Attendance
	                 WHERE CommitteeId = @CommitteeId AND MemberId = @MemberId);

	IF (@CountRec <= 0)
	BEGIN
		SET @Result = 1;
	END

	IF (@Result = 1)
	BEGIN
		DELETE FROM Committee_Member WHERE CommitteeMemberId = @CommitteeMemberId;
	END

	SELECT @Result AS Result;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditDesignation (the original database text (no earlier script))
-------------------------------------------------------------------------------
GO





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
BEGIN
	IF (@Code = 'Save') 
	BEGIN
		INSERT INTO Designation
		(DesignationCode, DesignationName, 
			StatusId, CreatedOn, CreatedBy)
		VALUES
		(@DesignationCode, @DesignationName, 
			@StatusId, @CreatedOn, @CreatedBy);
		
	END
	IF (@Code = 'Update') 
	BEGIN
		UPDATE Designation SET
		DesignationCode = @DesignationCode,
		DesignationName = @DesignationName, 
		StatusId = @StatusId,
		UpdatedOn = @UpdatedOn, 
		UpdatedBy = @UpdatedBy
		WHERE
		DesignationId = @DesignationId;
	END

END
GO

-------------------------------------------------------------------------------
-- spr_DeleteDesignationByDesignationId (the step 2 text (BMMS-Fix-Delete-Procedures.sql))
-------------------------------------------------------------------------------
GO

-- 4. Designation - referenced by Users and Member
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteDesignationByDesignationId]
@DesignationId INT
AS
DECLARE @Result INT;
DECLARE @CountRec INT;
BEGIN
	SET @Result = 0;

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
	BEGIN
		DELETE FROM Designation WHERE DesignationId = @DesignationId;
	END

	SELECT @Result AS Result;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditSubjectType (the original database text (no earlier script))
-------------------------------------------------------------------------------
GO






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
BEGIN
	IF (@Code = 'Save') 
	BEGIN
		INSERT INTO Subject_Type
		(SubjectTypeCode, SubjectTypeName, OrderNo,
			StatusId, CreatedOn, CreatedBy)
		VALUES
		(@SubjectTypeCode, @SubjectTypeName, @OrderNo,
			@StatusId, @CreatedOn, @CreatedBy);
		
	END
	IF (@Code = 'Update') 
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
	END

END
GO

-------------------------------------------------------------------------------
-- spr_DeleteSubjectTypeBySubjectTypeId (the step 2 text (BMMS-Fix-Delete-Procedures.sql))
-------------------------------------------------------------------------------
GO

-- 6. Subject_Type - referenced by Agenda
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteSubjectTypeBySubjectTypeId]
@SubjectTypeId INT
AS
DECLARE @Result INT;
DECLARE @CountRec INT;
BEGIN
	SET @Result = 0;

	SET @CountRec = (SELECT COUNT(*) FROM Agenda WHERE SubjectTypeId = @SubjectTypeId);

	IF (@CountRec <= 0)
	BEGIN
		SET @Result = 1;
	END

	IF (@Result = 1)
	BEGIN
		DELETE FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId;
	END

	SELECT @Result AS Result;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditDecisionType (the original database text (no earlier script))
-------------------------------------------------------------------------------
GO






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
BEGIN
	IF (@Code = 'Save') 
	BEGIN
		INSERT INTO Decision_Type
		(DecisionTypeCode, DecisionTypeName, 
			StatusId, CreatedOn, CreatedBy)
		VALUES
		(@DecisionTypeCode, @DecisionTypeName, 
			@StatusId, @CreatedOn, @CreatedBy);
		
	END
	IF (@Code = 'Update') 
	BEGIN
		UPDATE Decision_Type SET
		DecisionTypeCode = @DecisionTypeCode,
		DecisionTypeName = @DecisionTypeName, 
		StatusId = @StatusId,
		UpdatedOn = @UpdatedOn, 
		UpdatedBy = @UpdatedBy
		WHERE
		DecisionTypeId = @DecisionTypeId;
	END

END
GO

-------------------------------------------------------------------------------
-- spr_DeleteDecisionTypeByDecisionTypeId (the step 2 text (BMMS-Fix-Delete-Procedures.sql))
-------------------------------------------------------------------------------
GO

-- 7. Decision_Type - referenced by Minutes
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteDecisionTypeByDecisionTypeId]
@DecisionTypeId INT
AS
DECLARE @Result INT;
DECLARE @CountRec INT;
BEGIN
	SET @Result = 0;

	SET @CountRec = (SELECT COUNT(*) FROM Minutes WHERE DecisionTypeId = @DecisionTypeId);

	IF (@CountRec <= 0)
	BEGIN
		SET @Result = 1;
	END

	IF (@Result = 1)
	BEGIN
		DELETE FROM Decision_Type WHERE DecisionTypeId = @DecisionTypeId;
	END

	SELECT @Result AS Result;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteDepartmentByDeptId (the step 39 text (BMMS-Fix-UserHistory-Step39.sql))
-------------------------------------------------------------------------------
GO

-------------------------------------------------------------------------------
-- Department - delete, referenced by Agenda and Users (step 2); UserHistory-Step39: also refused
-- while a user has an open mapping to it (Reason 25, 'Mapped:<names>') or when only closed mappings
-- exist (Reason 25, 'History'). Result as before; Reason and ReasonDetail added after it
-- (Reason 5 = used by agenda items or users, as before).
-------------------------------------------------------------------------------
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteDepartmentByDeptId]
@DeptId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @CountRec INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = N'';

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

	SELECT @Result AS Result, @Reason AS Reason, @Detail AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateSMTPMaster (the step 64 text (BMMS-Fix-SmtpTls-Step64.sql))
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
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateSMTPMaster]
(
@SMTPServer VARCHAR(50),
@SMTPServerPort VARCHAR(50),
@UserName VARCHAR(50),
@Password VARCHAR(MAX),
@FromMailId VARCHAR(50),
@Bcc VARCHAR(50),
@EnableSsl BIT = NULL
)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

	-- TABLOCKX until COMMIT: two saves at the same time on an empty table cannot both insert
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

COMMIT TRANSACTION;

END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Left INT;
SELECT @Left = COUNT(*)
FROM (VALUES ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'), ('spr_AddEditDesignation'),
             ('spr_DeleteDesignationByDesignationId'), ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'),
             ('spr_AddEditDecisionType'), ('spr_DeleteDecisionTypeByDecisionTypeId'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_UpdateSMTPMaster')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersActingUser-Step66%'
   OR OBJECT_ID('dbo.' + o.Name) IS NULL;

IF (@Left = 0)
    PRINT 'Step 66 rolled back: the 14 procedures have their earlier text. Run BMMS-Check-InstalledSteps.sql (step 66 Missing).';
ELSE
    RAISERROR('Step 66 is not fully rolled back (%d of 14 procedures): check the messages above.', 16, 1, @Left);
GO

SET NOEXEC OFF;
GO
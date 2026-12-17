/* ============================================================================
   BMMS - Rollback of step 72 (step SX8, master print order, Member Type
   code, backup folder setting)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the text each of the 8 procedures had at step 71, before
   BMMS-Fix-MasterOrder-Step72.sql replaced it:
     step 56 text (BMMS-Fix-GovernanceLog-Step56.sql)
                spr_AddEditDepartment
     step 66 text (BMMS-Fix-MastersActingUser-Step66.sql)
                spr_AddEditSubjectType, spr_DeleteDepartmentByDeptId,
                spr_DeleteSubjectTypeBySubjectTypeId
     step 57 text (BMMS-Fix-DatabaseLocal-Step57.sql)
                spr_AddEditMemberType
     step 40 text (BMMS-Fix-RoleAccess-Step40.sql)
                spr_DeleteMemberTypeByMemberTypeId
     step 21 text (BMMS-Fix-MemberTypes-Step21.sql)
                spr_GetMemberType
     baseline text (no earlier script creates it)
                spr_GetNextMemberTypeCode

   and, in the same transaction:
     the order numbers   every Department, Subject_Type and Member_Type row
                         that is in dbo.Step72_Order_Keep AND still exists gets
                         back the number it had before step 72 (duplicates,
                         gaps and empty numbers included, as they were).
                         A row ADDED while step 72 was installed is not in the
                         keep table: it keeps the number step 72 gave it,
                         which may then repeat an old number. A row DELETED
                         while step 72 was installed stays deleted.
     dropped             dbo.Step72_Order_Keep, spr_MoveDepartment,
                         spr_MoveSubjectType, spr_MoveMemberType,
                         spr_SetBackupFolder, spr_GetBackupFolderSeen,
                         fn_NextMemberTypeCode.
     App_Setting         the row BackupFolder is deleted (a folder saved there
                         is lost; write it into the Web.config BackupFolder
                         key if it is still wanted). The Audit_Trail_Master
                         and Governance_Change_Log rows of its changes stay.
   Member types added while step 72 was installed keep their generated codes
   (MT001 ...).

   The texts are in this file, read from BMMS_Test at step 71 on 2026-12-13.
   Each is put back with ALTER PROCEDURE, which keeps the permissions and
   stores the text as before (SQL Server stores an ALTER as CREATE). The
   file is LF and has no trailing spaces: the script turns each ~s~ and ~t~
   back into the space or tab that ended a line, each LF back into CR LF for
   a text that was stored with CR LF (column Crlf), then checks the SHA-1 of
   every text put back. The SHA-1 is taken as in the Fix script: CR, the
   spaces and tabs at the end of every line and the blank lines at the end
   of the text removed. A text that step 72 did not change is left as it is.

   Put back the step 71 site (the SX7 build) FIRST: the SX8 pages call the
   procedures this script drops, and the SX7 pages type the Display Order.

   It stops, changing nothing, when none of the 8 carries the step 72 marker
   (step 72 is not installed, or it was already rolled back), or when one of
   the 8 neither carries the step 72 marker nor is at its step 71 text. All
   changes are made in one transaction.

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
-- #Bmms72_TextHash (a temporary procedure of this window only; dropped at the end): the SHA-1 of a procedure's text
-- after CR is removed, the spaces and tabs at the end of every line are removed and the blank lines and whitespace
-- at the end of the text are removed (the rule for every SX batch: a BACPAC deploy to Azure drops the blank lines
-- after END). The text is hashed in pieces of 4,000 characters and the piece hashes are hashed again, so it also
-- runs where HASHBYTES takes no more than 8,000 bytes. 'missing' when the procedure does not exist.
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#Bmms72_TextHash') IS NOT NULL DROP PROCEDURE #Bmms72_TextHash;
GO
CREATE PROCEDURE #Bmms72_TextHash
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
-- The step 71 texts (LF, a line-ending space written as ~s~, a line-ending tab as ~t~)
-------------------------------------------------------------------------------
-- spr_AddEditDepartment (step 56 text), SHA-1 0xBF15FE31387086E6BEC770E3053A92CD3FC3C4A7
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_AddEditDepartment', '0xBF15FE31387086E6BEC770E3053A92CD3FC3C4A7', 0, N'
-------------------------------------------------------------------------------
-- Department - add / edit (GovernanceLog-Step56, step GM1a; the baseline text had no check and no transaction)
-------------------------------------------------------------------------------
-- Only an active Admin (Department Master is an Admin page since step RA1a): @ActingUserId missing, 0 or inactive
-- Reason 8, any other role Reason 4; checked before anything is changed. @ActingUserId is optional for the call
-- shape only: an older build that does not pass it gets Reason 8 and nothing is saved. One transaction. An Update
-- that changes the status (StatusId 1 active, anything else inactive) writes one row to Governance_Change_Log
-- (ChangeType ''KA'' activated or ''KD'' deactivated) in the same transaction; a new department and an Update that
-- keeps the status write none. An Update of a department that does not exist, or another @Code: Reason 3, nothing
-- saved. @CreatedBy and @UpdatedBy are stored as before. One row Result, Reason, ReasonDetail
-- (also in @Result and @Reason).
CREATE   PROCEDURE [dbo].[spr_AddEditDepartment]
@Code VARCHAR(50),
@DepartmentId INT,
@DepartmentCode VARCHAR(10),
@DepartmentName VARCHAR(50),
@OrderNo INT,
@StatusId INT,
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@ActingUserId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @OldStatus INT;
DECLARE @Found INT;
DECLARE @ErrMsg NVARCHAR(2048);
DECLARE @WasActive INT;
DECLARE @IsActive INT;
DECLARE @ChangeType CHAR(2);
DECLARE @OldText NVARCHAR(20);
DECLARE @NewText NVARCHAR(20);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = N'''';

	SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

	IF (ISNULL(@ActingUserId, 0) = 0 OR @ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole <> ''admin'')
		SET @Reason = 4;
	ELSE IF (ISNULL(@Code, '''') NOT IN (''Save'', ''Update''))
	BEGIN
		SET @Reason = 3;
		SET @Detail = N''Code'';
	END

	IF (@Reason = 0)
	BEGIN
		IF (@@TRANCOUNT = 0)
			SET @OwnTransaction = 1;
		ELSE
			SET @OwnTransaction = 0;

		BEGIN TRY
			IF (@OwnTransaction = 1)
				BEGIN TRANSACTION;
			ELSE
				SAVE TRANSACTION DepartmentSave;

			IF (@Code = ''Save'')
			BEGIN
				INSERT INTO Department
				(DepartmentCode, DepartmentName, OrderNo,
					StatusId, CreatedOn, CreatedBy)
				VALUES
				(@DepartmentCode, @DepartmentName, @OrderNo,
					@StatusId, @CreatedOn, @CreatedBy);

				SET @Result = 1;
			END
			ELSE
			BEGIN
				SET @Found = 0;
				SELECT @Found = 1, @OldStatus = StatusId FROM Department WITH (UPDLOCK, HOLDLOCK) WHERE DepartmentId = @DepartmentId;

				IF (@Found = 0)
				BEGIN
					SET @Reason = 3;
					SET @Detail = N''NotFound'';
				END
				ELSE
				BEGIN
					UPDATE Department SET
					DepartmentCode = @DepartmentCode,
					DepartmentName = @DepartmentName,
					OrderNo = @OrderNo,
					StatusId = @StatusId,
					UpdatedOn = @UpdatedOn,
					UpdatedBy = @UpdatedBy
					WHERE
					DepartmentId = @DepartmentId;

					SET @Result = 1;

					-- The status in the governance change log, only when it changes between active and inactive
					SET @WasActive = CASE WHEN ISNULL(@OldStatus, 0) = 1 THEN 1 ELSE 0 END;
					SET @IsActive = CASE WHEN ISNULL(@StatusId, 0) = 1 THEN 1 ELSE 0 END;

					IF (@WasActive <> @IsActive)
					BEGIN
						SET @ChangeType = CASE WHEN @IsActive = 1 THEN ''KA'' ELSE ''KD'' END;
						SET @OldText = CASE WHEN @WasActive = 1 THEN N''Active'' ELSE N''Inactive'' END;
						SET @NewText = CASE WHEN @IsActive = 1 THEN N''Active'' ELSE N''Inactive'' END;

						EXEC dbo.spr_WriteGovernanceChange @ActingUserId = @ActingUserId, @Source = ''spr_AddEditDepartment'',
						     @ChangeType = @ChangeType, @DepartmentId = @DepartmentId, @OldId = @WasActive, @NewId = @IsActive,
						     @OldValue = @OldText, @NewValue = @NewText;
					END
				END
			END

			IF (@OwnTransaction = 1)
				COMMIT TRANSACTION;
		END TRY
		BEGIN CATCH
			SET @ErrMsg = ERROR_MESSAGE();
			SET @Result = 0;

			IF (@OwnTransaction = 1)
			BEGIN
				IF (@@TRANCOUNT > 0)
					ROLLBACK TRANSACTION;
			END
			ELSE IF (XACT_STATE() = 1)
				ROLLBACK TRANSACTION DepartmentSave;

			RAISERROR(''%s'', 16, 1, @ErrMsg);
			RETURN;
		END CATCH
	END

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
');
GO

-- spr_AddEditSubjectType (step 66 text), SHA-1 0xA28A654BCD32B03032513482F02B26B0166398CB
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_AddEditSubjectType', '0xA28A654BCD32B03032513482F02B26B0166398CB', 0, N'
-- Subject_Type - add / edit.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of the Subject Type page: refused unless an active Admin (Reason 8 or 38); nothing is written. One transaction; one
-- row Result, Reason, ReasonDetail (before, no row).
CREATE   PROCEDURE [dbo].[spr_AddEditSubjectType]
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
DECLARE @AllowedRoles VARCHAR(100) = ''admin'';   -- the roles of the Subject Type page, one line (MastersActingUser-Step66)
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
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(CASE WHEN @Code = ''Update'' THEN @UpdatedBy ELSE @CreatedBy END, @AllowedRoles));

		IF (@Reason = 0 AND @Code = ''Save'')
		BEGIN
			INSERT INTO Subject_Type
			(SubjectTypeCode, SubjectTypeName, OrderNo,
				StatusId, CreatedOn, CreatedBy)
			VALUES
			(@SubjectTypeCode, @SubjectTypeName, @OrderNo,
				@StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = ''Update'')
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
		RAISERROR(''%s'', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'''' AS NVARCHAR(2000)) AS ReasonDetail;
END
');
GO

-- spr_AddEditMemberType (step 57 text), SHA-1 0x784AECC0D177EE230E26D29CA0EF1DA18625B81A
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_AddEditMemberType', '0x784AECC0D177EE230E26D29CA0EF1DA18625B81A', 0, N'
-- Member type - add / edit; an active Admin; a reserved type cannot be edited (MemberTypes-Step21;
-- RoleAccess-Step40: Admin only since step RA1a, the error re-raised with RAISERROR)
-- @CreatedOn, @CreatedBy, @UpdatedOn and @UpdatedBy are kept for the older build and not used:
-- the acting user and the server time are stored. Code and name are trimmed.
CREATE   PROCEDURE [dbo].[spr_AddEditMemberType]
@Code VARCHAR(50),
@MemberTypeId INT,
@MemberTypeCode NVARCHAR(400),
@MemberTypeName NVARCHAR(400),
@StatusId INT,
@CreatedOn DATETIME = NULL,
@CreatedBy INT = NULL,
@UpdatedOn DATETIME = NULL,
@UpdatedBy INT = NULL,
@MemberScope VARCHAR(10) = NULL,
@DisplayOrder INT = NULL,
@ActingUserId INT = NULL
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @ErrMsg NVARCHAR(2048);
DECLARE @NewCode NVARCHAR(400);
DECLARE @NewName NVARCHAR(400);
DECLARE @Scope VARCHAR(10);
DECLARE @Exists INT;
DECLARE @OldReserved BIT;
DECLARE @OldScope CHAR(1);
DECLARE @CmCount INT;
DECLARE @MmCount INT;
DECLARE @Ctrl TABLE (Ch NCHAR(1));
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '''';
	SET @NewCode = LTRIM(RTRIM(ISNULL(@MemberTypeCode, '''')));
	SET @NewName = LTRIM(RTRIM(ISNULL(@MemberTypeName, '''')));
	SET @Scope = UPPER(LTRIM(RTRIM(ISNULL(@MemberScope, ''''))));

	-- Control characters 0 to 31 and 127
	-- DatabaseLocal-Step57: the numbers 0 to 255 are made here; no other database is read
	;WITH d (n) AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),
	                (13),(14),(15)) v (n)),
	      num (number) AS (SELECT a.n * 16 + b.n FROM d a CROSS JOIN d b)
	INSERT INTO @Ctrl (Ch)
	SELECT NCHAR(number) FROM num WHERE number BETWEEN 0 AND 31 OR number = 127;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MemberTypeSave;

		SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
		                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

		IF (@ActingRole IS NULL)
			SET @Reason = 8;
		ELSE IF (@ActingRole <> ''admin'')
			SET @Reason = 4;
		ELSE IF (ISNULL(@Code, '''') NOT IN (''Save'', ''Update''))
		BEGIN
			SET @Reason = 3;
			SET @Detail = ''Code'';
		END
		ELSE
		BEGIN
			-- Every row is locked, so two saves of the same code or name run one after the other
			SET @Exists = (SELECT COUNT(*) FROM Member_Type WITH (UPDLOCK, HOLDLOCK));

			IF (@Code = ''Update'')
			BEGIN
				SELECT @OldReserved = IsReserved, @OldScope = MemberScope
				FROM Member_Type WHERE MemberTypeId = @MemberTypeId;

				IF (@OldScope IS NULL)
				BEGIN
					SET @Reason = 3;
					SET @Detail = ''NotFound'';
				END
				ELSE IF (@OldReserved = 1)
					SET @Reason = 7;
			END

			IF (@Reason = 0)
			BEGIN
				SET @Detail =
					CASE
					WHEN @NewCode = '''' OR LEN(@NewCode) > 50
					  OR EXISTS (SELECT 1 FROM @Ctrl c WHERE CHARINDEX(c.Ch, @NewCode COLLATE Latin1_General_BIN) > 0)
					  -- characters the database code page cannot hold come back changed
					  OR CAST(CAST(@NewCode AS VARCHAR(400)) AS NVARCHAR(400)) COLLATE Latin1_General_BIN <> @NewCode COLLATE Latin1_General_BIN
						THEN ''MemberTypeCode''
					WHEN @NewName = '''' OR LEN(@NewName) > 50
					  OR EXISTS (SELECT 1 FROM @Ctrl c WHERE CHARINDEX(c.Ch, @NewName COLLATE Latin1_General_BIN) > 0)
					  OR CAST(CAST(@NewName AS VARCHAR(400)) AS NVARCHAR(400)) COLLATE Latin1_General_BIN <> @NewName COLLATE Latin1_General_BIN
						THEN ''MemberTypeName''
					WHEN @Scope NOT IN (''C'', ''M'')
						THEN ''MemberScope''
					WHEN ISNULL(@DisplayOrder, 0) NOT BETWEEN 0 AND 9999
						THEN ''DisplayOrder''
					WHEN ISNULL(@StatusId, -1) NOT IN (0, 1)
						THEN ''StatusId''
					WHEN EXISTS (SELECT 1 FROM Member_Type WHERE LTRIM(RTRIM(MemberTypeCode)) = @NewCode
					             AND (@Code = ''Save'' OR MemberTypeId <> @MemberTypeId))
						THEN ''DuplicateCode''
					WHEN EXISTS (SELECT 1 FROM Member_Type WHERE LTRIM(RTRIM(MemberTypeName)) = @NewName
					             AND (@Code = ''Save'' OR MemberTypeId <> @MemberTypeId))
						THEN ''DuplicateName''
					ELSE '''' END;

				IF (@Detail <> '''')
					SET @Reason = 3;
			END

			IF (@Reason = 0 AND @Code = ''Update'' AND @OldScope <> @Scope)
			BEGIN
				-- A type in use keeps its scope: its rows would be on the wrong page
				SET @CmCount = (SELECT COUNT(*) FROM Committee_Member WITH (HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);
				SET @MmCount = (SELECT COUNT(*) FROM Meeting_Member WITH (HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);
				IF (@CmCount + @MmCount > 0)
				BEGIN
					SET @Reason = 5;
					SET @Detail = CAST(@CmCount AS VARCHAR(12)) + '' committee, '' + CAST(@MmCount AS VARCHAR(12)) + '' meeting'';
				END
			END

			IF (@Reason = 0 AND @Code = ''Save'')
			BEGIN
				INSERT INTO Member_Type
				(MemberTypeCode, MemberTypeName, StatusId, IsDelete, MemberScope, DisplayOrder, IsReserved,
					CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
				VALUES
				(CAST(@NewCode AS VARCHAR(50)), CAST(@NewName AS VARCHAR(50)), @StatusId, 0, @Scope, ISNULL(@DisplayOrder, 0), 0,
					GETDATE(), @ActingUserId, GETDATE(), @ActingUserId);
				SET @Result = 1;
			END
			ELSE IF (@Reason = 0 AND @Code = ''Update'')
			BEGIN
				UPDATE Member_Type SET
				MemberTypeCode = CAST(@NewCode AS VARCHAR(50)),
				MemberTypeName = CAST(@NewName AS VARCHAR(50)),
				StatusId = @StatusId,
				MemberScope = @Scope,
				DisplayOrder = ISNULL(@DisplayOrder, 0),
				UpdatedOn = GETDATE(),
				UpdatedBy = @ActingUserId
				WHERE MemberTypeId = @MemberTypeId AND IsReserved = 0;
				SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;
			END
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		SET @ErrMsg = ERROR_MESSAGE();

		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MemberTypeSave;

		RAISERROR(''%s'', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
');
GO

-- spr_DeleteDepartmentByDeptId (step 66 text), SHA-1 0x0746252D0080147BE9EE0A39314BBE8211BC6B32
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_DeleteDepartmentByDeptId', '0x0746252D0080147BE9EE0A39314BBE8211BC6B32', 0, N'
-------------------------------------------------------------------------------
-- Department - delete, referenced by Agenda and Users (step 2); UserHistory-Step39: also refused
-- while a user has an open mapping to it (Reason 25, ''Mapped:<names>'') or when only closed mappings
-- exist (Reason 25, ''History''). Result as before; Reason and ReasonDetail added after it
-- (Reason 5 = used by agenda items or users, as before).
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of the Department page):
-- refused first unless an active Admin (Reason 8 or 38); nothing is deleted. One transaction; the department row is
-- locked first.
-------------------------------------------------------------------------------
CREATE   PROCEDURE [dbo].[spr_DeleteDepartmentByDeptId]
@DeptId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = ''admin'';   -- the roles of the Department page, one line (MastersActingUser-Step66)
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
	SET @Detail = N'''';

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
				SET @Detail = LEFT(N''Mapped:'' + ISNULL(STUFF((SELECT N'', '' + CAST(u.UserName AS NVARCHAR(100))
				                                               FROM User_Department ud JOIN Users u ON u.UserId = ud.UserId
				                                               WHERE ud.DepartmentId = @DeptId AND ud.EffectiveTo IS NULL
				                                               ORDER BY u.UserName
				                                               FOR XML PATH(''''), TYPE).value(''.'', ''NVARCHAR(2000)''), 1, 2, N''''), N''''), 2000);
			END
			ELSE IF (@Result = 1 AND EXISTS (SELECT 1 FROM User_Department WHERE DepartmentId = @DeptId))
			BEGIN
				SET @Result = 0;
				SET @Reason = 25;
				SET @Detail = N''History'';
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
		RAISERROR(''%s'', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, @Detail AS ReasonDetail;
END
');
GO

-- spr_DeleteSubjectTypeBySubjectTypeId (step 66 text), SHA-1 0xEF23610A6897A4D56B46999CCA7064A659FFC1B9
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_DeleteSubjectTypeBySubjectTypeId', '0xEF23610A6897A4D56B46999CCA7064A659FFC1B9', 0, N'
-- 6. Subject_Type - referenced by Agenda (step 2)
-- MastersActingUser-Step66 (step SP3b3): @ActingUserId (new, no default; the session user of the Subject Type page):
-- refused first unless an active Admin (Reason 8 or 38); nothing is deleted. The row is locked first; a subject type
-- still in use is refused with Reason 21 (Result 0, as before).
CREATE   PROCEDURE [dbo].[spr_DeleteSubjectTypeBySubjectTypeId]
@SubjectTypeId INT,
@ActingUserId INT   -- MastersActingUser-Step66
AS
DECLARE @AllowedRoles VARCHAR(100) = ''admin'';   -- the roles of the Subject Type page, one line (MastersActingUser-Step66)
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
		RAISERROR(''%s'', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'''' AS NVARCHAR(2000)) AS ReasonDetail;
END
');
GO

-- spr_DeleteMemberTypeByMemberTypeId (step 40 text), SHA-1 0xF42F47FEE6D27051E903FD9787D20BC7ACAA6F6E
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_DeleteMemberTypeByMemberTypeId', '0xF42F47FEE6D27051E903FD9787D20BC7ACAA6F6E', 0, N'
-- 5. Member_Type - referenced by Committee_Member and Meeting_Member
-- Delete: an active Admin; not a reserved type, not a type in use (MemberTypes-Step21;
-- RoleAccess-Step40: Admin only since step RA1a, the error re-raised with RAISERROR)
CREATE   PROCEDURE [dbo].[spr_DeleteMemberTypeByMemberTypeId]
@MemberTypeId INT,
@ActingUserId INT = NULL
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @ErrMsg NVARCHAR(2048);
DECLARE @Reserved BIT;
DECLARE @CmCount INT;
DECLARE @MmCount INT;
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
			SAVE TRANSACTION MemberTypeDelete;

		SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
		                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

		IF (@ActingRole IS NULL)
			SET @Reason = 8;
		ELSE IF (@ActingRole <> ''admin'')
			SET @Reason = 4;
		ELSE
		BEGIN
			SET @Reserved = (SELECT IsReserved FROM Member_Type WITH (UPDLOCK, HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);

			IF (@Reserved IS NULL)
			BEGIN
				SET @Reason = 3;
				SET @Detail = ''NotFound'';
			END
			ELSE IF (@Reserved = 1)
				SET @Reason = 7;
			ELSE
			BEGIN
				SET @CmCount = (SELECT COUNT(*) FROM Committee_Member WITH (HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);
				SET @MmCount = (SELECT COUNT(*) FROM Meeting_Member WITH (HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);

				IF (@CmCount + @MmCount > 0)
				BEGIN
					SET @Reason = 5;
					SET @Detail = CAST(@CmCount AS VARCHAR(12)) + '' committee, '' + CAST(@MmCount AS VARCHAR(12)) + '' meeting'';
				END
				ELSE
				BEGIN
					DELETE FROM Member_Type WHERE MemberTypeId = @MemberTypeId AND IsReserved = 0;
					SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;
				END
			END
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		SET @ErrMsg = ERROR_MESSAGE();

		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MemberTypeDelete;

		RAISERROR(''%s'', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
');
GO

-- spr_GetMemberType (step 21 text), SHA-1 0xCDA2A3F3DADAD0036DFE12A16E82FB0897990A86
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetMemberType', '0xCDA2A3F3DADAD0036DFE12A16E82FB0897990A86', 0, N'
-------------------------------------------------------------------------------
-- Procedures
-------------------------------------------------------------------------------

-- Member types for the Member Type Master; @StatusId -1 = all (MemberTypes-Step21)
CREATE   PROCEDURE [dbo].[spr_GetMemberType]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	mt.MemberTypeId, mt.MemberTypeCode, mt.MemberTypeName,
	mt.StatusId,
	(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = mt.StatusId
		AND MainCode = ''Status'') AS StatusName,
	mt.MemberScope,
	CASE mt.MemberScope WHEN ''M'' THEN ''Meeting'' ELSE ''Committee'' END AS ScopeName,
	ISNULL(mt.DisplayOrder, 0) AS DisplayOrder,
	CAST(mt.IsReserved AS INT) AS IsReserved,
	u.CommitteeUseCount, u.MeetingUseCount,
	CASE WHEN mt.IsReserved = 1 THEN 0 ELSE 1 END AS CanEdit,
	CASE WHEN mt.IsReserved = 0 AND u.CommitteeUseCount = 0 AND u.MeetingUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
	FROM Member_Type mt
	CROSS APPLY (SELECT
		(SELECT COUNT(*) FROM Committee_Member cm WHERE cm.MemberTypeId = mt.MemberTypeId) AS CommitteeUseCount,
		(SELECT COUNT(*) FROM Meeting_Member mm WHERE mm.MemberTypeId = mt.MemberTypeId) AS MeetingUseCount) u
	WHERE @StatusId = -1 OR mt.StatusId = @StatusId
	ORDER BY mt.MemberScope, ISNULL(mt.DisplayOrder, 0), mt.MemberTypeName;
END
');
GO

-- spr_GetNextMemberTypeCode (baseline text), SHA-1 0x6FB8ACA6D2C33A10CAFC4942CC3FB551E26F1BCA
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetNextMemberTypeCode', '0x6FB8ACA6D2C33A10CAFC4942CC3FB551E26F1BCA', 1, N'






CREATE PROCEDURE [dbo].[spr_GetNextMemberTypeCode]
AS
BEGIN
DECLARE @NextMemberTypeCode AS VARCHAR(50);
DECLARE @MemberTypeCode AS INT;

	SET @NextMemberTypeCode = (SELECT MAX(MemberTypeCode) FROM Member_Type);

	SET @MemberTypeCode = SUBSTRING(ISNULL(@NextMemberTypeCode,0),3,5);
	SET @MemberTypeCode = @MemberTypeCode + 1;

	IF (@MemberTypeCode <= 0)
	BEGIN~s~
		SET @NextMemberTypeCode = ''MT001'';
	END

	IF (@MemberTypeCode >= 1 AND @MemberTypeCode <= 9)
	BEGIN~s~
		SET @NextMemberTypeCode = ''MT00'' + CONVERT(VARCHAR(50),@MemberTypeCode);
	END

	IF (@MemberTypeCode >= 10 AND @MemberTypeCode <= 99)
	BEGIN~s~
		SET @NextMemberTypeCode = ''MT0'' + CONVERT(VARCHAR(50),@MemberTypeCode);
	END

	IF (@MemberTypeCode >= 100 AND @MemberTypeCode <= 999)
	BEGIN~s~
		SET @NextMemberTypeCode = ''MT'' + CONVERT(VARCHAR(50),@MemberTypeCode);
	END

	SELECT @NextMemberTypeCode AS NextMemberTypeCode;
END









');
GO


-------------------------------------------------------------------------------
-- Checks, then the rollback in one transaction
-------------------------------------------------------------------------------
DECLARE @Bad NVARCHAR(2000), @Name SYSNAME, @Def NVARCHAR(MAX), @Crlf INT, @At INT, @Head INT, @Got VARCHAR(42);
DECLARE @Restored INT = 0, @Wrong NVARCHAR(2000), @Db SYSNAME = DB_NAME(), @BaseCount INT, @Marked INT;
DECLARE @D INT = 0, @S INT = 0, @M INT = 0, @Keep INT = 0, @Lock INT;

-- The SHA-1 of each text as it is now
DECLARE NowCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM #Base;
OPEN NowCursor;
FETCH NEXT FROM NowCursor INTO @Name;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    EXEC #Bmms72_TextHash @Name, @Got OUTPUT;
    UPDATE #Base SET Now = @Got WHERE Name = @Name;
    FETCH NEXT FROM NowCursor INTO @Name;
END
CLOSE NowCursor;
DEALLOCATE NowCursor;

SELECT @Bad = ISNULL(@Bad + ', ', '') + b.Name
FROM #Base b
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%MasterOrder-Step72%'
  AND ISNULL(b.Now, 'missing') <> b.Hash;

SET @BaseCount = (SELECT COUNT(*) FROM #Base);
SET @Marked = (SELECT COUNT(*) FROM #Base b
               WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') LIKE '%MasterOrder-Step72%');

IF (@BaseCount <> 8)
BEGIN
    RAISERROR('The step 71 texts of this file are not complete (%d of 8). Nothing was changed.', 16, 1, @BaseCount);
END
ELSE IF (@Bad IS NOT NULL)
BEGIN
    RAISERROR('These procedures neither carry the step 72 marker nor are at their step 71 text in "%s": %s. Nothing was changed.', 16, 1, @Db, @Bad);
END
ELSE IF (@Marked = 0)
BEGIN
    RAISERROR('Step 72 is not installed in "%s" (no procedure carries the marker MasterOrder-Step72): it was not installed or was already rolled back. Nothing was changed.', 16, 1, @Db);
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        -- The three tables are locked for the whole transaction
        SET @Lock = (SELECT COUNT(*) FROM dbo.Department WITH (TABLOCKX, HOLDLOCK));
        SET @Lock = (SELECT COUNT(*) FROM dbo.Subject_Type WITH (TABLOCKX, HOLDLOCK));
        SET @Lock = (SELECT COUNT(*) FROM dbo.Member_Type WITH (TABLOCKX, HOLDLOCK));

        DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT Name, Def, Crlf FROM #Base
            WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + Name)), '') LIKE '%MasterOrder-Step72%'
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
                OR SUBSTRING(@Def, @At, 6) COLLATE Latin1_General_BIN2 <> N'CREATE'
                OR LTRIM(REPLACE(REPLACE(REPLACE(SUBSTRING(@Def, @At + 6, @Head - @At - 6), NCHAR(9), N' '), NCHAR(13), N' '), NCHAR(10), N' ')) <> N'')
                RAISERROR('The step 71 text of %s has no CREATE PROCEDURE [dbo].[name].', 16, 1, @Name);
            SET @Def = STUFF(@Def, @At, 6, N'ALTER');
            EXEC sp_executesql @Def;
            SET @Restored = @Restored + 1;
            FETCH NEXT FROM BaseCursor INTO @Name, @Def, @Crlf;
        END
        CLOSE BaseCursor;
        DEALLOCATE BaseCursor;

        -- Every text the step 71 text (SHA-1), or nothing is kept
        DECLARE CheckCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM #Base;
        OPEN CheckCursor;
        FETCH NEXT FROM CheckCursor INTO @Name;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            EXEC #Bmms72_TextHash @Name, @Got OUTPUT;
            IF NOT EXISTS (SELECT 1 FROM #Base WHERE Name = @Name AND Hash = @Got)
                SET @Wrong = ISNULL(@Wrong + ', ', '') + @Name;
            FETCH NEXT FROM CheckCursor INTO @Name;
        END
        CLOSE CheckCursor;
        DEALLOCATE CheckCursor;

        IF (@Wrong IS NOT NULL)
            RAISERROR('Not identical to the step 71 text after the rollback: %s.', 16, 1, @Wrong);

        -- The order numbers as they were, for the rows that are in the keep table and still exist
        IF (OBJECT_ID('dbo.Step72_Order_Keep') IS NOT NULL)
        BEGIN
            SET @Keep = 1;

            UPDATE d SET OrderNo = k.OldOrder
            FROM dbo.Department d JOIN dbo.Step72_Order_Keep k ON k.TableName = 'Department' AND k.RowId = d.DepartmentId
            WHERE ISNULL(d.OrderNo, -2147483648) <> ISNULL(k.OldOrder, -2147483648);
            SET @D = @@ROWCOUNT;

            UPDATE s SET OrderNo = k.OldOrder
            FROM dbo.Subject_Type s JOIN dbo.Step72_Order_Keep k ON k.TableName = 'Subject_Type' AND k.RowId = s.SubjectTypeId
            WHERE ISNULL(s.OrderNo, -2147483648) <> ISNULL(k.OldOrder, -2147483648);
            SET @S = @@ROWCOUNT;

            UPDATE m SET DisplayOrder = k.OldOrder
            FROM dbo.Member_Type m JOIN dbo.Step72_Order_Keep k ON k.TableName = 'Member_Type' AND k.RowId = m.MemberTypeId
            WHERE ISNULL(m.DisplayOrder, -2147483648) <> ISNULL(k.OldOrder, -2147483648);
            SET @M = @@ROWCOUNT;

            DROP TABLE dbo.Step72_Order_Keep;
        END

        -- The objects step 72 added
        IF OBJECT_ID('dbo.spr_MoveDepartment') IS NOT NULL DROP PROCEDURE dbo.spr_MoveDepartment;
        IF OBJECT_ID('dbo.spr_MoveSubjectType') IS NOT NULL DROP PROCEDURE dbo.spr_MoveSubjectType;
        IF OBJECT_ID('dbo.spr_MoveMemberType') IS NOT NULL DROP PROCEDURE dbo.spr_MoveMemberType;
        IF OBJECT_ID('dbo.spr_SetBackupFolder') IS NOT NULL DROP PROCEDURE dbo.spr_SetBackupFolder;
        IF OBJECT_ID('dbo.spr_GetBackupFolderSeen') IS NOT NULL DROP PROCEDURE dbo.spr_GetBackupFolderSeen;
        IF OBJECT_ID('dbo.fn_NextMemberTypeCode') IS NOT NULL DROP FUNCTION dbo.fn_NextMemberTypeCode;

        DELETE FROM dbo.App_Setting WHERE SettingCode = 'BackupFolder';

        COMMIT TRANSACTION;
        PRINT 'Step 72 rolled back: ' + CAST(@Restored AS VARCHAR(4))
            + ' procedures put back; the 8 texts are identical to their step 71 texts (SHA-1).';
        PRINT CASE WHEN @Keep = 1
                   THEN 'Order numbers put back from dbo.Step72_Order_Keep: Department ' + CAST(@D AS VARCHAR(12)) + ' rows changed, Subject_Type '
                        + CAST(@S AS VARCHAR(12)) + ', Member_Type ' + CAST(@M AS VARCHAR(12)) + '. The keep table was dropped.'
                   ELSE 'dbo.Step72_Order_Keep was not found: the order numbers were left as they are.' END;
        PRINT 'The move procedures, spr_SetBackupFolder, spr_GetBackupFolderSeen, fn_NextMemberTypeCode and the setting row BackupFolder were removed.';
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR('Step 72 rollback failed and was undone, nothing was changed: %s', 16, 1, @Msg);
    END CATCH
END
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
IF OBJECT_ID('tempdb..#Bmms72_TextHash') IS NOT NULL DROP PROCEDURE #Bmms72_TextHash;
GO

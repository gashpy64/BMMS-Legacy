/* ============================================================================
   BMMS - A department or designation in use stays active (step 74, step SX11)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner rule S-D3 (step SX11, plan approved 2026-12-13 with the answers
   E, F and G): User Master could not open a user whose department or
   designation had been made inactive. From this step a department or a
   designation that a user has cannot be made inactive, and a user save
   cannot pick an inactive designation.

   R8  spr_AddEditDepartment: an Update that makes an ACTIVE department
       inactive is refused with the new Reason 48 while any user, active or
       inactive, has it as home department (Users.DepartmentId) or has an
       open "Departments managed" row for it (User_Department, EffectiveTo
       empty). Nothing is saved, no governance row is written.
   R9  spr_AddEditDesignation: the same for a designation any user has
       (Users.DesignationId): the new Reason 49.
       For both, ReasonDetail is '<number of users>|<the first five user
       names, by name, joined with ", ">'; the page builds the message.
       Owner E: only the change from active to inactive is checked; an
       Update of a department or designation that is already inactive (a
       rename) and a change to active are not.
   R10 spr_AddEditUser: a designation that is inactive is refused with the
       new Reason 50 on Save, and on Update when the designation changes
       (the stored designation is kept as it is, active or not). Save also
       checks again, under the lock, that the home department and the
       posted departments are active (Reason 23, DepartmentInactive; the
       home department now also when @DepartmentIds is NULL).
   Locks: each master save locks its row (UPDLOCK, HOLDLOCK), then reads the
   user rows with UPDLOCK, HOLDLOCK. spr_AddEditUser locks the department,
   the posted departments and the designation rows before the user rows.
   The order is the same in all three, so a user save and a status change
   wait for each other and neither can slip past the other.
   Owner F: two indexes so that the locked reads take the rows of one
   department or designation only (not the whole table):
     IX_Users_DepartmentId   on Users (DepartmentId)
     IX_Users_DesignationId  on Users (DesignationId)

   Objects (marker InactiveInUse-Step74), the procedures REPLACED:
     spr_AddEditDepartment   from its step 72 text (MasterOrder-Step72)
     spr_AddEditDesignation  from its step 66 text (MastersActingUser-Step66)
     spr_AddEditUser         from its step 63 text (SignIn-Step63)
     IX_Users_DepartmentId, IX_Users_DesignationId (new indexes)
   The earlier markers stay in the texts (as comments), so
   BMMS-Check-InstalledSteps.sql still reads those steps Installed. The
   parameters and the result row of the three procedures are unchanged.
   Reasons 48, 49 and 50 are new (the highest reason in use before this step
   is 47, step 73). No dynamic SQL. No right is changed (ALTER keeps them).

   Re-run rule (owner G: no guard is added to the older scripts): re-running
   an older Fix or Rollback that holds one of the three texts puts back a
   text without this step; BMMS-Check-InstalledSteps.sql then reads step 74
   Partly. Run this script again after it. The older scripts are:
     spr_AddEditDepartment   steps 56 and 72 (Fix and Rollback)
     spr_AddEditDesignation  step 66 (Fix and Rollback)
     spr_AddEditUser         steps Stage1, 39, 52, 53, 54, 56 and 63 (Fix
                             and Rollback)
   This script is safe to run again.

   Order: installed after step 73, BEFORE the SX11 build is put in place (the
   SX11 pages map Reasons 48, 49 and 50). It stops, changing nothing, when
   step 73 is not installed, or when one of the three procedures is neither
   at its earlier text nor carries the step 74 marker. The texts are compared
   by SHA-1 with CR, the spaces and tabs at the end of every line and the
   blank lines and whitespace at the end of the text removed.

   BMMS-Rollback-InactiveInUse-Step74.sql puts back the three earlier texts
   and drops the two indexes.

   It has no USE line: select the database in SSMS first (the test copy, then
   BMMS). It stops if the current database name does not start with "BMMS",
   or if a transaction is already open in the window.
   Written for compatibility level 100. The file is plain ASCII, LF.
   If you install from the command line, use sqlcmd -I (quoted identifiers ON);
   installing from SSMS already does this.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-------------------------------------------------------------------------------
-- #Bmms74_TextHash (a temporary procedure of this window only; dropped at the end): the SHA-1 of a procedure's text
-- after CR is removed, the spaces and tabs at the end of every line are removed and the blank lines and whitespace
-- at the end of the text are removed (the rule for every SX batch: a BACPAC deploy to Azure drops the blank lines
-- after END). The text is hashed in pieces of 4,000 characters and the piece hashes are hashed again, so it also
-- runs where HASHBYTES takes no more than 8,000 bytes. 'missing' when the procedure does not exist.
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#Bmms74_TextHash') IS NOT NULL DROP PROCEDURE #Bmms74_TextHash;
GO
CREATE PROCEDURE #Bmms74_TextHash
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
DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Changed NVARCHAR(2000);
DECLARE @Name SYSNAME, @Want VARCHAR(42), @Got VARCHAR(42);

-- The 3 replaced procedures: the earlier text (SHA-1, see #Bmms74_TextHash; identical in BMMS_Test and BMMS_Quality on
-- 2026-12-13) or a text with the step 74 marker
DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT b.Name, b.Hash
    FROM (VALUES ('spr_AddEditDepartment', '0xFEA67E8A3B54EF1FB73D0685F2F11A4959A02CDF'),
                 ('spr_AddEditDesignation', '0x7FE45CBB84C554774B23CFAAB3192505963CCB49'),
                 ('spr_AddEditUser', '0x301DC0C0276AB759A7C0DEE504250E1DEB62AA8D')) b(Name, Hash)
    WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%InactiveInUse-Step74%';
OPEN BaseCursor;
FETCH NEXT FROM BaseCursor INTO @Name, @Want;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    EXEC #Bmms74_TextHash @Name, @Got OUTPUT;
    IF (@Got <> @Want)
        SET @Changed = ISNULL(@Changed + ', ', '') + @Name;
    FETCH NEXT FROM BaseCursor INTO @Name, @Want;
END
CLOSE BaseCursor;
DEALLOCATE BaseCursor;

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetAgendaReport')), '') NOT LIKE '%ReportSort-Step73%')
BEGIN
    RAISERROR('Step 73 (BMMS-Fix-ReportSort-Step73.sql) is not installed in "%s". The steps are installed in order: run step 73 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (OBJECT_ID('dbo.User_Department', 'U') IS NULL OR OBJECT_ID('dbo.fn_ActingUserRefusal') IS NULL
         OR OBJECT_ID('dbo.spr_WriteGovernanceChange') IS NULL)
BEGIN
    RAISERROR('An object this step needs is missing in "%s" (User_Department, fn_ActingUserRefusal or spr_WriteGovernanceChange). Run BMMS-Check-InstalledSteps.sql and install the missing steps first. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Changed IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at their earlier text (step 72, 66 or 63) nor carry the step 74 marker in "%s": %s. Run BMMS-Check-InstalledSteps.sql; a text changed by hand must be put back first. Nothing was changed.', 16, 1, @CurrentDatabase, @Changed);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- The two indexes (InactiveInUse-Step74, owner F): made once, a re-run leaves them as they are
-------------------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Users') AND name = 'IX_Users_DepartmentId')
BEGIN
    CREATE NONCLUSTERED INDEX IX_Users_DepartmentId ON dbo.Users (DepartmentId);
    PRINT 'Index IX_Users_DepartmentId made.';
END
ELSE
    PRINT 'Index IX_Users_DepartmentId is already there (a re-run).';

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Users') AND name = 'IX_Users_DesignationId')
BEGIN
    CREATE NONCLUSTERED INDEX IX_Users_DesignationId ON dbo.Users (DesignationId);
    PRINT 'Index IX_Users_DesignationId made.';
END
ELSE
    PRINT 'Index IX_Users_DesignationId is already there (a re-run).';
GO

-------------------------------------------------------------------------------
-- Department - add / edit (GovernanceLog-Step56, step GM1a; the baseline text had no check and no transaction)
-------------------------------------------------------------------------------
-- Only an active Admin (Department Master is an Admin page since step RA1a): @ActingUserId missing, 0 or inactive
-- Reason 8, any other role Reason 4; checked before anything is changed. @ActingUserId is optional for the call
-- shape only: an older build that does not pass it gets Reason 8 and nothing is saved. One transaction. An Update
-- that changes the status (StatusId 1 active, anything else inactive) writes one row to Governance_Change_Log
-- (ChangeType 'KA' activated or 'KD' deactivated) in the same transaction; a new department and an Update that
-- keeps the status write none. An Update of a department that does not exist, or another @Code: Reason 3, nothing
-- saved. @CreatedBy and @UpdatedBy are stored as before. One row Result, Reason, ReasonDetail
-- (also in @Result and @Reason).
-- MasterOrder-Step72 (step SX8, owner D3 and C2): a Save locks every row (the lock of spr_MoveDepartment and of the
-- delete) and gives the new department the last display order + 1. @OrderNo is kept for the older callers and
-- ignored; an Update does not write the order (spr_MoveDepartment moves a row).
-- InactiveInUse-Step74 (step SX11, owner S-D3): an Update that makes an active department inactive is refused with
-- Reason 48 while any user, active or inactive, has it as home department (Users.DepartmentId) or has an open
-- mapping to it (User_Department, EffectiveTo empty); nothing is saved and no governance row is written. The
-- department row is locked first (as before), then those user rows are read with UPDLOCK, HOLDLOCK: the order of
-- spr_AddEditUser (the department row, then the user rows), so a user save and this change wait for each other.
-- ReasonDetail is '<number of users>|<the first five user names by name, joined with ", ">'. An Update of a
-- department that is already inactive, and a change to active, are not checked (owner E).
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditDepartment]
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
DECLARE @Rows INT;        -- MasterOrder-Step72
DECLARE @NextOrder INT;   -- MasterOrder-Step72
DECLARE @InUse TABLE (UserId INT NOT NULL PRIMARY KEY);   -- InactiveInUse-Step74
DECLARE @InUseCount INT;                                  -- InactiveInUse-Step74
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = N'';

	SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

	IF (ISNULL(@ActingUserId, 0) = 0 OR @ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole <> 'admin')
		SET @Reason = 4;
	ELSE IF (ISNULL(@Code, '') NOT IN ('Save', 'Update'))
	BEGIN
		SET @Reason = 3;
		SET @Detail = N'Code';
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

			IF (@Code = 'Save')
			BEGIN
				-- MasterOrder-Step72: every row locked, then the last order + 1
				SET @Rows = (SELECT COUNT(*) FROM Department WITH (UPDLOCK, HOLDLOCK));
				SET @NextOrder = ISNULL((SELECT MAX(OrderNo) FROM Department), 0) + 1;

				INSERT INTO Department
				(DepartmentCode, DepartmentName, OrderNo,
					StatusId, CreatedOn, CreatedBy)
				VALUES
				(@DepartmentCode, @DepartmentName, @NextOrder,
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
					SET @Detail = N'NotFound';
				END
				ELSE
				BEGIN
					-- InactiveInUse-Step74: made inactive while a user has it (Reason 48, nothing saved)
					IF (ISNULL(@OldStatus, 0) = 1 AND ISNULL(@StatusId, 0) <> 1)
					BEGIN
						INSERT INTO @InUse (UserId)
						SELECT u.UserId FROM Users u WITH (UPDLOCK, HOLDLOCK) WHERE u.DepartmentId = @DepartmentId
						UNION
						SELECT ud.UserId FROM User_Department ud WITH (UPDLOCK, HOLDLOCK)
						WHERE ud.DepartmentId = @DepartmentId AND ud.EffectiveTo IS NULL;

						SET @InUseCount = (SELECT COUNT(*) FROM @InUse);
						IF (@InUseCount > 0)
						BEGIN
							SET @Reason = 48;
							-- '<number of users>|<the first five user names, by name, joined with ", ">': the page builds the message
							SET @Detail = CAST(@InUseCount AS NVARCHAR(12)) + N'|'
							            + ISNULL(STUFF((SELECT TOP 5 N', ' + CAST(u.UserName AS NVARCHAR(200))
							                            FROM @InUse i JOIN Users u ON u.UserId = i.UserId
							                            ORDER BY u.UserName, u.UserId
							                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N'');
						END
					END

					IF (@Reason = 0)
					BEGIN
						-- MasterOrder-Step72: the display order is not written here
						UPDATE Department SET
						DepartmentCode = @DepartmentCode,
						DepartmentName = @DepartmentName,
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
							SET @ChangeType = CASE WHEN @IsActive = 1 THEN 'KA' ELSE 'KD' END;
							SET @OldText = CASE WHEN @WasActive = 1 THEN N'Active' ELSE N'Inactive' END;
							SET @NewText = CASE WHEN @IsActive = 1 THEN N'Active' ELSE N'Inactive' END;

							EXEC dbo.spr_WriteGovernanceChange @ActingUserId = @ActingUserId, @Source = 'spr_AddEditDepartment',
							     @ChangeType = @ChangeType, @DepartmentId = @DepartmentId, @OldId = @WasActive, @NewId = @IsActive,
							     @OldValue = @OldText, @NewValue = @NewText;
						END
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

			RAISERROR('%s', 16, 1, @ErrMsg);
			RETURN;
		END CATCH
	END

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO


-- Designation - add / edit.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of the Designation page: refused unless an active Admin (Reason 8 or 38); nothing is written. One transaction; one
-- row Result, Reason, ReasonDetail (before, no row).
-- InactiveInUse-Step74 (step SX11, owner S-D3): an Update that makes an active designation inactive is refused with
-- Reason 49 while any user, active or inactive, has it (Users.DesignationId); nothing is saved. The designation row
-- is locked first, then those user rows are read with UPDLOCK, HOLDLOCK: the order of spr_AddEditUser (the
-- designation row, then the user rows), so a user save and this change wait for each other. ReasonDetail is
-- '<number of users>|<the first five user names by name, joined with ", ">'. An Update of a designation that is
-- already inactive, and a change to active, are not checked (owner E).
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
DECLARE @Detail NVARCHAR(2000);                           -- InactiveInUse-Step74
DECLARE @Found INT;                                       -- InactiveInUse-Step74
DECLARE @OldStatus INT;                                   -- InactiveInUse-Step74
DECLARE @InUse TABLE (UserId INT NOT NULL PRIMARY KEY);   -- InactiveInUse-Step74
DECLARE @InUseCount INT;                                  -- InactiveInUse-Step74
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
			-- InactiveInUse-Step74: the designation row first, then made inactive while a user has it (Reason 49)
			SET @Found = 0;
			SELECT @Found = 1, @OldStatus = StatusId FROM Designation WITH (UPDLOCK, HOLDLOCK) WHERE DesignationId = @DesignationId;

			IF (@Found = 1 AND ISNULL(@OldStatus, 0) = 1 AND ISNULL(@StatusId, 0) <> 1)
			BEGIN
				INSERT INTO @InUse (UserId)
				SELECT u.UserId FROM Users u WITH (UPDLOCK, HOLDLOCK) WHERE u.DesignationId = @DesignationId;

				SET @InUseCount = (SELECT COUNT(*) FROM @InUse);
				IF (@InUseCount > 0)
				BEGIN
					SET @Reason = 49;
					-- '<number of users>|<the first five user names, by name, joined with ", ">': the page builds the message
					SET @Detail = CAST(@InUseCount AS NVARCHAR(12)) + N'|'
					            + ISNULL(STUFF((SELECT TOP 5 N', ' + CAST(u.UserName AS NVARCHAR(200))
					                            FROM @InUse i JOIN Users u ON u.UserId = i.UserId
					                            ORDER BY u.UserName, u.UserId
					                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N'');
				END
			END

			IF (@Reason = 0)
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

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;   -- InactiveInUse-Step74: the detail
END
GO

-------------------------------------------------------------------------------
-- Users - add / edit (UserProtection-Stage1; UserHistory-Step39)
-------------------------------------------------------------------------------
-- Save checks Create (acting user = @CreatedBy); Update checks Edit and, when the role really
-- changes, RoleChange (acting user = @UpdatedBy) (UserProtection-Stage1).
-- UserHistory-Step39: @DepartmentIds (optional, last) is the comma list of the user's departments:
-- digits and commas only, at most 2000 characters, each id at most 9 digits and a department that
-- exists; a department added by the list must be active. Only a Manager may have several; the home
-- department (@DepartmentId) must be in the list (Reason 23). NULL = not passed: a new user gets the
-- home department; an edit keeps the Manager's mappings and adds the home department. Every change is
-- written to User_Role / User_Department in the same transaction (rows dated today, by the acting
-- user). An inactive user's rows are left closed: only Users changes, Activate opens the rows.
-- A role change away from Manager closes his other departments (R) and is refused (Reason 24) when he
-- is the last active Manager of one of his departments with items waiting for a Manager, or when items
-- waiting at AC are routed to him; an edit that removes a department of a Manager checks that
-- department only. On success ReasonDetail is 'MappingsClosed:<names>' when departments were closed
-- by a role change away from Manager, otherwise ''.
-- ManagerRelease-Step52 (step MR1): the items routed to him are those fn_AgendaWaitingFor lets him approve, counted
-- apart by the meeting date (fn_ManagerReleaseRefusal Kinds 'P' and 'Q'). The Reason 24 ReasonDetail is
-- 'open:<n>|past:<n>|<department part>', the department part as before ('last active Manager of ...' or nothing).
-- DepartmentApprovers-Step53 (step UD1b): rule 12 refuses only for the items no other Manager of the department could
-- decide (fn_ManagerReleaseRefusal). When the change is allowed, his rows on the alerts of items at AC of the
-- departments he leaves are marked 'N' (no longer Manager of the department) in the same transaction, and the
-- successful ReasonDetail ends with '|Released:<n>:<department names>'. A Manager after the save (a new user, a role
-- changed to Manager, a department added) gets a row on the alert of every item waiting at AC in his departments
-- (spr_SetManagerAlertRows; his own 'N' row is opened again).
-- ManagerScope-Step54 (step UD1c): the Reporting Person (@ManagerId) must be one of fn_ReportingPersonAllowed for the
-- user's (home) department @DepartmentId: an active Controller or an active Manager of that department, never the
-- user himself; none (NULL or 0, "- Select -") stays allowed. Otherwise Reason 31 and nothing is saved, on Create
-- and on every Update (also when the Reporting Person is not changed).
-- GovernanceLog-Step56 (step GM1a): a new user and every change of the role, the home department, a Manager's
-- departments and the Reporting Person are written to Governance_Change_Log in the same transaction
-- (spr_WriteGovernanceUserChanges compares the user before and after the save); a save that changes none of them
-- writes nothing.
-- SignIn-Step63 (step SP1): on Save the User ID (@LoginName) follows the rule of the User page: 1 to 12
-- characters, no space, full stop or semicolon, no control character and no space at either end (Reason 36);
-- and no other user has it, whatever the capitals or the status (Reason 37; the unique index UX_Users_LoginName
-- backs it, and its error is answered as Reason 37). A new user must choose a new password at the first sign-in
-- (MustChangePassword 1). On Update the stored User ID is kept (the page does not change it); @LoginName is not
-- written.
-- InactiveInUse-Step74 (step SX11, owner S-D3, R10): a designation that is inactive is refused with Reason 50 on Save,
-- and on Update when the designation changes (the stored one is kept as it is, active or not); nothing is saved.
-- Save and Update lock the rows of the department, the posted departments and the designation (UPDLOCK, HOLDLOCK)
-- before the user rows, the order of spr_AddEditDepartment and spr_AddEditDesignation, which refuse to make a
-- department or designation inactive while a user has it (Reasons 48 and 49): the two wait for each other. Save
-- checks again under that lock that the home department and the posted departments are active (Reason 23,
-- DepartmentInactive; the home department is checked even when @DepartmentIds is NULL).
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditUser]
@Code VARCHAR(50),
@UserId INT,
@UserName VARCHAR(50),
@DepartmentId INT,
@DesignationId INT,
@ManagerId INT,
@RoleId INT,
@EmailId VARCHAR(50),
@LoginName VARCHAR(50),
@Password VARCHAR(MAX),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@OutResult INT = NULL OUTPUT,
@OutReason INT = NULL OUTPUT,
@DepartmentIds VARCHAR(MAX) = NULL
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @ActingUserId INT;
DECLARE @OldRoleId INT;
DECLARE @OldActive INT;
DECLARE @OwnTransaction INT;
DECLARE @Locked INT;
DECLARE @NewUserId INT;
DECLARE @IsManager INT;
DECLARE @WasManager INT;
DECLARE @Today DATE;
DECLARE @Now DATETIME;
DECLARE @Rest VARCHAR(MAX);
DECLARE @Pos INT;
DECLARE @Token VARCHAR(20);
DECLARE @ErrMsg NVARCHAR(2048);
DECLARE @ErrNo INT;   -- SignIn-Step63
DECLARE @Posted TABLE (DepartmentId INT NOT NULL PRIMARY KEY);
DECLARE @Wanted TABLE (DepartmentId INT NOT NULL PRIMARY KEY, IsHome BIT NOT NULL);
DECLARE @OpenNow TABLE (DepartmentId INT NOT NULL PRIMARY KEY, IsHome BIT NOT NULL, IsVirtual BIT NOT NULL);
DECLARE @OldDepartmentId INT;
DECLARE @Lost TABLE (DepartmentId INT NOT NULL PRIMARY KEY);
DECLARE @Refusal TABLE (Kind CHAR(1), DepartmentId INT NULL, DepartmentName NVARCHAR(200), Items INT);
DECLARE @Rel TABLE (DepartmentId INT NOT NULL PRIMARY KEY);   -- DepartmentApprovers-Step53
DECLARE @RelDept INT;
DECLARE @RelCount INT;
DECLARE @RelTotal INT;
DECLARE @GovOldManagerId INT;   -- GovernanceLog-Step56: the user before the save
DECLARE @GovOldDepts VARCHAR(MAX);
DECLARE @GovOldSummary NVARCHAR(1000);
DECLARE @GovOldLogin NVARCHAR(50);
DECLARE @GovOldName NVARCHAR(200);
DECLARE @OldDesignationId INT;   -- InactiveInUse-Step74
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = N'';
	SET @RelTotal = 0;
	SET @ActingUserId = CASE WHEN @Code = 'Save' THEN @CreatedBy ELSE @UpdatedBy END;
	SET @Today = CAST(GETDATE() AS DATE);
	SET @Now = GETDATE();
	SET @IsManager = CASE WHEN EXISTS (SELECT 1 FROM Roles WHERE RoleId = @RoleId AND RoleCode = 'manager') THEN 1 ELSE 0 END;

	-- The posted list, read as numbers only (UserHistory-Step39)
	IF (@DepartmentIds IS NOT NULL)
	BEGIN
		IF (LEN(@DepartmentIds) = 0 OR LEN(@DepartmentIds) > 2000 OR @DepartmentIds LIKE '%[^0-9,]%')
			SET @Detail = N'ListNotValid';
		ELSE
		BEGIN
			SET @Rest = @DepartmentIds + ',';
			WHILE (LEN(@Rest) > 0 AND @Detail = N'')
			BEGIN
				SET @Pos = CHARINDEX(',', @Rest);
				IF (@Pos <= 1 OR @Pos > 10)
					SET @Detail = N'ListNotValid';
				ELSE
				BEGIN
					SET @Token = LEFT(@Rest, @Pos - 1);
					SET @Rest = SUBSTRING(@Rest, @Pos + 1, LEN(@Rest));
					IF NOT EXISTS (SELECT 1 FROM @Posted WHERE DepartmentId = CAST(@Token AS INT))
						INSERT INTO @Posted (DepartmentId) VALUES (CAST(@Token AS INT));
				END
			END
		END

		IF (@Detail = N'' AND EXISTS (SELECT 1 FROM @Posted p WHERE NOT EXISTS (SELECT 1 FROM Department d WHERE d.DepartmentId = p.DepartmentId)))
			SET @Detail = N'DepartmentNotFound';
		ELSE IF (@Detail = N'' AND @IsManager = 0 AND (SELECT COUNT(*) FROM @Posted) > 1)
			SET @Detail = N'OneDepartmentOnly';
		ELSE IF (@Detail = N'' AND NOT EXISTS (SELECT 1 FROM @Posted WHERE DepartmentId = @DepartmentId))
			SET @Detail = N'HomeNotTicked';
	END

	IF (@ActingUserId IS NULL OR @ActingUserId = 0)
	BEGIN
		SET @Reason = 8;
		SET @Detail = N'';
	END
	ELSE IF (@Code = 'Save')
	BEGIN
		SET @Reason = dbo.fn_UserChangeRefusal(@ActingUserId, NULL, 'Create', @RoleId);

		IF (@Reason <> 0)
			SET @Detail = N'';
		ELSE IF (@Detail <> N'')
			SET @Reason = 23;
		ELSE IF (EXISTS (SELECT 1 FROM @Posted p JOIN Department d ON d.DepartmentId = p.DepartmentId WHERE ISNULL(d.StatusId, 0) <> 1))
		BEGIN
			SET @Reason = 23;
			SET @Detail = N'DepartmentInactive';
		END
		-- ManagerScope-Step54: the Reporting Person (Reason 31)
		ELSE IF (ISNULL(@ManagerId, 0) > 0
		         AND NOT EXISTS (SELECT 1 FROM dbo.fn_ReportingPersonAllowed(@DepartmentId, NULL) rp WHERE rp.UserId = @ManagerId))
		BEGIN
			SET @Reason = 31;
			SET @Detail = N'';
		END

		-- SignIn-Step63: the User ID rule of the User page (Reason 36), then no other user with it (Reason 37)
		IF (@Reason = 0
		    AND (@LoginName IS NULL OR LEN(@LoginName) = 0 OR LEN(@LoginName) > 12
		         OR DATALENGTH(@LoginName) <> DATALENGTH(LTRIM(RTRIM(@LoginName)))
		         OR @LoginName LIKE '%[ .;]%'
		         OR PATINDEX('%[' + CHAR(1) + '-' + CHAR(31) + CHAR(127) + ']%', @LoginName COLLATE Latin1_General_BIN) > 0
		         OR CHARINDEX(CHAR(0), @LoginName COLLATE Latin1_General_BIN) > 0))
		BEGIN
			SET @Reason = 36;
			SET @Detail = N'';
		END
		ELSE IF (@Reason = 0
		         AND EXISTS (SELECT 1 FROM Users
		                     WHERE LoginName COLLATE SQL_Latin1_General_CP1_CI_AS = @LoginName COLLATE SQL_Latin1_General_CP1_CI_AS))
		BEGIN
			SET @Reason = 37;
			SET @Detail = N'';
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
					SAVE TRANSACTION AddUser;

				-- InactiveInUse-Step74: the department and designation rows locked, then read again (Reason 23 or 50)
				SELECT @Locked = COUNT(*) FROM Department WITH (UPDLOCK, HOLDLOCK)
				WHERE DepartmentId = @DepartmentId OR DepartmentId IN (SELECT DepartmentId FROM @Posted);
				SELECT @Locked = COUNT(*) FROM Designation WITH (UPDLOCK, HOLDLOCK) WHERE DesignationId = @DesignationId;

				IF (EXISTS (SELECT 1 FROM Department
				            WHERE ISNULL(StatusId, 0) <> 1
				              AND (DepartmentId = @DepartmentId OR DepartmentId IN (SELECT DepartmentId FROM @Posted))))
				BEGIN
					SET @Reason = 23;
					SET @Detail = N'DepartmentInactive';
				END
				ELSE IF (EXISTS (SELECT 1 FROM Designation WHERE DesignationId = @DesignationId AND ISNULL(StatusId, 0) <> 1))
				BEGIN
					SET @Reason = 50;
					SET @Detail = N'';
				END

				IF (@Reason = 0)
				BEGIN
					INSERT INTO Users
					(UserName, DepartmentId, DesignationId, ManagerId,
						RoleId, EmailId, LoginName, Password, AccountStatus, CreatedOn, CreatedBy, MustChangePassword)
					VALUES
					(@UserName, @DepartmentId, @DesignationId, @ManagerId,
						@RoleId, @EmailId, @LoginName, @Password, 1, @CreatedOn, @CreatedBy, 1);   -- SignIn-Step63

					SET @NewUserId = SCOPE_IDENTITY();

					INSERT INTO User_Role (UserId, RoleId, EffectiveFrom, CreatedOn, CreatedBy)
					VALUES (@NewUserId, @RoleId, @Today, @Now, @ActingUserId);

					INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy)
					VALUES (@NewUserId, @DepartmentId, 1, @Today, @Now, @ActingUserId);

					INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy)
					SELECT @NewUserId, p.DepartmentId, 0, @Today, @Now, @ActingUserId
					FROM @Posted p
					WHERE p.DepartmentId <> @DepartmentId;

					-- DepartmentApprovers-Step53: a new Manager gets his rows of the items waiting at AC in his departments
					IF (@IsManager = 1)
						EXEC dbo.spr_SetManagerAlertRows @UserId = @NewUserId, @ActingUserId = @ActingUserId;

					-- GovernanceLog-Step56: the new user in the governance change log
					EXEC dbo.spr_WriteGovernanceUserChanges @ActingUserId = @ActingUserId, @Source = 'spr_AddEditUser',
					     @UserId = @NewUserId, @Existed = 0;

					SET @Result = 1;
				END

				IF (@OwnTransaction = 1)
					COMMIT TRANSACTION;
			END TRY
			BEGIN CATCH
				SET @ErrMsg = ERROR_MESSAGE();
				SET @ErrNo = ERROR_NUMBER();

				IF (@OwnTransaction = 1)
				BEGIN
					IF (@@TRANCOUNT > 0)
						ROLLBACK TRANSACTION;
				END
				ELSE IF (XACT_STATE() = 1)
					ROLLBACK TRANSACTION AddUser;

				-- SignIn-Step63: another save took the User ID in the meantime (the unique index): Reason 37
				IF (@ErrNo IN (2601, 2627) AND @ErrMsg LIKE '%UX_Users_LoginName%' AND XACT_STATE() <> -1)
				BEGIN
					SET @Result = 0;
					SET @Reason = 37;
					SET @Detail = N'';
				END
				ELSE
				BEGIN
					RAISERROR('%s', 16, 1, @ErrMsg);
					RETURN;
				END
			END CATCH
		END
	END
	ELSE IF (@Code = 'Update')
	BEGIN
		IF (@@TRANCOUNT = 0)
			SET @OwnTransaction = 1;
		ELSE
			SET @OwnTransaction = 0;

		BEGIN TRY
			IF (@OwnTransaction = 1)
				BEGIN TRANSACTION;
			ELSE
				SAVE TRANSACTION EditUser;

			-- InactiveInUse-Step74: the department and designation rows first (then the user rows, as the master saves)
			SELECT @Locked = COUNT(*) FROM Department WITH (UPDLOCK, HOLDLOCK)
			WHERE DepartmentId = @DepartmentId OR DepartmentId IN (SELECT DepartmentId FROM @Posted);
			SELECT @Locked = COUNT(*) FROM Designation WITH (UPDLOCK, HOLDLOCK) WHERE DesignationId = @DesignationId;

			SELECT @OldRoleId = RoleId, @OldDepartmentId = DepartmentId, @OldActive = ISNULL(AccountStatus, 0),
			       @OldDesignationId = DesignationId   -- InactiveInUse-Step74
			FROM Users WITH (UPDLOCK, HOLDLOCK) WHERE UserId = @UserId;

			-- GovernanceLog-Step56: the user before the save, for the governance change log
			SELECT @GovOldManagerId = ManagerId, @GovOldLogin = LoginName, @GovOldName = UserName FROM Users WHERE UserId = @UserId;
			SET @GovOldDepts = dbo.fn_GovernanceDeptList(@UserId);
			SET @GovOldSummary = dbo.fn_GovernanceUserSummary(@UserId);

			SET @WasManager = CASE WHEN EXISTS (SELECT 1 FROM Roles WHERE RoleId = @OldRoleId AND RoleCode = 'manager') THEN 1 ELSE 0 END;

			-- Rule 2 under concurrency (only a role change can break it here)
			IF (ISNULL(@OldRoleId, -1) <> ISNULL(@RoleId, -1))
				SELECT @Locked = COUNT(*) FROM Users WITH (UPDLOCK, HOLDLOCK)
				WHERE AccountStatus = 1
				AND RoleId IN (SELECT RoleId FROM Roles WHERE RoleCode IN ('admin', 'controller'));

			SET @Reason = dbo.fn_UserChangeRefusal(@ActingUserId, @UserId, 'Edit', NULL);

			IF (@Reason = 0 AND ISNULL(@OldRoleId, -1) <> ISNULL(@RoleId, -1))
				SET @Reason = dbo.fn_UserChangeRefusal(@ActingUserId, @UserId, 'RoleChange', @RoleId);

			IF (@Reason <> 0)
				SET @Detail = N'';
			ELSE IF (@Detail <> N'' AND @OldActive = 1)
				SET @Reason = 23;
			ELSE IF (@OldActive <> 1)
				-- An inactive user keeps closed rows: the list is not used (Activate opens the rows)
				SET @Detail = N'';

			IF (@Reason = 0 AND @OldActive = 1)
			BEGIN
				-- The open rows today, and the rows wanted after the save
				INSERT INTO @OpenNow (DepartmentId, IsHome, IsVirtual)
				SELECT DepartmentId, MAX(CAST(IsHome AS INT)), 0 FROM User_Department WITH (UPDLOCK, HOLDLOCK)
				WHERE UserId = @UserId AND EffectiveTo IS NULL
				GROUP BY DepartmentId;

				-- A user without an open department row (inserted directly, as the older test scripts do) counts
				-- as mapped to the department in Users: a row is written only when it changes
				IF NOT EXISTS (SELECT 1 FROM @OpenNow) AND @OldDepartmentId IS NOT NULL
					INSERT INTO @OpenNow (DepartmentId, IsHome, IsVirtual) VALUES (@OldDepartmentId, 1, 1);

				IF (@DepartmentIds IS NOT NULL)
					INSERT INTO @Wanted (DepartmentId, IsHome)
					SELECT DepartmentId, CASE WHEN DepartmentId = @DepartmentId THEN 1 ELSE 0 END FROM @Posted;
				ELSE IF (@IsManager = 1)
					INSERT INTO @Wanted (DepartmentId, IsHome)
					SELECT DepartmentId, CASE WHEN DepartmentId = @DepartmentId THEN 1 ELSE 0 END FROM @OpenNow
					UNION
					SELECT @DepartmentId, 1 WHERE NOT EXISTS (SELECT 1 FROM @OpenNow WHERE DepartmentId = @DepartmentId);
				ELSE
					INSERT INTO @Wanted (DepartmentId, IsHome) VALUES (@DepartmentId, 1);

				-- A department added by the list must be active
				IF EXISTS (SELECT 1 FROM @Posted p JOIN Department d ON d.DepartmentId = p.DepartmentId
				           WHERE ISNULL(d.StatusId, 0) <> 1
				             AND NOT EXISTS (SELECT 1 FROM @OpenNow o WHERE o.DepartmentId = p.DepartmentId))
				BEGIN
					SET @Reason = 23;
					SET @Detail = N'DepartmentInactive';
				END
			END

			-- ManagerScope-Step54: the Reporting Person (Reason 31), checked on every Update
			IF (@Reason = 0 AND ISNULL(@ManagerId, 0) > 0
			    AND NOT EXISTS (SELECT 1 FROM dbo.fn_ReportingPersonAllowed(@DepartmentId, @UserId) rp WHERE rp.UserId = @ManagerId))
			BEGIN
				SET @Reason = 31;
				SET @Detail = N'';
			END

			-- Rule 12: a Manager who leaves departments
			IF (@Reason = 0 AND @OldActive = 1 AND @WasManager = 1)
			BEGIN
				IF (@IsManager = 0)
					INSERT INTO @Lost (DepartmentId) SELECT DepartmentId FROM @OpenNow;
				ELSE
					INSERT INTO @Lost (DepartmentId)
					SELECT o.DepartmentId FROM @OpenNow o WHERE NOT EXISTS (SELECT 1 FROM @Wanted w WHERE w.DepartmentId = o.DepartmentId);

				IF (EXISTS (SELECT 1 FROM @Lost) OR @IsManager = 0)
				BEGIN
					-- Two Managers of one department changing at the same time are serialised here
					SELECT @Locked = COUNT(*) FROM User_Department WITH (UPDLOCK, HOLDLOCK)
					WHERE EffectiveTo IS NULL AND DepartmentId IN (SELECT DepartmentId FROM @Lost);

					IF (@IsManager = 0)
						INSERT INTO @Refusal (Kind, DepartmentId, DepartmentName, Items)
						SELECT Kind, DepartmentId, DepartmentName, Items FROM dbo.fn_ManagerReleaseRefusal(@UserId, NULL, 1);
					ELSE
						INSERT INTO @Refusal (Kind, DepartmentId, DepartmentName, Items)
						SELECT f.Kind, f.DepartmentId, f.DepartmentName, f.Items
						FROM @Lost l
						CROSS APPLY dbo.fn_ManagerReleaseRefusal(@UserId, l.DepartmentId, 0) f;

					IF EXISTS (SELECT 1 FROM @Refusal)
					BEGIN
						SET @Reason = 24;
						-- ManagerRelease-Step52: 'open:<n>|past:<n>|' and then the department part as before ('last active
						-- Manager of <names with counts>', or nothing). open: Kind 'P', past: Kind 'Q'. The page builds the message.
						SET @Detail = N'open:' + CAST(ISNULL((SELECT SUM(Items) FROM @Refusal WHERE Kind = 'P'), 0) AS NVARCHAR(12))
						            + N'|past:' + CAST(ISNULL((SELECT SUM(Items) FROM @Refusal WHERE Kind = 'Q'), 0) AS NVARCHAR(12))
						            + N'|'
						            + ISNULL(N'last active Manager of '
						              + STUFF((SELECT N', ' + r.DepartmentName + N' (' + CAST(r.Items AS NVARCHAR(12))
						                              + CASE WHEN r.Items = 1 THEN N' item waiting)' ELSE N' items waiting)' END
						                       FROM @Refusal r WHERE r.Kind = 'D' ORDER BY r.DepartmentName
						                       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N'');
						SET @Detail = LEFT(@Detail, 2000);
					END
				END
			END

			-- InactiveInUse-Step74: a changed designation must be active (Reason 50); the stored one is kept as it is
			IF (@Reason = 0 AND ISNULL(@DesignationId, 0) <> ISNULL(@OldDesignationId, 0)
			    AND EXISTS (SELECT 1 FROM Designation WHERE DesignationId = @DesignationId AND ISNULL(StatusId, 0) <> 1))
			BEGIN
				SET @Reason = 50;
				SET @Detail = N'';
			END

			IF (@Reason = 0)
			BEGIN
				UPDATE Users SET
				UserName = @UserName,
				DepartmentId = @DepartmentId,
				DesignationId = @DesignationId,
				ManagerId = @ManagerId,
				RoleId = @RoleId,
				EmailId = @EmailId,
				-- SignIn-Step63: the stored LoginName is kept
				UpdatedOn = @UpdatedOn,
				UpdatedBy = @UpdatedBy
				WHERE
				UserId = @UserId;

				SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;

				-- History (UserHistory-Step39): active users only
				IF (@Result = 1 AND @OldActive = 1)
				BEGIN
					IF (ISNULL(@OldRoleId, -1) <> ISNULL(@RoleId, -1))
					BEGIN
						UPDATE User_Role SET EffectiveTo = @Today, ClosedOn = @Now, ClosedBy = @ActingUserId, CloseReason = 'C'
						WHERE UserId = @UserId AND EffectiveTo IS NULL;

						INSERT INTO User_Role (UserId, RoleId, EffectiveFrom, CreatedOn, CreatedBy)
						VALUES (@UserId, @RoleId, @Today, @Now, @ActingUserId);
					END

					IF (@WasManager = 1 AND @IsManager = 0)
						SET @Detail = ISNULL(N'MappingsClosed:'
						              + STUFF((SELECT N', ' + d.DepartmentName FROM @OpenNow o JOIN Department d ON d.DepartmentId = o.DepartmentId
						                       WHERE o.IsVirtual = 0
						                         AND NOT EXISTS (SELECT 1 FROM @Wanted w WHERE w.DepartmentId = o.DepartmentId)
						                       ORDER BY d.DepartmentName
						                       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N'');

					-- Close the rows that go away or whose home flag changes
					UPDATE ud SET EffectiveTo = @Today, ClosedOn = @Now, ClosedBy = @ActingUserId,
					       CloseReason = CASE WHEN @WasManager = 1 AND @IsManager = 0 AND w.DepartmentId IS NULL THEN 'R' ELSE 'C' END
					FROM User_Department ud
					LEFT JOIN @Wanted w ON w.DepartmentId = ud.DepartmentId
					WHERE ud.UserId = @UserId AND ud.EffectiveTo IS NULL
					  AND (w.DepartmentId IS NULL OR w.IsHome <> ud.IsHome);

					-- Open the rows that are wanted and not open (nor unchanged in Users, for a user without rows)
					INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy)
					SELECT @UserId, w.DepartmentId, w.IsHome, @Today, @Now, @ActingUserId
					FROM @Wanted w
					WHERE NOT EXISTS (SELECT 1 FROM User_Department ud
					                  WHERE ud.UserId = @UserId AND ud.DepartmentId = w.DepartmentId AND ud.EffectiveTo IS NULL)
					  AND NOT EXISTS (SELECT 1 FROM @OpenNow o
					                  WHERE o.IsVirtual = 1 AND o.DepartmentId = w.DepartmentId AND o.IsHome = w.IsHome);

					-- DepartmentApprovers-Step53: his waiting approval alerts of the departments he leaves are closed for him
					-- ('N'); rule 12 above has made sure another Manager of the department still has them
					IF (@WasManager = 1)
					BEGIN
						INSERT INTO @Rel (DepartmentId)
						SELECT DISTINCT a.DepartmentId
						FROM Alert_User_Map m
						JOIN Alert_Master am ON am.AlertId = m.AlertId
						JOIN Agenda a ON am.SourceType = 'Agenda' AND a.AgendaId = am.SourceTypeId
						WHERE m.UserId = @UserId AND m.HandledReason IS NULL AND a.AgendaStatusCode = 'AC'
						  AND a.DepartmentId IS NOT NULL
						  AND (@IsManager = 0 OR a.DepartmentId IN (SELECT l.DepartmentId FROM @Lost l));

						SET @RelDept = (SELECT MIN(DepartmentId) FROM @Rel);
						WHILE (@RelDept IS NOT NULL)
						BEGIN
							EXEC dbo.spr_SetManagerAlertRows @UserId = @UserId, @DepartmentId = @RelDept, @Release = 1,
							     @ActingUserId = @ActingUserId, @Released = @RelCount OUTPUT;
							SET @RelTotal = @RelTotal + ISNULL(@RelCount, 0);
							SET @RelDept = (SELECT MIN(DepartmentId) FROM @Rel WHERE DepartmentId > @RelDept);
						END
					END

					-- DepartmentApprovers-Step53: a Manager (new role, or a department added) gets his rows of the items
					-- waiting at AC in his departments
					IF (@IsManager = 1)
						EXEC dbo.spr_SetManagerAlertRows @UserId = @UserId, @ActingUserId = @ActingUserId;
				END

				-- GovernanceLog-Step56: what this save changed, in the governance change log (nothing when nothing changed)
				IF (@Result = 1)
					EXEC dbo.spr_WriteGovernanceUserChanges @ActingUserId = @ActingUserId, @Source = 'spr_AddEditUser',
					     @UserId = @UserId, @Existed = 1, @OldActive = @OldActive, @OldRoleId = @OldRoleId,
					     @OldHome = @OldDepartmentId, @OldManagerId = @GovOldManagerId, @OldDepts = @GovOldDepts,
					     @OldSummary = @GovOldSummary, @OldLogin = @GovOldLogin, @OldName = @GovOldName;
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
				ROLLBACK TRANSACTION EditUser;

			RAISERROR('%s', 16, 1, @ErrMsg);
			RETURN;
		END CATCH
	END

	IF (@Result <> 1 AND @Reason = 0)
		SET @Detail = N'';

	-- DepartmentApprovers-Step53: '|Released:<n>:<department names>' at the end of a successful detail
	IF (@Result = 1 AND @RelTotal > 0)
		SET @Detail = LEFT(@Detail + N'|Released:' + CAST(@RelTotal AS NVARCHAR(12)) + N':'
		              + ISNULL(STUFF((SELECT N', ' + CAST(d.DepartmentName AS NVARCHAR(200)) FROM @Rel r
		                              JOIN Department d ON d.DepartmentId = r.DepartmentId ORDER BY d.DepartmentName
		                              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N''), 2000);

	SET @OutResult = @Result;
	SET @OutReason = @Reason;

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Installed INT;
DECLARE @Kept INT;
DECLARE @Indexes INT;

SELECT @Installed = COUNT(*)
FROM (VALUES ('spr_AddEditDepartment'), ('spr_AddEditDesignation'), ('spr_AddEditUser')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%InactiveInUse-Step74%';

-- The markers of the steps that wrote each text before are kept (BMMS-Check-InstalledSteps.sql reads them)
SELECT @Kept = COUNT(*)
FROM (VALUES ('spr_AddEditDepartment', 'MasterOrder-Step72'), ('spr_AddEditDepartment', 'GovernanceLog-Step56'),
             ('spr_AddEditDesignation', 'MastersActingUser-Step66'),
             ('spr_AddEditUser', 'SignIn-Step63'), ('spr_AddEditUser', 'GovernanceLog-Step56'),
             ('spr_AddEditUser', 'ManagerScope-Step54'), ('spr_AddEditUser', 'DepartmentApprovers-Step53'),
             ('spr_AddEditUser', 'ManagerRelease-Step52'), ('spr_AddEditUser', 'UserHistory-Step39')) k(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') LIKE '%' + k.Marker + '%';

SELECT @Indexes = COUNT(*) FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.Users') AND name IN ('IX_Users_DepartmentId', 'IX_Users_DesignationId');

IF (@Installed = 3 AND @Kept = 9 AND @Indexes = 2)
    PRINT 'Step 74 installed: 3 procedures carry the marker InactiveInUse-Step74 and keep their earlier markers; the 2 indexes are there. Put the SX11 build in place now.';
ELSE
    RAISERROR('Step 74 is not complete: %d of 3 procedures carry the marker InactiveInUse-Step74, %d of 9 earlier markers are kept, %d of 2 indexes are there. Read the messages above and run the script again.', 16, 1, @Installed, @Kept, @Indexes);
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Bmms74_TextHash') IS NOT NULL DROP PROCEDURE #Bmms74_TextHash;
GO

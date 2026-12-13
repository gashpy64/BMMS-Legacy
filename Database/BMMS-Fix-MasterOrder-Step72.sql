/* ============================================================================
   BMMS - Master print order, Member Type code, backup folder setting
   (step 72, step SX8)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner brief SX8 (decisions D2 to D5; plan approved 2026-12-13 with the
   answers Q1 to Q5 and the conditions C1 to C12).

   D3 Print order. Display Order is no longer typed. BMMS keeps the numbers
      itself, 1..n, no gaps, no duplicates, in Department (OrderNo),
      Subject_Type (OrderNo) and Member_Type (DisplayOrder; one sequence over
      the whole table, owner Q4). A new row goes to the end, a delete closes
      the gap, Move Up / Move Down swap a row with its neighbour.
   D2 Member Type Code is generated on Add (MT001, MT002 ...; owner C3).
   D4 The backup folder is a setting (App_Setting, SettingCode BackupFolder);
      '' = not set. Backup Database reads it on every backup.
   D5 The save procedure can be called by an installer through
      BMMS-Set-BackupFolder.sql.

   Data (one transaction, before the procedures):
     dbo.Step72_Order_Keep     NEW table, made on the FIRST run only and never
                               written again by a re-run: the order number of
                               every Department, Subject_Type and Member_Type
                               row as it was before this step (TableName,
                               RowId, OldOrder). The Rollback reads it and
                               drops it.
     the one-time renumber     each of the three tables gets 1..n in its
                               current order (NULL last, ties by name, then
                               id). Safe to run again: a table already at
                               1..n keeps its numbers.
     App_Setting               the row BackupFolder with the value '' when it
                               is missing. A value already set is kept.

   Objects (marker MasterOrder-Step72):
     fn_NextMemberTypeCode     NEW. The next code: MT + 3 digits, one more
                               than the highest code of that form (none:
                               MT001; after MT999: '').
     spr_GetNextMemberTypeCode REPLACED (baseline text). Returns
                               fn_NextMemberTypeCode; the page shows it as a
                               preview.
     spr_AddEditMemberType     REPLACED (step 57 text). On Save the code is
                               generated under the table lock and a posted
                               code is ignored; the new row gets the last
                               display order + 1. @DisplayOrder is kept for
                               the older callers and ignored; an Update does
                               not write the display order.
     spr_AddEditDepartment     REPLACED (step 56 text). Save: the table is
                               locked, the new row gets the last order + 1.
                               @OrderNo is kept and ignored; an Update does
                               not write the order.
     spr_AddEditSubjectType    REPLACED (step 66 text). The same.
     spr_DeleteDepartmentByDeptId, spr_DeleteSubjectTypeBySubjectTypeId,
     spr_DeleteMemberTypeByMemberTypeId
                               REPLACED (step 66, 66 and 40 texts). The table
                               is locked first; after the delete every row
                               below moves up one place.
     spr_GetMemberType         REPLACED (step 21 text). The list is in
                               display order (was: Used On, then order).
     spr_MoveDepartment, spr_MoveSubjectType, spr_MoveMemberType
                               NEW. One row moves one place up ('U') or down
                               ('D') past the neighbour the page showed.
                               The acting-user check of that master's save
                               procedure, the table lock of Add and Delete,
                               one transaction. New reasons: 44 the row is
                               already first / last, 45 the neighbour is not
                               the one the page showed, 46 the row no longer
                               exists. Nothing is written on a refusal.
     spr_SetBackupFolder       NEW. Saves (or only checks) the backup folder;
                               only an active Admin. A change writes one
                               Audit_Trail_Master row and one
                               Governance_Change_Log row (ChangeType ST, old
                               and new value).
     spr_GetBackupFolderSeen   NEW, internal (only spr_SetBackupFolder calls
                               it). Asks SQL Server whether it sees a folder
                               (sys.dm_os_file_exists, as the SQL Server
                               service, the same answer for every login).
   No dynamic SQL. No right changes: the new procedures are reached through
   EXECUTE on schema dbo, as every other procedure (step 70).

   Base texts: the step that last wrote each replaced procedure:
     spr_AddEditDepartment                  step 56 (GovernanceLog-Step56)
     spr_AddEditSubjectType                 step 66 (MastersActingUser-Step66)
     spr_AddEditMemberType                  step 57 (DatabaseLocal-Step57)
     spr_DeleteDepartmentByDeptId           step 66 (MastersActingUser-Step66)
     spr_DeleteSubjectTypeBySubjectTypeId   step 66 (MastersActingUser-Step66)
     spr_DeleteMemberTypeByMemberTypeId     step 40 (RoleAccess-Step40)
     spr_GetMemberType                      step 21 (MemberTypes-Step21)
     spr_GetNextMemberTypeCode              the baseline database

   Re-run rule: re-running step 21, 39, 40, 56, 57 or 66, or
   BMMS-Fix-Delete-Procedures.sql (or an older script or Rollback that holds
   one of the eight) after this step puts back a text without this step;
   BMMS-Check-InstalledSteps.sql then reads step 72 Partly. Run this script
   again after any of them. This script is safe to run again.

   Order: installed after step 71, BEFORE the SX8 build is put in place. It
   stops, changing nothing, when step 71 is not installed, or when one of the
   eight procedures is neither at its step 71 text nor carries the step 72
   marker. The texts are compared by SHA-1 with CR, the spaces and tabs at the
   end of every line and the blank lines at the end of the text removed.

   BMMS-Rollback-MasterOrder-Step72.sql puts back the eight step 71 texts and
   the order numbers of dbo.Step72_Order_Keep.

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
DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Changed NVARCHAR(2000);
DECLARE @Name SYSNAME, @Want VARCHAR(42), @Got VARCHAR(42);

-- The 8 replaced procedures: the step 71 text (SHA-1, see #Bmms72_TextHash) or a text with the step 72 marker
DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT b.Name, b.Hash
    FROM (VALUES ('spr_AddEditDepartment', '0xBF15FE31387086E6BEC770E3053A92CD3FC3C4A7'),
                 ('spr_AddEditSubjectType', '0xA28A654BCD32B03032513482F02B26B0166398CB'),
                 ('spr_AddEditMemberType', '0x784AECC0D177EE230E26D29CA0EF1DA18625B81A'),
                 ('spr_DeleteDepartmentByDeptId', '0x0746252D0080147BE9EE0A39314BBE8211BC6B32'),
                 ('spr_DeleteSubjectTypeBySubjectTypeId', '0xEF23610A6897A4D56B46999CCA7064A659FFC1B9'),
                 ('spr_DeleteMemberTypeByMemberTypeId', '0xF42F47FEE6D27051E903FD9787D20BC7ACAA6F6E'),
                 ('spr_GetMemberType', '0xCDA2A3F3DADAD0036DFE12A16E82FB0897990A86'),
                 ('spr_GetNextMemberTypeCode', '0x6FB8ACA6D2C33A10CAFC4942CC3FB551E26F1BCA')) b(Name, Hash)
    WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%MasterOrder-Step72%';
OPEN BaseCursor;
FETCH NEXT FROM BaseCursor INTO @Name, @Want;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    EXEC #Bmms72_TextHash @Name, @Got OUTPUT;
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMeetingChairman')), '') NOT LIKE '%ProcedureFixes-Step71%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateAttendance')), '') NOT LIKE '%ProcedureFixes-Step71%')
BEGIN
    RAISERROR('Step 71 (BMMS-Fix-ProcedureFixes-Step71.sql) is not installed in "%s". The steps are installed in order: run step 71 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (OBJECT_ID('dbo.fn_ActingUserRefusal') IS NULL OR OBJECT_ID('dbo.spr_WriteGovernanceChange') IS NULL
         OR OBJECT_ID('dbo.App_Setting') IS NULL OR OBJECT_ID('dbo.Governance_Change_Log') IS NULL)
BEGIN
    RAISERROR('An object this step needs is missing in "%s" (fn_ActingUserRefusal, spr_WriteGovernanceChange, App_Setting or Governance_Change_Log). Run BMMS-Check-InstalledSteps.sql and install the missing steps first. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Changed IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at their step 71 text nor carry the step 72 marker in "%s": %s. Run BMMS-Check-InstalledSteps.sql; a text changed by hand must be put back first. Nothing was changed.', 16, 1, @CurrentDatabase, @Changed);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- Data, one transaction: the keep table (first run only), the renumber, the setting row
-------------------------------------------------------------------------------
DECLARE @FirstRun INT;
DECLARE @Msg NVARCHAR(2048);
DECLARE @D INT, @S INT, @M INT, @B INT;

SET @FirstRun = CASE WHEN OBJECT_ID('dbo.Step72_Order_Keep') IS NULL THEN 1 ELSE 0 END;

BEGIN TRY
    BEGIN TRANSACTION;

    -- The three tables are locked for the whole transaction
    SET @D = (SELECT COUNT(*) FROM dbo.Department WITH (TABLOCKX, HOLDLOCK));
    SET @S = (SELECT COUNT(*) FROM dbo.Subject_Type WITH (TABLOCKX, HOLDLOCK));
    SET @M = (SELECT COUNT(*) FROM dbo.Member_Type WITH (TABLOCKX, HOLDLOCK));

    IF (@FirstRun = 1)
    BEGIN
        -- The order numbers as they were, for the Rollback. Made once; a re-run never writes it.
        CREATE TABLE dbo.Step72_Order_Keep
        (
            TableName VARCHAR(20) NOT NULL,
            RowId INT NOT NULL,
            OldOrder INT NULL,
            KeptOn DATETIME NOT NULL CONSTRAINT DF_Step72_Order_Keep_KeptOn DEFAULT (GETDATE()),
            CONSTRAINT PK_Step72_Order_Keep PRIMARY KEY (TableName, RowId),
            CONSTRAINT CK_Step72_Order_Keep_TableName CHECK (TableName IN ('Department', 'Subject_Type', 'Member_Type'))
        );

        INSERT INTO dbo.Step72_Order_Keep (TableName, RowId, OldOrder)
        SELECT 'Department', DepartmentId, OrderNo FROM dbo.Department
        UNION ALL
        SELECT 'Subject_Type', SubjectTypeId, OrderNo FROM dbo.Subject_Type
        UNION ALL
        SELECT 'Member_Type', MemberTypeId, DisplayOrder FROM dbo.Member_Type;
    END

    -- The renumber: the current order (NULL last), ties by name, then by id. A table already at 1..n is not written.
    ;WITH o AS (SELECT OrderNo, ROW_NUMBER() OVER (ORDER BY CASE WHEN OrderNo IS NULL THEN 1 ELSE 0 END, OrderNo, DepartmentName, DepartmentId) AS NewNo
                FROM dbo.Department)
    UPDATE o SET OrderNo = NewNo WHERE OrderNo IS NULL OR OrderNo <> NewNo;
    SET @D = @@ROWCOUNT;

    ;WITH o AS (SELECT OrderNo, ROW_NUMBER() OVER (ORDER BY CASE WHEN OrderNo IS NULL THEN 1 ELSE 0 END, OrderNo, SubjectTypeName, SubjectTypeId) AS NewNo
                FROM dbo.Subject_Type)
    UPDATE o SET OrderNo = NewNo WHERE OrderNo IS NULL OR OrderNo <> NewNo;
    SET @S = @@ROWCOUNT;

    ;WITH o AS (SELECT DisplayOrder, ROW_NUMBER() OVER (ORDER BY CASE WHEN DisplayOrder IS NULL THEN 1 ELSE 0 END, DisplayOrder, MemberTypeName, MemberTypeId) AS NewNo
                FROM dbo.Member_Type)
    UPDATE o SET DisplayOrder = NewNo WHERE DisplayOrder IS NULL OR DisplayOrder <> NewNo;
    SET @M = @@ROWCOUNT;

    -- The backup folder setting: '' = not set (Web.config BackupFolder, else SQL Server's default folder)
    SET @B = 0;
    IF NOT EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'BackupFolder')
    BEGIN
        INSERT INTO dbo.App_Setting (SettingCode, SettingValue, Description)
        VALUES ('BackupFolder', '', 'Backup folder on the database server, a full folder path; empty: the Web.config BackupFolder key, else SQL Server''s default backup folder (MasterOrder-Step72)');
        SET @B = 1;
    END

    COMMIT TRANSACTION;

    PRINT CASE WHEN @FirstRun = 1 THEN 'dbo.Step72_Order_Keep made: the order numbers as they were are kept for the Rollback.'
               ELSE 'dbo.Step72_Order_Keep is already there and was not written (a re-run).' END;
    PRINT 'Renumbered to 1..n in the current order: Department ' + CAST(@D AS VARCHAR(12)) + ' rows changed, Subject_Type '
        + CAST(@S AS VARCHAR(12)) + ', Member_Type ' + CAST(@M AS VARCHAR(12)) + '.';
    PRINT CASE WHEN @B = 1 THEN 'App_Setting: the row BackupFolder was added (not set).'
               ELSE 'App_Setting: the row BackupFolder is already there and was kept.' END;
END TRY
BEGIN CATCH
    SET @Msg = ERROR_MESSAGE();
    IF (@@TRANCOUNT > 0)
        ROLLBACK TRANSACTION;
    RAISERROR('Step 72: the data part failed and was undone; no procedure was changed. Nothing was changed: %s', 16, 1, @Msg);
    SET NOEXEC ON;
END CATCH
GO

-------------------------------------------------------------------------------
-- fn_NextMemberTypeCode (new)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner C3): the next Member Type Code, MT + 3 digits: one more than the highest
-- code of that form (letters in either case; the free-text codes of older rows are not read). None: MT001.
-- After MT999: '' (spr_AddEditMemberType then refuses the Save). Read by spr_GetNextMemberTypeCode (the page's
-- preview) and, under the table lock, by spr_AddEditMemberType.
CREATE OR ALTER FUNCTION [dbo].[fn_NextMemberTypeCode] ()
RETURNS VARCHAR(5)
AS
BEGIN
	DECLARE @Max INT;

	SET @Max = (SELECT MAX(CASE WHEN UPPER(LTRIM(RTRIM(mt.MemberTypeCode))) COLLATE Latin1_General_BIN LIKE 'MT[0-9][0-9][0-9]'
	                            THEN CAST(RIGHT(LTRIM(RTRIM(mt.MemberTypeCode)), 3) AS INT) ELSE 0 END)
	            FROM dbo.Member_Type mt);

	RETURN CASE WHEN ISNULL(@Max, 0) >= 999 THEN ''
	            ELSE 'MT' + RIGHT('000' + CAST(ISNULL(@Max, 0) + 1 AS VARCHAR(4)), 3) END;
END
GO

-------------------------------------------------------------------------------
-- spr_GetNextMemberTypeCode (replaced)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner C3): the code the next new member type would get (fn_NextMemberTypeCode), for
-- the greyed preview on the Member Type page; '' when MT001 to MT999 are used. The code that is saved is generated
-- again by spr_AddEditMemberType under its lock. (The baseline text read MAX(MemberTypeCode) of every code and failed
-- on the free-text codes.)
CREATE OR ALTER PROCEDURE [dbo].[spr_GetNextMemberTypeCode]
AS
BEGIN
	SET NOCOUNT ON;

	SELECT dbo.fn_NextMemberTypeCode() AS NextMemberTypeCode;
END
GO

-------------------------------------------------------------------------------
-- spr_GetMemberType (replaced)
-------------------------------------------------------------------------------
GO

-- Member types for the Member Type Master; @StatusId -1 = all (MemberTypes-Step21)
-- MasterOrder-Step72 (step SX8, owner Q4): in display order, one sequence over the whole table (before: Used On
-- first, then the order), so Move Up / Move Down match the list. The columns are unchanged.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMemberType]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	mt.MemberTypeId, mt.MemberTypeCode, mt.MemberTypeName,
	mt.StatusId,
	(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = mt.StatusId
		AND MainCode = 'Status') AS StatusName,
	mt.MemberScope,
	CASE mt.MemberScope WHEN 'M' THEN 'Meeting' ELSE 'Committee' END AS ScopeName,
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
	ORDER BY ISNULL(mt.DisplayOrder, 0), mt.MemberTypeName, mt.MemberTypeId;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditMemberType (replaced)
-------------------------------------------------------------------------------
GO

-- Member type - add / edit; an active Admin; a reserved type cannot be edited (MemberTypes-Step21;
-- RoleAccess-Step40: Admin only since step RA1a, the error re-raised with RAISERROR)
-- @CreatedOn, @CreatedBy, @UpdatedOn and @UpdatedBy are kept for the older build and not used:
-- the acting user and the server time are stored. Code and name are trimmed.
-- MasterOrder-Step72 (step SX8): on Save the code is generated here, under the table lock (fn_NextMemberTypeCode:
-- MT001, MT002 ...), and a posted @MemberTypeCode is ignored (owner C3); Reason 3 'CodesUsedUp' when MT001 to MT999
-- are used. The new row gets the last display order + 1 (owner D3). @DisplayOrder is kept for the older callers and
-- ignored: it is not checked, and an Update does not write the display order (spr_MoveMemberType moves a row). An
-- Update still takes @MemberTypeCode, checked as before; the duplicate checks stay.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditMemberType]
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
DECLARE @NextOrder INT;   -- MasterOrder-Step72
DECLARE @Ctrl TABLE (Ch NCHAR(1));
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @NewCode = LTRIM(RTRIM(ISNULL(@MemberTypeCode, '')));
	SET @NewName = LTRIM(RTRIM(ISNULL(@MemberTypeName, '')));
	SET @Scope = UPPER(LTRIM(RTRIM(ISNULL(@MemberScope, ''))));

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
		ELSE IF (@ActingRole <> 'admin')
			SET @Reason = 4;
		ELSE IF (ISNULL(@Code, '') NOT IN ('Save', 'Update'))
		BEGIN
			SET @Reason = 3;
			SET @Detail = 'Code';
		END
		ELSE
		BEGIN
			-- Every row is locked, so two saves of the same code or name run one after the other
			-- (MasterOrder-Step72: the lock of spr_MoveMemberType and of the delete, before the code and the order are read)
			SET @Exists = (SELECT COUNT(*) FROM Member_Type WITH (UPDLOCK, HOLDLOCK));

			IF (@Code = 'Update')
			BEGIN
				SELECT @OldReserved = IsReserved, @OldScope = MemberScope
				FROM Member_Type WHERE MemberTypeId = @MemberTypeId;

				IF (@OldScope IS NULL)
				BEGIN
					SET @Reason = 3;
					SET @Detail = 'NotFound';
				END
				ELSE IF (@OldReserved = 1)
					SET @Reason = 7;
			END
			ELSE
			BEGIN
				-- MasterOrder-Step72 (owner C3): a Save generates the code; the posted code is ignored
				SET @NewCode = dbo.fn_NextMemberTypeCode();
				SET @NextOrder = ISNULL((SELECT MAX(DisplayOrder) FROM Member_Type), 0) + 1;

				IF (@NewCode = '')
				BEGIN
					SET @Reason = 3;
					SET @Detail = 'CodesUsedUp';
				END
			END

			IF (@Reason = 0)
			BEGIN
				SET @Detail =
					CASE
					WHEN @NewCode = '' OR LEN(@NewCode) > 50
					  OR EXISTS (SELECT 1 FROM @Ctrl c WHERE CHARINDEX(c.Ch, @NewCode COLLATE Latin1_General_BIN) > 0)
					  -- characters the database code page cannot hold come back changed
					  OR CAST(CAST(@NewCode AS VARCHAR(400)) AS NVARCHAR(400)) COLLATE Latin1_General_BIN <> @NewCode COLLATE Latin1_General_BIN
						THEN 'MemberTypeCode'
					WHEN @NewName = '' OR LEN(@NewName) > 50
					  OR EXISTS (SELECT 1 FROM @Ctrl c WHERE CHARINDEX(c.Ch, @NewName COLLATE Latin1_General_BIN) > 0)
					  OR CAST(CAST(@NewName AS VARCHAR(400)) AS NVARCHAR(400)) COLLATE Latin1_General_BIN <> @NewName COLLATE Latin1_General_BIN
						THEN 'MemberTypeName'
					WHEN @Scope NOT IN ('C', 'M')
						THEN 'MemberScope'
					WHEN ISNULL(@StatusId, -1) NOT IN (0, 1)
						THEN 'StatusId'
					WHEN EXISTS (SELECT 1 FROM Member_Type WHERE LTRIM(RTRIM(MemberTypeCode)) = @NewCode
					             AND (@Code = 'Save' OR MemberTypeId <> @MemberTypeId))
						THEN 'DuplicateCode'
					WHEN EXISTS (SELECT 1 FROM Member_Type WHERE LTRIM(RTRIM(MemberTypeName)) = @NewName
					             AND (@Code = 'Save' OR MemberTypeId <> @MemberTypeId))
						THEN 'DuplicateName'
					ELSE '' END;

				IF (@Detail <> '')
					SET @Reason = 3;
			END

			IF (@Reason = 0 AND @Code = 'Update' AND @OldScope <> @Scope)
			BEGIN
				-- A type in use keeps its scope: its rows would be on the wrong page
				SET @CmCount = (SELECT COUNT(*) FROM Committee_Member WITH (HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);
				SET @MmCount = (SELECT COUNT(*) FROM Meeting_Member WITH (HOLDLOCK) WHERE MemberTypeId = @MemberTypeId);
				IF (@CmCount + @MmCount > 0)
				BEGIN
					SET @Reason = 5;
					SET @Detail = CAST(@CmCount AS VARCHAR(12)) + ' committee, ' + CAST(@MmCount AS VARCHAR(12)) + ' meeting';
				END
			END

			IF (@Reason = 0 AND @Code = 'Save')
			BEGIN
				INSERT INTO Member_Type
				(MemberTypeCode, MemberTypeName, StatusId, IsDelete, MemberScope, DisplayOrder, IsReserved,
					CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
				VALUES
				(CAST(@NewCode AS VARCHAR(50)), CAST(@NewName AS VARCHAR(50)), @StatusId, 0, @Scope, @NextOrder, 0,
					GETDATE(), @ActingUserId, GETDATE(), @ActingUserId);
				SET @Result = 1;
			END
			ELSE IF (@Reason = 0 AND @Code = 'Update')
			BEGIN
				-- MasterOrder-Step72: the display order is not written here
				UPDATE Member_Type SET
				MemberTypeCode = CAST(@NewCode AS VARCHAR(50)),
				MemberTypeName = CAST(@NewName AS VARCHAR(50)),
				StatusId = @StatusId,
				MemberScope = @Scope,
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

		RAISERROR('%s', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_DeleteMemberTypeByMemberTypeId (replaced)
-------------------------------------------------------------------------------
GO

-- 5. Member_Type - referenced by Committee_Member and Meeting_Member
-- Delete: an active Admin; not a reserved type, not a type in use (MemberTypes-Step21;
-- RoleAccess-Step40: Admin only since step RA1a, the error re-raised with RAISERROR)
-- MasterOrder-Step72 (step SX8, owner D3 and C2): every row is locked first (the lock of the save and of
-- spr_MoveMemberType); after the delete every row with a higher display order moves up one place.
CREATE OR ALTER PROCEDURE [dbo].[spr_DeleteMemberTypeByMemberTypeId]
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
DECLARE @Rows INT;       -- MasterOrder-Step72
DECLARE @OldOrder INT;   -- MasterOrder-Step72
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
			SAVE TRANSACTION MemberTypeDelete;

		SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
		                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

		IF (@ActingRole IS NULL)
			SET @Reason = 8;
		ELSE IF (@ActingRole <> 'admin')
			SET @Reason = 4;
		ELSE
		BEGIN
			-- MasterOrder-Step72: every row is locked (before: this row only)
			SET @Rows = (SELECT COUNT(*) FROM Member_Type WITH (UPDLOCK, HOLDLOCK));

			SELECT @Reserved = IsReserved, @OldOrder = DisplayOrder FROM Member_Type WHERE MemberTypeId = @MemberTypeId;

			IF (@Reserved IS NULL)
			BEGIN
				SET @Reason = 3;
				SET @Detail = 'NotFound';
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
					SET @Detail = CAST(@CmCount AS VARCHAR(12)) + ' committee, ' + CAST(@MmCount AS VARCHAR(12)) + ' meeting';
				END
				ELSE
				BEGIN
					DELETE FROM Member_Type WHERE MemberTypeId = @MemberTypeId AND IsReserved = 0;
					SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;

					-- MasterOrder-Step72: the gap is closed
					IF (@Result = 1 AND @OldOrder IS NOT NULL)
						UPDATE Member_Type SET DisplayOrder = DisplayOrder - 1 WHERE DisplayOrder > @OldOrder;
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

		RAISERROR('%s', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditDepartment (replaced)
-------------------------------------------------------------------------------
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
-- MasterOrder-Step72 (step SX8, owner D3 and C2): every row is locked first (the lock of the save and of
-- spr_MoveDepartment; before: this row only); after the delete every department with a higher display order moves
-- up one place.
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
DECLARE @OldOrder INT;   -- MasterOrder-Step72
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

		-- MasterOrder-Step72: every row is locked (before: this row only)
		SET @LockId = (SELECT COUNT(*) FROM Department WITH (UPDLOCK, HOLDLOCK));
		SET @OldOrder = (SELECT OrderNo FROM Department WHERE DepartmentId = @DeptId);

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

				-- MasterOrder-Step72: the gap is closed (only when a row was deleted)
				IF (@@ROWCOUNT = 1 AND @OldOrder IS NOT NULL)
					UPDATE Department SET OrderNo = OrderNo - 1 WHERE OrderNo > @OldOrder;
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
-- spr_AddEditSubjectType (replaced)
-------------------------------------------------------------------------------
GO

-- Subject_Type - add / edit.
-- MastersActingUser-Step66 (step SP3b3): the acting user is @CreatedBy (Save) or @UpdatedBy (Update), the session user
-- of the Subject Type page: refused unless an active Admin (Reason 8 or 38); nothing is written. One transaction; one
-- row Result, Reason, ReasonDetail (before, no row).
-- MasterOrder-Step72 (step SX8, owner D3 and C2): a Save locks every row (the lock of spr_MoveSubjectType and of the
-- delete) and gives the new subject type the last display order + 1. @OrderNo is kept for the older callers and
-- ignored; an Update does not write the order (spr_MoveSubjectType moves a row).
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
DECLARE @Rows INT;        -- MasterOrder-Step72
DECLARE @NextOrder INT;   -- MasterOrder-Step72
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
			-- MasterOrder-Step72: every row locked, then the last order + 1
			SET @Rows = (SELECT COUNT(*) FROM Subject_Type WITH (UPDLOCK, HOLDLOCK));
			SET @NextOrder = ISNULL((SELECT MAX(OrderNo) FROM Subject_Type), 0) + 1;

			INSERT INTO Subject_Type
			(SubjectTypeCode, SubjectTypeName, OrderNo,
				StatusId, CreatedOn, CreatedBy)
			VALUES
			(@SubjectTypeCode, @SubjectTypeName, @NextOrder,
				@StatusId, @CreatedOn, @CreatedBy);
			SET @Result = 1;
		END
		ELSE IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			-- MasterOrder-Step72: the display order is not written here
			UPDATE Subject_Type SET
			SubjectTypeCode = @SubjectTypeCode,
			SubjectTypeName = @SubjectTypeName,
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
-- MasterOrder-Step72 (step SX8, owner D3 and C2): every row is locked first (the lock of the save and of
-- spr_MoveSubjectType; before: this row only); after the delete every subject type with a higher display order
-- moves up one place.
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
DECLARE @OldOrder INT;   -- MasterOrder-Step72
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

		-- MasterOrder-Step72: every row is locked (before: this row only)
		SET @LockId = (SELECT COUNT(*) FROM Subject_Type WITH (UPDLOCK, HOLDLOCK));
		SET @OldOrder = (SELECT OrderNo FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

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
			BEGIN
				DELETE FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId;

				-- MasterOrder-Step72: the gap is closed (only when a row was deleted)
				IF (@@ROWCOUNT = 1 AND @OldOrder IS NOT NULL)
					UPDATE Subject_Type SET OrderNo = OrderNo - 1 WHERE OrderNo > @OldOrder;
			END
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
-- spr_MoveDepartment (new)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner D3, R1 to R3, C1, C2): one department moves one place up (@Direction 'U') or
-- down ('D') in the display order, past its neighbour in the whole list (active or not; the page of the list does
-- not matter). @NeighbourId is the neighbour the page showed: when the neighbour is another row now, nothing moves.
-- The acting user as spr_AddEditDepartment: missing, 0 or inactive Reason 8, any role but Admin Reason 4. One
-- transaction; every row is locked first (the lock of the save and of the delete). The two rows swap their numbers
-- in one UPDATE; the moved row gets UpdatedOn and UpdatedBy. No audit row (an Edit of a department writes none).
-- One row Result, Reason, ReasonDetail: Reason 44 the row is already first ('Top') or last ('Bottom'), 45 the
-- neighbour changed, 46 the row no longer exists, 3 'Direction' for another @Direction. Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_MoveDepartment]
@DepartmentId INT,
@NeighbourId INT,
@Direction CHAR(1),
@ActingUserId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @Rows INT;
DECLARE @Found INT;
DECLARE @Order INT;
DECLARE @RealNeighbourId INT;
DECLARE @NeighbourOrder INT;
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
			SAVE TRANSACTION DepartmentMove;

		SET @Rows = (SELECT COUNT(*) FROM Department WITH (UPDLOCK, HOLDLOCK));

		SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
		                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

		SET @Found = 0;
		SELECT @Found = 1, @Order = OrderNo FROM Department WHERE DepartmentId = @DepartmentId;

		IF (ISNULL(@ActingUserId, 0) = 0 OR @ActingRole IS NULL)
			SET @Reason = 8;
		ELSE IF (@ActingRole <> 'admin')
			SET @Reason = 4;
		ELSE IF (ISNULL(@Direction, '') NOT IN ('U', 'D'))
		BEGIN
			SET @Reason = 3;
			SET @Detail = N'Direction';
		END
		ELSE IF (@Found = 0)
			SET @Reason = 46;
		ELSE IF (@Order IS NULL)
			SET @Reason = 45;   -- no place in the order: the list is read again
		ELSE
		BEGIN
			IF (@Direction = 'U')
				SELECT TOP 1 @RealNeighbourId = DepartmentId, @NeighbourOrder = OrderNo FROM Department
				WHERE OrderNo < @Order ORDER BY OrderNo DESC, DepartmentId DESC;
			ELSE
				SELECT TOP 1 @RealNeighbourId = DepartmentId, @NeighbourOrder = OrderNo FROM Department
				WHERE OrderNo > @Order ORDER BY OrderNo, DepartmentId;

			IF (@RealNeighbourId IS NULL)
			BEGIN
				SET @Reason = 44;
				SET @Detail = CASE WHEN @Direction = 'U' THEN N'Top' ELSE N'Bottom' END;
			END
			ELSE IF (@NeighbourId IS NULL OR @RealNeighbourId <> @NeighbourId)
				SET @Reason = 45;
			ELSE
			BEGIN
				UPDATE Department SET
				OrderNo = CASE WHEN DepartmentId = @DepartmentId THEN @NeighbourOrder ELSE @Order END,
				UpdatedOn = CASE WHEN DepartmentId = @DepartmentId THEN GETDATE() ELSE UpdatedOn END,
				UpdatedBy = CASE WHEN DepartmentId = @DepartmentId THEN @ActingUserId ELSE UpdatedBy END
				WHERE DepartmentId IN (@DepartmentId, @RealNeighbourId);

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
			ROLLBACK TRANSACTION DepartmentMove;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_MoveSubjectType (new)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner D3, R1 to R3, C1, C2): one subject type moves one place up (@Direction 'U')
-- or down ('D') in the display order, past its neighbour in the whole list (active or not). @NeighbourId is the
-- neighbour the page showed: when the neighbour is another row now, nothing moves. The acting user as
-- spr_AddEditSubjectType (fn_ActingUserRefusal, Admin: Reason 8 or 38). One transaction; every row is locked first
-- (the lock of the save and of the delete). The two rows swap their numbers in one UPDATE; the moved row gets
-- UpdatedOn and UpdatedBy. No audit row (an Edit of a subject type writes none). One row Result, Reason,
-- ReasonDetail: Reason 44 the row is already first ('Top') or last ('Bottom'), 45 the neighbour changed, 46 the row
-- no longer exists, 3 'Direction' for another @Direction. Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_MoveSubjectType]
@SubjectTypeId INT,
@NeighbourId INT,
@Direction CHAR(1),
@ActingUserId INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Subject Type page, one line (as spr_AddEditSubjectType)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @Rows INT;
DECLARE @Found INT;
DECLARE @Order INT;
DECLARE @RealNeighbourId INT;
DECLARE @NeighbourOrder INT;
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
			SAVE TRANSACTION SubjectTypeMove;

		SET @Rows = (SELECT COUNT(*) FROM Subject_Type WITH (UPDLOCK, HOLDLOCK));

		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		SET @Found = 0;
		SELECT @Found = 1, @Order = OrderNo FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId;

		IF (@Reason = 0)
		BEGIN
			IF (ISNULL(@Direction, '') NOT IN ('U', 'D'))
			BEGIN
				SET @Reason = 3;
				SET @Detail = N'Direction';
			END
			ELSE IF (@Found = 0)
				SET @Reason = 46;
			ELSE IF (@Order IS NULL)
				SET @Reason = 45;   -- no place in the order: the list is read again
			ELSE
			BEGIN
				IF (@Direction = 'U')
					SELECT TOP 1 @RealNeighbourId = SubjectTypeId, @NeighbourOrder = OrderNo FROM Subject_Type
					WHERE OrderNo < @Order ORDER BY OrderNo DESC, SubjectTypeId DESC;
				ELSE
					SELECT TOP 1 @RealNeighbourId = SubjectTypeId, @NeighbourOrder = OrderNo FROM Subject_Type
					WHERE OrderNo > @Order ORDER BY OrderNo, SubjectTypeId;

				IF (@RealNeighbourId IS NULL)
				BEGIN
					SET @Reason = 44;
					SET @Detail = CASE WHEN @Direction = 'U' THEN N'Top' ELSE N'Bottom' END;
				END
				ELSE IF (@NeighbourId IS NULL OR @RealNeighbourId <> @NeighbourId)
					SET @Reason = 45;
				ELSE
				BEGIN
					UPDATE Subject_Type SET
					OrderNo = CASE WHEN SubjectTypeId = @SubjectTypeId THEN @NeighbourOrder ELSE @Order END,
					UpdatedOn = CASE WHEN SubjectTypeId = @SubjectTypeId THEN GETDATE() ELSE UpdatedOn END,
					UpdatedBy = CASE WHEN SubjectTypeId = @SubjectTypeId THEN @ActingUserId ELSE UpdatedBy END
					WHERE SubjectTypeId IN (@SubjectTypeId, @RealNeighbourId);

					SET @Result = 1;
				END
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
			ROLLBACK TRANSACTION SubjectTypeMove;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_MoveMemberType (new)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner D3, Q4, R1 to R3, C1, C2): one member type moves one place up (@Direction
-- 'U') or down ('D') in the display order, one sequence over the whole table (committee and meeting types, active
-- or not, reserved or not: a reserved type can be moved, its id, code and name stay). @NeighbourId is the neighbour
-- the page showed: when the neighbour is another row now, nothing moves. The acting user as spr_AddEditMemberType:
-- missing or inactive Reason 8, any role but Admin Reason 4. One transaction; every row is locked first (the lock
-- of the save and of the delete). The two rows swap their numbers in one UPDATE; the moved row gets UpdatedOn and
-- UpdatedBy. No audit row (an Edit of a member type writes none). One row Result, Reason, ReasonDetail: Reason 44
-- the row is already first ('Top') or last ('Bottom'), 45 the neighbour changed, 46 the row no longer exists,
-- 3 'Direction' for another @Direction. Nothing is written on a refusal.
CREATE OR ALTER PROCEDURE [dbo].[spr_MoveMemberType]
@MemberTypeId INT,
@NeighbourId INT,
@Direction CHAR(1),
@ActingUserId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @Rows INT;
DECLARE @Found INT;
DECLARE @Order INT;
DECLARE @RealNeighbourId INT;
DECLARE @NeighbourOrder INT;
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
			SAVE TRANSACTION MemberTypeMove;

		SET @Rows = (SELECT COUNT(*) FROM Member_Type WITH (UPDLOCK, HOLDLOCK));

		SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
		                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

		SET @Found = 0;
		SELECT @Found = 1, @Order = DisplayOrder FROM Member_Type WHERE MemberTypeId = @MemberTypeId;

		IF (@ActingRole IS NULL)
			SET @Reason = 8;
		ELSE IF (@ActingRole <> 'admin')
			SET @Reason = 4;
		ELSE IF (ISNULL(@Direction, '') NOT IN ('U', 'D'))
		BEGIN
			SET @Reason = 3;
			SET @Detail = N'Direction';
		END
		ELSE IF (@Found = 0)
			SET @Reason = 46;
		ELSE IF (@Order IS NULL)
			SET @Reason = 45;   -- no place in the order: the list is read again
		ELSE
		BEGIN
			IF (@Direction = 'U')
				SELECT TOP 1 @RealNeighbourId = MemberTypeId, @NeighbourOrder = DisplayOrder FROM Member_Type
				WHERE DisplayOrder < @Order ORDER BY DisplayOrder DESC, MemberTypeId DESC;
			ELSE
				SELECT TOP 1 @RealNeighbourId = MemberTypeId, @NeighbourOrder = DisplayOrder FROM Member_Type
				WHERE DisplayOrder > @Order ORDER BY DisplayOrder, MemberTypeId;

			IF (@RealNeighbourId IS NULL)
			BEGIN
				SET @Reason = 44;
				SET @Detail = CASE WHEN @Direction = 'U' THEN N'Top' ELSE N'Bottom' END;
			END
			ELSE IF (@NeighbourId IS NULL OR @RealNeighbourId <> @NeighbourId)
				SET @Reason = 45;
			ELSE
			BEGIN
				UPDATE Member_Type SET
				DisplayOrder = CASE WHEN MemberTypeId = @MemberTypeId THEN @NeighbourOrder ELSE @Order END,
				UpdatedOn = CASE WHEN MemberTypeId = @MemberTypeId THEN GETDATE() ELSE UpdatedOn END,
				UpdatedBy = CASE WHEN MemberTypeId = @MemberTypeId THEN @ActingUserId ELSE UpdatedBy END
				WHERE MemberTypeId IN (@MemberTypeId, @RealNeighbourId);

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
			ROLLBACK TRANSACTION MemberTypeMove;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_GetBackupFolderSeen (new, internal)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner's test D): does SQL Server see a folder there? Internal: only
-- spr_SetBackupFolder calls it (a plain call from a batch, at nest level 1, is refused; for a login that is not a
-- sysadmin only a drive folder is looked up, as spr_SetBackupFolder allows a network folder only from the script run
-- by a sysadmin). @IsFolder: 1 a folder, 0 no folder
-- (it does not exist, or the SQL Server service may not open it), NULL no answer.
-- sys.dm_os_file_exists asks as the SQL Server service and gives the same answer for every login. xp_fileexist is
-- not used: for a login that is not a sysadmin (the site's login) it answers 0 without looking.
-- Kept apart from spr_SetBackupFolder on purpose: on a server without sys.dm_os_file_exists (before SQL Server 2017,
-- or Azure SQL Database) the missing function raises its error here, and spr_SetBackupFolder catches it and answers
-- 'NotChecked'; an object that is missing at run time is not caught by a TRY in the same procedure.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetBackupFolderSeen]
@Folder NVARCHAR(400),
@ActingUserId INT,
@IsFolder INT = NULL OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	SET @IsFolder = NULL;

	IF (@@NESTLEVEL < 2)
	BEGIN
		RAISERROR('spr_GetBackupFolderSeen is internal: only spr_SetBackupFolder calls it. Nothing was looked up.', 16, 1);
		RETURN;
	END

	-- The same acting user as spr_SetBackupFolder: an active Admin (checked there first; again here)
	IF NOT EXISTS (SELECT 1 FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	               WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1 AND r.RoleCode = 'admin')
	BEGIN
		RAISERROR('spr_GetBackupFolderSeen: the acting user is not an active Admin. Nothing was looked up.', 16, 1);
		RETURN;
	END

	-- Allow-list, so that a wrapped call cannot have a host looked up: for a login that is not a sysadmin, only a
	-- drive path (a letter, a colon, a backslash, no other colon, no control character) is looked up; anything else
	-- (\\host, \??\UNC\..., a leading tab) is refused
	IF (ISNULL(IS_SRVROLEMEMBER('sysadmin'), 0) <> 1
	    AND NOT (REPLACE(ISNULL(@Folder, N''), N'/', N'\') COLLATE Latin1_General_BIN LIKE N'[A-Za-z]:\%'
	             AND CHARINDEX(N':', ISNULL(@Folder, N''), 3) = 0
	             AND ISNULL(@Folder, N'') COLLATE Latin1_General_BIN NOT LIKE N'%[' + NCHAR(1) + N'-' + NCHAR(31) + NCHAR(127) + N']%'))
	BEGIN
		RAISERROR('spr_GetBackupFolderSeen: only a folder on a drive is looked up, except for a sysadmin. Nothing was looked up.', 16, 1);
		RETURN;
	END

	SELECT @IsFolder = CASE WHEN f.file_is_a_directory = 1 THEN 1 ELSE 0 END
	FROM sys.dm_os_file_exists(@Folder) f;
END
GO

-------------------------------------------------------------------------------
-- spr_SetBackupFolder (new)
-------------------------------------------------------------------------------
GO

-- MasterOrder-Step72 (step SX8, owner D4, D5, C9, C12): the backup folder of Backup Database, a setting
-- (App_Setting, SettingCode BackupFolder). @Folder is a full folder path on the database server; '' or NULL clears
-- the setting (Backup Database then uses the Web.config BackupFolder key, else SQL Server's default folder).
-- Only an active Admin: Reason 8 (acting user missing or inactive) or 4 (not an Admin).
-- Checks of a folder that is not empty (Reason 3, ReasonDetail the check; nothing is written):
--   'Length'       more than 200 characters
--   'Characters'   a control character, a character the database code page cannot hold, or one of < > " | ? *
--   'Network'      a network (UNC) folder, a path that starts with \\ (/ counts as \), from any caller but the
--                  script run by a sysadmin (owner, C9: the pages take drive folders only). The script is told
--                  apart by two things together: @FromScript = 1 AND the login of the connection is a member of
--                  the sysadmin server role (IS_SRVROLEMEMBER). The flag alone is not trusted: the site's login
--                  is not a sysadmin, so a page (or anything else that runs as the site) cannot pass a network
--                  folder whatever it sends. A network folder is refused before SQL Server looks for it
--                  (nothing is looked up, so the SQL Server service never signs in to a host a page named).
--   'NotFullPath'  not a drive path (C:\...) or, from the script, a UNC path (\\server\share...); / counts as \;
--                  a device path (\\?\, \\.\, \??\), a second colon, or a part that is . or .. is refused too
--   'NotFound'     SQL Server does not see a folder there: it does not exist, or the SQL Server service may not
--                  open it (spr_GetBackupFolderSeen, sys.dm_os_file_exists, as the SQL Server service, the same
--                  answer for every login)
--   'NotChecked'   the folder could not be looked up (the lookup is missing on this server, as before SQL Server
--                  2017 and on Azure SQL Database, or it is denied, or it gave no answer): nothing is saved. Never
--                  'NotFound' when no answer came.
-- The folder of the web site cannot be known here: the pages check it (Sql_Backup_Mgr.IsFolderInside).
-- That SQL Server can WRITE to the folder is not proved here: the first backup proves it.
-- @CheckOnly = 1 ("Check folder"): the checks only, Result 1 and ReasonDetail 'Checked'; nothing is written.
-- A save that changes the value writes, in one transaction, the setting, one Audit_Trail_Master row (Audit_Table
-- 'App_Setting', read by spr_GetAppSetting for "Last changed by") and one Governance_Change_Log row (ChangeType
-- 'ST', SettingCode BackupFolder, old and new value, Source 'spr_SetBackupFolder/page', or, with @FromScript = 1
-- (BMMS-Set-BackupFolder.sql), 'spr_SetBackupFolder/script:' and the login that ran it, ORIGINAL_LOGIN(), cut to
-- the 64 characters of the column: the script acts as the system account, so the row says who ran it).
-- Saving the same value writes none.
-- One row Result, Reason, ReasonDetail (not with @ReturnRow = 0), also in @Result, @Reason and @ReasonDetail.
CREATE OR ALTER PROCEDURE [dbo].[spr_SetBackupFolder]
@Folder NVARCHAR(400),
@ActingUserId INT,
@CheckOnly BIT = 0,
@FromScript BIT = 0,
@ReturnRow BIT = 1,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT,
@ReasonDetail NVARCHAR(2000) = NULL OUTPUT
AS
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @New NVARCHAR(400);
DECLARE @Slash NVARCHAR(400);
DECLARE @OldValue VARCHAR(250);
DECLARE @NewValue VARCHAR(250);
DECLARE @Source VARCHAR(64);
DECLARE @NetworkAllowed BIT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
DECLARE @Ctrl TABLE (Ch NCHAR(1));
DECLARE @IsFolder INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @ReasonDetail = N'';
	SET @New = LTRIM(RTRIM(ISNULL(@Folder, N'')));
	SET @Slash = REPLACE(@New, N'/', N'\');
	SET @Source = CASE WHEN ISNULL(@FromScript, 0) = 1
	                   THEN LEFT('spr_SetBackupFolder/script:' + CAST(ISNULL(ORIGINAL_LOGIN(), N'') AS VARCHAR(128)), 64)
	                   ELSE 'spr_SetBackupFolder/page' END;
	-- A network folder: only the script, run by a sysadmin (the flag of the caller alone is not enough)
	SET @NetworkAllowed = CASE WHEN ISNULL(@FromScript, 0) = 1 AND ISNULL(IS_SRVROLEMEMBER('sysadmin'), 0) = 1 THEN 1 ELSE 0 END;

	SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

	IF (@ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole <> 'admin')
		SET @Reason = 4;
	ELSE IF (@New <> N'')
	BEGIN
		-- Control characters 0 to 31 and 127 (the numbers are made here; no other database is read)
		;WITH d (n) AS (SELECT n FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),
		                (13),(14),(15)) v (n)),
		      num (number) AS (SELECT a.n * 16 + b.n FROM d a CROSS JOIN d b)
		INSERT INTO @Ctrl (Ch)
		SELECT NCHAR(number) FROM num WHERE number BETWEEN 0 AND 31 OR number = 127;

		SET @ReasonDetail =
			CASE
			WHEN LEN(@New) > 200
				THEN N'Length'
			WHEN EXISTS (SELECT 1 FROM @Ctrl c WHERE CHARINDEX(c.Ch, @New COLLATE Latin1_General_BIN) > 0)
			  -- characters the database code page cannot hold come back changed
			  OR CAST(CAST(@New AS VARCHAR(400)) AS NVARCHAR(400)) COLLATE Latin1_General_BIN <> @New COLLATE Latin1_General_BIN
			  OR @New COLLATE Latin1_General_BIN LIKE N'%[<>"|?*]%'
				THEN N'Characters'
			WHEN @Slash LIKE N'\\%' AND @NetworkAllowed = 0
				THEN N'Network'
			WHEN NOT (@Slash COLLATE Latin1_General_BIN LIKE N'[A-Za-z]:\%'
			          OR (@Slash LIKE N'\\[^\]%' AND @Slash NOT LIKE N'\\.\%'))
			  OR CHARINDEX(N':', @Slash, 3) > 0
			  OR N'\' + @Slash + N'\' LIKE N'%\..\%'
			  OR N'\' + @Slash + N'\' LIKE N'%\.\%'
				THEN N'NotFullPath'
			ELSE N'' END;

		IF (@ReasonDetail <> N'')
			SET @Reason = 3;
		ELSE
		BEGIN
			-- Does SQL Server see a folder there? (as the SQL Server service; not a proof that it can write). An error
			-- of the lookup (a missing function included: it is raised in spr_GetBackupFolderSeen) and an empty
			-- answer give 'NotChecked', never 'NotFound'.
			BEGIN TRY
				SET @IsFolder = NULL;
				EXEC dbo.spr_GetBackupFolderSeen @Folder = @New, @ActingUserId = @ActingUserId, @IsFolder = @IsFolder OUTPUT;

				IF (@IsFolder IS NULL)
				BEGIN
					SET @Reason = 3;
					SET @ReasonDetail = N'NotChecked';
				END
				ELSE IF (@IsFolder <> 1)
				BEGIN
					SET @Reason = 3;
					SET @ReasonDetail = N'NotFound';
				END
			END TRY
			BEGIN CATCH
				SET @Reason = 3;
				SET @ReasonDetail = N'NotChecked';
			END CATCH
		END
	END

	IF (@Reason = 0 AND ISNULL(@CheckOnly, 0) = 1)
	BEGIN
		SET @Result = 1;
		SET @ReasonDetail = N'Checked';
	END
	ELSE IF (@Reason = 0)
	BEGIN
		IF (@@TRANCOUNT = 0)
			SET @OwnTransaction = 1;
		ELSE
			SET @OwnTransaction = 0;

		BEGIN TRY
			IF (@OwnTransaction = 1)
				BEGIN TRANSACTION;
			ELSE
				SAVE TRANSACTION BackupFolderSave;

			SET @NewValue = CAST(@New AS VARCHAR(250));
			SET @OldValue = (SELECT SettingValue FROM App_Setting WITH (UPDLOCK, HOLDLOCK) WHERE SettingCode = 'BackupFolder');

			IF (@OldValue IS NULL)
				INSERT INTO App_Setting (SettingCode, SettingValue, Description)
				VALUES ('BackupFolder', @NewValue, 'Backup folder on the database server, a full folder path; empty: the Web.config BackupFolder key, else SQL Server''s default backup folder (MasterOrder-Step72)');
			ELSE
				UPDATE App_Setting SET SettingValue = @NewValue WHERE SettingCode = 'BackupFolder';

			IF (CAST(ISNULL(@OldValue, '') AS VARCHAR(250)) COLLATE Latin1_General_BIN <> @NewValue COLLATE Latin1_General_BIN)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'App_Setting', 'SettingCode', 'BackupFolder', 'SettingValue', ISNULL(@OldValue, ''), @NewValue, @ActingUserId, GETDATE());

				EXEC dbo.spr_WriteGovernanceChange @ActingUserId = @ActingUserId, @Source = @Source,
				     @ChangeType = 'ST', @SettingCode = 'BackupFolder', @OldValue = @OldValue, @NewValue = @NewValue;
			END

			SET @Result = 1;

			IF (@OwnTransaction = 1)
				COMMIT TRANSACTION;
		END TRY
		BEGIN CATCH
			SET @Result = 0;

			IF (@OwnTransaction = 1)
			BEGIN
				IF (@@TRANCOUNT > 0)
					ROLLBACK TRANSACTION;
			END
			ELSE IF (XACT_STATE() = 1)
				ROLLBACK TRANSACTION BackupFolderSave;

			SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
			IF (@ErrSev > 18) SET @ErrSev = 18;
			IF (@ErrState < 1) SET @ErrState = 1;
			RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
			RETURN;
		END CATCH
	END

	IF (ISNULL(@ReturnRow, 1) = 1)
		SELECT @Result AS Result, @Reason AS Reason, CAST(@ReasonDetail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Installed INT;
DECLARE @Kept INT;
DECLARE @Bad INT;

SELECT @Installed = COUNT(*)
FROM (VALUES ('fn_NextMemberTypeCode'), ('spr_GetNextMemberTypeCode'), ('spr_GetMemberType'), ('spr_AddEditMemberType'),
             ('spr_DeleteMemberTypeByMemberTypeId'), ('spr_AddEditDepartment'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'), ('spr_MoveDepartment'),
             ('spr_MoveSubjectType'), ('spr_MoveMemberType'), ('spr_SetBackupFolder'),
             ('spr_GetBackupFolderSeen')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MasterOrder-Step72%';

-- The markers of the steps that last wrote each text are kept (BMMS-Check-InstalledSteps.sql reads them)
SELECT @Kept = COUNT(*)
FROM (VALUES ('spr_GetMemberType', 'MemberTypes-Step21'),
             ('spr_AddEditMemberType', 'MemberTypes-Step21'), ('spr_AddEditMemberType', 'RoleAccess-Step40'),
             ('spr_AddEditMemberType', 'DatabaseLocal-Step57'),
             ('spr_DeleteMemberTypeByMemberTypeId', 'MemberTypes-Step21'), ('spr_DeleteMemberTypeByMemberTypeId', 'RoleAccess-Step40'),
             ('spr_AddEditDepartment', 'GovernanceLog-Step56'),
             ('spr_DeleteDepartmentByDeptId', 'UserHistory-Step39'), ('spr_DeleteDepartmentByDeptId', 'MastersActingUser-Step66'),
             ('spr_AddEditSubjectType', 'MastersActingUser-Step66'),
             ('spr_DeleteSubjectTypeBySubjectTypeId', 'MastersActingUser-Step66')) k(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') LIKE '%' + k.Marker + '%';

-- 1..n, no gaps, no duplicates, in each of the three tables; the keep table and the setting row
SET @Bad = 0;
IF EXISTS (SELECT 1 FROM (SELECT OrderNo, ROW_NUMBER() OVER (ORDER BY OrderNo, DepartmentId) AS N FROM dbo.Department) x WHERE x.OrderNo IS NULL OR x.OrderNo <> x.N)
    SET @Bad = @Bad + 1;
IF EXISTS (SELECT 1 FROM (SELECT OrderNo, ROW_NUMBER() OVER (ORDER BY OrderNo, SubjectTypeId) AS N FROM dbo.Subject_Type) x WHERE x.OrderNo IS NULL OR x.OrderNo <> x.N)
    SET @Bad = @Bad + 1;
IF EXISTS (SELECT 1 FROM (SELECT DisplayOrder, ROW_NUMBER() OVER (ORDER BY DisplayOrder, MemberTypeId) AS N FROM dbo.Member_Type) x WHERE x.DisplayOrder IS NULL OR x.DisplayOrder <> x.N)
    SET @Bad = @Bad + 1;
IF (OBJECT_ID('dbo.Step72_Order_Keep') IS NULL)
    SET @Bad = @Bad + 1;
IF NOT EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'BackupFolder')
    SET @Bad = @Bad + 1;

IF (@Installed = 14 AND @Kept = 11 AND @Bad = 0)
    PRINT 'Step 72 installed: 14 objects carry the marker MasterOrder-Step72 and keep their earlier markers; the three masters are numbered 1..n. Put the SX8 build in place now.';
ELSE
    RAISERROR('Step 72 is not complete: %d of 14 objects carry the marker MasterOrder-Step72, %d of 11 earlier markers are kept, %d of 5 data checks failed. Read the messages above and run the script again.', 16, 1, @Installed, @Kept, @Bad);
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Bmms72_TextHash') IS NOT NULL DROP PROCEDURE #Bmms72_TextHash;
GO

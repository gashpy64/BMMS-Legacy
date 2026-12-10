/* ============================================================================
   BMMS - Rollback of step 68 (step MD1, in-use flag in the master lists)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the baseline text of the 7 list procedures that
   BMMS-Fix-MastersInUse-Step68.sql replaced, and drops the 2 procedures it
   created:
     put back   spr_GetDepartment, spr_GetDesignation, spr_GetSubjectType,
                spr_GetDecisionType, spr_GetMember, spr_GetCommittee,
                spr_GetMeetingMemberByMeetingId
     dropped    spr_GetCommitteeMemberForUnTag, spr_GetMeetingListForMaster

   The baseline texts are in this file. No other script of the repository
   holds them: they are the texts of the database before the numbered steps
   (read from BMMS_Test at step 67 on 2026-12-10; BMMS_Quality has the same
   texts, SHA-1 for SHA-1). Each is put back with ALTER PROCEDURE, which
   keeps the permissions and stores the text exactly as before (SQL Server
   stores an ALTER as CREATE). The file is LF and has no trailing spaces:
   the script turns each LF back into CR LF and each ~s~ back into the space
   that ended a line, then checks the SHA-1 of every text put back against
   the baseline. A text that was not changed by step 68 is left as it is.

   Put back the step 67 site as well: the MD1 pages of Committee Member Tag /
   UnTag and Meeting Master call the 2 dropped procedures. The other MD1
   pages read CanDelete only when the column is there, so they work on the
   baseline lists (Delete then shows on every row, as before step 68).

   It stops, changing nothing, when one of the 7 is neither at its step 68
   text nor at its baseline text, or when one of the 2 exists without the
   step 68 marker. All changes are made in one transaction.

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

IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
CREATE TABLE #Base (Name SYSNAME, Hash VARCHAR(42), Def NVARCHAR(MAX));
GO

-------------------------------------------------------------------------------
-- The baseline texts (LF, a line-ending space written as ~s~)
-------------------------------------------------------------------------------
-- spr_GetDepartment, SHA-1 0x655EDFFC4116D45F55EE64BC0C1D2A4371CF06DC
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetDepartment', '0x655EDFFC4116D45F55EE64BC0C1D2A4371CF06DC', N'







CREATE PROCEDURE [dbo].[spr_GetDepartment]
@StatusId INT
AS
BEGIN

	IF (@StatusId = -1)
	BEGIN
		SELECT
		DepartmentId, DepartmentCode, DepartmentName,~s~
		OrderNo, StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Department
		ORDER BY OrderNo;
	END

	IF (@StatusId > -1)
	BEGIN
		SELECT
		DepartmentId, DepartmentCode, DepartmentName,~s~
		OrderNo, StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Department
		WHERE @StatusId = StatusId
		ORDER BY OrderNo;
	END
END










');
-- spr_GetDesignation, SHA-1 0x4C741F7F786E290CA487E922A80BC37F59D9CEB8
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetDesignation', '0x4C741F7F786E290CA487E922A80BC37F59D9CEB8', N'

CREATE PROCEDURE [dbo].[spr_GetDesignation]
@StatusId INT
AS
BEGIN

	IF (@StatusId = -1)
	BEGIN
		SELECT
		DesignationId, DesignationCode, DesignationName,~s~
		StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Designation
		ORDER BY DesignationCode;
	END

	IF (@StatusId > -1)
	BEGIN
		SELECT
		DesignationId, DesignationCode, DesignationName,~s~
		StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Designation
		WHERE @StatusId = StatusId
		ORDER BY DesignationCode;
	END
END











');
-- spr_GetSubjectType, SHA-1 0xF3BC4B425B1DB33D146A2CE0A8AAF234F60DE8BC
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetSubjectType', '0xF3BC4B425B1DB33D146A2CE0A8AAF234F60DE8BC', N'








CREATE PROCEDURE [dbo].[spr_GetSubjectType]
AS
BEGIN
	SELECT
	SubjectTypeId, SubjectTypeCode, SubjectTypeName,~s~
	OrderNo, StatusId,
	(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
		AND MainCode = ''Status'') AS StatusName
	FROM Subject_Type~s~
	ORDER BY OrderNo;
END











');
-- spr_GetDecisionType, SHA-1 0xD113CCEE6AC42FE3E319E6AAEF5F80BB9CE44C44
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetDecisionType', '0xD113CCEE6AC42FE3E319E6AAEF5F80BB9CE44C44', N'
CREATE PROCEDURE [dbo].[spr_GetDecisionType]
@StatusId INT
AS
BEGIN

	IF (@StatusId = -1)
	BEGIN
		SELECT
		DecisionTypeId, DecisionTypeCode, DecisionTypeName, StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Decision_Type~s~
		ORDER BY DecisionTypeCode;
	END

	IF (@StatusId > -1)
	BEGIN
		SELECT
		DecisionTypeId, DecisionTypeCode, DecisionTypeName, StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Decision_Type~s~
		WHERE @StatusId = StatusId
		ORDER BY DecisionTypeCode;
	END
END












');
-- spr_GetMember, SHA-1 0x64DD9EEA7E1AA3041D2A98B36EF91A638A4A6B23
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetMember', '0x64DD9EEA7E1AA3041D2A98B36EF91A638A4A6B23', N'
CREATE PROCEDURE [dbo].[spr_GetMember]
@StatusId INT
AS
BEGIN

	IF (@StatusId = -1)
	BEGIN
		SELECT
		*
		FROM View_Member
		ORDER BY MemberCode;
	END

	IF (@StatusId > -1)
	BEGIN
		SELECT
		*
		FROM View_Member
		WHERE @StatusId = StatusId
		ORDER BY MemberCode;
	END
END











');
-- spr_GetCommittee, SHA-1 0x748C15819EE3D20E00CBE451319655EAAE6591B9
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetCommittee', '0x748C15819EE3D20E00CBE451319655EAAE6591B9', N'

CREATE PROCEDURE [dbo].[spr_GetCommittee]
@StatusId INT
AS
BEGIN

	IF (@StatusId = -1)
	BEGIN
		SELECT
		*,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Committee
		ORDER BY CommitteeCode;
	END

	IF (@StatusId > -1)
	BEGIN
		SELECT *,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = StatusId
			AND MainCode = ''Status'') AS StatusName
		FROM Committee
		WHERE @StatusId = StatusId
		ORDER BY CommitteeCode;
	END
END

');
-- spr_GetMeetingMemberByMeetingId, SHA-1 0x893D9A5D0CD2FDC1D2BC09520FC719274ED2EEAA
INSERT INTO #Base (Name, Hash, Def) VALUES ('spr_GetMeetingMemberByMeetingId', '0x893D9A5D0CD2FDC1D2BC09520FC719274ED2EEAA', N'










CREATE PROCEDURE [dbo].[spr_GetMeetingMemberByMeetingId]
@MeetingId INT
AS
BEGIN
	SELECT
	*
	FROM View_Meeting_Member~s~
	WHERE MeetingId = @MeetingId;
END












');
GO

-------------------------------------------------------------------------------
-- Checks, then the rollback in one transaction
-------------------------------------------------------------------------------
DECLARE @Bad NVARCHAR(2000), @Clash NVARCHAR(2000), @Name SYSNAME, @Hash VARCHAR(42), @Def NVARCHAR(MAX), @At INT;
DECLARE @Restored INT = 0, @Dropped INT = 0, @Wrong NVARCHAR(2000), @Db SYSNAME = DB_NAME(), @BaseCount INT;

SELECT @Bad = ISNULL(@Bad + ', ', '') + b.Name
FROM #Base b
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%MastersInUse-Step68%'
  AND ISNULL(CONVERT(VARCHAR(42), HASHBYTES('SHA1', CAST(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)) AS VARBINARY(MAX))), 1), 'missing') <> b.Hash;

SELECT @Clash = ISNULL(@Clash + ', ', '') + n.Name
FROM (VALUES ('spr_GetCommitteeMemberForUnTag'), ('spr_GetMeetingListForMaster')) n(Name)
WHERE OBJECT_ID('dbo.' + n.Name) IS NOT NULL
  AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + n.Name)), '') NOT LIKE '%MastersInUse-Step68%';

SET @BaseCount = (SELECT COUNT(*) FROM #Base);
IF (@BaseCount <> 7)
BEGIN
    RAISERROR('The baseline texts of this file are not complete (%d of 7). Nothing was changed.', 16, 1, @BaseCount);
END
ELSE IF (@Bad IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at the step 68 text nor at their baseline text in "%s": %s. Nothing was changed.', 16, 1, @Db, @Bad);
END
ELSE IF (@Clash IS NOT NULL)
BEGIN
    RAISERROR('These procedures exist without the step 68 marker: %s. Nothing was changed.', 16, 1, @Clash);
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT Name, Def FROM #Base
            WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + Name)), '') LIKE '%MastersInUse-Step68%'
            ORDER BY Name;
        OPEN BaseCursor;
        FETCH NEXT FROM BaseCursor INTO @Name, @Def;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @Def = REPLACE(REPLACE(@Def, N'~s~', N' '), NCHAR(10), NCHAR(13) + NCHAR(10));
            SET @At = CHARINDEX(N'CREATE PROCEDURE', @Def);
            IF (@At = 0)
                RAISERROR('The baseline text of %s has no CREATE PROCEDURE.', 16, 1, @Name);
            SET @Def = STUFF(@Def, @At, LEN(N'CREATE'), N'ALTER');
            EXEC sp_executesql @Def;
            SET @Restored = @Restored + 1;
            FETCH NEXT FROM BaseCursor INTO @Name, @Def;
        END
        CLOSE BaseCursor;
        DEALLOCATE BaseCursor;

        IF (OBJECT_ID('dbo.spr_GetCommitteeMemberForUnTag') IS NOT NULL)
        BEGIN
            DROP PROCEDURE dbo.spr_GetCommitteeMemberForUnTag;
            SET @Dropped = @Dropped + 1;
        END
        IF (OBJECT_ID('dbo.spr_GetMeetingListForMaster') IS NOT NULL)
        BEGIN
            DROP PROCEDURE dbo.spr_GetMeetingListForMaster;
            SET @Dropped = @Dropped + 1;
        END

        -- Every text exactly the baseline (SHA-1), or nothing is kept
        SELECT @Wrong = ISNULL(@Wrong + ', ', '') + b.Name
        FROM #Base b
        WHERE ISNULL(CONVERT(VARCHAR(42), HASHBYTES('SHA1', CAST(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)) AS VARBINARY(MAX))), 1), 'missing') <> b.Hash;
        IF (@Wrong IS NOT NULL)
            RAISERROR('Not identical to the baseline after the rollback: %s.', 16, 1, @Wrong);

        COMMIT TRANSACTION;
        PRINT 'Step 68 rolled back: ' + CAST(@Restored AS VARCHAR(4)) + ' procedures put back, ' + CAST(@Dropped AS VARCHAR(4))
            + ' dropped; the 7 texts are identical to the baseline (SHA-1).';
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR('Step 68 rollback failed and was undone, nothing was changed: %s', 16, 1, @Msg);
    END CATCH
END
GO

DROP TABLE #Base;
GO

SET NOEXEC OFF;
GO

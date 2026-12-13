/* ============================================================================
   BMMS - Rollback of step 73 (step SX9, report order and Controller-approved
   items only)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the text each of the 3 procedures had at step 72, before
   BMMS-Fix-ReportSort-Step73.sql replaced it:
     step 54 text (BMMS-Fix-ManagerScope-Step54.sql)
                spr_GetAgendaReport, spr_GetMinutesReportByUser
     step 41 text (BMMS-Fix-ReportAccess-Step41.sql)
                spr_GetMinutesReportAllStatus
   The reports then list again in the order before step 73 (Agenda Summary
   of several meetings by DepartmentId; no Agenda No tie-break), and an
   approved item without a Subject No is listed again. No data is changed.

   The texts are in this file, read from BMMS_Test at step 72 on 2026-12-13
   (BMMS_Quality identical). Each is put back with ALTER PROCEDURE, which
   keeps the permissions and stores the text as before (SQL Server stores an
   ALTER as CREATE). The file is LF and has no trailing spaces: the script
   turns each ~s~ and ~t~ back into the space or tab that ended a line, each
   LF back into CR LF for a text that was stored with CR LF (column Crlf),
   then checks the SHA-1 of every text put back. The SHA-1 is taken as in the
   Fix script: CR, the spaces and tabs at the end of every line and the blank
   lines and whitespace at the end of the text removed. A text that step 73
   did not change is left as it is.

   Put back the step 72 site (the SX8 build) FIRST: the SX9 pages pass
   @SortBy, which the step 54 text of spr_GetAgendaReport does not take.

   It stops, changing nothing, when none of the 3 carries the step 73 marker
   (step 73 is not installed, or it was already rolled back), or when one of
   the 3 neither carries the step 73 marker nor is at its step 72 text. All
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
-- #Bmms73_TextHash (a temporary procedure of this window only; dropped at the end): the SHA-1 of a procedure's text
-- after CR is removed, the spaces and tabs at the end of every line are removed and the blank lines and whitespace
-- at the end of the text are removed (the rule for every SX batch: a BACPAC deploy to Azure drops the blank lines
-- after END). The text is hashed in pieces of 4,000 characters and the piece hashes are hashed again, so it also
-- runs where HASHBYTES takes no more than 8,000 bytes. 'missing' when the procedure does not exist.
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#Bmms73_TextHash') IS NOT NULL DROP PROCEDURE #Bmms73_TextHash;
GO
CREATE PROCEDURE #Bmms73_TextHash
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
-- The step 72 texts (LF, a line-ending space written as ~s~, a line-ending tab as ~t~)
-------------------------------------------------------------------------------
-- spr_GetAgendaReport (step 54 text), SHA-1 0x7E772E0D40A9B9CFB0E31ECE3B81B48B35C20528
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetAgendaReport', '0x7E772E0D40A9B9CFB0E31ECE3B81B48B35C20528', 0, N'
-------------------------------------------------------------------------------
-- Reports: Agenda Summary and Agenda Details (ManagerScope-Step54, step UD1c)
-------------------------------------------------------------------------------
-- The approved items (AgendaStatusCode ''ACA'') of View_Agenda, with the filters the page built as SQL text before:
--   @CommitteeId     0 or less: no rows (the page always asks for a committee)
--   @DepartmentId    0 or less (- All - / All my departments): every department of the acting user''s scope
--   @MeetingNoSearch 0: one meeting (@MeetingId; 0 or less = every meeting)
--                    1: @FromMeetingId to @ToMeetingId
--   @SubjectNoSearch 1: subject numbers @FromSubjectNo to @ToSubjectNo
--   @OrderBy         1: committee, meeting, subject number (Summary of one meeting, Details); 2: department,
--                    meeting, subject number (Summary of every meeting or of a range)
-- The scope is read in the database from the acting user: the Controller every department; a Manager the
-- departments of fn_ManagerDepartments only, and a department outside them is refused. Reason 8: acting user
-- missing, inactive or the protected system account; Reason 4: another role, or a Manager''s department that is not
-- his; then no rows.
CREATE   PROCEDURE [dbo].[spr_GetAgendaReport]
@ActingUserId INT = NULL,
@CommitteeId INT = NULL,
@DepartmentId INT = NULL,
@MeetingNoSearch INT = NULL,
@MeetingId INT = NULL,
@FromMeetingId INT = NULL,
@ToMeetingId INT = NULL,
@SubjectNoSearch INT = NULL,
@FromSubjectNo INT = NULL,
@ToSubjectNo INT = NULL,
@OrderBy INT = 1,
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
	ELSE IF (@ActingRole NOT IN (''controller'', ''manager''))
		SET @Reason = 4;
	ELSE IF (@ActingRole = ''manager'' AND ISNULL(@DepartmentId, 0) > 0
	         AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md WHERE md.DepartmentId = @DepartmentId))
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT
	v.*
	FROM View_Agenda v
	WHERE @Result = 1
	AND ISNULL(@CommitteeId, 0) > 0
	AND v.AgendaStatusCode = ''ACA''
	AND v.CommitteeId = @CommitteeId
	AND (ISNULL(@DepartmentId, 0) <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@ActingRole = ''controller''
	     OR v.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))
	AND (ISNULL(@MeetingNoSearch, 0) <> 0 OR ISNULL(@MeetingId, 0) <= 0 OR v.MeetingId = @MeetingId)
	AND (ISNULL(@MeetingNoSearch, 0) <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)
	AND (ISNULL(@SubjectNoSearch, 0) <> 1 OR v.SubjectNo BETWEEN @FromSubjectNo AND @ToSubjectNo)
	ORDER BY CASE WHEN @OrderBy = 2 THEN v.DepartmentId ELSE v.CommitteeId END, v.MeetingId, v.SubjectNo;
END
');
GO

-- spr_GetMinutesReportByUser (step 54 text), SHA-1 0x41ABC6DFC459C882DE201670D4EA9682B8DDBD41
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetMinutesReportByUser', '0x41ABC6DFC459C882DE201670D4EA9682B8DDBD41', 0, N'
-------------------------------------------------------------------------------
-- Reports: Minutes and Minutes Extract by the acting user (ManagerScope-Step54, step UD1c)
-------------------------------------------------------------------------------
-- The rows of spr_GetMinutesReport (step 22: only meetings whose minutes are finalized or confirmed; the same
-- filters and order), limited by the acting user''s scope as spr_GetAgendaReport: the Controller every department,
-- a Manager the departments of fn_ManagerDepartments (a department outside them is refused). The Controller''s and
-- Management''s Minutes report in every status stays spr_GetMinutesReportAllStatus (step 41). spr_GetMinutesReport
-- is kept unchanged. Reason 8: acting user missing, inactive or the protected system account; Reason 4: another
-- role, or a Manager''s department that is not his; then no rows.
CREATE   PROCEDURE [dbo].[spr_GetMinutesReportByUser]
@ActingUserId INT = NULL,
@CommitteeId INT = NULL,
@DepartmentId INT = NULL,
@MeetingNoSearch INT = NULL,
@MeetingId INT = NULL,
@FromMeetingId INT = NULL,
@ToMeetingId INT = NULL,
@SubjectNoSearch INT = NULL,
@FromSubjectNo INT = NULL,
@ToSubjectNo INT = NULL,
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
	ELSE IF (@ActingRole NOT IN (''controller'', ''manager''))
		SET @Reason = 4;
	ELSE IF (@ActingRole = ''manager'' AND ISNULL(@DepartmentId, 0) > 0
	         AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md WHERE md.DepartmentId = @DepartmentId))
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT
	v.*
	FROM View_Minute v
	INNER JOIN Meeting m ON m.MeetingId = v.MeetingId
	WHERE @Result = 1
	AND ISNULL(@CommitteeId, 0) > 0
	AND v.CommitteeId = @CommitteeId
	AND ISNULL(m.MinutesStatus, ''Open'') IN (''F'', ''C'')
	AND (ISNULL(@DepartmentId, 0) <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@ActingRole = ''controller''
	     OR v.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))
	AND (ISNULL(@MeetingNoSearch, 0) <> 0 OR ISNULL(@MeetingId, 0) <= 0 OR v.MeetingId = @MeetingId)
	AND (ISNULL(@MeetingNoSearch, 0) <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)
	AND (ISNULL(@SubjectNoSearch, 0) <> 1 OR v.SubjectNo BETWEEN @FromSubjectNo AND @ToSubjectNo)
	ORDER BY v.CommitteeId, v.MeetingId, v.SubjectNo;
END
');
GO

-- spr_GetMinutesReportAllStatus (step 41 text), SHA-1 0x439A30534A249A4AE7A4C9E447527E0F0A14EB72
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetMinutesReportAllStatus', '0x439A30534A249A4AE7A4C9E447527E0F0A14EB72', 0, N'
-- Minutes report, every status (ReportAccess-Step41, step RA1b): the minutes rows for the Controller and
-- Management only. Same filters and order as spr_GetMinutesReport (step 22) without its finalised / confirmed
-- filter; MinutesStatus and MinutesStatusMark added:
--   @CommitteeId     0 or less: no rows (the page always asks for a committee)
--   @DepartmentId    0 or less (- All -): every department
--   @MeetingNoSearch 0: one meeting (@MeetingId; 0 or less = every meeting)
--                    1: @FromMeetingId to @ToMeetingId
--   @SubjectNoSearch 1: subject numbers @FromSubjectNo to @ToSubjectNo
-- Reason 8: acting user missing or inactive; Reason 4: another role; then no rows.
CREATE   PROCEDURE [dbo].[spr_GetMinutesReportAllStatus]
@CommitteeId INT,
@DepartmentId INT,
@MeetingNoSearch INT,
@MeetingId INT,
@FromMeetingId INT,
@ToMeetingId INT,
@SubjectNoSearch INT,
@FromSubjectNo INT,
@ToSubjectNo INT,
@ActingUserId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @ActingRole VARCHAR(50);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

	IF (@ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole NOT IN (''controller'', ''mgmt''))
		SET @Reason = 4;
	ELSE
	BEGIN
		SET @Reason = 0;
		SET @Result = 1;
	END

	SELECT
	v.*,
	m.MinutesStatus,
	CAST(CASE ISNULL(m.MinutesStatus, ''Open'') WHEN ''F'' THEN ''Finalised'' WHEN ''C'' THEN ''Confirmed''
	     ELSE ''Draft (not finalised)'' END AS VARCHAR(30)) AS MinutesStatusMark
	FROM View_Minute v
	INNER JOIN Meeting m ON m.MeetingId = v.MeetingId
	WHERE @Result = 1
	AND @CommitteeId > 0
	AND v.CommitteeId = @CommitteeId
	AND (@DepartmentId <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@MeetingNoSearch <> 0 OR @MeetingId <= 0 OR v.MeetingId = @MeetingId)
	AND (@MeetingNoSearch <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)
	AND (@SubjectNoSearch <> 1 OR v.SubjectNo BETWEEN @FromSubjectNo AND @ToSubjectNo)
	ORDER BY v.CommitteeId, v.MeetingId, v.SubjectNo;
END
');
GO


-------------------------------------------------------------------------------
-- Checks, then the rollback in one transaction
-------------------------------------------------------------------------------
DECLARE @Bad NVARCHAR(2000), @Name SYSNAME, @Def NVARCHAR(MAX), @Crlf INT, @At INT, @Head INT, @Got VARCHAR(42);
DECLARE @Restored INT = 0, @Wrong NVARCHAR(2000), @Db SYSNAME = DB_NAME(), @BaseCount INT, @Marked INT;

-- The SHA-1 of each text as it is now
DECLARE NowCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM #Base;
OPEN NowCursor;
FETCH NEXT FROM NowCursor INTO @Name;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    EXEC #Bmms73_TextHash @Name, @Got OUTPUT;
    UPDATE #Base SET Now = @Got WHERE Name = @Name;
    FETCH NEXT FROM NowCursor INTO @Name;
END
CLOSE NowCursor;
DEALLOCATE NowCursor;

SELECT @Bad = ISNULL(@Bad + ', ', '') + b.Name
FROM #Base b
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%ReportSort-Step73%'
  AND ISNULL(b.Now, 'missing') <> b.Hash;

SET @BaseCount = (SELECT COUNT(*) FROM #Base);
SET @Marked = (SELECT COUNT(*) FROM #Base b
               WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') LIKE '%ReportSort-Step73%');

IF (@BaseCount <> 3)
BEGIN
    RAISERROR('The step 72 texts of this file are not complete (%d of 3). Nothing was changed.', 16, 1, @BaseCount);
END
ELSE IF (@Bad IS NOT NULL)
BEGIN
    RAISERROR('These procedures neither carry the step 73 marker nor are at their step 72 text in "%s": %s. Nothing was changed.', 16, 1, @Db, @Bad);
END
ELSE IF (@Marked = 0)
BEGIN
    RAISERROR('Step 73 is not installed in "%s" (no procedure carries the marker ReportSort-Step73): it was not installed or was already rolled back. Nothing was changed.', 16, 1, @Db);
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT Name, Def, Crlf FROM #Base
            WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + Name)), '') LIKE '%ReportSort-Step73%'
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
                RAISERROR('The step 72 text of %s has no CREATE PROCEDURE [dbo].[name].', 16, 1, @Name);
            SET @Def = STUFF(@Def, @At, 6, N'ALTER');
            EXEC sp_executesql @Def;
            SET @Restored = @Restored + 1;
            FETCH NEXT FROM BaseCursor INTO @Name, @Def, @Crlf;
        END
        CLOSE BaseCursor;
        DEALLOCATE BaseCursor;

        -- Every text the step 72 text (SHA-1), or nothing is kept
        DECLARE CheckCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Name FROM #Base;
        OPEN CheckCursor;
        FETCH NEXT FROM CheckCursor INTO @Name;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            EXEC #Bmms73_TextHash @Name, @Got OUTPUT;
            IF NOT EXISTS (SELECT 1 FROM #Base WHERE Name = @Name AND Hash = @Got)
                SET @Wrong = ISNULL(@Wrong + ', ', '') + @Name;
            FETCH NEXT FROM CheckCursor INTO @Name;
        END
        CLOSE CheckCursor;
        DEALLOCATE CheckCursor;

        IF (@Wrong IS NOT NULL)
            RAISERROR('Not identical to the step 72 text after the rollback: %s.', 16, 1, @Wrong);

        COMMIT TRANSACTION;
        PRINT 'Step 73 rolled back: ' + CAST(@Restored AS VARCHAR(4))
            + ' procedures put back; the 3 texts are identical to their step 72 texts (SHA-1).';
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR('Step 73 rollback failed and was undone, nothing was changed: %s', 16, 1, @Msg);
    END CATCH
END
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
IF OBJECT_ID('tempdb..#Bmms73_TextHash') IS NOT NULL DROP PROCEDURE #Bmms73_TextHash;
GO
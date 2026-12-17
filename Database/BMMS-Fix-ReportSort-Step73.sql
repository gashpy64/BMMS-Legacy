/* ============================================================================
   BMMS - Report order and Controller-approved items only (step 73, step SX9)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner brief SX9 (decisions D1 to D6; plan approved 2026-12-13 with
   the answers 1 to 5 and the conditions C1 to C8).

   D6 Agenda Summary, Agenda Details, Minutes and Minutes Extract list only
      items approved by the Controller that have a Subject No
      (AgendaStatusCode 'ACA' and SubjectNo greater than 0). An item without a
      Subject No is not listed. The filter is in the procedures, so the View
      list and the printed or generated file get the same items.
   D1 Minutes and Minutes Extract: inside each meeting, Subject No order (a
      number), ties by Agenda No.
   D2, D3, D4 Agenda Summary and Agenda Details take a sort (@SortBy):
        1 Agenda No (the default), 2 Subject No,
        3 Department (Department.OrderNo, the print order of Department
          Master), 4 Subject Type (Subject_Type.OrderNo).
      Meetings keep their order (MeetingId, owner answer 5); the sort applies
      inside each meeting. Agenda Summary of several meetings keeps its
      department pages (owner answer 2): department first (Department.OrderNo,
      was DepartmentId), then the meeting, then the sort.
   Agenda No sorts by the number after its last "-" (the whole value when it
   has no "-"), as step AP2 does on Agenda Approval: an Agenda No whose part is
   not all digits, or has more than 18 digits, comes last. Every tie is broken
   by the Agenda No itself (binary, as AP2's ordinal compare), then by the row
   id.

   Objects (marker ReportSort-Step73), all REPLACED:
     spr_GetAgendaReport            step 54 text (ManagerScope-Step54). New
                                    parameter @SortBy INT = 1; a value other
                                    than 1 to 4 (or NULL) is refused with the
                                    new Reason 47, no rows. Reason 8 and 4 and
                                    the Manager scope as before. The columns
                                    returned are unchanged (v.*).
     spr_GetMinutesReportByUser     step 54 text (ManagerScope-Step54). The
                                    filter and the order above; the rest as
                                    before.
     spr_GetMinutesReportAllStatus  step 41 text (ReportAccess-Step41). The
                                    same; and the acting user must not be
                                    the system account (IsSystem = 0, as
                                    in the other two; owner G2).
   The step 54 and step 41 markers stay in the texts (as comments), so
   BMMS-Check-InstalledSteps.sql still reads those steps Installed.
   Reason 47 is new (the highest reason in use before this step is 46, step
   72). No dynamic SQL. No table, view or right is changed; the procedures
   keep their rights (ALTER keeps them).

   Re-run rule: the Fix and Rollback scripts of steps 41 and 54 stop while
   this step is installed (guards added in step SX9). Run this script again
   after any older script that holds one of the three texts. This script is
   safe to run again.

   Order: installed after step 72, BEFORE the SX9 build is put in place (the
   SX9 pages pass @SortBy). On Azure: after Fix 71 and Fix 72, before the
   publish. It stops, changing nothing, when step 72 is not installed, or when
   one of the three procedures is neither at its step 54 / step 41 text nor
   carries the step 73 marker. The texts are compared by SHA-1 with CR, the
   spaces and tabs at the end of every line and the blank lines and
   whitespace at the end of the text removed.

   BMMS-Rollback-ReportSort-Step73.sql puts back the three earlier texts.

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
DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Changed NVARCHAR(2000);
DECLARE @Name SYSNAME, @Want VARCHAR(42), @Got VARCHAR(42);

-- The 3 replaced procedures: the step 54 / step 41 text (SHA-1, see #Bmms73_TextHash; identical in BMMS_Test and
-- BMMS_Quality on 2026-12-13) or a text with the step 73 marker
DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT b.Name, b.Hash
    FROM (VALUES ('spr_GetAgendaReport', '0x7E772E0D40A9B9CFB0E31ECE3B81B48B35C20528'),
                 ('spr_GetMinutesReportByUser', '0x41ABC6DFC459C882DE201670D4EA9682B8DDBD41'),
                 ('spr_GetMinutesReportAllStatus', '0x439A30534A249A4AE7A4C9E447527E0F0A14EB72')) b(Name, Hash)
    WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%ReportSort-Step73%';
OPEN BaseCursor;
FETCH NEXT FROM BaseCursor INTO @Name, @Want;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    EXEC #Bmms73_TextHash @Name, @Got OUTPUT;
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_MoveDepartment')), '') NOT LIKE '%MasterOrder-Step72%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetMemberType')), '') NOT LIKE '%MasterOrder-Step72%')
BEGIN
    RAISERROR('Step 72 (BMMS-Fix-MasterOrder-Step72.sql) is not installed in "%s". The steps are installed in order: run step 72 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (OBJECT_ID('dbo.fn_ManagerDepartments') IS NULL OR OBJECT_ID('dbo.View_Agenda', 'V') IS NULL
         OR OBJECT_ID('dbo.View_Minute', 'V') IS NULL)
BEGIN
    RAISERROR('An object this step needs is missing in "%s" (fn_ManagerDepartments, View_Agenda or View_Minute). Run BMMS-Check-InstalledSteps.sql and install the missing steps first. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Changed IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at their step 54 / step 41 text nor carry the step 73 marker in "%s": %s. Run BMMS-Check-InstalledSteps.sql; a text changed by hand must be put back first. Nothing was changed.', 16, 1, @CurrentDatabase, @Changed);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- Reports: Agenda Summary and Agenda Details (ReportSort-Step73, step SX9; first written in ManagerScope-Step54)
-------------------------------------------------------------------------------
-- The items approved by the Controller (AgendaStatusCode 'ACA') that have a Subject No (SubjectNo greater than 0; an
-- item without one is not listed, step SX9 D6) of View_Agenda, with the filters of the page:
--   @CommitteeId     0 or less: no rows (the page always asks for a committee)
--   @DepartmentId    0 or less (- All - / All my departments): every department of the acting user's scope
--   @MeetingNoSearch 0: one meeting (@MeetingId; 0 or less = every meeting)
--                    1: @FromMeetingId to @ToMeetingId
--   @SubjectNoSearch 1: subject numbers @FromSubjectNo to @ToSubjectNo
--   @OrderBy         1: committee, meeting (Summary of one meeting, Details); 2: department (Department.OrderNo, then
--                    the name and id), meeting (Summary of every meeting or of a range: one PDF page per department)
--   @SortBy          inside each meeting (step SX9): 1 Agenda No (the number after its last "-"), 2 Subject No,
--                    3 Department (Department.OrderNo), 4 Subject Type (Subject_Type.OrderNo); every tie by Agenda No.
--                    Any other value (or NULL): Reason 47, no rows.
-- The scope is read in the database from the acting user: the Controller every department; a Manager the
-- departments of fn_ManagerDepartments only, and a department outside them is refused. Reason 8: acting user
-- missing, inactive or the protected system account; Reason 4: another role, or a Manager's department that is not
-- his; Reason 47: a sort that is not 1 to 4; then no rows.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetAgendaReport]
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
@SortBy INT = 1,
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
	ELSE IF (@ActingRole NOT IN ('controller', 'manager'))
		SET @Reason = 4;
	ELSE IF (@ActingRole = 'manager' AND ISNULL(@DepartmentId, 0) > 0
	         AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md WHERE md.DepartmentId = @DepartmentId))
		SET @Reason = 4;
	ELSE IF (@SortBy IS NULL OR @SortBy NOT IN (1, 2, 3, 4))
		SET @Reason = 47;   -- ReportSort-Step73: the sort is checked against the fixed list here too
	ELSE
		SET @Result = 1;

	SELECT
	v.*
	FROM View_Agenda v
	LEFT JOIN Department d ON d.DepartmentId = v.DepartmentId
	LEFT JOIN Subject_Type st ON st.SubjectTypeId = v.SubjectTypeId
	CROSS APPLY (SELECT LTRIM(RTRIM(CASE WHEN CHARINDEX('-', v.AgendaNo) > 0
	                                     THEN RIGHT(v.AgendaNo, CHARINDEX('-', REVERSE(v.AgendaNo)) - 1)
	                                     ELSE v.AgendaNo END)) AS SerialText) s
	CROSS APPLY (SELECT CASE WHEN s.SerialText <> '' AND s.SerialText NOT LIKE '%[^0-9]%' AND LEN(s.SerialText) <= 18
	                         THEN CAST(s.SerialText AS BIGINT) ELSE 9223372036854775807 END AS Serial) n
	WHERE @Result = 1
	AND ISNULL(@CommitteeId, 0) > 0
	AND v.AgendaStatusCode = 'ACA'
	AND ISNULL(v.SubjectNo, 0) > 0
	AND v.CommitteeId = @CommitteeId
	AND (ISNULL(@DepartmentId, 0) <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@ActingRole = 'controller'
	     OR v.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))
	AND (ISNULL(@MeetingNoSearch, 0) <> 0 OR ISNULL(@MeetingId, 0) <= 0 OR v.MeetingId = @MeetingId)
	AND (ISNULL(@MeetingNoSearch, 0) <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)
	AND (ISNULL(@SubjectNoSearch, 0) <> 1 OR v.SubjectNo BETWEEN @FromSubjectNo AND @ToSubjectNo)
	ORDER BY
	CASE WHEN @OrderBy = 2 THEN ISNULL(d.OrderNo, 2147483647) ELSE 0 END,
	CASE WHEN @OrderBy = 2 THEN ISNULL(d.DepartmentName, '') ELSE '' END,
	CASE WHEN @OrderBy = 2 THEN v.DepartmentId ELSE v.CommitteeId END,
	v.MeetingId,
	CASE @SortBy WHEN 2 THEN v.SubjectNo
	             WHEN 3 THEN ISNULL(d.OrderNo, 2147483647)
	             WHEN 4 THEN ISNULL(st.OrderNo, 2147483647)
	             ELSE 0 END,
	CASE @SortBy WHEN 3 THEN v.DepartmentId
	             WHEN 4 THEN v.SubjectTypeId
	             ELSE 0 END,
	n.Serial,
	v.AgendaNo COLLATE Latin1_General_BIN2,
	v.AgendaId;
END
GO

-------------------------------------------------------------------------------
-- Reports: Minutes and Minutes Extract by the acting user (ReportSort-Step73, step SX9; first written in
-- ManagerScope-Step54)
-------------------------------------------------------------------------------
-- The rows of spr_GetMinutesReport (step 22: only meetings whose minutes are finalized or confirmed), limited by the
-- acting user's scope as spr_GetAgendaReport: the Controller every department, a Manager the departments of
-- fn_ManagerDepartments (a department outside them is refused). Step SX9: only the items approved by the Controller
-- (AgendaStatusCode 'ACA') that have a Subject No (greater than 0); inside each meeting in Subject No order, ties by
-- Agenda No (the number after its last "-"). The Controller's and Management's Minutes report in every status stays
-- spr_GetMinutesReportAllStatus (step 41). spr_GetMinutesReport is kept unchanged. Reason 8: acting user missing,
-- inactive or the protected system account; Reason 4: another role, or a Manager's department that is not his; then
-- no rows.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMinutesReportByUser]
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
	ELSE IF (@ActingRole NOT IN ('controller', 'manager'))
		SET @Reason = 4;
	ELSE IF (@ActingRole = 'manager' AND ISNULL(@DepartmentId, 0) > 0
	         AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md WHERE md.DepartmentId = @DepartmentId))
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT
	v.*
	FROM View_Minute v
	INNER JOIN Meeting m ON m.MeetingId = v.MeetingId
	INNER JOIN Agenda a ON a.AgendaId = v.AgendaId
	CROSS APPLY (SELECT LTRIM(RTRIM(CASE WHEN CHARINDEX('-', v.AgendaNo) > 0
	                                     THEN RIGHT(v.AgendaNo, CHARINDEX('-', REVERSE(v.AgendaNo)) - 1)
	                                     ELSE v.AgendaNo END)) AS SerialText) s
	CROSS APPLY (SELECT CASE WHEN s.SerialText <> '' AND s.SerialText NOT LIKE '%[^0-9]%' AND LEN(s.SerialText) <= 18
	                         THEN CAST(s.SerialText AS BIGINT) ELSE 9223372036854775807 END AS Serial) n
	WHERE @Result = 1
	AND ISNULL(@CommitteeId, 0) > 0
	AND v.CommitteeId = @CommitteeId
	AND ISNULL(m.MinutesStatus, 'Open') IN ('F', 'C')
	AND a.AgendaStatusCode = 'ACA'
	AND ISNULL(v.SubjectNo, 0) > 0
	AND (ISNULL(@DepartmentId, 0) <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@ActingRole = 'controller'
	     OR v.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))
	AND (ISNULL(@MeetingNoSearch, 0) <> 0 OR ISNULL(@MeetingId, 0) <= 0 OR v.MeetingId = @MeetingId)
	AND (ISNULL(@MeetingNoSearch, 0) <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)
	AND (ISNULL(@SubjectNoSearch, 0) <> 1 OR v.SubjectNo BETWEEN @FromSubjectNo AND @ToSubjectNo)
	ORDER BY v.CommitteeId, v.MeetingId, v.SubjectNo, n.Serial, v.AgendaNo COLLATE Latin1_General_BIN2, v.MinutesId;
END
GO

-------------------------------------------------------------------------------
-- Minutes report, every status (ReportSort-Step73, step SX9; first written in ReportAccess-Step41, step RA1b): the
-- minutes rows for the Controller and Management only. Same filters and order as spr_GetMinutesReportByUser without
-- its finalised / confirmed filter and its Manager scope; MinutesStatus and MinutesStatusMark added:
--   @CommitteeId     0 or less: no rows (the page always asks for a committee)
--   @DepartmentId    0 or less: every department
--   @MeetingNoSearch 0: one meeting (@MeetingId; 0 or less = every meeting); 1: @FromMeetingId to @ToMeetingId
--   @SubjectNoSearch 1: subject numbers @FromSubjectNo to @ToSubjectNo
-- Step SX9: only the items approved by the Controller (AgendaStatusCode 'ACA') that have a Subject No (greater than
-- 0); inside each meeting in Subject No order, ties by Agenda No (the number after its last "-"). The acting user must
-- not be the system account (IsSystem = 0), as in spr_GetAgendaReport and spr_GetMinutesReportByUser.
-- Reason 8: acting user missing, inactive or the system account; Reason 4: another role; then no rows.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMinutesReportAllStatus]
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
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1 AND u.IsSystem = 0);

	IF (@ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole NOT IN ('controller', 'mgmt'))
		SET @Reason = 4;
	ELSE
	BEGIN
		SET @Reason = 0;
		SET @Result = 1;
	END

	SELECT
	v.*,
	m.MinutesStatus,
	CAST(CASE ISNULL(m.MinutesStatus, 'Open') WHEN 'F' THEN 'Finalised' WHEN 'C' THEN 'Confirmed'
	     ELSE 'Draft (not finalised)' END AS VARCHAR(30)) AS MinutesStatusMark
	FROM View_Minute v
	INNER JOIN Meeting m ON m.MeetingId = v.MeetingId
	INNER JOIN Agenda a ON a.AgendaId = v.AgendaId
	CROSS APPLY (SELECT LTRIM(RTRIM(CASE WHEN CHARINDEX('-', v.AgendaNo) > 0
	                                     THEN RIGHT(v.AgendaNo, CHARINDEX('-', REVERSE(v.AgendaNo)) - 1)
	                                     ELSE v.AgendaNo END)) AS SerialText) s
	CROSS APPLY (SELECT CASE WHEN s.SerialText <> '' AND s.SerialText NOT LIKE '%[^0-9]%' AND LEN(s.SerialText) <= 18
	                         THEN CAST(s.SerialText AS BIGINT) ELSE 9223372036854775807 END AS Serial) n
	WHERE @Result = 1
	AND @CommitteeId > 0
	AND v.CommitteeId = @CommitteeId
	AND a.AgendaStatusCode = 'ACA'
	AND ISNULL(v.SubjectNo, 0) > 0
	AND (@DepartmentId <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@MeetingNoSearch <> 0 OR @MeetingId <= 0 OR v.MeetingId = @MeetingId)
	AND (@MeetingNoSearch <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)
	AND (@SubjectNoSearch <> 1 OR v.SubjectNo BETWEEN @FromSubjectNo AND @ToSubjectNo)
	ORDER BY v.CommitteeId, v.MeetingId, v.SubjectNo, n.Serial, v.AgendaNo COLLATE Latin1_General_BIN2, v.MinutesId;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Installed INT;
DECLARE @Kept INT;

SELECT @Installed = COUNT(*)
FROM (VALUES ('spr_GetAgendaReport'), ('spr_GetMinutesReportByUser'), ('spr_GetMinutesReportAllStatus')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ReportSort-Step73%';

-- The markers of the steps that first wrote each text are kept (BMMS-Check-InstalledSteps.sql reads them)
SELECT @Kept = COUNT(*)
FROM (VALUES ('spr_GetAgendaReport', 'ManagerScope-Step54'), ('spr_GetMinutesReportByUser', 'ManagerScope-Step54'),
             ('spr_GetMinutesReportAllStatus', 'ReportAccess-Step41')) k(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') LIKE '%' + k.Marker + '%';

IF (@Installed = 3 AND @Kept = 3)
    PRINT 'Step 73 installed: 3 procedures carry the marker ReportSort-Step73 and keep their earlier markers. Put the SX9 build in place now.';
ELSE
    RAISERROR('Step 73 is not complete: %d of 3 procedures carry the marker ReportSort-Step73, %d of 3 earlier markers are kept. Read the messages above and run the script again.', 16, 1, @Installed, @Kept);
GO

SET NOEXEC OFF;
GO

IF OBJECT_ID('tempdb..#Bmms73_TextHash') IS NOT NULL DROP PROCEDURE #Bmms73_TextHash;
GO

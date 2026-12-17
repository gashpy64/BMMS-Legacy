/* ============================================================================
   BMMS - Tests for BMMS-Fix-ReportSort-Step73.sql (step 73, step SX9)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-ReportSort-Step73.sql, on the TEST
   COPY (BMMS_Test), in a NEW query window. It stops if step 73 is not
   installed, and on any database not named BMMS_Test.

   Part 1, read only: the marker ReportSort-Step73 on the 3 procedures; the
   markers of steps 54 and 41 kept; @SortBy on spr_GetAgendaReport (INT,
   default 1) and the parameters of the two minutes procedures unchanged;
   no THROW, TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET and no dynamic SQL in
   the three texts; Reason 47 only in spr_GetAgendaReport.
   Information row (owner condition C2; never a failure): the number of
   items approved by the Controller (AgendaStatusCode ACA) that have no
   Subject No in the database the test runs on. Since step 73 such an item
   is in none of the four reports; Database/README.md (step 73) says what to
   do when it is not 0.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ73): a committee, two meetings, two departments and two subject types
   whose print order (OrderNo) is the reverse of their id order, and agenda
   items in every status, with Agenda Nos whose last part sorts differently
   as text and as a number (1, 9, 10).
     Agenda report   each sort 1 to 4 inside one meeting; every meeting of
                     the committee (meetings in order, the sort inside each);
                     the department pages (@OrderBy 2: Department.OrderNo,
                     then the meeting, then the sort); ties by Agenda No;
                     only ACA items with a Subject No (waiting, Manager-
                     approved, rejected, ACA without a Subject No and ACA
                     with Subject No 0 are not listed); the Subject No range
                     filter; @SortBy 0, 5 and NULL refused (Reason 47, no
                     rows); a missing acting user still Reason 8 and another
                     role Reason 4 (before the sort is read); a Manager's
                     department that is not his Reason 4; a Manager with
                     "All my departments" sees none of the ZZ73 rows.
     Minutes         spr_GetMinutesReportByUser (Minutes and Minutes Extract)
                     and spr_GetMinutesReportAllStatus (Controller and
                     Management): Subject No order inside each meeting, ties
                     by Agenda No, meetings in order; only ACA items with a
                     Subject No (a minutes row of an item that is not ACA,
                     or has no Subject No, is not listed); the finalised /
                     confirmed rule of the Manager's report unchanged; the
                     system account (IsSystem 1) refused with Reason 8 in all
                     three procedures (spr_GetMinutesReportAllStatus since
                     step 73, owner G2).
   Afterwards: the tables as before, every identity counter put back.

   Not covered here: the page (the Sort by field, the PDFs, the Minutes HTML,
   PDF and Word), and the guards added to the Fix and Rollback scripts of
   steps 41 and 54 (they are run by hand: see the README section).

   Result: one grid, one row per check. Status should be PASS for every row;
   INFO rows are information only.

   It has no USE line: select the database in SSMS first (the test copy).
   Written for compatibility level 100. Plain ASCII, LF.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase <> N'BMMS_Test')
BEGIN
    RAISERROR('Current database is "%s". This test runs only on BMMS_Test. Select BMMS_Test and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetAgendaReport')), '') NOT LIKE '%ReportSort-Step73%')
BEGIN
    RAISERROR('Step 73 is not installed in "%s". Run BMMS-Fix-ReportSort-Step73.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Before') IS NOT NULL DROP TABLE #Before;
IF OBJECT_ID('tempdb..#A') IS NOT NULL DROP TABLE #A;
IF OBJECT_ID('tempdb..#M') IS NOT NULL DROP TABLE #M;
IF OBJECT_ID('tempdb..#MA') IS NOT NULL DROP TABLE #MA;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(1000));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

-- The rows each procedure returns, in the order returned (Seq; an identity column is skipped by INSERT ... EXEC)
SELECT TOP 0 * INTO #A FROM View_Agenda;
ALTER TABLE #A ADD Seq INT IDENTITY(1,1);
SELECT TOP 0 * INTO #M FROM View_Minute;
ALTER TABLE #M ADD Seq INT IDENTITY(1,1);
SELECT TOP 0 v.*, m.MinutesStatus, CAST('' AS VARCHAR(30)) AS MinutesStatusMark INTO #MA
FROM View_Minute v INNER JOIN Meeting m ON m.MeetingId = v.MeetingId;
ALTER TABLE #MA ADD Seq INT IDENTITY(1,1);
GO

-------------------------------------------------------------------------------
-- Part 1, read only
-------------------------------------------------------------------------------
INSERT INTO #T (Test, Expected, Actual)
SELECT 'Marker ReportSort-Step73 on the 3 procedures', '3',
       CAST(COUNT(*) AS VARCHAR(12))
FROM (VALUES ('spr_GetAgendaReport'), ('spr_GetMinutesReportByUser'), ('spr_GetMinutesReportAllStatus')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ReportSort-Step73%';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'The markers of steps 54 and 41 kept in the 3 texts', '3',
       CAST(COUNT(*) AS VARCHAR(12))
FROM (VALUES ('spr_GetAgendaReport', 'ManagerScope-Step54'), ('spr_GetMinutesReportByUser', 'ManagerScope-Step54'),
             ('spr_GetMinutesReportAllStatus', 'ReportAccess-Step41')) k(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + k.Name)), '') LIKE '%' + k.Marker + '%';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'spr_GetAgendaReport: @SortBy is an INT input after @OrderBy, default 1', 'int input 12 =1',
       ISNULL((SELECT TYPE_NAME(p.user_type_id) + CASE WHEN p.is_output = 0 THEN ' input ' ELSE ' output ' END + CAST(p.parameter_id AS VARCHAR(4))
               FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_GetAgendaReport') AND p.name = '@SortBy'), 'missing')
       + CASE WHEN OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetAgendaReport')) LIKE '%@SortBy INT = 1,%' THEN ' =1' ELSE ' no default 1' END;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'Parameters: spr_GetAgendaReport 14, spr_GetMinutesReportByUser 12, spr_GetMinutesReportAllStatus 12', '14 12 12',
       CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetAgendaReport')) AS VARCHAR(4)) + ' '
       + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetMinutesReportByUser')) AS VARCHAR(4)) + ' '
       + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetMinutesReportAllStatus')) AS VARCHAR(4));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'No THROW, TRY_CONVERT, IIF, CONCAT, FORMAT, OFFSET or dynamic SQL in the 3 texts', '0',
       CAST(COUNT(*) AS VARCHAR(12))
FROM (VALUES ('spr_GetAgendaReport'), ('spr_GetMinutesReportByUser'), ('spr_GetMinutesReportAllStatus')) o(Name)
CROSS APPLY (VALUES ('THROW'), ('TRY_CONVERT'), ('IIF('), ('CONCAT('), ('FORMAT('), ('OFFSET '), ('sp_executesql'), ('EXEC(')) w(Word)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%' + w.Word + '%';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'Reason 47 is set only in spr_GetAgendaReport (no other procedure or function of the database)', 'spr_GetAgendaReport',
       ISNULL(STUFF((SELECT ', ' + o.name FROM sys.objects o
                     WHERE o.type IN ('P', 'FN', 'IF', 'TF') AND (OBJECT_DEFINITION(o.object_id) LIKE '%@Reason = 47%'
                                                              OR OBJECT_DEFINITION(o.object_id) LIKE '%Reason = 47;%')
                     ORDER BY o.name FOR XML PATH('')), 1, 2, ''), 'none');

INSERT INTO #T (Test, Expected, Actual)
SELECT 'The acting user is read with IsSystem = 0 in each of the 3 texts (owner G2)', '3',
       CAST(COUNT(*) AS VARCHAR(12))
FROM (VALUES ('spr_GetAgendaReport'), ('spr_GetMinutesReportByUser'), ('spr_GetMinutesReportAllStatus')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1 AND u.IsSystem = 0)%';

-- C2: information only, never a failure
INSERT INTO #T (Test, Expected, Actual)
SELECT 'INFO (not a check): items approved by the Controller (ACA) with no Subject No in ' + DB_NAME()
       + '; not 0: see Database/README.md, step 73', 'INFO',
       'INFO: ' + CAST(COUNT(*) AS VARCHAR(12))
FROM Agenda WHERE AgendaStatusCode = 'ACA' AND ISNULL(SubjectNo, 0) = 0;
GO

-------------------------------------------------------------------------------
-- What must be as before after the rollback
-------------------------------------------------------------------------------
INSERT INTO #Before (Name, Value)
SELECT 'Committee', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Committee;
INSERT INTO #Before (Name, Value)
SELECT 'Meeting', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Meeting;
INSERT INTO #Before (Name, Value)
SELECT 'Agenda', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AgendaId, AgendaNo, AgendaStatusCode, SubjectNo, MeetingId, DepartmentId, SubjectTypeId)), 0) AS VARCHAR(12)) FROM Agenda;
INSERT INTO #Before (Name, Value)
SELECT 'Minutes', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(MinutesId, AgendaId, DecisionTypeId, StatusId)), 0) AS VARCHAR(12)) FROM Minutes;
INSERT INTO #Before (Name, Value)
SELECT 'Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Department;
INSERT INTO #Before (Name, Value)
SELECT 'Subject_Type', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Subject_Type;
GO

-------------------------------------------------------------------------------
-- Part 2, one transaction, ROLLED BACK
-------------------------------------------------------------------------------
DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(1000), Actual VARCHAR(4000));
DECLARE @Controller INT, @Mgmt INT, @Manager INT, @Other INT, @Decision INT;
DECLARE @C INT, @M1 INT, @M2 INT, @DA INT, @DB INT, @TA INT, @TB INT, @Top INT;
DECLARE @Result INT, @Reason INT;
DECLARE @Got VARCHAR(4000);
DECLARE @Msg NVARCHAR(2048);

SET @Controller = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                   WHERE r.RoleCode = 'controller' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
SET @Mgmt = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
             WHERE r.RoleCode = 'mgmt' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
SET @Manager = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                WHERE r.RoleCode = 'manager' AND u.AccountStatus = 1 AND u.IsSystem = 0
                  AND EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(u.UserId)) ORDER BY u.UserId);
SET @Other = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
              WHERE r.RoleCode NOT IN ('controller', 'manager', 'mgmt') AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
SET @Decision = (SELECT MIN(DecisionTypeId) FROM Decision_Type);

IF (@Controller IS NULL OR @Mgmt IS NULL OR @Manager IS NULL OR @Other IS NULL OR @Decision IS NULL)
BEGIN
    INSERT INTO #T (Test, Expected, Actual)
    VALUES ('Part 2: an active Controller, Management user, Manager with departments, User and a decision type are needed', 'found', 'SKIPPED');
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        -- Two departments and two subject types; the print order is the reverse of the id order (B before A)
        SET @Top = (SELECT ISNULL(MAX(OrderNo), 0) FROM Department);
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId) VALUES ('ZZ73A', 'ZZ73 Dept A', @Top + 2, 1);
        SET @DA = SCOPE_IDENTITY();
        INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId) VALUES ('ZZ73B', 'ZZ73 Dept B', @Top + 1, 1);
        SET @DB = SCOPE_IDENTITY();
        SET @Top = (SELECT ISNULL(MAX(OrderNo), 0) FROM Subject_Type);
        INSERT INTO Subject_Type (SubjectTypeCode, SubjectTypeName, OrderNo, StatusId) VALUES ('ZZ73A', 'ZZ73 Type A', @Top + 2, 1);
        SET @TA = SCOPE_IDENTITY();
        INSERT INTO Subject_Type (SubjectTypeCode, SubjectTypeName, OrderNo, StatusId) VALUES ('ZZ73B', 'ZZ73 Type B', @Top + 1, 1);
        SET @TB = SCOPE_IDENTITY();

        INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId) VALUES ('ZZ73', 'ZZ73 Committee', GETDATE(), 1);
        SET @C = SCOPE_IDENTITY();
        INSERT INTO Meeting (MeetingNo, CommitteeId, MeetingDate, Venue, Place, MinutesStatus) VALUES ('1', @C, GETDATE() - 20, 'ZZ73', 'ZZ73', 'F');
        SET @M1 = SCOPE_IDENTITY();
        INSERT INTO Meeting (MeetingNo, CommitteeId, MeetingDate, Venue, Place, MinutesStatus) VALUES ('2', @C, GETDATE() - 10, 'ZZ73', 'ZZ73', 'C');
        SET @M2 = SCOPE_IDENTITY();

        -- Meeting 1 (the short name in the checks is the last part of the Agenda No)
        --   1  ACA  Subject No 3  Dept A  Type A
        --   10 ACA  Subject No 1  Dept B  Type B
        --   9  ACA  Subject No 2  Dept A  Type B
        --   2  AMA (Manager-approved), 3 ACR (rejected), 4 AC (waiting), 5 ACA without Subject No, 6 ACA Subject No 0
        INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaStatusCode, SubjectNo)
        VALUES ('ZZ73-00001-1', @C, @M1, @DA, @TA, 'ZZ73', 'ACA', 3),
               ('ZZ73-00001-10', @C, @M1, @DB, @TB, 'ZZ73', 'ACA', 1),
               ('ZZ73-00001-9', @C, @M1, @DA, @TB, 'ZZ73', 'ACA', 2),
               ('ZZ73-00001-2', @C, @M1, @DA, @TA, 'ZZ73', 'AMA', NULL),
               ('ZZ73-00001-3', @C, @M1, @DA, @TA, 'ZZ73', 'ACR', NULL),
               ('ZZ73-00001-4', @C, @M1, @DB, @TA, 'ZZ73', 'AC', NULL),
               ('ZZ73-00001-5', @C, @M1, @DB, @TA, 'ZZ73', 'ACA', NULL),
               ('ZZ73-00001-6', @C, @M1, @DB, @TA, 'ZZ73', 'ACA', 0);
        -- Meeting 2: two items share Subject No 1 (a tie, broken by the Agenda No: 5 before 7)
        --   7  ACA  Subject No 1  Dept B  Type A
        --   5  ACA  Subject No 1  Dept A  Type A
        --   1  ACA  Subject No 2  Dept B  Type A
        INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaStatusCode, SubjectNo)
        VALUES ('ZZ73-00002-7', @C, @M2, @DB, @TA, 'ZZ73', 'ACA', 1),
               ('ZZ73-00002-5', @C, @M2, @DA, @TA, 'ZZ73', 'ACA', 1),
               ('ZZ73-00002-1', @C, @M2, @DB, @TA, 'ZZ73', 'ACA', 2);

        -- A minutes row for every item of the two meetings (the report must leave out those not ACA with a Subject No)
        INSERT INTO Minutes (AgendaId, DecisionTypeId, Directions, ActualResolution, StatusId)
        SELECT a.AgendaId, @Decision, ' ', 'ZZ73', 1 FROM Agenda a WHERE a.CommitteeId = @C;

        ---------------------------------------------------------------------
        -- Agenda report: one meeting, each sort (@OrderBy 1, as Agenda Summary of one meeting and Agenda Details)
        ---------------------------------------------------------------------
        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 1, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, meeting 1, Sort by Agenda No: the number after the last "-" (1, 9, 10; not as text); only ACA with a Subject No', '1,9,10 R1/0', @Got + ' R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 2, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, meeting 1, Sort by Subject No (1, 2, 3)', '10,9,1', @Got);

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 3, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, meeting 1, Sort by Department: Department.OrderNo (B before A, the reverse of the id), then Agenda No', '10,1,9', @Got);

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 4, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, meeting 1, Sort by Subject Type: Subject_Type.OrderNo (B before A), then Agenda No', '9,10,1', @Got);

        ---------------------------------------------------------------------
        -- Agenda report: every meeting of the committee; meetings in order, the sort inside each
        ---------------------------------------------------------------------
        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, every meeting, Sort by Subject No: meeting 1 then meeting 2; in meeting 2 the tie on Subject No 1 by Agenda No (5 before 7)', '1:10,1:9,1:1,2:5,2:7,2:1', @Got);

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 1, 0, @M1, @M2, 0, 0, 0, 1, 1, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, meetings 1 to 2 (a range), Sort by Agenda No', '1:1,1:9,1:10,2:1,2:5,2:7', @Got);

        ---------------------------------------------------------------------
        -- Agenda Summary of several meetings: the department pages (@OrderBy 2)
        ---------------------------------------------------------------------
        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, 2, 1, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(DepartmentCode, 1) + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Department pages, Sort by Agenda No: department B first (OrderNo), meetings in order inside each, Agenda No inside each meeting', 'B1:10,B2:1,B2:7,A1:1,A1:9,A2:5', @Got);

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(DepartmentCode, 1) + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Department pages, Sort by Subject No: inside each department and meeting by Subject No', 'B1:10,B2:7,B2:1,A1:9,A1:1,A2:5', @Got);

        ---------------------------------------------------------------------
        -- Filters
        ---------------------------------------------------------------------
        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, @DB, 0, @M1, 0, 0, 1, 1, 2, 1, 2, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Agenda report, meeting 1, department B, Subject No 1 to 2', '10', @Got);

        INSERT INTO @T
        SELECT 'Agenda report: no waiting, Manager-approved, rejected, ACA-without-Subject-No or Subject-No-0 item in any call above', '0',
               CAST((SELECT COUNT(*) FROM View_Agenda v WHERE v.CommitteeId = @C AND (v.AgendaStatusCode <> 'ACA' OR ISNULL(v.SubjectNo, 0) = 0)
                     AND v.AgendaId IN (SELECT AgendaId FROM #A)) AS VARCHAR(12));

        ---------------------------------------------------------------------
        -- Refusals: Reason 47 for a sort outside 1 to 4; 8 and 4 come first
        ---------------------------------------------------------------------
        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 0, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, @SortBy 0: Reason 47, no rows', 'R0/47 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 5, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, @SortBy 5: Reason 47, no rows', 'R0/47 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, NULL, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, @SortBy NULL: Reason 47, no rows', 'R0/47 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @ActingUserId = @Controller, @CommitteeId = @C, @DepartmentId = 0, @MeetingNoSearch = 0, @MeetingId = @M1,
             @Result = @Result OUTPUT, @Reason = @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, @SortBy left out (an older caller): Agenda No order', '1,9,10 R1/0',
             ISNULL(STUFF((SELECT ',' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #A ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '')
             + ' R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport -1, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 9, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, missing acting user and @SortBy 9: Reason 8 (read first), no rows', 'R0/8 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Other, @C, 0, 0, @M1, 0, 0, 0, 0, 0, 1, 9, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, a User (another role) and @SortBy 9: Reason 4, no rows', 'R0/4 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Manager, @C, @DA, 0, @M1, 0, 0, 0, 0, 0, 1, 1, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, a Manager and a department that is not his: Reason 4 (as before), no rows', 'R0/4 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Manager, @C, -1, 0, 0, 0, 0, 0, 0, 0, 1, 3, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Agenda report, a Manager with All my departments: allowed, none of the ZZ73 rows (not his departments)', 'R1/0 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12)));

        ---------------------------------------------------------------------
        -- Minutes and Minutes Extract (spr_GetMinutesReportByUser)
        ---------------------------------------------------------------------
        TRUNCATE TABLE #M;
        INSERT INTO #M EXEC spr_GetMinutesReportByUser @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #M ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Minutes (by user), every meeting: Subject No order in each meeting, ties by Agenda No; only ACA with a Subject No', '1:10,1:9,1:1,2:5,2:7,2:1 R1/0', @Got + ' R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)));

        UPDATE Meeting SET MinutesStatus = 'Open' WHERE MeetingId = @M2;
        TRUNCATE TABLE #M;
        INSERT INTO #M EXEC spr_GetMinutesReportByUser @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #M ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Minutes (by user): a meeting whose minutes are not finalised is still left out (as before)', '1:10,1:9,1:1', @Got);

        ---------------------------------------------------------------------
        -- Minutes in every status (spr_GetMinutesReportAllStatus), meeting 2 still Open
        ---------------------------------------------------------------------
        TRUNCATE TABLE #MA;
        INSERT INTO #MA EXEC spr_GetMinutesReportAllStatus @C, 0, 0, 0, 0, 0, 0, 0, 0, @Controller, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #MA ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Minutes (every status), Controller: both meetings, Subject No order, ties by Agenda No; only ACA with a Subject No', '1:10,1:9,1:1,2:5,2:7,2:1 R1/0', @Got + ' R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)));

        TRUNCATE TABLE #MA;
        INSERT INTO #MA EXEC spr_GetMinutesReportAllStatus @C, @DA, 1, 0, @M1, @M2, 1, 1, 1, @Mgmt, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = ISNULL(STUFF((SELECT ',' + MeetingNo + ':' + RIGHT(AgendaNo, CHARINDEX('-', REVERSE(AgendaNo)) - 1) FROM #MA ORDER BY Seq FOR XML PATH('')), 1, 1, ''), '');
        INSERT INTO @T VALUES ('Minutes (every status), Management, meetings 1 to 2, department A, Subject No 1 to 1', '2:5 R1/0', @Got + ' R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)));

        TRUNCATE TABLE #MA;
        INSERT INTO #MA EXEC spr_GetMinutesReportAllStatus @C, 0, 0, 0, 0, 0, 0, 0, 0, @Manager, @Result OUTPUT, @Reason OUTPUT;
        INSERT INTO @T VALUES ('Minutes (every status), a Manager: Reason 4 (as before), no rows', 'R0/4 rows 0', 'R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #MA) AS VARCHAR(12)));

        -- Owner G2: the system account is refused in all three (the Controller made the system account here, rolled back)
        UPDATE Users SET IsSystem = 1 WHERE UserId = @Controller;
        TRUNCATE TABLE #MA;
        INSERT INTO #MA EXEC spr_GetMinutesReportAllStatus @C, 0, 0, 0, 0, 0, 0, 0, 0, @Controller, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = 'AllStatus R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #MA) AS VARCHAR(12));
        TRUNCATE TABLE #M;
        INSERT INTO #M EXEC spr_GetMinutesReportByUser @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = @Got + ', ByUser R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #M) AS VARCHAR(12));
        TRUNCATE TABLE #A;
        INSERT INTO #A EXEC spr_GetAgendaReport @Controller, @C, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, @Result OUTPUT, @Reason OUTPUT;
        SET @Got = @Got + ', Agenda R' + CAST(@Result AS VARCHAR(4)) + '/' + CAST(@Reason AS VARCHAR(4)) + ' rows ' + CAST((SELECT COUNT(*) FROM #A) AS VARCHAR(12));
        UPDATE Users SET IsSystem = 0 WHERE UserId = @Controller;
        INSERT INTO @T VALUES ('The system account (a Controller with IsSystem 1): Reason 8, no rows, in all three procedures (owner G2)',
                               'AllStatus R0/8 rows 0, ByUser R0/8 rows 0, Agenda R0/8 rows 0', @Got);

        ROLLBACK TRANSACTION;
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        SET @Msg = ERROR_MESSAGE();
        INSERT INTO @T VALUES ('Part 2 ran without an error', 'no error', LEFT('ERROR: ' + @Msg, 4000));
    END CATCH
END

INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

-- If an error ended the batch above before its ROLLBACK (one that TRY / CATCH cannot catch), the transaction is
-- still open here: it is rolled back now, so that nothing below runs inside it and the window holds no locks.
IF (@@TRANCOUNT > 0)
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'The test batch ended on an error before its ROLLBACK; the transaction was rolled back here. Nothing was kept.';
END
GO

-- Every identity counter as before the test (a rolled-back insert still moves it)
DECLARE @TableName SYSNAME, @SavedValue BIGINT, @SeedValue BIGINT, @IncrementValue BIGINT, @Sql NVARCHAR(400);
DECLARE IdentCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT TableName, SavedValue, SeedValue, IncrementValue FROM #Ident;

OPEN IdentCursor;
FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;

WHILE (@@FETCH_STATUS = 0)
BEGIN
    IF (@SavedValue IS NOT NULL
        OR EXISTS (SELECT 1 FROM sys.identity_columns ic
                   WHERE ic.object_id = OBJECT_ID('dbo.' + QUOTENAME(@TableName)) AND ic.last_value IS NOT NULL))
    BEGIN
        SET @Sql = N'DBCC CHECKIDENT (''dbo.' + QUOTENAME(@TableName) + N''', RESEED, '
                 + CAST(ISNULL(@SavedValue, @SeedValue - @IncrementValue) AS NVARCHAR(20)) + N') WITH NO_INFOMSGS';
        EXEC sp_executesql @Sql;
    END

    FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
END

CLOSE IdentCursor;
DEALLOCATE IdentCursor;

DECLARE @After TABLE (Name VARCHAR(100), Value VARCHAR(1000));
INSERT INTO @After (Name, Value)
SELECT 'Committee', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Committee;
INSERT INTO @After (Name, Value)
SELECT 'Meeting', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Meeting;
INSERT INTO @After (Name, Value)
SELECT 'Agenda', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AgendaId, AgendaNo, AgendaStatusCode, SubjectNo, MeetingId, DepartmentId, SubjectTypeId)), 0) AS VARCHAR(12)) FROM Agenda;
INSERT INTO @After (Name, Value)
SELECT 'Minutes', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(MinutesId, AgendaId, DecisionTypeId, StatusId)), 0) AS VARCHAR(12)) FROM Minutes;
INSERT INTO @After (Name, Value)
SELECT 'Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Department;
INSERT INTO @After (Name, Value)
SELECT 'Subject_Type', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Subject_Type;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: no ZZ73 row is left (committees, departments, subject types, agenda items)', '0',
       CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode = 'ZZ73') + (SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ73%')
          + (SELECT COUNT(*) FROM Subject_Type WHERE SubjectTypeCode LIKE 'ZZ73%') + (SELECT COUNT(*) FROM Agenda WHERE AgendaNo LIKE 'ZZ73%') AS VARCHAR(12));

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: every identity counter that had a value is as before the test', '0 differ',
       CAST((SELECT COUNT(*) FROM #Ident i
             JOIN sys.tables t ON t.name = i.TableName
             JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12)) + ' differ';

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = 'SKIPPED' THEN 'SKIPPED'
            WHEN Expected = 'INFO' THEN 'INFO'
            WHEN Actual = Expected THEN 'PASS'
            ELSE 'FAIL' END AS Status
FROM #T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Expected <> 'INFO' AND Actual <> 'SKIPPED' AND Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Expected <> 'INFO' AND Actual <> 'SKIPPED' AND (Actual <> Expected OR Actual IS NULL) THEN 1 ELSE 0 END) AS Failed,
       SUM(CASE WHEN Actual = 'SKIPPED' THEN 1 ELSE 0 END) AS Skipped,
       SUM(CASE WHEN Expected = 'INFO' THEN 1 ELSE 0 END) AS Info
FROM #T;

DROP TABLE #T;
DROP TABLE #Ident;
DROP TABLE #Before;
DROP TABLE #A;
DROP TABLE #M;
DROP TABLE #MA;
GO

SET NOEXEC OFF;
GO

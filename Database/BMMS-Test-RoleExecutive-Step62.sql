/* ============================================================================
   BMMS - Test of step 62 (step RN1): the role MD Secretariat is named
   Executive, role code executive
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY (BMMS_Test; the guard below lets any "BMMS..." copy
   through except "BMMS" itself, so pick the database with care). It changes
   rows only inside a transaction that is ROLLED BACK: one active user is
   given the role of RoleId 6 for a moment, and once the code of that role
   is set back to md_sect for a moment, to show that the new texts refuse the
   old code. No identity counter is used.

   Checks
     * the texts: the marker RoleExecutive-Step62 in the seven objects; the
       earlier markers they hold (22); no procedure, function or view names
       the old role (md_sect, MD Secretar..., mdsect)
     * the reset's seed text: the Roles row executive / Executive and the
       sixth login executive, user name Executive (the reset itself is run,
       rolled back, by BMMS-Test-DefaultLogins-Step61.sql and
       BMMS-Test-ResetDatabase.sql)
     * the Roles table: RoleId 6 is executive / Executive / Executive, order
       6; the six codes in order; no role is md_sect or MD Secretariat
     * no seeded login left as mdsect / MD Secretariat (letter for letter) at
       UserId 6 (the rule of the Fix: renamed unless another user has the
       login executive; in that case the row says so as a NOTE, not a FAIL)
     * the audit rows of the Fix (Audit_Trail_Master, 'UP', by the system
       account): the latest Roles rows of RoleId 6 (RoleCode md_sect to
       executive, RoleName MD Secretariat to Executive, RoleDescription to
       Executive); for a renamed seeded login the latest Users rows of
       UserId 6 (LoginName mdsect to executive, UserName MD Secretariat to
       Executive), otherwise no Users row of UserId 6 for a rename to
       executive. When Reset Database ran after step 62 (it clears the audit
       rows and seeds the role and the login with the new names), one NOTE
       row says so in place of these two checks.
     * inside the rolled-back transaction, with an active user of role 6:
       spr_GetDashboardMeetings gives Result 1, Reason 0, statistics shown,
       no Waiting column, role code executive (as MD Secretariat had);
       spr_GetFollowupList gives Result 1, Reason 0 (read-only list, as
       before); then with the role code set back to md_sect for a moment
       both refuse with Reason 4 (the old code has no access)
     * afterwards: no open transaction, the Roles row and the user as before

   Result: one grid, one row per check. Status should be PASS for every row
   (a NOTE row is not a failure: it reports a case the Fix rightly skipped).

   It has no USE line: select the TEST database in SSMS first.
   Written for compatibility level 100. The file is plain ASCII.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

-- Step SX5 (T4): this test runs on BMMS_Test only (exact name; was: any BMMS% name)
IF (@CurrentDatabase <> N'BMMS_Test')
BEGIN
    RAISERROR('Current database is "%s". This test runs only on BMMS_Test. Select BMMS_Test and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetFollowupList')), '') NOT LIKE '%RoleExecutive-Step62%')
BEGIN
    RAISERROR('Step 62 (BMMS-Fix-RoleExecutive-Step62.sql) is not installed in "%s". Install it first. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT <> 0)
BEGIN
    RAISERROR('A transaction is already open in this session. Run the test in a new session. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Before') IS NOT NULL DROP TABLE #Before;
IF OBJECT_ID('tempdb..#ZZ62Followup') IS NOT NULL DROP PROCEDURE #ZZ62Followup;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(400), Actual VARCHAR(400));
CREATE TABLE #Before (Item VARCHAR(20), Value NVARCHAR(400));
GO

-------------------------------------------------------------------------------
-- spr_GetFollowupList for one acting user: Result and Reason (the rows are
-- caught in a table shaped like the result, then dropped)
-------------------------------------------------------------------------------
CREATE PROCEDURE #ZZ62Followup
@Acting INT, @R INT OUTPUT, @Rs INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Cols NVARCHAR(MAX);
    DECLARE @Sql NVARCHAR(MAX);

    SELECT TOP 0 v.*, h.[Action] AS StatusAction, h.Reason AS StatusReason, h.ActedOn AS StatusOn,
           u.UserName AS StatusByName, u.LoginName AS StatusByLogin, u.AccountStatus AS StatusByActive
    INTO #L
    FROM View_Action_Item v
    LEFT JOIN Action_Item_Status_History h ON 1 = 0
    LEFT JOIN Users u ON 1 = 0;

    SET @Cols = STUFF((SELECT N',' + QUOTENAME(c.name) FROM tempdb.sys.columns c
                       WHERE c.object_id = OBJECT_ID('tempdb..#L') ORDER BY c.column_id FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, N'');

    SET @Sql = N'INSERT INTO #L (' + @Cols + N') EXEC dbo.spr_GetFollowupList @ActingUserId = @a, @Result = @r OUTPUT, @Reason = @rs OUTPUT;';
    EXEC sp_executesql @Sql, N'@a INT, @r INT OUTPUT, @rs INT OUTPUT', @a = @Acting, @r = @R OUTPUT, @rs = @Rs OUTPUT;

    DROP TABLE #L;
END
GO

-------------------------------------------------------------------------------
-- The texts (read only)
-------------------------------------------------------------------------------
DECLARE @O TABLE (Name SYSNAME);
INSERT INTO @O VALUES ('spr_GetDashboardMeetings'), ('spr_GetFollowupList'), ('spr_sys_ResetDatabase'), ('spr_GetDashboardSummary'),
                      ('spr_GetDashboardActionItems'), ('spr_OpenDashboardActionItem'), ('fn_DashboardActionItemScope');

INSERT INTO #T SELECT 'Texts: the marker RoleExecutive-Step62 in the seven objects', '7',
       CAST((SELECT COUNT(*) FROM @O o WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%RoleExecutive-Step62%') AS VARCHAR(4));

INSERT INTO #T SELECT 'Texts: the earlier markers of the seven objects kept', '22',
       CAST((SELECT COUNT(*)
             FROM (VALUES ('spr_GetDashboardMeetings', 'DashboardMeetings-Step42'), ('spr_GetDashboardMeetings', 'AgendaWaitingFor-Step44'),
                          ('spr_GetDashboardMeetings', 'DashboardSummary-Step45'),
                          ('spr_GetFollowupList', 'FollowupFinal-Step47'), ('spr_GetFollowupList', 'FollowupReports-Step49'),
                          ('spr_sys_ResetDatabase', 'FK#5-ManagerId-NULL'), ('spr_sys_ResetDatabase', 'SystemAccount3-Step18'),
                          ('spr_sys_ResetDatabase', 'MemberTypes-Step21'), ('spr_sys_ResetDatabase', 'ResetSafe-Step29'),
                          ('spr_sys_ResetDatabase', 'DefaultPassword-Step29'), ('spr_sys_ResetDatabase', 'SmtpDefault-Step30'),
                          ('spr_sys_ResetDatabase', 'UserHistory-Step39'), ('spr_sys_ResetDatabase', 'GovernanceLog-Step56'),
                          ('spr_sys_ResetDatabase', 'ManagerNewItem-Step59'), ('spr_sys_ResetDatabase', 'DefaultLogins-Step61'),
                          ('spr_GetDashboardSummary', 'DashboardSummary-Step45'),
                          ('spr_GetDashboardActionItems', 'DashboardAlerts-Step43'), ('spr_GetDashboardActionItems', 'DashboardSummary-Step45'),
                          ('spr_GetDashboardActionItems', 'DashboardFollowupFinal-Step48'),
                          ('spr_OpenDashboardActionItem', 'DashboardAlerts-Step43'), ('spr_OpenDashboardActionItem', 'DashboardFollowupFinal-Step48'),
                          ('fn_DashboardActionItemScope', 'DashboardFollowupFinal-Step48')) m(Obj, Marker)
             WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + m.Obj)), '') LIKE '%' + m.Marker + '%') AS VARCHAR(4));

INSERT INTO #T SELECT 'Texts: procedures, functions and views that name the old role (md_sect, MD Secretar..., mdsect)', 'none',
       ISNULL(STUFF((SELECT ', ' + OBJECT_NAME(object_id) FROM sys.sql_modules
                     WHERE definition LIKE '%md[_]sect%' OR definition LIKE '%MD Secretar%' OR definition LIKE '%mdsect%'
                     ORDER BY OBJECT_NAME(object_id) FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 2, ''), 'none');

DECLARE @Reset NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), N'');
INSERT INTO #T SELECT 'Reset text: seeds the role executive / Executive / Executive, order 6', '1',
       CASE WHEN @Reset LIKE N'%SELECT ''executive'', ''Executive'', ''Executive'', 6, GETDATE(), 1, GETDATE(), 1;%' THEN '1' ELSE '0' END;
INSERT INTO #T SELECT 'Reset text: the sixth seed login is executive, user name Executive, role 6', '1',
       CASE WHEN @Reset LIKE N'%VALUES (''Executive'', 1, 8, NULL, 6, ''executive@example.invalid'', ''executive'', %' THEN '1' ELSE '0' END;
GO

-------------------------------------------------------------------------------
-- The data (read only)
-------------------------------------------------------------------------------
INSERT INTO #T SELECT 'Roles: RoleId 6 code, name, description, order', 'executive|Executive|Executive|6',
       ISNULL((SELECT RTRIM(RoleCode) + '|' + RoleName + '|' + ISNULL(RoleDescription, '-') + '|' + CAST(OrderNo AS VARCHAR(4))
               FROM Roles WHERE RoleId = 6), 'none');

INSERT INTO #T SELECT 'Roles: the codes by RoleId', '1 admin|2 controller|3 manager|4 user|5 mgmt|6 executive',
       ISNULL(STUFF((SELECT '|' + CAST(RoleId AS VARCHAR(4)) + ' ' + RTRIM(RoleCode) FROM Roles ORDER BY RoleId
                     FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, ''), 'none');

INSERT INTO #T SELECT 'Roles: none has the code md_sect or the name MD Secretariat', '0',
       CAST((SELECT COUNT(*) FROM Roles WHERE RoleCode = 'md_sect' OR RoleName = 'MD Secretariat') AS VARCHAR(4));

-- The seeded-login rule of the Fix, letter for letter: a seed left as mdsect fails, unless another user
-- has the login executive (in any capitals); the Fix then rightly kept it and said so: a NOTE row.
DECLARE @SeedLeft INT = (SELECT COUNT(*) FROM Users WHERE UserId = 6 AND RoleId = 6
                         AND LoginName COLLATE Latin1_General_BIN2 = 'mdsect' AND UserName COLLATE Latin1_General_BIN2 = 'MD Secretariat');
IF (@SeedLeft = 1 AND EXISTS (SELECT 1 FROM Users WHERE LoginName = 'executive'))
    INSERT INTO #T SELECT 'Users: seeded login mdsect at UserId 6 kept, another user has the login executive (rename one of them in User Master)', 'NOTE', 'NOTE';
ELSE
    INSERT INTO #T SELECT 'Users: no seeded login left as mdsect / MD Secretariat at UserId 6, role 6', '0', CAST(@SeedLeft AS VARCHAR(4));
GO

-------------------------------------------------------------------------------
-- The audit rows of the Fix (read only): the latest row per field
-------------------------------------------------------------------------------
DECLARE @A TABLE (Tbl VARCHAR(50), Field VARCHAR(50), OldValue NVARCHAR(400), NewValue NVARCHAR(400), BySystem INT);
INSERT INTO @A
SELECT a.Audit_Table, a.Field_Name, LEFT(ISNULL(a.Old_Value, N''), 400), LEFT(ISNULL(a.New_Value, N''), 400),
       CASE WHEN EXISTS (SELECT 1 FROM Users s WHERE s.UserId = a.Update_By AND s.IsSystem = 1) THEN 1 ELSE 0 END
FROM Audit_Trail_Master a
WHERE a.Audit_Trail_Maser_Id IN (SELECT MAX(x.Audit_Trail_Maser_Id) FROM Audit_Trail_Master x
                                 WHERE x.Audit_Type = 'UP' AND x.Key_Value = '6'
                                   AND ((x.Audit_Table = 'Roles' AND x.Key_Field = 'RoleId' AND x.Field_Name IN ('RoleCode', 'RoleName', 'RoleDescription'))
                                     OR (x.Audit_Table = 'Users' AND x.Key_Field = 'UserId' AND x.Field_Name IN ('LoginName', 'UserName')))
                                 GROUP BY x.Audit_Table, x.Field_Name);

-- Reset Database after step 62 clears the audit rows and seeds the new names: no rename to audit (a NOTE row).
-- That is the case when the latest Reset row is newer than the latest Roles audit row of RoleId 6 (or there
-- is none) and the Roles row has not changed since the reset (the reset seeds it before it writes its row);
-- a Fix after a reset that wrote no audit row still FAILs below.
DECLARE @ResetId INT = (SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master WHERE Audit_Table = 'Database' AND Field_Name = 'Reset');
DECLARE @ResetOn DATETIME = (SELECT Update_On FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id = @ResetId);
DECLARE @RoleAuditId INT = (SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master
                            WHERE Audit_Type = 'UP' AND Audit_Table = 'Roles' AND Key_Field = 'RoleId' AND Key_Value = '6' AND Field_Name = 'RoleCode');

IF (@ResetId IS NOT NULL AND (@RoleAuditId IS NULL OR @ResetId > @RoleAuditId)
    AND EXISTS (SELECT 1 FROM Roles WHERE RoleId = 6 AND UpdatedOn <= @ResetOn))
    INSERT INTO #T SELECT 'Audit: Reset Database ran after step 62 (it clears the audit rows, seeds the role and login as Executive): no rename to audit', 'NOTE', 'NOTE';
ELSE
BEGIN
INSERT INTO #T SELECT 'Audit: the latest Roles rows of RoleId 6 (RoleCode, RoleName, new RoleDescription), all by the system account',
       'md_sect>executive|MD Secretariat>Executive|>Executive|by system',
       CAST(ISNULL((SELECT OldValue + N'>' + NewValue FROM @A WHERE Tbl = 'Roles' AND Field = 'RoleCode'), N'none') + N'|'
          + ISNULL((SELECT OldValue + N'>' + NewValue FROM @A WHERE Tbl = 'Roles' AND Field = 'RoleName'), N'none') + N'|'
          + ISNULL((SELECT N'>' + NewValue FROM @A WHERE Tbl = 'Roles' AND Field = 'RoleDescription'), N'none') + N'|'
          + CASE WHEN (SELECT COUNT(*) FROM @A WHERE Tbl = 'Roles' AND BySystem = 1) = 3 THEN N'by system' ELSE N'not all by system' END AS VARCHAR(400));

IF EXISTS (SELECT 1 FROM Users WHERE UserId = 6 AND RoleId = 6
             AND LoginName COLLATE Latin1_General_BIN2 = 'executive' AND UserName COLLATE Latin1_General_BIN2 = 'Executive')
    INSERT INTO #T SELECT 'Audit: the latest Users rows of UserId 6 (the renamed seeded login: LoginName, UserName), by the system account',
           'mdsect>executive|MD Secretariat>Executive|by system',
           CAST(ISNULL((SELECT OldValue + N'>' + NewValue FROM @A WHERE Tbl = 'Users' AND Field = 'LoginName'), N'none') + N'|'
              + ISNULL((SELECT OldValue + N'>' + NewValue FROM @A WHERE Tbl = 'Users' AND Field = 'UserName'), N'none') + N'|'
              + CASE WHEN (SELECT COUNT(*) FROM @A WHERE Tbl = 'Users' AND BySystem = 1) = 2 THEN N'by system' ELSE N'not all by system' END AS VARCHAR(400));
ELSE
    INSERT INTO #T SELECT 'Audit: no Users row of UserId 6 for a rename to executive (no seeded login was renamed here)', '0',
           CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Type = 'UP' AND Audit_Table = 'Users' AND Key_Field = 'UserId'
                   AND Key_Value = '6' AND Field_Name = 'LoginName' AND New_Value = N'executive') AS VARCHAR(4));
END
GO

-------------------------------------------------------------------------------
-- What the role can do, inside a transaction that is rolled back
-------------------------------------------------------------------------------
-- Checks made inside the transaction go into a table variable (it survives the rollback).
DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(400), Actual VARCHAR(400));
DECLARE @MG TABLE (MeetingId INT, CommitteeId INT, CommitteeCode VARCHAR(50), CommitteeName NVARCHAR(200), MeetingNo VARCHAR(50),
                   MeetingDate DATETIME, MeetingTime VARCHAR(50), AgendaSubmissionDate DATETIME, ListCode CHAR(1), StateCode VARCHAR(50),
                   StateLabel VARCHAR(100), Items INT, Approved INT, Rejected INT, Pending INT, WaitingForMe INT);
DECLARE @U INT = (SELECT TOP 1 UserId FROM Users WHERE AccountStatus = 1 AND IsSystem = 0 ORDER BY CASE WHEN RoleId = 6 THEN 0 ELSE 1 END, UserId);
DECLARE @Res INT, @Rsn INT, @Shown INT, @Wait INT, @Role VARCHAR(50);
DECLARE @ErrNo INT = 0;
DECLARE @ErrMsg NVARCHAR(400) = N'';

INSERT INTO #Before
SELECT 'role6', RTRIM(RoleCode) + '|' + RoleName + '|' + ISNULL(RoleDescription, '-') + '|' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Roles WHERE RoleId = 6
UNION ALL
SELECT 'user', CAST(UserId AS NVARCHAR(12)) + '|' + CAST(RoleId AS NVARCHAR(12)) + '|' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Users WHERE UserId = @U;

IF (@U IS NULL)
    INSERT INTO #T VALUES ('An active user who is not the system account (needed for the next checks)', 'one', 'none');
ELSE
BEGIN
    BEGIN TRANSACTION;

    BEGIN TRY
        UPDATE Users SET RoleId = 6 WHERE UserId = @U;

        DELETE FROM @MG;
        INSERT INTO @MG EXEC spr_GetDashboardMeetings @ActingUserId = @U, @CommitteeId = 0, @DepartmentId = 0,
             @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT, @StatisticsShown = @Shown OUTPUT, @ActingRoleCode = @Role OUTPUT, @WaitingShown = @Wait OUTPUT;
        INSERT INTO @T SELECT 'Executive: spr_GetDashboardMeetings Result, Reason, statistics, Waiting column, role code', '1 0 1 0 executive',
               CAST(ISNULL(@Res, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@Rsn, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@Shown, -1) AS VARCHAR(4)) + ' '
             + CAST(ISNULL(@Wait, -1) AS VARCHAR(4)) + ' ' + ISNULL(@Role, 'NULL');

        EXEC #ZZ62Followup @Acting = @U, @R = @Res OUTPUT, @Rs = @Rsn OUTPUT;
        INSERT INTO @T SELECT 'Executive: spr_GetFollowupList Result, Reason (the list, read only)', '1 0',
               CAST(ISNULL(@Res, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@Rsn, -1) AS VARCHAR(4));

        -- The old code, for a moment: no access anywhere (no second spelling in the texts)
        UPDATE Roles SET RoleCode = 'md_sect' WHERE RoleId = 6;

        DELETE FROM @MG;
        INSERT INTO @MG EXEC spr_GetDashboardMeetings @ActingUserId = @U, @CommitteeId = 0, @DepartmentId = 0,
             @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT, @StatisticsShown = @Shown OUTPUT, @ActingRoleCode = @Role OUTPUT, @WaitingShown = @Wait OUTPUT;
        INSERT INTO @T SELECT 'Old code md_sect: spr_GetDashboardMeetings refuses (Result, Reason, statistics, role code)', '0 4 0 NULL',
               CAST(ISNULL(@Res, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@Rsn, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@Shown, -1) AS VARCHAR(4)) + ' '
             + ISNULL(@Role, 'NULL');

        EXEC #ZZ62Followup @Acting = @U, @R = @Res OUTPUT, @Rs = @Rsn OUTPUT;
        INSERT INTO @T SELECT 'Old code md_sect: spr_GetFollowupList refuses (Result, Reason)', '0 4',
               CAST(ISNULL(@Res, -1) AS VARCHAR(4)) + ' ' + CAST(ISNULL(@Rsn, -1) AS VARCHAR(4));
    END TRY
    BEGIN CATCH
        SET @ErrNo = ERROR_NUMBER();
        SET @ErrMsg = LEFT(ERROR_MESSAGE(), 400);
    END CATCH

    IF (@@TRANCOUNT > 0)
        ROLLBACK TRANSACTION;

    IF (@ErrNo <> 0)
        INSERT INTO @T VALUES ('Unexpected error - the checks after it did not run', 'No error',
                               'Error ' + CAST(@ErrNo AS VARCHAR(12)) + ': ' + LEFT(@ErrMsg, 300));
END

INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

-------------------------------------------------------------------------------
-- After: nothing changed
-------------------------------------------------------------------------------
DECLARE @OpenTran INT;
-- Read before any other statement: inside an INSERT, @@TRANCOUNT also counts that statement's own transaction.
SET @OpenTran = @@TRANCOUNT;

INSERT INTO #T SELECT 'After: no open transaction', '0', CAST(@OpenTran AS VARCHAR(4));

INSERT INTO #T SELECT 'After: the Roles row of RoleId 6 and the borrowed user as before the test', 'same',
       CASE WHEN EXISTS (SELECT 1 FROM #Before b
                         WHERE b.Value <> ISNULL(CASE b.Item
                                   WHEN 'role6' THEN (SELECT RTRIM(RoleCode) + '|' + RoleName + '|' + ISNULL(RoleDescription, '-') + '|' + CONVERT(VARCHAR(23), UpdatedOn, 121)
                                                      FROM Roles WHERE RoleId = 6)
                                   ELSE (SELECT CAST(UserId AS NVARCHAR(12)) + '|' + CAST(RoleId AS NVARCHAR(12)) + '|' + CONVERT(VARCHAR(23), UpdatedOn, 121)
                                         FROM Users WHERE UserId = CAST(LEFT(b.Value, CHARINDEX('|', b.Value) - 1) AS INT)) END, N'gone'))
            THEN 'changed' ELSE 'same' END;
GO

SELECT TestNo, Test, Expected, Actual, CASE WHEN Expected = 'NOTE' AND Actual = 'NOTE' THEN 'NOTE' WHEN Expected = Actual THEN 'PASS' ELSE 'FAIL' END AS Status
FROM #T ORDER BY TestNo;

SELECT CAST(SUM(CASE WHEN Expected = Actual AND Expected <> 'NOTE' THEN 1 ELSE 0 END) AS VARCHAR(4)) + ' passed, '
     + CAST(SUM(CASE WHEN Expected = Actual THEN 0 ELSE 1 END) AS VARCHAR(4)) + ' failed'
     + CASE WHEN SUM(CASE WHEN Expected = 'NOTE' AND Actual = 'NOTE' THEN 1 ELSE 0 END) > 0
            THEN ', ' + CAST(SUM(CASE WHEN Expected = 'NOTE' AND Actual = 'NOTE' THEN 1 ELSE 0 END) AS VARCHAR(4)) + ' note' ELSE '' END AS Summary
FROM #T;

DROP TABLE #T;
DROP TABLE #Before;
DROP PROCEDURE #ZZ62Followup;
GO

SET NOEXEC OFF;
GO

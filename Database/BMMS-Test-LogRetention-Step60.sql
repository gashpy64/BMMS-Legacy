/* ============================================================================
   BMMS - Tests for BMMS-Fix-LogRetention-Step60.sql (step 60, step LR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-LogRetention-Step60.sql, on the
   TEST COPY (BMMS_Test). It stops if step 60 is not installed, and on a
   database named BMMS.

   Part 1, read only:
     * the marker LogRetention-Step60 in spr_SetLogRetentionDays; its
       parameters (@Days int, @ActingUserId int); no THROW in it
     * the row LogRetentionDays exists and holds a whole number from 30 to
       730; spr_GetAppSetting returns it
   Part 2, inside one transaction that is ROLLED BACK, with made-up users
   ZZ60 (an Admin, an inactive Admin, a Controller), through the real
   procedure:
     * an Admin saves 120: Result 1, the value 120, one Audit_Trail_Master
       row (App_Setting, LogRetentionDays, old and new value, the Admin)
     * the same value again: Result 1 and no audit row
     * 29, 731, 0 and NULL: Result 0, Reason 3 and the value; nothing
       written
     * the limits 30 and 730 accepted
     * a Controller: Reason 4; an inactive Admin, an unknown user and NULL:
       Reason 8; nothing written
     * no Governance_Change_Log row from any of these saves
     * with the row deleted, an Admin's save adds it again (old value '')
   After the rollback: Users, App_Setting, Audit_Trail_Master and
   Governance_Change_Log as before, no ZZ60 user left, every identity counter
   put back.

   Result: one grid, one row per check (19 rows). Status should be PASS for
   every row. SKIPPED means a lookup row needed for the checks does not
   exist.

   It has no USE line: select the database in SSMS first (the test copy). It
   stops if the current database name does not start with "BMMS", or is
   BMMS. Written for compatibility level 100. Plain ASCII.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the test copy of the BMMS database and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@CurrentDatabase = 'BMMS')
BEGIN
    RAISERROR('Current database is "%s". This test runs on the test copy only (for example BMMS_Test). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetLogRetentionDays')), '') NOT LIKE '%LogRetention-Step60%')
BEGIN
    RAISERROR('Step 60 is not installed in "%s". Run BMMS-Fix-LogRetention-Step60.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(600), Actual VARCHAR(600));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000),
                  Txt AS ('Result ' + CAST(Result AS VARCHAR(2)) + ', Reason ' + CAST(Reason AS VARCHAR(3))
                          + CASE WHEN ReasonDetail <> '' THEN ', ' + CAST(ReasonDetail AS VARCHAR(200)) ELSE '' END));
DECLARE @G TABLE (SettingCode VARCHAR(50), SettingValue VARCHAR(250), Description VARCHAR(250), LastChangedOn DATETIME, LastChangedBy VARCHAR(250));
DECLARE @Ident TABLE (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);

DECLARE @Proc NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetLogRetentionDays')), '');

DECLARE @Now DATETIME = GETDATE();
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @AdminRoleId INT = (SELECT TOP 1 RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @CtrlRoleId INT = (SELECT TOP 1 RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @DepartmentId INT = (SELECT TOP 1 DepartmentId FROM Department ORDER BY DepartmentId);
DECLARE @DesignationId INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @Unknown INT = ISNULL((SELECT MAX(UserId) FROM Users), 0) + 100000;

DECLARE @Adm INT, @AdmOff INT, @Ctl INT;
DECLARE @Value VARCHAR(250), @Before VARCHAR(250), @A1 VARCHAR(400), @A2 VARCHAR(400), @A3 VARCHAR(400);
DECLARE @AuditBefore INT, @GovBefore INT;
DECLARE @UsersBefore VARCHAR(40), @SettingsBefore VARCHAR(40), @AuditRowsBefore VARCHAR(40), @GovRowsBefore VARCHAR(40);
DECLARE @TableName SYSNAME, @SavedValue BIGINT, @SeedValue BIGINT, @IncrementValue BIGINT, @Sql NVARCHAR(400);

-------------------------------------------------------------------------------
-- Part 1 - read only
-------------------------------------------------------------------------------
SET @Value = (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays');

INSERT INTO @T SELECT 'Marker LogRetention-Step60 in spr_SetLogRetentionDays', '1',
       CASE WHEN @Proc LIKE '%LogRetention-Step60%' THEN '1' ELSE '0' END;
INSERT INTO @T SELECT 'spr_SetLogRetentionDays: parameters (names, order, types)', '@Days int(4),@ActingUserId int(4)',
       ISNULL(STUFF((SELECT ',' + p.name + ' ' + TYPE_NAME(p.user_type_id) + '(' + CAST(p.max_length AS VARCHAR(6)) + ')'
                     FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_SetLogRetentionDays')
                     ORDER BY p.parameter_id FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 1, ''), '');
INSERT INTO @T SELECT 'No THROW in spr_SetLogRetentionDays (compatibility level 100)', '0',
       CASE WHEN @Proc LIKE '%THROW%' THEN '1' ELSE '0' END;
INSERT INTO @T SELECT 'Row LogRetentionDays: exists, a whole number from 30 to 730', '1 1',
       CASE WHEN @Value IS NOT NULL THEN '1' ELSE '0' END + ' '
     + CASE WHEN CASE WHEN LEN(ISNULL(@Value, '')) BETWEEN 2 AND 3 AND @Value NOT LIKE '%[^0-9]%'
                      THEN CAST(@Value AS INT) ELSE 0 END BETWEEN 30 AND 730 THEN '1' ELSE '0' END;
INSERT INTO @G EXEC spr_GetAppSetting @SettingCode = 'LogRetentionDays';
INSERT INTO @T SELECT 'spr_GetAppSetting returns the row with its value', '1 ' + ISNULL(@Value, '-'),
       CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4)) + ' ' + ISNULL((SELECT TOP 1 SettingValue FROM @G), '-');

IF (@Sys IS NULL OR @AdminRoleId IS NULL OR @CtrlRoleId IS NULL OR @DepartmentId IS NULL OR @DesignationId IS NULL OR @Value IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, the Admin or Controller role, a department, a designation or the setting row is missing', 'PASS', 'SKIPPED');
    GOTO Report;
END

-- Before the test: rows and identity counters (put back and compared after the rollback)
INSERT INTO @Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

SELECT @UsersBefore = CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, UserName, RoleId, AccountStatus)), 0) AS VARCHAR(12)) FROM Users;
SELECT @SettingsBefore = CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(SettingCode, SettingValue)), 0) AS VARCHAR(12)) FROM App_Setting;
SELECT @AuditRowsBefore = CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master;
SELECT @GovRowsBefore = CAST(COUNT(*) AS VARCHAR(12)) FROM Governance_Change_Log;

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- Fixtures
    ---------------------------------------------------------------------------
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ60 admin', @DepartmentId, @DesignationId, NULL, @AdminRoleId, 'zz60adm@example.invalid', 'zz60adm', 'not-a-login', 1, @Now, @Sys, @Now, @Sys);
    SET @Adm = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ60 admin off', @DepartmentId, @DesignationId, NULL, @AdminRoleId, 'zz60off@example.invalid', 'zz60off', 'not-a-login', 0, @Now, @Sys, @Now, @Sys);
    SET @AdmOff = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('ZZ60 controller', @DepartmentId, @DesignationId, NULL, @CtrlRoleId, 'zz60ctl@example.invalid', 'zz60ctl', 'not-a-login', 1, @Now, @Sys, @Now, @Sys);
    SET @Ctl = SCOPE_IDENTITY();

    SET @GovBefore = (SELECT COUNT(*) FROM Governance_Change_Log);

    -- Start from a known value other than 120 (the row's own value may already be 120)
    UPDATE App_Setting SET SettingValue = '90' WHERE SettingCode = 'LogRetentionDays';

    ---------------------------------------------------------------------------
    -- Part 2a - an Admin saves
    ---------------------------------------------------------------------------
    SET @AuditBefore = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 120, @ActingUserId = @Adm;
    INSERT INTO @T SELECT 'Admin saves 120: done, the value 120, one audit row', 'Result 1, Reason 0 | 120 | 1',
           ISNULL((SELECT Txt FROM @R), 'no result') + ' | '
         + ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays'), '-') + ' | '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore) AS VARCHAR(12));

    INSERT INTO @T SELECT 'The audit row: UP, App_Setting, SettingCode, LogRetentionDays, SettingValue, 90 to 120, by the Admin',
           'UP App_Setting SettingCode LogRetentionDays SettingValue 90 120 1',
           ISNULL((SELECT TOP 1 Audit_Type + ' ' + Audit_Table + ' ' + Key_Field + ' ' + Key_Value + ' ' + Field_Name + ' '
                          + Old_Value + ' ' + New_Value + ' ' + CASE WHEN Update_By = @Adm THEN '1' ELSE '0' END
                   FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore ORDER BY Audit_Trail_Maser_Id), 'no row');

    SET @AuditBefore = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 120, @ActingUserId = @Adm;
    INSERT INTO @T SELECT 'Admin saves the same value again: done, no audit row', 'Result 1, Reason 0 | 0',
           ISNULL((SELECT Txt FROM @R), 'no result') + ' | '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- Part 2b - values out of range: refused, nothing written
    ---------------------------------------------------------------------------
    SET @AuditBefore = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);

    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 29, @ActingUserId = @Adm;
    SET @A1 = ISNULL((SELECT Txt FROM @R), 'no result');
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 731, @ActingUserId = @Adm;
    SET @A2 = ISNULL((SELECT Txt FROM @R), 'no result');
    INSERT INTO @T SELECT '29 and 731 refused', 'Result 0, Reason 3, 29 | Result 0, Reason 3, 731', @A1 + ' | ' + @A2;

    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 0, @ActingUserId = @Adm;
    SET @A1 = ISNULL((SELECT Txt FROM @R), 'no result');
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = NULL, @ActingUserId = @Adm;
    SET @A2 = ISNULL((SELECT Txt FROM @R), 'no result');
    INSERT INTO @T SELECT '0 and NULL refused', 'Result 0, Reason 3, 0 | Result 0, Reason 3, NULL', @A1 + ' | ' + @A2;

    INSERT INTO @T SELECT 'After the refused values: still 120, no audit row', '120 0',
           ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays'), '-') + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- Part 2c - the limits
    ---------------------------------------------------------------------------
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 30, @ActingUserId = @Adm;
    SET @A1 = ISNULL((SELECT Txt FROM @R), 'no result') + ' ' + ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays'), '-');
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 730, @ActingUserId = @Adm;
    SET @A2 = ISNULL((SELECT Txt FROM @R), 'no result') + ' ' + ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays'), '-');
    INSERT INTO @T SELECT 'The limits 30 and 730 accepted', 'Result 1, Reason 0 30 | Result 1, Reason 0 730', @A1 + ' | ' + @A2;

    ---------------------------------------------------------------------------
    -- Part 2d - who may save
    ---------------------------------------------------------------------------
    SET @AuditBefore = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);

    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 60, @ActingUserId = @Ctl;
    INSERT INTO @T SELECT 'A Controller refused', 'Result 0, Reason 4', ISNULL((SELECT Txt FROM @R), 'no result');

    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 60, @ActingUserId = @AdmOff;
    SET @A1 = ISNULL((SELECT Txt FROM @R), 'no result');
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 60, @ActingUserId = @Unknown;
    SET @A2 = ISNULL((SELECT Txt FROM @R), 'no result');
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 60, @ActingUserId = NULL;
    SET @A3 = ISNULL((SELECT Txt FROM @R), 'no result');
    INSERT INTO @T SELECT 'An inactive Admin, an unknown user and NULL refused', 'Result 0, Reason 8 | Result 0, Reason 8 | Result 0, Reason 8',
           @A1 + ' | ' + @A2 + ' | ' + @A3;

    INSERT INTO @T SELECT 'After the refused users: still 730, no audit row', '730 0',
           ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays'), '-') + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore) AS VARCHAR(12));

    INSERT INTO @T SELECT 'No Governance_Change_Log row from any save', '0',
           CAST((SELECT COUNT(*) FROM Governance_Change_Log) - @GovBefore AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- Part 2e - the row missing: an Admin's save adds it again
    ---------------------------------------------------------------------------
    DELETE FROM App_Setting WHERE SettingCode = 'LogRetentionDays';
    SET @AuditBefore = ISNULL((SELECT MAX(Audit_Trail_Maser_Id) FROM Audit_Trail_Master), 0);
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_SetLogRetentionDays @Days = 90, @ActingUserId = @Adm;
    INSERT INTO @T SELECT 'Row missing: an Admin saves 90, the row is added, one audit row from an empty value', 'Result 1, Reason 0 | 90 | 1 (empty)',
           ISNULL((SELECT Txt FROM @R), 'no result') + ' | '
         + ISNULL((SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays'), '-') + ' | '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore) AS VARCHAR(12))
         + ISNULL((SELECT TOP 1 CASE WHEN Old_Value = '' THEN ' (empty)' ELSE ' (' + Old_Value + ')' END
                   FROM Audit_Trail_Master WHERE Audit_Trail_Maser_Id > @AuditBefore), '');

END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error - tests after this point did not run', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ' line ' + CAST(ERROR_LINE() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 300));
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

-- Every identity counter as before the test (a rolled-back insert still moves it)
DECLARE IdentCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT TableName, SavedValue, SeedValue, IncrementValue FROM @Ident;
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

INSERT INTO @T SELECT 'After the rollback: Users, App_Setting, Audit_Trail_Master, Governance_Change_Log as before; no ZZ60 user left',
       'same same same same 0',
       CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, UserName, RoleId, AccountStatus)), 0) AS VARCHAR(12)) FROM Users) = @UsersBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(SettingCode, SettingValue)), 0) AS VARCHAR(12)) FROM App_Setting) = @SettingsBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master) = @AuditRowsBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) FROM Governance_Change_Log) = @GovRowsBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz60%') AS VARCHAR(12));

INSERT INTO @T SELECT 'Identity counters as before the test', '0',
       CAST((SELECT COUNT(*) FROM @Ident i JOIN sys.tables t ON t.name = i.TableName JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12));

Report:

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = 'SKIPPED' THEN 'SKIPPED'
            WHEN Actual = Expected THEN 'PASS'
            ELSE 'FAIL' END AS Status
FROM @T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND (Actual <> Expected OR Actual IS NULL) THEN 1 ELSE 0 END) AS Failed,
       SUM(CASE WHEN Actual = 'SKIPPED' THEN 1 ELSE 0 END) AS Skipped
FROM @T;
GO

SET NOEXEC OFF;
GO

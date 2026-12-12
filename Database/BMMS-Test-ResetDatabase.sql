/* ============================================================================
   BMMS - Critical fix #5: Reset Database still works with the 21 user keys
   (and, since step 29, refuses safely and rolls back on failure)
   ----------------------------------------------------------------------------
   TEST DATABASE ONLY. This script EXECUTES spr_sys_ResetDatabase, the
   procedure that wipes every table and re-creates the default rows.

   It refuses to run in a database named exactly "BMMS". Run it only in the
   restored test copy (for example BMMS_Test), after
   BMMS-Fix-UserDelete-Procedure.sql, BMMS-Add-ForeignKeys-Step5.sql and
   BMMS-Fix-ResetDatabase-Step29.sql (step 29; it stops, changing nothing,
   if step 29 is not installed).

   How it protects the test copy:
     * every reset runs inside a transaction that is ROLLED BACK, so all rows
       come back;
     * identity counters are not reliably covered by a rollback, so every
       table's counter is saved before the reset and reseeded afterwards
       (after part 1 and again after part 2).
   The last rows of the result grid confirm that row counts and identity
   counters are the same as before the test.

   Part 1, checked while the database is in its reset state:
     * the procedure runs to completion with all keys in place
     * the 6 default users exist (step 61: one per role), admin is user 1,
       and the seeded manager link points at a real user
     * the seeded committee (step 61: one) points at a real user
     * no user-id column covered by a key holds an unknown user
     * all 21 keys still exist and are trusted
     * a new user and a new committee can be added by user 1
       (step 67: user 1, the system account, is refused the committee
       (Reason 38); the seeded Controller, login controller, is active
       and adds it: two checks more)
     * the new, unused user can be deleted; admin (who has history) cannot
     * with step 19 installed: the organisation settings are unchanged
     * with step 21 installed: the six member types are seeded with their
       scope, display order and reserved flag
     * step 29: the reset (database name typed in lower case) returns
       Result 1; one audit row names the acting user; the send-mail audit is
       cleared; the six seeded users (step 61) have the hashes of the
       default password (the stored strings are compared; the hashes
       themselves are checked against the password in C#, outside SQL)

   Part 2 (step 29), each inside a rolled-back transaction:
     * the procedure text keeps the texts of steps 3, 18 and 21
     * refused without changing anything: a wrong database name (Reason 3),
       an empty name (3), a user who is not an Admin (4), an unknown user (8)
     * a forced failure (a test trigger on Committee that raises an error on
       the last seed insert): the error reaches the caller (since step 61 as
       error 50000 whose text names the trigger's error 50029), the procedure has
       rolled back, every table has its rows and every identity counter its
       value again (put back by the procedure itself), and the trigger is gone

   Step 30 (safe SMTP default), only when BMMS-Fix-SmtpDefault-Step30.sql is
   installed (32 checks without it, 40 with it):
     * part 1: the mail settings are set to sample values in two rows (rolled
       back); after the reset SMTP_Master has exactly one row, the safe
       default (localhost, 25, no user, no password, noreply@example.invalid,
       no Bcc)
     * part 2: the marker in the three procedures and the reset asks the
       helper for no result row; the forced failure leaves SMTP_Master as it
       was before the test; spr_sys_SetSmtpDefault on an empty table writes
       the one default row, and with a wrong database name is refused
       (Reason 3) and changes nothing; spr_UpdateSMTPMaster on an empty table
       inserts the row and a second save updates it (each rolled back)
     * last: SMTP_Master rows and values are as before the test (since step
       SX5 with EnableSsl)
   The mail settings of the test copy are only compared, never shown.
   Since step 66 the committee save and spr_UpdateSMTPMaster check the acting
   user and return Result, Reason, ReasonDetail (kept out of the grid): the
   committee save by user 1 (the Admin after the reset), the mail settings
   save with @ActingUserId = an active Admin.

   Result: one grid, one row per check. Status should be PASS for every row.
   The procedure's own Result row of part 1 appears as a small grid above it.

   It has no USE line: select the TEST database in SSMS first.
   ============================================================================ */

SET NOCOUNT ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

-- Step SX5 (T4): this test runs on BMMS_Test only (exact name; was: any BMMS% name)
IF (@CurrentDatabase <> N'BMMS_Test')
BEGIN
    RAISERROR('Current database is "%s". This test runs only on BMMS_Test. Select BMMS_Test and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF NOT EXISTS (SELECT 1 FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_sys_ResetDatabase') AND name = '@ConfirmDatabaseName')
BEGIN
    RAISERROR('Step 29 (BMMS-Fix-ResetDatabase-Step29.sql) is not installed in "%s". Install it first; this test calls the step 29 procedure. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Counts') IS NOT NULL DROP TABLE #Counts;
IF OBJECT_ID('tempdb..#ZZ_Step29_PutCountersBack') IS NOT NULL DROP PROCEDURE #ZZ_Step29_PutCountersBack;
IF OBJECT_ID('tempdb..#ZZ_Step29_Changed') IS NOT NULL DROP PROCEDURE #ZZ_Step29_Changed;
IF OBJECT_ID('tempdb..#Smtp') IS NOT NULL DROP TABLE #Smtp;
IF OBJECT_ID('tempdb..#ZZ_Step30_Smtp') IS NOT NULL DROP PROCEDURE #ZZ_Step30_Smtp;

-- A test trigger left behind by an interrupted earlier run
IF OBJECT_ID('dbo.trg_ZZ_Step29Test_Fail', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_ZZ_Step29Test_Fail;

-- Temporary tables, not table variables: the identity counters are put back
-- and checked in separate batches further down.
CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(120), Expected VARCHAR(50), Actual VARCHAR(250));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Counts (TableName SYSNAME, RowsBefore INT, RowsAfter INT NULL);
CREATE TABLE #Smtp (RowsBefore INT, SnapshotBefore VARCHAR(MAX));

DECLARE @Sql NVARCHAR(MAX);
DECLARE @TableName SYSNAME;
DECLARE @Rows INT;

-------------------------------------------------------------------------------
-- Before: identity counters and row counts of every table
-------------------------------------------------------------------------------
INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

DECLARE TableCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT name FROM sys.tables WHERE is_ms_shipped = 0 AND name <> 'sysdiagrams' ORDER BY name;

OPEN TableCursor;
FETCH NEXT FROM TableCursor INTO @TableName;

WHILE (@@FETCH_STATUS = 0)
BEGIN
    SET @Sql = N'SELECT @n = COUNT(*) FROM dbo.' + QUOTENAME(@TableName);
    EXEC sp_executesql @Sql, N'@n INT OUTPUT', @n = @Rows OUTPUT;
    INSERT INTO #Counts (TableName, RowsBefore) VALUES (@TableName, @Rows);
    FETCH NEXT FROM TableCursor INTO @TableName;
END

CLOSE TableCursor;
DEALLOCATE TableCursor;
GO

-------------------------------------------------------------------------------
-- Put the identity counters back (called after part 1 and after part 2).
-- On SQL Server 2025 a rollback was seen to leave some counters at a wrong
-- value while the catalog still showed the old one, so every counter that
-- has ever been used is reseeded to its saved value, without comparing.
-------------------------------------------------------------------------------
CREATE PROCEDURE #ZZ_Step29_PutCountersBack
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @TableName SYSNAME;
    DECLARE @SavedValue BIGINT;
    DECLARE @SeedValue BIGINT;
    DECLARE @IncrementValue BIGINT;
    DECLARE @Reseed BIGINT;

    DECLARE IdentCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT TableName, SavedValue, SeedValue, IncrementValue FROM #Ident;

    OPEN IdentCursor;
    FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;

    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        -- A counter that was never used before the test and still has not been
        -- used needs nothing (reseeding it would change its first value).
        IF (@SavedValue IS NOT NULL
            OR EXISTS (SELECT 1 FROM sys.identity_columns ic
                       WHERE ic.object_id = OBJECT_ID('dbo.' + QUOTENAME(@TableName)) AND ic.last_value IS NOT NULL))
        BEGIN
            SET @Reseed = ISNULL(@SavedValue, @SeedValue - @IncrementValue);
            SET @Sql = N'DBCC CHECKIDENT (''dbo.' + QUOTENAME(@TableName) + N''', RESEED, ' + CAST(@Reseed AS NVARCHAR(20)) + N') WITH NO_INFOMSGS';
            EXEC sp_executesql @Sql;
        END

        FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
    END

    CLOSE IdentCursor;
    DEALLOCATE IdentCursor;
END
GO

-------------------------------------------------------------------------------
-- How many tables have another row count than before the test, and how many
-- used identity counters another value (part 2: "nothing changed")
-------------------------------------------------------------------------------
CREATE PROCEDURE #ZZ_Step29_Changed
    @Tables INT OUTPUT,
    @Counters INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @TableName SYSNAME;
    DECLARE @RowsBefore INT;
    DECLARE @Rows INT;

    SET @Tables = 0;

    DECLARE ChangedCursor CURSOR LOCAL FAST_FORWARD FOR SELECT TableName, RowsBefore FROM #Counts;

    OPEN ChangedCursor;
    FETCH NEXT FROM ChangedCursor INTO @TableName, @RowsBefore;

    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        SET @Sql = N'SELECT @n = COUNT(*) FROM dbo.' + QUOTENAME(@TableName);
        EXEC sp_executesql @Sql, N'@n INT OUTPUT', @n = @Rows OUTPUT;
        IF (@Rows <> @RowsBefore)
            SET @Tables = @Tables + 1;
        FETCH NEXT FROM ChangedCursor INTO @TableName, @RowsBefore;
    END

    CLOSE ChangedCursor;
    DEALLOCATE ChangedCursor;

    SELECT @Counters = COUNT(*)
    FROM #Ident i
    WHERE i.SavedValue IS NOT NULL
    AND CAST(IDENT_CURRENT('dbo.' + QUOTENAME(i.TableName)) AS BIGINT) <> i.SavedValue;
END
GO

-------------------------------------------------------------------------------
-- Step 30: the mail settings as one string, to compare (never shown): per row
-- server|port|user|password|from|bcc, NULL as (null), rows sorted (SMTP_Master
-- has no key) and joined by #
-------------------------------------------------------------------------------
CREATE PROCEDURE #ZZ_Step30_Smtp
    @Rows INT OUTPUT,
    @Snapshot VARCHAR(MAX) OUTPUT,
    @IncludeSsl BIT = 0   -- Step SX5 (T5): 1 for the before / after comparisons only; the value checks keep 0
AS
BEGIN
    SET NOCOUNT ON;

    SELECT @Rows = COUNT(*) FROM dbo.SMTP_Master;

    SELECT @Snapshot = ISNULL(STUFF((
        SELECT '#' + r.Line
        FROM (SELECT ISNULL(RTRIM(CAST(SMTPServer AS VARCHAR(MAX))), '(null)') + '|'
                   + ISNULL(RTRIM(CAST(SMTPServerPort AS VARCHAR(MAX))), '(null)') + '|'
                   + ISNULL(RTRIM(CAST(UserName AS VARCHAR(MAX))), '(null)') + '|'
                   + ISNULL(RTRIM(CAST([Password] AS VARCHAR(MAX))), '(null)') + '|'
                   + ISNULL(RTRIM(CAST(FromMailId AS VARCHAR(MAX))), '(null)') + '|'
                   + ISNULL(RTRIM(CAST(Bcc AS VARCHAR(MAX))), '(null)') AS Line
              FROM dbo.SMTP_Master) r
        ORDER BY r.Line
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 1, ''), '');

    -- Step SX5 (T5): SMTP_Master.EnableSsl (step 64) in the before / after snapshots too (@IncludeSsl = 1), read only
    -- when the column exists (dynamic SQL, so the script still runs before step 64); the values in the order of the lines
    IF (@IncludeSsl = 1 AND COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NOT NULL)
    BEGIN
        DECLARE @Ssl VARCHAR(MAX);
        EXEC sp_executesql N'SELECT @SslOut = ISNULL(STUFF((
            SELECT ''#'' + ISNULL(CAST(EnableSsl AS VARCHAR(1)), ''(null)'')
            FROM dbo.SMTP_Master
            ORDER BY ISNULL(RTRIM(CAST(SMTPServer AS VARCHAR(MAX))), ''(null)''), ISNULL(RTRIM(CAST(SMTPServerPort AS VARCHAR(MAX))), ''(null)''), ISNULL(RTRIM(CAST(UserName AS VARCHAR(MAX))), ''(null)''), ISNULL(RTRIM(CAST([Password] AS VARCHAR(MAX))), ''(null)''), ISNULL(RTRIM(CAST(FromMailId AS VARCHAR(MAX))), ''(null)''), ISNULL(RTRIM(CAST(Bcc AS VARCHAR(MAX))), ''(null)''), EnableSsl
            FOR XML PATH(''''), TYPE).value(''.'', ''VARCHAR(MAX)''), 1, 1, ''''), '''')', N'@SslOut VARCHAR(MAX) OUTPUT', @SslOut = @Ssl OUTPUT;
        SET @Snapshot = @Snapshot + '|EnableSsl:' + @Ssl;
    END
END
GO

-- Step 30: the mail settings before the test
DECLARE @SmtpRows INT;
DECLARE @SmtpSnapshot VARCHAR(MAX);

EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnapshot OUTPUT, @IncludeSsl = 1;
INSERT INTO #Smtp (RowsBefore, SnapshotBefore) VALUES (@SmtpRows, @SmtpSnapshot);
GO

-------------------------------------------------------------------------------
-- Part 1: the reset, inside a transaction that is rolled back
-------------------------------------------------------------------------------
-- Checks made inside the transaction go into a table variable (it survives
-- the rollback) and are copied to #T afterwards.
DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(120), Expected VARCHAR(50), Actual VARCHAR(250));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));   -- spr_DeleteUserByUserId returns Result, Reason, ReasonDetail

DECLARE @Now DATETIME = GETDATE();
DECLARE @Sql NVARCHAR(MAX);
DECLARE @TableName SYSNAME;
DECLARE @Rows INT;
DECLARE @NewUserId INT;
DECLARE @DepartmentId INT;
DECLARE @DesignationId INT;
DECLARE @RoleId INT;
DECLARE @Orphans INT;

-- Step 29: the acting Admin and the database name (typed in lower case: the name is compared ignoring case)
DECLARE @AdminId INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                        WHERE r.RoleCode = 'admin' AND u.AccountStatus = 1 ORDER BY u.UserId);
DECLARE @AdminLogin VARCHAR(50) = (SELECT CAST(LoginName AS VARCHAR(50)) FROM Users WHERE UserId = @AdminId);
DECLARE @TypedName NVARCHAR(128) = LOWER(DB_NAME());
DECLARE @ResetResult INT;
DECLARE @ResetReason INT;
DECLARE @AuditAfterReset VARCHAR(250) = 'not read';
DECLARE @SendMailAfterReset VARCHAR(12) = 'not read';

-- Step 30: the reset replaces the mail settings by the safe default
DECLARE @Step30 INT = CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%SmtpDefault-Step30%' THEN 1 ELSE 0 END;
DECLARE @SmtpDefault VARCHAR(100) = 'localhost|25|||noreply@example.invalid|';
DECLARE @SmtpRowsAfterReset INT;
DECLARE @SmtpAfterReset VARCHAR(MAX);

DECLARE @KeyCols TABLE (TableName SYSNAME, ColumnName SYSNAME);

INSERT INTO @KeyCols (TableName, ColumnName)
SELECT OBJECT_NAME(fc.parent_object_id), COL_NAME(fc.parent_object_id, fc.parent_column_id)
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fc ON fc.constraint_object_id = fk.object_id
WHERE fk.referenced_object_id = OBJECT_ID('dbo.Users');

-- Step 19: the organisation settings before the reset (they must survive it)
DECLARE @Step19 INT = CASE WHEN OBJECT_ID('dbo.spr_GetOrganisationSettings', 'P') IS NOT NULL THEN 1 ELSE 0 END;
DECLARE @OrgBefore VARCHAR(MAX) = '';
DECLARE @OrgAfter VARCHAR(MAX) = '';
DECLARE @OrgSql NVARCHAR(MAX) = N'SELECT @s = ISNULL(STUFF((SELECT ''|'' + SettingCode + ''='' + SettingValue FROM dbo.App_Setting
    WHERE SettingCode <> ''AgendaControllerBypass'' ORDER BY SettingCode FOR XML PATH(''''), TYPE).value(''.'', ''VARCHAR(MAX)''), 1, 1, ''''), '''')';

BEGIN TRANSACTION;

BEGIN TRY

    -- Step 19: two sample values (rolled back), then the settings as they are before the reset
    IF (@Step19 = 1)
    BEGIN
        UPDATE App_Setting SET SettingValue = 'Example Company Limited' WHERE SettingCode = 'OrganisationName';
        UPDATE App_Setting SET SettingValue = 'Sampletown' WHERE SettingCode = 'RegisteredOfficeCity';
        EXEC sp_executesql @OrgSql, N'@s VARCHAR(MAX) OUTPUT', @s = @OrgBefore OUTPUT;
    END

    -- Step 30: sample settings in two rows (rolled back); the reset must leave one default row
    IF (@Step30 = 1)
    BEGIN
        UPDATE SMTP_Master SET SMTPServer = 'smtp.sample.invalid', SMTPServerPort = '587', UserName = 'sampleuser',
               [Password] = 'sample-not-a-secret', FromMailId = 'sample@example.invalid', Bcc = 'copy@example.invalid';
        INSERT INTO SMTP_Master (SMTPServer, SMTPServerPort, UserName, [Password], FromMailId, Bcc)
        VALUES ('smtp2.sample.invalid', '2525', 'sampleuser2', 'sample-not-a-secret', 'sample2@example.invalid', '');
    END

    EXEC spr_sys_ResetDatabase @ActingUserId = @AdminId, @ConfirmDatabaseName = @TypedName,
         @Result = @ResetResult OUTPUT, @Reason = @ResetReason OUTPUT;

    INSERT INTO @T VALUES ('spr_sys_ResetDatabase ran to completion', 'Yes', 'Yes');

    -- Step 29: read before the checks below add users and committees
    SELECT @AuditAfterReset = CAST(COUNT(*) AS VARCHAR(12)) + ' row, user ' + ISNULL(CAST(MAX(Update_By) AS VARCHAR(12)), '-')
                            + ', ' + ISNULL(MAX(CAST(New_Value AS VARCHAR(200))), '-')
    FROM Audit_Trail_Master
    WHERE Audit_Table = 'Database' AND Field_Name = 'Reset';
    SELECT @SendMailAfterReset = CAST(COUNT(*) AS VARCHAR(12)) FROM Audit_Trail_SendMail;

    -- Step 30
    IF (@Step30 = 1)
        EXEC #ZZ_Step30_Smtp @Rows = @SmtpRowsAfterReset OUTPUT, @Snapshot = @SmtpAfterReset OUTPUT;

    INSERT INTO @T SELECT 'Default users re-created (one per role) [step 61]', '6', CAST(COUNT(*) AS VARCHAR(12)) FROM Users;

    -- Step 29: the seeds carry the hashes of the new default password (Common.DefaultPassword)
    INSERT INTO @T
    SELECT 'Seeded users: password hashes of the default password [steps 29, 61]', '6', CAST(COUNT(*) AS VARCHAR(12))
    FROM Users u
    JOIN (VALUES
        ('admin',      '100000.gURba0Xwa3iXhBwkFEi/hA==.yxFedi3Cfs3FLcDlU7oWXp94eY15AGoU4AN+c3tf8j0='),
        ('controller', '100000.QcDvazIat4fcHJw+tivVTg==.dLQDFP7A1cYcAcaYsIvwlXFsZv8lAYDJIVqwDUWNBJ8='),
        ('manager',    '100000.pJ5r7xUvCSnGHp+32dpp4w==.ity6i4nc8MrUUoy2nnHfxy17AZp61+bNYkvs1gYQLhI='),
        ('user',       '100000.UfrmZn5v9zOs6DlxPdFy9Q==.qHS0QM1qZuYJfnITWbrNUucDryAyVLNz1HdnnDcxLbc='),
        ('management', '100000.ZAgTswwZ/PKcC/YsbYP44A==.vdTBmLhiQa1gUbJIce9l+otVWMeFzh30ZgKBMZQC7dY='),
        ('executive',  '100000.ml5alHyS6e4UtnqkXtJf0Q==.GNtpN1QX4BKhsXBLWGyWFk8FhjMD4T7nk5rNy1n59Ts=')
    ) AS h (LoginName, PasswordHash)
      -- Exact comparison: base64 and the login name are case sensitive
      ON CAST(u.LoginName AS VARCHAR(50)) COLLATE Latin1_General_BIN2 = h.LoginName COLLATE Latin1_General_BIN2
     AND CAST(u.[Password] AS VARCHAR(200)) COLLATE Latin1_General_BIN2 = h.PasswordHash COLLATE Latin1_General_BIN2;

    INSERT INTO @T
    SELECT 'User 1 is admin', 'admin', ISNULL((SELECT LoginName FROM Users WHERE UserId = 1), 'no user 1');

    -- Step 18: the "admin" seed is the protected system account, the other seeds are not
    DECLARE @Step18 INT = CASE WHEN COL_LENGTH('dbo.Users', 'IsSystem') IS NOT NULL THEN 1 ELSE 0 END;
    DECLARE @SystemAfterReset VARCHAR(40) = 'step 18 not installed';
    IF (@Step18 = 1)
    BEGIN
        EXEC sp_executesql N'SELECT @s = CAST(COUNT(*) AS VARCHAR(4)) + '' '' + ISNULL(MAX(CASE WHEN IsSystem = 1 THEN LOWER(LoginName) + '' '' + CAST(UserId AS VARCHAR(12)) END), ''none'') FROM dbo.Users WHERE IsSystem = 1',
             N'@s VARCHAR(40) OUTPUT', @s = @SystemAfterReset OUTPUT;
        INSERT INTO @T SELECT 'After reset: exactly one system account, the admin seed (count, login, id) [step 18]', '1 admin 1', @SystemAfterReset;
    END

    -- Step 19: Reset Database keeps the organisation settings
    IF (@Step19 = 1)
    BEGIN
        EXEC sp_executesql @OrgSql, N'@s VARCHAR(MAX) OUTPUT', @s = @OrgAfter OUTPUT;
        INSERT INTO @T SELECT 'After reset: organisation settings unchanged [step 19]', '12 rows, same values',
               CAST((SELECT COUNT(*) FROM App_Setting WHERE SettingCode IN ('OrganisationName', 'OrganisationShortName', 'OrganisationTerm',
                     'CertificateSignOff', 'RegisteredOfficeLabel', 'RegisteredOfficeLine1', 'RegisteredOfficeLine2', 'RegisteredOfficeCity',
                     'RegisteredOfficePinCode', 'OrganisationPhone', 'OrganisationFax', 'OrganisationEmail')) AS VARCHAR(4)) + ' rows, '
             + CASE WHEN @OrgAfter = @OrgBefore THEN 'same values' ELSE 'values changed' END;
    END

    -- Step 21: the six member types with their scope, display order and reserved flag (2, 3 and 6 reserved)
    IF (COL_LENGTH('dbo.Member_Type', 'MemberScope') IS NOT NULL)
    BEGIN
        DECLARE @TypesAfterReset VARCHAR(400) = '';
        EXEC sp_executesql N'SELECT @s = STUFF((SELECT ''|'' + CAST(MemberTypeId AS VARCHAR(12)) + '' '' + MemberTypeName + '' '' + MemberScope + '' ''
                 + CAST(DisplayOrder AS VARCHAR(12)) + '' '' + CAST(CAST(IsReserved AS INT) AS VARCHAR(1)) + '' '' + CAST(StatusId AS VARCHAR(2))
                 FROM dbo.Member_Type ORDER BY MemberTypeId FOR XML PATH(''''), TYPE).value(''.'', ''VARCHAR(400)''), 1, 1, '''')',
             N'@s VARCHAR(400) OUTPUT', @s = @TypesAfterReset OUTPUT;
        -- Each row: id, name, scope, display order, reserved, status
        INSERT INTO @T SELECT 'After reset: member types with scope, order, reserved flag, status [step 21]', 'as seeded',
               CASE WHEN @TypesAfterReset = '1 Member C 1 0 1|2 Invitee M 2 1 1|3 In Attendance M 3 1 1|4 Chairman C 4 0 1|5 Managing Director C 5 0 1|6 Special Invitee M 6 1 1'
                    THEN 'as seeded' ELSE LEFT(ISNULL(@TypesAfterReset, 'none'), 250) END;
    END

    INSERT INTO @T
    SELECT 'Seeded users: ManagerId points at a real user or is empty', '0', CAST(COUNT(*) AS VARCHAR(12))
    FROM Users u WHERE u.ManagerId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Users m WHERE m.UserId = u.ManagerId);

    INSERT INTO @T
    SELECT 'Seeded users: one has a manager', '1', CAST(COUNT(*) AS VARCHAR(12)) FROM Users WHERE ManagerId IS NOT NULL;

    INSERT INTO @T SELECT 'Seeded committee re-created (Board of Directors only) [step 61]', '1', CAST(COUNT(*) AS VARCHAR(12)) FROM Committee;

    -- Every column that has a key to Users: no value without a matching user.
    SET @Orphans = 0;

    DECLARE KeyCursor CURSOR LOCAL FAST_FORWARD FOR SELECT TableName, ColumnName FROM @KeyCols;
    DECLARE @ColumnName SYSNAME;

    OPEN KeyCursor;
    FETCH NEXT FROM KeyCursor INTO @TableName, @ColumnName;

    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        SET @Sql = N'SELECT @n = COUNT(*) FROM dbo.' + QUOTENAME(@TableName) + N' c WHERE c.' + QUOTENAME(@ColumnName)
                 + N' IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.Users u WHERE u.UserId = c.' + QUOTENAME(@ColumnName) + N')';
        EXEC sp_executesql @Sql, N'@n INT OUTPUT', @n = @Rows OUTPUT;
        SET @Orphans = @Orphans + @Rows;
        FETCH NEXT FROM KeyCursor INTO @TableName, @ColumnName;
    END

    CLOSE KeyCursor;
    DEALLOCATE KeyCursor;

    INSERT INTO @T VALUES ('After reset: rows pointing at an unknown user (keyed columns)', '0', CAST(@Orphans AS VARCHAR(12)));

    INSERT INTO @T
    -- Replaced by step 47 (step FU1): Action_Item_Status_History.ActedBy is one more key to Users
    -- Step 53 (step UD1b): Alert_User_Map.HandledBy is one more (kept by its rollback)
    -- Step 56 (step GM1a): Governance_Change_Log.ChangedBy is one more (kept by its rollback); approved 2026-11-25
    SELECT 'Keys to Users still present and trusted' + CASE WHEN OBJECT_ID('dbo.User_Role', 'U') IS NOT NULL THEN ' [step 39: +6]' ELSE '' END
           + CASE WHEN OBJECT_ID('dbo.Action_Item_Status_History', 'U') IS NOT NULL THEN ' [step 47: +1]' ELSE '' END
           + CASE WHEN OBJECT_ID('dbo.FK_Alert_User_Map_HandledBy', 'F') IS NOT NULL THEN ' [step 53: +1]' ELSE '' END
           + CASE WHEN OBJECT_ID('dbo.FK_Governance_Change_Log_ChangedBy', 'F') IS NOT NULL THEN ' [step 56: +1]' ELSE '' END,
           CAST(CASE WHEN OBJECT_ID('dbo.User_Role', 'U') IS NOT NULL THEN 29 ELSE 23 END
                + CASE WHEN OBJECT_ID('dbo.Action_Item_Status_History', 'U') IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN OBJECT_ID('dbo.FK_Alert_User_Map_HandledBy', 'F') IS NOT NULL THEN 1 ELSE 0 END
                + CASE WHEN OBJECT_ID('dbo.FK_Governance_Change_Log_ChangedBy', 'F') IS NOT NULL THEN 1 ELSE 0 END AS VARCHAR(12)),
           CAST(SUM(CASE WHEN fk.is_not_trusted = 0 AND fk.is_disabled = 0 THEN 1 ELSE 0 END) AS VARCHAR(12))
    FROM sys.foreign_keys fk WHERE fk.referenced_object_id = OBJECT_ID('dbo.Users');

    -- New rows can be added on top of the seeded data.
    SET @DepartmentId = (SELECT TOP 1 DepartmentId FROM Department ORDER BY DepartmentId);
    SET @DesignationId = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
    SET @RoleId = (SELECT TOP 1 RoleId FROM Roles ORDER BY RoleId DESC);

    -- Step 63 (SignIn-Step63): a login name has at most 12 characters (Reason 36), so 'zzresettest' (11)
    EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ reset test user', @DepartmentId = @DepartmentId,
         @DesignationId = @DesignationId, @ManagerId = NULL, @RoleId = @RoleId, @EmailId = '',
         @LoginName = 'zzresettest', @Password = 'not-a-login', @CreatedOn = @Now, @CreatedBy = 1,
         @UpdatedOn = @Now, @UpdatedBy = 1;

    SET @NewUserId = (SELECT UserId FROM Users WHERE LoginName = 'zzresettest');

    INSERT INTO @T VALUES ('After reset: a new user can be added by user 1', 'Yes', CASE WHEN @NewUserId IS NULL THEN 'No' ELSE 'Yes' END);

    DELETE FROM @R;   -- step 66: the save returns Result, Reason, ReasonDetail (before step 66 no row)
    INSERT INTO @R EXEC spr_AddEditCommittee @Code = 'Save', @CommitteeId = 0, @CommitteeCode = 'ZT9', @CommitteeName = 'ZZ reset test committee',
         @Board = 0, @IncorporationDate = @Now, @MeetingStartNo = 1, @CommitteeColorCode = '#FFFFFF', @CessationDate = '',
         @StatusId = 1, @CreatedOn = @Now, @CreatedBy = 1, @UpdatedOn = @Now, @UpdatedBy = 1;

    -- Step 67 (ControllerMasters-Step67, step RA2): Committee Master is Controller only. User 1 (the system account,
    -- Admin role) is refused (Reason 38) and the seeded Controller (login controller, step 61) adds the committee.
    IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditCommittee')), '') LIKE '%ControllerMasters-Step67%')
    BEGIN
        DECLARE @SeedCtl INT = (SELECT u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                                WHERE CAST(u.LoginName AS VARCHAR(50)) = 'controller' AND r.RoleCode = 'controller' AND u.AccountStatus = 1);
        INSERT INTO @T
        SELECT 'After reset: user 1 (the system account) is refused a new committee [step 67: Reason 38, nothing saved]', 'Result 0, Reason 38; 0',
               ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R), 'no row') + '; '
             + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode = 'ZT9') AS VARCHAR(12));
        INSERT INTO @T SELECT 'After reset: the seeded Controller (login controller) exists and is active [steps 61, 67]', 'yes',
               CASE WHEN @SeedCtl IS NULL THEN 'no' ELSE 'yes' END;

        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditCommittee @Code = 'Save', @CommitteeId = 0, @CommitteeCode = 'ZT9', @CommitteeName = 'ZZ reset test committee',
             @Board = 0, @IncorporationDate = @Now, @MeetingStartNo = 1, @CommitteeColorCode = '#FFFFFF', @CessationDate = '',
             @StatusId = 1, @CreatedOn = @Now, @CreatedBy = @SeedCtl, @UpdatedOn = @Now, @UpdatedBy = @SeedCtl;

        INSERT INTO @T
        SELECT 'After reset: a new committee can be added by the seeded Controller [step 67]', '1', CAST(COUNT(*) AS VARCHAR(12))
        FROM Committee WHERE CommitteeCode = 'ZT9' AND CreatedBy = @SeedCtl;
    END
    ELSE
        INSERT INTO @T
        SELECT 'After reset: a new committee can be added by user 1', '1', CAST(COUNT(*) AS VARCHAR(12))
        FROM Committee WHERE CommitteeCode = 'ZT9' AND CreatedBy = 1;

    -- The committee alert was sent to the new user; that must not block the delete.
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_DeleteUserByUserId @UserId = @NewUserId, @ActingUserId = 1;
    INSERT INTO @T SELECT 'After reset: the new unused user can be deleted', '1', CAST(Result AS VARCHAR(12)) FROM @R;

    DELETE FROM @R;
    INSERT INTO @R EXEC spr_DeleteUserByUserId @UserId = 1, @ActingUserId = 1;
    -- Step 18: the admin seed is the protected system account, so the refusal is Reason 7
    INSERT INTO @T SELECT 'After reset: admin cannot delete itself (own account)' + CASE WHEN @Step18 = 1 THEN ' [step 18: system account, Reason 7]' ELSE '' END,
                          CASE WHEN @Step18 = 1 THEN 'Result 0, Reason 7' ELSE 'Result 0, Reason 1' END,
                          'Result ' + CAST(Result AS VARCHAR(2)) + ', Reason ' + CAST(Reason AS VARCHAR(2)) FROM @R;

    -- Step 29
    INSERT INTO @T SELECT 'Reset (database name typed in lower case) returns Result 1, Reason 0 [step 29]', 'Result 1, Reason 0',
           'Result ' + ISNULL(CAST(@ResetResult AS VARCHAR(4)), 'NULL') + ', Reason ' + ISNULL(CAST(@ResetReason AS VARCHAR(4)), 'NULL');
    INSERT INTO @T SELECT 'After reset: one audit row, by user 1, naming the acting user [step 29]',
           LEFT('1 row, user 1, Reset by ' + ISNULL(@AdminLogin, '?'), 50), LEFT(@AuditAfterReset, 250);
    INSERT INTO @T SELECT 'After reset: Audit_Trail_SendMail is empty [step 29]', '0', @SendMailAfterReset;

    -- Step 30
    IF (@Step30 = 1)
    BEGIN
        INSERT INTO @T SELECT 'After reset: SMTP_Master has exactly one row (two sample rows before) [step 30]', '1',
               ISNULL(CAST(@SmtpRowsAfterReset AS VARCHAR(12)), 'not read');
        INSERT INTO @T SELECT 'After reset: the mail settings are the safe default (server|port|user|password|from|bcc) [step 30]', @SmtpDefault,
               CASE WHEN @SmtpAfterReset COLLATE Latin1_General_BIN2 = @SmtpDefault COLLATE Latin1_General_BIN2 THEN @SmtpDefault
                    WHEN @SmtpAfterReset IS NULL THEN 'not read'
                    ELSE 'other values' END;
    END

END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error - checks after this point did not run', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 220));
END CATCH

IF (@@TRANCOUNT > 0)
BEGIN
    ROLLBACK TRANSACTION;
END

INSERT INTO #T (Test, Expected, Actual)
SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;

GO

EXEC #ZZ_Step29_PutCountersBack;
GO

-------------------------------------------------------------------------------
-- Part 2 (step 29): refusals and a forced failure, each rolled back
-------------------------------------------------------------------------------
DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(120), Expected VARCHAR(50), Actual VARCHAR(250));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));

DECLARE @Def NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '');
DECLARE @AdminId INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                        WHERE r.RoleCode = 'admin' AND u.AccountStatus = 1 ORDER BY u.UserId);
DECLARE @OtherId INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                        WHERE r.RoleCode <> 'admin' AND u.AccountStatus = 1 ORDER BY u.UserId);
DECLARE @MissingId INT = (SELECT ISNULL(MAX(UserId), 0) + 1000 FROM Users);
DECLARE @DbName NVARCHAR(128) = DB_NAME();
DECLARE @WrongName NVARCHAR(128) = N'ZZ_not_this_database';
DECLARE @EmptyName NVARCHAR(128) = N'';
DECLARE @Tables INT;
DECLARE @Counters INT;
DECLARE @TranAfter INT;
DECLARE @ErrNo INT;
DECLARE @ErrMsg NVARCHAR(400);
DECLARE @FailResult INT;
DECLARE @FailReason INT;

-- Step 30
DECLARE @Step30 INT = CASE WHEN @Def LIKE '%SmtpDefault-Step30%' THEN 1 ELSE 0 END;
DECLARE @SmtpDefault VARCHAR(100) = 'localhost|25|||noreply@example.invalid|';
DECLARE @SmtpBefore VARCHAR(MAX) = (SELECT TOP 1 SnapshotBefore FROM #Smtp);
DECLARE @SmtpRows INT;
DECLARE @SmtpRows2 INT;
DECLARE @SmtpSnap VARCHAR(MAX);
DECLARE @SmtpSnap2 VARCHAR(MAX);
DECLARE @SmtpActing INT;   -- step 66: the acting user of spr_UpdateSMTPMaster
DECLARE @HelperResult INT;
DECLARE @HelperReason INT;

-- FK#5-ManagerId-NULL, SystemAccount3-Step18, MemberTypes-Step21, ResetSafe-Step29, XACT_ABORT, no App_Setting
INSERT INTO @T SELECT 'Procedure text: texts of steps 3, 18, 21 and 29, XACT_ABORT, no App_Setting [step 29]',
       '1 1 1 1 1 0',
       CASE WHEN @Def LIKE '%FK#5-ManagerId-NULL%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN @Def LIKE '%SystemAccount3-Step18%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN @Def LIKE '%MemberTypes-Step21%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN @Def LIKE '%ResetSafe-Step29%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN @Def LIKE '%SET XACT_ABORT ON%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN @Def LIKE '%App_Setting%' THEN '1' ELSE '0' END;

-- Step 30: the marker in the reset, the helper and the save; the reset asks the helper for no result row
-- (the page reads the reset's own row)
IF (@Step30 = 1)
    INSERT INTO @T SELECT 'Procedure text: SmtpDefault-Step30 in reset, helper and save; no helper row in the reset [step 30]',
           '1 1 1 1',
           CASE WHEN @Def LIKE '%SmtpDefault-Step30%' THEN '1' ELSE '0' END + ' '
         + CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_SetSmtpDefault')), '') LIKE '%SmtpDefault-Step30%' THEN '1' ELSE '0' END + ' '
         + CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') LIKE '%SmtpDefault-Step30%' THEN '1' ELSE '0' END + ' '
         + CASE WHEN @Def LIKE '%@ReturnRow = 0%' THEN '1' ELSE '0' END;

-- Refusals: inside a transaction that is rolled back, in case one of them were to clear anything
BEGIN TRANSACTION;

BEGIN TRY
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_sys_ResetDatabase @ActingUserId = @AdminId, @ConfirmDatabaseName = @WrongName;
    INSERT INTO @T SELECT 'Refused: a wrong database name (Result, Reason, Detail) [step 29]', 'Result 0, Reason 3, DatabaseName',
           'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + ISNULL(CAST(ReasonDetail AS VARCHAR(100)), '') FROM @R;

    DELETE FROM @R;
    INSERT INTO @R EXEC spr_sys_ResetDatabase @ActingUserId = @AdminId, @ConfirmDatabaseName = @EmptyName;
    INSERT INTO @T SELECT 'Refused: an empty database name [step 29]', 'Result 0, Reason 3',
           'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R;

    IF (@OtherId IS NULL)
        INSERT INTO @T VALUES ('Refused: a user who is not an Admin [step 29]', 'Result 0, Reason 4', 'SKIPPED');
    ELSE
    BEGIN
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_sys_ResetDatabase @ActingUserId = @OtherId, @ConfirmDatabaseName = @DbName;
        INSERT INTO @T SELECT 'Refused: a user who is not an Admin [step 29]', 'Result 0, Reason 4',
               'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R;
    END

    DELETE FROM @R;
    INSERT INTO @R EXEC spr_sys_ResetDatabase @ActingUserId = @MissingId, @ConfirmDatabaseName = @DbName;
    INSERT INTO @T SELECT 'Refused: an unknown user [step 29]', 'Result 0, Reason 8',
           'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) FROM @R;

    EXEC #ZZ_Step29_Changed @Tables = @Tables OUTPUT, @Counters = @Counters OUTPUT;
    INSERT INTO @T SELECT 'Refusals changed nothing (tables, counters, open transactions) [step 29]', '0 0 1',
           CAST(@Tables AS VARCHAR(12)) + ' ' + CAST(@Counters AS VARCHAR(12)) + ' ' + CAST(@@TRANCOUNT AS VARCHAR(12));
END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error in the refusal checks', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 220));
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

-- Forced failure: a test trigger makes the last seed insert (Committee) fail. The trigger is created
-- inside this transaction, so the procedure's rollback removes it again.
SET @ErrNo = 0;
SET @ErrMsg = N'';

BEGIN TRANSACTION;

BEGIN TRY
    EXEC (N'CREATE TRIGGER dbo.trg_ZZ_Step29Test_Fail ON dbo.Committee AFTER INSERT AS
BEGIN
    SET NOCOUNT ON;
    THROW 50029, ''Step 29 test: forced failure'', 1;
END');

    EXEC spr_sys_ResetDatabase @ActingUserId = @AdminId, @ConfirmDatabaseName = @DbName,
         @Result = @FailResult OUTPUT, @Reason = @FailReason OUTPUT;
END TRY
BEGIN CATCH
    SET @ErrNo = ERROR_NUMBER();
    SET @ErrMsg = LEFT(ERROR_MESSAGE(), 400);
END CATCH

SET @TranAfter = @@TRANCOUNT;

-- If the procedure did not roll back, undo it here (the open-transaction check below then fails)
IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

-- Measured before the test puts any counter back: the procedure must have done it itself
EXEC #ZZ_Step29_Changed @Tables = @Tables OUTPUT, @Counters = @Counters OUTPUT;

INSERT INTO @T SELECT 'Forced failure: the error reaches the caller (50000 naming 50029; 266 accepted) [steps 29, 61]', 'error',
       CASE WHEN (@ErrNo = 50000 AND @ErrMsg LIKE N'%error 50029:%') OR @ErrNo = 266 THEN 'error' ELSE 'no error / ' + CAST(@ErrNo AS VARCHAR(12)) + ' ' + LEFT(@ErrMsg, 200) END;
INSERT INTO @T SELECT 'Forced failure: the procedure rolled back (open transactions afterwards) [step 29]', '0', CAST(@TranAfter AS VARCHAR(12));
INSERT INTO @T SELECT 'Forced failure: tables whose row count changed [step 29]', '0', CAST(@Tables AS VARCHAR(12));
INSERT INTO @T SELECT 'Forced failure: identity counters put back by the procedure (changed) [step 29]', '0', CAST(@Counters AS VARCHAR(12));
INSERT INTO @T SELECT 'Forced failure: the test trigger is gone [step 29]', '0',
       CASE WHEN OBJECT_ID('dbo.trg_ZZ_Step29Test_Fail', 'TR') IS NULL THEN '0' ELSE '1' END;

IF (@Step30 = 1)
BEGIN
    -- The reset writes the default before the seeds, so the failing Committee insert comes after it
    EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnap OUTPUT, @IncludeSsl = 1;
    INSERT INTO @T SELECT 'Forced failure: SMTP_Master rows and values as before the test [step 30]', 'same',
           CASE WHEN @SmtpSnap COLLATE Latin1_General_BIN2 = @SmtpBefore COLLATE Latin1_General_BIN2 THEN 'same' ELSE 'changed' END;

    -- The helper and the SMTP page save, inside a transaction that is rolled back
    SET @ErrNo = 0;
    SET @ErrMsg = N'';

    BEGIN TRANSACTION;

    BEGIN TRY
        -- The helper on an empty table: one default row
        DELETE FROM SMTP_Master;
        EXEC spr_sys_SetSmtpDefault @ConfirmDatabaseName = @DbName, @ReturnRow = 0,
             @Result = @HelperResult OUTPUT, @Reason = @HelperReason OUTPUT;
        EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnap OUTPUT;
        INSERT INTO @T SELECT 'spr_sys_SetSmtpDefault on an empty table (Result, rows, values) [step 30]', 'Result 1, 1 row, default',
               'Result ' + ISNULL(CAST(@HelperResult AS VARCHAR(4)), 'NULL') + ', ' + CAST(@SmtpRows AS VARCHAR(12)) + ' row, '
             + CASE WHEN @SmtpSnap COLLATE Latin1_General_BIN2 = @SmtpDefault COLLATE Latin1_General_BIN2 THEN 'default' ELSE 'other values' END;

        -- A wrong database name: refused with its own result row, nothing changed
        UPDATE SMTP_Master SET SMTPServer = 'smtp.sample.invalid';
        EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnap OUTPUT;
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_sys_SetSmtpDefault @ConfirmDatabaseName = @WrongName;
        EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows2 OUTPUT, @Snapshot = @SmtpSnap2 OUTPUT;
        INSERT INTO @T SELECT 'spr_sys_SetSmtpDefault with a wrong database name: refused, nothing changed [step 30]',
               'Result 0, Reason 3, DatabaseName, same',
               'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4)) + ', ' + ISNULL(CAST(ReasonDetail AS VARCHAR(100)), '') + ', '
             + CASE WHEN @SmtpRows2 = @SmtpRows AND @SmtpSnap2 COLLATE Latin1_General_BIN2 = @SmtpSnap COLLATE Latin1_General_BIN2 THEN 'same' ELSE 'changed' END
        FROM @R;

        -- The SMTP page save on an empty table inserts the row; a second save updates that row
        -- Step 66: the acting user (an active Admin) is passed once step 66 is installed; its result row goes to @R
        DELETE FROM SMTP_Master;
        DELETE FROM @R;
        IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') LIKE '%MastersActingUser-Step66%')
        BEGIN
            SET @SmtpActing = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                               WHERE r.RoleCode = 'admin' AND u.AccountStatus = 1 ORDER BY u.UserId);
            INSERT INTO @R EXEC spr_UpdateSMTPMaster @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '2525', @UserName = '', @Password = '',
                 @FromMailId = 'sample@example.invalid', @Bcc = '', @ActingUserId = @SmtpActing;
            EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnap OUTPUT;
            INSERT INTO @R EXEC spr_UpdateSMTPMaster @SMTPServer = 'localhost', @SMTPServerPort = '25', @UserName = '', @Password = '',
                 @FromMailId = 'noreply@example.invalid', @Bcc = '', @ActingUserId = @SmtpActing;
        END
        ELSE
        BEGIN
            EXEC spr_UpdateSMTPMaster @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '2525', @UserName = '', @Password = '',
                 @FromMailId = 'sample@example.invalid', @Bcc = '';
            EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnap OUTPUT;
            EXEC spr_UpdateSMTPMaster @SMTPServer = 'localhost', @SMTPServerPort = '25', @UserName = '', @Password = '',
                 @FromMailId = 'noreply@example.invalid', @Bcc = '';
        END
        EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows2 OUTPUT, @Snapshot = @SmtpSnap2 OUTPUT;
        INSERT INTO @T SELECT 'spr_UpdateSMTPMaster: an empty table gets one row, a second save updates it (rows, rows) [step 30]',
               '1 1, saved',
               CAST(@SmtpRows AS VARCHAR(12)) + ' ' + CAST(@SmtpRows2 AS VARCHAR(12)) + ', '
             + CASE WHEN @SmtpSnap COLLATE Latin1_General_BIN2 = 'smtp.sample.invalid|2525|||sample@example.invalid|'
                     AND @SmtpSnap2 COLLATE Latin1_General_BIN2 = @SmtpDefault COLLATE Latin1_General_BIN2 THEN 'saved' ELSE 'other values' END;
    END TRY
    BEGIN CATCH
        SET @ErrNo = ERROR_NUMBER();
        SET @ErrMsg = LEFT(ERROR_MESSAGE(), 400);
    END CATCH

    IF (@@TRANCOUNT > 0)
        ROLLBACK TRANSACTION;

    IF (@ErrNo <> 0)
        INSERT INTO @T VALUES ('Unexpected error in the step 30 checks - checks after this point did not run', 'No error',
                               'Error ' + CAST(@ErrNo AS VARCHAR(12)) + ': ' + LEFT(@ErrMsg, 220));
END

INSERT INTO #T (Test, Expected, Actual)
SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

-- A trigger left by a procedure that did not roll back (the check above has failed then)
IF OBJECT_ID('dbo.trg_ZZ_Step29Test_Fail', 'TR') IS NOT NULL DROP TRIGGER dbo.trg_ZZ_Step29Test_Fail;

EXEC #ZZ_Step29_PutCountersBack;
GO

-------------------------------------------------------------------------------
-- After: the test copy must look exactly as it did before
-------------------------------------------------------------------------------
DECLARE @Sql NVARCHAR(MAX);
DECLARE @TableName SYSNAME;
DECLARE @Rows INT;

DECLARE CountCursor CURSOR LOCAL FAST_FORWARD FOR SELECT TableName FROM #Counts;

OPEN CountCursor;
FETCH NEXT FROM CountCursor INTO @TableName;

WHILE (@@FETCH_STATUS = 0)
BEGIN
    SET @Sql = N'SELECT @n = COUNT(*) FROM dbo.' + QUOTENAME(@TableName);
    EXEC sp_executesql @Sql, N'@n INT OUTPUT', @n = @Rows OUTPUT;
    UPDATE #Counts SET RowsAfter = @Rows WHERE TableName = @TableName;
    FETCH NEXT FROM CountCursor INTO @TableName;
END

CLOSE CountCursor;
DEALLOCATE CountCursor;

INSERT INTO #T
SELECT 'Test copy restored: tables whose row count changed', '0', CAST(COUNT(*) AS VARCHAR(12))
FROM #Counts WHERE RowsBefore <> ISNULL(RowsAfter, -1);

INSERT INTO #T
SELECT 'Test copy restored: identity counters that changed', '0', CAST(COUNT(*) AS VARCHAR(12))
FROM #Ident i
WHERE i.SavedValue IS NOT NULL
AND CAST(IDENT_CURRENT('dbo.' + QUOTENAME(i.TableName)) AS BIGINT) <> i.SavedValue;

-- Step 30: the mail settings of the test copy are as before (compared, not shown)
DECLARE @SmtpRows INT;
DECLARE @SmtpSnapshot VARCHAR(MAX);

IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%SmtpDefault-Step30%')
BEGIN
    EXEC #ZZ_Step30_Smtp @Rows = @SmtpRows OUTPUT, @Snapshot = @SmtpSnapshot OUTPUT, @IncludeSsl = 1;
    INSERT INTO #T
    SELECT 'Test copy restored: SMTP_Master rows and values unchanged (with EnableSsl since step SX5) [step 30]', 'same',
           CASE WHEN @SmtpRows = s.RowsBefore
                 AND @SmtpSnapshot COLLATE Latin1_General_BIN2 = s.SnapshotBefore COLLATE Latin1_General_BIN2 THEN 'same' ELSE 'changed' END
    FROM #Smtp s;
END

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = 'SKIPPED' THEN 'SKIPPED'
            WHEN Actual = Expected THEN 'PASS'
            ELSE 'FAIL' END AS Status
FROM #T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> Expected THEN 1 ELSE 0 END) AS Failed
FROM #T;

DROP TABLE #T;
DROP TABLE #Ident;
DROP TABLE #Counts;
DROP TABLE #Smtp;
DROP PROCEDURE #ZZ_Step29_PutCountersBack;
DROP PROCEDURE #ZZ_Step29_Changed;
DROP PROCEDURE #ZZ_Step30_Smtp;
GO

SET NOEXEC OFF;
GO

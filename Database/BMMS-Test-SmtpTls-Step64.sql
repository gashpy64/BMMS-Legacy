/* ============================================================================
   BMMS - Tests for BMMS-Fix-SmtpTls-Step64.sql (step 64, step SP2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-SmtpTls-Step64.sql, on the TEST
   COPY (BMMS_Test). It stops if step 64 is not installed, and on a database
   named BMMS.

   Part 1, read only:
     * the markers SmtpTls-Step64 and SmtpDefault-Step30 in
       spr_UpdateSMTPMaster; its parameters (names, order, types); no THROW
     * the column SMTP_Master.EnableSsl: bit, NOT NULL, default (0) in the
       constraint DF_SMTP_Master_EnableSsl
     * spr_GetSMTPMaster returns the column (SELECT *)
     * every existing row has 0 or 1 (no NULL)
   Part 2, inside one transaction that is ROLLED BACK, through the real
   procedures (the mail settings are only compared, never shown):
     * a save with @EnableSsl 1 stores 1 and the six other values; a save
       with 0 stores 0
     * after a save with 1, a save without @EnableSsl (the build before SP2)
       keeps 1
     * on an empty table a save without @EnableSsl inserts one row with 0;
       a save with 1 on an empty table inserts one row with 1
     * spr_sys_SetSmtpDefault (the reset's default row) gives one row with 0
   After the rollback: SMTP_Master rows and values (with EnableSsl) as before.
   Since step 66 (BMMS-Fix-MastersActingUser-Step66.sql) the procedure has a
   last parameter @ActingUserId and returns Result, Reason, ReasonDetail: the
   saves go through #ZZ_Step64_Save, which passes an active Admin then and
   keeps the row out of the grid; the parameter list expected has
   @ActingUserId at the end then. Before step 66 the saves are as before.

   Result: one grid, one row per check (13 rows). Status should be PASS for
   every row.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%SmtpTls-Step64%'
         OR COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NULL)
BEGIN
    RAISERROR('Step 64 is not installed in "%s". Run BMMS-Fix-SmtpTls-Step64.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

-------------------------------------------------------------------------------
-- The mail settings as one string, to compare (never shown): per row
-- server|port|user|password|from|bcc|ssl, NULL as (null), rows sorted (SMTP_Master
-- has no key) and joined by #
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#ZZ_Step64_Smtp') IS NOT NULL DROP PROCEDURE #ZZ_Step64_Smtp;
IF OBJECT_ID('tempdb..#ZZ_Step64_Save') IS NOT NULL DROP PROCEDURE #ZZ_Step64_Save;
GO
-- One save through spr_UpdateSMTPMaster; @EnableSsl NULL is the same as leaving it out (its default). Since step 66
-- the acting user (an active Admin) is passed and the result row is kept out of the grid.
CREATE PROCEDURE #ZZ_Step64_Save
    @SMTPServer VARCHAR(50), @SMTPServerPort VARCHAR(50), @UserName VARCHAR(50), @Password VARCHAR(MAX),
    @FromMailId VARCHAR(50), @Bcc VARCHAR(50), @EnableSsl BIT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
    DECLARE @Acting INT;

    IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') LIKE '%MastersActingUser-Step66%')
    BEGIN
        SET @Acting = (SELECT TOP 1 u.UserId FROM dbo.Users u JOIN dbo.Roles r ON r.RoleId = u.RoleId
                       WHERE r.RoleCode = 'admin' AND u.AccountStatus = 1 ORDER BY u.UserId);
        INSERT INTO @R EXEC dbo.spr_UpdateSMTPMaster @SMTPServer = @SMTPServer, @SMTPServerPort = @SMTPServerPort, @UserName = @UserName,
             @Password = @Password, @FromMailId = @FromMailId, @Bcc = @Bcc, @EnableSsl = @EnableSsl, @ActingUserId = @Acting;
    END
    ELSE
        EXEC dbo.spr_UpdateSMTPMaster @SMTPServer = @SMTPServer, @SMTPServerPort = @SMTPServerPort, @UserName = @UserName,
             @Password = @Password, @FromMailId = @FromMailId, @Bcc = @Bcc, @EnableSsl = @EnableSsl;
END
GO
CREATE PROCEDURE #ZZ_Step64_Smtp
    @Rows INT OUTPUT,
    @Snapshot VARCHAR(MAX) OUTPUT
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
                   + ISNULL(RTRIM(CAST(Bcc AS VARCHAR(MAX))), '(null)') + '|'
                   + ISNULL(CAST(EnableSsl AS VARCHAR(1)), '(null)') AS Line
              FROM dbo.SMTP_Master) r
        ORDER BY r.Line
        FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 1, ''), '');
END
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(600), Actual VARCHAR(600));
DECLARE @Proc NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '');
DECLARE @RowsBefore INT, @SnapBefore VARCHAR(MAX), @RowsAfter INT, @SnapAfter VARCHAR(MAX);
DECLARE @Rows INT, @Snap VARCHAR(MAX);
DECLARE @DbName NVARCHAR(128) = DB_NAME();

-------------------------------------------------------------------------------
-- Part 1 - read only
-------------------------------------------------------------------------------
INSERT INTO @T SELECT 'Markers SmtpTls-Step64 and SmtpDefault-Step30 in spr_UpdateSMTPMaster', '1 1',
       CASE WHEN @Proc LIKE '%SmtpTls-Step64%' THEN '1' ELSE '0' END + ' '
     + CASE WHEN @Proc LIKE '%SmtpDefault-Step30%' THEN '1' ELSE '0' END;
INSERT INTO @T SELECT 'spr_UpdateSMTPMaster: parameters (names, order, types)',
       '@SMTPServer varchar(50),@SMTPServerPort varchar(50),@UserName varchar(50),@Password varchar(-1),@FromMailId varchar(50),@Bcc varchar(50),@EnableSsl bit(1)'
     + CASE WHEN @Proc LIKE '%MastersActingUser-Step66%' THEN ',@ActingUserId int(4)' ELSE '' END,   -- step 66
       ISNULL(STUFF((SELECT ',' + p.name + ' ' + TYPE_NAME(p.user_type_id) + '(' + CAST(p.max_length AS VARCHAR(6)) + ')'
                     FROM sys.parameters p WHERE p.object_id = OBJECT_ID('dbo.spr_UpdateSMTPMaster')
                     ORDER BY p.parameter_id FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 1, ''), '');
INSERT INTO @T SELECT 'No THROW in spr_UpdateSMTPMaster (compatibility level 100)', '0',
       CASE WHEN @Proc LIKE '%THROW%' THEN '1' ELSE '0' END;
INSERT INTO @T SELECT 'SMTP_Master.EnableSsl: type, NOT NULL, default constraint and value', 'bit 0 DF_SMTP_Master_EnableSsl ((0))',
       ISNULL((SELECT TYPE_NAME(c.user_type_id) + ' ' + CAST(c.is_nullable AS VARCHAR(1)) + ' ' + ISNULL(dc.name, '-') + ' ' + ISNULL(dc.definition, '-')
               FROM sys.columns c
               LEFT JOIN sys.default_constraints dc ON dc.object_id = c.default_object_id
               WHERE c.object_id = OBJECT_ID('dbo.SMTP_Master') AND c.name = 'EnableSsl'), '(no column)');
INSERT INTO @T SELECT 'spr_GetSMTPMaster returns the column EnableSsl', '1',
       CAST((SELECT COUNT(*) FROM sys.dm_exec_describe_first_result_set_for_object(OBJECT_ID('dbo.spr_GetSMTPMaster'), 0)
             WHERE name = 'EnableSsl') AS VARCHAR(4));
INSERT INTO @T SELECT 'Every SMTP_Master row has EnableSsl 0 or 1', '0',
       CAST((SELECT COUNT(*) FROM dbo.SMTP_Master WHERE EnableSsl IS NULL OR EnableSsl NOT IN (0, 1)) AS VARCHAR(12));

EXEC #ZZ_Step64_Smtp @Rows = @RowsBefore OUTPUT, @Snapshot = @SnapBefore OUTPUT;

-------------------------------------------------------------------------------
-- Part 2 - inside one transaction, rolled back
-------------------------------------------------------------------------------
BEGIN TRANSACTION;
BEGIN TRY
    DELETE FROM dbo.SMTP_Master;
    INSERT INTO dbo.SMTP_Master (SMTPServer, SMTPServerPort, UserName, [Password], FromMailId, Bcc)
    VALUES ('localhost', '25', '', '', 'noreply@example.invalid', '');

    EXEC #ZZ_Step64_Save @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '587', @UserName = 'zz64user',
         @Password = 'dpapi:not-a-secret', @FromMailId = 'zz64@example.invalid', @Bcc = 'zz64copy@example.invalid', @EnableSsl = 1;
    EXEC #ZZ_Step64_Smtp @Rows = @Rows OUTPUT, @Snapshot = @Snap OUTPUT;
    INSERT INTO @T SELECT 'A save with @EnableSsl 1 stores 1 and the six other values (rows, values)', '1 saved',
           CAST(@Rows AS VARCHAR(12)) + ' '
         + CASE WHEN @Snap COLLATE Latin1_General_BIN2 = 'smtp.sample.invalid|587|zz64user|dpapi:not-a-secret|zz64@example.invalid|zz64copy@example.invalid|1'
                THEN 'saved' ELSE 'DIFFERENT' END;

    EXEC #ZZ_Step64_Save @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '587', @UserName = 'zz64user',
         @Password = 'dpapi:not-a-secret', @FromMailId = 'zz64@example.invalid', @Bcc = 'zz64copy@example.invalid', @EnableSsl = 0;
    INSERT INTO @T SELECT 'A save with @EnableSsl 0 stores 0', '0',
           CAST((SELECT MAX(CAST(EnableSsl AS INT)) FROM dbo.SMTP_Master) AS VARCHAR(4));

    EXEC #ZZ_Step64_Save @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '587', @UserName = 'zz64user',
         @Password = 'dpapi:not-a-secret', @FromMailId = 'zz64@example.invalid', @Bcc = 'zz64copy@example.invalid', @EnableSsl = 1;
    EXEC #ZZ_Step64_Save @SMTPServer = 'smtp2.sample.invalid', @SMTPServerPort = '25', @UserName = '',
         @Password = '', @FromMailId = 'zz64b@example.invalid', @Bcc = '';
    EXEC #ZZ_Step64_Smtp @Rows = @Rows OUTPUT, @Snapshot = @Snap OUTPUT;
    INSERT INTO @T SELECT 'After a save with 1, a save without @EnableSsl (the build before SP2) keeps 1 and saves the rest', '1 saved',
           CAST(@Rows AS VARCHAR(12)) + ' '
         + CASE WHEN @Snap COLLATE Latin1_General_BIN2 = 'smtp2.sample.invalid|25|||zz64b@example.invalid||1'
                THEN 'saved' ELSE 'DIFFERENT' END;

    DELETE FROM dbo.SMTP_Master;
    EXEC #ZZ_Step64_Save @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '2525', @UserName = '',
         @Password = '', @FromMailId = 'zz64@example.invalid', @Bcc = '';
    EXEC #ZZ_Step64_Smtp @Rows = @Rows OUTPUT, @Snapshot = @Snap OUTPUT;
    INSERT INTO @T SELECT 'Empty table, a save without @EnableSsl: one row with 0', '1 saved',
           CAST(@Rows AS VARCHAR(12)) + ' '
         + CASE WHEN @Snap COLLATE Latin1_General_BIN2 = 'smtp.sample.invalid|2525|||zz64@example.invalid||0'
                THEN 'saved' ELSE 'DIFFERENT' END;

    DELETE FROM dbo.SMTP_Master;
    EXEC #ZZ_Step64_Save @SMTPServer = 'smtp.sample.invalid', @SMTPServerPort = '587', @UserName = '',
         @Password = '', @FromMailId = 'zz64@example.invalid', @Bcc = '', @EnableSsl = 1;
    EXEC #ZZ_Step64_Smtp @Rows = @Rows OUTPUT, @Snapshot = @Snap OUTPUT;
    INSERT INTO @T SELECT 'Empty table, a save with @EnableSsl 1: one row with 1', '1 saved',
           CAST(@Rows AS VARCHAR(12)) + ' '
         + CASE WHEN @Snap COLLATE Latin1_General_BIN2 = 'smtp.sample.invalid|587|||zz64@example.invalid||1'
                THEN 'saved' ELSE 'DIFFERENT' END;

    EXEC spr_sys_SetSmtpDefault @ConfirmDatabaseName = @DbName, @ReturnRow = 0;
    EXEC #ZZ_Step64_Smtp @Rows = @Rows OUTPUT, @Snapshot = @Snap OUTPUT;
    INSERT INTO @T SELECT 'spr_sys_SetSmtpDefault (the reset default row): one row with 0', '1 default',
           CAST(@Rows AS VARCHAR(12)) + ' '
         + CASE WHEN @Snap COLLATE Latin1_General_BIN2 = 'localhost|25|||noreply@example.invalid||0'
                THEN 'default' ELSE 'DIFFERENT' END;
END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error - tests after this point did not run', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ' line ' + CAST(ERROR_LINE() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 300));
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

EXEC #ZZ_Step64_Smtp @Rows = @RowsAfter OUTPUT, @Snapshot = @SnapAfter OUTPUT;
INSERT INTO @T SELECT 'After the rollback: SMTP_Master rows and values (with EnableSsl) as before', 'same',
       CASE WHEN @RowsAfter = @RowsBefore AND @SnapAfter COLLATE Latin1_General_BIN2 = @SnapBefore COLLATE Latin1_General_BIN2
            THEN 'same' ELSE 'DIFFERENT' END;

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

IF OBJECT_ID('tempdb..#ZZ_Step64_Smtp') IS NOT NULL DROP PROCEDURE #ZZ_Step64_Smtp;
IF OBJECT_ID('tempdb..#ZZ_Step64_Save') IS NOT NULL DROP PROCEDURE #ZZ_Step64_Save;
GO

SET NOEXEC OFF;
GO

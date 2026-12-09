/* ============================================================================
   BMMS - Mail over a secure connection (STARTTLS): the SMTP setting EnableSsl
   (step 64, step SP2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner requirement SP2 item 7 (D5, plan approved 2026-12-09). The
   mail settings (SMTP Configuration, table SMTP_Master) had no way to ask
   for a secure connection: System.Net.Mail always sent in plain text. The
   SP2 build adds a check box "Use secure connection (STARTTLS)" and sets
   SmtpClient.EnableSsl from this column.

   Objects (marker SmtpTls-Step64)
     SMTP_Master.EnableSsl   NEW column, BIT NOT NULL, default 0 (constraint
                             DF_SMTP_Master_EnableSsl); added only when it is
                             missing. Existing rows get 0: mail goes on as
                             before (no secure connection) until an Admin
                             ticks the box.
     spr_UpdateSMTPMaster    REPLACED (step 30 text, marker SmtpDefault-Step30
                             kept). New last parameter @EnableSsl BIT = NULL:
                             NULL keeps the stored value (a save from a build
                             before SP2 never changes it); a new row gets
                             ISNULL(@EnableSsl, 0).
   Not changed: spr_GetSMTPMaster (SELECT *, so it returns the new column),
   spr_sys_SetSmtpDefault (its INSERT names the six old columns, so the
   default row of a reset gets EnableSsl 0), spr_sys_ResetDatabase.

   Re-run rule: step 30 contains the older spr_UpdateSMTPMaster. If step 30
   is run again (also after a re-run of step 3, 18, 21 or 29, which asks for
   step 30 again), run this script again afterwards:
   BMMS-Check-InstalledSteps.sql then reads step 64 Partly.

   Order: installed after step 63, and BEFORE the SP2 build (the SP2 page
   passes @EnableSsl, which the step 30 procedure refuses). The build before
   SP2 keeps working on step 64. Needs step 30 (spr_UpdateSMTPMaster with
   SmtpDefault-Step30) and step 63 (spr_sys_ResetDatabase with
   SignIn-Step63); it stops otherwise. Safe to run again.

   BMMS-Rollback-SmtpTls-Step64.sql puts back the step 30 text of
   spr_UpdateSMTPMaster letter for letter and drops the column (a saved
   setting is lost).

   It has no USE line: select the database in SSMS first (the test copy, then
   BMMS). It stops if the current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII.
   If you install from the command line, use sqlcmd -I (quoted identifiers ON);
   installing from SSMS already does this.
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') NOT LIKE '%SignIn-Step63%')
BEGIN
    RAISERROR('Step 63 (BMMS-Fix-SignIn-Step63.sql) is not installed in "%s". The steps are installed in order: run step 63 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (OBJECT_ID('dbo.SMTP_Master', 'U') IS NULL
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%SmtpDefault-Step30%')
BEGIN
    RAISERROR('The table SMTP_Master or the procedure spr_UpdateSMTPMaster of step 30 (marker SmtpDefault-Step30) is missing in "%s". Run step 30 first (BMMS-Check-InstalledSteps.sql shows which steps are installed), then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- The column: added only when it is missing (a re-run keeps the values)
-------------------------------------------------------------------------------
IF (COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NULL)
BEGIN
    ALTER TABLE dbo.SMTP_Master ADD EnableSsl BIT NOT NULL
        CONSTRAINT DF_SMTP_Master_EnableSsl DEFAULT (0);
    PRINT 'Column SMTP_Master.EnableSsl added; existing rows have 0 (no secure connection, as before).';
END
ELSE
    PRINT 'Column SMTP_Master.EnableSsl already there; its values are kept.';
GO

-------------------------------------------------------------------------------
-- spr_UpdateSMTPMaster (replaced; the step 30 text plus @EnableSsl)
-------------------------------------------------------------------------------
-- SMTP Configuration page, Update: saves the mail settings. Inserts the row when the table is empty
-- (SmtpDefault-Step30; before, an empty table saved nothing and the page still said "Successfully
-- updated."). With several rows every row is updated, as before. Parameter sizes unchanged: a From or
-- Bcc longer than 50 characters is cut (known item). An empty password is saved as empty (the page
-- protects a non-empty one).
-- SmtpTls-Step64 (step SP2): @EnableSsl, the check box "Use secure connection (STARTTLS)". NULL keeps the
-- stored value (a save from a build before SP2); a new row gets ISNULL(@EnableSsl, 0).
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateSMTPMaster]
(
@SMTPServer VARCHAR(50),
@SMTPServerPort VARCHAR(50),
@UserName VARCHAR(50),
@Password VARCHAR(MAX),
@FromMailId VARCHAR(50),
@Bcc VARCHAR(50),
@EnableSsl BIT = NULL
)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

	-- TABLOCKX until COMMIT: two saves at the same time on an empty table cannot both insert
	UPDATE SMTP_Master WITH (TABLOCKX) SET
	SMTPServer = @SMTPServer,
	SMTPServerPort = @SMTPServerPort,
	UserName = @UserName,
	Password = @Password,
	FromMailId = @FromMailId,
	Bcc = @Bcc,
	EnableSsl = ISNULL(@EnableSsl, EnableSsl);

	IF (@@ROWCOUNT = 0)
		INSERT INTO SMTP_Master (SMTPServer, SMTPServerPort, UserName, [Password], FromMailId, Bcc, EnableSsl)
		VALUES (@SMTPServer, @SMTPServerPort, @UserName, @Password, @FromMailId, @Bcc, ISNULL(@EnableSsl, 0));

COMMIT TRANSACTION;

END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Def NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '');
DECLARE @SslRows INT = (SELECT COUNT(*) FROM dbo.SMTP_Master WHERE EnableSsl = 1);
DECLARE @AllRows INT = (SELECT COUNT(*) FROM dbo.SMTP_Master);
IF (@Def LIKE '%SmtpTls-Step64%' AND @Def LIKE '%SmtpDefault-Step30%' AND COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NOT NULL)
    PRINT 'Step 64 installed. SMTP_Master rows with a secure connection: '
        + CAST(@SslRows AS VARCHAR(12)) + ' of ' + CAST(@AllRows AS VARCHAR(12)) + '.';
ELSE
    RAISERROR('Step 64 is not complete: check the messages above.', 16, 1);
GO

SET NOEXEC OFF;
GO

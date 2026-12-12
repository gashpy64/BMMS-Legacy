/* ============================================================================
   BMMS - Rollback of step 64 (mail over a secure connection, step SP2)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Undoes BMMS-Fix-SmtpTls-Step64.sql:
     spr_UpdateSMTPMaster    PUT BACK: the step 30 text, letter for letter
                             (the batch below is copied unchanged from
                             BMMS-Fix-SmtpDefault-Step30.sql)
     SMTP_Master.EnableSsl   DROPPED with its default constraint. A saved
                             "Use secure connection" setting is lost; mail
                             goes back to no secure connection.
   BMMS-Check-InstalledSteps.sql then reads step 64 Missing and step 30
   Installed.

   The build: roll the SP2 build back first (or with it). The SP2 page passes
   @EnableSsl, which the step 30 procedure refuses: its Update shows the error
   page. Mail_Mgr of SP2 reads the column only when it exists, so sending
   mail goes on (without a secure connection).

   It refuses when neither the marker SmtpTls-Step64 nor the column is there
   (step 64 not installed, or already rolled back); a second run is refused.
   A half-done rollback (the procedure put back, the column still there) is
   finished by running this script again. No later step depends on step 64.

   It has no USE line: select the database in SSMS first (the test copy, then
   BMMS). It stops if the current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII.
   From the command line use sqlcmd -I (quoted identifiers ON).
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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%SmtpTls-Step64%'
         AND COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NULL)
BEGIN
    RAISERROR('Step 64 is not installed in "%s" (no marker SmtpTls-Step64 in spr_UpdateSMTPMaster and no column SMTP_Master.EnableSsl): nothing to roll back. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
-------------------------------------------------------------------------------
-- spr_UpdateSMTPMaster: the step 30 text (copied unchanged from step 30). The
-- batch after this GO is exactly the step 30 batch, comment lines included, so
-- the stored procedure text is the same letter for letter (the blank line
-- after GO belongs to it, as in step 30).
-------------------------------------------------------------------------------
GO

-- SMTP Configuration page, Update: saves the mail settings. Inserts the row when the table is empty
-- (SmtpDefault-Step30; before, an empty table saved nothing and the page still said "Successfully
-- updated."). With several rows every row is updated, as before. Parameter sizes unchanged: a From or
-- Bcc longer than 50 characters is cut (known item). An empty password is saved as empty (the page
-- protects a non-empty one).
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateSMTPMaster]
(
@SMTPServer VARCHAR(50),
@SMTPServerPort VARCHAR(50),
@UserName VARCHAR(50),
@Password VARCHAR(MAX),
@FromMailId VARCHAR(50),
@Bcc VARCHAR(50)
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
	Bcc = @Bcc;

	IF (@@ROWCOUNT = 0)
		INSERT INTO SMTP_Master (SMTPServer, SMTPServerPort, UserName, [Password], FromMailId, Bcc)
		VALUES (@SMTPServer, @SMTPServerPort, @UserName, @Password, @FromMailId, @Bcc);

COMMIT TRANSACTION;

END
GO

PRINT 'spr_UpdateSMTPMaster put back to the step 30 text.';
GO

-------------------------------------------------------------------------------
-- The column and its default constraint (the constraint found by its column)
-------------------------------------------------------------------------------
DECLARE @Constraint SYSNAME = (SELECT dc.name FROM sys.default_constraints dc
                               INNER JOIN sys.columns c ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
                               WHERE dc.parent_object_id = OBJECT_ID('dbo.SMTP_Master') AND c.name = 'EnableSsl');
DECLARE @Sql NVARCHAR(400);

IF (@Constraint IS NOT NULL)
BEGIN
    SET @Sql = N'ALTER TABLE dbo.SMTP_Master DROP CONSTRAINT ' + QUOTENAME(@Constraint);
    EXEC sp_executesql @Sql;
    PRINT 'Default constraint ' + @Constraint + ' dropped.';
END

IF (COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NOT NULL)
BEGIN
    ALTER TABLE dbo.SMTP_Master DROP COLUMN EnableSsl;
    PRINT 'Column SMTP_Master.EnableSsl dropped.';
END
GO

IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%SmtpTls-Step64%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') LIKE '%SmtpDefault-Step30%'
    AND COL_LENGTH('dbo.SMTP_Master', 'EnableSsl') IS NULL)
    PRINT 'Step 64 rolled back. BMMS-Check-InstalledSteps.sql now reads step 64 Missing.';
ELSE
    RAISERROR('The rollback of step 64 is not complete: check the messages above, then run this script again.', 16, 1);
GO

SET NOEXEC OFF;
GO

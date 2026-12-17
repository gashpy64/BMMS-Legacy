/* ============================================================================
   BMMS - Log retention: the setting LogRetentionDays (step 60, step LR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: the error log files (Log\yyyy_MM_dd_ErrorLog.txt) and the page access
   log were never deleted by BMMS and grew without limit. Owner decisions
   2026-12-03 (requirement LR1): both logs get a retention period, one
   setting for both, decided by the client's Admin on System Settings,
   30 to 730 days, recommended and default 90. The application deletes the
   old files itself (BMMSBAL/LogRetention.cs); this script only adds the
   setting and the procedure that saves it.

   Objects (marker LogRetention-Step60)
     App_Setting row LogRetentionDays   NEW, value '90', added only when it is
                                        missing (a re-run keeps the Admin's
                                        value)
     spr_SetLogRetentionDays            NEW, System Settings card "Log files"
   Replaces nothing. The value is read with spr_GetAppSetting (step 16).

   spr_SetLogRetentionDays @Days INT, @ActingUserId INT returns one row
   Result, Reason, ReasonDetail, as spr_SetDepartmentManagerRule: Reason 8
   acting user missing or inactive, 4 not an Admin, 3 days not from 30 to 730
   (ReasonDetail the value). A change writes one Audit_Trail_Master row
   (Audit_Table 'App_Setting', Key_Value 'LogRetentionDays'); saving the same
   value writes none. No governance change log row: this is not a governance
   rule. One transaction.

   Reset Database does not touch App_Setting, so the row and its value
   survive a reset.

   Order: installed after step 59. Needs step 59 (spr_sys_ResetDatabase
   carries ManagerNewItem-Step59) and step 16 (App_Setting and
   spr_GetAppSetting); it stops otherwise. Safe to run again. The build and
   this script can go in either order: the System Settings card is shown only
   when the row exists, and the build uses 90 when the row is missing.

   BMMS-Rollback-LogRetention-Step60.sql drops the procedure and keeps the
   row (owner decision C).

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') NOT LIKE '%ManagerNewItem-Step59%')
BEGIN
    RAISERROR('Step 59 (BMMS-Fix-ManagerNewItem-Step59.sql) is not installed in "%s". The steps are installed in order: run step 59 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (OBJECT_ID('dbo.App_Setting', 'U') IS NULL
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetAppSetting')), '') NOT LIKE '%MeetingLocks-Step16%')
BEGIN
    RAISERROR('The table App_Setting or the procedure spr_GetAppSetting of step 16 (marker MeetingLocks-Step16) is missing in "%s". Run step 16 first (BMMS-Check-InstalledSteps.sql shows which steps are installed), then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- The setting row: added only when it is missing (a re-run keeps the value)
-------------------------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM App_Setting WHERE SettingCode = 'LogRetentionDays')
BEGIN
    INSERT INTO App_Setting (SettingCode, SettingValue, Description)
    VALUES ('LogRetentionDays', '90', 'Days the error log and page access log files are kept (30 to 730; step 60)');
    PRINT 'Setting LogRetentionDays added with the value 90.';
END
ELSE
    PRINT 'Setting LogRetentionDays already there; its value is kept.';
GO

-------------------------------------------------------------------------------
-- spr_SetLogRetentionDays (new)
-------------------------------------------------------------------------------
-- Settings - log retention in days, 30 to 730; only an active Admin (LogRetention-Step60, step LR1)
-- One row Result, Reason, ReasonDetail as spr_SetDepartmentManagerRule: 8 acting user missing or inactive,
-- 4 not an Admin, 3 days not from 30 to 730 (ReasonDetail the value). A change writes one Audit_Trail_Master
-- row (Audit_Table 'App_Setting'); saving the same value writes none. No governance change log row.
CREATE OR ALTER PROCEDURE [dbo].[spr_SetLogRetentionDays]
@Days INT,
@ActingUserId INT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @OwnTransaction INT;
DECLARE @ActingRole VARCHAR(50);
DECLARE @OldValue VARCHAR(250);
DECLARE @NewValue VARCHAR(250);
DECLARE @ErrMsg NVARCHAR(2048);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = N'';

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION LogRetentionSave;

		SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
		                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);

		IF (@ActingRole IS NULL)
			SET @Reason = 8;
		ELSE IF (@ActingRole <> 'admin')
			SET @Reason = 4;
		ELSE IF (@Days IS NULL OR @Days < 30 OR @Days > 730)
		BEGIN
			SET @Reason = 3;
			SET @Detail = ISNULL(CAST(@Days AS NVARCHAR(12)), N'NULL');
		END
		ELSE
		BEGIN
			SET @NewValue = CAST(@Days AS VARCHAR(12));
			SET @OldValue = (SELECT SettingValue FROM App_Setting WITH (UPDLOCK, HOLDLOCK) WHERE SettingCode = 'LogRetentionDays');

			IF (@OldValue IS NULL)
				INSERT INTO App_Setting (SettingCode, SettingValue, Description)
				VALUES ('LogRetentionDays', @NewValue, 'Days the error log and page access log files are kept (30 to 730; step 60)');
			ELSE
				UPDATE App_Setting SET SettingValue = @NewValue WHERE SettingCode = 'LogRetentionDays';

			IF (ISNULL(@OldValue, '') <> @NewValue)
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'App_Setting', 'SettingCode', 'LogRetentionDays', 'SettingValue', ISNULL(@OldValue, ''), @NewValue, @ActingUserId, GETDATE());

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		SET @ErrMsg = ERROR_MESSAGE();

		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION LogRetentionSave;

		RAISERROR('%s', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, @Detail AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Value VARCHAR(250) = (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays');
IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetLogRetentionDays')), '') LIKE '%LogRetention-Step60%' AND @Value IS NOT NULL)
    PRINT 'Step 60 installed. LogRetentionDays = ' + @Value + '.';
ELSE
    RAISERROR('Step 60 is not complete: check the messages above.', 16, 1);
GO

SET NOEXEC OFF;
GO

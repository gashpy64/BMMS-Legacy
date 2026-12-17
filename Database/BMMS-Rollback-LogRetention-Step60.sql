/* ============================================================================
   BMMS - Rollback of step 60 (log retention, step LR1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Undoes BMMS-Fix-LogRetention-Step60.sql:
     spr_SetLogRetentionDays            DROPPED
     App_Setting row LogRetentionDays   KEPT with its value (owner decision C:
                                        a later install of step 60 keeps it);
                                        the script prints the value
   Changes no data. BMMS-Check-InstalledSteps.sql then reads step 60 Partly,
   1 of 2 (the row).

   The build: roll the LR1 build back with it. A build of LR1 left in place
   still shows the System Settings card "Log files" while the row exists; its
   Save then shows the error page (the procedure is gone), and its clean-up
   of old log files goes on with the value it read at start.

   It refuses when step 60 is not installed (the procedure with the marker
   LogRetention-Step60 is missing); a second run is refused. No later step
   depends on step 60.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_SetLogRetentionDays')), '') NOT LIKE '%LogRetention-Step60%')
BEGIN
    RAISERROR('Step 60 is not installed in "%s" (no procedure spr_SetLogRetentionDays with the marker LogRetention-Step60): nothing to roll back. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

DROP PROCEDURE [dbo].[spr_SetLogRetentionDays];
PRINT 'spr_SetLogRetentionDays dropped.';
GO

DECLARE @Value VARCHAR(250) = (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays');
PRINT 'Kept: App_Setting row LogRetentionDays = ' + ISNULL(@Value, '(no row)') + '.';
PRINT 'Step 60 rolled back. BMMS-Check-InstalledSteps.sql now reads step 60 Partly, 1 of 2.';
GO

SET NOEXEC OFF;
GO

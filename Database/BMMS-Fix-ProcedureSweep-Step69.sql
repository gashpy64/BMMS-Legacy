/* ============================================================================
   BMMS - Acting-user checks in the procedures that still take no user
   (step 69, step PS1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner decision 2026-12-11 (plan PS1 approved with the review
   changes). Steps 65 and 66 checked the acting user and the role in the
   meeting, agenda, minutes, master and SMTP procedures. An inventory of
   every procedure of BMMS_Test (BMMS_Quality identical) found ten more that
   a page calls and that check no acting user at all: six write a row, four
   read for a user or a department. From this step nine of the ten check the
   acting user the step 65 way: dbo.fn_ActingUserRefusal with
   one role line per procedure (the roles of the page in PageAccess.xml);
   Reason 8 (acting user missing, 0 or inactive) or Reason 38 (another role).
   The protected system account has the Admin role, so it is allowed only
   where the Admin is. A writing procedure takes the acting user after its
   locks, inside its transaction, writes nothing on a refusal and returns one
   row Result, Reason, ReasonDetail. A reading procedure returns no rows on a
   refusal (its columns stay the same). The tenth, the subject number, is
   covered by the approval (owner decision D7 revised): no acting-user check.

   Objects (marker ProcedureSweep-Step69), all REPLACED:
     Covered by the approval (D7), parameters as before, no row returned:
       spr_GenerateSubjectNoByMeetingId  Dashboard, Approve, after the saved
                                  approval (spr_UpdateAgendaByAgendaId checks
                                  the same session user). The meeting row is
                                  locked first; only a Controller-approved
                                  item without a Subject No is numbered.
     Written by a page, new @ActingUserId (no default):
       spr_UpdateAlertByMeetingId Update Minutes, after a saved Submit. Role
                                  controller. Meeting row locked; Reason 4
                                  when the meeting does not exist.
       spr_AddEditAuditTrailSqlBackup  Backup Database, the audit row. Role
                                  admin. @User_Id is gone: the row's User_Id
                                  is the acting user.
       spr_UpdateAlertByUserId    Dashboard, an alert opened (read). All six
                                  roles (the Dashboard is open to every
                                  role). @UserId is gone: only the acting
                                  user's own rows of the alert are marked;
                                  none = Reason 4 (not found), nothing
                                  written.
       spr_RemoveAlertForUser     Dashboard, Delete alert ("Remove from my
                                  list"). All six roles. The row is locked;
                                  another user's row or no row = Reason 4.
                                  @ActingUserId has no default any more; the
                                  OUTPUT parameters @Result and @Reason are
                                  replaced by the result row.
       spr_SaveSendMail           the mail log row after every mail the
                                  site sends (9 pages). All six roles (the
                                  union of the 9 pages; the Dashboard is
                                  open to every role). @Mail_Send_By is
                                  gone: the row's Mail_Send_By is the acting
                                  user.
     Read by a page (no rows on a refusal):
       spr_GetAuditTrailMasterByUserId  Audit Trail report. Role admin. New
                                  @ActingUserId (no default); @UserId stays
                                  the user whose changes are listed.
       spr_GetAlertMailId         the Bcc of the approve / reject mails
                                  (Dashboard, Agenda Finalisation). All six
                                  roles. @UserId (no default, the session
                                  user the pages already pass) is the acting
                                  user, as spr_GetAgendaByMeetingIdDeptId in
                                  step 65.
       spr_GetAgendaCreationMailId  the route and Bcc of a User's new item
                                  (Agenda Entry). Roles controller, manager,
                                  user. @UserId (no default, the session
                                  user) is the acting user.
       spr_GetAgendaUpdateMailId  the Bcc of the agenda update mail (Agenda
                                  Entry). Roles controller, manager, user.
                                  Its @ActingUserId (no default) is checked.
   The earlier markers in the header comments are kept (Tests 43, 53 count
   them). No table, view, function or right changes.

   Base texts (SHA-1 below): the baseline database for
   spr_GenerateSubjectNoByMeetingId, spr_UpdateAlertByMeetingId,
   spr_AddEditAuditTrailSqlBackup, spr_UpdateAlertByUserId, spr_SaveSendMail
   and spr_GetAuditTrailMasterByUserId (no earlier script creates them);
   step 43 for spr_RemoveAlertForUser; step 53 for spr_GetAlertMailId,
   spr_GetAgendaCreationMailId and spr_GetAgendaUpdateMailId.

   Re-run rule: re-running BMMS-Fix-DashboardAlerts-Step43.sql or
   BMMS-Fix-DepartmentApprovers-Step53.sql (or the older scripts of the three
   mail procedures: Stage 2b, Stage 3, steps 20 and 37) after this step puts
   back their texts without the checks, and the step 69 site then fails on
   Dashboard Delete (the OUTPUT parameters). Run this script again after
   any of them. This script is safe to run again.

   Order: installed after step 68, BEFORE the PS1 build is put in place (the
   build passes the new parameters), on every database (BMMS_Test,
   BMMS_Quality, the Base Laptop restore, Azure). It stops, changing
   nothing, when step 68 is not installed, or when one of the 10 procedures
   is neither at its base text (SHA-1 below) nor at the step 69 text: then
   it was changed by hand and the rollback could not bring it back.

   BMMS-Rollback-ProcedureSweep-Step69.sql puts back the 10 base texts
   (identical, SHA-1 checked).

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

DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Step68 INT;
DECLARE @Changed NVARCHAR(2000);

SELECT @Step68 = COUNT(*)
FROM (VALUES ('spr_GetDepartment'), ('spr_GetDesignation'), ('spr_GetSubjectType'), ('spr_GetDecisionType'), ('spr_GetMember'),
             ('spr_GetCommittee'), ('spr_GetMeetingMemberByMeetingId'), ('spr_GetCommitteeMemberForUnTag'),
             ('spr_GetMeetingListForMaster')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersInUse-Step68%';

-- The 10 replaced procedures: the base text (SHA-1 of the whole text) or the step 69 text
SELECT @Changed = ISNULL(@Changed + ', ', '') + b.Name
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId', '0xC14A89F7D63888D1DB7D843A3F0D97D3127BF45D'),
             ('spr_UpdateAlertByMeetingId', '0xBB287A85DDDD9D65EB496356F9355D0D742085E0'),
             ('spr_AddEditAuditTrailSqlBackup', '0xA34A22DAF78F12EA279DC2F7991B642766CF9A2E'),
             ('spr_UpdateAlertByUserId', '0x16A22A781F9CA21A01A695C7AF10A2B44EDCB696'),
             ('spr_RemoveAlertForUser', '0x8948CC7762540C124B4B8EF4BE2393ED0FBD72A6'),
             ('spr_SaveSendMail', '0x7E8B45FB45AA16C8D8683070499CC1399A0594CD'),
             ('spr_GetAuditTrailMasterByUserId', '0x2D0AE10D5F16DBB3F0ADA84D8DA022A2C79B01E6'),
             ('spr_GetAlertMailId', '0xC1DDE1216E60249FE5F899AD0822E6CD0008EF26'),
             ('spr_GetAgendaCreationMailId', '0xBE7B94CA667B55A4B56F0C7010D332EA08A40C52'),
             ('spr_GetAgendaUpdateMailId', '0x0F4CAFBA61164A7F18CF3FCE5F4BCF55F20DD00B')) b(Name, Hash)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%ProcedureSweep-Step69%'
  AND ISNULL(CONVERT(VARCHAR(42), HASHBYTES('SHA1', CAST(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)) AS VARBINARY(MAX))), 1), 'missing') <> b.Hash;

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
ELSE IF (@Step68 <> 9 OR OBJECT_ID('dbo.fn_ActingUserRefusal') IS NULL)
BEGIN
    RAISERROR('Step 68 (BMMS-Fix-MastersInUse-Step68.sql) is not installed in "%s" (%d of 9 procedures). The steps are installed in order: run step 68 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase, @Step68);
    SET NOEXEC ON;
END
ELSE IF (@Changed IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at their base text nor at the step 69 text in "%s": %s. They were changed outside the numbered steps; compare them with BMMS-Rollback-ProcedureSweep-Step69.sql before going on. Nothing was changed.', 16, 1, @CurrentDatabase, @Changed);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- spr_GenerateSubjectNoByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Dashboard, Approve: the next subject number of the meeting for an item the Controller approved, and the meeting's
-- SubjectStatus 'Close' (baseline text before step 69; no earlier script creates it).
-- ProcedureSweep-Step69 (step PS1; owner decision D7 revised, 2026-12-11): covered by the approval, no acting-user
-- check here. The Dashboard calls it only after spr_UpdateAgendaByAgendaId saved the approval, which checks the same
-- session user in the same click; a refusal here would leave an approved item without a Subject No that no screen
-- can set. The parameters are as before step 69 and no row is returned. Step 69 adds: the meeting row is locked
-- (UPDLOCK, HOLDLOCK) before MAX + 1, in one transaction, so two approvals at the same moment cannot take the same
-- number; and only a Controller-approved item without a Subject No (NULL or 0) is numbered, so a second call does not
-- number it again (a Manager's approval numbers nothing, as before).
CREATE OR ALTER PROCEDURE [dbo].[spr_GenerateSubjectNoByMeetingId]
@MeetingId INT,
@AgendaId INT
AS
DECLARE @SubNo INT;
DECLARE @LockId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION SubjectNoGenerate;

		-- ProcedureSweep-Step69: the meeting row first, so the numbers of one meeting are given one at a time
		SELECT @LockId = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @MeetingId;

		IF (@LockId IS NOT NULL)
		BEGIN
			SET @SubNo = (SELECT MAX(SubjectNo) FROM Agenda WHERE MeetingId = @MeetingId
								AND ControllerApprovedStatus = 'Approved');

			SET @SubNo = ISNULL(@SubNo, 0);
			SET @SubNo = @SubNo + 1;

			UPDATE Agenda SET
			SubjectNo = @SubNo
			WHERE MeetingId = @MeetingId
			AND ControllerApprovedStatus = 'Approved'
			AND AgendaId = @AgendaId
			AND ISNULL(SubjectNo, 0) = 0;   -- ProcedureSweep-Step69: an item that has its number keeps it

			UPDATE Meeting SET
			SubjectStatus = 'Close'
			WHERE MeetingId = @MeetingId;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION SubjectNoGenerate;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
	END CATCH
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateAlertByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Update Minutes, after a saved Submit: the agenda alerts of every item of the meeting leave the users' lists
-- (StatusId 0 on their Alert_User_Map rows) (baseline text before step 69; no earlier script creates it).
-- ProcedureSweep-Step69 (step PS1): @ActingUserId (new, no default; the session user of Update Minutes): refused
-- unless an active Controller (Reason 8 or 38); nothing is written. The meeting row is locked first; a meeting that
-- does not exist is Reason 4. One row Result, Reason, ReasonDetail.
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateAlertByMeetingId]
@MeetingId INT,
@ActingUserId INT   -- ProcedureSweep-Step69
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller';   -- the roles of the Update Minutes page, one line (ProcedureSweep-Step69)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @LockId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MeetingAlertsUpdate;

		SELECT @LockId = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @MeetingId;

		-- ProcedureSweep-Step69: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0 AND @LockId IS NULL)
			SET @Reason = 4;   -- the meeting does not exist

		IF (@Reason = 0)
		BEGIN
			UPDATE Alert_User_Map SET
			StatusId = 0
			WHERE AlertId IN
			(SELECT AlertId FROM Alert_Master WHERE SourceType = 'Agenda' AND
			SourceTypeId IN (SELECT AgendaId FROM Agenda WHERE MeetingId = @MeetingId));

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MeetingAlertsUpdate;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_AddEditAuditTrailSqlBackup (replaced)
-------------------------------------------------------------------------------
GO

-- Backup Database: the audit row of one backup file (baseline text before step 69; no earlier script creates it).
-- ProcedureSweep-Step69 (step PS1): @ActingUserId (new, no default; the session user of Backup Database) replaces
-- @User_Id: the row's User_Id is the acting user. Refused unless an active Admin, the protected system account
-- included (Reason 8 or 38); then no row is written. One row Result, Reason, ReasonDetail.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditAuditTrailSqlBackup]
@Backup_File_Name VARCHAR(250),
@User_IP_Address VARCHAR(50),
@Server_Url VARCHAR(250),
@ActingUserId INT   -- ProcedureSweep-Step69
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Backup Database page, one line (ProcedureSweep-Step69)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION BackupAuditAdd;

		-- ProcedureSweep-Step69: the acting user first (Reason 8 or 38); there is no row to lock before an insert
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			INSERT INTO [Audit_Trail_SqlBackup]
			       ([Backup_File_Name], [User_Id], [Backup_Date_Time]
			       ,[User_IP_Address], [Server_Url])
			VALUES
			       (@Backup_File_Name, @ActingUserId, GETDATE(),
			        @User_IP_Address, @Server_Url);

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION BackupAuditAdd;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_UpdateAlertByUserId (replaced)
-------------------------------------------------------------------------------
GO

-- Dashboard: an alert opened is read (ReadStatus 1 on the acting user's own row of the alert) (baseline text before
-- step 69; no earlier script creates it).
-- ProcedureSweep-Step69 (step PS1): @ActingUserId (new, no default; the session user of the Dashboard) replaces
-- @UserId, so only the acting user's own rows of @AlertId can be marked. Refused unless an active user of one of the
-- Dashboard's roles, every role (Reason 8 or 38). The rows are locked first; when the acting user has no row of the
-- alert: Reason 4 (not found). Nothing is written on a refusal. One row Result, Reason, ReasonDetail.
CREATE OR ALTER PROCEDURE [dbo].[spr_UpdateAlertByUserId]
@AlertId INT,
@ActingUserId INT   -- ProcedureSweep-Step69
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller,manager,user,mgmt,executive';   -- the roles of the Dashboard (every role), one line (ProcedureSweep-Step69)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @LockId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AlertRead;

		SELECT @LockId = MAX(AlertUserId) FROM Alert_User_Map WITH (UPDLOCK, HOLDLOCK)
		WHERE AlertId = @AlertId AND UserId = @ActingUserId;

		-- ProcedureSweep-Step69: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0 AND @LockId IS NULL)
			SET @Reason = 4;   -- no row of this alert for the acting user (another user's row is never found)

		IF (@Reason = 0)
		BEGIN
			UPDATE Alert_User_Map SET
			ReadStatus = 1
			WHERE
			AlertId = @AlertId AND
			UserId = @ActingUserId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AlertRead;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_RemoveAlertForUser (replaced)
-------------------------------------------------------------------------------
GO

-- "Remove from my list" (DashboardAlerts-Step43, step UN6c1): StatusId 0 on one Alert_User_Map row, only when it is
-- the acting user's own row. Nothing is deleted (step 36 shows the alert again, unread, on an edit).
-- ProcedureSweep-Step69 (step PS1): @ActingUserId has no default any more (the session user of the Dashboard);
-- refused unless an active user of one of the Dashboard's roles, every role (Reason 8 or 38; was 8 only). The row is
-- locked first; another user's row, an id that does not exist or no id: Reason 4 (not found). Nothing is written
-- on a refusal. One row Result, Reason, ReasonDetail replaces the OUTPUT parameters @Result and @Reason.
CREATE OR ALTER PROCEDURE [dbo].[spr_RemoveAlertForUser]
@ActingUserId INT,   -- ProcedureSweep-Step69: no default
@AlertUserId INT = NULL
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller,manager,user,mgmt,executive';   -- the roles of the Dashboard (every role), one line (ProcedureSweep-Step69)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @LockId INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AlertRemove;

		SELECT @LockId = AlertUserId FROM Alert_User_Map WITH (UPDLOCK, HOLDLOCK)
		WHERE AlertUserId = @AlertUserId AND UserId = @ActingUserId;

		-- ProcedureSweep-Step69: the acting user first, after the lock (Reason 8 or 38)
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0 AND @LockId IS NULL)
			SET @Reason = 4;   -- another user's row, or no such row

		IF (@Reason = 0)
		BEGIN
			UPDATE Alert_User_Map SET StatusId = 0
			WHERE AlertUserId = @AlertUserId AND UserId = @ActingUserId;

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION AlertRemove;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_SaveSendMail (replaced)
-------------------------------------------------------------------------------
GO

-- The mail log: one Audit_Trail_SendMail row after a mail the site sent (baseline text before step 69; no earlier
-- script creates it).
-- ProcedureSweep-Step69 (step PS1): @ActingUserId (new, no default; the session user of the page that sent the mail)
-- replaces @Mail_Send_By: the row's Mail_Send_By is the acting user. Refused unless an active user of one of the
-- roles of the nine pages that send mail, together every role since the Dashboard is open to every role (Reason 8
-- or 38); then no row is written (the mail itself has already gone). One row Result, Reason, ReasonDetail.
CREATE OR ALTER PROCEDURE [dbo].[spr_SaveSendMail]
@Mail_To VARCHAR(250),
@Mail_Subject VARCHAR(MAX),
@Mail_Body_Text VARCHAR(MAX),
@Mail_Attachment_Path VARCHAR(MAX),
@ActingUserId INT   -- ProcedureSweep-Step69
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller,manager,user,mgmt,executive';   -- the roles of the nine pages that send mail, one line (ProcedureSweep-Step69)
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(4000);
DECLARE @ErrSev INT;
DECLARE @ErrState INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION MailLogAdd;

		-- ProcedureSweep-Step69: the acting user first (Reason 8 or 38); there is no row to lock before an insert
		SET @Reason = (SELECT Reason FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles));

		IF (@Reason = 0)
		BEGIN
			INSERT INTO Audit_Trail_SendMail
			(Mail_To, Mail_Subject, Mail_Body_Text, Mail_Attachment_Path, Mail_Send_On, Mail_Send_By)
			VALUES
			(@Mail_To, @Mail_Subject, @Mail_Body_Text, @Mail_Attachment_Path, GETDATE(), @ActingUserId);

			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		IF (@OwnTransaction = 1)
		BEGIN
			IF (@@TRANCOUNT > 0)
				ROLLBACK TRANSACTION;
		END
		ELSE IF (XACT_STATE() = 1)
			ROLLBACK TRANSACTION MailLogAdd;

		SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSev = ERROR_SEVERITY(), @ErrState = ERROR_STATE();
		IF (@ErrSev > 18) SET @ErrSev = 18;
		IF (@ErrState < 1) SET @ErrState = 1;
		RAISERROR('%s', @ErrSev, @ErrState, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(N'' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-------------------------------------------------------------------------------
-- spr_GetAuditTrailMasterByUserId (replaced)
-------------------------------------------------------------------------------
GO

-- Audit Trail report: the changes of one user (@UserId) or of every user (@UserId 0) from @From_Date to the end of
-- @To_Date, newest first (baseline text before step 69; no earlier script creates it).
-- ProcedureSweep-Step69 (step PS1): @ActingUserId (new, no default; the session user of the Audit Trail page): no
-- rows unless an active Admin, the protected system account included (fn_ActingUserRefusal); the columns stay the
-- same. @UserId stays the user whose changes are listed.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetAuditTrailMasterByUserId]
@UserId INT,
@From_Date DATETIME,
@To_Date DATETIME,
@ActingUserId INT   -- ProcedureSweep-Step69
AS
DECLARE @AllowedRoles VARCHAR(100) = 'admin';   -- the roles of the Audit Trail page, one line (ProcedureSweep-Step69)
BEGIN
	SET NOCOUNT ON;

	IF (@UserId != 0)
	BEGIN
		SELECT
		Audit_Trail_Master.Audit_Trail_Maser_Id,
		Audit_Trail_Master.Audit_Type,
		Audit_Trail_Master.Audit_Table,
		Audit_Trail_Master.Key_Field,
		Audit_Trail_Master.Key_Value,
		Audit_Trail_Master.Field_Name,
		Audit_Trail_Master.Old_Value,
		Audit_Trail_Master.New_Value,
		Audit_Trail_Master.Update_By,
		Audit_Trail_Master.Update_On,
		(SELECT Users.LoginName FROM Users WHERE Users.UserId = Audit_Trail_Master.Update_By) AS Update_By_Name
		FROM Audit_Trail_Master
		WHERE Update_By = @UserId
		AND (Audit_Trail_Master.Update_On BETWEEN @From_Date AND @To_Date+1)
		AND EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles) ar WHERE ar.Reason = 0)   -- ProcedureSweep-Step69
		ORDER BY Update_On DESC;
	END
	IF (@UserId = 0)
	BEGIN
		SELECT
		Audit_Trail_Master.Audit_Trail_Maser_Id,
		Audit_Trail_Master.Audit_Type,
		Audit_Trail_Master.Audit_Table,
		Audit_Trail_Master.Key_Field,
		Audit_Trail_Master.Key_Value,
		Audit_Trail_Master.Field_Name,
		Audit_Trail_Master.Old_Value,
		Audit_Trail_Master.New_Value,
		Audit_Trail_Master.Update_By,
		Audit_Trail_Master.Update_On,
		(SELECT Users.LoginName FROM Users WHERE Users.UserId = Audit_Trail_Master.Update_By) AS Update_By_Name
		FROM Audit_Trail_Master
		WHERE Update_On >= @From_Date AND Update_On <= @To_Date+1
		AND EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles) ar WHERE ar.Reason = 0)   -- ProcedureSweep-Step69
		ORDER BY Update_On DESC;
	END
END
GO

-------------------------------------------------------------------------------
-- spr_GetAlertMailId (replaced)
-------------------------------------------------------------------------------
GO

-- Agenda alert mail addresses (Bcc of the approve / reject mails): active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- DashboardAlerts-Step43 (step UN6c1): the Admin role is left out in every branch (AMR, AMA, ACA / ACR); the
-- Controller is the superior for functional items
-- DepartmentApprovers-Step53 (step UD1b): AMA and AMR also go to every other active Manager of the item's department
-- (fn_DepartmentManagers; @UserId, the Manager who decided, is left out); ACA and ACR leave out the rows marked as
-- handled ('H', 'N' or 'M'), so a Manager whose row another Manager handled is not mailed the Controller's decision.
-- ProcedureSweep-Step69 (step PS1): @UserId is the acting user (the session user the Dashboard and Agenda
-- Finalisation pass): no rows unless an active user of one of the roles of those two pages, every role since the
-- Dashboard is open to every role (fn_ActingUserRefusal). The recipient rules are unchanged.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetAlertMailId]
@Code varchar(50),
@UserId INT,
@AgendaId INT
AS
	DECLARE @AllowedRoles VARCHAR(100) = 'admin,controller,manager,user,mgmt,executive';   -- the roles of the Dashboard and Agenda Finalisation, one line (ProcedureSweep-Step69)
	DECLARE @AlertId INT
	DECLARE @User_Id INT
BEGIN
-- ProcedureSweep-Step69: no rows for a refused acting user (the one EmailId column, as every branch returns)
IF NOT EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@UserId, @AllowedRoles) ar WHERE ar.Reason = 0)
BEGIN
	SELECT EmailId FROM Users WHERE 1 = 0;
	RETURN;
END
IF @Code = 'AMR'
BEGIN
    SELECT EmailId FROM Users WHERE (UserId IN (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
		OR (UserId <> ISNULL(@UserId, 0)
		    AND UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm
		                   WHERE ag.AgendaId = @AgendaId)))   -- DepartmentApprovers-Step53
		AND AccountStatus = 1 AND IsSystem = 0
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin');   -- DashboardAlerts-Step43
END
IF @Code = 'AMA'
BEGIN
	SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
	SELECT EmailId FROM Users WHERE (RoleId = 2 OR UserId = @User_Id
		OR (UserId <> ISNULL(@UserId, 0)
		    AND UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm
		                   WHERE ag.AgendaId = @AgendaId)))   -- DepartmentApprovers-Step53
		AND AccountStatus = 1 AND IsSystem = 0
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin');   -- DashboardAlerts-Step43
END
IF @Code = 'ACA' OR @Code = 'ACR'
BEGIN
	SET @AlertId = (SELECT AlertId FROM Alert_Master WHERE SourceType = 'Agenda' AND SourceTypeId = @AgendaId);
	SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
	SELECT EmailId FROM Users WHERE UserId IN
		(SELECT UserId FROM Alert_User_Map WHERE AlertId = @AlertId AND HandledReason IS NULL) AND AccountStatus = 1 AND IsSystem = 0   -- DepartmentApprovers-Step53
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin');   -- DashboardAlerts-Step43
END
END
GO

-------------------------------------------------------------------------------
-- spr_GetAgendaCreationMailId (replaced)
-------------------------------------------------------------------------------
GO

-- "Agenda created" mail of a user (AgendaRouting-Step20): the route and the Bcc addresses -
-- the manager for route M, the active Controllers for route C, none for route I. Always at least
-- one row (EmailId NULL when there is no address). Active users other than the system account only.
-- DepartmentApprovers-Step53 (step UD1b): the route of fn_AgendaRoute for the item's department @DepartmentId
-- (optional; NULL reads as a department without Managers): route M - every active Manager of the department
-- (fn_DepartmentManagers) other than the creator; route C - the active Controllers; routes I and R - none. The
-- columns DepartmentManagers, RouteNote and DepartmentName are added after the others. The Admin role is never
-- returned.
-- ProcedureSweep-Step69 (step PS1): @UserId is the acting user (the session user Agenda Entry passes): no rows at all
-- (not even the route row) unless an active user of one of the roles of Agenda Entry (fn_ActingUserRefusal); the
-- columns stay the same.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetAgendaCreationMailId]
@UserId INT,
@DepartmentId INT = NULL
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller,manager,user';   -- the roles of the Agenda Entry page, one line (ProcedureSweep-Step69)
BEGIN
	SET NOCOUNT ON;

	SELECT r.Route, r.ManagerName, r.ActiveControllers, u.EmailId,
	       r.DepartmentManagers, r.RouteNote, r.DepartmentName
	FROM dbo.fn_AgendaRoute(@UserId, @DepartmentId) r
	LEFT JOIN Users u ON u.AccountStatus = 1 AND u.IsSystem = 0 AND ISNULL(u.EmailId, '') <> ''
		AND ((r.Route = 'M' AND u.UserId <> ISNULL(@UserId, 0)
		      AND u.UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm))
		  OR (r.Route = 'C' AND u.UserId <> ISNULL(@UserId, 0)
		      AND u.RoleId IN (SELECT RoleId FROM Roles WHERE RoleCode = 'controller')))
	WHERE EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@UserId, @AllowedRoles) ar WHERE ar.Reason = 0)   -- ProcedureSweep-Step69
	ORDER BY u.UserId;
END
GO

-------------------------------------------------------------------------------
-- spr_GetAgendaUpdateMailId (replaced)
-------------------------------------------------------------------------------
GO

-- UpdateMail-Step37: who gets the mail when an agenda item is updated: the users the refreshed alert is shown to
-- (Alert_User_Map rows of the item's alert except the acting user, with the role filter of spr_GetAlertByUserId),
-- active, not the system account, with an address. Reads only.
-- DepartmentApprovers-Step53 (step UD1b): rows marked as handled ('H', 'N' or 'M') are left out.
-- DashboardAlerts-Step43 (step UN6c1): no functional mail for the Admin role (in the WHERE clause).
-- ProcedureSweep-Step69 (step PS1): no rows unless @ActingUserId (the session user of Agenda Entry) is an active user
-- of one of the roles of Agenda Entry (fn_ActingUserRefusal). The recipient rules are unchanged.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetAgendaUpdateMailId]
@AgendaId INT,
@ActingUserId INT
AS
DECLARE @AllowedRoles VARCHAR(100) = 'controller,manager,user';   -- the roles of the Agenda Entry page, one line (ProcedureSweep-Step69)
BEGIN
	SET NOCOUNT ON;
	SELECT u.EmailId
	FROM Alert_Master am
	JOIN Alert_User_Map m ON m.AlertId = am.AlertId
	JOIN Users u ON u.UserId = m.UserId
	LEFT JOIN Roles r ON r.RoleId = u.RoleId
	WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId
	  AND m.UserId <> @ActingUserId
	  AND m.HandledReason IS NULL   -- DepartmentApprovers-Step53
	  AND u.AccountStatus = 1 AND u.IsSystem = 0
	  AND LTRIM(RTRIM(ISNULL(u.EmailId, ''))) <> ''
	  AND ISNULL(r.RoleCode, '') <> 'admin'   -- DashboardAlerts-Step43 (step UN6c1): no functional mail for the Admin role
	  AND NOT (ISNULL(r.RoleCode, '') = 'controller' AND am.AlertTypeCode IN ('ACA', 'ACR'))
	  AND NOT (ISNULL(r.RoleCode, '') = 'manager' AND am.AlertTypeCode IN ('AMA', 'AMR'))
	  AND EXISTS (SELECT 1 FROM dbo.fn_ActingUserRefusal(@ActingUserId, @AllowedRoles) ar WHERE ar.Reason = 0)   -- ProcedureSweep-Step69
	GROUP BY u.UserId, u.EmailId
	ORDER BY u.UserId;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Count INT;
SELECT @Count = COUNT(*)
FROM (VALUES ('spr_GenerateSubjectNoByMeetingId'), ('spr_UpdateAlertByMeetingId'), ('spr_AddEditAuditTrailSqlBackup'),
             ('spr_UpdateAlertByUserId'), ('spr_RemoveAlertForUser'), ('spr_SaveSendMail'), ('spr_GetAuditTrailMasterByUserId'),
             ('spr_GetAlertMailId'), ('spr_GetAgendaCreationMailId'), ('spr_GetAgendaUpdateMailId')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ProcedureSweep-Step69%';

IF (@Count = 10)
    PRINT 'Step 69 installed (10 procedures).';
ELSE
    RAISERROR('Step 69 is not complete (%d of 10 procedures): check the messages above.', 16, 1, @Count);
GO

SET NOEXEC OFF;
GO

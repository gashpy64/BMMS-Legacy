/* ============================================================================
   BMMS - Rollback of step 69 (step PS1, acting-user checks in the procedures
   that still took no user)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Puts back the text each of the 10 procedures had before
   BMMS-Fix-ProcedureSweep-Step69.sql replaced it:
     baseline text (no earlier script creates them)
                spr_GenerateSubjectNoByMeetingId, spr_UpdateAlertByMeetingId,
                spr_AddEditAuditTrailSqlBackup, spr_UpdateAlertByUserId,
                spr_SaveSendMail, spr_GetAuditTrailMasterByUserId
     step 43 text (BMMS-Fix-DashboardAlerts-Step43.sql)
                spr_RemoveAlertForUser
     step 53 text (BMMS-Fix-DepartmentApprovers-Step53.sql)
                spr_GetAlertMailId, spr_GetAgendaCreationMailId,
                spr_GetAgendaUpdateMailId

   The texts are in this file, read from BMMS_Test at step 68 on 2026-12-11
   (BMMS_Quality has the same texts, SHA-1 for SHA-1). Each is put back with
   ALTER PROCEDURE, which keeps the permissions and stores the text exactly
   as before (SQL Server stores an ALTER as CREATE). The file is LF and has
   no trailing spaces: the script turns each ~s~ and ~t~ back into the space
   or tab that ended a line, each LF back into CR LF for a text that was
   stored with CR LF (column Crlf), then checks the SHA-1 of every text put
   back. A text that was not changed by step 69 is left as it is.

   Put back the step 68 site as well: the PS1 pages pass the new parameters
   and read the result rows of step 69.

   It stops, changing nothing, when one of the 10 is neither at its step 69
   text nor at its base text. All changes are made in one transaction.

   It has no USE line: select the database in SSMS first. It stops if the
   current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII, LF.
   If you run it from the command line, use sqlcmd -I (quoted identifiers ON).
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
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

IF OBJECT_ID('tempdb..#Base') IS NOT NULL DROP TABLE #Base;
CREATE TABLE #Base (Name SYSNAME, Hash VARCHAR(42), Crlf INT, Def NVARCHAR(MAX));
GO

-------------------------------------------------------------------------------
-- The base texts (LF, a line-ending space written as ~s~, a line-ending tab as ~t~)
-------------------------------------------------------------------------------
-- spr_GenerateSubjectNoByMeetingId (baseline text), SHA-1 0xC14A89F7D63888D1DB7D843A3F0D97D3127BF45D
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GenerateSubjectNoByMeetingId', '0xC14A89F7D63888D1DB7D843A3F0D97D3127BF45D', 1, N'






CREATE PROCEDURE [dbo].[spr_GenerateSubjectNoByMeetingId]
@MeetingId INT,
@AgendaId INT
AS
DECLARE @SubNo INT
BEGIN
	SET @SubNo = (SELECT MAX(SubjectNo) FROM Agenda WHERE MeetingId = @MeetingId
						AND ControllerApprovedStatus = ''Approved'');

	SET @SubNo = ISNULL(@SubNo,0);
	SET @SubNo = @SubNo + 1;

	UPDATE Agenda SET
	SubjectNo = @SubNo
	WHERE MeetingId = @MeetingId
	AND ControllerApprovedStatus = ''Approved''
	AND AgendaId = @AgendaId;

	UPDATE Meeting SET
	SubjectStatus = ''Close''
	WHERE MeetingId = @MeetingId;
END



















');
GO

-- spr_UpdateAlertByMeetingId (baseline text), SHA-1 0xBB287A85DDDD9D65EB496356F9355D0D742085E0
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_UpdateAlertByMeetingId', '0xBB287A85DDDD9D65EB496356F9355D0D742085E0', 1, N'

CREATE PROCEDURE [dbo].[spr_UpdateAlertByMeetingId]
@MeetingId INT
AS
BEGIN

	UPDATE Alert_User_Map SET
	StatusId = 0
	WHERE AlertId IN
	(SELECT AlertId FROM Alert_Master WHERE SourceType = ''Agenda'' AND
	SourceTypeId IN (SELECT AgendaId FROM Agenda WHERE MeetingId = @MeetingId));~t~

END









');
GO

-- spr_AddEditAuditTrailSqlBackup (baseline text), SHA-1 0xA34A22DAF78F12EA279DC2F7991B642766CF9A2E
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_AddEditAuditTrailSqlBackup', '0xA34A22DAF78F12EA279DC2F7991B642766CF9A2E', 1, N'



CREATE PROCEDURE [dbo].[spr_AddEditAuditTrailSqlBackup]
(
@Backup_File_Name varchar(250),
@User_Id int,
@User_IP_Address varchar(50),
@Server_Url varchar(250)
)
AS
BEGIN
	INSERT INTO [Audit_Trail_SqlBackup]
           ([Backup_File_Name],[User_Id],[Backup_Date_Time]
           ,[User_IP_Address],[Server_Url])
    VALUES
           (@Backup_File_Name, @User_Id, GETDATE(),~s~
			@User_IP_Address, @Server_Url)
END

















');
GO

-- spr_UpdateAlertByUserId (baseline text), SHA-1 0x16A22A781F9CA21A01A695C7AF10A2B44EDCB696
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_UpdateAlertByUserId', '0x16A22A781F9CA21A01A695C7AF10A2B44EDCB696', 1, N'

CREATE PROCEDURE [dbo].[spr_UpdateAlertByUserId]
@UserId INT,
@AlertId INT
AS
BEGIN
	UPDATE Alert_User_Map SET
	ReadStatus = 1
	WHERE~s~
	AlertId = @AlertId AND
	UserId = @UserId;
END







');
GO

-- spr_RemoveAlertForUser (step 43 text), SHA-1 0x8948CC7762540C124B4B8EF4BE2393ED0FBD72A6
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_RemoveAlertForUser', '0x8948CC7762540C124B4B8EF4BE2393ED0FBD72A6', 0, N'
-- "Remove from my list" (DashboardAlerts-Step43, step UN6c1): StatusId 0 on one Alert_User_Map row, only when it is
-- the acting user''s own row. Reason 8: acting user missing or inactive; Reason 4: the row is another user''s or does
-- not exist; then nothing changes. Nothing is deleted (step 36 shows the alert again, unread, on an edit).
CREATE   PROCEDURE [dbo].[spr_RemoveAlertForUser]
@ActingUserId INT = NULL,
@AlertUserId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF NOT EXISTS (SELECT 1 FROM Alert_User_Map WHERE AlertUserId = @AlertUserId AND UserId = @ActingUserId)
		SET @Reason = 4;
	ELSE
	BEGIN
		UPDATE Alert_User_Map SET StatusId = 0
		WHERE AlertUserId = @AlertUserId AND UserId = @ActingUserId;

		SET @Result = 1;
	END
END
');
GO

-- spr_SaveSendMail (baseline text), SHA-1 0x7E8B45FB45AA16C8D8683070499CC1399A0594CD
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_SaveSendMail', '0x7E8B45FB45AA16C8D8683070499CC1399A0594CD', 1, N'
CREATE PROCEDURE [dbo].[spr_SaveSendMail]
@Mail_To VARCHAR(250),~s~
@Mail_Subject VARCHAR(MAX),~s~
@Mail_Body_Text VARCHAR(MAX),~s~
@Mail_Attachment_Path VARCHAR(MAX),~s~
@Mail_Send_By INT
AS
BEGIN

		INSERT INTO Audit_Trail_SendMail
		(Mail_To, Mail_Subject, Mail_Body_Text, Mail_Attachment_Path, Mail_Send_On, Mail_Send_By)
		VALUES
		(@Mail_To, @Mail_Subject, @Mail_Body_Text, @Mail_Attachment_Path, GETDATE(), @Mail_Send_By);

END

');
GO

-- spr_GetAuditTrailMasterByUserId (baseline text), SHA-1 0x2D0AE10D5F16DBB3F0ADA84D8DA022A2C79B01E6
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetAuditTrailMasterByUserId', '0x2D0AE10D5F16DBB3F0ADA84D8DA022A2C79B01E6', 1, N'

CREATE PROCEDURE [dbo].[spr_GetAuditTrailMasterByUserId]
@UserId INT,
@From_Date DATETIME,
@To_Date DATETIME
AS
BEGIN

	IF (@UserId != 0)
	BEGIN
		SELECT
		Audit_Trail_Master.Audit_Trail_Maser_Id,~s~
		Audit_Trail_Master.Audit_Type,~s~
		Audit_Trail_Master.Audit_Table,~s~
		Audit_Trail_Master.Key_Field,~s~
		Audit_Trail_Master.Key_Value,~s~
		Audit_Trail_Master.Field_Name,~s~
		Audit_Trail_Master.Old_Value,~s~
		Audit_Trail_Master.New_Value,~s~
		Audit_Trail_Master.Update_By,~s~
		Audit_Trail_Master.Update_On,~s~
		(SELECT Users.LoginName FROM Users WHERE Users.UserId = Audit_Trail_Master.Update_By) AS Update_By_Name
		FROM Audit_Trail_Master
		WHERE Update_By = @UserId
		AND (Audit_Trail_Master.Update_On BETWEEN @From_Date AND @To_Date+1)
		ORDER BY Update_On DESC;
	END

	IF (@UserId = 0)
	BEGIN
		SELECT
		Audit_Trail_Master.Audit_Trail_Maser_Id,~s~
		Audit_Trail_Master.Audit_Type,~s~
		Audit_Trail_Master.Audit_Table,~s~
		Audit_Trail_Master.Key_Field,~s~
		Audit_Trail_Master.Key_Value,~s~
		Audit_Trail_Master.Field_Name,~s~
		Audit_Trail_Master.Old_Value,~s~
		Audit_Trail_Master.New_Value,~s~
		Audit_Trail_Master.Update_By,~s~
		Audit_Trail_Master.Update_On,~s~
		(SELECT Users.LoginName FROM Users WHERE Users.UserId = Audit_Trail_Master.Update_By) AS Update_By_Name
		FROM Audit_Trail_Master
		WHERE Update_On >= @From_Date AND Update_On <= @To_Date+1~s~
		ORDER BY Update_On DESC;
	END

END















');
GO

-- spr_GetAlertMailId (step 53 text), SHA-1 0xC1DDE1216E60249FE5F899AD0822E6CD0008EF26
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetAlertMailId', '0xC1DDE1216E60249FE5F899AD0822E6CD0008EF26', 0, N'
-- Agenda alert mail addresses (Bcc of the approve / reject mails): active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- DashboardAlerts-Step43 (step UN6c1): the Admin role is left out in every branch (AMR, AMA, ACA / ACR); the
-- Controller is the superior for functional items
-- DepartmentApprovers-Step53 (step UD1b): AMA and AMR also go to every other active Manager of the item''s department
-- (fn_DepartmentManagers; @UserId, the Manager who decided, is left out); ACA and ACR leave out the rows marked as
-- handled (''H'', ''N'' or ''M''), so a Manager whose row another Manager handled is not mailed the Controller''s decision.
CREATE   PROCEDURE [dbo].[spr_GetAlertMailId]
@Code varchar(50),
@UserId INT,
@AgendaId INT
AS
	DECLARE @AlertId INT
	DECLARE @User_Id INT
BEGIN

IF @Code = ''AMR''
BEGIN
~t~
    SELECT EmailId FROM Users WHERE (UserId IN (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)
		OR (UserId <> ISNULL(@UserId, 0)
		    AND UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm
		                   WHERE ag.AgendaId = @AgendaId)))   -- DepartmentApprovers-Step53
		AND AccountStatus = 1 AND IsSystem = 0
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin'');   -- DashboardAlerts-Step43

END

IF @Code = ''AMA''
BEGIN

	SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)

	SELECT EmailId FROM Users WHERE (RoleId = 2 OR UserId = @User_Id
		OR (UserId <> ISNULL(@UserId, 0)
		    AND UserId IN (SELECT dm.UserId FROM Agenda ag CROSS APPLY dbo.fn_DepartmentManagers(ag.DepartmentId) dm
		                   WHERE ag.AgendaId = @AgendaId)))   -- DepartmentApprovers-Step53
		AND AccountStatus = 1 AND IsSystem = 0
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin'');   -- DashboardAlerts-Step43

END

IF @Code = ''ACA'' OR @Code = ''ACR''
BEGIN

	SET @AlertId = (SELECT AlertId FROM Alert_Master WHERE SourceType = ''Agenda'' AND SourceTypeId = @AgendaId);
	SET @User_Id = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId)

	SELECT EmailId FROM Users WHERE UserId IN
		(SELECT UserId FROM Alert_User_Map WHERE AlertId = @AlertId AND HandledReason IS NULL) AND AccountStatus = 1 AND IsSystem = 0   -- DepartmentApprovers-Step53
		AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = ''admin'');   -- DashboardAlerts-Step43

END

~t~
END
');
GO

-- spr_GetAgendaCreationMailId (step 53 text), SHA-1 0xBE7B94CA667B55A4B56F0C7010D332EA08A40C52
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetAgendaCreationMailId', '0xBE7B94CA667B55A4B56F0C7010D332EA08A40C52', 0, N'
-- "Agenda created" mail of a user (AgendaRouting-Step20): the route and the Bcc addresses -
-- the manager for route M, the active Controllers for route C, none for route I. Always at least
-- one row (EmailId NULL when there is no address). Active users other than the system account only.
-- DepartmentApprovers-Step53 (step UD1b): the route of fn_AgendaRoute for the item''s department @DepartmentId
-- (optional; NULL reads as a department without Managers): route M - every active Manager of the department
-- (fn_DepartmentManagers) other than the creator; route C - the active Controllers; routes I and R - none. The
-- columns DepartmentManagers, RouteNote and DepartmentName are added after the others. The Admin role is never
-- returned.
CREATE   PROCEDURE [dbo].[spr_GetAgendaCreationMailId]
@UserId INT,
@DepartmentId INT = NULL
AS
BEGIN
	SET NOCOUNT ON;

	SELECT r.Route, r.ManagerName, r.ActiveControllers, u.EmailId,
	       r.DepartmentManagers, r.RouteNote, r.DepartmentName
	FROM dbo.fn_AgendaRoute(@UserId, @DepartmentId) r
	LEFT JOIN Users u ON u.AccountStatus = 1 AND u.IsSystem = 0 AND ISNULL(u.EmailId, '''') <> ''''
		AND ((r.Route = ''M'' AND u.UserId <> ISNULL(@UserId, 0)
		      AND u.UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm))
		  OR (r.Route = ''C'' AND u.UserId <> ISNULL(@UserId, 0)
		      AND u.RoleId IN (SELECT RoleId FROM Roles WHERE RoleCode = ''controller'')))
	ORDER BY u.UserId;
END
');
GO

-- spr_GetAgendaUpdateMailId (step 53 text), SHA-1 0x0F4CAFBA61164A7F18CF3FCE5F4BCF55F20DD00B
INSERT INTO #Base (Name, Hash, Crlf, Def) VALUES ('spr_GetAgendaUpdateMailId', '0x0F4CAFBA61164A7F18CF3FCE5F4BCF55F20DD00B', 0, N'
-- UpdateMail-Step37: who gets the mail when an agenda item is updated: the users the refreshed alert is shown to
-- (Alert_User_Map rows of the item''s alert except the acting user, with the role filter of spr_GetAlertByUserId),
-- active, not the system account, with an address. Reads only.
-- DepartmentApprovers-Step53 (step UD1b): rows marked as handled (''H'', ''N'' or ''M'') are left out.
CREATE   PROCEDURE [dbo].[spr_GetAgendaUpdateMailId]
@AgendaId INT,
@ActingUserId INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT u.EmailId
	FROM Alert_Master am
	JOIN Alert_User_Map m ON m.AlertId = am.AlertId
	JOIN Users u ON u.UserId = m.UserId
	LEFT JOIN Roles r ON r.RoleId = u.RoleId
	WHERE am.SourceType = ''Agenda'' AND am.SourceTypeId = @AgendaId
	  AND m.UserId <> @ActingUserId
	  AND m.HandledReason IS NULL   -- DepartmentApprovers-Step53
	  AND u.AccountStatus = 1 AND u.IsSystem = 0
	  AND LTRIM(RTRIM(ISNULL(u.EmailId, ''''))) <> ''''
	  AND ISNULL(r.RoleCode, '''') <> ''admin''   -- DashboardAlerts-Step43 (step UN6c1): no functional mail for the Admin role
	  AND NOT (ISNULL(r.RoleCode, '''') = ''controller'' AND am.AlertTypeCode IN (''ACA'', ''ACR''))
	  AND NOT (ISNULL(r.RoleCode, '''') = ''manager'' AND am.AlertTypeCode IN (''AMA'', ''AMR''))
	GROUP BY u.UserId, u.EmailId
	ORDER BY u.UserId;
END
');
GO

-------------------------------------------------------------------------------
-- Checks, then the rollback in one transaction
-------------------------------------------------------------------------------
DECLARE @Bad NVARCHAR(2000), @Name SYSNAME, @Def NVARCHAR(MAX), @Crlf INT, @At INT;
DECLARE @Restored INT = 0, @Wrong NVARCHAR(2000), @Db SYSNAME = DB_NAME(), @BaseCount INT;

SELECT @Bad = ISNULL(@Bad + ', ', '') + b.Name
FROM #Base b
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%ProcedureSweep-Step69%'
  AND ISNULL(CONVERT(VARCHAR(42), HASHBYTES('SHA1', CAST(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)) AS VARBINARY(MAX))), 1), 'missing') <> b.Hash;

SET @BaseCount = (SELECT COUNT(*) FROM #Base);
IF (@BaseCount <> 10)
BEGIN
    RAISERROR('The base texts of this file are not complete (%d of 10). Nothing was changed.', 16, 1, @BaseCount);
END
ELSE IF (@Bad IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at the step 69 text nor at their base text in "%s": %s. Nothing was changed.', 16, 1, @Db, @Bad);
END
ELSE
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE BaseCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT Name, Def, Crlf FROM #Base
            WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + Name)), '') LIKE '%ProcedureSweep-Step69%'
            ORDER BY Name;
        OPEN BaseCursor;
        FETCH NEXT FROM BaseCursor INTO @Name, @Def, @Crlf;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @Def = REPLACE(REPLACE(@Def, N'~s~', N' '), N'~t~', NCHAR(9));
            IF (@Crlf = 1)
                SET @Def = REPLACE(@Def, NCHAR(10), NCHAR(13) + NCHAR(10));
            SET @At = CHARINDEX(N'CREATE ', @Def);
            IF (@At = 0 OR CHARINDEX(N'PROCEDURE', @Def) = 0)
                RAISERROR('The base text of %s has no CREATE PROCEDURE.', 16, 1, @Name);
            SET @Def = STUFF(@Def, @At, LEN(N'CREATE'), N'ALTER');
            EXEC sp_executesql @Def;
            SET @Restored = @Restored + 1;
            FETCH NEXT FROM BaseCursor INTO @Name, @Def, @Crlf;
        END
        CLOSE BaseCursor;
        DEALLOCATE BaseCursor;

        -- Every text exactly the base text (SHA-1), or nothing is kept
        SELECT @Wrong = ISNULL(@Wrong + ', ', '') + b.Name
        FROM #Base b
        WHERE ISNULL(CONVERT(VARCHAR(42), HASHBYTES('SHA1', CAST(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)) AS VARBINARY(MAX))), 1), 'missing') <> b.Hash;
        IF (@Wrong IS NOT NULL)
            RAISERROR('Not identical to the base text after the rollback: %s.', 16, 1, @Wrong);

        COMMIT TRANSACTION;
        PRINT 'Step 69 rolled back: ' + CAST(@Restored AS VARCHAR(4))
            + ' procedures put back; the 10 texts are identical to their base texts (SHA-1).';
    END TRY
    BEGIN CATCH
        IF (@@TRANCOUNT > 0)
            ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR('Step 69 rollback failed and was undone, nothing was changed: %s', 16, 1, @Msg);
    END CATCH
END
GO

DROP TABLE #Base;
GO

SET NOEXEC OFF;
GO

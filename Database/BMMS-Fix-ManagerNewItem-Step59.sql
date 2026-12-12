/* ============================================================================
   BMMS - Who is alerted and mailed when a Manager enters a new agenda item
   (step 59, step UD1d)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Owner decision UD1d (2026-11-29, plan approved with answers Q1 to Q7 and
   one addition). Before this step a Manager's new item (saved at AMA, as
   approved by himself) gave alert rows to the Controllers, the users whose
   home department is the item's department and, since step 54, every
   Manager of the department, the creator included. The Dashboard hides
   unhandled AMA rows from the Manager role, so the other Managers never saw
   theirs, and the "has been Created" mail went only to the creator's
   Reporting Person.

   Rules
     R1 Every other active, non-system Manager of the item's department
        (fn_DepartmentManagers, the creator left out) gets one unread row
        marked RowAlertTypeCode 'AMN' (alert type "New item by another
        Manager"). The Dashboard shows it to him while the alert is AMA; the
        Agenda Alert panel opens the item read-only (the item waits for the
        Controller; fn_AgendaWaitingFor is unchanged).
     R2 The creator gets no row for his own new item.
     R3 (code and spr_GetManagerItemCreationMailId) the Created mail: To the
        creator, Bcc his Reporting Person and the active, non-system
        Controllers, each address once.
     R4 The rows of the department's users and of the Controllers: unchanged.
     R5 Inactive users and the system account: no row, no mail.
     R6 Clean-up (below, re-runnable): the creator's own unhandled rows on
        Manager's new items still at AMA (the creator held the Manager role on
        the day he entered the item, fn_UserRoleOn) are deleted; on those items of an
        open agenda whose meeting date has not passed, the other Managers'
        unmarked rows become AMN rows, unread. Items of past or finalised
        meetings are left alone.
     R7 After the Controller's decision the alert is ACA or ACR and the row
        shows that type (unread, with the decision mail, as before). Agenda
        Finalisation removes it from the list, a delete removes it. A
        Controller's move of the item to another department marks the AMN
        rows of the old department's Managers 'M' and gives the new
        department's other Managers AMN rows.
     R8 An Update makes the AMN rows unread again by the existing refresh
        (steps 36 / 37). The update mail is unchanged: the AMN holders get no
        update mail (owner answer Q4).

   Objects
     Alert_Type row 'AMN'               NEW (order 12).
     Alert_User_Map.RowAlertTypeCode    NEW column, VARCHAR(10) NULL; check
                                        CK_Alert_User_Map_RowAlertTypeCode
                                        (NULL or 'AMN'); key
                                        FK_Alert_User_Map_RowAlertType to
                                        Alert_Type.
     spr_AddEditAgendaByManager         REPLACED (text of step 54; R1, R2).
     spr_AddEditAgendaByController      REPLACED (text of step 53; R7 move).
     fn_DashboardAlerts                 REPLACED (text of step 53; R1 shown).
     spr_sys_ResetDatabase              REPLACED (text of step 56; seeds AMN).
     spr_GetManagerItemCreationMailId   NEW, read only (R3): @ActingUserId;
                                        OUTPUT @Result, @Reason. Reason 8:
                                        the acting user is missing or
                                        inactive; Reason 4: any role other
                                        than Manager, or the system account.
                                        A refused call returns no rows.

   Marker ManagerNewItem-Step59 in the five objects. Every replaced text keeps
   the markers of its earlier steps, so those steps still read Installed in
   BMMS-Check-InstalledSteps.sql.

   Order: steps 53, 54, 56 and 58 must be installed first; the script stops,
   changing nothing, when a replaced object lacks one of the markers of the
   steps it holds. Re-running an earlier step that replaces one of the four
   objects (spr_AddEditAgendaByManager: 16, 17, 18, 31, 35, 36, 37, 53, 54;
   spr_AddEditAgendaByController: 16, 17, 18, 31, 35, 36, 37, 53;
   fn_DashboardAlerts: 43, 53; spr_sys_ResetDatabase: 3, 18, 21, 29, 30, 39,
   56) brings back an older text: step 59 reads Partly; run step 59 again.

   EXECUTE permission: as steps 42 to 58, the script grants nothing; the
   application login holds EXECUTE on the schema dbo.

   Safe to re-run (the clean-up changes nothing a second time).
   BMMS-Rollback-ManagerNewItem-Step59.sql restores the four texts letter for
   letter and drops the new procedure.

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
DECLARE @Missing NVARCHAR(1800) = N'';

SELECT @Missing = @Missing + o.Name + N' (' + o.Marker + N') '
FROM (VALUES ('spr_AddEditAgendaByManager', 'MeetingLocks-Step16'), ('spr_AddEditAgendaByManager', 'UserStatus2b-Step17'),
             ('spr_AddEditAgendaByManager', 'SystemAccount3-Step18'), ('spr_AddEditAgendaByManager', 'UnicodeText-Step31'),
             ('spr_AddEditAgendaByManager', 'CommentAuthor-Step35'), ('spr_AddEditAgendaByManager', 'AlertRefresh-Step36'),
             ('spr_AddEditAgendaByManager', 'UpdateMail-Step37'), ('spr_AddEditAgendaByManager', 'DepartmentApprovers-Step53'),
             ('spr_AddEditAgendaByManager', 'ManagerScope-Step54'),
             ('spr_AddEditAgendaByController', 'MeetingLocks-Step16'), ('spr_AddEditAgendaByController', 'UserStatus2b-Step17'),
             ('spr_AddEditAgendaByController', 'SystemAccount3-Step18'), ('spr_AddEditAgendaByController', 'UnicodeText-Step31'),
             ('spr_AddEditAgendaByController', 'CommentAuthor-Step35'), ('spr_AddEditAgendaByController', 'AlertRefresh-Step36'),
             ('spr_AddEditAgendaByController', 'UpdateMail-Step37'), ('spr_AddEditAgendaByController', 'DepartmentApprovers-Step53'),
             ('fn_DashboardAlerts', 'DashboardAlerts-Step43'), ('fn_DashboardAlerts', 'DepartmentApprovers-Step53'),
             ('spr_sys_ResetDatabase', 'SystemAccount3-Step18'), ('spr_sys_ResetDatabase', 'MemberTypes-Step21'),
             ('spr_sys_ResetDatabase', 'ResetSafe-Step29'), ('spr_sys_ResetDatabase', 'DefaultPassword-Step29'),
             ('spr_sys_ResetDatabase', 'SmtpDefault-Step30'), ('spr_sys_ResetDatabase', 'UserHistory-Step39'),
             ('spr_sys_ResetDatabase', 'GovernanceLog-Step56'),
             ('spr_UpdateMinutes', 'ConfirmedDecision-Step58')) o(Name, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%' + o.Marker + '%';

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Missing <> N'')
BEGIN
    RAISERROR('A step before step 59 is not installed in "%s": these objects lack a marker: %s. The steps are installed in order (BMMS-Check-InstalledSteps.sql shows which steps are installed; steps 53, 54, 56 and 58 are needed). Nothing was changed.', 16, 1, @CurrentDatabase, @Missing);
    SET NOEXEC ON;
END
ELSE IF (COL_LENGTH('dbo.Alert_User_Map', 'HandledReason') IS NULL OR OBJECT_ID('dbo.fn_DepartmentManagers') IS NULL
         OR OBJECT_ID('dbo.Alert_Type', 'U') IS NULL)
BEGIN
    RAISERROR('Step 53 is not complete in "%s" (Alert_User_Map.HandledReason and fn_DepartmentManagers are needed). Run BMMS-Fix-DepartmentApprovers-Step53.sql first. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-- ManagerNewItem-Step59: the alert type AMN (CreatedBy / UpdatedBy the system account, as the seeds of Reset Database use user 1)
IF NOT EXISTS (SELECT 1 FROM dbo.Alert_Type WHERE AlertTypeCode = 'AMN')
BEGIN
    INSERT INTO dbo.Alert_Type (AlertTypeCode, AlertTypeName, AlertTypeDescription, OrderNo, StatusId, CreatedOn, CreatedBy, UpdatedOn, UpdatedBy)
    VALUES ('AMN', 'New item by another Manager', 'Agenda entered by another Manager of the department', 12, 1, GETDATE(),
            (SELECT TOP 1 UserId FROM dbo.Users WHERE IsSystem = 1 ORDER BY UserId), GETDATE(),
            (SELECT TOP 1 UserId FROM dbo.Users WHERE IsSystem = 1 ORDER BY UserId));
    PRINT 'Alert type AMN added.';
END
ELSE
    PRINT 'Alert type AMN already there.';
GO

IF (COL_LENGTH('dbo.Alert_User_Map', 'RowAlertTypeCode') IS NULL)
BEGIN
    ALTER TABLE dbo.Alert_User_Map ADD RowAlertTypeCode VARCHAR(10) NULL;
    PRINT 'Column Alert_User_Map.RowAlertTypeCode added.';
END
ELSE
    PRINT 'Column Alert_User_Map.RowAlertTypeCode already there.';
GO

IF (OBJECT_ID('dbo.CK_Alert_User_Map_RowAlertTypeCode', 'C') IS NULL)
    ALTER TABLE dbo.Alert_User_Map WITH CHECK ADD CONSTRAINT CK_Alert_User_Map_RowAlertTypeCode
        CHECK (RowAlertTypeCode IS NULL OR RowAlertTypeCode = 'AMN');
IF (OBJECT_ID('dbo.FK_Alert_User_Map_RowAlertType', 'F') IS NULL)
    ALTER TABLE dbo.Alert_User_Map WITH CHECK ADD CONSTRAINT FK_Alert_User_Map_RowAlertType
        FOREIGN KEY (RowAlertTypeCode) REFERENCES dbo.Alert_Type (AlertTypeCode);
GO


-- Agenda - add / edit by a manager, refused once the agenda is finalized (MeetingLocks-Step16).
-- The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX); @FilePath
-- VARCHAR(255)); a change of the Proposed Resolution is audited as 'ProposedResolution' (was 'ShortText')
-- CommentAuthor-Step35: MgrApprovedBy and MgrApprovedDate are the acting user and GETDATE() when the Manager saves a new
-- item (it is saved as approved by the Manager) and, on an edit, only when the text of MgrComments changes
-- AlertRefresh-Step36: an Update that changes a saved field marks the item's alert unread again (ReadStatus 0)
-- and shown again (StatusId 1) for every recipient except the acting user; no alert row is added, and
-- Alert_Master (CreatedOn, AlertTypeCode) is not changed. Text is compared exactly (case and trailing spaces
-- count; NULL and empty text are the same); for a number a change from NULL or to NULL counts
-- UpdateMail-Step37: @ChangedFields (OUTPUT, optional) returns the fields an Update changed, by the comparison of
-- AlertRefresh-Step36, as a comma list of codes in a fixed order; empty for a new item, a refusal or an Update
-- that changes nothing. Agenda Entry sends the update mail from it; nothing else changes
-- DepartmentApprovers-Step53 (step UD1b): the new item's alert goes to the active Controllers and to the active users
-- whose home department is the item's department, never to the Admin role; the refresh of an Update leaves rows
-- marked as handled and rows of inactive users as they are. The route is unchanged (AMA, approved by himself).
-- ManagerScope-Step54 (step UD1c): a new item is saved only in an active department of which the acting user is an
-- active Manager (fn_ManagerDepartments), an Update only of an item he entered or of one of his departments; otherwise
-- Reason 30 and nothing is saved. An Update still never writes the department, the status or the creator. The new
-- item's alert also goes to the other active Managers of the item's department (fn_DepartmentManagers), whatever
-- their home department.
-- ManagerNewItem-Step59 (step UD1d): the new item's alert leaves out its creator (he entered it), and each other active
-- Manager of the item's department (fn_DepartmentManagers) gets his row with RowAlertTypeCode 'AMN' (new item entered by
-- another Manager), which the Dashboard shows him while the alert is AMA (fn_DashboardAlerts); the item still waits for
-- the Controller. The active Controllers and the users whose home department is the item's department get their rows
-- as before; inactive users and the system account get none.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditAgendaByManager]
(@Code VARCHAR(50),
@AgendaId INT,
@AgendaNo VARCHAR(50),
@CommitteeId INT,
@MeetingId INT,
@DepartmentId INT,
@SubjectTypeId INT,
@ShortText NVARCHAR(MAX),
@AgendaType VARCHAR(50),
@AgendaText NVARCHAR(MAX),
@AgendaTextPath NVARCHAR(MAX),
@ProposedResolution NVARCHAR(MAX),
@FilePath NVARCHAR(MAX),
@MgrComments NVARCHAR(MAX),
@ControllerComments NVARCHAR(MAX),
@CurrentStatus VARCHAR(50),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@SubjectNo INT,
@ActingUserId INT,
@ChangedFields VARCHAR(400) = NULL OUTPUT)   -- UpdateMail-Step37
AS
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @agenda_id INT
	DECLARE @Mgr_Id INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @SubNo INT
	DECLARE @SubjectTypeName VARCHAR(50)
	DECLARE @SubjectTypeNameOld VARCHAR(50)
	DECLARE @SubjectTypeIdOld INT
	DECLARE @ShortTextOld NVARCHAR(MAX)
	DECLARE @AgendaTypeOld VARCHAR(50)
	DECLARE @AgendaTextOld NVARCHAR(MAX)
	DECLARE @AgendaTextPathOld NVARCHAR(MAX)
	DECLARE @ProposedResolutionOld NVARCHAR(MAX)
	DECLARE @MgrCommentsOld NVARCHAR(MAX)
	DECLARE @MinutesId INT
	DECLARE @NextAgendaNo AS VARCHAR(50);
	DECLARE @Prefix1 AS VARCHAR(50);
	DECLARE @Prefix2 AS VARCHAR(50);
	DECLARE @Prefix AS VARCHAR(50);
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @Locked INT;
	DECLARE @RfSubjectTypeId INT;   -- AlertRefresh-Step36: the saved values before an Update
	DECLARE @RfShortText NVARCHAR(MAX);
	DECLARE @RfAgendaType VARCHAR(50);
	DECLARE @RfAgendaText NVARCHAR(MAX);
	DECLARE @RfAgendaTextPath NVARCHAR(MAX);
	DECLARE @RfProposedResolution NVARCHAR(MAX);
	DECLARE @RfFilePath NVARCHAR(MAX);
	DECLARE @RfMgrComments NVARCHAR(MAX);
	DECLARE @RfControllerComments NVARCHAR(MAX);
	DECLARE @RfSubjectNo INT;
	DECLARE @RfChanged INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @ChangedFields = '';   -- UpdateMail-Step37

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaSaveManager;

		IF (@Code = 'Update')
			SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 0);

		-- ManagerScope-Step54: the department of a new item, the item of an Update (Reason 30, nothing saved)
		IF (@Reason = 0 AND @Code = 'Save'
		    AND NOT EXISTS (SELECT 1 FROM dbo.fn_ManagerDepartments(@ActingUserId) md
		                    JOIN Department dd ON dd.DepartmentId = md.DepartmentId
		                    WHERE md.DepartmentId = @DepartmentId AND dd.StatusId = 1))
		BEGIN
			SET @Reason = 30;
			SET @Detail = N'';
		END
		IF (@Reason = 0 AND @Code = 'Update'
		    AND EXISTS (SELECT 1 FROM Agenda ag WHERE ag.AgendaId = @AgendaId)
		    AND NOT EXISTS (SELECT 1 FROM Agenda ag
		                    WHERE ag.AgendaId = @AgendaId
		                      AND (ag.CreatedBy = @ActingUserId
		                           OR ag.DepartmentId IN (SELECT md.DepartmentId FROM dbo.fn_ManagerDepartments(@ActingUserId) md))))
		BEGIN
			SET @Reason = 30;
			SET @Detail = N'';
		END

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			SET @Prefix1 = (SELECT CommitteeCode FROM Committee WHERE CommitteeId = @CommitteeId)
			SET @Prefix2 = (SELECT MeetingNo FROM Meeting WHERE MeetingId = @MeetingId)
			SET @Prefix = @Prefix1 + '-' + @Prefix2 + '-';

			SET @NextAgendaNo = (SELECT MAX(AgendaNo) FROM Agenda
						WHERE MeetingId = @MeetingId);

			SET @AgendaNo = SUBSTRING(ISNULL(@NextAgendaNo,0),11,13);
			SET @AgendaNo = @AgendaNo + 1;

			IF (@AgendaNo <= 0)
			BEGIN
				SET @NextAgendaNo = @Prefix + '001';
			END
			IF (@AgendaNo >= 1 AND @AgendaNo <= 9)
			BEGIN
				SET @NextAgendaNo = @Prefix + '00' + CONVERT(VARCHAR(50),@AgendaNo);
			END
			IF (@AgendaNo >= 10 AND @AgendaNo <= 99)
			BEGIN
				SET @NextAgendaNo = @Prefix + '0' + CONVERT(VARCHAR(50),@AgendaNo);
			END

			SET @AgendaNo = @NextAgendaNo;

			INSERT INTO Agenda
			(AgendaNo, CommitteeId, MeetingId, DepartmentId,
			SubjectTypeId, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath,
			AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, MgrComments, MgrApprovedStatus)
			VALUES
			(@AgendaNo, @CommitteeId, @MeetingId, @DepartmentId,
			@SubjectTypeId, @ShortText, @AgendaType, @AgendaText, @AgendaTextPath, @ProposedResolution, @FilePath,
			'AMA', @CurrentStatus, @CreatedOn, @CreatedBy, @MgrComments, 'Approved');

			SET @agenda_id = @@identity

			-- CommentAuthor-Step35: the new item is saved as approved by the Manager: who and when
			UPDATE Agenda SET MgrApprovedBy = @ActingUserId, MgrApprovedDate = GETDATE() WHERE AgendaId = @agenda_id;

			SET @SourceType = 'Agenda'
			SET @DisplayText = 'Agenda (' + @AgendaNo + ')'

			INSERT INTO Alert_Master
			(SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, @agenda_id, @DepartmentId, @DisplayText, 'AMA', 3, @CommitteeId, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			-- ManagerNewItem-Step59: no row for the creator; the other Managers of the department get the AMN row
			INSERT INTO Alert_User_Map
			(AlertId, [UserId], ReadStatus, StatusId, RowAlertTypeCode)
			(SELECT @alert_id, [UserId],0,1,
				CASE WHEN UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm) THEN 'AMN' ELSE NULL END
				FROM Users WHERE (RoleId = 2 OR
				UserId IN (SELECT Users.UserId FROM Users WHERE Users.DepartmentId = @DepartmentId)
				OR UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm))   -- ManagerScope-Step54
				AND AccountStatus = 1 AND IsSystem = 0
				AND UserId <> ISNULL(@CreatedBy, 0)   -- ManagerNewItem-Step59
				AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin'));   -- DepartmentApprovers-Step53

			SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

			INSERT INTO [Audit_Trail_Master]
	           ([Audit_Type], [Audit_Table], [Key_Field], [Key_Value], [Field_Name],
				[Old_Value], [New_Value], [Update_By], [Update_On])
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', '', @SubjectTypeName, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', '', @ShortText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', '', @AgendaType, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', '', @AgendaText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', '', @AgendaTextPath, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', '', @ProposedResolution, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'FilePath', '', @FilePath, @UpdatedBy, GETDATE();

			SET @Result = 1;
		END

		IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			-- AlertRefresh-Step36: the saved values, to see below whether this Update changes anything
			SELECT @RfSubjectTypeId = SubjectTypeId, @RfShortText = ShortText, @RfAgendaType = AgendaType,
			       @RfAgendaText = AgendaText, @RfAgendaTextPath = AgendaTextPath, @RfProposedResolution = ProposedResolution,
			       @RfFilePath = FilePath, @RfMgrComments = MgrComments, @RfControllerComments = ControllerComments,
			       @RfSubjectNo = SubjectNo
			FROM Agenda WHERE AgendaId = @AgendaId;

			SET @SubjectTypeIdOld = (SELECT SubjectTypeId FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ShortTextOld = (SELECT ShortText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTypeOld = (SELECT AgendaType FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextOld = (SELECT AgendaText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextPathOld = (SELECT AgendaTextPath FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ProposedResolutionOld = (SELECT ProposedResolution FROM Agenda WHERE AgendaId = @AgendaId);
			SET @MgrCommentsOld = (SELECT MgrComments FROM Agenda WHERE AgendaId = @AgendaId);   -- CommentAuthor-Step35

			UPDATE Agenda SET
			SubjectTypeId = @SubjectTypeId,
			ShortText = @ShortText,
			AgendaType = @AgendaType,
			AgendaText = @AgendaText,
			AgendaTextPath = @AgendaTextPath,
			ProposedResolution = @ProposedResolution,
			FilePath = @FilePath,
			MgrComments = @MgrComments,
			ControllerComments = @ControllerComments,
			CurrentStatus = @CurrentStatus,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy,
			SubjectNo = @SubjectNo
			WHERE
			AgendaId = @AgendaId;

			-- CommentAuthor-Step35: who and when of the Manager's comment, only when its text changed (an exact comparison:
			-- case and trailing spaces count; NULL and empty text are the same)
			IF (ISNULL(@MgrCommentsOld, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
			    OR DATALENGTH(ISNULL(@MgrCommentsOld, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')))
				UPDATE Agenda SET MgrApprovedBy = @ActingUserId, MgrApprovedDate = GETDATE() WHERE AgendaId = @AgendaId;

			SET @MinutesId = 0;
			SET @MinutesId = (SELECT MinutesId FROM View_Minute WHERE AgendaId = @AgendaId);

			UPDATE Minutes SET
			ActualResolution = @ProposedResolution
			WHERE MinutesId = @MinutesId;

			IF (@SubjectTypeIdOld != @SubjectTypeId)
			BEGIN
				SET @SubjectTypeNameOld = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeIdOld);
				SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', @SubjectTypeNameOld, @SubjectTypeName, @UpdatedBy, GETDATE());
			END
			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTypeOld != @AgendaType)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', @AgendaTypeOld, @AgendaType, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextOld != @AgendaText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', @AgendaTextOld, @AgendaText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextPathOld != @AgendaTextPath)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', @AgendaTextPathOld, @AgendaTextPath, @UpdatedBy, GETDATE());
			END
			IF (@ProposedResolutionOld != @ProposedResolution)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', @ProposedResolutionOld, @ProposedResolution, @UpdatedBy, GETDATE());
			END

			-- AlertRefresh-Step36: a change marks the item's alert unread again, and shown again if it was removed, for
			-- every recipient except the acting user; an Update that changes nothing leaves the alert as it is
			SET @RfChanged = CASE
				WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL) THEN 1
				WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL) THEN 1
				WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, '')) THEN 1
				WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N'')) THEN 1
				WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N'')) THEN 1
				WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N'')) THEN 1
				WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')) THEN 1
				WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')) THEN 1
				ELSE 0 END;

			-- DepartmentApprovers-Step53: rows marked as handled ('H', 'N' or 'M') and rows of inactive users are left as they are
			IF (@RfChanged = 1)
				UPDATE m SET ReadStatus = 0, StatusId = 1
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				JOIN Users ru ON ru.UserId = m.UserId
				WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId
				  AND m.UserId <> @ActingUserId
				  AND m.HandledReason IS NULL
				  AND ru.AccountStatus = 1;

			-- UpdateMail-Step37: the changed fields for the update mail (the comparisons above, one per field: the list is
			-- empty exactly when @RfChanged is 0)
			SET @ChangedFields =
				CASE WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL)
				       THEN ',SubjectType' ELSE '' END
				+ CASE WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N''))
				       THEN ',ShortText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, ''))
				       THEN ',AgendaType' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N''))
				       THEN ',AgendaText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N''))
				       THEN CASE WHEN DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Attached'
				                 WHEN DATALENGTH(ISNULL(@AgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Removed'
				                 ELSE ',AgendaTextFile:Replaced' END
				       ELSE '' END
				+ CASE WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N''))
				       THEN ',ProposedResolution' ELSE '' END
				+ CASE WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N''))
				       THEN ',Attachments' ELSE '' END
				+ CASE WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N''))
				       THEN ',MgrComments' ELSE '' END
				+ CASE WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N''))
				       THEN ',ControllerComments' ELSE '' END
				+ CASE WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL)
				       THEN ',SubjectNo' ELSE '' END
				+ '';
			IF (LEN(@ChangedFields) > 0)
				SET @ChangedFields = STUFF(@ChangedFields, 1, 1, '');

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
			ROLLBACK TRANSACTION AgendaSaveManager;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO


-- Agenda - add / edit by the Controller; after the agenda is finalized only with the Admin option on (MeetingLocks-Step16).
-- The alert goes to active users only (UserStatus2b-Step17)
-- Recipients are active users other than the protected system account (SystemAccount3-Step18)
-- UnicodeText-Step31: the text parameters and old-value variables are NVARCHAR(MAX) (were VARCHAR(MAX); @FilePath
-- VARCHAR(255)); a change of the Proposed Resolution is audited as 'ProposedResolution' (was 'ShortText')
-- CommentAuthor-Step35: ControllerApprovedBy and ControllerApprovedDate are the acting user and GETDATE() when the Controller saves a new
-- item (it is saved as approved by the Controller) and, on an edit, only when the text of ControllerComments changes
-- AlertRefresh-Step36: an Update that changes a saved field marks the item's alert unread again (ReadStatus 0)
-- and shown again (StatusId 1) for every recipient except the acting user; no alert row is added, and
-- Alert_Master (CreatedOn, AlertTypeCode) is not changed. Text is compared exactly (case and trailing spaces
-- count; NULL and empty text are the same); for a number a change from NULL or to NULL counts
-- UpdateMail-Step37: @ChangedFields (OUTPUT, optional) returns the fields an Update changed, by the comparison of
-- AlertRefresh-Step36, as a comma list of codes in a fixed order; empty for a new item, a refusal or an Update
-- that changes nothing. Agenda Entry sends the update mail from it; nothing else changes
-- DepartmentApprovers-Step53 (step UD1b): the new item's alert goes to the active users whose home department is the
-- item's department, never to the Admin role; the refresh of an Update leaves rows marked as handled and rows of
-- inactive users as they are. An Update that moves an item waiting at AC to another department gives every active
-- Manager of the new department his row (spr_SetManagerAlertRows), as for a new item, and marks the unmarked rows of the
-- other Managers (not Managers of the item's new department) 'M' (item moved to another department), by the Controller.
-- ManagerNewItem-Step59 (step UD1d): an Update that moves a Manager's new item (at AMA; its creator held the Manager role on
-- the day he entered it, fn_UserRoleOn of step 56, which a comment edit does not change) to another department marks its unmarked AMN rows of the users who are not Managers of the new department 'M' (item
-- moved to another department), by the Controller, and gives every other active Manager of the new department an
-- unread AMN row (his row marked 'M' or unmarked is used again; a row marked 'H' or 'N' is left).
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditAgendaByController]
(@Code VARCHAR(50),
@AgendaId INT,
@AgendaNo VARCHAR(50),
@CommitteeId INT,
@MeetingId INT,
@DepartmentId INT,
@SubjectTypeId INT,
@ShortText NVARCHAR(MAX),
@AgendaType VARCHAR(50),
@AgendaText NVARCHAR(MAX),
@AgendaTextPath NVARCHAR(MAX),
@ProposedResolution NVARCHAR(MAX),
@FilePath NVARCHAR(MAX),
@MgrComments NVARCHAR(MAX),
@ControllerComments NVARCHAR(MAX),
@CurrentStatus VARCHAR(50),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@SubjectNo INT,
@ActingUserId INT,
@ChangedFields VARCHAR(400) = NULL OUTPUT)   -- UpdateMail-Step37
AS
	DECLARE @alert_id INT
	DECLARE @alert_type_id INT
	DECLARE @agenda_id INT
	DECLARE @Mgr_Id INT
	DECLARE @SourceType VARCHAR(150)
	DECLARE @DisplayText VARCHAR(150)
	DECLARE @SubNo INT
	DECLARE @SubjectTypeName VARCHAR(50)
	DECLARE @SubjectTypeNameOld VARCHAR(50)
	DECLARE @SubjectTypeIdOld INT
	DECLARE @ShortTextOld NVARCHAR(MAX)
	DECLARE @AgendaTypeOld VARCHAR(50)
	DECLARE @AgendaTextOld NVARCHAR(MAX)
	DECLARE @AgendaTextPathOld NVARCHAR(MAX)
	DECLARE @ProposedResolutionOld NVARCHAR(MAX)
	DECLARE @ControllerCommentsOld NVARCHAR(MAX)
	DECLARE @AgendaStatus VARCHAR(50)
	DECLARE @MinutesId INT
	DECLARE @NextAgendaNo AS VARCHAR(50);
	DECLARE @Prefix1 AS VARCHAR(50);
	DECLARE @Prefix2 AS VARCHAR(50);
	DECLARE @Prefix AS VARCHAR(50);
	DECLARE @Result INT;
	DECLARE @Reason INT;
	DECLARE @Detail NVARCHAR(2000);
	DECLARE @OwnTransaction INT;
	DECLARE @LockMeetingId INT;
	DECLARE @Locked INT;
	DECLARE @RfSubjectTypeId INT;   -- AlertRefresh-Step36: the saved values before an Update
	DECLARE @RfShortText NVARCHAR(MAX);
	DECLARE @RfAgendaType VARCHAR(50);
	DECLARE @RfAgendaText NVARCHAR(MAX);
	DECLARE @RfAgendaTextPath NVARCHAR(MAX);
	DECLARE @RfProposedResolution NVARCHAR(MAX);
	DECLARE @RfFilePath NVARCHAR(MAX);
	DECLARE @RfMgrComments NVARCHAR(MAX);
	DECLARE @RfControllerComments NVARCHAR(MAX);
	DECLARE @RfSubjectNo INT;
	DECLARE @RfDepartmentId INT;
	DECLARE @NiCreator INT;   -- ManagerNewItem-Step59
	DECLARE @RfChanged INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = '';
	SET @ChangedFields = '';   -- UpdateMail-Step37

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION AgendaSaveController;

		IF (@Code = 'Update')
			SET @LockMeetingId = (SELECT MeetingId FROM Agenda WITH (UPDLOCK, HOLDLOCK) WHERE AgendaId = @AgendaId);
		ELSE
			SET @LockMeetingId = @MeetingId;

		SELECT @Locked = MeetingId FROM Meeting WITH (UPDLOCK, HOLDLOCK) WHERE MeetingId = @LockMeetingId;

		SELECT @Reason = Reason, @Detail = ReasonDetail FROM dbo.fn_AgendaChangeRefusal(@LockMeetingId, @ActingUserId, 1);

		IF (@Reason = 0 AND @Code = 'Save')
		BEGIN
			SET @Prefix1 = (SELECT CommitteeCode FROM Committee WHERE CommitteeId = @CommitteeId)
			SET @Prefix2 = (SELECT MeetingNo FROM Meeting WHERE MeetingId = @MeetingId)
			SET @Prefix = @Prefix1 + '-' + @Prefix2 + '-';

			SET @NextAgendaNo = (SELECT MAX(AgendaNo) FROM Agenda
						WHERE MeetingId = @MeetingId);

			SET @AgendaNo = SUBSTRING(ISNULL(@NextAgendaNo,0),11,13);
			SET @AgendaNo = @AgendaNo + 1;

			IF (@AgendaNo <= 0)
			BEGIN
				SET @NextAgendaNo = @Prefix + '001';
			END
			IF (@AgendaNo >= 1 AND @AgendaNo <= 9)
			BEGIN
				SET @NextAgendaNo = @Prefix + '00' + CONVERT(VARCHAR(50),@AgendaNo);
			END
			IF (@AgendaNo >= 10 AND @AgendaNo <= 99)
			BEGIN
				SET @NextAgendaNo = @Prefix + '0' + CONVERT(VARCHAR(50),@AgendaNo);
			END

			SET @AgendaNo = @NextAgendaNo;

			INSERT INTO Agenda
			(AgendaNo, CommitteeId, MeetingId, DepartmentId,
			SubjectTypeId, ShortText, AgendaType, AgendaText, AgendaTextPath, ProposedResolution, FilePath,
			AgendaStatusCode, CurrentStatus, CreatedOn, CreatedBy, ControllerComments, ControllerApprovedStatus)
			VALUES
			(@AgendaNo, @CommitteeId, @MeetingId, @DepartmentId,
			@SubjectTypeId, @ShortText, @AgendaType, @AgendaText, @AgendaTextPath, @ProposedResolution, @FilePath,
			'ACA', @CurrentStatus, @CreatedOn, @CreatedBy, @ControllerComments, 'Approved');

			SET @agenda_id = @@identity

			-- CommentAuthor-Step35: the new item is saved as approved by the Controller: who and when
			UPDATE Agenda SET ControllerApprovedBy = @ActingUserId, ControllerApprovedDate = GETDATE() WHERE AgendaId = @agenda_id;

			SET @SourceType = 'Agenda'
			SET @DisplayText = 'Agenda (' + @AgendaNo + ')'

			INSERT INTO Alert_Master
			(SourceType, SourceTypeId, DepartmentId, DisplayText, AlertTypeCode, AlertSendOption, CommitteeId, CreatedOn, CreatedBy)
			VALUES
			(@SourceType, @agenda_id, @DepartmentId, @DisplayText, 'ACA', 3, @CommitteeId, @CreatedOn, @CreatedBy)

			SET @alert_id = @@identity

			INSERT INTO Alert_User_Map
			(AlertId, [UserId], ReadStatus, StatusId)
			(SELECT @alert_id, [UserId],0,1 FROM Users WHERE (
				UserId IN (SELECT Users.UserId FROM Users WHERE Users.DepartmentId = @DepartmentId))
				AND AccountStatus = 1 AND IsSystem = 0
				AND NOT EXISTS (SELECT 1 FROM Roles ar WHERE ar.RoleId = Users.RoleId AND ar.RoleCode = 'admin'));   -- DepartmentApprovers-Step53

			SET @SubNo = (SELECT MAX(SubjectNo) FROM Agenda WHERE MeetingId = @MeetingId
								AND ControllerApprovedStatus = 'Approved');
			SET @SubNo = ISNULL(@SubNo,0);
			SET @SubNo = @SubNo + 1;

			UPDATE Agenda SET
			SubjectNo = @SubNo
			WHERE MeetingId = @MeetingId
			AND ControllerApprovedStatus = 'Approved'
			AND AgendaId = @agenda_id;

			-- An agenda added after the agenda was finalized gets its Minutes row here
			SET @AgendaStatus = (SELECT AgendaStatus FROM Meeting WHERE MeetingId = @MeetingId);

			IF (@AgendaStatus = 'Close')
			BEGIN
				INSERT INTO Minutes
				(
				AgendaId, DecisionTypeId, Directions, ActualResolution,
				CreatedOn, CreatedBy, UpdatedOn, UpdatedBy
				)
				VALUES
				(@agenda_id, 3, ' ', @ProposedResolution, GETDATE(), 1, GETDATE(), 1);
			END

			SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);

			INSERT INTO [Audit_Trail_Master]
	           ([Audit_Type], [Audit_Table], [Key_Field], [Key_Value], [Field_Name],
				[Old_Value], [New_Value], [Update_By], [Update_On])
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', '', @SubjectTypeName, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', '', @ShortText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', '', @AgendaType, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', '', @AgendaText, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', '', @AgendaTextPath, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', '', @ProposedResolution, @UpdatedBy, GETDATE()
			UNION ALL
			SELECT 'IN', 'Agenda', 'AgendaNo', @AgendaNo, 'FilePath', '', @FilePath, @UpdatedBy, GETDATE();

			SET @Result = 1;
		END

		IF (@Reason = 0 AND @Code = 'Update')
		BEGIN
			-- AlertRefresh-Step36: the saved values, to see below whether this Update changes anything
			SELECT @RfSubjectTypeId = SubjectTypeId, @RfShortText = ShortText, @RfAgendaType = AgendaType,
			       @RfAgendaText = AgendaText, @RfAgendaTextPath = AgendaTextPath, @RfProposedResolution = ProposedResolution,
			       @RfFilePath = FilePath, @RfMgrComments = MgrComments, @RfControllerComments = ControllerComments,
			       @RfSubjectNo = SubjectNo, @RfDepartmentId = DepartmentId
			FROM Agenda WHERE AgendaId = @AgendaId;

			SET @SubjectTypeIdOld = (SELECT SubjectTypeId FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ShortTextOld = (SELECT ShortText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTypeOld = (SELECT AgendaType FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextOld = (SELECT AgendaText FROM Agenda WHERE AgendaId = @AgendaId);
			SET @AgendaTextPathOld = (SELECT AgendaTextPath FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ProposedResolutionOld = (SELECT ProposedResolution FROM Agenda WHERE AgendaId = @AgendaId);
			SET @ControllerCommentsOld = (SELECT ControllerComments FROM Agenda WHERE AgendaId = @AgendaId);   -- CommentAuthor-Step35

			UPDATE Agenda SET
			DepartmentId = @DepartmentId,
			SubjectTypeId = @SubjectTypeId,
			ShortText = @ShortText,
			AgendaType = @AgendaType,
			AgendaText = @AgendaText,
			AgendaTextPath = @AgendaTextPath,
			ProposedResolution = @ProposedResolution,
			FilePath = @FilePath,
			MgrComments = @MgrComments,
			ControllerComments = @ControllerComments,
			CurrentStatus = @CurrentStatus,
			UpdatedOn = @UpdatedOn,
			UpdatedBy = @UpdatedBy,
			SubjectNo = @SubjectNo
			WHERE
			AgendaId = @AgendaId;

			-- CommentAuthor-Step35: who and when of the Controller's comment, only when its text changed (an exact comparison:
			-- case and trailing spaces count; NULL and empty text are the same)
			IF (ISNULL(@ControllerCommentsOld, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
			    OR DATALENGTH(ISNULL(@ControllerCommentsOld, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')))
				UPDATE Agenda SET ControllerApprovedBy = @ActingUserId, ControllerApprovedDate = GETDATE() WHERE AgendaId = @AgendaId;

			SET @MinutesId = 0;
			SET @MinutesId = (SELECT MinutesId FROM View_Minute WHERE AgendaId = @AgendaId);

			UPDATE Minutes SET
			ActualResolution = @ProposedResolution
			WHERE MinutesId = @MinutesId;

			IF (@SubjectTypeIdOld != @SubjectTypeId)
			BEGIN
				SET @SubjectTypeNameOld = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeIdOld);
				SET @SubjectTypeName = (SELECT SubjectTypeName FROM Subject_Type WHERE SubjectTypeId = @SubjectTypeId);
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'SubjectTypeName', @SubjectTypeNameOld, @SubjectTypeName, @UpdatedBy, GETDATE());
			END
			IF (@ShortTextOld != @ShortText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ShortText', @ShortTextOld, @ShortText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTypeOld != @AgendaType)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaType', @AgendaTypeOld, @AgendaType, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextOld != @AgendaText)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaText', @AgendaTextOld, @AgendaText, @UpdatedBy, GETDATE());
			END
			IF (@AgendaTextPathOld != @AgendaTextPath)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'AgendaTextPath', @AgendaTextPathOld, @AgendaTextPath, @UpdatedBy, GETDATE());
			END
			IF (@ProposedResolutionOld != @ProposedResolution)
			BEGIN
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Agenda', 'AgendaNo', @AgendaNo, 'ProposedResolution', @ProposedResolutionOld, @ProposedResolution, @UpdatedBy, GETDATE());
			END

			-- AlertRefresh-Step36: a change marks the item's alert unread again, and shown again if it was removed, for
			-- every recipient except the acting user; an Update that changes nothing leaves the alert as it is
			SET @RfChanged = CASE
				WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL) THEN 1
				WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL) THEN 1
				WHEN @RfDepartmentId <> @DepartmentId OR (@RfDepartmentId IS NULL AND @DepartmentId IS NOT NULL) OR (@RfDepartmentId IS NOT NULL AND @DepartmentId IS NULL) THEN 1
				WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, '')) THEN 1
				WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N'')) THEN 1
				WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N'')) THEN 1
				WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N'')) THEN 1
				WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N'')) THEN 1
				WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N'')) THEN 1
				WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N'')) THEN 1
				ELSE 0 END;

			-- DepartmentApprovers-Step53: rows marked as handled ('H', 'N' or 'M') and rows of inactive users are left as they are
			IF (@RfChanged = 1)
				UPDATE m SET ReadStatus = 0, StatusId = 1
				FROM Alert_User_Map m
				JOIN Alert_Master am ON am.AlertId = m.AlertId
				JOIN Users ru ON ru.UserId = m.UserId
				WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId
				  AND m.UserId <> @ActingUserId
				  AND m.HandledReason IS NULL
				  AND ru.AccountStatus = 1;

			-- DepartmentApprovers-Step53: an item at AC moved to another department waits for that department's Managers
			IF (@RfDepartmentId <> @DepartmentId
			    AND EXISTS (SELECT 1 FROM Agenda WHERE AgendaId = @AgendaId AND AgendaStatusCode = 'AC'))
			BEGIN
				SET @alert_id = (SELECT TOP 1 am.AlertId FROM Alert_Master am
				                 WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId ORDER BY am.AlertId DESC);
				IF (@alert_id IS NOT NULL)
				BEGIN
					UPDATE m SET HandledReason = 'M', HandledBy = @ActingUserId, HandledOn = GETDATE(), ReadStatus = 1
					FROM Alert_User_Map m
					INNER JOIN Users hu ON hu.UserId = m.UserId
					INNER JOIN Roles hr ON hr.RoleId = hu.RoleId
					WHERE m.AlertId = @alert_id AND m.HandledReason IS NULL AND hr.RoleCode = 'manager'
					  AND m.UserId NOT IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm);

					EXEC dbo.spr_SetManagerAlertRows @AlertId = @alert_id, @ActingUserId = @ActingUserId;
				END
			END

			-- ManagerNewItem-Step59: a Manager's new item at AMA moved to another department: the AMN rows follow the department
			IF (@RfDepartmentId <> @DepartmentId
			    AND EXISTS (SELECT 1 FROM Agenda ag WHERE ag.AgendaId = @AgendaId AND ag.AgendaStatusCode = 'AMA'
			                AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(ag.CreatedOn AS DATE)) ro
			                            WHERE ro.UserId = ag.CreatedBy AND ro.RoleCode = 'manager')))
			BEGIN
				SET @alert_id = (SELECT TOP 1 am.AlertId FROM Alert_Master am
				                 WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId ORDER BY am.AlertId DESC);
				SET @NiCreator = (SELECT CreatedBy FROM Agenda WHERE AgendaId = @AgendaId);
				IF (@alert_id IS NOT NULL)
				BEGIN
					UPDATE m SET HandledReason = 'M', HandledBy = @ActingUserId, HandledOn = GETDATE(), ReadStatus = 1
					FROM Alert_User_Map m
					WHERE m.AlertId = @alert_id AND m.HandledReason IS NULL AND m.RowAlertTypeCode = 'AMN'
					  AND m.UserId NOT IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm);

					UPDATE m SET HandledReason = NULL, HandledBy = NULL, HandledOn = NULL, ReadStatus = 0, StatusId = 1, RowAlertTypeCode = 'AMN'
					FROM Alert_User_Map m
					WHERE m.AlertId = @alert_id AND m.UserId <> ISNULL(@NiCreator, 0)
					  AND (m.HandledReason IS NULL OR m.HandledReason = 'M')
					  AND m.UserId IN (SELECT dm.UserId FROM dbo.fn_DepartmentManagers(@DepartmentId) dm);

					INSERT INTO Alert_User_Map (AlertId, UserId, ReadStatus, StatusId, RowAlertTypeCode)
					SELECT DISTINCT @alert_id, dm.UserId, 0, 1, 'AMN'
					FROM dbo.fn_DepartmentManagers(@DepartmentId) dm
					WHERE dm.UserId <> ISNULL(@NiCreator, 0)
					  AND NOT EXISTS (SELECT 1 FROM Alert_User_Map x WHERE x.AlertId = @alert_id AND x.UserId = dm.UserId);
				END
			END

			-- UpdateMail-Step37: the changed fields for the update mail (the comparisons above, one per field: the list is
			-- empty exactly when @RfChanged is 0)
			SET @ChangedFields =
				CASE WHEN @RfSubjectTypeId <> @SubjectTypeId OR (@RfSubjectTypeId IS NULL AND @SubjectTypeId IS NOT NULL) OR (@RfSubjectTypeId IS NOT NULL AND @SubjectTypeId IS NULL)
				       THEN ',SubjectType' ELSE '' END
				+ CASE WHEN ISNULL(@RfShortText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ShortText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfShortText, N'')) <> DATALENGTH(ISNULL(@ShortText, N''))
				       THEN ',ShortText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaType, '') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaType, '') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaType, '')) <> DATALENGTH(ISNULL(@AgendaType, ''))
				       THEN ',AgendaType' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaText, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaText, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaText, N'')) <> DATALENGTH(ISNULL(@AgendaText, N''))
				       THEN ',AgendaText' ELSE '' END
				+ CASE WHEN ISNULL(@RfAgendaTextPath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@AgendaTextPath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) <> DATALENGTH(ISNULL(@AgendaTextPath, N''))
				       THEN CASE WHEN DATALENGTH(ISNULL(@RfAgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Attached'
				                 WHEN DATALENGTH(ISNULL(@AgendaTextPath, N'')) = 0 THEN ',AgendaTextFile:Removed'
				                 ELSE ',AgendaTextFile:Replaced' END
				       ELSE '' END
				+ CASE WHEN ISNULL(@RfProposedResolution, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ProposedResolution, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfProposedResolution, N'')) <> DATALENGTH(ISNULL(@ProposedResolution, N''))
				       THEN ',ProposedResolution' ELSE '' END
				+ CASE WHEN ISNULL(@RfFilePath, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@FilePath, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfFilePath, N'')) <> DATALENGTH(ISNULL(@FilePath, N''))
				       THEN ',Attachments' ELSE '' END
				+ CASE WHEN ISNULL(@RfMgrComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@MgrComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfMgrComments, N'')) <> DATALENGTH(ISNULL(@MgrComments, N''))
				       THEN ',MgrComments' ELSE '' END
				+ CASE WHEN ISNULL(@RfControllerComments, N'') COLLATE Latin1_General_BIN2 <> ISNULL(@ControllerComments, N'') COLLATE Latin1_General_BIN2
				     OR DATALENGTH(ISNULL(@RfControllerComments, N'')) <> DATALENGTH(ISNULL(@ControllerComments, N''))
				       THEN ',ControllerComments' ELSE '' END
				+ CASE WHEN @RfDepartmentId <> @DepartmentId OR (@RfDepartmentId IS NULL AND @DepartmentId IS NOT NULL) OR (@RfDepartmentId IS NOT NULL AND @DepartmentId IS NULL)
				       THEN ',Department' ELSE '' END
				+ CASE WHEN @RfSubjectNo <> @SubjectNo OR (@RfSubjectNo IS NULL AND @SubjectNo IS NOT NULL) OR (@RfSubjectNo IS NOT NULL AND @SubjectNo IS NULL)
				       THEN ',SubjectNo' ELSE '' END
				+ '';
			IF (LEN(@ChangedFields) > 0)
				SET @ChangedFields = STUFF(@ChangedFields, 1, 1, '');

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
			ROLLBACK TRANSACTION AgendaSaveController;

		THROW;
	END CATCH

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-- Dashboard alert list (DashboardAlerts-Step43, step UN6c1): the one listing rule, for the Alerts card and the header
-- count. The rows of @UserId that are not removed (StatusId 1), with the role read from Users: a Controller does not
-- see ACA and ACR, a Manager does not see AMA and AMR (as spr_GetAlertByUserId), and the Admin role sees none of the
-- eleven functional types (so nothing today; the protected system account has the Admin role). EventOn and the acting
-- person: an agenda item at AC by its UpdatedOn / UpdatedBy (else CreatedOn / CreatedBy); a decision (AMA, AMR by
-- MgrApprovedDate / MgrApprovedBy; ACA, ACR by ControllerApprovedDate / ControllerApprovedBy), unless the item was
-- edited more than one minute after it (then UpdatedOn / UpdatedBy); a decision without a recorded approver has no
-- acting person; every other alert by Alert_Master.CreatedOn / CreatedBy.
-- DepartmentApprovers-Step53 (step UD1b): a row marked as handled (Alert_User_Map.HandledReason 'H': another Manager
-- of the department decided the item; 'N': he is no longer a Manager of the item's department; 'M': the Controller
-- moved the item to another department) is listed whatever
-- the alert type is now (a Manager still sees a handled row although the item is at AMA or AMR); its EventOn and
-- acting person are HandledOn and HandledBy. New columns HandledReason, HandledOn, HandledByName, HandledByLogin
-- (NULL on an ordinary row). The lists decide where marked rows are shown (spr_GetDashboardAlerts).
-- ManagerNewItem-Step59 (step UD1d): a row with RowAlertTypeCode 'AMN' (a Manager's new item, the row of another Manager of
-- its department) is listed as type AMN ("New item by another Manager") while the alert is AMA, and the Manager sees it;
-- once the alert has another type (ACA, ACR, AF) the row shows that type, as every row. AlertTypeCode and AlertTypeName are
-- the type shown; the event and the acting person are those of the alert's own type (AMA: the Manager who saved it).
CREATE OR ALTER FUNCTION [dbo].[fn_DashboardAlerts]
(
@UserId INT
)
RETURNS TABLE
AS
RETURN
SELECT
m.AlertUserId,
m.AlertId,
m.UserId,
CAST(ISNULL(m.ReadStatus, 0) AS INT) AS ReadStatus,
am.SourceType,
am.SourceTypeId,
am.DepartmentId,
d.DepartmentName,
rt.ShownTypeCode AS AlertTypeCode,   -- ManagerNewItem-Step59
t.AlertTypeName,
am.CommitteeId,
c.CommitteeCode,
c.CommitteeName,
am.DisplayText,
am.CreatedOn,
ev.EventOn,
ev.ActorUserId,
au.UserName AS ActorName,
au.LoginName AS ActorLogin,
m.HandledReason,
m.HandledOn,
hu.UserName AS HandledByName,
hu.LoginName AS HandledByLogin
FROM Alert_User_Map m
INNER JOIN Alert_Master am ON am.AlertId = m.AlertId
INNER JOIN Users u ON u.UserId = m.UserId
LEFT JOIN Roles r ON r.RoleId = u.RoleId
CROSS APPLY (SELECT CASE WHEN m.RowAlertTypeCode = 'AMN' AND am.AlertTypeCode = 'AMA' THEN 'AMN'
                        ELSE am.AlertTypeCode END AS ShownTypeCode) rt   -- ManagerNewItem-Step59
INNER JOIN Alert_Type t ON t.AlertTypeCode = rt.ShownTypeCode
INNER JOIN Committee c ON c.CommitteeId = am.CommitteeId
LEFT JOIN Department d ON d.DepartmentId = am.DepartmentId
LEFT JOIN Agenda a ON am.SourceType = 'Agenda' AND a.AgendaId = am.SourceTypeId
CROSS APPLY (SELECT
             CASE WHEN a.AgendaId IS NOT NULL AND am.AlertTypeCode = 'AC' THEN 1 ELSE 0 END AS IsEntry,
             CASE WHEN a.AgendaId IS NOT NULL AND am.AlertTypeCode IN ('AMA', 'AMR', 'ACA', 'ACR') THEN 1 ELSE 0 END AS IsDecision,
             CASE WHEN am.AlertTypeCode IN ('AMA', 'AMR') THEN a.MgrApprovedDate
                  WHEN am.AlertTypeCode IN ('ACA', 'ACR') THEN a.ControllerApprovedDate END AS DecisionOn,
             CASE WHEN am.AlertTypeCode IN ('AMA', 'AMR') THEN a.MgrApprovedBy
                  WHEN am.AlertTypeCode IN ('ACA', 'ACR') THEN a.ControllerApprovedBy END AS DecisionBy) k
CROSS APPLY (SELECT
             CASE WHEN k.IsDecision = 1 AND k.DecisionOn IS NOT NULL AND k.DecisionBy IS NOT NULL THEN 1 ELSE 0 END AS HasApprover,
             CASE WHEN k.IsDecision = 1 AND k.DecisionOn IS NOT NULL AND k.DecisionBy IS NOT NULL
                       AND a.UpdatedBy IS NOT NULL AND a.UpdatedOn > DATEADD(MINUTE, 1, k.DecisionOn) THEN 1 ELSE 0 END AS EditedAfter) k2
CROSS APPLY (SELECT
             CASE WHEN m.HandledReason IS NOT NULL THEN m.HandledOn
                  WHEN k.IsEntry = 1 THEN ISNULL(a.UpdatedOn, ISNULL(a.CreatedOn, am.CreatedOn))
                  WHEN k2.EditedAfter = 1 THEN a.UpdatedOn
                  WHEN k2.HasApprover = 1 THEN k.DecisionOn
                  WHEN k.IsDecision = 1 THEN ISNULL(a.UpdatedOn, am.CreatedOn)
                  ELSE am.CreatedOn END AS EventOn,
             CASE WHEN m.HandledReason IS NOT NULL THEN m.HandledBy
                  WHEN k.IsEntry = 1 THEN ISNULL(a.UpdatedBy, a.CreatedBy)
                  WHEN k2.EditedAfter = 1 THEN a.UpdatedBy
                  WHEN k2.HasApprover = 1 THEN k.DecisionBy
                  WHEN k.IsDecision = 1 THEN NULL
                  ELSE am.CreatedBy END AS ActorUserId) ev
LEFT JOIN Users au ON au.UserId = ev.ActorUserId
LEFT JOIN Users hu ON hu.UserId = m.HandledBy
WHERE m.UserId = @UserId
AND m.StatusId = 1
AND NOT (ISNULL(r.RoleCode, '') = 'admin'
         AND rt.ShownTypeCode IN ('CC', 'CU', 'MC', 'MU', 'AC', 'AMA', 'AMR', 'ACA', 'ACR', 'AF', 'MF', 'AMN'))   -- ManagerNewItem-Step59: the type shown, AMN too
AND NOT (ISNULL(r.RoleCode, '') = 'controller' AND am.AlertTypeCode IN ('ACA', 'ACR') AND m.HandledReason IS NULL)
AND NOT (ISNULL(r.RoleCode, '') = 'manager' AND am.AlertTypeCode IN ('AMA', 'AMR') AND m.HandledReason IS NULL
         AND rt.ShownTypeCode <> 'AMN');   -- ManagerNewItem-Step59: the AMN row is shown
GO

-------------------------------------------------------------------------------
-- Reset Database (UserHistory-Step39), the step 30 text plus the history tables
-------------------------------------------------------------------------------
-- Reset Database: wipes all data and seeds the defaults. The "admin" user is seeded as the protected
-- system account (IsSystem = 1), the other three with IsSystem = 0; the seed e-mail addresses are
-- placeholders (SystemAccount3-Step18). Seeded passwords are hashes of the application's default password,
-- Common.DefaultPassword in BMMSBAL/Common.cs (DefaultPassword-Step29).
-- Member types are seeded with their scope (C committee, M meeting), display order and the reserved
-- flag: 2 Invitee, 3 In Attendance and 6 Special Invitee are reserved (MemberTypes-Step21).
-- ResetSafe-Step29: only an active Admin who names the current database; prechecks before anything is
-- cleared; one transaction (XACT_ABORT ON), identity counters put back after a rollback; the send-mail
-- audit is cleared too; one audit row records who reset the database.
-- SmtpDefault-Step30: the mail settings (SMTP_Master) are replaced inside the transaction by the one safe
-- default row of spr_sys_SetSmtpDefault (localhost, port 25, no login, From noreply@example.invalid, no Bcc).
-- UserHistory-Step39: User_Role and User_Department are cleared before Users, their counters start again
-- at the seed (as the five tables TRUNCATE used to clear), and each seed user gets one open row in each,
-- dated today, created by user 1 (the system account), the home department marked IsHome = 1.
-- GovernanceLog-Step56 (step GM1a): the governance change log (Governance_Change_Log) is cleared before Users (its
-- ChangedBy is a key to Users) and its counter starts again at the seed. the settings are not touched (step 19): the log's
-- start after a reset is the time of the reset's own audit row (fn_GovernanceHistoryStart).
-- ManagerNewItem-Step59 (step UD1d): the alert types are seeded with AMN ("New item by another Manager", order 12) too.
CREATE OR ALTER PROCEDURE [dbo].[spr_sys_ResetDatabase]
	@ActingUserId INT,
	@ConfirmDatabaseName NVARCHAR(128),
	@Result INT = NULL OUTPUT,
	@Reason INT = NULL OUTPUT
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Detail VARCHAR(100);
DECLARE @ActingRole VARCHAR(50);
DECLARE @ActingLogin VARCHAR(50);
DECLARE @Sql NVARCHAR(400);
DECLARE @TableName SYSNAME;
DECLARE @SavedValue BIGINT;
DECLARE @SeedValue BIGINT;
DECLARE @IncrementValue BIGINT;
DECLARE @Ident TABLE (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
DECLARE @DbName NVARCHAR(128);
DECLARE @SmtpResult INT;
DECLARE @SmtpReason INT;

SET @Result = 0;
SET @Reason = 0;
SET @Detail = '';
SET @DbName = DB_NAME();

-------------------------------------------------------------------------------
-- Prechecks: nothing has been changed yet
-------------------------------------------------------------------------------
SELECT @ActingRole = r.RoleCode, @ActingLogin = CAST(u.LoginName AS VARCHAR(50))
FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

IF (@ActingRole IS NULL)
	SET @Reason = 8;
ELSE IF (LTRIM(RTRIM(@ActingRole)) <> 'admin')
	SET @Reason = 4;
ELSE IF (UPPER(LTRIM(RTRIM(ISNULL(@ConfirmDatabaseName, N'')))) <> UPPER(DB_NAME()))
BEGIN
	SET @Reason = 3;
	SET @Detail = 'DatabaseName';
END

IF (@Reason = 0)
BEGIN
	-- Every identity counter as it is now (a counter never used has no saved value)
	INSERT INTO @Ident (TableName, SavedValue, SeedValue, IncrementValue)
	SELECT t.name,
	       CASE WHEN ic.last_value IS NULL THEN NULL ELSE CAST(IDENT_CURRENT('dbo.' + QUOTENAME(t.name)) AS BIGINT) END,
	       CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
	FROM sys.identity_columns ic
	INNER JOIN sys.tables t ON t.object_id = ic.object_id
	WHERE t.is_ms_shipped = 0 AND SCHEMA_NAME(t.schema_id) = 'dbo';

	BEGIN TRY
	BEGIN TRANSACTION;

	---------------------------------------------------------------------------
	-- 1. Clear (DELETE only, child tables first)
	---------------------------------------------------------------------------
	DELETE FROM ActionItem_User_Map;
	DELETE FROM Alert_User_Map;
	DELETE FROM Meeting_Member;
	DELETE FROM Committee_Member;
	DELETE FROM Attendance;

	DELETE FROM SysCodeSetting;
	DELETE FROM Audit_Trail_Master;
	DELETE FROM Audit_Trail_SqlBackup;
	DELETE FROM Audit_Trial_Login;
	DELETE FROM Audit_Trail_SendMail;
	DELETE FROM Action_Item;
	DELETE FROM Alert_Master;
	DELETE FROM Minutes;
	DELETE FROM Agenda;
	DELETE FROM Agenda_Status;
	DELETE FROM Meeting;
	DELETE FROM Committee;
	DELETE FROM Member;
	DELETE FROM Member_Type;
	DELETE FROM Alert_Type;
	DELETE FROM Decision_Type;
	DELETE FROM Governance_Change_Log;   -- GovernanceLog-Step56
	DELETE FROM User_Department;
	DELETE FROM User_Role;
	DELETE FROM Users;
	DELETE FROM Department;
	DELETE FROM Designation;
	DELETE FROM Subject_Type;
	DELETE FROM Roles;

	---------------------------------------------------------------------------
	-- 2. Identity counters, all after the clearing
	---------------------------------------------------------------------------
	-- The five tables TRUNCATE used to clear: a used counter starts again at its seed, as TRUNCATE did;
	-- the two history tables of step 39 the same way (UserHistory-Step39)
	DECLARE SeedCursor CURSOR LOCAL FAST_FORWARD FOR
		SELECT TableName, SeedValue, IncrementValue FROM @Ident
		WHERE SavedValue IS NOT NULL
		  AND TableName IN ('ActionItem_User_Map', 'Alert_User_Map', 'Meeting_Member', 'Committee_Member', 'Attendance',
		                    'User_Role', 'User_Department', 'Governance_Change_Log');   -- GovernanceLog-Step56

	OPEN SeedCursor;
	FETCH NEXT FROM SeedCursor INTO @TableName, @SeedValue, @IncrementValue;

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		SET @Sql = N'DBCC CHECKIDENT (''dbo.' + QUOTENAME(@TableName) + N''', RESEED, '
		         + CAST(@SeedValue - @IncrementValue AS NVARCHAR(20)) + N') WITH NO_INFOMSGS';
		EXEC sp_executesql @Sql;
		FETCH NEXT FROM SeedCursor INTO @TableName, @SeedValue, @IncrementValue;
	END

	CLOSE SeedCursor;
	DEALLOCATE SeedCursor;

	DBCC CHECKIDENT (Audit_Trail_Master, RESEED, 0);
	DBCC CHECKIDENT (Audit_Trail_SqlBackup, RESEED, 0);
	DBCC CHECKIDENT (Audit_Trial_Login, RESEED, 0);
	DBCC CHECKIDENT (Audit_Trail_SendMail, RESEED, 0);
	DBCC CHECKIDENT (Action_Item, RESEED, 0);
	DBCC CHECKIDENT (Alert_Master, RESEED, 0);
	DBCC CHECKIDENT (Minutes, RESEED, 0);
	DBCC CHECKIDENT (Agenda, RESEED, 0);
	DBCC CHECKIDENT (Meeting, RESEED, 0);
	DBCC CHECKIDENT (Committee, RESEED, 0);
	DBCC CHECKIDENT (Member, RESEED, 0);
	DBCC CHECKIDENT (Member_Type, RESEED, 0);
	DBCC CHECKIDENT (Decision_Type, RESEED, 0);
	DBCC CHECKIDENT (Users, RESEED, 0);
	DBCC CHECKIDENT (Department, RESEED, 0);
	DBCC CHECKIDENT (Designation, RESEED, 0);
	DBCC CHECKIDENT (Subject_Type, RESEED, 0);
	DBCC CHECKIDENT (Roles, RESEED, 0);

	---------------------------------------------------------------------------
	-- 3. The mail settings: one row with the safe default, so a reset database sends no real mail
	--    (SmtpDefault-Step30). Before the default rows: a failure in them rolls this back too.
	---------------------------------------------------------------------------
	EXEC dbo.spr_sys_SetSmtpDefault @ConfirmDatabaseName = @DbName, @ReturnRow = 0,
	     @Result = @SmtpResult OUTPUT, @Reason = @SmtpReason OUTPUT;

	IF (ISNULL(@SmtpResult, 0) <> 1)
		THROW 50030, 'Reset Database: the mail settings could not be set to the default (spr_sys_SetSmtpDefault).', 1;

	---------------------------------------------------------------------------
	-- 4. The default rows
	---------------------------------------------------------------------------
INSERT INTO [SysCodeSetting]
([SysCodeId], [MainCode],[SubCode],[DisplayName],[Remarks],[DisplayOrder],[IsActive])
SELECT 1, 'Status', '1', 'Active', 'Status', 1, 1
UNION ALL
SELECT 2, 'Status', '0', 'InActive', 'Status', 2, 1
UNION ALL
SELECT 3, 'Sex', '1', 'Male', 'Sex', 1, 1
UNION ALL
SELECT 4, 'Sex', '0', 'Female', 'Sex', 2, 1;

INSERT INTO [Agenda_Status]
([AgendaStatusCode],[AgendaStatusName])
SELECT 'AC', 'Agenda Creation'
UNION ALL
SELECT 'AMA', 'Manager Approved'
UNION ALL
SELECT 'ACA', 'Controller Approved'
UNION ALL
SELECT 'AMR', 'Manager Rejected'
UNION ALL
SELECT 'ACR', 'Controller Rejected'
UNION ALL
SELECT 'AF', 'Finalized';


INSERT INTO [Alert_Type]
([AlertTypeCode],[AlertTypeName],[AlertTypeDescription],[OrderNo],[StatusId],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'CC', 'Creation', 'Committee Creation', 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'MC', 'Creation', 'Meeting Creation', 2, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'AC', 'Creation', 'Agenda Creation', 3, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'AMA', 'Manager Approved', 'Agenda Manager Approved', 4, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'ACA', 'Controller Approved', 'Agenda Controller Approved', 5, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'AMR', 'Manager Rejected', 'Agenda Manager Rejected', 6, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'ACR', 'Controller Rejected', 'Agenda Controller Rejected', 7, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'AF', 'Finalized', 'Agenda Finalized', 8, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'MF', 'Finalized', 'Minutes Finalized', 9, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'MU', 'Updated', 'Meeting Updated', 10, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'CU', 'Updated', 'Committee Updated', 11, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'AMN', 'New item by another Manager', 'Agenda entered by another Manager of the department', 12, 1, GETDATE(), 1, GETDATE(), 1;   -- ManagerNewItem-Step59

INSERT INTO [Member_Type]
([MemberTypeCode],[MemberTypeName],[StatusId],[IsDelete],[MemberScope],[DisplayOrder],[IsReserved],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'Member', 'Member', 1, 1, 'C', 1, 0, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'Invitee', 'Invitee', 1, 1, 'M', 2, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'InAttendance', 'In Attendance', 1, 1, 'M', 3, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'Chairman', 'Chairman', 1, 1, 'C', 4, 0, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'MD', 'Managing Director', 1, 1, 'C', 5, 0, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'Special Invitee', 'Special Invitee', 1, 1, 'M', 6, 1, GETDATE(), 1, GETDATE(), 1;

INSERT INTO [Decision_Type]
([DecisionTypeCode],[DecisionTypeName],[StatusId],[IsDelete],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'DT001', 'Followup', 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DT002', 'Pending', 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DT003', 'Sanctioned', 1, 1, GETDATE(), 1, GETDATE(), 1;

INSERT INTO [Subject_Type]
([SubjectTypeCode],[SubjectTypeName],[OrderNo],[StatusId],[IsDelete],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'ST001', 'Ratification', 1, 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'ST002', 'Information', 2, 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'ST003', 'Sanction', 3, 1, 1, GETDATE(), 1, GETDATE(), 1;


INSERT INTO [Department]
([DepartmentCode],[DepartmentName],[OrderNo],[StatusId],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'D001', 'Admin', 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'D002', 'Secretarial', 2, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'D003', 'HRD', 3, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'D004', 'Credit', 4, 1, GETDATE(), 1, GETDATE(), 1;

INSERT INTO [Designation]
([DesignationCode],[DesignationName],[StatusId],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'DESIGN001', 'Administrator', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN002', 'Company Secretary', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN003', 'Chairman', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN004', 'Director', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN005', 'Manager', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN006', 'Assistant Manager', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN007', 'General Manager', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN008', 'Assistant General Manager', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN009', 'Deputy General Manager', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN010', 'Managing Director', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN011', 'Executive Director', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'DESIGN012', 'Chief Operating Officer', 1, GETDATE(), 1, GETDATE(), 1;

INSERT INTO [Roles]
([RoleCode],[RoleName],[RoleDescription],[OrderNo],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'admin', 'Admin', 'Administrator', 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'controller', 'Controller', 'Controller', 2, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'manager', 'Manager', 'Manager', 3, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'user', 'User', 'User', 4, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'mgmt', 'Management', 'Management', 5, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'md_sect', 'MD Secretariat', 'MD Secretariat', 6, GETDATE(), 1, GETDATE(), 1;


-- FK#5-ManagerId-NULL: no manager is stored as NULL, never 0
INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
SELECT 'admin', 1, 1, NULL, 1, '', 'admin', '100000.gURba0Xwa3iXhBwkFEi/hA==.yxFedi3Cfs3FLcDlU7oWXp94eY15AGoU4AN+c3tf8j0=', 1, GETDATE(), 1, GETDATE(), 1, 1
UNION ALL
SELECT 'Controller', 2, 3, NULL, 2, 'con@example.invalid', 'secuser', '100000.QcDvazIat4fcHJw+tivVTg==.dLQDFP7A1cYcAcaYsIvwlXFsZv8lAYDJIVqwDUWNBJ8=', 1, GETDATE(), 1, GETDATE(), 1, 0
UNION ALL
SELECT 'Manager', 4, 4, NULL, 3, 'mgr@example.invalid', 'credmanager', '100000.pJ5r7xUvCSnGHp+32dpp4w==.ity6i4nc8MrUUoy2nnHfxy17AZp61+bNYkvs1gYQLhI=', 1, GETDATE(), 1, GETDATE(), 1, 0
UNION ALL
SELECT 'User', 4, 5, 3, 4, 'usr@example.invalid', 'creduser', '100000.UfrmZn5v9zOs6DlxPdFy9Q==.qHS0QM1qZuYJfnITWbrNUucDryAyVLNz1HdnnDcxLbc=', 1, GETDATE(), 1, GETDATE(), 1, 0;

-- UserHistory-Step39: one open role row and one open home department row per seed user
INSERT INTO [User_Role] ([UserId], [RoleId], [EffectiveFrom], [CreatedOn], [CreatedBy])
SELECT u.UserId, u.RoleId, CAST(GETDATE() AS DATE), GETDATE(), 1 FROM Users u;

INSERT INTO [User_Department] ([UserId], [DepartmentId], [IsHome], [EffectiveFrom], [CreatedOn], [CreatedBy])
SELECT u.UserId, u.DepartmentId, 1, CAST(GETDATE() AS DATE), GETDATE(), 1 FROM Users u;


INSERT INTO [Committee]
([CommitteeCode],[CommitteeName],[Board],[IncorporationDate],[StatusId],[IsDelete],
	[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'C01', 'Board of Directors',1, GETDATE(), 1, 1, GETDATE(), 1, GETDATE(), 1
UNION ALL
SELECT 'C02', 'Audit Committee',0, GETDATE(), 1, 0, GETDATE(), 1, GETDATE(), 1;

	---------------------------------------------------------------------------
	-- 5. Who reset the database (by user 1: the acting user no longer exists)
	---------------------------------------------------------------------------
	INSERT INTO [Audit_Trail_Master]
	   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
	VALUES
		('UP', 'Database', 'Database', CAST(LEFT(DB_NAME(), 23) AS VARCHAR(23)), 'Reset', '',
		 'Reset by ' + ISNULL(@ActingLogin, ''), 1, GETDATE());

	COMMIT TRANSACTION;
	SET @Result = 1;
	END TRY
	BEGIN CATCH
		IF (XACT_STATE() <> 0)
			ROLLBACK TRANSACTION;

		-- Put every counter back: a counter that was used gets its saved value; one that was never used and
		-- is used now goes back to its seed (the same rule as BMMS-Test-ResetDatabase.sql)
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
				-- Best effort: a counter that cannot be set back must not hide the error that is re-raised below
				BEGIN TRY
					EXEC sp_executesql @Sql;
				END TRY
				BEGIN CATCH
				END CATCH
			END

			FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
		END

		CLOSE IdentCursor;
		DEALLOCATE IdentCursor;

		THROW;
	END CATCH
END

SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO


-- ManagerNewItem-Step59 (step UD1d): the Bcc of the "has been Created" mail of a Manager's new item (with his Reporting Person,
-- added by the page): the active Controllers other than the system account, with an address, each once. Read with the acting
-- user: Reason 8 when missing or inactive, Reason 4 for a role other than Manager or the system account; a refused call returns
-- no rows. Writes nothing.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetManagerItemCreationMailId]
@ActingUserId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @ActingRole VARCHAR(50);
DECLARE @ActingSystem INT;
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SELECT @ActingRole = r.RoleCode, @ActingSystem = u.IsSystem
	FROM Users u LEFT JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	IF (@ActingSystem IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingSystem <> 0 OR ISNULL(@ActingRole, '') <> 'manager')
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT u.EmailId
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE @Result = 1
	  AND r.RoleCode = 'controller'
	  AND u.AccountStatus = 1 AND u.IsSystem = 0
	  AND LTRIM(RTRIM(ISNULL(u.EmailId, ''))) <> ''
	GROUP BY u.UserId, u.EmailId
	ORDER BY u.UserId;
END
GO

-- R6 clean-up (ManagerNewItem-Step59): a Manager's new item is an item at AMA whose alert is AMA and whose creator held the
-- Manager role on the day he entered it (fn_UserRoleOn, step 56; a comment edit by another Manager does not change that).
-- Re-running it changes nothing.
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @Today DATE = CAST(GETDATE() AS DATE);
DECLARE @Deleted INT;
DECLARE @Converted INT;
DECLARE @PastLeft INT;
DECLARE @NoRow INT;

-- R2: the creator's own unhandled rows
DELETE m
FROM dbo.Alert_User_Map m
INNER JOIN dbo.Alert_Master am ON am.AlertId = m.AlertId AND am.SourceType = 'Agenda' AND am.AlertTypeCode = 'AMA'
INNER JOIN dbo.Agenda a ON a.AgendaId = am.SourceTypeId AND a.AgendaStatusCode = 'AMA'
                 AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(a.CreatedOn AS DATE)) ro WHERE ro.UserId = a.CreatedBy AND ro.RoleCode = 'manager')
WHERE m.UserId = a.CreatedBy AND m.HandledReason IS NULL;
SET @Deleted = @@ROWCOUNT;

-- R1: the other Managers' unmarked rows on an open agenda whose meeting date has not passed
UPDATE m SET RowAlertTypeCode = 'AMN', ReadStatus = 0
FROM dbo.Alert_User_Map m
INNER JOIN dbo.Alert_Master am ON am.AlertId = m.AlertId AND am.SourceType = 'Agenda' AND am.AlertTypeCode = 'AMA'
INNER JOIN dbo.Agenda a ON a.AgendaId = am.SourceTypeId AND a.AgendaStatusCode = 'AMA'
                 AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(a.CreatedOn AS DATE)) ro WHERE ro.UserId = a.CreatedBy AND ro.RoleCode = 'manager')
INNER JOIN dbo.Meeting mt ON mt.MeetingId = a.MeetingId
WHERE m.UserId <> a.CreatedBy AND m.HandledReason IS NULL AND m.RowAlertTypeCode IS NULL
  AND ISNULL(mt.AgendaStatus, 'Open') = 'Open'
  AND (mt.MeetingDate IS NULL OR CAST(mt.MeetingDate AS DATE) >= @Today)
  AND EXISTS (SELECT 1 FROM dbo.fn_DepartmentManagers(a.DepartmentId) dm WHERE dm.UserId = m.UserId);
SET @Converted = @@ROWCOUNT;

-- Reported only: the other Managers' unmarked rows of past or finalised meetings (left), and the Managers of an open item without a row
SET @PastLeft = (SELECT COUNT(*)
                 FROM dbo.Alert_User_Map m
                 INNER JOIN dbo.Alert_Master am ON am.AlertId = m.AlertId AND am.SourceType = 'Agenda' AND am.AlertTypeCode = 'AMA'
                 INNER JOIN dbo.Agenda a ON a.AgendaId = am.SourceTypeId AND a.AgendaStatusCode = 'AMA'
                 AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(a.CreatedOn AS DATE)) ro WHERE ro.UserId = a.CreatedBy AND ro.RoleCode = 'manager')
                 LEFT JOIN dbo.Meeting mt ON mt.MeetingId = a.MeetingId
                 WHERE m.UserId <> a.CreatedBy AND m.HandledReason IS NULL AND m.RowAlertTypeCode IS NULL
                   AND NOT (mt.MeetingId IS NOT NULL AND ISNULL(mt.AgendaStatus, 'Open') = 'Open'
                            AND (mt.MeetingDate IS NULL OR CAST(mt.MeetingDate AS DATE) >= @Today))
                   AND EXISTS (SELECT 1 FROM dbo.fn_DepartmentManagers(a.DepartmentId) dm WHERE dm.UserId = m.UserId));
SET @NoRow = (SELECT COUNT(*)
              FROM dbo.Alert_Master am
              INNER JOIN dbo.Agenda a ON a.AgendaId = am.SourceTypeId AND a.AgendaStatusCode = 'AMA'
                 AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(a.CreatedOn AS DATE)) ro WHERE ro.UserId = a.CreatedBy AND ro.RoleCode = 'manager')
              INNER JOIN dbo.Meeting mt ON mt.MeetingId = a.MeetingId
              CROSS APPLY dbo.fn_DepartmentManagers(a.DepartmentId) dm
              WHERE am.SourceType = 'Agenda' AND am.AlertTypeCode = 'AMA'
                AND dm.UserId <> a.CreatedBy
                AND ISNULL(mt.AgendaStatus, 'Open') = 'Open'
                AND (mt.MeetingDate IS NULL OR CAST(mt.MeetingDate AS DATE) >= @Today)
                AND NOT EXISTS (SELECT 1 FROM dbo.Alert_User_Map x WHERE x.AlertId = am.AlertId AND x.UserId = dm.UserId));

COMMIT TRANSACTION;

PRINT 'Clean-up: ' + CAST(@Deleted AS VARCHAR(12)) + ' row(s) of the creator deleted; '
    + CAST(@Converted AS VARCHAR(12)) + ' row(s) of other Managers made AMN (unread); '
    + CAST(@PastLeft AS VARCHAR(12)) + ' row(s) of past or finalised meetings left; '
    + CAST(@NoRow AS VARCHAR(12)) + ' Manager(s) of an open item without a row (reported, nothing added).';
GO

IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgendaByManager')), '') LIKE '%ManagerNewItem-Step59%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgendaByController')), '') LIKE '%ManagerNewItem-Step59%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.fn_DashboardAlerts')), '') LIKE '%ManagerNewItem-Step59%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '') LIKE '%ManagerNewItem-Step59%'
    AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetManagerItemCreationMailId')), '') LIKE '%ManagerNewItem-Step59%'
    AND COL_LENGTH('dbo.Alert_User_Map', 'RowAlertTypeCode') IS NOT NULL
    AND OBJECT_ID('dbo.FK_Alert_User_Map_RowAlertType', 'F') IS NOT NULL
    AND OBJECT_ID('dbo.CK_Alert_User_Map_RowAlertTypeCode', 'C') IS NOT NULL
    AND EXISTS (SELECT 1 FROM dbo.Alert_Type WHERE AlertTypeCode = 'AMN'))
    PRINT 'Step 59 installed: the alert type AMN, Alert_User_Map.RowAlertTypeCode, spr_AddEditAgendaByManager, spr_AddEditAgendaByController, fn_DashboardAlerts, spr_sys_ResetDatabase and spr_GetManagerItemCreationMailId (ManagerNewItem-Step59).';
ELSE
    RAISERROR('Step 59 is not complete: an object lacks the marker ManagerNewItem-Step59, or the column, its check or key, or the alert type AMN is missing. Read the messages above and run the script again.', 16, 1);
GO

SET NOEXEC OFF;
GO

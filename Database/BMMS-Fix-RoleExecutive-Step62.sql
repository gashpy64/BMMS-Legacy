/* ============================================================================
   BMMS - The role MD Secretariat is named Executive, role code executive
   (step 62, step RN1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner decision 2026-12-04 (requirement RN1, plan approved): the role
   of RoleId 6 is renamed everywhere a person sees it, and its internal role
   code too. RoleId stays 6. The rights of the role do not change: Executive
   has exactly the rights MD Secretariat had.

   Rules
     R1 Roles, RoleId 6: RoleCode 'executive' (was 'md_sect'), RoleName and
        RoleDescription 'Executive' (were 'MD Secretariat'). OrderNo stays 6.
        UpdatedOn is the time of the install; UpdatedBy is the protected
        system account (the first user with IsSystem = 1, the method of
        steps 20 and 53; no user id is hard-wired). One Audit_Trail_Master
        row ('UP', table Roles, key RoleId 6, by the system account) for
        each of the three values that changes.
     R2 Seven objects are replaced. Each new text is the text its last step
        installed, with only these changes: the role code 'md_sect' becomes
        'executive', the role name becomes Executive (in code and in
        comments), the reset's sixth seed login becomes executive, and one
        marker line is added. Every earlier marker is kept.
     R3 The seeded login of step 61 is renamed only while it is exactly as
        the reset left it: UserId 6, RoleId 6, login mdsect, user name
        "MD Secretariat", letter for letter (a login MDSECT or a user name
        in other capitals is a client's change, not the seed), and no other
        user, in any capitals, has the login executive. It
        becomes login executive, user name "Executive"; its mail becomes
        executive@example.invalid only while it is still
        mdsect@example.invalid. The password is not touched (each hash has
        its own salt; the login is not part of it). Every other user row is
        left alone: names and logins a client typed are never renamed.
        One Audit_Trail_Master row ('UP', table Users, key UserId 6, by the
        system account) for each of LoginName, UserName and EmailId that
        changes. A re-run that changes nothing writes no audit row.
     R4 History is not rewritten: Governance_Change_Log, the audit rows
        written before and the log files keep the old name and the old code.

   Objects (marker RoleExecutive-Step62)
     spr_GetDashboardMeetings     REPLACED (step 45 text: the role code in
                                  three places; comments)
     spr_GetFollowupList          REPLACED (step 49 text: the role code)
     spr_sys_ResetDatabase        REPLACED (step 61 text: the Roles seed and
                                  the sixth seed login; comments)
     spr_GetDashboardSummary      REPLACED (step 45 text: a comment only)
     spr_GetDashboardActionItems  REPLACED (step 48 text: a comment only)
     spr_OpenDashboardActionItem  REPLACED (step 48 text: a comment only)
     fn_DashboardActionItemScope  REPLACED (step 48 text: a comment only)
   Data: the Roles row of RoleId 6 (R1); the seeded login (R3).

   Install it together with the RN1 build, in one maintenance window (the
   site stopped with app_offline.htm): the build before RN1 does not know
   the code executive and the RN1 build does not know md_sect. Either mix
   gives the Executive role less access, never more, until both are in
   place. A user who is signed in while the step is installed holds the old
   code in the session: the next click ends the session (the session check
   of step 51) and the sign-in page says "Your access has changed. Please
   sign in again."

   Order: installed after step 61; it needs the markers of the steps that
   last replaced the seven objects (42 to 45, 47 to 49, 18 to 61 for the
   reset) and stops otherwise, changing nothing. Re-running an earlier step
   that replaces one of the seven objects brings back the old role code for
   that object: step 62 reads Partly; run step 62 again.

   Safe to re-run. BMMS-Rollback-RoleExecutive-Step62.sql puts back the
   seven texts letter for letter and the old Roles values.
   EXECUTE permission: the script grants nothing (CREATE OR ALTER keeps the
   permissions an object already has).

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
DECLARE @Missing NVARCHAR(2000) = N'';

SELECT @Missing = @Missing + m.Obj + N' (' + m.Marker + N') '
FROM (VALUES ('spr_GetDashboardMeetings', 'DashboardMeetings-Step42'), ('spr_GetDashboardMeetings', 'AgendaWaitingFor-Step44'),
             ('spr_GetDashboardMeetings', 'DashboardSummary-Step45'),
             ('spr_GetFollowupList', 'FollowupFinal-Step47'), ('spr_GetFollowupList', 'FollowupReports-Step49'),
             ('spr_sys_ResetDatabase', 'FK#5-ManagerId-NULL'), ('spr_sys_ResetDatabase', 'SystemAccount3-Step18'),
             ('spr_sys_ResetDatabase', 'MemberTypes-Step21'), ('spr_sys_ResetDatabase', 'ResetSafe-Step29'),
             ('spr_sys_ResetDatabase', 'DefaultPassword-Step29'), ('spr_sys_ResetDatabase', 'SmtpDefault-Step30'),
             ('spr_sys_ResetDatabase', 'UserHistory-Step39'), ('spr_sys_ResetDatabase', 'GovernanceLog-Step56'),
             ('spr_sys_ResetDatabase', 'ManagerNewItem-Step59'), ('spr_sys_ResetDatabase', 'DefaultLogins-Step61'),
             ('spr_GetDashboardSummary', 'DashboardSummary-Step45'),
             ('spr_GetDashboardActionItems', 'DashboardAlerts-Step43'), ('spr_GetDashboardActionItems', 'DashboardSummary-Step45'),
             ('spr_GetDashboardActionItems', 'DashboardFollowupFinal-Step48'),
             ('spr_OpenDashboardActionItem', 'DashboardAlerts-Step43'), ('spr_OpenDashboardActionItem', 'DashboardFollowupFinal-Step48'),
             ('fn_DashboardActionItemScope', 'DashboardFollowupFinal-Step48')) m(Obj, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + m.Obj)), '') NOT LIKE '%' + m.Marker + '%';

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Missing <> N'')
BEGIN
    RAISERROR('A step before step 62 is not installed in "%s", or an earlier step was re-run: these objects lack these markers: %s. The steps are installed in order (BMMS-Check-InstalledSteps.sql shows which steps are installed; step 61 is needed). Nothing was changed.', 16, 1, @CurrentDatabase, @Missing);
    SET NOEXEC ON;
END
ELSE IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleId = 6 AND RoleCode IN ('md_sect', 'executive'))
BEGIN
    RAISERROR('In "%s" the role with RoleId 6 is missing or has a code other than md_sect or executive. Step 62 renames only that role; check the Roles table. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF EXISTS (SELECT 1 FROM dbo.Roles WHERE RoleId <> 6 AND (RoleCode = 'executive' OR RoleName = 'Executive'))
BEGIN
    RAISERROR('In "%s" another role (not RoleId 6) already has the code executive or the name Executive. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE IsSystem = 1)
BEGIN
    RAISERROR('In "%s" no user is the protected system account (Users.IsSystem = 1); step 18 is needed for the UpdatedBy of the Roles row. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-- Dashboard meeting list (DashboardMeetings-Step42, step UN6b), for all six roles. The role and the departments come
-- from the database (the acting user id); the two filters are checked against them:
--   @CommitteeId   0: every committee; otherwise it must exist (any role), else Reason 4
--   @DepartmentId  0: all of a Manager's or a User's departments; otherwise it must be one of them (Manager and User
--                  only), else Reason 4
-- Reason 8: acting user missing or inactive; Reason 4: a role outside the six or a filter outside the scope; then
-- no rows. Rows: every scheduled meeting (no cap), then the last 10 completed meetings for EVERY role (for a Manager
-- and a User only completed meetings with an item of the chosen department(s)). Statistics (fn_AgendaStatusGroup,
-- Pending = AC + AMA) for the Controller, Management, the Manager and the User (for the last two over the chosen
-- department(s) only); NULL and @StatisticsShown 0 for Executive and Admin.
-- AgendaWaitingFor-Step44 (step UN6c2a): the column WaitingForMe (last) and the output @WaitingShown (last): for a
-- Controller and a Manager the number of items of a SCHEDULED meeting that wait for this person's approval
-- (fn_AgendaWaitingFor, IsWaiting; for a Manager within the chosen department); NULL on completed meetings and for
-- every other role (@WaitingShown 0). Everything else is unchanged.
-- DashboardSummary-Step45 (step UN6c2b): @CommitteeId must be 0 or an ACTIVE committee (fn_DashboardCommitteeFilter;
-- an inactive or unknown one: Reason 4), and the Executive gets the statistics as well (StatisticsShown 1,
-- read-only, as Management; still no WaitingForMe). Only the Admin has no statistics now. Everything else is unchanged.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetDashboardMeetings]
@ActingUserId INT = NULL,
@CommitteeId INT = 0,
@DepartmentId INT = 0,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT,
@StatisticsShown INT = NULL OUTPUT,
@ActingRoleCode VARCHAR(50) = NULL OUTPUT,
@WaitingShown INT = NULL OUTPUT
AS
DECLARE @ActingRole VARCHAR(50);
DECLARE @Today DATE;
DECLARE @DeptScoped INT;
DECLARE @Dept TABLE (DepartmentId INT PRIMARY KEY);
DECLARE @List TABLE (MeetingId INT PRIMARY KEY, ListCode CHAR(1));
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @StatisticsShown = 0;
	SET @WaitingShown = 0;
	SET @ActingRoleCode = NULL;
	SET @Today = CAST(GETDATE() AS DATE);
	SET @CommitteeId = ISNULL(@CommitteeId, 0);
	SET @DepartmentId = ISNULL(@DepartmentId, 0);

	SET @ActingRole = (SELECT r.RoleCode FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
	                   WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1);
	SET @DeptScoped = CASE WHEN @ActingRole IN ('manager', 'user') THEN 1 ELSE 0 END;

	IF (@ActingRole IS NULL)
		SET @Reason = 8;
	ELSE IF (@ActingRole NOT IN ('admin', 'controller', 'manager', 'user', 'mgmt', 'executive'))
		SET @Reason = 4;
	ELSE IF NOT EXISTS (SELECT 1 FROM dbo.fn_DashboardCommitteeFilter(@CommitteeId) cf WHERE cf.Allowed = 1)
		SET @Reason = 4;
	ELSE IF (@DepartmentId < 0
	         OR (@DepartmentId > 0 AND @DeptScoped = 0)
	         OR (@DepartmentId > 0 AND NOT EXISTS (SELECT 1 FROM dbo.fn_UserDepartmentScope(@ActingUserId, @Today) s
	                                               WHERE s.DepartmentId = @DepartmentId)))
		SET @Reason = 4;
	ELSE
	BEGIN
		SET @Result = 1;
		SET @StatisticsShown = CASE WHEN @ActingRole IN ('controller', 'mgmt', 'executive', 'manager', 'user') THEN 1 ELSE 0 END;
		SET @WaitingShown = CASE WHEN @ActingRole IN ('controller', 'manager') THEN 1 ELSE 0 END;
	END

	-- The role of an active user is returned even when a filter is refused (the page words its message by it)
	IF (@ActingRole IN ('admin', 'controller', 'manager', 'user', 'mgmt', 'executive'))
		SET @ActingRoleCode = @ActingRole;

	IF (@Result = 1 AND @DeptScoped = 1)
		INSERT INTO @Dept (DepartmentId)
		SELECT s.DepartmentId FROM dbo.fn_UserDepartmentScope(@ActingUserId, @Today) s
		WHERE @DepartmentId = 0 OR s.DepartmentId = @DepartmentId;

	-- Scheduled: every one (no cap)
	INSERT INTO @List (MeetingId, ListCode)
	SELECT m.MeetingId, 'S'
	FROM Meeting m
	INNER JOIN Committee c ON c.CommitteeId = m.CommitteeId
	INNER JOIN dbo.fn_MeetingDashboardState(@Today) st ON st.MeetingId = m.MeetingId
	WHERE @Result = 1
	AND st.IsScheduled = 1
	AND (@CommitteeId = 0 OR m.CommitteeId = @CommitteeId);

	-- Completed: the last 10, for every role
	INSERT INTO @List (MeetingId, ListCode)
	SELECT TOP (10) m.MeetingId, 'C'
	FROM Meeting m
	INNER JOIN Committee c ON c.CommitteeId = m.CommitteeId
	INNER JOIN dbo.fn_MeetingDashboardState(@Today) st ON st.MeetingId = m.MeetingId
	WHERE @Result = 1
	AND st.IsScheduled = 0
	AND (@CommitteeId = 0 OR m.CommitteeId = @CommitteeId)
	AND (@DeptScoped = 0
	     OR EXISTS (SELECT 1 FROM Agenda a INNER JOIN @Dept d ON d.DepartmentId = a.DepartmentId
	                WHERE a.MeetingId = m.MeetingId))
	ORDER BY m.MeetingDate DESC, m.MeetingTime DESC, m.MeetingId DESC;

	SELECT
	m.MeetingId,
	m.CommitteeId,
	c.CommitteeCode,
	c.CommitteeName,
	m.MeetingNo,
	m.MeetingDate,
	m.MeetingTime,
	m.AgendaSubmissionDate,
	l.ListCode,
	st.StateCode,
	st.StateLabel,
	CAST(CASE WHEN @StatisticsShown = 1 THEN ISNULL(g.Items, 0) END AS INT) AS Items,
	CAST(CASE WHEN @StatisticsShown = 1 THEN ISNULL(g.Approved, 0) END AS INT) AS Approved,
	CAST(CASE WHEN @StatisticsShown = 1 THEN ISNULL(g.Rejected, 0) END AS INT) AS Rejected,
	CAST(CASE WHEN @StatisticsShown = 1 THEN ISNULL(g.Pending, 0) END AS INT) AS Pending,
	CAST(CASE WHEN @WaitingShown = 1 AND l.ListCode = 'S' THEN ISNULL(w.Waiting, 0) END AS INT) AS WaitingForMe
	FROM @List l
	INNER JOIN Meeting m ON m.MeetingId = l.MeetingId
	INNER JOIN Committee c ON c.CommitteeId = m.CommitteeId
	INNER JOIN dbo.fn_MeetingDashboardState(@Today) st ON st.MeetingId = m.MeetingId
	LEFT JOIN (SELECT ag.MeetingId,
	                  COUNT(*) AS Items,
	                  SUM(CASE WHEN ag.StatusGroup = 'approved' THEN 1 ELSE 0 END) AS Approved,
	                  SUM(CASE WHEN ag.StatusGroup = 'rejected' THEN 1 ELSE 0 END) AS Rejected,
	                  SUM(CASE WHEN ag.StatusGroup = 'in progress' THEN 1 ELSE 0 END) AS Pending
	           FROM dbo.fn_AgendaStatusGroup() ag
	           INNER JOIN @List gl ON gl.MeetingId = ag.MeetingId
	           WHERE @StatisticsShown = 1
	           AND (@DeptScoped = 0 OR ag.DepartmentId IN (SELECT DepartmentId FROM @Dept))
	           GROUP BY ag.MeetingId) g ON g.MeetingId = m.MeetingId
	LEFT JOIN (SELECT wf.MeetingId, COUNT(*) AS Waiting
	           FROM dbo.fn_AgendaWaitingFor(@ActingUserId, @Today) wf
	           WHERE @WaitingShown = 1
	           AND wf.IsWaiting = 1
	           AND (@DepartmentId = 0 OR wf.DepartmentId = @DepartmentId)
	           GROUP BY wf.MeetingId) w ON w.MeetingId = m.MeetingId
	ORDER BY
	CASE l.ListCode WHEN 'S' THEN 0 ELSE 1 END,
	CASE WHEN l.ListCode = 'S' THEN m.MeetingDate END ASC,
	CASE WHEN l.ListCode = 'S' THEN m.MeetingTime END ASC,
	CASE WHEN l.ListCode = 'S' THEN m.MeetingId END ASC,
	CASE WHEN l.ListCode = 'C' THEN m.MeetingDate END DESC,
	CASE WHEN l.ListCode = 'C' THEN m.MeetingTime END DESC,
	CASE WHEN l.ListCode = 'C' THEN m.MeetingId END DESC;
END
GO

-- Followup page, the list (FollowupFinal-Step47, step FU1). The View_Action_Item rows and the order of the query
-- BMMSBAL/ReportsMgr.cs GetFollowupReport builds (it stays for the Followup reports):
--   @CommitteeId > 0: that committee, and then
--       @MeetingNoSearch 0 with @MeetingId > 0: that meeting
--       @MeetingNoSearch 1: @FromMeetingId to @ToMeetingId
--   @DepartmentId > 0: that department
--   @ConfirmStatus >= 0: IsConfirmed = @ConfirmStatus
-- ORDER BY CommitteeId, MeetingId, DepartmentId, IsConfirmed, and ActionItemId for rows equal in those four (the
-- old query left their order to the server). Added: the latest history row of each item (StatusAction, StatusReason,
-- StatusOn) and the user who acted (StatusByName, StatusByLogin, StatusByActive). Only an active Controller or MD
-- Secretariat that is not the system account; Reason 12, 8 or 4 otherwise, and then no rows (one result set always).
-- FollowupReports-Step49 (step FU2b): AgendaNo before ActionItemId for rows equal in CommitteeId, MeetingId,
-- DepartmentId and IsConfirmed (owner decision RA-1). Nothing else changes.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetFollowupList]
@ActingUserId INT = NULL,
@CommitteeId INT = 0,
@MeetingNoSearch INT = 0,
@MeetingId INT = 0,
@FromMeetingId INT = 0,
@ToMeetingId INT = 0,
@DepartmentId INT = 0,
@ConfirmStatus INT = -1,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @RoleCode VARCHAR(50);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;

	SELECT @RoleCode = r.RoleCode
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	IF EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND IsSystem = 1)
		SET @Reason = 12;
	ELSE IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF (ISNULL(@RoleCode, '') NOT IN ('controller', 'executive'))
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT
	v.*,
	h.[Action] AS StatusAction,
	h.Reason AS StatusReason,
	h.ActedOn AS StatusOn,
	hu.UserName AS StatusByName,
	hu.LoginName AS StatusByLogin,
	hu.AccountStatus AS StatusByActive
	FROM View_Action_Item v
	OUTER APPLY (SELECT TOP 1 sh.[Action], sh.Reason, sh.ActedOn, sh.ActedBy
	             FROM Action_Item_Status_History sh
	             WHERE sh.ActionItemId = v.ActionItemId
	             ORDER BY sh.StatusHistoryId DESC) h
	LEFT JOIN Users hu ON hu.UserId = h.ActedBy
	WHERE @Result = 1
	AND (@CommitteeId <= 0
	     OR (v.CommitteeId = @CommitteeId
	         AND (@MeetingNoSearch <> 0 OR @MeetingId <= 0 OR v.MeetingId = @MeetingId)
	         AND (@MeetingNoSearch <> 1 OR v.MeetingId BETWEEN @FromMeetingId AND @ToMeetingId)))
	AND (@DepartmentId <= 0 OR v.DepartmentId = @DepartmentId)
	AND (@ConfirmStatus < 0 OR v.IsConfirmed = @ConfirmStatus)
	ORDER BY v.CommitteeId, v.MeetingId, v.DepartmentId, v.IsConfirmed, v.AgendaNo, v.ActionItemId;
END
GO


-------------------------------------------------------------------------------
-- Reset Database (DefaultLogins-Step61), the step 59 text with one default login per role
-------------------------------------------------------------------------------
-- Reset Database: wipes all data and seeds the defaults. The "admin" user is seeded as the protected
-- system account (IsSystem = 1), the other seed users with IsSystem = 0; the seed e-mail addresses are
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
-- DefaultLogins-Step61 (step RD1): six seed users, one per role, UserId 1 to 6: the system account (Admin), the
-- Controller (UserId 2), the Manager, the User (Reporting Person: the Manager), Management and Executive; one
-- department, D001 Admin, the home department of all six (the Manager is a Manager of it); one committee, C01 Board of
-- Directors. The other seed rows are unchanged. A failure is raised again with RAISERROR (error 50000, the text names
-- the original error number and message) (house rule, compatibility level 100).
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive; the Roles seed and the sixth seed login (executive, user name Executive) follow. Nothing else changes.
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
DECLARE @ErrNumber INT;            -- DefaultLogins-Step61: the error raised again after the rollback
DECLARE @ErrText NVARCHAR(2048);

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
		RAISERROR('Reset Database: the mail settings could not be set to the default (spr_sys_SetSmtpDefault).', 16, 1);   -- DefaultLogins-Step61 (error 50030 before)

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
SELECT 'D001', 'Admin', 1, 1, GETDATE(), 1, GETDATE(), 1;   -- DefaultLogins-Step61: the one default department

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
SELECT 'executive', 'Executive', 'Executive', 6, GETDATE(), 1, GETDATE(), 1;


-- FK#5-ManagerId-NULL: no manager is stored as NULL, never 0
-- DefaultLogins-Step61: one login per role, inserted one row at a time so that UserId 1 to 6 follow this order (the
-- Controller is UserId 2). Department 1 is D001 Admin; the designations are those of the Designation seed (1
-- Administrator, 2 Company Secretary, 5 Manager, 6 Assistant Manager, 10 Managing Director, 8 Assistant General
-- Manager); the roles are those of the Roles seed (1 admin to 6 executive). Each password is a hash of the default
-- password with its own salt.
INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
VALUES ('admin', 1, 1, NULL, 1, '', 'admin', '100000.gURba0Xwa3iXhBwkFEi/hA==.yxFedi3Cfs3FLcDlU7oWXp94eY15AGoU4AN+c3tf8j0=', 1, GETDATE(), 1, GETDATE(), 1, 1);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
VALUES ('Controller', 1, 2, NULL, 2, 'controller@example.invalid', 'controller', '100000.QcDvazIat4fcHJw+tivVTg==.dLQDFP7A1cYcAcaYsIvwlXFsZv8lAYDJIVqwDUWNBJ8=', 1, GETDATE(), 1, GETDATE(), 1, 0);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
VALUES ('Manager', 1, 5, NULL, 3, 'manager@example.invalid', 'manager', '100000.pJ5r7xUvCSnGHp+32dpp4w==.ity6i4nc8MrUUoy2nnHfxy17AZp61+bNYkvs1gYQLhI=', 1, GETDATE(), 1, GETDATE(), 1, 0);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
VALUES ('User', 1, 6, (SELECT u.UserId FROM [Users] u WHERE u.LoginName = 'manager'), 4, 'user@example.invalid', 'user', '100000.UfrmZn5v9zOs6DlxPdFy9Q==.qHS0QM1qZuYJfnITWbrNUucDryAyVLNz1HdnnDcxLbc=', 1, GETDATE(), 1, GETDATE(), 1, 0);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
VALUES ('Management', 1, 10, NULL, 5, 'management@example.invalid', 'management', '100000.ZAgTswwZ/PKcC/YsbYP44A==.vdTBmLhiQa1gUbJIce9l+otVWMeFzh30ZgKBMZQC7dY=', 1, GETDATE(), 1, GETDATE(), 1, 0);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem])
VALUES ('Executive', 1, 8, NULL, 6, 'executive@example.invalid', 'executive', '100000.ml5alHyS6e4UtnqkXtJf0Q==.GNtpN1QX4BKhsXBLWGyWFk8FhjMD4T7nk5rNy1n59Ts=', 1, GETDATE(), 1, GETDATE(), 1, 0);

-- UserHistory-Step39: one open role row and one open home department row per seed user
INSERT INTO [User_Role] ([UserId], [RoleId], [EffectiveFrom], [CreatedOn], [CreatedBy])
SELECT u.UserId, u.RoleId, CAST(GETDATE() AS DATE), GETDATE(), 1 FROM Users u;

INSERT INTO [User_Department] ([UserId], [DepartmentId], [IsHome], [EffectiveFrom], [CreatedOn], [CreatedBy])
SELECT u.UserId, u.DepartmentId, 1, CAST(GETDATE() AS DATE), GETDATE(), 1 FROM Users u;


INSERT INTO [Committee]
([CommitteeCode],[CommitteeName],[Board],[IncorporationDate],[StatusId],[IsDelete],
	[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy])
SELECT 'C01', 'Board of Directors',1, GETDATE(), 1, 1, GETDATE(), 1, GETDATE(), 1;   -- DefaultLogins-Step61: the Audit Committee is not seeded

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
		-- DefaultLogins-Step61: kept before the counters are put back (an error there must not replace it)
		SET @ErrNumber = ERROR_NUMBER();
		SET @ErrText = ERROR_MESSAGE();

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

		-- DefaultLogins-Step61 (RAISERROR, compatibility level 100): the caller gets error 50000 with the original number and message
		RAISERROR('Reset Database failed; nothing was changed (all rolled back): error %d: %s', 16, 1, @ErrNumber, @ErrText);
		RETURN;
	END CATCH
END

SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-- Dashboard summary cards (DashboardSummary-Step45, step UN6c2b): the items of SCHEDULED meetings (the rule of the
-- meeting list: fn_MeetingDashboardState.IsScheduled, a meeting dated today or later or without a date) that are in
-- progress (AC, AMA) and rejected (AMR, ACR), by the one definition fn_AgendaStatusGroup. The role and the departments
-- come from the database (the acting user id); the two filters are checked as in spr_GetDashboardMeetings:
--   @CommitteeId   0: every committee; otherwise an active committee (fn_DashboardCommitteeFilter), else Reason 4
--   @DepartmentId  0: all of a Manager's or a User's departments; otherwise one of them (Manager and User only),
--                  else Reason 4
-- Controller and Management: every department. Manager and User: the chosen department(s) (fn_UserDepartmentScope).
-- @InProgress and @Rejected are the totals of the columns In progress (Pending) and Rejected of the Scheduled list of
-- spr_GetDashboardMeetings for the same filters. Reason 12: the protected system account; Reason 8: acting user
-- missing, 0 or inactive; Reason 4: a role without the cards (Executive, Admin), a filter outside the scope. A
-- refused call leaves both counts NULL.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetDashboardSummary]
@ActingUserId INT = NULL,
@CommitteeId INT = 0,
@DepartmentId INT = 0,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT,
@InProgress INT = NULL OUTPUT,
@Rejected INT = NULL OUTPUT
AS
DECLARE @Today DATE;
DECLARE @RoleCode VARCHAR(50);
DECLARE @DeptScoped INT;
DECLARE @Dept TABLE (DepartmentId INT PRIMARY KEY);
BEGIN
	SET NOCOUNT ON;
	SET @Result = 0;
	SET @Reason = 0;
	SET @InProgress = NULL;
	SET @Rejected = NULL;
	SET @Today = CAST(GETDATE() AS DATE);
	SET @CommitteeId = ISNULL(@CommitteeId, 0);
	SET @DepartmentId = ISNULL(@DepartmentId, 0);

	SELECT @RoleCode = r.RoleCode
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	SET @DeptScoped = CASE WHEN @RoleCode IN ('manager', 'user') THEN 1 ELSE 0 END;

	IF EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND IsSystem = 1)
		SET @Reason = 12;
	ELSE IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF (ISNULL(@RoleCode, '') NOT IN ('controller', 'mgmt', 'manager', 'user'))
		SET @Reason = 4;
	ELSE IF NOT EXISTS (SELECT 1 FROM dbo.fn_DashboardCommitteeFilter(@CommitteeId) cf WHERE cf.Allowed = 1)
		SET @Reason = 4;
	ELSE IF (@DepartmentId < 0
	         OR (@DepartmentId > 0 AND @DeptScoped = 0)
	         OR (@DepartmentId > 0 AND NOT EXISTS (SELECT 1 FROM dbo.fn_UserDepartmentScope(@ActingUserId, @Today) s
	                                               WHERE s.DepartmentId = @DepartmentId)))
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	IF (@Result = 1)
	BEGIN
		IF (@DeptScoped = 1)
			INSERT INTO @Dept (DepartmentId)
			SELECT s.DepartmentId FROM dbo.fn_UserDepartmentScope(@ActingUserId, @Today) s
			WHERE @DepartmentId = 0 OR s.DepartmentId = @DepartmentId;

		SELECT
		@InProgress = ISNULL(SUM(CASE WHEN ag.StatusGroup = 'in progress' THEN 1 ELSE 0 END), 0),
		@Rejected = ISNULL(SUM(CASE WHEN ag.StatusGroup = 'rejected' THEN 1 ELSE 0 END), 0)
		FROM dbo.fn_AgendaStatusGroup() ag
		INNER JOIN Meeting m ON m.MeetingId = ag.MeetingId
		INNER JOIN Committee c ON c.CommitteeId = m.CommitteeId
		INNER JOIN dbo.fn_MeetingDashboardState(@Today) st ON st.MeetingId = m.MeetingId
		WHERE st.IsScheduled = 1
		AND (@CommitteeId = 0 OR m.CommitteeId = @CommitteeId)
		AND (@DeptScoped = 0 OR ag.DepartmentId IN (SELECT DepartmentId FROM @Dept));
	END
END
GO

-- Dashboard Action Items card (DashboardAlerts-Step43, step UN6c1): the rows of fn_DashboardActionItems for the
-- acting user, newest meeting first. Reason 8: acting user missing, 0 or inactive. Reason 4: a role without an
-- Action Items card (Executive, Admin; the page hides the card on this answer). A refused call returns the
-- same columns with no rows.
-- DashboardSummary-Step45 (step UN6c2b): two more parameters, last and optional, the filters at the top of the
-- Dashboard, checked as in spr_GetDashboardMeetings (Reason 4 after the role check):
--   @CommitteeId   0: every committee; otherwise an active committee (fn_DashboardCommitteeFilter)
--   @DepartmentId  0: no department filter; otherwise one of a Manager's or a User's departments
--                  (fn_UserDepartmentScope); any department for the Controller or Management is refused
-- The rows are those of fn_DashboardActionItems of the committee and the department chosen; with both 0 they are
-- the rows of step 43.
-- DashboardFollowupFinal-Step48 (step FU2a): the seven status columns after IsOverdue (IsReopened: the word
-- "Reopened" in the Due date column). Parameters, rows, order and Reasons are unchanged.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetDashboardActionItems]
@ActingUserId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT,
@CommitteeId INT = 0,
@DepartmentId INT = 0
AS
DECLARE @Today DATE;
DECLARE @RoleCode VARCHAR(50);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Today = CAST(GETDATE() AS DATE);
	SET @CommitteeId = ISNULL(@CommitteeId, 0);
	SET @DepartmentId = ISNULL(@DepartmentId, 0);

	SELECT @RoleCode = r.RoleCode
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF (ISNULL(@RoleCode, '') NOT IN ('controller', 'mgmt', 'manager', 'user'))
		SET @Reason = 4;
	ELSE IF NOT EXISTS (SELECT 1 FROM dbo.fn_DashboardCommitteeFilter(@CommitteeId) cf WHERE cf.Allowed = 1)
		SET @Reason = 4;
	ELSE IF (@DepartmentId < 0
	         OR (@DepartmentId > 0 AND @RoleCode NOT IN ('manager', 'user'))
	         OR (@DepartmentId > 0 AND NOT EXISTS (SELECT 1 FROM dbo.fn_UserDepartmentScope(@ActingUserId, @Today) s
	                                               WHERE s.DepartmentId = @DepartmentId)))
		SET @Reason = 4;
	ELSE
		SET @Result = 1;

	SELECT
	f.ActionItemId,
	f.MinutesId,
	f.ActionText,
	f.ActionStatus,
	f.AgendaId,
	f.DecisionTypeId,
	f.DueDate,
	f.AgendaNo,
	f.CommitteeId,
	f.MeetingId,
	f.DecisionTypeCode,
	f.DecisionTypeName,
	f.SubjectNo,
	f.DepartmentCode,
	f.DepartmentName,
	f.ActualResolution,
	f.CommitteeName,
	f.CommitteeCode,
	f.MeetingDate,
	f.MeetingTime,
	f.Venue,
	f.UserId,
	f.ReadStatus,
	f.DepartmentId,
	f.Directions,
	f.IsComplied,
	f.IsConfirmed,
	f.IsOverdue,
	f.IsReopened,
	f.StatusAction,
	f.StatusReason,
	f.StatusOn,
	f.StatusByName,
	f.StatusByLogin,
	f.StatusByActive
	FROM dbo.fn_DashboardActionItems(@ActingUserId, @Today) f
	WHERE @Result = 1
	AND (@CommitteeId = 0 OR f.CommitteeId = @CommitteeId)
	AND (@DepartmentId = 0 OR f.DepartmentId = @DepartmentId)
	ORDER BY f.MeetingDate DESC, f.AgendaNo, f.ActionItemId;
END
GO

-- Opening an action item from the Dashboard (DashboardAlerts-Step43, step UN6c1): it marks the acting user's own
-- read row (ActionItem_User_Map) as read and creates that row when the person has none (the check and the insert are
-- one statement under an update lock that is held, so two calls at once cannot create two rows; the table has no
-- unique index). Nothing of the action item itself is changed, so Management opens read-only. Returns the item's row
-- (the columns of the list). Reason 8: acting user missing, 0 or inactive.
-- DashboardFollowupFinal-Step48 (step FU2a): allowed for an item in the acting user's scope by
-- fn_DashboardActionItemScope, confirmed or not: a confirmed item (a stale row of the card, or a panel opened before
-- the confirm) is returned with IsConfirmed 1 and marked read, and the page opens it read-only. A read row created
-- for a confirmed item gets StatusId 0, as a Confirm writes for every row of the item. The row has the seven status
-- columns. Reason 4: a role without the card (Executive, Admin), an item outside the acting user's scope or
-- unknown; then no row is returned and nothing is written.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE OR ALTER PROCEDURE [dbo].[spr_OpenDashboardActionItem]
@ActingUserId INT = NULL,
@ActionItemId INT = NULL,
@Result INT = NULL OUTPUT,
@Reason INT = NULL OUTPUT
AS
DECLARE @Today DATE;
DECLARE @RoleCode VARCHAR(50);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Today = CAST(GETDATE() AS DATE);

	SELECT @RoleCode = r.RoleCode
	FROM Users u
	INNER JOIN Roles r ON r.RoleId = u.RoleId
	WHERE u.UserId = @ActingUserId AND u.AccountStatus = 1;

	IF NOT EXISTS (SELECT 1 FROM Users WHERE UserId = @ActingUserId AND AccountStatus = 1)
		SET @Reason = 8;
	ELSE IF (ISNULL(@RoleCode, '') NOT IN ('controller', 'mgmt', 'manager', 'user'))
		SET @Reason = 4;
	ELSE IF NOT EXISTS (SELECT 1 FROM dbo.fn_DashboardActionItemScope(@ActingUserId, @Today) f WHERE f.ActionItemId = @ActionItemId)
		SET @Reason = 4;
	ELSE
	BEGIN
		INSERT INTO ActionItem_User_Map (ActionItemId, UserId, ReadStatus, StatusId)
		SELECT @ActionItemId, @ActingUserId, 1, CASE WHEN ISNULL(ai.IsConfirmed, 0) = 0 THEN 1 ELSE 0 END
		FROM Action_Item ai
		WHERE ai.ActionItemId = @ActionItemId
		AND NOT EXISTS (SELECT 1 FROM ActionItem_User_Map m WITH (UPDLOCK, HOLDLOCK)
		                WHERE m.ActionItemId = @ActionItemId AND m.UserId = @ActingUserId);

		UPDATE ActionItem_User_Map SET
		ReadStatus = 1
		WHERE ActionItemId = @ActionItemId
		AND UserId = @ActingUserId
		AND ISNULL(ReadStatus, 0) <> 1;

		SET @Result = 1;
	END

	SELECT
	f.ActionItemId,
	f.MinutesId,
	f.ActionText,
	f.ActionStatus,
	f.AgendaId,
	f.DecisionTypeId,
	f.DueDate,
	f.AgendaNo,
	f.CommitteeId,
	f.MeetingId,
	f.DecisionTypeCode,
	f.DecisionTypeName,
	f.SubjectNo,
	f.DepartmentCode,
	f.DepartmentName,
	f.ActualResolution,
	f.CommitteeName,
	f.CommitteeCode,
	f.MeetingDate,
	f.MeetingTime,
	f.Venue,
	f.UserId,
	f.ReadStatus,
	f.DepartmentId,
	f.Directions,
	f.IsComplied,
	f.IsConfirmed,
	f.IsOverdue,
	f.IsReopened,
	f.StatusAction,
	f.StatusReason,
	f.StatusOn,
	f.StatusByName,
	f.StatusByLogin,
	f.StatusByActive
	FROM dbo.fn_DashboardActionItemScope(@ActingUserId, @Today) f
	WHERE @Result = 1
	AND f.ActionItemId = @ActionItemId;
END
GO

-- Dashboard action item scope (DashboardFollowupFinal-Step48, step FU2a): the scope rule of the Action Items card
-- (step 43) without the filter on confirmed items, from the acting user id alone (the role is read from Users; nothing
-- comes from the page). Which items a person may open from the Dashboard:
--   Controller, Management   every action item tied to a department by its agenda item, whatever the minutes status;
--   Manager, User            those of their departments (fn_UserDepartmentScope on @Today) whose minutes are
--                            finalised (F) or confirmed (C);
--   every other role (Executive, Admin and with it the protected system account), an inactive or unknown
--   user                     no rows.
-- ReadStatus is that of the acting user's own read row (1 when one of several rows is read), 0 for a person without
-- a row. IsOverdue: the due date is set, its DATE is before @Today, the item is neither complied nor confirmed.
-- The seven columns after IsOverdue come from the latest history row of the item (Action_Item_Status_History, the
-- highest StatusHistoryId) and the user who acted: IsReopened (1 when that row is a Reopen and the item is not
-- confirmed), StatusAction ('Confirm', 'Reopen', or NULL without a history row), StatusReason, StatusOn,
-- StatusByName, StatusByLogin, StatusByActive.
-- RoleExecutive-Step62 (step RN1): the role of RoleId 6 is named Executive, role code executive. Nothing else changes.
CREATE OR ALTER FUNCTION [dbo].[fn_DashboardActionItemScope]
(
@UserId INT,
@Today DATE
)
RETURNS TABLE
AS
RETURN
SELECT
ai.ActionItemId,
ai.MinutesId,
ai.ActionText,
ai.ActionStatus,
mi.AgendaId,
mi.DecisionTypeId,
mi.DueDate,
a.AgendaNo,
a.CommitteeId,
a.MeetingId,
dt.DecisionTypeCode,
dt.DecisionTypeName,
a.SubjectNo,
d.DepartmentCode,
d.DepartmentName,
mi.ActualResolution,
c.CommitteeName,
c.CommitteeCode,
mt.MeetingDate,
mt.MeetingTime,
mt.Venue,
u.UserId,
CAST(ISNULL(rs.ReadStatus, 0) AS INT) AS ReadStatus,
a.DepartmentId,
ai.Directions,
ai.IsComplied,
ai.IsConfirmed,
CAST(CASE WHEN mi.DueDate IS NOT NULL AND CAST(mi.DueDate AS DATE) < @Today
               AND ISNULL(ai.IsComplied, 0) = 0 AND ISNULL(ai.IsConfirmed, 0) = 0 THEN 1 ELSE 0 END AS INT) AS IsOverdue,
CAST(CASE WHEN h.[Action] = 'Reopen' AND ISNULL(ai.IsConfirmed, 0) = 0 THEN 1 ELSE 0 END AS INT) AS IsReopened,
h.[Action] AS StatusAction,
h.Reason AS StatusReason,
h.ActedOn AS StatusOn,
hu.UserName AS StatusByName,
hu.LoginName AS StatusByLogin,
hu.AccountStatus AS StatusByActive
FROM Users u
INNER JOIN Roles r ON r.RoleId = u.RoleId
CROSS JOIN Action_Item ai
INNER JOIN Minutes mi ON mi.MinutesId = ai.MinutesId
INNER JOIN Agenda a ON a.AgendaId = mi.AgendaId
INNER JOIN Decision_Type dt ON dt.DecisionTypeId = mi.DecisionTypeId
INNER JOIN Meeting mt ON mt.MeetingId = a.MeetingId
INNER JOIN Committee c ON c.CommitteeId = a.CommitteeId
INNER JOIN Department d ON d.DepartmentId = a.DepartmentId
OUTER APPLY (SELECT MAX(ISNULL(m.ReadStatus, 0)) AS ReadStatus
             FROM ActionItem_User_Map m
             WHERE m.ActionItemId = ai.ActionItemId AND m.UserId = u.UserId) rs
OUTER APPLY (SELECT TOP 1 sh.[Action], sh.Reason, sh.ActedOn, sh.ActedBy
             FROM Action_Item_Status_History sh
             WHERE sh.ActionItemId = ai.ActionItemId
             ORDER BY sh.StatusHistoryId DESC) h
LEFT JOIN Users hu ON hu.UserId = h.ActedBy
WHERE u.UserId = @UserId
AND u.AccountStatus = 1
AND (r.RoleCode IN ('controller', 'mgmt')
     OR (r.RoleCode IN ('manager', 'user')
         AND ISNULL(mt.MinutesStatus, 'Open') IN ('F', 'C')
         AND a.DepartmentId IN (SELECT s.DepartmentId FROM dbo.fn_UserDepartmentScope(u.UserId, @Today) s)));
GO

-------------------------------------------------------------------------------
-- Data (R1 and R3): the Roles row of RoleId 6 and the seeded login, in one
-- transaction. On a re-run nothing that is already done is written again.
-------------------------------------------------------------------------------
SET XACT_ABORT ON;

DECLARE @SystemUser INT = (SELECT TOP 1 UserId FROM dbo.Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @RoleRows INT = 0;
DECLARE @UserRows INT = 0;
DECLARE @AuditRows INT = 0;
DECLARE @RoleChange TABLE (OldCode NVARCHAR(400), NewCode NVARCHAR(400), OldName NVARCHAR(400), NewName NVARCHAR(400),
                           OldDescription NVARCHAR(400), NewDescription NVARCHAR(400));
DECLARE @UserChange TABLE (OldLogin NVARCHAR(400), NewLogin NVARCHAR(400), OldName NVARCHAR(400), NewName NVARCHAR(400),
                           OldMail NVARCHAR(400), NewMail NVARCHAR(400));

BEGIN TRANSACTION;

UPDATE dbo.Roles
SET RoleCode = 'executive', RoleName = 'Executive', RoleDescription = 'Executive',
    UpdatedOn = GETDATE(), UpdatedBy = @SystemUser
OUTPUT deleted.RoleCode, inserted.RoleCode, deleted.RoleName, inserted.RoleName, deleted.RoleDescription, inserted.RoleDescription
INTO @RoleChange
WHERE RoleId = 6
  AND (RoleCode COLLATE Latin1_General_BIN2 <> 'executive'
       OR RoleName COLLATE Latin1_General_BIN2 <> 'Executive'
       OR ISNULL(RoleDescription, '') COLLATE Latin1_General_BIN2 <> 'Executive');
SET @RoleRows = @@ROWCOUNT;

-- The seed letter for letter (binary comparison: a login MDSECT or a user name in other capitals is
-- a client's change and is left alone); the test for another user with the new login ignores capitals.
UPDATE dbo.Users
SET LoginName = 'executive', UserName = 'Executive',
    EmailId = CASE WHEN EmailId COLLATE Latin1_General_BIN2 = 'mdsect@example.invalid' THEN 'executive@example.invalid' ELSE EmailId END,
    UpdatedOn = GETDATE(), UpdatedBy = @SystemUser
OUTPUT deleted.LoginName, inserted.LoginName, deleted.UserName, inserted.UserName, deleted.EmailId, inserted.EmailId
INTO @UserChange
WHERE UserId = 6 AND RoleId = 6
  AND LoginName COLLATE Latin1_General_BIN2 = 'mdsect'
  AND UserName COLLATE Latin1_General_BIN2 = 'MD Secretariat'
  AND NOT EXISTS (SELECT 1 FROM dbo.Users x WHERE x.LoginName = 'executive');
SET @UserRows = @@ROWCOUNT;

-- Audit_Trail_Master: one 'UP' row per value that changed, by the system account (the method of step 53)
INSERT INTO [Audit_Trail_Master]
   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
SELECT 'UP', 'Roles', 'RoleId', '6', f.FieldName, ISNULL(f.OldValue, ''), ISNULL(f.NewValue, ''), @SystemUser, GETDATE()
FROM @RoleChange c
CROSS APPLY (VALUES ('RoleCode', c.OldCode, c.NewCode), ('RoleName', c.OldName, c.NewName),
                    ('RoleDescription', c.OldDescription, c.NewDescription)) f (FieldName, OldValue, NewValue)
WHERE ISNULL(f.OldValue, '') COLLATE Latin1_General_BIN2 <> ISNULL(f.NewValue, '') COLLATE Latin1_General_BIN2;
SET @AuditRows = @AuditRows + @@ROWCOUNT;

INSERT INTO [Audit_Trail_Master]
   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
SELECT 'UP', 'Users', 'UserId', '6', f.FieldName, ISNULL(f.OldValue, ''), ISNULL(f.NewValue, ''), @SystemUser, GETDATE()
FROM @UserChange c
CROSS APPLY (VALUES ('LoginName', c.OldLogin, c.NewLogin), ('UserName', c.OldName, c.NewName),
                    ('EmailId', c.OldMail, c.NewMail)) f (FieldName, OldValue, NewValue)
WHERE ISNULL(f.OldValue, '') COLLATE Latin1_General_BIN2 <> ISNULL(f.NewValue, '') COLLATE Latin1_General_BIN2;
SET @AuditRows = @AuditRows + @@ROWCOUNT;

COMMIT TRANSACTION;

IF (@RoleRows = 1)
    PRINT 'Roles: RoleId 6 is now code executive, name Executive (UpdatedBy ' + CAST(@SystemUser AS VARCHAR(12)) + ', the system account).';
ELSE
    PRINT 'Roles: RoleId 6 already had code executive and name Executive; not written again.';

IF (@UserRows = 1)
    PRINT 'Users: the seeded login of step 61 (UserId 6) is renamed: login executive, user name Executive. Its password is unchanged.';
ELSE IF EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 6 AND RoleId = 6
                  AND LoginName COLLATE Latin1_General_BIN2 = 'mdsect' AND UserName COLLATE Latin1_General_BIN2 = 'MD Secretariat')
    PRINT 'Users: the seeded login mdsect (UserId 6) is NOT renamed: another user already has the login executive. Rename one of them in User Master.';
ELSE
    PRINT 'Users: no seeded login mdsect as the reset left it (UserId 6, user name MD Secretariat, letter for letter): it was renamed already, changed by the client, or never seeded here; no user is renamed.';

IF (@AuditRows > 0)
    PRINT 'Audit_Trail_Master: ' + CAST(@AuditRows AS VARCHAR(12)) + ' rows written (one per changed value, by the system account).';
ELSE
    PRINT 'Audit_Trail_Master: nothing changed, so no audit row is written.';
GO

SET XACT_ABORT OFF;
GO

-------------------------------------------------------------------------------
-- Afterwards: the seven markers, no module that names the old role, the Roles row
-------------------------------------------------------------------------------
DECLARE @Markers INT = (SELECT COUNT(*) FROM (VALUES ('spr_GetDashboardMeetings'), ('spr_GetFollowupList'), ('spr_sys_ResetDatabase'),
                                                     ('spr_GetDashboardSummary'), ('spr_GetDashboardActionItems'),
                                                     ('spr_OpenDashboardActionItem'), ('fn_DashboardActionItemScope')) o(Name)
                        WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%RoleExecutive-Step62%');
DECLARE @OldNames INT = (SELECT COUNT(*) FROM sys.sql_modules
                         WHERE definition LIKE '%md[_]sect%' OR definition LIKE '%MD Secretar%' OR definition LIKE '%mdsect%');
DECLARE @RoleOk INT = (SELECT COUNT(*) FROM dbo.Roles WHERE RoleId = 6 AND RoleCode = 'executive' AND RoleName = 'Executive');

IF (@Markers = 7 AND @OldNames = 0 AND @RoleOk = 1)
    PRINT 'Step 62 installed: the role of RoleId 6 is Executive (code executive); seven objects replaced; no procedure, function or view names the old role. The Roles and Users lines above say what was written.';
ELSE
    RAISERROR('Step 62 is NOT complete: %d of 7 markers, %d modules still name the old role, Roles row correct: %d. Read the messages above and run the script again.', 16, 1, @Markers, @OldNames, @RoleOk);
GO

SET NOEXEC OFF;
GO

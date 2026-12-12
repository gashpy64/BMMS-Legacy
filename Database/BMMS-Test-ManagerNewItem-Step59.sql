/* ============================================================================
   BMMS - Tests for BMMS-Fix-ManagerNewItem-Step59.sql (step 59, step UD1d)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Run AFTER BMMS-Fix-ManagerNewItem-Step59.sql, on the TEST COPY
   (BMMS_Test), in a NEW query window. It stops if step 59 is not installed.

   Part 1 (read only): the markers (step 59 and the earlier steps kept), the
   parameters, the column, its check and key, the alert type AMN, no feature
   above compatibility level 100 in the new procedure, the AMN seed of Reset
   Database, and R6 on the data as it is (after the Fix's clean-up no
   creator row on a Manager's new item at AMA, and no unmarked row of another
   Manager on such an item of an open agenda to come).

   Part 2, in one transaction that is ROLLED BACK, with made-up sample values
   only (ZZ59): two departments A and B; Managers MA (home A, the creator),
   MB (home A), MC (home B, also mapped to A), MD (home B) and an inactive
   Manager of A; Users UA (A) and UB (B); Controllers CT1, CT2, CT3 (no
   address) and an inactive Controller; an Admin of A; one meeting to come
   (agenda open). It checks:
     * R1, R2, R4, R5: MA's new item gives one unread AMN row to MB and MC,
       none to MA, the inactive Manager, the Admin or the system account;
       the Controllers and UA as before, not UB or MD; the Dashboard list
       shows MB the type AMN "New item by another Manager" by MA, UA the AMA
       row "Manager Approved"; the header count; no Approve or Reject for MB
       (the Controller may approve)
     * R8: an Update with a change makes the AMN rows unread again (not the
       acting user's, not an inactive Manager's); an Update without a change
       leaves them; the update mail leaves the Managers out (owner answer Q4)
     * R7: the Controller approves (the row shows ACA, unread; the creator has
       his row again; the decision mail lists the Managers) and rejects a
       second item (ACR); a move to department B marks MB 'M', gives MD an AMN
       row, keeps MC; a move back opens MB's row again and marks MD 'M'; the
       same move after another Manager edited the item's comment; a
       delete removes the rows; Agenda Finalisation removes them from the list
     * the refusals: an inactive Manager (Reason 8) and the system account
       (Reason 38 since step 65) save nothing and add no row
     * spr_GetManagerItemCreationMailId (R3 and the owner's addition): an
       active Manager gets the active Controllers with an address; a User, a
       Controller, an Admin and the system account Reason 4; an inactive
       Manager, NULL and an unknown id Reason 8; no rows when refused
     * afterwards Users, Department, Agenda, Alert_Master, Alert_User_Map and
       Alert_Type as before, no ZZ59 row left, every identity counter put back

   Result: one grid, one row per check. Status should be PASS for every row.
   SKIPPED means a lookup row needed for the checks does not exist.

   It has no USE line: select the database in SSMS first (the test copy). It
   stops if the current database name does not start with "BMMS".
   Written for compatibility level 100. The file is plain ASCII.
   ============================================================================ */

SET NOCOUNT ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

-- Step SX5 (T4): this test runs on BMMS_Test only (exact name; was: any BMMS% name)
IF (@CurrentDatabase <> N'BMMS_Test')
BEGIN
    RAISERROR('Current database is "%s". This test runs only on BMMS_Test. Select BMMS_Test and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetManagerItemCreationMailId')), '') NOT LIKE '%ManagerNewItem-Step59%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgendaByManager')), '') NOT LIKE '%ManagerNewItem-Step59%'
         OR COL_LENGTH('dbo.Alert_User_Map', 'RowAlertTypeCode') IS NULL)
BEGIN
    RAISERROR('Step 59 is not installed in "%s". Run BMMS-Fix-ManagerNewItem-Step59.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

IF OBJECT_ID('tempdb..#T') IS NOT NULL DROP TABLE #T;
IF OBJECT_ID('tempdb..#Ident') IS NOT NULL DROP TABLE #Ident;
IF OBJECT_ID('tempdb..#Before') IS NOT NULL DROP TABLE #Before;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(250), Expected VARCHAR(400), Actual VARCHAR(400));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(40), Value VARCHAR(100));

-- Every identity counter before the test (put back at the end)
INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

-- Rows outside the test, before the test
INSERT INTO #Before
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem, EmailId)), 0) AS VARCHAR(12)) FROM Users
UNION ALL
SELECT 'Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(DepartmentId, StatusId)), 0) AS VARCHAR(12)) FROM Department
UNION ALL
SELECT 'Agenda', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AgendaId, AgendaStatusCode, DepartmentId, ShortText)), 0) AS VARCHAR(12)) FROM Agenda
UNION ALL
SELECT 'Alert_Master', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AlertId, AlertTypeCode, SourceTypeId)), 0) AS VARCHAR(12)) FROM Alert_Master
UNION ALL
SELECT 'Alert_User_Map', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AlertUserId, AlertId, UserId, ReadStatus, StatusId, HandledReason, HandledBy, RowAlertTypeCode)), 0) AS VARCHAR(12)) FROM Alert_User_Map
UNION ALL
SELECT 'Alert_Type', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AlertTypeCode, AlertTypeName, OrderNo)), 0) AS VARCHAR(12)) FROM Alert_Type;
GO

-- The ZZ59 rows of an item's alert: login:read flag (R read, U unread), N for an AMN row ('-' else), the handled reason ('-' none)
CREATE PROCEDURE #ZZ59_Rows
    @AgendaId INT, @S VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = ISNULL(STUFF((SELECT ' ' + u.LoginName + ':' + CASE WHEN m.ReadStatus = 1 THEN 'R' ELSE 'U' END
                                  + CASE WHEN m.RowAlertTypeCode = 'AMN' THEN 'N' ELSE '-' END + ISNULL(m.HandledReason, '-')
                           FROM Alert_User_Map m
                           JOIN Alert_Master am ON am.AlertId = m.AlertId
                           JOIN Users u ON u.UserId = m.UserId
                           WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @AgendaId AND u.LoginName LIKE 'zz59%'
                           ORDER BY u.LoginName
                           FOR XML PATH('')), 1, 1, ''), '-');
END
GO

-- Save or Update an item through spr_AddEditAgendaByManager, as Agenda Entry calls it for a Manager
CREATE PROCEDURE #ZZ59_Mgr
    @Code VARCHAR(10), @AgendaId INT, @Actor INT, @DepartmentId INT, @CommitteeId INT, @MeetingId INT, @ShortText NVARCHAR(100), @MgrComments NVARCHAR(100) = N''
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Now DATETIME = GETDATE();
    DECLARE @E NVARCHAR(10) = N'';
    DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);

    EXEC spr_AddEditAgendaByManager @Code = @Code, @AgendaId = @AgendaId, @AgendaNo = '', @CommitteeId = @CommitteeId,
         @MeetingId = @MeetingId, @DepartmentId = @DepartmentId, @SubjectTypeId = @SubjectTypeId, @ShortText = @ShortText,
         @AgendaType = 'Entry', @AgendaText = N'ZZ', @AgendaTextPath = @E, @ProposedResolution = N'ZZ', @FilePath = @E,
         @MgrComments = @MgrComments, @ControllerComments = @E, @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @Actor,
         @UpdatedOn = @Now, @UpdatedBy = @Actor, @SubjectNo = NULL, @ActingUserId = @Actor;
END
GO

-- Update an item through spr_AddEditAgendaByController, as Agenda Entry calls it for the Controller
CREATE PROCEDURE #ZZ59_Ctl
    @AgendaId INT, @Actor INT, @DepartmentId INT, @ShortText NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Now DATETIME = GETDATE();
    DECLARE @E NVARCHAR(10) = N'';
    DECLARE @CommitteeId INT, @MeetingId INT, @SubjectTypeId INT, @CreatedBy INT;
    SELECT @CommitteeId = CommitteeId, @MeetingId = MeetingId, @SubjectTypeId = SubjectTypeId, @CreatedBy = CreatedBy
    FROM Agenda WHERE AgendaId = @AgendaId;

    EXEC spr_AddEditAgendaByController @Code = 'Update', @AgendaId = @AgendaId, @AgendaNo = '', @CommitteeId = @CommitteeId,
         @MeetingId = @MeetingId, @DepartmentId = @DepartmentId, @SubjectTypeId = @SubjectTypeId, @ShortText = @ShortText,
         @AgendaType = 'Entry', @AgendaText = N'ZZ', @AgendaTextPath = @E, @ProposedResolution = N'ZZ', @FilePath = @E,
         @MgrComments = @E, @ControllerComments = @E, @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @CreatedBy,
         @UpdatedOn = @Now, @UpdatedBy = @Actor, @SubjectNo = NULL, @ActingUserId = @Actor;
END
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(250), Expected VARCHAR(400), Actual VARCHAR(400));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000),
                  Txt AS ('Result ' + CAST(Result AS VARCHAR(2)) + ', Reason ' + CAST(Reason AS VARCHAR(3))));
DECLARE @E TABLE (EmailId VARCHAR(250));

DECLARE @Now DATETIME = GETDATE();
DECLARE @E0 NVARCHAR(10) = N'';
DECLARE @MDate DATETIME = DATEADD(DAY, 10, CAST(CAST(GETDATE() AS date) AS DATETIME));
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @rMgr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'manager');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @rUsr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);
DECLARE @DA INT, @DB INT, @C INT, @Mt INT;
DECLARE @MA INT, @MB INT, @MC INT, @MD INT, @MOff INT, @UA INT, @UB INT, @CT1 INT, @CT2 INT, @CT3 INT, @CTOff INT, @AD INT;
DECLARE @I1 INT, @I2 INT, @I4 INT, @I5 INT, @A1 INT, @n INT;
DECLARE @S VARCHAR(400), @Txt VARCHAR(400), @Def NVARCHAR(MAX), @DefM NVARCHAR(MAX), @DefC NVARCHAR(MAX), @DefF NVARCHAR(MAX), @DefR NVARCHAR(MAX);
DECLARE @Res INT, @Rsn INT, @Cnt INT, @CanA INT, @CanR INT, @AOpen INT, @DOpen INT;
DECLARE @Today DATE = CAST(GETDATE() AS DATE);

IF (@Sys IS NULL OR @Desig IS NULL OR @rMgr IS NULL OR @rCtl IS NULL OR @rUsr IS NULL OR @rAdm IS NULL OR @SubjectTypeId IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, the roles Manager, Controller, User and Admin, and a subject type', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
SET @Def = OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetManagerItemCreationMailId'));
SET @DefM = OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgendaByManager'));
SET @DefC = OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgendaByController'));
SET @DefF = OBJECT_DEFINITION(OBJECT_ID('dbo.fn_DashboardAlerts'));
SET @DefR = OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase'));
INSERT INTO @T SELECT 'Marker ManagerNewItem-Step59 on spr_AddEditAgendaByManager, spr_AddEditAgendaByController, fn_DashboardAlerts, spr_sys_ResetDatabase, spr_GetManagerItemCreationMailId',
       'yes yes yes yes yes',
       CASE WHEN @DefM LIKE '%ManagerNewItem-Step59%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @DefC LIKE '%ManagerNewItem-Step59%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @DefF LIKE '%ManagerNewItem-Step59%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @DefR LIKE '%ManagerNewItem-Step59%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @Def LIKE '%ManagerNewItem-Step59%' THEN 'yes' ELSE 'no' END;
INSERT INTO @T SELECT 'The replaced texts keep the markers of their earlier steps (Manager 16 17 18 31 35 36 37 53 54; Controller 16 17 18 31 35 36 37 53; list 43 53; reset 18 21 29 29 30 39 56)',
       'yes yes yes yes',
       CASE WHEN @DefM LIKE '%MeetingLocks-Step16%' AND @DefM LIKE '%UserStatus2b-Step17%' AND @DefM LIKE '%SystemAccount3-Step18%'
             AND @DefM LIKE '%UnicodeText-Step31%' AND @DefM LIKE '%CommentAuthor-Step35%' AND @DefM LIKE '%AlertRefresh-Step36%'
             AND @DefM LIKE '%UpdateMail-Step37%' AND @DefM LIKE '%DepartmentApprovers-Step53%' AND @DefM LIKE '%ManagerScope-Step54%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @DefC LIKE '%MeetingLocks-Step16%' AND @DefC LIKE '%UserStatus2b-Step17%' AND @DefC LIKE '%SystemAccount3-Step18%'
             AND @DefC LIKE '%UnicodeText-Step31%' AND @DefC LIKE '%CommentAuthor-Step35%' AND @DefC LIKE '%AlertRefresh-Step36%'
             AND @DefC LIKE '%UpdateMail-Step37%' AND @DefC LIKE '%DepartmentApprovers-Step53%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @DefF LIKE '%DashboardAlerts-Step43%' AND @DefF LIKE '%DepartmentApprovers-Step53%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @DefR LIKE '%SystemAccount3-Step18%' AND @DefR LIKE '%MemberTypes-Step21%' AND @DefR LIKE '%ResetSafe-Step29%'
             AND @DefR LIKE '%DefaultPassword-Step29%' AND @DefR LIKE '%SmtpDefault-Step30%' AND @DefR LIKE '%UserHistory-Step39%'
             AND @DefR LIKE '%GovernanceLog-Step56%' THEN 'yes' ELSE 'no' END;
INSERT INTO @T SELECT 'Parameters: Manager 23, Controller 23, fn_DashboardAlerts 1, Reset 4 (unchanged); spr_GetManagerItemCreationMailId @ActingUserId,@Result,@Reason with two outputs',
       '23 23 1 4 | @ActingUserId,@Result,@Reason; outputs 2',
       CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_AddEditAgendaByManager')) AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_AddEditAgendaByController')) AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.fn_DashboardAlerts') AND parameter_id > 0) AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_sys_ResetDatabase')) AS VARCHAR(4)) + ' | '
     + ISNULL(STUFF((SELECT ',' + name FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetManagerItemCreationMailId') ORDER BY parameter_id
                     FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, ''), 'none') + '; outputs '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetManagerItemCreationMailId') AND is_output = 1) AS VARCHAR(4));
INSERT INTO @T SELECT 'Alert_User_Map.RowAlertTypeCode varchar(10) NULL, its check (NULL or AMN) and its key to Alert_Type',
       'varchar 10 1; check 1; key Alert_Type',
       ISNULL((SELECT TYPE_NAME(c.user_type_id) + ' ' + CAST(c.max_length AS VARCHAR(4)) + ' ' + CAST(c.is_nullable AS VARCHAR(1))
               FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.Alert_User_Map') AND c.name = 'RowAlertTypeCode'), 'none') + '; check '
     + CAST((SELECT COUNT(*) FROM sys.check_constraints WHERE name = 'CK_Alert_User_Map_RowAlertTypeCode'
             AND definition LIKE '%RowAlertTypeCode%IS NULL%' AND definition LIKE '%''AMN''%') AS VARCHAR(4)) + '; key '
     + ISNULL((SELECT OBJECT_NAME(referenced_object_id) FROM sys.foreign_keys WHERE name = 'FK_Alert_User_Map_RowAlertType'), 'none');
INSERT INTO @T SELECT 'Alert type AMN: name, description, order 12, active', 'New item by another Manager | Agenda entered by another Manager of the department | 12 1',
       ISNULL((SELECT AlertTypeName + ' | ' + AlertTypeDescription + ' | ' + CAST(OrderNo AS VARCHAR(4)) + ' ' + CAST(StatusId AS VARCHAR(4))
               FROM Alert_Type WHERE AlertTypeCode = 'AMN'), 'none');
INSERT INTO @T SELECT 'Reset Database seeds AMN; no TRY_CONVERT, IIF, CONCAT, FORMAT, OFFSET or THROW in the new procedure', 'yes; none',
       CASE WHEN @DefR LIKE '%SELECT ''AMN'', ''New item by another Manager'', ''Agenda entered by another Manager of the department'', 12, 1,%' THEN 'yes' ELSE 'no' END + '; '
     + CASE WHEN @Def LIKE '%TRY[_]CONVERT(%' OR @Def LIKE '%IIF(%' OR @Def LIKE '%CONCAT(%' OR @Def LIKE '%FORMAT(%'
                 OR @Def LIKE '%OFFSET %' OR @Def LIKE '%THROW%' THEN 'found' ELSE 'none' END;

-- R6 on the data as it is: after the Fix's clean-up
INSERT INTO @T SELECT 'R6 (data as it is): creator rows on a Manager''s new item at AMA / unmarked rows of another Manager on such an item of an open agenda to come',
       '0 0',
       CAST((SELECT COUNT(*) FROM Alert_User_Map m
             JOIN Alert_Master am ON am.AlertId = m.AlertId AND am.SourceType = 'Agenda' AND am.AlertTypeCode = 'AMA'
             JOIN Agenda a ON a.AgendaId = am.SourceTypeId AND a.AgendaStatusCode = 'AMA'
                  AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(a.CreatedOn AS DATE)) ro WHERE ro.UserId = a.CreatedBy AND ro.RoleCode = 'manager')
             WHERE m.UserId = a.CreatedBy AND m.HandledReason IS NULL) AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Alert_User_Map m
             JOIN Alert_Master am ON am.AlertId = m.AlertId AND am.SourceType = 'Agenda' AND am.AlertTypeCode = 'AMA'
             JOIN Agenda a ON a.AgendaId = am.SourceTypeId AND a.AgendaStatusCode = 'AMA'
                  AND EXISTS (SELECT 1 FROM dbo.fn_UserRoleOn(CAST(a.CreatedOn AS DATE)) ro WHERE ro.UserId = a.CreatedBy AND ro.RoleCode = 'manager')
             JOIN Meeting mt ON mt.MeetingId = a.MeetingId
             WHERE m.UserId <> a.CreatedBy AND m.HandledReason IS NULL AND m.RowAlertTypeCode IS NULL
               AND ISNULL(mt.AgendaStatus, 'Open') = 'Open' AND (mt.MeetingDate IS NULL OR CAST(mt.MeetingDate AS DATE) >= @Today)
               AND EXISTS (SELECT 1 FROM dbo.fn_DepartmentManagers(a.DepartmentId) dm WHERE dm.UserId = m.UserId)) AS VARCHAR(12));

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ59A', 'ZZ step 59 department A', 996, 1, @Now, @Sys);
    SET @DA = SCOPE_IDENTITY();
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ59B', 'ZZ step 59 department B', 997, 1, @Now, @Sys);
    SET @DB = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 manager A', @DA, @Desig, NULL, @rMgr, 'zz59ma', 'zz59ma', 'not-a-login', 1, @Now);
    SET @MA = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 manager B', @DA, @Desig, NULL, @rMgr, 'zz59mb', 'zz59mb', 'not-a-login', 1, @Now);
    SET @MB = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 manager C', @DB, @Desig, NULL, @rMgr, 'zz59mc', 'zz59mc', 'not-a-login', 1, @Now);
    SET @MC = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 manager D', @DB, @Desig, NULL, @rMgr, 'zz59md', 'zz59md', 'not-a-login', 1, @Now);
    SET @MD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 manager off', @DA, @Desig, NULL, @rMgr, 'zz59moff', 'zz59moff', 'not-a-login', 0, @Now);
    SET @MOff = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 user A', @DA, @Desig, @MA, @rUsr, 'zz59ua', 'zz59ua', 'not-a-login', 1, @Now);
    SET @UA = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 user B', @DB, @Desig, @MC, @rUsr, 'zz59ub', 'zz59ub', 'not-a-login', 1, @Now);
    SET @UB = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 controller 1', @DA, @Desig, NULL, @rCtl, 'zz59ct1', 'zz59ct1', 'not-a-login', 1, @Now);
    SET @CT1 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 controller 2', @DB, @Desig, NULL, @rCtl, 'zz59ct2', 'zz59ct2', 'not-a-login', 1, @Now);
    SET @CT2 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 controller 3', @DB, @Desig, NULL, @rCtl, '', 'zz59ct3', 'not-a-login', 1, @Now);
    SET @CT3 = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 controller off', @DA, @Desig, NULL, @rCtl, 'zz59ctoff', 'zz59ctoff', 'not-a-login', 0, @Now);
    SET @CTOff = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ59 admin', @DA, @Desig, NULL, @rAdm, 'zz59ad', 'zz59ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();

    -- MC: home department B, also a Manager of A (open history rows, step 39)
    INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, EffectiveTo, CreatedOn, CreatedBy)
    VALUES (@MC, @DB, 1, @Today, NULL, @Now, @Sys), (@MC, @DA, 0, @Today, NULL, @Now, @Sys);

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z59', 'ZZ step 59 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('99959', @C, 'ZZ59 test', 'ZZ', @MDate, '10:00', @MDate, 'Open', 'Open');
    SET @Mt = SCOPE_IDENTITY();

    INSERT INTO @T SELECT 'Fixture: fn_DepartmentManagers of A lists MA, MB and MC (MC home B), not the inactive Manager; of B MC and MD',
           'zz59ma zz59mb zz59mc | zz59mc zz59md',
           ISNULL(STUFF((SELECT ' ' + u.LoginName FROM dbo.fn_DepartmentManagers(@DA) dm JOIN Users u ON u.UserId = dm.UserId ORDER BY u.LoginName FOR XML PATH('')), 1, 1, ''), '-') + ' | '
         + ISNULL(STUFF((SELECT ' ' + u.LoginName FROM dbo.fn_DepartmentManagers(@DB) dm JOIN Users u ON u.UserId = dm.UserId ORDER BY u.LoginName FOR XML PATH('')), 1, 1, ''), '-');

    ---------------------------------------------------------------------------
    -- 3. R1, R2, R4, R5: MA's new item in A
    ---------------------------------------------------------------------------
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @MA, @DA, @C, @Mt, N'ZZ59 item 1';
    SET @I1 = (SELECT AgendaId FROM Agenda WHERE MeetingId = @Mt AND ShortText = N'ZZ59 item 1');
    SET @A1 = (SELECT TOP 1 AlertId FROM Alert_Master WHERE SourceType = 'Agenda' AND SourceTypeId = @I1 ORDER BY AlertId DESC);
    EXEC #ZZ59_Rows @I1, @S OUTPUT;
    INSERT INTO @T SELECT 'R1 R2 R4 R5: MA saves item 1 in A (AMA): MB and MC an unread AMN row; the Controllers and UA as before; no row for MA, the inactive Manager, the inactive Controller, the Admin, UB or MD',
           'Result 1, Reason 0; AMA; zz59ct1:U-- zz59ct2:U-- zz59ct3:U-- zz59mb:UN- zz59mc:UN- zz59ua:U--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + ISNULL((SELECT AgendaStatusCode FROM Agenda WHERE AgendaId = @I1), '-') + '; ' + @S;
    INSERT INTO @T SELECT 'R5: the system account and the Admin have no row on item 1; the alert has one row per user', '0 0 0',
           CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @A1 AND UserId = @Sys) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @A1 AND UserId = @AD) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) - COUNT(DISTINCT UserId) FROM Alert_User_Map WHERE AlertId = @A1) AS VARCHAR(12));
    INSERT INTO @T SELECT 'R1: the Dashboard list of MB and of MC shows item 1 as AMN "New item by another Manager", by MA, unread', 'AMN New item by another Manager zz59ma 0 | AMN New item by another Manager zz59ma 0',
           ISNULL((SELECT f.AlertTypeCode + ' ' + f.AlertTypeName + ' ' + ISNULL(f.ActorLogin, '-') + ' ' + CAST(f.ReadStatus AS VARCHAR(2))
                   FROM dbo.fn_DashboardAlerts(@MB) f WHERE f.AlertId = @A1), 'none') + ' | '
         + ISNULL((SELECT f.AlertTypeCode + ' ' + f.AlertTypeName + ' ' + ISNULL(f.ActorLogin, '-') + ' ' + CAST(f.ReadStatus AS VARCHAR(2))
                   FROM dbo.fn_DashboardAlerts(@MC) f WHERE f.AlertId = @A1), 'none');
    INSERT INTO @T SELECT 'R2: MA''s list has no row of item 1; R4: UA''s list shows it as AMA "Manager Approved"; CT1''s list as AMA', '0; AMA Manager Approved; AMA',
           CAST((SELECT COUNT(*) FROM dbo.fn_DashboardAlerts(@MA) f WHERE f.AlertId = @A1) AS VARCHAR(12)) + '; '
         + ISNULL((SELECT f.AlertTypeCode + ' ' + f.AlertTypeName FROM dbo.fn_DashboardAlerts(@UA) f WHERE f.AlertId = @A1), 'none') + '; '
         + ISNULL((SELECT f.AlertTypeCode FROM dbo.fn_DashboardAlerts(@CT1) f WHERE f.AlertId = @A1), 'none');
    SET @Res = NULL; SET @Rsn = NULL; SET @Cnt = NULL;
    EXEC dbo.spr_GetAlertCount @ActingUserId = @MB, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT, @UnreadCount = @Cnt OUTPUT;
    SET @Txt = CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Cnt AS VARCHAR(4));
    EXEC dbo.spr_GetAlertCount @ActingUserId = @MA, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT, @UnreadCount = @Cnt OUTPUT;
    INSERT INTO @T SELECT 'R1: the header count of MB counts the AMN row (1); MA''s count 0', '1 1 | 1 0', @Txt + ' | ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Cnt AS VARCHAR(4));
    EXEC dbo.spr_GetAgendaApprovalState @ActingUserId = @MB, @AgendaId = @I1, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT,
         @CanApprove = @CanA OUTPUT, @CanReject = @CanR OUTPUT, @AgendaOpen = @AOpen OUTPUT, @DateOpen = @DOpen OUTPUT;
    SET @Txt = CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@CanA AS VARCHAR(4)) + ' ' + CAST(@CanR AS VARCHAR(4));
    EXEC dbo.spr_GetAgendaApprovalState @ActingUserId = @CT1, @AgendaId = @I1, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT,
         @CanApprove = @CanA OUTPUT, @CanReject = @CanR OUTPUT, @AgendaOpen = @AOpen OUTPUT, @DateOpen = @DOpen OUTPUT;
    INSERT INTO @T SELECT 'R1: the panel for MB has no Approve and no Reject (Result, CanApprove, CanReject); for CT1 both', '1 0 0 | 1 1 1',
           @Txt + ' | ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@CanA AS VARCHAR(4)) + ' ' + CAST(@CanR AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 4. Refusals: an inactive Manager and the system account save nothing
    ---------------------------------------------------------------------------
    SET @n = (SELECT COUNT(*) FROM Agenda WHERE MeetingId = @Mt);
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @MOff, @DA, @C, @Mt, N'ZZ59 by inactive';
    SET @Txt = ISNULL((SELECT Txt FROM @R), '-');
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @Sys, @DA, @C, @Mt, N'ZZ59 by system';
    INSERT INTO @T SELECT 'R5: the inactive Manager (Reason 8) and the system account (Reason 38 since step 65, the role check) save no item and add no alert',
           'Result 0, Reason 8 | Result 0, Reason 38; 0',
           @Txt + ' | ' + ISNULL((SELECT Txt FROM @R), '-') + '; ' + CAST((SELECT COUNT(*) FROM Agenda WHERE MeetingId = @Mt) - @n AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 5. R8: Updates
    ---------------------------------------------------------------------------
    UPDATE Alert_User_Map SET ReadStatus = 1 WHERE AlertId = @A1;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Update', @I1, @MA, @DA, @C, @Mt, N'ZZ59 item 1';
    EXEC #ZZ59_Rows @I1, @S OUTPUT;
    INSERT INTO @T SELECT 'R8: MA''s Update without a change leaves every row read', 'Result 1, Reason 0; zz59ct1:R-- zz59ct2:R-- zz59ct3:R-- zz59mb:RN- zz59mc:RN- zz59ua:R--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + @S;
    UPDATE Users SET AccountStatus = 0 WHERE UserId = @MC;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Update', @I1, @MA, @DA, @C, @Mt, N'ZZ59 item 1 changed';
    EXEC #ZZ59_Rows @I1, @S OUTPUT;
    UPDATE Users SET AccountStatus = 1 WHERE UserId = @MC;
    INSERT INTO @T SELECT 'R8: MA''s Update with a change: MB''s AMN row unread again, still AMN; MC (inactive now) left read; the others unread',
           'Result 1, Reason 0; zz59ct1:U-- zz59ct2:U-- zz59ct3:U-- zz59mb:UN- zz59mc:RN- zz59ua:U--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + @S;
    DELETE FROM @E; INSERT INTO @E (EmailId) EXEC dbo.spr_GetAgendaUpdateMailId @AgendaId = @I1, @ActingUserId = @MA;
    INSERT INTO @T SELECT 'R8, owner answer Q4: the update mail of item 1 leaves out the Managers (the AMN holders); the Controllers with an address and UA', 'zz59ct1 zz59ct2 zz59ua',
           ISNULL(STUFF((SELECT ' ' + EmailId FROM @E WHERE EmailId LIKE 'zz59%' ORDER BY EmailId FOR XML PATH('')), 1, 1, ''), '-');
    UPDATE Alert_User_Map SET ReadStatus = 1 WHERE AlertId = @A1;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Ctl @I1, @CT1, @DA, N'ZZ59 item 1 by the Controller';
    EXEC #ZZ59_Rows @I1, @S OUTPUT;
    INSERT INTO @T SELECT 'R8: the Controller''s Update with a change: the AMN rows unread again (not CT1''s own)',
           'Result 1, Reason 0; zz59ct1:R-- zz59ct2:U-- zz59ct3:U-- zz59mb:UN- zz59mc:UN- zz59ua:U--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + @S;

    ---------------------------------------------------------------------------
    -- 6. R7: the Controller approves item 1, rejects item 2
    ---------------------------------------------------------------------------
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail)
    EXEC spr_UpdateAgendaByAgendaId @AgendaId = @I1, @ShortText = N'ZZ59 item 1 by the Controller', @ProposedResolution = N'ZZ', @MgrComments = @E0,
         @ControllerComments = N'ok', @ControllerApprovedStatus = 'Approved', @MgrApprovedStatus = '', @UpdatedBy = @CT1;
    EXEC #ZZ59_Rows @I1, @S OUTPUT;
    INSERT INTO @T SELECT 'R7: CT1 approves item 1 (ACA): every row unread but CT1''s; MA has his row again; the AMN marks stay on the rows',
           'Result 1, Reason 0; ACA; zz59ct1:R-- zz59ct2:U-- zz59ct3:U-- zz59ma:U-- zz59mb:UN- zz59mc:UN- zz59ua:U--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + ISNULL((SELECT AgendaStatusCode FROM Agenda WHERE AgendaId = @I1), '-') + '; ' + @S;
    INSERT INTO @T SELECT 'R7, owner answer Q2: MB''s and MA''s lists now show item 1 as ACA "Controller Approved", unread; MB''s header count 1',
           'ACA Controller Approved 0 | ACA Controller Approved 0 | 1',
           ISNULL((SELECT f.AlertTypeCode + ' ' + f.AlertTypeName + ' ' + CAST(f.ReadStatus AS VARCHAR(2)) FROM dbo.fn_DashboardAlerts(@MB) f WHERE f.AlertId = @A1), 'none') + ' | '
         + ISNULL((SELECT f.AlertTypeCode + ' ' + f.AlertTypeName + ' ' + CAST(f.ReadStatus AS VARCHAR(2)) FROM dbo.fn_DashboardAlerts(@MA) f WHERE f.AlertId = @A1), 'none') + ' | '
         + CAST((SELECT COUNT(*) FROM dbo.fn_DashboardAlerts(@MB) f WHERE f.ReadStatus = 0 AND f.HandledReason IS NULL) AS VARCHAR(4));
    DELETE FROM @E; INSERT INTO @E (EmailId) EXEC dbo.spr_GetAlertMailId @Code = 'ACA', @UserId = @CT1, @AgendaId = @I1;
    INSERT INTO @T SELECT 'R7: the decision mail (ACA) of item 1 goes to the rows of the alert, the Managers included, as before step 59',
           'zz59ct1 zz59ct2 zz59ma zz59mb zz59mc zz59ua',
           ISNULL(STUFF((SELECT ' ' + EmailId FROM @E WHERE EmailId LIKE 'zz59%' ORDER BY EmailId FOR XML PATH('')), 1, 1, ''), '-');

    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @MB, @DA, @C, @Mt, N'ZZ59 item 2';
    SET @I2 = (SELECT AgendaId FROM Agenda WHERE MeetingId = @Mt AND ShortText = N'ZZ59 item 2');
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail)
    EXEC spr_UpdateAgendaByAgendaId @AgendaId = @I2, @ShortText = N'ZZ59 item 2', @ProposedResolution = N'ZZ', @MgrComments = @E0,
         @ControllerComments = N'no', @ControllerApprovedStatus = 'Rejected', @MgrApprovedStatus = '', @UpdatedBy = @CT1;
    INSERT INTO @T SELECT 'R7: MB''s item 2 (MA and MC hold AMN rows), rejected by CT1: MA''s list shows ACR "Controller Rejected", unread',
           'Result 1, Reason 0; ACR Controller Rejected 0',
           ISNULL((SELECT Txt FROM @R), '-') + '; '
         + ISNULL((SELECT f.AlertTypeCode + ' ' + f.AlertTypeName + ' ' + CAST(f.ReadStatus AS VARCHAR(2)) FROM dbo.fn_DashboardAlerts(@MA) f
                   JOIN Alert_Master am ON am.AlertId = f.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @I2), 'none');

    ---------------------------------------------------------------------------
    -- 7. R7: a move to another department and back (owner answer Q3)
    ---------------------------------------------------------------------------
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @MA, @DA, @C, @Mt, N'ZZ59 item 5';
    SET @I5 = (SELECT AgendaId FROM Agenda WHERE MeetingId = @Mt AND ShortText = N'ZZ59 item 5');
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Ctl @I5, @CT1, @DB, N'ZZ59 item 5';
    EXEC #ZZ59_Rows @I5, @S OUTPUT;
    INSERT INTO @T SELECT 'R7 move: CT1 moves MA''s item 5 to B: MB (not a Manager of B) marked M and read; MC kept; MD a new unread AMN row; no row for MA (CT1''s own row as it was)',
           'Result 1, Reason 0; zz59ct1:U-- zz59ct2:U-- zz59ct3:U-- zz59mb:RNM zz59mc:UN- zz59md:UN- zz59ua:U--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + @S;
    INSERT INTO @T SELECT 'R7 move: MB''s list shows the marked row (AMN, M, by CT1); MD''s list shows AMN unread', 'AMN M zz59ct1 | AMN 0',
           ISNULL((SELECT f.AlertTypeCode + ' ' + f.HandledReason + ' ' + ISNULL(f.HandledByLogin, '-') FROM dbo.fn_DashboardAlerts(@MB) f
                   JOIN Alert_Master am ON am.AlertId = f.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @I5), 'none') + ' | '
         + ISNULL((SELECT f.AlertTypeCode + ' ' + CAST(f.ReadStatus AS VARCHAR(2)) FROM dbo.fn_DashboardAlerts(@MD) f
                   JOIN Alert_Master am ON am.AlertId = f.AlertId WHERE am.SourceType = 'Agenda' AND am.SourceTypeId = @I5), 'none');
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Ctl @I5, @CT1, @DA, N'ZZ59 item 5';
    EXEC #ZZ59_Rows @I5, @S OUTPUT;
    INSERT INTO @T SELECT 'R7 move back to A: MB''s row opened again (AMN, unread); MD marked M; MC kept; still no row for MA',
           'Result 1, Reason 0; zz59ct1:U-- zz59ct2:U-- zz59ct3:U-- zz59mb:UN- zz59mc:UN- zz59md:RNM zz59ua:U--',
           ISNULL((SELECT Txt FROM @R), '-') + '; ' + @S;

    -- Review finding (UD1d): another Manager's comment edit rewrites MgrApprovedBy (step 35); the move still follows the rule
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @MA, @DA, @C, @Mt, N'ZZ59 item 6';
    SET @n = (SELECT AgendaId FROM Agenda WHERE MeetingId = @Mt AND ShortText = N'ZZ59 item 6');
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Update', @n, @MB, @DA, @C, @Mt, N'ZZ59 item 6', N'ZZ59 note of MB';
    SET @Txt = ISNULL((SELECT Txt FROM @R), '-') + '; ' + CASE WHEN (SELECT MgrApprovedBy FROM Agenda WHERE AgendaId = @n) = @MB THEN 'MB' ELSE 'other' END;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Ctl @n, @CT1, @DB, N'ZZ59 item 6';
    EXEC #ZZ59_Rows @n, @S OUTPUT;
    INSERT INTO @T SELECT 'R7 move after another Manager''s comment edit: MB edits the comment of MA''s item 6 (MgrApprovedBy now MB), CT1 moves it to B: MB marked M, MC kept, MD a new AMN row',
           'Result 1, Reason 0; MB | Result 1, Reason 0; zz59ct1:U-- zz59ct2:U-- zz59ct3:U-- zz59mb:RNM zz59mc:UN- zz59md:UN- zz59ua:U--',
           @Txt + ' | ' + ISNULL((SELECT Txt FROM @R), '-') + '; ' + @S;

    ---------------------------------------------------------------------------
    -- 8. R7: a delete removes the rows; Agenda Finalisation removes them from the list
    ---------------------------------------------------------------------------
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC #ZZ59_Mgr 'Save', 0, @MA, @DA, @C, @Mt, N'ZZ59 item 4';
    SET @I4 = (SELECT AgendaId FROM Agenda WHERE MeetingId = @Mt AND ShortText = N'ZZ59 item 4');
    SET @n = (SELECT TOP 1 AlertId FROM Alert_Master WHERE SourceType = 'Agenda' AND SourceTypeId = @I4 ORDER BY AlertId DESC);
    SET @Txt = CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @n AND RowAlertTypeCode = 'AMN') AS VARCHAR(4));
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC dbo.spr_DeleteAgendaByAgendaId @AgendaId = @I4, @ActingUserId = @CT1;
    INSERT INTO @T SELECT 'R7 delete: item 4 had 2 AMN rows; deleted by CT1: no row of its alert left', '2; Result 1, Reason 0; 0',
           @Txt + '; ' + ISNULL((SELECT Txt FROM @R), '-') + '; ' + CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @n) AS VARCHAR(4));

    -- Step 69 (step PS1): the procedure checks the acting user (an active Controller, the Update Minutes page) and
    -- returns Result, Reason, ReasonDetail; before step 69 it took the meeting only
    IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateAlertByMeetingId')), '') LIKE '%ProcedureSweep-Step69%')
    BEGIN
        DECLARE @MeetingAlertsRow TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
        INSERT INTO @MeetingAlertsRow EXEC dbo.spr_UpdateAlertByMeetingId @MeetingId = @Mt, @ActingUserId = @CT1;
    END
    ELSE
        EXEC dbo.spr_UpdateAlertByMeetingId @MeetingId = @Mt;
    INSERT INTO @T SELECT 'R7 Update Minutes (spr_UpdateAlertByMeetingId): MB''s and MD''s lists hold no row of the meeting''s items any more', '0 0',
           CAST((SELECT COUNT(*) FROM dbo.fn_DashboardAlerts(@MB) f JOIN Alert_Master am ON am.AlertId = f.AlertId
                 JOIN Agenda a ON am.SourceType = 'Agenda' AND a.AgendaId = am.SourceTypeId WHERE a.MeetingId = @Mt) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM dbo.fn_DashboardAlerts(@MD) f JOIN Alert_Master am ON am.AlertId = f.AlertId
                 JOIN Agenda a ON am.SourceType = 'Agenda' AND a.AgendaId = am.SourceTypeId WHERE a.MeetingId = @Mt) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 9. R3 and the owner's addition: spr_GetManagerItemCreationMailId
    ---------------------------------------------------------------------------
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = @MA, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    INSERT INTO @T SELECT 'R3: an active Manager: Result 1; the active Controllers with an address (not CT3 without one, not the inactive one); every address once; no Manager, User or Admin',
           '1 0; zz59ct1 zz59ct2; 0 0',
           CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + '; '
         + ISNULL(STUFF((SELECT ' ' + EmailId FROM @E WHERE EmailId LIKE 'zz59%' ORDER BY EmailId FOR XML PATH('')), 1, 1, ''), '-') + '; '
         + CAST((SELECT COUNT(*) - COUNT(DISTINCT EmailId) FROM @E) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM @E e JOIN Users u ON u.EmailId = e.EmailId JOIN Roles r ON r.RoleId = u.RoleId
                 WHERE r.RoleCode <> 'controller' OR u.AccountStatus <> 1 OR u.IsSystem <> 0) AS VARCHAR(4));
    SET @Txt = '';
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = @UA, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = @CT1, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = @AD, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = @Sys, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    INSERT INTO @T SELECT 'Owner addition: a User, a Controller, an Admin and the system account: Reason 4, no rows (Result, Reason, rows)', '0 4 0, 0 4 0, 0 4 0, 0 4 0', @Txt;
    SET @Txt = '';
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = @MOff, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = NULL, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    DELETE FROM @E; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @E (EmailId) EXEC dbo.spr_GetManagerItemCreationMailId @ActingUserId = -1, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @E) AS VARCHAR(4));
    INSERT INTO @T SELECT 'Owner addition: an inactive Manager, no user (NULL) and an unknown id: Reason 8, no rows (Result, Reason, rows)', '0 8 0, 0 8 0, 0 8 0', @Txt;

END TRY
BEGIN CATCH
    INSERT INTO @T VALUES ('Unexpected error - tests after this point did not run', 'No error',
                           'Error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ' line ' + CAST(ERROR_LINE() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 300));
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

Report:
INSERT INTO #T (Test, Expected, Actual) SELECT Test, Expected, Actual FROM @T ORDER BY TestNo;
GO

-- Every identity counter as before the test (a rolled-back insert still moves it)
DECLARE @TableName SYSNAME, @SavedValue BIGINT, @SeedValue BIGINT, @IncrementValue BIGINT, @Sql NVARCHAR(400);
DECLARE IdentCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT TableName, SavedValue, SeedValue, IncrementValue FROM #Ident;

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
        EXEC sp_executesql @Sql;
    END

    FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
END

CLOSE IdentCursor;
DEALLOCATE IdentCursor;

-- Rows outside the test, after
DECLARE @After TABLE (Name VARCHAR(40), Value VARCHAR(100));
INSERT INTO @After
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem, EmailId)), 0) AS VARCHAR(12)) FROM Users
UNION ALL
SELECT 'Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(DepartmentId, StatusId)), 0) AS VARCHAR(12)) FROM Department
UNION ALL
SELECT 'Agenda', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AgendaId, AgendaStatusCode, DepartmentId, ShortText)), 0) AS VARCHAR(12)) FROM Agenda
UNION ALL
SELECT 'Alert_Master', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AlertId, AlertTypeCode, SourceTypeId)), 0) AS VARCHAR(12)) FROM Alert_Master
UNION ALL
SELECT 'Alert_User_Map', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AlertUserId, AlertId, UserId, ReadStatus, StatusId, HandledReason, HandledBy, RowAlertTypeCode)), 0) AS VARCHAR(12)) FROM Alert_User_Map
UNION ALL
SELECT 'Alert_Type', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AlertTypeCode, AlertTypeName, OrderNo)), 0) AS VARCHAR(12)) FROM Alert_Type;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before (count and checksum)', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: every identity counter that had a value is as before the test', '0 differ',
       CAST((SELECT COUNT(*) FROM #Ident i
             JOIN sys.tables t ON t.name = i.TableName
             JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12)) + ' differ';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the test: no ZZ59 user, department, committee, meeting or agenda item left', '0 0 0 0 0',
       CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz59%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'ZZ59%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode = 'Z59') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Meeting WHERE Place = 'ZZ59 test') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Agenda WHERE ShortText LIKE N'ZZ59%') AS VARCHAR(12));

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = 'SKIPPED' THEN 'SKIPPED'
            WHEN Actual = Expected THEN 'PASS'
            ELSE 'FAIL' END AS Status
FROM #T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND (Actual <> Expected OR Actual IS NULL) THEN 1 ELSE 0 END) AS Failed,
       SUM(CASE WHEN Actual = 'SKIPPED' THEN 1 ELSE 0 END) AS Skipped
FROM #T;

DROP TABLE #T;
DROP TABLE #Ident;
DROP TABLE #Before;
GO

SET NOEXEC OFF;
GO

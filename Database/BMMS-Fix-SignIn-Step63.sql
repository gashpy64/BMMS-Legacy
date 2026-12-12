/* ============================================================================
   BMMS - Sign-in, passwords and session (step 63, step SP1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: before release 1.1.0 and any client install the sign-in gaps are
   closed (requirement SP1, plan approved 2026-12-08 with the owner's
   choices). A fresh install starts from Reset Database, which seeds one
   login per role with the default password; until this step the change of
   that password was only a redirect at sign-in.

   Rules
     R1 Must change the password: Users.MustChangePassword (bit, default 0).
        Set to 1 by Reset Password (an Admin resets another user), by
        Reset Database for its six seed users, for every new user (Save on
        the User page) and by the application when a user signs in with the
        default password (spr_SetMustChangePassword). Cleared by the user's
        own change. While it is 1 the application opens only the page that
        asks for a new password.
     R2 Failed sign-ins: Users.FailedSignInCount (int, default 0) and
        Users.LockedUntil (datetime, NULL). spr_RecordSignInFailure counts a
        wrong password; at 5 in a row sign-in is paused for 15 minutes
        (LockedUntil = now + 15 minutes, the count back to 0) and one
        Audit_Trail_Master row is written (Users, SignInLock). A try while
        the pause lasts is refused and not counted. A successful sign-in
        sets the count to 0 (spr_RecordLoginByUserId). Reset Password by an
        Admin clears the count and the pause (one Audit_Trail_Master row
        when a pause was running). spr_sys_UnlockUser clears it from SSMS
        (db_owner only), for example for the protected system account,
        whose password no Admin may reset.
     R3 Every failed sign-in is one row of the new table Sign_In_Failure:
        the time, the client's address and a kind: F wrong password, L a
        try while the pause lasts, U a name that is no user. The login name
        is copied from Users, only for a name that exists ("(not a user)"
        otherwise); the typed password and an unknown typed name are never
        stored. No key to Users (a failure never blocks User Delete). Rows
        older than the setting LogRetentionDays (step 60; 90 when the row is
        missing or not valid) are deleted each time a row is written.
     R4 Users.SignInStamp (uniqueidentifier, default NEWID()): a new value
        at every password change or reset; the seed users of Reset Database
        get new values. spr_GetUserAccessState returns it with
        MustChangePassword; the session check of step 51 ends a session
        that holds another value.
     R5 User ID (Users.LoginName): spr_AddEditUser refuses on Save what the
        User page refuses: empty, more than 12 characters, a space, a full
        stop, a semicolon, a control character, a space at either end
        (Reason 36); a User ID another user has, whatever the capitals or
        the status (Reason 37). On Update the stored User ID is kept. The
        unique index UX_Users_LoginName backs the rule.

   Objects (marker SignIn-Step63)
     Users                       4 columns NEW (R1, R2, R4), each with a
                                 named default where it has one
     UX_Users_LoginName          NEW unique index on Users(LoginName)
     Sign_In_Failure             NEW table (R3)
     spr_GetUserByLoginName      REPLACED (step 1 text: + IsLocked)
     spr_RecordLoginByUserId     REPLACED (step 34 text: + count to 0)
     spr_GetUserAccessState      REPLACED (step 51 text: + 2 columns at
                                 the end)
     spr_ResetPasswordByUserId   REPLACED (stage 1 text: R1, R2, R4)
     spr_AddEditUser             REPLACED (step 56 text: R1, R5)
     spr_sys_ResetDatabase       REPLACED (step 62 text: R1, R3, R4)
     spr_RecordSignInFailure     NEW
     spr_SetMustChangePassword   NEW
     spr_sys_UnlockUser          NEW (run from SSMS by a db_owner)
   Every earlier marker in the replaced objects is kept.
   Data: none changed. The new columns start at 0, NULL and a new stamp for
   every user, so every open session ends at its next click once the SP1
   build is in place (the sign-in page says "Your access has changed").

   Install it BEFORE the SP1 build, in one maintenance window: the build
   before SP1 reads the new columns without using them; the SP1 build on a
   database without this step shows the safe error page on every page
   after sign-in (it fails closed), until this step is installed.

   Order: installed after step 62. It needs the markers of the steps that
   last replaced the six objects and stops otherwise, changing nothing. It
   also stops, changing nothing, while two users share a User ID (in the
   capitals the column's collation treats as equal) or more than one user
   has no User ID, and lists them: correct them on the User page first.
   Re-running an earlier step that replaces one of the six objects removes
   step 63 from it: step 63 reads Partly; run step 63 again.

   Safe to re-run. BMMS-Rollback-SignIn-Step63.sql puts back the six texts
   letter for letter and removes the new objects (roll the build back
   first). EXECUTE permission: the script grants nothing (CREATE OR ALTER
   keeps the permissions an object already has).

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
DECLARE @Duplicates NVARCHAR(1000) = N'';
DECLARE @NullLogins INT = 0;

SELECT @Missing = @Missing + m.Obj + N' (' + m.Marker + N') '
FROM (VALUES ('spr_GetUserByLoginName', 'retained for compatibility'), ('spr_RecordLoginByUserId', 'LoginName-Step34'),
             ('spr_GetUserAccessState', 'SessionCheck-Step51'), ('spr_ResetPasswordByUserId', 'UserProtection-Stage1'),
             ('spr_AddEditUser', 'UserProtection-Stage1'), ('spr_AddEditUser', 'UserHistory-Step39'),
             ('spr_AddEditUser', 'ManagerRelease-Step52'), ('spr_AddEditUser', 'DepartmentApprovers-Step53'),
             ('spr_AddEditUser', 'ManagerScope-Step54'), ('spr_AddEditUser', 'GovernanceLog-Step56'),
             ('spr_sys_ResetDatabase', 'FK#5-ManagerId-NULL'), ('spr_sys_ResetDatabase', 'SystemAccount3-Step18'),
             ('spr_sys_ResetDatabase', 'MemberTypes-Step21'), ('spr_sys_ResetDatabase', 'ResetSafe-Step29'),
             ('spr_sys_ResetDatabase', 'DefaultPassword-Step29'), ('spr_sys_ResetDatabase', 'SmtpDefault-Step30'),
             ('spr_sys_ResetDatabase', 'UserHistory-Step39'), ('spr_sys_ResetDatabase', 'GovernanceLog-Step56'),
             ('spr_sys_ResetDatabase', 'ManagerNewItem-Step59'), ('spr_sys_ResetDatabase', 'DefaultLogins-Step61'),
             ('spr_sys_ResetDatabase', 'RoleExecutive-Step62')) m(Obj, Marker)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + m.Obj)), '') NOT LIKE '%' + m.Marker + '%';

-- The User IDs the unique index would refuse (checked only while the index is not there yet)
IF (OBJECT_ID('dbo.Users', 'U') IS NOT NULL AND INDEXPROPERTY(OBJECT_ID('dbo.Users'), 'UX_Users_LoginName', 'IndexID') IS NULL)
BEGIN
    SELECT @Duplicates = @Duplicates + CASE WHEN @Duplicates = N'' THEN N'' ELSE N', ' END
                       + N'"' + CAST(d.LoginName AS NVARCHAR(50)) + N'" (UserId ' + d.Ids + N')'
    FROM (SELECT u.LoginName,
                 STUFF((SELECT ',' + CAST(x.UserId AS VARCHAR(12)) FROM dbo.Users x WHERE x.LoginName = u.LoginName
                        ORDER BY x.UserId FOR XML PATH('')), 1, 1, '') AS Ids
          FROM dbo.Users u
          WHERE u.LoginName IS NOT NULL
          GROUP BY u.LoginName
          HAVING COUNT(*) > 1) d;

    SET @NullLogins = (SELECT COUNT(*) FROM dbo.Users WHERE LoginName IS NULL);
END

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Missing <> N'')
BEGIN
    RAISERROR('A step before step 63 is not installed in "%s", or an earlier step was re-run: these objects lack these markers: %s. The steps are installed in order (BMMS-Check-InstalledSteps.sql shows which steps are installed; step 62 is needed). Nothing was changed.', 16, 1, @CurrentDatabase, @Missing);
    SET NOEXEC ON;
END
ELSE IF (COL_LENGTH('dbo.Users', 'IsSystem') IS NULL OR OBJECT_ID('dbo.App_Setting', 'U') IS NULL)
BEGIN
    RAISERROR('In "%s" the column Users.IsSystem (step 18) or the table App_Setting (step 16) is missing. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@Duplicates <> N'')
BEGIN
    RAISERROR('In "%s" these User IDs belong to more than one user: %s. Give each user a User ID of their own (User page), then run this script again. Nothing was changed.', 16, 1, @CurrentDatabase, @Duplicates);
    SET NOEXEC ON;
END
ELSE IF (@NullLogins > 1)
BEGIN
    RAISERROR('In "%s" %d users have no User ID (LoginName is NULL); the unique index allows one at most. Give them a User ID, then run this script again. Nothing was changed.', 16, 1, @CurrentDatabase, @NullLogins);
    SET NOEXEC ON;
END
ELSE IF (INDEXPROPERTY(OBJECT_ID('dbo.Users'), 'UX_Users_LoginName', 'IndexID') IS NOT NULL
         AND NOT EXISTS (SELECT 1 FROM sys.indexes i
                         WHERE i.object_id = OBJECT_ID('dbo.Users') AND i.name = 'UX_Users_LoginName' AND i.is_unique = 1
                           AND i.has_filter = 0
                           AND (SELECT COUNT(*) FROM sys.index_columns ic WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id) = 1
                           AND EXISTS (SELECT 1 FROM sys.index_columns ic WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id
                                       AND ic.key_ordinal = 1 AND COL_NAME(ic.object_id, ic.column_id) = 'LoginName')))
BEGIN
    RAISERROR('In "%s" an index UX_Users_LoginName exists with another definition (it should be unique, on LoginName only, without a filter). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (OBJECT_ID('dbo.Sign_In_Failure', 'U') IS NOT NULL
         AND (COL_LENGTH('dbo.Sign_In_Failure', 'FailedOn') IS NULL OR COL_LENGTH('dbo.Sign_In_Failure', 'Kind') IS NULL))
BEGIN
    RAISERROR('In "%s" a table Sign_In_Failure exists with other columns. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- Users: four columns (each added only when it is missing)
-------------------------------------------------------------------------------
IF (COL_LENGTH('dbo.Users', 'MustChangePassword') IS NULL)
BEGIN
    ALTER TABLE dbo.Users ADD MustChangePassword BIT NOT NULL CONSTRAINT DF_Users_MustChangePassword DEFAULT (0);
    PRINT 'Users.MustChangePassword added.';
END
IF (COL_LENGTH('dbo.Users', 'FailedSignInCount') IS NULL)
BEGIN
    ALTER TABLE dbo.Users ADD FailedSignInCount INT NOT NULL CONSTRAINT DF_Users_FailedSignInCount DEFAULT (0);
    PRINT 'Users.FailedSignInCount added.';
END
IF (COL_LENGTH('dbo.Users', 'LockedUntil') IS NULL)
BEGIN
    ALTER TABLE dbo.Users ADD LockedUntil DATETIME NULL;
    PRINT 'Users.LockedUntil added.';
END
IF (COL_LENGTH('dbo.Users', 'SignInStamp') IS NULL)
BEGIN
    ALTER TABLE dbo.Users ADD SignInStamp UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_Users_SignInStamp DEFAULT (NEWID());
    PRINT 'Users.SignInStamp added.';
END
GO

-------------------------------------------------------------------------------
-- The unique index on the User ID (case-insensitive through the column's collation)
-------------------------------------------------------------------------------
IF (INDEXPROPERTY(OBJECT_ID('dbo.Users'), 'UX_Users_LoginName', 'IndexID') IS NULL)
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UX_Users_LoginName ON dbo.Users (LoginName);
    PRINT 'Index UX_Users_LoginName created.';
END
GO

-------------------------------------------------------------------------------
-- Sign_In_Failure (new): one row per failed sign-in
-------------------------------------------------------------------------------
IF (OBJECT_ID('dbo.Sign_In_Failure', 'U') IS NULL)
BEGIN
    CREATE TABLE dbo.Sign_In_Failure
    (
        SignInFailureId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Sign_In_Failure PRIMARY KEY CLUSTERED,
        FailedOn DATETIME NOT NULL CONSTRAINT DF_Sign_In_Failure_FailedOn DEFAULT (GETDATE()),
        UserId INT NULL,
        LoginName VARCHAR(50) NOT NULL,
        ClientAddress VARCHAR(50) NULL,
        Kind CHAR(1) NOT NULL CONSTRAINT CK_Sign_In_Failure_Kind CHECK (Kind IN ('F', 'L', 'U'))
    );
    CREATE NONCLUSTERED INDEX IX_Sign_In_Failure_FailedOn ON dbo.Sign_In_Failure (FailedOn);
    PRINT 'Table Sign_In_Failure created.';
END
GO

-- spr_GetUserByLoginName (replaced)
GO
-------------------------------------------------------------------------------
-- Sign-in lookup (step 1, BMMS-Fix-Login-Procedures.sql; SignIn-Step63, step SP1)
-------------------------------------------------------------------------------
-- Lookup only, by LoginName (case-sensitive, as since step 1). The application verifies the password in C#
-- and writes the login audit row with spr_RecordLoginByUserId only after that. The signature of step 1 is
-- kept; @Password, @User_IP_Address and @Server_Url are ignored.
-- SignIn-Step63 (step SP1): the row also says whether sign-in is paused for the user (IsLocked = 1 while
-- Users.LockedUntil is later than the database server's time now), so the lock is judged by one clock only.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetUserByLoginName]
	@LoginName VARCHAR(50),
	@Password VARCHAR(MAX),          -- retained for compatibility; ignored
	@User_IP_Address VARCHAR(250),   -- retained for compatibility; ignored
	@Server_Url VARCHAR(250)         -- retained for compatibility; ignored
AS
BEGIN
	SET NOCOUNT ON;

	SELECT Users.*,
	(SELECT DesignationName FROM Designation WHERE DesignationId = Users.DesignationId) AS DesignationName,
	Roles.RoleCode,
	Roles.RoleName,
	CASE WHEN Users.LockedUntil > GETDATE() THEN 1 ELSE 0 END AS IsLocked
	FROM Users
	JOIN Roles ON Roles.RoleId = Users.RoleId
	WHERE
	Users.LoginName = @LoginName COLLATE SQL_Latin1_General_CP1_CS_AS;
END
GO

-- spr_RecordLoginByUserId (replaced)
GO
-- Successful login (LoginName-Step34): closes every earlier row of the user and writes a new open row, as in
-- step 1; the new row also carries the user's login ID (Users.LoginName, read here by @UserId; NULL when the id
-- has no user row). The parameters are those of step 1.
-- SignIn-Step63 (step SP1): a successful sign-in also ends the run of failed sign-ins: the count goes back to 0
-- and a pause that has ended is cleared. The Users row is read with UPDLOCK, HOLDLOCK: while a pause lasts
-- (LockedUntil later than now; another sign-in of the same user may have started it a moment ago) nothing
-- is recorded but one Sign_In_Failure row of kind L, and the result is 0, so the application refuses the
-- sign-in. Result 1: the login row was written. One result set: Result.
CREATE OR ALTER PROCEDURE [dbo].[spr_RecordLoginByUserId]
	@UserId INT,
	@User_IP_Address VARCHAR(250),
	@Server_Url VARCHAR(250)
AS
BEGIN
	DECLARE @LoginName VARCHAR(50);
	DECLARE @LockedUntil DATETIME;
	DECLARE @Now DATETIME;
	DECLARE @Result INT;
	DECLARE @OwnTransaction INT;
	DECLARE @ErrMsg NVARCHAR(2048);

	SET NOCOUNT ON;

	SET @Now = GETDATE();
	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION RecordLogin;

		SELECT @LoginName = LoginName, @LockedUntil = LockedUntil
		FROM Users WITH (UPDLOCK, HOLDLOCK)
		WHERE UserId = @UserId;

		IF (@LockedUntil > @Now)
		BEGIN
			-- SignIn-Step63: paused meanwhile; the sign-in is refused and counted as a try during the pause
			INSERT INTO Sign_In_Failure (FailedOn, UserId, LoginName, ClientAddress, Kind)
			VALUES (@Now, @UserId, ISNULL(@LoginName, ''), LEFT(@User_IP_Address, 50), 'L');
			SET @Result = 0;
		END
		ELSE
		BEGIN
			UPDATE [Audit_Trial_Login] SET [Login_Status] = 'C' WHERE [User_Id] = @UserId;

			UPDATE Users SET FailedSignInCount = 0, LockedUntil = NULL
			WHERE UserId = @UserId AND (FailedSignInCount <> 0 OR LockedUntil IS NOT NULL);

			INSERT INTO [Audit_Trial_Login]
				([User_Id], [Login_DateTime], [Login_Status], [User_IP_Address], [Server_Url], [Login_Name])
			VALUES
				(@UserId, @Now, 'O', @User_IP_Address, @Server_Url, @LoginName);
			SET @Result = 1;
		END

		IF (@OwnTransaction = 1)
			COMMIT TRANSACTION;
	END TRY
	BEGIN CATCH
		SET @ErrMsg = ERROR_MESSAGE();
		IF (@OwnTransaction = 1 AND @@TRANCOUNT > 0)
			ROLLBACK TRANSACTION;
		ELSE IF (@OwnTransaction = 0 AND XACT_STATE() = 1)
			ROLLBACK TRANSACTION RecordLogin;
		RAISERROR('%s', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Result AS Result;
END
GO

-- spr_GetUserAccessState (replaced)
GO
-------------------------------------------------------------------------------
-- Users - what a signed-in session is compared with on every request (SessionCheck-Step51)
-------------------------------------------------------------------------------
-- Read only. No row: the user is not in View_Users. DepartmentSet: Users.DepartmentId, "|", the open
-- User_Department rows by DepartmentId, the home row marked "h" (for example "4|4h,5").
-- SignIn-Step63 (step SP1): two more columns at the end. MustChangePassword (1: the user must choose a new
-- password before any other page) and SignInStamp (a new value whenever the password is changed or reset, and
-- for every user Reset Database seeds; a session that holds another value ends).
CREATE OR ALTER PROCEDURE [dbo].[spr_GetUserAccessState]
@UserId INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT v.UserId, v.RoleCode, v.RoleName, v.AccountStatus,
	       CASE WHEN ISNULL(CAST(v.IsSystem AS INT), 0) = 1 THEN 1 ELSE 0 END AS IsSystem,
	       CAST(ISNULL(CAST(v.DepartmentId AS VARCHAR(12)), '') + '|'
	            + ISNULL(STUFF((SELECT ',' + CAST(ud.DepartmentId AS VARCHAR(12)) + CASE WHEN ud.IsHome = 1 THEN 'h' ELSE '' END
	                            FROM dbo.User_Department ud
	                            WHERE ud.UserId = v.UserId AND ud.EffectiveTo IS NULL
	                            ORDER BY ud.DepartmentId
	                            FOR XML PATH('')), 1, 1, ''), '') AS VARCHAR(MAX)) AS DepartmentSet,
	       CASE WHEN u.MustChangePassword = 1 THEN 1 ELSE 0 END AS MustChangePassword,
	       u.SignInStamp
	FROM dbo.View_Users v
	JOIN dbo.Users u ON u.UserId = v.UserId
	WHERE v.UserId = @UserId;
END
GO

-- spr_ResetPasswordByUserId (replaced)
GO
-------------------------------------------------------------------------------
-- Users - reset / change password (UserProtection-Stage1; SignIn-Step63)
-------------------------------------------------------------------------------
-- The rule of UserProtection-Stage1 is unchanged (fn_UserChangeRefusal 'ResetPassword'; Reason 8 without an
-- acting user). One row Result, Reason, ReasonDetail.
-- SignIn-Step63 (step SP1), when the password is saved:
--   own change (@UpdatedBy = @UserId): MustChangePassword 0; the count of failed sign-ins and a pause are kept
--   reset by another user (an Admin): MustChangePassword 1 (the user chooses a new password at the next
--     sign-in); the count of failed sign-ins 0 and the pause cleared; when a pause was running, one
--     Audit_Trail_Master row (Users, SignInLock, "Unlocked by password reset", by the Admin)
--   both: a new SignInStamp, so every other open session of the user ends at its next click (the application
--     reads the new value again for the session that made an own change)
-- One transaction (a savepoint inside a caller's transaction).
CREATE OR ALTER PROCEDURE [dbo].[spr_ResetPasswordByUserId]
@UserId INT,
@Password VARCHAR(MAX),
@UpdatedBy INT,
@OutResult INT = NULL OUTPUT,
@OutReason INT = NULL OUTPUT
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @OwnTransaction INT;
DECLARE @OwnChange INT;
DECLARE @LockedUntil DATETIME;
DECLARE @ErrMsg NVARCHAR(2048);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;

	IF (@UpdatedBy IS NULL OR @UpdatedBy = 0)
		SET @Reason = 8;
	ELSE
		SET @Reason = dbo.fn_UserChangeRefusal(@UpdatedBy, @UserId, 'ResetPassword', NULL);

	IF (@Reason = 0)
	BEGIN
		SET @OwnChange = CASE WHEN @UpdatedBy = @UserId THEN 1 ELSE 0 END;

		IF (@@TRANCOUNT = 0)
			SET @OwnTransaction = 1;
		ELSE
			SET @OwnTransaction = 0;

		BEGIN TRY
			IF (@OwnTransaction = 1)
				BEGIN TRANSACTION;
			ELSE
				SAVE TRANSACTION ResetPassword;

			SET @LockedUntil = (SELECT LockedUntil FROM Users WITH (UPDLOCK, HOLDLOCK) WHERE UserId = @UserId);

			UPDATE Users SET
			Password = @Password,
			UpdatedOn = GETDATE(),
			UpdatedBy = @UpdatedBy,
			MustChangePassword = CASE WHEN @OwnChange = 1 THEN 0 ELSE 1 END,
			SignInStamp = NEWID(),
			FailedSignInCount = CASE WHEN @OwnChange = 1 THEN FailedSignInCount ELSE 0 END,
			LockedUntil = CASE WHEN @OwnChange = 1 THEN LockedUntil ELSE NULL END
			WHERE
			UserId = @UserId;

			SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;

			IF (@Result = 1 AND @OwnChange = 0 AND @LockedUntil > GETDATE())
				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Users', 'UserId', CAST(@UserId AS VARCHAR(12)), 'SignInLock',
					 'Paused until ' + CONVERT(VARCHAR(16), @LockedUntil, 120), 'Unlocked by password reset', @UpdatedBy, GETDATE());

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
				ROLLBACK TRANSACTION ResetPassword;

			RAISERROR('%s', 16, 1, @ErrMsg);
			RETURN;
		END CATCH
	END

	SET @OutResult = @Result;
	SET @OutReason = @Reason;

	SELECT @Result AS Result, @Reason AS Reason, CAST('' AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-- spr_AddEditUser (replaced)
GO
-------------------------------------------------------------------------------
-- Users - add / edit (UserProtection-Stage1; UserHistory-Step39)
-------------------------------------------------------------------------------
-- Save checks Create (acting user = @CreatedBy); Update checks Edit and, when the role really
-- changes, RoleChange (acting user = @UpdatedBy) (UserProtection-Stage1).
-- UserHistory-Step39: @DepartmentIds (optional, last) is the comma list of the user's departments:
-- digits and commas only, at most 2000 characters, each id at most 9 digits and a department that
-- exists; a department added by the list must be active. Only a Manager may have several; the home
-- department (@DepartmentId) must be in the list (Reason 23). NULL = not passed: a new user gets the
-- home department; an edit keeps the Manager's mappings and adds the home department. Every change is
-- written to User_Role / User_Department in the same transaction (rows dated today, by the acting
-- user). An inactive user's rows are left closed: only Users changes, Activate opens the rows.
-- A role change away from Manager closes his other departments (R) and is refused (Reason 24) when he
-- is the last active Manager of one of his departments with items waiting for a Manager, or when items
-- waiting at AC are routed to him; an edit that removes a department of a Manager checks that
-- department only. On success ReasonDetail is 'MappingsClosed:<names>' when departments were closed
-- by a role change away from Manager, otherwise ''.
-- ManagerRelease-Step52 (step MR1): the items routed to him are those fn_AgendaWaitingFor lets him approve, counted
-- apart by the meeting date (fn_ManagerReleaseRefusal Kinds 'P' and 'Q'). The Reason 24 ReasonDetail is
-- 'open:<n>|past:<n>|<department part>', the department part as before ('last active Manager of ...' or nothing).
-- DepartmentApprovers-Step53 (step UD1b): rule 12 refuses only for the items no other Manager of the department could
-- decide (fn_ManagerReleaseRefusal). When the change is allowed, his rows on the alerts of items at AC of the
-- departments he leaves are marked 'N' (no longer Manager of the department) in the same transaction, and the
-- successful ReasonDetail ends with '|Released:<n>:<department names>'. A Manager after the save (a new user, a role
-- changed to Manager, a department added) gets a row on the alert of every item waiting at AC in his departments
-- (spr_SetManagerAlertRows; his own 'N' row is opened again).
-- ManagerScope-Step54 (step UD1c): the Reporting Person (@ManagerId) must be one of fn_ReportingPersonAllowed for the
-- user's (home) department @DepartmentId: an active Controller or an active Manager of that department, never the
-- user himself; none (NULL or 0, "- Select -") stays allowed. Otherwise Reason 31 and nothing is saved, on Create
-- and on every Update (also when the Reporting Person is not changed).
-- GovernanceLog-Step56 (step GM1a): a new user and every change of the role, the home department, a Manager's
-- departments and the Reporting Person are written to Governance_Change_Log in the same transaction
-- (spr_WriteGovernanceUserChanges compares the user before and after the save); a save that changes none of them
-- writes nothing.
-- SignIn-Step63 (step SP1): on Save the User ID (@LoginName) follows the rule of the User page: 1 to 12
-- characters, no space, full stop or semicolon, no control character and no space at either end (Reason 36);
-- and no other user has it, whatever the capitals or the status (Reason 37; the unique index UX_Users_LoginName
-- backs it, and its error is answered as Reason 37). A new user must choose a new password at the first sign-in
-- (MustChangePassword 1). On Update the stored User ID is kept (the page does not change it); @LoginName is not
-- written.
CREATE OR ALTER PROCEDURE [dbo].[spr_AddEditUser]
@Code VARCHAR(50),
@UserId INT,
@UserName VARCHAR(50),
@DepartmentId INT,
@DesignationId INT,
@ManagerId INT,
@RoleId INT,
@EmailId VARCHAR(50),
@LoginName VARCHAR(50),
@Password VARCHAR(MAX),
@CreatedOn DATETIME,
@CreatedBy INT,
@UpdatedOn DATETIME,
@UpdatedBy INT,
@OutResult INT = NULL OUTPUT,
@OutReason INT = NULL OUTPUT,
@DepartmentIds VARCHAR(MAX) = NULL
AS
DECLARE @Result INT;
DECLARE @Reason INT;
DECLARE @Detail NVARCHAR(2000);
DECLARE @ActingUserId INT;
DECLARE @OldRoleId INT;
DECLARE @OldActive INT;
DECLARE @OwnTransaction INT;
DECLARE @Locked INT;
DECLARE @NewUserId INT;
DECLARE @IsManager INT;
DECLARE @WasManager INT;
DECLARE @Today DATE;
DECLARE @Now DATETIME;
DECLARE @Rest VARCHAR(MAX);
DECLARE @Pos INT;
DECLARE @Token VARCHAR(20);
DECLARE @ErrMsg NVARCHAR(2048);
DECLARE @ErrNo INT;   -- SignIn-Step63
DECLARE @Posted TABLE (DepartmentId INT NOT NULL PRIMARY KEY);
DECLARE @Wanted TABLE (DepartmentId INT NOT NULL PRIMARY KEY, IsHome BIT NOT NULL);
DECLARE @OpenNow TABLE (DepartmentId INT NOT NULL PRIMARY KEY, IsHome BIT NOT NULL, IsVirtual BIT NOT NULL);
DECLARE @OldDepartmentId INT;
DECLARE @Lost TABLE (DepartmentId INT NOT NULL PRIMARY KEY);
DECLARE @Refusal TABLE (Kind CHAR(1), DepartmentId INT NULL, DepartmentName NVARCHAR(200), Items INT);
DECLARE @Rel TABLE (DepartmentId INT NOT NULL PRIMARY KEY);   -- DepartmentApprovers-Step53
DECLARE @RelDept INT;
DECLARE @RelCount INT;
DECLARE @RelTotal INT;
DECLARE @GovOldManagerId INT;   -- GovernanceLog-Step56: the user before the save
DECLARE @GovOldDepts VARCHAR(MAX);
DECLARE @GovOldSummary NVARCHAR(1000);
DECLARE @GovOldLogin NVARCHAR(50);
DECLARE @GovOldName NVARCHAR(200);
BEGIN
	SET NOCOUNT ON;

	SET @Result = 0;
	SET @Reason = 0;
	SET @Detail = N'';
	SET @RelTotal = 0;
	SET @ActingUserId = CASE WHEN @Code = 'Save' THEN @CreatedBy ELSE @UpdatedBy END;
	SET @Today = CAST(GETDATE() AS DATE);
	SET @Now = GETDATE();
	SET @IsManager = CASE WHEN EXISTS (SELECT 1 FROM Roles WHERE RoleId = @RoleId AND RoleCode = 'manager') THEN 1 ELSE 0 END;

	-- The posted list, read as numbers only (UserHistory-Step39)
	IF (@DepartmentIds IS NOT NULL)
	BEGIN
		IF (LEN(@DepartmentIds) = 0 OR LEN(@DepartmentIds) > 2000 OR @DepartmentIds LIKE '%[^0-9,]%')
			SET @Detail = N'ListNotValid';
		ELSE
		BEGIN
			SET @Rest = @DepartmentIds + ',';
			WHILE (LEN(@Rest) > 0 AND @Detail = N'')
			BEGIN
				SET @Pos = CHARINDEX(',', @Rest);
				IF (@Pos <= 1 OR @Pos > 10)
					SET @Detail = N'ListNotValid';
				ELSE
				BEGIN
					SET @Token = LEFT(@Rest, @Pos - 1);
					SET @Rest = SUBSTRING(@Rest, @Pos + 1, LEN(@Rest));
					IF NOT EXISTS (SELECT 1 FROM @Posted WHERE DepartmentId = CAST(@Token AS INT))
						INSERT INTO @Posted (DepartmentId) VALUES (CAST(@Token AS INT));
				END
			END
		END

		IF (@Detail = N'' AND EXISTS (SELECT 1 FROM @Posted p WHERE NOT EXISTS (SELECT 1 FROM Department d WHERE d.DepartmentId = p.DepartmentId)))
			SET @Detail = N'DepartmentNotFound';
		ELSE IF (@Detail = N'' AND @IsManager = 0 AND (SELECT COUNT(*) FROM @Posted) > 1)
			SET @Detail = N'OneDepartmentOnly';
		ELSE IF (@Detail = N'' AND NOT EXISTS (SELECT 1 FROM @Posted WHERE DepartmentId = @DepartmentId))
			SET @Detail = N'HomeNotTicked';
	END

	IF (@ActingUserId IS NULL OR @ActingUserId = 0)
	BEGIN
		SET @Reason = 8;
		SET @Detail = N'';
	END
	ELSE IF (@Code = 'Save')
	BEGIN
		SET @Reason = dbo.fn_UserChangeRefusal(@ActingUserId, NULL, 'Create', @RoleId);

		IF (@Reason <> 0)
			SET @Detail = N'';
		ELSE IF (@Detail <> N'')
			SET @Reason = 23;
		ELSE IF (EXISTS (SELECT 1 FROM @Posted p JOIN Department d ON d.DepartmentId = p.DepartmentId WHERE ISNULL(d.StatusId, 0) <> 1))
		BEGIN
			SET @Reason = 23;
			SET @Detail = N'DepartmentInactive';
		END
		-- ManagerScope-Step54: the Reporting Person (Reason 31)
		ELSE IF (ISNULL(@ManagerId, 0) > 0
		         AND NOT EXISTS (SELECT 1 FROM dbo.fn_ReportingPersonAllowed(@DepartmentId, NULL) rp WHERE rp.UserId = @ManagerId))
		BEGIN
			SET @Reason = 31;
			SET @Detail = N'';
		END

		-- SignIn-Step63: the User ID rule of the User page (Reason 36), then no other user with it (Reason 37)
		IF (@Reason = 0
		    AND (@LoginName IS NULL OR LEN(@LoginName) = 0 OR LEN(@LoginName) > 12
		         OR DATALENGTH(@LoginName) <> DATALENGTH(LTRIM(RTRIM(@LoginName)))
		         OR @LoginName LIKE '%[ .;]%'
		         OR PATINDEX('%[' + CHAR(1) + '-' + CHAR(31) + CHAR(127) + ']%', @LoginName COLLATE Latin1_General_BIN) > 0
		         OR CHARINDEX(CHAR(0), @LoginName COLLATE Latin1_General_BIN) > 0))
		BEGIN
			SET @Reason = 36;
			SET @Detail = N'';
		END
		ELSE IF (@Reason = 0
		         AND EXISTS (SELECT 1 FROM Users
		                     WHERE LoginName COLLATE SQL_Latin1_General_CP1_CI_AS = @LoginName COLLATE SQL_Latin1_General_CP1_CI_AS))
		BEGIN
			SET @Reason = 37;
			SET @Detail = N'';
		END

		IF (@Reason = 0)
		BEGIN
			IF (@@TRANCOUNT = 0)
				SET @OwnTransaction = 1;
			ELSE
				SET @OwnTransaction = 0;

			BEGIN TRY
				IF (@OwnTransaction = 1)
					BEGIN TRANSACTION;
				ELSE
					SAVE TRANSACTION AddUser;

				INSERT INTO Users
				(UserName, DepartmentId, DesignationId, ManagerId,
					RoleId, EmailId, LoginName, Password, AccountStatus, CreatedOn, CreatedBy, MustChangePassword)
				VALUES
				(@UserName, @DepartmentId, @DesignationId, @ManagerId,
					@RoleId, @EmailId, @LoginName, @Password, 1, @CreatedOn, @CreatedBy, 1);   -- SignIn-Step63

				SET @NewUserId = SCOPE_IDENTITY();

				INSERT INTO User_Role (UserId, RoleId, EffectiveFrom, CreatedOn, CreatedBy)
				VALUES (@NewUserId, @RoleId, @Today, @Now, @ActingUserId);

				INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy)
				VALUES (@NewUserId, @DepartmentId, 1, @Today, @Now, @ActingUserId);

				INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy)
				SELECT @NewUserId, p.DepartmentId, 0, @Today, @Now, @ActingUserId
				FROM @Posted p
				WHERE p.DepartmentId <> @DepartmentId;

				-- DepartmentApprovers-Step53: a new Manager gets his rows of the items waiting at AC in his departments
				IF (@IsManager = 1)
					EXEC dbo.spr_SetManagerAlertRows @UserId = @NewUserId, @ActingUserId = @ActingUserId;

				-- GovernanceLog-Step56: the new user in the governance change log
				EXEC dbo.spr_WriteGovernanceUserChanges @ActingUserId = @ActingUserId, @Source = 'spr_AddEditUser',
				     @UserId = @NewUserId, @Existed = 0;

				SET @Result = 1;

				IF (@OwnTransaction = 1)
					COMMIT TRANSACTION;
			END TRY
			BEGIN CATCH
				SET @ErrMsg = ERROR_MESSAGE();
				SET @ErrNo = ERROR_NUMBER();

				IF (@OwnTransaction = 1)
				BEGIN
					IF (@@TRANCOUNT > 0)
						ROLLBACK TRANSACTION;
				END
				ELSE IF (XACT_STATE() = 1)
					ROLLBACK TRANSACTION AddUser;

				-- SignIn-Step63: another save took the User ID in the meantime (the unique index): Reason 37
				IF (@ErrNo IN (2601, 2627) AND @ErrMsg LIKE '%UX_Users_LoginName%' AND XACT_STATE() <> -1)
				BEGIN
					SET @Result = 0;
					SET @Reason = 37;
					SET @Detail = N'';
				END
				ELSE
				BEGIN
					RAISERROR('%s', 16, 1, @ErrMsg);
					RETURN;
				END
			END CATCH
		END
	END
	ELSE IF (@Code = 'Update')
	BEGIN
		IF (@@TRANCOUNT = 0)
			SET @OwnTransaction = 1;
		ELSE
			SET @OwnTransaction = 0;

		BEGIN TRY
			IF (@OwnTransaction = 1)
				BEGIN TRANSACTION;
			ELSE
				SAVE TRANSACTION EditUser;

			SELECT @OldRoleId = RoleId, @OldDepartmentId = DepartmentId, @OldActive = ISNULL(AccountStatus, 0)
			FROM Users WITH (UPDLOCK, HOLDLOCK) WHERE UserId = @UserId;

			-- GovernanceLog-Step56: the user before the save, for the governance change log
			SELECT @GovOldManagerId = ManagerId, @GovOldLogin = LoginName, @GovOldName = UserName FROM Users WHERE UserId = @UserId;
			SET @GovOldDepts = dbo.fn_GovernanceDeptList(@UserId);
			SET @GovOldSummary = dbo.fn_GovernanceUserSummary(@UserId);

			SET @WasManager = CASE WHEN EXISTS (SELECT 1 FROM Roles WHERE RoleId = @OldRoleId AND RoleCode = 'manager') THEN 1 ELSE 0 END;

			-- Rule 2 under concurrency (only a role change can break it here)
			IF (ISNULL(@OldRoleId, -1) <> ISNULL(@RoleId, -1))
				SELECT @Locked = COUNT(*) FROM Users WITH (UPDLOCK, HOLDLOCK)
				WHERE AccountStatus = 1
				AND RoleId IN (SELECT RoleId FROM Roles WHERE RoleCode IN ('admin', 'controller'));

			SET @Reason = dbo.fn_UserChangeRefusal(@ActingUserId, @UserId, 'Edit', NULL);

			IF (@Reason = 0 AND ISNULL(@OldRoleId, -1) <> ISNULL(@RoleId, -1))
				SET @Reason = dbo.fn_UserChangeRefusal(@ActingUserId, @UserId, 'RoleChange', @RoleId);

			IF (@Reason <> 0)
				SET @Detail = N'';
			ELSE IF (@Detail <> N'' AND @OldActive = 1)
				SET @Reason = 23;
			ELSE IF (@OldActive <> 1)
				-- An inactive user keeps closed rows: the list is not used (Activate opens the rows)
				SET @Detail = N'';

			IF (@Reason = 0 AND @OldActive = 1)
			BEGIN
				-- The open rows today, and the rows wanted after the save
				INSERT INTO @OpenNow (DepartmentId, IsHome, IsVirtual)
				SELECT DepartmentId, MAX(CAST(IsHome AS INT)), 0 FROM User_Department WITH (UPDLOCK, HOLDLOCK)
				WHERE UserId = @UserId AND EffectiveTo IS NULL
				GROUP BY DepartmentId;

				-- A user without an open department row (inserted directly, as the older test scripts do) counts
				-- as mapped to the department in Users: a row is written only when it changes
				IF NOT EXISTS (SELECT 1 FROM @OpenNow) AND @OldDepartmentId IS NOT NULL
					INSERT INTO @OpenNow (DepartmentId, IsHome, IsVirtual) VALUES (@OldDepartmentId, 1, 1);

				IF (@DepartmentIds IS NOT NULL)
					INSERT INTO @Wanted (DepartmentId, IsHome)
					SELECT DepartmentId, CASE WHEN DepartmentId = @DepartmentId THEN 1 ELSE 0 END FROM @Posted;
				ELSE IF (@IsManager = 1)
					INSERT INTO @Wanted (DepartmentId, IsHome)
					SELECT DepartmentId, CASE WHEN DepartmentId = @DepartmentId THEN 1 ELSE 0 END FROM @OpenNow
					UNION
					SELECT @DepartmentId, 1 WHERE NOT EXISTS (SELECT 1 FROM @OpenNow WHERE DepartmentId = @DepartmentId);
				ELSE
					INSERT INTO @Wanted (DepartmentId, IsHome) VALUES (@DepartmentId, 1);

				-- A department added by the list must be active
				IF EXISTS (SELECT 1 FROM @Posted p JOIN Department d ON d.DepartmentId = p.DepartmentId
				           WHERE ISNULL(d.StatusId, 0) <> 1
				             AND NOT EXISTS (SELECT 1 FROM @OpenNow o WHERE o.DepartmentId = p.DepartmentId))
				BEGIN
					SET @Reason = 23;
					SET @Detail = N'DepartmentInactive';
				END
			END

			-- ManagerScope-Step54: the Reporting Person (Reason 31), checked on every Update
			IF (@Reason = 0 AND ISNULL(@ManagerId, 0) > 0
			    AND NOT EXISTS (SELECT 1 FROM dbo.fn_ReportingPersonAllowed(@DepartmentId, @UserId) rp WHERE rp.UserId = @ManagerId))
			BEGIN
				SET @Reason = 31;
				SET @Detail = N'';
			END

			-- Rule 12: a Manager who leaves departments
			IF (@Reason = 0 AND @OldActive = 1 AND @WasManager = 1)
			BEGIN
				IF (@IsManager = 0)
					INSERT INTO @Lost (DepartmentId) SELECT DepartmentId FROM @OpenNow;
				ELSE
					INSERT INTO @Lost (DepartmentId)
					SELECT o.DepartmentId FROM @OpenNow o WHERE NOT EXISTS (SELECT 1 FROM @Wanted w WHERE w.DepartmentId = o.DepartmentId);

				IF (EXISTS (SELECT 1 FROM @Lost) OR @IsManager = 0)
				BEGIN
					-- Two Managers of one department changing at the same time are serialised here
					SELECT @Locked = COUNT(*) FROM User_Department WITH (UPDLOCK, HOLDLOCK)
					WHERE EffectiveTo IS NULL AND DepartmentId IN (SELECT DepartmentId FROM @Lost);

					IF (@IsManager = 0)
						INSERT INTO @Refusal (Kind, DepartmentId, DepartmentName, Items)
						SELECT Kind, DepartmentId, DepartmentName, Items FROM dbo.fn_ManagerReleaseRefusal(@UserId, NULL, 1);
					ELSE
						INSERT INTO @Refusal (Kind, DepartmentId, DepartmentName, Items)
						SELECT f.Kind, f.DepartmentId, f.DepartmentName, f.Items
						FROM @Lost l
						CROSS APPLY dbo.fn_ManagerReleaseRefusal(@UserId, l.DepartmentId, 0) f;

					IF EXISTS (SELECT 1 FROM @Refusal)
					BEGIN
						SET @Reason = 24;
						-- ManagerRelease-Step52: 'open:<n>|past:<n>|' and then the department part as before ('last active
						-- Manager of <names with counts>', or nothing). open: Kind 'P', past: Kind 'Q'. The page builds the message.
						SET @Detail = N'open:' + CAST(ISNULL((SELECT SUM(Items) FROM @Refusal WHERE Kind = 'P'), 0) AS NVARCHAR(12))
						            + N'|past:' + CAST(ISNULL((SELECT SUM(Items) FROM @Refusal WHERE Kind = 'Q'), 0) AS NVARCHAR(12))
						            + N'|'
						            + ISNULL(N'last active Manager of '
						              + STUFF((SELECT N', ' + r.DepartmentName + N' (' + CAST(r.Items AS NVARCHAR(12))
						                              + CASE WHEN r.Items = 1 THEN N' item waiting)' ELSE N' items waiting)' END
						                       FROM @Refusal r WHERE r.Kind = 'D' ORDER BY r.DepartmentName
						                       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N'');
						SET @Detail = LEFT(@Detail, 2000);
					END
				END
			END

			IF (@Reason = 0)
			BEGIN
				UPDATE Users SET
				UserName = @UserName,
				DepartmentId = @DepartmentId,
				DesignationId = @DesignationId,
				ManagerId = @ManagerId,
				RoleId = @RoleId,
				EmailId = @EmailId,
				-- SignIn-Step63: the stored LoginName is kept
				UpdatedOn = @UpdatedOn,
				UpdatedBy = @UpdatedBy
				WHERE
				UserId = @UserId;

				SET @Result = CASE WHEN @@ROWCOUNT = 1 THEN 1 ELSE 0 END;

				-- History (UserHistory-Step39): active users only
				IF (@Result = 1 AND @OldActive = 1)
				BEGIN
					IF (ISNULL(@OldRoleId, -1) <> ISNULL(@RoleId, -1))
					BEGIN
						UPDATE User_Role SET EffectiveTo = @Today, ClosedOn = @Now, ClosedBy = @ActingUserId, CloseReason = 'C'
						WHERE UserId = @UserId AND EffectiveTo IS NULL;

						INSERT INTO User_Role (UserId, RoleId, EffectiveFrom, CreatedOn, CreatedBy)
						VALUES (@UserId, @RoleId, @Today, @Now, @ActingUserId);
					END

					IF (@WasManager = 1 AND @IsManager = 0)
						SET @Detail = ISNULL(N'MappingsClosed:'
						              + STUFF((SELECT N', ' + d.DepartmentName FROM @OpenNow o JOIN Department d ON d.DepartmentId = o.DepartmentId
						                       WHERE o.IsVirtual = 0
						                         AND NOT EXISTS (SELECT 1 FROM @Wanted w WHERE w.DepartmentId = o.DepartmentId)
						                       ORDER BY d.DepartmentName
						                       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N'');

					-- Close the rows that go away or whose home flag changes
					UPDATE ud SET EffectiveTo = @Today, ClosedOn = @Now, ClosedBy = @ActingUserId,
					       CloseReason = CASE WHEN @WasManager = 1 AND @IsManager = 0 AND w.DepartmentId IS NULL THEN 'R' ELSE 'C' END
					FROM User_Department ud
					LEFT JOIN @Wanted w ON w.DepartmentId = ud.DepartmentId
					WHERE ud.UserId = @UserId AND ud.EffectiveTo IS NULL
					  AND (w.DepartmentId IS NULL OR w.IsHome <> ud.IsHome);

					-- Open the rows that are wanted and not open (nor unchanged in Users, for a user without rows)
					INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy)
					SELECT @UserId, w.DepartmentId, w.IsHome, @Today, @Now, @ActingUserId
					FROM @Wanted w
					WHERE NOT EXISTS (SELECT 1 FROM User_Department ud
					                  WHERE ud.UserId = @UserId AND ud.DepartmentId = w.DepartmentId AND ud.EffectiveTo IS NULL)
					  AND NOT EXISTS (SELECT 1 FROM @OpenNow o
					                  WHERE o.IsVirtual = 1 AND o.DepartmentId = w.DepartmentId AND o.IsHome = w.IsHome);

					-- DepartmentApprovers-Step53: his waiting approval alerts of the departments he leaves are closed for him
					-- ('N'); rule 12 above has made sure another Manager of the department still has them
					IF (@WasManager = 1)
					BEGIN
						INSERT INTO @Rel (DepartmentId)
						SELECT DISTINCT a.DepartmentId
						FROM Alert_User_Map m
						JOIN Alert_Master am ON am.AlertId = m.AlertId
						JOIN Agenda a ON am.SourceType = 'Agenda' AND a.AgendaId = am.SourceTypeId
						WHERE m.UserId = @UserId AND m.HandledReason IS NULL AND a.AgendaStatusCode = 'AC'
						  AND a.DepartmentId IS NOT NULL
						  AND (@IsManager = 0 OR a.DepartmentId IN (SELECT l.DepartmentId FROM @Lost l));

						SET @RelDept = (SELECT MIN(DepartmentId) FROM @Rel);
						WHILE (@RelDept IS NOT NULL)
						BEGIN
							EXEC dbo.spr_SetManagerAlertRows @UserId = @UserId, @DepartmentId = @RelDept, @Release = 1,
							     @ActingUserId = @ActingUserId, @Released = @RelCount OUTPUT;
							SET @RelTotal = @RelTotal + ISNULL(@RelCount, 0);
							SET @RelDept = (SELECT MIN(DepartmentId) FROM @Rel WHERE DepartmentId > @RelDept);
						END
					END

					-- DepartmentApprovers-Step53: a Manager (new role, or a department added) gets his rows of the items
					-- waiting at AC in his departments
					IF (@IsManager = 1)
						EXEC dbo.spr_SetManagerAlertRows @UserId = @UserId, @ActingUserId = @ActingUserId;
				END

				-- GovernanceLog-Step56: what this save changed, in the governance change log (nothing when nothing changed)
				IF (@Result = 1)
					EXEC dbo.spr_WriteGovernanceUserChanges @ActingUserId = @ActingUserId, @Source = 'spr_AddEditUser',
					     @UserId = @UserId, @Existed = 1, @OldActive = @OldActive, @OldRoleId = @OldRoleId,
					     @OldHome = @OldDepartmentId, @OldManagerId = @GovOldManagerId, @OldDepts = @GovOldDepts,
					     @OldSummary = @GovOldSummary, @OldLogin = @GovOldLogin, @OldName = @GovOldName;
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
				ROLLBACK TRANSACTION EditUser;

			RAISERROR('%s', 16, 1, @ErrMsg);
			RETURN;
		END CATCH
	END

	IF (@Result <> 1 AND @Reason = 0)
		SET @Detail = N'';

	-- DepartmentApprovers-Step53: '|Released:<n>:<department names>' at the end of a successful detail
	IF (@Result = 1 AND @RelTotal > 0)
		SET @Detail = LEFT(@Detail + N'|Released:' + CAST(@RelTotal AS NVARCHAR(12)) + N':'
		              + ISNULL(STUFF((SELECT N', ' + CAST(d.DepartmentName AS NVARCHAR(200)) FROM @Rel r
		                              JOIN Department d ON d.DepartmentId = r.DepartmentId ORDER BY d.DepartmentName
		                              FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(2000)'), 1, 2, N''), N''), 2000);

	SET @OutResult = @Result;
	SET @OutReason = @Reason;

	SELECT @Result AS Result, @Reason AS Reason, CAST(@Detail AS NVARCHAR(2000)) AS ReasonDetail;
END
GO

-- spr_sys_ResetDatabase (replaced)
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
-- SignIn-Step63 (step SP1): the six seed users must choose a new password at the first sign-in
-- (MustChangePassword 1); each gets a new SignInStamp (the column default), so a session opened before the reset
-- ends at its next click; the failed sign-ins (Sign_In_Failure) are cleared with the login audit. Nothing else changes.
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
	DELETE FROM Sign_In_Failure;          -- SignIn-Step63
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
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem],[MustChangePassword])
VALUES ('admin', 1, 1, NULL, 1, '', 'admin', '100000.gURba0Xwa3iXhBwkFEi/hA==.yxFedi3Cfs3FLcDlU7oWXp94eY15AGoU4AN+c3tf8j0=', 1, GETDATE(), 1, GETDATE(), 1, 1, 1);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem],[MustChangePassword])
VALUES ('Controller', 1, 2, NULL, 2, 'controller@example.invalid', 'controller', '100000.QcDvazIat4fcHJw+tivVTg==.dLQDFP7A1cYcAcaYsIvwlXFsZv8lAYDJIVqwDUWNBJ8=', 1, GETDATE(), 1, GETDATE(), 1, 0, 1);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem],[MustChangePassword])
VALUES ('Manager', 1, 5, NULL, 3, 'manager@example.invalid', 'manager', '100000.pJ5r7xUvCSnGHp+32dpp4w==.ity6i4nc8MrUUoy2nnHfxy17AZp61+bNYkvs1gYQLhI=', 1, GETDATE(), 1, GETDATE(), 1, 0, 1);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem],[MustChangePassword])
VALUES ('User', 1, 6, (SELECT u.UserId FROM [Users] u WHERE u.LoginName = 'manager'), 4, 'user@example.invalid', 'user', '100000.UfrmZn5v9zOs6DlxPdFy9Q==.qHS0QM1qZuYJfnITWbrNUucDryAyVLNz1HdnnDcxLbc=', 1, GETDATE(), 1, GETDATE(), 1, 0, 1);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem],[MustChangePassword])
VALUES ('Management', 1, 10, NULL, 5, 'management@example.invalid', 'management', '100000.ZAgTswwZ/PKcC/YsbYP44A==.vdTBmLhiQa1gUbJIce9l+otVWMeFzh30ZgKBMZQC7dY=', 1, GETDATE(), 1, GETDATE(), 1, 0, 1);

INSERT INTO [Users]
([UserName],[DepartmentId],[DesignationId],[ManagerId],[RoleId],[EmailId],[LoginName],[Password]
           ,[AccountStatus],[CreatedOn],[CreatedBy],[UpdatedOn],[UpdatedBy],[IsSystem],[MustChangePassword])
VALUES ('Executive', 1, 8, NULL, 6, 'executive@example.invalid', 'executive', '100000.ml5alHyS6e4UtnqkXtJf0Q==.GNtpN1QX4BKhsXBLWGyWFk8FhjMD4T7nk5rNy1n59Ts=', 1, GETDATE(), 1, GETDATE(), 1, 0, 1);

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

-------------------------------------------------------------------------------
-- spr_RecordSignInFailure (new)
-------------------------------------------------------------------------------
-- Sign-in - one failed sign-in (SignIn-Step63, step SP1)
-- @UserId: the user whose User ID was typed; NULL (or an id that is no user) when the name is no user.
-- @ClientAddress: the browser's address as the web server saw it (the first 50 characters are kept).
-- A user whose pause still runs: kind L, not counted. Otherwise kind F and the count goes up by one; at 5 the pause
-- starts (LockedUntil = now + 15 minutes, the count back to 0) with one Audit_Trail_Master row (Users, SignInLock, by
-- the user). No user: kind U, LoginName '(not a user)': the typed name is never stored. Then the rows older than the
-- setting LogRetentionDays (30 to 730; 90 when the row is missing or not valid) are deleted.
-- One transaction (a savepoint inside a caller's transaction). One row: Kind, IsLocked (1: the user is paused now).
CREATE OR ALTER PROCEDURE [dbo].[spr_RecordSignInFailure]
@UserId INT,
@ClientAddress VARCHAR(250)
AS
DECLARE @Kind CHAR(1);
DECLARE @Found INT;
DECLARE @Login VARCHAR(50);
DECLARE @LockedUntil DATETIME;
DECLARE @Count INT;
DECLARE @NewLockedUntil DATETIME;
DECLARE @Now DATETIME;
DECLARE @Keep INT;
DECLARE @KeepText VARCHAR(250);
DECLARE @OwnTransaction INT;
DECLARE @ErrMsg NVARCHAR(2048);
BEGIN
	SET NOCOUNT ON;

	SET @Now = GETDATE();
	SET @NewLockedUntil = NULL;

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION SignInFailure;

		SELECT @Login = LoginName, @LockedUntil = LockedUntil, @Count = FailedSignInCount
		FROM Users WITH (UPDLOCK, HOLDLOCK)
		WHERE UserId = @UserId;
		SET @Found = @@ROWCOUNT;

		IF (@Found = 0)
		BEGIN
			SET @Kind = 'U';
			SET @UserId = NULL;
			SET @Login = '(not a user)';
		END
		ELSE IF (@LockedUntil > @Now)
			SET @Kind = 'L';
		ELSE
		BEGIN
			SET @Kind = 'F';
			SET @Count = ISNULL(@Count, 0) + 1;

			IF (@Count >= 5)
			BEGIN
				SET @NewLockedUntil = DATEADD(MINUTE, 15, @Now);

				UPDATE Users SET FailedSignInCount = 0, LockedUntil = @NewLockedUntil WHERE UserId = @UserId;

				INSERT INTO [Audit_Trail_Master]
				   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
				VALUES
					('UP', 'Users', 'UserId', CAST(@UserId AS VARCHAR(12)), 'SignInLock', '',
					 'Paused until ' + CONVERT(VARCHAR(16), @NewLockedUntil, 120) + ' after 5 failed sign-ins', @UserId, @Now);
			END
			ELSE
				-- a pause that has ended is cleared with the count
				UPDATE Users SET FailedSignInCount = @Count, LockedUntil = NULL WHERE UserId = @UserId;
		END

		INSERT INTO Sign_In_Failure (FailedOn, UserId, LoginName, ClientAddress, Kind)
		VALUES (@Now, @UserId, ISNULL(@Login, ''), LEFT(@ClientAddress, 50), @Kind);

		-- Retention: the setting of step 60 (LogRetentionDays), as for the log files
		SET @KeepText = (SELECT SettingValue FROM App_Setting WHERE SettingCode = 'LogRetentionDays');
		SET @Keep = CASE WHEN LEN(ISNULL(@KeepText, '')) BETWEEN 2 AND 3 AND @KeepText NOT LIKE '%[^0-9]%'
		                 THEN CAST(@KeepText AS INT) ELSE 90 END;
		IF (@Keep < 30 OR @Keep > 730)
			SET @Keep = 90;

		DELETE FROM Sign_In_Failure WHERE FailedOn < DATEADD(DAY, -@Keep, CAST(@Now AS DATE));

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
			ROLLBACK TRANSACTION SignInFailure;

		RAISERROR('%s', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT @Kind AS Kind,
	       CASE WHEN @NewLockedUntil IS NOT NULL OR @LockedUntil > @Now THEN 1 ELSE 0 END AS IsLocked;
END
GO

-------------------------------------------------------------------------------
-- spr_SetMustChangePassword (new)
-------------------------------------------------------------------------------
-- Sign-in - the user signed in with the default password: from now on the user must choose a new password before
-- any other page (SignIn-Step63, step SP1). Sets Users.MustChangePassword to 1; nothing else. No row returned.
CREATE OR ALTER PROCEDURE [dbo].[spr_SetMustChangePassword]
@UserId INT
AS
BEGIN
	SET NOCOUNT ON;

	UPDATE Users SET MustChangePassword = 1 WHERE UserId = @UserId AND MustChangePassword = 0;
END
GO

-------------------------------------------------------------------------------
-- spr_sys_UnlockUser (new)
-------------------------------------------------------------------------------
-- Support - ends the sign-in pause of one user and sets the count of failed sign-ins to 0 (SignIn-Step63, step SP1).
-- Run from SSMS by a member of db_owner (the application's login is not one), for example for the protected system
-- account, whose password no Admin may reset: EXEC dbo.spr_sys_UnlockUser @LoginName = '<User ID>';
-- When a pause was running, one Audit_Trail_Master row (Users, SignInLock, by the protected system account).
-- One transaction (a savepoint inside a caller's transaction) with TRY/CATCH: the unlock is never saved without its
-- audit row; on an error the unlock is rolled back and the error is raised again. One row: the message.
CREATE OR ALTER PROCEDURE [dbo].[spr_sys_UnlockUser]
@LoginName VARCHAR(50)
AS
DECLARE @UserId INT;
DECLARE @LockedUntil DATETIME;
DECLARE @Count INT;
DECLARE @Sys INT;
DECLARE @WasPaused INT;
DECLARE @ErrMsg NVARCHAR(2048);
DECLARE @OwnTransaction INT;
BEGIN
	SET NOCOUNT ON;

	IF (ISNULL(IS_MEMBER('db_owner'), 0) <> 1)
	BEGIN
		RAISERROR('Only a member of db_owner can run spr_sys_UnlockUser (from SSMS). Nothing was changed.', 16, 1);
		RETURN;
	END

	IF (NOT EXISTS (SELECT 1 FROM Users WHERE LoginName = @LoginName))
	BEGIN
		RAISERROR('No user has the User ID "%s". Nothing was changed.', 16, 1, @LoginName);
		RETURN;
	END

	SET @Sys = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);

	IF (@@TRANCOUNT = 0)
		SET @OwnTransaction = 1;
	ELSE
		SET @OwnTransaction = 0;

	BEGIN TRY
		IF (@OwnTransaction = 1)
			BEGIN TRANSACTION;
		ELSE
			SAVE TRANSACTION UnlockUser;

		SELECT @UserId = UserId, @LockedUntil = LockedUntil, @Count = FailedSignInCount
		FROM Users WITH (UPDLOCK, HOLDLOCK)
		WHERE LoginName = @LoginName;

		SET @WasPaused = CASE WHEN @LockedUntil > GETDATE() THEN 1 ELSE 0 END;

		UPDATE Users SET FailedSignInCount = 0, LockedUntil = NULL WHERE UserId = @UserId;

		IF (@WasPaused = 1)
			INSERT INTO [Audit_Trail_Master]
			   ([Audit_Type],[Audit_Table], [Key_Field], [Key_Value], [Field_Name],[Old_Value], [New_Value], [Update_By], [Update_On])
			VALUES
				('UP', 'Users', 'UserId', CAST(@UserId AS VARCHAR(12)), 'SignInLock',
				 'Paused until ' + CONVERT(VARCHAR(16), @LockedUntil, 120), 'Unlocked from SSMS (spr_sys_UnlockUser)', ISNULL(@Sys, @UserId), GETDATE());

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
			ROLLBACK TRANSACTION UnlockUser;

		RAISERROR('spr_sys_UnlockUser: nothing was changed (rolled back): %s', 16, 1, @ErrMsg);
		RETURN;
	END CATCH

	SELECT CASE WHEN @WasPaused = 1 THEN 'The sign-in pause of "' + @LoginName + '" has ended; the user can sign in now.'
	            ELSE 'Sign-in was not paused for "' + @LoginName + '"; the count of failed sign-ins (' + CAST(ISNULL(@Count, 0) AS VARCHAR(12)) + ') is now 0.' END AS Message;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Lacking NVARCHAR(2000) = N'';

SELECT @Lacking = @Lacking + o.Name + N' '
FROM (VALUES ('spr_GetUserByLoginName'), ('spr_RecordLoginByUserId'), ('spr_GetUserAccessState'), ('spr_ResetPasswordByUserId'),
             ('spr_AddEditUser'), ('spr_sys_ResetDatabase'), ('spr_RecordSignInFailure'), ('spr_SetMustChangePassword'),
             ('spr_sys_UnlockUser')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%SignIn-Step63%';

IF (COL_LENGTH('dbo.Users', 'MustChangePassword') IS NULL) SET @Lacking = @Lacking + N'Users.MustChangePassword ';
IF (COL_LENGTH('dbo.Users', 'FailedSignInCount') IS NULL) SET @Lacking = @Lacking + N'Users.FailedSignInCount ';
IF (COL_LENGTH('dbo.Users', 'LockedUntil') IS NULL) SET @Lacking = @Lacking + N'Users.LockedUntil ';
IF (COL_LENGTH('dbo.Users', 'SignInStamp') IS NULL) SET @Lacking = @Lacking + N'Users.SignInStamp ';
IF (INDEXPROPERTY(OBJECT_ID('dbo.Users'), 'UX_Users_LoginName', 'IsUnique') IS NULL
    OR INDEXPROPERTY(OBJECT_ID('dbo.Users'), 'UX_Users_LoginName', 'IsUnique') <> 1) SET @Lacking = @Lacking + N'UX_Users_LoginName ';
IF (OBJECT_ID('dbo.Sign_In_Failure', 'U') IS NULL) SET @Lacking = @Lacking + N'Sign_In_Failure ';

IF (@Lacking = N'')
    PRINT 'Step 63 installed. Install the SP1 build now (in the same maintenance window).';
ELSE
    RAISERROR('Step 63 is not complete: %s. Check the messages above.', 16, 1, @Lacking);
GO

SET NOEXEC OFF;
GO

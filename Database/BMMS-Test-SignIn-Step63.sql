/* ============================================================================
   BMMS - Tests for BMMS-Fix-SignIn-Step63.sql (step 63, step SP1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-SignIn-Step63.sql, on the TEST
   COPY (BMMS_Test). It stops if step 63 is not installed, and on a
   database named BMMS.

   Part 1, read only:
     * the marker SignIn-Step63 in the nine objects; every earlier marker
       of the six replaced objects kept; no THROW in the nine
     * the four Users columns (type, NULL, default), the unique index
       UX_Users_LoginName on LoginName only, the table Sign_In_Failure
     * spr_GetUserAccessState returns its eight columns (the two new at the
       end); spr_sys_ResetDatabase seeds MustChangePassword 1 for the six
       users and clears Sign_In_Failure; spr_sys_UnlockUser is for
       db_owner only
   Part 2, inside one transaction that is ROLLED BACK, with made-up users
   zz63..., through the real procedures:
     * spr_AddEditUser Save: a new user must change the password; a User ID
       in other capitals, empty, 13 characters, with a space, a full stop,
       a semicolon, a tab or a space at either end is refused (Reasons 37
       and 36) and saves nothing; 12 characters are accepted; Update keeps
       the stored User ID; the unique index refuses a case variant
     * spr_RecordSignInFailure: 4 wrong passwords count 4; the 5th pauses
       sign-in for 15 minutes (count 0, one audit row); a try during the
       pause is kind L and not counted; a name that is no user is kind U
       with no name stored; spr_GetUserByLoginName says IsLocked; an ended
       pause is cleared by the next failure; spr_RecordLoginByUserId
       refuses (Result 0, kind L) while a pause lasts, otherwise sets the
       count to 0 (Result 1); rows older than LogRetentionDays are deleted
     * spr_ResetPasswordByUserId: an Admin's reset sets MustChangePassword,
       clears the count and the pause (one audit row), gives a new stamp;
       the own change clears MustChangePassword and gives a new stamp;
       spr_SetMustChangePassword sets it; spr_GetUserAccessState returns
       both values
     * Change Password (owner 2026-12-08): spr_GetUserByUserId gives the
       columns the old-password check reads; a wrong old password counts
       as a failed sign-in
     * spr_sys_UnlockUser ends a pause with one audit row; when the audit
       row cannot be written (a CHECK constraint of the test) the error is
       raised and the unlock is rolled back
   After the rollback: Users, Audit_Trail_Master and Sign_In_Failure as
   before, no zz63 user left, every identity counter put back.

   Result: one grid, one row per check. Status should be PASS for every
   row. SKIPPED means a lookup row needed for the checks does not exist.

   It has no USE line: select the database in SSMS first (the test copy). It
   stops if the current database name does not start with "BMMS", or is
   BMMS. Written for compatibility level 100. Plain ASCII.
   From the command line use sqlcmd -I (quoted identifiers ON).
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the test copy of the BMMS database and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@CurrentDatabase = 'BMMS')
BEGIN
    RAISERROR('Current database is "%s". This test runs on the test copy only (for example BMMS_Test). Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_RecordSignInFailure')), '') NOT LIKE '%SignIn-Step63%'
         OR COL_LENGTH('dbo.Users', 'SignInStamp') IS NULL)
BEGIN
    RAISERROR('Step 63 is not installed in "%s". Run BMMS-Fix-SignIn-Step63.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(600), Actual VARCHAR(600));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));
DECLARE @F TABLE (Kind CHAR(1), IsLocked INT);
DECLARE @L TABLE (Result INT);
DECLARE @M TABLE (Message NVARCHAR(400));
DECLARE @A TABLE (UserId INT, RoleCode VARCHAR(50), RoleName VARCHAR(50), AccountStatus INT, IsSystem INT, DepartmentSet VARCHAR(MAX),
                  MustChangePassword INT, SignInStamp UNIQUEIDENTIFIER);
DECLARE @Ident TABLE (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);

DECLARE @Now DATETIME = GETDATE();
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 AND AccountStatus = 1 ORDER BY UserId);
DECLARE @UserRoleId INT = (SELECT TOP 1 RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @DepartmentId INT = (SELECT TOP 1 DepartmentId FROM Department WHERE StatusId = 1 ORDER BY DepartmentId);
DECLARE @DesignationId INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);

DECLARE @U1 INT, @Before INT, @Stamp1 UNIQUEIDENTIFIER, @Stamp2 UNIQUEIDENTIFIER, @Locked DATETIME, @Bad VARCHAR(50), @i INT;
DECLARE @A1 VARCHAR(600), @A2 VARCHAR(600), @Err INT;
DECLARE @AuditBefore INT, @FailBefore INT, @Old INT, @Recent INT;
DECLARE @UsersBefore VARCHAR(40), @AuditRowsBefore VARCHAR(40), @FailRowsBefore VARCHAR(40);
DECLARE @TableName SYSNAME, @SavedValue BIGINT, @SeedValue BIGINT, @IncrementValue BIGINT, @Sql NVARCHAR(400);
DECLARE @Big NVARCHAR(MAX);
DECLARE @Reset NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), '');
DECLARE @Unlock NVARCHAR(MAX) = ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_UnlockUser')), '');

-------------------------------------------------------------------------------
-- Part 1 - read only
-------------------------------------------------------------------------------
INSERT INTO @T SELECT 'Marker SignIn-Step63 in the nine objects', '9',
       CAST((SELECT COUNT(*) FROM (VALUES ('spr_GetUserByLoginName'), ('spr_RecordLoginByUserId'), ('spr_GetUserAccessState'),
                 ('spr_ResetPasswordByUserId'), ('spr_AddEditUser'), ('spr_sys_ResetDatabase'), ('spr_RecordSignInFailure'),
                 ('spr_SetMustChangePassword'), ('spr_sys_UnlockUser')) o(Name)
             WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%SignIn-Step63%') AS VARCHAR(4));

INSERT INTO @T SELECT 'Earlier markers kept in the six replaced objects (missing)', '',
       ISNULL(STUFF((SELECT ' ' + m.Obj + '(' + m.Marker + ')'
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
              WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + m.Obj)), '') NOT LIKE '%' + m.Marker + '%'
              FOR XML PATH('')), 1, 1, ''), '');

INSERT INTO @T SELECT 'No THROW in the nine objects (compatibility level 100)', '0',
       CAST((SELECT COUNT(*) FROM (VALUES ('spr_GetUserByLoginName'), ('spr_RecordLoginByUserId'), ('spr_GetUserAccessState'),
                 ('spr_ResetPasswordByUserId'), ('spr_AddEditUser'), ('spr_sys_ResetDatabase'), ('spr_RecordSignInFailure'),
                 ('spr_SetMustChangePassword'), ('spr_sys_UnlockUser')) o(Name)
             WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%THROW%') AS VARCHAR(4));

INSERT INTO @T SELECT 'Users: the four columns (type, nullable, default)',
       'FailedSignInCount int 0 ((0)); LockedUntil datetime 1 -; MustChangePassword bit 0 ((0)); SignInStamp uniqueidentifier 0 (newid())',
       ISNULL(STUFF((SELECT '; ' + c.name + ' ' + TYPE_NAME(c.user_type_id) + ' ' + CAST(c.is_nullable AS VARCHAR(1)) + ' '
                            + ISNULL(OBJECT_DEFINITION(c.default_object_id), '-')
                     FROM sys.columns c
                     WHERE c.object_id = OBJECT_ID('dbo.Users') AND c.name IN ('MustChangePassword', 'FailedSignInCount', 'LockedUntil', 'SignInStamp')
                     ORDER BY c.name FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 2, ''), '');

INSERT INTO @T SELECT 'UX_Users_LoginName: unique, no filter, on LoginName only', '1 0 LoginName',
       ISNULL((SELECT CAST(i.is_unique AS VARCHAR(1)) + ' ' + CAST(i.has_filter AS VARCHAR(1)) + ' '
                      + STUFF((SELECT ',' + COL_NAME(ic.object_id, ic.column_id) FROM sys.index_columns ic
                               WHERE ic.object_id = i.object_id AND ic.index_id = i.index_id ORDER BY ic.key_ordinal
                               FOR XML PATH('')), 1, 1, '')
               FROM sys.indexes i WHERE i.object_id = OBJECT_ID('dbo.Users') AND i.name = 'UX_Users_LoginName'), 'none');

INSERT INTO @T SELECT 'Sign_In_Failure: columns, the kind check, the index on FailedOn',
       'SignInFailureId,FailedOn,UserId,LoginName,ClientAddress,Kind 1 1',
       ISNULL(STUFF((SELECT ',' + c.name FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.Sign_In_Failure') ORDER BY c.column_id
                     FOR XML PATH('')), 1, 1, ''), 'none') + ' '
     + CAST((SELECT COUNT(*) FROM sys.check_constraints WHERE name = 'CK_Sign_In_Failure_Kind') AS VARCHAR(4)) + ' '
     + CAST((SELECT COUNT(*) FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.Sign_In_Failure') AND name = 'IX_Sign_In_Failure_FailedOn') AS VARCHAR(4));

INSERT INTO @T SELECT 'spr_sys_ResetDatabase: 6 seeds with MustChangePassword 1; Sign_In_Failure cleared', '6 1',
       CAST((LEN(@Reset) - LEN(REPLACE(@Reset, '[IsSystem],[MustChangePassword])', ''))) / LEN('[IsSystem],[MustChangePassword])') AS VARCHAR(4)) + ' '
     + CASE WHEN @Reset LIKE '%DELETE FROM Sign_In_Failure;%' THEN '1' ELSE '0' END;

INSERT INTO @T SELECT 'spr_sys_UnlockUser refuses anyone outside db_owner', '1',
       CASE WHEN @Unlock LIKE '%IS_MEMBER(''db_owner'')%' THEN '1' ELSE '0' END;

IF (@Sys IS NULL OR @UserRoleId IS NULL OR @DepartmentId IS NULL OR @DesignationId IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, the User role, an active department or a designation is missing', 'PASS', 'SKIPPED');
    GOTO Report;
END

INSERT INTO @A EXEC spr_GetUserAccessState @UserId = @Sys;
INSERT INTO @T SELECT 'spr_GetUserAccessState: eight columns, the two new ones as stored', '1 1',
       CAST((SELECT COUNT(*) FROM @A) AS VARCHAR(4)) + ' '
     + CASE WHEN EXISTS (SELECT 1 FROM @A a JOIN Users u ON u.UserId = a.UserId
                         WHERE a.SignInStamp = u.SignInStamp AND a.MustChangePassword = CASE WHEN u.MustChangePassword = 1 THEN 1 ELSE 0 END)
            THEN '1' ELSE '0' END;

-- Before the test: rows and identity counters (put back and compared after the rollback)
INSERT INTO @Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';

SET @UsersBefore = (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, UserName, LoginName, RoleId, AccountStatus,
                           MustChangePassword, FailedSignInCount, LockedUntil, SignInStamp)), 0) AS VARCHAR(12)) FROM Users);
SET @AuditRowsBefore = (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master);
SET @FailRowsBefore = (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(SignInFailureId), 0) AS VARCHAR(12)) FROM Sign_In_Failure);

-------------------------------------------------------------------------------
-- Part 2 - inside a transaction that is rolled back
-------------------------------------------------------------------------------
BEGIN TRANSACTION;

BEGIN TRY
    -- A new user (Save): must change the password
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ63 Test', @DepartmentId = @DepartmentId,
        @DesignationId = @DesignationId, @ManagerId = NULL, @RoleId = @UserRoleId, @EmailId = 'zz63@example.invalid',
        @LoginName = 'zz63a', @Password = 'x', @CreatedOn = @Now, @CreatedBy = @Sys, @UpdatedOn = @Now, @UpdatedBy = @Sys;
    SET @U1 = (SELECT UserId FROM Users WHERE LoginName = 'zz63a');
    INSERT INTO @T SELECT 'Save zz63a: Result 1; MustChangePassword 1; count 0; no pause', '1 1 0 -',
           CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + ' '
         + ISNULL((SELECT CAST(CAST(MustChangePassword AS INT) AS VARCHAR(1)) + ' ' + CAST(FailedSignInCount AS VARCHAR(4)) + ' '
                          + ISNULL(CONVERT(VARCHAR(20), LockedUntil, 120), '-') FROM Users WHERE UserId = @U1), 'no user');

    -- The User ID rule (Reason 36) and the duplicate (Reason 37); nothing saved
    SET @Before = (SELECT COUNT(*) FROM Users);
    SET @A1 = '';
    DECLARE BadCursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT v FROM (VALUES ('ZZ63A'), (''), ('zz63abcdefgh1'), ('zz 63'), ('zz.63'), ('zz;63'), (' zz63b'), ('zz63c '),
                              ('zz63' + CHAR(9)), ('zz63' + CHAR(127))) b(v);
    OPEN BadCursor;
    FETCH NEXT FROM BadCursor INTO @Bad;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        DELETE FROM @R;
        INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ63 Bad', @DepartmentId = @DepartmentId,
            @DesignationId = @DesignationId, @ManagerId = NULL, @RoleId = @UserRoleId, @EmailId = 'zz63bad@example.invalid',
            @LoginName = @Bad, @Password = 'x', @CreatedOn = @Now, @CreatedBy = @Sys, @UpdatedOn = @Now, @UpdatedBy = @Sys;
        SET @A1 = @A1 + CASE WHEN @A1 = '' THEN '' ELSE ' ' END
                + CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + '/' + CAST((SELECT TOP 1 Reason FROM @R) AS VARCHAR(4));
        FETCH NEXT FROM BadCursor INTO @Bad;
    END
    CLOSE BadCursor;
    DEALLOCATE BadCursor;
    -- the NULL User ID
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ63 Bad', @DepartmentId = @DepartmentId,
        @DesignationId = @DesignationId, @ManagerId = NULL, @RoleId = @UserRoleId, @EmailId = 'zz63bad@example.invalid',
        @LoginName = NULL, @Password = 'x', @CreatedOn = @Now, @CreatedBy = @Sys, @UpdatedOn = @Now, @UpdatedBy = @Sys;
    SET @A1 = @A1 + ' ' + CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + '/' + CAST((SELECT TOP 1 Reason FROM @R) AS VARCHAR(4));
    INSERT INTO @T SELECT 'Save refused: ZZ63A (37); empty, 13 chars, space, full stop, semicolon, space at either end, tab, DEL, NULL (36); nothing saved',
           '0/37 0/36 0/36 0/36 0/36 0/36 0/36 0/36 0/36 0/36 0/36 +0',
           @A1 + ' +' + CAST((SELECT COUNT(*) FROM Users) - @Before AS VARCHAR(4));

    DELETE FROM @R;
    INSERT INTO @R EXEC spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = 'ZZ63 Twelve', @DepartmentId = @DepartmentId,
        @DesignationId = @DesignationId, @ManagerId = NULL, @RoleId = @UserRoleId, @EmailId = 'zz63t@example.invalid',
        @LoginName = 'zz63abcdefgh', @Password = 'x', @CreatedOn = @Now, @CreatedBy = @Sys, @UpdatedOn = @Now, @UpdatedBy = @Sys;
    INSERT INTO @T SELECT 'Save a 12-character User ID (zz63abcdefgh): Result 1', '1 1',
           CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM Users WHERE LoginName = 'zz63abcdefgh') AS VARCHAR(4));

    -- Update keeps the stored User ID
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_AddEditUser @Code = 'Update', @UserId = @U1, @UserName = 'ZZ63 Test', @DepartmentId = @DepartmentId,
        @DesignationId = @DesignationId, @ManagerId = NULL, @RoleId = @UserRoleId, @EmailId = 'zz63@example.invalid',
        @LoginName = 'zz63renamed', @Password = '', @CreatedOn = @Now, @CreatedBy = @Sys, @UpdatedOn = @Now, @UpdatedBy = @Sys;
    INSERT INTO @T SELECT 'Update with another @LoginName: Result 1, the User ID stays zz63a', '1 zz63a',
           CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + ' ' + ISNULL((SELECT LoginName FROM Users WHERE UserId = @U1), '-');

    -- The unique index refuses a case variant written directly
    SET @Err = 0;
    BEGIN TRY
        SAVE TRANSACTION DirectInsert;
        INSERT INTO Users (UserName, DepartmentId, DesignationId, RoleId, EmailId, LoginName, Password, AccountStatus, IsSystem)
        VALUES ('ZZ63 Direct', @DepartmentId, @DesignationId, @UserRoleId, '', 'ZZ63A', 'x', 1, 0);
    END TRY
    BEGIN CATCH
        SET @Err = ERROR_NUMBER();
        IF (XACT_STATE() = 1)
            ROLLBACK TRANSACTION DirectInsert;
    END CATCH
    INSERT INTO @T SELECT 'A direct INSERT of ZZ63A is refused by UX_Users_LoginName (error 2601)', '2601', CAST(@Err AS VARCHAR(12));

    -- Failed sign-ins
    SET @AuditBefore = (SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12)));
    SET @i = 1;
    WHILE (@i <= 4)
    BEGIN
        DELETE FROM @F;
        INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = @U1, @ClientAddress = '192.0.2.63';
        SET @i = @i + 1;
    END
    INSERT INTO @T SELECT '4 wrong passwords: kind F, not paused, count 4, no pause', 'F 0 4 -',
           (SELECT TOP 1 Kind + ' ' + CAST(IsLocked AS VARCHAR(1)) FROM @F) + ' '
         + (SELECT CAST(FailedSignInCount AS VARCHAR(4)) + ' ' + ISNULL(CONVERT(VARCHAR(20), LockedUntil, 120), '-') FROM Users WHERE UserId = @U1);

    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = @U1, @ClientAddress = '192.0.2.63';
    SET @Locked = (SELECT LockedUntil FROM Users WHERE UserId = @U1);
    INSERT INTO @T SELECT 'The 5th: paused (IsLocked 1), count 0, LockedUntil 15 minutes on, one audit row SignInLock', 'F 1 0 15 1',
           (SELECT TOP 1 Kind + ' ' + CAST(IsLocked AS VARCHAR(1)) FROM @F) + ' '
         + (SELECT CAST(FailedSignInCount AS VARCHAR(4)) FROM Users WHERE UserId = @U1) + ' '
         + CASE WHEN DATEDIFF(SECOND, GETDATE(), @Locked) BETWEEN 14 * 60 AND 15 * 60 THEN '15'
                ELSE ISNULL(CAST(DATEDIFF(SECOND, GETDATE(), @Locked) AS VARCHAR(12)) + 's', '-') END + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock'
                 AND Key_Value = CAST(@U1 AS VARCHAR(12)) AND New_Value LIKE 'Paused until %after 5 failed sign-ins') - @AuditBefore AS VARCHAR(4));

    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = @U1, @ClientAddress = '192.0.2.63';
    INSERT INTO @T SELECT 'A try during the pause: kind L, IsLocked 1, count still 0, LockedUntil unchanged', 'L 1 0 same',
           (SELECT TOP 1 Kind + ' ' + CAST(IsLocked AS VARCHAR(1)) FROM @F) + ' '
         + (SELECT CAST(FailedSignInCount AS VARCHAR(4)) + ' ' + CASE WHEN LockedUntil = @Locked THEN 'same' ELSE 'changed' END FROM Users WHERE UserId = @U1);

    DELETE FROM @A;
    INSERT INTO @T SELECT 'Sign_In_Failure rows of zz63a: 5 F and 1 L, the login copied, the address kept', '5 1 zz63a 192.0.2.63',
           CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE UserId = @U1 AND Kind = 'F') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE UserId = @U1 AND Kind = 'L') AS VARCHAR(4)) + ' '
         + ISNULL((SELECT TOP 1 LoginName + ' ' + ISNULL(ClientAddress, '-') FROM Sign_In_Failure WHERE UserId = @U1), '-');

    -- spr_GetUserByLoginName: IsLocked from the procedure itself (its last column)
    SET @A1 = '';
    BEGIN TRY
        DECLARE @Cols NVARCHAR(MAX);
        SELECT @Cols = ISNULL(@Cols + N', ', N'') + QUOTENAME(c.name) + N' ' +
                       CASE WHEN TYPE_NAME(c.user_type_id) IN ('varchar', 'nvarchar', 'char', 'nchar', 'varbinary')
                            THEN TYPE_NAME(c.user_type_id) + N'(' + CASE WHEN c.max_length = -1 THEN N'MAX'
                                 WHEN TYPE_NAME(c.user_type_id) IN ('nvarchar', 'nchar') THEN CAST(c.max_length / 2 AS NVARCHAR(6))
                                 ELSE CAST(c.max_length AS NVARCHAR(6)) END + N')'
                            ELSE TYPE_NAME(c.user_type_id) END + N' NULL'
        FROM sys.columns c WHERE c.object_id = OBJECT_ID('dbo.Users') ORDER BY c.column_id;
        SET @Big = N'CREATE TABLE #G (' + @Cols + N', DesignationName VARCHAR(250) NULL, RoleCode VARCHAR(50) NULL, RoleName VARCHAR(50) NULL, IsLocked INT NULL);'
                 + N' INSERT INTO #G EXEC spr_GetUserByLoginName @LoginName = ''zz63a'', @Password = '''', @User_IP_Address = '''', @Server_Url = '''';'
                 + N' SELECT @x = CAST(COUNT(*) AS VARCHAR(4)) + '' '' + ISNULL(CAST(MAX(IsLocked) AS VARCHAR(1)), ''-'') FROM #G; DROP TABLE #G;';
        EXEC sp_executesql @Big, N'@x VARCHAR(600) OUTPUT', @x = @A1 OUTPUT;
    END TRY
    BEGIN CATCH
        SET @A1 = 'error ' + ERROR_MESSAGE();
    END CATCH
    INSERT INTO @T SELECT 'spr_GetUserByLoginName zz63a during the pause: one row, IsLocked 1', '1 1', @A1;

    -- A name that is no user
    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = NULL, @ClientAddress = '192.0.2.64';
    SET @A1 = (SELECT TOP 1 Kind + ' ' + CAST(IsLocked AS VARCHAR(1)) FROM @F);
    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = 2147483000, @ClientAddress = '192.0.2.64';
    INSERT INTO @T SELECT 'No user (NULL; an id that is no user): kind U, no UserId, LoginName (not a user)', 'U 0 U 2 2',
           @A1 + ' ' + (SELECT TOP 1 Kind FROM @F) + ' '
         + CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE ClientAddress = '192.0.2.64' AND Kind = 'U' AND UserId IS NULL) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE ClientAddress = '192.0.2.64' AND LoginName = '(not a user)') AS VARCHAR(4));

    -- A sign-in that passed the password check while the pause began meanwhile (security-reviewer): refused
    DELETE FROM @L;
    INSERT INTO @L EXEC spr_RecordLoginByUserId @UserId = @U1, @User_IP_Address = '192.0.2.66', @Server_Url = 'http://localhost/';
    INSERT INTO @T SELECT 'spr_RecordLoginByUserId during the pause: Result 0, one row of kind L, no login row, pause and count unchanged', '0 1 0 same 0',
           ISNULL(CAST((SELECT TOP 1 Result FROM @L) AS VARCHAR(4)), '-') + ' '
         + CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE UserId = @U1 AND Kind = 'L' AND ClientAddress = '192.0.2.66') AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trial_Login WHERE User_Id = @U1 AND User_IP_Address = '192.0.2.66') AS VARCHAR(4)) + ' '
         + (SELECT CASE WHEN LockedUntil = @Locked THEN 'same' ELSE 'changed' END + ' ' + CAST(FailedSignInCount AS VARCHAR(4)) FROM Users WHERE UserId = @U1);

    -- The pause ends: the next failure counts 1 and clears the old LockedUntil
    UPDATE Users SET LockedUntil = DATEADD(MINUTE, -1, GETDATE()) WHERE UserId = @U1;
    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = @U1, @ClientAddress = '192.0.2.63';
    INSERT INTO @T SELECT 'After the pause: kind F, IsLocked 0, count 1, LockedUntil cleared', 'F 0 1 -',
           (SELECT TOP 1 Kind + ' ' + CAST(IsLocked AS VARCHAR(1)) FROM @F) + ' '
         + (SELECT CAST(FailedSignInCount AS VARCHAR(4)) + ' ' + ISNULL(CONVERT(VARCHAR(20), LockedUntil, 120), '-') FROM Users WHERE UserId = @U1);

    -- A successful sign-in sets the count to 0
    DELETE FROM @L;
    INSERT INTO @L EXEC spr_RecordLoginByUserId @UserId = @U1, @User_IP_Address = '192.0.2.63', @Server_Url = 'http://localhost/';
    INSERT INTO @T SELECT 'spr_RecordLoginByUserId: Result 1, count 0, no pause; one open login row with the address', '1 0 - 1',
           ISNULL(CAST((SELECT TOP 1 Result FROM @L) AS VARCHAR(4)), '-') + ' ' + (SELECT CAST(FailedSignInCount AS VARCHAR(4)) + ' ' + ISNULL(CONVERT(VARCHAR(20), LockedUntil, 120), '-') FROM Users WHERE UserId = @U1) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trial_Login WHERE User_Id = @U1 AND Login_Status = 'O' AND User_IP_Address = '192.0.2.63') AS VARCHAR(4));

    -- Retention: a row older than LogRetentionDays is deleted at the next write; a recent one is kept
    INSERT INTO Sign_In_Failure (FailedOn, UserId, LoginName, ClientAddress, Kind) VALUES (DATEADD(DAY, -800, GETDATE()), NULL, '(not a user)', '192.0.2.65', 'U');
    SET @Old = SCOPE_IDENTITY();
    INSERT INTO Sign_In_Failure (FailedOn, UserId, LoginName, ClientAddress, Kind) VALUES (DATEADD(DAY, -10, GETDATE()), NULL, '(not a user)', '192.0.2.65', 'U');
    SET @Recent = SCOPE_IDENTITY();
    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = NULL, @ClientAddress = '192.0.2.65';
    INSERT INTO @T SELECT 'Retention: a row 800 days old deleted, one 10 days old kept', '0 1',
           CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE SignInFailureId = @Old) AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE SignInFailureId = @Recent) AS VARCHAR(4));

    -- Reset Password by an Admin during a pause
    UPDATE Users SET LockedUntil = DATEADD(MINUTE, 10, GETDATE()), FailedSignInCount = 0, MustChangePassword = 0 WHERE UserId = @U1;
    UPDATE Users SET FailedSignInCount = 3 WHERE UserId = @U1;
    SET @Stamp1 = (SELECT SignInStamp FROM Users WHERE UserId = @U1);
    SET @AuditBefore = (SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12))
                        AND New_Value = 'Unlocked by password reset');
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_ResetPasswordByUserId @UserId = @U1, @Password = 'h1', @UpdatedBy = @Sys;
    SET @Stamp2 = (SELECT SignInStamp FROM Users WHERE UserId = @U1);
    INSERT INTO @T SELECT 'Reset by an Admin: Result 1; MustChangePassword 1; count 0; pause cleared; new stamp; one audit row by the Admin', '1 1 0 - new 1',
           CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + ' '
         + (SELECT CAST(CAST(MustChangePassword AS INT) AS VARCHAR(1)) + ' ' + CAST(FailedSignInCount AS VARCHAR(4)) + ' '
                   + ISNULL(CONVERT(VARCHAR(20), LockedUntil, 120), '-') FROM Users WHERE UserId = @U1) + ' '
         + CASE WHEN @Stamp2 <> @Stamp1 THEN 'new' ELSE 'same' END + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12))
                 AND New_Value = 'Unlocked by password reset' AND Update_By = @Sys) - @AuditBefore AS VARCHAR(4));

    -- The own change
    UPDATE Users SET FailedSignInCount = 2 WHERE UserId = @U1;
    SET @AuditBefore = (SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12)));
    DELETE FROM @R;
    INSERT INTO @R EXEC spr_ResetPasswordByUserId @UserId = @U1, @Password = 'h2', @UpdatedBy = @U1;
    INSERT INTO @T SELECT 'Own change: Result 1; MustChangePassword 0; count kept (2); new stamp; no audit row', '1 0 2 new 0',
           CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + ' '
         + (SELECT CAST(CAST(MustChangePassword AS INT) AS VARCHAR(1)) + ' ' + CAST(FailedSignInCount AS VARCHAR(4)) FROM Users WHERE UserId = @U1) + ' '
         + CASE WHEN (SELECT SignInStamp FROM Users WHERE UserId = @U1) <> @Stamp2 THEN 'new' ELSE 'same' END + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12))) - @AuditBefore AS VARCHAR(4));

    -- A refused reset changes nothing (only the system account itself may change its password: Reason 7)
    DELETE FROM @R;
    SET @A2 = (SELECT Password + '|' + CAST(CAST(MustChangePassword AS INT) AS VARCHAR(1)) + '|' + CAST(SignInStamp AS VARCHAR(36)) FROM Users WHERE UserId = @Sys);
    INSERT INTO @R EXEC spr_ResetPasswordByUserId @UserId = @Sys, @Password = 'h3', @UpdatedBy = @U1;
    INSERT INTO @T SELECT 'A refused reset (a User resets the system account): Result 0, Reason 7, the system account unchanged', '0 7 same',
           CAST((SELECT TOP 1 Result FROM @R) AS VARCHAR(4)) + ' ' + CAST((SELECT TOP 1 Reason FROM @R) AS VARCHAR(4)) + ' '
         + CASE WHEN (SELECT Password + '|' + CAST(CAST(MustChangePassword AS INT) AS VARCHAR(1)) + '|' + CAST(SignInStamp AS VARCHAR(36))
                      FROM Users WHERE UserId = @Sys) = @A2 THEN 'same' ELSE 'changed' END;

    -- spr_SetMustChangePassword, then spr_GetUserAccessState
    EXEC spr_SetMustChangePassword @UserId = @U1;
    DELETE FROM @A;
    INSERT INTO @A EXEC spr_GetUserAccessState @UserId = @U1;
    INSERT INTO @T SELECT 'spr_SetMustChangePassword: 1; spr_GetUserAccessState returns MustChangePassword 1 and the stored stamp', '1 1 1',
           (SELECT CAST(CAST(MustChangePassword AS INT) AS VARCHAR(1)) FROM Users WHERE UserId = @U1) + ' '
         + ISNULL((SELECT CAST(MustChangePassword AS VARCHAR(1)) FROM @A), '-') + ' '
         + CASE WHEN (SELECT SignInStamp FROM @A) = (SELECT SignInStamp FROM Users WHERE UserId = @U1) THEN '1' ELSE '0' END;

    -- Change Password and ChangePasswordFirst (Common.OldPasswordAccepted, owner 2026-12-08): the page reads the user's
    -- row of spr_GetUserByUserId (UserId, LoginName, Password); a wrong old password is recorded as a failed sign-in
    SET @Before = (SELECT FailedSignInCount FROM Users WHERE UserId = @U1);
    DELETE FROM @F;
    INSERT INTO @F EXEC spr_RecordSignInFailure @UserId = @U1, @ClientAddress = '192.0.2.67';
    INSERT INTO @T SELECT 'Old password on Change Password: spr_GetUserByUserId has UserId, LoginName, Password; a wrong one counts (kind F, count +1, address kept)', '3 F 0 +1 1',
           CAST((SELECT COUNT(*) FROM sys.dm_exec_describe_first_result_set(N'EXEC dbo.spr_GetUserByUserId @UserId = 0', NULL, 0)
                 WHERE name IN ('UserId', 'LoginName', 'Password')) AS VARCHAR(4)) + ' '
         + ISNULL((SELECT TOP 1 Kind + ' ' + CAST(IsLocked AS VARCHAR(1)) FROM @F), '- -') + ' '
         + '+' + CAST((SELECT FailedSignInCount FROM Users WHERE UserId = @U1) - @Before AS VARCHAR(4)) + ' '
         + CAST((SELECT COUNT(*) FROM Sign_In_Failure WHERE UserId = @U1 AND Kind = 'F' AND ClientAddress = '192.0.2.67') AS VARCHAR(4));

    -- spr_sys_UnlockUser (run here as dbo, a db_owner): ends a running pause with one audit row by the system account
    UPDATE Users SET LockedUntil = DATEADD(MINUTE, 10, GETDATE()), FailedSignInCount = 0 WHERE UserId = @U1;
    SET @AuditBefore = (SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12))
                        AND New_Value = 'Unlocked from SSMS (spr_sys_UnlockUser)');
    DELETE FROM @M;
    INSERT INTO @M EXEC spr_sys_UnlockUser @LoginName = 'zz63a';
    INSERT INTO @T SELECT 'spr_sys_UnlockUser during a pause: count 0, pause cleared, one audit row by the system account, the "has ended" message', '0 - 1 1',
           (SELECT CAST(FailedSignInCount AS VARCHAR(4)) + ' ' + ISNULL(CONVERT(VARCHAR(20), LockedUntil, 120), '-') FROM Users WHERE UserId = @U1) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12))
                 AND New_Value = 'Unlocked from SSMS (spr_sys_UnlockUser)' AND Update_By = @Sys) - @AuditBefore AS VARCHAR(4)) + ' '
         + CASE WHEN (SELECT TOP 1 Message FROM @M) LIKE 'The sign-in pause of "zz63a" has ended%' THEN '1' ELSE '0' END;

    -- spr_sys_UnlockUser when its audit row cannot be written (a CHECK constraint of this test refuses it): the error
    -- is raised and the unlock is rolled back (still paused, no audit row); the caller's transaction can go on
    UPDATE Users SET LockedUntil = DATEADD(MINUTE, 10, GETDATE()), FailedSignInCount = 0 WHERE UserId = @U1;
    SET @Locked = (SELECT LockedUntil FROM Users WHERE UserId = @U1);
    SET @AuditBefore = (SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12)));
    ALTER TABLE dbo.Audit_Trail_Master WITH NOCHECK ADD CONSTRAINT CK_ZZ63_NoUnlockAudit
        CHECK (NOT (Field_Name = 'SignInLock' AND New_Value LIKE 'Unlocked from SSMS%'));
    SET @Err = 0;
    SET @A1 = '';
    BEGIN TRY
        EXEC spr_sys_UnlockUser @LoginName = 'zz63a';
    END TRY
    BEGIN CATCH
        SET @Err = ERROR_NUMBER();
        SET @A1 = LEFT(ERROR_MESSAGE(), 600);
    END CATCH
    SET @Before = XACT_STATE();
    ALTER TABLE dbo.Audit_Trail_Master DROP CONSTRAINT CK_ZZ63_NoUnlockAudit;
    INSERT INTO @T SELECT 'spr_sys_UnlockUser with its audit row refused: error 50000 "nothing was changed"; still paused, count 0, no audit row; the transaction goes on', '50000 1 same 0 0 1',
           CAST(@Err AS VARCHAR(12)) + ' ' + CASE WHEN @A1 LIKE 'spr_sys_UnlockUser: nothing was changed (rolled back):%' THEN '1' ELSE '0' END + ' '
         + (SELECT CASE WHEN LockedUntil = @Locked THEN 'same' ELSE 'changed' END + ' ' + CAST(FailedSignInCount AS VARCHAR(4)) FROM Users WHERE UserId = @U1) + ' '
         + CAST((SELECT COUNT(*) FROM Audit_Trail_Master WHERE Audit_Table = 'Users' AND Field_Name = 'SignInLock' AND Key_Value = CAST(@U1 AS VARCHAR(12))) - @AuditBefore AS VARCHAR(4)) + ' '
         + CAST(@Before AS VARCHAR(4));
END TRY
BEGIN CATCH
    INSERT INTO @T SELECT 'Part 2 stopped with an error', '', 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12)) + ': ' + LEFT(ERROR_MESSAGE(), 500);
END CATCH

IF (@@TRANCOUNT > 0)
    ROLLBACK TRANSACTION;

-- Put the identity counters back (a rollback does not)
DECLARE IdentCursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT i.TableName, i.SavedValue, i.SeedValue, i.IncrementValue FROM @Ident i;
OPEN IdentCursor;
FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
WHILE (@@FETCH_STATUS = 0)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.tables t JOIN sys.identity_columns ic ON ic.object_id = t.object_id
               WHERE t.name = @TableName AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> ISNULL(@SavedValue, -1))
    BEGIN
        SET @Sql = N'DBCC CHECKIDENT (''dbo.' + QUOTENAME(@TableName) + N''', RESEED, '
                 + CAST(ISNULL(@SavedValue, @SeedValue - @IncrementValue) AS NVARCHAR(20)) + N') WITH NO_INFOMSGS';
        EXEC sp_executesql @Sql;
    END
    FETCH NEXT FROM IdentCursor INTO @TableName, @SavedValue, @SeedValue, @IncrementValue;
END
CLOSE IdentCursor;
DEALLOCATE IdentCursor;

INSERT INTO @T SELECT 'After the rollback: Users, Audit_Trail_Master, Sign_In_Failure as before; no zz63 user left',
       'same same same 0',
       CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, UserName, LoginName, RoleId, AccountStatus,
                          MustChangePassword, FailedSignInCount, LockedUntil, SignInStamp)), 0) AS VARCHAR(12)) FROM Users) = @UsersBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master) = @AuditRowsBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(SignInFailureId), 0) AS VARCHAR(12)) FROM Sign_In_Failure) = @FailRowsBefore THEN 'same' ELSE 'DIFFERENT' END + ' '
     + CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz63%') AS VARCHAR(12));

INSERT INTO @T SELECT 'Identity counters as before the test', '0',
       CAST((SELECT COUNT(*) FROM @Ident i JOIN sys.tables t ON t.name = i.TableName JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12));

Report:

SELECT TestNo, Test, Expected, Actual,
       CASE WHEN Actual = 'SKIPPED' THEN 'SKIPPED'
            WHEN Actual = Expected THEN 'PASS'
            ELSE 'FAIL' END AS Status
FROM @T
ORDER BY TestNo;

SELECT DB_NAME() AS CurrentDatabase,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND Actual = Expected THEN 1 ELSE 0 END) AS Passed,
       SUM(CASE WHEN Actual <> 'SKIPPED' AND (Actual <> Expected OR Actual IS NULL) THEN 1 ELSE 0 END) AS Failed,
       SUM(CASE WHEN Actual = 'SKIPPED' THEN 1 ELSE 0 END) AS Skipped
FROM @T;
GO

SET NOEXEC OFF;
GO

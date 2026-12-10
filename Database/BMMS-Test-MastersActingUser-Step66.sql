/* ============================================================================
   BMMS - Tests for BMMS-Fix-MastersActingUser-Step66.sql (step 66, step SP3b3)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   TEST DATABASE ONLY. Run AFTER BMMS-Fix-MastersActingUser-Step66.sql, on
   the TEST COPY (BMMS_Test), in a NEW query window. It stops if step 66 is
   not installed, and on a database named BMMS.

   Part 1, read only: the marker MastersActingUser-Step66 on the 14
   procedures; the earlier markers and phrases kept; the THROW count (1 in
   spr_AddEditCommitteeMember, as before; none elsewhere); the new
   @ActingUserId parameters; the one role line of each procedure and its
   roles; no TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET.

   Part 2, in one transaction that is ROLLED BACK, with made-up rows only
   (ZZ66): an Admin, an inactive Admin, a Controller, an inactive Controller,
   a Manager, a User, a Management user and an Executive; committee Z66;
   members; a designation, a subject type, a decision type and departments.
   For each of the 14 procedures, called directly as the page calls it:
     * refused, with nothing written (the master tables, the alerts and the
       mail settings compared before and after each call): every role the
       page does not allow (Reason 38); an inactive user, user id 0, NULL and
       an unknown id (Reason 8). A save is called twice: as a Save with the
       refused user in @CreatedBy (and an Admin in @UpdatedBy), and as an
       Update with the refused user in @UpdatedBy (and an Admin in
       @CreatedBy), so the acting user is the parameter of the action.
     * allowed: each role the page allows and the protected system account
       (every page of this group allows the Admin), Result 1, a change.
   Then the existing rules: the "in use" refusals of the deletes (Reason 21;
   the Department delete Reasons 5 and 25), the Committee Member type rule
   (Reason 13) and a missing row (Reason 4), the relieving date on Member,
   the Committee alert, and a call without @ActingUserId (error 201).
   Afterwards: the tables as before, no ZZ66 row left, every identity
   counter put back.

   With step 67 installed (ControllerMasters-Step67, step RA2) Member,
   Committee and Committee Member are Controller only: their role line is
   'controller', and the Admin and the system account are refused there
   (Reason 38) instead of allowed. The "in use" check of the Committee
   Member UnTag and the missing-row check act as the Controller (allowed
   with and without step 67).

   Result: one grid, one row per check. Status should be PASS for every row.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditMember')), '') NOT LIKE '%MastersActingUser-Step66%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateSMTPMaster')), '') NOT LIKE '%MastersActingUser-Step66%')
BEGIN
    RAISERROR('Step 66 is not installed in "%s". Run BMMS-Fix-MastersActingUser-Step66.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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
IF OBJECT_ID('tempdb..#R') IS NOT NULL DROP TABLE #R;

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
CREATE TABLE #Ident (TableName SYSNAME, SavedValue BIGINT NULL, SeedValue BIGINT, IncrementValue BIGINT);
CREATE TABLE #Before (Name VARCHAR(100), Value VARCHAR(600));
CREATE TABLE #R (Result INT, Reason INT, ReasonDetail NVARCHAR(2000));

INSERT INTO #Ident (TableName, SavedValue, SeedValue, IncrementValue)
SELECT t.name, CAST(ic.last_value AS BIGINT), CAST(ic.seed_value AS BIGINT), CAST(ic.increment_value AS BIGINT)
FROM sys.identity_columns ic
INNER JOIN sys.tables t ON t.object_id = ic.object_id
WHERE t.is_ms_shipped = 0 AND t.name <> 'sysdiagrams';
GO

-- The tables the 14 procedures write, as one string (count and checksum per table)
CREATE PROCEDURE #ZZ66_Snap
    @S VARCHAR(600) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @S = 'Mem ' + CAST((SELECT COUNT(*) FROM Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Member) AS VARCHAR(12))
           + '|Com ' + CAST((SELECT COUNT(*) FROM Committee) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Committee) AS VARCHAR(12))
           + '|CM ' + CAST((SELECT COUNT(*) FROM Committee_Member) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Committee_Member) AS VARCHAR(12))
           + '|Des ' + CAST((SELECT COUNT(*) FROM Designation) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Designation) AS VARCHAR(12))
           + '|ST ' + CAST((SELECT COUNT(*) FROM Subject_Type) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Subject_Type) AS VARCHAR(12))
           + '|DT ' + CAST((SELECT COUNT(*) FROM Decision_Type) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Decision_Type) AS VARCHAR(12))
           + '|Dep ' + CAST((SELECT COUNT(*) FROM Department) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Department) AS VARCHAR(12))
           + '|SMTP ' + CAST((SELECT COUNT(*) FROM SMTP_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(SMTPServer, SMTPServerPort, UserName, [Password], FromMailId, Bcc, EnableSsl)), 0) FROM SMTP_Master) AS VARCHAR(12))
           + '|AM ' + CAST((SELECT COUNT(*) FROM Alert_Master) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_Master) AS VARCHAR(12))
           + '|AU ' + CAST((SELECT COUNT(*) FROM Alert_User_Map) AS VARCHAR(12)) + ' ' + CAST((SELECT ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) FROM Alert_User_Map) AS VARCHAR(12));
END
GO

-- One call: 'Result r, Reason x[, detail]; unchanged' or '...; changed'
CREATE PROCEDURE #ZZ66_Call
    @Sql NVARCHAR(MAX), @Out VARCHAR(400) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @S1 VARCHAR(600), @S2 VARCHAR(600);
    EXEC #ZZ66_Snap @S1 OUTPUT;
    DELETE FROM #R;
    INSERT INTO #R (Result, Reason, ReasonDetail) EXEC sp_executesql @Sql;
    EXEC #ZZ66_Snap @S2 OUTPUT;
    SET @Out = ISNULL((SELECT TOP 1 'Result ' + CAST(Result AS VARCHAR(4)) + ', Reason ' + CAST(Reason AS VARCHAR(4))
                              + CASE WHEN ISNULL(ReasonDetail, N'') = N'' THEN '' ELSE ', ' + CAST(ReasonDetail AS VARCHAR(100)) END
                       FROM #R), 'no row')
             + CASE WHEN @S1 = @S2 THEN '; unchanged' ELSE '; changed' END;
END
GO

INSERT INTO #Before (Name, Value)
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users
UNION ALL
SELECT 'User_Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM User_Department
UNION ALL
SELECT 'Attendance', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Attendance;
DECLARE @S0 VARCHAR(600);
EXEC #ZZ66_Snap @S0 OUTPUT;
INSERT INTO #Before (Name, Value) VALUES ('Members, committees, committee members, the three types, departments, mail settings, alerts', @S0);
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(300), Expected VARCHAR(400), Actual VARCHAR(1000));
DECLARE @Out VARCHAR(400), @Txt VARCHAR(1000), @Sql NVARCHAR(MAX), @n INT, @Bad VARCHAR(1000), @Throws VARCHAR(400);
DECLARE @Now DATETIME = GETDATE();
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Desig INT = (SELECT TOP 1 DesignationId FROM Designation ORDER BY DesignationId);
DECLARE @rAdm INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'admin');
DECLARE @rCtl INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'controller');
DECLARE @rMgr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'manager');
DECLARE @rUsr INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'user');
DECLARE @rMgmt INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'mgmt');
DECLARE @rExe INT = (SELECT RoleId FROM Roles WHERE RoleCode = 'executive');
DECLARE @CType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'C' AND StatusId = 1 ORDER BY MemberTypeId);
DECLARE @MType INT = (SELECT TOP 1 MemberTypeId FROM Member_Type WHERE MemberScope = 'M' ORDER BY MemberTypeId);
DECLARE @UsedST INT = (SELECT TOP 1 SubjectTypeId FROM Agenda WHERE SubjectTypeId IS NOT NULL ORDER BY SubjectTypeId);
DECLARE @UsedDT INT = (SELECT TOP 1 DecisionTypeId FROM Minutes WHERE DecisionTypeId IS NOT NULL ORDER BY DecisionTypeId);
DECLARE @D INT, @D2 INT, @D3 INT, @D4 INT, @AD INT, @ADOFF INT, @CT INT, @CTOFF INT, @MG INT, @US INT, @MM INT, @EX INT, @Unknown INT;
DECLARE @C INT, @C2 INT, @Mem INT, @Mem2 INT, @CM INT, @CM2 INT, @DES INT, @ST INT, @DT INT, @Id INT, @k INT;
DECLARE @Case VARCHAR(100), @Grp CHAR(2), @Tmpl NVARCHAR(MAX), @Prep NVARCHAR(MAX), @Target INT, @Seq INT;
DECLARE @Label VARCHAR(40), @Actor NVARCHAR(20), @Exp VARCHAR(400), @Fails VARCHAR(1000), @Okay INT;
DECLARE @Cases TABLE (Ord INT, Grp CHAR(2), Name VARCHAR(100), Tmpl NVARCHAR(MAX), Prep NVARCHAR(MAX));
DECLARE @Refused TABLE (Grp CHAR(2), Ord INT, Label VARCHAR(40), ActorId INT NULL, Reason INT);
DECLARE @Allowed TABLE (Grp CHAR(2), Ord INT, Label VARCHAR(40), ActorId INT);
-- Step 67 (ControllerMasters-Step67, step RA2): Member, Committee and Committee Member are Controller only; the Admin
-- and the system account move from the allowed to the refused users of group AC (Reason 38)
DECLARE @Step67 INT = CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditMember')), '') LIKE '%ControllerMasters-Step67%' THEN 1 ELSE 0 END;
DECLARE @AC VARCHAR(20) = CASE WHEN @Step67 = 1 THEN 'controller' ELSE 'admin,controller' END;

IF (@Sys IS NULL OR @Desig IS NULL OR @rAdm IS NULL OR @rCtl IS NULL OR @rMgr IS NULL OR @rUsr IS NULL OR @rMgmt IS NULL
    OR @rExe IS NULL OR @CType IS NULL)
BEGIN
    INSERT INTO @T VALUES ('The system account, a designation, the six roles and an active committee member type', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation (read only)
---------------------------------------------------------------------------
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name + '(' + o.Phrase + ')'
FROM (VALUES ('spr_AddEditMember', 'FK #5'), ('spr_DeleteMemberByMemberId', 'FK #5'),
             ('spr_AddEditCommittee', 'UserStatus2b-Step17'), ('spr_AddEditCommittee', 'SystemAccount3-Step18'),
             ('spr_AddEditCommittee', 'DepartmentApprovers-Step53'), ('spr_AddEditCommittee', 'InactiveUsers-Step55'),
             ('spr_DeleteCommitteeByCommitteeId', 'FROM Committee_Member WHERE CommitteeId = @CommitteeId'),
             ('spr_AddEditCommitteeMember', 'MemberTypes-Step21'),
             ('spr_DeleteCommitteeMemberByCommitteeMemberId', 'Committee+Member combination'),
             ('spr_DeleteCommitteeMemberByCommitteeMemberId', 'WHERE CommitteeId = @CommitteeId AND MemberId = @MemberId'),
             ('spr_AddEditDesignation', 'UPDATE Designation SET'),
             ('spr_DeleteDesignationByDesignationId', 'FROM Member WHERE DesignationId = @DesignationId'),
             ('spr_AddEditSubjectType', 'UPDATE Subject_Type SET'),
             ('spr_DeleteSubjectTypeBySubjectTypeId', 'FROM Agenda WHERE SubjectTypeId = @SubjectTypeId'),
             ('spr_AddEditDecisionType', 'UPDATE Decision_Type SET'),
             ('spr_DeleteDecisionTypeByDecisionTypeId', 'FROM Minutes WHERE DecisionTypeId = @DecisionTypeId'),
             ('spr_DeleteDepartmentByDeptId', 'UserHistory-Step39'),
             ('spr_UpdateSMTPMaster', 'SmtpDefault-Step30'), ('spr_UpdateSMTPMaster', 'SmtpTls-Step64')) o(Name, Phrase)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%MastersActingUser-Step66%'
   OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') NOT LIKE '%' + o.Phrase + '%';
INSERT INTO @T SELECT 'Marker MastersActingUser-Step66 on the 14 procedures; each keeps the markers and phrases of its earlier step',
       'none missing', ISNULL('missing: ' + @Bad, 'none missing');

-- The one role line per procedure and its roles (RA2 changes this line only)
SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_AddEditMember', @AC), ('spr_DeleteMemberByMemberId', @AC),
             ('spr_AddEditCommittee', @AC), ('spr_DeleteCommitteeByCommitteeId', @AC),
             ('spr_AddEditCommitteeMember', @AC), ('spr_DeleteCommitteeMemberByCommitteeMemberId', @AC),
             ('spr_AddEditDesignation', 'admin'), ('spr_DeleteDesignationByDesignationId', 'admin'),
             ('spr_AddEditSubjectType', 'admin'), ('spr_DeleteSubjectTypeBySubjectTypeId', 'admin'),
             ('spr_AddEditDecisionType', 'admin'), ('spr_DeleteDecisionTypeByDecisionTypeId', 'admin'),
             ('spr_DeleteDepartmentByDeptId', 'admin'), ('spr_UpdateSMTPMaster', 'admin')) o(Name, Roles)
CROSS APPLY (SELECT ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def) d
WHERE d.Def NOT LIKE '%DECLARE @AllowedRoles VARCHAR(100) = ''' + o.Roles + ''';%'
   OR (LEN(d.Def) - LEN(REPLACE(d.Def, 'DECLARE @AllowedRoles', ''))) / LEN('DECLARE @AllowedRoles') <> 1
   OR (LEN(d.Def) - LEN(REPLACE(d.Def, 'fn_ActingUserRefusal(', ''))) / LEN('fn_ActingUserRefusal(') <> 1;
INSERT INTO @T SELECT 'One role line per procedure (' + @AC + ' on Member, Committee and Committee Member' + CASE WHEN @Step67 = 1 THEN ', step 67' ELSE '' END + '; admin on the other eight) and one fn_ActingUserRefusal call',
       'none wrong', ISNULL('wrong: ' + @Bad, 'none wrong');

-- THROW statements ("THROW;"; the comments "(no THROW)" do not count): 1 in spr_AddEditCommitteeMember (as before, step 21), none in the other 13
SET @Throws = NULL;
SELECT @Throws = ISNULL(@Throws + ' ', '') + CAST((LEN(d.Def) - LEN(REPLACE(d.Def, 'THROW;', ''))) / 6 AS VARCHAR(4))
FROM (SELECT o.Ord, ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') AS Def
      FROM (VALUES (1, 'spr_AddEditMember'), (2, 'spr_DeleteMemberByMemberId'), (3, 'spr_AddEditCommittee'),
                   (4, 'spr_DeleteCommitteeByCommitteeId'), (5, 'spr_AddEditCommitteeMember'), (6, 'spr_DeleteCommitteeMemberByCommitteeMemberId'),
                   (7, 'spr_AddEditDesignation'), (8, 'spr_DeleteDesignationByDesignationId'), (9, 'spr_AddEditSubjectType'),
                   (10, 'spr_DeleteSubjectTypeBySubjectTypeId'), (11, 'spr_AddEditDecisionType'), (12, 'spr_DeleteDecisionTypeByDecisionTypeId'),
                   (13, 'spr_DeleteDepartmentByDeptId'), (14, 'spr_UpdateSMTPMaster')) o(Ord, Name)) d
ORDER BY d.Ord;
INSERT INTO @T SELECT 'No new THROW: THROW statements per procedure, in the order of the Fix script', '0 0 0 0 1 0 0 0 0 0 0 0 0 0', @Throws;

INSERT INTO @T SELECT 'New @ActingUserId (last parameter): the six deletes, the Department delete, spr_UpdateSMTPMaster',
       '2 2 2 2 2 2 2 8',
       CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteMemberByMemberId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteCommitteeByCommitteeId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteCommitteeMemberByCommitteeMemberId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteDesignationByDesignationId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteSubjectTypeBySubjectTypeId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteDecisionTypeByDecisionTypeId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_DeleteDepartmentByDeptId') AND name = '@ActingUserId'), 0) AS VARCHAR(4)) + ' '
     + CAST(ISNULL((SELECT parameter_id FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_UpdateSMTPMaster') AND name = '@ActingUserId'), 0) AS VARCHAR(4));

SET @Bad = NULL;
SELECT @Bad = ISNULL(@Bad + ' ', '') + o.Name
FROM (VALUES ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'), ('spr_AddEditDesignation'),
             ('spr_DeleteDesignationByDesignationId'), ('spr_AddEditSubjectType'), ('spr_DeleteSubjectTypeBySubjectTypeId'),
             ('spr_AddEditDecisionType'), ('spr_DeleteDecisionTypeByDecisionTypeId'), ('spr_DeleteDepartmentByDeptId'),
             ('spr_UpdateSMTPMaster')) o(Name)
WHERE OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%TRY[_]CONVERT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%IIF(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%CONCAT(%' OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%FORMAT(%'
   OR OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)) LIKE '%OFFSET %';
INSERT INTO @T SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET in the 14 procedures', 'none', ISNULL(@Bad, 'none');

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names)
    ---------------------------------------------------------------------------
    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ66', 'ZZ step 66 department', 996, 1, @Now, @Sys);
    SET @D = SCOPE_IDENTITY();

    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 admin', @D, @Desig, NULL, @rAdm, '', 'zz66ad', 'not-a-login', 1, @Now);
    SET @AD = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 admin off', @D, @Desig, NULL, @rAdm, '', 'zz66adoff', 'not-a-login', 0, @Now);
    SET @ADOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 controller', @D, @Desig, NULL, @rCtl, '', 'zz66ct', 'not-a-login', 1, @Now);
    SET @CT = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 controller off', @D, @Desig, NULL, @rCtl, '', 'zz66ctoff', 'not-a-login', 0, @Now);
    SET @CTOFF = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 manager', @D, @Desig, NULL, @rMgr, '', 'zz66mg', 'not-a-login', 1, @Now);
    SET @MG = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 user', @D, @Desig, @MG, @rUsr, '', 'zz66us', 'not-a-login', 1, @Now);
    SET @US = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 management', @D, @Desig, NULL, @rMgmt, '', 'zz66mm', 'not-a-login', 1, @Now);
    SET @MM = SCOPE_IDENTITY();
    INSERT INTO Users (UserName, DepartmentId, DesignationId, ManagerId, RoleId, EmailId, LoginName, [Password], AccountStatus, CreatedOn)
    VALUES ('ZZ66 executive', @D, @Desig, NULL, @rExe, '', 'zz66ex', 'not-a-login', 1, @Now);
    SET @EX = SCOPE_IDENTITY();
    SET @Unknown = (SELECT MAX(UserId) FROM Users) + 1000;

    INSERT INTO Designation (DesignationCode, DesignationName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ66', 'ZZ66 designation', 1, @Now, @Sys);
    SET @DES = SCOPE_IDENTITY();
    INSERT INTO Subject_Type (SubjectTypeCode, SubjectTypeName, OrderNo, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ66', 'ZZ66 subject type', 996, 1, @Now, @Sys);
    SET @ST = SCOPE_IDENTITY();
    INSERT INTO Decision_Type (DecisionTypeCode, DecisionTypeName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ66', 'ZZ66 decision type', 1, @Now, @Sys);
    SET @DT = SCOPE_IDENTITY();

    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z66', 'ZZ step 66 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z66B', 'ZZ step 66 committee B', '2000-01-01', 1, 0);
    SET @C2 = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, DesignationId, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ66M', 'ZZ66 member', @DES, 1, @Now, @Sys);
    SET @Mem = SCOPE_IDENTITY();
    INSERT INTO Member (MemberCode, MemberName, StatusId, CreatedOn, CreatedBy) VALUES ('ZZ66M2', 'ZZ66 member 2', 1, @Now, @Sys);
    SET @Mem2 = SCOPE_IDENTITY();
    INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee, CreatedOn, CreatedBy)
    VALUES (@C, @Mem, @CType, '2001-01-01', '', 0, 0, @Now, @Sys);
    SET @CM = SCOPE_IDENTITY();

    -- The refused and allowed users per group: AC = Admin or Controller (Member, Committee, Committee Member); A = Admin only
    INSERT INTO @Refused VALUES
        ('AC', 1, 'manager', @MG, 38), ('AC', 2, 'user', @US, 38), ('AC', 3, 'management', @MM, 38), ('AC', 4, 'executive', @EX, 38),
        ('AC', 5, 'inactive controller', @CTOFF, 8), ('AC', 6, 'user id 0', 0, 8), ('AC', 7, 'NULL', NULL, 8), ('AC', 8, 'unknown id', @Unknown, 8),
        ('A ', 1, 'controller', @CT, 38), ('A ', 2, 'manager', @MG, 38), ('A ', 3, 'user', @US, 38), ('A ', 4, 'management', @MM, 38),
        ('A ', 5, 'executive', @EX, 38), ('A ', 6, 'inactive admin', @ADOFF, 8), ('A ', 7, 'user id 0', 0, 8), ('A ', 8, 'NULL', NULL, 8),
        ('A ', 9, 'unknown id', @Unknown, 8);
    INSERT INTO @Allowed VALUES
        ('AC', 1, 'controller', @CT),
        ('A ', 1, 'admin', @AD), ('A ', 2, 'system account', @Sys);
    IF (@Step67 = 1)
        INSERT INTO @Refused VALUES ('AC', 9, 'admin', @AD, 38), ('AC', 10, 'system account', @Sys, 38);
    ELSE
        INSERT INTO @Allowed VALUES ('AC', 2, 'admin', @AD), ('AC', 3, 'system account', @Sys);

    ---------------------------------------------------------------------------
    -- 3. The calls, as the pages make them. {A} is the acting user, {N} a running number, {T} the target row
    --    (made by Prep for a delete, so that each allowed delete has its own row). A save is called as a Save
    --    with {A} in @CreatedBy and as an Update with {A} in @UpdatedBy; the other parameter holds an Admin.
    ---------------------------------------------------------------------------
    INSERT INTO @Cases (Ord, Grp, Name, Tmpl, Prep) VALUES
    (1, 'AC', 'spr_AddEditMember Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditMember @Code = ''Save'', @MemberId = 0, @MemberCode = ''Z66S{N}'', @MemberName = ''ZZ66 save {N}'', @SexId = 3, @DesignationId = ' + CAST(@Desig AS NVARCHAR(12))
     + N', @DOB = '''', @Address1 = '''', @Address2 = '''', @Address3 = '''', @CityName = '''', @State_Id = ''0'', @PinCode = '''', @DOJ = '''', @EmailId = '''', @DinNo = '''', @PhotoPath = '''', @ResumePath = '''', @RelievingDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@AD AS NVARCHAR(12)), NULL),
    (2, 'AC', 'spr_AddEditMember Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditMember @Code = ''Update'', @MemberId = ' + CAST(@Mem2 AS NVARCHAR(12)) + N', @MemberCode = ''ZZ66M2'', @MemberName = ''ZZ66 member 2 u{N}'', @SexId = 3, @DesignationId = ' + CAST(@Desig AS NVARCHAR(12))
     + N', @DOB = '''', @Address1 = '''', @Address2 = '''', @Address3 = '''', @CityName = '''', @State_Id = ''0'', @PinCode = '''', @DOJ = '''', @EmailId = '''', @DinNo = '''', @PhotoPath = '''', @ResumePath = '''', @RelievingDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (3, 'AC', 'spr_DeleteMemberByMemberId',
     N'EXEC spr_DeleteMemberByMemberId @MemberId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Member (MemberCode, MemberName, StatusId) VALUES (''Z66D{N}'', ''ZZ66 delete {N}'', 1); SET @Id = SCOPE_IDENTITY();'),
    (4, 'AC', 'spr_AddEditCommittee Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditCommittee @Code = ''Save'', @CommitteeId = 0, @CommitteeCode = ''Z66S{N}'', @CommitteeName = ''ZZ66 save {N}'', @Board = 0, @IncorporationDate = ''20000101'', @MeetingStartNo = 1, @CommitteeColorCode = '''', @CessationDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@AD AS NVARCHAR(12)), NULL),
    (5, 'AC', 'spr_AddEditCommittee Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditCommittee @Code = ''Update'', @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @CommitteeCode = ''Z66B'', @CommitteeName = ''ZZ66 committee B u{N}'', @Board = 0, @IncorporationDate = ''20000101'', @MeetingStartNo = 1, @CommitteeColorCode = '''', @CessationDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (6, 'AC', 'spr_DeleteCommitteeByCommitteeId',
     N'EXEC spr_DeleteCommitteeByCommitteeId @CommitteeId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES (''Z66D{N}'', ''ZZ66 delete {N}'', ''20000101'', 1, 0); SET @Id = SCOPE_IDENTITY();'),
    (7, 'AC', 'spr_AddEditCommitteeMember Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditCommitteeMember @Code = ''Save'', @CommitteeMemberId = 0, @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem2 AS NVARCHAR(12)) + N', @MemberTypeId = ' + CAST(@CType AS NVARCHAR(12))
     + N', @AppointmentDate = ''20010101'', @CessationDate = '''', @IsFeeApplicable = 0, @ApplicableFee = 0, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@AD AS NVARCHAR(12)), NULL),
    (8, 'AC', 'spr_AddEditCommitteeMember Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditCommitteeMember @Code = ''Update'', @CommitteeMemberId = ' + CAST(@CM AS NVARCHAR(12)) + N', @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @MemberTypeId = ' + CAST(@CType AS NVARCHAR(12))
     + N', @AppointmentDate = ''20010101'', @CessationDate = '''', @IsFeeApplicable = 1, @ApplicableFee = {N}, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (9, 'AC', 'spr_DeleteCommitteeMemberByCommitteeMemberId',
     N'EXEC spr_DeleteCommitteeMemberByCommitteeMemberId @CommitteeMemberId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Committee_Member (CommitteeId, MemberId, MemberTypeId, AppointmentDate, CessationDate, IsFeeApplicable, ApplicableFee) VALUES ('
     + CAST(@C2 AS NVARCHAR(12)) + N', ' + CAST(@Mem2 AS NVARCHAR(12)) + N', ' + CAST(@CType AS NVARCHAR(12)) + N', ''20010101'', '''', 0, 0); SET @Id = SCOPE_IDENTITY();'),
    (10, 'A ', 'spr_AddEditDesignation Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditDesignation @Code = ''Save'', @DesignationId = 0, @DesignationCode = ''Z66S{N}'', @DesignationName = ''ZZ66 save {N}'', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@AD AS NVARCHAR(12)), NULL),
    (11, 'A ', 'spr_AddEditDesignation Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditDesignation @Code = ''Update'', @DesignationId = ' + CAST(@DES AS NVARCHAR(12)) + N', @DesignationCode = ''ZZ66'', @DesignationName = ''ZZ66 designation u{N}'', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (12, 'A ', 'spr_DeleteDesignationByDesignationId',
     N'EXEC spr_DeleteDesignationByDesignationId @DesignationId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Designation (DesignationCode, DesignationName, StatusId) VALUES (''Z66D{N}'', ''ZZ66 delete {N}'', 1); SET @Id = SCOPE_IDENTITY();'),
    (13, 'A ', 'spr_AddEditSubjectType Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditSubjectType @Code = ''Save'', @SubjectTypeId = 0, @SubjectTypeCode = ''Z66S{N}'', @SubjectTypeName = ''ZZ66 save {N}'', @OrderNo = 997, @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@AD AS NVARCHAR(12)), NULL),
    (14, 'A ', 'spr_AddEditSubjectType Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditSubjectType @Code = ''Update'', @SubjectTypeId = ' + CAST(@ST AS NVARCHAR(12)) + N', @SubjectTypeCode = ''ZZ66'', @SubjectTypeName = ''ZZ66 subject type u{N}'', @OrderNo = 996, @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (15, 'A ', 'spr_DeleteSubjectTypeBySubjectTypeId',
     N'EXEC spr_DeleteSubjectTypeBySubjectTypeId @SubjectTypeId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Subject_Type (SubjectTypeCode, SubjectTypeName, OrderNo, StatusId) VALUES (''Z66D{N}'', ''ZZ66 delete {N}'', 998, 1); SET @Id = SCOPE_IDENTITY();'),
    (16, 'A ', 'spr_AddEditDecisionType Save (acting user @CreatedBy)',
     N'EXEC spr_AddEditDecisionType @Code = ''Save'', @DecisionTypeId = 0, @DecisionTypeCode = ''Z66S{N}'', @DecisionTypeName = ''ZZ66 save {N}'', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = {A}, @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@AD AS NVARCHAR(12)), NULL),
    (17, 'A ', 'spr_AddEditDecisionType Update (acting user @UpdatedBy)',
     N'EXEC spr_AddEditDecisionType @Code = ''Update'', @DecisionTypeId = ' + CAST(@DT AS NVARCHAR(12)) + N', @DecisionTypeCode = ''ZZ66'', @DecisionTypeName = ''ZZ66 decision type u{N}'', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = ' + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = {A}', NULL),
    (18, 'A ', 'spr_DeleteDecisionTypeByDecisionTypeId',
     N'EXEC spr_DeleteDecisionTypeByDecisionTypeId @DecisionTypeId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Decision_Type (DecisionTypeCode, DecisionTypeName, StatusId) VALUES (''Z66D{N}'', ''ZZ66 delete {N}'', 1); SET @Id = SCOPE_IDENTITY();'),
    (19, 'A ', 'spr_DeleteDepartmentByDeptId',
     N'EXEC spr_DeleteDepartmentByDeptId @DeptId = {T}, @ActingUserId = {A}',
     N'INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId) VALUES (''Z66D{N}'', ''ZZ66 delete {N}'', 999, 1); SET @Id = SCOPE_IDENTITY();'),
    (20, 'A ', 'spr_UpdateSMTPMaster',
     N'EXEC spr_UpdateSMTPMaster @SMTPServer = ''zz66-{N}.example.invalid'', @SMTPServerPort = ''25'', @UserName = '''', @Password = '''', @FromMailId = ''noreply@example.invalid'', @Bcc = '''', @EnableSsl = 0, @ActingUserId = {A}', NULL);

    SET @Seq = 0;
    DECLARE CaseCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Ord, Grp, Name, Tmpl, Prep FROM @Cases ORDER BY Ord;
    OPEN CaseCursor;
    FETCH NEXT FROM CaseCursor INTO @k, @Grp, @Case, @Tmpl, @Prep;
    WHILE (@@FETCH_STATUS = 0)
    BEGIN
        -- Refused: one target row for all refused calls of a delete
        SET @Target = NULL;
        IF (@Prep IS NOT NULL)
        BEGIN
            SET @Seq = @Seq + 1;
            SET @Sql = REPLACE(@Prep, N'{N}', CAST(@Seq AS NVARCHAR(12)));
            EXEC sp_executesql @Sql, N'@Id INT OUTPUT', @Id = @Target OUTPUT;
        END

        SET @Fails = NULL; SET @n = 0;
        DECLARE RefCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Label, ActorId, Reason FROM @Refused WHERE Grp = @Grp ORDER BY Ord;
        OPEN RefCursor;
        FETCH NEXT FROM RefCursor INTO @Label, @Id, @Exp;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            SET @Seq = @Seq + 1; SET @n = @n + 1;
            SET @Sql = REPLACE(REPLACE(REPLACE(@Tmpl, N'{A}', ISNULL(CAST(@Id AS NVARCHAR(12)), N'NULL')), N'{N}', CAST(@Seq AS NVARCHAR(12))),
                               N'{T}', ISNULL(CAST(@Target AS NVARCHAR(12)), N'0'));
            EXEC #ZZ66_Call @Sql, @Out OUTPUT;
            IF (@Out <> 'Result 0, Reason ' + @Exp + '; unchanged')
                SET @Fails = ISNULL(@Fails + '; ', '') + @Label + ': ' + @Out;
            FETCH NEXT FROM RefCursor INTO @Label, @Id, @Exp;
        END
        CLOSE RefCursor; DEALLOCATE RefCursor;
        INSERT INTO @T SELECT @Case + ': refused for every role the page does not allow (38' + CASE WHEN @Grp = 'AC' AND @Step67 = 1 THEN ', the Admin and the system account included since step 67' ELSE '' END + ') and an inactive, 0, NULL or unknown user (8); nothing written',
               CAST(@n AS VARCHAR(4)) + ' refused, nothing written', ISNULL(@Fails, CAST(@n AS VARCHAR(4)) + ' refused, nothing written');

        -- Allowed: each role of the page and the system account; a delete gets its own row each time
        SET @Fails = NULL; SET @n = 0;
        DECLARE AllowCursor CURSOR LOCAL FAST_FORWARD FOR SELECT Label, ActorId FROM @Allowed WHERE Grp = @Grp ORDER BY Ord;
        OPEN AllowCursor;
        FETCH NEXT FROM AllowCursor INTO @Label, @Id;
        WHILE (@@FETCH_STATUS = 0)
        BEGIN
            IF (@Prep IS NOT NULL)
            BEGIN
                SET @Seq = @Seq + 1;
                SET @Sql = REPLACE(@Prep, N'{N}', CAST(@Seq AS NVARCHAR(12)));
                EXEC sp_executesql @Sql, N'@Id INT OUTPUT', @Id = @Target OUTPUT;
            END
            SET @Seq = @Seq + 1; SET @n = @n + 1;
            SET @Sql = REPLACE(REPLACE(REPLACE(@Tmpl, N'{A}', CAST(@Id AS NVARCHAR(12))), N'{N}', CAST(@Seq AS NVARCHAR(12))),
                               N'{T}', ISNULL(CAST(@Target AS NVARCHAR(12)), N'0'));
            EXEC #ZZ66_Call @Sql, @Out OUTPUT;
            IF (@Out <> 'Result 1, Reason 0; changed')
                SET @Fails = ISNULL(@Fails + '; ', '') + @Label + ': ' + @Out;
            FETCH NEXT FROM AllowCursor INTO @Label, @Id;
        END
        CLOSE AllowCursor; DEALLOCATE AllowCursor;
        INSERT INTO @T SELECT @Case + ': allowed for ' + CASE WHEN @Grp = 'AC' AND @Step67 = 1 THEN 'the Controller only (step 67)' WHEN @Grp = 'AC' THEN 'the Controller, the Admin and the system account' ELSE 'the Admin and the system account' END + ' (Result 1, written)',
               CAST(@n AS VARCHAR(4)) + ' allowed', ISNULL(@Fails, CAST(@n AS VARCHAR(4)) + ' allowed');

        FETCH NEXT FROM CaseCursor INTO @k, @Grp, @Case, @Tmpl, @Prep;
    END
    CLOSE CaseCursor; DEALLOCATE CaseCursor;

    ---------------------------------------------------------------------------
    -- 4. The existing rules still work (as the allowed user)
    ---------------------------------------------------------------------------
    SET @Sql = N'EXEC spr_DeleteMemberByMemberId @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Member delete of a member on a committee: refused, in use (Reason 21)', 'Result 0, Reason 21; unchanged', @Out;

    SET @Sql = N'EXEC spr_DeleteCommitteeByCommitteeId @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Committee delete of a committee with members: refused, in use (Reason 21)', 'Result 0, Reason 21; unchanged', @Out;

    INSERT INTO Attendance (CommitteeId, MeetingId, MemberOf, MemberId, Attendance) VALUES (@C, NULL, 'C', @Mem, 'P');
    SET @Sql = N'EXEC spr_DeleteCommitteeMemberByCommitteeMemberId @CommitteeMemberId = ' + CAST(@CM AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Committee Member UnTag of a member with attendance for the committee: refused, in use (Reason 21)', 'Result 0, Reason 21; unchanged', @Out;

    SET @Sql = N'EXEC spr_DeleteDesignationByDesignationId @DesignationId = ' + CAST(@DES AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Designation delete of a designation a member has: refused, in use (Reason 21)', 'Result 0, Reason 21; unchanged', @Out;

    IF (@UsedST IS NULL)
        INSERT INTO @T VALUES ('Subject Type delete of a subject type an agenda item has: refused, in use (Reason 21)', 'PASS', 'SKIPPED');
    ELSE
    BEGIN
        SET @Sql = N'EXEC spr_DeleteSubjectTypeBySubjectTypeId @SubjectTypeId = ' + CAST(@UsedST AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
        EXEC #ZZ66_Call @Sql, @Out OUTPUT;
        INSERT INTO @T SELECT 'Subject Type delete of a subject type an agenda item has: refused, in use (Reason 21)', 'Result 0, Reason 21; unchanged', @Out;
    END

    IF (@UsedDT IS NULL)
        INSERT INTO @T VALUES ('Decision Type delete of a decision type a minutes row has: refused, in use (Reason 21)', 'PASS', 'SKIPPED');
    ELSE
    BEGIN
        SET @Sql = N'EXEC spr_DeleteDecisionTypeByDecisionTypeId @DecisionTypeId = ' + CAST(@UsedDT AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
        EXEC #ZZ66_Call @Sql, @Out OUTPUT;
        INSERT INTO @T SELECT 'Decision Type delete of a decision type a minutes row has: refused, in use (Reason 21)', 'Result 0, Reason 21; unchanged', @Out;
    END

    SET @Sql = N'EXEC spr_DeleteDepartmentByDeptId @DeptId = ' + CAST(@D AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Department delete of the department of users: refused (Reason 5, as before)', 'Result 0, Reason 5; unchanged', @Out;

    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId) VALUES ('ZZ66H', 'ZZ66 history department', 997, 1);
    SET @D2 = SCOPE_IDENTITY();
    INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, EffectiveTo, CreatedOn, CreatedBy, ClosedOn, ClosedBy)
    VALUES (@MG, @D2, 0, '2026-01-01', '2026-02-01', @Now, @Sys, @Now, @Sys);
    SET @Sql = N'EXEC spr_DeleteDepartmentByDeptId @DeptId = ' + CAST(@D2 AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Department delete of a department in the history of a user only: refused (Reason 25, History, as before)', 'Result 0, Reason 25, History; unchanged', @Out;

    INSERT INTO Department (DepartmentCode, DepartmentName, OrderNo, StatusId) VALUES ('ZZ66P', 'ZZ66 mapped department', 998, 1);
    SET @D3 = SCOPE_IDENTITY();
    INSERT INTO User_Department (UserId, DepartmentId, IsHome, EffectiveFrom, CreatedOn, CreatedBy) VALUES (@MG, @D3, 0, '2026-01-01', @Now, @Sys);
    SET @Sql = N'EXEC spr_DeleteDepartmentByDeptId @DeptId = ' + CAST(@D3 AS NVARCHAR(12)) + N', @ActingUserId = ' + CAST(@AD AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Department delete of a department mapped to a user: refused (Reason 25, Mapped:<names>, as before)', 'Result 0, Reason 25, Mapped:ZZ66 manager; unchanged', @Out;

    SET @Sql = N'EXEC spr_AddEditCommitteeMember @Code = ''Update'', @CommitteeMemberId = 0, @CommitteeId = ' + CAST(@C AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12))
             + N', @MemberTypeId = ' + CAST(@CType AS NVARCHAR(12)) + N', @AppointmentDate = ''20010101'', @CessationDate = '''', @IsFeeApplicable = 0, @ApplicableFee = 0, @CreatedOn = ''20261210'', @CreatedBy = '
             + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Committee Member Update of a row that does not exist: refused (Reason 4, as before)', 'Result 0, Reason 4; unchanged', @Out;

    IF (@MType IS NULL)
        INSERT INTO @T VALUES ('Committee Member Save with a meeting member type: refused (Reason 13, as before)', 'PASS', 'SKIPPED');
    ELSE
    BEGIN
        SET @Sql = N'EXEC spr_AddEditCommitteeMember @Code = ''Save'', @CommitteeMemberId = 0, @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @MemberId = ' + CAST(@Mem AS NVARCHAR(12))
                 + N', @MemberTypeId = ' + CAST(@MType AS NVARCHAR(12)) + N', @AppointmentDate = ''20010101'', @CessationDate = '''', @IsFeeApplicable = 0, @ApplicableFee = 0, @CreatedOn = ''20261210'', @CreatedBy = '
                 + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
        EXEC #ZZ66_Call @Sql, @Out OUTPUT;
        INSERT INTO @T SELECT 'Committee Member Save with a meeting member type: refused (Reason 13, as before)', 'Result 0, Reason 13, '
               + (SELECT MemberTypeName FROM Member_Type WHERE MemberTypeId = @MType) + '; unchanged', @Out;
    END

    -- Member Update with a relieving date: the open committee memberships get it as cessation date (as before)
    SET @Sql = N'EXEC spr_AddEditMember @Code = ''Update'', @MemberId = ' + CAST(@Mem AS NVARCHAR(12)) + N', @MemberCode = ''ZZ66M'', @MemberName = ''ZZ66 member'', @SexId = 3, @DesignationId = ' + CAST(@DES AS NVARCHAR(12))
             + N', @DOB = '''', @Address1 = '''', @Address2 = '''', @Address3 = '''', @CityName = '''', @State_Id = ''0'', @PinCode = '''', @DOJ = '''', @EmailId = '''', @DinNo = '''', @PhotoPath = '''', @ResumePath = '''', @RelievingDate = ''01-12-2026'', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = '
             + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Member Update with a relieving date by the Controller: saved, the open committee membership gets the cessation date, the State "0" stored as NULL',
           'Result 1, Reason 0; changed 01-12-2026 NULL',
           @Out + ' ' + ISNULL((SELECT CessationDate FROM Committee_Member WHERE CommitteeMemberId = @CM), 'none') + ' '
           + ISNULL((SELECT CAST(State_Id AS VARCHAR(12)) FROM Member WHERE MemberId = @Mem), 'NULL');

    -- Committee Save by the Controller: one CC alert row for the committee (the rule of step 55 unchanged)
    SET @Sql = N'EXEC spr_AddEditCommittee @Code = ''Save'', @CommitteeId = 0, @CommitteeCode = ''Z66A'', @CommitteeName = ''ZZ66 alert committee'', @Board = 0, @IncorporationDate = ''20000101'', @MeetingStartNo = 1, @CommitteeColorCode = '''', @CessationDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = '
             + CAST(@CT AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    INSERT INTO @T SELECT 'Committee Save by the Controller: saved, one CC alert for the new committee, none of its rows for the creator',
           'Result 1, Reason 0; changed 1 0',
           @Out + ' ' + CAST((SELECT COUNT(*) FROM Alert_Master am JOIN Committee c ON c.CommitteeId = am.CommitteeId WHERE c.CommitteeCode = 'Z66A' AND am.AlertTypeCode = 'CC') AS VARCHAR(4)) + ' '
           + CAST((SELECT COUNT(*) FROM Alert_User_Map au JOIN Alert_Master am ON am.AlertId = au.AlertId JOIN Committee c ON c.CommitteeId = am.CommitteeId
                   WHERE c.CommitteeCode = 'Z66A' AND au.UserId = @CT) AS VARCHAR(4));

    -- Committee Update by the Controller with an Admin in @CreatedBy: the CU alert is written by the checked user
    -- (@UpdatedBy) and leaves that user out
    SET @Sql = N'EXEC spr_AddEditCommittee @Code = ''Update'', @CommitteeId = ' + CAST(@C2 AS NVARCHAR(12)) + N', @CommitteeCode = ''Z66B'', @CommitteeName = ''ZZ66 committee B cu'', @Board = 0, @IncorporationDate = ''20000101'', @MeetingStartNo = 1, @CommitteeColorCode = '''', @CessationDate = '''', @StatusId = 1, @CreatedOn = ''20261210'', @CreatedBy = '
             + CAST(@AD AS NVARCHAR(12)) + N', @UpdatedOn = ''20261210'', @UpdatedBy = ' + CAST(@CT AS NVARCHAR(12));
    EXEC #ZZ66_Call @Sql, @Out OUTPUT;
    SET @Id = (SELECT MAX(AlertId) FROM Alert_Master WHERE CommitteeId = @C2 AND AlertTypeCode = 'CU');
    INSERT INTO @T SELECT 'Committee Update by the Controller (an Admin in @CreatedBy): the CU alert by the Controller, no alert row for him, one for an active Manager (the Admin role gets none, step 55)',
           'Result 1, Reason 0; changed by Controller 0 1',
           @Out + ' by ' + CASE WHEN (SELECT CreatedBy FROM Alert_Master WHERE AlertId = @Id) = @CT THEN 'Controller' ELSE 'other' END + ' '
           + CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @Id AND UserId = @CT) AS VARCHAR(4)) + ' '
           + CAST((SELECT COUNT(*) FROM Alert_User_Map WHERE AlertId = @Id AND UserId = @MG) AS VARCHAR(4));

    -- A call without @ActingUserId fails (no default: fail closed); nothing written
    SET @Txt = 'no error';
    BEGIN TRY
        EXEC sp_executesql N'EXEC spr_UpdateSMTPMaster @SMTPServer = ''zz66-none.example.invalid'', @SMTPServerPort = ''25'', @UserName = '''', @Password = '''', @FromMailId = ''noreply@example.invalid'', @Bcc = '''', @EnableSsl = 0';
    END TRY
    BEGIN CATCH
        SET @Txt = 'error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
    BEGIN TRY
        SET @Sql = N'EXEC spr_DeleteDesignationByDesignationId @DesignationId = ' + CAST(@DES AS NVARCHAR(12));
        EXEC sp_executesql @Sql;
        SET @Txt = @Txt + ', no error';
    END TRY
    BEGIN CATCH
        SET @Txt = @Txt + ', error ' + CAST(ERROR_NUMBER() AS VARCHAR(12));
    END CATCH
    INSERT INTO @T SELECT 'spr_UpdateSMTPMaster and a delete called without @ActingUserId (a build before SP3b3): error 201, nothing written',
           'error 201, error 201 0', @Txt + ' ' + CAST((SELECT COUNT(*) FROM SMTP_Master WHERE SMTPServer = 'zz66-none.example.invalid') AS VARCHAR(4));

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

DECLARE @After TABLE (Name VARCHAR(100), Value VARCHAR(600));
INSERT INTO @After
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users
UNION ALL
SELECT 'User_Department', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM User_Department
UNION ALL
SELECT 'Attendance', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(*)), 0) AS VARCHAR(12)) FROM Attendance;
DECLARE @S1 VARCHAR(600);
EXEC #ZZ66_Snap @S1 OUTPUT;
INSERT INTO @After VALUES ('Members, committees, committee members, the three types, departments, mail settings, alerts', @S1);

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
SELECT 'After the test: no ZZ66 user, department, committee, member, designation, subject type or decision type left', '0 0 0 0 0 0 0',
       CAST((SELECT COUNT(*) FROM Users WHERE LoginName LIKE 'zz66%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Department WHERE DepartmentCode LIKE 'Z%66%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode LIKE 'Z66%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Member WHERE MemberCode LIKE 'Z%66%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Designation WHERE DesignationCode LIKE 'Z%66%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Subject_Type WHERE SubjectTypeCode LIKE 'Z%66%') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Decision_Type WHERE DecisionTypeCode LIKE 'Z%66%') AS VARCHAR(12));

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
DROP TABLE #R;
GO

SET NOEXEC OFF;
GO

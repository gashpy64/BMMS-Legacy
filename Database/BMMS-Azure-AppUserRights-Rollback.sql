/* ============================================================================
   BMMS - Azure: put back the two rights of bmms_app that
   BMMS-Azure-AppUserRights-Change.sql took away (step SP3a, item 5)
   ----------------------------------------------------------------------------
   Run by the OWNER only, on Azure SQL Database, and only to undo the Change
   script. The same guards: a database whose name starts with BMMS, engine
   edition 5 (Azure SQL Database), the user bmms_app present.

   What it does (each only when missing; safe to run again):
     1. bmms_app joins db_backupoperator again.
     2. GRANT EXECUTE ON dbo.spr_GetDashboardApprovals TO bmms_app again.
   This is the state of local BMMS_Test on 2026-12-09. It always runs both parts
   (it adds whichever right is missing), so run it only when the Change script
   reported BOTH parts as "Done". A part that the Change reported as "Already so"
   was not there before, and this script would add it; a part reported "Kept" has
   nothing to undo. If only one part was "Done", do not run this script: undo that
   part by hand, in the same database, with its one statement:
     part 1: ALTER ROLE db_backupoperator ADD MEMBER bmms_app;
     part 2: GRANT EXECUTE ON dbo.spr_GetDashboardApprovals TO bmms_app;
   Compare with the output of the Report script run on Azure before the Change.
   Nothing else is changed.

   Before and after are listed. One transaction (XACT_ABORT): all or nothing.
   SQL compatibility level 100 (no THROW, no IIF). Plain ASCII, LF. One batch.
   ============================================================================ */
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @u sysname, @uid int;
SET @u = N'bmms_app';

IF DB_NAME() NOT LIKE 'BMMS%'
BEGIN
    RAISERROR('Stopped: run this script in a BMMS database (the name starts with BMMS). Nothing was changed.', 16, 1);
    RETURN;
END

IF CONVERT(int, SERVERPROPERTY('EngineEdition')) <> 5
BEGIN
    RAISERROR('Stopped: this script is for Azure SQL Database only (engine edition 5). Nothing was changed.', 16, 1);
    RETURN;
END

SET @uid = DATABASE_PRINCIPAL_ID(@u);
IF @uid IS NULL
BEGIN
    RAISERROR('Stopped: the database user bmms_app does not exist in this database. Nothing was changed.', 16, 1);
    RETURN;
END

IF OBJECT_ID(N'dbo.spr_GetDashboardApprovals', N'P') IS NULL
BEGIN
    RAISERROR('Stopped: dbo.spr_GetDashboardApprovals does not exist in this database. Nothing was changed.', 16, 1);
    RETURN;
END

-- Before
SELECT 'Before: role' AS part, r.name AS role_name
FROM sys.database_role_members rm
JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
WHERE rm.member_principal_id = @uid
ORDER BY r.name;

SELECT 'Before: permission' AS part, p.state_desc, p.permission_name, p.class_desc,
       CASE p.class WHEN 0 THEN DB_NAME() WHEN 1 THEN OBJECT_SCHEMA_NAME(p.major_id) + '.' + OBJECT_NAME(p.major_id)
                    WHEN 3 THEN SCHEMA_NAME(p.major_id) ELSE CONVERT(varchar(20), p.major_id) END AS securable
FROM sys.database_permissions p
WHERE p.grantee_principal_id = @uid
ORDER BY p.class, securable, p.permission_name;

BEGIN TRANSACTION;

-- 1. db_backupoperator
IF NOT EXISTS (SELECT 1 FROM sys.database_role_members
               WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_backupoperator') AND member_principal_id = @uid)
BEGIN
    ALTER ROLE db_backupoperator ADD MEMBER bmms_app;
    PRINT 'Done: bmms_app is in db_backupoperator again.';
END
ELSE
    PRINT 'Already so: bmms_app is in db_backupoperator.';

-- 2. EXECUTE on dbo.spr_GetDashboardApprovals
IF NOT EXISTS (SELECT 1 FROM sys.database_permissions
               WHERE grantee_principal_id = @uid AND class = 1 AND major_id = OBJECT_ID(N'dbo.spr_GetDashboardApprovals')
                 AND permission_name = 'EXECUTE' AND state = 'G')
BEGIN
    GRANT EXECUTE ON OBJECT::dbo.spr_GetDashboardApprovals TO bmms_app;
    PRINT 'Done: EXECUTE on dbo.spr_GetDashboardApprovals granted to bmms_app again.';
END
ELSE
    PRINT 'Already so: bmms_app has the object grant on dbo.spr_GetDashboardApprovals.';

COMMIT TRANSACTION;
PRINT 'The changes above are saved. The lists below only read the state; an error in them changes nothing.';

-- After
SELECT 'After: role' AS part, r.name AS role_name
FROM sys.database_role_members rm
JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
WHERE rm.member_principal_id = @uid
ORDER BY r.name;

SELECT 'After: permission' AS part, p.state_desc, p.permission_name, p.class_desc,
       CASE p.class WHEN 0 THEN DB_NAME() WHEN 1 THEN OBJECT_SCHEMA_NAME(p.major_id) + '.' + OBJECT_NAME(p.major_id)
                    WHEN 3 THEN SCHEMA_NAME(p.major_id) ELSE CONVERT(varchar(20), p.major_id) END AS securable
FROM sys.database_permissions p
WHERE p.grantee_principal_id = @uid
ORDER BY p.class, securable, p.permission_name;

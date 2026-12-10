/* ============================================================================
   BMMS - SQL Server: put back db_datareader and db_datawriter for the
   application's database user (BMMS-Change-AppRights-Local.sql undone; step SP3b3,
   SP3 item 7)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Run by the OWNER only, on SQL Server, and only to undo
   BMMS-Change-AppRights-Local.sql. The same guards: a database whose name starts with
   BMMS, the engine edition of SQL Server (not 5), not BMMS_Quality, the user present.
   Not a numbered step. Claude Code does not run it.

   What it does (each only when missing; safe to run again):
     1. the user joins db_datareader again;
     2. the user joins db_datawriter again.
   This is the state before the Change (BMMS_Test, 2026-12-10). It always runs
   both parts (it adds whichever role is missing), so run it only when the
   Change reported BOTH parts as "Done". A part the Change reported "Already
   so" was not there before, and this script would add it. If only one part was
   "Done", do not run this script: undo that part by hand, in the same
   database, with its one statement:
     part 1: ALTER ROLE db_datareader ADD MEMBER bmms_app;
     part 2: ALTER ROLE db_datawriter ADD MEMBER bmms_app;
   Nothing else is changed (db_backupoperator was never touched).

   The user name is @u below (default bmms_app; the same as in the Change).
   Before and after are listed. One transaction (XACT_ABORT): all or nothing.
   SQL compatibility level 100 (no THROW, no IIF). Plain ASCII, LF. One batch.
   ============================================================================ */
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @u sysname, @uid int, @sql nvarchar(400);
SET @u = N'bmms_app';   -- the application's database user (the one in the site's connection string)

IF DB_NAME() NOT LIKE 'BMMS%'
BEGIN
    RAISERROR('Stopped: run this script in a BMMS database (the name starts with BMMS). Nothing was changed.', 16, 1);
    RETURN;
END

IF CONVERT(int, SERVERPROPERTY('EngineEdition')) = 5
BEGIN
    RAISERROR('Stopped: this script is for SQL Server only. On Azure SQL Database use the Azure script. Nothing was changed.', 16, 1);
    RETURN;
END

IF DB_NAME() = 'BMMS_Quality'
BEGIN
    RAISERROR('Stopped: BMMS_Quality is the tester''s database; its runner expects these roles (a later step changes it). Nothing was changed.', 16, 1);
    RETURN;
END

SET @uid = DATABASE_PRINCIPAL_ID(@u);
IF @uid IS NULL
BEGIN
    RAISERROR('Stopped: the database user %s does not exist in this database. Nothing was changed.', 16, 1, @u);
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

-- 1. db_datareader
IF NOT EXISTS (SELECT 1 FROM sys.database_role_members
               WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_datareader') AND member_principal_id = @uid)
BEGIN
    SET @sql = N'ALTER ROLE db_datareader ADD MEMBER ' + QUOTENAME(@u) + N';';
    EXEC sp_executesql @sql;
    PRINT 'Done: ' + @u + ' is in db_datareader again.';
END
ELSE
    PRINT 'Already so: ' + @u + ' is in db_datareader.';

-- 2. db_datawriter
IF NOT EXISTS (SELECT 1 FROM sys.database_role_members
               WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_datawriter') AND member_principal_id = @uid)
BEGIN
    SET @sql = N'ALTER ROLE db_datawriter ADD MEMBER ' + QUOTENAME(@u) + N';';
    EXEC sp_executesql @sql;
    PRINT 'Done: ' + @u + ' is in db_datawriter again.';
END
ELSE
    PRINT 'Already so: ' + @u + ' is in db_datawriter.';

COMMIT TRANSACTION;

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

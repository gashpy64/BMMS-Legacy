/* ============================================================================
   BMMS - Azure: take db_datareader and db_datawriter away from the
   application's database user (step SP3b3, SP3 item 7)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Run by the OWNER only, on his word, on Azure SQL Database (the BMMS database on the Azure server),
   after BMMS-Report-AppRights-Step66.sql was run there and its output read
   (part I says what this script would do). Not a numbered step: no Check row,
   no Test script, no marker. Claude Code does not run it.

   It stops, changing nothing, on a database whose name does not start with
   BMMS, on any engine edition other than 5 (SQL Server: use BMMS-Change-AppRights-Local.sql), on BMMS_Quality (the
   tester's runner expects the three roles there until a later step changes
   it), when the user is missing, when the user has no EXECUTE on schema dbo,
   and when a module would need a table right (dynamic SQL other than
   spr_sys_ResetDatabase, another owner, another database, EXECUTE AS).

   What it does (each only when still needed; safe to run again):
     1. the user leaves db_datareader;
     2. the user leaves db_datawriter.
   Every procedure keeps reaching its tables through ownership chaining (all
   dbo). Unchanged: EXECUTE on schema dbo, CONNECT, the DENY to public of step 56, the login
   and its password. (On Azure bmms_app has no db_backupoperator to keep:
   BMMS-Azure-AppUserRights-Change.sql of step SP3a took it away; this script
   does not touch it.)
   spr_sys_ResetDatabase (Reset Database) fails as this user at DBCC
   CHECKIDENT before and after (Known item GM1a gate B).

   The user name is @u below (default bmms_app). Before and after: the role
   memberships and explicit permissions of the user. One transaction
   (XACT_ABORT): all or nothing.
   Undo: BMMS-Rollback-AppRights-Azure.sql only when BOTH parts were reported "Done".
   If only one part was "Done", undo that part by hand, in the same database,
   with its one statement (do not run the Rollback):
     part 1: ALTER ROLE db_datareader ADD MEMBER bmms_app;
     part 2: ALTER ROLE db_datawriter ADD MEMBER bmms_app;
   After the change: sign in to BMMS and open a few pages (Dashboard, Agenda
   Entry, a master page, a report); a missing right shows as the error page,
   with error 229 in the error log. Then run the Rollback and send the error
   log line to Claude.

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

IF CONVERT(int, SERVERPROPERTY('EngineEdition')) <> 5
BEGIN
    RAISERROR('Stopped: this script is for Azure SQL Database only (engine edition 5). On SQL Server use the Local script. Nothing was changed.', 16, 1);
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

-- The same tests as part I of BMMS-Report-AppRights-Step66.sql: the procedures must reach their tables through
-- ownership chaining alone (EXECUTE on schema dbo; no dynamic SQL but spr_sys_ResetDatabase; every object owned
-- through dbo; no other database; no EXECUTE AS)
IF NOT EXISTS (SELECT 1 FROM sys.database_permissions WHERE grantee_principal_id = @uid AND class = 3
               AND major_id = SCHEMA_ID(N'dbo') AND permission_name = 'EXECUTE' AND state IN ('G', 'W'))
BEGIN
    RAISERROR('Stopped: %s has no EXECUTE on schema dbo, so it may still need db_datareader and db_datawriter. Nothing was changed. Send the output of BMMS-Report-AppRights-Step66.sql to Claude.', 16, 1, @u);
    RETURN;
END

IF EXISTS (SELECT 1 FROM sys.sql_modules m JOIN sys.objects o ON o.object_id = m.object_id
           WHERE o.is_ms_shipped = 0 AND o.name <> 'spr_sys_ResetDatabase'
             AND (m.definition LIKE '%sp[_]executesql%' OR m.definition LIKE '%EXEC(@%' OR m.definition LIKE '%EXEC (@%'
                  OR m.definition LIKE '%EXECUTE(@%' OR m.definition LIKE '%EXECUTE (@%'
                  OR m.definition LIKE '%EXEC(N''%' OR m.definition LIKE '%EXEC (N''%' OR m.definition LIKE '%EXEC(''%' OR m.definition LIKE '%EXEC (''%'
                  OR m.definition LIKE '%EXECUTE(N''%' OR m.definition LIKE '%EXECUTE (N''%' OR m.definition LIKE '%EXECUTE(''%' OR m.definition LIKE '%EXECUTE (''%'))
   OR EXISTS (SELECT 1 FROM sys.objects o JOIN sys.schemas s ON s.schema_id = o.schema_id
              WHERE o.is_ms_shipped = 0 AND o.type IN ('U', 'V', 'P', 'FN', 'IF', 'TF', 'TR')
                AND (o.principal_id IS NOT NULL OR USER_NAME(s.principal_id) <> 'dbo'))
   OR EXISTS (SELECT 1 FROM sys.sql_modules m JOIN sys.objects o ON o.object_id = m.object_id
              WHERE o.is_ms_shipped = 0 AND o.name NOT LIKE 'sp[_]%diagram%' AND o.name <> 'fn_diagramobjects'
                AND (m.execute_as_principal_id IS NOT NULL
                     OR EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d
                                WHERE d.referencing_id = m.object_id AND DB_ID(d.referenced_database_name) IS NOT NULL)))
BEGIN
    RAISERROR('Stopped: a module uses dynamic SQL, another owner, another database or EXECUTE AS (parts E, F and H of BMMS-Report-AppRights-Step66.sql). Nothing was changed. Send the report output to Claude.', 16, 1);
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
IF EXISTS (SELECT 1 FROM sys.database_role_members
           WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_datareader') AND member_principal_id = @uid)
BEGIN
    SET @sql = N'ALTER ROLE db_datareader DROP MEMBER ' + QUOTENAME(@u) + N';';
    EXEC sp_executesql @sql;
    PRINT 'Done: ' + @u + ' left db_datareader.';
END
ELSE
    PRINT 'Already so: ' + @u + ' is not in db_datareader.';

-- 2. db_datawriter
IF EXISTS (SELECT 1 FROM sys.database_role_members
           WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_datawriter') AND member_principal_id = @uid)
BEGIN
    SET @sql = N'ALTER ROLE db_datawriter DROP MEMBER ' + QUOTENAME(@u) + N';';
    EXEC sp_executesql @sql;
    PRINT 'Done: ' + @u + ' left db_datawriter.';
END
ELSE
    PRINT 'Already so: ' + @u + ' is not in db_datawriter.';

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

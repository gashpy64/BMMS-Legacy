/* ============================================================================
   BMMS - The table rights of the application's database user (step SP3b3,
   SP3 item 7): does it still need db_datareader and db_datawriter?
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   READ ONLY. It reads the catalog views of the current database; it creates,
   changes and deletes nothing, and it does not impersonate anyone. Run it
   first and send the output to Claude; a Change script is run only after
   that, by the owner, on his word:
     SQL Server (local):     BMMS-Change-AppRights-Local.sql
                             (undo: BMMS-Rollback-AppRights-Local.sql)
     Azure SQL Database:     BMMS-Change-AppRights-Azure.sql
                             (undo: BMMS-Rollback-AppRights-Azure.sql)
   Not a numbered step: no Check row, no Test script, no marker.

   Where: any BMMS database (local SQL Server or Azure SQL Database), as a
   user who can read the catalog (the owner's login, the server admin). The
   user name is in @u below (default bmms_app; on BMMS_Quality the site's user
   is bmms_site).

   Why the two roles may not be needed: every data access of the code is a
   stored procedure in the schema dbo, all owned by dbo (step SP3a, A4). A
   procedure reaches its tables through ownership chaining: EXECUTE on the
   schema dbo is enough, and db_datareader / db_datawriter give nothing more.
   The text SQL in the code needs no table right: sys.parameters and OBJECT_ID
   (metadata of procedures the user may run), SELECT DB_NAME(), and on SQL
   Server BACKUP DATABASE and SERVERPROPERTY (db_backupoperator, kept).
   The chain breaks, and a table right is then needed, only for: dynamic SQL
   (EXEC of a string, sp_executesql), a module or table owned by another user
   than dbo, an object in another schema or database. Parts E to H list them.

   Parts of the output:
     A  the database, the engine edition (5 = Azure SQL Database), the version
     B  the user (type, authentication, default schema)
     C  its database role memberships
     D  its explicit permissions (database, schema and object), DENY included
     E  modules (procedures, functions, triggers, views) with dynamic SQL
     F  objects with their own owner (not the schema owner), or a schema owner
        other than dbo
     G  user tables and views outside the schema dbo
     H  modules that name another database (three-part names) or EXECUTE AS
        (the SSMS diagram objects sp_*diagram* and fn_diagramobjects left out:
        BMMS does not use them)
     I  the reading: what the Change script would do here, or why it would stop

   Expected on BMMS_Test (2026-12-10): C db_backupoperator, db_datareader,
   db_datawriter; D EXECUTE on schema dbo (and the object grant of step SP3a
   on Azure until its Change ran); E spr_sys_ResetDatabase only (DBCC
   CHECKIDENT, which needs table ownership and already fails as bmms_app:
   Known item GM1a gate B; the two roles do not change that); F, G, H none.

   SQL compatibility level 100. Plain ASCII, LF.
   ============================================================================ */
SET NOCOUNT ON;

IF DB_NAME() NOT LIKE 'BMMS%'
BEGIN
    RAISERROR('Run this report in a BMMS database (the name starts with BMMS). Nothing was read.', 16, 1);
    RETURN;
END

DECLARE @u sysname;
SET @u = N'bmms_app';   -- the application's database user; bmms_site on BMMS_Quality

DECLARE @uid int;
SET @uid = DATABASE_PRINCIPAL_ID(@u);

SELECT 'A database' AS part, DB_NAME() AS database_name, CONVERT(int, SERVERPROPERTY('EngineEdition')) AS engine_edition,
       CONVERT(nvarchar(128), SERVERPROPERTY('ProductVersion')) AS product_version, GETDATE() AS read_at;

SELECT 'B user' AS part, dp.name, dp.type_desc, dp.authentication_type_desc, dp.default_schema_name
FROM sys.database_principals dp
WHERE dp.name = @u;

IF @uid IS NULL
    SELECT 'B user' AS part, @u + N' does not exist in this database' AS note;

SELECT 'C role' AS part, r.name AS role_name
FROM sys.database_role_members rm
JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
WHERE rm.member_principal_id = @uid
ORDER BY r.name;

SELECT 'D permission' AS part, p.state_desc, p.permission_name, p.class_desc,
       CASE p.class WHEN 0 THEN DB_NAME() WHEN 1 THEN OBJECT_SCHEMA_NAME(p.major_id) + '.' + OBJECT_NAME(p.major_id)
                    WHEN 3 THEN SCHEMA_NAME(p.major_id) ELSE CONVERT(varchar(20), p.major_id) END AS securable
FROM sys.database_permissions p
WHERE p.grantee_principal_id = @uid
ORDER BY p.class, securable, p.permission_name;

SELECT 'E dynamic SQL' AS part, OBJECT_SCHEMA_NAME(m.object_id) + '.' + OBJECT_NAME(m.object_id) AS module, o.type_desc,
       CASE WHEN m.definition LIKE '%sp[_]executesql%' THEN 'sp_executesql ' ELSE '' END
     + CASE WHEN m.definition LIKE '%EXEC(@%' OR m.definition LIKE '%EXEC (@%' OR m.definition LIKE '%EXECUTE(@%' OR m.definition LIKE '%EXECUTE (@%' OR m.definition LIKE '%EXEC(N''%' OR m.definition LIKE '%EXEC (N''%' OR m.definition LIKE '%EXEC(''%' OR m.definition LIKE '%EXEC (''%' OR m.definition LIKE '%EXECUTE(N''%' OR m.definition LIKE '%EXECUTE (N''%' OR m.definition LIKE '%EXECUTE(''%' OR m.definition LIKE '%EXECUTE (''%' THEN 'EXEC(string) ' ELSE '' END
     + CASE WHEN m.definition LIKE '%DBCC%' THEN 'DBCC' ELSE '' END AS found
FROM sys.sql_modules m
JOIN sys.objects o ON o.object_id = m.object_id
WHERE o.is_ms_shipped = 0
  AND (m.definition LIKE '%sp[_]executesql%' OR m.definition LIKE '%EXEC(@%' OR m.definition LIKE '%EXEC (@%' OR m.definition LIKE '%EXECUTE(@%' OR m.definition LIKE '%EXECUTE (@%' OR m.definition LIKE '%EXEC(N''%' OR m.definition LIKE '%EXEC (N''%' OR m.definition LIKE '%EXEC(''%' OR m.definition LIKE '%EXEC (''%' OR m.definition LIKE '%EXECUTE(N''%' OR m.definition LIKE '%EXECUTE (N''%' OR m.definition LIKE '%EXECUTE(''%' OR m.definition LIKE '%EXECUTE (''%' OR m.definition LIKE '%DBCC%')
ORDER BY module;

SELECT 'F own owner' AS part, SCHEMA_NAME(o.schema_id) + '.' + o.name AS object_name, o.type_desc,
       USER_NAME(o.principal_id) AS object_owner, USER_NAME(s.principal_id) AS schema_owner
FROM sys.objects o
JOIN sys.schemas s ON s.schema_id = o.schema_id
WHERE o.is_ms_shipped = 0 AND o.type IN ('U', 'V', 'P', 'FN', 'IF', 'TF', 'TR')
  AND (o.principal_id IS NOT NULL OR USER_NAME(s.principal_id) <> 'dbo')
ORDER BY object_name;

SELECT 'G outside dbo' AS part, SCHEMA_NAME(o.schema_id) + '.' + o.name AS object_name, o.type_desc
FROM sys.objects o
WHERE o.is_ms_shipped = 0 AND o.type IN ('U', 'V') AND o.schema_id <> SCHEMA_ID('dbo') AND o.name <> 'sysdiagrams'
ORDER BY object_name;

SELECT 'H other database or EXECUTE AS' AS part, OBJECT_SCHEMA_NAME(m.object_id) + '.' + OBJECT_NAME(m.object_id) AS module,
       CASE WHEN m.execute_as_principal_id IS NOT NULL THEN 'EXECUTE AS ' ELSE '' END
     + CASE WHEN EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d
                         WHERE d.referencing_id = m.object_id AND DB_ID(d.referenced_database_name) IS NOT NULL) THEN 'another database' ELSE '' END AS found
FROM sys.sql_modules m
JOIN sys.objects o ON o.object_id = m.object_id
WHERE o.is_ms_shipped = 0
  AND o.name NOT LIKE 'sp[_]%diagram%' AND o.name <> 'fn_diagramobjects'   -- the SSMS diagram objects (not used by BMMS)
  AND (m.execute_as_principal_id IS NOT NULL
       OR EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d
                  WHERE d.referencing_id = m.object_id AND DB_ID(d.referenced_database_name) IS NOT NULL))
ORDER BY module;

-- I: the reading (the same tests as the Change scripts)
DECLARE @SchemaExec int, @Reader int, @Writer int, @Dynamic int, @Broken int, @Other int, @Edition int;
SET @Edition = CONVERT(int, SERVERPROPERTY('EngineEdition'));
SET @SchemaExec = CASE WHEN EXISTS (SELECT 1 FROM sys.database_permissions WHERE grantee_principal_id = @uid AND class = 3
                                    AND major_id = SCHEMA_ID(N'dbo') AND permission_name = 'EXECUTE' AND state IN ('G', 'W')) THEN 1 ELSE 0 END;
SET @Reader = CASE WHEN EXISTS (SELECT 1 FROM sys.database_role_members WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_datareader')
                                AND member_principal_id = @uid) THEN 1 ELSE 0 END;
SET @Writer = CASE WHEN EXISTS (SELECT 1 FROM sys.database_role_members WHERE role_principal_id = DATABASE_PRINCIPAL_ID(N'db_datawriter')
                                AND member_principal_id = @uid) THEN 1 ELSE 0 END;
SET @Dynamic = (SELECT COUNT(*) FROM sys.sql_modules m JOIN sys.objects o ON o.object_id = m.object_id
                WHERE o.is_ms_shipped = 0 AND OBJECT_NAME(m.object_id) <> 'spr_sys_ResetDatabase'
                  AND (m.definition LIKE '%sp[_]executesql%' OR m.definition LIKE '%EXEC(@%' OR m.definition LIKE '%EXEC (@%' OR m.definition LIKE '%EXECUTE(@%' OR m.definition LIKE '%EXECUTE (@%' OR m.definition LIKE '%EXEC(N''%' OR m.definition LIKE '%EXEC (N''%' OR m.definition LIKE '%EXEC(''%' OR m.definition LIKE '%EXEC (''%' OR m.definition LIKE '%EXECUTE(N''%' OR m.definition LIKE '%EXECUTE (N''%' OR m.definition LIKE '%EXECUTE(''%' OR m.definition LIKE '%EXECUTE (''%'));
SET @Broken = (SELECT COUNT(*) FROM sys.objects o JOIN sys.schemas s ON s.schema_id = o.schema_id
               WHERE o.is_ms_shipped = 0 AND o.type IN ('U', 'V', 'P', 'FN', 'IF', 'TF', 'TR')
                 AND (o.principal_id IS NOT NULL OR USER_NAME(s.principal_id) <> 'dbo'));
SET @Other = (SELECT COUNT(*) FROM sys.sql_modules m JOIN sys.objects o ON o.object_id = m.object_id
              WHERE o.is_ms_shipped = 0 AND o.name NOT LIKE 'sp[_]%diagram%' AND o.name <> 'fn_diagramobjects'
                AND (m.execute_as_principal_id IS NOT NULL
                     OR EXISTS (SELECT 1 FROM sys.sql_expression_dependencies d
                                WHERE d.referencing_id = m.object_id AND DB_ID(d.referenced_database_name) IS NOT NULL)));

SELECT 'I reading' AS part,
       CASE WHEN DB_NAME() = 'BMMS_Quality' THEN 'BMMS_Quality is the tester''s database: the Change scripts stop here until a later step changes the runner (it expects the three roles).'
            WHEN @uid IS NULL THEN 'The user ' + @u + ' does not exist here: nothing to change (on BMMS_Quality the site''s user is bmms_site: set @u).'
            WHEN @SchemaExec = 0 THEN 'Stop: ' + @u + ' has no EXECUTE on schema dbo; it may need the two roles. Send this output to Claude.'
            WHEN @Dynamic > 0 OR @Broken > 0 OR @Other > 0 THEN 'Stop: E lists a module other than spr_sys_ResetDatabase, or F or H lists an object (dynamic SQL, another owner, another database, EXECUTE AS). Send this output to Claude.'
            WHEN @Reader = 0 AND @Writer = 0 THEN 'Already so: ' + @u + ' is in neither db_datareader nor db_datawriter.'
            ELSE 'The Change script for ' + CASE WHEN @Edition = 5 THEN 'Azure (BMMS-Change-AppRights-Azure.sql)' ELSE 'SQL Server (BMMS-Change-AppRights-Local.sql)' END
               + ' would take ' + @u + ' out of' + CASE WHEN @Reader = 1 THEN ' db_datareader' ELSE '' END
               + CASE WHEN @Reader = 1 AND @Writer = 1 THEN ' and' ELSE '' END + CASE WHEN @Writer = 1 THEN ' db_datawriter' ELSE '' END
               + '; EXECUTE on schema dbo stays' + CASE WHEN @Edition = 5 THEN '' ELSE ', and db_backupoperator stays (Backup Database)' END + '.'
               + CASE WHEN IS_ROLEMEMBER(N'db_owner', @u) = 1 THEN ' Note: ' + @u + ' is also in db_owner, which reads and writes every table: taking the two roles away would change nothing until db_owner goes too.' ELSE '' END
       END AS reading;

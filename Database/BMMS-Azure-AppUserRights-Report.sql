/* ============================================================================
   BMMS - Azure: the rights of the application's database user bmms_app (step SP3a, item 5)
   ----------------------------------------------------------------------------
   READ ONLY. It reads the catalog views of the current database; it creates,
   changes and deletes nothing. Run it first, and send the output to Claude;
   BMMS-Azure-AppUserRights-Change.sql is run only after that, by the owner.

   Where: the BMMS database on Azure SQL Database (bmmstest, database BMMS_Test),
   as the server admin or another user who can read the catalog. It also runs on
   a local copy (it was run on .\SQLEXPRESS BMMS_Test for the SP3a plan).

   Parts of the output:
     A  the database, the engine edition (5 = Azure SQL Database) and the version
     B  the user bmms_app (type, authentication, default schema)
     C  its database role memberships
     D  its explicit permissions (database, schema and object)
     E  object EXECUTE grants that its EXECUTE on the schema already covers
     F  the DENY to public of step 56, for reference

   SQL compatibility level 100. Plain ASCII, LF.
   ============================================================================ */
SET NOCOUNT ON;

IF DB_NAME() NOT LIKE 'BMMS%'
BEGIN
    RAISERROR('Run this report in a BMMS database (the name starts with BMMS).', 16, 1);
    RETURN;
END

DECLARE @u sysname;
SET @u = N'bmms_app';

SELECT 'A database' AS part, DB_NAME() AS database_name, CONVERT(int, SERVERPROPERTY('EngineEdition')) AS engine_edition,
       CONVERT(nvarchar(128), SERVERPROPERTY('ProductVersion')) AS product_version, GETDATE() AS read_at;

SELECT 'B user' AS part, dp.name, dp.type_desc, dp.authentication_type_desc, dp.default_schema_name,
       CASE WHEN dp.sid IS NULL THEN 'no sid' ELSE CONVERT(varchar(100), dp.sid, 1) END AS sid
FROM sys.database_principals dp
WHERE dp.name = @u;

SELECT 'C role memberships' AS part, r.name AS role_name
FROM sys.database_role_members rm
JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
JOIN sys.database_principals m ON m.principal_id = rm.member_principal_id
WHERE m.name = @u
ORDER BY r.name;

SELECT 'D explicit permissions' AS part, p.state_desc, p.permission_name, p.class_desc,
       CASE p.class
            WHEN 0 THEN DB_NAME()
            WHEN 1 THEN OBJECT_SCHEMA_NAME(p.major_id) + '.' + OBJECT_NAME(p.major_id)
            WHEN 3 THEN SCHEMA_NAME(p.major_id)
            ELSE CONVERT(varchar(20), p.major_id) END AS securable,
       g.name AS grantor
FROM sys.database_permissions p
JOIN sys.database_principals dp ON dp.principal_id = p.grantee_principal_id
LEFT JOIN sys.database_principals g ON g.principal_id = p.grantor_principal_id
WHERE dp.name = @u
ORDER BY p.class, securable, p.permission_name;

-- E: object-level EXECUTE grants that the schema-level EXECUTE on dbo already covers
SELECT 'E object EXECUTE covered by schema EXECUTE' AS part,
       OBJECT_SCHEMA_NAME(p.major_id) + '.' + OBJECT_NAME(p.major_id) AS object_name
FROM sys.database_permissions p
JOIN sys.database_principals dp ON dp.principal_id = p.grantee_principal_id
WHERE dp.name = @u AND p.class = 1 AND p.permission_name = 'EXECUTE' AND p.state = 'G'
  AND EXISTS (SELECT 1 FROM sys.database_permissions s
              WHERE s.grantee_principal_id = p.grantee_principal_id AND s.class = 3
                AND s.major_id = SCHEMA_ID(OBJECT_SCHEMA_NAME(p.major_id))
                AND s.permission_name = 'EXECUTE' AND s.state = 'G');

-- F: DENY to public on objects (step 56), for reference
SELECT 'F deny to public' AS part, p.permission_name, OBJECT_SCHEMA_NAME(p.major_id) + '.' + OBJECT_NAME(p.major_id) AS object_name
FROM sys.database_permissions p
WHERE p.grantee_principal_id = DATABASE_PRINCIPAL_ID('public') AND p.state = 'D' AND p.class = 1
ORDER BY object_name, p.permission_name;

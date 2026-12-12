/* ============================================================================
   BMMS - Tests for BMMS-Fix-ConfirmedDecision-Step58.sql (step 58, step FU3)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Run AFTER BMMS-Fix-ConfirmedDecision-Step58.sql, on the TEST COPY
   (BMMS_Test), in a NEW query window. It stops if step 58 is not installed.

   Creates its own committee, one meeting (no CreatedOn: it counts as older
   than step 23, so the workflow order does not apply), five agenda items and
   their minutes, with made-up sample values only (ZZ58), and checks:
     * the markers (step 58 and the steps 6, 16, 17, 18, 23, 31 and 38 kept),
       the parameters, DT001 Followup is DecisionTypeId 1, no feature above
       compatibility level 100 in the new texts, the THROW kept once
     * a confirmed item: a decision changed away from Followup is refused
       (Reason 35, ReasonDetail the agenda number); the item, its mapping
       rows, its history rows and the minute are unchanged
     * a multi-row save as the page makes it (one transaction): a Pending row
       saved, then a confirmed row refused; after the page's rollback the
       Pending row is unchanged too
     * a Pending item changed away from Followup is deleted with its rows, as
       before; a reopened item behaves as Pending
     * a confirmed minute that stays Followup: Directions, Actual Resolution,
       due date and Short Text save as before; nothing is written to the
       action item or its mapping rows (owner answer D5); a Pending one still
       gets the Directions copy and ReadStatus 1, as before
     * a Confirm made between page load and save is caught (Reason 35); the
       action item is read under UPDLOCK, HOLDLOCK (text check: one query
       window cannot hold two sessions; the two-tab check is the owner's)
     * the acting user of spr_UpdateMinutes: since step 65 a Manager is
       refused (Reason 38), the Controller saves
     * spr_GetConfirmedFollowupMinutes: the confirmed minutes for an active
       Controller; Reason 8 for a missing, inactive or system user; Reason 4
       for a Manager and an Executive user; no rows when refused
     * confirmed minutes (C) are still refused first (Reason 7)
     * afterwards Minutes, Action_Item, ActionItem_User_Map,
       Action_Item_Status_History, Agenda and Audit_Trail_Master as before,
       no ZZ58 row left, every identity counter put back

   Everything runs inside one transaction that is ROLLED BACK.

   Result: one grid, one row per check. Status should be PASS for every row.
   SKIPPED means a user or lookup row needed for the checks does not exist.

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
ELSE IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') NOT LIKE '%ConfirmedDecision-Step58%'
         OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes')), '') NOT LIKE '%ConfirmedDecision-Step58%')
BEGIN
    RAISERROR('Step 58 is not installed in "%s". Run BMMS-Fix-ConfirmedDecision-Step58.sql first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase);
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

CREATE TABLE #T (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(400), Actual VARCHAR(400));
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
SELECT 'Minutes', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(MinutesId, DecisionTypeId, DueDate, StatusId, UpdatedOn, UpdatedBy)), 0) AS VARCHAR(12)) FROM Minutes
UNION ALL
SELECT 'Action_Item', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(ActionItemId, MinutesId, IsComplied, IsConfirmed, UpdatedOn)), 0) AS VARCHAR(12)) FROM Action_Item
UNION ALL
SELECT 'ActionItem_User_Map', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(ActionItemId, UserId, ReadStatus, StatusId)), 0) AS VARCHAR(12)) FROM ActionItem_User_Map
UNION ALL
SELECT 'Action_Item_Status_History', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(StatusHistoryId), 0) AS VARCHAR(12)) FROM Action_Item_Status_History
UNION ALL
SELECT 'Agenda', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AgendaId, ShortText, ProposedResolution)), 0) AS VARCHAR(12)) FROM Agenda
UNION ALL
SELECT 'Audit_Trail_Master', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master
UNION ALL
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;
GO

DECLARE @T TABLE (TestNo INT IDENTITY(1,1), Test VARCHAR(200), Expected VARCHAR(400), Actual VARCHAR(400));
DECLARE @R TABLE (Result INT, Reason INT, ReasonDetail NVARCHAR(2000),
                  Txt AS ('Result ' + CAST(Result AS VARCHAR(2)) + ', Reason ' + CAST(Reason AS VARCHAR(3))));
DECLARE @G TABLE (MinutesId INT, AgendaNo VARCHAR(50));

DECLARE @Now DATETIME = GETDATE();
DECLARE @MDate DATETIME = DATEADD(DAY, 10, CAST(CAST(GETDATE() AS date) AS DATETIME));   -- the meeting date
DECLARE @Ctl INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                    WHERE r.RoleCode = 'controller' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
DECLARE @Ctl2 INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                     WHERE r.RoleCode = 'controller' AND u.AccountStatus = 1 AND u.IsSystem = 0 AND u.UserId <> @Ctl ORDER BY u.UserId);
DECLARE @Mgr INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                    WHERE r.RoleCode = 'manager' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
DECLARE @Mds INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                    WHERE r.RoleCode = 'executive' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
DECLARE @Usr INT = (SELECT TOP 1 u.UserId FROM Users u JOIN Roles r ON r.RoleId = u.RoleId
                    WHERE r.RoleCode = 'user' AND u.AccountStatus = 1 AND u.IsSystem = 0 ORDER BY u.UserId);
DECLARE @Sys INT = (SELECT TOP 1 UserId FROM Users WHERE IsSystem = 1 ORDER BY UserId);
DECLARE @Dept INT = (SELECT TOP 1 DepartmentId FROM Department ORDER BY DepartmentId);
DECLARE @SubjectTypeId INT = (SELECT TOP 1 SubjectTypeId FROM Subject_Type ORDER BY SubjectTypeId);
DECLARE @Followup INT = (SELECT DecisionTypeId FROM Decision_Type WHERE DecisionTypeCode = 'DT001');
DECLARE @Other INT = (SELECT TOP 1 DecisionTypeId FROM Decision_Type WHERE DecisionTypeId <> 1 ORDER BY DecisionTypeId);
DECLARE @C INT, @Mt INT, @Ag INT, @K INT;
DECLARE @Mi1 INT, @Mi2 INT, @Mi3 INT, @Mi4 INT, @Mi5 INT;
DECLARE @I1 INT, @I2 INT, @I3 INT, @I4 INT, @I5 INT;
DECLARE @X XML, @Res INT, @Rsn INT, @Sv INT, @Sk INT;
DECLARE @S1 VARCHAR(400), @S2 VARCHAR(400), @Txt VARCHAR(400), @Def NVARCHAR(MAX), @Def2 NVARCHAR(MAX);
DECLARE @DueArg DATETIME;

IF (@Ctl IS NULL OR @Ctl2 IS NULL OR @Mgr IS NULL OR @Mds IS NULL OR @Usr IS NULL OR @Sys IS NULL OR @Dept IS NULL
    OR @SubjectTypeId IS NULL OR @Followup IS NULL OR @Other IS NULL)
BEGIN
    INSERT INTO @T VALUES ('Two active Controllers, a Manager, an Executive, a User, the system account, a department, a subject type, DT001 and one other decision', 'PASS', 'SKIPPED');
    GOTO Report;
END

---------------------------------------------------------------------------
-- 1. Installation
---------------------------------------------------------------------------
SET @Def = OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes'));
SET @Def2 = OBJECT_DEFINITION(OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes'));
INSERT INTO @T SELECT 'Marker ConfirmedDecision-Step58 on spr_UpdateMinutes and spr_GetConfirmedFollowupMinutes', 'yes yes',
       CASE WHEN @Def LIKE '%ConfirmedDecision-Step58%' THEN 'yes' ELSE 'no' END + ' '
     + CASE WHEN @Def2 LIKE '%ConfirmedDecision-Step58%' THEN 'yes' ELSE 'no' END;
INSERT INTO @T SELECT 'spr_UpdateMinutes keeps the texts of steps 6 (FK #5), 16, 17, 18, 23, 31 and 38 (both markers)', 'yes',
       CASE WHEN @Def LIKE '%FK #5%' AND @Def LIKE '%MeetingLocks-Step16%' AND @Def LIKE '%UserStatus2b-Step17%'
             AND @Def LIKE '%SystemAccount3-Step18%' AND @Def LIKE '%WorkflowOrder-Step23%' AND @Def LIKE '%UnicodeText-Step31%'
             AND @Def LIKE '%MinutesDueDate-Step38%' AND @Def LIKE '%DueDateKeep-Step38%' THEN 'yes' ELSE 'no' END;
INSERT INTO @T SELECT 'Parameters: spr_UpdateMinutes as step 38; spr_GetConfirmedFollowupMinutes (two outputs)',
       '@Code,@MinutesId,@DecisionTypeId,@Directions,@ActualResolution,@ShortText,@CreatedBy,@UpdatedBy,@DueDate | @ActingUserId,@MeetingId,@Result,@Reason; outputs 2',
       ISNULL(STUFF((SELECT ',' + name FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_UpdateMinutes') ORDER BY parameter_id
                     FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, ''), 'none') + ' | '
     + ISNULL(STUFF((SELECT ',' + name FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes') ORDER BY parameter_id
                     FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 1, ''), 'none') + '; outputs '
     + CAST((SELECT COUNT(*) FROM sys.parameters WHERE object_id = OBJECT_ID('dbo.spr_GetConfirmedFollowupMinutes') AND is_output = 1) AS VARCHAR(4));
INSERT INTO @T SELECT 'Decision_Type DT001 is Followup with DecisionTypeId 1 (the id the procedure and the page use)', 'DT001 Followup 1',
       ISNULL((SELECT DecisionTypeCode + ' ' + DecisionTypeName + ' ' + CAST(DecisionTypeId AS VARCHAR(12)) FROM Decision_Type WHERE DecisionTypeCode = 'DT001'), 'none');
INSERT INTO @T SELECT 'No TRY_CONVERT, IIF, CONCAT, FORMAT or OFFSET in the two texts; THROW kept once in spr_UpdateMinutes, none in the new one', 'none; 1 0',
       CASE WHEN @Def + @Def2 LIKE '%TRY[_]CONVERT(%' OR @Def + @Def2 LIKE '%IIF(%' OR @Def + @Def2 LIKE '%CONCAT(%'
                 OR @Def + @Def2 LIKE '%FORMAT(%' OR @Def + @Def2 LIKE '%OFFSET %' THEN 'found' ELSE 'none' END + '; '
     + CAST((LEN(@Def) - LEN(REPLACE(@Def, 'THROW;', ''))) / 6 AS VARCHAR(4)) + ' '
     + CAST((LEN(@Def2) - LEN(REPLACE(@Def2, 'THROW', ''))) / 5 AS VARCHAR(4));
INSERT INTO @T SELECT 'Code All reads the action item under UPDLOCK, HOLDLOCK (a Confirm waits for the save)', 'yes',
       CASE WHEN @Def LIKE '%FROM Action_Item WITH (UPDLOCK, HOLDLOCK)%WHERE MinutesId = @MinutesId AND ISNULL(IsConfirmed, 0) = 1%' THEN 'yes' ELSE 'no' END;

BEGIN TRANSACTION;

BEGIN TRY

    ---------------------------------------------------------------------------
    -- 2. Fixtures (made-up names): one meeting, five items entered by a User, minutes not yet saved
    ---------------------------------------------------------------------------
    INSERT INTO Committee (CommitteeCode, CommitteeName, IncorporationDate, StatusId, Board) VALUES ('Z58', 'ZZ step 58 committee', '2000-01-01', 1, 0);
    SET @C = SCOPE_IDENTITY();
    INSERT INTO Meeting (MeetingNo, CommitteeId, Place, Venue, MeetingDate, MeetingTime, AgendaSubmissionDate, AgendaStatus, MinutesStatus)
    VALUES ('99958', @C, 'ZZ58 test', 'ZZ', @MDate, '10:00', @MDate, 'Close', 'Open');
    SET @Mt = SCOPE_IDENTITY();

    SET @K = 1;
    WHILE (@K <= 5)
    BEGIN
        INSERT INTO Agenda (AgendaNo, CommitteeId, MeetingId, DepartmentId, SubjectTypeId, ShortText, AgendaType, AgendaText, ProposedResolution,
                            CurrentStatus, AgendaStatusCode, CreatedOn, CreatedBy)
        VALUES ('ZZ58-00' + CAST(@K AS VARCHAR(1)), @C, @Mt, @Dept, @SubjectTypeId, N'ZZ58 short ' + CAST(@K AS NVARCHAR(1)), 'Entry', N'ZZ58 text',
                N'ZZ58 resolution', 'New', 'ACA', @Now, @Usr);
        SET @Ag = SCOPE_IDENTITY();
        INSERT INTO Minutes (AgendaId, DecisionTypeId, DueDate, Directions, ActualResolution, StatusId, CreatedOn, CreatedBy)
        VALUES (@Ag, @Other, NULL, N'ZZ58 first directions', N'ZZ58 resolution', 0, @Now, @Usr);
        IF (@K = 1) SET @Mi1 = SCOPE_IDENTITY();
        IF (@K = 2) SET @Mi2 = SCOPE_IDENTITY();
        IF (@K = 3) SET @Mi3 = SCOPE_IDENTITY();
        IF (@K = 4) SET @Mi4 = SCOPE_IDENTITY();
        IF (@K = 5) SET @Mi5 = SCOPE_IDENTITY();
        SET @K = @K + 1;
    END

    -- Every minute saved as Followup (Save minutes): one action item each, mapped to the User who entered the item
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi1, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 1', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi2, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 2', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi3, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 3', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi4, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 4', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi5, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 5', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    SET @I1 = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @Mi1);
    SET @I2 = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @Mi2);
    SET @I3 = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @Mi3);
    SET @I4 = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @Mi4);
    SET @I5 = (SELECT ActionItemId FROM Action_Item WHERE MinutesId = @Mi5);
    INSERT INTO @T SELECT 'Fixture: five minutes saved as Followup (Results), one action item and one mapping row each', '1 1 1 1 1; 5 5',
           ISNULL(STUFF((SELECT ' ' + CAST(Result AS VARCHAR(2)) FROM @R FOR XML PATH('')), 1, 1, ''), 'none') + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId IN (@I1, @I2, @I3, @I4, @I5)) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM ActionItem_User_Map WHERE ActionItemId IN (@I1, @I2, @I3, @I4, @I5) AND UserId = @Usr) AS VARCHAR(12));

    -- Items 1, 3 and 5 confirmed on the Followup page (spr_SaveFollowupConfirmed, as the Controller)
    SET @X = CAST(N'<items><i id="' + CAST(@I1 AS NVARCHAR(12)) + N'"/><i id="' + CAST(@I3 AS NVARCHAR(12)) + N'"/><i id="'
                  + CAST(@I5 AS NVARCHAR(12)) + N'"/></items>' AS XML);
    EXEC dbo.spr_SaveFollowupConfirmed @ActingUserId = @Ctl, @Items = @X, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT, @Saved = @Sv OUTPUT, @Skipped = @Sk OUTPUT;
    INSERT INTO @T SELECT 'Fixture: items 1, 3 and 5 confirmed (Result, Saved; history rows)', '1 3; 3',
           CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Sv AS VARCHAR(4)) + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item_Status_History WHERE ActionItemId IN (@I1, @I3, @I5)) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- 3. R1: a confirmed item, decision changed away from Followup
    ---------------------------------------------------------------------------
    SELECT @S1 = CAST(Directions AS VARCHAR(200)) + ' ' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Action_Item WHERE ActionItemId = @I1;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi1, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 1 changed', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Confirmed item 1, decision changed away: refused (Reason 35, the agenda number); item, mapping, history; decision; short text',
           'Result 0, Reason 35 ZZ58-001; 1 1 1; decision 1; ZZ58 short 1',
           ISNULL((SELECT TOP 1 Txt + ' ' + CAST(ReasonDetail AS VARCHAR(50)) FROM @R), 'none') + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I1) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM ActionItem_User_Map WHERE ActionItemId = @I1) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM Action_Item_Status_History WHERE ActionItemId = @I1) AS VARCHAR(12)) + '; decision '
         + CAST((SELECT DecisionTypeId FROM Minutes WHERE MinutesId = @Mi1) AS VARCHAR(12)) + '; '
         + CAST((SELECT a.ShortText FROM Agenda a JOIN Minutes mi ON mi.AgendaId = a.AgendaId WHERE mi.MinutesId = @Mi1) AS VARCHAR(100));
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi1, @DecisionTypeId = NULL,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 1', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Confirmed item 1, no decision (NULL): refused as well; the item and its Directions and UpdatedOn unchanged',
           'Result 0, Reason 35; 1; unchanged',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I1) AS VARCHAR(12)) + '; '
         + CASE WHEN (SELECT CAST(Directions AS VARCHAR(200)) + ' ' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Action_Item WHERE ActionItemId = @I1) = @S1
                THEN 'unchanged' ELSE 'changed' END;

    ---------------------------------------------------------------------------
    -- 4. R2: a multi-row save as the page makes it (one transaction, rolled back on a refusal)
    ---------------------------------------------------------------------------
    SELECT @S2 = CAST(a.ShortText AS VARCHAR(100)) + ' ' + CAST(mi.DecisionTypeId AS VARCHAR(12)) + ' ' + CONVERT(VARCHAR(23), mi.UpdatedOn, 121)
    FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId WHERE mi.MinutesId = @Mi2;
    SAVE TRANSACTION PageSubmit58;
    DELETE FROM @R;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi2, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 2 in the Submit', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi1, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 1', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi5, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 5', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    SET @Txt = ISNULL(STUFF((SELECT ' | ' + Txt + CASE WHEN ReasonDetail <> N'' THEN ' ' + CAST(ReasonDetail AS VARCHAR(50)) ELSE '' END FROM @R
                             FOR XML PATH(''), TYPE).value('.', 'VARCHAR(400)'), 1, 3, ''), 'none');
    ROLLBACK TRANSACTION PageSubmit58;   -- what the page does after a refusal
    INSERT INTO @T SELECT 'Submit of rows 2 (Pending, saved), 1 and 5 (confirmed, both refused): the results; the refused rows named',
           'Result 1, Reason 0 | Result 0, Reason 35 ZZ58-001 | Result 0, Reason 35 ZZ58-005', @Txt;
    INSERT INTO @T SELECT 'After the page''s rollback: row 2 (short text, decision, UpdatedOn) unchanged; items 1 and 5 kept', 'unchanged; 1 1',
           CASE WHEN (SELECT CAST(a.ShortText AS VARCHAR(100)) + ' ' + CAST(mi.DecisionTypeId AS VARCHAR(12)) + ' ' + CONVERT(VARCHAR(23), mi.UpdatedOn, 121)
                      FROM Minutes mi JOIN Agenda a ON a.AgendaId = mi.AgendaId WHERE mi.MinutesId = @Mi2) = @S2 THEN 'unchanged' ELSE 'changed' END + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I1) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I5) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- 5. D5: a confirmed minute that stays Followup; Directions, Actual Resolution, due date, Short Text
    ---------------------------------------------------------------------------
    SELECT @S1 = CAST(Directions AS VARCHAR(200)) + ' ' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Action_Item WHERE ActionItemId = @I1;
    SET @S2 = (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(ActionItemId, UserId, ReadStatus, StatusId)), 0) AS VARCHAR(12))
               FROM ActionItem_User_Map WHERE ActionItemId = @I1);
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'Directions', @MinutesId = @Mi1, @DecisionTypeId = @Followup,
         @Directions = N'ZZ58 new directions', @ActualResolution = N'', @ShortText = N'', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Confirmed minute 1, Directions saved: as before (Minutes.Directions); the item untouched', 'Result 1, Reason 0; ZZ58 new directions; unchanged',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; ' + CAST((SELECT Directions FROM Minutes WHERE MinutesId = @Mi1) AS VARCHAR(200)) + '; '
         + CASE WHEN (SELECT CAST(Directions AS VARCHAR(200)) + ' ' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Action_Item WHERE ActionItemId = @I1) = @S1
                THEN 'unchanged' ELSE 'changed' END;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'ActualResolution', @MinutesId = @Mi1, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'ZZ58 new actual', @ShortText = N'', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Confirmed minute 1, Actual Resolution saved: as before (Minutes and the agenda''s proposed resolution); the item untouched (with step 71 installed: the proposed resolution is kept)',
           CASE WHEN ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_UpdateMinutes')), '') LIKE '%ProcedureFixes-Step71%'
                THEN 'Result 1, Reason 0; ZZ58 new actual ZZ58 resolution; unchanged'
                ELSE 'Result 1, Reason 0; ZZ58 new actual ZZ58 new actual; unchanged' END,
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; ' + CAST((SELECT ActualResolution FROM Minutes WHERE MinutesId = @Mi1) AS VARCHAR(200)) + ' '
         + CAST((SELECT a.ProposedResolution FROM Agenda a JOIN Minutes mi ON mi.AgendaId = a.AgendaId WHERE mi.MinutesId = @Mi1) AS VARCHAR(200)) + '; '
         + CASE WHEN (SELECT CAST(Directions AS VARCHAR(200)) + ' ' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Action_Item WHERE ActionItemId = @I1) = @S1
                THEN 'unchanged' ELSE 'changed' END;
    SET @DueArg = DATEADD(DAY, 3, @MDate);
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi1, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 1 again', @CreatedBy = @Ctl, @UpdatedBy = @Ctl, @DueDate = @DueArg;
    INSERT INTO @T SELECT 'Confirmed minute 1 saved as Followup with a due date and a new short text: the minute as before; Action_Item and its mapping rows unchanged (D5)',
           'Result 1, Reason 0; decision 1, status 1; due ' + CONVERT(VARCHAR(10), @DueArg, 120) + '; ZZ58 short 1 again; item unchanged; mapping unchanged ' + @S2,
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; decision ' + CAST((SELECT DecisionTypeId FROM Minutes WHERE MinutesId = @Mi1) AS VARCHAR(12))
         + ', status ' + CAST((SELECT StatusId FROM Minutes WHERE MinutesId = @Mi1) AS VARCHAR(12))
         + '; due ' + ISNULL((SELECT CONVERT(VARCHAR(10), DueDate, 120) FROM Minutes WHERE MinutesId = @Mi1), 'NULL') + '; '
         + CAST((SELECT a.ShortText FROM Agenda a JOIN Minutes mi ON mi.AgendaId = a.AgendaId WHERE mi.MinutesId = @Mi1) AS VARCHAR(100)) + '; item '
         + CASE WHEN (SELECT CAST(Directions AS VARCHAR(200)) + ' ' + CONVERT(VARCHAR(23), UpdatedOn, 121) FROM Action_Item WHERE ActionItemId = @I1) = @S1
                THEN 'unchanged' ELSE 'changed' END + '; mapping '
         + CASE WHEN (SELECT CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(ActionItemId, UserId, ReadStatus, StatusId)), 0) AS VARCHAR(12))
                      FROM ActionItem_User_Map WHERE ActionItemId = @I1) = @S2 THEN 'unchanged ' ELSE 'changed ' END + @S2;
    INSERT INTO @T SELECT 'Confirmed item 1 after that save: still confirmed, mapping ReadStatus 0, Directions still the first ones', '1; 0; ZZ58 first directions',
           CAST((SELECT ISNULL(IsConfirmed, 0) FROM Action_Item WHERE ActionItemId = @I1) AS VARCHAR(4)) + '; '
         + CAST((SELECT MAX(ReadStatus) FROM ActionItem_User_Map WHERE ActionItemId = @I1) AS VARCHAR(4)) + '; '
         + CAST((SELECT Directions FROM Action_Item WHERE ActionItemId = @I1) AS VARCHAR(200));

    -- A Pending item that stays Followup: the Directions copy and ReadStatus 1, as before
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'Directions', @MinutesId = @Mi4, @DecisionTypeId = @Followup,
         @Directions = N'ZZ58 directions 4', @ActualResolution = N'', @ShortText = N'', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi4, @DecisionTypeId = @Followup,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 4', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Pending item 4 saved as Followup: as before, the Directions copied into the item and ReadStatus 1', 'Result 1, Reason 0; ZZ58 directions 4; 1',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; ' + CAST((SELECT Directions FROM Action_Item WHERE ActionItemId = @I4) AS VARCHAR(200)) + '; '
         + CAST((SELECT MIN(ReadStatus) FROM ActionItem_User_Map WHERE ActionItemId = @I4) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 6. R5 and R6: a Pending item and a reopened item changed away from Followup (deleted, as before)
    ---------------------------------------------------------------------------
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi2, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 2', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Pending item 2, decision changed away: saved; item and mapping rows deleted (as before); decision; due date',
           'Result 1, Reason 0; 0 0; decision ' + CAST(@Other AS VARCHAR(12)) + '; due NULL',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I2) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM ActionItem_User_Map WHERE ActionItemId = @I2) AS VARCHAR(12)) + '; decision '
         + CAST((SELECT DecisionTypeId FROM Minutes WHERE MinutesId = @Mi2) AS VARCHAR(12)) + '; due '
         + ISNULL((SELECT CONVERT(VARCHAR(10), DueDate, 120) FROM Minutes WHERE MinutesId = @Mi2), 'NULL');
    EXEC dbo.spr_ReopenFollowup @ActingUserId = @Ctl, @ActionItemId = @I3, @ReopenReason = N'ZZ58 reopen', @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    INSERT INTO @T SELECT 'Item 3 reopened (FU1): Result; confirmed; history rows', '1; 0; 2',
           CAST(@Res AS VARCHAR(4)) + '; ' + CAST((SELECT ISNULL(IsConfirmed, 0) FROM Action_Item WHERE ActionItemId = @I3) AS VARCHAR(4)) + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item_Status_History WHERE ActionItemId = @I3) AS VARCHAR(12));
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi3, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 3', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Reopened item 3, decision changed away: behaves as Pending; item, mapping and history rows deleted', 'Result 1, Reason 0; 0 0 0',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I3) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM ActionItem_User_Map WHERE ActionItemId = @I3) AS VARCHAR(12)) + ' '
         + CAST((SELECT COUNT(*) FROM Action_Item_Status_History WHERE ActionItemId = @I3) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- 7. R3: a Confirm between page load and save
    ---------------------------------------------------------------------------
    -- Item 4 is Pending when the page shows the minutes; the Controller confirms it in another tab; then Submit changes it away
    SET @X = CAST(N'<items><i id="' + CAST(@I4 AS NVARCHAR(12)) + N'"/></items>' AS XML);
    EXEC dbo.spr_SaveFollowupConfirmed @ActingUserId = @Ctl, @Items = @X, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT, @Saved = @Sv OUTPUT, @Skipped = @Sk OUTPUT;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi4, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 4', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Item 4 confirmed after the page was shown (Saved 1), then changed away: refused (Reason 35); item kept', 'Saved 1; Result 0, Reason 35 ZZ58-004; 1',
           'Saved ' + CAST(@Sv AS VARCHAR(4)) + '; ' + ISNULL((SELECT TOP 1 Txt + ' ' + CAST(ReasonDetail AS VARCHAR(50)) FROM @R), 'none') + '; '
         + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I4) AS VARCHAR(12));

    ---------------------------------------------------------------------------
    -- 8. The acting user of spr_UpdateMinutes (step 65: an active Controller only)
    ---------------------------------------------------------------------------
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'Directions', @MinutesId = @Mi5, @DecisionTypeId = @Followup,
         @Directions = N'ZZ58 directions 5', @ActualResolution = N'', @ShortText = N'', @CreatedBy = @Mgr, @UpdatedBy = @Mgr;
    INSERT INTO @T SELECT 'Step 65: spr_UpdateMinutes with a Manager as UpdatedBy is refused (Reason 38) and records nothing', 'Result 0, Reason 38; UpdatedBy not the Manager',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; UpdatedBy '
         + CASE WHEN (SELECT UpdatedBy FROM Minutes WHERE MinutesId = @Mi5) = @Mgr THEN 'the Manager' ELSE 'not the Manager' END;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'Directions', @MinutesId = @Mi5, @DecisionTypeId = @Followup,
         @Directions = N'ZZ58 directions 5', @ActualResolution = N'', @ShortText = N'', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'The same save by the Controller is made and records him', 'Result 1, Reason 0; UpdatedBy the Controller',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; UpdatedBy '
         + CASE WHEN (SELECT UpdatedBy FROM Minutes WHERE MinutesId = @Mi5) = @Ctl THEN 'the Controller' ELSE 'another user' END;

    ---------------------------------------------------------------------------
    -- 9. spr_GetConfirmedFollowupMinutes (items 1, 4 and 5 are confirmed now)
    ---------------------------------------------------------------------------
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = @Ctl, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    INSERT INTO @T SELECT 'Confirmed minutes for an active Controller: Result, Reason; the agenda numbers', '1 0; ZZ58-001,ZZ58-004,ZZ58-005',
           CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + '; '
         + ISNULL(STUFF((SELECT ',' + AgendaNo FROM @G ORDER BY AgendaNo FOR XML PATH('')), 1, 1, ''), 'none');
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = @Mgr, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = @Mds, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));
    INSERT INTO @T SELECT 'A Manager and an Executive user: refused (Result, Reason 4, rows)', '0 4 0, 0 4 0', @Txt;
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = @Sys, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = NULL, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = -1, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));
    UPDATE Users SET AccountStatus = 0 WHERE UserId = @Ctl2;   -- rolled back with the test
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = @Ctl2, @MeetingId = @Mt, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    SET @Txt = @Txt + ', ' + CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));
    INSERT INTO @T SELECT 'The system account, no user, an unknown user and an inactive Controller: refused (Result, Reason 8, rows)', '0 8 0, 0 8 0, 0 8 0, 0 8 0', @Txt;
    DELETE FROM @G; SET @Res = NULL; SET @Rsn = NULL;
    INSERT INTO @G EXEC dbo.spr_GetConfirmedFollowupMinutes @ActingUserId = @Ctl, @MeetingId = -1, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
    INSERT INTO @T SELECT 'A meeting that does not exist: Result 1, no rows', '1 0 0',
           CAST(@Res AS VARCHAR(4)) + ' ' + CAST(@Rsn AS VARCHAR(4)) + ' ' + CAST((SELECT COUNT(*) FROM @G) AS VARCHAR(4));

    ---------------------------------------------------------------------------
    -- 10. Confirmed minutes (C) are refused first, as before (Reason 7)
    ---------------------------------------------------------------------------
    UPDATE Meeting SET MinutesStatus = 'C' WHERE MeetingId = @Mt;
    DELETE FROM @R; INSERT INTO @R (Result, Reason, ReasonDetail) EXEC spr_UpdateMinutes @Code = 'All', @MinutesId = @Mi1, @DecisionTypeId = @Other,
         @Directions = N'', @ActualResolution = N'', @ShortText = N'ZZ58 short 1', @CreatedBy = @Ctl, @UpdatedBy = @Ctl;
    INSERT INTO @T SELECT 'Minutes confirmed (C), confirmed item 1 changed away: Reason 7 comes first, as before; item kept', 'Result 0, Reason 7; 1',
           ISNULL((SELECT TOP 1 Txt FROM @R), 'none') + '; ' + CAST((SELECT COUNT(*) FROM Action_Item WHERE ActionItemId = @I1) AS VARCHAR(12));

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
SELECT 'Minutes', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(MinutesId, DecisionTypeId, DueDate, StatusId, UpdatedOn, UpdatedBy)), 0) AS VARCHAR(12)) FROM Minutes
UNION ALL
SELECT 'Action_Item', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(ActionItemId, MinutesId, IsComplied, IsConfirmed, UpdatedOn)), 0) AS VARCHAR(12)) FROM Action_Item
UNION ALL
SELECT 'ActionItem_User_Map', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(ActionItemId, UserId, ReadStatus, StatusId)), 0) AS VARCHAR(12)) FROM ActionItem_User_Map
UNION ALL
SELECT 'Action_Item_Status_History', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(StatusHistoryId), 0) AS VARCHAR(12)) FROM Action_Item_Status_History
UNION ALL
SELECT 'Agenda', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(AgendaId, ShortText, ProposedResolution)), 0) AS VARCHAR(12)) FROM Agenda
UNION ALL
SELECT 'Audit_Trail_Master', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(MAX(Audit_Trail_Maser_Id), 0) AS VARCHAR(12)) FROM Audit_Trail_Master
UNION ALL
SELECT 'Users', CAST(COUNT(*) AS VARCHAR(12)) + ' ' + CAST(ISNULL(CHECKSUM_AGG(BINARY_CHECKSUM(UserId, RoleId, AccountStatus, IsSystem)), 0) AS VARCHAR(12)) FROM Users;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: ' + b.Name + ' as before (count, checksum or last id)', b.Value, ISNULL(a.Value, 'none')
FROM #Before b LEFT JOIN @After a ON a.Name = b.Name
ORDER BY b.Name;

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the rollback: every identity counter that had a value is as before the test', '0 differ',
       CAST((SELECT COUNT(*) FROM #Ident i
             JOIN sys.tables t ON t.name = i.TableName
             JOIN sys.identity_columns ic ON ic.object_id = t.object_id
             WHERE i.SavedValue IS NOT NULL AND ISNULL(CAST(ic.last_value AS BIGINT), -1) <> i.SavedValue) AS VARCHAR(12)) + ' differ';

INSERT INTO #T (Test, Expected, Actual)
SELECT 'After the test: no ZZ58 committee, meeting or agenda item left', '0 0 0',
       CAST((SELECT COUNT(*) FROM Committee WHERE CommitteeCode = 'Z58') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Meeting WHERE Place = 'ZZ58 test') AS VARCHAR(12)) + ' '
     + CAST((SELECT COUNT(*) FROM Agenda WHERE AgendaNo LIKE 'ZZ58-%') AS VARCHAR(12));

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

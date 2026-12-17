/* ============================================================================
   BMMS - In-use flag in the master lists (step 68, step MD1)
   ----------------------------------------------------------------------------
   Prepared by Ganesh Shankar C S, Consultant.

   Why: owner decision 2026-12-10 (plan MD1 approved with option B). Member
   Type Master (step 21) greys out Delete on a row that is in use and says
   why. The other masters showed Delete on every row and refused only after
   the confirmation ("You cannot delete this record, because it has
   references."). From this step every master grid greys out Delete the
   Member Type way. The flag comes from the list procedure (one query per
   grid, no query per row) and follows the reference rules of the matching
   delete procedure. The delete procedures are NOT changed: they keep their
   reference check and their messages, because a row can become in use
   between listing and clicking.

   Objects (marker MastersInUse-Step68). Each gets, at the END of its result,
   the use counts and CanDelete (1 = the delete procedure would not refuse
   for a reference). The columns before them are unchanged.
     REPLACED (baseline text before this step; no earlier script creates
     them):
       spr_GetDepartment          AgendaUseCount, UserUseCount,
                                  MappingUseCount, CanDelete
                                  (spr_DeleteDepartmentByDeptId: agenda
                                  items, users: Reason 5. User_Department
                                  rows open or closed: Reason 25)
       spr_GetDesignation         UserUseCount, MemberUseCount, CanDelete
                                  (spr_DeleteDesignationByDesignationId)
       spr_GetSubjectType         AgendaUseCount, CanDelete
                                  (spr_DeleteSubjectTypeBySubjectTypeId)
       spr_GetDecisionType        MinutesUseCount, CanDelete
                                  (spr_DeleteDecisionTypeByDecisionTypeId)
       spr_GetMember              CommitteeUseCount, MeetingUseCount,
                                  ChairmanUseCount, CanDelete
                                  (spr_DeleteMemberByMemberId)
       spr_GetCommittee           MeetingUseCount, CommitteeMemberUseCount,
                                  CanDelete
                                  (spr_DeleteCommitteeByCommitteeId)
       spr_GetMeetingMemberByMeetingId
                                  AttendanceUseCount, CanDelete
                                  (spr_DeleteMeetingMemberByMeetingMemberId:
                                  minutes finalized or confirmed, Reason 1;
                                  attendance of the member, Reason 2)
     NEW (used by one grid each):
       spr_GetCommitteeMemberForUnTag(@CommitteeId)
                                  the list of spr_GetCommitteeMemberByCommitteeId
                                  @MeetingId = -1, plus AttendanceUseCount,
                                  CanDelete
                                  (spr_DeleteCommitteeMemberByCommitteeMemberId)
       spr_GetMeetingListForMaster(@CommitteeId)
                                  the list of spr_GetMeetingByCommitteeId,
                                  plus MeetingMemberUseCount, AgendaUseCount,
                                  AttendanceUseCount, IsPastMeeting, CanDelete
                                  (spr_DeleteMeetingByMeetingId: meeting date
                                  before the business date, Reason 20;
                                  members, agenda items, attendance, Reason 21)
     spr_GetCommitteeMemberByCommitteeId (step 16, read by Test 16) and
     spr_GetMeetingByCommitteeId (read by Test 22 and other pages) are not
     changed: the two new procedures repeat their list. A later change to
     one must go to the other (Database/README.md, Known items).
   No parameter changes. No table, view or delete procedure changes.

   Re-run rule: no earlier Fix or Rollback script creates any of the 9
   procedures, so re-running an earlier step (step 67 included) leaves step
   68 in place. This script is safe to run again.

   Order: installed after step 67, BEFORE the MD1 build is put in place (the
   build calls the two new procedures), on every database (BMMS_Test,
   BMMS_Quality, the Base Laptop restore, Azure). It stops, changing
   nothing, when step 67 is not installed, or when one of the 7 procedures
   is neither at its baseline text (SHA-1 below) nor at the step 68 text:
   then it was changed by hand and the rollback could not bring it back.

   BMMS-Rollback-MastersInUse-Step68.sql puts back the 7 baseline texts
   (identical, SHA-1 checked) and drops the 2 new procedures.

   It has no USE line: select the database in SSMS first (the test copy, then
   BMMS). It stops if the current database name does not start with "BMMS",
   or if a transaction is already open in the window.
   Written for compatibility level 100. The file is plain ASCII, LF.
   If you install from the command line, use sqlcmd -I (quoted identifiers ON);
   installing from SSMS already does this.
   ============================================================================ */

SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

DECLARE @CurrentDatabase SYSNAME = DB_NAME();
DECLARE @Step67 INT;
DECLARE @Changed NVARCHAR(2000);
DECLARE @Clash NVARCHAR(2000);

SELECT @Step67 = COUNT(*)
FROM (VALUES ('spr_AddEditMeeting'), ('spr_DeleteMeetingByMeetingId'), ('spr_AddEditMeetingMember'),
             ('spr_DeleteMeetingMemberByMeetingMemberId'), ('spr_UpdateMeetingChairman'), ('spr_UpdateAttendance'),
             ('spr_AddEditMember'), ('spr_DeleteMemberByMemberId'), ('spr_AddEditCommittee'), ('spr_DeleteCommitteeByCommitteeId'),
             ('spr_AddEditCommitteeMember'), ('spr_DeleteCommitteeMemberByCommitteeMemberId'),
             ('spr_GetMeetingCommitteeMailId')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%ControllerMasters-Step67%';

-- The 7 replaced procedures: the baseline text (SHA-1 of the whole text) or the step 68 text
SELECT @Changed = ISNULL(@Changed + ', ', '') + b.Name
FROM (VALUES ('spr_GetDepartment', '0x655EDFFC4116D45F55EE64BC0C1D2A4371CF06DC'),
             ('spr_GetDesignation', '0x4C741F7F786E290CA487E922A80BC37F59D9CEB8'),
             ('spr_GetSubjectType', '0xF3BC4B425B1DB33D146A2CE0A8AAF234F60DE8BC'),
             ('spr_GetDecisionType', '0xD113CCEE6AC42FE3E319E6AAEF5F80BB9CE44C44'),
             ('spr_GetMember', '0x64DD9EEA7E1AA3041D2A98B36EF91A638A4A6B23'),
             ('spr_GetCommittee', '0x748C15819EE3D20E00CBE451319655EAAE6591B9'),
             ('spr_GetMeetingMemberByMeetingId', '0x893D9A5D0CD2FDC1D2BC09520FC719274ED2EEAA')) b(Name, Hash)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)), '') NOT LIKE '%MastersInUse-Step68%'
  AND ISNULL(CONVERT(VARCHAR(42), HASHBYTES('SHA1', CAST(OBJECT_DEFINITION(OBJECT_ID('dbo.' + b.Name)) AS VARBINARY(MAX))), 1), 'missing') <> b.Hash;

-- The 2 new procedures: absent, or already the step 68 text
SELECT @Clash = ISNULL(@Clash + ', ', '') + n.Name
FROM (VALUES ('spr_GetCommitteeMemberForUnTag'), ('spr_GetMeetingListForMaster')) n(Name)
WHERE OBJECT_ID('dbo.' + n.Name) IS NOT NULL
  AND ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + n.Name)), '') NOT LIKE '%MastersInUse-Step68%';

IF (@CurrentDatabase NOT LIKE 'BMMS%')
BEGIN
    RAISERROR('Current database is "%s". Select the BMMS database (or its test copy) and run again. Nothing was changed.', 16, 1, @CurrentDatabase);
    SET NOEXEC ON;
END
ELSE IF (@@TRANCOUNT > 0)
BEGIN
    RAISERROR('A transaction is open in this window. Open a new query window and run this script there. Nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
ELSE IF (@Step67 <> 13 OR OBJECT_ID('dbo.fn_BusinessToday') IS NULL)
BEGIN
    RAISERROR('Step 67 (BMMS-Fix-ControllerMasters-Step67.sql) is not installed in "%s" (%d of 13 procedures). The steps are installed in order: run step 67 first, then this script. Nothing was changed.', 16, 1, @CurrentDatabase, @Step67);
    SET NOEXEC ON;
END
ELSE IF (@Changed IS NOT NULL)
BEGIN
    RAISERROR('These procedures are neither at their baseline text nor at the step 68 text in "%s": %s. They were changed outside the numbered steps; compare them with BMMS-Rollback-MastersInUse-Step68.sql before going on. Nothing was changed.', 16, 1, @CurrentDatabase, @Changed);
    SET NOEXEC ON;
END
ELSE IF (@Clash IS NOT NULL)
BEGIN
    RAISERROR('A procedure of this name already exists in "%s" and is not the step 68 text: %s. Nothing was changed.', 16, 1, @CurrentDatabase, @Clash);
    SET NOEXEC ON;
END
GO

PRINT 'Database: ' + DB_NAME();
GO

-------------------------------------------------------------------------------
-- spr_GetDepartment (replaced)
-------------------------------------------------------------------------------
GO

-- Departments for Department Master (@StatusId -1, all) and the drop-downs (@StatusId 1); no result for -2 and below,
-- as before.
-- MastersInUse-Step68 (step MD1): the use counts and CanDelete at the end, by the reference rules of
-- spr_DeleteDepartmentByDeptId: agenda items and users (Reason 5), department mapping rows open or closed (Reason 25).
-- CanDelete 1 = none of them. Department Master greys out Delete when CanDelete is 0; the delete procedure still checks.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetDepartment]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	IF (@StatusId >= -1)
	BEGIN
		SELECT
		d.DepartmentId, d.DepartmentCode, d.DepartmentName,
		d.OrderNo, d.StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = d.StatusId
			AND MainCode = 'Status') AS StatusName,
		u.AgendaUseCount, u.UserUseCount, u.MappingUseCount,
		CASE WHEN u.AgendaUseCount = 0 AND u.UserUseCount = 0 AND u.MappingUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
		FROM Department d
		CROSS APPLY (SELECT
			(SELECT COUNT(*) FROM Agenda a WHERE a.DepartmentId = d.DepartmentId) AS AgendaUseCount,
			(SELECT COUNT(*) FROM Users us WHERE us.DepartmentId = d.DepartmentId) AS UserUseCount,
			(SELECT COUNT(*) FROM User_Department ud WHERE ud.DepartmentId = d.DepartmentId) AS MappingUseCount) u
		WHERE @StatusId = -1 OR d.StatusId = @StatusId
		ORDER BY d.OrderNo;
	END
END
GO

-------------------------------------------------------------------------------
-- spr_GetDesignation (replaced)
-------------------------------------------------------------------------------
GO

-- Designations for Designation Master (@StatusId -1, all) and the drop-downs (@StatusId 1); no result for -2 and
-- below, as before.
-- MastersInUse-Step68 (step MD1): the use counts and CanDelete at the end, by the reference rules of
-- spr_DeleteDesignationByDesignationId: users and members (Reason 21). CanDelete 1 = none of them.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetDesignation]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	IF (@StatusId >= -1)
	BEGIN
		SELECT
		d.DesignationId, d.DesignationCode, d.DesignationName,
		d.StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = d.StatusId
			AND MainCode = 'Status') AS StatusName,
		u.UserUseCount, u.MemberUseCount,
		CASE WHEN u.UserUseCount = 0 AND u.MemberUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
		FROM Designation d
		CROSS APPLY (SELECT
			(SELECT COUNT(*) FROM Users us WHERE us.DesignationId = d.DesignationId) AS UserUseCount,
			(SELECT COUNT(*) FROM Member m WHERE m.DesignationId = d.DesignationId) AS MemberUseCount) u
		WHERE @StatusId = -1 OR d.StatusId = @StatusId
		ORDER BY d.DesignationCode;
	END
END
GO

-------------------------------------------------------------------------------
-- spr_GetSubjectType (replaced)
-------------------------------------------------------------------------------
GO

-- Subject types for Subject Type Master and the Agenda Entry drop-down (all, by display order).
-- MastersInUse-Step68 (step MD1): the use count and CanDelete at the end, by the reference rule of
-- spr_DeleteSubjectTypeBySubjectTypeId: agenda items (Reason 21). CanDelete 1 = none.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetSubjectType]
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	s.SubjectTypeId, s.SubjectTypeCode, s.SubjectTypeName,
	s.OrderNo, s.StatusId,
	(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = s.StatusId
		AND MainCode = 'Status') AS StatusName,
	u.AgendaUseCount,
	CASE WHEN u.AgendaUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
	FROM Subject_Type s
	CROSS APPLY (SELECT COUNT(*) AS AgendaUseCount FROM Agenda a WHERE a.SubjectTypeId = s.SubjectTypeId) u
	ORDER BY s.OrderNo;
END
GO

-------------------------------------------------------------------------------
-- spr_GetDecisionType (replaced)
-------------------------------------------------------------------------------
GO

-- Decision types for Decision Type Master (@StatusId -1, all) and Update Minutes (@StatusId 1); no result for -2 and
-- below, as before.
-- MastersInUse-Step68 (step MD1): the use count and CanDelete at the end, by the reference rule of
-- spr_DeleteDecisionTypeByDecisionTypeId: minutes rows (Reason 21). CanDelete 1 = none.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetDecisionType]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	IF (@StatusId >= -1)
	BEGIN
		SELECT
		d.DecisionTypeId, d.DecisionTypeCode, d.DecisionTypeName, d.StatusId,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = d.StatusId
			AND MainCode = 'Status') AS StatusName,
		u.MinutesUseCount,
		CASE WHEN u.MinutesUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
		FROM Decision_Type d
		CROSS APPLY (SELECT COUNT(*) AS MinutesUseCount FROM Minutes mi WHERE mi.DecisionTypeId = d.DecisionTypeId) u
		WHERE @StatusId = -1 OR d.StatusId = @StatusId
		ORDER BY d.DecisionTypeCode;
	END
END
GO

-------------------------------------------------------------------------------
-- spr_GetMember (replaced)
-------------------------------------------------------------------------------
GO

-- Members for Member Master (@StatusId -1, all) and the minutes pages (@StatusId 1); no result for -2 and below, as
-- before.
-- MastersInUse-Step68 (step MD1): the use counts and CanDelete after the View_Member columns, by the reference rules
-- of spr_DeleteMemberByMemberId: committee member rows, meeting member rows, meetings with the member as chairman
-- (Reason 21). CanDelete 1 = none of them.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMember]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	IF (@StatusId >= -1)
	BEGIN
		SELECT
		v.*,
		u.CommitteeUseCount, u.MeetingUseCount, u.ChairmanUseCount,
		CASE WHEN u.CommitteeUseCount = 0 AND u.MeetingUseCount = 0 AND u.ChairmanUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
		FROM View_Member v
		CROSS APPLY (SELECT
			(SELECT COUNT(*) FROM Committee_Member cm WHERE cm.MemberId = v.MemberId) AS CommitteeUseCount,
			(SELECT COUNT(*) FROM Meeting_Member mm WHERE mm.MemberId = v.MemberId) AS MeetingUseCount,
			(SELECT COUNT(*) FROM Meeting mt WHERE mt.ChairmanNameId = v.MemberId) AS ChairmanUseCount) u
		WHERE @StatusId = -1 OR v.StatusId = @StatusId
		ORDER BY v.MemberCode;
	END
END
GO

-------------------------------------------------------------------------------
-- spr_GetCommittee (replaced)
-------------------------------------------------------------------------------
GO

-- Committees for Committee Master (@StatusId -1, all) and the committee drop-downs (@StatusId 1); no result for -2
-- and below, as before.
-- MastersInUse-Step68 (step MD1): the use counts and CanDelete after the Committee columns and StatusName, by the
-- reference rules of spr_DeleteCommitteeByCommitteeId: meetings and committee member rows (Reason 21). CanDelete 1 =
-- none of them.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetCommittee]
@StatusId INT
AS
BEGIN
	SET NOCOUNT ON;

	IF (@StatusId >= -1)
	BEGIN
		SELECT
		c.*,
		(SELECT DisplayName FROM SysCodeSetting WHERE SubCode = c.StatusId
			AND MainCode = 'Status') AS StatusName,
		u.MeetingUseCount, u.CommitteeMemberUseCount,
		CASE WHEN u.MeetingUseCount = 0 AND u.CommitteeMemberUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
		FROM Committee c
		CROSS APPLY (SELECT
			(SELECT COUNT(*) FROM Meeting mt WHERE mt.CommitteeId = c.CommitteeId) AS MeetingUseCount,
			(SELECT COUNT(*) FROM Committee_Member cm WHERE cm.CommitteeId = c.CommitteeId) AS CommitteeMemberUseCount) u
		WHERE @StatusId = -1 OR c.StatusId = @StatusId
		ORDER BY c.CommitteeCode;
	END
END
GO

-------------------------------------------------------------------------------
-- spr_GetMeetingMemberByMeetingId (replaced)
-------------------------------------------------------------------------------
GO

-- Meeting members of a meeting (Meeting - Member Tag / UnTag, Attendance, the Minutes Extract).
-- MastersInUse-Step68 (step MD1): the use count and CanDelete after the View_Meeting_Member columns, by the rules of
-- spr_DeleteMeetingMemberByMeetingMemberId: the minutes of the meeting finalized or confirmed (Reason 1), the
-- member's attendance recorded for the meeting (Reason 2). CanDelete 1 = neither.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMeetingMemberByMeetingId]
@MeetingId INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	v.*,
	u.AttendanceUseCount,
	CASE WHEN u.AttendanceUseCount = 0
	      AND EXISTS (SELECT 1 FROM Meeting mt WHERE mt.MeetingId = v.MeetingId AND ISNULL(mt.MinutesStatus, 'Open') NOT IN ('F', 'C'))
	     THEN 1 ELSE 0 END AS CanDelete
	FROM View_Meeting_Member v
	CROSS APPLY (SELECT COUNT(*) AS AttendanceUseCount FROM Attendance a
	             WHERE a.MeetingId = v.MeetingId AND a.MemberId = v.MemberId) u
	WHERE v.MeetingId = @MeetingId;
END
GO

-------------------------------------------------------------------------------
-- spr_GetCommitteeMemberForUnTag (new)
-------------------------------------------------------------------------------
GO

-- Committee members of a committee for Committee Member Tag / UnTag (MastersInUse-Step68, step MD1).
-- The list of spr_GetCommitteeMemberByCommitteeId @MeetingId = -1 (all members of the committee), plus the use count
-- and CanDelete, by the reference rule of spr_DeleteCommitteeMemberByCommitteeMemberId: attendance of the member for
-- the committee (Reason 21). CanDelete 1 = none. A later change to the list of one procedure must go to the other.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetCommitteeMemberForUnTag]
@CommitteeId INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
	v.*,
	u.AttendanceUseCount,
	CASE WHEN u.AttendanceUseCount = 0 THEN 1 ELSE 0 END AS CanDelete
	FROM View_Committee_Member v
	CROSS APPLY (SELECT COUNT(*) AS AttendanceUseCount FROM Attendance a
	             WHERE a.CommitteeId = v.CommitteeId AND a.MemberId = v.MemberId) u
	WHERE v.CommitteeId = @CommitteeId;
END
GO

-------------------------------------------------------------------------------
-- spr_GetMeetingListForMaster (new)
-------------------------------------------------------------------------------
GO

-- Meetings of a committee for Meeting Master (MastersInUse-Step68, step MD1).
-- The list of spr_GetMeetingByCommitteeId, plus the use counts, IsPastMeeting and CanDelete, by the rules of
-- spr_DeleteMeetingByMeetingId, in its order: the meeting date before the business date dbo.fn_BusinessToday()
-- (compared as dates; no date = open; Reason 20), then meeting members, agenda items, attendance (Reason 21).
-- CanDelete 1 = none of them. A later change to the list of one procedure must go to the other.
CREATE OR ALTER PROCEDURE [dbo].[spr_GetMeetingListForMaster]
@CommitteeId INT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @Today DATE;
	SET @Today = dbo.fn_BusinessToday();

	SELECT
	v.*,
	u.MeetingMemberUseCount, u.AgendaUseCount, u.AttendanceUseCount,
	p.IsPastMeeting,
	CASE WHEN p.IsPastMeeting = 0 AND u.MeetingMemberUseCount = 0 AND u.AgendaUseCount = 0 AND u.AttendanceUseCount = 0
	     THEN 1 ELSE 0 END AS CanDelete
	FROM View_Meeting v
	CROSS APPLY (SELECT
		(SELECT COUNT(*) FROM Meeting_Member mm WHERE mm.MeetingId = v.MeetingId) AS MeetingMemberUseCount,
		(SELECT COUNT(*) FROM Agenda a WHERE a.MeetingId = v.MeetingId) AS AgendaUseCount,
		(SELECT COUNT(*) FROM Attendance att WHERE att.MeetingId = v.MeetingId) AS AttendanceUseCount) u
	CROSS APPLY (SELECT CASE WHEN mt.MeetingDate IS NOT NULL AND CAST(mt.MeetingDate AS date) < @Today THEN 1 ELSE 0 END AS IsPastMeeting
	             FROM Meeting mt WHERE mt.MeetingId = v.MeetingId) p
	WHERE v.CommitteeId = @CommitteeId
	ORDER BY v.MeetingNo;
END
GO

-------------------------------------------------------------------------------
-- Result
-------------------------------------------------------------------------------
DECLARE @Count INT;
SELECT @Count = COUNT(*)
FROM (VALUES ('spr_GetDepartment'), ('spr_GetDesignation'), ('spr_GetSubjectType'), ('spr_GetDecisionType'), ('spr_GetMember'),
             ('spr_GetCommittee'), ('spr_GetMeetingMemberByMeetingId'), ('spr_GetCommitteeMemberForUnTag'),
             ('spr_GetMeetingListForMaster')) o(Name)
WHERE ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.' + o.Name)), '') LIKE '%MastersInUse-Step68%';

IF (@Count = 9)
    PRINT 'Step 68 installed (9 procedures).';
ELSE
    RAISERROR('Step 68 is not complete (%d of 9 procedures): check the messages above.', 16, 1, @Count);
GO

SET NOEXEC OFF;
GO

/*
   BMMS - Demo data for the user-manual screenshots (step DEMO1: a demo data tool, not an installed step)

   Fills a freshly reset copy named BMMS_Demo with the tidy demo world of Sample Industries Ltd.:
   users, departments, committees, members, meetings, agenda items, approvals, minutes, followups,
   alert states and a Governance Matrix history. See Tools/Demo/README.md (build, sign-in, shots).

   Run only on BMMS_Demo, right after BMMS_Test was restored as BMMS_Demo and spr_sys_ResetDatabase
   was run on it:
       sqlcmd -S .\SQLEXPRESS -E -C -d BMMS_Demo -b -i Tools\Demo\BMMS-Demo-Data.sql

   Guard: refused (nothing changed) unless DB_NAME() is exactly BMMS_Demo and the database is exactly
   as the reset left it (step 61: the six seeded accounts, one per role, one department and one committee,
   no meeting, agenda item or member,
   the reset's audit row; steps 59, 61 and 74 installed). A second run is refused: to rebuild, restore and
   reset again.

   Everything is created through BMMS's own procedures, with an acting user of the right role, in the
   order the application uses. One transaction: any refusal or error rolls everything back.
   The procedures send no mail (only the pages do).

   Passwords: no password value is in this file. The new users get the reset's default password hash,
   copied at run time from the seeded User row; the first sign-in asks for a new password as usual.

   Direct table changes (BMMS_Demo only; no procedure can do them):
   1. The meeting date and agenda submission date of the 8 past meetings are moved back from today
      (spr_AddEditMeeting refuses a date before today, Reason 16). Done after the approvals, because a
      Manager's decision is refused once the meeting date has passed (Reason 28).
   2. The Governance Matrix history: the first User_Role / User_Department rows, the governance change
      log rows of the users' creation and the reset's audit row are dated D-120; Meena Krishnan's
      Human Resources mapping, its log row and Karthik Raman's Reporting Person row are dated D-25
      (every procedure writes today; the Matrix refuses a date before the history start, Reason 32).
   3. The audit rows that spr_SetOrganisationSettings writes in this run get an empty Old_Value: the reset
      keeps App_Setting, so the old value is the organisation of the BMMS_Test copy (a real name, address,
      phone and mail), which would show in the Audit Trail report.
   4. The User ID (login) of the five seeded accounts, users 2 to 6, is set to the demo login (controller
      becomes anitaramesh, and so on): since step 63 no procedure writes a login on an Update (the User page
      does not change it either). Only users 2 to 6, only while each still has its seeded login, and exactly
      5 rows, each new login checked against the sign-in rule (1 to 12 characters, no space, "." or ";").

   Dates are relative to the run date D (the database server's date); the summary at the end prints
   the calendar dates. SQL Server compatibility level 100. Plain ASCII, LF.
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;   -- sqlcmd starts with it OFF; the filtered indexes of step 50 need it
SET ANSI_NULLS ON;
SET ANSI_WARNINGS ON;
SET ANSI_PADDING ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;

DECLARE @Err NVARCHAR(2000);
DECLARE @D DATE;
DECLARE @Now DATETIME;
DECLARE @H DATE;          -- history start, D-120
DECLARE @H25 DATE;        -- D-25
DECLARE @Hash VARCHAR(MAX);
DECLARE @Admin INT;
DECLARE @Anita INT;
DECLARE @Vikram INT;
DECLARE @Meena INT;
DECLARE @Karthik INT;
DECLARE @Ramesh INT;
DECLARE @Res INT;
DECLARE @Rsn INT;
DECLARE @Saved INT;
DECLARE @Skipped INT;
DECLARE @UR0 INT;
DECLARE @UD0 INT;
DECLARE @UD1 INT;
DECLARE @G0 INT;
DECLARE @G1 INT;
DECLARE @A0 INT;
DECLARE @Org INT;
DECLARE @i INT;
DECLARE @n INT;
DECLARE @Items NVARCHAR(MAX);
DECLARE @Ren INT;          -- direct change 4: logins renamed
DECLARE @Moves INT;        -- department moves (step 72)
DECLARE @Nb INT;

SET @D = CAST(GETDATE() AS DATE);
SET @Now = GETDATE();
SET @H = DATEADD(DAY, -120, @D);
SET @H25 = DATEADD(DAY, -25, @D);

-------------------------------------------------------------------------------
-- Guard: nothing is changed before these checks pass
-------------------------------------------------------------------------------
IF (DB_NAME() <> N'BMMS_Demo')
BEGIN
	SET @Err = DB_NAME();
	RAISERROR('REFUSED: this script runs only on the database BMMS_Demo (current database: %s). Nothing was changed.', 16, 1, @Err);
	RETURN;
END

IF (@@TRANCOUNT <> 0)
BEGIN
	RAISERROR('REFUSED: run the script in a new session (a transaction is already open). Nothing was changed.', 16, 1);
	RETURN;
END

IF NOT (
	    (SELECT COUNT(*) FROM dbo.Users) = 6
	AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 1 AND LoginName = 'admin' AND IsSystem = 1 AND AccountStatus = 1)
	AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 2 AND LoginName = 'controller')
	AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 3 AND LoginName = 'manager')
	AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 4 AND LoginName = 'user')
	AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 5 AND LoginName = 'management')
	AND EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = 6 AND LoginName = 'executive')
	AND (SELECT COUNT(*) FROM dbo.Committee) = 1
	AND NOT EXISTS (SELECT 1 FROM dbo.Meeting)
	AND NOT EXISTS (SELECT 1 FROM dbo.Agenda)
	AND NOT EXISTS (SELECT 1 FROM dbo.Member)
	AND (SELECT COUNT(*) FROM dbo.Department) = 1
	AND (SELECT COUNT(*) FROM dbo.Audit_Trail_Master) = 1
	AND EXISTS (SELECT 1 FROM dbo.Audit_Trail_Master WHERE Audit_Table = 'Database' AND Field_Name = 'Reset')
	AND NOT EXISTS (SELECT 1 FROM dbo.Governance_Change_Log))
BEGIN
	RAISERROR('REFUSED: demo data is already present or the database is not freshly reset. To rebuild: restore BMMS_Test as BMMS_Demo and run spr_sys_ResetDatabase again (Tools/Demo/README.md). Nothing was changed.', 16, 1);
	RETURN;
END

IF (ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditAgendaByManager')), N'') NOT LIKE N'%ManagerNewItem-Step59%'
    OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_sys_ResetDatabase')), N'') NOT LIKE N'%DefaultLogins-Step61%'
    OR ISNULL(OBJECT_DEFINITION(OBJECT_ID('dbo.spr_AddEditUser')), N'') NOT LIKE N'%InactiveInUse-Step74%')
BEGIN
	RAISERROR('REFUSED: step 59, 61 or 74 is not installed in BMMS_Demo (the data script needs at least steps 59, 61 and 74; install every step up to 74 before the reset). Nothing was changed.', 16, 1);
	RETURN;
END

-- The reset's default password hash, from the seeded User row (never printed)
SET @Hash = (SELECT Password FROM dbo.Users WHERE UserId = 4 AND IsSystem = 0);
IF (@Hash IS NULL OR @Hash NOT LIKE '100000.%.%' OR LEN(@Hash) < 40)
BEGIN
	RAISERROR('REFUSED: the seeded User row has no password hash of the expected form. Reset the database again. Nothing was changed.', 16, 1);
	RETURN;
END

SET @Admin = 1;

-------------------------------------------------------------------------------
-- Work tables
-------------------------------------------------------------------------------
CREATE TABLE #r (Result INT NULL, Reason INT NULL, ReasonDetail NVARCHAR(2000) NULL);
CREATE TABLE #code (Code VARCHAR(50) NULL);

CREATE TABLE #Dept (DepartmentId INT PRIMARY KEY, DepartmentName VARCHAR(50), OrderNo INT);
INSERT INTO #Dept VALUES (4, 'Finance', 1);
INSERT INTO #Dept VALUES (3, 'Human Resources', 2);
INSERT INTO #Dept VALUES (2, 'Legal and Secretarial', 3);
INSERT INTO #Dept VALUES (1, 'Operations', 4);

-- Users: Seq 1 to 5 rename the seeded accounts 2 to 6 (step 61); Seq 6 on are new, in this order. Rajesh is user 5
-- (the seeded Management account, made a Manager) and Vikram user 6 (the seeded Executive account, made a
-- Controller), so the setting MailSenderUserId (6) names an active Controller and every user keeps the id he had
-- before step 61. DeptList is passed on the update too, so a renamed Manager manages only the listed departments.
CREATE TABLE #U (Seq INT PRIMARY KEY, SeedUserId INT NULL, LoginName VARCHAR(50), UserName VARCHAR(50),
                 RoleCode VARCHAR(50), HomeDeptId INT, DeptList VARCHAR(50) NULL, Designation VARCHAR(50),
                 RPLogin VARCHAR(50) NULL, UserId INT NULL);
INSERT INTO #U VALUES (1, 2, 'anitaramesh', 'Anita Ramesh', 'controller', 2, NULL, 'Company Secretary', NULL, NULL);
INSERT INTO #U VALUES (2, 3, 'mkrishnan', 'Meena Krishnan', 'manager', 4, '4', 'Deputy General Manager', 'anitaramesh', NULL);
INSERT INTO #U VALUES (3, 4, 'priyababu', 'Priya Babu', 'user', 4, NULL, 'Assistant Manager', 'mkrishnan', NULL);
INSERT INTO #U VALUES (4, 5, 'rajeshkumar', 'Rajesh Kumar', 'manager', 2, '2,4', 'General Manager', 'anitaramesh', NULL);
INSERT INTO #U VALUES (5, 6, 'vikramkumar', 'Vikram Kumar', 'controller', 1, NULL, 'Chief Operating Officer', NULL, NULL);
INSERT INTO #U VALUES (6, NULL, 'sureshbabu', 'Suresh Babu', 'manager', 3, '3', 'Manager', 'anitaramesh', NULL);
INSERT INTO #U VALUES (7, NULL, 'karthikraman', 'Karthik Raman', 'user', 3, NULL, 'Assistant Manager', 'sureshbabu', NULL);
INSERT INTO #U VALUES (8, NULL, 'draghavan', 'Deepa Raghavan', 'user', 2, NULL, 'Assistant Manager', 'rajeshkumar', NULL);
INSERT INTO #U VALUES (9, NULL, 'arunprakash', 'Arun Prakash', 'mgmt', 1, NULL, 'Managing Director', NULL, NULL);
INSERT INTO #U VALUES (10, NULL, 'ksundaram', 'Kavitha Sundaram', 'executive', 1, NULL, 'Assistant General Manager', NULL, NULL);
INSERT INTO #U VALUES (11, NULL, 'rameshselvam', 'Ramesh Selvam', 'user', 3, NULL, 'Assistant Manager', 'sureshbabu', NULL);

CREATE TABLE #C (Seq INT PRIMARY KEY, CommitteeCode VARCHAR(10) NULL, CommitteeName VARCHAR(50), Board INT,
                 IncDays INT, ExistingId INT NULL, CommitteeId INT NULL);
INSERT INTO #C VALUES (1, 'C01', 'Board of Directors', 1, -3650, 1, NULL);
INSERT INTO #C VALUES (2, NULL, 'Audit Committee', 0, -3000, NULL, NULL);   -- step 61: no longer seeded; new, it gets C02 and id 2
INSERT INTO #C VALUES (3, NULL, 'Nomination and Remuneration Committee', 0, -2500, NULL, NULL);
INSERT INTO #C VALUES (4, NULL, 'CSR Committee', 0, -2000, NULL, NULL);
INSERT INTO #C VALUES (5, NULL, 'Risk Management Committee', 0, -1500, NULL, NULL);

CREATE TABLE #Mb (Seq INT PRIMARY KEY, MemberName VARCHAR(50), SexId INT, Designation VARCHAR(50),
                  EmailId VARCHAR(50), MemberId INT NULL, MemberCode VARCHAR(50) NULL);
INSERT INTO #Mb VALUES (1, 'Venkatesh Mohan', 3, 'Chairman', 'venkatesh.mohan@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (2, 'Arun Prakash', 3, 'Managing Director', 'arun.prakash@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (3, 'Sunita Anand', 4, 'Director', 'sunita.anand@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (4, 'Harish Chandran', 3, 'Director', 'harish.chandran@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (5, 'Padma Selvaraj', 4, 'Director', 'padma.selvaraj@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (6, 'Gopal Arumugam', 3, 'Director', 'gopal.arumugam@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (7, 'Nandini Joseph', 4, 'Director', 'nandini.joseph@bmms.co.in', NULL, NULL);
INSERT INTO #Mb VALUES (8, 'Mohan Rajagopal', 3, 'Director', 'mohan.rajagopal@bmms.co.in', NULL, NULL);

-- Committee members: TypeCode Chairman / Member / MD (Member_Type codes of the reset)
CREATE TABLE #CM (Id INT IDENTITY PRIMARY KEY, CSeq INT, MSeq INT, TypeCode VARCHAR(50), Fee DECIMAL(9, 2));
INSERT INTO #CM (CSeq, MSeq, TypeCode, Fee) VALUES
	(1, 1, 'Chairman', 20000), (1, 2, 'MD', 0), (1, 3, 'Member', 15000), (1, 4, 'Member', 15000),
	(1, 5, 'Member', 15000), (1, 6, 'Member', 15000), (1, 7, 'Member', 15000), (1, 8, 'Member', 15000),
	(2, 5, 'Chairman', 10000), (2, 3, 'Member', 10000), (2, 7, 'Member', 10000), (2, 2, 'Member', 0),
	(3, 7, 'Chairman', 10000), (3, 3, 'Member', 10000), (3, 1, 'Member', 10000),
	(4, 4, 'Chairman', 7500), (4, 2, 'Member', 0), (4, 5, 'Member', 7500),
	(5, 6, 'Chairman', 7500), (5, 2, 'Member', 0), (5, 8, 'Member', 7500);

-- Meetings: Days from D (past meetings are created on D and moved back later); State CONF confirmed,
-- FIN finalised, DRAFT minutes updated not finalised, OPENPAST date passed with the agenda open, FUT future
CREATE TABLE #Mt (MKey VARCHAR(4) PRIMARY KEY, CSeq INT, Seq INT, Days INT, SubDays INT, State VARCHAR(10),
                  Venue VARCHAR(250), MeetingTime VARCHAR(10), MeetingId INT NULL, MeetingNo VARCHAR(10) NULL);
INSERT INTO #Mt VALUES ('B1', 1, 1, -75, -82, 'CONF', 'Board Room, Registered Office', '10:30', NULL, NULL);
INSERT INTO #Mt VALUES ('B2', 1, 2, -40, -47, 'CONF', 'Board Room, Registered Office', '10:30', NULL, NULL);
INSERT INTO #Mt VALUES ('B3', 1, 3, 10, 7, 'FUT', 'Board Room, Registered Office', '10:30', NULL, NULL);
INSERT INTO #Mt VALUES ('A1', 2, 1, -60, -67, 'CONF', 'Conference Room 1', '15:00', NULL, NULL);
INSERT INTO #Mt VALUES ('A2', 2, 2, -2, -9, 'OPENPAST', 'Conference Room 1', '15:00', NULL, NULL);
INSERT INTO #Mt VALUES ('A3', 2, 3, 14, 10, 'FUT', 'Conference Room 1', '15:00', NULL, NULL);
INSERT INTO #Mt VALUES ('N1', 3, 1, -50, -57, 'FIN', 'Conference Room 2', '11:00', NULL, NULL);
INSERT INTO #Mt VALUES ('N2', 3, 2, 21, 14, 'FUT', 'Conference Room 2', '11:00', NULL, NULL);
INSERT INTO #Mt VALUES ('S1', 4, 1, -90, -97, 'CONF', 'Conference Room 2', '16:00', NULL, NULL);
INSERT INTO #Mt VALUES ('S2', 4, 2, -45, -52, 'CONF', 'Conference Room 2', '16:00', NULL, NULL);
INSERT INTO #Mt VALUES ('R1', 5, 1, -20, -27, 'DRAFT', 'Conference Room 1', '12:00', NULL, NULL);

-- Agenda items. Target: AC (waits for a Manager), AMA (approved by a Manager), ACA (approved by the
-- Controller). ByManager 1: entered by a Manager on Agenda Entry (saved at AMA). Decision 1 Followup,
-- 2 Pending, 3 Sanctioned. FEnd: P pending, C confirmed, R confirmed then reopened.
CREATE TABLE #It (Seq INT PRIMARY KEY, IKey VARCHAR(6), MKey VARCHAR(4), Creator VARCHAR(50), DeptId INT,
                  SubjectTypeId INT, ShortText NVARCHAR(200), Target VARCHAR(3), ByManager INT,
                  MgrLogin VARCHAR(50) NULL, CtlLogin VARCHAR(50) NULL, Decision INT NULL, DueDays INT NULL,
                  Directions NVARCHAR(400) NULL, ActionText NVARCHAR(400) NULL, FEnd CHAR(1) NULL,
                  ReopenReason NVARCHAR(400) NULL, AgendaId INT NULL, AgendaNo VARCHAR(50) NULL,
                  MinutesId INT NULL, ActionItemId INT NULL);
INSERT INTO #It (Seq, IKey, MKey, Creator, DeptId, SubjectTypeId, ShortText, Target, ByManager, MgrLogin, CtlLogin, Decision, DueDays, Directions, ActionText, FEnd, ReopenReason) VALUES
 (1, 'B1-1', 'B1', 'priyababu', 4, 1, N'Adoption of the audited financial statements', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL),
 (2, 'B1-2', 'B1', 'priyababu', 4, 3, N'Review of the working capital limits with the bank', 'ACA', 0, 'mkrishnan', 'anitaramesh', 1, -45,
     N'Finance to obtain the renewed sanction letter from the bank.', N'The bank renewed the limits on the existing terms; the sanction letter is on file.', 'C', NULL),
 (3, 'B1-3', 'B1', 'karthikraman', 3, 3, N'Revision of the leave policy for staff', 'ACA', 0, 'sureshbabu', 'anitaramesh', 1, 30,
     N'Human Resources to circulate the revised policy to all locations.', N'The revised leave policy was approved and published on the intranet.', 'R',
     N'The revised policy has not yet been circulated to the branches.'),
 (4, 'B1-4', 'B1', 'draghavan', 2, 2, N'Noting of the compliance certificate for the quarter', 'ACA', 0, 'rajeshkumar', 'vikramkumar', 2, NULL, NULL, NULL, NULL, NULL),
 (5, 'B2-1', 'B2', 'priyababu', 4, 3, N'Capital expenditure plan for the new warehouse', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 1, -3,
     N'Finance to place the vendor quotations before the Board.', N'Quotations from three vendors have been received and are under evaluation.', 'P', NULL),
 (6, 'B2-2', 'B2', 'priyababu', 4, 3, N'Renewal of the insurance cover for plant and machinery', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 1, -3,
     N'Finance to renew the cover before the expiry date.', N'The policy was renewed with the existing insurer.', 'R',
     N'The renewal covers the plant only; the warehouse stock is still to be added.'),
 (7, 'B2-3', 'B2', 'karthikraman', 3, 2, N'Training calendar for the next half year', 'ACA', 0, 'sureshbabu', 'vikramkumar', 1, 20,
     N'Human Resources to publish the calendar to all departments.', N'The training calendar was published and the first two programmes are complete.', 'C', NULL),
 (8, 'B2-4', 'B2', 'draghavan', 2, 3, N'Approval of the related party transactions', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL),
 (9, 'B3-1', 'B3', 'priyababu', 4, 2, N'Quarterly review of the budget against actuals', 'AC', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (10, 'B3-2', 'B3', 'priyababu', 4, 3, N'Investment of surplus funds in fixed deposits', 'AMA', 0, 'rajeshkumar', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (11, 'B3-3', 'B3', 'karthikraman', 3, 3, N'Annual increment cycle for staff', 'AC', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (12, 'B3-4', 'B3', 'rajeshkumar', 4, 3, N'Borrowing limits under the term loan', 'AMA', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (13, 'B3-5', 'B3', 'draghavan', 2, 3, N'Approval of the notice of the annual general meeting', 'ACA', 0, 'rajeshkumar', 'anitaramesh', NULL, NULL, NULL, NULL, NULL, NULL),
 (14, 'B3-6', 'B3', 'draghavan', 2, 3, N'Change of the share transfer agent', 'AC', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (15, 'A1-1', 'A1', 'priyababu', 4, 2, N'Review of the internal audit report for the quarter', 'ACA', 0, 'mkrishnan', 'anitaramesh', 1, -20,
     N'Finance to close the open audit observations.', N'All open observations of the internal audit report were closed.', 'C', NULL),
 (16, 'A1-2', 'A1', 'priyababu', 4, 3, N'Statutory audit plan for the year', 'ACA', 0, 'mkrishnan', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL),
 (17, 'A1-3', 'A1', 'draghavan', 2, 2, N'Review of the vigil mechanism complaints', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 1, 15,
     N'Legal and Secretarial to report the status of each complaint.', N'Two complaints were received; both are under review by the committee of officers.', 'P', NULL),
 (18, 'A2-1', 'A2', 'priyababu', 4, 2, N'Limited review of the quarterly results', 'AC', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (19, 'A2-2', 'A2', 'draghavan', 2, 2, N'Status of the pending legal cases', 'AMA', 0, 'rajeshkumar', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (20, 'A3-1', 'A3', 'priyababu', 4, 2, N'Review of the cost audit report', 'AC', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (21, 'A3-2', 'A3', 'karthikraman', 3, 2, N'Review of the payroll audit findings', 'AMA', 0, 'sureshbabu', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (22, 'A3-3', 'A3', 'priyababu', 4, 2, N'Review of the tax audit observations', 'AMA', 0, 'rajeshkumar', NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (23, 'N1-1', 'N1', 'karthikraman', 3, 3, N'Remuneration of the senior management', 'ACA', 0, 'sureshbabu', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL),
 (24, 'N1-2', 'N1', 'karthikraman', 3, 2, N'Succession plan for key positions', 'ACA', 0, 'sureshbabu', 'anitaramesh', 1, 40,
     N'Human Resources to identify successors for the key positions.', N'A list of possible successors for five key positions has been prepared.', 'P', NULL),
 (25, 'N2-1', 'N2', 'karthikraman', 3, 2, N'Evaluation of the performance of the Board', 'AC', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
 (26, 'S1-1', 'S1', 'draghavan', 2, 3, N'CSR spending plan for the year', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL),
 (27, 'S1-2', 'S1', 'karthikraman', 3, 3, N'Partnership with a school for a computer lab', 'ACA', 0, 'sureshbabu', 'anitaramesh', 1, -60,
     N'Human Resources to sign the agreement with the school.', N'The agreement was signed and the computer lab was handed over.', 'C', NULL),
 (28, 'S2-1', 'S2', 'draghavan', 2, 2, N'Progress of the CSR projects', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 1, -10,
     N'Legal and Secretarial to report the progress of each project.', N'All three projects are on schedule; the progress report is on file.', 'C', NULL),
 (29, 'S2-2', 'S2', 'draghavan', 2, 3, N'Treatment of the unspent CSR amount', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL),
 (30, 'R1-1', 'R1', 'priyababu', 4, 2, N'Review of the foreign exchange exposure', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 1, 10,
     N'Finance to hedge the open exposure above the agreed limit.', N'The open exposure was hedged with forward contracts.', 'C', NULL),
 (31, 'R1-2', 'R1', 'draghavan', 2, 2, N'Update of the risk register', 'ACA', 0, 'rajeshkumar', 'anitaramesh', 1, 25,
     N'Legal and Secretarial to add the new risks to the risk register.', NULL, 'P', NULL),
 (32, 'R1-3', 'R1', 'karthikraman', 3, 3, N'Business continuity plan for the plant', 'ACA', 0, 'sureshbabu', 'anitaramesh', 3, NULL, NULL, NULL, NULL, NULL);

DECLARE @Seq INT;
DECLARE @UserId INT;
DECLARE @LoginName VARCHAR(50);
DECLARE @UserName VARCHAR(50);
DECLARE @RoleId INT;
DECLARE @Home INT;
DECLARE @DeptList VARCHAR(50);
DECLARE @DesigId INT;
DECLARE @RP INT;
DECLARE @Mail VARCHAR(50);
DECLARE @CId INT;
DECLARE @CCode VARCHAR(50);
DECLARE @CName VARCHAR(50);
DECLARE @Board INT;
DECLARE @IncDate DATETIME;
DECLARE @MId INT;
DECLARE @MName VARCHAR(50);
DECLARE @Sex INT;
DECLARE @StateId VARCHAR(50);
DECLARE @MtKey VARCHAR(4);
DECLARE @MeetingId INT;
DECLARE @MeetingNo VARCHAR(10);
DECLARE @MDate DATETIME;
DECLARE @SDate DATETIME;
DECLARE @Venue VARCHAR(250);
DECLARE @MTime VARCHAR(10);
DECLARE @State VARCHAR(10);
DECLARE @IKey VARCHAR(6);
DECLARE @Creator INT;
DECLARE @DeptId INT;
DECLARE @SubjType INT;
DECLARE @Short NVARCHAR(200);
DECLARE @Target VARCHAR(3);
DECLARE @ByMgr INT;
DECLARE @Mgr INT;
DECLARE @Ctl INT;
DECLARE @AgendaId INT;
DECLARE @Text NVARCHAR(MAX);
DECLARE @Prop NVARCHAR(MAX);
DECLARE @Decision INT;
DECLARE @Due DATETIME;
DECLARE @Dir NVARCHAR(400);
DECLARE @Act NVARCHAR(400);
DECLARE @MinutesId INT;
DECLARE @ActionItemId INT;
DECLARE @AlertId INT;
DECLARE @Chair INT;
DECLARE @Fee DECIMAL(9, 2);
DECLARE @FeeOn INT;

-------------------------------------------------------------------------------
BEGIN TRANSACTION;
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- Phase 1: users and masters (acting user: the Admin, user 1)
-------------------------------------------------------------------------------
-- Organisation settings (all 12; clearly invented address)
SET @A0 = (SELECT MAX(Audit_Trail_Maser_Id) FROM dbo.Audit_Trail_Master);
DELETE FROM #r;
INSERT INTO #r EXEC dbo.spr_SetOrganisationSettings @ActingUserId = @Admin,
	@OrganisationName = N'Sample Industries Ltd.', @OrganisationShortName = N'Sample Industries',
	@OrganisationTerm = N'', @CertificateSignOff = N'Authorised Signatory', @RegisteredOfficeLabel = N'Registered Office',
	@RegisteredOfficeLine1 = N'Plot 12', @RegisteredOfficeLine2 = N'Sample Industrial Park',
	@RegisteredOfficeCity = N'Chennai', @RegisteredOfficePinCode = N'600000',
	@OrganisationPhone = N'', @OrganisationFax = N'', @OrganisationEmail = N'';
IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
BEGIN SET @Err = N'Organisation settings refused: ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) + N' ' + ISNULL(ReasonDetail, N'') FROM #r), N'no result'); GOTO Failed; END

-- Direct change 3: the audit of this change keeps no old value (the organisation of the BMMS_Test copy)
UPDATE dbo.Audit_Trail_Master SET Old_Value = N''
WHERE Audit_Trail_Maser_Id > @A0 AND Audit_Table = 'App_Setting'
  AND (Key_Value LIKE 'Organisation%' OR Key_Value LIKE 'RegisteredOffice%' OR Key_Value = 'CertificateSignOff');
SET @Org = @@ROWCOUNT;

-- Step 61: Reset Database seeds department 1 only; departments 2 to 4 are added first, in this order, so they keep
-- the ids of #Dept (renamed below with the others: the same name again)
DECLARE cNewDept CURSOR LOCAL FAST_FORWARD FOR SELECT DepartmentId FROM #Dept WHERE DepartmentId > 1 ORDER BY DepartmentId;
OPEN cNewDept;
FETCH NEXT FROM cNewDept INTO @DeptId;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @CCode = 'D00' + CAST(x.DepartmentId AS VARCHAR(1)), @CName = x.DepartmentName, @i = x.OrderNo FROM #Dept x WHERE x.DepartmentId = @DeptId;
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_AddEditDepartment @Code = 'Save', @DepartmentId = 0,
		@DepartmentCode = @CCode, @DepartmentName = @CName, @OrderNo = @i, @StatusId = 1,
		@CreatedOn = @Now, @CreatedBy = @Admin, @UpdatedOn = @Now, @UpdatedBy = @Admin, @ActingUserId = @Admin;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1
	    OR NOT EXISTS (SELECT 1 FROM dbo.Department WHERE DepartmentId = @DeptId AND DepartmentCode = @CCode))
	BEGIN SET @Err = N'Department ' + @CName + N' not added with id ' + CAST(@DeptId AS NVARCHAR(12)); GOTO Failed; END
	FETCH NEXT FROM cNewDept INTO @DeptId;
END
CLOSE cNewDept;
DEALLOCATE cNewDept;

-- Departments: renamed (since step 72 @OrderNo is ignored; the order is set with Move Up below)
DECLARE cDept CURSOR LOCAL FAST_FORWARD FOR SELECT DepartmentId FROM #Dept ORDER BY OrderNo;
OPEN cDept;
FETCH NEXT FROM cDept INTO @DeptId;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @CCode = d.DepartmentCode, @CName = x.DepartmentName, @i = x.OrderNo
	FROM dbo.Department d JOIN #Dept x ON x.DepartmentId = d.DepartmentId WHERE d.DepartmentId = @DeptId;
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_AddEditDepartment @Code = 'Update', @DepartmentId = @DeptId,
		@DepartmentCode = @CCode, @DepartmentName = @CName, @OrderNo = @i, @StatusId = 1,
		@CreatedOn = @Now, @CreatedBy = @Admin, @UpdatedOn = @Now, @UpdatedBy = @Admin, @ActingUserId = @Admin;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Department ' + @CName + N' refused'; GOTO Failed; END
	FETCH NEXT FROM cDept INTO @DeptId;
END
CLOSE cDept;
DEALLOCATE cDept;

-- Step 72: a save ignores the Display Order (a new department is added last); the order of #Dept is set with
-- Move Up, as on Department Master, each move with the row the list shows above it
SET @Moves = 0;
DECLARE cOrd CURSOR LOCAL FAST_FORWARD FOR SELECT DepartmentId, OrderNo FROM #Dept ORDER BY OrderNo;
OPEN cOrd;
FETCH NEXT FROM cOrd INTO @DeptId, @i;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	WHILE ((SELECT OrderNo FROM dbo.Department WHERE DepartmentId = @DeptId) > @i)
	BEGIN
		SET @Nb = (SELECT TOP 1 d.DepartmentId FROM dbo.Department d
		           WHERE d.OrderNo < (SELECT x.OrderNo FROM dbo.Department x WHERE x.DepartmentId = @DeptId)
		           ORDER BY d.OrderNo DESC, d.DepartmentId DESC);
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_MoveDepartment @DepartmentId = @DeptId, @NeighbourId = @Nb, @Direction = 'U', @ActingUserId = @Admin;
		SET @Moves = @Moves + 1;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1 OR @Moves > 20)
		BEGIN SET @Err = N'Department order: move of department ' + CAST(@DeptId AS NVARCHAR(12)) + N' refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
	END
	FETCH NEXT FROM cOrd INTO @DeptId, @i;
END
CLOSE cOrd;
DEALLOCATE cOrd;
IF EXISTS (SELECT 1 FROM #Dept x JOIN dbo.Department d ON d.DepartmentId = x.DepartmentId WHERE d.OrderNo <> x.OrderNo)
BEGIN SET @Err = N'Department order is not Finance, Human Resources, Legal and Secretarial, Operations'; GOTO Failed; END

-- Direct change 4: the User ID of the five seeded accounts (no procedure writes a login on an Update since step 63)
IF (DB_NAME() <> N'BMMS_Demo')
BEGIN SET @Err = N'Direct change 4: not BMMS_Demo'; GOTO Failed; END
IF EXISTS (SELECT 1 FROM #U WHERE SeedUserId IS NOT NULL
           AND (LEN(LoginName) < 1 OR LEN(LoginName) > 12 OR LoginName LIKE '%[ .;]%'))
BEGIN SET @Err = N'Direct change 4: a demo login breaks the sign-in rule (1 to 12 characters, no space, "." or ";")'; GOTO Failed; END
UPDATE s SET LoginName = u.LoginName
FROM dbo.Users s
JOIN #U u ON u.SeedUserId = s.UserId
WHERE s.UserId BETWEEN 2 AND 6
  AND s.LoginName = CASE s.UserId WHEN 2 THEN 'controller' WHEN 3 THEN 'manager' WHEN 4 THEN 'user'
                                  WHEN 5 THEN 'management' WHEN 6 THEN 'executive' END;
SET @Ren = @@ROWCOUNT;
IF (@Ren <> 5)
BEGIN SET @Err = N'Direct change 4 renamed ' + CAST(@Ren AS NVARCHAR(12)) + N' logins, not 5'; GOTO Failed; END

-- Users: the five seeded accounts renamed (step 61: role, home department and departments as #U says; their login was
-- set by direct change 4 above, the procedure keeps it), then the new users
SET @StateId = NULL;
DECLARE cUser CURSOR LOCAL FAST_FORWARD FOR SELECT Seq FROM #U ORDER BY Seq;
OPEN cUser;
FETCH NEXT FROM cUser INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @UserId = u.SeedUserId, @LoginName = u.LoginName, @UserName = u.UserName, @Home = u.HomeDeptId,
	       @DeptList = u.DeptList, @RoleId = r.RoleId, @DesigId = g.DesignationId,
	       @RP = (SELECT x.UserId FROM dbo.Users x WHERE x.LoginName = u.RPLogin),
	       @Mail = LOWER(REPLACE(u.UserName, ' ', '.')) + '@bmms.co.in'   -- firstname.lastname; the login has no '.' (the sign-in box refuses it)
	FROM #U u
	JOIN dbo.Roles r ON r.RoleCode = u.RoleCode
	JOIN dbo.Designation g ON g.DesignationName = u.Designation
	WHERE u.Seq = @Seq;

	SET @Res = NULL;
	SET @Rsn = NULL;
	DELETE FROM #r;
	IF (@UserId IS NOT NULL)
		INSERT INTO #r EXEC dbo.spr_AddEditUser @Code = 'Update', @UserId = @UserId, @UserName = @UserName,
			@DepartmentId = @Home, @DesignationId = @DesigId, @ManagerId = @RP, @RoleId = @RoleId, @EmailId = @Mail,
			@LoginName = @LoginName, @Password = NULL, @CreatedOn = NULL, @CreatedBy = NULL,
			@UpdatedOn = @Now, @UpdatedBy = @Admin, @OutResult = @Res OUTPUT, @OutReason = @Rsn OUTPUT, @DepartmentIds = @DeptList;
	ELSE
		INSERT INTO #r EXEC dbo.spr_AddEditUser @Code = 'Save', @UserId = 0, @UserName = @UserName,
			@DepartmentId = @Home, @DesignationId = @DesigId, @ManagerId = @RP, @RoleId = @RoleId, @EmailId = @Mail,
			@LoginName = @LoginName, @Password = @Hash, @CreatedOn = @Now, @CreatedBy = @Admin,
			@UpdatedOn = NULL, @UpdatedBy = NULL, @OutResult = @Res OUTPUT, @OutReason = @Rsn OUTPUT, @DepartmentIds = @DeptList;
	IF (ISNULL(@Res, 0) <> 1)
	BEGIN SET @Err = N'User ' + @LoginName + N' refused, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?') + N' ' + ISNULL((SELECT TOP 1 ReasonDetail FROM #r), N''); GOTO Failed; END

	UPDATE #U SET UserId = (SELECT x.UserId FROM dbo.Users x WHERE x.LoginName = @LoginName) WHERE Seq = @Seq;
	FETCH NEXT FROM cUser INTO @Seq;
END
CLOSE cUser;
DEALLOCATE cUser;

SET @Anita = (SELECT UserId FROM #U WHERE LoginName = 'anitaramesh');
SET @Vikram = (SELECT UserId FROM #U WHERE LoginName = 'vikramkumar');
SET @Meena = (SELECT UserId FROM #U WHERE LoginName = 'mkrishnan');
SET @Karthik = (SELECT UserId FROM #U WHERE LoginName = 'karthikraman');
SET @Ramesh = (SELECT UserId FROM #U WHERE LoginName = 'rameshselvam');

-- MailSenderUserId (copied from BMMS_Test: 6) must name an active Controller: Vikram Kumar is user 6
IF (ISNULL(@Vikram, 0) <> 6 OR (SELECT UserId FROM #U WHERE LoginName = 'rajeshkumar') <> 5)
BEGIN SET @Err = N'The new users did not get the ids 5 (Rajesh Kumar) and 6 (Vikram Kumar)'; GOTO Failed; END
IF EXISTS (SELECT 1 FROM dbo.App_Setting WHERE SettingCode = 'MailSenderUserId' AND SettingValue <> '6')
BEGIN SET @Err = N'App_Setting MailSenderUserId is not 6 as on BMMS_Test'; GOTO Failed; END

-- Marker T0: the history rows written so far are dated D-120 at the end
SET @UR0 = (SELECT MAX(UserRoleId) FROM dbo.User_Role);
SET @UD0 = (SELECT MAX(UserDepartmentId) FROM dbo.User_Department);
SET @G0 = ISNULL((SELECT MAX(GovChangeId) FROM dbo.Governance_Change_Log), 0);

-- D-25: Meena Krishnan becomes a Manager of Human Resources too; Karthik Raman then reports to her
SELECT @UserName = UserName, @Home = DepartmentId, @DesigId = DesignationId, @RP = ManagerId, @RoleId = RoleId,
       @Mail = EmailId, @LoginName = LoginName
FROM dbo.Users WHERE UserId = @Meena;
SET @Res = NULL;
DELETE FROM #r;
INSERT INTO #r EXEC dbo.spr_AddEditUser @Code = 'Update', @UserId = @Meena, @UserName = @UserName,
	@DepartmentId = @Home, @DesignationId = @DesigId, @ManagerId = @RP, @RoleId = @RoleId, @EmailId = @Mail,
	@LoginName = @LoginName, @Password = NULL, @CreatedOn = NULL, @CreatedBy = NULL,
	@UpdatedOn = @Now, @UpdatedBy = @Admin, @OutResult = @Res OUTPUT, @OutReason = @Rsn OUTPUT, @DepartmentIds = '4,3';
IF (ISNULL(@Res, 0) <> 1)
BEGIN SET @Err = N'Meena Krishnan: Human Resources not added, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?'); GOTO Failed; END

SELECT @UserName = UserName, @Home = DepartmentId, @DesigId = DesignationId, @RoleId = RoleId,
       @Mail = EmailId, @LoginName = LoginName
FROM dbo.Users WHERE UserId = @Karthik;
SET @Res = NULL;
DELETE FROM #r;
INSERT INTO #r EXEC dbo.spr_AddEditUser @Code = 'Update', @UserId = @Karthik, @UserName = @UserName,
	@DepartmentId = @Home, @DesignationId = @DesigId, @ManagerId = @Meena, @RoleId = @RoleId, @EmailId = @Mail,
	@LoginName = @LoginName, @Password = NULL, @CreatedOn = NULL, @CreatedBy = NULL,
	@UpdatedOn = @Now, @UpdatedBy = @Admin, @OutResult = @Res OUTPUT, @OutReason = @Rsn OUTPUT, @DepartmentIds = NULL;
IF (ISNULL(@Res, 0) <> 1)
BEGIN SET @Err = N'Karthik Raman: Reporting Person not changed, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?'); GOTO Failed; END

-- Marker T1: the rows between T0 and T1 are dated D-25 at the end
SET @UD1 = (SELECT MAX(UserDepartmentId) FROM dbo.User_Department);
SET @G1 = ISNULL((SELECT MAX(GovChangeId) FROM dbo.Governance_Change_Log), 0);

-------------------------------------------------------------------------------
-- Phase 2: committees, members and meetings (acting user: the Controller Anita Ramesh)
-------------------------------------------------------------------------------
DECLARE cComm CURSOR LOCAL FAST_FORWARD FOR SELECT Seq FROM #C ORDER BY Seq;
OPEN cComm;
FETCH NEXT FROM cComm INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @CId = ExistingId, @CName = CommitteeName, @Board = Board, @IncDate = DATEADD(DAY, IncDays, @D)
	FROM #C WHERE Seq = @Seq;
	IF (@CId IS NOT NULL)
	BEGIN
		SET @CCode = (SELECT CommitteeCode FROM dbo.Committee WHERE CommitteeId = @CId);
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_AddEditCommittee @Code = 'Update', @CommitteeId = @CId, @CommitteeCode = @CCode,
			@CommitteeName = @CName, @Board = @Board, @IncorporationDate = @IncDate, @MeetingStartNo = 1,
			@CommitteeColorCode = '#FFFFFF', @CessationDate = '', @StatusId = 1,
			@CreatedOn = @Now, @CreatedBy = @Anita, @UpdatedOn = @Now, @UpdatedBy = @Anita;
	END
	ELSE
	BEGIN
		DELETE FROM #code;
		INSERT INTO #code EXEC dbo.spr_GetNextCommitteeCode;
		SET @CCode = (SELECT TOP 1 Code FROM #code);
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_AddEditCommittee @Code = 'Save', @CommitteeId = 0, @CommitteeCode = @CCode,
			@CommitteeName = @CName, @Board = @Board, @IncorporationDate = @IncDate, @MeetingStartNo = 1,
			@CommitteeColorCode = '#FFFFFF', @CessationDate = '', @StatusId = 1,
			@CreatedOn = @Now, @CreatedBy = @Anita, @UpdatedOn = NULL, @UpdatedBy = NULL;
	END
	SET @CId = (SELECT CommitteeId FROM dbo.Committee WHERE CommitteeName = @CName AND CommitteeCode = @CCode);
	IF (@CId IS NULL OR ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Committee ' + @CName + N' not saved, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
	UPDATE #C SET CommitteeId = @CId, CommitteeCode = @CCode WHERE Seq = @Seq;
	FETCH NEXT FROM cComm INTO @Seq;
END
CLOSE cComm;
DEALLOCATE cComm;

SET @StateId = (SELECT CAST(MIN(State_Id) AS VARCHAR(50)) FROM dbo.State_Master WHERE State_Name = 'Tamil Nadu');
DECLARE cMem CURSOR LOCAL FAST_FORWARD FOR SELECT Seq FROM #Mb ORDER BY Seq;
OPEN cMem;
FETCH NEXT FROM cMem INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @MName = m.MemberName, @Sex = m.SexId, @DesigId = g.DesignationId, @Mail = m.EmailId
	FROM #Mb m JOIN dbo.Designation g ON g.DesignationName = m.Designation WHERE m.Seq = @Seq;
	DELETE FROM #code;
	INSERT INTO #code EXEC dbo.spr_GetNextMemberCode;
	SET @CCode = (SELECT TOP 1 Code FROM #code);
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_AddEditMember @Code = 'Save', @MemberId = 0, @MemberCode = @CCode, @MemberName = @MName,
		@SexId = @Sex, @DesignationId = @DesigId, @DOB = '', @Address1 = '', @Address2 = '', @Address3 = '',
		@CityName = 'Chennai', @State_Id = @StateId, @PinCode = '',
		@DOJ = '', @EmailId = @Mail, @DinNo = '', @PhotoPath = '', @ResumePath = '', @RelievingDate = '',
		@StatusId = 1, @CreatedOn = @Now, @CreatedBy = @Anita, @UpdatedOn = NULL, @UpdatedBy = NULL;
	SET @MId = (SELECT MemberId FROM dbo.Member WHERE MemberCode = @CCode AND MemberName = @MName);
	IF (@MId IS NULL OR ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Member ' + @MName + N' not saved, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
	UPDATE #Mb SET MemberId = @MId, MemberCode = @CCode WHERE Seq = @Seq;
	FETCH NEXT FROM cMem INTO @Seq;
END
CLOSE cMem;
DEALLOCATE cMem;

DECLARE cCM CURSOR LOCAL FAST_FORWARD FOR SELECT Id FROM #CM ORDER BY Id;
OPEN cCM;
FETCH NEXT FROM cCM INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @CId = c.CommitteeId, @MId = m.MemberId, @i = t.MemberTypeId, @Fee = x.Fee
	FROM #CM x
	JOIN #C c ON c.Seq = x.CSeq
	JOIN #Mb m ON m.Seq = x.MSeq
	JOIN dbo.Member_Type t ON t.MemberTypeCode = x.TypeCode
	WHERE x.Id = @Seq;
	SET @FeeOn = CASE WHEN @Fee > 0 THEN 1 ELSE 0 END;
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_AddEditCommitteeMember @Code = 'Save', @CommitteeMemberId = 0, @CommitteeId = @CId,
		@MemberId = @MId, @MemberTypeId = @i, @AppointmentDate = @H, @CessationDate = '',
		@IsFeeApplicable = @FeeOn,
		@ApplicableFee = @Fee, @CreatedOn = @Now, @CreatedBy = @Anita, @UpdatedOn = NULL, @UpdatedBy = NULL;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Committee member row ' + CAST(@Seq AS NVARCHAR(12)) + N' refused'; GOTO Failed; END
	FETCH NEXT FROM cCM INTO @Seq;
END
CLOSE cCM;
DEALLOCATE cCM;

-- Meetings, in date order per committee. A past meeting is created on today's date (the procedure refuses an
-- earlier date) and moved back after the approvals (direct change 1)
DECLARE cMt CURSOR LOCAL FAST_FORWARD FOR SELECT MKey FROM #Mt ORDER BY CSeq, Seq;
OPEN cMt;
FETCH NEXT FROM cMt INTO @MtKey;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @CId = c.CommitteeId, @Venue = m.Venue, @MTime = m.MeetingTime,
	       @MDate = CASE WHEN m.Days < 0 THEN @D ELSE DATEADD(DAY, m.Days, @D) END,
	       @SDate = CASE WHEN m.Days < 0 THEN @D ELSE DATEADD(DAY, m.SubDays, @D) END
	FROM #Mt m JOIN #C c ON c.Seq = m.CSeq WHERE m.MKey = @MtKey;
	DELETE FROM #code;
	INSERT INTO #code EXEC dbo.spr_GetNextMeetingNo @CommitteeId = @CId;
	SET @MeetingNo = (SELECT TOP 1 Code FROM #code);
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_AddEditMeeting @Code = 'Save', @MeetingId = 0, @MeetingNo = @MeetingNo, @CommitteeId = @CId,
		@Place = 'Chennai', @Venue = @Venue, @MeetingDate = @MDate, @MeetingTime = @MTime,
		@AgendaSubmissionDate = @SDate, @MeetingColorCode = '', @CreatedOn = @Now, @CreatedBy = @Anita,
		@UpdatedOn = NULL, @UpdatedBy = NULL;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Meeting ' + @MtKey + N' refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) + N' ' + ReasonDetail FROM #r), N'?'); GOTO Failed; END
	UPDATE #Mt SET MeetingNo = @MeetingNo,
	       MeetingId = (SELECT MeetingId FROM dbo.Meeting WHERE CommitteeId = @CId AND MeetingNo = @MeetingNo)
	WHERE MKey = @MtKey;
	FETCH NEXT FROM cMt INTO @MtKey;
END
CLOSE cMt;
DEALLOCATE cMt;

-------------------------------------------------------------------------------
-- Phase 3: agenda items and approvals (each by its own user, as on Agenda Entry and the Dashboard)
-------------------------------------------------------------------------------
SET @Text = N'<p>The note on this item is placed before the Committee for its consideration.</p>';
SET @Prop = N'<p>RESOLVED THAT the proposal placed before the Committee be and is hereby approved.</p>';
DECLARE cIt CURSOR LOCAL FAST_FORWARD FOR SELECT Seq FROM #It ORDER BY Seq;
OPEN cIt;
FETCH NEXT FROM cIt INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @IKey = i.IKey, @Creator = (SELECT u.UserId FROM dbo.Users u WHERE u.LoginName = i.Creator),
	       @DeptId = i.DeptId, @SubjType = i.SubjectTypeId, @Short = i.ShortText, @Target = i.Target, @ByMgr = i.ByManager,
	       @Mgr = (SELECT u.UserId FROM dbo.Users u WHERE u.LoginName = i.MgrLogin),
	       @Ctl = (SELECT u.UserId FROM dbo.Users u WHERE u.LoginName = i.CtlLogin),
	       @MeetingId = m.MeetingId, @CId = c.CommitteeId
	FROM #It i JOIN #Mt m ON m.MKey = i.MKey JOIN #C c ON c.Seq = m.CSeq
	WHERE i.Seq = @Seq;

	DELETE FROM #r;
	IF (@ByMgr = 1)
		INSERT INTO #r EXEC dbo.spr_AddEditAgendaByManager @Code = 'Save', @AgendaId = 0, @AgendaNo = '', @CommitteeId = @CId,
			@MeetingId = @MeetingId, @DepartmentId = @DeptId, @SubjectTypeId = @SubjType, @ShortText = @Short,
			@AgendaType = 'Entry', @AgendaText = @Text, @AgendaTextPath = N'', @ProposedResolution = @Prop, @FilePath = N'',
			@MgrComments = N'', @ControllerComments = N'', @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @Creator,
			@UpdatedOn = @Now, @UpdatedBy = @Creator, @SubjectNo = NULL, @ActingUserId = @Creator;
	ELSE
		INSERT INTO #r EXEC dbo.spr_AddEditAgenda @Code = 'Save', @AgendaId = 0, @AgendaNo = '', @CommitteeId = @CId,
			@MeetingId = @MeetingId, @DepartmentId = @DeptId, @SubjectTypeId = @SubjType, @ShortText = @Short,
			@AgendaType = 'Entry', @AgendaText = @Text, @AgendaTextPath = N'', @ProposedResolution = @Prop, @FilePath = N'',
			@MgrComments = N'', @ControllerComments = N'', @CurrentStatus = 'New', @CreatedOn = @Now, @CreatedBy = @Creator,
			@UpdatedOn = @Now, @UpdatedBy = @Creator, @SubjectNo = NULL, @ActingUserId = @Creator;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1 OR ISNULL((SELECT TOP 1 ReasonDetail FROM #r), N'') <> N'')
	BEGIN SET @Err = N'Item ' + @IKey + N' not entered, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) + N' ' + ReasonDetail FROM #r), N'?'); GOTO Failed; END

	SET @AgendaId = (SELECT TOP 1 AgendaId FROM dbo.Agenda WHERE MeetingId = @MeetingId AND CreatedBy = @Creator ORDER BY AgendaId DESC);
	IF (@AgendaId IS NULL OR (SELECT AgendaStatusCode FROM dbo.Agenda WHERE AgendaId = @AgendaId) <> CASE WHEN @ByMgr = 1 THEN 'AMA' ELSE 'AC' END)
	BEGIN SET @Err = N'Item ' + @IKey + N' was not saved at the expected status'; GOTO Failed; END

	-- The Manager approves (Dashboard), then the subject number
	IF (@ByMgr = 0 AND @Target IN ('AMA', 'ACA'))
	BEGIN
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_UpdateAgendaByAgendaId @AgendaId = @AgendaId, @ShortText = @Short, @ProposedResolution = @Prop,
			@MgrComments = N'Recommended.', @ControllerComments = N'', @ControllerApprovedStatus = '', @MgrApprovedStatus = 'Approved',
			@UpdatedBy = @Mgr;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
		BEGIN SET @Err = N'Item ' + @IKey + N': Manager approval refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
		EXEC dbo.spr_GenerateSubjectNoByMeetingId @MeetingId = @MeetingId, @AgendaId = @AgendaId;
	END

	-- The Controller approves (Dashboard), then the subject number
	IF (@Target = 'ACA')
	BEGIN
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_UpdateAgendaByAgendaId @AgendaId = @AgendaId, @ShortText = @Short, @ProposedResolution = @Prop,
			@MgrComments = N'Recommended.', @ControllerComments = N'', @ControllerApprovedStatus = 'Approved', @MgrApprovedStatus = '',
			@UpdatedBy = @Ctl;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
		BEGIN SET @Err = N'Item ' + @IKey + N': Controller approval refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
		EXEC dbo.spr_GenerateSubjectNoByMeetingId @MeetingId = @MeetingId, @AgendaId = @AgendaId;
	END

	IF ((SELECT AgendaStatusCode FROM dbo.Agenda WHERE AgendaId = @AgendaId) <> @Target)
	BEGIN SET @Err = N'Item ' + @IKey + N' is not at ' + @Target; GOTO Failed; END
	UPDATE #It SET AgendaId = @AgendaId, AgendaNo = (SELECT AgendaNo FROM dbo.Agenda WHERE AgendaId = @AgendaId) WHERE Seq = @Seq;
	FETCH NEXT FROM cIt INTO @Seq;
END
CLOSE cIt;
DEALLOCATE cIt;

-------------------------------------------------------------------------------
-- Today's changes of users and settings (acting user: the Admin)
-------------------------------------------------------------------------------
-- Meena Krishnan is no longer a Manager of Human Resources: her rows on the items waiting there are closed
-- ("No longer Manager of the department"); Karthik Raman keeps her as Reporting Person ("not allowed now")
SELECT @UserName = UserName, @Home = DepartmentId, @DesigId = DesignationId, @RP = ManagerId, @RoleId = RoleId,
       @Mail = EmailId, @LoginName = LoginName
FROM dbo.Users WHERE UserId = @Meena;
SET @Res = NULL;
DELETE FROM #r;
INSERT INTO #r EXEC dbo.spr_AddEditUser @Code = 'Update', @UserId = @Meena, @UserName = @UserName,
	@DepartmentId = @Home, @DesignationId = @DesigId, @ManagerId = @RP, @RoleId = @RoleId, @EmailId = @Mail,
	@LoginName = @LoginName, @Password = NULL, @CreatedOn = NULL, @CreatedBy = NULL,
	@UpdatedOn = @Now, @UpdatedBy = @Admin, @OutResult = @Res OUTPUT, @OutReason = @Rsn OUTPUT, @DepartmentIds = '4';
IF (ISNULL(@Res, 0) <> 1 OR ISNULL((SELECT TOP 1 ReasonDetail FROM #r), N'') NOT LIKE N'%Released:%')
BEGIN SET @Err = N'Meena Krishnan: Human Resources not removed as expected, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?') + N' ' + ISNULL((SELECT TOP 1 ReasonDetail FROM #r), N''); GOTO Failed; END

-- Ramesh Selvam is deactivated
SET @Res = NULL;
DELETE FROM #r;
INSERT INTO #r EXEC dbo.spr_SetUserStatusByUserId @UserId = @Ramesh, @AccountStatus = 0, @ActingUserId = @Admin,
	@OutResult = @Res OUTPUT, @OutReason = @Rsn OUTPUT;
IF (ISNULL(@Res, 0) <> 1)
BEGIN SET @Err = N'Ramesh Selvam not deactivated, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?'); GOTO Failed; END

-- Department without an active Manager: send the item to the Controller
DELETE FROM #r;
INSERT INTO #r EXEC dbo.spr_SetDepartmentManagerRule @SettingValue = 'controller', @ActingUserId = @Admin;
IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
BEGIN SET @Err = N'Department rule not set'; GOTO Failed; END

-------------------------------------------------------------------------------
-- Direct change 1: the past meetings get their dates (refused by spr_AddEditMeeting)
-------------------------------------------------------------------------------
UPDATE mt SET MeetingDate = DATEADD(DAY, x.Days, CAST(@D AS DATETIME)),
              AgendaSubmissionDate = DATEADD(DAY, x.SubDays, CAST(@D AS DATETIME))
FROM dbo.Meeting mt JOIN #Mt x ON x.MeetingId = mt.MeetingId
WHERE x.Days < 0;
IF (@@ROWCOUNT <> 8)
BEGIN SET @Err = N'Direct change 1 did not move 8 meetings'; GOTO Failed; END

-------------------------------------------------------------------------------
-- Phase 4: finalisation, attendance, minutes, confirmation and followups (the Controller)
-------------------------------------------------------------------------------
DECLARE cFin CURSOR LOCAL FAST_FORWARD FOR
	SELECT m.MKey FROM #Mt m WHERE m.State IN ('CONF', 'FIN', 'DRAFT') ORDER BY m.CSeq, m.Seq;
OPEN cFin;
FETCH NEXT FROM cFin INTO @MtKey;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @MeetingId = m.MeetingId, @CId = c.CommitteeId, @State = m.State
	FROM #Mt m JOIN #C c ON c.Seq = m.CSeq WHERE m.MKey = @MtKey;

	-- Agenda Finalize (every item is approved: nothing is rejected)
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_AgendaFinalizeByMeetingId @MeetingId = @MeetingId, @ActingUserId = @Anita;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Agenda Finalize of ' + @MtKey + N' refused'; GOTO Failed; END

	-- Attendance: the chairman, then every committee member (one absent at the first Board meeting)
	SET @Chair = (SELECT b.MemberId FROM #CM x JOIN #Mb b ON b.Seq = x.MSeq JOIN #C c ON c.Seq = x.CSeq
	              WHERE c.CommitteeId = @CId AND x.TypeCode = 'Chairman');
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_UpdateMeetingChairman @MeetingId = @MeetingId, @CommitteeId = @CId, @ChairmanNameId = @Chair, @ActingUserId = @Anita;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Chairman of ' + @MtKey + N' refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END

	DECLARE cAtt CURSOR LOCAL FAST_FORWARD FOR
		SELECT b.MemberId, CASE WHEN @MtKey = 'B1' AND x.MSeq = 8 THEN 'A' ELSE 'P' END
		FROM #CM x JOIN #Mb b ON b.Seq = x.MSeq JOIN #C c ON c.Seq = x.CSeq
		WHERE c.CommitteeId = @CId ORDER BY x.Id;
	OPEN cAtt;
	FETCH NEXT FROM cAtt INTO @MId, @Target;
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_UpdateAttendance @CommitteeId = @CId, @MeetingId = @MeetingId, @MemberOf = 'C',
			@MemberId = @MId, @Attendance = @Target, @UpdatedBy = @Anita;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
		BEGIN SET @Err = N'Attendance of ' + @MtKey + N' refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
		FETCH NEXT FROM cAtt INTO @MId, @Target;
	END
	CLOSE cAtt;
	DEALLOCATE cAtt;

	-- Update Minutes: the directions of a Followup, then the decision (with the due date of a Followup)
	DECLARE cMin CURSOR LOCAL FAST_FORWARD FOR
		SELECT i.Seq FROM #It i JOIN #Mt m ON m.MKey = i.MKey WHERE m.MeetingId = @MeetingId ORDER BY i.Seq;
	OPEN cMin;
	FETCH NEXT FROM cMin INTO @Seq;
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		SELECT @IKey = i.IKey, @Short = i.ShortText, @Decision = i.Decision, @Dir = i.Directions,
		       @Due = CASE WHEN i.Decision = 1 THEN DATEADD(DAY, i.DueDays, CAST(@D AS DATETIME)) ELSE NULL END,
		       @MinutesId = (SELECT mi.MinutesId FROM dbo.Minutes mi WHERE mi.AgendaId = i.AgendaId)
		FROM #It i WHERE i.Seq = @Seq;
		IF (@MinutesId IS NULL)
		BEGIN SET @Err = N'Item ' + @IKey + N' has no minutes row'; GOTO Failed; END
		IF (@Dir IS NOT NULL)
		BEGIN
			DELETE FROM #r;
			INSERT INTO #r EXEC dbo.spr_UpdateMinutes @Code = 'Directions', @MinutesId = @MinutesId, @DecisionTypeId = @Decision,
				@Directions = @Dir, @ActualResolution = NULL, @ShortText = @Short, @CreatedBy = @Anita, @UpdatedBy = @Anita;
			IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
			BEGIN SET @Err = N'Directions of ' + @IKey + N' refused'; GOTO Failed; END
		END
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_UpdateMinutes @Code = 'All', @MinutesId = @MinutesId, @DecisionTypeId = @Decision,
			@Directions = NULL, @ActualResolution = NULL, @ShortText = @Short, @CreatedBy = @Anita, @UpdatedBy = @Anita,
			@DueDate = @Due;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
		BEGIN SET @Err = N'Minutes of ' + @IKey + N' refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) + N' ' + ReasonDetail FROM #r), N'?'); GOTO Failed; END
		UPDATE #It SET MinutesId = @MinutesId WHERE Seq = @Seq;
		FETCH NEXT FROM cMin INTO @Seq;
	END
	CLOSE cMin;
	DEALLOCATE cMin;

	-- As Update Minutes does after a Submit: the agenda alerts of the meeting leave the lists
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_UpdateAlertByMeetingId @MeetingId = @MeetingId, @ActingUserId = @Anita;
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Alerts of ' + @MtKey + N' not cleared, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END

	IF (@State IN ('CONF', 'FIN'))
	BEGIN
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_MinutesFinalizeByMeetingId @MeetingId = @MeetingId, @UserId = @Anita;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
		BEGIN SET @Err = N'Finalize Minutes of ' + @MtKey + N' refused, Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) + N' ' + ReasonDetail FROM #r), N'?'); GOTO Failed; END
	END
	IF (@State = 'CONF')
	BEGIN
		DELETE FROM #r;
		INSERT INTO #r EXEC dbo.spr_MinutesConfirmByMeetingId @MeetingId = @MeetingId, @UserId = @Anita;
		IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
		BEGIN SET @Err = N'Minutes Confirmation of ' + @MtKey + N' refused'; GOTO Failed; END
	END
	FETCH NEXT FROM cFin INTO @MtKey;
END
CLOSE cFin;
DEALLOCATE cFin;

UPDATE i SET ActionItemId = (SELECT a.ActionItemId FROM dbo.Action_Item a WHERE a.MinutesId = i.MinutesId)
FROM #It i WHERE i.Decision = 1 AND i.MinutesId IS NOT NULL;
IF EXISTS (SELECT 1 FROM #It WHERE Decision = 1 AND MinutesId IS NOT NULL AND ActionItemId IS NULL)
BEGIN SET @Err = N'A Followup has no action item'; GOTO Failed; END

-- Action taken: by the department's user on the Dashboard; on the Followup page by the Controller while the
-- minutes are in draft
DECLARE cAct CURSOR LOCAL FAST_FORWARD FOR SELECT Seq FROM #It WHERE ActionItemId IS NOT NULL AND ActionText IS NOT NULL ORDER BY Seq;
OPEN cAct;
FETCH NEXT FROM cAct INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @IKey = i.IKey, @ActionItemId = i.ActionItemId, @Act = i.ActionText, @State = m.State,
	       @Creator = (SELECT u.UserId FROM dbo.Users u WHERE u.LoginName = i.Creator)
	FROM #It i JOIN #Mt m ON m.MKey = i.MKey WHERE i.Seq = @Seq;
	SET @Res = NULL;
	IF (@State = 'DRAFT')
		EXEC dbo.spr_SaveFollowupActionText @ActingUserId = @Anita, @ActionItemId = @ActionItemId, @ActionText = @Act,
			@Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
	ELSE
		EXEC dbo.spr_SaveDashboardActionText @ActingUserId = @Creator, @ActionItemId = @ActionItemId, @ActionText = @Act,
			@Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
	IF (ISNULL(@Res, 0) <> 1)
	BEGIN SET @Err = N'Action text of ' + @IKey + N' refused, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?'); GOTO Failed; END
	FETCH NEXT FROM cAct INTO @Seq;
END
CLOSE cAct;
DEALLOCATE cAct;

-- Followup page: Anita Ramesh confirms; Vikram Kumar reopens two of them with a reason
SET @Items = N'<items>';
SELECT @Items = @Items + N'<i id="' + CAST(ActionItemId AS NVARCHAR(12)) + N'"/>' FROM #It WHERE FEnd IN ('C', 'R') ORDER BY Seq;
SET @Items = @Items + N'</items>';
SET @n = (SELECT COUNT(*) FROM #It WHERE FEnd IN ('C', 'R'));
SET @Res = NULL;
EXEC dbo.spr_SaveFollowupConfirmed @ActingUserId = @Anita, @Items = @Items, @Result = @Res OUTPUT, @Reason = @Rsn OUTPUT,
	@Saved = @Saved OUTPUT, @Skipped = @Skipped OUTPUT;
IF (ISNULL(@Res, 0) <> 1 OR ISNULL(@Saved, 0) <> @n)
BEGIN SET @Err = N'Followup confirm refused, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?'); GOTO Failed; END

DECLARE cRe CURSOR LOCAL FAST_FORWARD FOR SELECT Seq FROM #It WHERE FEnd = 'R' ORDER BY Seq;
OPEN cRe;
FETCH NEXT FROM cRe INTO @Seq;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	SELECT @IKey = IKey, @ActionItemId = ActionItemId, @Act = ReopenReason FROM #It WHERE Seq = @Seq;
	SET @Res = NULL;
	EXEC dbo.spr_ReopenFollowup @ActingUserId = @Vikram, @ActionItemId = @ActionItemId, @ReopenReason = @Act,
		@Result = @Res OUTPUT, @Reason = @Rsn OUTPUT;
	IF (ISNULL(@Res, 0) <> 1)
	BEGIN SET @Err = N'Reopen of ' + @IKey + N' refused, Reason ' + ISNULL(CAST(@Rsn AS NVARCHAR(12)), N'?'); GOTO Failed; END
	FETCH NEXT FROM cRe INTO @Seq;
END
CLOSE cRe;
DEALLOCATE cRe;

-------------------------------------------------------------------------------
-- Phase 5: alert states (opened on the Dashboard: spr_UpdateAlertByUserId)
-------------------------------------------------------------------------------
-- Everyone but Priya Babu has read the committee alerts and the alerts of the past meetings; Priya Babu has
-- read three: her newest, the Manager Approved alerts of B3-2, B3-4 and A3-3, so the first page of her Alerts
-- card shows read and unread rows together (shot-list row 18)
DECLARE cRead CURSOR LOCAL FAST_FORWARD FOR
	SELECT m.UserId, m.AlertId
	FROM dbo.Alert_User_Map m
	JOIN dbo.Alert_Master a ON a.AlertId = m.AlertId
	JOIN dbo.Users u ON u.UserId = m.UserId AND u.AccountStatus = 1   -- step 69: an inactive user gets Reason 8
	LEFT JOIN dbo.Meeting mt ON a.SourceType = 'Meeting' AND mt.MeetingId = a.SourceTypeId
	WHERE ISNULL(m.ReadStatus, 0) = 0
	  AND ((m.UserId <> (SELECT UserId FROM #U WHERE LoginName = 'priyababu')
	        AND (a.AlertTypeCode IN ('CC', 'CU') OR (a.AlertTypeCode IN ('MC', 'MU') AND mt.MeetingDate < @D)))
	    OR (m.UserId = (SELECT UserId FROM #U WHERE LoginName = 'priyababu')
	        AND a.SourceType = 'Agenda' AND a.SourceTypeId IN (SELECT AgendaId FROM #It WHERE IKey IN ('B3-2', 'B3-4', 'A3-3'))));
OPEN cRead;
FETCH NEXT FROM cRead INTO @UserId, @AlertId;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	DELETE FROM #r;
	INSERT INTO #r EXEC dbo.spr_UpdateAlertByUserId @AlertId = @AlertId, @ActingUserId = @UserId;   -- step 69: the user's own rows
	IF (ISNULL((SELECT TOP 1 Result FROM #r), 0) <> 1)
	BEGIN SET @Err = N'Alert ' + CAST(@AlertId AS NVARCHAR(12)) + N' not marked read for user ' + CAST(@UserId AS NVARCHAR(12)) + N', Reason ' + ISNULL((SELECT TOP 1 CAST(Reason AS NVARCHAR(12)) FROM #r), N'?'); GOTO Failed; END
	FETCH NEXT FROM cRead INTO @UserId, @AlertId;
END
CLOSE cRead;
DEALLOCATE cRead;

-------------------------------------------------------------------------------
-- Direct change 2: the Governance Matrix history (every procedure writes today)
-------------------------------------------------------------------------------
UPDATE dbo.User_Role SET EffectiveFrom = @H, CreatedOn = DATEADD(HOUR, 10, CAST(@H AS DATETIME))
WHERE UserRoleId <= @UR0;
SET @i = @@ROWCOUNT;
UPDATE dbo.User_Department SET EffectiveFrom = @H, CreatedOn = DATEADD(HOUR, 10, CAST(@H AS DATETIME))
WHERE UserDepartmentId <= @UD0;
SET @i = @i + @@ROWCOUNT;
UPDATE dbo.User_Department SET EffectiveFrom = @H25, CreatedOn = DATEADD(HOUR, 11, CAST(@H25 AS DATETIME))
WHERE UserDepartmentId > @UD0 AND UserDepartmentId <= @UD1;
SET @i = @i + @@ROWCOUNT;
UPDATE dbo.Governance_Change_Log SET EffectiveOn = @H,
       ChangedOn = DATEADD(SECOND, GovChangeId, DATEADD(HOUR, 10, CAST(@H AS DATETIME)))
WHERE GovChangeId <= @G0;
SET @i = @i + @@ROWCOUNT;
UPDATE dbo.Governance_Change_Log SET EffectiveOn = @H25,
       ChangedOn = DATEADD(SECOND, GovChangeId, DATEADD(HOUR, 11, CAST(@H25 AS DATETIME)))
WHERE GovChangeId > @G0 AND GovChangeId <= @G1;
SET @i = @i + @@ROWCOUNT;
UPDATE dbo.Audit_Trail_Master SET Update_On = DATEADD(HOUR, 9, CAST(@H AS DATETIME))
WHERE Audit_Table = 'Database' AND Key_Field = 'Database' AND Field_Name = 'Reset';
SET @i = @i + @@ROWCOUNT;

-------------------------------------------------------------------------------
-- Checks of the states the shots need (any miss rolls everything back)
-------------------------------------------------------------------------------
SET @Err = NULL;
IF NOT EXISTS (SELECT 1 FROM dbo.Alert_User_Map m JOIN dbo.Alert_Master a ON a.AlertId = m.AlertId JOIN #It i ON i.AgendaId = a.SourceTypeId
               WHERE a.SourceType = 'Agenda' AND i.IKey = 'B3-4' AND m.UserId = @Meena AND m.RowAlertTypeCode = 'AMN' AND ISNULL(m.ReadStatus, 0) = 0)
	SET @Err = N'no unread New item by another Manager alert for Meena Krishnan (B3-4)';
ELSE IF ((SELECT COUNT(*) FROM dbo.Alert_User_Map m JOIN dbo.Alert_Master a ON a.AlertId = m.AlertId JOIN #It i ON i.AgendaId = a.SourceTypeId
          WHERE a.SourceType = 'Agenda' AND i.IKey IN ('B3-2', 'A3-3') AND m.UserId = @Meena AND m.HandledReason = 'H' AND m.StatusId = 1) <> 2)
	SET @Err = N'Meena Krishnan has not two Handled by rows (B3-2, A3-3)';
ELSE IF NOT EXISTS (SELECT 1 FROM dbo.Alert_User_Map m JOIN dbo.Alert_Master a ON a.AlertId = m.AlertId JOIN #It i ON i.AgendaId = a.SourceTypeId
                    WHERE a.SourceType = 'Agenda' AND i.IKey = 'B3-3' AND m.UserId = @Meena AND m.HandledReason = 'N' AND m.StatusId = 1)
	SET @Err = N'Meena Krishnan has no No longer Manager row (B3-3)';
ELSE IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = @Karthik AND ManagerId = @Meena)
     OR EXISTS (SELECT 1 FROM dbo.fn_ReportingPersonAllowed(3, @Karthik) WHERE UserId = @Meena)
	SET @Err = N'Karthik Raman''s Reporting Person is not Meena Krishnan (not allowed now)';
ELSE IF EXISTS (SELECT 1 FROM #Mt x JOIN dbo.Meeting mt ON mt.MeetingId = x.MeetingId
                WHERE ISNULL(mt.MinutesStatus, 'Open') <> CASE x.State WHEN 'CONF' THEN 'C' WHEN 'FIN' THEN 'F' ELSE 'Open' END
                   OR ISNULL(mt.AgendaStatus, 'Open') <> CASE WHEN x.State IN ('CONF', 'FIN', 'DRAFT') THEN 'Close' ELSE 'Open' END)
	SET @Err = N'a meeting is not in its planned state';
ELSE IF EXISTS (SELECT 1 FROM #It i JOIN dbo.Action_Item a ON a.ActionItemId = i.ActionItemId
                WHERE ISNULL(a.IsConfirmed, 0) <> CASE WHEN i.FEnd = 'C' THEN 1 ELSE 0 END)
	SET @Err = N'a followup is not in its planned state';
ELSE IF (SELECT COUNT(*) FROM dbo.fn_DashboardActionItems(@Anita, @D) WHERE IsOverdue = 1 AND AgendaId IN (SELECT AgendaId FROM #It WHERE IKey IN ('B2-1', 'B2-2'))) <> 2
     OR NOT EXISTS (SELECT 1 FROM dbo.fn_DashboardActionItems(@Anita, @D) WHERE IsOverdue = 1 AND IsReopened = 1 AND AgendaId = (SELECT AgendaId FROM #It WHERE IKey = 'B2-2'))
	SET @Err = N'the overdue and reopened action items are not as planned';
ELSE IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE UserId = @Ramesh AND AccountStatus = 0)
	SET @Err = N'Ramesh Selvam is not inactive';
ELSE IF EXISTS (SELECT 1 FROM dbo.Users WHERE LoginName IN ('controller', 'manager', 'user', 'management', 'executive'))
	SET @Err = N'a seeded test login is still present';
IF (@Err IS NOT NULL)
BEGIN SET @Err = N'Check failed: ' + @Err; GOTO Failed; END

COMMIT TRANSACTION;

-------------------------------------------------------------------------------
-- Summary
-------------------------------------------------------------------------------
PRINT '';
PRINT '=== BMMS demo data created in ' + DB_NAME() + ' on ' + REPLACE(CONVERT(VARCHAR(11), @D, 106), ' ', '-') + ' (D) ===';
PRINT 'Shoot within 5 days of this date; otherwise rebuild (Tools/Demo/README.md).';
PRINT '';
PRINT 'Dates the guide uses:';
PRINT '  D-10 (Governance Matrix, earlier date) ... ' + REPLACE(CONVERT(VARCHAR(11), DATEADD(DAY, -10, @D), 106), ' ', '-');
PRINT '  D-3  (due date of the overdue items) ..... ' + REPLACE(CONVERT(VARCHAR(11), DATEADD(DAY, -3, @D), 106), ' ', '-');
PRINT '  D+7  (agenda submission, Board 00003) .... ' + REPLACE(CONVERT(VARCHAR(11), DATEADD(DAY, 7, @D), 106), ' ', '-');
PRINT '  D+10 (Board of Directors meeting 00003) .. ' + REPLACE(CONVERT(VARCHAR(11), DATEADD(DAY, 10, @D), 106), ' ', '-');
PRINT '  D-25 (Meena Krishnan given Human Resources) ' + REPLACE(CONVERT(VARCHAR(11), @H25, 106), ' ', '-');
PRINT '  D-120 (start of the role history) ........ ' + REPLACE(CONVERT(VARCHAR(11), @H, 106), ' ', '-');
PRINT '';
PRINT 'Meetings (committee code, meeting no, date, state):';
DECLARE cSum CURSOR LOCAL FAST_FORWARD FOR
	SELECT c.CommitteeCode + ' ' + c.CommitteeName + ', ' + m.MeetingNo + ', '
	     + REPLACE(CONVERT(VARCHAR(11), mt.MeetingDate, 106), ' ', '-') + ' (D' + CASE WHEN m.Days >= 0 THEN '+' ELSE '' END
	     + CAST(m.Days AS VARCHAR(5)) + '), '
	     + CASE m.State WHEN 'CONF' THEN 'minutes confirmed' WHEN 'FIN' THEN 'minutes finalised, not confirmed'
	                    WHEN 'DRAFT' THEN 'minutes in draft' WHEN 'OPENPAST' THEN 'date passed, agenda still open'
	                    ELSE 'future, agenda open' END
	FROM #Mt m JOIN #C c ON c.Seq = m.CSeq JOIN dbo.Meeting mt ON mt.MeetingId = m.MeetingId
	ORDER BY m.CSeq, m.Seq;
OPEN cSum;
FETCH NEXT FROM cSum INTO @Err;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	PRINT '  ' + @Err;
	FETCH NEXT FROM cSum INTO @Err;
END
CLOSE cSum;
DEALLOCATE cSum;
PRINT '';
PRINT 'Agenda items (agenda no, department, entered by, status, decision and followup):';
DECLARE cSum2 CURSOR LOCAL FAST_FORWARD FOR
	SELECT i.AgendaNo + '  ' + CAST(i.ShortText AS VARCHAR(200)) + ' | ' + d.DepartmentName + ' | ' + u.UserName + ' | '
	     + CASE a.AgendaStatusCode WHEN 'AC' THEN 'waiting for a Manager' WHEN 'AMA' THEN 'waiting for the Controller'
	                               ELSE 'approved' END
	     + CASE WHEN i.Decision IS NULL THEN ''
	            ELSE ' | ' + CASE i.Decision WHEN 1 THEN 'Followup, due ' + REPLACE(CONVERT(VARCHAR(11), mi.DueDate, 106), ' ', '-')
	                                             + CASE i.FEnd WHEN 'C' THEN ', confirmed' WHEN 'R' THEN ', reopened' ELSE ', pending' END
	                                         WHEN 2 THEN 'Pending' ELSE 'Sanctioned' END END
	FROM #It i JOIN dbo.Agenda a ON a.AgendaId = i.AgendaId JOIN dbo.Department d ON d.DepartmentId = i.DeptId
	JOIN dbo.Users u ON u.LoginName = i.Creator LEFT JOIN dbo.Minutes mi ON mi.MinutesId = i.MinutesId
	ORDER BY i.AgendaNo;
OPEN cSum2;
FETCH NEXT FROM cSum2 INTO @Err;
WHILE (@@FETCH_STATUS = 0)
BEGIN
	PRINT '  ' + @Err;
	FETCH NEXT FROM cSum2 INTO @Err;
END
CLOSE cSum2;
DEALLOCATE cSum2;
PRINT '';
SET @Err = CAST((SELECT COUNT(*) FROM dbo.Users) AS VARCHAR(10)) + ' users (1 inactive), '
	+ CAST((SELECT COUNT(*) FROM dbo.Committee) AS VARCHAR(10)) + ' committees, '
	+ CAST((SELECT COUNT(*) FROM dbo.Member) AS VARCHAR(10)) + ' members, '
	+ CAST((SELECT COUNT(*) FROM dbo.Committee_Member) AS VARCHAR(10)) + ' committee members, '
	+ CAST((SELECT COUNT(*) FROM dbo.Meeting) AS VARCHAR(10)) + ' meetings, '
	+ CAST((SELECT COUNT(*) FROM dbo.Agenda) AS VARCHAR(10)) + ' agenda items, '
	+ CAST((SELECT COUNT(*) FROM dbo.Action_Item) AS VARCHAR(10)) + ' action items.';
PRINT 'Counts: ' + @Err;
PRINT 'Direct changes: 8 meetings moved back (change 1); ' + CAST(@i AS VARCHAR(10)) + ' history rows dated back (change 2); '
	+ CAST(@Org AS VARCHAR(10)) + ' organisation audit rows cleared of their old value (change 3); '
	+ CAST(@Ren AS VARCHAR(10)) + ' seeded logins (users 2 to 6) renamed to the demo logins (change 4).';
PRINT 'Department order (step 72, Move Up): ' + CAST(@Moves AS VARCHAR(10)) + ' moves; Finance, Human Resources, Legal and Secretarial, Operations.';
PRINT 'Sign-in: the demo logins are in Tools/Demo/README.md, section 4 (firstname+lastname, or the first letter and the last name when longer than 12); the first sign-in asks for a new password.';
PRINT '=== Done ===';
RETURN;

-------------------------------------------------------------------------------
Failed:
IF (@@TRANCOUNT > 0)
	ROLLBACK TRANSACTION;
RAISERROR('FAILED, nothing was kept (everything rolled back): %s', 16, 1, @Err);

# Workflow: Release and Install

- Title: Workflow: Release and Install
- Audience: Developers and installers (internal)
- Shipped: No
- Applies to: SP2 (the publish folder carries no connectionStrings.config (item O2 closed); the Rollback range 33 to 64 (32 scripts)); WF2f (how the build reaches the server, the way back for steps 1 to 31 and D1, the browser check, the Rollback range 33 to 59); WF2e4 (the whole workflow: pull or package, the database steps in order with the re-run rule, the Check script, the Test scripts on a test database only, the browser check, the rollback); user-ud1a
- Commit: a18336e
- Last updated by: SP2, based on a18336e (the Installer lane, two table rows, the Rollback range); WF2f, based on 3cd5e12; WF2e4, based on fc7320a
- Status: Draft
- Verified against: for SP2: BMMS/BMMS.csproj and BMMS/Web.Release.config (diff against a18336e), the list of Database/BMMS-Rollback-*.sql (steps 33 to 64), Database/README.md (section Step SP2, proof P5);
  for WF2f: the owner's answers (build route, way back, browser check), the Rollback files in Database/ (27 files, Step33 to Step59, none for Step32, D1 has a Fix and a Test script only), Database/README.md (step 32 reserved, Known items O2 of step HK1); earlier: Documents/System-Manual/03-Deployment-and-Installation.md (the run-order table, "Safe way to install any step", "The database-name guard", "Checking installed steps", "Web application install", "Upgrading an existing installation", "Rolling back a step", "Installing step 57 on a test database"), Documents/System-Manual/10-Testing-and-Release.md ("Upkeep after a new database step", "The tester agent"), Database/BMMS-Check-InstalledSteps.sql (header and the Status words), the guard lines of the Fix script of step 52, the Test scripts of steps 56 and 57 (guard lines; the step 57 Test script was read at its guard and closing lines), a search of the guard lines of all Test scripts in Database/, the Rollback scripts and the other Fix scripts as System-Manual 03 describes their guards (not re-read here), the header comments of the seven older Test scripts that say "select the lines of ONE part", Tests/README.md (the tester never uses BMMS or BMMS_Test, how to run, refusals), CLAUDE.md (steps 2, 5 and 9)
- To confirm:

## Lanes

The workflow has three lanes. The installer is the person who runs the scripts and deploys the build, so the lane
holds what that person does; the database and the site lanes hold what the scripts and the deployed pages do in
answer. The detail of every step (scripts, order, messages) is in System-Manual/03-Deployment-and-Installation.md
and what the tests prove is in System-Manual/10-Testing-and-Release.md; this file shows the order and the decisions
and does not repeat them.

- Installer: gets the step (pull of the repository, and the build: a Visual Studio Publish in Release to a folder, which is copied to the
  client's IIS server; the server's connectionStrings.config is made on the server and never copied: owner's answer for WF2f. Since
  step SP2 the publish leaves the file out (ExcludeFilesFromDeployment) and carries no .pdb files; the installer checks the folder
  before the copy all the same, so that the server's file is never overwritten, see System-Manual 03). Restores the latest backup of the live
  database as a test copy under another name, never over the live database and never over an existing test database. Runs
  the Check script, the Fix script and the Test script of the step on the test copy, reads the results, and goes on only
  when every test shows PASS (or SKIPPED). Backs up the live database, runs the Check script, the Fix script and the
  Check script again on it (no Test script there), deploys the build in the order the step asks for (the database
  script first for most steps), adds by hand to the runtime Web.config any line the step added, recycles the
  application pool and does the browser check. Rolls the step back when it must: the build first, then the Rollback
  script.
- Database: every Fix, Rollback, Check and Test script, except the older ones named under "The Test scripts", begins with a guard
  that stops it, changing nothing, in a database it must not run in. The Fix and Rollback scripts also stop when a step they need
  is not installed (or, for a Rollback, when a later step is installed). Run the Test scripts on a test database only; see "The Test
  scripts". The Check script only reads and reports each step as Installed, Partly, Missing or Not detectable.
- Site: the deployed build. The pages call the procedures the step added or replaced, so a build deployed before its
  database script (or a database script rolled back before its build) shows errors instead of the feature. The runtime
  Web.config of a server is never overwritten by a deployment: lines a step adds are made by hand.

Not a lane: the tester (Tests/README.md). It runs on the development machine, against a copy of the site and the
database BMMS_Quality, and never uses the live database or BMMS_Test. It belongs to the development workflow
(CLAUDE.md, step 5) and is not part of an installation at a site.

## Workflow diagram 1: installing a step

```mermaid
flowchart TB
    subgraph Installer
        i1(["Gets the step: pull or package"])
        i2(["Restores the latest backup of the live database as a test copy"])
        i3(["Runs Check script, Fix script and Test script on the test copy"])
        i4{"Every test PASS or SKIPPED, Check shows Installed?"}
        i5(["Backs up the live database (a copy-only backup)"])
        i6(["Runs Check, Fix, Check on the live database, no Test script"])
        i7(["Deploys the build in the order the step asks for"])
        i8(["Adds the Web.config lines by hand, recycles the pool"])
        i9(["Browser check"])
        i10(["Stops, reads the message, fixes the cause"])
    end
    subgraph Database
        d1{"Guard: right kind of database for this script?"}
        d2{"Steps it needs installed?"}
        d3["Objects created or replaced"]
        d4["Check script: one row per step, Installed, Partly, Missing"]
        d5["Nothing changed, message ends: Nothing was changed"]
    end
    subgraph Site
        s1["Pages call the new procedures"]
        s2{"Page works as the step says?"}
    end

    i1 --> i2
    i2 --> i3
    i3 --> d1
    d1 -->|"yes"| d2
    d1 -.->|"no: a database the script refuses"| d5
    d2 -->|"yes"| d3
    d2 -.->|"no: message names the missing step"| d5
    d3 --> d4
    d4 --> i4
    d5 --> i10
    i4 -->|"yes"| i5
    i4 -->|"no: Partly after a re-run of an older step"| i10
    i5 --> i6
    i6 --> d1
    i6 --> i7
    i7 --> s1
    i7 --> i8
    i8 --> s1
    s1 --> i9
    i9 --> s2
    s2 -.->|"no: roll back, see diagram 2"| i10
```

| From | To | Data | Notes |
|---|---|---|---|
| Installer | Installer | The step (scripts and build) | Pull of the repository for the scripts. The build is a Visual Studio Publish in Release to a folder, copied to the client's IIS server. Since step SP2 the publish folder has no connectionStrings.config and no .pdb files (BMMS.csproj; item O2 closed); the installer checks the folder before the copy. The Azure demo is also a Release Publish from Visual Studio |
| Installer | Database | Restored copy under another name | Never over the live database or an existing test database |
| Installer | Database | Fix script, Check script, Test script | Run on the test copy first, in the run order of System-Manual 03 |
| Database | Database | Guard result | The script stops with nothing changed in a database it must not run in |
| Database | Installer | Message naming the missing step | Raised when a step the script needs is not installed |
| Database | Installer | Check rows | Installed, Partly, Missing or Not detectable, with the step to run again for a Partly row |
| Installer | Database | Backup of the live database | Taken before the first change to the live database |
| Installer | Database | Check, Fix and Check scripts | On the live database; no Test script is run there |
| Installer | Site | The build | After the database script for most steps, straight after it for some, in either order for others: see the step's row in the run-order table of System-Manual 03 |
| Installer | Site | Web.config lines added by hand | Lines a step adds to Web.config are not carried by the deployment |
| Site | Database | Calls to the step's procedures | A page calls them on every use |
| Site | Installer | Result of the browser check | What to check is in the step's section of Database/README.md and in System-Manual 03, "Installing step [n] on a test database" |

Drawn from: System-Manual/03-Deployment-and-Installation.md ("Safe way to install any step", "The database-name guard",
"Run order", "Checking installed steps", "Web application install", "Upgrading an existing installation"), Database/BMMS-Check-InstalledSteps.sql,
the guard batches of the Fix scripts, and the Test scripts of steps 56 and 57.

### The re-run rule and the order with the build

A step that replaces a procedure text keeps the markers of the earlier steps in it. Running an older Fix script again
puts the older text back, and the later step then reads Partly in the Check script (the Detail column names the step to
run again). The rule: after a re-run of an older step, run the later steps that replace the same objects again, in
number order, with the steps 29, 30, 31 and 39 last. Which older script brings back which text, and which Fix or Rollback
scripts stop while a step is installed, is in the run-order table of System-Manual 03 (row of the step) and is not repeated here.

The order with the build is per step: for most steps the database script first and then the build, for some (steps 15 to
18, 20 and 21) the build straight after the script in a quiet period with no gap, and for steps 34, 38, 39 and D1 either
order. See System-Manual 03, "Upgrading an existing installation".

### The Test scripts

- Run the Test scripts on a test database only (CLAUDE.md). The newer Test scripts and the Reset Database ones refuse the live
  database; most older ones refuse only a database that is not a BMMS database, so the installer must make sure the window is on
  the test copy (System-Manual 03, "The database-name guard"). There is no Test script run on the live database in the
  installer's route.
- Seven older Test scripts (steps M4, F3, F1, A1b, D1, A2 and A1) hold several parts and say in their header to select the lines of one
  part and run only that part. They are not run whole.
- Older Fix scripts that begin with `USE` (steps 1, 2 and 4 to 9) and the script BMMS-Check-Orphans.sql name the live database
  and have no guard: to run one on a test copy the first line is changed in the editor window and not saved (System-Manual 03,
  "The database-name guard").

## Workflow diagram 2: rolling a step back

```mermaid
flowchart TB
    subgraph Installer
        r1(["Decides to roll step n back"])
        r2(["Rolls the build of the step back first"])
        r3(["Rolls a later step back first, in reverse order"])
        r4(["Runs the Rollback script"])
        r5(["Runs the Check script"])
        r6(["Restores the backup taken before the step"])
    end
    subgraph Database
        k1{"Rollback script exists for the step?"}
        k2{"A later step that needs it is installed?"}
        k3["Refuses, message ends: Nothing was changed"]
        k4["Older texts put back, new objects dropped, data kept"]
        k5["Check script: the step reads Missing, or Partly where a table or column stays"]
    end
    subgraph Site
        t1["Build of the step no longer deployed"]
    end

    r1 --> k1
    k1 -->|"yes, steps 33 to 64"| r2
    k1 -->|"no, steps 1 to 31 and D1"| r6
    r2 --> t1
    t1 --> r4
    r4 --> k2
    k2 -.->|"yes: Rollback refuses"| k3
    k3 --> r3
    r3 --> r4
    k2 -->|"no"| k4
    k4 --> r5
    r5 --> k5
```

| From | To | Data | Notes |
|---|---|---|---|
| Installer | Site | Roll back the build | First, for every step except step 57 (no build) and step 50 (the build may be rolled back alone) |
| Installer | Database | Rollback script of the step | Steps 33 to 64 have one Rollback script each (32 files). Step 32 is reserved and not built: it has no Fix, Rollback or Test script |
| Database | Installer | Refusal naming the later step | Several Rollbacks refuse while a later step is installed: System-Manual 03, "Rolling back a step" |
| Installer | Database | Rollback of the later step | Reverse of the install order |
| Database | Installer | Check rows | The step reads Missing, or Partly where the Rollback keeps a table, rows, columns or a setting row |
| Installer | Database | Restore of the backup taken before the step | The way back for steps 1 to 31 and D1, which have no Rollback script (D1 has a Fix and a Test script only): restoring the backup taken before the step, so a backup before every step is required (owner's answer for WF2f) |

Drawn from: System-Manual/03-Deployment-and-Installation.md ("Rolling back a step"), the guards and closing messages of the
Rollback scripts as listed there.

## Browser check

The browser check is the last part of an installation. For a step it is listed in the step's section of Database/README.md
and in System-Manual 03 ("Installing step [n] on a test database"): the pages the step changed are opened in the browser,
signed in as the role they concern. On the development machine the tester runs the packs against a copy of the site and the
database BMMS_Quality (Tests/README.md): the three proofs of the run and the result word (READY, REFUSED, VOID or
the others listed there) say whether it counts. A REFUSED or VOID run is reported and run again once the cause is removed
(CLAUDE.md, step 5). What the tester cannot judge (looks, print, Word, PDF layout) is the owner's check by eye. Whether the
installer at a site does is both (owner's answer for WF2f): a tester run where the tester is installed, and a short manual walk by
role: sign in, Agenda Entry, Dashboard, and one report.

After a step with a new database script the tester's baseline is brought up to date first
(System-Manual/10-Testing-and-Release.md, "Upkeep after a new database step"); until then every tester run is refused as
out of date.

## Decision points

| Decision | Who | Rule | Where it lives |
|---|---|---|---|
| Whether a script may run in this database | Database | Every Fix, Rollback, Check and Test script (except the older ones listed under "The Test scripts") stops, changing nothing, when the selected database is not one it may run in | Guard batch of each script, System-Manual 03 "The database-name guard" |
| Whether a Test script may run | Installer, Database | The installer runs the Test scripts on a test database only; see "The Test scripts" | Guard batch of each Test script, System-Manual 03 "The database-name guard" |
| Whether the step can be installed now | Database | The Fix script stops, changing nothing, when a step it needs is not installed or when a later step has replaced one of its objects and the Fix script is not meant to run over it | Guard batch of the Fix script, run-order table of System-Manual 03 |
| Whether to go on from the test copy to the live database | Installer | Only when every test shows PASS (or SKIPPED) and the Check script reads the step Installed | System-Manual 03, "Safe way to install any step" |
| What is run on the live database | Installer | The Check script, the Fix script and the Check script again, after a backup; no Test script | Database/README.md "what to run where" of the step, System-Manual 03 |
| Whether a step needs its Fix script run again | Installer | A step that reads Partly in the Check script: an older Fix script was run again after it, so run the step again, in number order | Check script (Detail column), System-Manual 03 run-order table |
| In what order the database script and the build go | Installer | Per step: the database script first for most steps, straight after it for some, either order for others | Run-order table of System-Manual 03, Database/README.md |
| Whether a Web.config line must be added | Installer | A line a step adds to Web.config is added to the server's runtime Web.config by hand and the pool is recycled | System-Manual 03 "Web application install" points 4 and 5 |
| Whether the build can go before the database script | Site | No: pages that call procedures the database does not have show an error instead of the feature | The step's section of Database/README.md |
| Whether the step can be rolled back by script | Installer | Steps 33 to 64 have a Rollback script; steps 1 to 31 and D1 have none, and the way back for those is the backup taken before the step; step 32 is reserved and not built | System-Manual 03 "Rolling back a step" |
| Whether a Rollback may run now | Database | A Rollback refuses, changing nothing, while a later step that needs the objects it undoes is installed (several do, a few check only their own step) | Guard batch of each Rollback script, System-Manual 03 |
| What is rolled back first | Installer | The build first, then the Rollback script, in the reverse of the install order (except step 57 and step 50) | System-Manual 03 "Rolling back a step" |
| Whether the browser check counts | Installer, owner | A tester run counts only when it is not REFUSED, VOID or RUNNER FAILED; looks, print, Word and PDF layout are judged by the owner by eye | Tests/README.md, CLAUDE.md step 5 |

## Change record (WF2e4)

- Written: the workflow, which was a stub (gap DA-G-022). Lanes, two diagrams, the browser check section and the decision points are new.
- The Test-script guard is described as behaviour, as the owner's rule says: run the Test scripts on a test database only.
- The workflow links System-Manual 03 and 10 for the detail and does not repeat the run-order table, the guard text or the Rollback table.
- Consistency pass (WF2e4): the diagram node of the live backup said the SQL option name; it now says "a copy-only backup". The
  section names given for System-Manual 03 and 10 were checked and exist.
- Review fixes (WF2e4): the description of what the guards of the Test scripts do was corrected to the behaviour read in the
  scripts (the lanes, "The Test scripts", the decision points, with the rule for the installer kept); the guard statement for all
  scripts now names its exceptions once, in "The Test scripts"; the note on how the step 57 Test script was read was reworded; one diagram label of the guard was shortened to match. The Database lane and the decision row now give the installer's rule and point to "The Test scripts", where the guard behaviour is stated once.

## Change record (WF2f)

- The three open points are closed with the owner's answers: the build reaches the server by a Visual Studio Publish in Release to a folder that is copied to the client's IIS server, with connectionStrings.config deleted from the folder before the copy (the Installer lane and its row in the first table); the way back for steps 1 to 31 and D1 is the backup taken before the step (diagram 2 table, decision points); the browser check at a site is a tester run where the tester is installed and a short manual walk by role (Browser check).
- The Rollback range is 33 to 59 (it said 33 to 57): 27 Rollback scripts, steps 33 to 59 (listed in Database/). Step 32 is reserved and has no Fix, Rollback or Test script. Diagram 2 label and its table row corrected.
- The Installer lane says once that the publish folder's connectionStrings.config is the developer's file and overwrites the server's file unless deleted (pointer to System-Manual 08, O2).
- The To confirm field is empty.

## Drawn from

Documents/System-Manual/03-Deployment-and-Installation.md (the sections named in the header), Documents/System-Manual/10-Testing-and-Release.md
("Upkeep after a new database step", "The tester agent"), Database/BMMS-Check-InstalledSteps.sql, the guard batches of the Fix, Rollback, Check
and Test scripts (steps 52, 56, 57 read; the others as System-Manual 03 lists them), Tests/README.md, CLAUDE.md (steps 2, 5 and 9).

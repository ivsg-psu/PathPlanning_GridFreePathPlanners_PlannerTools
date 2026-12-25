# Work queue: PlannerTools   (updated 2026-12-25)
Next IDs: Q005 · S001 · W008 · D002 · T001 · B001 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 (draft) Any grid-free planner can use the five shared helper functions without installing BoundedAStar.** Done when: a first release holds all five as `fcn_PlannerTools_...`, and one planner repo lists PlannerTools in its `dependencies.json` and runs on it.
- **G2 (draft) Each helper's answers are checked by automated tests that run without BoundedAStar.** Done when: the full test suite passes on a computer where BoundedAStar is not on the MATLAB path.
- **G3 (draft) A new reader finds only PlannerTools here, with none of Templates' example content.** Done when: every file in the report's "Left over from Templates" list is renamed, rewritten or removed.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **The five helpers**: checkReachability, calculatePointToLineDistSquared, polytopesNearLine, countObstaclesInPath and linePolytopeIntersections, today in BoundedAStar, `Functions/ToPlannerHelpers/`.
- **Templates**: the lab's example MATLAB repo (`Errata_MATLAB_Templates`); this repo is a copy of it.
- **MapGen, VGraph, DebugTools**: lab libraries for obstacle maps, visibility graphs, and installing and input checks.
- **The setup report**: `SETUP_PlannerTools.md`, in the Kit's mailbox in the shared Requests folder.

## Priorities
*As of: 2026-12-25 15:07*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The five helpers are in this repo under their new names
*The functions are in BoundedAStar today. The Kit session sends the transfer after this repo's setup report.*
- **Status:** Blocked
- **Goal:** G1
- **What:** Bring the five helpers and their tests from BoundedAStar, renamed `fcn_PlannerTools_<verbNoun>`, with their switches renamed to `MATLABFLAG_PLANNERTOOLS_...`.
- **Why:** Planners other than BoundedAStar's need them without installing all of it.
- **Then:** Sean reviews and merges; the first release follows.
- **Next by:** Kit
- **Next:** Send the transfer request.
- **Sean's part:** Light: answer the questions on libraries and calling style, then merge
- **Duration:** not estimated until the libraries and calling style are chosen
- **Can start:** when the transfer request arrives
- **Waits on:** the Kit's transfer request; Q002 (libraries) and Q003 (calling style)
- **As of:** 2026-12-25 15:07
- **ID:** W001

### #2 linePolytopeIntersections gives the right points for every line, not only the first
*Suspected from reading, not run. It is best settled before the function is copied here.*
- **Status:** Now
- **Goal:** G2
- **What:** The variable `dimod` is not cleared between lines (BoundedAStar, fcn_Visibility_linePolytopeIntersections.m:230-241). A line with fewer crossings than the line before it would return extra, wrong points.
- **Why:** Bounded A* uses this function's crossing points, and the existing test's demo case has only one line, so it cannot show this.
- **How:** Small test: two lines in one call, the first crossing more edges than the second. Each `points` must have as many rows as its `index` has entries.
- **Then:** If the test fails, it becomes a B-item, and BoundedAStar gets a change request.
- **Next by:** Claude
- **Next:** Write and run the small test.
- **Sean's part:** Unattended: nothing
- **Duration:** not estimated
- **Can start:** now
- **As of:** 2026-12-25 15:07
- **ID:** W002

### #3 checkReachability returns the smallest number of steps, as its help says
*Suspected from reading, not run. The existing test skips this output.*
- **Status:** Now
- **Goal:** G2
- **What:** `numSteps` is the loop's counter, and the loop always runs to the end, so it returns the number of points in the map (BoundedAStar, fcn_BoundedAStar_checkReachability.m:205-218). Also, powers of a large graph may overflow, and reachable points would then be marked unreachable (:212-221).
- **Why:** A planner that trusts the step count gets a wrong number with no error.
- **How:** Small tests: four points in a chain, where 1 to 3 must give 2 steps, not 4; and a graph of several hundred connected points plus one isolated point.
- **Then:** If a test fails, it becomes a B-item, and BoundedAStar gets a change request.
- **Next by:** Claude
- **Next:** Write and run the two small tests.
- **Sean's part:** Unattended: nothing
- **Duration:** not estimated
- **Can start:** now
- **As of:** 2026-12-25 15:07
- **ID:** W003

### #4 The helpers' tests run without BoundedAStar
*Read, not run. Two of the five tests need more than the function they test.*
- **Status:** Blocked
- **Goal:** G2
- **What:** The checkReachability test builds its map with four or more BoundedAStar functions, unless a saved data file is present (script_test_fcn_BoundedAStar_checkReachability.m:58-150). Its fast-mode cases test a VGraph function instead of checkReachability (:249-332). All but the calculatePointToLineDistSquared test build their maps with MapGen, and three use VGraph.
- **Why:** Copied as they are, the tests would need the very repo that PlannerTools is meant to replace.
- **How:** Small hand-made maps written into each test, or saved test data; real fast-mode cases.
- **Then:** The full test suite can run before the first release.
- **Next by:** Claude
- **Next:** Rewrite the tests as part of the transfer.
- **Sean's part:** Unattended: nothing
- **Duration:** not estimated
- **Can start:** with the transfer (W001)
- **Waits on:** the transfer (W001)
- **As of:** 2026-12-25 15:07
- **ID:** W004

### #5 Nothing here still describes Templates
*This repo is a fresh copy. The setup report lists every leftover file by what it needs.*
- **Status:** Waiting
- **Goal:** G3
- **What:** Rename, rewrite or remove Templates' example files. Known wrong README lines: it says there is one function pair where there are four (:69), and that the first run needs internet right after saying it does not (:95).
- **Why:** A reader who opens the repo today is told it is the template.
- **How:** From the report's "Left over from Templates" list; the bootstrap block stays as it is.
- **Then:** Sean reviews and merges.
- **Next by:** Sean
- **Next:** Decide with the Kit whether new repos should start from a blank template, then say when to clean this one.
- **Sean's part:** Light: one decision, then a merge
- **Duration:** not estimated
- **Can start:** after that decision
- **Waits on:** the decision by Sean and the Kit
- **As of:** 2026-12-25 15:07
- **ID:** W005

### #6 The helpers' help text matches what they do
*Found by comparing headers with code.*
- **Status:** Blocked
- **Goal:** G1
- **What:** countObstaclesInPath's help offers a `polytopes` input that the code does not accept; given two inputs, the second is taken as the figure number (fcn_BoundedAStar_countObstaclesInPath.m:12, :62, :117-121). calculatePointToLineDistSquared does not describe its second output, `cross_sign` (:1, :22-25, :209).
- **Why:** Someone who follows the help gets an error.
- **Then:** Goes in with the transfer.
- **Next by:** Claude
- **Next:** Correct both headers when the functions arrive.
- **Sean's part:** Unattended: nothing
- **Duration:** not estimated
- **Can start:** with the transfer (W001)
- **Waits on:** the transfer (W001)
- **As of:** 2026-12-25 15:07
- **ID:** W006

### #7 Planner repos can install PlannerTools from a first release
*Follows the transfer and the clean-up.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Release notes and a release request for the first PlannerTools release.
- **Why:** The lab's installer downloads releases, so no planner can depend on PlannerTools before there is one.
- **Then:** Planner repos list PlannerTools in their `dependencies.json`.
- **Next by:** Claude
- **Next:** Prepare the release notes once the full test suite passes.
- **Sean's part:** Light: publish the release on GitHub
- **Duration:** not estimated
- **Can start:** after the transfer is merged
- **Waits on:** the transfer (W001), the tests (W004) and the clean-up (W005)
- **As of:** 2026-12-25 15:07
- **ID:** W007

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q001** Are these the right goals for PlannerTools: G1, any grid-free planner can use the five shared helper functions without installing BoundedAStar; G2, each helper is checked by tests that run without BoundedAStar; G3, none of Templates' example content is left? (A) Yes, all three: the "(draft)" marks come off. (B) Only G1 and G3: the helpers' tests are copied as they are. (C) Other goals: Sean names them.
- **Q002** Which libraries may PlannerTools need? Of the five helpers, three check their inputs with DebugTools, and two draw obstacles with MapGen when asked to plot. (A) None: input checks and obstacle drawing are rewritten with MATLAB's own functions, so a planner that installs PlannerTools gets nothing else with it. (B) MapGen only: the input checks are rewritten, the drawing stays. (C) Both: the code moves nearly unchanged, and every planner that uses PlannerTools installs both.
- **Q003** How should the five helpers take their optional inputs in PlannerTools? Today they are positional, such as `polytopesNearLine(start, finish, polytopes, 12)`; the lab template uses names, such as `FigNum=12`. (A) Names, as in the template: BoundedAStar's calls that pass optional inputs are changed when it moves over; its planners' own calls, as read, pass only required inputs. (B) Positional, unchanged: only the function names change. (C) Both forms accepted: no call breaks, but there is more code to test.
- **Q004** What units do the five helpers use? The code names none, except checkReachability's plot, which labels x and y in km and time in minutes. (A) Any units, as long as all inputs agree: the help says so, and the plot labels lose their units. (B) Meters and seconds: the help and the plot labels say so. (C) Kilometers and minutes: the help says so.

### Tests to run
*T-step ranges and the design file they are in.*
- 

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- 

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*

## Finished (newest first)
- 2026-12-25 Project set up from Claude_BrennanStarterKit (core, matlab).

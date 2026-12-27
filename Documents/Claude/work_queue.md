# Work queue: PlannerTools   (updated 2026-12-26)
Next IDs: Q011 · S001 · W015 · D018 · T003 · B008 · L002 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Any grid-free planner can use the five shared helper functions without installing BoundedAStar.** Done when: a release holds all five as `fcn_PlannerTools_...`, and that release installs from a `dependencies.json` into an empty folder, where all five run. (Reworded 2026-12-26: a goal is checked inside this repo, L001.) **Reached 2026-12-26** (W011).
- **G2 Each helper's answers are checked by automated tests that run without BoundedAStar.** Done when: the full test suite passes on a computer where BoundedAStar is not on the MATLAB path. **Reached 2026-12-26** (the release check, with BoundedAStar not on the path).
- **G3 A new reader finds only PlannerTools here, with none of Templates' example content.** Done when: every file in the setup report's "Left over from Templates" list is renamed, rewritten or removed. **Reached 2026-12-25** (W005).

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **The five functions**: checkReachability, calculatePointToLineDistSquared, polytopesNearLine, countObstaclesInPath and linePolytopeIntersections, moved here from BoundedAStar.
- **The straight planner**: planStraightPath, the sixth function moved here from BoundedAStar. It goes straight from start to finish, through every obstacle in the way.
- **Templates**: the lab's example MATLAB repo (`Errata_MATLAB_Templates`); this repo started as a copy of it.
- **The release check**: a section of the main demo script that installs DebugTools and runs its checks on the whole repo.

## Priorities
*As of: 2026-12-26 23:09*
*One card per topic, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name or Claude. Fields and rules: skill session-handoff, cards.md.*

### #1 The straight planner is in a PlannerTools release
*The function, its test, four bug fixes, and the two outputs Sean asked for (seams, and overlaps per segment) are on the branch claude/2026-12-26-straight-path. What is left is a look at one demo panel, the merge and the release.*
- **Status:** Waiting
- **Goal:** request from BoundedAStar (REQ_BoundedAStar_W032)
- **What:** merge the branch, then publish the release PlannerTools_2026_12_27.
- **Why:** planners can then use the straight planner without installing BoundedAStar.
- **How:** the merge message and the release notes are in the request that Claude posted.
- **Then:** Claude checks the release and adds the Done line to the receipt for the request.
- **Next by:** Sean
- **Next:** look at the changed demo (T002b), then merge.
- **Sean's part:** Light: one look, one merge, one release.
- **Duration:** Claude 5 min, Sean 10 min
- **Can start:** now
- **Waits on:** Sean's merge and release
- **As of:** 2026-12-26 23:09
- **W-items:**
  - T002b (Sean, light): the demo reads well after Sean's three changes (D017)
  - W014 (Sean, light): the straight planner is released here as fcn_PlannerTools_planStraightPath; next: Sean merges and releases

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- (none)

### Tests to run
*T-step ranges and the design file they are in.*
- **T002b Does the demo read well after Sean's three changes?** All lines are solid, lengths are in km, and panel 5 has Sean's wording on its second and third lines (D017).
  1. In MATLAB, with this repo's folder as the current folder and the branch claude/2026-12-26-straight-path checked out, run: `addpath(fullfile(pwd,'Functions'),fullfile(pwd,'DemoScripts')); demoStartPanel = 5; script_demo_PlannerTools_findWayThrough`
  2. Judge panel 5: is the text now easy to understand?
  3. Go back with the left arrow key to panels 4, 3 and 2, and judge: are the solid lines easy to tell apart? Are the labels in panel 4 easy to read?
  4. Press q to close.

  Why Sean: reading and telling lines apart is for a person. Code checked the numbers, the line styles and the axis labels.

## Bugs (open)
*Full B-items are kept here until closed (skill debugging).*
- 

## Rules learned (to place into the kit)
*`L### (<who>, YYYY-MM-DD HH:MM) "<their words>" → proposed layer: global / skill / project`*
- **L001** (Sean, 2026-12-26 01:41) "do not put other repo's work onto work items in this repo. That type of work listing very quickly creates circular logic problems that are very frustrating for Sean to break, where repo A won't close because of repo B, which won't close because of repo C, which won't close because of repo A, etc. Goal G1 should not require another repo's test to verify it's own completion. Goal items need to be self-contained to the repo that they belong to." → proposed layer: global, and skills session-handoff and change-requests. Shared with the Kit (REQ_PlannerTools_W013).

## Item notes
*Longer records of cards, by ID, when a card would grow too long.*
- **B001** linePolytopeIntersections gave a line extra, wrong points when a line before it in the same call had more crossings. Expected one point, got four. Fixed 442b352; test 90001.
- **B002** checkReachability's numSteps was always the number of points in the graph, not the fewest steps. Expected 2, got 4. Fixed 442b352; test 90002.
- **B003** checkReachability gave points that can be reached as not reachable in a large graph, as the count of ways overflowed. Shown on 200 points that all see each other, with a chain of 300 leading away. Fixed 442b352; test 90003. BoundedAStar's saved test graph is not affected.
- **B004** planStraightPath, as it came from BoundedAStar, counted a part of the path inside several overlapping obstacles once for each. Two boxes on the same spot, path of 3: expected 3 inside and 0 outside, got 6 and -3. The cost was right. Fixed on 2026-12-26; test 90004.
- **B005** planStraightPath's cost was NaN when an obstacle with a cost of Inf was near the path but not in its way (Inf times 0). Expected 4, got NaN. Fixed on 2026-12-26; test 90005.
- **B006** planStraightPath took everything nearer than 1e-9 to a side as on the side, whatever the units, so it missed obstacles about 1e-9 across. Fixed on 2026-12-26; test 90006.
- **B007** countObstaclesInPath, with a tolerance, stopped with an error for a map without obstacles, struct([]). Expected 0, 0, 0. Fixed on 2026-12-26; test 90007.
- **How the straight planner was checked (W014):** old and new on 6,000 random paths in six kinds of maps, against a separate calculation and against countObstaclesInPath with a tolerance. The costs agree on all, and so does the number of obstacles gone through. The distances agree except where obstacles overlap (B004). About 2,600 paths touch a side or a corner, and about 400 run on a seam. Two broken copies of the function were caught by the comparison, and six by the test script. The old function was read from BoundedAStar's folder, where the branch claude/2026-12-26-after-release was checked out, not main; its history names bug B027.
- **How the seams and segments were checked (W014):** on 1,500 random paths with many overlaps and 175 seams, at 22,479 places: how many obstacles hold the place, and whether both sides are blocked, found by a separate calculation. All agree. Two broken copies were caught by it, and 11 by the test script, one more by countObstaclesInPath's. The check first found 4 paths where a seam that begins at an obstacle's end left a sliver of 1e-8, marked twice; mended, and test 20007 holds such a path.
- **How the move was checked (W001):** each function against BoundedAStar's original (main, dea1b3f), in fast mode, by position and by name: 2,072 cases, most of them random, and the saved 526-point graph. All the same before the bug fixes. The maps that MapGen makes for BoundedAStar's own tests were not used, as MapGen is not in this repo's approved folders.

## Finished (newest first)
- 2026-12-26 W011 The published release installs from README.md's entry in an empty repo, and its five functions run: 5 of 5 (D012).
- 2026-12-26 W010 The third seam flaw has its own test (countObstaclesInPath, case 20008). Speed: 48 ms with a tolerance for 100 obstacles and a path of 20 points, on PROTOWERPLUS; 0.003 ms without.
- 2026-12-26 W013 Sean's rule on self-contained goals and cards (L001) sent to the Kit as REQ_PlannerTools_W013. Closed on sending: nothing here waits for an answer.
- 2026-12-26 W012 Withdrawn: a home for the demo helpers is Templates' own work (L001).
- 2026-12-26 W009 The demo is no longer a draft. T001 passed: "Sean reviewed demo and it passes" (Sean, 01:41).
- 2026-12-26 W007 First release published: PlannerTools_2026_12_26 (main at b7831a5). Receipt for REQ__Kit_W118 says Done.
- 2026-12-26 W008 countObstaclesInPath takes a tolerance: going along an edge counts as around, and seams are counted apart (D010, D011). The rule: Documents/Documentation_PlannerTools_seamCount.md.
- 2026-12-25 W005 Nothing here still describes Templates: 7 files renamed, 3 rewritten, 29 removed (`dependencies.json` stays `[]`).
- 2026-12-25 W006 The help text of the five functions matches what they do (f63dc63).
- 2026-12-25 W004 The five functions' tests need no other library (f63dc63).
- 2026-12-25 W003 checkReachability returns the fewest steps, and no longer overflows (442b352).
- 2026-12-25 W002 linePolytopeIntersections gives the right points for every line (442b352).
- 2026-12-25 W001 The five functions are here under their new names (f63dc63). Asked for in REQ__Kit_W118.
- 2026-12-25 Project set up from Claude_BrennanStarterKit (core, matlab).

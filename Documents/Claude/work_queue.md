# Work queue: PlannerTools   (updated 2026-12-26)
Next IDs: Q009 · S001 · W014 · D012 · T002 · B004 · L002 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Any grid-free planner can use the five shared helper functions without installing BoundedAStar.** Done when: a release holds all five as `fcn_PlannerTools_...`, and that release installs from a `dependencies.json` into an empty folder, where all five run. (Reworded 2026-12-26: a goal is checked inside this repo, L001.)
- **G2 Each helper's answers are checked by automated tests that run without BoundedAStar.** Done when: the full test suite passes on a computer where BoundedAStar is not on the MATLAB path.
- **G3 A new reader finds only PlannerTools here, with none of Templates' example content.** Done when: every file in the setup report's "Left over from Templates" list is renamed, rewritten or removed.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **The five functions**: checkReachability, calculatePointToLineDistSquared, polytopesNearLine, countObstaclesInPath and linePolytopeIntersections, moved here from BoundedAStar.
- **Templates**: the lab's example MATLAB repo (`Errata_MATLAB_Templates`); this repo started as a copy of it.
- **The release check**: a section of the main demo script that installs DebugTools and runs its checks on the whole repo.

## Priorities
*As of: 2026-12-26 01:41*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 The tolerance count has a test for its third flaw, and a known speed
*Three flaws were found with random maps and fixed. Two have a hand-worked test. The third, two seams joined into one around a turn, was only checked with the random maps.*
- **Status:** Now
- **Goal:** G2
- **What:** A small hand-worked map for the third flaw in countObstaclesInPath's test script, and a timing of the count with a tolerance on a map of about 100 obstacles.
- **Why:** Without the test, a later change could bring the flaw back unseen. The speed with a tolerance has never been measured.
- **How:** Shrink random map 83 of set 3 (in the project's scratch folder) to the fewest obstacles that show it.
- **Then:** Goes into the next release.
- **Next by:** Claude
- **Next:** Write the test, and see it fail on the code without that fix.
- **Sean's part:** Unattended: nothing
- **Duration:** not estimated
- **Can start:** now
- **As of:** 2026-12-26 01:17
- **ID:** W010

### #2 The published release installs, and its five functions run
*The release is out. The dependencies.json entry that README.md gives to users has never been tried.*
- **Status:** Now
- **Goal:** G1
- **What:** In an empty scratch folder, install the release with the lab's installer from that entry, then call each of the five functions once, with only the installed copy on the MATLAB path.
- **Why:** It is the last check of goal G1. If the entry or the release is wrong, every user meets it first.
- **Then:** Passes: the card and G1 close. Fails: a B-item here.
- **Next by:** Sean
- **Next:** Answer Q008, the download.
- **Sean's part:** Light: one yes or no
- **Duration:** not estimated
- **Can start:** after the answer
- **As of:** 2026-12-26 01:41
- **ID:** W011

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q008** May Claude download two releases into a scratch folder, to check that PlannerTools installs (W011)? They are PlannerTools_2026_12_26 and the newest DebugTools (10.8 MB unpacked), which the installer always fetches first. Both come from the lab's GitHub; the folder is Claude's own, outside every repo. (A) Yes: the check runs, and G1 can close. (B) No: W011 and G1 close on the release alone, with the install noted as not tried.

### Tests to run
*T-step ranges and the design file they are in.*
- (none)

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
- **How the move was checked (W001):** each function against BoundedAStar's original (main, dea1b3f), in fast mode, by position and by name: 2,072 cases, most of them random, and the saved 526-point graph. All the same before the bug fixes. The maps that MapGen makes for BoundedAStar's own tests were not used, as MapGen is not in this repo's approved folders.

## Finished (newest first)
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

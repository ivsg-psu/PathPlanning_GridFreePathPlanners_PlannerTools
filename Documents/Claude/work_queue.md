# Work queue: PlannerTools   (updated 2026-12-25)
Next IDs: Q006 · S001 · W009 · D007 · T001 · B004 · L001 · R001
<!-- Kit v0.9. The kit's startup hook shows Claude this file from the top down to the Item notes, Finished or Done section, each line cut at about 260 characters: keep the important parts near the top, and every card shown (the start-up text ends with "cut for length" when it is not; long sections go below Item notes). The priorities are cards: skill session-handoff and its cards.md (template, fields, rules; Kit W084). Claude updates the ID ledger in the same edit that assigns an ID. -->

## Goals
*Two to five goals: what will be true, for whom, and what shows it is reached. Every card names one. Claude drafts them marked (draft); the user confirms.*
- **G1 Any grid-free planner can use the five shared helper functions without installing BoundedAStar.** Done when: a first release holds all five as `fcn_PlannerTools_...`, and one planner repo lists PlannerTools in its `dependencies.json` and runs on it.
- **G2 Each helper's answers are checked by automated tests that run without BoundedAStar.** Done when: the full test suite passes on a computer where BoundedAStar is not on the MATLAB path.
- **G3 A new reader finds only PlannerTools here, with none of Templates' example content.** Done when: every file in the setup report's "Left over from Templates" list is renamed, rewritten or removed.

## Names
*Names a cold reader (who knows the user's projects but not this session) would not know.*
- **The five functions**: checkReachability, calculatePointToLineDistSquared, polytopesNearLine, countObstaclesInPath and linePolytopeIntersections, moved here from BoundedAStar.
- **Templates**: the lab's example MATLAB repo (`Errata_MATLAB_Templates`); this repo started as a copy of it.
- **The release check**: a section of the main demo script that installs DebugTools and runs its checks on the whole repo.

## Priorities
*As of: 2026-12-25 23:11*
*One card per open W- or T-item, ranked in the user's order (#1 first). Status is Now, Waiting, Paused, Blocked or Someday; Next by is the user's first name, Claude, or a repo. Fields and rules: skill session-handoff, cards.md.*

### #1 Planner repos can install PlannerTools from a first release
*The five functions, their tests, a draft demo and the README are done on the branch claude/2026-12-25-kit-add. Nothing is on main yet.*
- **Status:** Now
- **Goal:** G1
- **What:** Merge the branch, run the release check, then publish the first release. The merge message and draft release notes are in Claude's last message, and in the project's commits folder.
- **Why:** The lab's installer downloads releases, so no planner can depend on PlannerTools before there is one.
- **Then:** The Kit tells BoundedAStar, which can then switch to these functions. README.md, "Moving from BoundedAStar", says which answers change.
- **Next by:** Sean
- **Next:** Review and merge the branch; say whether the release check may download DebugTools.
- **Sean's part:** Light: one merge, one yes or no, one release on GitHub
- **Duration:** not estimated
- **Can start:** now
- **As of:** 2026-12-25 23:11
- **ID:** W007

### #2 "Around" and "through" mean what a reader expects in countObstaclesInPath
*Found while writing the demo. The behavior was kept as it was in BoundedAStar, and is described in the help.*
- **Status:** Waiting
- **Goal:** G1
- **What:** Going along one edge of an obstacle, from corner to corner, counts as going through it. A start point given twice counts as one "around".
- **Why:** The shortest ways often follow an edge, so they are counted as going through obstacles they never enter.
- **Then:** If Sean wants it changed: a test, the change, and a note for BoundedAStar.
- **Next by:** Sean
- **Next:** Answer Q005.
- **Sean's part:** Light: one answer
- **Duration:** not estimated
- **Can start:** after the answer
- **Waits on:** Q005
- **As of:** 2026-12-25 23:11
- **ID:** W008

## Waiting on the user
*Only what is still undecided or untested; answered items come off as soon as they are read. A BUG answer closes the test and the fix becomes a card.*
### Questions
*Self-contained: files, items, options (recommended first), what each leads to.*
- **Q004** What units do the five functions use? The old code named none, except checkReachability's plot, which labeled x and y in km and time in minutes. (A) Any units, as long as all inputs agree: the help says so, and the plot labels name none. (B) Meters and seconds: the help and the plot labels say so. (C) Kilometers and minutes: the help says so. *Built as A, Claude's default.*
- **Q005** In countObstaclesInPath, should going along an obstacle's edge, from one corner to the next, count as going "through" it? (A) Keep it as it is, as in BoundedAStar: the help and the demo say so, and studies made with it still compare. (B) Count it as "around": needs the obstacles as a new input, and changes the counts of older studies.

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
- **B001** linePolytopeIntersections gave a line extra, wrong points when a line before it in the same call had more crossings. Expected one point, got four. Fixed 442b352; test 90001.
- **B002** checkReachability's numSteps was always the number of points in the graph, not the fewest steps. Expected 2, got 4. Fixed 442b352; test 90002.
- **B003** checkReachability gave points that can be reached as not reachable in a large graph, as the count of ways overflowed. Shown on 200 points that all see each other, with a chain of 300 leading away. Fixed 442b352; test 90003. BoundedAStar's saved test graph is not affected.
- **How the move was checked (W001):** each function against BoundedAStar's original (main, dea1b3f), in fast mode, by position and by name: 2,072 cases, most of them random, and the saved 526-point graph. All the same before the bug fixes. The maps that MapGen makes for BoundedAStar's own tests were not used, as MapGen is not in this repo's approved folders.

## Finished (newest first)
- 2026-12-25 W005 Nothing here still describes Templates: 7 files renamed, 3 rewritten, 29 removed (`dependencies.json` stays `[]`).
- 2026-12-25 W006 The help text of the five functions matches what they do (f63dc63).
- 2026-12-25 W004 The five functions' tests need no other library (f63dc63).
- 2026-12-25 W003 checkReachability returns the fewest steps, and no longer overflows (442b352).
- 2026-12-25 W002 linePolytopeIntersections gives the right points for every line (442b352).
- 2026-12-25 W001 The five functions are here under their new names (f63dc63). Asked for in REQ__Kit_W118.
- 2026-12-25 Project set up from Claude_BrennanStarterKit (core, matlab).

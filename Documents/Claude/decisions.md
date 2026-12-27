# Decisions: PlannerTools
<!-- Kit v0.9. Append-only: add entries at the bottom; never edit an old one. To change a decision, add a new entry that says "supersedes D###". Decisions in the words of the person who made them. -->

## Entry format

```
## D### · YYYY-MM-DD HH:MM ET · <who decided>
<What was decided.>  ← <Q-ID or S-ID it answers, if any>
Why: <reason>
Affects: <W-IDs, files, skills>
```

---

## D001 · 2026-12-25 · Sean Brennan (sbrennan@psu.edu)
Set up this repo from Claude_BrennanStarterKit with profiles core, matlab.
Why: uniform behavior across projects.
Affects: CLAUDE.md, .claude/, Documents/Claude/.

*D002 to D006: Sean's answers were clicked in the Kit's chat on 2026-12-25, about 3:13 PM, and relayed here by the Kit's session. The letters are Sean's; the wording is Claude's.*

## D002 · 2026-12-25 about 15:13 ET · Sean Brennan, relayed by the Kit
The three goals are right: G1 (planners can use the functions without BoundedAStar), G2 (tests that run without BoundedAStar), G3 (nothing of Templates' examples left).  ← Q001 A
Why: not given.
Affects: work_queue.md, Goals.

## D003 · 2026-12-25 about 15:13 ET · Sean Brennan, relayed by the Kit
PlannerTools needs no other library. Input checks and obstacle drawing use MATLAB's own functions; `dependencies.json` stays `[]`.  ← Q002 A
Why: a planner that installs PlannerTools gets nothing else with it (from the option's text).
Affects: W001, W004; all functions and tests.

## D004 · 2026-12-25 about 15:13 ET · Sean Brennan, relayed by the Kit
The five functions take their optional inputs both by position, in BoundedAStar's order, and by name.  ← Q003 C
Why: no call breaks (from the option's text). Giving one input both ways is an error (Claude's choice, after the kit's rule KIT-D031).
Affects: W001; the five functions and their tests.

## D005 · 2026-12-25 about 15:13 ET · Sean Brennan, relayed by the Kit
The 29 files under "Remove" in the setup report may be taken out with `git rm`, on the claude/ branch only.
Why: they are examples of the Templates repo, which keeps them.
Affects: W005.

## D006 · 2026-12-25 about 15:13 ET · Sean Brennan, relayed by the Kit
"Never open: none" is confirmed for this repo.
Why: the setup report asked, as the line credited Sean with it before Sean had been asked.
Affects: CLAUDE.md, Never open.

*D007 and D008: clicked in the Kit's chat on 2026-12-25, about 11:15 PM, and relayed here by the Kit's session.*

## D007 · 2026-12-25 about 23:15 ET · Sean Brennan, relayed by the Kit
The five functions take any units, as long as all inputs agree. The plot labels name none.  ← Q004 A
Why: not given.
Affects: the help of the five functions; README.md, "Units".

## D008 · 2026-12-25 about 23:15 ET · Sean Brennan, relayed by the Kit
The release check may be run: the installer may download the latest DebugTools release, and nothing else, into `Utilities/` (not committed). `dependencies.json` stays `[]`.
Why: the check needs DebugTools.
Affects: W007.

## D009 · 2026-12-25 between 23:37 and 23:40 ET · Sean Brennan (clicked in this repo's chat)
"Yes, DebugTools only": the installer may download DebugTools; if DebugTools needed other libraries, Claude stops and asks again.  ← Q006. Confirms D008.
Why: this repo's rules ask for a download's yes in this chat.
Affects: W007. Downloaded: DebugTools_2026_12_24, which needs no other library.

## D010 · 2026-12-25 about 23:15 and 23:42 ET · Sean Brennan, relayed by the Kit in Sean's words
countObstaclesInPath gets an edge tolerance and a third count, "on a seam", before the first release.  ← Q005 B
About 23:15, on counting an edge as around: "B, assuming a user can specify a small distance away from an edge - like a tolerance, say 0.01 meters - to emphasize that the path is adjacent to but not on obstacle." On why edges counted as through: "where two objects are joined along a common edge - there's no "gap" wherein one can move away from an edge in one direction and be clear of an obstacle ... there may be a need for a third type of classification ... "on a seam"."
23:42, on when: "let's fix this now ... rather than releasing with known issues."
Why: see the quotes.
Affects: W008; Documents/Documentation_PlannerTools_seamCount.md, which holds the rule.

## D011 · 2026-12-25 between 23:45 and 23:59 ET · Sean Brennan (clicked in this repo's chat)
"Every narrow spot" is on a seam: also where the path goes between two obstacles nearer than the tolerance to each other, one on its left and one on its right, whichever way it runs.  ← Q007 A
Why: a path along the edges of two squares that touch at a corner goes through a gap of zero width, though one side is free at every place.
Affects: W008; the design file, section 2.

## D012 · 2026-12-26 01:45 ET · Sean Brennan
"Yes, try the install": Claude may download PlannerTools_2026_12_26 and the newest DebugTools into a scratch folder, to check that the release installs.  ← Q008 A
Why: it is the last check of goal G1.
Affects: W011. Downloaded: those two releases and nothing else.

## D013 · 2026-12-26 21:52 ET · Sean Brennan, relayed by the Kit in Sean's words
"Q353: start both": PlannerTools takes BoundedAStar's straight planner, with its test, and prepares a release. (Q353 is the Kit's question; the other half is VGraph's.)
Why: not given. It confirms the move that BoundedAStar's request asks to be confirmed; it approves no merge, release or download.
Affects: W014. The name fcn_PlannerTools_planStraightPath is the request's proposal.

*D014 and D015: clicked in the Kit's chat on 2026-12-26, after 10:18 PM, and relayed here by the Kit's session.*

## D014 · 2026-12-26 between 22:18 and 22:27 ET · Sean Brennan, relayed by the Kit
"B Yes, count the seams": planStraightPath gets an optional tolerance and a fifth output with the number of seams, before this release. The other outputs and the cost stay as they are.  ← Q009 B
Why: not given.
Affects: W014; countObstaclesInPath, which gives where the seams are (a fourth output, Claude's choice, so that the rule for seams stays in one function).

## D015 · 2026-12-26 between 22:18 and 22:27 ET · Sean Brennan, relayed by the Kit in Sean's words
"A, but this suggests a need to expose the overlap as an output variable that user can ingest that flags, per segment, how many objects were overlapping within that segment."  ← Q010 A
The layout is Claude's, after the Kit's reading of "segment": the path is cut wherever it goes into or out of a polytope, or onto or off a seam. The sixth output, segments, has a row [from to numPolytopes isOnSeam] for each piece.
Why: overlaps count once in the distances, so a caller needs another way to see them.
Affects: W014.

## D016 · 2026-12-26 22:32 ET · Sean Brennan, relayed by the Kit in Sean's words
"This interpretation was exactly right": on "per segment" in D015, the path is cut wherever it enters or leaves an obstacle, one row per piece, with where it starts, where it ends, and how many obstacles cover it.
Why: confirms the Kit's reading, which was built.
Affects: W014; no change.

## D017 · 2026-12-26 23:02 ET · Sean Brennan, relayed by the Kit in Sean's words
On the demo (T002): "* Avoid dotted lines in demos * Add km as units on x and y (see next bullet on why) * Reword 2nd title because the 6.1 without units threw off Sean's comprehension: "Going straight hits 3 obstacles: 6.1km distance inside, 3.9km outside. If in-obstacle distance weighting factor is 1.5x, then the total distance cost in 10km travel becomes 13.1km weighted" Add a 3rd line if needed."
Why: see the quote. The km belong to the demo's example map only; the functions stay free of units (D007).
Affects: W014, T002b; DemoScripts/script_demo_PlannerTools_findWayThrough.m, its explanation, and the image of its last panel.

## D018 · 2026-12-26 between 23:12 and 23:16 ET · Sean Brennan, relayed by the Kit
The line from start to finish is solid in the plots of polytopesNearLine and linePolytopeIntersections too, before this merge.  ← Q011 A
Why: "Avoid dotted lines in demos" (D017). The demo does not show these plots, but the DEMO cases of the two test scripts do.
Affects: W014; the two functions. No result changes.

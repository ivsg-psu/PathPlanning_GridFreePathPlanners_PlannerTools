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

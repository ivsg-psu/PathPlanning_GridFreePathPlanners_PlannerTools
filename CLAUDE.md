# PlannerTools   (project code PTOOL)
<!-- Kit v0.9 (DRAFT), roles per KIT-D029. Made from Claude_BrennanStarterKit profiles: core, matlab on 2026-12-25. Fill in every <...>; delete sections that don't apply. Keep under ~100 lines: this file loads in every session in this repo. -->

**Owner: Sean Brennan (sbrennan@psu.edu)**   <!-- The repo owner (KIT-D029): reviews and merges into main (in branch mode Claude makes its own claude/ branches, KIT-D053; in owner-commits mode the owner makes them), approves exceptions, deletions and copies between repos. Skills say "the repo owner" and mean this person. -->

**Session marker: 🩼 PlannerTools**   <!-- One icon per project, from the list in the kit README; no two projects share one (KIT-D022). Every message starts with it, then the time. A second session on this project at the same time adds its role: 🩼 PlannerTools·UI. -->

**This file and `Documents/Claude/` are this project's rules and record.** Nothing else holds project rules (no copies in a Claude app project, no stray how-we-work files). If another document disagrees with this one, say so to the user.

## Never open   <!-- KIT-D042. Files and folders Claude must never read, search, copy or check, even when asked indirectly. Each line here ALSO gets deny rules in .claude/settings.json, so Claude Code enforces it: "Read(/<path>)", "Edit(/<path>)" and "Bash(*<distinctive part of the name>*)" (a single leading / means "from the repo root"; use /<folder>/** for a whole folder). Never "//C:/...": with the colon it matches nothing (sandbox test 2026-12-07). The Read rule stops Claude's file tools and cat; only the Bash rule stops Windows type and Get-Content; the rule in the global CLAUDE.md covers everything else (scripts, MATLAB, wildcard names). Delete this section only if the repo has no such files. -->
- (none: Sean Brennan, 2026-12-25)

## Git
- GitHub: ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools
- **Git mode: branch mode**   <!-- "branch mode" (default: Claude commits and pushes only claude/… branches; the repo owner merges into main) or "owner commits" (opt-out: Claude never commits). The two modes differ in .claude/settings.json. To switch modes, the repo owner runs the kit's update_repo_kit.ps1 -GitMode branch (or owner): it changes this line and the settings together, keeping the repo's own rules. Details: skill git-workflow. -->
- File sizes: under 20 MB may be committed; over 20 MB goes to `LargeData/` (never committed) unless the repo owner approves an exception, recorded in `Documents/Claude/style_exceptions.md` (KIT-D030). (GitHub warns at 50 MB and refuses 100 MB.) No `LargeData/` folder yet.

## Purpose
Helper functions that two or more grid-free path planners share, so that a planner can use them without installing all of BoundedAStar: `checkReachability`, `calculatePointToLineDistSquared`, `polytopesNearLine` (calls the one before it), `countObstaclesInPath`, `linePolytopeIntersections` and `planStraightPath` (also calls `polytopesNearLine`), each named `fcn_PlannerTools_<name>`. (from README.md; D002, D013)

**State (2026-12-26): five functions released as PlannerTools_2026_12_26;** the sixth, `planStraightPath`, is ready for the next release (W014). All were moved here from BoundedAStar, with bugs fixed.

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_PlannerTools`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_PlannerTools_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
- Demo: run `script_demo_PlannerTools` from the repo root. It sets the path and two environment flags, then opens the demo menu. (from script_demo_PlannerTools.m, fcn_INTERNAL_setupWorkspace and "The demo menu")
- One test: run the demo once, then `script_test_fcn_PlannerTools_<name>`. No library is needed.
- Release check, which is also the full test suite: the section "Check if repo is ready for release", switched off by `if 1==0`. It downloads DebugTools first, which needs Sean's yes. Passed 2026-12-26 with DebugTools_2026_12_24: 227 of 227 test sections. (from script_demo_PlannerTools.m, that section)
- Under `matlab -batch` the menu is skipped, unless `MATLABFLAG_PLANNERTOOLS_DEMO_MENU_RESPONSES` holds the answers, such as `1|q`. (from script_demo_PlannerTools.m, "The demo menu")

## Layout (only what differs from the profile's standard)
- `DemoScripts/`: one demo, run from the demo script's menu. (from script_demo_PlannerTools.m, `demoList`)
- `Functions/`: the six planner functions, and the three functions behind the demos, copied from Templates: `demoPanels`, `demoMenu`, `demoIcon`. Each has its test beside it. (from the folder)
- `Data/`: only its README. `Utilities/` (git-ignored) exists only where the release check has run: `dependencies.json` is `[]`, so the demo installs nothing. (from the folder; script_demo_PlannerTools.m, "Install dependencies")

## Single sources ("one list in one place")
- Dependencies: `dependencies.json`. (from script_demo_PlannerTools.m, "Settings for this repo (EDIT HERE)")
- Short name, MATLAB release, folders on the path: "Settings for this repo (EDIT HERE)". (from script_demo_PlannerTools.m, that section)
- Demos in the menu: `demoList`, marked EDIT HERE. (from script_demo_PlannerTools.m, "The demo menu")
- What changed from BoundedAStar's functions: README.md, "Moving from BoundedAStar".   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units: any, as long as all inputs of a call agree. (D007; README.md, "Units")
- Calls: the six planner functions take optional inputs by position, in BoundedAStar's order, and by name; both for one input is an error; `FigNum=-1` is fast mode. The three demo helpers take names only. (D004; README.md, "Calling Convention")
- No other library: input checks and plots use MATLAB's own functions, each input error with its own ID, and tests make their own maps. (D003)

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- BoundedAStar: where the six functions came from; it uses this repo's releases. Read only from here. (from README.md, "Moving from BoundedAStar"; CLAUDE.local.md)
- Templates (`ivsg-psu/Errata_MATLAB_Templates`): this repo was copied from it, at template release v1.10. Newer template versions, and the rules for demos, come from there. (from script_demo_PlannerTools.m, header)
- VGraph: makes the inputs `vgraph`, `D` and `di` that two of the functions take. Never called from here, so that VGraph may use PlannerTools later without a loop. (from README.md, "Dependencies"; the Kit's request W118)

## Glossary
- Polytope: an obstacle, as a struct with the fields vertices, xv, yv, distances, mean, area and max_radius. `planStraightPath` also needs cost: how much harder it is to cross than free space (0.2 is 20 percent). (from fcn_PlannerTools_polytopesNearLine.m and fcn_PlannerTools_planStraightPath.m, INPUTS)
- Visibility graph (vgraph): an N x N matrix with 1 at (i,j) when point j can be seen from point i. (from fcn_PlannerTools_checkReachability.m, INPUTS)
- Reachability graph (rgraph): the same shape, true when j can be reached from i in any number of steps. (from fcn_PlannerTools_checkReachability.m, OUTPUTS)
- Point row: `[x y pointID obstacleID isEnd]`; the start point has obstacle ID -1. (from fcn_PlannerTools_countObstaclesInPath.m, INPUTS)

## Gotchas
- **The IVSG BOOTSTRAP block names `Errata_MATLAB_Templates` on purpose:** it is copied verbatim. Leave the block alone. (from script_demo_PlannerTools.m, that block's first lines)
- **`countObstaclesInPath` counts in two ways:** with a tolerance, by where the path runs (around, through, on a seam); without one, by the obstacle numbers alone, as BoundedAStar did, where going along an edge counts as through. `planStraightPath` follows the first way: only the inside counts. The rule has one home: `Documents/Documentation_PlannerTools_seamCount.md`. (D010, D011)
- **Running the menu writes a file:** `Data/answersSoFar_PlannerTools_demo.mat`, git-ignored. (from script_demo_PlannerTools.m, "The demo menu"; fcn_PlannerTools_demoMenu.m:654)
- **The release check changes a tracked file:** it installs DebugTools into `Utilities/` and copies the newest installer over `Installer/fcn_DebugTools_autoInstallRepos.m`. (from script_demo_PlannerTools.m, "Check if repo is ready for release"; Installer/fcn_DebugTools_autoInstallRepos.m:919-920, :1625)
- `fcn_INTERNAL_clearUtilitiesFromPathAndFolders` deletes `Utilities/`; it is switched off by `if 1==0`. (from script_demo_PlannerTools.m, "START OF STANDARD INSTALLER CODE" and that function)
- The menu's test script writes to the Windows temp folder, not the repo. (from script_test_fcn_PlannerTools_demoMenu.m:575)
- **The release check runs every `%%` section of a test script by itself:** a section must make its own inputs, never use a variable from an earlier section. (from DebugTools' fcn_DebugTools_testRepoForRelease.m:591-592)

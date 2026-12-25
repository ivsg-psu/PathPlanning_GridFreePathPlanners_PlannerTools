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
Helper functions that two or more grid-free path planners share, so that a planner can use them without installing all of BoundedAStar. Planned: `checkReachability`, `calculatePointToLineDistSquared`, `polytopesNearLine` (calls the one before it), `countObstaclesInPath` and `linePolytopeIntersections`, each named `fcn_PlannerTools_<verbNoun>`. (from the Kit session's setup message, 2026-12-25)

**State (2026-12-25): the content is still Templates' example content.** The README, demos, functions, pictures and documents are those of the Templates repo, release v1.10 (from script_demo_Templates.m:12). None of the five helpers is here yet; they are in BoundedAStar, `Functions/ToPlannerHelpers/`.

## Start here
- State: `Documents/Claude/handoff.md`, `work_queue.md`, `decisions.md` (the kit's start-up hook, installed on each computer, shows Claude the top of the handoff and the open work at session start).
- Paths on this computer (where this repo is, Claude's work folder `Project_PlannerTools`, git, MATLAB version): `CLAUDE.local.md`, one per computer, not committed. If it is missing, ask the user and create it from the kit's template.
- Design and reference docs: `Documents/Documentation_PlannerTools_<topic>.md`.
- Using the Claude app instead of Claude Code: paste `Documents/Claude/claude_app_project_instructions.md` into the app project's instructions.

## Commands
None of these was run during setup. All of them still run Templates' examples.
- Demo: run `script_demo_Templates` from the repo root. It sets the path and two environment flags, then opens the demo menu. (from script_demo_Templates.m:161, :230-248)
- One test: run the demo once, then `script_test_fcn_Templates_<name>`. (from README.md, "General Usage")
- Full test suite: the section "Check if repo is ready for release", switched off by `if 1==0`. It downloads DebugTools first. (from script_demo_Templates.m:175-182)
- Under `matlab -batch` the menu is skipped, unless `MATLABFLAG_TEMPLATES_DEMO_MENU_RESPONSES` holds the answers. (from script_demo_Templates.m:236-238)

## Layout (only what differs from the profile's standard)
- `DemoScripts/`: seven example demos, run from the demo script's menu. (from script_demo_Templates.m:220-228)
- `Functions/`: Templates' one example function, and the three functions behind the demos: `demoPanels`, `demoMenu`, `demoIcon`. Each has its test beside it. (from the folder)
- `Data/`: only its README. No `Utilities/` folder: `dependencies.json` is `[]`, so the demo installs nothing. (from the folder; script_demo_Templates.m:397-398)

## Single sources ("one list in one place")
- Dependencies: `dependencies.json`. (from script_demo_Templates.m:119-121)
- Short name, MATLAB release, folders on the path: "Settings for this repo (EDIT HERE)". (from script_demo_Templates.m:94-117)
- Demos in the menu: `demoList`, marked EDIT HERE. (from script_demo_Templates.m:218-228)   <!-- Other files point to the list instead of copying it (example: "what never goes to the student repo: README.md, 'What stays in this repo'"). -->

## Conventions for this repo
- Units and axes: UNCONFIRMED, waiting on Sean (Q004). The example function names no units (from fcn_Templates_calculatePathLength.m:17, :236-237). Of the five helpers, only `checkReachability` names any, on its plot: x and y in km, t in min (from BoundedAStar fcn_BoundedAStar_checkReachability.m:293-295).
- Calls: required inputs in order, then Name=Value options, with `FigNum` last; `FigNum=-1` is fast mode (from README.md, "Calling Convention"). The five helpers still take positional optional inputs; which style they get here is waiting on Sean (Q003).
- Input checks use MATLAB's own functions, each error with its own ID, so no library is needed (from fcn_Templates_calculatePathLength.m:143-158).

## Related repos
- Change requests to any repo go to the shared folder `%USERPROFILE%\Desktop\Claude\Requests\<that repo>\`, never into that repo (skill `change-requests`, KIT-D052).   <!-- kit line: update_repo_kit.ps1 keeps it current -->
- BoundedAStar: source of the five helpers, and the repo whose planners call them today. Read only from here. (from the Kit session's setup message; CLAUDE.local.md; BoundedAStar Functions/ToPlannerHelpers/README.md)
- Templates (`ivsg-psu/Errata_MATLAB_Templates`): this repo was copied from it; newer template versions come from there. (from README.md, "Updating an existing repo")
- MapGenClassLibrary: `polytopesNearLine` and `linePolytopeIntersections` call `fcn_MapGen_plotPolytopes` when they plot. Not listed in `dependencies.json`; waiting on Sean (Q002). (from BoundedAStar fcn_BoundedAStar_polytopesNearLine.m:189; fcn_Visibility_linePolytopeIntersections.m:266)
- DebugTools: three of the five helpers check inputs with it. (from BoundedAStar fcn_BoundedAStar_polytopesNearLine.m:120; fcn_BoundedAStar_countObstaclesInPath.m:109; fcn_Visibility_linePolytopeIntersections.m:153)
- VGraph: used by three of the five helpers' tests, not by the helpers. (from BoundedAStar script_test_fcn_BoundedAStar_countObstaclesInPath.m:90; script_test_fcn_BoundedAStar_checkReachability.m:249; script_test_fcn_Visibility_linePolytopeIntersections.m:73)

## Glossary
- Polytope: an obstacle, as a struct with the fields vertices, xv, yv, distances, mean, area and max_radius. (from BoundedAStar fcn_Visibility_linePolytopeIntersections.m:41-50)
- Visibility graph (vgraph): an n-by-n matrix with 1 at (i,j) when point j is visible from point i. (from BoundedAStar fcn_BoundedAStar_checkReachability.m:15-18)
- Reachability graph (rgraph): the same shape, with 1 when j can be reached from i in n or fewer steps. (from BoundedAStar fcn_BoundedAStar_checkReachability.m:42-45)
- Point row: `[x y point_id obs_id beg_end]`; the start point has obstacle ID -1. (from BoundedAStar fcn_BoundedAStar_polytopesNearLine.m:14-21; fcn_BoundedAStar_countObstaclesInPath.m:140-141)

## Gotchas
- **Renaming Templates to PlannerTools is not a blind replace:** the IVSG BOOTSTRAP block is copied verbatim and names `Errata_MATLAB_Templates` as its source. Leave the block alone. (from script_demo_Templates.m:263-267)
- **Running the menu writes a file:** `Data/answersSoFar_Templates_demo.mat`, git-ignored. (from script_demo_Templates.m:241; fcn_Templates_demoMenu.m:651)
- **The release check changes a tracked file:** it installs DebugTools into `Utilities/` and copies the newest installer over `Installer/fcn_DebugTools_autoInstallRepos.m`. Once `dependencies.json` lists a library, a demo run that downloads a new DebugTools does the same. (from script_demo_Templates.m:177; Installer/fcn_DebugTools_autoInstallRepos.m:919-920, :1625)
- `fcn_INTERNAL_clearUtilitiesFromPathAndFolders` deletes `Utilities/`; it is switched off by `if 1==0`. (from script_demo_Templates.m:150-152, :290)
- The menu's test script writes to the Windows temp folder, not the repo. (from script_test_fcn_Templates_demoMenu.m:572)
- `fcn_DebugTools_testRepoForRelease` is not on this computer's copy of the repo: not read.

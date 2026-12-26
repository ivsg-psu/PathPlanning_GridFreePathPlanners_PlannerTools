# PathPlanning_GridFreePathPlanners_PlannerTools

<!--
The following template is based on:
Best-README-Template
Search for this, and you will find!
-->
<!-- PROJECT LOGO -->
<br />
<p align="center">

  <h2 align="center"> PathPlanning_GridFreePathPlanners_PlannerTools
  </h2>

  <p align="center">
    Small functions that grid-free path planners share: which obstacles are near a line, where a line crosses them, and which points can be reached.
    <br />
    <br />
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools/tree/main/Documents">View Documents</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools/issues">Report Bug</a>
    ·
    <a href="https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools/issues">Request Feature</a>
  </p>
</p>

IVSG template: README v1.1 (2026-12-12)

***

<!-- TABLE OF CONTENTS -->
<details open="open">
  <summary><h2 style="display: inline-block">Table of Contents</h2></summary>
  <ol>
    <li><a href="#about-the-project">About the Project</a></li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#installation">Installation</a></li>
        <li><a href="#directories">Top-Level Directories</a></li>
        <li><a href="#dependencies">Dependencies</a></li>
      </ul>
    </li>
    <li><a href="#functions">Functions</a></li>
    <li>
      <a href="#usage">Usage</a>
      <ul>
        <li><a href="#general-usage">General Usage</a></li>
        <li><a href="#calling-convention-by-position-or-by-name">Calling Convention</a></li>
        <li><a href="#units">Units</a></li>
        <li><a href="#moving-from-boundedastar">Moving from BoundedAStar</a></li>
      </ul>
    </li>
    <li><a href="#license">License</a></li>
    <li><a href="#release-notes">Release notes</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

***

<!-- ABOUT THE PROJECT -->
## About The Project

A grid-free path planner finds a way between obstacles by going from corner to corner of the obstacles, without laying a grid over the map. Several of the lab's planners need the same small steps. This repo holds those steps, so that a planner can use them without installing another whole planner.

The five functions came from the BoundedAStar repo. Obstacles are polytopes: closed shapes with straight sides, each given by its corners.

![The demo's last panel: six obstacles, lines of sight between their corners, and a way from start to finish in three steps](Images/DemoExplanation_findWayThrough_lastPanel.png)

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

<!-- GETTING STARTED -->
## Getting Started

To get a local copy up and running follow these simple steps.

### Installation

1. Make sure to run MATLAB R2025b or later. The code requires at least R2021a, because the functions use arguments blocks with Name=Value optional inputs (see <a href="#calling-convention-by-position-or-by-name">Calling Convention</a>).

2. Clone the repo

   ```sh
   git clone https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools
   ```

3. Run the main script in the root of the folder, script_demo_PlannerTools.m. It puts this repo's folders on the MATLAB path. This repo needs no other library, so it installs nothing and needs no internet connection.

4. Confirm it works! If the code works, script_demo_PlannerTools starts without errors, then opens a menu of demos in its own window. Click the demo (or type its number) to watch it: it plays as panels, with buttons along the bottom to step back and forward, pause, change speed, and close.

**To use it from another repo**, list it in that repo's dependencies.json (this works once PlannerTools has a release):

```json
{"Name": "PlannerTools",
 "URL": "https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools",
 "Subfolders": ["Functions"]}
```

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

<!-- STRUCTURE OF THE REPO -->
### Directories

The following are the top level directories within the repository:
<ul>
 <li>/DemoScripts folder: The demo script that shows the functions at work, as panels a reader can step through; the main demo script's menu runs it.</li>
 <li>/Data folder: Holds no data yet; see README_DATA.md there.</li>
 <li>/Documents folder: The explanation of the demo, and the project's records.</li>
 <li>/Functions folder: All functions of the library, each named fcn_PlannerTools_&lt;name&gt; and each with a test script named script_test_fcn_PlannerTools_&lt;name&gt;.</li>
 <li>/Images folder: The images this README and the documents in /Documents use. Rules: Images/README_IMAGES.md.</li>
 <li>/Installer folder: The lab's standard installer, a verbatim copy from DebugTools. It is not used while this repo needs no library; the release check uses it.</li>
</ul>

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

### Dependencies

None: dependencies.json is `[]`. The input checks and the plots use only MATLAB's own functions.

Two functions work on results that a planner usually gets from other libraries. checkReachability takes a visibility graph, and linePolytopeIntersections takes a table of which lines cross which edges; both can come from [VGraph](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_VGraph). Neither function calls that library.

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

<!-- FUNCTION DEFINITIONS -->
## Functions

#### fcn_PlannerTools_polytopesNearLine

Finds the obstacles that may touch the straight line from a start to a finish. It compares the line with the circle around each obstacle, so it may keep an obstacle that the line just misses, but never leaves out one that the line crosses.

```matlab
closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes, FigNum=1);
```

#### fcn_PlannerTools_calculatePointToLineDistSquared

Gives the squared distance from each of a list of points to a line, in 2D or 3D, and which side of the line each point is on.

```matlab
[distSquared, crossSign] = fcn_PlannerTools_calculatePointToLineDistSquared([1 3; 2 -2], [0 0], [4 0], FigNum=1);
```

#### fcn_PlannerTools_linePolytopeIntersections

Gives the points where lines cross the edges of obstacles, with the edge and the obstacle of each. Which edges each line crosses must be known already (see its help).

```matlab
crossings = fcn_PlannerTools_linePolytopeIntersections(xiP, yiP, xiQ, yiQ, xjP, yjP, D, di, numIntersections, polytopes);
```

#### fcn_PlannerTools_checkReachability

From a visibility graph, finds whether a finish can be reached from the start, in how many steps at the fewest, and which points can be reached from which.

```matlab
[flagsIsReachable, numSteps, rgraphTotal] = fcn_PlannerTools_checkReachability(vgraph, startIndex, finishIndex);
```

#### fcn_PlannerTools_countObstaclesInPath

Counts the obstacles a path goes around and those it goes through, for paths that turn only at the corners of obstacles. Going along one edge, from corner to corner, counts as going through.

```matlab
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(path, FigNum=1);
```

#### Helpers for the demo

fcn_PlannerTools_demoPanels plays a demo as a list of panels, fcn_PlannerTools_demoMenu shows the demo menu, and fcn_PlannerTools_demoIcon draws the icons on their buttons. They are the IVSG template's, renamed.

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

## Usage

### General Usage

Each of the functions has an associated test script, using the convention

```matlab
script_test_fcn_PlannerTools_name
```

where name is the function name as listed above. Its DEMO cases are written to be copied. As well, each of the functions includes a well-documented header that explains inputs and outputs. These are supported by MATLAB's help style so that one can type:

```matlab
help fcn_PlannerTools_name
```

for any function to view function details.

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

### Calling Convention: By Position Or By Name

Required inputs are given in order. In the five planner functions, optional inputs can be given in two ways. These two calls do the same:

```matlab
closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes, FigNum=1); % by name
closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes, 1);        % by position
```

By name is clearer, and is preferred in new code. By position keeps the order that BoundedAStar's functions had, so that older code goes on working. An empty value (`[]`) counts as not given. Giving one input both ways in one call is an error.

FigNum=-1 runs a function in fast mode: input checks, debugging, and plotting are skipped. Input checks can also be turned off for every function by setting two environment variables. Note that script_demo_PlannerTools sets the first one to "1" when it starts, so set these after running it:

```matlab
setenv("MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG","0");
```

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

### Units

Any units may be used, as long as all inputs of a call use the same ones. The outputs are then in those units too; distSquared is in those units squared.

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

### Moving from BoundedAStar

| In BoundedAStar | Here |
|---|---|
| fcn_BoundedAStar_checkReachability | fcn_PlannerTools_checkReachability |
| fcn_BoundedAStar_calculatePointToLineDistSquared | fcn_PlannerTools_calculatePointToLineDistSquared |
| fcn_BoundedAStar_polytopesNearLine | fcn_PlannerTools_polytopesNearLine |
| fcn_BoundedAStar_countObstaclesInPath | fcn_PlannerTools_countObstaclesInPath |
| fcn_Visibility_linePolytopeIntersections | fcn_PlannerTools_linePolytopeIntersections |

Inputs and outputs keep their order, so only the name in a call needs to change. The answers are the same, except where a bug was fixed:

* **linePolytopeIntersections**, only in a call with several lines: a line that comes after a line with more crossings had extra, wrong points at the end of its list. It now has the right ones. A call with one line gives the same as before.
* **checkReachability, numSteps**, in nearly every call: it is now the fewest steps from the start to a finish, or Inf if there is no way. It was always the number of points in the graph.
* **checkReachability, flagsIsReachable and rgraphTotal**, only in some large graphs: points that can be reached are no longer given as not reachable.

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

## License

Distributed under the MIT License. See `LICENSE` for more information.

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

## Release notes

Releases are listed newest first. Each release's full notes are cut from the demo script's revision history at release time.

(No release yet. The first one is being prepared; its changes are in the revision history of script_demo_PlannerTools.m.)

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

<!-- CONTACT -->
## Contact

Sean Brennan - [sbrennan@psu.edu](mailto:sbrennan@psu.edu)

Project Link: [https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools](https://github.com/ivsg-psu/PathPlanning_GridFreePathPlanners_PlannerTools)

<a href="#pathplanning_gridfreepathplanners_plannertools">Back to top</a>

***

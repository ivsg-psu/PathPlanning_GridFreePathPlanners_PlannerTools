# Demo: find a way from start to finish between obstacles

*Script `DemoScripts/script_demo_PlannerTools_findWayThrough.m`; it uses each of the repo's six planner functions once. Menu option 1 of `script_demo_PlannerTools`.*

## How to run it

After `script_demo_PlannerTools` has run once (it sets the path), type:
```
script_demo_PlannerTools_findWayThrough
```
To open it at a panel, for example panel 4:
```
demoStartPanel = 4; script_demo_PlannerTools_findWayThrough
```

## Panel by panel

| Panel | What it shows | What to notice | Function |
|---|---|---|---|
| 1 of 7 | The goal: get from the start to the finish | | |
| 2 of 7 | The setup: six obstacles and the straight line | Lengths are in km. That is this example's choice: the functions take any units | |
| 3 of 7 | The three obstacles near the line, in orange | The circle around an obstacle decides, not its corners | `fcn_PlannerTools_polytopesNearLine` |
| 4 of 7 | The distance from each center to the line, and each circle's radius | Near means that the distance is less than the radius | `fcn_PlannerTools_calculatePointToLineDistSquared` |
| 5 of 7 | The six points where the line crosses the obstacles' edges | Each of the three obstacles is entered once and left once. The text says how much of the line is inside them. If each km inside counted 1.5 times, the 10 km would cost 13.1 km: 3.9 outside, and 1.5 times 6.1 inside | `fcn_PlannerTools_linePolytopeIntersections`, `fcn_PlannerTools_planStraightPath` |
| 6 of 7 | The lines of sight between corners | The finish can be reached, in 3 steps at the fewest | `fcn_PlannerTools_checkReachability` |
| 7 of 7 | The summary: one way with 3 steps | It goes along the top edge of an obstacle. There is room above that edge, so it counts as around | `fcn_PlannerTools_countObstaclesInPath` |

## The idea

A planner without a grid moves from corner to corner of the obstacles. First it checks whether the straight line is free. If not, it needs to know which corners can see each other (the visibility graph), and whether those lines of sight join up into a way to the finish.

```
closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes);
[flagIsReachable, numSteps] = fcn_PlannerTools_checkReachability(vgraph, start(3), finish(3));
[numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(wayPoints, Polytopes=polytopes, Tolerance=0.01);
```

The demo makes the visibility graph with a short function of its own. A real planner gets it from the VGraph library. The way in panel 7 is one with the fewest steps, which need not be the shortest one.

## The last panel

![The last panel of the demo: six obstacles, three of them orange, green lines of sight between their corners, and a blue way in three steps over the top of the middle obstacle](../Images/DemoExplanation_findWayThrough_lastPanel.png)

## Try this

- Move the finish to `[10 5.5]` (the second row of `allPoints`): which obstacles are near the line now?
- Leave out `Polytopes` and `Tolerance` in the last call: the way is then counted by the obstacle numbers alone, and the edge counts as through.
- Make the middle obstacle larger (its radius is the third number of the second row of `centersAndRadii`), and watch the number of steps.

## Where it is tested

Each function's own test script in `Functions/`, named `script_test_fcn_PlannerTools_<name>.m`.

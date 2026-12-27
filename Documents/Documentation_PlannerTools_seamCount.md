# Design: around, through and on a seam, with a tolerance

*How `fcn_PlannerTools_countObstaclesInPath` classes a path when it is given a tolerance. Layout from `Documentation_PlannerTools_template.md`.*

**Status:** BUILT for the first release, 2026-12-25, Sean Brennan (partly relayed by the Kit; drafted with Claude).

## Review now

- Nothing waiting. Sections 3 to 5 are Claude's choices within Sean's rule.

## 1. What it is for

Without a tolerance, the function compares only the obstacle numbers of the path's points. So a path that follows an obstacle's edge from corner to corner is counted as going through it. With a tolerance, the function looks at where the path runs:

- **Around:** the path touches the obstacle, and can be moved a small distance away from it.
- **On a seam:** the path is not inside any obstacle, but cannot be moved to either side, such as along an edge that two obstacles share.
- **Through:** the path is inside the obstacle.

![Three paths. Along the edge of one obstacle: around 1. Along the edge that two obstacles share: on a seam 1. Across the inside of an obstacle: through 1](../Images/seamCount_classes.png)

## 2. The rule for one place on the path

At each place, look the tolerance d to the left and to the right of the path. A side is blocked when some point on that side, nearer than d, is inside an obstacle. Touching an edge is not being inside.

| Class | Inside an obstacle | Sides blocked | On an obstacle's edge |
|---|---|---|---|
| Clear | no | none or one | no |
| Along an edge | no | none or one | yes |
| On a seam | no | both | either |
| Through | yes | any | either |

- All points nearer than d are looked at, not only the point at distance d. Otherwise an obstacle thinner than d would be missed.
- A gap that is exactly d wide has room: "nearer than d" leaves out d itself.
- Where a class changes, the place itself belongs to the more blocked side: the ends of a seam are part of the seam, not a touch of an edge.

**Narrow spots are seams too, whichever way the path runs** (Sean, Q007 A). A path can slip between two obstacles and still have one side free at every place, when it leaves one obstacle on its right just as it meets the other on its left:

![Two squares that touch at one corner. 1: a path across the pair. 2: a path along the top of one and the bottom of the other. 3: a path along the top of one that turns down at the touching point](../Images/seamCount_touchingCorners.png)

Path 1 is a seam by the table above. Paths 2 and 3 are seams by this second rule: one obstacle is beside the path on one side, another is beside it on the other side less than d further along the path, near there the two obstacles are less than d apart, and the line that joins their nearest points meets the path. (Without that last condition, a path that turns sharply back beside two close obstacles would seem to go between them: both change from its left to its right. Where whole sides face each other, only the lines at the ends of the facing part count: a path that crosses such a gap in the middle goes through both obstacles, not between them.) The part of the path between the two is the seam. It may have no length, as in the picture.

**The straight planner follows this rule too.** `fcn_PlannerTools_planStraightPath` counts as inside only what is "through" here; along an edge and on a seam are free space to it, at no extra cost. With a tolerance it also gives the number of seams and marks them in its segments (Sean, Q009 B). It does not find seams itself: it calls this function, whose fourth output, seamRanges, says where they are. A test compares the two functions on 500 random paths (`script_test_fcn_PlannerTools_planStraightPath`, case 20006).

## 3. What is counted

The counts without a tolerance count meetings with obstacles, not lengths. With a tolerance they do too. One meeting lasts as long as the path stays on that obstacle, on its edge or inside it.

- **numAround:** meetings in which the path is never inside the obstacle, and is along its edge (not on a seam) at one place or more. Touching a corner is enough. Following two edges of one obstacle counts once.
- **numThrough:** meetings in which the path is inside the obstacle at one place or more.
- **numOnSeam (a new, third output):** unbroken stretches of the path that are on a seam. It is added to neither of the other two.

**Why a stretch, and not a pair of obstacles or a leg of the path.** A seam can have one long obstacle on its left and three short ones on its right: one squeeze, but three pairs. And a leg depends on how the path was cut into points: one extra point in the middle would double the count. A stretch depends on neither.

## 4. Inputs

- **Tolerance:** the distance d, in the map's own units, more than 0 (0.01 in a map in meters, for example).
- **Polytopes:** the obstacles. Needed with a tolerance, as the path's points hold only obstacle numbers, not shapes. They must be convex (no corner that points inward); others are an error. A map without obstacles is `struct([])`; obstacles that are left out (`[]`) are an error.
- Order by position: `(path, figNum, polytopes, tolerance)`. figNum stays second, so older calls work, and the tolerance is last. Both work by name too.
- **No tolerance:** the counts are made as before, from the obstacle numbers, and numOnSeam is empty (`[]`): not looked at, which is not the same as 0.
- With a tolerance, the obstacle numbers in the path are not used, except that the first point must still be the start, with -1.

## 5. Ends of the path, and turns

- **An end on an edge** is treated as any other place: left and right are those of the leg it belongs to. A path that goes straight at an edge and ends there has both sides free, so it is counted as around.
- **At a turn**, the place belongs to both legs. Left means every direction between the left of the leg before and the left of the leg after; the same for right. So an obstacle that points at the corner of a turn is seen. On the inner side of a turn sharper than 90 degrees, only what lies between the two legs is looked at, as the other directions would reach across the path. A path that turns straight back has no such directions, and none are looked at.

## 6. The limit of the rule

It shows that there is room beside each place. It does not show that one shifted path clears the whole map: the room may be on the left at one place and on the right at the next.

## N. Plan

All done for the first release. How it was checked:

1. 34 small maps with answers worked out by hand, each also backwards, turned by 30 degrees and made 1000 times larger: `script_test_fcn_PlannerTools_countObstaclesInPath`, case 20005.
   A test of its own, case 20008, holds two seams with a turn between them.
2. 1,150 random maps against a slow version that shares no code with the function: it tries thousands of places and looks from each. 1,139 agree. The other 11 were looked at one by one; in each the slow version had stepped over a thin tip or a place of no length, and the function follows this document.
3. No tolerance: 500 random paths give the same counts as BoundedAStar's original.

## Tests for the user

(none)

## Open questions

### Question list

(none)

## Change log

- 2026-12-25 23:15 and 23:42, Sean Brennan, relayed by the Kit (Q005): going along an edge counts as around, "assuming a user can specify a small distance away from an edge - like a tolerance, say 0.01 meters"; and "there may be a need for a third type of classification ... 'on a seam'". To be fixed "now ... rather than releasing with known issues". Claude chose sections 3 to 5.
- 2026-12-25, between 23:45 and 23:59, Sean Brennan (Q007 A, clicked in this repo's chat): "Every narrow spot" is a seam. Asked while writing this file, because the agreed rule disagreed with itself where corners touch (the picture in section 2): "look left and right" called path 1 a seam but not paths 2 and 3, while "two obstacles touching at one point" is a seam in all three. Not chosen: (B) straight left and right only; (C) only obstacles that truly touch.
- 2026-12-26, Claude: three flaws in the first version of the narrow-spot rule and of turns, found with the random maps, and mended in sections 2 and 5. A sharp turn beside two close obstacles, a sharp turn at the corner of a single square, and two seams joined around a turn. Each now has a hand-worked test (cases 20005 and 20008).
- 2026-12-26, Claude: section 2 names the straight planner, which was moved here (W014). Section 4: a map without obstacles is no longer an error (B007).
- 2026-12-26, Sean Brennan, relayed by the Kit (Q009 B, D014): the straight planner counts seams too, before its first release. For it, this function gives where the seams are (seamRanges).

## Sources

- The Kit's messages for request W118.
- `Functions/fcn_PlannerTools_countObstaclesInPath.m`.

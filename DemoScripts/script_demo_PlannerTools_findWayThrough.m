%% script_demo_PlannerTools_findWayThrough
% Demo: find a way from a start to a finish between obstacles, in
% a few steps that use each of this repo's six planner functions once:
%       fcn_PlannerTools_polytopesNearLine
%       fcn_PlannerTools_calculatePointToLineDistSquared
%       fcn_PlannerTools_linePolytopeIntersections
%       fcn_PlannerTools_planStraightPath
%       fcn_PlannerTools_checkReachability
%       fcn_PlannerTools_countObstaclesInPath
%
% How to run: first run script_demo_PlannerTools from the repo root (it puts
% this repo's folders on the path), then either choose this demo from its
% menu, or type:
%       script_demo_PlannerTools_findWayThrough
% To open it at a chosen panel (as an explanation file may ask), set
% demoStartPanel first:
%       demoStartPanel = 3; script_demo_PlannerTools_findWayThrough
%
% It shows its work as panels in one figure, played by
% fcn_PlannerTools_demoPanels: the text at the top narrates each panel, and
% the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_25 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, as a draft for the first release
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - No longer a draft: reviewed and passed by Sean Brennan. No change to the
%   % code
% - Panel 5 says how much of the straight line is inside obstacles, and what
%   % going straight would cost, from fcn_PlannerTools_planStraightPath. The
%   % obstacles have a cost for it
% - After Sean Brennan's review (T002): lengths are in km, on the axes and in
%   % the text; all lines are solid; panel 5's text is reworded

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 2; % how long each step shows while playing

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_PlannerTools_checkReachability','file') || ~exist('fcn_PlannerTools_demoPanels','file')
	error('Run script_demo_PlannerTools first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: find a way from start to finish between obstacles', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The obstacles: six-sided polytopes, each from its center and radius, in km.
% The km are this example's choice: the functions take any units, as long as
% all inputs of a call agree
centersAndRadii = [2.3 2.2 1.5; 5 3.9 1.6; 7.9 2.4 1.3; 1.4 5.6 0.7; 5.2 0.8 0.7; 8.4 5.5 0.7];
polytopes = fcn_INTERNAL_makePolytopes(centersAndRadii);

% Every point the way may use: the start, the finish, then every corner of
% every obstacle. One row per point: [x y pointID obstacleID isEnd]
allPoints = [0 3 1 -1 1; 10 3 2 -1 1];
for ith_poly = 1:length(polytopes)
	numCorners = length(polytopes(ith_poly).xv);
	pointIDs = size(allPoints,1) + (1:numCorners)';
	allPoints = [allPoints; polytopes(ith_poly).xv' polytopes(ith_poly).yv' ...
		pointIDs ith_poly*ones(numCorners,1) zeros(numCorners,1)]; %#ok<AGROW>
end
start = allPoints(1,:);
finish = allPoints(2,:);

% Which obstacles may be in the way of the straight line?
closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes);

% How far is each obstacle's center from that line?
centers = reshape([polytopes.mean],2,[])';
distances = sqrt(fcn_PlannerTools_calculatePointToLineDistSquared(centers, start(1:2), finish(1:2)));

% Where does the line cross the close obstacles?
[edges, D, di, numIntersections] = fcn_INTERNAL_findCrossings(start, finish, closePolytopes);
crossings = fcn_PlannerTools_linePolytopeIntersections(start(1), start(2), finish(1), finish(2), ...
	edges.xjP, edges.yjP, D, di, numIntersections, closePolytopes);

% What would it take to go straight, through the obstacles?
[straightCost, straightInside, straightOutside, numStraightThrough] = ...
	fcn_PlannerTools_planStraightPath(start, finish, allPoints(3:end,:), polytopes);

% Which points can see each other, with no obstacle between them? And can the
% finish be reached by going from point to point?
vgraph = fcn_INTERNAL_makeVisibilityGraph(allPoints, polytopes);
[flagIsReachable, numSteps] = fcn_PlannerTools_checkReachability(vgraph, start(3), finish(3));

% One way with that many steps (MATLAB's own graph functions find it), and
% the obstacles it meets. With the tolerance, going along an edge counts as
% around, as the way can move 0.01 away from it
pointsOnWay = shortestpath(digraph(vgraph,'omitselfloops'), start(3), finish(3), 'Method','unweighted');
wayPoints = allPoints(pointsOnWay,:);
[numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(wayPoints, Polytopes=polytopes, Tolerance=0.01);

% What the drawing function needs, in one structure
sceneData.Polytopes = polytopes;
sceneData.ClosePolytopes = closePolytopes;
sceneData.Centers = centers;
sceneData.Distances = distances;
sceneData.CrossingPoints = crossings.points;
sceneData.AllPoints = allPoints;
sceneData.Vgraph = vgraph;
sceneData.WayPoints = wayPoints;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): get from the start to the finish without going through an obstacle'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): %.0f obstacles. Which of them are in the way of the straight line?', length(polytopes)); ...
	'Lengths are in km. That is the choice of this example: the functions take any units.'}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: %.0f obstacles are near the line: the circles around them reach it', length(closePolytopes))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 4: why those: the distance from each center to the line, against the circle''s radius'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: the line crosses their edges at %.0f points, so going straight is blocked', numIntersections); ...
	sprintf('Going straight hits %.0f obstacles: %.1f km distance inside, %.1f km outside.', ...
	numStraightThrough, straightInside, straightOutside); ...
	sprintf('If in-obstacle distance weighting factor is %.1fx, then the total distance cost in %.0f km travel becomes %.1f km weighted.', ...
	1+polytopes(1).cost, straightInside+straightOutside, straightCost)}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6: lines of sight between corners. By these, the finish %s be reached, in %.0f steps at the fewest', ...
	fcn_INTERNAL_pickText(flagIsReachable,'can','cannot'), numSteps)}, 1, secondsPerStep, drawStage(6)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 7 (summary): one way with %.0f steps. Obstacles counted: %.0f around, %.0f through. Seams: %.0f.', ...
	numSteps, numAround, numThrough, numOnSeam); ...
	'Notice: the way turns only at corners. Along the top edge there is room above it, so that counts as around.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(7))];

%% Play the panels
fcn_PlannerTools_demoPanels(panels, Goal=goalText, FigureTag='script_demo_PlannerTools_findWayThrough', StartPanel=startPanel);


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_PlannerTools_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_pickText
function chosenText = fcn_INTERNAL_pickText(flag, textIfTrue, textIfFalse)
% One of two texts, for the narration
if flag
	chosenText = textIfTrue;
else
	chosenText = textIfFalse;
end
end % Ends fcn_INTERNAL_pickText

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene up to a stage into cleared axes. 1 the start and finish,
% 2 the obstacles and the straight line, 3 the close obstacles, 4 the
% distances, 5 the crossings, 6 the lines of sight, 7 the way. The details of
% stages 4 and 5 are left out again from stage 6 on, so the plot stays clear
stepLines = {};
grid(demoAxes,'on');
axis(demoAxes,'equal');
xlim(demoAxes,[-0.5 11.5]);
ylim(demoAxes,[-0.2 6.8]);
xlabel(demoAxes,'x (km)');
ylabel(demoAxes,'y (km)');
start = sceneData.AllPoints(1,1:2);
finish = sceneData.AllPoints(2,1:2);

% Stage 2: the obstacles
if stage >= 2
	fcn_INTERNAL_drawPolytopes(demoAxes, sceneData.Polytopes, [0.5 0.5 0.5], 'Obstacles');
end

% Stage 6 (drawn under the rest): the lines of sight. Each pair is drawn
% once, with a row of NaN after it so that the pairs are not joined
if stage >= 6
	[fromPoints, toPoints] = find(triu(sceneData.Vgraph,1));
	sightLines = nan(3*length(fromPoints),2);
	sightLines(1:3:end,:) = sceneData.AllPoints(fromPoints,1:2);
	sightLines(2:3:end,:) = sceneData.AllPoints(toPoints,1:2);
	plot(demoAxes, sightLines(:,1), sightLines(:,2), '-', 'Color', [0.6 0.85 0.6], 'DisplayName', 'Lines of sight');
end

% Stage 3: the close obstacles, and stages 3 and 4: the circles around them
if stage >= 3
	fcn_INTERNAL_drawPolytopes(demoAxes, sceneData.ClosePolytopes, [1 0.6 0], 'Near the line');
end
if stage == 3 || stage == 4
	angles = linspace(0,2*pi,60)';
	circleLines = [];
	for ith_poly = 1:length(sceneData.Polytopes)
		thisPolytope = sceneData.Polytopes(ith_poly);
		circleLines = [circleLines; thisPolytope.mean + thisPolytope.max_radius*[cos(angles) sin(angles)]; nan(1,2)]; %#ok<AGROW>
	end
	plot(demoAxes, circleLines(:,1), circleLines(:,2), '-', 'Color', [0.6 0.2 0.7], 'DisplayName', 'Circles around them');
end

% Stage 2: the straight line
if stage >= 2 && stage <= 5
	plot(demoAxes, [start(1) finish(1)], [start(2) finish(2)], 'k-', 'LineWidth', 2, 'DisplayName', 'Straight line');
end

% Stage 4: the distances from the centers to the line
if stage == 4
	for ith_poly = 1:length(sceneData.Polytopes)
		center = sceneData.Centers(ith_poly,:);
		lineHandle = plot(demoAxes, center([1 1]), [center(2) start(2)], 'b.-', 'LineWidth', 1.5, 'MarkerSize', 12, 'DisplayName', 'Distance to the line');
		if ith_poly > 1
			set(lineHandle,'HandleVisibility','off'); % one entry in the legend is enough
		end
		text(demoAxes, center(1)+1.05*sceneData.Polytopes(ith_poly).max_radius, center(2), ...
			sprintf('%.1f km,\nradius %.1f km',sceneData.Distances(ith_poly), sceneData.Polytopes(ith_poly).max_radius));
	end
end

% Stage 5: the crossings
if stage == 5
	plot(demoAxes, sceneData.CrossingPoints(:,1), sceneData.CrossingPoints(:,2), 'rx', 'MarkerSize', 12, 'LineWidth', 2.5, 'DisplayName', 'Crossings');
end

% Stage 7: the way
if stage >= 7
	plot(demoAxes, sceneData.WayPoints(:,1), sceneData.WayPoints(:,2), 'b.-', 'LineWidth', 3, 'MarkerSize', 22, 'DisplayName', 'The way');
end

% Stage 1: the start and the finish, on top of the rest
plot(demoAxes, start(1), start(2), 'o', 'MarkerSize', 10, 'MarkerFaceColor', [0 0.6 0], 'MarkerEdgeColor', 'k', 'DisplayName', 'Start');
plot(demoAxes, finish(1), finish(2), 's', 'MarkerSize', 11, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'DisplayName', 'Finish');
legend(demoAxes); % fcn_PlannerTools_demoPanels places it under the plot
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_drawPolytopes
function fcn_INTERNAL_drawPolytopes(demoAxes, polytopes, plotColor, labelText)
% Draws each polytope as an outline with a light fill, with one legend entry
for ith_poly = 1:length(polytopes)
	patchHandle = patch(demoAxes, 'XData', polytopes(ith_poly).vertices(:,1), 'YData', polytopes(ith_poly).vertices(:,2), ...
		'FaceColor', plotColor, 'FaceAlpha', 0.4, 'EdgeColor', plotColor, 'LineWidth', 2, 'DisplayName', labelText);
	if ith_poly > 1
		set(patchHandle,'HandleVisibility','off');
	end
end
end % Ends fcn_INTERNAL_drawPolytopes

%% fcn_INTERNAL_makePolytopes
function polytopes = fcn_INTERNAL_makePolytopes(centersAndRadii)
% Six-sided polytopes, one per row of [centerX centerY radius], with the
% fields the planner functions use
angles = (0:5)'*pi/3;
for ith_poly = size(centersAndRadii,1):-1:1 % last first, so the list has its full size at once
	center = centersAndRadii(ith_poly,1:2);
	radius = centersAndRadii(ith_poly,3);
	corners = center + radius*[cos(angles) sin(angles)];
	closedCorners = [corners; corners(1,:)];
	polytopes(ith_poly) = struct( ...
		'vertices',   closedCorners, ...
		'xv',         corners(:,1)', ...
		'yv',         corners(:,2)', ...
		'distances',  sqrt(sum(diff(closedCorners).^2,2))', ...
		'mean',       center, ...
		'area',       polyarea(corners(:,1),corners(:,2)), ...
		'max_radius', radius, ...
		'cost',       0.5); % crossing it is 50 percent harder than free space
end
end % Ends fcn_INTERNAL_makePolytopes

%% fcn_INTERNAL_findCrossings
function [edges, D, di, numIntersections] = fcn_INTERNAL_findCrossings(start, finish, polytopes)
% The edges of the polytopes, which of them the line from start to finish
% crosses (D), and how far along the line (di, from 0 to 1). In a planner,
% the VGraph library makes these. Both the line and the edge are written as
% start + fraction * vector, and solved for the two fractions
edges = struct('xjP',[],'yjP',[],'xjQ',[],'yjQ',[]);
for ith_poly = 1:length(polytopes)
	xv = polytopes(ith_poly).xv;
	yv = polytopes(ith_poly).yv;
	edges.xjP = [edges.xjP xv];
	edges.yjP = [edges.yjP yv];
	edges.xjQ = [edges.xjQ xv(2:end) xv(1)];
	edges.yjQ = [edges.yjQ yv(2:end) yv(1)];
end
dxLine = finish(1) - start(1);
dyLine = finish(2) - start(2);
dxEdge = edges.xjQ - edges.xjP;
dyEdge = edges.yjQ - edges.yjP;
xGap = edges.xjP - start(1);
yGap = edges.yjP - start(2);
divisor = dxLine*dyEdge - dyLine*dxEdge;
di           = (xGap.*dyEdge - yGap.*dxEdge)./divisor;
edgeFraction = (xGap*dyLine - yGap*dxLine)./divisor;
D = double(divisor~=0 & di>=0 & di<=1 & edgeFraction>=0 & edgeFraction<=1);
numIntersections = sum(D);
end % Ends fcn_INTERNAL_findCrossings

%% fcn_INTERNAL_makeVisibilityGraph
function vgraph = fcn_INTERNAL_makeVisibilityGraph(allPoints, polytopes)
% 1 where two points can see each other: no obstacle is between them. Going
% along an edge is allowed. In a planner, the VGraph library makes this.
numPoints = size(allPoints,1);
vgraph = eye(numPoints); % every point sees itself
for ith_point = 1:numPoints
	for jth_point = ith_point+1:numPoints
		isBlocked = false;
		for kth_poly = 1:length(polytopes)
			isBlocked = isBlocked || fcn_INTERNAL_goesInside(allPoints(ith_point,1:2), allPoints(jth_point,1:2), polytopes(kth_poly));
		end
		vgraph(ith_point,jth_point) = ~isBlocked;
		vgraph(jth_point,ith_point) = ~isBlocked;
	end
end
end % Ends fcn_INTERNAL_makeVisibilityGraph

%% fcn_INTERNAL_goesInside
function isInside = fcn_INTERNAL_goesInside(fromXY, toXY, polytope)
% True if part of the line between two points is inside the polytope, not
% only touching it. The part of the line that is on the inner side of every
% edge is what is inside (the corners go counterclockwise)
firstFraction = 0;
lastFraction = 1;
isInside = false;
for ith_edge = 1:length(polytope.xv)
	edgeStart = polytope.vertices(ith_edge,:);
	edgeVector = polytope.vertices(ith_edge+1,:) - edgeStart;
	inwardNormal = [-edgeVector(2) edgeVector(1)];
	depthAtStart = dot(inwardNormal, fromXY - edgeStart);
	depthChange = dot(inwardNormal, toXY - fromXY);
	if abs(depthChange) < 1e-9
		if depthAtStart < 1e-9
			return; % the line is outside this edge, or along it
		end
	elseif depthChange > 0
		firstFraction = max(firstFraction, -depthAtStart/depthChange);
	else
		lastFraction = min(lastFraction, -depthAtStart/depthChange);
	end
end
isInside = (lastFraction - firstFraction) > 1e-6;
end % Ends fcn_INTERNAL_goesInside

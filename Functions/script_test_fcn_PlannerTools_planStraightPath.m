% script_test_fcn_PlannerTools_planStraightPath.m
% tests fcn_PlannerTools_planStraightPath.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% As script_test_fcn_BoundedAStar_straightPlanner, in the BoundedAStar repo:
% 2025_08_05 by K. Hayes
% - First write of script
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added five paths with known answers, and bad inputs
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added that repo's BUG case 90027 (paths along slanted sides), a path that
%   % goes in and out twice, and one that starts inside
%
% In this repo:
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with its function. The maps are made in this script, so no
%   % library is needed
% - Tests the optional input given by position, by name, and both ways
% - Checks that the number of polytopes agrees with what
%   % fcn_PlannerTools_countObstaclesInPath counts as through
% - Added BUG cases 90004, 90005 and 90006

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%   _____                              ____   __    _____          _
%  |  __ \                            / __ \ / _|  / ____|        | |
%  | |  | | ___ _ __ ___   ___  ___  | |  | | |_  | |     ___   __| | ___
%  | |  | |/ _ \ '_ ` _ \ / _ \/ __| | |  | |  _| | |    / _ \ / _` |/ _ \
%  | |__| |  __/ | | | | | (_) \__ \ | |__| | |   | |___| (_) | (_| |  __/
%  |_____/ \___|_| |_| |_|\___/|___/  \____/|_|    \_____\___/ \__,_|\___|
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Demos%20Of%20Code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 1

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: straight through a map of obstacles
figNum = 10001;
titleString = sprintf('DEMO case: straight through a map of obstacles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The map: a box, a triangle and a second box. (For automatic testing only:
% the function that makes them is at the end of this script)
polytopes = [ ...
    fcn_INTERNAL_makePolytope([2 0; 4 0; 4 2; 2 2], 0.5), ...  % crossing it is 50 percent harder than free space
    fcn_INTERNAL_makePolytope([5 1; 7 1; 6 3], 0.5), ...       % the path goes along its lower side
    fcn_INTERNAL_makePolytope([8 -1; 9 -1; 9 3; 8 3], 2)];     % crossing it is 200 percent harder

% Start and finish: [x y pointID obstacleID isEnd]. Only x and y matter here
start  = [ 0 1 1 -1 1];
finish = [10 1 2 -1 1];

% The other points of the map. A straight path does not use them
allPoints = zeros(0,5);

% The call, exactly as you would type it:
%   start, finish - the ends of the path, defined above
%   allPoints     - the other points of the map, defined above
%   polytopes     - the obstacles, each with its cost, defined above
%   FigNum        - the figure to plot into (omit it for no plot)
[cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed] = ...
    fcn_PlannerTools_planStraightPath(start, finish, allPoints, polytopes, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(cost));
assert(isnumeric(distanceInPolytopes));
assert(isnumeric(distanceOutsidePolytopes));
assert(isnumeric(numPolytopesTraversed));

% Check variable sizes
assert(isscalar(cost));
assert(isscalar(distanceInPolytopes));
assert(isscalar(distanceOutsidePolytopes));
assert(isscalar(numPolytopesTraversed));

% Check variable values. It is 2 long in the first box and 1 in the second.
% The length is 10, and the boxes add 0.5*2 and 2*1
assert(abs(distanceInPolytopes-3)<1e-10);
assert(abs(distanceOutsidePolytopes-7)<1e-10);
assert(abs(cost-13)<1e-10);
assert(isequal(numPolytopesTraversed,2));

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));


%% Test cases start here. These are very simple, usually trivial
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  _______ ______  _____ _______ _____
% |__   __|  ____|/ ____|__   __/ ____|
%    | |  | |__  | (___    | | | (___
%    | |  |  __|  \___ \   | |  \___ \
%    | |  | |____ ____) |  | |  ____) |
%    |_|  |______|_____/   |_| |_____/
%
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=TESTS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: through, beside, along a side and on a seam, worked out by hand
figNum = 20001;
titleString = sprintf('TEST case: through, beside, along a side and on a seam, worked out by hand');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

unitSquare = [0 0; 1 0; 1 1; 0 1];
handCases = {
    % what it is                               the obstacles' corners          start     finish   inside  number
    'through the middle',                      {unitSquare},                   [-1 0.5], [3 0.5], 1,       1;
    'corner to corner',                        {unitSquare},                   [-1 -1],  [2 2],   sqrt(2), 1;
    'along a side',                            {unitSquare},                   [-1 1],   [3 1],   0,       0;
    'touches one corner',                      {unitSquare},                   [0 2],    [2 0],   0,       0;
    'beside it',                               {unitSquare},                   [-1 1.1], [3 1.1], 0,       0;
    'along a side that two share',             {unitSquare, unitSquare+[0 1]}, [-1 1],   [3 1],   0,       0;
    'between two that touch at a corner',      {unitSquare, unitSquare+[1 1]}, [0 2],    [2 0],   0,       0;
    'along both of two that touch at a corner',{unitSquare, unitSquare+[1 1]}, [-1 1],   [3 1],   0,       0;
    'through one, on into the next',           {unitSquare, unitSquare+[1 0]}, [-1 0.5], [3 0.5], 2,       2;
    'just below a shared side',                {unitSquare, unitSquare+[0 1]}, [-1 0.9], [3 0.9], 1,       1;
    'starts inside',                           {unitSquare},                   [0.2 0.5],[3 0.5], 0.8,     1;
    'starts and ends inside',                  {unitSquare},                   [0.2 0.5],[0.9 0.5],0.7,    1;
    'starts on a side, goes in',               {unitSquare},                   [0 0.5],  [0.6 0.5],0.6,    1;
    'starts on a side, goes away',             {unitSquare},                   [1 0.5],  [3 0.5], 0,       0;
    'ends before it',                          {unitSquare},                   [-3 0.5], [-1 0.5],0,       0;
    'start and finish are one point',          {unitSquare},                   [0.5 0.5],[0.5 0.5],0,      0};

% Each is also tried backwards, turned by 30 degrees, 1000 times larger, and
% 1000 km away. The number must be what countObstaclesInPath calls through
turn = [cosd(30) sind(30); -sind(30) cosd(30)];
costOfAll = 0.4;
for ith_case = 1:size(handCases,1)
    [caseName, cornerLists, fromXY, toXY, expectedInside, expectedNumber] = handCases{ith_case,:};
    for ith_way = 1:5
        moveXY = @(xy) xy;
        scale = 1;
        if 2==ith_way
            [fromXY, toXY] = deal(toXY, fromXY);
        elseif 3==ith_way
            moveXY = @(xy) xy*turn + [5 -2];
        elseif 4==ith_way
            scale = 1000;
            moveXY = @(xy) 1000*xy;
        elseif 5==ith_way
            moveXY = @(xy) xy*turn + [1e6 1e6];
        end
        polytopes = struct([]);
        for ith_poly = 1:length(cornerLists)
            polytopes = [polytopes fcn_INTERNAL_makePolytope(moveXY(cornerLists{ith_poly}), costOfAll)]; %#ok<AGROW>
        end
        start  = [moveXY(fromXY) 1 -1 1];
        finish = [moveXY(toXY)   2 -1 1];
        [cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed] = ...
            fcn_PlannerTools_planStraightPath(start, finish, zeros(0,5), polytopes);

        pathLength = norm(toXY-fromXY)*scale;
        limit = 1e-8*scale;
        label = sprintf('%s (way %.0f)', caseName, ith_way);
        assert(abs(distanceInPolytopes - expectedInside*scale)<limit, label);
        assert(abs(distanceOutsidePolytopes - (pathLength-expectedInside*scale))<limit, label);
        assert(abs(cost - (pathLength+costOfAll*expectedInside*scale))<limit, label);
        assert(isequal(numPolytopesTraversed,expectedNumber), label);
        [~, numThrough] = fcn_PlannerTools_countObstaclesInPath([start; finish], Polytopes=polytopes, Tolerance=0.01*scale);
        assert(isequal(numPolytopesTraversed,numThrough), label);
    end
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: corners that point inward: in and out twice
figNum = 20002;
titleString = sprintf('TEST case: corners that point inward: in and out twice');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% A polytope shaped like a U, with arms from x = 0 to 10 and from 30 to 40
polytope = fcn_INTERNAL_makePolytope([0 0; 40 0; 40 30; 30 30; 30 10; 10 10; 10 30; 0 30], 0.5);
testCases = {
    % start   finish   inside number
    [-10 20], [50 20], 20,    1;  % through both arms, 10 each
    [-10  5], [50  5], 40,    1;  % through the bottom
    [-10 30], [50 30],  0,    0;  % along the ends of both arms
    [-10 10], [50 10], 20,    1;  % through both arms, and along the side between them
    [  5 20], [50 20], 15,    1}; % the start is inside the first arm
for ith_case = 1:size(testCases,1)
    [fromXY, toXY, expectedInside, expectedNumber] = testCases{ith_case,:};
    [cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed] = ...
        fcn_PlannerTools_planStraightPath([fromXY 1 -1 1], [toXY 2 -1 1], zeros(0,5), polytope);
    pathLength = norm(toXY-fromXY);
    assert(abs(distanceInPolytopes-expectedInside)<1e-9, 'case %.0f', ith_case);
    assert(abs(distanceOutsidePolytopes-(pathLength-expectedInside))<1e-9, 'case %.0f', ith_case);
    assert(abs(cost-(pathLength+0.5*expectedInside))<1e-9, 'case %.0f', ith_case);
    assert(isequal(numPolytopesTraversed,expectedNumber), 'case %.0f', ith_case);
end

% The plot shows two separate parts inside: two lines of 2 points, with a
% row of NaN after each
fcn_PlannerTools_planStraightPath([-10 20 1 -1 1], [50 20 2 -1 1], zeros(0,5), polytope, FigNum=figNum);
insideHandle = findobj(figHandle,'DisplayName','Inside a polytope');
assert(isscalar(insideHandle));
xData = get(insideHandle,'XData');
assert(isequal(isnan(xData),logical([0 0 1 0 0 1])));
assert(max(abs(xData([1 2 4 5])-[0 10 30 40]))<1e-9);

%% TEST case: the optional input by position and by name gives the same
figNum = 20003;
titleString = sprintf('TEST case: the optional input by position and by name gives the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_INTERNAL_makeBoxMap();
start  = [0 0.5 1 -1 1];
finish = [8 6.5 2 -1 1];
byName     = cell(1,4);
byPosition = cell(1,4);
[byName{:}]     = fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytopes,FigNum=-1);
[byPosition{:}] = fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytopes,-1);
assert(byName{4}>0);
assert(isequal(byName,byPosition));

% Both forms plot into the figure they are given
for ith_form = 1:2
    if 1==ith_form
        fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytopes,figNum);
    else
        fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytopes,'FigNum',figNum);
    end
    figHandle = findall(groot,'Type','figure','Number',figNum);
    assert(~isempty(findobj(figHandle,'Type','axes')));
    close(figHandle);
end

% Given both ways is an error, in fast mode too, and even when equal
errorID = '';
try
    fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytopes,-1,FigNum=-1);
catch ME
    errorID = ME.identifier;
end
assert(strcmp(errorID,'PlannerTools:planStraightPath:givenTwice'));

% Make sure plot did NOT stay open
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

square = fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1], 0.5);
squareNoCost   = rmfield(square,'cost');
squareCostNaN  = square; squareCostNaN.cost = NaN;
squareCostNone = square; squareCostNone.cost = [];
squareTwoCorners = square; squareTwoCorners.vertices = [0 0; 1 1];
good = [0 0 1 -1 1];
none = zeros(0,5);
badCases = {
    {[0 0],good,none,square},          'PlannerTools:planStraightPath:badStart';     % too few columns
    {[0 NaN 1 -1 1],good,none,square}, 'PlannerTools:planStraightPath:badStart';     % a NaN
    {good,'abcde',none,square},        'PlannerTools:planStraightPath:badFinish';    % not numbers
    {good,[good;good],none,square},    'PlannerTools:planStraightPath:badFinish';    % two finishes
    {good,good,[0 0],square},          'PlannerTools:planStraightPath:badAllPoints'; % too few columns
    {good,good,[0 NaN 1 1 1],square},  'PlannerTools:planStraightPath:badAllPoints'; % a NaN
    {good,good,none,[1 2 3]},          'PlannerTools:planStraightPath:badPolytopes'; % not a structure
    {good,good,none,squareNoCost},     'PlannerTools:planStraightPath:badPolytopes'; % a field is missing
    {good,good,none,squareTwoCorners}, 'PlannerTools:planStraightPath:badPolytopes'; % not a shape
    {good,good,none,squareCostNaN},    'PlannerTools:planStraightPath:badCost';      % a NaN
    {good,good,none,squareCostNone},   'PlannerTools:planStraightPath:badCost'};     % the cost was not set
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_PlannerTools_planStraightPath(badCases{ith_case,1}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID, badCases{ith_case,2}), 'case %.0f: %s', ith_case, errorID);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: a map without obstacles
figNum = 20005;
titleString = sprintf('TEST case: a map without obstacles');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

results = nan(1,4);
[results(1), results(2), results(3), results(4)] = fcn_PlannerTools_planStraightPath([0 0 1 -1 1],[3 4 2 -1 1],zeros(0,5),struct([]),FigNum=figNum);
assert(isequal(results,[5 0 5 0]));

% The plot works with no obstacles
assert(~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: on 500 random paths, agrees with countObstaclesInPath
figNum = 20006;
titleString = sprintf('TEST case: on 500 random paths, agrees with countObstaclesInPath');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Boxes on whole numbers, many with sides in common, and paths between whole
% numbers. So many paths go along sides and seams. All is turned by a random
% angle, which brings in rounding
oldRandomState = rng(20006);
polytopesOnce = fcn_INTERNAL_makeBoxMap();
numWithSeam = 0;
numWithSide = 0;
numWithThrough = 0;
for ith_test = 1:500
    angle = 360*rand;
    turn = [cosd(angle) sind(angle); -sind(angle) cosd(angle)];
    polytopes = polytopesOnce;
    for ith_poly = 1:length(polytopes)
        polytopes(ith_poly) = fcn_INTERNAL_makePolytope([polytopesOnce(ith_poly).xv' polytopesOnce(ith_poly).yv']*turn, 0.5);
    end
    ends = randi([0 8],2,2);
    if mod(ith_test,2)
        ends(2,2) = ends(1,2); % along one row
    end
    ends = ends*turn;
    start  = [ends(1,:) 1 -1 1];
    finish = [ends(2,:) 2 -1 1];
    [~,~,~,numPolytopesTraversed] = fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytopes,FigNum=-1);
    [numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath([start; finish], Polytopes=polytopes, Tolerance=0.01, FigNum=-1);
    assert(isequal(numPolytopesTraversed,numThrough), 'path %.0f: %.0f against %.0f', ith_test, numPolytopesTraversed, numThrough);
    numWithSeam = numWithSeam + (numOnSeam>0);
    numWithSide = numWithSide + (numAround>0);
    numWithThrough = numWithThrough + (numThrough>0);
end
rng(oldRandomState);

% The test means something only if such paths were among them
assert(numWithSeam>20 && numWithSide>20 && numWithThrough>20);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));


%% Fast Mode Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ______        _     __  __           _        _______        _
% |  ____|      | |   |  \/  |         | |      |__   __|      | |
% | |__ __ _ ___| |_  | \  / | ___   __| | ___     | | ___  ___| |_ ___
% |  __/ _` / __| __| | |\/| |/ _ \ / _` |/ _ \    | |/ _ \/ __| __/ __|
% | | | (_| \__ \ |_  | |  | | (_) | (_| |  __/    | |  __/\__ \ |_\__ \
% |_|  \__,_|___/\__| |_|  |_|\___/ \__,_|\___|    |_|\___||___/\__|___/
%
%
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Fast%20Mode%20Tests
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum\n',figNum);
figure(figNum); close(figNum);

square = fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1], 0.5);
cost = fcn_PlannerTools_planStraightPath([-1 0.5 1 -1 1],[3 0.5 2 -1 1],zeros(0,5),square,FigNum=[]);
assert(abs(cost-4.5)<1e-10);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

square = fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1], 0.5);
cost = fcn_PlannerTools_planStraightPath([-1 0.5 1 -1 1],[3 0.5 2 -1 1],zeros(0,5),square,FigNum=-1);
assert(abs(cost-4.5)<1e-10);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
polytopes = fcn_INTERNAL_makeBoxMap();
start  = [0 0.5 1 -1 1];
finish = [8 6.5 2 -1 1];
allPoints = zeros(0,5);
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    fcn_PlannerTools_planStraightPath(start,finish,allPoints,polytopes,FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    fcn_PlannerTools_planStraightPath(start,finish,allPoints,polytopes,FigNum=-1);
end
fast_method = toc;

% Input checks turned off by environment variable. The code reads these
% variables only when both are set. Save the user's settings and restore
% them afterward, even if a call errors.
old_check_inputs = getenv("MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS");
old_do_debug     = getenv("MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG");
setenv("MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG","0");
try
    tic;
    for ith_test = 1:Niterations
        fcn_PlannerTools_planStraightPath(start,finish,allPoints,polytopes,FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG",old_do_debug);
    rethrow(ME);
end
setenv("MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG",old_do_debug);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

fprintf(1,'Average time per call (ms): normal %.3f, checks off by environment variable %.3f, fast mode %.3f\n', ...
    [slow_method env_method fast_method]*1000/Niterations);


%% BUG cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%  ____  _    _  _____
% |  _ \| |  | |/ ____|
% | |_) | |  | | |  __    ___ __ _ ___  ___  ___
% |  _ <| |  | | | |_ |  / __/ _` / __|/ _ \/ __|
% | |_) | |__| | |__| | | (_| (_| \__ \  __/\__ \
% |____/ \____/ \_____|  \___\__,_|___/\___||___/
%
% See: http://patorjk.com/software/taag/#p=display&v=0&f=Big&t=BUG%20cases
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% All bug case figures start with the number 9

%% BUG case: overlapping polytopes gave a distance outside below 0 (B004)
figNum = 90004;
titleString = sprintf('BUG case: overlapping polytopes gave a distance outside below 0 (B004)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Two boxes, from x = 0 to 3 and from x = 1 to 4, on a path from 0 to 5. The
% path is inside from 0 to 4. The cost adds both boxes: 5 + 0.5*3 + 2*3
polytopes = [fcn_INTERNAL_makePolytope([0 0; 3 0; 3 1; 0 1], 0.5), fcn_INTERNAL_makePolytope([1 0; 4 0; 4 1; 1 1], 2)];
results = nan(1,4);
[results(1), results(2), results(3), results(4)] = fcn_PlannerTools_planStraightPath([0 0.5 1 -1 1],[5 0.5 2 -1 1],zeros(0,5),polytopes);
assert(max(abs(results-[12.5 4 1 2]))<1e-10);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% BUG case: a cost of Inf beside the path gave a cost of NaN (B005)
figNum = 90005;
titleString = sprintf('BUG case: a cost of Inf beside the path gave a cost of NaN (B005)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytope = fcn_INTERNAL_makePolytope([0 0; 1 0; 1 1; 0 1], Inf);
cost = fcn_PlannerTools_planStraightPath([-1 1.1 1 -1 1],[3 1.1 2 -1 1],zeros(0,5),polytope); % beside it
assert(abs(cost-4)<1e-10);
cost = fcn_PlannerTools_planStraightPath([-1 0.5 1 -1 1],[3 0.5 2 -1 1],zeros(0,5),polytope); % through it
assert(isequal(cost,Inf));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% BUG case: very small maps were seen as empty (B006)
figNum = 90006;
titleString = sprintf('BUG case: very small maps were seen as empty (B006)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The same map in three units: the answers must scale with it
for scale = [1 1e-9 1e9]
    polytope = fcn_INTERNAL_makePolytope(scale*[0 0; 1 0; 1 1; 0 1], 0.5);
    results = nan(1,4);
    [results(1), results(2), results(3), results(4)] = fcn_PlannerTools_planStraightPath( ...
        [scale*[-1 0.5] 1 -1 1],[scale*[3 0.5] 2 -1 1],zeros(0,5),polytope);
    assert(max(abs(results(1:3)/scale-[4.5 1 3]))<1e-8, 'scale %.0e', scale);
    assert(isequal(results(4),1), 'scale %.0e', scale);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% BUG case: paths along slanted sides are not inside (BoundedAStar's B027)
figNum = 90027;
titleString = sprintf('BUG case: paths along slanted sides are not inside (BoundedAStar''s B027)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% 500 obstacles with corners on a circle, each with a path along its first
% side. With rounding errors, some of these paths once stopped with an error,
% and some counted the side as inside
oldRandomState = rng(27);
for ith_test = 1:500
    angles = 2*pi*((1:5)' + 0.8*rand(5,1))/5;
    corners = 100*rand(1,2) + (5+30*rand)*[cos(angles) sin(angles)];
    polytope = fcn_INTERNAL_makePolytope(corners, 0.4);
    alongSide = (corners(2,:)-corners(1,:))/norm(corners(2,:)-corners(1,:));
    start  = [corners(1,:)-90*alongSide 1 -1 1];
    finish = [corners(2,:)+90*alongSide 2 -1 1];
    [cost, distanceInPolytopes, ~, numPolytopesTraversed] = ...
        fcn_PlannerTools_planStraightPath(start,finish,zeros(0,5),polytope,FigNum=-1);
    assert(isequal(0,distanceInPolytopes));
    assert(isequal(0,numPolytopesTraversed));
    assert(abs(cost-norm(finish(1:2)-start(1:2)))<1e-9);
end
rng(oldRandomState);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0

    %% Fails because start has only two columns
    fcn_PlannerTools_planStraightPath([0 0],[1 1 2 -1 1],zeros(0,5),struct([]));

    %% Fails because FigNum is given both by position and by name
    fcn_PlannerTools_planStraightPath([0 0 1 -1 1],[1 1 2 -1 1],zeros(0,5),struct([]),1,FigNum=1);

end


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
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_makeBoxMap
function polytopes = fcn_INTERNAL_makeBoxMap()
% Ten boxes of side 1, on whole numbers. Some share a side, some touch at a
% corner, and some stand alone
lowerLeftCorners = [1 1; 2 1; 3 1; 2 2; 5 1; 6 2; 5 3; 1 5; 1 6; 4 5];
for ith_box = size(lowerLeftCorners,1):-1:1 % last first, so the list has its full size at once
    polytopes(ith_box) = fcn_INTERNAL_makePolytope(lowerLeftCorners(ith_box,:) + [0 0; 1 0; 1 1; 0 1], 0.5);
end
end % Ends fcn_INTERNAL_makeBoxMap

%% fcn_INTERNAL_makePolytope
function polytope = fcn_INTERNAL_makePolytope(corners, polytopeCost)
% One polytope from its corners (V x 2, in order around it) and its cost,
% with the fields the planners use. The mean is the average of the corners;
% the circle around it with radius max_radius holds the whole shape
closedCorners = [corners; corners(1,:)];
polytope.vertices   = closedCorners;
polytope.xv         = corners(:,1)';
polytope.yv         = corners(:,2)';
polytope.distances  = sqrt(sum(diff(closedCorners).^2,2))';
polytope.mean       = mean(corners,1);
polytope.area       = polyarea(corners(:,1),corners(:,2));
polytope.max_radius = max(sqrt(sum((corners-polytope.mean).^2,2)));
polytope.cost       = polytopeCost;
end % Ends fcn_INTERNAL_makePolytope

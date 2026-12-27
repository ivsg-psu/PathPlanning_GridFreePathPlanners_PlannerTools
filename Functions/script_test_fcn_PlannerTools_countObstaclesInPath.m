% script_test_fcn_PlannerTools_countObstaclesInPath.m
% tests fcn_PlannerTools_countObstaclesInPath.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% As script_test_fcn_BoundedAStar_countObstaclesInPath, in the BoundedAStar
% repo:
% 2025_08_25 by K. Hayes
% - First write of script
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with its function. The paths are written out in this script,
%   % so no library is needed
% - Tests the optional input given by position, by name, and both ways
% - Every section makes its own inputs, so it can be run by itself, as
%   % DebugTools' release check does
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added the cases with a tolerance: around, through and on a seam
% - Added case 20008: two seams with a turn between them stay two
% - Added BUG case 90007: a map without obstacles
% - Added case 20009: where the seams are

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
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

%% DEMO case: around one obstacle, then through another
figNum = 10001;
titleString = sprintf('DEMO case: around one obstacle, then through another');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The path, one point per row: [x y pointID obstacleID isEnd]. The start and
% the finish are on no obstacle, so their obstacle ID is -1
path = [
    0 0 1 -1 1;   % the start
    2 1 2  1 0;   % a corner of obstacle 1
    4 1 3  2 0;   % a corner of obstacle 2
    6 1 4  2 0;   % another corner of obstacle 2: the path went through it
    8 0 5 -1 1];  % the finish

% The call, exactly as you would type it:
%   path   - the path, defined above
%   FigNum - the figure to plot into (omit it for no plot)
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(path, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(numAround));
assert(isnumeric(numThrough));

% Check variable sizes
assert(isscalar(numAround));
assert(isscalar(numThrough));

% Check variable values
assert(isequal(numAround,1));
assert(isequal(numThrough,1));

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));


%% DEMO case: along an edge, on a seam and through, told apart by a tolerance
figNum = 10002;
titleString = sprintf('DEMO case: along an edge, on a seam and through, told apart by a tolerance');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The obstacles: a long box, a square on top of it at the right, and a
% square further on. (For automatic testing only: the function that makes
% them is at the end of this script)
polytopes = fcn_INTERNAL_makePolytopes({ ...
    [0 0; 4 0; 4 1; 0 1]; ...
    [2 1; 4 1; 4 2; 2 2]; ...
    [6 0.5; 7 0.5; 7 1.5; 6 1.5]});

% The path, one point per row: [x y pointID obstacleID isEnd]. It follows the
% top of the long box, and goes between the box and the square on top of it.
% Then it goes straight through the last square
path = [
    -1 1 1 -1 1;   % the start
     0 1 2  1 0;   % a corner of the long box
     4 1 3  1 0;   % another corner of the long box
     8 1 4 -1 1];  % the finish

% The call, exactly as you would type it:
%   path      - the path, defined above
%   Polytopes - the obstacles, defined above
%   Tolerance - how far to look to the left and right of the path, in the
%               units of the map
%   FigNum    - the figure to plot into (omit it for no plot)
[numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(path, ...
    Polytopes=polytopes, Tolerance=0.01, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types and sizes
assert(isnumeric(numOnSeam));
assert(isscalar(numOnSeam));

% Check variable values. Around the long box (free above it from x = 0 to
% 2), on the seam between it and the square on it, through the last square
assert(isequal([numAround numThrough numOnSeam],[1 1 1]));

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

%% TEST case: short paths
figNum = 20001;
titleString = sprintf('TEST case: short paths');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Straight from the start to the finish: no obstacles. The plot works too
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath([0 0 1 -1 1; 5 0 2 -1 1], FigNum=figNum);
assert(isequal([numAround numThrough],[0 0]));
assert(~isempty(findobj(figHandle,'Type','axes')));

% The start alone
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath([0 0 1 -1 1]);
assert(isequal([numAround numThrough],[0 0]));

% Around one obstacle
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath([0 0 1 -1 1; 2 1 2 1 0; 5 0 3 -1 1]);
assert(isequal([numAround numThrough],[1 0]));

%% TEST case: a long route, laid out like the one in BoundedAStar's test
figNum = 20002;
titleString = sprintf('TEST case: a long route, laid out like the one in BoundedAStar''s test');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% How the counting works, as it was in BoundedAStar:
% - the start is given twice here, and the second one counts as one "around"
% - three corners in a row on obstacle 9 count as one "through" (the first
%   two) and one "around" (the third)
route = fcn_INTERNAL_makeRoute();
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(route);
assert(isequal(numAround,2));
assert(isequal(numThrough,4));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the optional input by position and by name gives the same
figNum = 20003;
titleString = sprintf('TEST case: the optional input by position and by name gives the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

route = fcn_INTERNAL_makeRoute();
[aroundByName, throughByName]         = fcn_PlannerTools_countObstaclesInPath(route,FigNum=-1);
[aroundByPosition, throughByPosition] = fcn_PlannerTools_countObstaclesInPath(route,-1);
assert(isequal([aroundByName throughByName],[2 4]));
assert(isequal([aroundByPosition throughByPosition],[2 4]));

% Both forms plot into the figure they are given
for ith_form = 1:2
    if 1==ith_form
        fcn_PlannerTools_countObstaclesInPath(route,figNum);
    else
        fcn_PlannerTools_countObstaclesInPath(route,'FigNum',figNum);
    end
    figHandle = findall(groot,'Type','figure','Number',figNum);
    assert(~isempty(findobj(figHandle,'Type','axes')));
    close(figHandle);
end

% Given both ways is an error, in fast mode too, and even when equal
errorID = '';
try
    fcn_PlannerTools_countObstaclesInPath(route,-1,FigNum=-1);
catch ME
    errorID = ME.identifier;
end
assert(strcmp(errorID,'PlannerTools:countObstaclesInPath:givenTwice'));

% Make sure plot did NOT stay open
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: with a tolerance, small maps with answers worked out by hand
figNum = 20005;
titleString = sprintf('TEST case: with a tolerance, small maps with answers worked out by hand');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Squares are given as [left bottom width height]. The rule and the reasons
% are in Documents/Documentation_PlannerTools_seamCount.md
unitSquare = [0 0 1 1];
handCases = {
    % what it is                                     obstacles                       path                        d     [around through seam]
    'along the side of one square',                  unitSquare,                     [-1 1; 0 1; 1 1; 3 1],      0.2,  [1 0 0];
    'the same path, not cut at the corners',         unitSquare,                     [-1 1; 3 1],                0.2,  [1 0 0];
    'along two sides of one square',                 unitSquare,                     [-1 1; 1 1; 1 -1],          0.2,  [1 0 0];
    'touches one corner only',                       unitSquare,                     [0 2; 2 0],                 0.2,  [1 0 0];
    'beside a square, nearer than d, not touching',  unitSquare,                     [-1 1.1; 3 1.1],            0.2,  [0 0 0];
    'along a side that two squares share',           [unitSquare; 0 1 1 1],          [-1 1; 3 1],                0.2,  [0 0 1];
    'down the middle of a gap of 0.1',               [unitSquare; 0 1.1 1 1],        [-1 1.05; 3 1.05],          0.2,  [0 0 1];
    'the same gap, smaller d',                       [unitSquare; 0 1.1 1 1],        [-1 1.05; 3 1.05],          0.04, [0 0 0];
    'along one side of a gap of 0.25',               [unitSquare; 0 1.25 1 1],       [-1 1; 3 1],                0.3,  [0 0 1];
    'the same gap, d exactly its width: room',       [unitSquare; 0 1.25 1 1],       [-1 1; 3 1],                0.25, [1 0 0];
    'touching corners, path across the pair',        [unitSquare; 1 1 1 1],          [0 2; 2 0],                 0.2,  [0 0 1];
    'touching corners, path along their edges',      [unitSquare; 1 1 1 1],          [-1 1; 3 1],                0.2,  [2 0 1];
    'touching corners, path turns at the point',     [unitSquare; 1 1 1 1],          [-1 1; 1 1; 1 -1],          0.2,  [1 0 1];
    'corners 0.1 apart, path along their edges',     [unitSquare; 1.1 1 1 1],        [-1 1; 3 1],                0.2,  [2 0 1];
    'the same corners, smaller d',                   [unitSquare; 1.1 1 1 1],        [-1 1; 3 1],                0.05, [2 0 0];
    'nearly touching corners, path turns there',     [unitSquare; 1.05 1.05 1 1],    [-1 1; 1 1; 1 -1],          0.2,  [1 0 1];
    'the same turn, smaller d',                      [unitSquare; 1.05 1.05 1 1],    [-1 1; 1 1; 1 -1],          0.05, [1 0 0];
    'one on its right, then one on its left',        [unitSquare; 1.5 1 1 1],        [-1 1; 4 1],                0.2,  [2 0 0];
    'one on its left, then one on its right',        [0 1 1 1; 1.5 0 1 1],           [-1 1; 4 1],                0.2,  [2 0 0];
    'inner corner: along one, then up the next',     [unitSquare; 1 0 1 2],          [-1 1; 1 1; 1 3],           0.2,  [2 0 0];
    'straight through a square',                     unitSquare,                     [-1 0.5; 3 0.5],            0.2,  [0 1 0];
    'corner to corner, through the inside',          unitSquare,                     [-1 -1; 0 0; 1 1; 2 2],     0.2,  [0 1 0];
    'through, with an obstacle beside it',           [unitSquare; 0 1 1 1],          [-1 0.9; 3 0.9],            0.2,  [0 1 0];
    'through one square into the next',              [unitSquare; 1 0 1 1],          [-1 0.5; 3 0.5],            0.2,  [0 2 0];
    'one long box below, three squares above',       [0 0 3 1; 0 1 1 1; 1 1 1 1; 2 1 1 1], [-1 1; 4 1],          0.2,  [0 0 1];
    'the same, path cut into more points',           [0 0 3 1; 0 1 1 1; 1 1 1 1; 2 1 1 1], [-1 1; 0.5 1; 1 1; 1.5 1; 4 1], 0.2, [0 0 1];
    'a square on the middle of a long box',          [0 0 3 1; 1 1 1 1],             [-1 1; 4 1],                0.2,  [1 0 1];
    'two squares on a long box, far apart',          [0 0 5 1; 1 1 1 1; 3 1 1 1],    [-1 1; 6 1],                0.2,  [1 0 2];
    'turns sharply back beside two close boxes',    [0 1 0.1 1; 0.15 1 0.1 1],     [-1 0.9; 0.3 0.9; -1 0.85], 0.3,  [0 0 0];
    'touches a corner and turns sharply away',     unitSquare,                     [5 2; 0 1; 4 3],            1.2,  [1 0 0];
    'touches a corner and goes straight back',     unitSquare,                     [2 2; 1 1; 2 2],            0.2,  [1 0 0];
    'goes straight at a side and ends there',        unitSquare,                     [0.5 3; 0.5 1],             0.2,  [1 0 0];
    'the start is given twice',                      unitSquare,                     [-1 1; -1 1; 3 1],          0.2,  [1 0 0];
    'meets nothing',                                 unitSquare,                     [-1 5; 3 5],                0.2,  [0 0 0]};

% Each is also tried backwards, turned by 30 degrees, and made 1000 times
% larger: the counts must stay the same
turn = [cosd(30) sind(30); -sind(30) cosd(30)];
for ith_case = 1:size(handCases,1)
    [caseName, boxes, pathXY, tolerance, expected] = handCases{ith_case,:};
    for ith_way = 1:4
        moveXY = @(xy) xy;
        thisPath = pathXY;
        thisTolerance = tolerance;
        if 2==ith_way
            thisPath = flipud(pathXY);
        elseif 3==ith_way
            moveXY = @(xy) xy*turn + [5 -2];
        elseif 4==ith_way
            moveXY = @(xy) 1000*xy;
            thisTolerance = 1000*tolerance;
        end
        polytopes = fcn_INTERNAL_makeBoxes(boxes, moveXY);
        path = fcn_INTERNAL_makePath(moveXY(thisPath));
        counts = zeros(1,3);
        [counts(1), counts(2), counts(3)] = fcn_PlannerTools_countObstaclesInPath(path, Polytopes=polytopes, Tolerance=thisTolerance);
        assert(isequal(counts,expected), '%s (way %.0f): got %s, not %s', caseName, ith_way, mat2str(counts), mat2str(expected));
    end
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: with no tolerance, the counts are as before
figNum = 20006;
titleString = sprintf('TEST case: with no tolerance, the counts are as before');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Along a side, by the obstacle IDs alone: counted as through, and the seams
% are not looked at. The same when the obstacles are given for the plot
path = [-1 1 1 -1 1; 0 1 2 1 0; 1 1 3 1 0; 3 1 4 -1 1];
polytopes = fcn_INTERNAL_makePolytopes({[0 0; 1 0; 1 1; 0 1]});
[numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(path);
assert(isequal([numAround numThrough],[0 1]));
assert(isempty(numOnSeam));
[numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(path, Polytopes=polytopes);
assert(isequal([numAround numThrough],[0 1]));
assert(isempty(numOnSeam));

% The long route, with the new inputs given as []
route = fcn_INTERNAL_makeRoute();
[numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(route,[],[],[]);
assert(isequal([numAround numThrough],[2 4]));
assert(isempty(numOnSeam));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: polytopes and tolerance by position and by name give the same
figNum = 20007;
titleString = sprintf('TEST case: polytopes and tolerance by position and by name give the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_INTERNAL_makeBoxes([0 0 1 1; 1 1 1 1], @(xy) xy);
path = fcn_INTERNAL_makePath([-1 1; 3 1]);
byName     = cell(1,3);
byPosition = cell(1,3);
[byName{:}]     = fcn_PlannerTools_countObstaclesInPath(path, 'Polytopes',polytopes, 'Tolerance',0.2, 'FigNum',-1);
[byPosition{:}] = fcn_PlannerTools_countObstaclesInPath(path, -1, polytopes, 0.2);
assert(isequal(byName,{2,0,1}));
assert(isequal(byName,byPosition));

% Each input given both ways is an error, in fast mode too
twiceCases = {
    {-1,polytopes,[],'Polytopes',polytopes,'Tolerance',0.2};
    {-1,polytopes,0.2,'Tolerance',0.2}};
for ith_case = 1:length(twiceCases)
    errorID = 'no error';
    try
        fcn_PlannerTools_countObstaclesInPath(path, twiceCases{ith_case}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID,'PlannerTools:countObstaclesInPath:givenTwice'), 'case %.0f: %s', ith_case, errorID);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: with a tolerance, two seams with a turn between them stay two
figNum = 20008;
titleString = sprintf('TEST case: with a tolerance, two seams with a turn between them stay two');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% The path comes down between a diamond (on its left) and a box (on its
% right), which are 1 apart: the first seam. It turns sharply right at
% [4 2]. Then it goes between that box, now above it, and a box below it,
% also 1 apart: the second seam. Between the two there is room above it. The
% two were once joined into one, as the look for the first gap reached
% around the turn
polytopes = fcn_INTERNAL_makePolytopes({ ...
    [4.5 2; 5 2.5; 4.5 3; 4 2.5]; ... % the diamond
    [2 2; 3 2; 3 3; 2 3]; ...         % the box above
    [3 0; 4 0; 4 1; 3 1]});           % the box below
pathXY = [2 5; 4 2; 0 1];
for ith_way = 1:2 % forward, then backwards
    path = fcn_INTERNAL_makePath(pathXY);
    [numAround, numThrough, numOnSeam] = fcn_PlannerTools_countObstaclesInPath(path, Polytopes=polytopes, Tolerance=1.2);
    assert(isequal([numAround numThrough numOnSeam],[0 0 2]), 'way %.0f: %.0f seams', ith_way, numOnSeam);
    pathXY = flipud(pathXY);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

goodPath = [0 0 1 -1 1; 5 0 2 -1 1];
square = fcn_INTERNAL_makePolytopes({[0 0; 1 0; 1 1; 0 1]});
arrowhead = fcn_INTERNAL_makePolytopes({[0 0; 2 1; 0 2; 1 1]});
badCases = {
    {[0 0 1 -1]},              'PlannerTools:countObstaclesInPath:badPath';   % four columns
    {'abcde'},                 'PlannerTools:countObstaclesInPath:badPath';   % not numbers
    {[0 NaN 1 -1 1]},          'PlannerTools:countObstaclesInPath:badPath';   % a NaN
    {zeros(0,5)},              'PlannerTools:countObstaclesInPath:badPath';   % no points
    {[0 0 1 3 1]},             'PlannerTools:countObstaclesInPath:badStart';  % starts on an obstacle
    {[0 0 1 3 1],'FigNum',-1}, 'PlannerTools:countObstaclesInPath:badStart';  % the same, in fast mode
    {goodPath,'Tolerance',0.1},                       'PlannerTools:countObstaclesInPath:badPolytopes';  % no obstacles
    {goodPath,'Tolerance',0.1,'Polytopes',5},         'PlannerTools:countObstaclesInPath:badPolytopes';  % not a structure
    {goodPath,'Tolerance',0.1,'Polytopes',arrowhead}, 'PlannerTools:countObstaclesInPath:notConvex';     % a corner points inward
    {goodPath,'Tolerance',0,'Polytopes',square},      'PlannerTools:countObstaclesInPath:badTolerance';  % must be more than 0
    {goodPath,'Tolerance',[1 2],'Polytopes',square},  'PlannerTools:countObstaclesInPath:badTolerance'}; % two values
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_PlannerTools_countObstaclesInPath(badCases{ith_case,1}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID, badCases{ith_case,2}), 'case %.0f: %s', ith_case, errorID);
end

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: with a tolerance, where the seams are
figNum = 20009;
titleString = sprintf('TEST case: with a tolerance, where the seams are');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Each row of seamRanges is [from to], as distances along the path
handCases = {
    % what it is                               obstacles                             path                       d     where
    'along a side that two squares share',     [0 0 1 1; 0 1 1 1],                   [-1 1; 3 1],               0.2,  [1 2];
    'the same, path cut into more points',     [0 0 1 1; 0 1 1 1],                   [-1 1; 0.5 1; 0.5 1; 3 1], 0.2,  [1 2];
    'two squares on a long box, far apart',    [0 0 5 1; 1 1 1 1; 3 1 1 1],          [-1 1; 6 1],               0.2,  [2 3; 4 5];
    'a seam of no length, at touching corners',[0 0 1 1; 1 1 1 1],                   [-1 1; 3 1],               0.2,  [2 2];
    'a seam that ends inside a square',        [0 0 1 1; 0 1 1 1; 1 0.5 1 1],        [-1 1; 3 1],               0.2,  [1 2];
    'the second leg is on the seam',           [0 0 1 1; 0 1 1 1],                   [-1 4; -1 1; 3 1],         0.2,  [4 5];
    'no seam',                                 [0 0 1 1],                            [-1 1; 3 1],               0.2,  zeros(0,2);
    'one point only',                          [0 0 1 1],                            [-1 1],                    0.2,  zeros(0,2)};
for ith_case = 1:size(handCases,1)
    [caseName, boxes, pathXY, tolerance, expected] = handCases{ith_case,:};
    [~, ~, numOnSeam, seamRanges] = fcn_PlannerTools_countObstaclesInPath(fcn_INTERNAL_makePath(pathXY), ...
        Polytopes=fcn_INTERNAL_makeBoxes(boxes, @(xy) xy), Tolerance=tolerance);
    assert(isequal(size(seamRanges),size(expected)), '%s: got %s', caseName, mat2str(seamRanges,4));
    assert(all(abs(seamRanges-expected)<1e-7,'all'), '%s: got %s', caseName, mat2str(seamRanges,4));
    assert(isequal(numOnSeam,size(expected,1)), caseName);
end

% Without a tolerance, the seams are not looked at
[~, ~, ~, seamRanges] = fcn_PlannerTools_countObstaclesInPath(fcn_INTERNAL_makePath([-1 1; 3 1]));
assert(isequal(seamRanges,[]));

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

route = fcn_INTERNAL_makeRoute();
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(route,FigNum=[]);
assert(isequal([numAround numThrough],[2 4]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

route = fcn_INTERNAL_makeRoute();
[numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(route,FigNum=-1);
assert(isequal([numAround numThrough],[2 4]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
route = fcn_INTERNAL_makeRoute();
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    numAround = fcn_PlannerTools_countObstaclesInPath(route,FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    numAround = fcn_PlannerTools_countObstaclesInPath(route,FigNum=-1);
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
        numAround = fcn_PlannerTools_countObstaclesInPath(route,FigNum=[]);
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

%% BUG case: with a tolerance, a map without obstacles was an error (B007)
figNum = 90007;
titleString = sprintf('BUG case: with a tolerance, a map without obstacles was an error (B007)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

path = fcn_INTERNAL_makePath([0 0; 5 0; 5 5]);
noObstacles = struct([]);
counts = nan(3,3);
[counts(1,1), counts(1,2), counts(1,3)] = fcn_PlannerTools_countObstaclesInPath(path, Polytopes=noObstacles, Tolerance=0.1);
[counts(2,1), counts(2,2), counts(2,3)] = fcn_PlannerTools_countObstaclesInPath(path, [], noObstacles, 0.1);
[counts(3,1), counts(3,2), counts(3,3)] = fcn_PlannerTools_countObstaclesInPath(path, Polytopes=noObstacles, Tolerance=0.1, FigNum=-1);
assert(isequal(counts,zeros(3,3)));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0

    %% Fails because the first point is on an obstacle
    fcn_PlannerTools_countObstaclesInPath([0 0 1 3 1]);

    %% Fails because FigNum is given both by position and by name
    fcn_PlannerTools_countObstaclesInPath([0 0 1 -1 1],1,FigNum=1);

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

%% fcn_INTERNAL_makeRoute
function route = fcn_INTERNAL_makeRoute()
% A route of 12 points. The obstacle IDs are what the function counts by
obstacleIDs = [-1 -1 9 9 9 4 4 2 2 7 7 -1]';
numPoints = length(obstacleIDs);
route = [(1:numPoints)' zeros(numPoints,1) (1:numPoints)' obstacleIDs zeros(numPoints,1)];
end % Ends fcn_INTERNAL_makeRoute

%% fcn_INTERNAL_makePath
function path = fcn_INTERNAL_makePath(pathXY)
% A path from its points alone. With a tolerance, only the first obstacle ID
% is used: -1, for the start
numPoints = size(pathXY,1);
path = [pathXY (1:numPoints)' -ones(numPoints,1) zeros(numPoints,1)];
end % Ends fcn_INTERNAL_makePath

%% fcn_INTERNAL_makeBoxes
function polytopes = fcn_INTERNAL_makeBoxes(boxes, moveXY)
% Boxes, one per row of [left bottom width height], as polytopes. moveXY
% turns, moves or stretches their corners
corners = cell(size(boxes,1),1);
for ith_box = 1:size(boxes,1)
    box = boxes(ith_box,:);
    corners{ith_box} = moveXY([box(1) box(2); box(1)+box(3) box(2); box(1)+box(3) box(2)+box(4); box(1) box(2)+box(4)]);
end
polytopes = fcn_INTERNAL_makePolytopes(corners);
end % Ends fcn_INTERNAL_makeBoxes

%% fcn_INTERNAL_makePolytopes
function polytopes = fcn_INTERNAL_makePolytopes(cornerLists)
% Polytopes from a cell array of corner lists (each V x 2, in order around
% the shape), with the fields the planners use. The mean is the average of
% the corners, which is the center for the boxes used here
for ith_poly = length(cornerLists):-1:1
    corners = cornerLists{ith_poly};
    closedCorners = [corners; corners(1,:)];
    center = mean(corners,1);
    polytopes(ith_poly) = struct( ...
        'vertices',   closedCorners, ...
        'xv',         corners(:,1)', ...
        'yv',         corners(:,2)', ...
        'distances',  sqrt(sum(diff(closedCorners).^2,2))', ...
        'mean',       center, ...
        'area',       polyarea(corners(:,1),corners(:,2)), ...
        'max_radius', max(sqrt(sum((corners-center).^2,2))));
end
end % Ends fcn_INTERNAL_makePolytopes

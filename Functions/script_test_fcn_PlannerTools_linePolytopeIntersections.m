% script_test_fcn_PlannerTools_linePolytopeIntersections.m
% tests fcn_PlannerTools_linePolytopeIntersections.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% As script_test_fcn_Visibility_linePolytopeIntersections, in the
% BoundedAStar repo:
% 2025_07_31 by K. Hayes
% - First write of script, from the example in the function's old header
% 2025_10_03 by K. Hayes
% - Fixed bug causing assertion in DEMO case 1 to fail
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with its function. The inputs that VGraph used to make are
%   % made in this script, so no library is needed, and the answers are
%   % worked out by hand
% - Tests the optional inputs given by position, by name, and both ways
% - Added BUG case 90001 for bug B001

% - Every section makes its own inputs, so it can be run by itself, as
%   % DebugTools' release check does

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

%% DEMO case: one line across one polytope
figNum = 10001;
titleString = sprintf('DEMO case: one line across one polytope');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The polytope: eight corners, and so eight edges. Edge 1 goes from corner 1
% to corner 2, and edge 8 from corner 8 back to corner 1
polytopes = fcn_INTERNAL_makePolytope([2 3; 3 2; 5 2; 6 3; 6 5; 5 6; 3 6; 2 5]);
xjP = polytopes.xv; % where each edge starts
yjP = polytopes.yv;
xjQ = [polytopes.xv(2:end) polytopes.xv(1)]; % where each edge ends
yjQ = [polytopes.yv(2:end) polytopes.yv(1)];

% The line, from start to finish: [x y pointID obstacleID isEnd]
start  = [0 0  9 -1 1];
finish = [8 8 10 -1 1];

% Which edges the line crosses (D), and how far along the line (di, from 0
% to 1). A planner gets these from the VGraph library; here they are written
% out: the line crosses edge 1 at [2.5 2.5] and edge 5 at [5.5 5.5]
D  = [1 0 0 0 1 0 0 0];
di = [2.5/8 0 0 0 5.5/8 0 0 0];
numIntersections = 2;

% The call, exactly as you would type it:
%   start(1), start(2)   - xiP and yiP, where the line starts
%   finish(1), finish(2) - xiQ and yiQ, where the line ends
%   xjP, yjP             - where each edge starts
%   D, di                - which edges are crossed, and how far along
%   numIntersections     - how many edges the line crosses
%   polytopes            - the polytope
%   EdgeEnds             - where each edge ends (only for the plot)
%   StartFinish          - the start and the finish (only for the plot)
%   FigNum               - the figure to plot into (omit it for no plot)
crossings = fcn_PlannerTools_linePolytopeIntersections(...
    start(1), start(2), finish(1), finish(2), xjP, yjP, D, di, numIntersections, polytopes, ...
    EdgeEnds=[xjQ; yjQ], StartFinish=[start; finish], FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isstruct(crossings));
assert(isequal(fieldnames(crossings),{'points';'index';'obstacles'}));

% Check variable sizes
assert(isequal(size(crossings),[1 1]));

% Check variable values
assert(isequal(crossings.points,[2.5 2.5; 5.5 5.5]));
assert(isequal(crossings.index,[1 5]));
assert(isequal(crossings.obstacles,[1 1]));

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

%% TEST case: two polytopes, and lines with none, one and four crossings
figNum = 20001;
titleString = sprintf('TEST case: two polytopes, and lines with none, one and four crossings');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Three lines, all at y = 4 or above the polytopes. Line 1 passes over
% everything, line 2 ends inside polytope 1, line 3 crosses both
[polytopes, edges] = fcn_INTERNAL_makeTwoPolytopeMap();
lineStarts = [0 9; 0 4;  0 4];
lineEnds   = [9 9; 4 4; 20 4];
[D, di, numIntersections] = fcn_INTERNAL_findCrossings(lineStarts, lineEnds, edges);
assert(isequal(numIntersections,[0; 1; 4])); % the map is as described above

crossings = fcn_PlannerTools_linePolytopeIntersections(...
    lineStarts(:,1), lineStarts(:,2), lineEnds(:,1), lineEnds(:,2), edges.xjP, edges.yjP, ...
    D, di, numIntersections, polytopes, EdgeEnds=[edges.xjQ; edges.yjQ], FigNum=figNum);

assert(isequal(size(crossings),[1 3]));

% Line 1: nothing
assert(isempty(crossings(1).points) && isempty(crossings(1).index) && isempty(crossings(1).obstacles));

% Line 2: into polytope 1 through its left edge
assert(max(abs(crossings(2).points - [2 4])) < 1e-10);
assert(isequal(crossings(2).index,8));
assert(isequal(crossings(2).obstacles,1));

% Line 3: in and out of both. The order is that of the edges
assert(max(max(abs(crossings(3).points - [6 4; 2 4; 12 4; 10 4]))) < 1e-10);
assert(isequal(crossings(3).index,[4 8 10 12]));
assert(isequal(crossings(3).obstacles,[1 1 2 2]));

% The plot works without StartFinish
assert(~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: a crossing with no fraction (NaN) is put at the edge's start
figNum = 20002;
titleString = sprintf('TEST case: a crossing with no fraction (NaN) is put at the edge''s start');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A line along the lower edge of polytope 2 (edge 9, from [10 3] to [12 3]),
% which also touches edge 10, at [12 3]
[polytopes, edges] = fcn_INTERNAL_makeTwoPolytopeMap();
D  = zeros(1,12);  D([9 10])  = 1;
di = zeros(1,12); di([9 10]) = [NaN 0.75];
crossings = fcn_PlannerTools_linePolytopeIntersections(9,3,13,3,edges.xjP,edges.yjP,D,di,2,polytopes);
assert(isequal(crossings.points,[10 3; 12 3]));
assert(isequal(crossings.index,[9 10]));
assert(isequal(crossings.obstacles,[2 2]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the optional inputs by position and by name give the same
figNum = 20003;
titleString = sprintf('TEST case: the optional inputs by position and by name give the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

[requiredInputs, edges] = fcn_INTERNAL_makeRequiredInputs();
edgeEnds = [edges.xjQ; edges.yjQ];
startFinish = [0 4 13 -1 1; 20 4 14 -1 1];

byName     = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'EdgeEnds',edgeEnds,'StartFinish',startFinish,'FigNum',-1);
byPosition = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},edgeEnds,startFinish,-1);
mixed      = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},edgeEnds,'FigNum',-1);
assert(isequal(length(byName.index),4));
assert(isequal(byName,byPosition));
assert(isequal(byName,mixed));

% Both forms draw the same things in the figure they are given
numDrawn = zeros(1,2);
for ith_form = 1:2
    if 1==ith_form
        fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},edgeEnds,startFinish,figNum);
    else
        fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'EdgeEnds',edgeEnds,'StartFinish',startFinish,'FigNum',figNum);
    end
    figHandle = findall(groot,'Type','figure','Number',figNum);
    numDrawn(ith_form) = length(findobj(figHandle,'Type','line')) + length(findobj(figHandle,'Type','patch'));
    close(figHandle);
end
% The polytopes (findobj sees only the one in the legend), the crossed edges,
% the line and the crossings
assert(isequal(numDrawn,[4 4]));

% Each input given both ways is an error, in fast mode too
twiceCases = {
    {edgeEnds,'EdgeEnds',edgeEnds,'FigNum',-1};
    {[],startFinish,'StartFinish',startFinish,'FigNum',-1};
    {[],[],-1,'FigNum',-1}};
for ith_case = 1:length(twiceCases)
    errorID = 'no error';
    try
        fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},twiceCases{ith_case}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID,'PlannerTools:linePolytopeIntersections:givenTwice'), 'case %.0f: %s', ith_case, errorID);
end

% Make sure plot did NOT stay open
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

requiredInputs = fcn_INTERNAL_makeRequiredInputs();
badValues = {
    1,  [0 0],   'PlannerTools:linePolytopeIntersections:badLines';     % xiP as a row
    2,  'a',     'PlannerTools:linePolytopeIntersections:badLines';     % yiP not a number
    3,  NaN,     'PlannerTools:linePolytopeIntersections:badLines';     % xiQ is NaN
    4,  [4 4],   'PlannerTools:linePolytopeIntersections:badLines';     % yiQ as a row
    10, [1 2 3], 'PlannerTools:linePolytopeIntersections:badPolytopes'};% polytopes not a structure
for ith_case = 1:size(badValues,1)
    badInputs = requiredInputs;
    badInputs{badValues{ith_case,1}} = badValues{ith_case,2};
    errorID = 'no error';
    try
        fcn_PlannerTools_linePolytopeIntersections(badInputs{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID, badValues{ith_case,3}), 'case %.0f: %s', ith_case, errorID);
end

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

requiredInputs = fcn_INTERNAL_makeRequiredInputs();
crossings = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'FigNum',[]);
assert(isequal(crossings.index,[4 8 10 12]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

requiredInputs = fcn_INTERNAL_makeRequiredInputs();
crossings = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'FigNum',-1);
assert(isequal(crossings.index,[4 8 10 12]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
requiredInputs = fcn_INTERNAL_makeRequiredInputs();
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    crossings = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'FigNum',[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    crossings = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'FigNum',-1);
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
        crossings = fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},'FigNum',[]);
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

%% BUG case: a line with fewer crossings than the line before it (B001)
figNum = 90001;
titleString = sprintf('BUG case: a line with fewer crossings than the line before it (B001)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Line 1 crosses four edges, line 2 only one, at [2 4]. Line 2 was given
% three extra points, worked out from fractions left over from line 1
[polytopes, edges] = fcn_INTERNAL_makeTwoPolytopeMap();
lineStarts = [ 0 4; 0 4];
lineEnds   = [20 4; 4 4];
[D, di, numIntersections] = fcn_INTERNAL_findCrossings(lineStarts, lineEnds, edges);
assert(isequal(numIntersections,[4; 1])); % the map is as described above
crossings = fcn_PlannerTools_linePolytopeIntersections(...
    lineStarts(:,1), lineStarts(:,2), lineEnds(:,1), lineEnds(:,2), edges.xjP, edges.yjP, ...
    D, di, numIntersections, polytopes);
assert(isequal(size(crossings(1).points),[4 2]));
assert(isequal(size(crossings(2).points),[1 2]), 'line 2 has %.0f points, not 1', size(crossings(2).points,1));
assert(max(abs(crossings(2).points - [2 4])) < 1e-10);
assert(isequal(crossings(2).index,8));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0

    %% Fails because xiP is a row
    fcn_PlannerTools_linePolytopeIntersections([0 0],4,20,4,edges.xjP,edges.yjP,D,di,numIntersections,polytopes);

    %% Fails because FigNum is given both by position and by name
    fcn_PlannerTools_linePolytopeIntersections(requiredInputs{:},[],[],1,'FigNum',1);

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

%% fcn_INTERNAL_makeRequiredInputs
function [requiredInputs, edges] = fcn_INTERNAL_makeRequiredInputs()
% The ten required inputs, in order, for one line at y = 4 that crosses both
% polytopes of the map
[polytopes, edges] = fcn_INTERNAL_makeTwoPolytopeMap();
[D, di, numIntersections] = fcn_INTERNAL_findCrossings([0 4],[20 4],edges);
requiredInputs = {0,4,20,4,edges.xjP,edges.yjP,D,di,numIntersections,polytopes};
end % Ends fcn_INTERNAL_makeRequiredInputs

%% fcn_INTERNAL_makeTwoPolytopeMap
function [polytopes, edges] = fcn_INTERNAL_makeTwoPolytopeMap()
% An eight-sided polytope (edges 1 to 8), and a square to its right (edges 9
% to 12). edges holds where each edge starts (xjP, yjP) and ends (xjQ, yjQ)
polytopes(1) = fcn_INTERNAL_makePolytope([2 3; 3 2; 5 2; 6 3; 6 5; 5 6; 3 6; 2 5]);
polytopes(2) = fcn_INTERNAL_makePolytope([10 3; 12 3; 12 5; 10 5]);
edges = struct('xjP',[],'yjP',[],'xjQ',[],'yjQ',[]);
for ith_poly = 1:length(polytopes)
    xv = polytopes(ith_poly).xv;
    yv = polytopes(ith_poly).yv;
    edges.xjP = [edges.xjP xv];
    edges.yjP = [edges.yjP yv];
    edges.xjQ = [edges.xjQ xv(2:end) xv(1)];
    edges.yjQ = [edges.yjQ yv(2:end) yv(1)];
end
end % Ends fcn_INTERNAL_makeTwoPolytopeMap

%% fcn_INTERNAL_findCrossings
function [D, di, numIntersections] = fcn_INTERNAL_findCrossings(lineStarts, lineEnds, edges)
% Which edges each line crosses (D), and how far along the line (di, from 0
% to 1): the inputs a planner gets from the VGraph library. Both the line
% and the edge are written as start + fraction * vector, and solved for the
% two fractions. Parallel lines never cross here
dxLine = lineEnds(:,1) - lineStarts(:,1);
dyLine = lineEnds(:,2) - lineStarts(:,2);
dxEdge = edges.xjQ - edges.xjP;
dyEdge = edges.yjQ - edges.yjP;
xGap = edges.xjP - lineStarts(:,1);
yGap = edges.yjP - lineStarts(:,2);
divisor = dxLine.*dyEdge - dyLine.*dxEdge;
di           = (xGap.*dyEdge - yGap.*dxEdge)./divisor;
edgeFraction = (xGap.*dyLine - yGap.*dxLine)./divisor;
D = double(divisor~=0 & di>=0 & di<=1 & edgeFraction>=0 & edgeFraction<=1);
numIntersections = sum(D,2);
end % Ends fcn_INTERNAL_findCrossings

%% fcn_INTERNAL_makePolytope
function polytope = fcn_INTERNAL_makePolytope(corners)
% One polytope from its corners (V x 2, in order around it), with the fields
% the planners use. The mean is the average of the corners, which is the
% center for the regular shapes used here
closedCorners = [corners; corners(1,:)];
polytope.vertices   = closedCorners;
polytope.xv         = corners(:,1)';
polytope.yv         = corners(:,2)';
polytope.distances  = sqrt(sum(diff(closedCorners).^2,2))';
polytope.mean       = mean(corners,1);
polytope.area       = polyarea(corners(:,1),corners(:,2));
polytope.max_radius = max(sqrt(sum((corners-polytope.mean).^2,2)));
end % Ends fcn_INTERNAL_makePolytope

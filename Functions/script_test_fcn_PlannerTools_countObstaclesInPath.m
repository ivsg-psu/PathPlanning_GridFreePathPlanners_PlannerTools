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

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

badCases = {
    {[0 0 1 -1]},              'PlannerTools:countObstaclesInPath:badPath';   % four columns
    {'abcde'},                 'PlannerTools:countObstaclesInPath:badPath';   % not numbers
    {[0 NaN 1 -1 1]},          'PlannerTools:countObstaclesInPath:badPath';   % a NaN
    {zeros(0,5)},              'PlannerTools:countObstaclesInPath:badPath';   % no points
    {[0 0 1 3 1]},             'PlannerTools:countObstaclesInPath:badStart';  % starts on an obstacle
    {[0 0 1 3 1],'FigNum',-1}, 'PlannerTools:countObstaclesInPath:badStart'}; % the same, in fast mode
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

%% BUG
% (none yet)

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

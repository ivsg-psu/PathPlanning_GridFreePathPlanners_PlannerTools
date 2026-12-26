% script_test_fcn_PlannerTools_polytopesNearLine.m
% tests fcn_PlannerTools_polytopesNearLine.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% As script_test_fcn_BoundedAStar_polytopesNearLine, in the BoundedAStar
% repo:
% 2025_08_05 by K. Hayes
% - Initial write of script
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with its function. The map is made in this script, so no
%   % library is needed, and the answers are worked out by hand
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

%% DEMO case: the obstacles along a straight line
figNum = 10001;
titleString = sprintf('DEMO case: the obstacles along a straight line');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The map: 25 eight-sided obstacles of radius 3, in 5 rows of 5, 10 apart
polytopes = fcn_INTERNAL_makeGridMap();

% Start and finish: [x y pointID obstacleID isEnd]. Only x and y matter here
start  = [ 0 16 201 -1 1];
finish = [30 16 202 -1 1];

% The call, exactly as you would type it:
%   start, finish - the ends of the line, defined above
%   polytopes     - the obstacles, defined above
%   FigNum        - the figure to plot into (omit it for no plot)
closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isstruct(closePolytopes));
assert(isequal(fieldnames(closePolytopes),fieldnames(polytopes)));

% Check variable sizes
assert(isequal(size(closePolytopes),[1 3]));

% Check variable values. The line at y = 16 passes 1 from the centers of the
% row at y = 15, and 9 from the next row. It ends at x = 30, so it does not
% reach the obstacle at x = 35, which begins at x = 32
assert(max(abs([closePolytopes.mean] - [5 15 15 15 25 15])) < 1e-10);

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

%% TEST case: a line that comes near nothing gives an empty result
figNum = 20001;
titleString = sprintf('TEST case: a line that comes near nothing gives an empty result');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

polytopes = fcn_INTERNAL_makeGridMap();
closePolytopes = fcn_PlannerTools_polytopesNearLine([0 -20 0 -1 1],[50 -20 0 -1 1],polytopes,FigNum=figNum);
assert(isstruct(closePolytopes));
assert(isempty(closePolytopes));

% The plot works with nothing close
assert(~isempty(findobj(figHandle,'Type','axes')));

%% TEST case: the circle around a polytope decides, not its corners
figNum = 20002;
titleString = sprintf('TEST case: the circle around a polytope decides, not its corners');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% A square of side 2 around [0 0]: its circle has radius 1.414
square = fcn_INTERNAL_makePolytope([-1 -1; 1 -1; 1 1; -1 1]);

% At y = 1.2 the line misses the square but crosses its circle: kept
closePolytopes = fcn_PlannerTools_polytopesNearLine([-5 1.2 0 -1 1],[5 1.2 0 -1 1],square);
assert(isequal(length(closePolytopes),1));

% At y = 1.5 it misses the circle too: left out
closePolytopes = fcn_PlannerTools_polytopesNearLine([-5 1.5 0 -1 1],[5 1.5 0 -1 1],square);
assert(isempty(closePolytopes));

% Wholly before the start, or past the finish: left out
assert(isempty(fcn_PlannerTools_polytopesNearLine([2 0 0 -1 1],[5 0 0 -1 1],square)));
assert(isempty(fcn_PlannerTools_polytopesNearLine([-5 0 0 -1 1],[-2 0 0 -1 1],square)));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the optional input by position and by name gives the same
figNum = 20003;
titleString = sprintf('TEST case: the optional input by position and by name gives the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_INTERNAL_makeGridMap();
start  = [0 0 0 -1 1];
finish = [50 40 0 -1 1];
closeByName     = fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,FigNum=-1);
closeByPosition = fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,-1);
assert(~isempty(closeByName));
assert(isequal(closeByName,closeByPosition));

% Both forms plot into the figure they are given
for ith_form = 1:2
    if 1==ith_form
        fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,figNum);
    else
        fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,'FigNum',figNum);
    end
    figHandle = findall(groot,'Type','figure','Number',figNum);
    assert(~isempty(findobj(figHandle,'Type','axes')));
    close(figHandle);
end

% Given both ways is an error, in fast mode too, and even when equal
errorID = '';
try
    fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,-1,FigNum=-1);
catch ME
    errorID = ME.identifier;
end
assert(strcmp(errorID,'PlannerTools:polytopesNearLine:givenTwice'));

% Make sure plot did NOT stay open
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20004;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

polytopes = fcn_INTERNAL_makeGridMap();
start  = [0 0 0 -1 1];
finish = [50 40 0 -1 1];
badCases = {
    {[0 0],start,polytopes},          'PlannerTools:polytopesNearLine:badStart';     % too few columns
    {[0 NaN 0 0 0],start,polytopes},  'PlannerTools:polytopesNearLine:badStart';     % a NaN
    {start,'abcde',polytopes},        'PlannerTools:polytopesNearLine:badFinish';    % not numbers
    {start,finish,[1 2 3]},           'PlannerTools:polytopesNearLine:badPolytopes'; % not a structure
    {start,finish,struct('xv',1)},    'PlannerTools:polytopesNearLine:badPolytopes'};% fields missing
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_PlannerTools_polytopesNearLine(badCases{ith_case,1}{:});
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

polytopes = fcn_INTERNAL_makeGridMap();
closePolytopes = fcn_PlannerTools_polytopesNearLine([0 16 0 -1 1],[30 16 0 -1 1],polytopes,FigNum=[]);
assert(isequal(length(closePolytopes),3));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

polytopes = fcn_INTERNAL_makeGridMap();
closePolytopes = fcn_PlannerTools_polytopesNearLine([0 16 0 -1 1],[30 16 0 -1 1],polytopes,FigNum=-1);
assert(isequal(length(closePolytopes),3));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
polytopes = fcn_INTERNAL_makeGridMap();
start  = [0 16 0 -1 1];
finish = [30 16 0 -1 1];
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    closePolytopes = fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    closePolytopes = fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,FigNum=-1);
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
        closePolytopes = fcn_PlannerTools_polytopesNearLine(start,finish,polytopes,FigNum=[]);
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

    %% Fails because start has only two columns
    fcn_PlannerTools_polytopesNearLine([0 0],[1 1 0 -1 1],polytopes);

    %% Fails because FigNum is given both by position and by name
    fcn_PlannerTools_polytopesNearLine([0 0 0 -1 1],[1 1 0 -1 1],polytopes,1,FigNum=1);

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

%% fcn_INTERNAL_makeGridMap
function polytopes = fcn_INTERNAL_makeGridMap()
% 25 eight-sided polytopes of radius 3, in 5 rows of 5, centers 10 apart,
% the first at [5 5]. The order goes along each row, lowest row first
angles = (0:7)'*pi/4;
for ith_row = 1:5
    for jth_column = 1:5
        center = [10*jth_column-5, 10*ith_row-5];
        polytopes((ith_row-1)*5+jth_column) = ...
            fcn_INTERNAL_makePolytope(center + 3*[cos(angles) sin(angles)]); %#ok<AGROW>
    end
end
end % Ends fcn_INTERNAL_makeGridMap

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

% script_test_fcn_PlannerTools_calculatePointToLineDistSquared.m
% tests fcn_PlannerTools_calculatePointToLineDistSquared.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% As script_test_fcn_BoundedAStar_calculatePointToLineDistSquared, in the
% BoundedAStar repo:
% 2025_08_15 by K. Hayes
% - Initial write of script
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with its function. Checks values, not only sizes, against
%   % answers worked out by hand
% - Tests the optional input given by position, by name, and both ways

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

%% DEMO case: distances of three points to a line in 3D
figNum = 10001;
titleString = sprintf('DEMO case: distances of three points to a line in 3D');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

points    = [1 1 1; 10 10 0; 1 8 3]; % one point per row: x, y, z
lineStart = [0 0 0];                 % one point on the line
lineEnd   = [10 10 10];              % another point on the line

% The call, exactly as you would type it:
%   points    - the points, defined above
%   lineStart - one point on the line
%   lineEnd   - another point on the line
%   FigNum    - the figure to plot into (omit it for no plot)
distSquared = fcn_PlannerTools_calculatePointToLineDistSquared(points, lineStart, lineEnd, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(distSquared));

% Check variable sizes
assert(isequal(size(distSquared),[3 1]));

% Check variable values. By Pythagoras: the squared length of each point's
% vector, less the squared length of its part along the line
assert(max(abs(distSquared - [0; 200-400/3; 74-144/3])) < 1e-10);

% Make sure plot opened up
assert(~isempty(findobj(figHandle,'Type','axes')));

%% DEMO case: which side of a line in the x-y plane
figNum = 10002;
titleString = sprintf('DEMO case: which side of a line in the x-y plane');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

points    = [1 3; 2 -2; 9 0]; % one point per row: x, y
lineStart = [0 0];            % one point on the line
lineEnd   = [4 0];            % another point on the line

% The call, exactly as you would type it (inputs as above). The third column
% of crossSign says the side: 1 left, -1 right, 0 on the line
[distSquared, crossSign] = fcn_PlannerTools_calculatePointToLineDistSquared(points, lineStart, lineEnd, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(distSquared));
assert(isnumeric(crossSign));

% Check variable sizes
assert(isequal(size(distSquared),[3 1]));
assert(isequal(size(crossSign),[3 3]));

% Check variable values. The last point is past the end of the segment, but
% on the line, so its distance is 0
assert(isequal(distSquared,[9; 4; 0]));
assert(isequal(crossSign,[0 0 1; 0 0 -1; 0 0 0]));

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

%% TEST case: rows and columns, 2 and 3 coordinates, all give the same
figNum = 20001;
titleString = sprintf('TEST case: rows and columns, 2 and 3 coordinates, all give the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

assert(isequal(fcn_PlannerTools_calculatePointToLineDistSquared([1 3 0],[0 0 0],[4 0 0]),9));
assert(isequal(fcn_PlannerTools_calculatePointToLineDistSquared([1 3],[0 0],[4 0]),9));
assert(isequal(fcn_PlannerTools_calculatePointToLineDistSquared([1; 3],[0; 0],[4; 0]),9));
assert(isequal(fcn_PlannerTools_calculatePointToLineDistSquared([1; 3; 0],[0; 0; 0],[4; 0; 0]),9));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the optional input by position and by name gives the same
figNum = 20002;
titleString = sprintf('TEST case: the optional input by position and by name gives the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

points = [1 1 1; 10 10 0; 1 8 3];
[distByName, signByName]         = fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0 0],[10 10 10],FigNum=-1);
[distByPosition, signByPosition] = fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0 0],[10 10 10],-1);
assert(isequal(distByName,distByPosition));
assert(isequal(signByName,signByPosition));

% Both forms plot into the figure they are given
for ith_form = 1:2
    if 1==ith_form
        fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0 0],[10 10 10],figNum);
    else
        fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0 0],[10 10 10],'FigNum',figNum);
    end
    figHandle = findall(groot,'Type','figure','Number',figNum);
    assert(~isempty(findobj(figHandle,'Type','axes')));
    close(figHandle);
end

% Given both ways is an error, in fast mode too, and even when equal
errorID = '';
try
    fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0 0],[10 10 10],-1,FigNum=-1);
catch ME
    errorID = ME.identifier;
end
assert(strcmp(errorID,'PlannerTools:calculatePointToLineDistSquared:givenTwice'));

% Make sure plot did NOT stay open
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20003;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

badCases = {
    {'abc',[0 0 0],[1 1 1]},         'PlannerTools:calculatePointToLineDistSquared:badPoints'; % not numbers
    {[1 2 3 4],[0 0 0],[1 1 1]},     'PlannerTools:calculatePointToLineDistSquared:badPoints'; % four columns
    {[1 2 3],'abc',[1 1 1]},         'PlannerTools:calculatePointToLineDistSquared:badLine';   % not numbers
    {[1 2 3],[0 0 0 0],[1 1 1]},     'PlannerTools:calculatePointToLineDistSquared:badSize';   % four coordinates
    {[1 2 3],[0 0 0],[1 1 1; 2 2 2]},'PlannerTools:calculatePointToLineDistSquared:badSize'};  % two points
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_PlannerTools_calculatePointToLineDistSquared(badCases{ith_case,1}{:});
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

distSquared = fcn_PlannerTools_calculatePointToLineDistSquared([1 3; 2 -2; 9 0],[0 0],[4 0],FigNum=[]);
assert(isequal(distSquared,[9; 4; 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

distSquared = fcn_PlannerTools_calculatePointToLineDistSquared([1 3; 2 -2; 9 0],[0 0],[4 0],FigNum=-1);
assert(isequal(distSquared,[9; 4; 0]));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
points = [1 3; 2 -2; 9 0];
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    distSquared = fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0],[4 0],FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    distSquared = fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0],[4 0],FigNum=-1);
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
        distSquared = fcn_PlannerTools_calculatePointToLineDistSquared(points,[0 0],[4 0],FigNum=[]);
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

    %% Fails because points has four columns
    fcn_PlannerTools_calculatePointToLineDistSquared([1 2 3 4],[0 0 0],[1 1 1]);

    %% Fails because FigNum is given both by position and by name
    fcn_PlannerTools_calculatePointToLineDistSquared([1 2 3],[0 0 0],[1 1 1],1,FigNum=1);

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

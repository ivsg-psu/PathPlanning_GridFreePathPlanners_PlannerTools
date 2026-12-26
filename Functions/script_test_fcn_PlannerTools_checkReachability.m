% script_test_fcn_PlannerTools_checkReachability.m
% tests fcn_PlannerTools_checkReachability.m
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% As script_test_fcn_BoundedAStar_checkReachability, in the BoundedAStar
% repo:
% 2025_08_12 by K. Hayes
% - First write of script
% 2025_11_06 by S. Brennan
% - Replaced deprecated function calls, saved the slow test data to a file
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Added a case with only the 3 required inputs (BoundedAStar's bug B003)
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here with its function. The graphs are written out in this script,
%   % so no library and no data file is needed
% - The fast mode cases now test this function (they tested a VGraph one)
% - Tests the optional inputs given by position, by name, and both ways
% - Added BUG cases 90002 and 90003 for bugs B002 and B003, and checks of
%   % numSteps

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

%% DEMO case: a moving finish that can be caught in time
figNum = 10001;
titleString = sprintf('DEMO case: a moving finish that can be caught in time');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% Six points, one per row: x, y and time. The finish moves, so it is two
% points: where it is at time 2 (point 5) and at time 3 (point 6)
pointsWithData = [
    0 0 0;   % 1: the start
    1 0 1;   % 2
    2 1 2;   % 3
    1 2 1;   % 4: no way leads here
    4 0 2;   % 5: the finish at time 2
    3 1 3];  % 6: the finish at time 3

% Who can see whom: row i, column j is 1 when point j can be reached from
% point i in one step. Time only goes forward, so no step goes back. Every
% point can see itself
vgraph = [
    1 1 0 0 0 0;
    0 1 1 0 0 0;
    0 0 1 0 0 1;
    0 0 0 1 0 0;
    0 0 0 0 1 0;
    0 0 0 0 0 1];

% The call, exactly as you would type it:
%   vgraph         - the visibility graph, defined above
%   1              - the number of the start point
%   [5; 6]         - the numbers of the finish points; reaching one is enough
%   PointsWithData - the points, defined above (only for the plot)
%   FigNum         - the figure to plot into (omit it for no plot)
[flagsIsReachable, numSteps, rgraphTotal] = fcn_PlannerTools_checkReachability(...
    vgraph, 1, [5; 6], PointsWithData=pointsWithData, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
% Check variable types
assert(isnumeric(flagsIsReachable));
assert(isnumeric(numSteps));
assert(islogical(rgraphTotal));

% Check variable sizes
assert(isscalar(flagsIsReachable));
assert(isscalar(numSteps));
assert(isequal(size(rgraphTotal),[6 6]));

% Check variable values: the way is 1, 2, 3, 6, which is three steps
assert(isequal(flagsIsReachable,1));
assert(isequal(numSteps,3));
assert(isequal(rgraphTotal, logical([
    1 1 1 0 0 1;
    0 1 1 0 0 1;
    0 0 1 0 0 1;
    0 0 0 1 0 0;
    0 0 0 0 1 0;
    0 0 0 0 0 1])));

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

%% TEST case: only the 3 required inputs (BoundedAStar's bug B003)
figNum = 20001;
titleString = sprintf('TEST case: only the 3 required inputs (BoundedAStar''s bug B003)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Four points: 1 sees 2, 2 sees 3, and 4 sees only itself
vgraph = fcn_INTERNAL_makeFourPointGraph();

flagsIsReachable = fcn_PlannerTools_checkReachability(vgraph, 1, 3);
assert(isequal(flagsIsReachable,1)); % 3 is reached from 1 through 2
[flagsIsReachable, ~, rgraphTotal] = fcn_PlannerTools_checkReachability(vgraph, 1, 4);
assert(isequal(flagsIsReachable,0)); % 4 is cut off
assert(isequal(rgraphTotal, logical([1 1 1 0; 1 1 1 0; 1 1 1 0; 0 0 0 1])));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: several finishes, as a row or a column
figNum = 20002;
titleString = sprintf('TEST case: several finishes, as a row or a column');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

vgraph = fcn_INTERNAL_makeFourPointGraph();
assert(isequal(fcn_PlannerTools_checkReachability(vgraph, 1, [4 3]),1));
assert(isequal(fcn_PlannerTools_checkReachability(vgraph, 1, [4; 3]),1));
assert(isequal(fcn_PlannerTools_checkReachability(vgraph, 4, [1 2 3]),0));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: a graph where no point sees itself
figNum = 20003;
titleString = sprintf('TEST case: a graph where no point sees itself');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% One way only, 1 to 2 to 3: no point is on a way back to itself
[flagsIsReachable, ~, rgraphTotal] = fcn_PlannerTools_checkReachability([0 1 0; 0 0 1; 0 0 0], 1, 3);
assert(isequal(flagsIsReachable,1));
assert(isequal(rgraphTotal, logical([0 1 1; 0 0 1; 0 0 0])));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: the optional inputs by position and by name give the same
figNum = 20004;
titleString = sprintf('TEST case: the optional inputs by position and by name give the same');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

vgraph = fcn_INTERNAL_makeFourPointGraph();
somePoints = [0 0 0; 1 0 1; 1 1 2; 5 5 0];
byName     = cell(1,3);
byPosition = cell(1,3);
mixed      = cell(1,3);
[byName{:}]     = fcn_PlannerTools_checkReachability(vgraph, 1, 3, 'PointsWithData',somePoints, 'FigNum',-1);
[byPosition{:}] = fcn_PlannerTools_checkReachability(vgraph, 1, 3, somePoints, -1);
[mixed{:}]      = fcn_PlannerTools_checkReachability(vgraph, 1, 3, somePoints, 'FigNum',-1);
assert(isequal(byName,byPosition));
assert(isequal(byName,mixed));

% Both forms draw the same things in the figure they are given
numDrawn = zeros(1,2);
for ith_form = 1:2
    if 1==ith_form
        fcn_PlannerTools_checkReachability(vgraph, 1, 3, somePoints, figNum);
    else
        fcn_PlannerTools_checkReachability(vgraph, 1, 3, 'PointsWithData',somePoints, 'FigNum',figNum);
    end
    figHandle = findall(groot,'Type','figure','Number',figNum);
    numDrawn(ith_form) = length(findobj(figHandle,'Type','line'));
    close(figHandle);
end
assert(isequal(numDrawn,[3 3])); % the ways, the start, the finish

% Each input given both ways is an error, in fast mode too
twiceCases = {
    {somePoints,'PointsWithData',somePoints,'FigNum',-1};
    {[],-1,'FigNum',-1}};
for ith_case = 1:length(twiceCases)
    errorID = 'no error';
    try
        fcn_PlannerTools_checkReachability(vgraph, 1, 3, twiceCases{ith_case}{:});
    catch ME
        errorID = ME.identifier;
    end
    assert(strcmp(errorID,'PlannerTools:checkReachability:givenTwice'), 'case %.0f: %s', ith_case, errorID);
end

% Make sure plot did NOT stay open
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20005;
titleString = sprintf('TEST case: Wrong inputs are errors, each with its own ID');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

vgraph = fcn_INTERNAL_makeFourPointGraph();
badCases = {
    {'abc',1,3},                 'PlannerTools:checkReachability:badVgraph'; % not numbers
    {[1 1 0; 0 1 1],1,3},        'PlannerTools:checkReachability:badVgraph'; % not square
    {vgraph,0,3},                'PlannerTools:checkReachability:badStart';  % no such point
    {vgraph,[1 2],3},            'PlannerTools:checkReachability:badStart';  % two starts
    {vgraph,1,5},                'PlannerTools:checkReachability:badFinish'; % no such point
    {vgraph,1,[]},               'PlannerTools:checkReachability:badFinish'; % no finish
    {vgraph,1,3,'FigNum',figNum},'PlannerTools:checkReachability:badPoints'};% a plot with no points
for ith_case = 1:size(badCases,1)
    errorID = 'no error';
    try
        fcn_PlannerTools_checkReachability(badCases{ith_case,1}{:});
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

vgraph = fcn_INTERNAL_makeFourPointGraph();
flagsIsReachable = fcn_PlannerTools_checkReachability(vgraph, 1, 3, FigNum=[]);
assert(isequal(flagsIsReachable,1));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Basic fast mode - NO FIGURE, FAST MODE
figNum = 80002;
fprintf(1,'Figure: %.0f: FAST mode, figNum=-1\n',figNum);
figure(figNum); close(figNum);

vgraph = fcn_INTERNAL_makeFourPointGraph();
flagsIsReachable = fcn_PlannerTools_checkReachability(vgraph, 1, 3, FigNum=-1);
assert(isequal(flagsIsReachable,1));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
figure(figNum);
close(figNum);

Niterations = 100;
vgraph = fcn_INTERNAL_makeFourPointGraph();
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);

% Normal mode
tic;
for ith_test = 1:Niterations
    flagsIsReachable = fcn_PlannerTools_checkReachability(vgraph, 1, 3, FigNum=[]);
end
slow_method = toc;

% Fast mode, FigNum=-1
tic;
for ith_test = 1:Niterations
    flagsIsReachable = fcn_PlannerTools_checkReachability(vgraph, 1, 3, FigNum=-1);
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
        flagsIsReachable = fcn_PlannerTools_checkReachability(vgraph, 1, 3, FigNum=[]);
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

%% BUG case: numSteps is the smallest number of steps (B002)
figNum = 90002;
titleString = sprintf('BUG case: numSteps is the smallest number of steps (B002)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% Four points in a chain. numSteps was always 4, the number of points
chain = [1 1 0 0; 1 1 1 0; 0 1 1 1; 0 0 1 1];
[~, numSteps] = fcn_PlannerTools_checkReachability(chain, 1, 2);
assert(isequal(numSteps,1), '1 to 2: %g steps', numSteps);
[~, numSteps] = fcn_PlannerTools_checkReachability(chain, 1, 3);
assert(isequal(numSteps,2), '1 to 3: %g steps', numSteps);
[~, numSteps] = fcn_PlannerTools_checkReachability(chain, 1, 4);
assert(isequal(numSteps,3), '1 to 4: %g steps', numSteps);

% Several finishes: the steps to the nearest one
[~, numSteps] = fcn_PlannerTools_checkReachability(chain, 1, [4; 3]);
assert(isequal(numSteps,2), '1 to 3 or 4: %g steps', numSteps);

% No way to the finish: no number of steps is enough
[flagsIsReachable, numSteps] = fcn_PlannerTools_checkReachability([1 1 0; 1 1 0; 0 0 1], 1, 3);
assert(isequal(flagsIsReachable,0));
assert(isequal(numSteps,Inf), 'cut off: %g steps', numSteps);

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% BUG case: a large graph, where the count of ways overflows (B003)
figNum = 90003;
titleString = sprintf('BUG case: a large graph, where the count of ways overflows (B003)');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figure(figNum); close(figNum);

% 200 points that all see each other, then a chain of 300 points that leads
% away from the last of them, one way only. The end of the chain can be
% reached from point 1 in 301 steps. The function used to count the ways
% from point to point; by then there were more than the largest number
% MATLAB can hold, and it gave "not reachable"
numCrowd = 200;
numChain = 300;
vgraph500 = blkdiag(ones(numCrowd), eye(numChain));
for ith_point = numCrowd:(numCrowd+numChain-1)
    vgraph500(ith_point,ith_point+1) = 1;
end
fprintf(1,'Checking a graph of 500 points (about 5 s)...\n');
[flagsIsReachable, numSteps, rgraphTotal] = fcn_PlannerTools_checkReachability(vgraph500, 1, numCrowd+numChain);
assert(isequal(flagsIsReachable,1));
assert(isequal(numSteps,numChain+1), '%g steps', numSteps);

% The crowd reaches everything; a chain point reaches itself and those after
expectedTotal = [true(numCrowd,numCrowd+numChain); false(numChain,numCrowd) triu(true(numChain))];
assert(isequal(rgraphTotal,expectedTotal));

% Make sure plot did NOT open up
figHandles = get(groot, 'Children');
assert(~any(figHandles==figNum));

%% Fail conditions
if 1==0

    %% Fails because vgraph is not square
    fcn_PlannerTools_checkReachability([1 1 0; 0 1 1], 1, 3);

    %% Fails because FigNum is given both by position and by name
    fcn_PlannerTools_checkReachability(vgraph, 1, 3, [], 1, FigNum=1);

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

%% fcn_INTERNAL_makeFourPointGraph
function vgraph = fcn_INTERNAL_makeFourPointGraph()
% Four points: 1 sees 2, 2 sees 3, and 4 sees only itself
vgraph = [1 1 0 0; 1 1 1 0; 0 1 1 0; 0 0 0 1];
end % Ends fcn_INTERNAL_makeFourPointGraph

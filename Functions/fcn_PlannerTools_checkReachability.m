function [flagsIsReachable, numSteps, rgraphTotal] = fcn_PlannerTools_checkReachability(vgraph, startIndex, finishIndex, pointsWithData, figNum, options)
% fcn_PlannerTools_checkReachability
% From a visibility graph, which says which points can be seen from which,
% finds which points can be reached from which in any number of steps, and
% whether a finish can be reached from the start.
%
% FORMAT:
%
%       [flagsIsReachable, numSteps, rgraphTotal] = fcn_PlannerTools_checkReachability(...
%           vgraph, startIndex, finishIndex, (PointsWithData=pointsWithData), (FigNum=figNum))
%
%      The optional inputs can be given by name, as above, or by position,
%      in this order:
%
%       ... = fcn_PlannerTools_checkReachability(...
%           vgraph, startIndex, finishIndex, (pointsWithData), (figNum))
%
%      Giving one input both ways in one call is an error.
%
% INPUTS:
%
%      vgraph: the visibility graph, an N x N matrix of 0s and 1s, where N
%      is the number of points. A 1 in row i, column j means that point j
%      can be seen from point i, so it can be reached in one step.
%
%      startIndex: the number (1 to N) of the start point
%
%      finishIndex: the number of the finish point, or a vector of several.
%      Reaching any one of them counts as reaching the finish.
%
%     (OPTIONAL INPUTS)
%
%      PointsWithData: an N x K matrix with K of at least 3, one point per
%      row: x, y and time in the first three columns. Needed only to plot.
%      Any units may be used.
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      flagsIsReachable: 1 if a finish can be reached from the start in any
%      number of steps, else 0
%
%      numSteps: the smallest number of steps (path segments) from the
%      start to a finish: the nearest one, if several are given. Inf if no
%      finish can be reached. At least 1, even when the start is a finish.
%
%      rgraphTotal: the reachability graph, an N x N logical matrix. True in
%      row i, column j means that point j can be reached from point i in N
%      or fewer steps.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_PlannerTools_checkReachability for a full
%       test suite.
%
% This function was written in summer 2023 by Steve Harnett
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As fcn_BoundedAStar_checkReachability, in the BoundedAStar repo:
% 2025_07_17 by K. Hayes
% - Copied function from fcn_check_reachability
% 2025_08_12 by K. Hayes
% - Updated header and formatting, moved plotting into the function
% 2025_11_06 by S. Brennan
% - Added waitbar, fixed an inequality bug in the input area, cleaned up
%   % variable names and header, faster plotting
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed BoundedAStar's bug B003: a call with only the 3 required inputs
%   % stopped with an error
% - The progress window stays hidden in hidden runs
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Reads its own repo's switches for input checks and debugging
% - The plot formatting is given its axes, so it cannot change another figure
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar and renamed. Same results.
% - The optional inputs can be given by position, as before, or by name
% - Input errors have their own IDs
% - No progress window in fast mode, or for fewer than 100 points
% - The plot's labels no longer name units (they were km and minutes)
% - Fixed bug B002: numSteps was always the number of points in the graph,
%   % not the smallest number of steps
% - Fixed bug B003: in a large graph, points that can be reached were given
%   % as not reachable, as the count of ways to them overflowed

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    vgraph
    startIndex
    finishIndex
    pointsWithData = []         % by position
    figNum = []                 % by position
    options.PointsWithData = [] % by name. The points, for the plot
    options.FigNum = []         % by name. [] for no plot, -1 for fast mode
end

% Use whichever form was given
pointsWithData = fcn_INTERNAL_mergeInput(pointsWithData, options.PointsWithData, 'PointsWithData');
figNum         = fcn_INTERNAL_mergeInput(figNum, options.FigNum, 'FigNum');

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if FigNum is given a value of -1,
% which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(figNum,-1)
    flag_do_debug = 0; % Flag to print entry and exit for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to print entry and exit for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS");
    MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG = getenv("MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_PLANNERTOOLS_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_PLANNERTOOLS_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        if ~isnumeric(vgraph) || ~ismatrix(vgraph) || size(vgraph,1)~=size(vgraph,2)
            error('PlannerTools:checkReachability:badVgraph', ...
                'vgraph must be a square matrix of 0s and 1s.');
        end
        if ~isnumeric(startIndex) || ~isscalar(startIndex) || ~any(startIndex==1:size(vgraph,1))
            error('PlannerTools:checkReachability:badStart', ...
                'startIndex must be one point number, from 1 to the size of vgraph.');
        end
        if ~isnumeric(finishIndex) || isempty(finishIndex) || ~all(ismember(finishIndex(:),1:size(vgraph,1)))
            error('PlannerTools:checkReachability:badFinish', ...
                'finishIndex must hold point numbers, from 1 to the size of vgraph.');
        end
        if ~isempty(figNum) && (~isnumeric(pointsWithData) || size(pointsWithData,1)~=size(vgraph,1) || size(pointsWithData,2)<3)
            error('PlannerTools:checkReachability:badPoints', ...
                'To plot, PointsWithData must have one row per point, with at least 3 columns.');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && ~isempty(figNum)
    flag_do_plots = 1;
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%See: http://patorjk.com/software/taag/#p=display&f=Big&t=Main
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

numPoints = size(vgraph,1);
startToFinish = sub2ind([numPoints numPoints], startIndex*ones(size(finishIndex)), finishIndex);
flagsIsReachable = 0; % assume not reachable until a way is found
numSteps = Inf;       % no number of steps is enough, until a way is found
rgraphTotal = false(numPoints);

% A large graph takes a while, so show how far along it is. In hidden runs
% (matlab -batch) the progress window is kept hidden too
flagShowProgress = (0==flag_max_speed) && numPoints>=100;
if flagShowProgress
    if usejava('desktop')
        waitbarVisible = 'on';
    else
        waitbarVisible = 'off';
    end
    progressBar = waitbar(0, 'Checking reachability...', 'Visible', waitbarVisible);
end

% Only paths of up to N steps are needed: a path of N steps can already use
% every point once
rgraph = eye(numPoints); % after 0 steps, each point has reached only itself
for ith_step = 1:numPoints
    if flagShowProgress && 0==mod(ith_step,ceil(numPoints/100))
        waitbar(ith_step/numPoints, progressBar, sprintf('Checking step %d of %d...', ith_step, numPoints));
    end

    % rgraph is 1 where there is a way of exactly this many steps. Each step
    % multiplies by vgraph once more (see Judith Gersting, Mathematical
    % Structures for Computer Science). The product counts the ways; it is
    % cut back to 0 or 1 at every step, as in a large graph the count soon
    % passes the largest number MATLAB can hold
    rgraph = double((rgraph*vgraph)>0);
    rgraphTotal = rgraphTotal | rgraph;
    if 0==flagsIsReachable && any(rgraph(startToFinish)>0,'all')
        flagsIsReachable = 1;
        numSteps = ith_step; % the first time is the fewest steps
    end
end
if flagShowProgress
    close(progressBar);
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots
    axesHandle = fcn_INTERNAL_prepareAxes(figNum);
    box(axesHandle,'on');
    view(axesHandle,[36 30]);

    % A line from each point to every point that can be reached from it. All
    % in one plot command, with a row of NaN after each line, as this is
    % much faster than one command per line
    [fromPoints, toPoints] = find(rgraphTotal);
    linesToPlot = nan(3*length(fromPoints),3);
    linesToPlot(1:3:end,:) = pointsWithData(fromPoints,1:3);
    linesToPlot(2:3:end,:) = pointsWithData(toPoints,1:3);
    plot3(axesHandle,linesToPlot(:,1),linesToPlot(:,2),linesToPlot(:,3),'g-','DisplayName','Reachable');

    % The start and the finishes
    plot3(axesHandle,pointsWithData(startIndex,1),pointsWithData(startIndex,2),pointsWithData(startIndex,3), ...
        'b.','MarkerSize',30,'DisplayName','Start');
    plot3(axesHandle,pointsWithData(finishIndex(:),1),pointsWithData(finishIndex(:),2),pointsWithData(finishIndex(:),3), ...
        'r.','MarkerSize',30,'DisplayName','Finish');

    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');
    zlabel(axesHandle,'Time');
    legend(axesHandle,'Interpreter','none');
end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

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

%% fcn_INTERNAL_mergeInput
function value = fcn_INTERNAL_mergeInput(valueByPosition, valueByName, optionName)
% An optional input can come by position or by name. Returns the one that was
% given; [] counts as not given. Both given is an error, even when they are
% equal, so that a call never hides which one was meant.
if isempty(valueByName)
    value = valueByPosition;
elseif isempty(valueByPosition)
    value = valueByName;
else
    error('PlannerTools:checkReachability:givenTwice', ...
        '%s was given twice, by position and by name. Give it one way only.', optionName);
end
end % Ends fcn_INTERNAL_mergeInput

%% fcn_INTERNAL_prepareAxes
function axesHandle = fcn_INTERNAL_prepareAxes(figNum)
% Returns the axes to plot into. What the figure already shows is kept, so a
% caller can plot over its own picture
figHandle = figure(figNum);
axesHandle = get(figHandle,'CurrentAxes');
if isempty(axesHandle)
    axesHandle = axes('Parent',figHandle);
end
hold(axesHandle,'on');
end % Ends fcn_INTERNAL_prepareAxes

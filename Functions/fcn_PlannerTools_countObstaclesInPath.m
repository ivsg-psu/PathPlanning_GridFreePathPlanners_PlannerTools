function [numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(path, figNum, options)
% fcn_PlannerTools_countObstaclesInPath
% Counts the obstacles met along a path, with those the path goes through
% counted apart from those it goes around. For planners whose paths turn
% only at the corners (vertices) of obstacles.
%
% NOTE: going along the edge of an obstacle, from one corner to the next,
% counts as going THROUGH it. Only the obstacle IDs of the points are
% compared, not where the path runs.
%
% FORMAT:
%
%       [numAround, numThrough] = fcn_PlannerTools_countObstaclesInPath(...
%           path, (FigNum=figNum))
%
%      The optional input can be given by name, as above, or by position,
%      in this order:
%
%       ... = fcn_PlannerTools_countObstaclesInPath(path, (figNum))
%
%      Giving it both ways in one call is an error.
%
% INPUTS:
%
%      path: a P x 5 matrix, one point of the path per row, in order from
%      the start to the finish: [x y pointID obstacleID isEnd]
%         pointID: the number of the point
%         obstacleID: the number of the obstacle the point is on. The first
%            point, the start, is on no obstacle and must have -1
%         isEnd: 1 if the point is a beginning or ending point, else 0
%      Only obstacleID is used to count; x and y are used to plot.
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      numAround: how many obstacles the path goes around: it touches a
%      corner, and its next point is not on the same obstacle
%
%      numThrough: how many obstacles the path goes through: two points in
%      a row are on the same obstacle, also when the path only follows an
%      edge (see the note above). Such a pair counts once.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_PlannerTools_countObstaclesInPath for a full
%       test suite.
%
% This function was written in 2022_05 by Steve Harnett
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As fcn_BoundedAStar_countObstaclesInPath, in the BoundedAStar repo:
% 2025_07_17 by K. Hayes
% - Copied to new function from fcn_general_calculation_count_obs_in_path
% 2025_08_25 by K. Hayes
% - Updated header and formatting
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Reads its own repo's switches for input checks and debugging
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar and renamed. Same results.
% - The optional input can be given by position, as before, or by name
% - Input checks use MATLAB's own functions, in place of DebugTools
% - The header no longer offers a polytopes input, which the code never took
% - The plot shows the path; before, the figure stayed empty

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    path
    figNum = []         % by position
    options.FigNum = [] % by name. [] for no plot, -1 for fast mode
end

% Use whichever form was given
figNum = fcn_INTERNAL_mergeInput(figNum, options.FigNum, 'FigNum');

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
        if ~isnumeric(path) || ~ismatrix(path) || isempty(path) || size(path,2)~=5 || any(isnan(path(:)))
            error('PlannerTools:countObstaclesInPath:badPath', ...
                'path must be a P x 5 matrix of numbers (no NaN), with at least one row.');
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

obstacleIDs = path(:,4);

% The start point is on no obstacle. Checked in fast mode too, as a path
% given in the wrong order would be counted wrongly with no sign of it
if obstacleIDs(1)~=-1
    error('PlannerTools:countObstaclesInPath:badStart', ...
        'The first point of path must be the start, with obstacle ID -1.');
end

numAround = 0;
numThrough = 0;
flagStartsThrough = false(length(obstacleIDs),1); % for the plot only
ith_point = 2;
while ith_point < length(obstacleIDs)
    if obstacleIDs(ith_point)==obstacleIDs(ith_point+1)
        % The next point is on the same obstacle: the path goes through it,
        % from corner to corner. Both points are used up
        numThrough = numThrough + 1;
        flagStartsThrough(ith_point) = true;
        ith_point = ith_point + 2;
    else
        % The next point is elsewhere: the path went around this obstacle
        numAround = numAround + 1;
        ith_point = ith_point + 1;
    end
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
    axis(axesHandle,'equal');

    % The path, then the parts that go through an obstacle over it in red.
    % A row of NaN after each part keeps the parts from being joined
    plot(axesHandle,path(:,1),path(:,2),'b.-','MarkerSize',20,'LineWidth',2,'DisplayName','Path');
    throughXY = nan(3*numThrough,2);
    throughStarts = find(flagStartsThrough);
    for ith_part = 1:numThrough
        throughXY(3*ith_part-2:3*ith_part-1,:) = path(throughStarts(ith_part)+[0 1],1:2);
    end
    if numThrough>0
        plot(axesHandle,throughXY(:,1),throughXY(:,2),'r-','LineWidth',4,'DisplayName','Through an obstacle');
    end

    title(axesHandle,sprintf('Obstacles gone around: %.0f, gone through: %.0f',numAround,numThrough));
    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');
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
    error('PlannerTools:countObstaclesInPath:givenTwice', ...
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

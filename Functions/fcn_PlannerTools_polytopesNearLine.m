function closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes, figNum, options)
% fcn_PlannerTools_polytopesNearLine
% Finds the polytopes (obstacles) that may touch the straight line from a
% start point to a finish point. Each polytope is treated as the circle
% around it, with its center at the mean and its max_radius as radius. So
% the result can hold a polytope that the line just misses, but it never
% leaves out one that the line crosses.
%
% FORMAT:
%
%       closePolytopes = fcn_PlannerTools_polytopesNearLine(...
%           start, finish, polytopes, (FigNum=figNum))
%
%      The optional input can be given by name, as above, or by position,
%      in this order:
%
%       closePolytopes = fcn_PlannerTools_polytopesNearLine(...
%           start, finish, polytopes, (figNum))
%
%      Giving it both ways in one call is an error.
%
% INPUTS:
%
%      start: a 1 x 5 vector, the start point: [x y pointID obstacleID isEnd]
%         pointID: the number of the point
%         obstacleID: the number of the obstacle the point is on
%         isEnd: 1 if the point is a beginning or ending point, else 0
%      Only x and y are used here.
%
%      finish: a 1 x 5 vector, the finish point, laid out as start is
%
%      polytopes: a 1 x P structure array of polytopes with the fields:
%         vertices: an (M+1) x 2 matrix of points; the last repeats the first
%         xv: a 1 x M vector of the vertices' x-coordinates
%         yv: a 1 x M vector of the vertices' y-coordinates
%         distances: the length of each side
%         mean: a 1 x 2 vector, the center of the polytope
%         area: the area of the polytope
%         max_radius: the distance from the mean to the farthest vertex
%      Only mean and max_radius are used here, and vertices to plot.
%
%      Any units may be used, as long as all inputs use the same ones.
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      closePolytopes: the entries of polytopes that may touch the line, in
%      the same order and with the same fields
%
% DEPENDENCIES:
%
%      fcn_PlannerTools_calculatePointToLineDistSquared
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_PlannerTools_polytopesNearLine for a full
%       test suite.
%
% This function was written on 2018_12_18 by Seth Tau
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As fcn_BoundedAStar_polytopesNearLine, in the BoundedAStar repo:
% 2025_07_08 by K. Hayes
% - Replaced fcn_general_calculation_euclidean_point_to_point_distance with
%   % a vector sum
% 2025_07_17 by K. Hayes
% - Copied to new function from
%   % fcn_polytope_calculation_polytopes_near_the_line
% 2025_08_05 by K. Hayes
% - Updated format and header, added plotting
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Reads its own repo's switches for input checks and debugging
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar and renamed. Same results.
% - The optional input can be given by position, as before, or by name
% - Input checks and plotting use MATLAB's own functions, in place of
%   % DebugTools and MapGen
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The plot shows the line from start to finish as a solid line

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    start
    finish
    polytopes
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
        if ~isnumeric(start) || ~isequal(size(start),[1 5]) || any(isnan(start))
            error('PlannerTools:polytopesNearLine:badStart', ...
                'start must be a 1 x 5 vector of numbers (no NaN).');
        end
        if ~isnumeric(finish) || ~isequal(size(finish),[1 5]) || any(isnan(finish))
            error('PlannerTools:polytopesNearLine:badFinish', ...
                'finish must be a 1 x 5 vector of numbers (no NaN).');
        end
        if ~isstruct(polytopes) || ~all(isfield(polytopes,{'mean','max_radius'}))
            error('PlannerTools:polytopesNearLine:badPolytopes', ...
                'polytopes must be a structure array with the fields mean and max_radius.');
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

startXY  = start(1:2);
finishXY = finish(1:2);

radii = [polytopes.max_radius]';
centers = reshape([polytopes.mean],2,length(polytopes))';

% Distance (squared) from each center to the line, at a right angle to it
distSquaredToLine = fcn_PlannerTools_calculatePointToLineDistSquared(...
    [centers zeros(size(centers,1),1)], [startXY 0], [finishXY 0], -1);

% Distance of each center along the line, measured from the start
lineLength = sum((startXY - finishXY).^2,2).^0.5;
lineVectors = ones(size(centers,1),1)*(finishXY - startXY);
distAlongLine = dot(lineVectors,(centers-startXY),2)/lineLength;

% Keep a polytope when its circle reaches the line, and is not wholly
% before the start or past the finish
flagIsBeside     = radii.^2 > distSquaredToLine;
flagReachesStart = distAlongLine + radii >= 0;
flagReachesEnd   = distAlongLine - radii <= lineLength;
closePolytopes = polytopes(flagIsBeside & flagReachesStart & flagReachesEnd);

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

    % All polytopes in blue, then the close ones over them in green
    fcn_INTERNAL_plotPolytopes(axesHandle, polytopes, [0 0 1], 'All polytopes');
    fcn_INTERNAL_plotPolytopes(axesHandle, closePolytopes, [0 0.6 0], 'Close polytopes');

    % The line from start to finish
    plot(axesHandle,[startXY(1) finishXY(1)],[startXY(2) finishXY(2)],'kx-','LineWidth',2,'DisplayName','Start to finish');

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
    error('PlannerTools:polytopesNearLine:givenTwice', ...
        '%s was given twice, by position and by name. Give it one way only.', optionName);
end
end % Ends fcn_INTERNAL_mergeInput

%% fcn_INTERNAL_plotPolytopes
function fcn_INTERNAL_plotPolytopes(axesHandle, polytopes, plotColor, labelText)
% Draws each polytope as an outline with a light fill. One legend entry for
% them all
for ith_poly = 1:length(polytopes)
    patchHandle = patch(axesHandle, 'XData', polytopes(ith_poly).vertices(:,1), ...
        'YData', polytopes(ith_poly).vertices(:,2), 'FaceColor', plotColor, ...
        'FaceAlpha', 0.2, 'EdgeColor', plotColor, 'LineWidth', 2, 'DisplayName', labelText);
    if ith_poly>1
        set(patchHandle,'HandleVisibility','off'); % keeps it out of the legend
    end
end
end % Ends fcn_INTERNAL_plotPolytopes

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

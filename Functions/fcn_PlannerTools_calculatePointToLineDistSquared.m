function [distSquared, crossSign] = fcn_PlannerTools_calculatePointToLineDistSquared(points, lineStart, lineEnd, figNum, options)
% fcn_PlannerTools_calculatePointToLineDistSquared
% Calculates the squared distance from each of a list of points to the
% line through two given points. The line has no ends: it goes on past
% both points.
%
% FORMAT:
%
%       [distSquared, crossSign] = fcn_PlannerTools_calculatePointToLineDistSquared(...
%           points, lineStart, lineEnd, (FigNum=figNum))
%
%      The optional input can be given by name, as above, or by position,
%      in this order:
%
%       ... = fcn_PlannerTools_calculatePointToLineDistSquared(...
%           points, lineStart, lineEnd, (figNum))
%
%      Giving it both ways in one call is an error.
%
% INPUTS:
%
%      points: an N x 3 matrix of points, one per row, columns x, y and z.
%      An N x 2 matrix is allowed: z is then 0.
%
%      lineStart: a 1 x 3 vector, one point on the line. A 1 x 2 vector is
%      allowed: z is then 0.
%
%      lineEnd: a 1 x 3 vector, another point on the line. A 1 x 2 vector
%      is allowed: z is then 0.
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
%      distSquared: an N x 1 vector of the squared distance from each point
%      to the line, measured at a right angle to the line
%
%      crossSign: an N x 3 matrix of the signs (-1, 0 or 1) of the x, y and
%      z parts of the cross product of the line's direction (from lineStart
%      to lineEnd) with the direction from lineStart to each point. For
%      points in the x-y plane, the third column says which side of the
%      line a point is on: 1 to the left, -1 to the right, 0 on the line.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_PlannerTools_calculatePointToLineDistSquared for a
%       full test suite.
%
% This function was written on 2018_11_28 by Seth Tau
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As fcn_BoundedAStar_calculatePointToLineDistSquared, in the BoundedAStar
% repo:
% 2025_07_17 by K. Hayes
% - Copied to new function from
%   % fcn_general_calculation_point_to_line_distances_squared
% 2025_08_15 by K. Hayes
% - Updated header and formatting, added plotting
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Reads its own repo's switches for input checks and debugging
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar and renamed. Same results.
% - The optional input can be given by position, as before, or by name
% - Input errors have their own IDs
% - The header describes the second output

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    points
    lineStart
    lineEnd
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
        if ~isnumeric(points)
            error('PlannerTools:calculatePointToLineDistSquared:badPoints', ...
                'points must be an N x 2 or N x 3 matrix of numbers.');
        end
        if ~isnumeric(lineStart) || ~isnumeric(lineEnd)
            error('PlannerTools:calculatePointToLineDistSquared:badLine', ...
                'lineStart and lineEnd must be vectors of 2 or 3 numbers.');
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

% Make sure both points on the line are 1 x 3
lineStart = fcn_INTERNAL_makeRowXYZ(lineStart, 'lineStart');
lineEnd   = fcn_INTERNAL_makeRowXYZ(lineEnd, 'lineEnd');

% Make sure points is N x 3. One point may also be given as a column
numColumns = size(points,2);
if 1==numColumns
    points = fcn_INTERNAL_makeRowXYZ(points, 'points');
elseif 2==numColumns
    points = [points zeros(size(points,1),1)];
elseif numColumns>3
    error('PlannerTools:calculatePointToLineDistSquared:badPoints', ...
        'points must have 2 or 3 coordinates per point.');
end

% The size of a cross product is the area of a parallelogram: its base (the
% length of the line's vector) times its height (the distance wanted)
numPoints = size(points,1);
lineVectors  = repmat(lineEnd,numPoints,1) - repmat(lineStart,numPoints,1);
pointVectors = points - repmat(lineStart,numPoints,1);
crossProducts = cross(lineVectors,pointVectors,2);
distSquared = sum(crossProducts.^2,2)./sum(lineVectors.^2,2);

crossSign = sign(crossProducts);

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
    grid(axesHandle,'on');
    view(axesHandle,3);

    % The line, and the two points that define it
    linePoints = [lineStart; lineEnd];
    plot3(axesHandle,linePoints(:,1),linePoints(:,2),linePoints(:,3),'r-x','LineWidth',2,'DisplayName','Line');

    % The points
    plot3(axesHandle,points(:,1),points(:,2),points(:,3),'b.','MarkerSize',20,'DisplayName','Points');

    xlabel(axesHandle,'X');
    ylabel(axesHandle,'Y');
    zlabel(axesHandle,'Z');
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
    error('PlannerTools:calculatePointToLineDistSquared:givenTwice', ...
        '%s was given twice, by position and by name. Give it one way only.', optionName);
end
end % Ends fcn_INTERNAL_mergeInput

%% fcn_INTERNAL_makeRowXYZ
function pointXYZ = fcn_INTERNAL_makeRowXYZ(point, inputName)
% Returns one point as a 1 x 3 row. Takes a row or a column of 2 or 3
% numbers; with 2, z is 0
if ~isvector(point) || ~any(numel(point)==[2 3])
    error('PlannerTools:calculatePointToLineDistSquared:badSize', ...
        '%s must have 2 or 3 coordinates.', inputName);
end
pointXYZ = reshape(point,1,[]);
if 2==numel(pointXYZ)
    pointXYZ = [pointXYZ 0];
end
end % Ends fcn_INTERNAL_makeRowXYZ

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

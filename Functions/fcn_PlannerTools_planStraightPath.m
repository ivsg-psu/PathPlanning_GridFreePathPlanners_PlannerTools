function [cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed] = fcn_PlannerTools_planStraightPath(start, finish, allPoints, polytopes, figNum, options)
% fcn_PlannerTools_planStraightPath
% Plans the simplest path: straight from the start to the finish, through
% every polytope (obstacle) in the way. Gives what that path costs, how much
% of it is inside and outside the polytopes, and how many it goes through.
%
% Only the inside of a polytope counts. A path that touches a corner, goes
% along a side, or goes along a side that two polytopes share, is outside
% them there. This is the rule that fcn_PlannerTools_countObstaclesInPath
% uses for "through" when it is given a tolerance.
%
% FORMAT:
%
%       [cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed] = ...
%           fcn_PlannerTools_planStraightPath(...
%           start, finish, allPoints, polytopes, (FigNum=figNum))
%
%      The optional input can be given by name, as above, or by position,
%      in this order:
%
%       ... = fcn_PlannerTools_planStraightPath(...
%           start, finish, allPoints, polytopes, (figNum))
%
%      Giving it both ways in one call is an error.
%
% INPUTS:
%
%      start: a 1 x 5 vector, the start point: [x y pointID obstacleID isEnd]
%         pointID: the number of the point
%         obstacleID: the number of the obstacle the point is on, or -1
%         isEnd: 1 if the point is a beginning or ending point, else 0
%      Only x and y are used here.
%
%      finish: a 1 x 5 vector, the finish point, laid out as start is
%
%      allPoints: a P x 5 matrix of all other points of the map, laid out as
%      start is. A straight path does not use them. The input is here so
%      that this planner is called as the other planners are; zeros(0,5) will
%      do.
%
%      polytopes: a 1 x N structure array of polytopes with the fields:
%         vertices: an (M+1) x 2 matrix of points, in order around the
%            polytope; the last repeats the first. Corners may point inward
%         mean: a 1 x 2 vector, the center of the polytope
%         max_radius: the distance from the mean to the farthest vertex
%         cost: how much harder it is to cross the polytope than free space.
%            0.2 is 20 percent harder. Inf is a polytope that cannot be
%            crossed: a path through it costs Inf
%      A map without polytopes is an empty structure array: struct([])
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
%      cost: the length of the path, plus, for each polytope, the distance
%      inside it times its cost. Where polytopes overlap, the costs of all
%      of them are added
%
%      distanceInPolytopes: the length of the path inside polytopes. A part
%      that is inside several overlapping polytopes counts once
%
%      distanceOutsidePolytopes: the length of the path that is in free
%      space. Together, the two are the length of the path
%
%      numPolytopesTraversed: how many polytopes the path goes inside of. One
%      that it goes into several times counts once
%
%      NOTE: a path along a side that two polytopes share is in free space
%      here, though it has no room on either side. To find such places, give
%      the start and the finish to fcn_PlannerTools_countObstaclesInPath,
%      with a tolerance: its third output counts them.
%
% DEPENDENCIES:
%
%      fcn_PlannerTools_polytopesNearLine
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_PlannerTools_planStraightPath for a full
%       test suite.
%
% This function was written in 2022_05 by Steve Harnett
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As fcn_BoundedAStar_straightPlanner, in the BoundedAStar repo:
% 2025_07_08 by K. Hayes
% - Replaced fcn_general_calculation_euclidean_point_to_point_distance with
%   % a vector sum
% 2025_07_17 by K. Hayes
% - Copied to new function from fcn_algorithm_straight_planner
% 2025_08_05 by K. Hayes
% - Updated header and formatting, added plotting
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - A path through a corner, touching a corner, or along one side no longer
%   % stops with an error; only paths through the inside are counted
% - Input checks use MATLAB's own functions
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Fixed that repo's bug B027: a path along a slanted side could stop with
%   % an error, or count the side as inside the polytope
% - Also handles a path that starts or ends inside a polytope, and one that
%   % goes in and out of a polytope several times
%
% In this repo:
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar and renamed. Same results, except as below
% - The optional input can be given by position, as before, or by name
% - Plotting uses MATLAB's own functions, in place of MapGen, and shows which
%   % part of the path is inside
% - Fixed bug B004: where polytopes overlap, the shared part of the path was
%   % counted once for each of them, so the distance outside came out too
%   % short, even below 0. The cost is not affected
% - Fixed bug B005: the cost was NaN when a polytope with a cost of Inf was
%   % near the path but not in its way
% - Fixed bug B006: "on a side" was decided with a fixed length of 1e-9, so
%   % the answer depended on the units for very small maps. It now follows the
%   % size of the map, as in fcn_PlannerTools_countObstaclesInPath
% - The input checks look at the polytopes too

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    start
    finish
    allPoints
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
            error('PlannerTools:planStraightPath:badStart', ...
                'start must be a 1 x 5 vector of numbers (no NaN).');
        end
        if ~isnumeric(finish) || ~isequal(size(finish),[1 5]) || any(isnan(finish))
            error('PlannerTools:planStraightPath:badFinish', ...
                'finish must be a 1 x 5 vector of numbers (no NaN).');
        end
        if ~isnumeric(allPoints) || ~ismatrix(allPoints) || size(allPoints,2)~=5 || any(isnan(allPoints(:)))
            error('PlannerTools:planStraightPath:badAllPoints', ...
                'allPoints must be a P x 5 matrix of numbers (no NaN). It may have no rows.');
        end
        fcn_INTERNAL_checkPolytopes(polytopes);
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
pathLength = norm(finishXY - startXY);

extraCost = 0; % what the polytopes add to the length
numPolytopesTraversed = 0;
insideRanges = zeros(0,2); % from where to where, along the path, it is inside

if pathLength>0 && ~isempty(polytopes)
    % Lengths below this are rounding, not real. It follows the size of the
    % map, as in fcn_PlannerTools_countObstaclesInPath, so any units work. The
    % second part is for maps very far from [0 0], where numbers are coarser
    allXY = [startXY; finishXY; vertcat(polytopes.vertices)];
    tiny = max(1e-9*max(max(allXY,[],1)-min(allXY,[],1)), 16*eps(max(abs(allXY(:)))));

    % Only the polytopes near the line can be in the way
    closePolytopes = fcn_PlannerTools_polytopesNearLine(start, finish, polytopes, -1);
    for ith_poly = 1:length(closePolytopes)
        theseRanges = fcn_INTERNAL_findInside(startXY, finishXY, closePolytopes(ith_poly).vertices, tiny);
        if ~isempty(theseRanges)
            numPolytopesTraversed = numPolytopesTraversed + 1;
            extraCost = extraCost + closePolytopes(ith_poly).cost*sum(diff(theseRanges,1,2),1);
            insideRanges = [insideRanges; theseRanges]; %#ok<AGROW>
        end
    end
end
cost = pathLength + extraCost;

% Join the ranges that overlap, so that no part of the path counts twice
insideRanges = fcn_INTERNAL_joinRanges(insideRanges);
distanceInPolytopes = sum(diff(insideRanges,1,2),1);
distanceOutsidePolytopes = max(pathLength - distanceInPolytopes, 0); % rounding can go just below 0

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

    % The polytopes. One legend entry for them all
    for ith_poly = 1:length(polytopes)
        patchHandle = patch(axesHandle, 'XData', polytopes(ith_poly).vertices(:,1), ...
            'YData', polytopes(ith_poly).vertices(:,2), 'FaceColor', [0.5 0.5 0.5], ...
            'FaceAlpha', 0.3, 'EdgeColor', [0.4 0.4 0.4], 'DisplayName', 'Polytopes');
        if ith_poly>1
            set(patchHandle,'HandleVisibility','off'); % keeps it out of the legend
        end
    end

    % The path, then its parts inside polytopes over it. A row of NaN after
    % each part keeps the parts from being joined
    plot(axesHandle,[startXY(1) finishXY(1)],[startXY(2) finishXY(2)],'b.-','MarkerSize',20,'LineWidth',2,'DisplayName','Path');
    if ~isempty(insideRanges)
        forward = (finishXY - startXY)/pathLength;
        numParts = size(insideRanges,1);
        partXY = nan(3*numParts,2);
        partXY(1:3:end,:) = startXY + insideRanges(:,1)*forward;
        partXY(2:3:end,:) = startXY + insideRanges(:,2)*forward;
        plot(axesHandle,partXY(:,1),partXY(:,2),'r-','LineWidth',5,'DisplayName','Inside a polytope');
    end

    title(axesHandle,sprintf('Cost %.4g: %.4g inside %.0f polytopes, %.4g outside', ...
        cost, distanceInPolytopes, numPolytopesTraversed, distanceOutsidePolytopes));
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
    error('PlannerTools:planStraightPath:givenTwice', ...
        '%s was given twice, by position and by name. Give it one way only.', optionName);
end
end % Ends fcn_INTERNAL_mergeInput

%% fcn_INTERNAL_checkPolytopes
function fcn_INTERNAL_checkPolytopes(polytopes)
% The polytopes must have the fields this function uses, and each must have
% at least 3 corners and one cost. A map may have no polytopes: struct([])
if ~isstruct(polytopes) || (~isempty(polytopes) && ~all(isfield(polytopes,{'vertices','mean','max_radius','cost'})))
    error('PlannerTools:planStraightPath:badPolytopes', ...
        'polytopes must be a structure array with the fields vertices, mean, max_radius and cost.');
end
for ith_poly = 1:length(polytopes)
    vertices = polytopes(ith_poly).vertices;
    if ~isnumeric(vertices) || size(vertices,1)<3 || size(vertices,2)~=2 || any(~isfinite(vertices(:)))
        error('PlannerTools:planStraightPath:badPolytopes', ...
            'The vertices of polytope %.0f must be finite numbers in 2 columns, with at least 3 rows.', ith_poly);
    end
    polytopeCost = polytopes(ith_poly).cost;
    if ~isnumeric(polytopeCost) || ~isscalar(polytopeCost) || isnan(polytopeCost)
        error('PlannerTools:planStraightPath:badCost', ...
            'The cost of polytope %.0f must be one number.', ith_poly);
    end
end
end % Ends fcn_INTERNAL_checkPolytopes

%% fcn_INTERNAL_findInside
function insideRanges = fcn_INTERNAL_findInside(startXY, finishXY, corners, tiny)
% From where to where, along the straight way between two points, it is
% inside a polytope: one row of [from to] per part, as distances from the
% start. Touching a corner, or going along a side, is not inside.
%
% How: the way can go in or out only where it meets a side. So it is cut at
% each of these places, and the middle of each piece tells whether that
% piece is inside
way = finishXY - startXY;
wayLength = norm(way);
sides = circshift(corners,-1,1) - corners; % the last corner joins the first

% Both the way and the side are written as start + portion * vector, and
% solved for the two portions. A side parallel to the way gives no cut: the
% sides next to it do
toSide = corners - startXY;
divisor = way(1)*sides(:,2) - way(2)*sides(:,1);
portionOfWay  = (toSide(:,1).*sides(:,2) - toSide(:,2).*sides(:,1))./divisor;
portionOfSide = (toSide(:,1)*way(2) - toSide(:,2)*way(1))./divisor;
isMet = divisor~=0 & portionOfWay>0 & portionOfWay<1 & portionOfSide>=-1e-9 & portionOfSide<=1+1e-9;
cuts = unique([0; portionOfWay(isMet); 1]);

middles = startXY + (cuts(1:end-1)+cuts(2:end))/2*way;
isInside = inpolygon(middles(:,1),middles(:,2),corners(:,1),corners(:,2)) & diff(cuts)*wayLength>tiny;

% inpolygon takes a point on a side as inside. Leave those out: the distance
% from the middle to the nearest side must be more than rounding
for ith_piece = find(isInside)'
    fromCorners = middles(ith_piece,:) - corners;
    portions = min(max(sum(fromCorners.*sides,2)./max(sum(sides.^2,2),realmin),0),1);
    isInside(ith_piece) = min(vecnorm(fromCorners - portions.*sides,2,2)) > tiny;
end
insideRanges = [cuts([isInside; false]) cuts([false; isInside])]*wayLength;
end % Ends fcn_INTERNAL_findInside

%% fcn_INTERNAL_joinRanges
function joined = fcn_INTERNAL_joinRanges(ranges)
% Joins ranges ([from to], one per row) that touch or overlap, so that each
% place is in one range only
joined = zeros(0,2);
ranges = sortrows(ranges);
for ith_range = 1:size(ranges,1)
    if isempty(joined) || ranges(ith_range,1)>joined(end,2)
        joined(end+1,:) = ranges(ith_range,:); %#ok<AGROW>
    else
        joined(end,2) = max(joined(end,2),ranges(ith_range,2));
    end
end
end % Ends fcn_INTERNAL_joinRanges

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

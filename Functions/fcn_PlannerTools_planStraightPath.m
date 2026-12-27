function [cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed, numOnSeam, segments] = fcn_PlannerTools_planStraightPath(start, finish, allPoints, polytopes, figNum, tolerance, options)
% fcn_PlannerTools_planStraightPath
% Plans the simplest path: straight from the start to the finish, through
% every polytope (obstacle) in the way. Gives what that path costs, how much
% of it is inside and outside the polytopes, and how many it goes through.
%
% Only the inside of a polytope counts. A path that touches a corner, goes
% along a side, or goes along a side that two polytopes share, is outside
% them there. This is the rule that fcn_PlannerTools_countObstaclesInPath
% uses for "through" when it is given a tolerance. With a tolerance, this
% function also counts the seams: stretches with no room on either side, such
% as along a side that two polytopes share.
%
% It also gives the path cut into segments, one where each number of
% polytopes begins and ends, so a caller can see where polytopes overlap.
%
% FORMAT:
%
%       [cost, distanceInPolytopes, distanceOutsidePolytopes, numPolytopesTraversed, ...
%           numOnSeam, segments] = fcn_PlannerTools_planStraightPath(...
%           start, finish, allPoints, polytopes, ...
%           (Tolerance=tolerance), (FigNum=figNum))
%
%      The optional inputs can be given by name, as above, or by position,
%      in this order:
%
%       ... = fcn_PlannerTools_planStraightPath(...
%           start, finish, allPoints, polytopes, (figNum), (tolerance))
%
%      Giving one input both ways in one call is an error.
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
%            polytope; the last repeats the first. Corners may point inward,
%            except with a tolerance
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
%      Tolerance: how far to look to the left and to the right of the path
%      for seams, more than 0, in the units of the map. For example, 0.01 in a
%      map in meters. A side has room when no point on it, nearer than this,
%      is inside a polytope. [] (the default) does not look for seams. It
%      changes only the last two outputs.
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
%      numOnSeam: how many unbroken stretches of the path are on a seam, as
%      fcn_PlannerTools_countObstaclesInPath counts them. [] without a
%      tolerance, as the seams are not looked at. A seam is free space in all
%      outputs above, and adds nothing to the cost
%
%      segments: an S x 4 matrix, the path cut wherever it goes into or out
%      of a polytope, or onto or off a seam. One row per segment, in order:
%      [from to numPolytopes isOnSeam]
%         from, to: where it begins and ends, as distances along the path
%            from the start
%         numPolytopes: how many polytopes it is inside of. 0 is free space,
%            2 or more is where polytopes overlap
%         isOnSeam: 1 if it is on a seam, else 0. NaN without a tolerance
%      The lengths of all segments add up to the length of the path. A seam
%      can have no length, such as where the path slips between two touching
%      corners: it is a row of its own, with from equal to to. If the start
%      is the finish, there are no rows.
%
% DEPENDENCIES:
%
%      fcn_PlannerTools_polytopesNearLine
%      fcn_PlannerTools_countObstaclesInPath (only with a tolerance)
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
% - New optional input Tolerance, and two new outputs: numOnSeam, how many
%   % seams the path runs on, and segments, how many polytopes each part of
%   % the path is inside of. The outputs before them do not change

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
    figNum = []            % by position
    tolerance = []         % by position
    options.FigNum = []    % by name. [] for no plot, -1 for fast mode
    options.Tolerance = [] % by name. [] to not look for seams
end

% Use whichever form was given
figNum    = fcn_INTERNAL_mergeInput(figNum, options.FigNum, 'FigNum');
tolerance = fcn_INTERNAL_mergeInput(tolerance, options.Tolerance, 'Tolerance');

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
        if ~isempty(tolerance) && (~isnumeric(tolerance) || ~isscalar(tolerance) || ~isfinite(tolerance) || tolerance<=0)
            error('PlannerTools:planStraightPath:badTolerance', ...
                'The tolerance must be one number, more than 0.');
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
pathLength = norm(finishXY - startXY);

extraCost = 0; % what the polytopes add to the length
numPolytopesTraversed = 0;
insideRanges = zeros(0,2); % [from to] of each part inside a polytope, as distances along the path

% Lengths below this are rounding, not real. It follows the size of the map,
% as in fcn_PlannerTools_countObstaclesInPath, so any units work. The second
% part is for maps very far from [0 0], where numbers are coarser
allXY = [startXY; finishXY];
if ~isempty(polytopes)
    allXY = [allXY; vertcat(polytopes.vertices)];
end
tiny = max(1e-9*max(max(allXY,[],1)-min(allXY,[],1)), 16*eps(max(abs(allXY(:)))));

if pathLength>0 && ~isempty(polytopes)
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

% The seams. What a seam is has one home, fcn_PlannerTools_countObstaclesInPath
numOnSeam = [];
seamRanges = [];
if ~isempty(tolerance)
    if flag_check_inputs
        innerFigNum = []; % it checks that the polytopes are convex
    else
        innerFigNum = -1;
    end
    path = [startXY 1 -1 1; finishXY 2 -1 1];
    [~, ~, numOnSeam, seamRanges] = fcn_PlannerTools_countObstaclesInPath( ...
        path, innerFigNum, fcn_INTERNAL_makeShapes(polytopes), tolerance);
end

% Cut the path into segments, so that no part of it counts twice
segments = fcn_INTERNAL_cutIntoSegments(pathLength, insideRanges, seamRanges, max(1e-3*tolerance,4*tiny), tiny);
isInside = segments(:,3)>0;
distanceInPolytopes = sum(segments(isInside,2)-segments(isInside,1),1);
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
    partLabels = {'Inside a polytope','Inside 2 or more (overlap)','On a seam'};
    partColors = [1 0 0; 0.5 0 0.5; 1 0.6 0];
    isOfPart = [segments(:,3)==1, segments(:,3)>=2, segments(:,4)==1];
    for ith_part = 1:3
        theseSegments = segments(isOfPart(:,ith_part),1:2);
        if isempty(theseSegments)
            continue;
        end
        forward = (finishXY - startXY)/pathLength;
        partXY = nan(3*size(theseSegments,1),2);
        partXY(1:3:end,:) = startXY + theseSegments(:,1)*forward;
        partXY(2:3:end,:) = startXY + theseSegments(:,2)*forward;
        plot(axesHandle,partXY(:,1),partXY(:,2),'.-','Color',partColors(ith_part,:), ...
            'LineWidth',5,'MarkerSize',20,'DisplayName',partLabels{ith_part});
    end

    titleText = sprintf('Cost %.4g: %.4g inside %.0f polytopes, %.4g outside', ...
        cost, distanceInPolytopes, numPolytopesTraversed, distanceOutsidePolytopes);
    if ~isempty(tolerance)
        titleText = sprintf('%s. Seams: %.0f', titleText, numOnSeam);
    end
    title(axesHandle,titleText);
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
insideRanges = fcn_INTERNAL_joinRanges([cuts([isInside; false]) cuts([false; isInside])]*wayLength, tiny);
end % Ends fcn_INTERNAL_findInside

%% fcn_INTERNAL_joinRanges
function joined = fcn_INTERNAL_joinRanges(ranges, tiny)
% Joins ranges ([from to], one per row, in order) that touch: a path that
% passes a corner that points inward, or a point in the middle of a side,
% stays inside
joined = zeros(0,2);
for ith_range = 1:size(ranges,1)
    if isempty(joined) || ranges(ith_range,1)>joined(end,2)+tiny
        joined(end+1,:) = ranges(ith_range,:); %#ok<AGROW>
    else
        joined(end,2) = ranges(ith_range,2);
    end
end
end % Ends fcn_INTERNAL_joinRanges

%% fcn_INTERNAL_makeShapes
function shapes = fcn_INTERNAL_makeShapes(polytopes)
% The polytopes as fcn_PlannerTools_countObstaclesInPath takes them: the
% corners as xv and yv, without the last one, which repeats the first. Made
% from vertices, so that all outputs come from the same corners
shapes = struct('xv',cell(1,length(polytopes)),'yv',[]);
for ith_poly = 1:length(polytopes)
    corners = polytopes(ith_poly).vertices;
    if isequal(corners(1,:),corners(end,:))
        corners = corners(1:end-1,:);
    end
    shapes(ith_poly).xv = corners(:,1)';
    shapes(ith_poly).yv = corners(:,2)';
end
end % Ends fcn_INTERNAL_makeShapes

%% fcn_INTERNAL_cutIntoSegments
function segments = fcn_INTERNAL_cutIntoSegments(pathLength, insideRanges, seamRanges, snapDistance, tiny)
% Cuts the path at every end of the ranges ([from to], as distances along
% the path), and counts how many polytopes each segment is inside of:
% [from to numPolytopes isOnSeam]. insideRanges has a row for each part
% inside each polytope; the parts of one polytope never overlap, so the
% number of rows over a segment is the number of polytopes. seamRanges is
% [] if the seams were not looked at
segments = zeros(0,4);
if 0==pathLength
    return; % one point: it has no segments
end

% Where a seam begins as the path leaves a polytope, the two places are found
% in different ways, and differ by rounding. Move the end of the seam, so that
% no sliver is left between them, and the seams never move a polytope's end
fixedMarks = [0; pathLength; insideRanges(:)];
for ith_end = 1:numel(seamRanges)
    [gap, nearestMark] = min(abs(fixedMarks-seamRanges(ith_end)));
    if gap<=snapDistance
        seamRanges(ith_end) = fixedMarks(nearestMark);
    end
end

marks = sort([fixedMarks; seamRanges(:)]);
marks = marks([true; diff(marks)>tiny]); % ends that differ by rounding are one
marks(end) = pathLength;
middles = (marks(1:end-1)+marks(2:end))/2;
numPolytopes = sum(middles'>insideRanges(:,1) & middles'<insideRanges(:,2), 1)';
isOnSeam = nan(length(middles),1);
if ~isequal(seamRanges,[])
    isOnSeam = double(any(middles'>seamRanges(:,1) & middles'<seamRanges(:,2), 1)');
end
segments = [marks(1:end-1) marks(2:end) numPolytopes isOnSeam];

% A seam of no length is a row of its own, between the two it separates
for ith_seam = 1:size(seamRanges,1)
    if diff(seamRanges(ith_seam,:))<=tiny
        [~, nearestMark] = min(abs(marks-seamRanges(ith_seam,1)));
        segments(end+1,:) = [marks(nearestMark)*[1 1] 0 1]; %#ok<AGROW>
    end
end
segments = sortrows(segments,[1 2]);
end % Ends fcn_INTERNAL_cutIntoSegments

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

function [numAround, numThrough, numOnSeam, seamRanges] = fcn_PlannerTools_countObstaclesInPath(path, figNum, polytopes, tolerance, options)
% fcn_PlannerTools_countObstaclesInPath
% Counts the obstacles met along a path, with those the path goes through
% counted apart from those it goes around.
%
% There are two ways to count:
%
%   With a tolerance, by where the path runs. A path that goes along the
%   edge of an obstacle, and has room to move a little away from it, goes
%   around it. A third count is of the seams: stretches where the path is
%   not inside an obstacle but has no room on either side, such as along an
%   edge that two obstacles share.
%
%   Without a tolerance, by the obstacle IDs of the path's points only. This
%   is for planners whose paths turn only at the corners of obstacles.
%   NOTE: this way, going along the edge of an obstacle, from one corner to
%   the next, counts as going THROUGH it.
%
% FORMAT:
%
%       [numAround, numThrough, numOnSeam, seamRanges] = fcn_PlannerTools_countObstaclesInPath(...
%           path, (Polytopes=polytopes), (Tolerance=tolerance), (FigNum=figNum))
%
%      The optional inputs can be given by name, as above, or by position,
%      in this order:
%
%       ... = fcn_PlannerTools_countObstaclesInPath(...
%           path, (figNum), (polytopes), (tolerance))
%
%      Giving one input both ways in one call is an error.
%
% INPUTS:
%
%      path: a P x 5 matrix, one point of the path per row, in order from
%      the start to the finish: [x y pointID obstacleID isEnd]
%         pointID: the number of the point
%         obstacleID: the number of the obstacle the point is on. The first
%            point, the start, is on no obstacle and must have -1
%         isEnd: 1 if the point is a beginning or ending point, else 0
%      With a tolerance, x and y are used to count. Without one, only
%      obstacleID is, and x and y are used to plot.
%
%     (OPTIONAL INPUTS)
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
%      Polytopes: the obstacles, a structure array with the fields xv and
%      yv: 1 x V vectors of the corners' x- and y-coordinates, in order
%      around the shape. Needed with a tolerance; without one, only drawn.
%      Each must be convex: no corner may point inward. A map without
%      obstacles is an empty structure array: struct([])
%
%      Tolerance: how far to look to the left and to the right of the path,
%      more than 0, in the units of the map. For example, 0.01 in a map in
%      meters. A side has room when no point on it, nearer than this, is
%      inside an obstacle. [] (the default) counts by the obstacle IDs.
%
%      Any units may be used, as long as all inputs use the same ones.
%
% OUTPUTS:
%
%      With a tolerance. A meeting with an obstacle lasts as long as the
%      path stays on its edge or inside it.
%
%      numAround: how many meetings are along an edge or at a corner, with
%      room on at least one side at one place or more, and never inside
%
%      numThrough: how many meetings go inside the obstacle
%
%      numOnSeam: how many unbroken stretches of the path are on a seam.
%      They are added to neither of the other two. A stretch can have no
%      length, such as where the path slips between two touching corners.
%
%      seamRanges: a numOnSeam x 2 matrix, where each of these stretches is:
%      [from to], as distances along the path from its first point
%
%      Without a tolerance:
%
%      numAround: how many obstacles the path goes around: it touches a
%      corner, and its next point is not on the same obstacle
%
%      numThrough: how many obstacles the path goes through: two points in
%      a row are on the same obstacle, also when the path only follows an
%      edge (see the note above). Such a pair counts once.
%
%      numOnSeam and seamRanges: [], as the seams are not looked at
%
%      The limit of the tolerance: it shows that there is room beside each
%      place on the path. It does not show that one shifted path clears the
%      whole map. The rule, with pictures, is in
%      Documents/Documentation_PlannerTools_seamCount.md.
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
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - New optional inputs Polytopes and Tolerance, and a third output,
%   % numOnSeam: with a tolerance, going along an edge counts as around, and
%   % stretches with no room on either side are counted apart (W008). With
%   % no tolerance, the counts are as before
% - Fixed bug B007: with a tolerance, a map without obstacles, struct([]),
%   % was an error. All its counts are now 0
% - New fourth output, seamRanges: where the seams are

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    path
    figNum = []            % by position
    polytopes = []         % by position
    tolerance = []         % by position
    options.FigNum = []    % by name. [] for no plot, -1 for fast mode
    options.Polytopes = [] % by name. The obstacles
    options.Tolerance = [] % by name. [] to count by the obstacle IDs only
end

% Use whichever form was given
figNum    = fcn_INTERNAL_mergeInput(figNum, options.FigNum, 'FigNum');
polytopes = fcn_INTERNAL_mergeInput(polytopes, options.Polytopes, 'Polytopes');
tolerance = fcn_INTERNAL_mergeInput(tolerance, options.Tolerance, 'Tolerance');

% A map without obstacles is an empty structure array. It is not the same as
% obstacles that were forgotten, which are [], and are an error below
if isempty(polytopes) && (isstruct(polytopes) || isstruct(options.Polytopes))
    polytopes = struct('xv',{},'yv',{});
end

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
        if ~isempty(tolerance) && (~isnumeric(tolerance) || ~isscalar(tolerance) || ~isfinite(tolerance) || tolerance<=0)
            error('PlannerTools:countObstaclesInPath:badTolerance', ...
                'The tolerance must be one number, more than 0.');
        end
        if ~isempty(tolerance) || ~isempty(polytopes)
            fcn_INTERNAL_checkShapes(polytopes);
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

if ~isempty(tolerance)
    % Count by where the path runs
    [numAround, numThrough, numOnSeam, stretches] = fcn_INTERNAL_countByPlace(path(:,1:2), polytopes, tolerance);
    seamRanges = stretches.SeamRanges;
else
    % Count by the obstacle IDs alone. The seams are not looked at
    numOnSeam = [];
    seamRanges = [];
    numAround = 0;
    numThrough = 0;
    flagStartsThrough = false(length(obstacleIDs),1); % for the plot only
    ith_point = 2;
    while ith_point < length(obstacleIDs)
        if obstacleIDs(ith_point)==obstacleIDs(ith_point+1)
            % The next point is on the same obstacle: the path goes through
            % it, from corner to corner. Both points are used up
            numThrough = numThrough + 1;
            flagStartsThrough(ith_point) = true;
            ith_point = ith_point + 2;
        else
            % The next point is elsewhere: the path went around this obstacle
            numAround = numAround + 1;
            ith_point = ith_point + 1;
        end
    end
end % Ends if there is a tolerance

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

    % The obstacles, if they are given
    if ~isempty(polytopes)
        for ith_poly = 1:length(polytopes)
            patchHandle = patch(axesHandle, 'XData', polytopes(ith_poly).xv(:), 'YData', polytopes(ith_poly).yv(:), ...
                'FaceColor', [0.5 0.5 0.5], 'FaceAlpha', 0.3, 'EdgeColor', [0.4 0.4 0.4], 'DisplayName', 'Obstacles');
            if ith_poly>1
                set(patchHandle,'HandleVisibility','off'); % one entry in the legend is enough
            end
        end
    end

    % The path, then its classed parts over it. A row of NaN after each part
    % keeps the parts from being joined
    plot(axesHandle,path(:,1),path(:,2),'b.-','MarkerSize',20,'LineWidth',2,'DisplayName','Path');
    if ~isempty(tolerance)
        classLabels = {'Clear','Along an edge (around)','On a seam','Through an obstacle'};
        classColors = [0 0 1; 0 0.6 0; 1 0.6 0; 1 0 0];
        for ith_class = 2:4
            pieces = find(stretches.Classes(2:2:end)==ith_class);
            partXY = nan(3*length(pieces),2);
            partXY(1:3:end,:) = stretches.XY(pieces,:);
            partXY(2:3:end,:) = stretches.XY(pieces+1,:);
            % A touch or a seam of no length is one point
            pointClasses = [stretches.Classes(1:2:end); [0 stretches.Classes(2:2:end)]; [stretches.Classes(2:2:end) 0]];
            isAlone = pointClasses(1,:)==ith_class & pointClasses(2,:)~=ith_class & pointClasses(3,:)~=ith_class;
            if ~isempty(pieces)
                plot(axesHandle,partXY(:,1),partXY(:,2),'-','Color',classColors(ith_class,:),'LineWidth',5,'DisplayName',classLabels{ith_class});
            end
            if any(isAlone)
                plot(axesHandle,stretches.XY(isAlone,1),stretches.XY(isAlone,2),'o','Color',classColors(ith_class,:), ...
                    'MarkerSize',12,'LineWidth',3,'DisplayName',[classLabels{ith_class} ', at one point']);
            end
        end
        title(axesHandle,sprintf('Around: %.0f, through: %.0f, on a seam: %.0f',numAround,numThrough,numOnSeam));
    else
        throughXY = nan(3*numThrough,2);
        throughStarts = find(flagStartsThrough);
        for ith_part = 1:numThrough
            throughXY(3*ith_part-2:3*ith_part-1,:) = path(throughStarts(ith_part)+[0 1],1:2);
        end
        if numThrough>0
            plot(axesHandle,throughXY(:,1),throughXY(:,2),'r-','LineWidth',4,'DisplayName','Through an obstacle');
        end
        title(axesHandle,sprintf('Obstacles gone around: %.0f, gone through: %.0f',numAround,numThrough));
    end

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

%% fcn_INTERNAL_checkShapes
function fcn_INTERNAL_checkShapes(polytopes)
% The obstacles must have corners, in order around the shape, and no corner
% that points inward: at every corner the outline turns the same way
if ~isstruct(polytopes) || ~all(isfield(polytopes,{'xv','yv'}))
    error('PlannerTools:countObstaclesInPath:badPolytopes', ...
        'polytopes must be a structure array with the fields xv and yv. They are needed with a tolerance.');
end
for ith_poly = 1:length(polytopes)
    corners = [polytopes(ith_poly).xv(:) polytopes(ith_poly).yv(:)];
    if size(corners,1)<3 || any(~isfinite(corners(:)))
        error('PlannerTools:countObstaclesInPath:badPolytopes', ...
            'Polytope %.0f must have at least 3 corners, all finite numbers.', ith_poly);
    end
    sides = circshift(corners,-1,1) - corners;
    nextSides = circshift(sides,-1,1);
    turns = sides(:,1).*nextSides(:,2) - sides(:,2).*nextSides(:,1);
    smallTurn = 1e-9*max(sum(sides.^2,2)); % rounding, on a straight side
    if any(turns>smallTurn) && any(turns<-smallTurn)
        error('PlannerTools:countObstaclesInPath:notConvex', ...
            'Polytope %.0f has a corner that points inward. With a tolerance, every polytope must be convex.', ith_poly);
    end
end
end % Ends fcn_INTERNAL_checkShapes

%% fcn_INTERNAL_countByPlace
function [numAround, numThrough, numOnSeam, stretches] = fcn_INTERNAL_countByPlace(pathXY, polytopes, tolerance)
% Counts by where the path runs, as Documents/
% Documentation_PlannerTools_seamCount.md describes. In short:
%  1. For each leg of the path and each obstacle, find from where to where
%     along the path the obstacle is touched, is entered, and is beside the
%     path on the left or right, nearer than the tolerance.
%  2. These ends cut the path into pieces. In a piece nothing changes, so
%     each piece, and each cut between two pieces, has one class.
%  3. Count the meetings with obstacles, and the stretches on a seam.
% stretches holds where the cuts, the pieces' classes, and the seams are

% Lengths below this are rounding, not real
allCorners = [[polytopes.xv]' [polytopes.yv]'];
tiny = 1e-9*max(1e-9, max(max([pathXY; allCorners],[],1) - min([pathXY; allCorners],[],1)));

% Leave out points that repeat the one before
isRepeat = [false; sqrt(sum(diff(pathXY,1,1).^2,2))<=tiny];
pathXY = pathXY(~isRepeat,:);
numLegs = size(pathXY,1)-1;
numPolys = length(polytopes);
numAround = 0;
numThrough = 0;
numOnSeam = 0;
stretches = struct('Cuts',0,'XY',pathXY(1,:),'Classes',1,'SeamRanges',zeros(0,2));
if numLegs<1
    return; % one point only: it goes nowhere
end
legVectors = diff(pathXY,1,1);
legLengths = sqrt(sum(legVectors.^2,2));
forward = legVectors./legLengths;
leftward = [-forward(:,2) forward(:,1)];
legStarts = [0; cumsum(legLengths)]; % distance along the path

%%% 1. From where to where. One row each: [from, to, obstacle]
touched = zeros(0,3);
entered = zeros(0,3);
beside = {zeros(0,3), zeros(0,3)}; % on the left, on the right
for ith_leg = 1:numLegs
    for ith_poly = 1:numPolys
        % The corners as seen along the leg: how far along, how far to the left
        fromStart = [polytopes(ith_poly).xv(:) polytopes(ith_poly).yv(:)] - pathXY(ith_leg,:);
        along  = fromStart*forward(ith_leg,:)';
        across = fromStart*leftward(ith_leg,:)';

        range = fcn_INTERNAL_rangeInBand(along, across, -tiny, tiny, legLengths(ith_leg));
        if ~isempty(range) && range(2)>=range(1)-tiny
            range = [min(range) max(range)];
            touched(end+1,:) = [legStarts(ith_leg)+range ith_poly]; %#ok<AGROW>
            if max(across)>tiny && min(across)<-tiny && diff(range)>tiny
                entered(end+1,:) = [legStarts(ith_leg)+range ith_poly]; %#ok<AGROW>
            end
        end
        for ith_side = 1:2
            toSide = across*(3-2*ith_side); % how far to this side
            if max(toSide)>tiny && min(toSide)<tolerance-tiny
                range = fcn_INTERNAL_rangeInBand(along, toSide, 0, tolerance, legLengths(ith_leg));
                if ~isempty(range) && diff(range)>tiny
                    beside{ith_side}(end+1,:) = [legStarts(ith_leg)+range ith_poly];
                end
            end
        end
    end
end

% At a turn, look in every direction between the sides of the two legs
for ith_turn = 1:numLegs-1
    for ith_side = 1:2
        before = leftward(ith_turn,:)*(3-2*ith_side);
        after  = leftward(ith_turn+1,:)*(3-2*ith_side);
        turnSize = before(1)*after(2) - before(2)*after(1);
        if abs(turnSize)<1e-9
            continue; % straight on, or straight back
        end
        % On the inner side of a turn of more than 90 degrees, these
        % directions would cross the path. Look between the two legs instead
        isInnerSide = (turnSize>0)==(1==ith_side); % a left turn has its inner side on the left
        if isInnerSide && dot(forward(ith_turn,:),forward(ith_turn+1,:))<0
            before = -forward(ith_turn,:);
            after  = forward(ith_turn+1,:);
            turnSize = before(1)*after(2) - before(2)*after(1);
        end
        if turnSize<0
            [before, after] = deal(after, before);
        end
        for ith_poly = 1:numPolys
            corners = [polytopes(ith_poly).xv(:) polytopes(ith_poly).yv(:)] - pathXY(ith_turn+1,:);
            % Keep what lies counterclockwise of one direction and clockwise
            % of the other
            corners = fcn_INTERNAL_cutShape(corners, [-before(2) before(1)], 0);
            corners = fcn_INTERNAL_cutShape(corners, [after(2) -after(1)], 0);
            if size(corners,1)>=3 && polyarea(corners(:,1),corners(:,2))>tiny*tolerance && ...
                    fcn_INTERNAL_distanceToOutline([0 0],corners)<tolerance-tiny
                beside{ith_side}(end+1,:) = [legStarts(ith_turn+1)*[1 1] ith_poly];
            end
        end
    end
end

%%% 2. Cut the path at every end found. Along the path, cuts and pieces take
% turns: cut 1, piece 1, cut 2, piece 2, ... So odd columns are cuts
cuts = sort([0; legStarts(end); reshape([touched(:,1:2); entered(:,1:2); beside{1}(:,1:2); beside{2}(:,1:2)],[],1)]);
cuts = cuts([true; diff(cuts)>4*tiny]);
isTouched = fcn_INTERNAL_markColumns(touched, cuts, numPolys, true);
isEntered = fcn_INTERNAL_markColumns(entered, cuts, numPolys, false);
isInside  = any(isEntered,1);
isInside(3:2:end-2) = isInside(3:2:end-2) | (isInside(2:2:end-3) & isInside(4:2:end-1)); % a cut between two inside pieces
isBeside = cell(1,2);
for ith_side = 1:2
    isBeside{ith_side} = fcn_INTERNAL_markColumns(beside{ith_side}, cuts, numPolys, false);
    isBeside{ith_side}(:,isInside) = false; % inside is through, whatever is beside it
end

% On a seam: blocked on both sides
isSeam = any(isBeside{1},1) & any(isBeside{2},1);

% On a seam too: one obstacle ends on one side, and soon another begins on
% the other side, with a narrow gap between them
runs = {fcn_INTERNAL_findRuns(isBeside{1}), fcn_INTERNAL_findRuns(isBeside{2})};
for ith_run = 1:size(runs{1},1)
    for jth_run = 1:size(runs{2},1)
        leftRun  = runs{1}(ith_run,:);
        rightRun = runs{2}(jth_run,:);
        if leftRun(3)==rightRun(3)
            continue; % the same obstacle
        end
        % The cuts at the ends of the two runs
        leftCuts  = [fcn_INTERNAL_cutBefore(leftRun(1))  fcn_INTERNAL_cutAfter(leftRun(2))];
        rightCuts = [fcn_INTERNAL_cutBefore(rightRun(1)) fcn_INTERNAL_cutAfter(rightRun(2))];
        if leftCuts(2)<=rightCuts(1)
            cutPair = [leftCuts(2) rightCuts(1)];
            polyPair = [leftRun(3) rightRun(3)];
        elseif rightCuts(2)<=leftCuts(1)
            cutPair = [rightCuts(2) leftCuts(1)];
            polyPair = [rightRun(3) leftRun(3)];
        else
            continue; % side by side: found above
        end
        places = cuts((cutPair+1)/2);
        if places(2)-places(1)<tolerance-tiny && ~any(isInside(cutPair(1):cutPair(2)))
            nearCorners = cell(1,2);
            for kth = 1:2
                poly = polytopes(polyPair(kth));
                nearCorners{kth} = fcn_INTERNAL_keepNear([poly.xv(:) poly.yv(:)], ...
                    fcn_INTERNAL_pointAt(places(kth),pathXY,legStarts,forward), tolerance);
            end
            % The path must go between the two: the line that joins their
            % nearest points meets the path there. Without this, a path that
            % turns sharply back beside two obstacles would seem to go
            % between them, as both change from its left to its right
            [gapWidth, joiningLines] = fcn_INTERNAL_findGap(nearCorners{1}, nearCorners{2}, tiny);
            % "There" is from just before to just after, but not around a turn
            there = [max(places(1)-tolerance, max(legStarts(legStarts<=places(1)+4*tiny))); ...
                min(places(2)+tolerance, min(legStarts(legStarts>=places(2)-4*tiny)))];
            if gapWidth<tolerance-tiny && fcn_INTERNAL_meetsPath(joiningLines, there, pathXY, legStarts, forward, 10*tiny)
                isSeam(cutPair(1):cutPair(2)) = true;
            end
        end
    end
end

% The class of each column: 1 clear, 2 along an edge, 3 on a seam, 4 through.
% A cut takes the class of the more blocked piece beside it
classes = ones(1,2*length(cuts)-1);
classes(any(isTouched,1)) = 2;
classes(isSeam) = 3;
classes(isInside) = 4;
pieceClasses = [0 classes(2:2:end) 0];
fromPieces = max(pieceClasses(1:end-1),pieceClasses(2:end));
cutClasses = classes(1:2:end);
cutClasses(fromPieces>=3) = max(cutClasses(fromPieces>=3), fromPieces(fromPieces>=3));
classes(1:2:end) = cutClasses;

%%% 3. Count
meetings = fcn_INTERNAL_findRuns(isTouched);
for ith_meeting = 1:size(meetings,1)
    columns = meetings(ith_meeting,1):meetings(ith_meeting,2);
    if any(isEntered(meetings(ith_meeting,3),columns))
        numThrough = numThrough + 1;
    elseif any(classes(columns)==2)
        numAround = numAround + 1;
    end
end
seamRuns = fcn_INTERNAL_findRuns(classes==3);
numOnSeam = size(seamRuns,1);

stretches.Cuts = cuts;
stretches.XY = zeros(length(cuts),2);
for ith_cut = 1:length(cuts)
    stretches.XY(ith_cut,:) = fcn_INTERNAL_pointAt(cuts(ith_cut),pathXY,legStarts,forward);
end
stretches.Classes = classes;
stretches.SeamRanges = zeros(numOnSeam,2);
for ith_seam = 1:numOnSeam
    seamCuts = [fcn_INTERNAL_cutBefore(seamRuns(ith_seam,1)) fcn_INTERNAL_cutAfter(seamRuns(ith_seam,2))];
    stretches.SeamRanges(ith_seam,:) = cuts((seamCuts+1)/2)';
end
end % Ends fcn_INTERNAL_countByPlace

%% fcn_INTERNAL_rangeInBand
function range = fcn_INTERNAL_rangeInBand(along, across, low, high, legLength)
% From where to where, along a leg, a convex shape has a part between two
% lines beside the leg: at the distances low and high from it. along and
% across place the shape's corners. [] if there is no such part on the leg
nextAlong  = circshift(along,-1);
nextAcross = circshift(across,-1);
places = along(across>=low & across<=high);
for level = [low high]
    isCrossing = (across<level & nextAcross>level) | (across>level & nextAcross<level);
    fractions = (level-across(isCrossing))./(nextAcross(isCrossing)-across(isCrossing));
    places = [places; along(isCrossing) + fractions.*(nextAlong(isCrossing)-along(isCrossing))]; %#ok<AGROW>
end
rounding = 1e-9*legLength;
if isempty(places) || min(places)>legLength+rounding || max(places)<-rounding
    range = [];
else
    range = [min(max(min(places),0),legLength) max(min(max(places),legLength),0)];
end
end % Ends fcn_INTERNAL_rangeInBand

%% fcn_INTERNAL_markColumns
function isMarked = fcn_INTERNAL_markColumns(ranges, cuts, numPolys, flagMarkEnds)
% One row per obstacle, one column per cut and piece of the path: true where
% one of the ranges ([from, to, obstacle]) is. A range of no length marks its
% cut. The cuts at the ends of a longer one are marked only if asked
isMarked = false(numPolys,2*length(cuts)-1);
for ith_range = 1:size(ranges,1)
    [~, firstCut] = min(abs(cuts-ranges(ith_range,1)));
    [~, lastCut]  = min(abs(cuts-ranges(ith_range,2)));
    columns = 2*firstCut-1:2*lastCut-1;
    if ~flagMarkEnds && length(columns)>1
        columns = columns(2:end-1);
    end
    isMarked(ranges(ith_range,3),columns) = true;
end
end % Ends fcn_INTERNAL_markColumns

%% fcn_INTERNAL_findRuns
function runs = fcn_INTERNAL_findRuns(isMarked)
% The unbroken runs of true in each row: [first column, last column, row]
runs = zeros(0,3);
for ith_row = 1:size(isMarked,1)
    changes = diff([false isMarked(ith_row,:) false]);
    firstColumns = find(changes==1)';
    lastColumns  = find(changes==-1)'-1;
    runs = [runs; firstColumns lastColumns ith_row*ones(length(firstColumns),1)]; %#ok<AGROW>
end
end % Ends fcn_INTERNAL_findRuns

%% fcn_INTERNAL_cutBefore
function column = fcn_INTERNAL_cutBefore(column)
% The column of the cut where a run begins (cuts are the odd columns)
column = column - (0==mod(column,2));
end % Ends fcn_INTERNAL_cutBefore

%% fcn_INTERNAL_cutAfter
function column = fcn_INTERNAL_cutAfter(column)
% The column of the cut where a run ends (cuts are the odd columns)
column = column + (0==mod(column,2));
end % Ends fcn_INTERNAL_cutAfter

%% fcn_INTERNAL_pointAt
function pointXY = fcn_INTERNAL_pointAt(distanceAlong, pathXY, legStarts, forward)
% The point at a distance along the path
ith_leg = find(legStarts(1:end-1)<=distanceAlong,1,'last');
pointXY = pathXY(ith_leg,:) + (distanceAlong-legStarts(ith_leg))*forward(ith_leg,:);
end % Ends fcn_INTERNAL_pointAt

%% fcn_INTERNAL_cutShape
function corners = fcn_INTERNAL_cutShape(corners, direction, limit)
% Cuts a convex shape along a line, and keeps the part where the corners'
% distance along direction is at least limit
heights = corners*direction' - limit;
numCorners = size(corners,1);
kept = zeros(0,2);
for ith_corner = 1:numCorners
    next = mod(ith_corner,numCorners)+1;
    if heights(ith_corner)>=0
        kept(end+1,:) = corners(ith_corner,:); %#ok<AGROW>
    end
    if (heights(ith_corner)>0 && heights(next)<0) || (heights(ith_corner)<0 && heights(next)>0)
        fraction = heights(ith_corner)/(heights(ith_corner)-heights(next));
        kept(end+1,:) = corners(ith_corner,:) + fraction*(corners(next,:)-corners(ith_corner,:)); %#ok<AGROW>
    end
end
corners = kept;
end % Ends fcn_INTERNAL_cutShape

%% fcn_INTERNAL_keepNear
function corners = fcn_INTERNAL_keepNear(corners, center, distance)
% The part of a convex shape that is near a point: inside a circle, drawn
% with 32 straight sides just outside it
for angle = (0:31)*2*pi/32
    direction = [cos(angle) sin(angle)];
    corners = fcn_INTERNAL_cutShape(corners, -direction, -(center*direction'+distance*(1+1e-9)));
end
end % Ends fcn_INTERNAL_keepNear

%% fcn_INTERNAL_distanceToOutline
function [distance, nearestXY] = fcn_INTERNAL_distanceToOutline(pointXY, corners)
% The shortest distance from a point to the outline of a shape, and the
% nearest point on the outline
sides = circshift(corners,-1,1) - corners;
fromCorners = pointXY - corners;
fractions = sum(fromCorners.*sides,2)./max(sum(sides.^2,2),realmin);
nearest = corners + min(max(fractions,0),1).*sides;
[squaredDistance, nearestSide] = min(sum((pointXY-nearest).^2,2));
distance = sqrt(squaredDistance);
nearestXY = nearest(nearestSide,:);
end % Ends fcn_INTERNAL_distanceToOutline

%% fcn_INTERNAL_findGap
function [gapWidth, joiningLines] = fcn_INTERNAL_findGap(cornersA, cornersB, tiny)
% The shortest distance between two shapes, and the line that joins their
% nearest points, as [x1 y1 x2 y2]. There are several such lines, one per
% row, when sides face each other. The distance is Inf if one shape has no
% corners. For shapes that do not cross, it is at a corner of one of them
numA = size(cornersA,1);
numB = size(cornersB,1);
if 0==numA || 0==numB
    gapWidth = Inf;
    joiningLines = zeros(0,4);
    return;
end
fromCorners = [cornersA; cornersB];
distances = zeros(numA+numB,1);
allLines = zeros(numA+numB,4);
for ith_corner = 1:numA+numB
    if ith_corner<=numA
        otherShape = cornersB;
    else
        otherShape = cornersA;
    end
    [distances(ith_corner), nearestXY] = fcn_INTERNAL_distanceToOutline(fromCorners(ith_corner,:), otherShape);
    allLines(ith_corner,:) = [fromCorners(ith_corner,:) nearestXY];
end
gapWidth = min(distances);
joiningLines = allLines(distances<=gapWidth+tiny,:);
end % Ends fcn_INTERNAL_findGap

%% fcn_INTERNAL_meetsPath
function isMeeting = fcn_INTERNAL_meetsPath(lines, stretch, pathXY, legStarts, forward, limit)
% True if one of the lines ([x1 y1 x2 y2]) meets the path, in the stretch
% [from; to] given as distances along the path. Nearer than limit is meeting
isMeeting = false;
for ith_leg = 1:size(forward,1)
    from = max(stretch(1),legStarts(ith_leg)) - legStarts(ith_leg);
    to   = min(stretch(2),legStarts(ith_leg+1)) - legStarts(ith_leg);
    if from>to
        continue; % this leg is not in the stretch
    end
    legEnds = pathXY(ith_leg,:) + [from; to]*forward(ith_leg,:);
    for ith_line = 1:size(lines,1)
        lineEnds = [lines(ith_line,1:2); lines(ith_line,3:4)];

        % They cross if each has its ends on both sides of the other
        sidesOfLeg  = (lineEnds-legEnds(1,:))*[-forward(ith_leg,2); forward(ith_leg,1)];
        lineVector  = lineEnds(2,:) - lineEnds(1,:);
        sidesOfLine = (legEnds-lineEnds(1,:))*[-lineVector(2); lineVector(1)];
        isCrossing = prod(sidesOfLeg)<0 && prod(sidesOfLine)<0;

        % They touch if an end of one is on the other
        if isCrossing || ...
                fcn_INTERNAL_distanceToOutline(lineEnds(1,:),legEnds)<=limit || fcn_INTERNAL_distanceToOutline(lineEnds(2,:),legEnds)<=limit || ...
                fcn_INTERNAL_distanceToOutline(legEnds(1,:),lineEnds)<=limit || fcn_INTERNAL_distanceToOutline(legEnds(2,:),lineEnds)<=limit
            isMeeting = true;
            return;
        end
    end
end
end % Ends fcn_INTERNAL_meetsPath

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

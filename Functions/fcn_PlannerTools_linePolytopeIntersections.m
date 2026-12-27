function crossings = fcn_PlannerTools_linePolytopeIntersections(xiP, yiP, xiQ, yiQ, xjP, yjP, D, di, numIntersections, polytopes, edgeEnds, startFinish, figNum, options)
% fcn_PlannerTools_linePolytopeIntersections
% Finds where each of a list of lines (possible paths) crosses the edges of
% the polytopes (obstacles): the points, the edges and the polytopes. Which
% edges each line crosses, and how far along, must be known already: they
% are the inputs D and di, as made by VGraph's
% fcn_VGraph_clearAndBlockedPoints.
%
% FORMAT:
%
%       crossings = fcn_PlannerTools_linePolytopeIntersections(...
%           xiP, yiP, xiQ, yiQ, xjP, yjP, D, di, numIntersections, polytopes, ...
%           (EdgeEnds=[xjQ; yjQ]), (StartFinish=[start; finish]), (FigNum=figNum))
%
%      The optional inputs can be given by name, as above, or by position,
%      in this order:
%
%       crossings = fcn_PlannerTools_linePolytopeIntersections(...
%           xiP, yiP, xiQ, yiQ, xjP, yjP, D, di, numIntersections, polytopes, ...
%           ([xjQ; yjQ]), ([start; finish]), (figNum))
%
%      Giving one input both ways in one call is an error.
%
% INPUTS:
%
%      xiP, yiP: M x 1 vectors, x and y of the point where each line starts
%
%      xiQ, yiQ: M x 1 vectors, x and y of the point where each line ends
%
%      xjP, yjP: 1 x N vectors, x and y of the point where each polytope
%      edge starts. The edges are in the order of the polytopes, and in each
%      polytope in the order of its vertices.
%
%      D: an M x N matrix, 1 where a line crosses an edge, else 0
%
%      di: an M x N matrix, how far along the line the crossing is, as a
%      fraction from 0 (line start) to 1 (line end). NaN means the line runs
%      along the edge; the edge's start point is then given as the crossing.
%
%      numIntersections: an M x 1 vector, how many edges each line crosses
%
%      polytopes: a 1 x P structure array of polytopes with the fields:
%         vertices: a (V+1) x 2 matrix of points; the last repeats the first
%         xv: a 1 x V vector of the vertices' x-coordinates
%         yv: a 1 x V vector of the vertices' y-coordinates
%         distances: the length of each side
%         mean: a 1 x 2 vector, the center of the polytope
%         area: the area of the polytope
%         max_radius: the distance from the mean to the farthest vertex
%      Only xv is used here, and vertices to plot.
%
%      Any units may be used, as long as all inputs use the same ones.
%
%     (OPTIONAL INPUTS, all of them only for the plot)
%
%      EdgeEnds: a 2 x N matrix, x (first row) and y (second row) of the
%      point where each polytope edge ends. If given, the edges that are
%      crossed are highlighted.
%
%      StartFinish: a 2 x K matrix with K of at least 2, the start point
%      (first row) and the finish point (second row), x and y in the first
%      two columns. If given, the line between them is drawn.
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      crossings: a 1 x M structure array, one entry per line, with fields:
%         points: a C x 2 matrix, x and y of each crossing, where C is the
%            number of crossings of this line
%         index: a 1 x C vector, which edge (1 to N) is crossed
%         obstacles: a 1 x C vector, which polytope (1 to P) that edge is on
%      All three are empty for a line that crosses nothing.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_PlannerTools_linePolytopeIntersections for a full
%       test suite.
%
% This function was written on 2018_11_17 by Seth Tau
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% As fcn_Visibility_linePolytopeIntersections, in the BoundedAStar repo:
% 2025_07_17 by K. Hayes
% - Copied to new function from fcn_visibility_line_polytope_intersections
% 2025_07_31 by K. Hayes
% - Updated header and formatting, added input checks and plotting
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Reads its own repo's switches for input checks and debugging
%
% In this repo:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved here from BoundedAStar and renamed. Same results.
% - The optional inputs can be given by position, as before, or by name
% - Input checks and plotting use MATLAB's own functions, in place of
%   % DebugTools and MapGen
% - The plot works without EdgeEnds or StartFinish (it stopped with an
%   % error), and shows the crossings of every line, not only the last
% - Fixed bug B001: a line with fewer crossings than a line before it was
%   % given extra, wrong points, worked out from the earlier line's fractions
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The plot shows the line from start to finish as a solid line

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. No checks here, so each call stays fast; the real
% checks are in the gated section below.
arguments
    xiP
    yiP
    xiQ
    yiQ
    xjP
    yjP
    D
    di
    numIntersections
    polytopes
    edgeEnds = []            % by position
    startFinish = []         % by position
    figNum = []              % by position
    options.EdgeEnds = []    % by name. The end of each edge, for the plot
    options.StartFinish = [] % by name. Start and finish, for the plot
    options.FigNum = []      % by name. [] for no plot, -1 for fast mode
end

% Use whichever form was given
edgeEnds    = fcn_INTERNAL_mergeInput(edgeEnds, options.EdgeEnds, 'EdgeEnds');
startFinish = fcn_INTERNAL_mergeInput(startFinish, options.StartFinish, 'StartFinish');
figNum      = fcn_INTERNAL_mergeInput(figNum, options.FigNum, 'FigNum');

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
        lineInputs = {xiP, yiP, xiQ, yiQ};
        lineInputNames = {'xiP', 'yiP', 'xiQ', 'yiQ'};
        for ith_input = 1:length(lineInputs)
            thisInput = lineInputs{ith_input};
            if ~isnumeric(thisInput) || ~ismatrix(thisInput) || size(thisInput,2)~=1 || any(isnan(thisInput))
                error('PlannerTools:linePolytopeIntersections:badLines', ...
                    '%s must be an M x 1 vector of numbers (no NaN).', lineInputNames{ith_input});
            end
        end
        if ~isstruct(polytopes) || ~isfield(polytopes,'xv')
            error('PlannerTools:linePolytopeIntersections:badPolytopes', ...
                'polytopes must be a structure array with the field xv.');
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

numLines = length(numIntersections);
crossings(numLines) = struct('points',[],'index',[],'obstacles',[]);

% Which polytope each edge is on. A polytope has as many edges as vertices
numEdges = length([polytopes.xv]);
polytopeOfEdge = zeros(1,numEdges);
numEdgesSoFar = 0;
for ith_poly = 1:size(polytopes,2)
    numEdgesHere = length(polytopes(ith_poly).xv);
    polytopeOfEdge(numEdgesSoFar+1:numEdgesSoFar+numEdgesHere) = ith_poly;
    numEdgesSoFar = numEdgesSoFar + numEdgesHere;
end

for ith_line = 1:numLines % check each line for crossings
    if numIntersections(ith_line)~=0
        crossedEdges = find(D(ith_line,:)==1);

        % How far along the line each crossing is, and the crossing points
        fractions = di(ith_line,crossedEdges);
        points = [(xiP(ith_line)+fractions.*(xiQ(ith_line)-xiP(ith_line)))', ...
            (yiP(ith_line)+fractions.*(yiQ(ith_line)-yiP(ith_line)))'];

        % Where the line runs along the edge, use the edge's start point
        notNaN = ~isnan(fractions);
        xEdgeStarts = xjP(crossedEdges);
        yEdgeStarts = yjP(crossedEdges);
        points(~notNaN,:) = [xEdgeStarts(~notNaN)' yEdgeStarts(~notNaN)'];

        crossings(ith_line).points = points;
        crossings(ith_line).index = crossedEdges;
        crossings(ith_line).obstacles = polytopeOfEdge(crossedEdges);
    end % else leave it empty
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

    fcn_INTERNAL_plotPolytopes(axesHandle, polytopes, [0 0 1], 'Polytopes');

    % The edges that any line crosses. A row of NaN after each edge keeps
    % the edges from being joined
    crossedByAny = find(any(D==1,1));
    if ~isempty(edgeEnds) && ~isempty(crossedByAny)
        numCrossed = length(crossedByAny);
        xEdges = [xjP(crossedByAny); edgeEnds(1,crossedByAny); nan(1,numCrossed)];
        yEdges = [yjP(crossedByAny); edgeEnds(2,crossedByAny); nan(1,numCrossed)];
        plot(axesHandle,xEdges(:),yEdges(:),'m-','LineWidth',3,'DisplayName','Crossed edges');
    end

    % The line from start to finish
    if ~isempty(startFinish)
        plot(axesHandle,startFinish(1:2,1),startFinish(1:2,2),'k-','LineWidth',2,'DisplayName','Start to finish');
    end

    % Every crossing
    allPoints = vertcat(crossings.points);
    if ~isempty(allPoints)
        plot(axesHandle,allPoints(:,1),allPoints(:,2),'kx','MarkerSize',10,'LineWidth',2,'DisplayName','Crossings');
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
    error('PlannerTools:linePolytopeIntersections:givenTwice', ...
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

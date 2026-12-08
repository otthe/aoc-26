-module(d3b).
-compile(export_all).

readfile(FileName) ->
    {ok, Binary} = file:read_file(FileName),
    string:tokens(erlang:binary_to_list(Binary), "\n").

% is_square(X, X, X, X) -> true;
% is_square(_, _, _, _) -> false.

% traverse({R, C}, [H | _T]=Original) when R > 0 andalso C > 0 andalso C =< length(H) andalso R =< length(Original) ->
%     lists:nth(C, lists:nth(R, Original));
% traverse(_, _) ->
%     out_of_bounds.

% find_squares(El, Original) ->
%     find_squares(El, Original, 1, 0).

% find_squares({R, C}, [H | _]=Original, N, Counter) when N < length(Original) andalso N < length(H) ->
%     Top = lists:nth(C, lists:nth(R, Original)),
%     Right = traverse({R, C+N}, Original),
%     Bot = traverse({R+N, C}, Original),
%     BotRight = traverse({R+N, C+N}, Original),
%     case is_square(Top, Right, Bot, BotRight) of 
%         true -> find_squares({R, C}, Original, N + 1, Counter+1);
%         false -> find_squares({R, C}, Original, N + 1, Counter)
%     end;
% find_squares({R, C}, Original, _, Counter) ->
%     Counter.

% add_weights([], G, _) ->
%     G;
% add_weights([{Row, Col, Id}=H | T], G, From) ->
%     digraph:add_edge(G, From, Id, {Row, Col}),
%     add_weights(T, G, From).

% build_graph(Positions) ->
%     build_graph(Positions, digraph:new()).

% build_graph([], G) ->
%     G;
% build_graph([{Row, Col, Id}=H | T], G) ->
%     digraph:add_vertex(G, Id),
%     add_weights(T, G, Id),
%     % digraph:add_edge(G, H, H, H),
%     build_graph(T, G).

add_weights([], G, _) ->
    G;
add_weights([{Row, Col, Id}=To | T], G, From) ->
    if Id == From -> 
            add_weights(T, G, From);
        true ->
            {Vertex, Edges} = maps:get(From, G, {From, []}),
            {VertexRow, VertexCol, VertexId} = Vertex,
            RowDiff = Row - VertexRow,
            ColDiff = Col - VertexCol,
            Dist2   = RowDiff * RowDiff + ColDiff * ColDiff,
            NewGraph = maps:put(From, {Vertex, [{To, {RowDiff, ColDiff, Dist2}} | Edges]}, G),
            % RowDiff = abs(VertexRow- Row),
            % ColDiff = abs(VertexCol- Col),
            % NewGraph = maps:put(From, {Vertex, [{To, {RowDiff, ColDiff}} | Edges]}, G),
            add_weights(T, NewGraph, From)
    end.


build_graph(List) ->
    build_graph(List, maps:new(), List).

build_graph([], G, Original) ->
    G;
build_graph([{Row, Col, Id}=H | T], G, Original) ->
    NewGraph = add_weights(Original, maps:put(Id, {H, []}, G), Id),
    build_graph(T, NewGraph, Original).

main() -> 
    Rows = readfile("day3_mini2.txt"),
    Positions = [
    {Row, Col}
        || {Row, Line} <- lists:zip(lists:seq(1, length(Rows)), Rows),
        {Col, Char} <- lists:zip(lists:seq(1, length(Line)), Line),
        Char =:= $#
    ],
    WithIds = [{Row, Col, Id} || {Id, {Row, Col}} <- lists:enumerate(Positions)],
    io:format("~p~n", [WithIds]),
    build_graph(WithIds).
    % build_graph(Positions).
    % lists:foldl(fun(X, Sum) -> find_squares(X, Rows) + Sum end, 0, Positions ).

    

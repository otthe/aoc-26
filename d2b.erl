
-module(d2b).
-compile(export_all).

ctn(<<"r">>) -> 1;
ctn(<<"o">>) -> 2;
ctn(<<"y">>) -> 3;
ctn(<<"g">>) -> 4;
ctn(<<"b">>) -> 5;
ctn(<<"v">>) -> 6.

ntc(1) -> <<"r">>;
ntc(2) -> <<"o">>;
ntc(3) -> <<"y">>;
ntc(4) -> <<"g">>;
ntc(5) -> <<"b">>;
ntc(6) -> <<"v">>.

correction(N) ->
    ((N - 1) rem 6 + 6) rem 6 + 1.

collect(List) ->
    lists:foldl(
        fun(H, Colors) ->
            Target = <<H>>,
            maps:update_with(Target, fun(N) -> N + 1 end, 1, Colors)
        end,
        #{},
        List
    ).

rank(Color, Map) ->
    rank(Color, 0, Map).

rank(_Color, 6, _Map) ->
    none;
rank(Color, N, Map) ->
    Candidate = correction(Color - N),
    Target = ntc(Candidate),
    case maps:get(Target, Map, 0) of
        Count when Count > 0 ->
            {Candidate,
             Map#{Target => Count - 1},
             6 - N};
        _ ->
            rank(Color, N + 1, Map)
    end.

iter([], Map, Total, NewList, _Start) ->
    {lists:reverse(NewList), Total, Map};
iter([_H | T], Map, Total, NewList, Start) ->
    {BestFound, NewMap, Distance} =
        case rank(ctn(Start), Map) of
            none ->
                erlang:error(no_available_instruction);
            Result ->
                Result
        end,

    NewColor = ntc(BestFound),

    iter(
        T,
        NewMap,
        Total + Distance,
        [NewColor | NewList],
        NewColor
    ).

main() ->
    {ok, Bin} = file:read_file("day2.txt"),
    Map = collect(binary_to_list(Bin)),
    {NewList, Total, _Remaining} =
        iter(binary_to_list(Bin), Map, 0, [], <<"r">>),

    io:format("Rearranged: ~s~n", [NewList]),
    io:format("Total distance: ~p~n", [Total]).

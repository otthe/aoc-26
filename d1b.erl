-module(d1b).
-compile(export_all).

readfile(FileName) ->
    {ok, Binary} = file:read_file(FileName),
    lists:map(fun(X) -> {Int, _} = string:to_integer(X), 
        Int end, 
        string:tokens(erlang:binary_to_list(Binary), "\n")).

incr(0) ->
    1;
incr(Count) ->
    Count + 1.

iter(List) ->
    iter(List, maps:new()).
    
iter([], IdCounters) ->
    IdCounters;
iter([H|T], IdCounters) ->
    NewCount = incr(maps:get(H, IdCounters, 0)),
    NewCounters = maps:put(H, NewCount, IdCounters),
    iter(T, NewCounters).

main() ->
    Ids = readfile("day1.txt"),
    [{F, _}, {S, _}, {T, _} | _] =  lists:reverse(
                                        lists:sort(fun({_, A}, {_, B}) -> A >= B end, 
                                        maps:to_list(iter(Ids)))),
    F * S * T.
-module(d2a).
-compile(export_all).

color(<<"r">>) ->
    1;
color(<<"o">>) ->
    2;
color(<<"y">>) ->
    3;
color(<<"g">>) ->
    4;
color(<<"b">>) ->
    5;
color(<<"v">>) ->
    6;
color(_) ->
    unknown.

correction(0) ->
    6;
correction(N) when N < 0 ->
    N + 6;
correction(N) ->
    N.

iter(List) ->
    iter(List, 0, <<"r">>).

iter([], Results, _) ->
    Results;
iter([H | T], Results, Start) ->
    Bin = <<H>>,
    NewResults = Results + correction(((color(Bin) - color(Start)) rem 6)),
    iter(T, NewResults, Bin).

main() ->
    {ok, Bin} = file:read_file("day2.txt"),
    iter(binary_to_list(Bin)).
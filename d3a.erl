-module(d3a).
-compile(export_all).

readfile(FileName) ->
    {ok, Binary} = file:read_file(FileName),
    string:tokens(erlang:binary_to_list(Binary), "\n").

is_square(X, X, X, X) -> true;
is_square(_, _, _, _) -> false.

traverse({R, C}, [H | _T]=Original) when R > 0 andalso C > 0 andalso C =< length(H) andalso R =< length(Original) ->
    lists:nth(C, lists:nth(R, Original));
traverse(_, _) ->
    out_of_bounds.

find_squares(El, Original) ->
    find_squares(El, Original, 1, 0).

find_squares({R, C}, [H | _]=Original, N, Counter) when N < length(Original) andalso N < length(H) ->
    Row = lists:nth(R, Original),
    Col = lists:nth(C, Row),
    Top = Col,
    Right = traverse({R, C+N}, Original),
    Bot = traverse({R+N, C}, Original),
    BotRight = traverse({R+N, C+N}, Original),
    case is_square(Top, Right, Bot, BotRight) of 
        true -> find_squares({R, C}, Original, N + 1, Counter+1);
        false -> find_squares({R, C}, Original, N + 1, Counter)
    end;
find_squares({R, C}, Original, _, Counter) ->
    Counter.

main() ->
    Rows = readfile("day3.txt"),
    Positions = [
    {Row, Col}
        || {Row, Line} <- lists:zip(lists:seq(1, length(Rows)), Rows),
        {Col, Char} <- lists:zip(lists:seq(1, length(Line)), Line),
        Char =:= $#
    ],
    lists:foldl(fun(X, Sum) -> find_squares(X, Rows) + Sum end, 0, Positions ).



    

%% queens: the N queens' solutions counted by backtracking, the queens placed
%% so far a list (the latest first), each column of a row checked against
%% all of them.
-module(main).
-export([main/0, main/1]).

-define(N, 13).

safe(_, _, []) -> true;
safe(C, D, [Q | Qs]) -> C =/= Q andalso C - Q =/= D andalso Q - C =/= D andalso safe(C, D + 1, Qs).

place(Size, Size, _) -> 1;
place(Size, Row, Qs) -> cols(0, Size, Row, Qs, 0).

%% the columns 0 .. Size-1 of a row, the solutions summed in Acc
cols(Size, Size, _, _, Acc) -> Acc;
cols(C, Size, Row, Qs, Acc) ->
    case safe(C, 1, Qs) of
        true -> cols(C + 1, Size, Row, Qs, Acc + place(Size, Row + 1, [C | Qs]));
        false -> cols(C + 1, Size, Row, Qs, Acc)
    end.

main() -> main([]).
main(_) ->
    io:format("~b~n", [place(?N, 0, [])]),
    halt().

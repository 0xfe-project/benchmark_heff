%% nqueens_amb: the N queens' solutions counted, the direct version of the
%% amb (pick/fail) program: for each column, each row 1..N in order is
%% picked and checked against the queens placed so far (a list, the latest
%% first); a solution counts 1, a failed check 0.
-module(main).
-export([main/0, main/1]).

-define(N, 13).

safe(_Queen, _Diag, []) -> true;
safe(Queen, Diag, [Q | Qs]) ->
    Queen =/= Q andalso Queen =/= Q + Diag andalso Queen =/= Q - Diag
        andalso safe(Queen, Diag + 1, Qs).

place(_Size, 0, _Rest) -> 1;
place(Size, Column, Rest) -> picks(Size, Column, Rest, 1, 0).

%% rows I..Size tried in order, what each counts summed into Acc
picks(Size, _Column, _Rest, I, Acc) when I > Size -> Acc;
picks(Size, Column, Rest, I, Acc) ->
    Acc2 = case safe(I, 1, Rest) of
               true -> Acc + place(Size, Column - 1, [I | Rest]);
               false -> Acc
           end,
    picks(Size, Column, Rest, I + 1, Acc2).

main() -> main([]).
main(_Args) ->
    io:format("~b~n", [place(?N, ?N, [])]),
    halt().

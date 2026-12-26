%% longlived: a heap of many small long-lived objects: 1M records (id, a
%% name binary of its own, a score) in a list live for the whole run, and
%% 10 passes each replace every record by a new one (R#rec{score = ..},
%% the list rebuilt by lists:mapfoldl) -- 10M records made and dropped while
%% the 1M others live (the per-process generational GC's to collect).
%% Prints the count, the names' total length and the scores' sum.
-module(main).
-export([main/0, main/1]).

-define(N, 1000000).
-define(PASSES, 10).

-record(rec, {id, name, score}).

main() -> main([]).

init(?N, _, Acc) -> lists:reverse(Acc);
init(I, X, Acc) ->
    X1 = X * 48271 rem 2147483647,
    init(I + 1, X1, [#rec{id = I, name = <<"item", (integer_to_binary(I))/binary>>, score = X1 rem 1000} | Acc]).

pass(Recs, P) ->
    {New, _} = lists:mapfoldl(fun(#rec{score = S} = R, I) -> {R#rec{score = (S * 31 + I + P) rem 1000003}, I + 1} end,
                              0, Recs),
    New.

main(_) ->
    Recs = lists:foldl(fun(P, Rs) -> pass(Rs, P) end, init(0, 42, []), lists:seq(0, ?PASSES - 1)),
    Names = lists:foldl(fun(#rec{name = Nm}, S) -> S + byte_size(Nm) end, 0, Recs),
    Sum = lists:foldl(fun(#rec{score = Sc}, S) -> S + Sc end, 0, Recs),
    io:format("records ~b names ~b checksum ~b~n", [length(Recs), Names, Sum]),
    halt().

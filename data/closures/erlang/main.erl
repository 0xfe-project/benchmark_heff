%% closures: R rounds; each makes K fresh closures (a list of funs
%% capturing J and R), threads X through them, composes them into one G
%% (funs capturing funs) and adds G(R) to the total.
-module(main).
-export([main/0, main/1]).

-define(K, 1000).
-define(R, 20000).
-define(M, 1000003).

main() -> main([]).

main(_Args) ->
    {X, Total} = rounds(0, 1, 0),
    io:format("x ~b~ntotal ~b~n", [X, Total]),
    halt().

rounds(?R, X, Total) -> {X, Total};
rounds(R, X, Total) ->
    Fs = [fun(V) -> (V * (J rem 7 + 1) + J + R) rem ?M end || J <- lists:seq(0, ?K - 1)],
    X2 = lists:foldl(fun(F, Acc) -> F(Acc) end, X, Fs),
    G = lists:foldl(fun(F, Gp) -> fun(V) -> F(Gp(V)) end end, fun(V) -> V end, Fs),
    rounds(R + 1, X2, (Total + G(R)) rem ?M).

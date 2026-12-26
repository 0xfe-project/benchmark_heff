%% list_pipeline: lists, lists:seq / map / filter / foldl, each stage a
%% fresh list.
-module(main).
-export([main/0, main/1]).

-define(N, 1000000).
-define(ROUNDS, 100).

main() -> main([]).

one_round(R) ->
    Xs = lists:seq(0, ?N - 1),
    Ys = lists:map(fun(X) -> (X * X + R) rem 1000003 end, Xs),
    Zs = lists:filter(fun(Y) -> Y rem 3 =/= 0 end, Ys),
    Ws = lists:map(fun(Z) -> Z * 2 + 1 end, Zs),
    lists:foldl(fun erlang:'+'/2, 0, Ws) + length(Zs).

loop(?ROUNDS, Total) -> Total;
loop(R, Total) -> loop(R + 1, Total + one_round(R)).

main(_) ->
    io:format("total ~b~n", [loop(0, 0)]),
    halt().

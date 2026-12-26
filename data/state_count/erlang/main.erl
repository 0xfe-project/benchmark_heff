%% state_count: the state threaded through a tail-recursive loop (the
%% argument S: get is reading it, put is the next call's argument).
-module(main).
-export([main/0, main/1]).

-define(N, 80000000).

main() -> main([]).

counting(?N, S) -> S;
counting(I, S) -> counting(I + 1, (S * 31 + I) rem 1000003).

main(_) ->
    io:format("state ~b~n", [counting(0, 1)]),
    halt().

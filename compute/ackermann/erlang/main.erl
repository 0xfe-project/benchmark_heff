%% ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
%% some 8000 frames, 44M calls). BEAM process stacks grow on the heap, so
%% the depth needs no settings.
-module(main).
-export([main/0, main/1]).

ack(0, N) -> N + 1;
ack(M, 0) -> ack(M - 1, 1);
ack(M, N) -> ack(M - 1, ack(M, N - 1)).

main() -> main([]).
main(_) ->
    io:format("ack(3,10) = ~b~n", [ack(3, 10)]),
    halt().

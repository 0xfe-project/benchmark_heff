%% binary_trees: a tree is the atom nil or a tuple {L, R}, immutable,
%% collected by the per-process generational GC; one process.
-module(main).
-export([main/0, main/1]).

main() -> main([]).

-define(MAX_DEPTH, 18).

make(0) -> {nil, nil};
make(D) -> {make(D - 1), make(D - 1)}.

check(nil) -> 0;
check({L, R}) -> 1 + check(L) + check(R).

loop(0, _, C) -> C;
loop(I, D, C) -> loop(I - 1, D, C + check(make(D))).

depths(D) when D > ?MAX_DEPTH -> ok;
depths(D) ->
    Iters = 1 bsl (?MAX_DEPTH - D + 4),
    io:format("~b\t trees of depth ~b\t check: ~b~n", [Iters, D, loop(Iters, D, 0)]),
    depths(D + 2).

main(_) ->
    io:format("stretch tree of depth ~b\t check: ~b~n", [?MAX_DEPTH + 1, check(make(?MAX_DEPTH + 1))]),
    Long = make(?MAX_DEPTH),
    depths(4),
    io:format("long lived tree of depth ~b\t check: ~b~n", [?MAX_DEPTH, check(Long)]),
    halt().

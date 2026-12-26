%% int64_tree: an immutable unbalanced binary search tree (nil | {L, K, R})
%% of signed 64-bit keys, inserted into by path copying.  Erlang integers
%% are arbitrary precision: the LCG and the sum are masked to 64 bits and
%% read back as signed; keys over 59 bits are boxed bignums on the BEAM.
-module(main).
-export([main/0, main/1]).

-define(COUNT, 1000000).
-define(MASK, 16#FFFFFFFFFFFFFFFF).

main() -> main([]).

signed(X) when X >= 16#8000000000000000 -> X - 16#10000000000000000;
signed(X) -> X.

wrap(X) -> signed(X band ?MASK).

next(X) -> wrap(X * 6364136223846793005 + 1442695040888963407).

insert(K, nil) -> {nil, K, nil};
insert(K, {L, M, R}) when K < M -> {insert(K, L), M, R};
insert(K, {L, M, R}) when M < K -> {L, M, insert(K, R)};
insert(_, T) -> T.

member(_, nil) -> false;
member(K, {L, M, _}) when K < M -> member(K, L);
member(K, {_, M, R}) when M < K -> member(K, R);
member(_, _) -> true.

sum(Acc, nil) -> Acc;
sum(Acc, {L, K, R}) -> sum(wrap(sum(Acc, L) + K), R).

build(?COUNT, _, T) -> T;
build(I, X, T) -> Y = next(X), build(I + 1, Y, insert(Y, T)).

found(?COUNT, _, _, N) -> N;
found(I, X, T, N) ->
    Y = next(X),
    found(I + 1, Y, T, case member(Y, T) of true -> N + 1; false -> N end).

main(_) ->
    T = build(0, 1, nil),
    Hits = found(0, 1, T, 0) + found(0, 2, T, 0),
    io:format("check ~b ~b~n", [Hits, sum(0, T)]),
    halt().

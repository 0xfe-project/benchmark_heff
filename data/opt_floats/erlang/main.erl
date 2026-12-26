%% opt_floats: a maybe float (nothing | {just, F}) and an either of a
%% 64-bit integer or a float ({left, X} | {right, F}), made and taken apart
%% at once, each matched twice.  Erlang integers are arbitrary precision:
%% the LCG is masked to 64 bits and read back as signed (a boxed bignum
%% past 59 bits); floats are boxed.
-module(main).
-export([main/0, main/1]).

-define(STEPS, 50000000).

main() -> main([]).

signed(X) when X >= 16#8000000000000000 -> X - 16#10000000000000000;
signed(X) -> X.

next(X) -> signed((X * 6364136223846793005 + 1442695040888963407) band 16#FFFFFFFFFFFFFFFF).

ratio(I) when I rem 7 =:= 0 -> nothing;
ratio(I) -> {just, (I rem 1000) / (I rem 7)}.

pick(X, I) when I rem 3 =:= 0 -> {left, X};
pick(_, I) -> {right, (I rem 512) * 0.25}.

or_zero(nothing) -> 0.0;
or_zero({just, F}) -> F.

nothings(N, nothing) -> N + 1;
nothings(N, {just, _}) -> N.

lefts(Acc, {left, N}) -> Acc bxor N;
lefts(Acc, {right, _}) -> Acc.

rights(Acc, {left, _}) -> Acc;
rights(Acc, {right, F}) -> Acc + F.

loop(?STEPS, _, Ints, Floats, Noth) -> {Ints, Floats, Noth};
loop(I, X, Ints, Floats, Noth) ->
    Y = next(X),
    E = pick(Y, I),
    M = ratio(I),
    loop(I + 1, Y, lefts(Ints, E), rights(Floats + or_zero(M), E), nothings(Noth, M)).

main(_) ->
    {Ints, Floats, Noth} = loop(0, 1, 0, 0.0, 0),
    io:format("check ~b ~b ~b~n", [Ints, floor(Floats), Noth]),
    halt().

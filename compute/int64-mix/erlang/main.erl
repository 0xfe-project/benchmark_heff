%% int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
%% Erlang integers are unbounded: x is kept as its unsigned 64-bit pattern,
%% wrapped by band 2^64-1 after each multiply-add (a bignum on the BEAM
%% above 2^59), and read as signed for the arithmetic shift (bsr on a
%% negative integer is arithmetic); acc stays a signed 64-bit value.
-module(main).
-export([main/0, main/1]).

-define(STEPS, 200000000).
-define(MASK, 16#FFFFFFFFFFFFFFFF).

signed(X) when X >= 16#8000000000000000 -> X - 16#10000000000000000;
signed(X) -> X.

mix(X, Acc, 0) -> signed((X + Acc) band ?MASK);
mix(X, Acc, N) ->
    Y = (X * 6364136223846793005 + 1442695040888963407) band ?MASK,
    mix(Y, Acc bxor (signed(Y) bsr 29), N - 1).

main() -> main([]).
main(_) ->
    io:format("~b~n", [mix(1, 0, ?STEPS)]),
    halt().

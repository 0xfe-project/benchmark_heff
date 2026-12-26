%% int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
%% (no builtins), STEPS values.  Prints the sum of the counts and a hash of
%% the reversals (h = h * 31 bxor reverse(x)).  Erlang integers are
%% unbounded: every UInt64 result that can carry past bit 63 (shifts left,
%% multiplies) is wrapped by band 2^64-1; values above 2^59 are bignums on
%% the BEAM.
-module(main).
-export([main/0, main/1]).

-define(STEPS, 125000000).
-define(MASK, 16#FFFFFFFFFFFFFFFF).

xorshift(X0) ->
    X1 = X0 bxor ((X0 bsl 13) band ?MASK),
    X2 = X1 bxor (X1 bsr 7),
    X2 bxor ((X2 bsl 17) band ?MASK).

popcount(X) ->
    A = X - ((X bsr 1) band 16#5555555555555555),
    B = (A band 16#3333333333333333) + ((A bsr 2) band 16#3333333333333333),
    C = (B + (B bsr 4)) band 16#0F0F0F0F0F0F0F0F,
    ((C * 16#0101010101010101) band ?MASK) bsr 56.

reverse(X0) ->
    X1 = ((X0 bsr 1) band 16#5555555555555555) bor ((X0 band 16#5555555555555555) bsl 1),
    X2 = ((X1 bsr 2) band 16#3333333333333333) bor ((X1 band 16#3333333333333333) bsl 2),
    X3 = ((X2 bsr 4) band 16#0F0F0F0F0F0F0F0F) bor ((X2 band 16#0F0F0F0F0F0F0F0F) bsl 4),
    X4 = ((X3 bsr 8) band 16#00FF00FF00FF00FF) bor ((X3 band 16#00FF00FF00FF00FF) bsl 8),
    X5 = ((X4 bsr 16) band 16#0000FFFF0000FFFF) bor ((X4 band 16#0000FFFF0000FFFF) bsl 16),
    (X5 bsr 32) bor ((X5 bsl 32) band ?MASK).

loop(0, _, Pop, H) -> {Pop, H};
loop(N, X0, Pop, H) ->
    X = xorshift(X0),
    loop(N - 1, X, Pop + popcount(X), ((H * 31) band ?MASK) bxor reverse(X)).

main() -> main([]).
main(_) ->
    {Pop, H} = loop(?STEPS, 88172645463325252, 0, 0),
    io:format("~b ~b~n", [Pop, H]),
    halt().

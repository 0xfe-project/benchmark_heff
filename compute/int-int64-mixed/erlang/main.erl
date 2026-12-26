%% int-int64-mixed: an int counter hashed into an int64 (FNV-1a style,
%% h = (h bxor i) * prime), bits of the hash added back to an int sum.
%% Erlang integers are unbounded: the int64 is kept as its unsigned 64-bit
%% pattern, wrapped by band 2^64-1 after each multiply (above 2^59 it is a
%% bignum on the BEAM), and printed signed; i and the sum are plain
%% integers (the sum never leaves the small range).
-module(main).
-export([main/0, main/1]).

-define(STEPS, 200000000).
-define(MASK, 16#FFFFFFFFFFFFFFFF).

loop(?STEPS, H, Acc) -> {Acc, H};
loop(I, H0, Acc) ->
    H = ((H0 bxor I) * 1099511628211) band ?MASK,
    Lo = (H bsr 20) band 1023,
    loop(I + 1, H, Acc + Lo + I rem 7).

signed(X) when X >= 16#8000000000000000 -> X - 16#10000000000000000;
signed(X) -> X.

main() -> main([]).
main(_) ->
    {Acc, H} = loop(0, -3750763034362895579 band ?MASK, 0),
    io:format("~b ~b~n", [Acc, signed(H)]),
    halt().

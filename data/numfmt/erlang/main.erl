%% numfmt: 1M integers and 1M floats formatted into one text, each on a
%% line (integer_to_binary/1, float_to_binary(F, [{decimals, 6}])): the
%% integers x - 1073741823, the floats ((x rem 2000001) - 1000000) / 64 with
%% six decimals (each exact in binary and in six decimals, so no rounding is
%% asked of any formatter), x drawn from MINSTD (x = x * 48271 rem
%% 2147483647, from 42), an integer and then a float each step; the text an
%% iolist made into one binary; prints its length and byte sum.
-module(main).
-export([main/0, main/1]).

-define(N, 1000000).

main() -> main([]).

next(X) -> X * 48271 rem 2147483647.

gen(0, _, Acc) -> lists:reverse(Acc);
gen(I, X, Acc) ->
    X1 = next(X),
    X2 = next(X1),
    Int = integer_to_binary(X1 - 1073741823),
    Flt = float_to_binary(((X2 rem 2000001) - 1000000) / 64.0, [{decimals, 6}]),
    gen(I - 1, X2, [[Flt, $\n], [Int, $\n] | Acc]).

bytesum(<<C, R/binary>>, S) -> bytesum(R, S + C);
bytesum(<<>>, S) -> S.

main(_) ->
    Text = iolist_to_binary(gen(?N, 42, [])),
    io:format("numbers ~b bytes ~b sum ~b~n", [2 * ?N, byte_size(Text), bytesum(Text, 0)]),
    halt().

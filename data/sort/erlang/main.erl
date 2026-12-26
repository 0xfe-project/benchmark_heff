%% sort: the library's sort (lists:sort/1 and lists:sort/2, a merge sort)
%% of 1M ints, 300k binaries ("s" and a number, by bytes: Erlang's term
%% order on binaries) and 500k {Key, Id} records (by key, then id
%% descending, a comparator fun), all drawn from one MINSTD stream (x = x *
%% 48271 rem 2147483647, from 42).  Each sorted sequence's checksum: the sum
%% of (rank + 1) * value mod 1e9+7 (a string's value its number, a record's
%% its id).
-module(main).
-export([main/0, main/1]).

-define(M, 1000000007).

main() -> main([]).

next(X) -> X * 48271 rem 2147483647.

%% N values of F(X, I) from the stream: {Values, LastX}
draw(N, X, F) -> draw(0, N, X, F, []).
draw(N, N, X, _, Acc) -> {lists:reverse(Acc), X};
draw(I, N, X, F, Acc) -> X1 = next(X), draw(I + 1, N, X1, F, [F(X1, I) | Acc]).

check(F, L) ->
    {_, C} = lists:foldl(fun(V, {I, C}) -> {I + 1, (C + I * F(V)) rem ?M} end, {1, 0}, L),
    C.

main(_) ->
    {Ints, X1} = draw(1000000, 42, fun(X, _) -> X end),
    {Strs, X2} = draw(300000, X1, fun(X, _) -> <<"s", (integer_to_binary(X))/binary>> end),
    {Recs, _} = draw(500000, X2, fun(X, I) -> {X rem 1000, I} end),
    SI = lists:sort(Ints),
    SS = lists:sort(Strs),
    SR = lists:sort(fun({K1, I1}, {K2, I2}) -> K1 < K2 orelse (K1 =:= K2 andalso I1 >= I2) end, Recs),
    io:format("ints ~b~nstrings ~b~nrecords ~b~n",
              [check(fun(V) -> V end, SI),
               check(fun(<<"s", N/binary>>) -> binary_to_integer(N) end, SS),
               check(fun({_, Id}) -> Id end, SR)]),
    halt().

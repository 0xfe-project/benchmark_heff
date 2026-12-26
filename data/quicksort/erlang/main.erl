%% quicksort: N Ints (x = x * 48271 rem 2147483647 from 5, each x rem 1e9)
%% sorted by a hand-written quicksort: median of three, Hoare partition,
%% insertion sort below 16 elements.  Then the first, median and last, the
%% number of distinct values and the sum of (i + 1) * a[i] mod 1e9+7.
%% Erlang has no mutable array: the standard library's array module (a
%% functional tree of tuples, O(log n) get and set, each set a new array)
%% stands in, threaded through the recursive functions.
-module(main).
-export([main/0, main/1]).

-define(N, 5000000).
-define(P, 1000000007).

draws(0, _, Acc) -> lists:reverse(Acc);
draws(K, X, Acc) ->
    X1 = X * 48271 rem 2147483647,
    draws(K - 1, X1, [X1 rem 1000000000 | Acc]).

swap(I, J, A) ->
    X = array:get(I, A),
    array:set(J, X, array:set(I, array:get(J, A), A)).

insertion(Lo, Hi, A) -> insertion(Lo + 1, Lo, Hi, A).

insertion(K, _, Hi, A) when K > Hi -> A;
insertion(K, Lo, Hi, A) ->
    V = array:get(K, A),
    insertion(K + 1, Lo, Hi, shift(K - 1, Lo, V, A)).

shift(M, Lo, V, A) when M >= Lo ->
    case array:get(M, A) of
        Y when Y > V -> shift(M - 1, Lo, V, array:set(M + 1, Y, A));
        _ -> array:set(M + 1, V, A)
    end;
shift(M, _, V, A) -> array:set(M + 1, V, A).

order(I, J, A) ->
    case array:get(J, A) < array:get(I, A) of
        true -> swap(I, J, A);
        false -> A
    end.

up(I, P, A) ->
    case array:get(I, A) < P of
        true -> up(I + 1, P, A);
        false -> I
    end.

down(J, P, A) ->
    case array:get(J, A) > P of
        true -> down(J - 1, P, A);
        false -> J
    end.

partition(I0, J0, P, A) ->
    I = up(I0 + 1, P, A),
    J = down(J0 - 1, P, A),
    case I >= J of
        true -> {J, A};
        false -> partition(I, J, P, swap(I, J, A))
    end.

quicksort(Lo, Hi, A) when Hi - Lo < 16 -> insertion(Lo, Hi, A);
quicksort(Lo, Hi, A0) ->
    Mid = Lo + (Hi - Lo) div 2,
    A = order(Mid, Hi, order(Lo, Hi, order(Lo, Mid, A0))),
    {J, A1} = partition(Lo - 1, Hi + 1, array:get(Mid, A), A),
    quicksort(J + 1, Hi, quicksort(Lo, J, A1)).

main() -> main([]).

main(_) ->
    A = quicksort(0, ?N - 1, array:from_list(draws(?N, 5, []))),
    Xs = array:to_list(A),
    {Distinct, _} = lists:foldl(fun(V, {D, Prev}) when V =:= Prev -> {D, V};
                                   (V, {D, _}) -> {D + 1, V} end, {0, none}, Xs),
    {Check, _} = lists:foldl(fun(V, {C, I}) -> {(C + I * V) rem ?P, I + 1} end, {0, 1}, Xs),
    io:format("n ~b~nfirst ~b~nmedian ~b~nlast ~b~ndistinct ~b~ncheck ~b~n",
              [?N, array:get(0, A), array:get(?N div 2, A), array:get(?N - 1, A), Distinct, Check]),
    halt().

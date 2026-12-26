%% spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
%% of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
%% each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).  The
%% vectors are lists of floats.
-module(main).
-export([main/0, main/1]).

-define(N, 2500).

a(I, J) -> 1.0 / ((I + J) * (I + J + 1) div 2 + I + 1).

%% sum over j of a(i,j) * v[j] (or a(j,i) * v[j] when T is true)
sum_av(_, [], _, _, S) -> S;
sum_av(I, [Vj | V], J, false, S) -> sum_av(I, V, J + 1, false, S + a(I, J) * Vj);
sum_av(I, [Vj | V], J, true, S) -> sum_av(I, V, J + 1, true, S + a(J, I) * Vj).

mul(V, T) -> [sum_av(I, V, 0, T, 0.0) || I <- lists:seq(0, ?N - 1)].

atav(V) -> mul(mul(V, false), true).

rounds(U, V, 0) -> {U, V};
rounds(U, _, K) ->
    V = atav(U),
    rounds(atav(V), V, K - 1).

main() -> main([]).
main(_) ->
    {U, V} = rounds(lists:duplicate(?N, 1.0), none, 10),
    VBv = lists:sum(lists:zipwith(fun(X, Y) -> X * Y end, U, V)),
    Vv = lists:sum([X * X || X <- V]),
    io:format("~b~n", [floor(math:sqrt(VBv / Vv) * 1.0e9 + 0.5)]),
    halt().

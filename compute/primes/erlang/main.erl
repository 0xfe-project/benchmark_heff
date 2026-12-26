%% primes: the primes below N counted by a sieve of Eratosthenes over a
%% cell for each number (1, perhaps prime): for each p from 2 while
%% p * p < N whose cell is still 1, its multiples from p * p crossed off;
%% then the cells from 2 on counted. The sieve is an `atomics` array (the
%% BEAM's mutable fixed-size array of 64-bit cells, 1-based).
-module(main).
-export([main/0, main/1]).

-define(LIMIT, 5000000).

%% number I lives at index I + 1
fill(_, I) when I > ?LIMIT -> ok;
fill(S, I) -> atomics:put(S, I, 1), fill(S, I + 1).

sieve(S, P) when P * P >= ?LIMIT -> S;
sieve(S, P) ->
    case atomics:get(S, P + 1) of
        1 -> cross(S, P * P, P);
        0 -> ok
    end,
    sieve(S, P + 1).

cross(_, J, _) when J >= ?LIMIT -> ok;
cross(S, J, P) -> atomics:put(S, J + 1, 0), cross(S, J + P, P).

count(_, I, Acc) when I >= ?LIMIT -> Acc;
count(S, I, Acc) -> count(S, I + 1, Acc + atomics:get(S, I + 1)).

main() -> main([]).
main(_) ->
    S = atomics:new(?LIMIT, [{signed, false}]),
    fill(S, 1),
    sieve(S, 2),
    io:format("~b~n", [count(S, 2, 0)]),
    halt().

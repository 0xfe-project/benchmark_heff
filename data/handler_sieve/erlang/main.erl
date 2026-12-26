%% handler_sieve: the sum of the primes below N, each prime found adding a
%% test in front of the others: a chain of funs, newest first,
%% Test(E) = E rem P =/= 0 andalso Old(E), the base always true.  Each
%% candidate is asked of the newest test.
-module(main).
-export([main/0, main/1]).

-define(N, 40000).

extend(P, Old) -> fun(E) -> E rem P =/= 0 andalso Old(E) end.

primes(I, N, A, _Test) when I >= N -> A;
primes(I, N, A, Test) ->
    case Test(I) of
        true -> primes(I + 1, N, A + I, extend(I, Test));
        false -> primes(I + 1, N, A, Test)
    end.

main() -> main([]).

main(_) ->
    io:put_chars([integer_to_list(primes(2, ?N, 0, fun(_) -> true end)), $\n]),
    halt().

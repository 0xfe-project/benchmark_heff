%% fib: the doubly recursive Fibonacci, fib N.
-module(main).
-export([main/0, main/1]).

-define(N, 40).

fib(K) when K < 2 -> K;
fib(K) -> fib(K - 1) + fib(K - 2).

main() -> main([]).
main(_) ->
    io:format("~b~n", [fib(?N)]),
    halt().

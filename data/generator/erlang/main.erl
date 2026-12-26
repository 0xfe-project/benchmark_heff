%% generator: each generator a closure-based lazy stream (a fun returning
%% {Value, Rest} or done, Rest the next such fun), the two pulled side by
%% side.  (A generator process per stream, one message per value, is the
%% other Erlang way; closures are what one writes for a pure pull loop.)
-module(main).
-export([main/0, main/1]).

-define(N, 80000000).

main() -> main([]).

squares(I) when I < ?N -> fun() -> {(I * I) rem 1000, squares(I + 1)} end;
squares(_) -> fun() -> done end.

randoms(K, X) when K < ?N ->
    fun() -> X1 = X * 48271 rem 2147483647, {X1 rem 1000, randoms(K + 1, X1)} end;
randoms(_, _) -> fun() -> done end.

go(A, B, Sum, Above) ->
    case {A(), B()} of
        {{X, A1}, {Y, B1}} ->
            go(A1, B1, Sum + X * Y, if X > Y -> Above + 1; true -> Above end);
        _ -> {Sum, Above}
    end.

main(_) ->
    {Sum, Above} = go(squares(0), randoms(0, 42), 0, 0),
    io:format("sum ~b~nabove ~b~n", [Sum, Above]),
    halt().

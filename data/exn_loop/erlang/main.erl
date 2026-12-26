%% exn_loop: Erlang's own exceptions, throw/1 and try ... catch throw:...
%% (the stack trace is not asked for).
-module(main).
-export([main/0, main/1]).

-define(N, 200000000).

main() -> main([]).

validate(I) when I rem 3 =:= 0 -> throw({fail, I rem 7});
validate(I) -> I rem 1000.

loop(?N, Acc) -> Acc;
loop(I, Acc) ->
    V = try validate(I) catch throw:{fail, E} -> -E end,
    loop(I + 1, Acc + V).

main(_) ->
    io:format("sum ~b~n", [loop(0, 0)]),
    halt().

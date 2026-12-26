%% handler_stack: the reader (k), the writer (told) and the state are a
%% record threaded through each step and returned with its result; the
%% exception Erlang's own, throw/1 in guarded caught in step.
-module(main).
-export([main/0, main/1]).

-define(N, 30000000).

-record(ctx, {k, state, told}).

main() -> main([]).

guarded(S2) when S2 rem 13 =:= 0 -> throw({thrown, S2});
guarded(_) -> 1.

step(#ctx{k = K, state = S, told = T} = C, I) ->
    S2 = (S * K + I) rem 1000003,
    T2 = case S2 rem 10 of 0 -> T + S2; _ -> T end,
    R = try guarded(S2) catch throw:{thrown, V} -> -(V rem 5) end,
    {R, C#ctx{state = S2, told = T2}}.

loop(?N, C, Acc) -> {Acc, C};
loop(I, C, Acc) ->
    {R, C2} = step(C, I),
    loop(I + 1, C2, Acc + R).

main(_) ->
    {Acc, #ctx{state = S, told = T}} = loop(0, #ctx{k = 7, state = 1, told = 0}, 0),
    io:format("acc ~b~nstate ~b~ntold ~b~n", [Acc, S, T]),
    halt().

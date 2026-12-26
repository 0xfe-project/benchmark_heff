%% product_early: the product of a list [N, N-1, ..., 1, 0] (an Erlang list,
%% built once) by body (non-tail) recursion, abandoned at the 0: done(0) is
%% a throw({done, 0}) from N frames deep, caught by try ... catch.  R times,
%% each answer plus r summed.
-module(main).
-export([main/0, main/1]).

-define(N, 10000).
-define(R, 10000).

product([]) -> 1;
product([0 | _]) -> throw({done, 0});
product([Y | Ys]) -> Y * product(Ys).

rounds(R, _Xs, Acc) when R >= ?R -> Acc;
rounds(R, Xs, Acc) ->
    V = try product(Xs) catch throw:{done, D} -> D end,
    rounds(R + 1, Xs, Acc + V + R).

main() -> main([]).

main(_) ->
    Xs = lists:reverse(lists:seq(0, ?N)),
    io:put_chars([integer_to_list(rounds(0, Xs, 0)), $\n]),
    halt().

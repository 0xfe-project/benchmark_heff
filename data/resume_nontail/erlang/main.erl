%% resume_nontail: what the handler does after each resumption, written
%% direct: run(I) = if I == 0 then 10 else operator(I, run(I - 1)), plain
%% body (non-tail) recursion N deep; R runs, at depths N + R rem 7, summed.
-module(main).
-export([main/0, main/1]).

-define(N, 10000).
-define(R, 20000).

operator(X, Y) -> abs(X - 503 * Y + 37) rem 1009.

run(0) -> 10;
run(I) -> operator(I, run(I - 1)).

rounds(R, Acc) when R >= ?R -> Acc;
rounds(R, Acc) -> rounds(R + 1, Acc + run(?N + R rem 7)).

main() -> main([]).

main(_) ->
    io:put_chars([integer_to_list(rounds(0, 0)), $\n]),
    halt().

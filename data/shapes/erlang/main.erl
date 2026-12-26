%% shapes: {circle, R} | {rect, W, H} | {tri, A, B, C} tuples in a list, a
%% new list each pass (lists:map); each float boxed.
-module(main).
-export([main/0, main/1]).

-define(COUNT, 1000).
-define(PASSES, 100000).
-define(PI, 3.141592653589793).

main() -> main([]).

area({circle, R}) -> ?PI * R * R;
area({rect, W, H}) -> W * H;
area({tri, A, B, C}) ->
    S = (A + B + C) * 0.5,
    math:sqrt(S * (S - A) * (S - B) * (S - C)).

perimeter({circle, R}) -> 2.0 * ?PI * R;
perimeter({rect, W, H}) -> 2.0 * (W + H);
perimeter({tri, A, B, C}) -> A + B + C.

scale(F, {circle, R}) -> {circle, R * F};
scale(F, {rect, W, H}) -> {rect, W * F, H * F};
scale(F, {tri, A, B, C}) -> {tri, A * F, B * F, C * F}.

measure(Acc, []) -> Acc;
measure(Acc, [S | Ss]) -> measure(Acc + area(S) + perimeter(S), Ss).

start(K) when K rem 3 =:= 0 -> {circle, 1.0 + (K rem 17) * 0.25};
start(K) when K rem 3 =:= 1 -> {rect, 1.0 + (K rem 13) * 0.5, 2.0 + (K rem 7) * 0.25};
start(K) -> T = (K rem 5) * 0.5, {tri, 3.0 + T, 4.0 + T, 5.0 + T}.

run(?PASSES, Acc, _) -> Acc;
run(P, Acc, Ss) ->
    F = case P rem 2 of 0 -> 1.25; 1 -> 0.8 end,
    run(P + 1, measure(Acc, Ss), lists:map(fun(S) -> scale(F, S) end, Ss)).

main(_) ->
    Acc = run(0, 0.0, [start(K) || K <- lists:seq(0, ?COUNT - 1)]),
    io:format("check ~b~n", [floor(Acc)]),
    halt().

%% edit_distance: the Levenshtein distance of two strings of L letters of
%% "acgt" (each letter x rem 4 of a MINSTD stream, x = x * 48271 rem
%% 2147483647, from 1 and from 2), by the dynamic programming table kept as
%% two rows: the previous row is a list, and each row is a new list built
%% from it (body recursion, so it comes out in order).
-module(main).
-export([main/0, main/1]).

-define(L, 15000).

letters(X0) -> letters(X0, ?L).
letters(_, 0) -> [];
letters(X, K) ->
    X1 = X * 48271 rem 2147483647,
    [element(X1 rem 4 + 1, {$a, $c, $g, $t}) | letters(X1, K - 1)].

%% the row for letter Si of s: Diag is prev[j-1], [Up | Prev] is prev from
%% j on, Left is cur[j-1]
row(_, [], _, _, _) -> [];
row(Si, [Tj | Ts], Diag, [Up | Prev], Left) ->
    D0 = case Si =:= Tj of true -> Diag; false -> Diag + 1 end,
    D = min(D0, min(Up + 1, Left + 1)),
    [D | row(Si, Ts, Up, Prev, D)].

rows([], _, _, Prev) -> lists:last(Prev);
rows([Si | S], T, I, [P0 | Prev]) ->
    rows(S, T, I + 1, [I | row(Si, T, P0, Prev, I)]).

main() -> main([]).
main(_) ->
    S = letters(1),
    T = letters(2),
    io:format("distance ~b~n", [rows(S, T, 1, lists:seq(0, ?L))]),
    halt().

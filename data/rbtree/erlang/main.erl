%% rbtree: the Perceus paper's rbtree benchmark.  A red-black tree
%% (Okasaki's insertion, as Koka's rbtree.kk writes it: ins with
%% balance_left and balance_right, the root set black when it was red) from
%% integer keys to booleans: the keys N-1, N-2, .., 0 inserted in that
%% order, the value of key K being K rem 10 =:= 0; then the nodes holding
%% true counted by a fold.  Immutable tuples {node, Color, L, K, V, R}
%% ('leaf' the leaf), a new one built wherever the algorithm builds one.
-module(main).
-export([main/0, main/1]).

-define(N, 4200000).

is_red({node, red, _, _, _, _}) -> true;
is_red(_) -> false.

balance_left({node, _, {node, red, Lx, Kx, Vx, Rx}, Ky, Vy, Ry}, K, V, R) ->
    {node, red, {node, black, Lx, Kx, Vx, Rx}, Ky, Vy, {node, black, Ry, K, V, R}};
balance_left({node, _, Ly, Ky, Vy, {node, red, Lx, Kx, Vx, Rx}}, K, V, R) ->
    {node, red, {node, black, Ly, Ky, Vy, Lx}, Kx, Vx, {node, black, Rx, K, V, R}};
balance_left({node, _, Lx, Kx, Vx, Rx}, K, V, R) ->
    {node, black, {node, red, Lx, Kx, Vx, Rx}, K, V, R};
balance_left(leaf, _, _, _) -> leaf.

balance_right(L, K, V, {node, _, {node, red, Lx, Kx, Vx, Rx}, Ky, Vy, Ry}) ->
    {node, red, {node, black, L, K, V, Lx}, Kx, Vx, {node, black, Rx, Ky, Vy, Ry}};
balance_right(L, K, V, {node, _, Lx, Kx, Vx, {node, red, Ly, Ky, Vy, Ry}}) ->
    {node, red, {node, black, L, K, V, Lx}, Kx, Vx, {node, black, Ly, Ky, Vy, Ry}};
balance_right(L, K, V, {node, _, Lx, Kx, Vx, Rx}) ->
    {node, black, L, K, V, {node, red, Lx, Kx, Vx, Rx}};
balance_right(_, _, _, leaf) -> leaf.

ins({node, red, L, Kx, Vx, R}, K, V) ->
    if K < Kx -> {node, red, ins(L, K, V), Kx, Vx, R};
       K =:= Kx -> {node, red, L, K, V, R};
       true -> {node, red, L, Kx, Vx, ins(R, K, V)}
    end;
ins({node, black, L, Kx, Vx, R}, K, V) ->
    if K < Kx ->
           case is_red(L) of
               true -> balance_left(ins(L, K, V), Kx, Vx, R);
               false -> {node, black, ins(L, K, V), Kx, Vx, R}
           end;
       K =:= Kx -> {node, black, L, K, V, R};
       true ->
           case is_red(R) of
               true -> balance_right(L, Kx, Vx, ins(R, K, V));
               false -> {node, black, L, Kx, Vx, ins(R, K, V)}
           end
    end;
ins(leaf, K, V) -> {node, red, leaf, K, V, leaf}.

set_black({node, _, L, K, V, R}) -> {node, black, L, K, V, R};
set_black(T) -> T.

insert(T, K, V) ->
    case is_red(T) of
        true -> set_black(ins(T, K, V));
        false -> ins(T, K, V)
    end.

fold({node, _, L, K, V, R}, Acc, F) -> fold(R, F(K, V, fold(L, Acc, F)), F);
fold(leaf, Acc, _) -> Acc.

%% (the keys M-1, M-2, .., 0 inserted into T)
make_aux(M, T) when M =< 0 -> T;
make_aux(M, T) ->
    K = M - 1,
    make_aux(K, insert(T, K, K rem 10 =:= 0)).

count(T) ->
    fold(T, 0, fun(_, V, R) -> case V of true -> R + 1; false -> R end end).

main() -> main([]).
main(_) ->
    io:format("~b~n", [count(make_aux(?N, leaf))]),
    erlang:halt(0).

%% rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
%% tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from int keys
%% to bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
%% key k is k % 10 == 0), but every FREQ-th tree made (the 0th, the
%% FREQ-th, ..) kept in a list, newest first, so the old versions share
%% nodes with the new ones and cannot be updated in place.  Prints the
%% list's length, then the count of true values in its head (the newest
%% kept) and in its last (the oldest).
%% Immutable tuples {node, Color, L, K, V, R} ('leaf' the leaf), a new one
%% built wherever the algorithm builds one; the kept versions a list.
-module(main).
-export([main/0, main/1]).

-define(N, 1000000).
-define(FREQ, 10).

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

%% (tree I made: key K = N-1-I inserted into T; every FREQ-th kept)
make_aux(I, _, Kept) when I >= ?N -> Kept;
make_aux(I, T, Kept) ->
    K = ?N - 1 - I,
    T1 = insert(T, K, K rem 10 =:= 0),
    make_aux(I + 1, T1, case I rem ?FREQ of 0 -> [T1 | Kept]; _ -> Kept end).

count(T) ->
    fold(T, 0, fun(_, V, R) -> case V of true -> R + 1; false -> R end end).

main() -> main([]).
main(_) ->
    Kept = make_aux(0, leaf, []),
    io:format("~b~n~b~n~b~n", [length(Kept), count(hd(Kept)), count(lists:last(Kept))]),
    erlang:halt(0).

%% tree_explore: every root-to-leaf path of a tree of depth N (its subtrees
%% shared, make(n) = {node, T, n, T} with T = make(n-1)) walked depth
%% first, left (true) first, the direct version of the choose/get/put
%% program: the state is threaded through the walk (passed in and given
%% back), at each node becoming operator(S, V), not restored when the walk
%% backtracks; a leaf gives the state as a one-element list, and each node
%% maps its subtree's list by operator(V, X) and appends the true branch's
%% and the false branch's.  Its maximum is the state the next of 10 rounds
%% starts from.
-module(main).
-export([main/0, main/1]).

-define(N, 21).

operator(X, Y) -> abs(X - 503 * Y + 37) rem 1009.

make(0) -> leaf;
make(K) -> T = make(K - 1), {node, T, K, T}.

%% explore(Tree, State) -> {Results, State}
explore(leaf, S) -> {[S], S};
explore({node, L, V, R}, S0) ->
    {A, S1} = explore(L, operator(S0, V)),
    {B, S2} = explore(R, operator(S1, V)),
    {[operator(V, X) || X <- A] ++ [operator(V, X) || X <- B], S2}.

rounds(_Tree, S, 0) -> S;
rounds(Tree, S, I) ->
    {Xs, _} = explore(Tree, S),
    rounds(Tree, lists:max(Xs), I - 1).

main() -> main([]).
main(_Args) ->
    io:format("~b~n", [rounds(make(?N), 0, 10)]),
    halt().

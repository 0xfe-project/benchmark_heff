%% persistent_map: OTP's persistent ordered map, gb_trees (general balanced
%% trees, path copying): 300k inserts of MINSTD keys x rem 1M (x = x * 48271
%% rem 2147483647, from 42), the version kept, then 150k deletes
%% (gb_trees:delete_any); 300k more keys looked up in both versions.  Prints
%% both sizes, both hit counts and the sum of the last version's values.
-module(main).
-export([main/0, main/1]).

-define(N, 300000).

main() -> main([]).

next(X) -> X * 48271 rem 2147483647.

inserts(?N, X, M) -> {X, M};
inserts(I, X, M) -> X1 = next(X), inserts(I + 1, X1, gb_trees:enter(X1 rem 1000000, I, M)).

deletes(0, X, M) -> {X, M};
deletes(I, X, M) -> X1 = next(X), deletes(I - 1, X1, gb_trees:delete_any(X1 rem 1000000, M)).

probes(0, _, _, _, H1, H2) -> {H1, H2};
probes(I, X, V1, V2, H1, H2) ->
    X1 = next(X),
    K = X1 rem 1000000,
    probes(I - 1, X1, V1, V2, H1 + hit(K, V1), H2 + hit(K, V2)).

hit(K, M) -> case gb_trees:is_defined(K, M) of true -> 1; false -> 0 end.

main(_) ->
    {X1, V1} = inserts(0, 42, gb_trees:empty()),
    {X2, V2} = deletes(?N div 2, X1, V1),
    {H1, H2} = probes(?N, X2, V1, V2, 0, 0),
    Sum = lists:sum(gb_trees:values(V2)),
    io:format("size1 ~b size2 ~b hits1 ~b hits2 ~b sum ~b~n", [gb_trees:size(V1), gb_trees:size(V2), H1, H2, Sum]),
    halt().

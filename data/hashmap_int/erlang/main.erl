%% hashmap_int: Erlang's maps (a persistent HAMT above 32 keys), threaded
%% through tail-recursive loops; integer keys and values.
-module(main).
-export([main/0, main/1]).

-define(N, 4000000).

next(X) -> X * 48271 rem 2147483647.

insert(I, X, M) when I < ?N ->
    X1 = next(X),
    insert(I + 1, X1, M#{X1 rem (2 * ?N) => I});
insert(_, X, M) -> {X, M}.

lookup(I, X, Hits, Sum, M) when I < ?N ->
    X1 = next(X),
    case maps:find(X1 rem (2 * ?N), M) of
        {ok, V} -> lookup(I + 1, X1, Hits + 1, Sum + V, M);
        error -> lookup(I + 1, X1, Hits, Sum, M)
    end;
lookup(_, X, Hits, Sum, _) -> {X, Hits, Sum}.

delete(I, X, Deleted, M) when I < ?N div 2 ->
    X1 = next(X),
    K = X1 rem (2 * ?N),
    case maps:is_key(K, M) of
        true -> delete(I + 1, X1, Deleted + 1, maps:remove(K, M));
        false -> delete(I + 1, X1, Deleted, M)
    end;
delete(_, _, Deleted, M) -> {Deleted, M}.

main() -> main([]).

main(_) ->
    {X1, M1} = insert(0, 42, #{}),
    {X2, Hits, Sum} = lookup(0, X1, 0, 0, M1),
    {Deleted, M2} = delete(0, X2, 0, M1),
    io:format("size ~b~nhits ~b~nsum ~b~ndeleted ~b~nleft ~b~n",
              [map_size(M1), Hits, Sum, Deleted, map_size(M2)]),
    halt().

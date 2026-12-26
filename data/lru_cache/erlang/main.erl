%% lru_cache: an LRU cache of C entries from Int keys to a use count,
%% driven by N accesses whose keys come from MINSTD (x = x * 48271 rem
%% 2147483647, from 7): r rem 4 == 0 picks (r div 4) rem 1000000, else
%% (r div 4) rem 100000.  A hit bumps the count and makes the entry the
%% most recently used; a miss evicts the least recently used one when full
%% (evsum += key * count) and inserts the key with count 1.  At the end
%% check = sum over the entries, most recently used first, of
%% (rank + 1) * (key + count), mod P.
%% A map from key to {Stamp, Count} and a gb_trees from stamp to key,
%% stamps from a global counter, so the smallest stamp is the least
%% recently used.
-module(main).
-export([main/0, main/1]).

-define(C, 200000).
-define(N, 10000000).
-define(P, 1000000007).

-record(lru, {entries = #{}, order = gb_trees:empty(), size = 0, stamp = 0,
              hits = 0, misses = 0, evictions = 0, evsum = 0}).

main() -> main([]).

main(_Args) ->
    L = run(?N, 7, #lru{}),
    Check = check(lists:reverse(gb_trees:values(L#lru.order)), L#lru.entries, 1, 0),
    io:format("hits ~b~nmisses ~b~nevictions ~b~nevsum ~b~ncheck ~b~n",
              [L#lru.hits, L#lru.misses, L#lru.evictions, L#lru.evsum, Check]),
    halt().

run(0, _X, L) -> L;
run(I, X0, L) ->
    X = X0 * 48271 rem 2147483647,
    Key = case X rem 4 of
              0 -> (X div 4) rem 1000000;
              _ -> (X div 4) rem 100000
          end,
    run(I - 1, X, access(Key, L)).

access(Key, L = #lru{entries = E, order = O, stamp = Now}) ->
    case E of
        #{Key := {Old, Count}} ->
            L#lru{entries = E#{Key := {Now, Count + 1}},
                  order = gb_trees:insert(Now, Key, gb_trees:delete(Old, O)),
                  stamp = Now + 1, hits = L#lru.hits + 1};
        _ ->
            L1 = case L#lru.size of
                     ?C -> evict(L);
                     _ -> L
                 end,
            L1#lru{entries = (L1#lru.entries)#{Key => {Now, 1}},
                   order = gb_trees:insert(Now, Key, L1#lru.order),
                   size = L1#lru.size + 1, stamp = Now + 1,
                   misses = L1#lru.misses + 1}
    end.

evict(L = #lru{entries = E, order = O}) ->
    {_, Key, O1} = gb_trees:take_smallest(O),
    {{_, Count}, E1} = maps:take(Key, E),
    L#lru{entries = E1, order = O1, size = L#lru.size - 1,
          evictions = L#lru.evictions + 1,
          evsum = (L#lru.evsum + Key * Count) rem ?P}.

check([], _E, _Rank, Acc) -> Acc;
check([Key | Keys], E, Rank, Acc) ->
    {_, Count} = maps:get(Key, E),
    check(Keys, E, Rank + 1, (Acc + Rank * (Key + Count)) rem ?P).

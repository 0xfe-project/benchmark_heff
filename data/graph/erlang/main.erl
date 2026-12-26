%% graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
%% w drawn from MINSTD, x = x * 48271 rem 2147483647 from 42: u and v
%% x rem V, w x rem 100 + 1; the edges stably sorted by u into a tuple of
%% adjacency lists, each in generation order), a breadth-first search from
%% node 0 (the queue module) and Dijkstra's shortest paths from node 0 (a
%% gb_sets of {Distance, Node} as the priority queue: OTP has no heap;
%% stale entries skipped); depths and distances in functional arrays.
%% Prints for each how many nodes it reached, the sum and the largest of
%% their depths or distances.
-module(main).
-export([main/0, main/1]).

-define(NV, 1000000).
-define(NE, 5000000).
-define(INF, infinity).

main() -> main([]).

next(X) -> X * 48271 rem 2147483647.

edges(0, _, Acc) -> lists:reverse(Acc);
edges(E, X, Acc) ->
    X1 = next(X), X2 = next(X1), X3 = next(X2),
    edges(E - 1, X3, [{X1 rem ?NV, X2 rem ?NV, X3 rem 100 + 1} | Acc]).

%% the edges, sorted by u (stable), grouped into one list per node
adjacency(Edges) -> list_to_tuple(group(lists:keysort(1, Edges), 0, [], [])).

group(_, ?NV, [], Out) -> lists:reverse(Out);
group([{U, V, W} | T], U, Cur, Out) -> group(T, U, [{V, W} | Cur], Out);
group(Es, U, Cur, Out) -> group(Es, U + 1, [], [lists:reverse(Cur) | Out]).

bfs(Adj, Q, Depth) ->
    case queue:out(Q) of
        {empty, _} -> Depth;
        {{value, U}, Q1} ->
            DU = array:get(U, Depth),
            {Q2, Depth2} = lists:foldl(
                fun({V, _}, {Qa, Da}) ->
                    case array:get(V, Da) of
                        -1 -> {queue:in(V, Qa), array:set(V, DU + 1, Da)};
                        _ -> {Qa, Da}
                    end
                end, {Q1, Depth}, element(U + 1, Adj)),
            bfs(Adj, Q2, Depth2)
    end.

dijkstra(Adj, PQ, Dist) ->
    case gb_sets:is_empty(PQ) of
        true -> Dist;
        false ->
            {{D, U}, PQ1} = gb_sets:take_smallest(PQ),
            case D =< array:get(U, Dist) of
                false -> dijkstra(Adj, PQ1, Dist);
                true ->
                    {PQ2, Dist2} = lists:foldl(
                        fun({V, W}, {P, Ds}) ->
                            ND = D + W,
                            case ND < array:get(V, Ds) of
                                true -> {gb_sets:add({ND, V}, P), array:set(V, ND, Ds)};
                                false -> {P, Ds}
                            end
                        end, {PQ1, Dist}, element(U + 1, Adj)),
                    dijkstra(Adj, PQ2, Dist2)
            end
    end.

stats(A, Ok) ->
    array:foldl(fun(_, D, {R, S, M} = Acc) ->
                        case Ok(D) of true -> {R + 1, S + D, max(M, D)}; false -> Acc end
                end, {0, 0, 0}, A).

main(_) ->
    Adj = adjacency(edges(?NE, 42, [])),
    Depth = bfs(Adj, queue:from_list([0]), array:set(0, 0, array:new(?NV, {default, -1}))),
    {R1, S1, M1} = stats(Depth, fun(D) -> D >= 0 end),
    io:format("bfs reached ~b depthsum ~b maxdepth ~b~n", [R1, S1, M1]),
    %% an atom compares greater than any number: the infinite distance
    Dist = dijkstra(Adj, gb_sets:singleton({0, 0}), array:set(0, 0, array:new(?NV, {default, ?INF}))),
    {R2, S2, M2} = stats(Dist, fun(D) -> D =/= ?INF end),
    io:format("dijkstra reached ~b distsum ~b maxdist ~b~n", [R2, S2, M2]),
    halt().

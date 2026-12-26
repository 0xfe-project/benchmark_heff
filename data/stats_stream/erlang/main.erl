%% stats_stream: N MINSTD samples folded into running statistics: a
%% #stats{} record replaced each sample by a record update (S#stats{..}, a
%% new tuple), a map from category to #cat{} records and a map histogram
%% (maps:update_with), and the queue module for the sliding window; all
%% threaded through a tail-recursive loop.
-module(main).
-export([main/0, main/1]).

-define(N, 100000000).
-define(W, 1000).
-define(P, 1000000007).

-record(stats, {count = 0, total = 0, sumsq = 0, minv = 10000, maxv = -1, run = 0, longest = 0, lastv = -1}).
-record(cat, {n = 0, sum = 0, maxv = -1}).

main() -> main([]).

add(#stats{count = C, total = T, sumsq = Q, minv = Mn, maxv = Mx, run = R, longest = L, lastv = Lv} = S, V) ->
    R1 = if V > Lv -> R + 1; true -> 1 end,
    S#stats{count = C + 1, total = T + V, sumsq = (Q + V * V) rem ?P, minv = min(Mn, V), maxv = max(Mx, V),
            run = R1, longest = max(L, R1), lastv = V}.

add_cat(#cat{n = N, sum = Sum, maxv = Mx} = C, V) -> C#cat{n = N + 1, sum = Sum + V, maxv = max(Mx, V)}.

loop(?N, _X, S, Cats, Hist, _Win, _Len, _WSum, WTotal, WMax) -> {S, Cats, Hist, WTotal, WMax};
loop(I, X0, S, Cats, Hist, Win0, Len0, WSum0, WTotal, WMax) ->
    X = X0 * 48271 rem 2147483647,
    V = X rem 10000,
    C = X div 10000 rem 16,
    Cats1 = maps:update_with(C, fun(Cs) -> add_cat(Cs, V) end, Cats),
    Hist1 = maps:update_with(V div 100, fun(H) -> H + 1 end, Hist),
    {Win1, Len1, WSum1} =
        case Len0 of
            ?W -> {{value, Old}, W} = queue:out(Win0), {W, Len0, WSum0 - Old};
            _ -> {Win0, Len0 + 1, WSum0}
        end,
    Win = queue:in(V, Win1),
    WSum = WSum1 + V,
    case Len1 of
        ?W -> loop(I + 1, X, add(S, V), Cats1, Hist1, Win, Len1, WSum, (WTotal + WSum) rem ?P, max(WMax, WSum));
        _ -> loop(I + 1, X, add(S, V), Cats1, Hist1, Win, Len1, WSum, WTotal, WMax)
    end.

main(_) ->
    Cats0 = maps:from_list([{C, #cat{}} || C <- lists:seq(0, 15)]),
    Hist0 = maps:from_list([{B, 0} || B <- lists:seq(0, 99)]),
    {S, Cats, Hist, WTotal, WMax} = loop(0, 3, #stats{}, Cats0, Hist0, queue:new(), 0, 0, 0, 0),
    K = lists:foldl(fun(C, A) ->
                            #cat{n = N, sum = Sum, maxv = Mx} = maps:get(C, Cats),
                            (A + (C + 1) * ((N + Sum rem ?P + Mx) rem ?P)) rem ?P
                    end, 0, lists:seq(0, 15)),
    H = lists:foldl(fun(B, A) -> (A + (B + 1) * maps:get(B, Hist)) rem ?P end, 0, lists:seq(0, 99)),
    io:format("count ~b~ntotal ~b~nsumsq ~b~nmin ~b~nmax ~b~nlongest ~b~ncats ~b~nhist ~b~nwtotal ~b~nwmax ~b~n",
              [S#stats.count, S#stats.total, S#stats.sumsq, S#stats.minv, S#stats.maxv, S#stats.longest,
               K, H, WTotal, WMax]),
    halt().

%% components: a pipeline of K components of six kinds behind one
%% step/3 function, T ticks of a MINSTD value pushed through it.  A
%% component is a tagged tuple matched by step's clauses, which return
%% the output and the component's next state; the list is rebuilt each
%% tick by lists:mapfoldl with {X, Stats} as the accumulator.
%% Threshold's OnFire is a fun capturing A that returns the new Stats,
%% Map's F a fun capturing A and B.
-module(main).
-export([main/0, main/1]).

-define(K, 1000).
-define(T, 100000).
-define(M, 1000003).

main() -> main([]).

main(_Args) ->
    {Pipeline, Seed} = lists:mapfoldl(fun(_, S) -> S1 = next(S), {make(S1), S1} end,
                                      11, lists:seq(1, ?K)),
    {Total, {Fired, FiredSum}} = run(?T, Seed, 0, {0, 0}, Pipeline),
    io:format("total ~b~nfired ~b~nfiredsum ~b~n", [Total, Fired, FiredSum]),
    halt().

next(S) -> S * 48271 rem 2147483647.

make(R) ->
    A = R div 6 rem 1000 + 1,
    B = R div 6000 rem 1000,
    case R rem 6 of
        0 -> {counter, 0};
        1 -> {scale, A};
        2 -> {accumulate, 0};
        3 -> {threshold, A * 1000,
              fun(X, {F, FS}) -> {F + 1, (FS + X * A) rem ?M} end};
        4 -> {delay, {0, 0, 0, 0}, 0};
        _ -> {map, fun(V) -> (V * A + B) rem ?M end}
    end.

%% step(Component, X, Stats) -> {Out, Component', Stats'}
step({counter, N}, X, S) ->
    N1 = N + 1,
    {(X + N1) rem ?M, {counter, N1}, S};
step({scale, A} = C, X, S) ->
    {X * A rem ?M, C, S};
step({accumulate, Acc}, X, S) ->
    Acc1 = (Acc + X) rem ?M,
    {Acc1, {accumulate, Acc1}, S};
step({threshold, Limit, OnFire} = C, X, S) when X > Limit ->
    {X, C, OnFire(X, S)};
step({threshold, _, _} = C, X, S) ->
    {X, C, S};
step({delay, Ring, Pos}, X, S) ->
    Out = element(Pos + 1, Ring),
    {Out, {delay, setelement(Pos + 1, Ring, X), (Pos + 1) rem 4}, S};
step({map, F} = C, X, S) ->
    {F(X), C, S}.

run(0, _Seed, Total, Stats, _Pipeline) -> {Total, Stats};
run(T, Seed, Total, Stats, Pipeline) ->
    Seed1 = next(Seed),
    {Pipeline1, {X, Stats1}} =
        lists:mapfoldl(fun(C, {X0, S0}) ->
                               {X1, C1, S1} = step(C, X0, S0),
                               {C1, {X1, S1}}
                       end, {Seed1 rem ?M, Stats}, Pipeline),
    run(T - 1, Seed1, (Total + X) rem ?M, Stats1, Pipeline1).

%% particles: immutable records in a list, a new list each step
%% (lists:map), each change a record update (P#p{..}).
-module(main).
-export([main/0, main/1]).

-define(COUNT, 1000).
-define(STEPS, 400000).

-record(p, {x, y, vx, vy, hits}).

main() -> main([]).

move(#p{x = X0, y = Y0, vx = VX, vy = VY0} = P0) ->
    VY = VY0 - 1,
    P1 = P0#p{x = X0 + VX, y = Y0 + VY, vy = VY},
    P2 = if
             P1#p.x < 0 -> P1#p{x = -P1#p.x, vx = -P1#p.vx, hits = P1#p.hits + 1};
             P1#p.x >= 100000 -> P1#p{x = 199998 - P1#p.x, vx = -P1#p.vx, hits = P1#p.hits + 1};
             true -> P1
         end,
    if
        P2#p.y < 0 -> P2#p{y = -P2#p.y, vy = (-P2#p.vy) * 9 div 10, hits = P2#p.hits + 1};
        true -> P2
    end.

run(?STEPS, Ps) -> Ps;
run(T, Ps) -> run(T + 1, lists:map(fun move/1, Ps)).

main(_) ->
    Ps0 = [#p{x = K * 7919 rem 100000, y = K * 104729 rem 100000, vx = K rem 201 - 100, vy = K rem 151 - 75, hits = 0}
           || K <- lists:seq(0, ?COUNT - 1)],
    Ps = run(0, Ps0),
    S = lists:foldl(fun(#p{x = X, y = Y, vx = VX, vy = VY, hits = H}, A) -> A + X + 3 * Y + 7 * H + abs(VX) + abs(VY) end,
                    0, Ps),
    io:format("check ~b~n", [S]),
    halt().

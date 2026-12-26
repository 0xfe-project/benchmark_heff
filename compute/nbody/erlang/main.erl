%% nbody: the benchmarks game's n-body (plain scalar version), STEPS steps
%% of 0.01.  Prints the energy before and after, each as round(e * 1e9)
%% (floor(e * 1e9 + 0.5)).  The bodies are an immutable list of tuples
%% {X, Y, Z, Vx, Vy, Vz, Mass} rebuilt each step; the pairs are visited
%% i < j in the same order (and every expression in the same order) as the
%% other implementations, so the results are bit-identical.
-module(main).
-export([main/0, main/1]).

-define(STEPS, 10000000).
-define(PI, 3.141592653589793).
-define(SOLAR_MASS, (4.0 * ?PI * ?PI)).
-define(DPY, 365.24).

planet(X, Y, Z, Vx, Vy, Vz, M) -> {X, Y, Z, Vx * ?DPY, Vy * ?DPY, Vz * ?DPY, M * ?SOLAR_MASS}.

init() ->
    Planets = [
        planet(4.84143144246472090, -1.16032004402742839, -0.103622044471123109, 0.00166007664274403694, 0.00769901118419740425, -0.0000690460016972063023, 0.000954791938424326609),
        planet(8.34336671824457987, 4.12479856412430479, -0.403523417114321381, -0.00276742510726862411, 0.00499852801234917238, 0.0000230417297573763929, 0.000285885980666130812),
        planet(12.8943695621391310, -15.1111514016986312, -0.223307578892655734, 0.00296460137564761618, 0.00237847173959480950, -0.0000296589568540237556, 0.0000436624404335156298),
        planet(15.3796971148509165, -25.9193146099879641, 0.179258772950371181, 0.00268067772490389322, 0.00162824170038242295, -0.0000951592254519715870, 0.0000515138902046611451)],
    %% the Sun moving so that the momentum is 0 (the planets' momentum only)
    {Px, Py, Pz} = lists:foldl(fun({_, _, _, Vx, Vy, Vz, M}, {Px, Py, Pz}) ->
                                       {Px + Vx * M, Py + Vy * M, Pz + Vz * M}
                               end, {0.0, 0.0, 0.0}, Planets),
    Sun = {0.0, 0.0, 0.0, 0.0 - Px / ?SOLAR_MASS, 0.0 - Py / ?SOLAR_MASS, 0.0 - Pz / ?SOLAR_MASS, ?SOLAR_MASS},
    [Sun | Planets].

%% body B against each of Os in turn: {B', Os'}
pairs(B, [], _Dt, Acc) -> {B, lists:reverse(Acc)};
pairs({X, Y, Z, Vx, Vy, Vz, M}, [{Ox, Oy, Oz, Ovx, Ovy, Ovz, Om} | Os], Dt, Acc) ->
    Dx = X - Ox, Dy = Y - Oy, Dz = Z - Oz,
    D2 = Dx * Dx + Dy * Dy + Dz * Dz,
    Mag = Dt / (D2 * math:sqrt(D2)),
    B1 = {X, Y, Z, Vx - Dx * Om * Mag, Vy - Dy * Om * Mag, Vz - Dz * Om * Mag, M},
    O1 = {Ox, Oy, Oz, Ovx + Dx * M * Mag, Ovy + Dy * M * Mag, Ovz + Dz * M * Mag, Om},
    pairs(B1, Os, Dt, [O1 | Acc]).

velocities([], _) -> [];
velocities([B | Os], Dt) ->
    {B1, Os1} = pairs(B, Os, Dt, []),
    [B1 | velocities(Os1, Dt)].

advance(Bodies, Dt) ->
    [{X + Dt * Vx, Y + Dt * Vy, Z + Dt * Vz, Vx, Vy, Vz, M}
     || {X, Y, Z, Vx, Vy, Vz, M} <- velocities(Bodies, Dt)].

energy([], E) -> E;
energy([{X, Y, Z, Vx, Vy, Vz, M} | Os], E0) ->
    E1 = E0 + 0.5 * M * (Vx * Vx + Vy * Vy + Vz * Vz),
    E2 = lists:foldl(fun({Ox, Oy, Oz, _, _, _, Om}, E) ->
                             Dx = X - Ox, Dy = Y - Oy, Dz = Z - Oz,
                             E - M * Om / math:sqrt(Dx * Dx + Dy * Dy + Dz * Dz)
                     end, E1, Os),
    energy(Os, E2).

nano(E) -> floor(E * 1.0e9 + 0.5).

steps(Bodies, 0) -> Bodies;
steps(Bodies, K) -> steps(advance(Bodies, 0.01), K - 1).

main() -> main([]).
main(_) ->
    Bodies = init(),
    E0 = nano(energy(Bodies, 0.0)),
    E1 = nano(energy(steps(Bodies, ?STEPS), 0.0)),
    io:format("~b ~b~n", [E0, E1]),
    halt().

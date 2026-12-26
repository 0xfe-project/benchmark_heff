%% map_str: OTP's gb_trees (persistent general balanced trees), binary keys "k<decimal>".
-module(main).
-export([main/0, main/1]).

-define(N, 1000000).

main() -> main([]).

next(X) -> X * 48271 rem 2147483647.

key(X) -> <<"k", (integer_to_binary(X rem (2 * ?N)))/binary>>.

build(?N, X, M) -> {X, M};
build(I, X, M) -> X1 = next(X), build(I + 1, X1, gb_trees:enter(key(X1), I, M)).

probe(?N, _, _, H, S) -> {H, S};
probe(I, X, M, H, S) ->
    X1 = next(X),
    case gb_trees:lookup(key(X1), M) of
        {value, V} -> probe(I + 1, X1, M, H + 1, S + V);
        none -> probe(I + 1, X1, M, H, S)
    end.

main(_) ->
    {X, M} = build(0, 42, gb_trees:empty()),
    {H, S} = probe(0, X, M, 0, 0),
    io:format("size ~b~nhits ~b~nsum ~b~n", [gb_trees:size(M), H, S]),
    halt().

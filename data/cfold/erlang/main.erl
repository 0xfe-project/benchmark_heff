%% cfold: the Perceus paper's cfold benchmark.  An expression tree made by
%% mk(D, 1) (mk(0, V) is {var, 1} if V =:= 0 else {val, V}; else
%% {add, mk(N-1, V+1), mk(N-1, max(V-1, 0))}), evaluated (var as 0); then
%% reassociated (the sums and products made right-leaning chains), constant
%% folded bottom up, and evaluated again.  Prints both values.  The chains
%% are 2^D long and every pass recurses down them (a process's stack grows
%% on its heap).  Immutable tagged tuples matched by function clauses, a
%% new one built wherever the algorithm builds one.
-module(main).
-export([main/0, main/1]).

-define(D, 21).

mk(0, 0) -> {var, 1};
mk(0, V) -> {val, V};
mk(N, V) -> {add, mk(N - 1, V + 1), mk(N - 1, max(V - 1, 0))}.

append_add({add, E1, E2}, E3) -> {add, E1, append_add(E2, E3)};
append_add(E0, E3) -> {add, E0, E3}.

append_mul({mul, E1, E2}, E3) -> {mul, E1, append_mul(E2, E3)};
append_mul(E0, E3) -> {mul, E0, E3}.

reassoc({add, E1, E2}) -> append_add(reassoc(E1), reassoc(E2));
reassoc({mul, E1, E2}) -> append_mul(reassoc(E1), reassoc(E2));
reassoc(E) -> E.

fold_add({val, A}, {val, B}) -> {val, A + B};
fold_add({val, A}, {add, E, {val, B}}) -> {add, {val, A + B}, E};
fold_add({val, A}, {add, {val, B}, E}) -> {add, {val, A + B}, E};
fold_add(E1, E2) -> {add, E1, E2}.

fold_mul({val, A}, {val, B}) -> {val, A * B};
fold_mul({val, A}, {mul, E, {val, B}}) -> {mul, {val, A * B}, E};
fold_mul({val, A}, {mul, {val, B}, E}) -> {mul, {val, A * B}, E};
fold_mul(E1, E2) -> {mul, E1, E2}.

cfold({add, E1, E2}) -> A = cfold(E1), fold_add(A, cfold(E2));
cfold({mul, E1, E2}) -> A = cfold(E1), fold_mul(A, cfold(E2));
cfold(E) -> E.

eval({var, _}) -> 0;
eval({val, V}) -> V;
eval({add, A, B}) -> eval(A) + eval(B);
eval({mul, A, B}) -> eval(A) * eval(B).

main() -> main([]).
main(_) ->
    E = mk(?D, 1),
    io:format("~b~n", [eval(E)]),
    io:format("~b~n", [eval(cfold(reassoc(E)))]),
    erlang:halt(0).

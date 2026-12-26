%% simplify: random expression trees (constants, x, +, -, *, negation;
%% drawn from MINSTD, x = x * 48271 rem 2147483647 from 42, the seed
%% threaded through), each one's derivative by x (raw, sharing its
%% subtrees), then that simplified bottom up by rewriting (constant folding
%% mod 1000003, x+0, x*1, x*0, --x); the sizes of the three and the
%% simplified one's value at x = 3 summed over the trees.  Nodes are tagged
%% tuples ({const, C} | var | {add, A, B} | {sub, A, B} | {mul, A, B} |
%% {neg, A}), matched, GC'd.
-module(main).
-export([main/0, main/1]).

-define(M, 1000003).
-define(TREES, 3000).
-define(DEPTH, 14).

main() -> main([]).

next(X) -> X * 48271 rem 2147483647.

%% {Expr, Seed}
gen(D, S0) ->
    X = next(S0),
    case D =:= 0 orelse X rem 6 =:= 0 of
        true ->
            Y = next(X),
            {case Y rem 3 of 0 -> var; _ -> {const, Y rem 10} end, Y};
        false ->
            case X rem 4 of
                0 -> {A, S1} = gen(D - 1, X), {{neg, A}, S1};
                Op ->
                    {A, S1} = gen(D - 1, X),
                    {B, S2} = gen(D - 1, S1),
                    {{element(Op, {add, sub, mul}), A, B}, S2}
            end
    end.

deriv({const, _}) -> {const, 0};
deriv(var) -> {const, 1};
deriv({add, A, B}) -> {add, deriv(A), deriv(B)};
deriv({sub, A, B}) -> {sub, deriv(A), deriv(B)};
deriv({mul, A, B}) -> {add, {mul, deriv(A), B}, {mul, A, deriv(B)}};
deriv({neg, A}) -> {neg, deriv(A)}.

add({const, X}, {const, Y}) -> {const, (X + Y) rem ?M};
add({const, 0}, B) -> B;
add(A, {const, 0}) -> A;
add(A, B) -> {add, A, B}.

sub({const, X}, {const, Y}) -> {const, ((X - Y) rem ?M + ?M) rem ?M};
sub(A, {const, 0}) -> A;
sub(A, B) -> {sub, A, B}.

mul({const, X}, {const, Y}) -> {const, X * Y rem ?M};
mul({const, 0}, _) -> {const, 0};
mul(_, {const, 0}) -> {const, 0};
mul({const, 1}, B) -> B;
mul(A, {const, 1}) -> A;
mul(A, B) -> {mul, A, B}.

neg({const, X}) -> {const, (?M - X) rem ?M};
neg({neg, Y}) -> Y;
neg(A) -> {neg, A}.

simplify({add, A, B}) -> add(simplify(A), simplify(B));
simplify({sub, A, B}) -> sub(simplify(A), simplify(B));
simplify({mul, A, B}) -> mul(simplify(A), simplify(B));
simplify({neg, A}) -> neg(simplify(A));
simplify(E) -> E.

tree_size({_, A, B}) -> 1 + tree_size(A) + tree_size(B);
tree_size({neg, A}) -> 1 + tree_size(A);
tree_size(_) -> 1.

value({const, C}) -> C;
value(var) -> 3;
value({add, A, B}) -> (value(A) + value(B)) rem ?M;
value({sub, A, B}) -> ((value(A) - value(B)) rem ?M + ?M) rem ?M;
value({mul, A, B}) -> value(A) * value(B) rem ?M;
value({neg, A}) -> (?M - value(A)) rem ?M.

loop(0, _, SE, SD, SS, EV) -> {SE, SD, SS, EV};
loop(T, Seed, SE, SD, SS, EV) ->
    {E, Seed1} = gen(?DEPTH, Seed),
    D = deriv(E),
    S = simplify(D),
    loop(T - 1, Seed1, SE + tree_size(E), SD + tree_size(D), SS + tree_size(S), (EV + value(S)) rem ?M).

main(_) ->
    {SE, SD, SS, EV} = loop(?TREES, 42, 0, 0, 0, 0),
    io:format("trees ~b sizes ~b ~b ~b eval ~b~n", [?TREES, SE, SD, SS, EV]),
    halt().

%% interp: a tree-walking interpreter of a small functional language
%% (numbers, variables, +, -, <, if, one-parameter lambdas, application,
%% letrec of a function), environments as linked {Name, Value, Next} cells
%% searched by name, closures capturing them; runs fib 30 and tak 22 16 8
%% (curried: each partial application a closure).  The AST tagged tuples,
%% names atoms, values integers or {clo, RecName | none, Param, Body, Env}.
-module(main).
-export([main/0, main/1]).

main() -> main([]).

lookup({Name, V, _}, Name) -> V;
lookup({_, _, Next}, Name) -> lookup(Next, Name);
lookup(nil, Name) -> error({unbound, Name}).

eval({num, N}, _) -> N;
eval({var, Name}, Env) -> lookup(Env, Name);
eval({add, A, B}, Env) -> X = eval(A, Env), X + eval(B, Env);
eval({sub, A, B}, Env) -> X = eval(A, Env), X - eval(B, Env);
eval({lt, A, B}, Env) ->
    X = eval(A, Env),
    case X < eval(B, Env) of true -> 1; false -> 0 end;
eval({'if', C, T, F}, Env) ->
    case eval(C, Env) of 0 -> eval(F, Env); _ -> eval(T, Env) end;
eval({lam, P, Body}, Env) -> {clo, none, P, Body, Env};
eval({app, F, A}, Env) ->
    FV = eval(F, Env),
    AV = eval(A, Env),
    case FV of
        {clo, none, P, Body, CEnv} -> eval(Body, {P, AV, CEnv});
        {clo, Name, P, Body, CEnv} -> eval(Body, {P, AV, {Name, FV, CEnv}})
    end;
eval({letrec, Name, P, Body, Rest}, Env) ->
    eval(Rest, {Name, {clo, Name, P, Body, Env}, Env}).

app(F, Args) -> lists:foldl(fun(A, Acc) -> {app, Acc, A} end, F, Args).

v(Name) -> {var, Name}.

main(_) ->
    Fib = {letrec, fib, n,
           {'if', {lt, v(n), {num, 2}}, v(n),
            {add, app(v(fib), [{sub, v(n), {num, 1}}]), app(v(fib), [{sub, v(n), {num, 2}}])}},
           app(v(fib), [{num, 30}])},
    TakBody = {'if', {lt, v(y), v(x)},
               app(v(tak), [app(v(tak), [{sub, v(x), {num, 1}}, v(y), v(z)]),
                            app(v(tak), [{sub, v(y), {num, 1}}, v(z), v(x)]),
                            app(v(tak), [{sub, v(z), {num, 1}}, v(x), v(y)])]),
               v(z)},
    Tak = {letrec, tak, x, {lam, y, {lam, z, TakBody}}, app(v(tak), [{num, 22}, {num, 16}, {num, 8}])},
    io:format("fib ~b~n", [eval(Fib, nil)]),
    io:format("tak ~b~n", [eval(Tak, nil)]),
    halt().

-module(main).
-export([main/0, main/1]).

-define(SIZE, 1000).
-define(ROUNDS, 1000).
-define(MODULUS, 1000003).

-define(REQUIRED, 0).
-define(PREFERRED, 2).
-define(STRONG_DEFAULT, 3).
-define(NORMAL, 4).
-define(WEAKEST, 6).

-record(var, {constraints = [], determined_by = none, mark = 0, walk = ?WEAKEST, stay = true}).
-record(world, {vars = #{}, values = #{}, directions = #{}, mark = 0}).

main() -> main([]).

main(_Args) ->
    {Chain, Projection} =
        lists:foldl(
          fun(Round, {C, P}) -> {chain_test(?SIZE, Round, C), projection_test(?SIZE, Round, P)} end,
          {0, 0}, lists:seq(0, ?ROUNDS - 1)),
    io:format("chain ~b~nprojection ~b~n", [Chain, Projection]),
    halt().

variable(Value, W = #world{vars = Vars, values = Values}) ->
    V = map_size(Vars),
    {V, W#world{vars = Vars#{V => #var{}}, values = Values#{V => Value}}}.

strength({_, _, Strength, _}) -> Strength;
strength({_, _, Strength, _, _}) -> Strength;
strength({_, _, Strength, _, _, _, _}) -> Strength.

variables_of({_, _, _, V}) -> [V];
variables_of({_, _, _, A, B}) -> [A, B];
variables_of({_, _, _, A, B, Scale, Offset}) -> [A, B, Scale, Offset].

direction(C, #world{directions = Ds}) -> map_get(element(2, C), Ds).

is_satisfied(C, W) -> direction(C, W) =/= none.

set_direction(C, D, W = #world{directions = Ds}) -> W#world{directions = Ds#{element(2, C) := D}}.

at(V, #world{vars = Vars}) -> map_get(V, Vars).

set_mark(V, Mark, W = #world{vars = Vars}) ->
    #{V := Var} = Vars,
    W#world{vars = Vars#{V := Var#var{mark = Mark}}}.

ends({_, _, _, A, B}) -> {A, B};
ends({_, _, _, A, B, _, _}) -> {A, B}.

input(C, W) ->
    {A, B} = ends(C),
    case direction(C, W) of forward -> A; _ -> B end.

output({_, _, _, V}, _W) -> V;
output(C, W) ->
    {A, B} = ends(C),
    case direction(C, W) of forward -> B; _ -> A end.

connect(C, W0) ->
    W = W0#world{directions = (W0#world.directions)#{element(2, C) => none}},
    change_constraints(fun(Cs) -> [C | Cs] end, C, W).

disconnect(C, W0) ->
    W = change_constraints(fun(Cs) -> without(element(2, C), Cs) end, C, W0),
    W#world{directions = (W#world.directions)#{element(2, C) := none}}.

change_constraints(F, C, W) ->
    Vars = lists:foldl(
             fun(V, Vars) ->
                     #{V := Var} = Vars,
                     Vars#{V := Var#var{constraints = F(Var#var.constraints)}}
             end, W#world.vars, variables_of(C)),
    W#world{vars = Vars}.

without(Id, [C | Cs]) when element(2, C) =:= Id -> Cs;
without(Id, [C | Cs]) -> [C | without(Id, Cs)];
without(_Id, []) -> [].

choose_method(C, Mark, W) -> set_direction(C, chosen(C, Mark, W), W).

chosen({_, _, Strength, V}, Mark, W) ->
    case at(V, W) of
        #var{mark = Mark} -> none;
        Out -> towards(forward, Strength, Out)
    end;
chosen(C, Mark, W) ->
    {A, B} = ends(C),
    Strength = strength(C),
    First = #var{walk = FirstWalk} = at(A, W),
    Second = #var{walk = SecondWalk} = at(B, W),
    case {First#var.mark =:= Mark, Second#var.mark =:= Mark} of
        {true, true} -> none;
        {true, false} -> towards(forward, Strength, Second);
        {false, true} -> towards(backward, Strength, First);
        {false, false} when SecondWalk < FirstWalk -> towards(backward, Strength, First);
        {false, false} -> towards(forward, Strength, Second)
    end.

towards(Wanted, Strength, #var{walk = Walk}) when Strength < Walk -> Wanted;
towards(_Wanted, _Strength, _Target) -> none.

mark_inputs({_, _, _, _}, _Mark, W) -> W;
mark_inputs(C = {_, _, _, _, _}, Mark, W) -> set_mark(input(C, W), Mark, W);
mark_inputs(C = {_, _, _, _, _, Scale, Offset}, Mark, W) ->
    set_mark(Offset, Mark, set_mark(Scale, Mark, set_mark(input(C, W), Mark, W))).

inputs_known({_, _, _, _}, _Mark, _W) -> true;
inputs_known(C, Mark, W) ->
    case at(input(C, W), W) of
        #var{mark = Mark} -> true;
        #var{stay = true} -> true;
        #var{determined_by = D} -> D =:= none
    end.

execute({stay, _, _, _}, _Ds, Values) -> Values;
execute({edit, _, _, _}, _Ds, Values) -> Values;
execute({equality, Id, _, A, B}, Ds, Values) ->
    case Ds of
        #{Id := forward} -> Values#{B := map_get(A, Values)};
        _ -> Values#{A := map_get(B, Values)}
    end;
execute({scale, Id, _, A, B, Scale, Offset}, Ds, Values) ->
    #{A := Source, B := Target, Scale := S, Offset := O} = Values,
    case Ds of
        #{Id := forward} -> Values#{B := Source * S + O};
        _ -> Values#{A := (Target - O) div S}
    end.

recalculate(C = {stay, _, Strength, V}, W) -> settle(C, V, Strength, true, W);
recalculate(C = {edit, _, Strength, V}, W) -> settle(C, V, Strength, false, W);
recalculate(C = {equality, _, Strength, _, _}, W) ->
    #var{walk = Walk, stay = Stay} = at(input(C, W), W),
    settle(C, output(C, W), max(Strength, Walk), Stay, W);
recalculate(C = {scale, _, Strength, _, _, Scale, Offset}, W) ->
    #var{walk = Walk, stay = Stay} = at(input(C, W), W),
    AllStay = Stay andalso (at(Scale, W))#var.stay andalso (at(Offset, W))#var.stay,
    settle(C, output(C, W), max(Strength, Walk), AllStay, W).

settle(C, Out, Walk, Stay, W = #world{vars = Vars, values = Values}) ->
    #{Out := Var} = Vars,
    W#world{vars = Vars#{Out := Var#var{walk = Walk, stay = Stay}},
            values = case Stay of
                         true -> execute(C, W#world.directions, Values);
                         false -> Values
                     end}.

with_consumers(V, Todo, W) ->
    #var{constraints = Cs, determined_by = D} = at(V, W),
    Determining = case D of none -> none; _ -> element(2, D) end,
    consumers(Cs, Determining, W#world.directions, Todo).

consumers([], _Determining, _Ds, Todo) -> Todo;
consumers([C | Cs], Determining, Ds, Todo) ->
    Id = element(2, C),
    case Id =/= Determining andalso map_get(Id, Ds) =/= none of
        true -> consumers(Cs, Determining, Ds, [C | Todo]);
        false -> consumers(Cs, Determining, Ds, Todo)
    end.

add_propagate([], _Mark, W) -> W;
add_propagate([C | Todo], Mark, W) ->
    Out = output(C, W),
    case at(Out, W) of
        #var{mark = Mark} -> error(cycle_encountered);
        _ -> ok
    end,
    W1 = recalculate(C, W),
    add_propagate(with_consumers(Out, Todo, W1), Mark, W1).

satisfy(C, Mark, W0) ->
    W1 = choose_method(C, Mark, W0),
    case is_satisfied(C, W1) of
        true ->
            W2 = mark_inputs(C, Mark, W1),
            Out = output(C, W2),
            Var = #var{determined_by = Overridden} = at(Out, W2),
            W3 = case Overridden of
                     none -> W2;
                     _ -> set_direction(Overridden, none, W2)
                 end,
            W4 = W3#world{vars = (W3#world.vars)#{Out := Var#var{determined_by = C}}},
            W5 = add_propagate([C], Mark, W4),
            {Overridden, set_mark(Out, Mark, W5)};
        false when element(3, C) =:= ?REQUIRED ->
            error(could_not_satisfy_a_required_constraint);
        false ->
            {none, W1}
    end.

next_mark(W = #world{mark = Mark}) -> {Mark + 1, W#world{mark = Mark + 1}}.

incremental_add(C, W0) ->
    {Mark, W} = next_mark(W0),
    satisfy_all(C, Mark, W).

satisfy_all(none, _Mark, W) -> W;
satisfy_all(C, Mark, W0) ->
    {Overridden, W} = satisfy(C, Mark, W0),
    satisfy_all(Overridden, Mark, W).

remove_propagate_from(Out, W = #world{vars = Vars}) ->
    #{Out := Var} = Vars,
    Freed = Var#var{determined_by = none, walk = ?WEAKEST, stay = true},
    remove_propagate(Out, [], [], W#world{vars = Vars#{Out := Freed}}).

remove_propagate(V, Unsatisfied0, Todo0, W) ->
    #var{constraints = Cs} = at(V, W),
    Unsatisfied = lists:foldl(
                    fun(C, Acc) ->
                            case is_satisfied(C, W) of true -> Acc; false -> [C | Acc] end
                    end, Unsatisfied0, Cs),
    case with_consumers(V, Todo0, W) of
        [] -> {Unsatisfied, W};
        [C | Todo] ->
            W1 = recalculate(C, W),
            remove_propagate(output(C, W1), Unsatisfied, Todo, W1)
    end.

add(C, W) -> incremental_add(C, connect(C, W)).

new_id(#world{directions = Ds}) -> map_size(Ds).

destroy(C, W0) ->
    case is_satisfied(C, W0) of
        true ->
            Out = output(C, W0),
            {Unsatisfied, W1} = remove_propagate_from(Out, disconnect(C, W0)),
            lists:foldl(
              fun(Strength, W) ->
                      lists:foldl(
                        fun(D, Acc) when element(3, D) =:= Strength -> incremental_add(D, Acc);
                           (_, Acc) -> Acc
                        end, W, Unsatisfied)
              end, W1, lists:seq(?REQUIRED, ?WEAKEST - 1));
        false -> disconnect(C, W0)
    end.

extract_plan(Edit, W0) ->
    {Mark, W} = next_mark(W0),
    case element(1, Edit) =:= edit andalso is_satisfied(Edit, W) of
        true -> plan([Edit], Mark, [], W);
        false -> {[], W}
    end.

plan([], _Mark, Plan, W) -> {lists:reverse(Plan), W};
plan([C | Todo], Mark, Plan, W) ->
    Out = output(C, W),
    case (at(Out, W))#var.mark =/= Mark andalso inputs_known(C, Mark, W) of
        true -> plan(with_consumers(Out, Todo, W), Mark, [C | Plan], set_mark(Out, Mark, W));
        false -> plan(Todo, Mark, Plan, W)
    end.

execute_plan([], _Ds, Values) -> Values;
execute_plan([C | Plan], Ds, Values) -> execute_plan(Plan, Ds, execute(C, Ds, Values)).

run_plan(V, Value, Plan, W = #world{values = Values, directions = Ds}) ->
    W#world{values = execute_plan(Plan, Ds, Values#{V := Value})}.

value(V, #world{values = Values}) -> map_get(V, Values).

mix(Hash, Value) -> (Hash * 31 + Value) rem ?MODULUS.

chain_test(N, Round, Hash0) ->
    {_, W0} = variable(0, #world{}),
    W1 = lists:foldl(fun(_, W) -> element(2, variable(0, W)) end, W0, lists:seq(1, N)),
    W2 = lists:foldl(fun(I, W) -> add({equality, new_id(W), ?REQUIRED, I, I + 1}, W) end, W1, lists:seq(0, N - 1)),
    W3 = add({stay, new_id(W2), ?STRONG_DEFAULT, N}, W2),
    Edit = {edit, new_id(W3), ?PREFERRED, 0},
    {Plan, W4} = extract_plan(Edit, add(Edit, W3)),
    {Hash, W5} = lists:foldl(
                   fun(I, {H, W}) ->
                           Next = run_plan(0, I, Plan, W),
                           I = value(N, Next),
                           {mix(H, I), Next}
                   end, {Hash0, W4}, lists:seq(Round, Round + 99)),
    #world{} = destroy(Edit, W5),
    Hash.

change(V, Value, W0) ->
    Edit = {edit, new_id(W0), ?PREFERRED, V},
    {Plan, W1} = extract_plan(Edit, add(Edit, W0)),
    W2 = lists:foldl(fun(_, W) -> run_plan(V, Value, Plan, W) end, W1, lists:seq(1, 10)),
    destroy(Edit, W2).

check_all(Pairs, Scale, Offset, Hash, W) ->
    lists:foldl(
      fun({Source, Target}, H) ->
              Value = value(Target, W),
              Value = value(Source, W) * Scale + Offset,
              mix(H, Value)
      end, Hash, Pairs).

projection_test(N, Round, Hash0) ->
    {Scale, W0} = variable(10, #world{}),
    {Offset, W1} = variable(1000, W0),
    {Pairs, W2} = lists:mapfoldl(
                    fun(I, A) ->
                            {Source, B} = variable(I, A),
                            {Target, C} = variable(I, B),
                            D = add({stay, new_id(C), ?NORMAL, Source}, C),
                            E = add({scale, new_id(D), ?REQUIRED, Source, Target, Scale, Offset}, D),
                            {{Source, Target}, E}
                    end, W1, lists:seq(0, N - 1)),
    {Source, Target} = lists:last(Pairs),
    W3 = change(Source, 17 + Round, W2),
    Projected = value(Target, W3),
    Projected = (17 + Round) * 10 + 1000,
    W4 = change(Target, 1050, W3),
    5 = value(Source, W4),
    Hash1 = mix(mix(Hash0, Projected), 5),
    W5 = change(Scale, 5, W4),
    Hash2 = check_all(Pairs, 5, 1000, Hash1, W5),
    W6 = change(Offset, 2000, W5),
    check_all(Pairs, 5, 2000, Hash2, W6).

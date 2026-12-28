-module(main).
-export([main/0, main/1]).

-define(ROUNDS, 1000).
-define(COUNT, 10000).
-define(WORKER, 1).
-define(HANDLER_A, 2).
-define(HANDLER_B, 3).
-define(DEVICE_A, 4).
-define(DEVICE_B, 5).

-record(packet, {dest, kind, index = 0, letters = {0, 0, 0, 0}}).
-record(tcb, {priority, held = false, waiting = true, queue = [], task}).

main() -> main([]).

main(_Args) ->
    {Queued, Holds, Check} = rounds(0, 0, 0, 0),
    io:format("queued ~b~nholds ~b~ncheck ~b~n", [Queued, Holds, Check]),
    halt().

rounds(?ROUNDS, Queued, Holds, Check) -> {Queued, Holds, Check};
rounds(Round, Queued, Holds, Check) ->
    {Q, H, Trace} = simulate(Round),
    rounds(Round + 1, Queued + Q, Holds + H, (Check * 31 + Trace) rem 1000000007).

simulate(Round) ->
    Blocks = {#tcb{priority = 0, waiting = false, task = {idle, 1, ?COUNT}},
              #tcb{priority = 1000, queue = packets(2, ?WORKER, work), task = {worker, ?HANDLER_A, Round rem 26}},
              #tcb{priority = 2000, queue = packets(3, ?DEVICE_A, data), task = {handler, [], []}},
              #tcb{priority = 3000, queue = packets(3, ?DEVICE_B, data), task = {handler, [], []}},
              #tcb{priority = 4000, task = {device, none}},
              #tcb{priority = 5000, task = {device, none}}},
    {Final, Queued, Holds} = schedule(?DEVICE_B, Blocks, 0, 0),
    {Queued, Holds, lists:sum([trace(T#tcb.task) || T <- tuple_to_list(Final)])}.

packets(N, Dest, Kind) -> lists:duplicate(N, #packet{dest = Dest, kind = Kind}).

trace({idle, Seed, _}) -> Seed;
trace({worker, _, Letter}) -> Letter;
trace(_) -> 0.

schedule(-1, Blocks, Queued, Holds) -> {Blocks, Queued, Holds};
schedule(Id, Blocks, Queued, Holds) ->
    case element(Id + 1, Blocks) of
        #tcb{held = true} -> schedule(Id - 1, Blocks, Queued, Holds);
        #tcb{waiting = true, queue = []} -> schedule(Id - 1, Blocks, Queued, Holds);
        #tcb{waiting = true, queue = [P | Rest]} = T ->
            act(run(T#tcb.task, P), Id, T#tcb{waiting = false, queue = Rest}, Blocks, Queued, Holds);
        T -> act(run(T#tcb.task, none), Id, T, Blocks, Queued, Holds)
    end.

act({suspend, Task}, Id, T, Blocks, Queued, Holds) ->
    schedule(Id, setelement(Id + 1, Blocks, T#tcb{waiting = true, task = Task}), Queued, Holds);
act({hold, Task}, Id, T, Blocks, Queued, Holds) ->
    schedule(Id - 1, setelement(Id + 1, Blocks, T#tcb{held = true, task = Task}), Queued, Holds + 1);
act({release, Other, Task}, Id, T, Blocks, Queued, Holds) ->
    O = element(Other + 1, Blocks),
    Blocks1 = setelement(Other + 1, setelement(Id + 1, Blocks, T#tcb{task = Task}), O#tcb{held = false}),
    schedule(higher(Other, O, Id, T), Blocks1, Queued, Holds);
act({send, P, Task}, Id, T, Blocks, Queued, Holds) ->
    Other = P#packet.dest,
    O = element(Other + 1, Blocks),
    Queue = O#tcb.queue,
    O1 = O#tcb{queue = Queue ++ [P#packet{dest = Id}]},
    Blocks1 = setelement(Other + 1, setelement(Id + 1, Blocks, T#tcb{task = Task}), O1),
    Next = case Queue of
               [] -> higher(Other, O, Id, T);
               _ -> Id
           end,
    schedule(Next, Blocks1, Queued + 1, Holds).

higher(Other, #tcb{priority = A}, _Id, #tcb{priority = B}) when A > B -> Other;
higher(_Other, _O, Id, _T) -> Id.

run({idle, Seed, 1}, _) -> {hold, {idle, Seed, 0}};
run({idle, Seed, Left}, _) when Seed band 1 =:= 0 ->
    {release, ?DEVICE_A, {idle, Seed bsr 1, Left - 1}};
run({idle, Seed, Left}, _) ->
    {release, ?DEVICE_B, {idle, (Seed bsr 1) bxor 16#D008, Left - 1}};
run({worker, _, _} = Task, none) -> {suspend, Task};
run({worker, Target, L0}, P) ->
    Next = case Target of
               ?HANDLER_A -> ?HANDLER_B;
               _ -> ?HANDLER_A
           end,
    L1 = letter(L0),
    L2 = letter(L1),
    L3 = letter(L2),
    L4 = letter(L3),
    {send, P#packet{dest = Next, index = 0, letters = {L1, L2, L3, L4}}, {worker, Next, L4}};
run({handler, Works, Datas}, none) -> handle(Works, Datas);
run({handler, Works, Datas}, #packet{kind = work} = P) -> handle(Works ++ [P], Datas);
run({handler, Works, Datas}, P) -> handle(Works, Datas ++ [P]);
run({device, none} = Task, none) -> {suspend, Task};
run({device, Kept}, none) -> {send, Kept, {device, none}};
run({device, _}, P) -> {hold, {device, P}}.

handle([#packet{index = 4} = Work | Works], Datas) -> {send, Work, {handler, Works, Datas}};
handle([#packet{index = I, letters = Letters} = Work | Works], [Data | Datas]) ->
    {send, Data#packet{index = element(I + 1, Letters)},
     {handler, [Work#packet{index = I + 1} | Works], Datas}};
handle(Works, Datas) -> {suspend, {handler, Works, Datas}}.

letter(26) -> 1;
letter(L) -> L + 1.

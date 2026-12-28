-module(main).
-export([main/1]).

-define(SIZE, 64).
-define(CYCLE, 95).

main([Host, Port, Count | _]) ->
    Rounds = list_to_integer(Count),
    Pattern = << <<(32 + J rem ?CYCLE)>> || J <- lists:seq(0, ?CYCLE + ?SIZE - 1) >>,
    {ok, Socket} = gen_tcp:connect(Host, list_to_integer(Port),
                                   [binary, {active, false}, {packet, raw}, {nodelay, true}]),
    {Bytes, Sum} = rounds(0, Rounds, Socket, Pattern, 0, 0),
    ok = gen_tcp:close(Socket),
    io:format("rounds ~b bytes ~b sum ~b~n", [Rounds, Bytes, Sum]),
    halt();
main(_) ->
    io:format("main HOST PORT ROUNDS~n"),
    halt(1).

rounds(Rounds, Rounds, _, _, Bytes, Sum) ->
    {Bytes, Sum};
rounds(I, Rounds, Socket, Pattern, Bytes, Sum) ->
    ok = gen_tcp:send(Socket, binary:part(Pattern, I rem ?CYCLE, ?SIZE)),
    {ok, Reply} = gen_tcp:recv(Socket, ?SIZE),
    rounds(I + 1, Rounds, Socket, Pattern, Bytes + byte_size(Reply), Sum + binary:at(Reply, I rem ?SIZE)).

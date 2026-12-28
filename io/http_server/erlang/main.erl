-module(main).
-export([main/1]).

-define(GREETING, <<"Hello, World!">>).

main([Port | _]) ->
    {ok, Listener} = gen_tcp:listen(list_to_integer(Port),
                                    [binary, {ip, {127, 0, 0, 1}}, {active, false}, {packet, http_bin},
                                     {nodelay, true}, {reuseaddr, true}, {backlog, 128}]),
    accept(Listener, {0, 0, 0});
main(_) ->
    io:format("main PORT~n"),
    halt(1).

accept(Listener, Tally) ->
    {ok, Socket} = gen_tcp:accept(Listener),
    Tally1 = serve(Socket, Tally),
    gen_tcp:close(Socket),
    accept(Listener, Tally1).

serve(Socket, Tally) ->
    case gen_tcp:recv(Socket, 0) of
        {ok, {http_request, 'GET', {abs_path, Target}, {1, 1}}} ->
            case headers(Socket, false) of
                error -> Tally;
                Close ->
                    Tally1 = answer(Socket, Target, Tally),
                    case Close of
                        true -> Tally1;
                        false -> serve(Socket, Tally1)
                    end
            end;
        _ -> Tally
    end.

headers(Socket, Close) ->
    case gen_tcp:recv(Socket, 0) of
        {ok, http_eoh} -> Close;
        {ok, {http_header, _, 'Connection', _, Value}} ->
            headers(Socket, Close orelse string:lowercase(Value) =:= <<"close">>);
        {ok, {http_header, _, _, _, _}} -> headers(Socket, Close);
        _ -> error
    end.

answer(Socket, <<"/plaintext">>, {Plaintext, Json, Bytes}) ->
    respond(Socket, <<"200 OK">>, <<"text/plain">>, ?GREETING),
    {Plaintext + 1, Json, Bytes + byte_size(?GREETING)};
answer(Socket, <<"/json/", Id/binary>>, {Plaintext, Json, Bytes}) ->
    Body = iolist_to_binary(json:encode(#{id => binary_to_integer(Id), message => ?GREETING})),
    respond(Socket, <<"200 OK">>, <<"application/json">>, Body),
    {Plaintext, Json + 1, Bytes + byte_size(Body)};
answer(_, <<"/quit">>, {Plaintext, Json, Bytes}) ->
    io:format("plaintext ~b json ~b bytes ~b~n", [Plaintext, Json, Bytes]),
    halt();
answer(Socket, _, Tally) ->
    respond(Socket, <<"404 Not Found">>, <<"text/plain">>, <<"not found">>),
    Tally.

respond(Socket, Status, Type, Body) ->
    ok = gen_tcp:send(Socket, [<<"HTTP/1.1 ">>, Status, <<"\r\nContent-Type: ">>, Type,
                               <<"\r\nContent-Length: ">>, integer_to_binary(byte_size(Body)),
                               <<"\r\n\r\n">>, Body]).

%% bigfile: read IN whole (file:read_file, one binary), sum its bytes and
%% count newlines (binary pattern matching, a byte at a time), write it to
%% OUT (file:write_file), read OUT back and compare, remove OUT.
-module(main).
-export([main/1]).

scan(<<B, Rest/binary>>, Sum, Nl) when B =:= $\n -> scan(Rest, Sum + B, Nl + 1);
scan(<<B, Rest/binary>>, Sum, Nl) -> scan(Rest, Sum + B, Nl);
scan(<<>>, Sum, Nl) -> {Sum, Nl}.

main([In, Out | _]) ->
    case file:read_file(In) of
        {ok, S} ->
            {Sum, Nl} = scan(S, 0, 0),
            Ok = file:write_file(Out, S),
            Back = file:read_file(Out),
            file:delete(Out),
            case Ok of
                ok ->
                    Copy = case Back of
                               {ok, S} -> "ok";
                               {ok, _} -> "differs";
                               _ -> "unread"
                           end,
                    io:format("bytes ~b lines ~b sum ~b copy ~s~n", [byte_size(S), Nl, Sum, Copy]);
                _ -> io:format("cannot write ~s~n", [Out])
            end;
        _ -> io:format("cannot read ~s~n", [In])
    end,
    halt();
main(_) ->
    io:format("main IN OUT~n"),
    halt(1).

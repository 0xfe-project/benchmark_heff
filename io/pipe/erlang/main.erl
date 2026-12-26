%% pipe: stdin to stdout, a line at a time: each line as "N\tLINE\n", N its
%% number from 1, LINE with a-z made A-Z.  Standard input is opened as a
%% raw, read-ahead file (/dev/stdin, the BEAM started with -noinput so
%% that its own io server leaves fd 0 alone) and read with file:read_line;
%% the output lines are gathered into an iolist written with io:put_chars
%% about every 64 KiB.  (Reading through standard_io instead, the io server,
%% is far slower: io:get_line takes minutes, file:read(standard_io, 64 KiB)
%% about 6 s for these 64 MiB.)
-module(main).
-export([main/0, main/1]).

-define(CHUNK, 65536).

upper(Line) -> << <<(if C >= $a, C =< $z -> C - 32; true -> C end)>> || <<C>> <= Line >>.

loop(In, No, Out, Size) ->
    case file:read_line(In) of
        eof ->
            io:put_chars(lists:reverse(Out));
        {ok, Line0} ->
            Line = case binary:last(Line0) of
                       $\n -> binary:part(Line0, 0, byte_size(Line0) - 1);
                       _ -> Line0
                   end,
            Piece = [integer_to_binary(No), $\t, upper(Line), $\n],
            Size1 = Size + byte_size(Line) + 8,
            case Size1 >= ?CHUNK of
                true ->
                    io:put_chars(lists:reverse(Out, [Piece])),
                    loop(In, No + 1, [], 0);
                false ->
                    loop(In, No + 1, [Piece | Out], Size1)
            end
    end.

main() -> main([]).
main(_) ->
    {ok, In} = file:open("/dev/stdin", [read, raw, binary, {read_ahead, 65536}]),
    ok = io:setopts(standard_io, [binary]),
    loop(In, 1, [], 0),
    halt().

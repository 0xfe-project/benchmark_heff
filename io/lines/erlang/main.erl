%% lines: wc and grep at once, a line at a time (file:read_line on a raw,
%% read-ahead file): each line's words (runs of bytes other than space and
%% tab, by binary pattern matching), and whether "heff" is in it
%% (binary:match).
-module(main).
-export([main/1]).

words(<<C, Rest/binary>>, _, W) when C =:= $\s; C =:= $\t -> words(Rest, false, W);
words(<<_, Rest/binary>>, true, W) -> words(Rest, true, W);
words(<<_, Rest/binary>>, false, W) -> words(Rest, true, W + 1);
words(<<>>, _, W) -> W.

loop(F, Pat, Lines, Words, Bytes, Matches) ->
    case file:read_line(F) of
        {ok, Line0} ->
            N = byte_size(Line0),
            {Line, Lines1} = case binary:last(Line0) of
                                 $\n -> {binary:part(Line0, 0, N - 1), Lines + 1};
                                 _ -> {Line0, Lines}
                             end,
            Matches1 = case binary:match(Line, Pat) of
                           nomatch -> Matches;
                           _ -> Matches + 1
                       end,
            loop(F, Pat, Lines1, words(Line, false, Words), Bytes + N, Matches1);
        eof ->
            {Lines, Words, Bytes, Matches}
    end.

main([Path | _]) ->
    case file:open(Path, [read, raw, binary, {read_ahead, 65536}]) of
        {ok, F} ->
            {L, W, B, M} = loop(F, binary:compile_pattern(<<"heff">>), 0, 0, 0, 0),
            file:close(F),
            io:format("lines ~b words ~b bytes ~b match ~b~n", [L, W, B, M]);
        _ -> io:format("cannot read ~s~n", [Path])
    end,
    halt();
main(_) ->
    io:format("main FILE~n"),
    halt(1).

%% str_runes: the input read as one binary and walked by the BEAM's own
%% UTF-8 binary matching (<<C/utf8, Rest/binary>>), PASSES times.
-module(main).
-export([main/0, main/1]).

-define(PASSES, 8).

main() -> main([]).

walk(<<C/utf8, R/binary>>, N, K, Sum) when C >= 128 -> walk(R, N + 1, K + 1, Sum + C);
walk(<<_/utf8, R/binary>>, N, K, Sum) -> walk(R, N + 1, K, Sum);
walk(<<>>, N, K, Sum) -> {N, K, Sum}.

passes(0, _, Acc) -> Acc;
passes(P, S, {N, K, Sum}) -> passes(P - 1, S, walk(S, N, K, Sum)).

main(_) ->
    case file:read_file("input.txt") of
        {ok, S} ->
            {N, K, Sum} = passes(?PASSES, S, {0, 0, 0}),
            io:format("runes ~b~nnonascii ~b~ncpsum ~b~n", [N, K, Sum]);
        _ ->
            io:put_chars("no input.txt\n")
    end,
    halt().

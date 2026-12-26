%% str_words: the input as one binary, words split at ' ' and '\n'
%% (binary:match with a compiled pattern, each word a sub-binary), counted
%% in a map, keys sorted (lists:sort: bytewise on binaries).
-module(main).
-export([main/0, main/1]).

main() -> main([]).

scan(S, Pat, Words, Counts) ->
    case binary:match(S, Pat) of
        nomatch -> count(S, Words, Counts);
        {P, 1} ->
            <<W:P/binary, _, Rest/binary>> = S,
            {Words1, Counts1} = count(W, Words, Counts),
            scan(Rest, Pat, Words1, Counts1)
    end.

count(<<>>, Words, Counts) -> {Words, Counts};
count(W, Words, Counts) ->
    {Words + 1, case Counts of #{W := C} -> Counts#{W := C + 1}; #{} -> Counts#{W => 1} end}.

main(_) ->
    case file:read_file("input.txt") of
        {ok, S} ->
            {Words, Counts} = scan(S, binary:compile_pattern([<<" ">>, <<"\n">>]), 0, #{}),
            Keys = lists:sort(maps:to_list(Counts)),
            {_, Best, Sum} = lists:foldl(fun({_, C}, {J, B, Su}) -> {J + 1, max(B, C), (Su + (J + 1) * C) rem 1000000007} end,
                                         {0, 0, 0}, Keys),
            io:format("words ~b~ndistinct ~b~nmax ~b~ncheck ~b~n", [Words, length(Keys), Best, Sum]);
        _ ->
            io:put_chars("no input.txt\n")
    end,
    halt().

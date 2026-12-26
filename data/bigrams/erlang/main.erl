%% bigrams: the input as one binary, split into lines and each line into
%% words at " " (binary:split, [global]; each word a sub-binary); each word
%% and each pair of consecutive words on a line (a key <<A/binary, " ",
%% B/binary>>) counted in a map; the bigram keys sorted (lists:sort:
%% bytewise on binaries).
-module(main).
-export([main/0, main/1]).

main() -> main([]).

bump(K, M) -> maps:update_with(K, fun(C) -> C + 1 end, 1, M).

%% the words of a line, counted, and their pairs
line(Ws, {N1, N2, C1, C2}) ->
    C1b = lists:foldl(fun bump/2, C1, Ws),
    {N2b, C2b} = pairs(Ws, N2, C2),
    {N1 + length(Ws), N2b, C1b, C2b}.

pairs([A | [B | _] = Rest], N, C) -> pairs(Rest, N + 1, bump(<<A/binary, " ", B/binary>>, C));
pairs(_, N, C) -> {N, C}.

%% the most frequent key, the smallest of those tied
top(M) ->
    maps:fold(fun(K, N, {BK, BN}) ->
                      if N > BN; N =:= BN, K < BK -> {K, N}; true -> {BK, BN} end
              end, {<<>>, 0}, M).

main(_) ->
    case file:read_file("input.txt") of
        {ok, S} ->
            Lines = [L || L <- binary:split(S, <<"\n">>, [global]), L =/= <<>>],
            {Words, Bigrams, C1, C2} =
                lists:foldl(fun(L, Acc) -> line(binary:split(L, <<" ">>, [global]), Acc) end,
                            {0, 0, #{}, #{}}, Lines),
            Keys = lists:sort(maps:keys(C2)),
            {_, Check} = lists:foldl(fun(K, {R, Sum}) -> {R + 1, (Sum + R * maps:get(K, C2)) rem 1000000007} end,
                                     {1, 0}, Keys),
            {TW, TN} = top(C1),
            {TB, TBN} = top(C2),
            io:format("words ~b~nbigrams ~b~ndistinct_words ~b~ndistinct_bigrams ~b~n",
                      [Words, Bigrams, map_size(C1), map_size(C2)]),
            io:format("top_word ~s ~b~ntop_bigram ~s ~b~ncheck ~b~n", [TW, TN, TB, TBN, Check]);
        _ ->
            io:put_chars("no input.txt\n")
    end,
    halt().

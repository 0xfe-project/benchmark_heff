%% knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
%% the >THREE sequence (upper-cased, one binary) and its k-mers (matched out
%% as sub-binaries) counted in an ETS set table, OTP's mutable hash table,
%% by ets:update_counter, for k = 1, 2, 3, 4, 6, 12, 18; prints the 1-mers
%% and 2-mers by count (then by name) and the counts of five sequences.
%% (Counts, not the game's percentages: no float to round.)
-module(main).
-export([main/0, main/1]).

main() -> main([]).

%% a fresh table of the k-mer counts of Seq
count(Seq, K) ->
    T = ets:new(kmers, [set]),
    count(Seq, K, byte_size(Seq) - K, 0, T),
    T.

count(_, _, Last, I, _) when I > Last -> ok;
count(Seq, K, Last, I, T) ->
    <<_:I/binary, W:K/binary, _/binary>> = Seq,
    ets:update_counter(T, W, 1, {W, 0}),
    count(Seq, K, Last, I + 1, T).

upper(C) when C >= $a, C =< $z -> C - 32;
upper(C) -> C.

main(_) ->
    case file:read_file("input.txt") of
        {ok, Text} ->
            {Start, _} = binary:match(Text, <<">THREE">>),
            <<_:Start/binary, After/binary>> = Text,
            [_, Rest] = binary:split(After, <<"\n">>),
            [Body | _] = binary:split(Rest, <<">">>),
            Seq = << <<(upper(C))>> || <<C>> <= Body, C =/= $\n >>,
            lists:foreach(
                fun(K) ->
                    T = count(Seq, K),
                    Sorted = lists:sort(fun({A, X}, {B, Y}) -> X > Y orelse (X =:= Y andalso A =< B) end,
                                        ets:tab2list(T)),
                    ets:delete(T),
                    io:put_chars([[Name, $\s, integer_to_binary(C), $\n] || {Name, C} <- Sorted]),
                    io:put_chars("\n")
                end, [1, 2]),
            lists:foreach(
                fun(S) ->
                    T = count(Seq, byte_size(S)),
                    C = case ets:lookup(T, S) of [{_, N}] -> N; [] -> 0 end,
                    ets:delete(T),
                    io:format("~b\t~s~n", [C, S])
                end, [<<"GGT">>, <<"GGTA">>, <<"GGTATT">>, <<"GGTATTTTAATT">>, <<"GGTATTTTAATTTATAGT">>]);
        _ ->
            io:put_chars("no input.txt\n")
    end,
    halt().

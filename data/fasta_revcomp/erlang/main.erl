%% fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
%% ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
%% against cumulative probabilities, lines of 60, appended a byte at a time
%% to a binary), then its reverse-complement (each record's sequence
%% reversed and complemented, lines of 60); prints each text's length and
%% Adler-32 (erlang:adler32/1).
-module(main).
-export([main/0, main/1]).

-define(N, 1000000).
-define(ALU, <<"GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA">>).

main() -> main([]).

iub() -> [{$a, 0.27}, {$c, 0.12}, {$g, 0.12}, {$t, 0.27}, {$B, 0.02}, {$D, 0.02}, {$H, 0.02}, {$K, 0.02},
          {$M, 0.02}, {$N, 0.02}, {$R, 0.02}, {$S, 0.02}, {$V, 0.02}, {$W, 0.02}, {$Y, 0.02}].
homo() -> [{$a, 0.3029549426680}, {$c, 0.1979883004921}, {$g, 0.1975473066391}, {$t, 0.3015094502008}].

%% the ALU repeated, `count` bytes, lines of 60
repeat(B, Header, Src, Count) -> repeat_lines(<<B/binary, Header/binary>>, Src, byte_size(Src), 0, Count).

repeat_lines(B, _, _, I, Count) when I >= Count -> B;
repeat_lines(B, Src, Len, I, Count) ->
    E = min(I + 60, Count),
    repeat_lines(<<(repeat_line(B, Src, Len, I, E))/binary, $\n>>, Src, Len, E, Count).

repeat_line(B, _, _, E, E) -> B;
repeat_line(B, Src, Len, I, E) -> repeat_line(<<B/binary, (binary:at(Src, I rem Len))>>, Src, Len, I + 1, E).

%% the LCG: {Float, NewLast}
random(Last) ->
    L = (Last * 3877 + 29573) rem 139968,
    {L / 139968.0, L}.

randomly({B, Last}, Header, Table, Count) ->
    {_, Cum} = lists:foldl(fun({C, P}, {S, Acc}) -> {S + P, [{C, S + P} | Acc]} end, {0.0, []}, Table),
    rand_lines(<<B/binary, Header/binary>>, Last, lists:reverse(Cum), 0, Count).

rand_lines(B, Last, _, I, Count) when I >= Count -> {B, Last};
rand_lines(B, Last, Cum, I, Count) ->
    E = min(I + 60, Count),
    {B1, Last1} = rand_line(B, Last, Cum, I, E),
    rand_lines(<<B1/binary, $\n>>, Last1, Cum, E, Count).

rand_line(B, Last, _, E, E) -> {B, Last};
rand_line(B, Last, Cum, I, E) ->
    {R, Last1} = random(Last),
    rand_line(<<B/binary, (pick(R, Cum))>>, Last1, Cum, I + 1, E).

pick(_, [{C, _}]) -> C;
pick(R, [{C, P} | _]) when R < P -> C;
pick(R, [_ | T]) -> pick(R, T).

comp_table() ->
    Base = list_to_tuple(lists:seq(0, 255)),
    Pairs = lists:zip("ACBDGHKMNSRUTWVYacbdghkmnsrutwvy", "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR"),
    lists:foldl(fun({F, T}, Acc) -> setelement(F + 1, Acc, T) end, Base, Pairs).

revcomp(S) -> revcomp(S, comp_table(), <<>>).

revcomp(<<>>, _, O) -> O;
revcomp(S, Comp, O) ->
    [Header, Rest] = binary:split(S, <<"\n">>),
    {Lines, Rest1} = seq_lines(Rest, []),
    Seq = iolist_to_binary(Lines),
    O1 = rev_lines(<<O/binary, Header/binary, $\n>>, Seq, Comp, byte_size(Seq)),
    revcomp(Rest1, Comp, O1).

%% the sequence lines of one record, up to the next '>' or the end
seq_lines(<<>>, Acc) -> {lists:reverse(Acc), <<>>};
seq_lines(<<$>, _/binary>> = S, Acc) -> {lists:reverse(Acc), S};
seq_lines(S, Acc) ->
    [Line, Rest] = binary:split(S, <<"\n">>),
    seq_lines(Rest, [Line | Acc]).

rev_lines(O, _, _, 0) -> O;
rev_lines(O, Seq, Comp, K) ->
    E = max(K - 60, 0),
    rev_lines(<<(rev_line(O, Seq, Comp, K, E))/binary, $\n>>, Seq, Comp, E).

rev_line(O, _, _, E, E) -> O;
rev_line(O, Seq, Comp, K, E) ->
    K1 = K - 1,
    <<_:K1/binary, C, _/binary>> = Seq,
    rev_line(<<O/binary, (element(C + 1, Comp))>>, Seq, Comp, K1, E).

main(_) ->
    B1 = repeat(<<>>, <<">ONE Homo sapiens alu\n">>, ?ALU, 2 * ?N),
    S2 = randomly({B1, 42}, <<">TWO IUB ambiguity codes\n">>, iub(), 3 * ?N),
    {F, _} = randomly(S2, <<">THREE Homo sapiens frequency\n">>, homo(), 5 * ?N),
    R = revcomp(F),
    io:format("fasta ~b ~b~nrevcomp ~b ~b~n", [byte_size(F), erlang:adler32(F), byte_size(R), erlang:adler32(R)]),
    halt().

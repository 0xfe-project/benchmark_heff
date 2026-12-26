%% regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
%% headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
%% matches counted, then the five IUB substitutions made one after another;
%% prints the counts and the three lengths.  OTP's re module (PCRE),
%% patterns compiled once, on binaries.
-module(main).
-export([main/0, main/1]).

main() -> main([]).

variants() ->
    ["agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t",
     "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct",
     "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct"].

subst() ->
    [{"tHa[Nt]", "<4>"}, {"aND|caN|Ha[DS]|WaS", "<3>"}, {"a[NSt]|BY", "<2>"}, {"<[^>]*>", "|"},
     {"\\|[^|][^|]*\\|", "-"}].

replace(S, Pat, Rep) ->
    {ok, Re} = re:compile(Pat),
    re:replace(S, Re, Rep, [global, {return, binary}]).

count(S, Pat) ->
    {ok, Re} = re:compile(Pat),
    case re:run(S, Re, [global, {capture, first, index}]) of
        {match, Ms} -> length(Ms);
        nomatch -> 0
    end.

main(_) ->
    case file:read_file("input.txt") of
        {ok, Text} ->
            Seq = replace(Text, ">[^\n]*\n|\n", ""),
            io:put_chars([io_lib:format("~s ~b~n", [V, count(Seq, V)]) || V <- variants()]),
            S = lists:foldl(fun({P, R}, Acc) -> replace(Acc, P, R) end, Seq, subst()),
            io:format("~n~b~n~b~n~b~n", [byte_size(Text), byte_size(Seq), byte_size(S)]);
        _ ->
            io:put_chars("no input.txt\n")
    end,
    halt().

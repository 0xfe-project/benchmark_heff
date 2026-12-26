%% graphemes: the input as one UTF-8 binary, split into lines and words
%% (binary:split), each word into grapheme clusters by string:to_graphemes/1
%% (UAX #29 extended clusters); each cluster (a code point or a list of
%% them) counted in a map keyed by it; each word reversed by clusters
%% (lists:reverse), the reversed text made a binary by
%% unicode:characters_to_binary and hashed code point by code point:
%% h = (h * 31 + cp) mod 1000000007.
-module(main).
-export([main/0, main/1]).

-define(P, 1000000007).

main() -> main([]).

size_of(C) when is_integer(C) -> 1;
size_of(C) -> length(C).

word(W, {Words, Gs, Ss, Counts}) ->
    G = string:to_graphemes(W),
    Counts1 = lists:foldl(fun(C, M) -> maps:update_with(C, fun(N) -> N + 1 end, 1, M) end, Counts, G),
    {lists:reverse(G), {Words + 1, Gs + length(G), Ss + lists:sum([size_of(C) || C <- G]), Counts1}}.

line(L, {Acc, Rev}) ->
    {RevWords, Acc1} = lists:mapfoldl(fun word/2, Acc, binary:split(L, <<" ">>, [global])),
    {Acc1, [[lists:join($\s, RevWords), $\n] | Rev]}.

hash(<<C/utf8, Rest/binary>>, H) -> hash(Rest, (H * 31 + C) rem ?P);
hash(<<>>, H) -> H.

main(_) ->
    case file:read_file("input.txt") of
        {ok, S} ->
            Lines = binary:split(S, <<"\n">>, [global, trim]),
            {{Words, Gs, Ss, Counts}, RevLines} = lists:foldl(fun line/2, {{0, 0, 0, #{}}, []}, Lines),
            Reversed = unicode:characters_to_binary(lists:reverse(RevLines)),
            io:format("lines ~b~nwords ~b~ngraphemes ~b~nscalars ~b~ndistinct ~b~nmaxcount ~b~nhash ~b~n",
                      [length(Lines), Words, Gs, Ss, map_size(Counts), lists:max(maps:values(Counts)),
                       hash(Reversed, 0)]);
        _ ->
            io:put_chars("no input.txt\n")
    end,
    halt().

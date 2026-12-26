%% str_concat: s a binary appended to (<<S/binary, ...>>, which the BEAM
%% grows in place); the fields sub-binaries cut by binary:split at commas,
%% consed (last first); t joined with ';' as an iolist made one binary.
-module(main).
-export([main/0, main/1]).

-define(N, 10000000).

main() -> main([]).

build(?N, B) -> B;
build(I, B) -> build(I + 1, <<B/binary, (integer_to_binary((I * 7919) rem 1000003))/binary, $,>>).

%% the fields last first, and the hash
fields([], Acc, H) -> {Acc, H};
fields([<<>>], Acc, H) -> {Acc, H};
fields([<<C, _/binary>> = F | T], Acc, H) ->
    fields(T, [F | Acc], (H * 31 + byte_size(F) + C) rem 1000000007).

sample(T, I, S) when I >= byte_size(T) -> S;
sample(T, I, S) -> sample(T, I + 1000, S + binary:at(T, I)).

main(_) ->
    S = build(0, <<>>),
    {Fields, H} = fields(binary:split(S, <<",">>, [global]), [], 0),
    T = iolist_to_binary(lists:join(<<";">>, Fields)),
    io:format("len_s ~b~nfields ~b~nhash ~b~nlen_t ~b~nsample ~b~n",
              [byte_size(S), length(Fields), H, byte_size(T), sample(T, 0, 0)]),
    halt().

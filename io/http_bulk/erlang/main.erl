%% http_bulk: M GETs of BASE/blob/SIZE, one after another, by inets' httpc
%% (kept alive), each body read whole into a binary: the bodies' bytes
%% added up, and of each its first, middle and last byte.
%% main BASE M SIZE
-module(main).
-export([main/1]).

sample(<<>>) -> 0;
sample(B) -> N = byte_size(B), binary:at(B, 0) + binary:at(B, N div 2) + binary:at(B, N - 1).

main([Base, MS, Size | _]) ->
    M = list_to_integer(MS),
    Url = Base ++ "/blob/" ++ Size,
    ok = inets:start(),
    {Bytes, Sample} =
        lists:foldl(fun(_, {Bs, Ss}) ->
                            {ok, {{_, 200, _}, _, B}} = httpc:request(get, {Url, []}, [], [{body_format, binary}]),
                            {Bs + byte_size(B), Ss + sample(B)}
                    end, {0, 0}, lists:seq(1, M)),
    io:format("requests ~b bytes ~b sample ~b~n", [M, Bytes, Sample]),
    halt();
main(_) ->
    io:format("main BASE M SIZE~n"),
    halt(1).

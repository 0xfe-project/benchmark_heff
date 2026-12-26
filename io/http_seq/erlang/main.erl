%% http_seq: N GETs of BASE/item/I, one after another, by inets' httpc
%% (its connection kept alive and reused), each body a binary: the bodies'
%% bytes added up.  main BASE N
-module(main).
-export([main/1]).

fetch(Url) ->
    {ok, {{_, 200, _}, _, Body}} = httpc:request(get, {Url, []}, [], [{body_format, binary}]),
    Body.

main([Base, NS | _]) ->
    N = list_to_integer(NS),
    ok = inets:start(),
    Bytes = lists:sum([byte_size(fetch(Base ++ "/item/" ++ integer_to_list(I))) || I <- lists:seq(0, N - 1)]),
    io:format("requests ~b bytes ~b~n", [N, Bytes]),
    halt();
main(_) ->
    io:format("main BASE N~n"),
    halt(1).

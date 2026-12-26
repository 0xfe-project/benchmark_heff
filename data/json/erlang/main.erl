%% json: input.json parsed by OTP 27's json:decode/1 into a tree (maps,
%% lists, integers, floats, binaries, true/false/null), the tree walked (how
%% many objects, arrays, numbers and their sum, strings and their bytes,
%% booleans and nulls), then written back minified by json:encode/1 (as
%% iodata; map keys in the map's order: the same length), whose length is
%% printed.
-module(main).
-export([main/0, main/1]).

main() -> main([]).

%% the tally: {Objects, Arrays, Numbers, Sum, Strings, Bytes, Bools, Nulls}
walk(null, {O, A, N, S, St, B, Bo, Nu}) -> {O, A, N, S, St, B, Bo, Nu + 1};
walk(V, {O, A, N, S, St, B, Bo, Nu}) when is_boolean(V) -> {O, A, N, S, St, B, Bo + 1, Nu};
walk(V, {O, A, N, S, St, B, Bo, Nu}) when is_integer(V) -> {O, A, N + 1, S + V, St, B, Bo, Nu};
walk(V, {O, A, N, S, St, B, Bo, Nu}) when is_float(V) -> {O, A, N + 1, S + trunc(V), St, B, Bo, Nu};
walk(V, {O, A, N, S, St, B, Bo, Nu}) when is_binary(V) -> {O, A, N, S, St + 1, B + byte_size(V), Bo, Nu};
walk(V, {O, A, N, S, St, B, Bo, Nu}) when is_list(V) -> lists:foldl(fun walk/2, {O, A + 1, N, S, St, B, Bo, Nu}, V);
walk(V, {O, A, N, S, St, B, Bo, Nu}) when is_map(V) ->
    maps:fold(fun(_, X, T) -> walk(X, T) end, {O + 1, A, N, S, St, B, Bo, Nu}, V).

main(_) ->
    case file:read_file("input.json") of
        {ok, Text} ->
            Root = json:decode(Text),
            {O, A, N, S, St, B, Bo, Nu} = walk(Root, {0, 0, 0, 0, 0, 0, 0, 0}),
            Out = json:encode(Root),
            io:format("objects ~b arrays ~b numbers ~b sum ~b strings ~b bytes ~b bools ~b nulls ~b~nlength ~b~n",
                      [O, A, N, S, St, B, Bo, Nu, iolist_size(Out)]);
        _ ->
            io:put_chars("no input.json\n")
    end,
    halt().

%% smallfiles: N small files made in DIR (file i: "file i\n", i rem 50 + 1
%% times), the directory listed (sorted), each read back, each removed,
%% and DIR removed.  `main DIR N`.  The file module: make_dir, write_file,
%% list_dir, read_file, delete, del_dir.
-module(main).
-export([main/1]).

main([Dir, NS | _]) ->
    N = list_to_integer(NS),
    file:make_dir(Dir),
    Written = length([ok || I <- lists:seq(0, N - 1),
                            file:write_file(filename:join(Dir, "f" ++ integer_to_list(I) ++ ".txt"),
                                            lists:duplicate(I rem 50 + 1, ["file ", integer_to_list(I), "\n"]))
                                =:= ok]),
    {ok, Names0} = file:list_dir(Dir),
    Names = lists:sort(Names0),
    Bytes = lists:sum([case file:read_file(filename:join(Dir, Name)) of
                           {ok, B} -> byte_size(B);
                           _ -> 0
                       end || Name <- Names]),
    Removed = length([ok || Name <- Names, file:delete(filename:join(Dir, Name)) =:= ok]),
    file:del_dir(Dir),
    io:format("files ~b listed ~b bytes ~b removed ~b~n", [Written, length(Names), Bytes, Removed]),
    halt();
main(_) ->
    io:format("main DIR N~n"),
    halt(1).

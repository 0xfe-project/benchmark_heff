%% startup: hello world: what starting the program (here the BEAM, booted
%% by erl -noshell) and printing a line cost.
-module(main).
-export([main/0, main/1]).

main() -> main([]).
main(_) ->
    io:put_chars("hello, world\n"),
    halt().

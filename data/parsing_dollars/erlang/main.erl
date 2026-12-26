%% parsing_dollars: a parser of lines of '$'s reading characters made on
%% demand by a feeder, its state {I, J} passed along (for I in 1..N, a
%% '\n' then I '$'s, then one more '\n'); each line's count added to an
%% accumulator passed along; read gives stop, which ends the parse.
-module(main).
-export([main/0, main/1]).

-define(N, 30000).

main() -> main([]).

main(_Args) ->
    io:format("~b~n", [parse(0, {0, 0}, 0)]),
    halt().

%% read: {Char, Feeder} or stop
read({I, _}) when I > ?N -> stop;
read({I, 0}) -> {$\n, {I + 1, I + 1}};
read({I, J}) -> {$$, {I, J - 1}}.

emit(A, Sum) -> Sum + A.

parse(A, Feeder, Sum) ->
    case read(Feeder) of
        {$$, F2} -> parse(A + 1, F2, Sum);
        {$\n, F2} -> parse(0, F2, emit(A, Sum));
        _ -> Sum
    end.

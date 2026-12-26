%% dynarray: the standard library's array module (a functional,
%% automatically growing tree of tuples), pushed by array:set at its size
%% (no presizing), popped by array:get then array:resize; threaded
%% through tail-recursive loops.
-module(main).
-export([main/0, main/1]).

-define(N, 20000000).

push(I, A) when I < ?N -> push(I + 1, array:set(I, I * 2654435761 rem 1000003, A));
push(_, A) -> A.

prefix(I, Prev, A) ->
    case I < array:size(A) of
        true ->
            V = (array:get(I, A) + Prev) rem 1000003,
            prefix(I + 1, V, array:set(I, V, A));
        false -> A
    end.

reads(I, X, Sum, A) when I < ?N ->
    X1 = X * 48271 rem 2147483647,
    reads(I + 1, X1, Sum + array:get(X1 rem array:size(A), A), A);
reads(_, _, Sum, _) -> Sum.

pop(Sum, A) ->
    Len = array:size(A),
    case Len > ?N div 2 of
        true -> pop(Sum + array:get(Len - 1, A), array:resize(Len - 1, A));
        false -> {Sum, A}
    end.

main() -> main([]).

main(_) ->
    A1 = push(0, array:new()),
    A2 = prefix(1, array:get(0, A1), A1),
    Reads = reads(0, 7, 0, A2),
    {Popped, A3} = pop(0, A2),
    Len = array:size(A3),
    io:format("len ~b~nreads ~b~npopped ~b~nlast ~b~n",
              [Len, Reads, Popped, array:get(Len - 1, A3)]),
    halt().

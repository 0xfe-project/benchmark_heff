%% fannkuch: the benchmarks game's fannkuch-redux, sequential: every
%% permutation of 0..N-1 (in the game's order), each one's flips (the
%% prefix up to the first element reversed until it is 0) counted; the
%% checksum (flips added for even permutations, subtracted for odd) and the
%% most flips. The permutations are lists (a flip is lists:split plus
%% lists:reverse/2, the next permutation a rotation of a prefix); the
%% counters are a tuple updated with setelement.
-module(main).
-export([main/0, main/1]).

-define(N, 10).

%% while r /= 1: count[r-1] = r, r--
fill(Count, 1) -> Count;
fill(Count, R) -> fill(setelement(R, Count, R), R - 1).

flips([0 | _], F) -> F;
flips(P = [K | _], F) ->
    {Pre, Post} = lists:split(K + 1, P),
    flips(lists:reverse(Pre, Post), F + 1).

%% the first R+1 elements rotated left by one
rotate([H | T], R) ->
    {A, B} = lists:split(R, T),
    A ++ [H | B].

loop(Perm1, Count, R, MaxF, Check, PermCount) ->
    Count1 = fill(Count, R),
    F = flips(Perm1, 0),
    Check1 = case PermCount rem 2 of 0 -> Check + F; 1 -> Check - F end,
    next(Perm1, Count1, 1, max(MaxF, F), Check1, PermCount).

next(_, _, ?N, MaxF, Check, _) ->
    io:format("~b~nPfannkuchen(~b) = ~b~n", [Check, ?N, MaxF]);
next(Perm1, Count, R, MaxF, Check, PermCount) ->
    P1 = rotate(Perm1, R),
    C = element(R + 1, Count) - 1,
    Count1 = setelement(R + 1, Count, C),
    case C > 0 of
        true -> loop(P1, Count1, R, MaxF, Check, PermCount + 1);
        false -> next(P1, Count1, R + 1, MaxF, Check, PermCount)
    end.

main() -> main([]).
main(_) ->
    loop(lists:seq(0, ?N - 1), erlang:make_tuple(?N, 0), ?N, 0, 0, 0),
    halt().

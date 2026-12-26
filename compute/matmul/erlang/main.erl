%% matmul: C = A x B, N x N matrices of floats, the naive O(N^3) product,
%% the matrices lists of rows: B is transposed (a list of its columns) and
%% each C(i,j) is the dot product of row i of A and column j of B.
%% A(i,j) = (3i + 5j) rem 17 - 8, B(i,j) = (7i + 2j) rem 13 - 6: small
%% integers, so every sum is exact and any order of the additions gives the
%% same C.  Prints the sum of C and C(N/2, N/3).
-module(main).
-export([main/0, main/1]).

-define(N, 1000).

matrix(F) -> [[F(I, J) || J <- lists:seq(0, ?N - 1)] || I <- lists:seq(0, ?N - 1)].

transpose([[] | _]) -> [];
transpose(M) -> [[H || [H | _] <- M] | transpose([T || [_ | T] <- M])].

dot([], [], Acc) -> Acc;
dot([X | Xs], [Y | Ys], Acc) -> dot(Xs, Ys, Acc + X * Y).

main() -> main([]).
main(_) ->
    A = matrix(fun(I, J) -> float((3 * I + 5 * J) rem 17 - 8) end),
    B = matrix(fun(I, J) -> float((7 * I + 2 * J) rem 13 - 6) end),
    BT = transpose(B),
    C = [[dot(Row, Col, 0.0) || Col <- BT] || Row <- A],
    Sum = lists:foldl(fun(Row, S) -> lists:foldl(fun(X, S1) -> S1 + X end, S, Row) end, 0.0, C),
    Center = lists:nth(?N div 3 + 1, lists:nth(?N div 2 + 1, C)),
    io:format("sum ~b center ~b~n", [trunc(Sum), trunc(Center)]),
    halt().

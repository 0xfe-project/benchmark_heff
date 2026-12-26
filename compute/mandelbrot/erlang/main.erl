%% mandelbrot: the escape time of each point of a SIZE x SIZE grid over
%% [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
%% |z|^2 =< 4, on floats (doubles); prints the sum of the iteration counts.
-module(main).
-export([main/0, main/1]).

-define(SIZE, 1600).
-define(MAXITER, 200).

escape(Cr, Ci) -> escape(Cr, Ci, 0.0, 0.0, 0.0, 0.0, 0).

escape(Cr, Ci, Zr, Zi, Tr, Ti, I) when I < ?MAXITER, Tr + Ti =< 4.0 ->
    Zi1 = 2.0 * Zr * Zi + Ci,
    Zr1 = Tr - Ti + Cr,
    escape(Cr, Ci, Zr1, Zi1, Zr1 * Zr1, Zi1 * Zi1, I + 1);
escape(_, _, _, _, _, _, I) -> I.

cols(?SIZE, _, Acc) -> Acc;
cols(X, Ci, Acc) ->
    Cr = 2.0 * X / ?SIZE - 1.5,
    cols(X + 1, Ci, Acc + escape(Cr, Ci)).

rows(?SIZE, Acc) -> Acc;
rows(Y, Acc) ->
    Ci = 2.0 * Y / ?SIZE - 1.0,
    rows(Y + 1, cols(0, Ci, Acc)).

main() -> main([]).
main(_) ->
    io:format("~b~n", [rows(0, 0)]),
    halt().

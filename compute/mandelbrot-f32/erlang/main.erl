%% mandelbrot-f32: mandelbrot's escape times in single precision over a
%% SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER iterations;
%% prints the sum of the iteration counts.  The BEAM has only doubles: each
%% operation is done on doubles and rounded to single precision by a round
%% trip through a 32-bit float binary (<<X:32/float>>), which for +, -, *, /
%% gives exactly the single-precision result.
-module(main).
-export([main/0, main/1]).

-define(SIZE, 1600).
-define(MAXITER, 200).

-compile({inline, [r/1]}).
r(X) -> <<F:32/float>> = <<X:32/float>>, F.

escape(Cr, Ci) -> escape(Cr, Ci, 0.0, 0.0, 0.0, 0.0, 0).

escape(Cr, Ci, Zr, Zi, Tr, Ti, I) ->
    case I < ?MAXITER andalso r(Tr + Ti) =< 4.0 of
        true ->
            Zi1 = r(r(r(2.0 * Zr) * Zi) + Ci),
            Zr1 = r(r(Tr - Ti) + Cr),
            escape(Cr, Ci, Zr1, Zi1, r(Zr1 * Zr1), r(Zi1 * Zi1), I + 1);
        false -> I
    end.

coord(K, Off) -> r(r(2.0 * r(float(K)) / r(float(?SIZE))) - Off).

cols(?SIZE, _, Acc) -> Acc;
cols(X, Ci, Acc) -> cols(X + 1, Ci, Acc + escape(coord(X, 1.5), Ci)).

rows(?SIZE, Acc) -> Acc;
rows(Y, Acc) -> rows(Y + 1, cols(0, coord(Y, 1.0), Acc)).

main() -> main([]).
main(_) ->
    io:format("~b~n", [rows(0, 0)]),
    halt().

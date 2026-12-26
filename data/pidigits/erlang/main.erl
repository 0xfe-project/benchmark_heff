%% pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
%% unbounded spigot (Gibbons) on Erlang's own arbitrary-precision integers
%% (acc, den, num threaded through the loop); ten digits a line, then a
%% tab, ':' and how many so far.
-module(main).
-export([main/0, main/1]).

-define(N, 5000).

main() -> main([]).

%% {K, I, Acc, Den, Num, Line (reversed digits), Out (reversed lines)}
loop(_, ?N, _, _, _, _, Out) -> lists:reverse(Out);
loop(K0, I, Acc0, Den0, Num0, Line, Out) ->
    K = K0 + 1,
    K2 = K * 2 + 1,
    Acc = (Acc0 + (Num0 bsl 1)) * K2,
    Den = Den0 * K2,
    Num = Num0 * K,
    case Num > Acc of
        true -> loop(K, I, Acc, Den, Num, Line, Out);
        false ->
            T = Num * 3 + Acc,
            D = T div Den,
            R = T rem Den,
            case R + Num >= Den of
                true -> loop(K, I, Acc, Den, Num, Line, Out);
                false ->
                    I1 = I + 1,
                    Line1 = [$0 + D | Line],
                    {Line2, Out1} =
                        case I1 rem 10 =:= 0 orelse I1 =:= ?N of
                            true -> {[], [io_lib:format("~-10s\t:~b~n", [lists:reverse(Line1), I1]) | Out]};
                            false -> {Line1, Out}
                        end,
                    loop(K, I1, (Acc - Den * D) * 10, Den, Num * 10, Line2, Out1)
            end
    end.

main(_) ->
    io:put_chars(loop(0, 0, 0, 1, 1, [], [])),
    halt().

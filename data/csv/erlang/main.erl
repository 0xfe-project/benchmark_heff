%% csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
%% may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
%% scanner over the file as one binary (OTP has no CSV module): unquoted
%% fields are sub-binaries found with binary:match, quoted ones are matched
%% byte by byte into a fresh binary.  Per city (a map): rows, the sum of the
%% amounts (in cents), the sum of the quantities and the largest amount;
%% the cities in byte order.
-module(main).
-export([main/0, main/1]).

main() -> main([]).

%% one row: {Fields, Rest}
row(Bin, Pat) -> fields(Bin, Pat, []).

fields(<<$", R/binary>>, Pat, Acc) -> quoted(R, Pat, <<>>, Acc);
fields(Bin, Pat, Acc) ->
    case binary:match(Bin, Pat) of
        nomatch -> {lists:reverse([Bin | Acc]), <<>>};
        {P, 1} ->
            <<F:P/binary, Sep, Rest/binary>> = Bin,
            next(Sep, Rest, Pat, [F | Acc])
    end.

quoted(<<$", $", R/binary>>, Pat, F, Acc) -> quoted(R, Pat, <<F/binary, $">>, Acc);
quoted(<<$", R/binary>>, Pat, F, Acc) ->
    case R of
        <<Sep, Rest/binary>> -> next(Sep, Rest, Pat, [F | Acc]);
        <<>> -> {lists:reverse([F | Acc]), <<>>}
    end;
quoted(<<C, R/binary>>, Pat, F, Acc) -> quoted(R, Pat, <<F/binary, C>>, Acc).

next($,, Rest, Pat, Acc) -> fields(Rest, Pat, Acc);
next($\n, Rest, _Pat, Acc) -> {lists:reverse(Acc), Rest}.

number(B) -> number(B, 0).
number(<<$., R/binary>>, V) -> number(R, V);
number(<<C, R/binary>>, V) -> number(R, V * 10 + C - $0);
number(<<>>, V) -> V.

scan(<<>>, _Pat, Rows, Cities) -> {Rows, Cities};
scan(Bin, Pat, Rows, Cities) ->
    {[_Id, _Name, City, Amount, Qty | _], Rest} = row(Bin, Pat),
    Cents = number(Amount),
    Q = number(Qty),
    C = case Cities of
            #{City := {R0, C0, Q0, M0}} -> {R0 + 1, C0 + Cents, Q0 + Q, max(M0, Cents)};
            #{} -> {1, Cents, Q, Cents}
        end,
    scan(Rest, Pat, Rows + 1, Cities#{City => C}).

main(_) ->
    case file:read_file("input.csv") of
        {ok, S} ->
            Sep = binary:compile_pattern([<<",">>, <<"\n">>]),
            [_Header, Body] = binary:split(S, <<"\n">>),
            {Rows, Cities} = scan(Body, Sep, 0, #{}),
            io:format("rows ~b~n", [Rows]),
            io:put_chars([io_lib:format("~s ~b ~b ~b ~b~n", [K, R, C, Q, M])
                          || {K, {R, C, Q, M}} <- lists:sort(maps:to_list(Cities))]);
        _ ->
            io:put_chars("no input.csv\n")
    end,
    halt().

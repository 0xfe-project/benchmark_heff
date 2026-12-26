%% base64_sha256: input.bin (32 MiB) encoded to Base64 (OTP's base64
%% module, standard alphabet, padded) and decoded back, the round trip
%% compared, and the SHA-256 (crypto:hash/2) of the bytes and of their
%% Base64.
-module(main).
-export([main/0, main/1]).

main() -> main([]).

hex(Digest) -> binary:encode_hex(Digest, lowercase).

main(_) ->
    case file:read_file("input.bin") of
        {ok, S} ->
            E = base64:encode(S),
            D = base64:decode(E),
            Ok = case D =:= S of true -> "ok"; false -> "differs" end,
            io:format("encoded ~b~nroundtrip ~s~nsha256 ~s~nsha256 of base64 ~s~n",
                      [byte_size(E), Ok, hex(crypto:hash(sha256, S)), hex(crypto:hash(sha256, E))]);
        _ ->
            io:put_chars("no input.bin\n")
    end,
    halt().

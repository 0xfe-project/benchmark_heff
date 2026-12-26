-- base64_sha256: input.bin (32 MiB) encoded to Base64 (standard alphabet,
-- padded) and decoded back, the round trip compared, and the SHA-256 of
-- the bytes and of their Base64 -- both written here (base has neither):
-- strict ByteStrings, Word32 arithmetic, an array per block.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Array.Unboxed
import Data.Bits
import qualified Data.ByteString as BS
import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString.Internal as BI
import Data.List (foldl')
import Data.Word
import Numeric (showHex)

b64 :: UArray Int Word8
b64 = listArray (0, 63) (map BI.c2w "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")

encode :: BS.ByteString -> BS.ByteString
encode s = fst (BS.unfoldrN ((BS.length s + 2) `div` 3 * 4) step 0)
  where
    n = BS.length s
    byte i = if i < n then fromIntegral (BS.index s i) else 0 :: Int
    step j = let g = j `div` 4; k = j `mod` 4; i = g * 3
                 v = byte i `shiftL` 16 .|. byte (i + 1) `shiftL` 8 .|. byte (i + 2)
                 c | k >= 2 && i + k - 1 >= n = 61
                   | otherwise = b64 ! ((v `shiftR` (18 - 6 * k)) .&. 63)
             in Just (c, j + 1)

decode :: BS.ByteString -> BS.ByteString
decode s = BS.pack (go 0)
  where
    val :: UArray Word8 Int
    val = accumArray (\_ x -> x) 0 (0, 255) [(b64 ! i, i) | i <- [0 .. 63]]
    go i | i >= BS.length s = []
         | otherwise =
             let c k = BS.index s (i + k)
                 v = val ! c 0 `shiftL` 18 .|. val ! c 1 `shiftL` 12 .|. val ! c 2 `shiftL` 6 .|. val ! c 3
                 bytes = [fromIntegral (v `shiftR` 16)] ++ [fromIntegral (v `shiftR` 8) | c 2 /= 61] ++ [fromIntegral v | c 3 /= 61]
             in bytes ++ go (i + 4)

ks :: UArray Int Word32
ks = listArray (0, 63)
  [ 0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be
  , 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa
  , 0x5cb0a9dc, 0x76f988da, 0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967, 0x27b70a85
  , 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3
  , 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070, 0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f
  , 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2 ]

type H = (Word32, Word32, Word32, Word32, Word32, Word32, Word32, Word32)

block :: H -> BS.ByteString -> H
block h0@(a0, b0, c0, d0, e0, f0, g0, h7) p = (a0 + a, b0 + b, c0 + c, d0 + d, e0 + e, f0 + f, g0 + g, h7 + hh)
  where
    word i = foldl' (\v j -> v `shiftL` 8 .|. fromIntegral (BS.index p (4 * i + j))) 0 [0 .. 3]
    -- (a boxed Array: its elements are lazy, so the schedule may refer to
    -- earlier ones; a UArray here is strict and loops)
    w :: Array Int Word32
    w = listArray (0, 63) ws
    ws = map word [0 .. 15] ++ [ let x = w ! (i - 15); y = w ! (i - 2)
                                     s0 = rotateR x 7 `xor` rotateR x 18 `xor` shiftR x 3
                                     s1 = rotateR y 17 `xor` rotateR y 19 `xor` shiftR y 10
                                 in w ! (i - 16) + s0 + w ! (i - 7) + s1 | i <- [16 .. 63] ]
    (a, b, c, d, e, f, g, hh) = foldl' round' h0 [0 .. 63]
    round' (!a', !b', !c', !d', !e', !f', !g', !h') i =
      let t1 = h' + (rotateR e' 6 `xor` rotateR e' 11 `xor` rotateR e' 25) + ((e' .&. f') `xor` (complement e' .&. g')) + ks ! i + w ! i
          t2 = (rotateR a' 2 `xor` rotateR a' 13 `xor` rotateR a' 22) + ((a' .&. b') `xor` (a' .&. c') `xor` (b' .&. c'))
      in (t1 + t2, a', b', c', d' + t1, e', f', g')

sha256 :: BS.ByteString -> String
sha256 s = concatMap hex8 [a, b, c, d, e, f, g, h]
  where
    n = BS.length s
    bits = fromIntegral n * 8 :: Word64
    padLen = let r = (n + 1) `mod` 64 in if r <= 56 then 56 - r else 120 - r
    padded = BS.concat [s, BS.singleton 0x80, BS.replicate padLen 0, BS.pack [fromIntegral (bits `shiftR` (8 * k)) | k <- [7, 6 .. 0]]]
    blocks t = if BS.null t then [] else BS.take 64 t : blocks (BS.drop 64 t)
    (a, b, c, d, e, f, g, h) = foldl' block (0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19) (blocks padded)
    hex8 x = let t = showHex x "" in replicate (8 - length t) '0' ++ t

main :: IO ()
main = do
  s <- BS.readFile "input.bin"
  let e = encode s
      d = decode e
  putStrLn ("encoded " ++ show (BS.length e))
  putStrLn ("roundtrip " ++ (if d == s then "ok" else "differs"))
  putStrLn ("sha256 " ++ sha256 s)
  putStrLn ("sha256 of base64 " ++ sha256 e)

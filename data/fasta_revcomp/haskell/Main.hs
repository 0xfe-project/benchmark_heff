-- fasta_revcomp: the benchmarks game's fasta of N = 1M made in memory (the
-- ALU repeated, IUB codes and Homo sapiens bases drawn by the game's LCG
-- against cumulative probabilities, lines of 60, by a ByteString Builder),
-- then its reverse-complement (each record's sequence reversed and
-- complemented, lines of 60); prints each text's length and Adler-32
-- (written here: base has none).
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString.Lazy as BL
import qualified Data.ByteString as BS
import Data.Bits (shiftL, (.|.))
import Data.List (foldl')

n :: Int
n = 1000000

alu :: B.ByteString
alu = B.pack "GGCCGGGCGCGGTGGCTCACGCCTGTAATCCCAGCACTTTGGGAGGCCGAGGCGGGCGGATCACCTGAGGTCAGGAGTTCGAGACCAGCCTGGCCAACATGGTGAAACCCCGTCTCTACTAAAAATACAAAAATTAGCCGGGCGTGGTGGCGCGCGCCTGTAATCCCAGCTACTCGGGAGGCTGAGGCAGGAGAATCGCTTGAACCCGGGAGGCGGAGGTTGCAGTGAGCCGAGATCGCGCCACTGCACTCCAGCCTGGGCGACAGAGCGAGACTCCGTCTCAAAAA"

iub, homo :: [(Char, Double)]
iub = [('a', 0.27), ('c', 0.12), ('g', 0.12), ('t', 0.27), ('B', 0.02), ('D', 0.02), ('H', 0.02), ('K', 0.02), ('M', 0.02), ('N', 0.02), ('R', 0.02), ('S', 0.02), ('V', 0.02), ('W', 0.02), ('Y', 0.02)]
homo = [('a', 0.3029549426680), ('c', 0.1979883004921), ('g', 0.1975473066391), ('t', 0.3015094502008)]

lines60 :: B.ByteString -> BB.Builder
lines60 s
  | B.null s = mempty
  | otherwise = let (a, b) = B.splitAt 60 s in BB.byteString a <> BB.char7 '\n' <> lines60 b

pick :: [(Char, Double)] -> Double -> Char
pick table r = go (scanl1 (\(_, p) (c, q) -> (c, p + q)) table)
  where go [(c, _)] = c
        go ((c, q) : rest) = if r < q then c else go rest
        go [] = error "empty"

adler32 :: B.ByteString -> Int
adler32 s = let (a, b) = BS.foldl' (\(!x, !y) c -> let x' = (x + fromIntegral c) `mod` 65521 in (x', (y + x') `mod` 65521)) (1, 0) s
            in (b `shiftL` 16) .|. a

comp :: Char -> Char
comp c = case lookup c (zip "ACBDGHKMNSRUTWVYacbdghkmnsrutwvy" "TGVHCDMKNSYAAWBRTGVHCDMKNSYAAWBR") of
  Just d -> d
  Nothing -> c

revcomp :: B.ByteString -> B.ByteString
revcomp text = BL.toStrict (BB.toLazyByteString (foldMap record (drop 1 (B.split '>' text))))
  where record r = let (h, body) = B.break (== '\n') r
                   in BB.char7 '>' <> BB.byteString h <> BB.char7 '\n' <> lines60 (B.map comp (B.reverse (B.filter (/= '\n') body)))

main :: IO ()
main = do
  let draws = map (\x -> fromIntegral x / 139968.0) (tail (iterate (\x -> (x * 3877 + 29573) `mod` 139968) (42 :: Int)))
      (d1, d2) = splitAt (3 * n) draws
      f = BL.toStrict (BB.toLazyByteString (
            BB.string7 ">ONE Homo sapiens alu\n" <> lines60 (B.take (2 * n) (B.concat (replicate (2 * n `div` B.length alu + 1) alu)))
            <> BB.string7 ">TWO IUB ambiguity codes\n" <> lines60 (B.pack (map (pick iub) d1))
            <> BB.string7 ">THREE Homo sapiens frequency\n" <> lines60 (B.pack (map (pick homo) (take (5 * n) d2)))))
      r = revcomp f
  putStrLn ("fasta " ++ show (B.length f) ++ " " ++ show (adler32 f))
  putStrLn ("revcomp " ++ show (B.length r) ++ " " ++ show (adler32 r))

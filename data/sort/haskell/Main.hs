-- sort: the library's sort (Data.List.sortBy, a merge sort of lists) of 1M
-- ints, 300k strings ("s" and a number, by bytes: ByteString) and 500k
-- records (by key, then id descending), all drawn from one MINSTD stream
-- (x = x * 48271 mod 2147483647, from 42).  Each sorted sequence's
-- checksum: the sum of (rank + 1) * value mod 1e9+7 (a string's value its
-- number, a record's its id).
module Main (main) where

import qualified Data.ByteString.Char8 as B
import Data.List (foldl', sort, sortBy)
import Data.Maybe (fromJust)
import Data.Ord (comparing, Down (..))

data Rec = Rec { key :: !Int, rid :: !Int }

m :: Int
m = 1000000007

check :: [Int] -> Int
check = snd . foldl' (\(i, c) v -> (i + 1, (c + (i + 1) * v) `mod` m)) (0, 0)

main :: IO ()
main = do
  let xs = tail (iterate (\x -> x * 48271 `mod` 2147483647) 42)
      (is, rest) = splitAt 1000000 xs
      (ss, rest') = splitAt 300000 rest
      rs = take 500000 rest'
      ints = sort is
      strs = sort [B.pack ('s' : show v) | v <- ss]
      recs = sortBy (comparing key <> comparing (Down . rid)) (zipWith (\i v -> Rec (v `mod` 1000) i) [0 ..] rs)
  putStrLn ("ints " ++ show (check ints))
  putStrLn ("strings " ++ show (check [fst (fromJust (B.readInt (B.tail s))) | s <- strs]))
  putStrLn ("records " ++ show (check (map rid recs)))

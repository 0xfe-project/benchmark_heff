-- persistent_map: containers' persistent map, Data.Map.Strict (a
-- weight-balanced tree, path copying): 300k inserts of MINSTD keys
-- x mod 1M (x = x * 48271 mod 2147483647, from 42), the version kept, then
-- 150k deletes; 300k more keys looked up in both versions.  Prints both
-- sizes, both hit counts and the sum of the last version's values.
module Main (main) where

import Data.List (foldl')
import qualified Data.Map.Strict as M

n :: Int
n = 300000

main :: IO ()
main = do
  let xs = tail (iterate (\x -> x * 48271 `mod` 2147483647) 42)
      (ins, rest) = splitAt n xs
      (dels, rest') = splitAt (n `div` 2) rest
      probes = map (`mod` 1000000) (take n rest')
      v1 = foldl' (\m (i, x) -> M.insert (x `mod` 1000000) i m) M.empty (zip [0 ..] ins)
      v2 = foldl' (\m x -> M.delete (x `mod` 1000000) m) v1 dels
      hits m = length (filter (`M.member` m) probes)
  putStrLn ("size1 " ++ show (M.size v1) ++ " size2 " ++ show (M.size v2) ++ " hits1 " ++ show (hits v1) ++ " hits2 " ++ show (hits v2) ++ " sum " ++ show (sum (M.elems v2)))

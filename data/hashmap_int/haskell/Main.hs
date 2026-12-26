{-# LANGUAGE BangPatterns #-}
-- hashmap_int: the boot packages have no hash map (unordered-containers is
-- not one of them), so containers' Data.IntMap.Strict, the map a Haskell
-- programmer uses for Int keys (a big-endian Patricia trie, persistent),
-- threaded through strict loops.  N inserts (or overwrites) of key
-- x `mod` 2N (x the MINSTD sequence from 42, value i), N lookups of the
-- next N keys, N/2 deletes of the next keys where bound.
module Main (main) where

import qualified Data.IntMap.Strict as IM

n :: Int
n = 4000000

next :: Int -> Int
next x = x * 48271 `mod` 2147483647

main :: IO ()
main = do
  let inserts !i !x !m
        | i >= n = (x, m)
        | otherwise = let x' = next x in inserts (i + 1) x' (IM.insert (x' `mod` (2 * n)) i m)
      (x1, m1) = inserts 0 42 IM.empty
      size = IM.size m1
      lookups :: Int -> Int -> Int -> Int -> (Int, Int, Int)
      lookups !i !x !hits !s
        | i >= n = (x, hits, s)
        | otherwise =
            let x' = next x
             in case IM.lookup (x' `mod` (2 * n)) m1 of
                  Just v -> lookups (i + 1) x' (hits + 1) (s + v)
                  Nothing -> lookups (i + 1) x' hits s
      (x2, hits, total) = lookups 0 x1 0 0
      deletes :: Int -> Int -> Int -> IM.IntMap Int -> (Int, IM.IntMap Int)
      deletes !i !x !del !m
        | i >= n `div` 2 = (del, m)
        | otherwise =
            let x' = next x
                k = x' `mod` (2 * n)
             in if IM.member k m
                  then deletes (i + 1) x' (del + 1) (IM.delete k m)
                  else deletes (i + 1) x' del m
      (deleted, m2) = deletes 0 x2 0 m1
  putStrLn ("size " ++ show size)
  putStrLn ("hits " ++ show hits)
  putStrLn ("sum " ++ show total)
  putStrLn ("deleted " ++ show deleted)
  putStrLn ("left " ++ show (IM.size m2))

-- edit_distance: the Levenshtein distance of two strings of L letters of
-- "acgt" (each letter x mod 4 of a MINSTD stream, x = x * 48271 mod
-- 2147483647, from 1 and from 2), by the dynamic programming table kept as
-- two rows (unboxed arrays, each row a new one built from the last).
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Array.Unboxed
import Data.List (foldl')

l :: Int
l = 15000

letters :: Int -> UArray Int Char
letters x0 = listArray (0, l - 1) (map (\x -> "acgt" !! (x `mod` 4)) (take l (tail (iterate (\x -> x * 48271 `mod` 2147483647) x0))))

main :: IO ()
main = do
  let s = letters 1
      t = letters 2
      row :: UArray Int Int -> Int -> UArray Int Int
      row prev i = listArray (0, l) (scanl step i [1 .. l])
        where step left j = minimum [prev ! (j - 1) + (if s ! (i - 1) /= t ! (j - 1) then 1 else 0), prev ! j + 1, left + 1]
      final = foldl' row (listArray (0, l) [0 .. l]) [1 .. l]
  putStrLn ("distance " ++ show (final ! l))

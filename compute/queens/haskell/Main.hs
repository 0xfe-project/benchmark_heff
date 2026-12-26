-- queens: the N queens' solutions counted by backtracking, the queens placed
-- so far a list (the latest first), each column of a row checked against
-- all of them; a strict left fold over the columns.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.List (foldl')

n :: Int
n = 13

safe :: Int -> Int -> [Int] -> Bool
safe _ _ [] = True
safe c d (q : qs) = c /= q && c - q /= d && q - c /= d && safe c (d + 1) qs

place :: Int -> Int -> [Int] -> Int
place size row qs
  | row == size = 1
  | otherwise =
      foldl' (\ !acc c -> if safe c 1 qs then acc + place size (row + 1) (c : qs) else acc) 0 [0 .. size - 1]

main :: IO ()
main = print (place n 0 [])

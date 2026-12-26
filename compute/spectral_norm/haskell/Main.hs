-- spectral_norm: the benchmarks game's spectral-norm, N = 2500: 10 rounds
-- of u <- AtA v, v <- AtA u from u = 1, A(i,j) = 1 / ((i+j)(i+j+1)/2 + i + 1),
-- each sum over j in order; prints round(sqrt(u.v / v.v) * 1e9).  Unboxed
-- immutable arrays (Data.Array.Unboxed), each product a new one.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Array.Unboxed

n :: Int
n = 2500

a :: Int -> Int -> Double
a i j = 1.0 / fromIntegral ((i + j) * (i + j + 1) `div` 2 + i + 1)

type Vec = UArray Int Double

dot :: (Int -> Double) -> Vec -> Double
dot f v = go 0 0
  where go !s j = if j == n then s else go (s + f j * (v ! j)) (j + 1)

av, atv, atav :: Vec -> Vec
av v = listArray (0, n - 1) [dot (a i) v | i <- [0 .. n - 1]]
atv v = listArray (0, n - 1) [dot (`a` i) v | i <- [0 .. n - 1]]
atav = atv . av

main :: IO ()
main = do
  let iter :: Int -> Vec -> Vec -> (Vec, Vec)
      iter 0 u v = (u, v)
      iter k u _ = let v = atav u in iter (k - 1) (atav v) v
      ones = listArray (0, n - 1) (replicate n 1.0)
      (u, v) = iter 10 ones ones
      vbv = dot (u !) v
      vv = dot (v !) v
  print (floor (sqrt (vbv / vv) * 1000000000.0 + 0.5) :: Int)

-- matmul: C = A x B, N x N matrices of Double, the naive O(N^3) product:
-- each C(i,j) the dot product of A's row i and B's column j (B transposed
-- first), unboxed arrays (Data.Array.Unboxed).  A(i,j) = (3i + 5j) mod 17
-- - 8, B(i,j) = (7i + 2j) mod 13 - 6: small integers, so every sum is
-- exact.  Prints the sum of C and C(N/2, N/3).
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Array.Unboxed

n :: Int
n = 1000

type M = UArray (Int, Int) Double

main :: IO ()
main = do
  let a = listArray ((0, 0), (n - 1, n - 1)) [fromIntegral ((3 * i + 5 * j) `mod` 17 - 8) | i <- [0 .. n - 1], j <- [0 .. n - 1]] :: M
      bt = listArray ((0, 0), (n - 1, n - 1)) [fromIntegral ((7 * i + 2 * j) `mod` 13 - 6) | j <- [0 .. n - 1], i <- [0 .. n - 1]] :: M
      dot i j = go 0 0 where go !s k = if k == n then s else go (s + a ! (i, k) * bt ! (j, k)) (k + 1)
      c = listArray ((0, 0), (n - 1, n - 1)) [dot i j | i <- [0 .. n - 1], j <- [0 .. n - 1]] :: M
      total = sum (elems c)
  putStrLn ("sum " ++ show (truncate total :: Int) ++ " center " ++ show (truncate (c ! (n `div` 2, n `div` 3)) :: Int))

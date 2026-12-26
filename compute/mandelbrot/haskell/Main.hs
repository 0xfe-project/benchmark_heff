-- mandelbrot: the escape time of each point of a SIZE x SIZE grid over
-- [-1.5, 0.5] x [-1, 1], at most MAXITER iterations of z = z^2 + c while
-- |z|^2 <= 4, on Double; prints the sum of the iteration counts.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

size, maxIter :: Int
size = 1600
maxIter = 200

escape :: Double -> Double -> Double -> Double -> Double -> Double -> Int -> Int
escape !cr !ci !zr !zi !tr !ti !i
  | i >= maxIter || tr + ti > 4.0 = i
  | otherwise =
      let zi2 = 2.0 * zr * zi + ci
          zr2 = tr - ti + cr
       in escape cr ci zr2 zi2 (zr2 * zr2) (zi2 * zi2) (i + 1)

row :: Double -> Int -> Int -> Int
row !ci !x !acc
  | x >= size = acc
  | otherwise =
      let cr = 2.0 * fromIntegral x / fromIntegral size - 1.5
       in row ci (x + 1) (acc + escape cr ci 0 0 0 0 0)

rows :: Int -> Int -> Int
rows !y !acc
  | y >= size = acc
  | otherwise = rows (y + 1) (row (2.0 * fromIntegral y / fromIntegral size - 1.0) 0 acc)

main :: IO ()
main = print (rows 0 0)

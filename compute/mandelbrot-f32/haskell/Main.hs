-- mandelbrot-f32: mandelbrot's escape times on Float (single precision)
-- over a SIZE x SIZE grid of [-1.5, 0.5] x [-1, 1], at most MAXITER
-- iterations; prints the sum of the iteration counts.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

size, maxIter :: Int
size = 1600
maxIter = 200

escape :: Float -> Float -> Float -> Float -> Float -> Float -> Int -> Int
escape !cr !ci !zr !zi !tr !ti !i
  | i >= maxIter || tr + ti > 4.0 = i
  | otherwise =
      let zi2 = 2.0 * zr * zi + ci
          zr2 = tr - ti + cr
       in escape cr ci zr2 zi2 (zr2 * zr2) (zi2 * zi2) (i + 1)

coord :: Int -> Float -> Float
coord k off = 2.0 * fromIntegral k / fromIntegral size - off

row :: Float -> Int -> Int -> Int
row !ci !x !acc
  | x >= size = acc
  | otherwise = row ci (x + 1) (acc + escape (coord x 1.5) ci 0 0 0 0 0)

rows :: Int -> Int -> Int
rows !y !acc
  | y >= size = acc
  | otherwise = rows (y + 1) (row (coord y 1.0) 0 acc)

main :: IO ()
main = print (rows 0 0)

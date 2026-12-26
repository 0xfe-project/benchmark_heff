-- int64-mix: an LCG and a xorshift, all 64 bits used (heff issue #39's mix).
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Bits (shiftR, xor)
import Data.Int (Int64)

steps :: Int64
steps = 200000000

mix :: Int64 -> Int64 -> Int64 -> Int64
mix !x !acc !n
  | n <= 0 = x + acc
  | otherwise =
      let y = x * 6364136223846793005 + 1442695040888963407
       in mix y (acc `xor` (y `shiftR` 29)) (n - 1)

main :: IO ()
main = print (mix 1 0 steps)

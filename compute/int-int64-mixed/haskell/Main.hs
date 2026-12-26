-- int-int64-mixed: an Int counter hashed into an Int64 (FNV-1a style),
-- bits of the hash added back to an Int sum.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Bits (shiftR, xor, (.&.))
import Data.Int (Int64)

steps :: Int
steps = 200000000

loop :: Int -> Int -> Int64 -> Int -> (Int, Int64)
loop !i !n !h !acc
  | i >= n = (acc, h)
  | otherwise =
      let h2 = (h `xor` fromIntegral i) * 1099511628211
          lo = fromIntegral ((h2 `shiftR` 20) .&. 1023) :: Int
       in loop (i + 1) n h2 (acc + lo + i `mod` 7)

main :: IO ()
main = do
  let (acc, h) = loop 0 steps (-3750763034362895579) 0
  putStrLn (show acc ++ " " ++ show h)

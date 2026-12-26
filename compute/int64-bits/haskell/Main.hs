-- int64-bits: xorshift64 stream, SWAR popcount and bit reversal by hand
-- (not popCount), STEPS values.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Data.Bits (shiftL, shiftR, xor, (.&.), (.|.))
import Data.Word (Word64)

steps :: Int
steps = 125000000

xorshift :: Word64 -> Word64
xorshift x0 =
  let x1 = x0 `xor` (x0 `shiftL` 13)
      x2 = x1 `xor` (x1 `shiftR` 7)
   in x2 `xor` (x2 `shiftL` 17)
{-# INLINE xorshift #-}

popcount :: Word64 -> Word64
popcount x =
  let a = x - ((x `shiftR` 1) .&. 0x5555555555555555)
      b = (a .&. 0x3333333333333333) + ((a `shiftR` 2) .&. 0x3333333333333333)
      c = (b + (b `shiftR` 4)) .&. 0x0F0F0F0F0F0F0F0F
   in (c * 0x0101010101010101) `shiftR` 56
{-# INLINE popcount #-}

reverseBits :: Word64 -> Word64
reverseBits x0 =
  let x1 = ((x0 `shiftR` 1) .&. 0x5555555555555555) .|. ((x0 .&. 0x5555555555555555) `shiftL` 1)
      x2 = ((x1 `shiftR` 2) .&. 0x3333333333333333) .|. ((x1 .&. 0x3333333333333333) `shiftL` 2)
      x3 = ((x2 `shiftR` 4) .&. 0x0F0F0F0F0F0F0F0F) .|. ((x2 .&. 0x0F0F0F0F0F0F0F0F) `shiftL` 4)
      x4 = ((x3 `shiftR` 8) .&. 0x00FF00FF00FF00FF) .|. ((x3 .&. 0x00FF00FF00FF00FF) `shiftL` 8)
      x5 = ((x4 `shiftR` 16) .&. 0x0000FFFF0000FFFF) .|. ((x4 .&. 0x0000FFFF0000FFFF) `shiftL` 16)
   in (x5 `shiftR` 32) .|. (x5 `shiftL` 32)
{-# INLINE reverseBits #-}

loop :: Int -> Word64 -> Word64 -> Word64 -> (Word64, Word64)
loop 0 _ !pop !h = (pop, h)
loop n !x !pop !h =
  let y = xorshift x
   in loop (n - 1) y (pop + popcount y) ((h * 31) `xor` reverseBits y)

main :: IO ()
main = do
  let (pop, h) = loop steps 88172645463325252 0 0
  putStrLn (show pop ++ " " ++ show h)

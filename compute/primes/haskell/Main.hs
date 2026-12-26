-- primes: the primes below N counted by a sieve of Eratosthenes over a
-- byte for each number (1, perhaps prime): for each p from 2 while
-- p * p < N whose byte is still 1, its multiples from p * p crossed off;
-- then the bytes from 2 on counted.  An unboxed mutable array in ST.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Control.Monad (when)
import Control.Monad.ST (ST)
import Data.Array.Base (unsafeAt, unsafeRead, unsafeWrite)
import Data.Array.ST (STUArray, newArray, runSTUArray)
import Data.Array.Unboxed (UArray)
import Data.Word (Word8)

limit :: Int
limit = 5000000

cross :: STUArray s Int Word8 -> Int -> Int -> ST s ()
cross !sieve !p !j = when (j < limit) (unsafeWrite sieve j 0 >> cross sieve p (j + p))

sieveFrom :: STUArray s Int Word8 -> Int -> ST s ()
sieveFrom !sieve !p = when (p * p < limit) $ do
  b <- unsafeRead sieve p
  when (b == 1) (cross sieve p (p * p))
  sieveFrom sieve (p + 1)

sieved :: UArray Int Word8
sieved = runSTUArray $ do
  sieve <- newArray (0, limit - 1) 1
  sieveFrom sieve 2
  return sieve

countFrom :: UArray Int Word8 -> Int -> Int -> Int
countFrom s !acc !i
  | i >= limit = acc
  | otherwise = countFrom s (acc + fromIntegral (unsafeAt s i)) (i + 1)

main :: IO ()
main = print (countFrom sieved 0 2)

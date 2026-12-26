-- quicksort: N Ints (x = x * 48271 mod 2147483647 from 5, each x mod 1e9)
-- sorted in place by a hand-written quicksort: median of three, Hoare
-- partition, insertion sort below 16 elements.  Then the first, median and
-- last, the number of distinct values and the sum of (i + 1) * a[i] mod
-- 1e9+7.  An STUArray s Int Int (newListArray), sorted in ST by recursive
-- functions with readArray / writeArray, frozen by runSTUArray.
module Main (main) where

import Control.Monad (when)
import Control.Monad.ST (ST)
import Data.Array.ST (STUArray, newListArray, readArray, writeArray, runSTUArray)
import Data.Array.Unboxed (UArray, elems, (!))
import Data.List (foldl')

n :: Int
n = 5000000

p :: Int
p = 1000000007

draws :: [Int]
draws = map (`mod` 1000000000) (drop 1 (iterate (\x -> x * 48271 `mod` 2147483647) 5))

swap :: STUArray s Int Int -> Int -> Int -> ST s ()
swap a i j = do
  x <- readArray a i
  y <- readArray a j
  writeArray a i y
  writeArray a j x

insertion :: STUArray s Int Int -> Int -> Int -> ST s ()
insertion a lo hi = mapM_ insert [lo + 1 .. hi]
  where
    insert k = do
      v <- readArray a k
      let shift m
            | m < lo = return m
            | otherwise = do
                y <- readArray a m
                if y > v then writeArray a (m + 1) y >> shift (m - 1) else return m
      m <- shift (k - 1)
      writeArray a (m + 1) v

partition :: STUArray s Int Int -> Int -> Int -> Int -> ST s Int
partition a pivot = go
  where
    go i0 j0 = do
      i <- up (i0 + 1)
      j <- down (j0 - 1)
      if i >= j then return j else swap a i j >> go i j
    up i = do
      x <- readArray a i
      if x < pivot then up (i + 1) else return i
    down j = do
      x <- readArray a j
      if x > pivot then down (j - 1) else return j

quicksort :: STUArray s Int Int -> Int -> Int -> ST s ()
quicksort a lo hi
  | hi - lo < 16 = insertion a lo hi
  | otherwise = do
      let mid = lo + (hi - lo) `div` 2
          order i j = do
            x <- readArray a i
            y <- readArray a j
            when (y < x) (swap a i j)
      order lo mid
      order lo hi
      order mid hi
      pivot <- readArray a mid
      j <- partition a pivot (lo - 1) (hi + 1)
      quicksort a lo j
      quicksort a (j + 1) hi

sorted :: UArray Int Int
sorted = runSTUArray $ do
  a <- newListArray (0, n - 1) (take n draws)
  quicksort a 0 (n - 1)
  return a

main :: IO ()
main = do
  let a = sorted
      xs = elems a
      distinct = 1 + length (filter id (zipWith (/=) xs (drop 1 xs)))
      check = foldl' (\c (i, v) -> (c + i * v) `mod` p) 0 (zip [1 ..] xs)
  putStrLn ("n " ++ show n)
  putStrLn ("first " ++ show (a ! 0))
  putStrLn ("median " ++ show (a ! (n `div` 2)))
  putStrLn ("last " ++ show (a ! (n - 1)))
  putStrLn ("distinct " ++ show distinct)
  putStrLn ("check " ++ show check)

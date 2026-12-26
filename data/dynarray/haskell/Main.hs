{-# LANGUAGE BangPatterns #-}
-- dynarray: the boot packages have no growable array (no vector), so an
-- unboxed mutable IOUArray Int Int in an IORef with a length in another:
-- when full, copied into a new array twice as long (from 4); readArray /
-- writeArray (bounds-checked); a pop lowers the length.
module Main (main) where

import Control.Monad (forM_)
import Data.Array.IO (IOUArray, getBounds, newArray_, readArray, writeArray)
import Data.IORef

n :: Int
n = 20000000

data DynArray = DynArray !(IORef (IOUArray Int Int)) !(IORef Int)

newDyn :: IO DynArray
newDyn = do
  a <- newArray_ (0, 3)
  DynArray <$> newIORef a <*> newIORef 0

lengthDyn :: DynArray -> IO Int
lengthDyn (DynArray _ lenRef) = readIORef lenRef

push :: DynArray -> Int -> IO ()
push (DynArray arrRef lenRef) v = do
  a <- readIORef arrRef
  len <- readIORef lenRef
  (_, hi) <- getBounds a
  a' <-
    if len > hi
      then do
        b <- newArray_ (0, 2 * (hi + 1) - 1)
        forM_ [0 .. len - 1] $ \i -> readArray a i >>= writeArray b i
        writeIORef arrRef b
        return b
      else return a
  writeArray a' len v
  writeIORef lenRef (len + 1)

get :: DynArray -> Int -> IO Int
get (DynArray arrRef _) i = readIORef arrRef >>= \a -> readArray a i

set :: DynArray -> Int -> Int -> IO ()
set (DynArray arrRef _) i v = readIORef arrRef >>= \a -> writeArray a i v

pop :: DynArray -> IO Int
pop d@(DynArray _ lenRef) = do
  len <- readIORef lenRef
  writeIORef lenRef (len - 1)
  get d (len - 1)

main :: IO ()
main = do
  a <- newDyn
  forM_ [0 .. n - 1] $ \i -> push a (i * 2654435761 `mod` 1000003)
  len <- lengthDyn a
  forM_ [1 .. len - 1] $ \i -> do
    p <- get a (i - 1)
    c <- get a i
    set a i ((c + p) `mod` 1000003)
  let readLoop :: Int -> Int -> Int -> IO Int
      readLoop !i !x !s
        | i >= n = return s
        | otherwise = do
            let x' = x * 48271 `mod` 2147483647
            l <- lengthDyn a
            v <- get a (x' `mod` l)
            readLoop (i + 1) x' (s + v)
  reads <- readLoop 0 7 0
  let popLoop !s = do
        l <- lengthDyn a
        if l > n `div` 2 then pop a >>= \v -> popLoop (s + v) else return s
  popped <- popLoop 0
  len' <- lengthDyn a
  final <- get a (len' - 1)
  putStrLn ("len " ++ show len')
  putStrLn ("reads " ++ show reads)
  putStrLn ("popped " ++ show popped)
  putStrLn ("last " ++ show final)

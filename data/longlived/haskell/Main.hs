-- longlived: a heap of many small long-lived objects: 1M records (id, a
-- name string of its own, a score; strict fields) live for the whole run
-- in a boxed mutable array (IOArray), and 10 passes each replace every
-- record by a new one (record update) -- 10M records made and dropped
-- while the 1M others live in the old generation.  Prints the count, the
-- names' total length and the scores' sum.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Control.Monad
import Data.Array.IO
import qualified Data.ByteString.Char8 as B

data Rec = Rec { rid :: !Int, name :: !B.ByteString, score :: !Int }

n, passes :: Int
n = 1000000
passes = 10

main :: IO ()
main = do
  let xs = take n (tail (iterate (\x -> x * 48271 `mod` 2147483647) 42))
  recs <- newListArray (0, n - 1) [Rec i (B.pack ("item" ++ show i)) (x `mod` 1000) | (i, x) <- zip [0 ..] xs] :: IO (IOArray Int Rec)
  forM_ [0 .. passes - 1] $ \p ->
    forM_ [0 .. n - 1] $ \i -> do
      old <- readArray recs i
      let !r = old { score = (score old * 31 + i + p) `mod` 1000003 }
      writeArray recs i r
  all' <- getElems recs
  let names = sum (map (B.length . name) all')
      total = sum (map score all')
  putStrLn ("records " ++ show n ++ " names " ++ show names ++ " checksum " ++ show total)

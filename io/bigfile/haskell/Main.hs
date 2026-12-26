-- bigfile: read IN whole, sum its bytes and count newlines, write it to
-- OUT, read OUT back and compare, remove OUT.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString as B
import System.Directory (removeFile)
import System.Environment (getArgs)
import Text.Printf (printf)

main :: IO ()
main = do
  [inp, out] <- getArgs
  s <- B.readFile inp
  let step (!acc, !nl) b = (acc + fromIntegral b, if b == 10 then nl + 1 else nl)
      (sm, nl) = B.foldl' step (0 :: Int, 0 :: Int) s
  B.writeFile out s
  back <- B.readFile out
  removeFile out
  printf "bytes %d lines %d sum %d copy %s\n" (B.length s) nl sm (if back == s then "ok" else "differs" :: String)

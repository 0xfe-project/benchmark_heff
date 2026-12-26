-- http_bulk: M GETs of BASE/blob/SIZE, one after another, over one TCP
-- connection kept alive (Http.hs), each body read whole: the bodies'
-- bytes added up, and of each its first, middle and last byte.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString as B
import Control.Monad (foldM)
import System.Environment (getArgs)
import qualified Http

main :: IO ()
main = do
  [base, ms, size] <- getArgs
  let m = read ms :: Int
  c <- Http.open base
  let step (!bytes, !sample) _ = do
        b <- Http.get c ("/blob/" ++ size)
        let n = B.length b
            s = if n == 0 then 0 else sum (map (fromIntegral . B.index b) [0, n `div` 2, n - 1])
        return (bytes + n, sample + s)
  (bytes, sample) <- foldM step (0 :: Int, 0 :: Int) [1 .. m]
  putStrLn ("requests " ++ show m ++ " bytes " ++ show bytes ++ " sample " ++ show sample)

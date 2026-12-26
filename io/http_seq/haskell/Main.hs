-- http_seq: N GETs of BASE/item/I, one after another, over one TCP
-- connection kept alive (Http.hs): the bodies' bytes added up.
module Main (main) where

import qualified Data.ByteString as B
import Control.Monad (foldM)
import System.Environment (getArgs)
import qualified Http

main :: IO ()
main = do
  [base, ns] <- getArgs
  let n = read ns :: Int
  c <- Http.open base
  bytes <- foldM (\acc i -> (\b -> acc + B.length b) <$> Http.get c ("/item/" ++ show i)) 0 [0 .. n - 1]
  putStrLn ("requests " ++ show n ++ " bytes " ++ show bytes)

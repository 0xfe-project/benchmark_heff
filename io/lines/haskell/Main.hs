-- lines: wc and grep at once, a line at a time (lazy ByteString lines):
-- each line's words (runs of bytes other than space and tab), and
-- whether "heff" is in it.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString.Lazy.Char8 as L
import Data.List (foldl')
import System.Environment (getArgs)
import Text.Printf (printf)

data C = C !Int !Int !Int

wordsIn :: B.ByteString -> Int
wordsIn = length . filter (not . B.null) . B.splitWith (\c -> c == ' ' || c == '\t')

main :: IO ()
main = do
  [p] <- getArgs
  s <- L.readFile p
  let step (C ls ws ms) l0 =
        let l = L.toStrict l0
        in C (ls + 1) (ws + wordsIn l) (if B.pack "heff" `B.isInfixOf` l then ms + 1 else ms)
      C ls ws ms = foldl' step (C 0 0 0) (L.lines s)
  printf "lines %d words %d bytes %d match %d\n" ls ws (L.length s) ms

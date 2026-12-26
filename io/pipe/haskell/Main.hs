-- pipe: stdin to stdout, a line at a time (lazy ByteString lines, a
-- Builder): each line as "N\tLINE\n", N its number from 1, LINE with
-- a-z made A-Z.
module Main (main) where

import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString.Lazy.Char8 as L
import System.IO (hSetBinaryMode, hSetBuffering, BufferMode (..), stdin, stdout)

up :: Char -> Char
up c = if c >= 'a' && c <= 'z' then toEnum (fromEnum c - 32) else c

main :: IO ()
main = do
  hSetBinaryMode stdin True
  hSetBinaryMode stdout True
  hSetBuffering stdout (BlockBuffering (Just 65536))
  s <- L.getContents
  BB.hPutBuilder stdout $ mconcat
    [ BB.intDec n <> BB.char7 '\t' <> BB.byteString (B.map up (L.toStrict l)) <> BB.char7 '\n'
    | (n, l) <- zip [1 :: Int ..] (L.lines s) ]

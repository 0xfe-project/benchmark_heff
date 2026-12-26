{-# LANGUAGE BangPatterns #-}
-- str_runes: Data.Text (decoded once) folded rune by rune, PASSES times.
import qualified Data.ByteString as B
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import Data.Char (ord)

passes :: Int
passes = 8

data Acc = Acc !Int !Int !Int

step :: Acc -> Char -> Acc
step (Acc n k s) c = let o = ord c in if o >= 128 then Acc (n + 1) (k + 1) (s + o) else Acc (n + 1) k s

main :: IO ()
main = do
  t <- TE.decodeUtf8 <$> B.readFile "input.txt"
  let go 0 acc = acc
      go p acc = go (p - 1 :: Int) (T.foldl' step acc t)
      Acc n k s = go passes (Acc 0 0 0)
  putStrLn ("runes " ++ show n)
  putStrLn ("nonascii " ++ show k)
  putStrLn ("cpsum " ++ show s)

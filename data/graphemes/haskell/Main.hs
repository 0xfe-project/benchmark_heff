{-# LANGUAGE BangPatterns #-}
-- graphemes: input.txt (read as UTF-8 whatever the locale) split by lines
-- and words into Strings, each word grouped into grapheme clusters by a
-- recursive function over its [Char] (the restricted rule: base has no
-- UAX #29 segmentation), the clusters counted in a Data.Map.Strict keyed by
-- the cluster's String; each word reversed by clusters, each line of the
-- reversed text (unwords, and its '\n') hashed char by char as it is made,
-- one foldl' over the lines: h = (h * 31 + ord c) mod 1000000007.
import qualified Data.Map.Strict as M
import Data.Char (ord)
import Data.List (foldl')
import System.IO

extends :: Char -> Bool
extends ch = (c >= 0x300 && c <= 0x36F) || c == 0xFE0F || c == 0x20E3
          || (c >= 0x1F3FB && c <= 0x1F3FF) || c == 0x200D
  where c = ord ch

regional :: Char -> Bool
regional ch = ord ch >= 0x1F1E6 && ord ch <= 0x1F1FF

-- (a word's grapheme clusters)
clusters :: String -> [String]
clusters [] = []
clusters (c : cs)
  | regional c, (r : rest) <- cs, regional r = let (g, more) = cluster rest in (c : r : g) : clusters more
  | otherwise = let (g, more) = cluster cs in (c : g) : clusters more
  where
    -- (what extends a cluster begun, and what follows it)
    cluster ('\x200D' : x : xs) = let (g, more) = cluster xs in ('\x200D' : x : g, more)
    cluster (x : xs) | extends x = let (g, more) = cluster xs in (x : g, more)
    cluster xs = ([], xs)

data Tally = Tally !Int !Int !Int !Int !Int !(M.Map String Int)

-- (a line's words: their clusters tallied, and the line reversed word by
-- word and hashed, with its '\n')
line :: Tally -> String -> Tally
line (Tally nl nw ng ns h m) l = Tally (nl + 1) nw' ng' ns' h' m'
  where
    gss = map clusters (words l)
    (nw', ng', ns', m') = foldl' word (nw, ng, ns, m) gss
    word (!w, !g, !s, !acc) gs =
      (w + 1, g + length gs, s + sum (map length gs), foldl' (\a c -> M.insertWith (+) c 1 a) acc gs)
    reversed = unwords (map (concat . reverse) gss) ++ "\n"
    h' = foldl' (\ !acc c -> (acc * 31 + ord c) `mod` 1000000007) h reversed

main :: IO ()
main = do
  hdl <- openFile "input.txt" ReadMode
  hSetEncoding hdl utf8
  text <- hGetContents hdl
  let Tally nl nw ng ns h m = foldl' line (Tally 0 0 0 0 0 M.empty) (lines text)
  putStrLn ("lines " ++ show nl)
  putStrLn ("words " ++ show nw)
  putStrLn ("graphemes " ++ show ng)
  putStrLn ("scalars " ++ show ns)
  putStrLn ("distinct " ++ show (M.size m))
  putStrLn ("maxcount " ++ show (maximum (M.elems m)))
  putStrLn ("hash " ++ show h)

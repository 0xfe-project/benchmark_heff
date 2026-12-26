{-# LANGUAGE BangPatterns #-}
-- bigrams: readFile (a String), lines, words; each word and each pair of
-- consecutive words on a line (zip ws (tail ws), a key w1 ++ " " ++ w2)
-- counted in a Data.Map.Strict by insertWith (+) in a foldl'; the bigram
-- keys in Map.toAscList's order (String order = byte order on ASCII).
import qualified Data.Map.Strict as M
import Data.List (foldl')

p :: Int
p = 1000000007

-- the most frequent key, the smallest of those tied (the first in key order)
top :: M.Map String Int -> (String, Int)
top m = M.foldlWithKey' (\(bk, bn) k n -> if n > bn then (k, n) else (bk, bn)) ("", 0) m

main :: IO ()
main = do
  text <- readFile "input.txt"
  let ls = map words (lines text)
      count m w = M.insertWith (+) w 1 m
      step (!n1, !n2, !c1, !c2) ws =
        let pairs = [a ++ " " ++ b | (a, b) <- zip ws (tail ws)]
        in (n1 + length ws, n2 + length pairs, foldl' count c1 ws, foldl' count c2 pairs)
      (words1, bigrams, counts1, counts2) = foldl' step (0 :: Int, 0 :: Int, M.empty, M.empty) ls
      check = foldl' (\s (r, (_, c)) -> (s + r * c) `mod` p) 0 (zip [1 ..] (M.toAscList counts2))
      (tw, tn) = top counts1
      (tb, tbn) = top counts2
  putStrLn ("words " ++ show words1)
  putStrLn ("bigrams " ++ show bigrams)
  putStrLn ("distinct_words " ++ show (M.size counts1))
  putStrLn ("distinct_bigrams " ++ show (M.size counts2))
  putStrLn ("top_word " ++ tw ++ " " ++ show tn)
  putStrLn ("top_bigram " ++ tb ++ " " ++ show tbn)
  putStrLn ("check " ++ show check)

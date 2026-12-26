-- csv: input.csv (a header, then rows id,name,city,amount,qty,note; fields
-- may be quoted, "" a quote inside) parsed by a hand-written RFC 4180
-- parser over a strict ByteString (base has no CSV), and per city (a
-- Data.Map.Strict, byte order): rows, the sum of the amounts (in cents),
-- the sum of the quantities and the largest amount.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString.Char8 as B
import Data.List (foldl')
import qualified Data.Map.Strict as M

data City = City !Int !Int !Int !Int

-- (the fields of one line, and what follows it)
fields :: B.ByteString -> ([B.ByteString], B.ByteString)
fields s0 = go [] s0
  where
    go acc s = case B.uncons s of
      Just ('"', r) -> let (v, r') = quoted [] r in next (v : acc) r'
      _ -> let (v, r) = B.break (\c -> c == ',' || c == '\n') s in next (v : acc) r
    next acc r = case B.uncons r of
      Just (',', r') -> go acc r'
      Just (_, r') -> (reverse acc, r')
      Nothing -> (reverse acc, B.empty)
    quoted parts r = let (a, b) = B.break (== '"') r in
      if B.take 2 b == B.pack "\"\"" then quoted (B.pack "\"" : a : parts) (B.drop 2 b)
      else (B.concat (reverse (a : parts)), B.drop 1 b)

number :: B.ByteString -> Int
number = B.foldl' (\v c -> if c == '.' then v else v * 10 + fromEnum c - 48) 0

main :: IO ()
main = do
  s <- B.readFile "input.csv"
  let body = B.drop 1 (B.dropWhile (/= '\n') s)
      go !rows m r
        | B.null r = (rows, m)
        | otherwise =
            let (fs, r') = fields r
                cents = number (fs !! 3)
                qty = number (fs !! 4)
                add (City a b c d) (City a' b' c' d') = City (a + a') (b + b') (c + c') (max d d')
            in go (rows + 1) (M.insertWith add (fs !! 2) (City 1 cents qty cents) m) r'
      (rows, cities) = go (0 :: Int) M.empty body
  putStrLn ("rows " ++ show rows)
  mapM_ (\(k, City a b c d) -> putStrLn (unwords [B.unpack k, show a, show b, show c, show d])) (M.toList cities)

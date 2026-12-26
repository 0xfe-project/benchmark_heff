-- json: input.json parsed into a tree (a hand-written parser over a strict
-- ByteString: base has no JSON), the tree walked (how many objects,
-- arrays, numbers and their sum, strings and their bytes, booleans and
-- nulls), then written back minified by a ByteString Builder, whose length
-- is printed.  (Escapes are kept as written: the input has none.)
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString as BS
import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString.Lazy as BL
import Data.List (foldl')
import Data.Maybe (fromJust)

data Json = JNull | JBool !Bool | JInt !Int | JStr !B.ByteString | JArr [Json] | JObj [(B.ByteString, Json)]

ws :: B.ByteString -> B.ByteString
ws = B.dropWhile (\c -> c == ' ' || c == '\n' || c == '\t' || c == '\r')

str :: B.ByteString -> (B.ByteString, B.ByteString)
str s = go 0
  where go !i = case B.index s i of
          '"' -> (B.take i s, B.drop (i + 1) s)
          '\\' -> go (i + 2)
          _ -> go (i + 1)

value :: B.ByteString -> (Json, B.ByteString)
value s0 = let s = ws s0 in case B.head s of
  '{' -> let s1 = ws (B.tail s) in
         if B.head s1 == '}' then (JObj [], B.tail s1) else fields [] s1
  '[' -> let s1 = ws (B.tail s) in
         if B.head s1 == ']' then (JArr [], B.tail s1) else items [] s1
  '"' -> let (t, r) = str (B.tail s) in (JStr t, r)
  't' -> (JBool True, B.drop 4 s)
  'f' -> (JBool False, B.drop 5 s)
  'n' -> (JNull, B.drop 4 s)
  _ -> let (n, r) = fromJust (B.readInt s) in (JInt n, r)
  where
    fields acc s =
      let (k, r1) = str (B.tail (ws s))
          (v, r2) = value (B.tail (ws r1))
          r3 = ws r2
      in case B.head r3 of
           ',' -> fields ((k, v) : acc) (B.tail r3)
           _ -> (JObj (reverse ((k, v) : acc)), B.tail r3)
    items acc s =
      let (v, r1) = value s
          r2 = ws r1
      in case B.head r2 of
           ',' -> items (v : acc) (B.tail r2)
           _ -> (JArr (reverse (v : acc)), B.tail r2)

data Tally = Tally !Int !Int !Int !Int !Int !Int !Int !Int

walk :: Tally -> Json -> Tally
walk (Tally o a n s t b l u) v = case v of
  JNull -> Tally o a n s t b l (u + 1)
  JBool _ -> Tally o a n s t b (l + 1) u
  JInt k -> Tally o a (n + 1) (s + k) t b l u
  JStr x -> Tally o a n s (t + 1) (b + BS.length x) l u
  JArr xs -> foldl' walk (Tally o (a + 1) n s t b l u) xs
  JObj fs -> foldl' walk (Tally (o + 1) a n s t b l u) (map snd fs)

emit :: Json -> BB.Builder
emit JNull = BB.string7 "null"
emit (JBool b) = BB.string7 (if b then "true" else "false")
emit (JInt n) = BB.intDec n
emit (JStr s) = BB.char7 '"' <> BB.byteString s <> BB.char7 '"'
emit (JArr xs) = BB.char7 '[' <> commas (map emit xs) <> BB.char7 ']'
emit (JObj fs) = BB.char7 '{' <> commas [emit (JStr k) <> BB.char7 ':' <> emit v | (k, v) <- fs] <> BB.char7 '}'

commas :: [BB.Builder] -> BB.Builder
commas [] = mempty
commas (x : xs) = x <> mconcat [BB.char7 ',' <> y | y <- xs]

main :: IO ()
main = do
  text <- B.readFile "input.json"
  let (root, _) = value text
      Tally o a n s t b l u = walk (Tally 0 0 0 0 0 0 0 0) root
      out = BB.toLazyByteString (emit root)
  putStrLn (unwords ["objects", show o, "arrays", show a, "numbers", show n, "sum", show s, "strings", show t, "bytes", show b, "bools", show l, "nulls", show u])
  putStrLn ("length " ++ show (BL.length out))

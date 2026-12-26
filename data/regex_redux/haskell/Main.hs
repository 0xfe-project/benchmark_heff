-- regex_redux: the benchmarks game's regex-redux on input.txt (FASTA): the
-- headers and line feeds removed (">[^\n]*\n|\n"), the nine variants'
-- matches counted, then the five IUB substitutions made one after another;
-- prints the counts and the three lengths.  base has no regex: a small
-- backtracking matcher of the syntax these patterns use (bytes, classes,
-- \x, `*`, | between whole alternatives), leftmost-first, over a strict
-- ByteString, the output built by a Builder.
module Main (main) where

import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString.Lazy as BL
import Data.Maybe (listToMaybe, mapMaybe)

data Atom = Byte Char | Class Bool [Char]
data Piece = Piece Atom Bool

atomOk :: Atom -> Char -> Bool
atomOk (Byte b) c = b == c
atomOk (Class neg cs) c = (c `elem` cs) /= neg

compile :: String -> [[Piece]]
compile = go [] []
  where
    go cur acc [] = reverse (reverse cur : acc)
    go cur acc ('|' : r) = go [] (reverse cur : acc) r
    go cur acc s = let (a, r) = atom s in case r of
      '*' : r' -> go (Piece a True : cur) acc r'
      _ -> go (Piece a False : cur) acc r
    atom ('\\' : c : r) = (Byte c, r)
    atom ('[' : '^' : r) = let (cls, r') = break (== ']') r in (Class True cls, drop 1 r')
    atom ('[' : r) = let (cls, r') = break (== ']') r in (Class False cls, drop 1 r')
    atom (c : r) = (Byte c, r)
    atom [] = error "empty"

matchSeq :: B.ByteString -> [Piece] -> Int -> Maybe Int
matchSeq _ [] i = Just i
matchSeq s (Piece a star : ps) i
  | star = let n = length (takeWhile (atomOk a) (map (B.index s) [i .. B.length s - 1]))
           in listToMaybe (mapMaybe (\k -> matchSeq s ps (i + k)) [n, n - 1 .. 0])
  | i < B.length s && atomOk a (B.index s i) = matchSeq s ps (i + 1)
  | otherwise = Nothing

at :: [[Piece]] -> B.ByteString -> Int -> Maybe Int
at re s i = listToMaybe (mapMaybe (\b -> matchSeq s b i) re)

count :: [[Piece]] -> B.ByteString -> Int
count re s = go 0 0
  where go i c | i >= B.length s = c
               | otherwise = case at re s i of
                   Just e | e > i -> go e (c + 1)
                   _ -> go (i + 1) c

replace :: [[Piece]] -> B.ByteString -> B.ByteString -> B.ByteString
replace re with s = BL.toStrict (BB.toLazyByteString (go 0 0))
  where go from i | i >= B.length s = BB.byteString (B.drop from s)
                  | otherwise = case at re s i of
                      Just e | e > i -> BB.byteString (B.take (i - from) (B.drop from s)) <> BB.byteString with <> go e e
                      _ -> go from (i + 1)

variants :: [String]
variants =
  [ "agggtaaa|tttaccct", "[cgt]gggtaaa|tttaccc[acg]", "a[act]ggtaaa|tttacc[agt]t"
  , "ag[act]gtaaa|tttac[agt]ct", "agg[act]taaa|ttta[agt]cct", "aggg[acg]aaa|ttt[cgt]ccct"
  , "agggt[cgt]aa|tt[acg]accct", "agggta[cgt]a|t[acg]taccct", "agggtaa[cgt]|[acg]ttaccct" ]

subst :: [(String, String)]
subst = [("tHa[Nt]", "<4>"), ("aND|caN|Ha[DS]|WaS", "<3>"), ("a[NSt]|BY", "<2>"), ("<[^>]*>", "|"), ("\\|[^|][^|]*\\|", "-")]

main :: IO ()
main = do
  text <- B.readFile "input.txt"
  let sq = replace (compile ">[^\n]*\n|\n") B.empty text
  mapM_ (\v -> putStrLn (v ++ " " ++ show (count (compile v) sq))) variants
  let s = foldl (\acc (p, r) -> replace (compile p) (B.pack r) acc) sq subst
  putStrLn ("\n" ++ show (B.length text) ++ "\n" ++ show (B.length sq) ++ "\n" ++ show (B.length s))

-- knucleotide: the benchmarks game's k-nucleotide on input.txt (FASTA):
-- the >THREE sequence (upper-cased) and its k-mers counted in a
-- Data.Map.Strict of ByteString slices for k = 1, 2, 3, 4, 6, 12, 18
-- (containers has no hash map; unordered-containers is not GHC's);
-- prints the 1-mers and 2-mers by count (then by name) and the counts of
-- five sequences.  (Counts, not the game's percentages.)
module Main (main) where

import qualified Data.ByteString.Char8 as B
import Data.Char (toUpper)
import Data.List (foldl', sortBy)
import qualified Data.Map.Strict as M
import Data.Ord (comparing, Down (..))

count :: B.ByteString -> Int -> M.Map B.ByteString Int
count s k = foldl' (\m i -> M.insertWith (+) (B.take k (B.drop i s)) 1 m) M.empty [0 .. B.length s - k]

main :: IO ()
main = do
  text <- B.readFile "input.txt"
  let (_, rest) = B.breakSubstring (B.pack ">THREE") text
      body = B.takeWhile (/= '>') (B.drop 1 (B.dropWhile (/= '\n') rest))
      sq = B.map toUpper (B.filter (/= '\n') body)
  mapM_ (\k -> do
          mapM_ (\(name, c) -> putStrLn (B.unpack name ++ " " ++ show c)) (sortBy (comparing (Down . snd) <> comparing fst) (M.toList (count sq k)))
          putStrLn "") [1, 2]
  mapM_ (\s -> putStrLn (show (M.findWithDefault 0 (B.pack s) (count sq (length s))) ++ "\t" ++ s)) ["GGT", "GGTA", "GGTATT", "GGTATTTTAATT", "GGTATTTTAATTTATAGT"]

{-# LANGUAGE BangPatterns #-}
-- str_words: words split at ' ' and '\n' (ByteString), counted in a Data.Map.Strict.
import qualified Data.ByteString.Char8 as B
import qualified Data.Map.Strict as M
import Data.List (foldl')

main :: IO ()
main = do
  s <- B.readFile "input.txt"
  let ws = filter (not . B.null) (B.splitWith (\c -> c == ' ' || c == '\n') s)
      (n, m) = foldl' (\(!k, !acc) w -> (k + 1, M.insertWith (+) w (1 :: Int) acc)) (0 :: Int, M.empty) ws
      (_, best, total) = foldl' (\(!j, !b, !t) c -> (j + 1, max b c, (t + (j + 1) * c) `mod` 1000000007))
                                (0 :: Int, 0, 0) (M.elems m)
  putStrLn ("words " ++ show n)
  putStrLn ("distinct " ++ show (M.size m))
  putStrLn ("max " ++ show best)
  putStrLn ("check " ++ show total)

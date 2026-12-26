{-# LANGUAGE BangPatterns #-}
-- map_str: Data.Map.Strict (persistent, weight-balanced), ByteString keys "k<decimal>".
import qualified Data.Map.Strict as M
import qualified Data.ByteString.Char8 as B

key :: Int -> B.ByteString
key y = B.pack ('k' : show (y `mod` (2 * n)))

n :: Int
n = 1000000

next :: Int -> Int
next x = x * 48271 `mod` 2147483647

main :: IO ()
main = do
  let fill !i !x !m | i >= n = (x, m)
                    | otherwise = let y = next x in fill (i + 1) y (M.insert (key y) i m)
      (x0, m) = fill 0 42 M.empty
      probe !i !x !h !s | i >= n = (h, s)
                        | otherwise = let y = next x in case M.lookup (key y) m of
                            Just v -> probe (i + 1) y (h + 1) (s + v)
                            Nothing -> probe (i + 1) y h s
      (hits, total) = probe (0 :: Int) x0 (0 :: Int) 0
  putStrLn ("size " ++ show (M.size m))
  putStrLn ("hits " ++ show hits)
  putStrLn ("sum " ++ show total)

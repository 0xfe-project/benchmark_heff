{-# LANGUAGE BangPatterns #-}
-- generator: each generator a lazy list, zipped (GHC may fuse them).
import Data.List (foldl')

n :: Int
n = 80000000

squares :: [Int]
squares = [(i * i) `mod` 1000 | i <- [0 .. n - 1]]

randoms :: [Int]
randoms = map (`mod` 1000) (take n (drop 1 (iterate' (\x -> x * 48271 `mod` 2147483647) 42)))
  where iterate' f x = x `seq` (x : iterate' f (f x))

data Acc = Acc !Int !Int

main :: IO ()
main = do
  let Acc s a = foldl' (\(Acc s' a') (x, y) -> Acc (s' + x * y) (if x > y then a' + 1 else a')) (Acc 0 0) (zip squares randoms)
  putStrLn ("sum " ++ show s)
  putStrLn ("above " ++ show a)

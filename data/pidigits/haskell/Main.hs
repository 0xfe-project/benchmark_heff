-- pidigits: the benchmarks game's pidigits, N = 5000 digits of pi by the
-- unbounded spigot (Gibbons) on Integers; ten digits a line, then a tab,
-- ':' and how many so far.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

n :: Int
n = 5000

digits :: [Integer]
digits = go 0 0 1 1
  where
    go :: Integer -> Integer -> Integer -> Integer -> [Integer]
    go !k0 !acc0 !den0 !num0 =
      let k = k0 + 1
          k2 = k * 2 + 1
          acc = (acc0 + num0 * 2) * k2
          den = den0 * k2
          num = num0 * k
      in if num > acc then go k acc den num
         else let (d, r) = (num * 3 + acc) `quotRem` den
              in if r + num >= den then go k acc den num
                 else d : go k ((acc - den * d) * 10) den (num * 10)

main :: IO ()
main = mapM_ line (chunks (take n digits) 10)
  where
    chunks [] _ = []
    chunks ds i = let (a, b) = splitAt 10 ds in (a, min i n) : chunks b (i + 10)
    line (ds, i) = let s = concatMap show ds in putStrLn (s ++ replicate (10 - length s) ' ' ++ "\t:" ++ show i)

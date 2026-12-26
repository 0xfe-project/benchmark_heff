{-# LANGUAGE BangPatterns #-}
-- closures: R rounds; each makes K fresh closures (a list of \v -> ...
-- capturing j and r, map over [0 .. k-1]), threads x through them with
-- foldl', composes them into one g (closures capturing closures, a foldl'
-- of \v -> f (g v) from id) and adds g r to the total.
module Main (main) where

import Data.List (foldl')

k, rounds, m :: Int
k = 1000
rounds = 20000
m = 1000003

oneRound :: Int -> Int -> (Int, Int)
oneRound r x0 =
  let fs = map (\j v -> (v * (j `mod` 7 + 1) + j + r) `mod` m) [0 .. k - 1]
      x = foldl' (\acc f -> f acc) x0 fs
      g = foldl' (\h f -> \v -> f (h v)) id fs
   in (x, g r)

main :: IO ()
main = do
  let go !r !x !total
        | r >= rounds = (x, total)
        | otherwise =
            let (x', y) = oneRound r x
             in go (r + 1) x' ((total + y) `mod` m)
      (x, total) = go 0 1 0
  putStrLn ("x " ++ show x)
  putStrLn ("total " ++ show total)

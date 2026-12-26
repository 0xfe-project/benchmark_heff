-- list_pipeline: lists, map / filter / foldl' (GHC may fuse the stages).
import Data.List (foldl')

n, rounds :: Int
n = 1000000
rounds = 100

pipeline :: Int -> Int
pipeline r =
  let xs = [0 .. n - 1]
      ys = map (\x -> (x * x + r) `mod` 1000003) xs
      zs = filter (\y -> y `mod` 3 /= 0) ys
      ws = map (\z -> z * 2 + 1) zs
   in foldl' (+) 0 ws + length zs

main :: IO ()
main = putStrLn ("total " ++ show (foldl' (\acc r -> acc + pipeline r) 0 [0 .. rounds - 1]))

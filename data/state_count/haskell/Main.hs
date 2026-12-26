{-# LANGUAGE BangPatterns #-}
-- state_count: Control.Monad.State.Strict (mtl), get / put.
import Control.Monad.State.Strict

n :: Int
n = 80000000

counting :: Int -> State Int Int
counting !i
  | i >= n = get
  | otherwise = do
      s <- get
      put $! (s * 31 + i) `mod` 1000003
      counting (i + 1)

main :: IO ()
main = putStrLn ("state " ++ show (evalState (counting 0) 1))

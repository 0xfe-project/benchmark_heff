{-# LANGUAGE BangPatterns #-}
-- resume_nontail: Control.Monad.Cont (mtl), Cont Int.  A loop down from n
-- performs op i at each step and answers 10 at 0; op captures the rest
-- of the loop and works on what it gives: op x = cont (\k -> operator x
-- (k ())).  The resumptions are not in tail position, so they nest n
-- deep.  R runs, at n = N + r `mod` 7, summed.
import Control.Monad.Cont

n :: Int
n = 10000

rounds :: Int
rounds = 20000

operator :: Int -> Int -> Int
operator x y = abs (x - 503 * y + 37) `mod` 1009

op :: Int -> Cont Int ()
op x = cont (\k -> operator x (k ()))

loop :: Int -> Cont Int Int
loop i
  | i == 0 = return 10
  | otherwise = do
      op i
      loop (i - 1)

runOnce :: Int -> Int
runOnce count = runCont (loop count) id

main :: IO ()
main = print (go 0 0)
  where
    go !r !acc
      | r >= rounds = acc
      | otherwise = go (r + 1) (acc + runOnce (n + r `mod` 7))

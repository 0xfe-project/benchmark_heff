{-# LANGUAGE BangPatterns #-}
{-# OPTIONS_GHC -fno-full-laziness #-}
-- product_early: Control.Monad.Except (mtl), Except Int.  The product of
-- a list [N, N-1 .. 1, 0] (built once) by non-tail recursion, abandoned
-- at the 0 by throwError 0, runExcept giving its value.  R times, each
-- answer plus r summed.
-- (-fno-full-laziness: else GHC floats `productOf xs` out of the loop,
-- computed once.)
import Control.Monad.Except

n :: Int
n = 10000

rounds :: Int
rounds = 10000

product' :: [Int] -> Except Int Int
product' [] = return 1
product' (y : ys)
  | y == 0 = throwError 0
  | otherwise = do
      p <- product' ys
      return $! y * p

productOf :: [Int] -> Int
productOf xs = either id id (runExcept (product' xs))

main :: IO ()
main = do
  let xs = [n, n - 1 .. 0]
      go !r !acc
        | r >= rounds = acc
        | otherwise = go (r + 1) (acc + productOf xs + r)
  print (go 0 0)

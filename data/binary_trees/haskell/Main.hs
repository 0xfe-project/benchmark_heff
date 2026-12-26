{-# LANGUAGE BangPatterns #-}
{-# OPTIONS_GHC -fno-full-laziness #-}
-- binary_trees: a data type with strict fields, one capability
-- (-fno-full-laziness: else GHC floats `make d` out of the loop, built once).
import Control.Monad (forM_)
import Data.Bits (shiftL)

data Tree = Leaf | Node !Tree !Tree

maxDepth :: Int
maxDepth = 18

make :: Int -> Tree
make 0 = Node Leaf Leaf
make d = Node (make (d - 1)) (make (d - 1))

check :: Tree -> Int
check Leaf = 0
check (Node l r) = 1 + check l + check r

main :: IO ()
main = do
  putStrLn ("stretch tree of depth " ++ show (maxDepth + 1) ++ "\t check: " ++ show (check (make (maxDepth + 1))))
  let long = make maxDepth
  long `seq` return ()
  forM_ [4, 6 .. maxDepth] $ \d -> do
    let iters = 1 `shiftL` (maxDepth - d + 4) :: Int
        go :: Int -> Int -> Int
        go 0 !c = c
        go i !c = go (i - 1) (c + check (make d))
    putStrLn (show iters ++ "\t trees of depth " ++ show d ++ "\t check: " ++ show (go iters 0))
  putStrLn ("long lived tree of depth " ++ show maxDepth ++ "\t check: " ++ show (check long))

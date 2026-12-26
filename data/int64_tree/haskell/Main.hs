{-# LANGUAGE BangPatterns #-}
-- int64_tree: an immutable unbalanced binary search tree, strict fields
-- (the Int64 key unpacked), inserted into by path copying, as the heff
-- version does.
import Data.Int (Int64)

data Tree = Leaf | Node !Tree {-# UNPACK #-} !Int64 !Tree

count :: Int
count = 1000000

next :: Int64 -> Int64
next x = x * 6364136223846793005 + 1442695040888963407

insert :: Int64 -> Tree -> Tree
insert !k Leaf = Node Leaf k Leaf
insert !k t@(Node l m r)
  | k < m = Node (insert k l) m r
  | m < k = Node l m (insert k r)
  | otherwise = t

member :: Int64 -> Tree -> Bool
member !_ Leaf = False
member !k (Node l m r)
  | k < m = member k l
  | m < k = member k r
  | otherwise = True

sumT :: Int64 -> Tree -> Int64
sumT !acc Leaf = acc
sumT !acc (Node l k r) = sumT (sumT acc l + k) r

build :: Int -> Int64 -> Tree -> Tree
build !i !x !t
  | i == count = t
  | otherwise = let y = next x in build (i + 1) y (insert y t)

found :: Tree -> Int -> Int64 -> Int -> Int
found t !i !x !n
  | i == count = n
  | otherwise = let y = next x in found t (i + 1) y (if member y t then n + 1 else n)

main :: IO ()
main = do
  let t = build 0 1 Leaf
      hits = found t 0 1 0 + found t 0 2 0
  putStrLn ("check " ++ show hits ++ " " ++ show (sumT 0 t))

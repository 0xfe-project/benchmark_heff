{-# LANGUAGE BangPatterns #-}
-- rbtree_ck: the Perceus paper's rbtree-ck benchmark.  rbtree's red-black
-- tree (Okasaki's insertion, as Koka's rbtree.kk writes it) from Int keys
-- to Bools, the keys N-1, N-2, .., 0 inserted in that order (the value of
-- key k is k `mod` 10 == 0), but every FREQ-th tree made (the 0th, the
-- FREQ-th, ..) kept in a list, newest first, so the old versions share
-- nodes with the new ones.  Prints the list's length, then the count of
-- True values in its head (the newest kept) and in its last (the oldest).
-- A data type with strict fields, a new node per construction (GC'd); the
-- kept versions a Haskell list.
module Main (main) where

data Color = Red | Black

data Tree = Node !Color !Tree !Int !Bool !Tree | Leaf

n :: Int
n = 1000000

freq :: Int
freq = 10

isRed :: Tree -> Bool
isRed (Node Red _ _ _ _) = True
isRed _ = False

balanceLeft :: Tree -> Int -> Bool -> Tree -> Tree
balanceLeft l k v r = case l of
  Node _ (Node Red lx kx vx rx) ky vy ry -> Node Red (Node Black lx kx vx rx) ky vy (Node Black ry k v r)
  Node _ ly ky vy (Node Red lx kx vx rx) -> Node Red (Node Black ly ky vy lx) kx vx (Node Black rx k v r)
  Node _ lx kx vx rx -> Node Black (Node Red lx kx vx rx) k v r
  Leaf -> Leaf

balanceRight :: Tree -> Int -> Bool -> Tree -> Tree
balanceRight l k v r = case r of
  Node _ (Node Red lx kx vx rx) ky vy ry -> Node Red (Node Black l k v lx) kx vx (Node Black rx ky vy ry)
  Node _ lx kx vx (Node Red ly ky vy ry) -> Node Red (Node Black l k v lx) kx vx (Node Black ly ky vy ry)
  Node _ lx kx vx rx -> Node Black l k v (Node Red lx kx vx rx)
  Leaf -> Leaf

ins :: Tree -> Int -> Bool -> Tree
ins t k v = case t of
  Node Red l kx vx r
    | k < kx -> Node Red (ins l k v) kx vx r
    | k == kx -> Node Red l k v r
    | otherwise -> Node Red l kx vx (ins r k v)
  Node Black l kx vx r
    | k < kx -> if isRed l then balanceLeft (ins l k v) kx vx r else Node Black (ins l k v) kx vx r
    | k == kx -> Node Black l k v r
    | isRed r -> balanceRight l kx vx (ins r k v)
    | otherwise -> Node Black l kx vx (ins r k v)
  Leaf -> Node Red Leaf k v Leaf

setBlack :: Tree -> Tree
setBlack (Node _ l k v r) = Node Black l k v r
setBlack t = t

insert :: Tree -> Int -> Bool -> Tree
insert t k v = if isRed t then setBlack (ins t k v) else ins t k v

fold :: (Int -> Bool -> b -> b) -> b -> Tree -> b
fold _ acc Leaf = acc
fold f acc (Node _ l k v r) = let !acc' = f k v (fold f acc l) in fold f acc' r

-- tree i made: key k = n-1-i inserted into t; every freq-th kept
makeAux :: Int -> Tree -> [Tree] -> [Tree]
makeAux i !t kept
  | i >= n = kept
  | otherwise =
      let k = n - 1 - i
          !t1 = insert t k (k `mod` 10 == 0)
       in makeAux (i + 1) t1 (if i `mod` freq == 0 then t1 : kept else kept)

count :: Tree -> Int
count = fold (\_ v r -> if v then r + 1 else r) 0

main :: IO ()
main = do
  let kept = makeAux 0 Leaf []
  print (length kept)
  case kept of
    newest : _ -> print (count newest) >> print (count (last kept))
    [] -> return ()

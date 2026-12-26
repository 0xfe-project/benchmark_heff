{-# LANGUAGE BangPatterns #-}
-- tree_explore: Control.Monad.Cont over Control.Monad.State.Strict (mtl),
-- ContT [Int] (State Int).  At each node: b <- choose; s <- get; put
-- (operator s v); operator v (the explored subtree b chose).  A leaf gives
-- the state.  choose captures the rest of the path and runs it twice,
-- with True then False, appending the two lists (multi-shot); the State
-- is under the ContT, so the state is not restored between the branches.
-- 10 rounds on a depth-N tree whose subtrees are shared, each starting
-- from the maximum of the last one's paths.
import Control.Monad.Cont
import Control.Monad.State.Strict
import Data.List (foldl')

n :: Int
n = 21

data Tree = Leaf | Node Tree !Int Tree

make :: Int -> Tree
make 0 = Leaf
make k = let t = make (k - 1) in Node t k t

operator :: Int -> Int -> Int
operator x y = abs (x - 503 * y + 37) `mod` 1009

type M = ContT [Int] (State Int)

choose :: M Bool
choose = ContT (\k -> (++) <$> k True <*> k False)

explore :: Tree -> M Int
explore Leaf = get
explore (Node l v r) = do
  b <- choose
  s <- get
  put $! operator s v
  x <- explore (if b then l else r)
  return $! operator v x

-- one round: the paths from the state s0, their maximum
oneRound :: Tree -> Int -> Int
oneRound t s0 = case runState (runContT (explore t) (\x -> return [x])) s0 of
  (x : xs, _) -> foldl' max x xs
  ([], s) -> s

main :: IO ()
main = do
  let t = make n
  print (foldl' (\s _ -> oneRound t s) 0 [1 .. 10 :: Int])

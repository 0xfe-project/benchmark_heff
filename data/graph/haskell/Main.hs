-- graph: a random directed graph of 1M nodes and 5M weighted edges (u, v,
-- w drawn from MINSTD, x = x * 48271 mod 2147483647 from 42: u and v
-- x mod V, w x mod 100 + 1; adjacency lists by accumArray, in that order),
-- a breadth-first search from node 0 (level by level) and Dijkstra's
-- shortest paths from node 0 (a Data.Set of (distance, node) as the
-- priority queue, distances in an IntMap).  Prints for each how many
-- nodes it reached, the sum and the largest of their depths or distances.
module Main (main) where

import Data.Array
import qualified Data.IntMap.Strict as IM
import qualified Data.IntSet as IS
import Data.List (foldl')
import qualified Data.Set as S

nv, ne :: Int
nv = 1000000
ne = 5000000

main :: IO ()
main = do
  let xs = tail (iterate (\x -> x * 48271 `mod` 2147483647) 42)
      triples (u : v : w : rest) = (u `mod` nv, (v `mod` nv, w `mod` 100 + 1)) : triples rest
      triples _ = []
      adj = fmap reverse (accumArray (flip (:)) [] (0, nv - 1) (take ne (triples xs))) :: Array Int [(Int, Int)]
      bfs seen frontier d acc
        | null frontier = acc
        | otherwise =
            let (seen', next) = foldl' (\(s, nx) u -> foldl' (\(s', nx') (v, _) -> if IS.member v s' then (s', nx') else (IS.insert v s', v : nx')) (s, nx) (adj ! u)) (seen, []) frontier
            in bfs seen' (reverse next) (d + 1) ((d, length frontier) : acc)
      levels = bfs (IS.singleton 0) [0] 0 []
      dijkstra dist pq = case S.minView pq of
        Nothing -> dist
        Just ((d, u), pq')
          | d > IM.findWithDefault maxBound u dist -> dijkstra dist pq'
          | otherwise ->
              let (dist', pq'') = foldl' (\(dm, q) (v, w) -> let nd = d + w in if nd < IM.findWithDefault maxBound v dm then (IM.insert v nd dm, S.insert (nd, v) q) else (dm, q)) (dist, pq') (adj ! u)
              in dijkstra dist' pq''
      dist = dijkstra (IM.singleton 0 0) (S.singleton (0, 0))
  putStrLn ("bfs reached " ++ show (sum (map snd levels)) ++ " depthsum " ++ show (sum [d * c | (d, c) <- levels]) ++ " maxdepth " ++ show (fst (head levels)))
  putStrLn ("dijkstra reached " ++ show (IM.size dist) ++ " distsum " ++ show (sum (IM.elems dist)) ++ " maxdist " ++ show (maximum (IM.elems dist)))

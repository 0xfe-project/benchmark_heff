{-# LANGUAGE BangPatterns #-}
-- lru_cache: an LRU cache of C entries from Int keys to a use count,
-- driven by N accesses whose keys come from MINSTD (x = x * 48271 `mod`
-- 2147483647, from 7): r `mod` 4 == 0 picks (r `div` 4) `mod` 1000000,
-- else (r `div` 4) `mod` 100000.  A hit bumps the count and makes the
-- entry the most recently used; a miss evicts the least recently used one
-- when full (evsum += key * count) and inserts the key with count 1.  At
-- the end check = sum over the entries, most recently used first, of
-- (rank + 1) * (key + count), mod P.
-- Pure: an IntMap from key to (stamp, count) and an IntMap from stamp to
-- key, stamps from a global counter, so the smallest stamp is the least
-- recently used; a foldl' over the accesses with a strict state record.
import Data.IntMap.Strict (IntMap)
import qualified Data.IntMap.Strict as IM
import Data.List (foldl')

capacity, n, p :: Int
capacity = 200000
n = 10000000
p = 1000000007

data Entry = Entry !Int !Int -- stamp, count

data Lru = Lru
  { entries :: !(IntMap Entry) -- key -> (stamp, count)
  , order :: !(IntMap Int) -- stamp -> key
  , size :: !Int
  , stamp :: !Int
  , hits :: !Int
  , misses :: !Int
  , evictions :: !Int
  , evsum :: !Int
  }

next :: Int -> Int
next x = x * 48271 `mod` 2147483647

keyOf :: Int -> Int
keyOf r
  | r `mod` 4 == 0 = (r `div` 4) `mod` 1000000
  | otherwise = (r `div` 4) `mod` 100000

access :: Lru -> Int -> Lru
access lru key =
  let now = stamp lru
   in case IM.lookup key (entries lru) of
        Just (Entry old c) ->
          lru
            { entries = IM.insert key (Entry now (c + 1)) (entries lru)
            , order = IM.insert now key (IM.delete old (order lru))
            , stamp = now + 1
            , hits = hits lru + 1
            }
        Nothing ->
          let full = size lru == capacity
              evicted
                | full =
                    let ((_, k), order') = IM.deleteFindMin (order lru)
                        Entry _ c = entries lru IM.! k
                     in lru
                          { entries = IM.delete k (entries lru)
                          , order = order'
                          , size = size lru - 1
                          , evictions = evictions lru + 1
                          , evsum = (evsum lru + k * c) `mod` p
                          }
                | otherwise = lru
           in evicted
                { entries = IM.insert key (Entry now 1) (entries evicted)
                , order = IM.insert now key (order evicted)
                , size = size evicted + 1
                , stamp = now + 1
                , misses = misses lru + 1
                }

main :: IO ()
main = do
  let keys = map keyOf (take n (drop 1 (iterate next 7)))
      lru = foldl' access (Lru IM.empty IM.empty 0 0 0 0 0 0) keys
      countOf k = let Entry _ c = entries lru IM.! k in c
      -- (descending stamps: the most recently used first)
      check =
        foldl'
          (\acc (rank, k) -> (acc + rank * (k + countOf k)) `mod` p)
          0
          (zip [1 ..] (map snd (IM.toDescList (order lru))))
  putStrLn ("hits " ++ show (hits lru))
  putStrLn ("misses " ++ show (misses lru))
  putStrLn ("evictions " ++ show (evictions lru))
  putStrLn ("evsum " ++ show (evsum lru))
  putStrLn ("check " ++ show check)

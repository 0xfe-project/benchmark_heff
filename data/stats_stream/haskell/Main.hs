-- stats_stream: N MINSTD samples folded into running statistics, as a
-- typical Haskell programmer writes it: the samples a lazy list
-- (take n (drop 1 (iterate next 3))) consumed by foldl' with a state
-- record holding a Stats record of strict fields (updated by record update
-- syntax), a Data.IntMap.Strict of CatStats (insertWith), an IntMap
-- histogram (insertWith (+)), and a Data.Sequence window (|> and viewl).
import Data.List (foldl')
import qualified Data.IntMap.Strict as IM
import Data.Sequence (Seq, ViewL (..), viewl, (|>))
import qualified Data.Sequence as Seq

n, w, p :: Int
n = 100000000
w = 1000
p = 1000000007

data Stats = Stats
  { count :: !Int, total :: !Int, sumsq :: !Int, minv :: !Int, maxv :: !Int
  , run :: !Int, longest :: !Int, lastv :: !Int }

data CatStats = CatStats { cn :: !Int, csum :: !Int, cmax :: !Int }

data St = St
  { stats :: !Stats
  , cats :: !(IM.IntMap CatStats)
  , hist :: !(IM.IntMap Int)
  , window :: !(Seq Int)
  , wsum :: !Int, wtotal :: !Int, wmax :: !Int }

next :: Int -> Int
next x = x * 48271 `mod` 2147483647

addStats :: Stats -> Int -> Stats
addStats s v =
  let r = if v > lastv s then run s + 1 else 1
   in s { count = count s + 1
        , total = total s + v
        , sumsq = (sumsq s + v * v) `mod` p
        , minv = min (minv s) v
        , maxv = max (maxv s) v
        , run = r
        , longest = max (longest s) r
        , lastv = v }

addCat :: CatStats -> CatStats -> CatStats
addCat new old = old { cn = cn old + cn new, csum = csum old + csum new, cmax = max (cmax old) (cmax new) }

step :: St -> Int -> St
step st x =
  let v = x `mod` 10000
      c = x `div` 10000 `mod` 16
      (win, ws)
        | Seq.length (window st) == w, (old :< rest) <- viewl (window st) = (rest |> v, wsum st - old + v)
        | otherwise = (window st |> v, wsum st + v)
      full = Seq.length win == w
   in st { stats = addStats (stats st) v
         , cats = IM.insertWith addCat c (CatStats 1 v v) (cats st)
         , hist = IM.insertWith (+) (v `div` 100) 1 (hist st)
         , window = win
         , wsum = ws
         , wtotal = if full then (wtotal st + ws) `mod` p else wtotal st
         , wmax = if full then max (wmax st) ws else wmax st }

main :: IO ()
main = do
  let st0 = St (Stats 0 0 0 10000 (-1) 0 0 (-1)) IM.empty IM.empty Seq.empty 0 0 0
      st = foldl' step st0 (take n (drop 1 (iterate next 3)))
      s = stats st
      k = foldl' (\a (c, cs) -> (a + (c + 1) * ((cn cs + csum cs `mod` p + cmax cs) `mod` p)) `mod` p) 0 (IM.toList (cats st))
      h = foldl' (\a (b, m) -> (a + (b + 1) * m) `mod` p) 0 (IM.toList (hist st))
  putStr $ unlines
    [ "count " ++ show (count s), "total " ++ show (total s), "sumsq " ++ show (sumsq s)
    , "min " ++ show (minv s), "max " ++ show (maxv s), "longest " ++ show (longest s)
    , "cats " ++ show k, "hist " ++ show h, "wtotal " ++ show (wtotal st), "wmax " ++ show (wmax st) ]

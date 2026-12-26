{-# LANGUAGE BangPatterns #-}
-- particles: immutable records (strict fields) in a list, a new list each
-- step (map, forced), with record update syntax.
import Data.List (foldl')

data P = P { px :: !Int, py :: !Int, pvx :: !Int, pvy :: !Int, hits :: !Int }

count, steps :: Int
count = 1000
steps = 400000

move :: P -> P
move p0 =
  let vy = pvy p0 - 1
      p1 = p0 { px = px p0 + pvx p0, py = py p0 + vy, pvy = vy }
      p2 | px p1 < 0 = p1 { px = negate (px p1), pvx = negate (pvx p1), hits = hits p1 + 1 }
         | px p1 >= 100000 = p1 { px = 199998 - px p1, pvx = negate (pvx p1), hits = hits p1 + 1 }
         | otherwise = p1
   in if py p2 < 0 then p2 { py = negate (py p2), pvy = negate (pvy p2) * 9 `quot` 10, hits = hits p2 + 1 } else p2

forceList :: [P] -> [P]
forceList ps = foldr seq () ps `seq` ps

run :: Int -> [P] -> [P]
run !t ps | t >= steps = ps
          | otherwise = run (t + 1) (forceList (map move ps))

main :: IO ()
main = do
  let ps0 = [P (k * 7919 `mod` 100000) (k * 104729 `mod` 100000) (k `mod` 201 - 100) (k `mod` 151 - 75) 0 | k <- [0 .. count - 1]]
      s = foldl' (\a p -> a + px p + 3 * py p + 7 * hits p + abs (pvx p) + abs (pvy p)) 0 (run 0 ps0)
  putStrLn ("check " ++ show s)

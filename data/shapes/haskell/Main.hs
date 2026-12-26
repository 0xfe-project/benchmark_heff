{-# LANGUAGE BangPatterns #-}
-- shapes: strict-field (unpacked Double) constructors in a list, a new
-- list each pass (map, forced), as the heff version does.
import Data.List (foldl')

data Shape
  = Circle {-# UNPACK #-} !Double
  | Rect {-# UNPACK #-} !Double {-# UNPACK #-} !Double
  | Tri {-# UNPACK #-} !Double {-# UNPACK #-} !Double {-# UNPACK #-} !Double

count, passes :: Int
count = 1000
passes = 100000

area :: Shape -> Double
area (Circle r) = pi' * r * r
area (Rect w h) = w * h
area (Tri a b c) = let s = (a + b + c) * 0.5 in sqrt (s * (s - a) * (s - b) * (s - c))

perimeter :: Shape -> Double
perimeter (Circle r) = 2.0 * pi' * r
perimeter (Rect w h) = 2.0 * (w + h)
perimeter (Tri a b c) = a + b + c

pi' :: Double
pi' = 3.141592653589793

scale :: Double -> Shape -> Shape
scale f (Circle r) = Circle (r * f)
scale f (Rect w h) = Rect (w * f) (h * f)
scale f (Tri a b c) = Tri (a * f) (b * f) (c * f)

start :: Int -> Shape
start k
  | k `mod` 3 == 0 = Circle (1.0 + fromIntegral (k `mod` 17) * 0.25)
  | k `mod` 3 == 1 = Rect (1.0 + fromIntegral (k `mod` 13) * 0.5) (2.0 + fromIntegral (k `mod` 7) * 0.25)
  | otherwise = let t = fromIntegral (k `mod` 5) * 0.5 in Tri (3.0 + t) (4.0 + t) (5.0 + t)

forceList :: [Shape] -> [Shape]
forceList ss = foldr seq () ss `seq` ss

run :: Int -> Double -> [Shape] -> Double
run !p !acc ss
  | p == passes = acc
  | otherwise =
      let f = if even p then 1.25 else 0.8
       in run (p + 1) (foldl' (\a s -> a + area s + perimeter s) acc ss) (forceList (map (scale f) ss))

main :: IO ()
main = putStrLn ("check " ++ show (floor (run 0 0.0 (map start [0 .. count - 1])) :: Int))

{-# LANGUAGE BangPatterns #-}
-- opt_floats: a Maybe Double and an Either Int64 Double, made and taken
-- apart at once.
import Data.Bits (xor)
import Data.Int (Int64)

steps :: Int
steps = 50000000

next :: Int64 -> Int64
next x = x * 6364136223846793005 + 1442695040888963407

ratio :: Int -> Maybe Double
ratio i = if i `mod` 7 == 0 then Nothing else Just (fromIntegral (i `mod` 1000) / fromIntegral (i `mod` 7))

pick :: Int64 -> Int -> Either Int64 Double
pick x i = if i `mod` 3 == 0 then Left x else Right (fromIntegral (i `mod` 512) * 0.25)

orZero :: Maybe Double -> Double
orZero = maybe 0.0 id

nothings :: Int -> Maybe Double -> Int
nothings n Nothing = n + 1
nothings n (Just _) = n

lefts :: Int64 -> Either Int64 Double -> Int64
lefts acc (Left n) = acc `xor` n
lefts acc (Right _) = acc

rights :: Double -> Either Int64 Double -> Double
rights acc (Left _) = acc
rights acc (Right f) = acc + f

loop :: Int -> Int64 -> Int64 -> Double -> Int -> (Int64, Double, Int)
loop !i !x !ints !floats !noth
  | i == steps = (ints, floats, noth)
  | otherwise =
      let y = next x
          e = pick y i
          m = ratio i
       in loop (i + 1) y (lefts ints e) (rights (floats + orZero m) e) (nothings noth m)

main :: IO ()
main = do
  let (ints, floats, noth) = loop 0 1 0 0.0 0
  putStrLn ("check " ++ show ints ++ " " ++ show (floor floats :: Int) ++ " " ++ show noth)

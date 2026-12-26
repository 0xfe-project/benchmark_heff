-- nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
-- 0.01, the bodies in one mutable unboxed array (7 doubles a body: x, y, z,
-- vx, vy, vz, mass), updated in place as the imperative versions do.
-- Prints the energy before and after, each as round(e * 1e9).  (A pure
-- version, a list of records as heff's, is ../haskell-pure.)
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Control.Monad (forM_)
import Data.Array.Base (unsafeRead, unsafeWrite)
import Data.Array.IO (IOUArray, newListArray)

steps :: Int
steps = 10000000

nb :: Int
nb = 5

piD, solarMass, daysPerYear :: Double
piD = 3.141592653589793
solarMass = 4.0 * piD * piD
daysPerYear = 365.24

planet :: Double -> Double -> Double -> Double -> Double -> Double -> Double -> [Double]
planet x y z vx vy vz m = [x, y, z, vx * daysPerYear, vy * daysPerYear, vz * daysPerYear, m * solarMass]

planets :: [[Double]]
planets =
  [ planet 4.84143144246472090 (-1.16032004402742839) (-0.103622044471123109) 0.00166007664274403694 0.00769901118419740425 (-0.0000690460016972063023) 0.000954791938424326609
  , planet 8.34336671824457987 4.12479856412430479 (-0.403523417114321381) (-0.00276742510726862411) 0.00499852801234917238 0.0000230417297573763929 0.000285885980666130812
  , planet 12.8943695621391310 (-15.1111514016986312) (-0.223307578892655734) 0.00296460137564761618 0.00237847173959480950 (-0.0000296589568540237556) 0.0000436624404335156298
  , planet 15.3796971148509165 (-25.9193146099879641) 0.179258772950371181 0.00268067772490389322 0.00162824170038242295 (-0.0000951592254519715870) 0.0000515138902046611451
  ]

momentum :: Int -> Double
momentum k = go planets 0.0
  where
    go [] !p = p
    go (b : bs) !p = go bs (p + (b !! k) * (b !! 6))

type Bodies = IOUArray Int Double

rd :: Bodies -> Int -> Int -> IO Double
rd a i f = unsafeRead a (i * 7 + f)
{-# INLINE rd #-}

wr :: Bodies -> Int -> Int -> Double -> IO ()
wr a i f = unsafeWrite a (i * 7 + f)
{-# INLINE wr #-}

advance :: Bodies -> Double -> IO ()
advance a dt = do
  forM_ [0 .. nb - 1] $ \i ->
    forM_ [i + 1 .. nb - 1] $ \j -> do
      bx <- rd a i 0; by <- rd a i 1; bz <- rd a i 2; bm <- rd a i 6
      ox <- rd a j 0; oy <- rd a j 1; oz <- rd a j 2; om <- rd a j 6
      let dx = bx - ox
          dy = by - oy
          dz = bz - oz
          d2 = dx * dx + dy * dy + dz * dz
          mag = dt / (d2 * sqrt d2)
      bvx <- rd a i 3; bvy <- rd a i 4; bvz <- rd a i 5
      wr a i 3 (bvx - dx * om * mag); wr a i 4 (bvy - dy * om * mag); wr a i 5 (bvz - dz * om * mag)
      ovx <- rd a j 3; ovy <- rd a j 4; ovz <- rd a j 5
      wr a j 3 (ovx + dx * bm * mag); wr a j 4 (ovy + dy * bm * mag); wr a j 5 (ovz + dz * bm * mag)
  forM_ [0 .. nb - 1] $ \i -> do
    bx <- rd a i 0; by <- rd a i 1; bz <- rd a i 2
    bvx <- rd a i 3; bvy <- rd a i 4; bvz <- rd a i 5
    wr a i 0 (bx + dt * bvx); wr a i 1 (by + dt * bvy); wr a i 2 (bz + dt * bvz)

energy :: Bodies -> IO Double
energy a = goI 0 0.0
  where
    goI !i !e
      | i >= nb = pure e
      | otherwise = do
          bm <- rd a i 6; bvx <- rd a i 3; bvy <- rd a i 4; bvz <- rd a i 5
          e' <- goJ i (i + 1) (e + 0.5 * bm * (bvx * bvx + bvy * bvy + bvz * bvz))
          goI (i + 1) e'
    goJ !i !j !e
      | j >= nb = pure e
      | otherwise = do
          bx <- rd a i 0; by <- rd a i 1; bz <- rd a i 2; bm <- rd a i 6
          ox <- rd a j 0; oy <- rd a j 1; oz <- rd a j 2; om <- rd a j 6
          let dx = bx - ox
              dy = by - oy
              dz = bz - oz
          goJ i (j + 1) (e - bm * om / sqrt (dx * dx + dy * dy + dz * dz))

nano :: Double -> Integer
nano e = floor (e * 1000000000.0 + 0.5)

main :: IO ()
main = do
  let sun = [0, 0, 0, 0.0 - momentum 3 / solarMass, 0.0 - momentum 4 / solarMass, 0.0 - momentum 5 / solarMass, solarMass]
  a <- newListArray (0, nb * 7 - 1) (concat (sun : planets)) :: IO Bodies
  e0 <- energy a
  let loop :: Int -> IO ()
      loop 0 = pure ()
      loop k = advance a 0.01 >> loop (k - 1)
  loop steps
  e1 <- energy a
  putStrLn (show (nano e0) ++ " " ++ show (nano e1))

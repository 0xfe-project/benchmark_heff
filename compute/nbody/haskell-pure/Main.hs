-- nbody: the benchmarks game's n-body (plain scalar version), STEPS steps of
-- 0.01.  The bodies are an immutable list of strict records, each step a new
-- one, the pairs visited in the imperative double loop's order (i < j), as
-- heff's version does.  Prints the energy before and after, each as
-- round(e * 1e9).
{-# LANGUAGE BangPatterns #-}
module Main (main) where

steps :: Int
steps = 10000000

data Body = Body {x, y, z, vx, vy, vz, mass :: !Double}

piD, solarMass, daysPerYear :: Double
piD = 3.141592653589793
solarMass = 4.0 * piD * piD
daysPerYear = 365.24

planet :: Double -> Double -> Double -> Double -> Double -> Double -> Double -> Body
planet x' y' z' vx' vy' vz' m =
  Body x' y' z' (vx' * daysPerYear) (vy' * daysPerYear) (vz' * daysPerYear) (m * solarMass)

planets :: [Body]
planets =
  [ planet 4.84143144246472090 (-1.16032004402742839) (-0.103622044471123109) 0.00166007664274403694 0.00769901118419740425 (-0.0000690460016972063023) 0.000954791938424326609
  , planet 8.34336671824457987 4.12479856412430479 (-0.403523417114321381) (-0.00276742510726862411) 0.00499852801234917238 0.0000230417297573763929 0.000285885980666130812
  , planet 12.8943695621391310 (-15.1111514016986312) (-0.223307578892655734) 0.00296460137564761618 0.00237847173959480950 (-0.0000296589568540237556) 0.0000436624404335156298
  , planet 15.3796971148509165 (-25.9193146099879641) 0.179258772950371181 0.00268067772490389322 0.00162824170038242295 (-0.0000951592254519715870) 0.0000515138902046611451
  ]

momentum :: (Body -> Double) -> [Body] -> Double -> Double
momentum _ [] !p = p
momentum v (b : bs) !p = momentum v bs (p + v b * mass b)

start :: [Body]
start =
  Body 0 0 0 (0.0 - momentum vx planets 0.0 / solarMass) (0.0 - momentum vy planets 0.0 / solarMass)
    (0.0 - momentum vz planets 0.0 / solarMass) solarMass
    : planets

pull :: Double -> Body -> [Body] -> (Body, [Body])
pull _ b [] = (b, [])
pull dt b (o : os) =
  let dx = x b - x o
      dy = y b - y o
      dz = z b - z o
      d2 = dx * dx + dy * dy + dz * dz
      mag = dt / (d2 * sqrt d2)
      !b2 = b {vx = vx b - dx * mass o * mag, vy = vy b - dy * mass o * mag, vz = vz b - dz * mass o * mag}
      !o2 = o {vx = vx o + dx * mass b * mag, vy = vy o + dy * mass b * mag, vz = vz o + dz * mass b * mag}
      (!b3, rest) = pull dt b2 os
   in (b3, o2 : rest)

velocities :: Double -> [Body] -> [Body]
velocities _ [] = []
velocities dt (b : bs) = let (!b2, rest) = pull dt b bs in b2 : velocities dt rest

move :: Double -> Body -> Body
move dt b = b {x = x b + dt * vx b, y = y b + dt * vy b, z = z b + dt * vz b}

-- (each step's list forced whole before the next)
run :: Int -> [Body] -> [Body]
run 0 bs = bs
run k bs = let bs' = map (move 0.01) (velocities 0.01 bs) in forceAll bs' `seq` run (k - 1) bs'

forceAll :: [Body] -> ()
forceAll [] = ()
forceAll (b : bs) = b `seq` forceAll bs

potential :: Body -> [Body] -> Double -> Double
potential _ [] !e = e
potential b (o : os) !e =
  let dx = x b - x o
      dy = y b - y o
      dz = z b - z o
   in potential b os (e - mass b * mass o / sqrt (dx * dx + dy * dy + dz * dz))

energy :: [Body] -> Double -> Double
energy [] !e = e
energy (b : bs) !e = energy bs (potential b bs (e + 0.5 * mass b * (vx b * vx b + vy b * vy b + vz b * vz b)))

nano :: Double -> Integer
nano e = floor (e * 1000000000.0 + 0.5)

main :: IO ()
main = putStrLn (show (nano (energy start 0.0)) ++ " " ++ show (nano (energy (run steps start) 0.0)))

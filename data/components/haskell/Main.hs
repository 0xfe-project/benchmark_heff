{-# LANGUAGE BangPatterns #-}
-- components: a pipeline of K components of six kinds behind one
-- interface, T ticks of a MINSTD value pushed through it.  Objects as
-- closures: a Component is a record of its step function, which returns
-- the output and the component's next self; smart constructors carry the
-- state (Delay's ring of 4 kept as the queue of its four values, oldest
-- first).  The shared Stats is pure, threaded through every step with x
-- (mapAccumL over the list each tick); Threshold's onFire is a closure
-- capturing a that updates it, Map's f a closure capturing a and b.
-- Strict fields and forcing the new list each tick keep thunks from
-- piling up.
import Data.List (mapAccumL)

k, t, m :: Int
k = 1000
t = 100000
m = 1000003

next :: Int -> Int
next s = s * 48271 `mod` 2147483647

data Stats = Stats {fired :: !Int, firedSum :: !Int}

data Step = Step !Stats !Int !Component

newtype Component = Component {step :: Stats -> Int -> Step}

counter :: Int -> Component
counter !n = Component $ \s x -> let n' = n + 1 in Step s ((x + n') `mod` m) (counter n')

scale :: Int -> Component
scale a = self
  where
    self = Component $ \s x -> Step s (x * a `mod` m) self

accumulate :: Int -> Component
accumulate !acc = Component $ \s x -> let acc' = (acc + x) `mod` m in Step s acc' (accumulate acc')

threshold :: Int -> (Int -> Stats -> Stats) -> Component
threshold limit onFire = self
  where
    self = Component $ \s x -> Step (if x > limit then onFire x s else s) x self

delay :: Int -> Int -> Int -> Int -> Component
delay !d0 !d1 !d2 !d3 = Component $ \s x -> Step s d0 (delay d1 d2 d3 x)

mapC :: (Int -> Int) -> Component
mapC f = self
  where
    self = Component $ \s x -> Step s (f x) self

make :: Int -> Component
make r = case r `mod` 6 of
  0 -> counter 0
  1 -> scale a
  2 -> accumulate 0
  3 -> threshold (a * 1000) (\x (Stats f fs) -> Stats (f + 1) ((fs + x * a) `mod` m))
  4 -> delay 0 0 0 0
  _ -> mapC (\v -> (v * a + b) `mod` m)
  where
    a = r `div` 6 `mod` 1000 + 1
    b = r `div` 6000 `mod` 1000

data Acc = Acc !Stats !Int

stepAll :: Acc -> [Component] -> (Acc, [Component])
stepAll = mapAccumL (\(Acc s x) c -> case step c s x of Step s' x' c' -> (Acc s' x', c'))

forceList :: [a] -> ()
forceList = foldr seq ()

run :: Int -> Int -> Int -> Stats -> [Component] -> (Int, Stats)
run !i !seed !total !s cs
  | i == t = (total, s)
  | otherwise =
      let seed' = next seed
          (acc@(Acc s' x), cs') = stepAll (Acc s (seed' `mod` m)) cs
       in acc `seq` forceList cs' `seq` run (i + 1) seed' ((total + x) `mod` m) s' cs'

main :: IO ()
main = do
  let (seed, pipeline) = mapAccumL (\s _ -> let s' = next s in (s', make s')) 11 [1 .. k]
      (total, Stats f fs) = run 0 seed 0 (Stats 0 0) pipeline
  putStrLn ("total " ++ show total)
  putStrLn ("fired " ++ show f)
  putStrLn ("firedsum " ++ show fs)

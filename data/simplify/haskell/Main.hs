-- simplify: random expression trees (constants, x, +, -, *, negation;
-- drawn from MINSTD, x = x * 48271 mod 2147483647 from 42), each one's
-- derivative by x (raw, sharing its subtrees), then that simplified bottom
-- up by rewriting (constant folding mod 1000003, x+0, x*1, x*0, --x); the
-- sizes of the three and the simplified one's value at x = 3 summed over
-- the trees.  Nodes a data type (strict fields), matched; the generator's
-- state threaded by hand.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

data E = Const !Int | Var | Add !E !E | Sub !E !E | Mul !E !E | Neg !E

m :: Int
m = 1000003

nextR :: Int -> Int
nextR x = x * 48271 `mod` 2147483647

gen :: Int -> Int -> (E, Int)
gen d s0 =
  let x = nextR s0
  in if d == 0 || x `mod` 6 == 0
       then let y = nextR x in (if y `mod` 3 == 0 then Var else Const (y `mod` 10), y)
       else case x `mod` 4 of
         0 -> let (a, s1) = gen (d - 1) x in (Neg a, s1)
         op -> let (a, s1) = gen (d - 1) x
                   (b, s2) = gen (d - 1) s1
               in (if op == 1 then Add a b else if op == 2 then Sub a b else Mul a b, s2)

deriv :: E -> E
deriv (Const _) = Const 0
deriv Var = Const 1
deriv (Add a b) = Add (deriv a) (deriv b)
deriv (Sub a b) = Sub (deriv a) (deriv b)
deriv (Mul a b) = Add (Mul (deriv a) b) (Mul a (deriv b))
deriv (Neg a) = Neg (deriv a)

add, sub, mul :: E -> E -> E
add (Const x) (Const y) = Const ((x + y) `mod` m)
add (Const 0) b = b
add a (Const 0) = a
add a b = Add a b
sub (Const x) (Const y) = Const ((x - y) `mod` m)
sub a (Const 0) = a
sub a b = Sub a b
mul (Const x) (Const y) = Const (x * y `mod` m)
mul (Const 0) _ = Const 0
mul _ (Const 0) = Const 0
mul (Const 1) b = b
mul a (Const 1) = a
mul a b = Mul a b

neg :: E -> E
neg (Const x) = Const ((m - x) `mod` m)
neg (Neg y) = y
neg a = Neg a

simplify :: E -> E
simplify (Add a b) = add (simplify a) (simplify b)
simplify (Sub a b) = sub (simplify a) (simplify b)
simplify (Mul a b) = mul (simplify a) (simplify b)
simplify (Neg a) = neg (simplify a)
simplify e = e

size :: E -> Int
size (Add a b) = 1 + size a + size b
size (Sub a b) = 1 + size a + size b
size (Mul a b) = 1 + size a + size b
size (Neg a) = 1 + size a
size _ = 1

value :: E -> Int
value (Const c) = c
value Var = 3
value (Add a b) = (value a + value b) `mod` m
value (Sub a b) = (value a - value b) `mod` m
value (Mul a b) = value a * value b `mod` m
value (Neg a) = (m - value a) `mod` m

main :: IO ()
main = do
  let go :: Int -> Int -> Int -> Int -> Int -> Int -> String
      go 0 _ !se !sd !ss !ev = "trees 3000 sizes " ++ show se ++ " " ++ show sd ++ " " ++ show ss ++ " eval " ++ show ev
      go t s !se !sd !ss !ev =
        let (e, s') = gen 14 s
            d = deriv e
            r = simplify d
        in go (t - 1) s' (se + size e) (sd + size d) (ss + size r) ((ev + value r) `mod` m)
  putStrLn (go (3000 :: Int) 42 0 0 0 0)

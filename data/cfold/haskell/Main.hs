-- cfold: the Perceus paper's cfold benchmark.  An expression tree made by
-- mk 21 1 (mk 0 v is Var 1 if v == 0 else Val v; else
-- Add (mk (n-1) (v+1)) (mk (n-1) (max (v-1) 0))), evaluated (Var as 0);
-- then reassociated (the sums and products made right-leaning chains),
-- constant folded bottom up, and evaluated again.  Prints both values.
-- A data type with strict fields matched by nested patterns, a new node
-- per construction (GC'd); GHC's stack grows on the heap as deep as the
-- 2^21-long chains need.
module Main (main) where

data Expr = Var !Int | Val !Int | Add !Expr !Expr | Mul !Expr !Expr

d :: Int
d = 21

mk :: Int -> Int -> Expr
mk 0 v = if v == 0 then Var 1 else Val v
mk n v = Add (mk (n - 1) (v + 1)) (mk (n - 1) (max (v - 1) 0))

appendAdd :: Expr -> Expr -> Expr
appendAdd (Add e1 e2) e3 = Add e1 (appendAdd e2 e3)
appendAdd e0 e3 = Add e0 e3

appendMul :: Expr -> Expr -> Expr
appendMul (Mul e1 e2) e3 = Mul e1 (appendMul e2 e3)
appendMul e0 e3 = Mul e0 e3

reassoc :: Expr -> Expr
reassoc (Add e1 e2) = appendAdd (reassoc e1) (reassoc e2)
reassoc (Mul e1 e2) = appendMul (reassoc e1) (reassoc e2)
reassoc e = e

cfold :: Expr -> Expr
cfold (Add e1 e2) =
  case (cfold e1, cfold e2) of
    (Val a, Val b) -> Val (a + b)
    (Val a, Add e (Val b)) -> Add (Val (a + b)) e
    (Val a, Add (Val b) e) -> Add (Val (a + b)) e
    (a, b) -> Add a b
cfold (Mul e1 e2) =
  case (cfold e1, cfold e2) of
    (Val a, Val b) -> Val (a * b)
    (Val a, Mul e (Val b)) -> Mul (Val (a * b)) e
    (Val a, Mul (Val b) e) -> Mul (Val (a * b)) e
    (a, b) -> Mul a b
cfold e = e

eval :: Expr -> Int
eval (Var _) = 0
eval (Val v) = v
eval (Add a b) = eval a + eval b
eval (Mul a b) = eval a * eval b

main :: IO ()
main = do
  let e = mk d 1
  print (eval e)
  print (eval (cfold (reassoc e)))

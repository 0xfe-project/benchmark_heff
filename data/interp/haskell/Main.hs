-- interp: a tree-walking interpreter of a small functional language
-- (numbers, variables, +, -, <, if, one-parameter lambdas, application,
-- letrec of a function), environments as linked (name, value, next) cells
-- searched by name, closures capturing them; runs fib 30 and tak 22 16 8
-- (curried: each partial application a closure).  The AST a data type,
-- matched.
module Main (main) where

data Expr = Num !Int | Var String | Add Expr Expr | Sub Expr Expr | Lt Expr Expr | If Expr Expr Expr
          | Lam String Expr | App Expr Expr | LetRec String String Expr Expr

data Value = I !Int | Clo (Maybe String) String Expr Env
data Env = Nil | Cell String Value Env

lookupEnv :: Env -> String -> Value
lookupEnv Nil name = error ("unbound " ++ name)
lookupEnv (Cell n v next) name = if n == name then v else lookupEnv next name

num :: Value -> Int
num (I n) = n
num _ = error "not a number"

eval :: Expr -> Env -> Value
eval (Num n) _ = I n
eval (Var name) env = lookupEnv env name
eval (Add a b) env = I (num (eval a env) + num (eval b env))
eval (Sub a b) env = I (num (eval a env) - num (eval b env))
eval (Lt a b) env = I (if num (eval a env) < num (eval b env) then 1 else 0)
eval (If c t f) env = if num (eval c env) /= 0 then eval t env else eval f env
eval (Lam p body) env = Clo Nothing p body env
eval (App f a) env = case eval f env of
  fv@(Clo rec p body cenv) ->
    let av = eval a env
        inner = case rec of
          Nothing -> Cell p av cenv
          Just name -> Cell p av (Cell name fv cenv)
    in av `seq` eval body inner
  I _ -> error "not a function"
eval (LetRec name p body rest) env = eval rest (Cell name (Clo (Just name) p body env) env)

app :: Expr -> [Expr] -> Expr
app = foldl App

main :: IO ()
main = do
  let fib = LetRec "fib" "n" (If (Lt (Var "n") (Num 2)) (Var "n") (Add (app (Var "fib") [Sub (Var "n") (Num 1)]) (app (Var "fib") [Sub (Var "n") (Num 2)]))) (app (Var "fib") [Num 30])
      takBody = If (Lt (Var "y") (Var "x"))
        (app (Var "tak") [ app (Var "tak") [Sub (Var "x") (Num 1), Var "y", Var "z"]
                         , app (Var "tak") [Sub (Var "y") (Num 1), Var "z", Var "x"]
                         , app (Var "tak") [Sub (Var "z") (Num 1), Var "x", Var "y"] ])
        (Var "z")
      tak = LetRec "tak" "x" (Lam "y" (Lam "z" takBody)) (app (Var "tak") [Num 22, Num 16, Num 8])
  putStrLn ("fib " ++ show (num (eval fib Nil)))
  putStrLn ("tak " ++ show (num (eval tak Nil)))

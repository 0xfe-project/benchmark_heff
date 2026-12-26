{-# LANGUAGE BangPatterns #-}
-- exn_loop: Control.Monad.Except (mtl): throwError / catchError in Except Int.
import Control.Monad.Except

n :: Int
n = 200000000

validate :: Int -> Except Int Int
validate i = if i `mod` 3 == 0 then throwError (i `mod` 7) else return (i `mod` 1000)
{-# NOINLINE validate #-}

loop :: Int -> Int -> Except Int Int
loop !i !acc
  | i >= n = return acc
  | otherwise = do
      v <- validate i `catchError` (\e -> return (0 - e))
      loop (i + 1) (acc + v)

main :: IO ()
main = case runExcept (loop 0 0) of
  Left e -> putStrLn ("uncaught " ++ show e)
  Right x -> putStrLn ("sum " ++ show x)

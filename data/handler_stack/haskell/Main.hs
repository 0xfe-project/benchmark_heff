{-# LANGUAGE BangPatterns #-}
-- handler_stack: an mtl stack of four transformers --
-- ReaderT Int (WriterT (Sum Int) (StateT Int (Except Int))), the writer
-- the CPS one (Control.Monad.Writer.CPS), the state strict.
import Control.Monad.Reader
import Control.Monad.Writer.CPS
import Control.Monad.State.Strict
import Control.Monad.Except
import Data.Monoid (Sum (..))
import Control.Monad (when)
import Control.Monad.Trans.Writer.CPS (runWriterT)

n :: Int
n = 30000000

type M = ReaderT Int (WriterT (Sum Int) (StateT Int (Except Int)))

step :: Int -> M Int
step i = do
  k <- ask
  s <- get
  let !s2 = (s * k + i) `mod` 1000003
  put s2
  when (s2 `mod` 10 == 0) (tell (Sum s2))
  (if s2 `mod` 13 == 0 then throwError s2 else return 1) `catchError` (\e -> return (0 - e `mod` 5))

loop :: Int -> Int -> M Int
loop !i !acc
  | i >= n = return acc
  | otherwise = do
      r <- step i
      loop (i + 1) (acc + r)

main :: IO ()
main = case runExcept (runStateT (runWriterT (runReaderT (loop 0 0) 7)) 1) of
  Left e -> putStrLn ("uncaught " ++ show e)
  Right ((acc, Sum told), st) -> do
    putStrLn ("acc " ++ show acc)
    putStrLn ("state " ++ show st)
    putStrLn ("told " ++ show told)

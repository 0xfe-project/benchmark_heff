{-# LANGUAGE BangPatterns #-}
-- parsing_dollars: an mtl stack, one transformer per effect:
-- StateT Feed (ExceptT () (State Int)).  read is the feeder's strict
-- StateT (its i, j: for i in 1..n, a '\n' then i '$'s, then one more
-- '\n'; past that it stops), stop is throwError () (ExceptT: the parse
-- abandoned), emit adds to the State Int under them (modify').
import Control.Monad.State.Strict
import Control.Monad.Except

n :: Int
n = 30000

data Feed = Feed !Int !Int

type P = StateT Feed (ExceptT () (State Int))

stop :: P a
stop = throwError ()

readC :: P Char
readC = do
  Feed i j <- get
  if i > n
    then stop
    else
      if j == 0
        then do
          put (Feed (i + 1) (i + 1))
          return '\n'
        else do
          put (Feed i (j - 1))
          return '$'

emit :: Int -> P ()
emit a = lift (lift (modify' (+ a)))

parse :: Int -> P ()
parse !a = do
  c <- readC
  case c of
    '$' -> parse (a + 1)
    '\n' -> do
      emit a
      parse 0
    _ -> stop

main :: IO ()
main = print (execState (runExceptT (evalStateT (parse 0) (Feed 0 0))) 0)

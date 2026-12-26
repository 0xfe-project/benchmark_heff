-- nqueens_amb: the N queens' solutions counted with amb in the list
-- monad: picking a row is [1 .. size] (its bind runs the rest of the
-- placement once for every row: multi-shot), failing is guard's empty
-- list.  `place size column` places the columns before it, picks a row,
-- and checks it against the queens placed so far (a list, the latest
-- first); the solutions are counted by length.
import Control.Monad (guard)

n :: Int
n = 13

safe :: Int -> Int -> [Int] -> Bool
safe _ _ [] = True
safe queen diag (q : qs) =
  queen /= q && queen /= q + diag && queen /= q - diag && safe queen (diag + 1) qs

place :: Int -> Int -> [[Int]]
place _ 0 = return []
place size column = do
  rest <- place size (column - 1)
  next <- [1 .. size]
  guard (safe next 1 rest)
  return (next : rest)

main :: IO ()
main = print (length (place n n))

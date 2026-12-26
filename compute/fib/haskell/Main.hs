-- fib: the doubly recursive Fibonacci, fib N, on Int.
module Main (main) where

n :: Int
n = 40

fib :: Int -> Int
fib k = if k < 2 then k else fib (k - 1) + fib (k - 2)

main :: IO ()
main = print (fib n)

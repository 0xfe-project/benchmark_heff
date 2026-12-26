-- ackermann: Ackermann's function A(3, 10) by its plain recursion (deep:
-- some 8000 frames, 44M calls).
module Main (main) where

ack :: Int -> Int -> Int
ack 0 n = n + 1
ack m 0 = ack (m - 1) 1
ack m n = ack (m - 1) (ack m (n - 1))

main :: IO ()
main = putStrLn ("ack(3,10) = " ++ show (ack 3 10))

{-# LANGUAGE BangPatterns, DeriveFunctor #-}
-- handler_sieve: a free monad (written here) of one operation, Prime e,
-- and an interpreter per prime.  primes i n a asks Prime i; when i is
-- prime it adds i and goes on under one more interpreter, which answers
-- False for a multiple of i and otherwise asks Prime e of the
-- interpreters outside it, resuming with their answer (a deep handler).
-- The outermost answers True.  So the interpreters stack pi(N) deep, and
-- a query walks them newest first until a divisor.
import Control.Monad (ap, liftM)

n :: Int
n = 40000

data PrimeF k = Prime !Int (Bool -> k) deriving Functor

data Free f a = Pure a | Free (f (Free f a))

instance Functor f => Functor (Free f) where
  fmap = liftM

instance Functor f => Applicative (Free f) where
  pure = Pure
  (<*>) = ap

instance Functor f => Monad (Free f) where
  Pure x >>= k = k x
  Free m >>= k = Free (fmap (>>= k) m)

isPrime :: Int -> Free PrimeF Bool
isPrime e = Free (Prime e Pure)

-- the handler of prime p: a multiple of p is not prime; of anything else
-- the handlers outside are asked
sieving :: Int -> Free PrimeF a -> Free PrimeF a
sieving _ (Pure x) = Pure x
sieving p (Free (Prime e k))
  | e `mod` p == 0 = sieving p (k False)
  | otherwise = Free (Prime e (sieving p . k))

-- the outermost handler: everything is prime
believing :: Free PrimeF a -> a
believing (Pure x) = x
believing (Free (Prime _ k)) = believing (k True)

primes :: Int -> Int -> Int -> Free PrimeF Int
primes i count !a
  | i >= count = return a
  | otherwise = do
      b <- isPrime i
      if b
        then sieving i (primes (i + 1) count (a + i))
        else primes (i + 1) count a

main :: IO ()
main = print (believing (primes 2 n 0))

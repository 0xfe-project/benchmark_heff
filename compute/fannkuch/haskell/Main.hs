-- fannkuch: the benchmarks game's fannkuch-redux, sequential: every
-- permutation of 0..N-1 (in the game's order), each one's flips counted;
-- the checksum (flips added for even permutations, subtracted for odd) and
-- the most flips.  Unboxed mutable arrays (Data.Array.IO), as the game's
-- Haskell entries use.
{-# LANGUAGE BangPatterns #-}
module Main (main) where

import Control.Monad
import Data.Array.IO
import Data.Array.Base (unsafeRead, unsafeWrite)

n :: Int
n = 10

main :: IO ()
main = do
  perm1 <- newListArray (0, n - 1) [0 .. n - 1] :: IO (IOUArray Int Int)
  perm <- newArray (0, n - 1) 0 :: IO (IOUArray Int Int)
  count <- newArray (0, n - 1) 0 :: IO (IOUArray Int Int)
  let flipsOf !f = do
        k <- unsafeRead perm 0
        if k == 0 then return f else do
          let rev i j = when (i < j) $ do
                a <- unsafeRead perm i
                b <- unsafeRead perm j
                unsafeWrite perm i b
                unsafeWrite perm j a
                rev (i + 1) (j - 1)
          rev 0 k
          flipsOf (f + 1)
      -- (the next permutation from r up; Nothing at the end)
      advance !r
        | r == n = return Nothing
        | otherwise = do
            p0 <- unsafeRead perm1 0
            forM_ [0 .. r - 1] $ \i -> unsafeRead perm1 (i + 1) >>= unsafeWrite perm1 i
            unsafeWrite perm1 r p0
            c <- unsafeRead count r
            unsafeWrite count r (c - 1)
            if c - 1 > 0 then return (Just r) else advance (r + 1)
      loop !r0 !maxf !chk !pc = do
        let fill r = if r == 1 then return 1 else unsafeWrite count (r - 1) r >> fill (r - 1)
        r <- fill r0
        forM_ [0 .. n - 1] $ \i -> unsafeRead perm1 i >>= unsafeWrite perm i
        f <- flipsOf (0 :: Int)
        let maxf' = max maxf f
            chk' = if even pc then chk + f else chk - f
        next <- advance r
        case next of
          Nothing -> putStrLn (show chk' ++ "\nPfannkuchen(" ++ show n ++ ") = " ++ show maxf')
          Just r' -> loop r' maxf' chk' (pc + 1 :: Int)
  loop n 0 0 0

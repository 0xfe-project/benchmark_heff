-- numfmt: 1M integers and 1M floats formatted into one text by a
-- ByteString Builder, each on a line (intDec, and Numeric's showFFloat
-- (Just 6)): the integers x - 1073741823, the floats ((x mod 2000001) -
-- 1000000) / 64 with six decimals (each exact in binary and in six
-- decimals, so no rounding is asked of any formatter), x drawn from MINSTD
-- (x = x * 48271 mod 2147483647, from 42), an integer and then a float each
-- step; prints the text's length and byte sum.
module Main (main) where

import qualified Data.ByteString as BS
import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Lazy as BL
import Numeric (showFFloat)

n :: Int
n = 1000000

main :: IO ()
main = do
  let xs = take (2 * n) (tail (iterate (\x -> x * 48271 `mod` 2147483647) 42)) :: [Int]
      line (i, x)
        | even i = BB.intDec (x - 1073741823) <> BB.char7 '\n'
        | otherwise = BB.string7 (showFFloat (Just 6) (fromIntegral (x `mod` 2000001 - 1000000) / 64.0 :: Double) "\n")
      out = BL.toStrict (BB.toLazyByteString (foldMap line (zip [0 :: Int ..] xs)))
  putStrLn ("numbers " ++ show (2 * n) ++ " bytes " ++ show (BS.length out) ++ " sum " ++ show (BS.foldl' (\s c -> s + fromIntegral c) (0 :: Int) out))

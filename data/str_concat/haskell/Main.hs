{-# LANGUAGE BangPatterns #-}
-- str_concat: a ByteString Builder for s; fields as ByteString slices
-- (consed, last first); t by intercalate.
import qualified Data.ByteString.Char8 as B
import qualified Data.ByteString as BS
import qualified Data.ByteString.Builder as BB
import qualified Data.ByteString.Lazy as BL
import Data.List (foldl')

n :: Int
n = 10000000

main :: IO ()
main = do
  let s = BL.toStrict (BB.toLazyByteString (mconcat [BB.intDec ((i * 7919) `mod` 1000003) <> BB.char7 ',' | i <- [0 .. n - 1]]))
      pieces = init (B.split ',' s)
      (h, fields) = foldl' (\(!acc, fs) f -> ((acc * 31 + B.length f + fromIntegral (BS.head f)) `mod` 1000000007, f : fs)) (0 :: Int, []) pieces
      t = B.intercalate (B.pack ";") fields
      sample = sum [fromIntegral (BS.index t i) :: Int | i <- [0, 1000 .. B.length t - 1]]
  putStrLn ("len_s " ++ show (B.length s))
  putStrLn ("fields " ++ show (length fields))
  putStrLn ("hash " ++ show h)
  putStrLn ("len_t " ++ show (B.length t))
  putStrLn ("sample " ++ show sample)

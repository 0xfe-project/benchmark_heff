{-# LANGUAGE BangPatterns #-}
module Main (main) where

import qualified Data.ByteString as B
import qualified Data.ByteString.Unsafe as BU
import Network.Socket
import Network.Socket.ByteString (recv, sendAll)
import System.Environment (getArgs)

size, cycleLength :: Int
size = 64
cycleLength = 95

pattern' :: B.ByteString
pattern' = B.pack [fromIntegral (32 + j `rem` cycleLength) | j <- [0 .. cycleLength + size - 1]]

readExactly :: Socket -> IO B.ByteString
readExactly connection = recv connection size >>= go
  where
    go have
      | B.length have == size = pure have
      | otherwise = do
          more <- recv connection (size - B.length have)
          if B.null more then ioError (userError "connection closed") else go (have <> more)

exchange :: Socket -> Int -> IO (Int, Int)
exchange connection rounds = go 0 0 0
  where
    go !i !bytes !checksum
      | i == rounds = pure (bytes, checksum)
      | otherwise = do
          sendAll connection (BU.unsafeTake size (BU.unsafeDrop (i `rem` cycleLength) pattern'))
          reply <- readExactly connection
          go (i + 1) (bytes + B.length reply) (checksum + fromIntegral (BU.unsafeIndex reply (i `rem` size)))

main :: IO ()
main = do
  [host, port, count] <- getArgs
  address : _ <- getAddrInfo (Just defaultHints {addrSocketType = Stream}) (Just host) (Just port)
  connection <- socket (addrFamily address) Stream defaultProtocol
  setSocketOption connection NoDelay 1
  connect connection (addrAddress address)
  let rounds = read count
  (bytes, checksum) <- exchange connection rounds
  close connection
  putStrLn ("rounds " ++ show rounds ++ " bytes " ++ show bytes ++ " sum " ++ show checksum)

-- A minimal HTTP/1.1 client over one TCP connection kept alive (the
-- `network` package's sockets: GHC's libraries have no HTTP client),
-- Content-Length bodies only, as the Rust and OCaml clients.
{-# LANGUAGE OverloadedStrings #-}
module Http (Conn, open, get) where

import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import Data.IORef
import Network.Socket
import Network.Socket.ByteString (recv, sendAll)

data Conn = Conn { sock :: Socket, host :: B.ByteString, rest :: IORef B.ByteString }

-- | A connection to the host:port of `http://host:port`.
open :: String -> IO Conn
open base = do
  let hp = takeWhile (/= '/') (drop (length ("http://" :: String)) base)
      (h, p) = break (== ':') hp
  addr : _ <- getAddrInfo (Just defaultHints { addrSocketType = Stream }) (Just h) (Just (drop 1 p))
  s <- socket (addrFamily addr) Stream defaultProtocol
  setSocketOption s NoDelay 1
  connect s (addrAddress addr)
  Conn s (BC.pack hp) <$> newIORef B.empty

more :: Conn -> IO B.ByteString
more c = do
  x <- recv (sock c) 65536
  if B.null x then ioError (userError "connection closed") else return x

-- (the bytes up to the end of the head, the rest kept)
readHead :: Conn -> B.ByteString -> IO B.ByteString
readHead c buf = case B.breakSubstring "\r\n\r\n" buf of
  (h, t) | not (B.null t) -> writeIORef (rest c) (B.drop 4 t) >> return h
  _ -> more c >>= readHead c . B.append buf

-- (n bytes, the rest kept)
readBody :: Conn -> Int -> IO B.ByteString
readBody c n = do
  have <- readIORef (rest c)
  if B.length have >= n
    then writeIORef (rest c) (B.drop n have) >> return (B.take n have)
    else go [have] (n - B.length have)
  where
    go acc 0 = writeIORef (rest c) B.empty >> return (B.concat (reverse acc))
    go acc k = do
      x <- more c
      if B.length x > k
        then writeIORef (rest c) (B.drop k x) >> return (B.concat (reverse (B.take k x : acc)))
        else go (x : acc) (k - B.length x)

-- | The body of GET `path`.
get :: Conn -> String -> IO B.ByteString
get c path = do
  sendAll (sock c) (B.concat ["GET ", BC.pack path, " HTTP/1.1\r\nHost: ", host c, "\r\n\r\n"])
  h <- readIORef (rest c) >>= readHead c
  let status : headers = BC.lines (BC.filter (/= '\r') h)
  if not ("HTTP/1.1 200" `B.isPrefixOf` status) then ioError (userError (BC.unpack status)) else return ()
  let len = head ([read (BC.unpack (BC.dropWhile (== ' ') (B.drop 1 v)))
                  | l <- headers, let (k, v) = BC.break (== ':') l, BC.map toLower' k == "content-length"] ++ [0])
  readBody c len
  where toLower' ch = if ch >= 'A' && ch <= 'Z' then toEnum (fromEnum ch + 32) else ch

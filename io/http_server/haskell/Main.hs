{-# LANGUAGE BangPatterns #-}
{-# LANGUAGE OverloadedStrings #-}
module Main (main) where

import Control.Exception (IOException, try)
import qualified Data.ByteString as B
import Data.ByteString.Builder (byteString, intDec, toLazyByteString)
import qualified Data.ByteString.Char8 as BC
import qualified Data.ByteString.Lazy as BL
import Data.Char (toLower)
import Network.Socket
import Network.Socket.ByteString (recv, sendAll)
import System.Environment (getArgs)
import System.Exit (exitSuccess)

data Tally = Tally {plaintext :: !Int, json :: !Int, bytes :: !Int}

data Request = Request {target :: !B.ByteString, closes :: !Bool}

greeting :: B.ByteString
greeting = "Hello, World!"

readHead :: Socket -> B.ByteString -> IO (Maybe (B.ByteString, B.ByteString))
readHead connection buffer = case B.breakSubstring "\r\n\r\n" buffer of
  (h, rest) | not (B.null rest) -> pure (Just (h, B.drop 4 rest))
  _ -> do
    more <- recv connection 65536
    if B.null more then pure Nothing else readHead connection (buffer <> more)

parseHead :: B.ByteString -> Maybe Request
parseHead h = case map (BC.dropWhileEnd (== '\r')) (BC.lines h) of
  first : headers | ["GET", path, "HTTP/1.1"] <- BC.words first -> Just (Request path (any asksClose headers))
  _ -> Nothing
  where
    asksClose line =
      let (name, value) = BC.break (== ':') line
       in BC.map toLower name == "connection" && BC.map toLower (BC.strip (B.drop 1 value)) == "close"

respond :: Socket -> B.ByteString -> B.ByteString -> B.ByteString -> IO ()
respond connection status kind body =
  sendAll connection . BL.toStrict . toLazyByteString $
    "HTTP/1.1 " <> byteString status <> "\r\nContent-Type: " <> byteString kind
      <> "\r\nContent-Length: " <> intDec (B.length body) <> "\r\n\r\n" <> byteString body

answer :: Socket -> B.ByteString -> Tally -> IO Tally
answer connection path tally
  | path == "/plaintext" = do
      respond connection "200 OK" "text/plain" greeting
      pure tally {plaintext = plaintext tally + 1, bytes = bytes tally + B.length greeting}
  | Just (i, _) <- B.stripPrefix "/json/" path >>= BC.readInt = do
      let body = BL.toStrict (toLazyByteString ("{\"id\":" <> intDec i <> ",\"message\":\"" <> byteString greeting <> "\"}"))
      respond connection "200 OK" "application/json" body
      pure tally {json = json tally + 1, bytes = bytes tally + B.length body}
  | path == "/quit" = do
      putStrLn ("plaintext " ++ show (plaintext tally) ++ " json " ++ show (json tally) ++ " bytes " ++ show (bytes tally))
      exitSuccess
  | otherwise = tally <$ respond connection "404 Not Found" "text/plain" "not found"

serve :: Socket -> B.ByteString -> Tally -> IO Tally
serve connection buffer !tally = do
  received <- readHead connection buffer
  case received of
    Just (h, rest) | Just request <- parseHead h -> do
      tally' <- answer connection (target request) tally
      if closes request then pure tally' else serve connection rest tally'
    _ -> pure tally

acceptAll :: Socket -> Tally -> IO ()
acceptAll listener tally = do
  (connection, _) <- accept listener
  setSocketOption connection NoDelay 1
  served <- try (serve connection B.empty tally) :: IO (Either IOException Tally)
  close connection
  acceptAll listener (either (const tally) id served)

main :: IO ()
main = do
  [port] <- getArgs
  address : _ <- getAddrInfo (Just defaultHints {addrSocketType = Stream}) (Just "127.0.0.1") (Just port)
  listener <- socket (addrFamily address) Stream defaultProtocol
  setSocketOption listener ReuseAddr 1
  bind listener (addrAddress address)
  listen listener 128
  acceptAll listener (Tally 0 0 0)

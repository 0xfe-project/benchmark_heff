-- smallfiles: N small files made in DIR (file i: "file i\n", i % 50 + 1
-- times), the directory listed (sorted), each read back, each removed,
-- and DIR removed.  `main DIR N`.
module Main (main) where

import Control.Monad (forM, forM_)
import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import Data.List (sort)
import System.Directory (createDirectoryIfMissing, listDirectory, removeDirectory, removeFile)
import System.Environment (getArgs)
import System.FilePath ((</>))
import Text.Printf (printf)

main :: IO ()
main = do
  [dir, ns] <- getArgs
  let n = read ns :: Int
  createDirectoryIfMissing True dir
  forM_ [0 .. n - 1] $ \i ->
    B.writeFile (dir </> ("f" ++ show i ++ ".txt")) (BC.concat (replicate (i `mod` 50 + 1) (BC.pack ("file " ++ show i ++ "\n"))))
  names <- sort <$> listDirectory dir
  sizes <- forM names $ \name -> B.length <$> B.readFile (dir </> name)
  forM_ names $ \name -> removeFile (dir </> name)
  removeDirectory dir
  printf "files %d listed %d bytes %d removed %d\n" n (length names) (sum sizes) (length names)

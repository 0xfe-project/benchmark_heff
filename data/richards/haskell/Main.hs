{-# LANGUAGE BangPatterns #-}

module Main (main) where

import Data.Bits (shiftR, xor)
import Data.List (foldl')

rounds, count :: Int
rounds = 1000
count = 10000

data Id = Idle | Worker | HandlerA | HandlerB | DeviceA | DeviceB

data Kind = Data | Work

data Packet = Packet
  { dest :: !Id
  , kind :: !Kind
  , index :: !Int
  , letters :: !Letters
  }

data Letters = Letters !Int !Int !Int !Int

data Task
  = Idling !Int !Int
  | Working !Bool !Int
  | Handling ![Packet] ![Packet]
  | Device !(Maybe Packet)

data Action
  = Suspend !Task
  | Hold !Task
  | Release !Id !Task
  | Send !Packet !Task

data Tcb = Tcb
  { priority :: !Int
  , held :: !Bool
  , waiting :: !Bool
  , queue :: ![Packet]
  , task :: !Task
  }

data Blocks = Blocks !Tcb !Tcb !Tcb !Tcb !Tcb !Tcb

at :: Id -> Blocks -> Tcb
at i (Blocks a b c d e f) = case i of
  Idle -> a
  Worker -> b
  HandlerA -> c
  HandlerB -> d
  DeviceA -> e
  DeviceB -> f

put :: Id -> Tcb -> Blocks -> Blocks
put i t (Blocks a b c d e f) = case i of
  Idle -> Blocks t b c d e f
  Worker -> Blocks a t c d e f
  HandlerA -> Blocks a b t d e f
  HandlerB -> Blocks a b c t e f
  DeviceA -> Blocks a b c d t f
  DeviceB -> Blocks a b c d e t

below :: Id -> Maybe Id
below i = case i of
  Idle -> Nothing
  Worker -> Just Idle
  HandlerA -> Just Worker
  HandlerB -> Just HandlerA
  DeviceA -> Just HandlerB
  DeviceB -> Just DeviceA

append :: [Packet] -> Packet -> [Packet]
append [] !p = [p]
append (q : qs) p = let !rest = append qs p in q : rest

run :: Task -> Maybe Packet -> Action
run (Idling seed left) _
  | left == 1 = Hold (Idling seed 0)
  | even seed = Release DeviceA (Idling (seed `shiftR` 1) (left - 1))
  | otherwise = Release DeviceB (Idling ((seed `shiftR` 1) `xor` 0xD008) (left - 1))
run t@(Working _ _) Nothing = Suspend t
run (Working toA l0) (Just p) =
  Send
    p {dest = if toA then HandlerA else HandlerB, index = 0, letters = Letters l1 l2 l3 l4}
    (Working (not toA) l4)
  where
    l1 = letter l0
    l2 = letter l1
    l3 = letter l2
    l4 = letter l3
run (Handling works datas) Nothing = handle works datas
run (Handling works datas) (Just p) = case kind p of
  Work -> handle (append works p) datas
  Data -> handle works (append datas p)
run t@(Device kept) Nothing = maybe (Suspend t) (\p -> Send p (Device Nothing)) kept
run (Device _) p = Hold (Device p)

handle :: [Packet] -> [Packet] -> Action
handle (w : ws) datas
  | index w == 4 = Send w (Handling ws datas)
handle (w : ws) (d : ds) =
  let !w' = w {index = index w + 1}
      !d' = d {index = pick (index w) (letters w)}
   in Send d' (Handling (w' : ws) ds)
handle works datas = Suspend (Handling works datas)

pick :: Int -> Letters -> Int
pick i (Letters a b c d) = case i of
  0 -> a
  1 -> b
  2 -> c
  _ -> d

letter :: Int -> Int
letter l = if l >= 26 then 1 else l + 1

data Result = Result !Int !Int !Int

schedule :: Blocks -> Result
schedule = go (Just DeviceB) 0 0
  where
    go Nothing !queued !holds bs = Result queued holds (traces bs)
    go (Just i) queued holds bs
      | held t || (waiting t && null (queue t)) = go (below i) queued holds bs
      | waiting t, p : ps <- queue t = act (run (task t) (Just p)) t {waiting = False, queue = ps}
      | otherwise = act (run (task t) Nothing) t
      where
        t = at i bs
        higher j o = Just (if priority o > priority t then j else i)
        act action u = case action of
          Suspend k -> go (Just i) queued holds (put i u {waiting = True, task = k} bs)
          Hold k -> go (below i) queued (holds + 1) (put i u {held = True, task = k} bs)
          Release j k ->
            let o = at j bs
             in go (higher j o) queued holds (put j o {held = False} (put i u {task = k} bs))
          Send p k ->
            let j = dest p
                o = at j bs
                next = if null (queue o) then higher j o else Just i
             in go next (queued + 1) holds (put j o {queue = append (queue o) p {dest = i}} (put i u {task = k} bs))

traces :: Blocks -> Int
traces (Blocks a b c d e f) = sum (map (trace . task) [a, b, c, d, e, f])

trace :: Task -> Int
trace (Idling seed _) = seed
trace (Working _ l) = l
trace _ = 0

start :: Int -> Blocks
start r =
  Blocks
    (Tcb 0 False False [] (Idling 1 count))
    (Tcb 1000 False True (packets 2 Worker Work) (Working False (r `mod` 26)))
    (Tcb 2000 False True (packets 3 DeviceA Data) (Handling [] []))
    (Tcb 3000 False True (packets 3 DeviceB Data) (Handling [] []))
    (Tcb 4000 False True [] (Device Nothing))
    (Tcb 5000 False True [] (Device Nothing))
  where
    packets n i k = replicate n (Packet i k 0 (Letters 0 0 0 0))

main :: IO ()
main = putStr (unlines ["queued " ++ show queued, "holds " ++ show holds, "check " ++ show check])
  where
    Result queued holds check = foldl' step (Result 0 0 0) [0 .. rounds - 1]
    step (Result q h c) r =
      let Result q' h' t = schedule (start r)
       in Result (q + q') (h + h') ((c * 31 + t) `mod` 1000000007)

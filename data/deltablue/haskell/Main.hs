module Main (main) where

import Control.Monad (foldM, forM_, replicateM, unless, when)
import Data.Array (Array, elems, listArray, (!))
import Data.IORef

size, rounds, modulus :: Int
size = 1000
rounds = 1000
modulus = 1000003

data Strength = Required | StrongPreferred | Preferred | StrongDefault | Normal | WeakDefault | Weakest
  deriving (Eq, Ord, Enum)

stronger :: Strength -> Strength -> Bool
stronger = (<)

data Direction = Unsatisfied | Forward | Backward
  deriving (Eq)

data Variable = Variable
  { value :: !(IORef Int)
  , constraints :: !(IORef [Constraint])
  , determinedBy :: !(IORef (Maybe Constraint))
  , markOf :: !(IORef Int)
  , walk :: !(IORef Strength)
  , stay :: !(IORef Bool)
  }

data Constraint = Constraint
  { kind :: !Kind
  , strength :: !Strength
  , direction :: !(IORef Direction)
  }

data Kind
  = Stay !Variable
  | Edit !Variable
  | Equality !Variable !Variable
  | Scale !Variable !Variable !Variable !Variable

instance Eq Constraint where
  a == b = direction a == direction b

newtype Planner = Planner (IORef Int)

newVariable :: Int -> IO Variable
newVariable v = Variable <$> newIORef v <*> newIORef [] <*> newIORef Nothing <*> newIORef 0 <*> newIORef Weakest <*> newIORef True

put :: IORef a -> a -> IO ()
put ref x = x `seq` writeIORef ref x

isSatisfied :: Constraint -> IO Bool
isSatisfied c = (/= Unsatisfied) <$> readIORef (direction c)

markUnsatisfied :: Constraint -> IO ()
markUnsatisfied c = writeIORef (direction c) Unsatisfied

inputOf :: Constraint -> Variable -> Variable -> IO Variable
inputOf c a b = (\d -> if d == Forward then a else b) <$> readIORef (direction c)

output :: Constraint -> IO Variable
output c = case kind c of
  Stay v -> pure v
  Edit v -> pure v
  Equality a b -> inputOf c b a
  Scale a b _ _ -> inputOf c b a

variablesOf :: Constraint -> [Variable]
variablesOf c = case kind c of
  Stay v -> [v]
  Edit v -> [v]
  Equality a b -> [a, b]
  Scale a b s o -> [a, b, s, o]

connect :: Constraint -> IO ()
connect c = forM_ (variablesOf c) $ \v -> modifyIORef' (constraints v) (c :)

without :: Constraint -> [Constraint] -> [Constraint]
without _ [] = []
without c (d : ds)
  | c == d = ds
  | otherwise = let rest = without c ds in rest `seq` d : rest

disconnect :: Constraint -> IO ()
disconnect c = do
  forM_ (variablesOf c) $ \v -> modifyIORef' (constraints v) (without c)
  markUnsatisfied c

chooseMethod :: Constraint -> Int -> IO ()
chooseMethod c mark = chosen >>= put (direction c)
  where
    towards wanted target = do
      w <- readIORef (walk target)
      pure (if stronger (strength c) w then wanted else Unsatisfied)
    marked v = (== mark) <$> readIORef (markOf v)
    unary v = do
      m <- marked v
      if m then pure Unsatisfied else towards Forward v
    binary a b = do
      ma <- marked a
      mb <- marked b
      wa <- readIORef (walk a)
      wb <- readIORef (walk b)
      if ma
        then if mb then pure Unsatisfied else towards Forward b
        else if mb || stronger wb wa then towards Backward a else towards Forward b
    chosen = case kind c of
      Stay v -> unary v
      Edit v -> unary v
      Equality a b -> binary a b
      Scale a b _ _ -> binary a b

markInputs :: Constraint -> Int -> IO ()
markInputs c mark = case kind c of
  Stay _ -> pure ()
  Edit _ -> pure ()
  Equality a b -> inputOf c a b >>= set
  Scale a b s o -> inputOf c a b >>= set >> set s >> set o
  where
    set v = put (markOf v) mark

inputsKnown :: Constraint -> Int -> IO Bool
inputsKnown c mark = case kind c of
  Stay _ -> pure True
  Edit _ -> pure True
  Equality a b -> known a b
  Scale a b _ _ -> known a b
  where
    known a b = do
      input <- inputOf c a b
      m <- readIORef (markOf input)
      s <- readIORef (stay input)
      d <- readIORef (determinedBy input)
      pure (m == mark || s || maybe True (const False) d)

execute :: Constraint -> IO ()
execute c = case kind c of
  Stay _ -> pure ()
  Edit _ -> pure ()
  Equality a b -> do
    d <- readIORef (direction c)
    if d == Forward then readIORef (value a) >>= put (value b) else readIORef (value b) >>= put (value a)
  Scale a b s o -> do
    d <- readIORef (direction c)
    scale <- readIORef (value s)
    offset <- readIORef (value o)
    if d == Forward
      then readIORef (value a) >>= \x -> put (value b) (x * scale + offset)
      else readIORef (value b) >>= \x -> put (value a) ((x - offset) `quot` scale)

recalculate :: Constraint -> IO ()
recalculate c = case kind c of
  Stay v -> settle v (strength c) True
  Edit v -> settle v (strength c) False
  Equality a b -> do
    input <- inputOf c a b
    out <- inputOf c b a
    w <- readIORef (walk input)
    s <- readIORef (stay input)
    settle out (max (strength c) w) s
  Scale a b scale offset -> do
    input <- inputOf c a b
    out <- inputOf c b a
    w <- readIORef (walk input)
    s <- and <$> mapM (readIORef . stay) [input, scale, offset]
    settle out (max (strength c) w) s
  where
    settle out w s = do
      put (walk out) w
      put (stay out) s
      when s (execute c)

withConsumers :: Variable -> [Constraint] -> IO [Constraint]
withConsumers v todo = do
  determining <- readIORef (determinedBy v)
  cs <- readIORef (constraints v)
  let go acc [] = pure acc
      go acc (c : rest) = do
        s <- isSatisfied c
        if s && maybe True (/= c) determining then go (c : acc) rest else go acc rest
  go todo cs

addPropagate :: Int -> [Constraint] -> IO ()
addPropagate _ [] = pure ()
addPropagate mark (c : todo) = do
  out <- output c
  m <- readIORef (markOf out)
  when (m == mark) (fail "cycle encountered")
  recalculate c
  withConsumers out todo >>= addPropagate mark

satisfy :: Constraint -> Int -> IO (Maybe Constraint)
satisfy c mark = do
  chooseMethod c mark
  satisfied <- isSatisfied c
  if satisfied
    then do
      markInputs c mark
      out <- output c
      overridden <- readIORef (determinedBy out)
      mapM_ markUnsatisfied overridden
      writeIORef (determinedBy out) (Just c)
      addPropagate mark [c]
      put (markOf out) mark
      pure overridden
    else do
      when (strength c == Required) (fail "could not satisfy a required constraint")
      pure Nothing

nextMark :: Planner -> IO Int
nextMark (Planner ref) = do
  modifyIORef' ref (+ 1)
  readIORef ref

incrementalAdd :: Planner -> Constraint -> IO ()
incrementalAdd planner added = do
  mark <- nextMark planner
  let go c = satisfy c mark >>= mapM_ go
  go added

removePropagateFrom :: Variable -> IO [Constraint]
removePropagateFrom out = do
  writeIORef (determinedBy out) Nothing
  put (walk out) Weakest
  put (stay out) True
  go out [] []
  where
    collect acc [] = pure acc
    collect acc (c : cs) = do
      s <- isSatisfied c
      collect (if s then acc else c : acc) cs
    go v unsatisfied todo = do
      unsatisfied' <- readIORef (constraints v) >>= collect unsatisfied
      todo' <- withConsumers v todo
      case todo' of
        [] -> pure unsatisfied'
        c : rest -> do
          recalculate c
          next <- output c
          go next unsatisfied' rest

add :: Planner -> Strength -> Kind -> IO Constraint
add planner s k = do
  c <- Constraint k s <$> newIORef Unsatisfied
  connect c
  incrementalAdd planner c
  pure c

destroy :: Planner -> Constraint -> IO ()
destroy planner c = do
  satisfied <- isSatisfied c
  if satisfied
    then do
      out <- output c
      disconnect c
      unsatisfied <- removePropagateFrom out
      forM_ [Required .. WeakDefault] $ \s ->
        forM_ unsatisfied $ \d -> when (strength d == s) (incrementalAdd planner d)
    else disconnect c

extractPlan :: Planner -> Constraint -> IO [Constraint]
extractPlan planner edit = do
  mark <- nextMark planner
  satisfied <- isSatisfied edit
  let go plan [] = pure (reverse plan)
      go plan (c : todo) = do
        out <- output c
        m <- readIORef (markOf out)
        known <- inputsKnown c mark
        if m /= mark && known
          then do
            put (markOf out) mark
            withConsumers out todo >>= go (c : plan)
          else go plan todo
  go [] [edit | isInput edit, satisfied]
  where
    isInput c = case kind c of
      Edit _ -> True
      _ -> False

executePlan :: [Constraint] -> IO ()
executePlan = mapM_ execute

check :: IORef Int -> Int -> IO Int
check ref expected = do
  actual <- readIORef ref
  unless (actual == expected) (fail ("expected " ++ show expected ++ ", got " ++ show actual))
  pure actual

mix :: Int -> Int -> Int
mix hash v = (hash * 31 + v) `rem` modulus

chainTest :: Int -> Int -> Int -> IO Int
chainTest n turn start = do
  planner <- Planner <$> newIORef 0
  first <- newVariable 0
  others <- replicateM n (newVariable 0)
  forM_ (zip (first : others) others) $ \(a, b) -> add planner Required (Equality a b)
  let end = last (first : others)
  _ <- add planner StrongDefault (Stay end)
  edit <- add planner Preferred (Edit first)
  plan <- extractPlan planner edit
  let step hash i = do
        put (value first) (i + turn)
        executePlan plan
        v <- check (value end) (i + turn)
        pure $! mix hash v
  hash <- foldM step start [0 .. 99]
  destroy planner edit
  pure hash

change :: Planner -> Variable -> Int -> IO ()
change planner v new = do
  edit <- add planner Preferred (Edit v)
  plan <- extractPlan planner edit
  forM_ [1 .. 10 :: Int] $ \_ -> put (value v) new >> executePlan plan
  destroy planner edit

checkAll :: Array Int (Variable, Variable) -> Int -> Int -> Int -> IO Int
checkAll pairs scale offset start = foldM step start (elems pairs)
  where
    step hash (source, target) = do
      s <- readIORef (value source)
      v <- check (value target) (s * scale + offset)
      pure $! mix hash v

projectionTest :: Int -> Int -> Int -> IO Int
projectionTest n turn start = do
  planner <- Planner <$> newIORef 0
  scale <- newVariable 10
  offset <- newVariable 1000
  pairs <- fmap (listArray (0, n - 1)) . mapM (pair planner scale offset) $ [0 .. n - 1]
  let (source, target) = pairs ! (n - 1)
  change planner source (17 + turn)
  hash1 <- mix start <$> check (value target) ((17 + turn) * 10 + 1000)
  change planner target 1050
  hash2 <- mix hash1 <$> check (value source) 5
  change planner scale 5
  hash3 <- checkAll pairs 5 1000 hash2
  change planner offset 2000
  checkAll pairs 5 2000 hash3
  where
    pair planner scale offset i = do
      source <- newVariable i
      target <- newVariable i
      _ <- add planner Normal (Stay source)
      _ <- add planner Required (Scale source target scale offset)
      pure (source, target)

main :: IO ()
main = do
  chain <- foldM (\hash turn -> chainTest size turn hash) 0 [0 .. rounds - 1]
  projection <- foldM (\hash turn -> projectionTest size turn hash) 0 [0 .. rounds - 1]
  putStrLn ("chain " ++ show chain)
  putStrLn ("projection " ++ show projection)

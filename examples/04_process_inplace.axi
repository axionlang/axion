-- Target program 4/5 — L1 inferred Auto-Drop + in-place mutation (Listing 2.1).
-- Phase 1 success: a record with an embedded linear field; at the last live mention of 'p' an
-- update of a scalar field mutates the record in place; if 'p'' were not returned, Auto-Drop
-- would insert free(p'.buffer). An update of a heap field ('status') makes a new record and frees
-- the old one with the field it replaces (in place, nothing freed the old String).

data Process = Process
  { pid    :: Int
  , ticks  :: Int
  , status :: String
  , buffer :: Buffer U8 %1     -- linear field embedded in the record
  }

-- 'p' is consumed (%1) and returned (%1): ownership goes in and out, never cloned.
updateKernel :: Process %1 -> Process %1
updateKernel p =
  let p' = p { status = "Running" }   -- last live mention of 'p'
  in  p'
  -- 1. The inner buffer is never copied (borrow elision): the new record takes it.
  -- 2. 'p' dies here -> its old 'status' is freed with it.
  -- 3. If 'p'' were not returned, Auto-Drop would insert free(p'.buffer).

-- a scalar field: 'p' dies here -> the compiler MUTATES 'ticks' in place
tick :: Process %1 -> Process %1
tick p = p { ticks = ticks p + 1 }

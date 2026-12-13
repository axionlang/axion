-- axwl Wire — the Wayland wire format, pure (runs on the interpreter as well as natively).
--
-- A message is a list of 32-bit words: the object id, then `size << 16 | opcode` (size in bytes,
-- header included), then the arguments. Integers, object ids, new ids and enum values take a word
-- each; a string is its length (NUL included) followed by its bytes, NUL-terminated and padded to
-- a word; an array is its byte length and its bytes, padded. File descriptors travel beside the
-- bytes (SCM_RIGHTS), not in them. Words are little-endian on the socket (`peekU32`/`pokeU32`).
{-# PURE module #-}

data Msg = Msg { obj :: Int, op :: Int, args :: List Int }

-- ─── encoding ────────────────────────────────────────────────────────────────────────────────────
-- the message `opc` to object `o` with these argument words
msg :: Int -> Int -> List Int -> List Int
msg o opc xs = Cons o (Cons (shiftL (8 + 4 * length xs) 16 + opc) xs)

-- a string argument: its length with the NUL, then its bytes four to a word
strWords :: String -> List Int
strWords s =
  let n = strLen s + 1 in
  Cons n (packBytes s 0 n)

packBytes :: String -> Int -> Int -> List Int
packBytes s i n =
  if i >= n then Nil
  else Cons (byteOf s i n + shiftL (byteOf s (i + 1) n) 8 + shiftL (byteOf s (i + 2) n) 16
             + shiftL (byteOf s (i + 3) n) 24)
            (packBytes s (i + 4) n)

-- byte `i` of the encoded string: the text, then the NUL and the padding
byteOf :: String -> Int -> Int -> Int
byteOf s i n = if i < n - 1 then charAt i s else 0

-- ─── decoding ────────────────────────────────────────────────────────────────────────────────────
-- the whole messages at the front of `ws`, and the words of a message not complete yet. A header
-- whose size is under 8 bytes or not a whole number of words is a protocol error: everything left
-- is dropped (`bad` counts it).
parse :: List Int -> (List Msg, List Int)
parse ws = case ws of
  Cons o (Cons h rest) ->
    let size = shiftR h 16 in
    let n = size / 4 - 2 in
    if size < 8 || mod size 4 /= 0 then (Nil, Nil)
    else if length rest < n then (Nil, Cons o (Cons h rest))
    else case splitAt n rest of
      (xs, more) -> case parse more of
        (ms, left) -> (Cons (Msg o (h .&. 65535) xs) ms, left)
  _ -> (Nil, ws)

-- the bytes of a list of words, little-endian
wordBytes :: List Int -> List Int
wordBytes ws = case ws of
  Nil -> Nil
  Cons w rest ->
    Cons (w .&. 255) (Cons (shiftR w 8 .&. 255) (Cons (shiftR w 16 .&. 255)
      (Cons (shiftR w 24 .&. 255) (wordBytes rest))))

-- the string argument at the front of `ws` ("" for a null string)
argString :: List Int -> String
argString ws = case ws of
  Cons n rest -> if n < 1 then "" else strConcat (map chr (take (n - 1) (wordBytes rest)))
  Nil -> ""

-- the arguments after the string at the front of `ws`
afterString :: List Int -> List Int
afterString ws = case ws of
  Cons n rest -> drop ((n + 3) / 4) rest
  Nil -> Nil

-- argument word `k` (0 when the message is too short)
argAt :: Int -> List Int -> Int
argAt k ws = case ws of
  Nil -> 0
  Cons w rest -> if k < 1 then w else argAt (k - 1) rest

-- a 32-bit word as a signed `int` argument
signed :: Int -> Int
signed w = if w >= 2147483648 then w - 4294967296 else w

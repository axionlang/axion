-- axwl Proto — what the server answers to each request, pure. A client's objects are a table of
-- (object id, interface); a request comes in as a `Msg`, and `handle` gives the new table and the
-- event words to send back. What needs the operating system (the fd of a shm pool, mapping it) is
-- the server's part (axwl.axi): it sees the same messages first.
{-# PURE module #-}

import Wire

-- ─── interfaces ──────────────────────────────────────────────────────────────────────────────────
ifNone :: Int
ifNone = 0
ifDisplay :: Int
ifDisplay = 1
ifRegistry :: Int
ifRegistry = 2
ifCallback :: Int
ifCallback = 3
ifCompositor :: Int
ifCompositor = 4
ifShm :: Int
ifShm = 5
ifPool :: Int
ifPool = 6
ifBuffer :: Int
ifBuffer = 7
ifSurface :: Int
ifSurface = 8
ifRegion :: Int
ifRegion = 9
ifWmBase :: Int
ifWmBase = 10
ifPositioner :: Int
ifPositioner = 11
ifXdgSurface :: Int
ifXdgSurface = 12
ifSeat :: Int
ifSeat = 13
ifInput :: Int
ifInput = 14

ifaceName :: Int -> String
ifaceName i = case i of
  1 -> "wl_display"
  2 -> "wl_registry"
  3 -> "wl_callback"
  4 -> "wl_compositor"
  5 -> "wl_shm"
  6 -> "wl_shm_pool"
  7 -> "wl_buffer"
  8 -> "wl_surface"
  9 -> "wl_region"
  10 -> "xdg_wm_base"
  11 -> "xdg_positioner"
  12 -> "xdg_surface"
  13 -> "wl_seat"
  14 -> "wl_pointer/keyboard/touch"
  _ -> "unknown"

-- the interface a global is bound as
ifaceCode :: String -> Int
ifaceCode s = case s of
  "wl_compositor" -> ifCompositor
  "wl_shm" -> ifShm
  "xdg_wm_base" -> ifWmBase
  "wl_seat" -> ifSeat
  _ -> ifNone

-- ─── globals ─────────────────────────────────────────────────────────────────────────────────────
-- (name, interface, version) as wl_registry.global events to registry `r`
global :: Int -> Int -> String -> Int -> List Int
global r name iface v = msg r 0 (Cons name (strWords iface ++ [v]))

globalsTo :: Int -> List Int
globalsTo r =
  global r 1 "wl_compositor" 4 ++ global r 2 "wl_shm" 1 ++ global r 3 "xdg_wm_base" 1
    ++ global r 4 "wl_seat" 1

-- the events a newly bound global sends: wl_shm its formats (argb8888, xrgb8888), wl_seat its
-- capabilities (none yet)
bindEvents :: Int -> Int -> List Int
bindEvents i id =
  if i == ifShm then msg id 0 [0] ++ msg id 0 [1]
  else if i == ifSeat then msg id 0 [0]
  else Nil

-- ─── the object table ────────────────────────────────────────────────────────────────────────────
ifaceOf :: Int -> List (Int, Int) -> Int
ifaceOf o t = fromMaybe ifNone (lookup o t)

without :: Int -> List (Int, Int) -> List (Int, Int)
without o t = filter (\p -> fst p /= o) t

-- wl_display.delete_id: the client may reuse the id
deleted :: Int -> List Int
deleted o = msg 1 1 [o]

-- ─── requests ────────────────────────────────────────────────────────────────────────────────────
handle :: List (Int, Int) -> Msg -> (List (Int, Int), List Int)
handle t m =
  let i = ifaceOf (obj m) t in
  let o = op m in
  let a0 = argAt 0 (args m) in
  if i == ifDisplay then
    -- sync(callback): done at once, then the callback is gone; get_registry(registry)
    if o == 0 then (t, msg a0 0 [0] ++ deleted a0)
    else if o == 1 then (Cons (a0, ifRegistry) t, globalsTo a0)
    else (t, Nil)
  else if i == ifRegistry then
    -- bind(name, interface, version, id)
    let rest = drop 1 (args m) in
    let code = ifaceCode (argString rest) in
    let id = argAt 1 (afterString rest) in
    (Cons (id, code) t, bindEvents code id)
  else if i == ifCompositor then
    -- create_surface(id), create_region(id)
    if o == 0 then (Cons (a0, ifSurface) t, Nil)
    else if o == 1 then (Cons (a0, ifRegion) t, Nil)
    else (t, Nil)
  else if i == ifShm then
    -- create_pool(id, fd, size): the fd is the server's part
    if o == 0 then (Cons (a0, ifPool) t, Nil) else (t, Nil)
  else if i == ifPool then
    -- create_buffer(id, offset, width, height, stride, format), destroy, resize(size)
    if o == 0 then (Cons (a0, ifBuffer) t, Nil)
    else if o == 1 then (without (obj m) t, deleted (obj m))
    else (t, Nil)
  else if i == ifWmBase then
    -- destroy, create_positioner(id), get_xdg_surface(id, surface), pong(serial)
    if o == 0 then (without (obj m) t, deleted (obj m))
    else if o == 1 then (Cons (a0, ifPositioner) t, Nil)
    else if o == 2 then (Cons (a0, ifXdgSurface) t, Nil)
    else (t, Nil)
  else if i == ifSeat then
    -- get_pointer(id), get_keyboard(id), get_touch(id)
    if o < 3 then (Cons (a0, ifInput) t, Nil) else (t, Nil)
  else if i == ifSurface || i == ifRegion || i == ifBuffer || i == ifPositioner then
    -- destroy is request 0 of each
    if o == 0 then (without (obj m) t, deleted (obj m)) else (t, Nil)
  else (t, Nil)

-- "wl_registry@2.0" for the log
describe :: List (Int, Int) -> Msg -> String
describe t m = ifaceName (ifaceOf (obj m) t) ++ "@" ++ showInt (obj m) ++ "." ++ showInt (op m)

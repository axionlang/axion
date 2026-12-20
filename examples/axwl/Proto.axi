-- axwl Proto — what the server answers to each request, pure. A client's state is its objects (a
-- table of object id and interface), its buffers (where in which pool their pixels are) and its
-- surfaces (the buffer attached, the frame callbacks waiting, the xdg role and whether it was
-- configured). A request comes in as a `Msg`; `handle` gives the new state, the event words to send
-- back, and the buffers a commit has just shown. What needs the operating system (the fd of a shm
-- pool, mapping it, reading a shown buffer's pixels) is the server's part (axwl.axi): it sees the
-- same messages first.
{-# PURE module #-}

import Wire
import Output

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
ifSubcompositor :: Int
ifSubcompositor = 15
ifSubsurface :: Int
ifSubsurface = 16
ifToplevel :: Int
ifToplevel = 17
ifDataManager :: Int
ifDataManager = 18
ifDataDevice :: Int
ifDataDevice = 19
ifDataSource :: Int
ifDataSource = 20
ifOutput :: Int
ifOutput = 21
ifPointer :: Int
ifPointer = 22
ifKeyboard :: Int
ifKeyboard = 23
ifDecoManager :: Int
ifDecoManager = 24
ifDecoration :: Int
ifDecoration = 25
ifPopup :: Int
ifPopup = 26
ifDataOffer :: Int
ifDataOffer = 27
ifPrimManager :: Int
ifPrimManager = 28
ifPrimDevice :: Int
ifPrimDevice = 29
ifPrimSource :: Int
ifPrimSource = 30
ifPrimOffer :: Int
ifPrimOffer = 31
ifLayerShell :: Int
ifLayerShell = 32
ifLayerSurface :: Int
ifLayerSurface = 33
ifXdgOutputs :: Int
ifXdgOutputs = 34
ifXdgOutput :: Int
ifXdgOutput = 35
ifLockManager :: Int
ifLockManager = 36
ifSessionLock :: Int
ifSessionLock = 37
ifLockSurface :: Int
ifLockSurface = 38
ifIdleNotifier :: Int
ifIdleNotifier = 39
ifIdleNote :: Int
ifIdleNote = 40
ifActivation :: Int
ifActivation = 41
ifActToken :: Int
ifActToken = 42
ifViewporter :: Int
ifViewporter = 43
ifViewport :: Int
ifViewport = 44
ifFracManager :: Int
ifFracManager = 45
ifFracScale :: Int
ifFracScale = 46
ifCursorShapes :: Int
ifCursorShapes = 47
ifCursorDevice :: Int
ifCursorDevice = 48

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
  14 -> "wl_touch"
  15 -> "wl_subcompositor"
  16 -> "wl_subsurface"
  17 -> "xdg_toplevel"
  18 -> "wl_data_device_manager"
  19 -> "wl_data_device"
  20 -> "wl_data_source"
  21 -> "wl_output"
  22 -> "wl_pointer"
  23 -> "wl_keyboard"
  24 -> "zxdg_decoration_manager_v1"
  25 -> "zxdg_toplevel_decoration_v1"
  26 -> "xdg_popup"
  27 -> "wl_data_offer"
  28 -> "zwp_primary_selection_device_manager_v1"
  29 -> "zwp_primary_selection_device_v1"
  30 -> "zwp_primary_selection_source_v1"
  31 -> "zwp_primary_selection_offer_v1"
  32 -> "zwlr_layer_shell_v1"
  33 -> "zwlr_layer_surface_v1"
  34 -> "zxdg_output_manager_v1"
  35 -> "zxdg_output_v1"
  36 -> "ext_session_lock_manager_v1"
  37 -> "ext_session_lock_v1"
  38 -> "ext_session_lock_surface_v1"
  39 -> "ext_idle_notifier_v1"
  40 -> "ext_idle_notification_v1"
  41 -> "xdg_activation_v1"
  42 -> "xdg_activation_token_v1"
  43 -> "wp_viewporter"
  44 -> "wp_viewport"
  45 -> "wp_fractional_scale_manager_v1"
  46 -> "wp_fractional_scale_v1"
  47 -> "wp_cursor_shape_manager_v1"
  48 -> "wp_cursor_shape_device_v1"
  _ -> "unknown"

-- the interface a global is bound as
ifaceCode :: String -> Int
ifaceCode s = case s of
  "wl_compositor" -> ifCompositor
  "wl_shm" -> ifShm
  "xdg_wm_base" -> ifWmBase
  "wl_seat" -> ifSeat
  "wl_subcompositor" -> ifSubcompositor
  "wl_data_device_manager" -> ifDataManager
  "wl_output" -> ifOutput
  "zxdg_decoration_manager_v1" -> ifDecoManager
  "zwp_primary_selection_device_manager_v1" -> ifPrimManager
  "zwlr_layer_shell_v1" -> ifLayerShell
  "zxdg_output_manager_v1" -> ifXdgOutputs
  "ext_session_lock_manager_v1" -> ifLockManager
  "ext_idle_notifier_v1" -> ifIdleNotifier
  "xdg_activation_v1" -> ifActivation
  "wp_viewporter" -> ifViewporter
  "wp_fractional_scale_manager_v1" -> ifFracManager
  "wp_cursor_shape_manager_v1" -> ifCursorShapes
  _ -> ifNone

-- ─── globals ─────────────────────────────────────────────────────────────────────────────────────
-- (name, interface, version) as wl_registry.global events to registry `r`
global :: Int -> Int -> String -> Int -> List Int
global r name iface v = msg r 0 (Cons name (strWords iface ++ [v]))

-- (without the decoration manager when `csd`: the clients then draw their own title bars and
-- borders, foot as subsurfaces)
-- One wl_output per screen: the first is global 7, the others 20, 21, …
globalsTo :: Bool -> Int -> List Output -> List Int
globalsTo csd r os =
  global r 1 "wl_compositor" 4 ++ global r 2 "wl_shm" 1 ++ global r 3 "xdg_wm_base" 1
    ++ global r 4 "wl_seat" 5 ++ global r 5 "wl_subcompositor" 1
    ++ global r 6 "wl_data_device_manager" 3 ++ global r 7 "wl_output" 4
    ++ (if csd then Nil else global r 8 "zxdg_decoration_manager_v1" 1)
    ++ global r 9 "zwp_primary_selection_device_manager_v1" 1
    ++ global r 10 "zwlr_layer_shell_v1" 4 ++ global r 11 "zxdg_output_manager_v1" 3
    ++ global r 12 "ext_session_lock_manager_v1" 1 ++ global r 13 "ext_idle_notifier_v1" 1
    ++ global r 14 "xdg_activation_v1" 1 ++ global r 15 "wp_viewporter" 1
    ++ global r 16 "wp_fractional_scale_manager_v1" 1 ++ global r 17 "wp_cursor_shape_manager_v1" 1
    ++ concatMap (\k -> global r (19 + k) "wl_output" 4) (range 1 (length os - 1))

-- the screen wl_output global `name` stands for (the first when unknown)
outputNamed :: Int -> List Output -> Output
outputNamed name os = do
  let k = if name >= 20 then name - 19 else 0
  case drop k os of
    Cons o _ -> o
    Nil -> case os of
      Cons o _ -> o
      Nil -> Output 0 0 0 0 1920 1080 0 0 520 290 60000 "headless"

-- the events a newly bound global sends (at the version the client asked for): wl_shm its formats
-- (argb8888, xrgb8888), wl_seat its capabilities (pointer | keyboard) and, from version 2, its name
-- (a wl_output: the screen of global `name` among `os`)
bindEvents :: Int -> Int -> Int -> Int -> List Output -> List Int
bindEvents i id v name os =
  if i == ifShm then msg id 0 [0] ++ msg id 0 [1]
  else if i == ifSeat then msg id 0 [3] ++ (if v >= 2 then msg id 1 (strWords "seat0") else Nil)
  else if i == ifOutput then outputEvents id v (outputNamed name os)
  else Nil

-- a screen as wl_output `id` tells it: geometry(x, y, mm width, mm height, subpixel, make,
-- model, transform), mode(current | preferred, width, height, mHz), then from version 2 scale(1),
-- from version 4 its name (the connector's, unique) and a description, and done. Headless: 1920x1080 at 60 Hz, 520x290 mm; on a card, each screen where it sits on the
-- canvas, its connector's name the model
outputEvents :: Int -> Int -> Output -> List Int
outputEvents id v o =
  msg id 0 ([ox o, 0, omw o, omh o, 0] ++ strWords "axwl" ++ strWords (oname o) ++ [0])
    ++ msg id 1 [3, ow o, oh o, ohz o]
    ++ (if v >= 2 then msg id 3 [1] else Nil)
    ++ (if v >= 4 then msg id 4 (strWords (oname o)) ++ msg id 5 (strWords ("axwl " ++ oname o)) else Nil)
    ++ (if v >= 2 then msg id 2 Nil else Nil)

-- the screens changed size (nested: the host window resized; `os` the same screens, sized anew):
-- each wl_output told its new mode, each zxdg_output its logical size, then done (version 2)
resizeOutputs :: List Output -> St -> Out
resizeOutputs os s = do
  let s2 = s { outs = os }
  let evs = concatMap (\p -> do
                         let o = fst p
                         let sc = screenOf (snd p) s2
                         let v = fromMaybe 1 (lookup o (outVs s2))
                         msg o 1 [3, ow sc, oh sc, ohz sc]
                           ++ concatMap (\x -> if snd x == o then msg (fst x) 1 [ow sc, oh sc] else Nil) (xouts s2)
                           ++ (if v >= 2 then msg o 2 Nil else Nil)) (outObjs s2)
  Out s2 evs Nil

-- ─── which screens a surface is on ──────────────────────────────────────────────────────────────
-- the surfaces of a client with the screens each is on now (`on`: surface, screen index, every
-- pair): wl_surface.enter(output) for each of its wl_outputs of a screen a surface is newly on,
-- leave for one it is no longer on (a surface not in `on`, still alive, has left every screen)
onScreens :: St -> List (Int, Int) -> Out
onScreens s on = do
  let alive = map sid (surfs s)
  let old = filter (\p -> elem (fst p) alive) (entered s)
  let ins = filter (\p -> not (hasPair p old)) on
  let outs2 = filter (\p -> not (hasPair p on)) old
  let evs = concatMap (\p -> surfaceOutputs 0 p (outObjs s)) ins
            ++ concatMap (\p -> surfaceOutputs 1 p (outObjs s)) outs2
  if evs == Nil && length old == length (entered s) then Out s Nil Nil
  else Out (s { entered = on }) evs Nil

-- wl_surface.enter (0) or leave (1) of surface `p`'s first to each wl_output of the client on
-- screen `p`'s second
surfaceOutputs :: Int -> (Int, Int) -> List (Int, Int) -> List Int
surfaceOutputs op p objs =
  concatMap (\o -> if snd o == snd p then msg (fst p) op [fst o] else Nil) objs

hasPair :: (Int, Int) -> List (Int, Int) -> Bool
hasPair p ps = any (\q -> fst q == fst p && snd q == snd p) ps

-- a global bound (interface `code`, as object `id`, at version `v`, global `name`): a wl_seat's
-- version kept, a wl_output's screen
boundAs :: Int -> Int -> Int -> Int -> St -> St
boundAs code id v name s =
  if code == ifOutput then s { outObjs = Cons (id, if name >= 20 then name - 19 else 0) (outObjs s),
                               outVs = Cons (id, v) (outVs s) }
  else if code == ifSeat then s { seatV = v }
  else if code == ifDataManager then s { ddmV = v }
  else s

-- a wl_output object gone from the client's list
forgetOutput :: Int -> St -> St
forgetOutput o s = s { outObjs = filter (\p -> fst p /= o) (outObjs s) }

-- ─── state ───────────────────────────────────────────────────────────────────────────────────────
-- a wl_buffer: its pixels are `bh` rows of `bstride` bytes from `boff` in pool `bpool`
data Buf = Buf { bid :: Int, bpool :: Int, boff :: Int, bw :: Int, bh :: Int, bstride :: Int }

-- a wl_surface: the buffer attached since the last commit (-1: none; 0: a null buffer, which
-- unmaps it), the frame callbacks to fire at the next commit, its xdg_surface and xdg_toplevel (0:
-- none yet), whether the toplevel or popup was sent its first configure, the buffer it shows (0:
-- none), the damage since the last commit and the damage of the frame it shows (rectangles as x, y,
-- w, h quads; see `addDamage`). A popup (`pop`, its xdg_popup) or a subsurface (`sub`) has a parent
-- surface `par` and a position `rx`, `ry`: a popup's from its positioner, relative to the parent's
-- window geometry, with its size `popW`x`popH`; a subsurface's from set_position, relative to the
-- parent surface. `geoX`, `geoY`: where its window geometry starts in it; `grabbed`: a popup with
-- the grab (dismissed by a click outside the client's popups). `attX`, `attY`: the offset given
-- with the buffer attached since the last commit; `hotX`, `hotY`: those offsets added up over its
-- commits — where its content is drawn from the point it is placed at (a drag icon's: from the
-- pointer, so a client centres its icon on it). Its viewport (wp_viewport): `vSrc` the rectangle of
-- the buffer it shows (x, y, w, h in 1/256 pixels; Nil: all of it), `vDst` the size it shows it at
-- (w, h; Nil: the rectangle's), `pvSrc`, `pvDst` those set since the last commit
data Surf = Surf { sid :: Int, attached :: Int, frames :: List Int, xdg :: Int, top :: Int,
                   configured :: Bool, current :: Int, pdamage :: List Int, damage :: List Int,
                   pop :: Int, sub :: Int, par :: Int, rx :: Int, ry :: Int, popW :: Int,
                   popH :: Int, geoX :: Int, geoY :: Int, grabbed :: Bool, attX :: Int,
                   attY :: Int, hotX :: Int, hotY :: Int, vSrc :: List Int, vDst :: List Int,
                   pvSrc :: List Int, pvDst :: List Int }

-- a new surface: no buffer, no role
newSurf :: Int -> Surf
newSurf o = Surf o (-1) Nil 0 0 False 0 Nil Nil 0 0 0 0 0 0 0 0 0 False 0 0 0 0 Nil Nil Nil Nil

-- an xdg_positioner: the popup's size, the anchor rectangle (in the parent's window geometry), the
-- anchor (the point of that rectangle the popup goes from) and the gravity (the way it extends from
-- there: none 0, top 1, bottom 2, left 3, right 4, top left 5, bottom left 6, top right 7, bottom
-- right 8, for both), and an offset
data Pos = Pos { posId :: Int, posW :: Int, posH :: Int, arX :: Int, arY :: Int, arW :: Int,
                 arH :: Int, anchor :: Int, gravity :: Int, offX :: Int, offY :: Int }

-- a layer surface (zwlr_layer_surface_v1 `lid` of wl_surface `lsf`): a panel, a wallpaper, a
-- launcher or a lock screen, placed on screen `lscr` (an index of `outs`) by the server, not among
-- the windows: its `layer` (background 0, bottom 1, top 2, overlay 3: below the windows or above
-- them), the edges it is anchored to (`lanc`: top 1, bottom 2, left 4, right 8), the size it asked
-- for (0: as wide or tall as the screen between the edges it is anchored to), the exclusive zone
-- (the band along its edge the windows keep clear of; 0: none, -1: it ignores the others'), its
-- margins (top, right, bottom, left), whether it takes the keyboard (none 0, exclusive 1, on
-- demand 2), and whether it was configured, with the size it was told (`lsw`, `lsh`)
data Lay = Lay { lid :: Int, lsf :: Int, lscr :: Int, layer :: Int, lanc :: Int, lw :: Int,
                 lh :: Int, lexz :: Int, lmt :: Int, lmr :: Int, lmb :: Int, lml :: Int,
                 lkbd :: Int, lcfg :: Bool, lsw :: Int, lsh :: Int }

-- a client's state: its objects, buffers and surfaces, the next serial; its wl_keyboards and
-- wl_pointers, the surface with its keyboard focus and the one under the pointer (0: none), the
-- version its wl_seat was bound at, the size of the keymap its keyboards are sent (the fd that
-- goes with it is the server's part), the size its toplevels are given (0x0: they choose), its
-- positioners, and whether it draws its own decorations (no decoration manager is offered).
-- `paced`: frame callbacks wait for the screen (on a card) instead of firing at the commit:
-- `held` are those committed since the last frame went to the screen, `flying` those of the frame
-- on its way there (fired when it is shown: `fireFrames`). `outs`: the screens it is told of, one
-- wl_output each (`headless` with no card); `outObjs` its wl_outputs (object, screen index) and
-- `entered` the screens its surfaces are on (surface, screen index), as wl_surface.enter told it.
-- The clipboard: `srcMimes` the types each of its wl_data_sources offers (source, mime type),
-- `devices` its wl_data_devices (`newDevs` those not yet told the selection), `clips` what it
-- asked of the selection for the server to do (`Clip`), `nextSrv` the id the next object the
-- server makes for it gets (wl_data_offer; server ids start at 0xff000000); `fserial` the serial of
-- the keyboard enter that gave it the focus (a selection set with an older serial is refused);
-- `pdevices`/`pnewDevs` its primary selection devices, as `devices`/`newDevs` (zwp_primary_selection).
-- Drag and drop: `srcActs` the actions each of its sources allows (source, copy 1 | move 2 | ask
-- 4), `ddmV` the version its wl_data_device_manager was bound at, `dndOffer` the offer of the
-- drag over its surface (0: none) and `dndDev` the data device told of it. `lays`: its layer
-- surfaces (zwlr_layer_shell). `lks` its session locks, `idles` its idle notifications; `outVs`
-- the version each of its wl_outputs was bound at, `xouts` its zxdg_outputs (object, wl_output);
-- `actq` its activation requests for the server to do (`Activ`); `vps` its wp_viewports (viewport,
-- surface); `cshape` the pointer's shape over its surfaces (wp_cursor_shape_device_v1.shape: 1 the
-- default; 0 hidden, wl_pointer.set_cursor with no surface; a cursor surface of its own is not
-- drawn: the default)
data St = St { objs :: List (Int, Int), bufs :: List Buf, surfs :: List Surf, serial :: Int,
               keyboards :: List Int, pointers :: List Int, focus :: Int, pfocus :: Int,
               seatV :: Int, kmSize :: Int, cfgW :: Int, cfgH :: Int, poss :: List Pos,
               csd :: Bool, paced :: Bool, held :: List Int, flying :: List Int,
               outs :: List Output, outObjs :: List (Int, Int), entered :: List (Int, Int),
               srcMimes :: List (Int, String), devices :: List Int, newDevs :: List Int,
               clips :: List Clip, nextSrv :: Int, fserial :: Int, pdevices :: List Int,
               pnewDevs :: List Int, srcActs :: List (Int, Int), ddmV :: Int, dndOffer :: Int,
               dndDev :: Int, lays :: List Lay, lks :: List (Int, Int), idles :: List Idle,
               outVs :: List (Int, Int), xouts :: List (Int, Int), actq :: List Activ,
               vps :: List (Int, Int), cshape :: Int }

-- an activation request (xdg_activation_v1) for the server: a token object committed, to be given
-- a token (`TokenAsked`), or a surface to be activated — raised, given the keyboard — with a token
-- (`Activate` token surface)
data Activ = TokenAsked Int | Activate String Int

-- an idle notification (ext_idle_notification_v1 `iid`): told `idled` once no input came for
-- `itmo` milliseconds, `resumed` at the next input; `iidle` whether it was told idled last
data Idle = Idle { iid :: Int, itmo :: Int, iidle :: Bool }

-- the states of a session lock (ext_session_lock_v1) in `lks` (lock, state): asked for, given
-- (the client was told `locked`), unlocked (unlock_and_destroy), refused (told `finished`), let go
-- while it was given (destroyed without unlocking: the session stays locked, with no one's surfaces)
lockAsked :: Int
lockAsked = 0
lockGiven :: Int
lockGiven = 1
lockUnlocked :: Int
lockUnlocked = 2
lockRefused :: Int
lockRefused = 3
lockDropped :: Int
lockDropped = 4

-- the layer a lock surface (ext_session_lock_surface_v1) is kept in among the layer surfaces, and
-- its rank among the windows: above every other
lockLayer :: Int
lockLayer = 5
lockRank :: Int
lockRank = 7

-- a request about selection `kind` (0: the clipboard, 1: the primary selection — text selected,
-- pasted with the middle button): a source made it (`SetSel kind src`), the client cleared it
-- (`ClearSel kind`), or a source was destroyed (`SrcGone kind src`)
-- …or about a drag (kind 2): one started with source `src` and icon surface `icon` (`DragStart src
-- icon`; a source 0: within the client, an icon 0: none), the target accepting a mime type ("": none), choosing actions (`DragActs` actions,
-- preferred), done with it (`DragDone`: finish), or its offer destroyed (`DragGone`)
data Clip = SetSel Int Int | ClearSel Int | SrcGone Int Int | DragStart Int Int | DragAccept String
          | DragActs Int Int | DragDone | DragGone

-- the selection a request is about (2: a drag)
clipKind :: Clip -> Int
clipKind q = case q of
  SetSel k _ -> k
  ClearSel k -> k
  SrcGone k _ -> k
  _ -> 2

-- the first id of the objects a server makes
serverIds :: Int
serverIds = 4278190080

-- a new client: only wl_display (object 1) exists
fresh :: St
fresh = St [(1, ifDisplay)] Nil Nil 1 Nil Nil 0 0 1 0 0 0 Nil False False Nil Nil headless Nil Nil
           Nil Nil Nil Nil serverIds 0 Nil Nil Nil 0 0 0 Nil Nil Nil Nil Nil Nil Nil 1

-- the frame callbacks held now go with the frame going to the screen
armFrames :: St -> St
armFrames s = if held s == Nil then s else s { flying = flying s ++ held s, held = Nil }

-- the frame on its way shown at time `ms`: its callbacks fire (done, then gone)
fireFrames :: St -> Int -> Out
fireFrames s ms =
  if flying s == Nil then Out s Nil Nil
  else
    let ev = concatMap (\cb -> msg cb 0 [ms] ++ deleted cb) (flying s) in
    let objs2 = filter (\p -> not (elem (fst p) (flying s))) (objs s) in
    Out (s { objs = objs2, flying = Nil }) ev Nil

ifaceOf :: Int -> List (Int, Int) -> Int
ifaceOf o t = fromMaybe ifNone (lookup o t)

without :: Int -> List (Int, Int) -> List (Int, Int)
without o t = filter (\p -> fst p /= o) t

bufOf :: Int -> List Buf -> Maybe Buf
bufOf o bs = find (\b -> bid b == o) bs

surfOf :: Int -> List Surf -> Maybe Surf
surfOf o ss = find (\s -> sid s == o) ss

-- the surface whose xdg_surface is `x`
surfOfXdg :: Int -> List Surf -> Maybe Surf
surfOfXdg x ss = find (\s -> xdg s == x) ss

-- the surface whose xdg_surface is `x` (0: none)
sidOfXdg :: Int -> List Surf -> Int
sidOfXdg x ss = case surfOfXdg x ss of
  Just p -> sid p
  Nothing -> 0

-- the surfaces with surface `o` replaced
putSurf :: Surf -> List Surf -> List Surf
putSurf n ss = map (\s -> if sid s == sid n then n else s) ss

-- wl_shm_pool `o` destroyed: its buffers keep its memory, which the server keeps under a new id
-- (`nextSrv`: the client may make a new object `o`) until the last of them is destroyed
poolGone :: Int -> St -> Out
poolGone o s = do
  let k = nextSrv s
  destroyed o (s { bufs = map (\b -> if bpool b == o then b { bpool = k } else b) (bufs s),
                   nextSrv = k + 1 })

-- wl_display.delete_id: the client may reuse the id
deleted :: Int -> List Int
deleted o = msg 1 1 [o]

-- what a request gives: the state after it, the events, the buffers shown
data Out = Out { st :: St, events :: List Int, shown :: List Int }

-- the state with object `o` added as interface `i`
added :: Int -> Int -> St -> St
added o i s = s { objs = Cons (o, i) (objs s) }

-- object `o` destroyed by the client (a role object: its surface unmapped, without the role)
destroyed :: Int -> St -> Out
destroyed o s = Out (s { objs = without o (objs s), bufs = filter (\b -> bid b /= o) (bufs s),
                         surfs = map (unrole o) (filter (\x -> sid x /= o) (surfs s)),
                         poss = filter (\p -> posId p /= o) (poss s),
                         lays = filter (\l -> lid l /= o && lsf l /= o) (lays s),
                         idles = filter (\n -> iid n /= o) (idles s),
                         outVs = filter (\p -> fst p /= o) (outVs s),
                         xouts = filter (\p -> fst p /= o) (xouts s),
                         vps = filter (\p -> fst p /= o && snd p /= o) (vps s),
                         keyboards = filter (\k -> k /= o) (keyboards s),
                         pointers = filter (\k -> k /= o) (pointers s),
                         focus = if focus s == o then 0 else focus s,
                         pfocus = if pfocus s == o then 0 else pfocus s })
                    (if o >= serverIds then Nil else deleted o) Nil

-- surface `x` without role object `o` (its xdg_toplevel, xdg_popup or wl_subsurface), unmapped
unrole :: Int -> Surf -> Surf
unrole o x =
  if top x == o then x { top = 0, configured = False, current = 0 }
  else if pop x == o then x { pop = 0, par = 0, grabbed = False, configured = False, current = 0 }
  else if sub x == o then x { sub = 0, par = 0, current = 0 }
  else x

quiet :: St -> Out
quiet s = Out s Nil Nil

-- ─── requests ────────────────────────────────────────────────────────────────────────────────────
handle :: St -> Msg -> Out
handle s m =
  let i = ifaceOf (obj m) (objs s) in
  let o = op m in
  let a = args m in
  let a0 = argAt 0 a in
  if i == ifDisplay then
    -- sync(callback): done at once, then the callback is gone; get_registry(registry)
    if o == 0 then Out s (msg a0 0 [serial s] ++ deleted a0) Nil
    else if o == 1 then Out (added a0 ifRegistry s) (globalsTo (csd s) a0 (outs s)) Nil
    else quiet s
  else if i == ifRegistry then
    -- bind(name, interface, version, id)
    let rest = drop 1 a in
    let code = ifaceCode (argString rest) in
    let after = afterString rest in
    let evs = bindEvents code (argAt 1 after) (argAt 0 after) a0 (outs s) in
    let s2 = boundAs code (argAt 1 after) (argAt 0 after) a0 s in
    Out (added (argAt 1 after) code s2) evs Nil
  else if i == ifCompositor then
    -- create_surface(id), create_region(id)
    if o == 0 then
      Out ((added a0 ifSurface s) { surfs = Cons (newSurf a0) (surfs s) }) Nil Nil
    else if o == 1 then quiet (added a0 ifRegion s)
    else quiet s
  else if i == ifShm then
    -- create_pool(id, fd, size): the fd is the server's part
    if o == 0 then quiet (added a0 ifPool s) else quiet s
  else if i == ifPool then
    -- create_buffer(id, offset, width, height, stride, format), destroy, resize(size)
    if o == 0 then
      Out ((added a0 ifBuffer s) { bufs = Cons (Buf a0 (obj m) (argAt 1 a) (argAt 2 a) (argAt 3 a)
                                                    (argAt 4 a)) (bufs s) }) Nil Nil
    else if o == 1 then poolGone (obj m) s
    else quiet s
  else if i == ifSurface then surfaceRequest s m
  else if i == ifWmBase then
    -- destroy, create_positioner(id), get_xdg_surface(id, surface), pong(serial)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then
      quiet ((added a0 ifPositioner s) { poss = Cons (Pos a0 0 0 0 0 0 0 0 0 0 0) (poss s) })
    else if o == 2 then case surfOf (argAt 1 a) (surfs s) of
      Just x -> quiet ((added a0 ifXdgSurface s) { surfs = putSurf (x { xdg = a0 }) (surfs s) })
      Nothing -> quiet (added a0 ifXdgSurface s)
    else quiet s
  else if i == ifXdgSurface then
    -- destroy, get_toplevel(id), get_popup(id, parent, positioner), set_window_geometry(x, y, w,
    -- h), ack_configure(serial)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then case surfOfXdg (obj m) (surfs s) of
      Just x -> quiet ((added a0 ifToplevel s) { surfs = putSurf (x { top = a0 }) (surfs s) })
      Nothing -> quiet (added a0 ifToplevel s)
    else if o == 2 then newPopup s (obj m) a0 (argAt 1 a) (argAt 2 a)
    else if o == 3 then case surfOfXdg (obj m) (surfs s) of
      Just x -> quiet (s { surfs = putSurf (x { geoX = signed a0, geoY = signed (argAt 1 a) }) (surfs s) })
      Nothing -> quiet s
    else quiet s
  else if i == ifPositioner then positionerRequest s m
  else if i == ifPopup then
    -- destroy, grab(seat, serial)
    if o == 0 then popupGone s (obj m)
    else if o == 1 then popupGrab s (obj m)
    else quiet s
  else if i == ifSeat then
    -- get_pointer(id), get_keyboard(id), get_touch(id), release
    if o == 0 then quiet ((added a0 ifPointer s) { pointers = Cons a0 (pointers s) })
    else if o == 1 then newKeyboard a0 s
    else if o == 2 then quiet (added a0 ifInput s)
    else destroyed (obj m) s
  else if i == ifPointer then
    -- set_cursor(serial, surface, x, y): no surface hides the pointer, one is not drawn (the
    -- default shape instead); release (1)
    if o == 0 then quiet (s { cshape = if argAt 1 a == 0 then 0 else 1 })
    else if o == 1 then destroyed (obj m) s else quiet s
  else if i == ifKeyboard then
    -- release (0)
    if o == 0 then destroyed (obj m) s else quiet s
  else if i == ifSubcompositor then
    -- destroy, get_subsurface(id, surface, parent)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then case surfOf (argAt 1 a) (surfs s) of
      Just x -> quiet ((added a0 ifSubsurface s)
                         { surfs = putSurf (x { sub = a0, par = argAt 2 a, rx = 0, ry = 0 }) (surfs s) })
      Nothing -> quiet (added a0 ifSubsurface s)
    else quiet s
  else if i == ifSubsurface then
    -- destroy, set_position(x, y), place_above, place_below, set_sync, set_desync: the position
    -- is taken at once (not at the parent's next commit), the stacking order stays
    if o == 0 then destroyed (obj m) s
    else if o == 1 then case find (\x -> sub x == obj m) (surfs s) of
      Just x -> quiet (s { surfs = putSurf (x { rx = signed a0, ry = signed (argAt 1 a) }) (surfs s) })
      Nothing -> quiet s
    else quiet s
  else if i == ifDecoManager then
    -- destroy, get_toplevel_decoration(id, toplevel): always drawn by the server (mode 2)
    if o == 0 then destroyed (obj m) s
    else if o == 1 then Out (added a0 ifDecoration s) (msg a0 0 [2]) Nil
    else quiet s
  else if i == ifDecoration then
    -- destroy, set_mode(mode), unset_mode: the mode stays server-side
    if o == 0 then destroyed (obj m) s else Out s (msg (obj m) 0 [2]) Nil
  else if i == ifOutput then
    -- release (version 3)
    if o == 0 then destroyed (obj m) (forgetOutput (obj m) s) else quiet s
  else if i == ifDataManager then
    -- create_data_source(id), get_data_device(id, seat)
    if o == 0 then quiet (added a0 ifDataSource s)
    else if o == 1 then
      quiet (added a0 ifDataDevice (s { devices = Cons a0 (devices s), newDevs = Cons a0 (newDevs s) }))
    else quiet s
  else if i == ifDataDevice then
    -- start_drag(source, origin, icon, serial), set_selection(source, serial), release (2). Only a
    -- client with the keyboard focus sets the selection, with a serial given since it got it; a
    -- source refused is cancelled. A drag starts from a surface under the pointer; its icon surface
    -- (0: none) is drawn at the pointer while it goes on.
    if o == 0 then
      if pfocus s /= 0 then quiet (s { clips = clips s ++ [DragStart a0 (argAt 2 a)] })
      else if a0 /= 0 then cancelSource a0 s
      else quiet s
    else if o == 1 then
      chooseSel 0 a0 (argAt 1 a) s
    else if o == 2 then
      destroyed (obj m) (s { devices = filter (\d -> d /= obj m) (devices s),
                             newDevs = filter (\d -> d /= obj m) (newDevs s) })
    else quiet s
  else if i == ifDataSource then
    -- offer(mime type), destroy (1), set_actions(actions) (2)
    if o == 0 then quiet (s { srcMimes = srcMimes s ++ [(obj m, argString a)] })
    else if o == 1 then
      destroyed (obj m) (s { srcMimes = filter (\p -> fst p /= obj m) (srcMimes s),
                             srcActs = filter (\p -> fst p /= obj m) (srcActs s),
                             clips = clips s ++ [SrcGone 0 (obj m)] })
    else if o == 2 then quiet (s { srcActs = Cons (obj m, a0) (filter (\p -> fst p /= obj m) (srcActs s)) })
    else quiet s
  else if i == ifDataOffer then
    -- accept(serial, mime type), receive(mime type, fd) (the fd is the server's part), destroy (2),
    -- finish (3), set_actions(actions, preferred) (4): for the offer of a drag, told to the server
    let dnd = obj m == dndOffer s && obj m /= 0 in
    if o == 2 then
      if dnd then destroyed (obj m) (s { dndOffer = 0, clips = clips s ++ [DragGone] })
      else destroyed (obj m) s
    else if dnd && o == 0 then quiet (s { clips = clips s ++ [DragAccept (argString (drop 1 a))] })
    else if dnd && o == 3 then quiet (s { clips = clips s ++ [DragDone] })
    else if dnd && o == 4 then quiet (s { clips = clips s ++ [DragActs a0 (argAt 1 a)] })
    else quiet s
  else if i == ifPrimManager then
    -- create_source(id), get_device(id, seat), destroy
    if o == 0 then quiet (added a0 ifPrimSource s)
    else if o == 1 then
      quiet (added a0 ifPrimDevice (s { pdevices = Cons a0 (pdevices s), pnewDevs = Cons a0 (pnewDevs s) }))
    else destroyed (obj m) s
  else if i == ifPrimDevice then
    -- set_selection(source, serial), destroy
    if o == 0 then chooseSel 1 a0 (argAt 1 a) s
    else destroyed (obj m) (s { pdevices = filter (\d -> d /= obj m) (pdevices s),
                                pnewDevs = filter (\d -> d /= obj m) (pnewDevs s) })
  else if i == ifPrimSource then
    -- offer(mime type), destroy
    if o == 0 then quiet (s { srcMimes = srcMimes s ++ [(obj m, argString a)] })
    else destroyed (obj m) (s { srcMimes = filter (\p -> fst p /= obj m) (srcMimes s),
                                clips = clips s ++ [SrcGone 1 (obj m)] })
  else if i == ifPrimOffer then
    -- receive(mime type, fd) (the fd is the server's part), destroy
    if o == 1 then destroyed (obj m) s else quiet s
  else if i == ifLayerShell then
    -- get_layer_surface(id, surface, output, layer, namespace), destroy (version 3)
    if o == 0 then
      let scr = if argAt 2 a == 0 then 0 else fromMaybe 0 (lookup (argAt 2 a) (outObjs s)) in
      quiet ((added a0 ifLayerSurface s)
               { lays = Cons (Lay a0 (argAt 1 a) scr (argAt 3 a) 0 0 0 0 0 0 0 0 0 False 0 0) (lays s) })
    else destroyed (obj m) s
  else if i == ifLayerSurface then layerRequest s m
  else if i == ifXdgOutputs then
    -- destroy, get_xdg_output(id, output): the screen's place and size on the canvas, its name
    -- and description, then done (zxdg_output_v1's, and wl_output's: version 3 ends with that)
    if o == 1 then
      let sc = screenOf (fromMaybe 0 (lookup (argAt 1 a) (outObjs s))) s in
      Out ((added a0 ifXdgOutput s) { xouts = Cons (a0, argAt 1 a) (xouts s) })
          (msg a0 0 [ox sc, 0] ++ msg a0 1 [ow sc, oh sc] ++ msg a0 3 (strWords (oname sc))
             ++ msg a0 4 (strWords ("axwl " ++ oname sc)) ++ msg a0 2 Nil ++ msg (argAt 1 a) 2 Nil)
          Nil
    else destroyed (obj m) s
  else if i == ifXdgOutput then destroyed (obj m) s
  else if i == ifLockManager then
    -- destroy, lock(id): asked for (the server gives it, or refuses it, after the requests)
    if o == 1 then quiet ((added a0 ifSessionLock s) { lks = lks s ++ [(a0, lockAsked)] })
    else destroyed (obj m) s
  else if i == ifSessionLock then
    -- destroy 0, get_lock_surface(id, surface, output) 1: a surface covering that screen, above
    -- everything, taking the keyboard; unlock_and_destroy 2
    if o == 1 then
      -- (told its size at once: the client waits for it before its first commit)
      let scr = fromMaybe 0 (lookup (argAt 2 a) (outObjs s)) in
      let sc = screenOf scr s in
      let n = serial s in
      Out ((added a0 ifLockSurface s)
             { lays = Cons (Lay a0 (argAt 1 a) scr lockLayer 15 0 0 0 0 0 0 0 1 True (ow sc) (oh sc)) (lays s),
               serial = n + 1 })
          (msg a0 0 [n, ow sc, oh sc]) Nil
    else
      let st = if o == 2 then lockUnlocked else lockDropped in
      destroyed (obj m) (s { lks = map (\p -> if fst p == obj m && snd p == lockGiven then (fst p, st)
                                              else p) (lks s) })
  else if i == ifLockSurface then
    -- destroy, ack_configure(serial)
    if o == 0 then destroyed (obj m) s else quiet s
  else if i == ifIdleNotifier then
    -- destroy, get_idle_notification(id, timeout, seat)
    if o == 1 then quiet ((added a0 ifIdleNote s) { idles = idles s ++ [Idle a0 (argAt 1 a) False] })
    else destroyed (obj m) s
  else if i == ifIdleNote then destroyed (obj m) s
  else if i == ifActivation then
    -- destroy 0, get_activation_token(id) 1, activate(token, surface) 2
    if o == 1 then quiet (added a0 ifActToken s)
    else if o == 2 then
      quiet (s { actq = actq s ++ [Activate (argString a) (argAt 0 (afterString a))] })
    else destroyed (obj m) s
  else if i == ifActToken then
    -- set_serial(serial, seat) 0, set_app_id 1, set_surface 2 (what it is for: not checked), commit
    -- 3 (a token asked for: given by `done`), destroy 4
    if o == 3 then quiet (s { actq = actq s ++ [TokenAsked (obj m)] })
    else if o == 4 then destroyed (obj m) s
    else quiet s
  else if i == ifViewporter then
    -- destroy 0, get_viewport(id, surface) 1
    if o == 1 then quiet ((added a0 ifViewport s) { vps = Cons (a0, argAt 1 a) (vps s) })
    else destroyed (obj m) s
  else if i == ifViewport then viewportRequest s m
  else if i == ifFracManager then
    -- destroy 0, get_fractional_scale(id, surface) 1: told the scale it is drawn at, 1 (120ths)
    if o == 1 then Out (added a0 ifFracScale s) (msg a0 0 [120]) Nil
    else destroyed (obj m) s
  else if i == ifFracScale then destroyed (obj m) s
  else if i == ifCursorShapes then
    -- destroy 0, get_pointer(id, pointer) 1, get_tablet_tool_v2(id, tool) 2
    if o == 1 || o == 2 then quiet (added a0 ifCursorDevice s) else destroyed (obj m) s
  else if i == ifCursorDevice then
    -- destroy 0, set_shape(serial, shape) 1 (shapes 1 … 34)
    if o == 1 then quiet (if argAt 1 a >= 1 && argAt 1 a <= 34 then s { cshape = argAt 1 a } else s)
    else destroyed (obj m) s
  else if i == ifRegion || i == ifBuffer || i == ifToplevel then
    -- destroy is request 0 of each
    if o == 0 then destroyed (obj m) s else quiet s
  else quiet s

-- wp_viewport: destroy 0 (the surface shows its whole buffer again from its next commit),
-- set_source(x, y, w, h: 1/256 pixels; all -1: unset) 1, set_destination(w, h; -1, -1: unset) 2;
-- applied at the surface's next commit
viewportRequest :: St -> Msg -> Out
viewportRequest s m = do
  let a = args m
  let o = op m
  let sf = fromMaybe 0 (lookup (obj m) (vps s))
  case surfOf sf (surfs s) of
    Nothing -> if o == 0 then destroyed (obj m) s else quiet s
    Just x ->
      if o == 0 then destroyed (obj m) (s { surfs = putSurf (x { pvSrc = Nil, pvDst = Nil }) (surfs s) })
      else if o == 1 then do
        let r = map (\k -> signed (argAt k a)) [0, 1, 2, 3]
        let unset = all (\v -> v == 0 - 256) r
        quiet (s { surfs = putSurf (x { pvSrc = if unset then Nil else r }) (surfs s) })
      else if o == 2 then do
        let w = signed (argAt 0 a)
        let h = signed (argAt 1 a)
        quiet (s { surfs = putSurf (x { pvDst = if w <= 0 || h <= 0 then Nil else [w, h] }) (surfs s) })
      else quiet s

-- what surface `sf` shows of buffer `f` and at what size, from its viewport: [x, y, w, h of the
-- buffer (whole pixels, inside it), w, h shown]; Nil: the whole buffer at its own size (no
-- viewport, or one that changes nothing)
viewOf :: Int -> St -> Buf -> List Int
viewOf sf t f = case surfOf sf (surfs t) of
  Nothing -> Nil
  Just x -> viewIn (vSrc x) (vDst x) (bw f) (bh f)

viewIn :: List Int -> List Int -> Int -> Int -> List Int
viewIn src dst w h =
  if length src /= 4 && length dst /= 2 then Nil
  else do
    let sx = if length src == 4 then min (max 0 (argAt 0 src / 256)) (w - 1) else 0
    let sy = if length src == 4 then min (max 0 (argAt 1 src / 256)) (h - 1) else 0
    let sw = if length src == 4 then min (max 1 ((argAt 2 src + 255) / 256)) (w - sx) else w
    let sh = if length src == 4 then min (max 1 ((argAt 3 src + 255) / 256)) (h - sy) else h
    let dw = if length dst == 2 then argAt 0 dst else sw
    let dh = if length dst == 2 then argAt 1 dst else sh
    if w <= 0 || h <= 0 || (sx == 0 && sy == 0 && sw == w && sh == h && dw == w && dh == h) then Nil
    else [sx, sy, sw, sh, dw, dh]

-- wl_surface: destroy, attach(buffer, x, y: the new buffer's offset), damage(x, y, w, h) 2, frame(callback), commit,
-- damage_buffer(x, y, w, h) 9; the rest (regions, scale, …) does not change what this server shows.
-- Surface and buffer coordinates are the same here (scale 1, no transform).
surfaceRequest :: St -> Msg -> Out
surfaceRequest s m =
  let o = op m in
  let a0 = argAt 0 (args m) in
  case surfOf (obj m) (surfs s) of
    Nothing -> quiet s
    Just x ->
      if o == 0 then destroyed (obj m) s
      else if o == 1 then
        let a = args m in
        quiet (s { surfs = putSurf (x { attached = a0, attX = signed (argAt 1 a),
                                        attY = signed (argAt 2 a) }) (surfs s) })
      else if o == 3 then
        quiet ((added a0 ifCallback s) { surfs = putSurf (x { frames = frames x ++ [a0] }) (surfs s) })
      else if o == 6 then layerCommit (commit s x) x
      else if o == 2 || o == 9 then
        let a = args m in
        let r = [signed a0, signed (argAt 1 a), signed (argAt 2 a), signed (argAt 3 a)] in
        quiet (s { surfs = putSurf (x { pdamage = addDamage r (pdamage x) }) (surfs s) })
      else quiet s

-- the most rectangles of damage kept for a frame: past them, the whole buffer counts as damaged
maxDamage :: Int
maxDamage = 16

-- the whole buffer as one rectangle (clipped to the buffer where it is used)
wholeDamage :: List Int
wholeDamage = [0, 0, 2147483647, 2147483647]

-- rectangle `r` (x, y, w, h) added to damage `ds`; an empty one is dropped
addDamage :: List Int -> List Int -> List Int
addDamage r ds =
  if argAt 2 r <= 0 || argAt 3 r <= 0 then ds
  else if length ds >= 4 * maxDamage then wholeDamage
  else ds ++ r

-- a commit: the attached buffer is shown and released (a null one unmaps the surface), the frame
-- callbacks fire (or, paced, wait for the screen); the first commit of a toplevel or a popup is
-- answered with its first configure
-- (a toplevel: size 0x0, the client chooses; a popup: where its positioner put it), and a
-- toplevel's first buffer gives it the keyboard focus when the client has none
commit :: St -> Surf -> Out
commit s x =
  let b = attached x in
  let shownNow = if b > 0 then [b] else Nil in
  let release = if b > 0 then msg b 0 Nil else Nil in
  let done = if paced s then Nil else concatMap (\cb -> msg cb 0 [serial s] ++ deleted cb) (frames x) in
  let first = (top x /= 0 || pop x /= 0) && not (configured x) in
  let configure =
        if not first then Nil
        else if top x /= 0 then msg (top x) 0 (sizeArgs s) ++ msg (xdg x) 0 [serial s]
        else msg (pop x) 0 [rx x, ry x, popW x, popH x] ++ msg (xdg x) 0 [serial s] in
  -- the damage goes with the buffer it describes; a commit without one shows nothing new
  -- (a buffer attached with an offset moves the content by it: wl_surface.attach's x, y)
  let x2 = x { attached = -1, frames = Nil, configured = configured x || first,
               current = if b > 0 then b else if b == 0 then 0 else current x,
               damage = if b > 0 then pdamage x else damage x, pdamage = Nil,
               hotX = if b >= 0 then hotX x + attX x else hotX x,
               hotY = if b >= 0 then hotY x + attY x else hotY x, attX = 0, attY = 0,
               vSrc = pvSrc x, vDst = pvDst x } in
  let objs2 = if paced s then objs s else filter (\p -> not (elem (fst p) (frames x))) (objs s) in
  let s2 = s { objs = objs2, surfs = putSurf x2 (surfs s), serial = serial s + 1,
               held = if paced s then held s ++ frames x else held s } in
  -- a toplevel's first buffer takes the keyboard focus when the client has none
  if b > 0 && top x /= 0 && configured x && current x == 0 && focus s == 0 then
    case focusSurface s2 (sid x) of
      Out s3 ev _ -> Out s3 (configure ++ release ++ done ++ ev) shownNow
  else Out s2 (configure ++ release ++ done) shownNow

-- xdg_toplevel.configure's arguments: the size (0x0: the client chooses) and no states (a
-- floating window)
sizeArgs :: St -> List Int
sizeArgs s = if cfgW s > 0 then [cfgW s, cfgH s, 0] else [0, 0, 0]

-- the client's toplevels told their new size (`w`x`h`)
reconfigure :: St -> Int -> Int -> Out
reconfigure s w h =
  let s2 = s { cfgW = w, cfgH = h } in
  let n = serial s in
  let tops = filter (\x -> top x /= 0 && configured x) (surfs s) in
  let ev = concatMap (\x -> msg (top x) 0 (sizeArgs s2) ++ msg (xdg x) 0 [n]) tops in
  Out (s2 { serial = n + 1 }) ev Nil

-- toplevel surface `o` alone told its new size `w`x`h` (its window resized by a drag); the size
-- new toplevels get stays
resizeTop :: St -> Int -> Int -> Int -> Out
resizeTop s o w h =
  let n = serial s in
  let tops = filter (\x -> sid x == o && top x /= 0 && configured x) (surfs s) in
  let ev = concatMap (\x -> msg (top x) 0 [w, h, 0] ++ msg (xdg x) 0 [n]) tops in
  Out (s { serial = n + 1 }) ev Nil

-- ─── popups and subsurfaces ─────────────────────────────────────────────────────────────────────
-- xdg_positioner: destroy, set_size(w, h), set_anchor_rect(x, y, w, h), set_anchor(a),
-- set_gravity(g), set_constraint_adjustment (not done: a popup is not moved to stay on screen),
-- set_offset(x, y)
positionerRequest :: St -> Msg -> Out
positionerRequest s m =
  let o = op m in
  let a = args m in
  let v k = signed (argAt k a) in
  case find (\p -> posId p == obj m) (poss s) of
    Nothing -> if o == 0 then destroyed (obj m) s else quiet s
    Just p ->
      if o == 0 then destroyed (obj m) s
      else
        let p2 = if o == 1 then p { posW = v 0, posH = v 1 }
                 else if o == 2 then p { arX = v 0, arY = v 1, arW = v 2, arH = v 3 }
                 else if o == 3 then p { anchor = v 0 }
                 else if o == 4 then p { gravity = v 0 }
                 else if o == 6 then p { offX = v 0, offY = v 1 }
                 else p in
        quiet (s { poss = map (\q -> if posId q == obj m then p2 else q) (poss s) })

-- which side of a rectangle an anchor or gravity is on, across (-1 left, 0 middle, 1 right) and
-- down (-1 top, 0 middle, 1 bottom)
across :: Int -> Int
across k = if k == 3 || k == 5 || k == 6 then -1 else if k == 4 || k == 7 || k == 8 then 1 else 0

down :: Int -> Int
down k = if k == 1 || k == 5 || k == 7 then -1 else if k == 2 || k == 6 || k == 8 then 1 else 0

-- where a popup goes, [x, y] in its parent's window geometry: from the anchor point of the anchor
-- rectangle, extending the way of the gravity, moved by the offset
placePopup :: Pos -> List Int
placePopup p =
  let ax = arX p + (across (anchor p) + 1) * arW p / 2 in
  let ay = arY p + (down (anchor p) + 1) * arH p / 2 in
  [ax + (across (gravity p) - 1) * posW p / 2 + offX p, ay + (down (gravity p) - 1) * posH p / 2 + offY p]

-- xdg_surface `xs`'s get_popup(id `pid`, parent xdg_surface `pxs`, positioner `po`)
newPopup :: St -> Int -> Int -> Int -> Int -> Out
newPopup s xs pid pxs po =
  let s2 = added pid ifPopup s in
  let parent = if pxs == 0 then 0 else sidOfXdg pxs (surfs s) in
  case surfOfXdg xs (surfs s) of
    Nothing -> quiet s2
    Just x -> case find (\p -> posId p == po) (poss s) of
      Nothing -> quiet s2
      Just p -> case placePopup p of
        Cons px (Cons py _) ->
          quiet (s2 { surfs = putSurf (x { pop = pid, par = parent, rx = px, ry = py,
                                             popW = posW p, popH = posH p }) (surfs s) })
        _ -> quiet s2

-- xdg_popup `o` destroyed: its surface unmapped; the keyboard focus it had goes back to its parent
popupGone :: St -> Int -> Out
popupGone s o = case find (\x -> pop x == o) (surfs s) of
  Nothing -> destroyed o s
  Just x -> case destroyed o s of
    Out s2 ev sh ->
      if focus s == sid x then case focusSurface s2 (par x) of
        Out s3 ev2 _ -> Out s3 (ev ++ ev2) sh
      else Out s2 ev sh

-- xdg_popup `o` takes the grab: the keyboard focus, until it is dismissed
popupGrab :: St -> Int -> Out
popupGrab s o = case find (\x -> pop x == o) (surfs s) of
  Nothing -> quiet s
  Just x -> focusSurface (s { surfs = putSurf (x { grabbed = True }) (surfs s) }) (sid x)

-- whether a popup of the client has the grab
hasGrab :: St -> Bool
hasGrab s = any (\x -> grabbed x) (surfs s)

-- whether surface `o` is one of the client's popups
isPopup :: Int -> St -> Bool
isPopup o s = any (\x -> sid x == o && pop x /= 0) (surfs s)

-- the popups with the grab dismissed (popup_done, the newest first); the client destroys them
dismissPopups :: St -> Out
dismissPopups s =
  let ev = concatMap (\x -> if grabbed x then msg (pop x) 1 Nil else Nil) (surfs s) in
  Out (s { surfs = map (\x -> x { grabbed = False }) (surfs s) }) ev Nil

-- [root, x, y]: the toplevel surface `o` is drawn with (itself, or the one its chain of parents
-- ends at) and where its origin is from the toplevel's; Nil: no role, or a parent without one
-- (`fuel` stops a chain of subsurfaces a client made into a loop)
placeOf :: St -> Int -> Int -> List Int
placeOf s o fuel =
  if fuel <= 0 then Nil
  else case surfOf o (surfs s) of
    Nothing -> Nil
    Just x ->
      if top x /= 0 || isLayer o s then [o, 0, 0]
      else if pop x == 0 && sub x == 0 then Nil
      else case surfOf (par x) (surfs s) of
        Nothing -> Nil
        Just p -> case placeOf s (par x) (fuel - 1) of
          Cons r (Cons ox (Cons oy _)) ->
            if pop x /= 0 then [r, ox + geoX p + rx x - geoX x, oy + geoY p + ry x - geoY x]
            else [r, ox + rx x, oy + ry x]
          _ -> Nil

-- [surface, root, x, y] of the surface showing buffer `b`, placed as `placeOf`; Nil: none
placeShowing :: Int -> St -> List Int
placeShowing b s = case find (\x -> current x == b) (surfs s) of
  Just x -> case placeOf s (sid x) 16 of
    Nil -> Nil
    pl -> Cons (sid x) pl
  Nothing -> Nil

-- where surface `o`'s window geometry starts in it, [x, y] ([0, 0]: none set)
geoOf :: Int -> St -> List Int
geoOf o s = case surfOf o (surfs s) of
  Just x -> [geoX x, geoY x]
  Nothing -> [0, 0]

-- [root, x, y] of surface `o` when it shows a buffer and has a place; Nil: it is not drawn
drawnAt :: Int -> St -> List Int
drawnAt o s =
  if any (\x -> sid x == o && current x /= 0) (surfs s) then placeOf s o 16 else Nil

-- the damage of the frame the surface showing buffer `b` shows (x, y, w, h quads)
damageShowing :: Int -> St -> List Int
damageShowing b s = case find (\x -> current x == b) (surfs s) of
  Just x -> damage x
  Nothing -> wholeDamage

-- the toplevel surface showing buffer `b` (0: none, or not a toplevel)
topShowing :: Int -> St -> Int
topShowing b s = case find (\x -> current x == b && top x /= 0) (surfs s) of
  Just x -> sid x
  Nothing -> 0

-- whether surface `o` is a toplevel showing a buffer
isShownTop :: Int -> St -> Bool
isShownTop o s = any (\x -> sid x == o && top x /= 0 && current x /= 0) (surfs s)

-- the surface showing buffer `b` (0: none)
surfShowing :: Int -> St -> Int
surfShowing b s = case find (\x -> current x == b) (surfs s) of
  Just x -> sid x
  Nothing -> 0

-- ─── layer surfaces (zwlr_layer_shell_v1) ──────────────────────────────────────────────────────
-- A layer surface is placed by the server on its screen, by its anchors and margins, below the
-- windows (background, bottom) or above them (top, overlay), and moves with no window; a panel's
-- exclusive zone keeps new windows out of its band. Its first commit (no buffer yet) is answered
-- with configure(serial, width, height) 0; so is a commit after a change that gives it another
-- size, or after it was unmapped (a null buffer). Popups (menus) take it as their parent through
-- get_popup. Not done: the exclusive zones of the others moving a surface with none (a surface
-- is placed on the whole screen), closed when its screen goes, set_exclusive_edge (version 5).

-- zwlr_layer_surface_v1: set_size(w, h) 0, set_anchor 1, set_exclusive_zone 2, set_margin(top,
-- right, bottom, left) 3, set_keyboard_interactivity 4, get_popup(popup) 5, ack_configure 6,
-- destroy 7, set_layer 8 (version 2). The state is taken at once (not at the next commit).
layerRequest :: St -> Msg -> Out
layerRequest s m =
  let o = op m in
  let a = args m in
  if o == 7 then destroyed (obj m) s
  else if o == 5 then case find (\l -> lid l == obj m) (lays s) of
    Just l -> case find (\x -> pop x == argAt 0 a) (surfs s) of
      Just x -> quiet (s { surfs = putSurf (x { par = lsf l }) (surfs s) })
      Nothing -> quiet s
    Nothing -> quiet s
  else quiet (s { lays = map (\l -> if lid l == obj m then layerSet o (map signed a) l else l) (lays s) })

-- layer surface `l` after request `o` with arguments `v`
layerSet :: Int -> List Int -> Lay -> Lay
layerSet o v l =
  if o == 0 then l { lw = argAt 0 v, lh = argAt 1 v }
  else if o == 1 then l { lanc = argAt 0 v }
  else if o == 2 then l { lexz = argAt 0 v }
  else if o == 3 then l { lmt = argAt 0 v, lmr = argAt 1 v, lmb = argAt 2 v, lml = argAt 3 v }
  else if o == 4 then l { lkbd = argAt 0 v }
  else if o == 8 then l { layer = argAt 0 v }
  else l

-- the layer surface of wl_surface `o`
layerOf :: Int -> St -> Maybe Lay
layerOf o s = find (\l -> lsf l == o) (lays s)

isLayer :: Int -> St -> Bool
isLayer o s = any (\l -> lsf l == o) (lays s)

-- screen `k` of the client's screens (the first when there is no such screen)
screenOf :: Int -> St -> Output
screenOf k s = outputNamed (if k == 0 then 7 else 19 + k) (outs s)

-- the size a layer surface is told on screen `o`: what it asked for, or the screen's width
-- (height) between its margins where it asked for 0 and is anchored to both sides
layerSize :: Lay -> Output -> List Int
layerSize l o =
  let a = lanc l in
  let w = if lw l == 0 && a .&. 12 == 12 then ow o - lml l - lmr l else lw l in
  let h = if lh l == 0 && a .&. 3 == 3 then oh o - lmt l - lmb l else lh l in
  [max 0 w, max 0 h]

-- a commit of surface `x` (before it: what `commit` did, `r`): a layer surface not yet configured,
-- unmapped by it, or whose size changed is told its size; one taking the keyboard exclusively
-- takes the focus with its first buffer
layerCommit :: Out -> Surf -> Out
layerCommit r x = case r of
  Out s ev sh -> case layerOf (sid x) s of
    Nothing -> Out s ev sh
    Just l -> do
      let b = attached x
      let sz = layerSize l (screenOf (lscr l) s)
      let w = argAt 0 sz
      let h = argAt 1 sz
      let unmapped = b == 0
      let tell = not unmapped && (not (lcfg l) || w /= lsw l || h /= lsh l)
      let n = serial s
      let l2 = if unmapped then l { lcfg = False } else if tell then l { lcfg = True, lsw = w, lsh = h } else l
      let s2 = s { lays = map (\k -> if lid k == lid l then l2 else k) (lays s),
                   serial = if tell then n + 1 else n }
      let ev2 = ev ++ (if tell then msg (lid l) 0 [n, w, h] else Nil)
      if b > 0 && current x == 0 && lkbd l == 1 then case focusSurface s2 (sid x) of
        Out s3 ev3 _ -> Out s3 (ev2 ++ ev3) sh
      else Out s2 ev2 sh

-- whether a configured layer (or lock) surface of the client is no longer the size its screen
-- gives it (the screen changed: the host window resized, a monitor's mode)
staleLayers :: St -> Bool
staleLayers s = any (\l -> lcfg l && layerSize l (screenOf (lscr l) s) /= [lsw l, lsh l]) (lays s)

-- each such surface told its new size (configure(serial, width, height) 0, as at its commit)
relayer :: St -> Out
relayer s = do
  let tell = foldl (\acc l -> case acc of
                      (n, ls, ev) -> do
                        let sz = layerSize l (screenOf (lscr l) s)
                        if lcfg l && sz /= [lsw l, lsh l] then
                          (n + 1, ls ++ [l { lsw = argAt 0 sz, lsh = argAt 1 sz }],
                           ev ++ msg (lid l) 0 [n, argAt 0 sz, argAt 1 sz])
                        else (n, ls ++ [l], ev)) (serial s, Nil, Nil) (lays s)
  case tell of
    (n, ls, ev) -> Out (s { lays = ls, serial = n }) ev Nil

-- [x, y] on the canvas of layer surface `o` showing a buffer of `w`x`h`: at the edges it is
-- anchored to (by its margins), centred between those it is not (or both); Nil: not a layer
-- surface
layerAt :: Int -> Int -> Int -> St -> List Int
layerAt o w h s = case layerOf o s of
  Nothing -> Nil
  Just l -> do
    let sc = screenOf (lscr l) s
    let a = lanc l
    let x = if a .&. 4 /= 0 && a .&. 8 == 0 then ox sc + lml l
            else if a .&. 8 /= 0 && a .&. 4 == 0 then ox sc + ow sc - w - lmr l
            else ox sc + lml l + (ow sc - lml l - lmr l - w) / 2
    let y = if a .&. 1 /= 0 && a .&. 2 == 0 then lmt l
            else if a .&. 2 /= 0 && a .&. 1 == 0 then oh sc - h - lmb l
            else lmt l + (oh sc - lmt l - lmb l - h) / 2
    [x, y]

-- where surface `o`'s window goes among the others, bottom to top: a background layer 0, a bottom
-- one 1, a window (and its popups) 2, a top layer 3, an overlay 4, a lock surface 7
layerRank :: Int -> St -> Int
layerRank o s = case layerOf o s of
  Just l -> if layer l == lockLayer then lockRank
            else if layer l <= 1 then max 0 (layer l) else min 4 (layer l + 1)
  Nothing -> 2

-- whether a click on surface `o` gives it the keyboard focus (not a layer surface that takes none)
takesFocus :: Int -> St -> Bool
takesFocus o s = case layerOf o s of
  Just l -> lkbd l /= 0
  Nothing -> True

-- whether a top or overlay layer surface showing a buffer holds the keyboard (exclusive): while it
-- does, a click gives the focus to nothing else
holdsKeyboard :: St -> Bool
holdsKeyboard s = any (\l -> lkbd l == 1 && layer l >= 2 && shows (lsf l) s) (lays s)

shows :: Int -> St -> Bool
shows o s = any (\x -> sid x == o && current x /= 0) (surfs s)

-- the bands of screen `k` the client's panels keep for themselves: [top, bottom, left, right]
-- (a positive exclusive zone of a surface showing a buffer, anchored to one edge or to one edge
-- and both its sides, with its margin on that edge)
zonesOn :: Int -> St -> List Int
zonesOn k s =
  foldl (\z l -> if lscr l /= k || lexz l <= 0 || not (shows (lsf l) s) then z
                 else addZone z (lanc l) l) [0, 0, 0, 0] (lays s)

addZone :: List Int -> Int -> Lay -> List Int
addZone z a l =
  let e = if a == 1 || a == 13 then 0 else if a == 2 || a == 14 then 1
          else if a == 4 || a == 7 then 2 else if a == 8 || a == 11 then 3 else -1 in
  let amt = lexz l + (if e == 0 then lmt l else if e == 1 then lmb l else if e == 2 then lml l else lmr l) in
  map (\i -> argAt i z + (if i == e then amt else 0)) [0, 1, 2, 3]

-- ─── the clipboard ──────────────────────────────────────────────────────────────────────────────
-- The selection is one client's wl_data_source; the server keeps whose, and its mime types. Each
-- other client is told of it through each of its wl_data_devices: a wl_data_offer the server
-- makes (data_offer(id), then offer(mime type) for each type, then selection(id)), or
-- selection(null) when there is none. A client reading it asks the offer to receive a type into a
-- pipe; the server hands the pipe to the source's client as wl_data_source.send(mime type, fd).

-- the mime types source `src` offers
mimesOf :: Int -> St -> List String
mimesOf src s = map snd (filter (\p -> fst p == src) (srcMimes s))

-- selection `kind` told: to every device of that kind (`all`) or to the new ones only; `has`:
-- there is a selection, with mime types `mimes`. (The two protocols differ only in numbers:
-- `selection` is event 5 of wl_data_device, 1 of the primary selection device.)
selectionTo :: Int -> Bool -> Bool -> List String -> St -> Out
selectionTo kind all has mimes s = do
  let devs = if kind == 0 then (if all then devices s else newDevs s)
             else (if all then pdevices s else pnewDevs s)
  let selOp = if kind == 0 then 5 else 1
  let n = nextSrv s
  let ids = range n (n + length devs - 1)
  let evs = if has then concatMap (\p -> offerEvents selOp (fst p) (snd p) mimes) (zip devs ids)
            else concatMap (\d -> msg d selOp [0]) devs
  let iface = if kind == 0 then ifDataOffer else ifPrimOffer
  let made = if has then map (\k -> (k, iface)) ids else Nil
  let s2 = if kind == 0 then s { newDevs = Nil } else s { pnewDevs = Nil }
  if length devs == 0 then Out s2 Nil Nil
  else Out (s2 { objs = made ++ objs s2, nextSrv = if has then n + length devs else n }) evs Nil

-- device `d` told of a new offer `k` of types `mimes`, and (event `selOp`) that it is the selection
offerEvents :: Int -> Int -> Int -> List String -> List Int
offerEvents selOp d k mimes =
  msg d 0 [k] ++ concatMap (\m -> msg k 0 (strWords m)) mimes ++ msg d selOp [k]

-- set_selection(source `src`, serial `n`) of selection `kind`: taken for the server (`clips`) when
-- the client may choose it (`mayChoose`), else the source is cancelled
chooseSel :: Int -> Int -> Int -> St -> Out
chooseSel kind src n s =
  if mayChoose s n then quiet (s { clips = clips s ++ [if src == 0 then ClearSel kind else SetSel kind src] })
  else if src /= 0 then cancelSource src s
  else quiet s

-- may the client set the selection with serial `n`: it has the keyboard focus and `n` was given
-- since it got it
mayChoose :: St -> Int -> Bool
mayChoose s n = focus s /= 0 && n >= fserial s && n < serial s

-- the selection requests taken by the server
clipsTaken :: St -> Out
clipsTaken s = Out (s { clips = Nil }) Nil Nil

-- source `src` is no longer the selection: cancelled (event 2 of wl_data_source, 1 of the primary
-- selection source), when it still exists
cancelSource :: Int -> St -> Out
cancelSource src s = do
  let i = ifaceOf src (objs s)
  if i == ifDataSource then Out s (msg src 2 Nil) Nil
  else if i == ifPrimSource then Out s (msg src 1 Nil) Nil
  else quiet s

-- source `src` of selection `kind` asked for its data as `mime`, into the fd that goes with this
-- event (send: event 1 of wl_data_source, 0 of the primary selection source)
sendSource :: Int -> Int -> String -> List Int
sendSource kind src mime = msg src (if kind == 1 then 0 else 1) (strWords mime)

-- ─── drag and drop ──────────────────────────────────────────────────────────────────────────────
-- A drag goes from a client's source to the surface under the pointer. That surface's client is
-- told through its (first) data device: a new offer of the source's types and actions, then
-- enter(serial, surface, x, y, offer) 1; motion(time, x, y) 3 as the pointer moves over it;
-- leave 2 when it moves away, or drop 4 when the button is let go on it with a type accepted. The
-- offer's accept, set_actions and finish come back to the server (`Clip`), which tells the
-- source: target(mime type) 0, action 5, dnd_drop_performed 3, dnd_finished 4 (version 3 events
-- only to version 3 objects), or cancelled 2. (Positions are 24.8 fixed point.)

-- the actions source `src` allows (0: none said, version 1 or 2)
actsOf :: Int -> St -> Int
actsOf src s = case filter (\p -> fst p == src) (srcActs s) of
  Nil -> 0
  Cons p _ -> snd p

-- the drag entering surface `sf` at (x, y): a new offer of types `mimes` and actions `acts`
-- (none for a drag within one client, `has` false)
dndEnter :: Int -> Int -> Int -> Bool -> List String -> Int -> St -> Out
dndEnter sf x y has mimes acts s = case devices s of
  Nil -> quiet s
  Cons d _ -> do
    let k = if has then nextSrv s else 0
    let n = serial s
    let offer = if has then msg d 0 [k] ++ concatMap (\m -> msg k 0 (strWords m)) mimes
                            ++ (if ddmV s >= 3 then msg k 1 [acts] else Nil)
                else Nil
    let made = if has then [(k, ifDataOffer)] else Nil
    Out (s { objs = made ++ objs s, nextSrv = if has then k + 1 else nextSrv s, serial = n + 1,
             dndOffer = k, dndDev = d })
        (offer ++ msg d 1 [n, sf, x * 256, y * 256, k]) Nil

-- the drag moved over the surface it is on
dndMotion :: Int -> Int -> St -> Out
dndMotion x y s = if dndDev s == 0 then quiet s else Out s (msg (dndDev s) 3 [serial s * 10, x * 256, y * 256]) Nil

-- the drag gone from this client's surface
dndLeave :: St -> Out
dndLeave s = do
  let d = dndDev s
  if d == 0 then quiet s else Out (s { dndOffer = 0, dndDev = 0 }) (msg d 2 Nil) Nil

-- the drag dropped on this client's surface (its offer stays, to be read and finished)
dndDrop :: St -> Out
dndDrop s = do
  let d = dndDev s
  if d == 0 then quiet s else Out (s { dndDev = 0 }) (msg d 4 Nil) Nil

-- the action chosen told to the drag's offer (version 3)
offerAction :: Int -> St -> Out
offerAction act s =
  if dndOffer s /= 0 && ddmV s >= 3 then Out s (msg (dndOffer s) 2 [act]) Nil else quiet s

-- the drag's source `src` told: the type accepted ("": none), the action chosen, that it was
-- dropped, that the target is done with it (version 3 events only at version 3)
srcTarget :: Int -> String -> St -> Out
srcTarget src mime s =
  if src == 0 then quiet s else Out s (msg src 0 (if mime == "" then [0] else strWords mime)) Nil

srcAction :: Int -> Int -> St -> Out
srcAction src act s = if src /= 0 && ddmV s >= 3 then Out s (msg src 5 [act]) Nil else quiet s

srcDropped :: Int -> St -> Out
srcDropped src s = if src /= 0 && ddmV s >= 3 then Out s (msg src 3 Nil) Nil else quiet s

srcFinished :: Int -> St -> Out
srcFinished src s = if src /= 0 && ddmV s >= 3 then Out s (msg src 4 Nil) Nil else quiet s

-- the action a drag takes: the target's preferred one when the source and the target both allow
-- it, else the first both allow (copy, move, ask), else none. A source of version 1 or 2 (no
-- actions said) allows copy.
chooseAct :: Int -> Int -> Int -> Int
chooseAct srcActs tgtActs pref = do
  let both = (if srcActs == 0 then 1 else srcActs) .&. tgtActs
  if both .&. pref /= 0 then pref
  else if both .&. 1 /= 0 then 1
  else if both .&. 2 /= 0 then 2
  else if both .&. 4 /= 0 then 4
  else 0

-- ─── input ───────────────────────────────────────────────────────────────────────────────────────
-- wl_keyboard events: keymap(format, fd, size) 0, enter(serial, surface, keys) 1,
-- leave(serial, surface) 2, key(serial, time, key, state) 3, modifiers(serial, depressed, latched,
-- locked, group) 4, repeat_info(rate, delay) 5 (version 4). wl_pointer events: enter(serial,
-- surface, x, y) 0, leave(serial, surface) 1, motion(time, x, y) 2, button(serial, time, button,
-- state) 3, frame 5 (version 5). Coordinates are fixed-point (24.8), times in ms.

-- a new wl_keyboard `k`: its keymap (xkb v1; the fd goes with it), the repeat rate (25/s after
-- 600 ms) and, when the client has the focus, enter and modifiers
newKeyboard :: Int -> St -> Out
newKeyboard k s =
  let s2 = (added k ifKeyboard s) { keyboards = Cons k (keyboards s) } in
  let repeat = if seatV s >= 4 then msg k 5 [25, 600] else Nil in
  let enter = if focus s /= 0 then msg k 1 [serial s, focus s, 0] ++ msg k 4 [serial s, 0, 0, 0, 0]
              else Nil in
  Out (s2 { serial = serial s + 1 }) (msg k 0 [1, kmSize s] ++ repeat ++ enter) Nil

-- the keyboard focus moved to surface `x` (0: away from this client)
focusSurface :: St -> Int -> Out
focusSurface s x =
  if focus s == x then quiet s
  else
    let n = serial s in
    let leave = if focus s /= 0 then concatMap (\k -> msg k 2 [n, focus s]) (keyboards s) else Nil in
    let enter = if x /= 0 then concatMap (\k -> msg k 1 [n, x, 0] ++ msg k 4 [n, 0, 0, 0, 0])
                                         (keyboards s)
                else Nil in
    Out (s { focus = x, serial = n + 1, fserial = if x /= 0 then n else fserial s }) (leave ++ enter) Nil

-- key `key` (an evdev code) pressed (1) or released (0) on the focused surface
keyEvent :: St -> Int -> Int -> Out
keyEvent s key state =
  if focus s == 0 then quiet s
  else
    let n = serial s in
    let ev = concatMap (\k -> msg k 3 [n, 10 * n, key, state]) (keyboards s) in
    Out (s { serial = n + 1 }) ev Nil

-- the modifiers now: xkb masks held, latched and locked (shift 1, caps lock 2, ctrl 4, alt 8,
-- logo 64), and the layout group
modifiersEvent :: St -> Int -> Int -> Int -> Int -> Out
modifiersEvent s held latched locked group =
  if focus s == 0 then quiet s
  else
    let n = serial s in
    let ev = concatMap (\k -> msg k 4 [n, held, latched, locked, group]) (keyboards s) in
    Out (s { serial = n + 1 }) ev Nil

-- the pointer at (x, y) on surface `x0` (0: off this client's surfaces): leave and enter when the
-- surface changes, else motion; a frame ends it (version 5)
pointerAt :: St -> Int -> Int -> Int -> Out
pointerAt s x0 x y =
  let n = serial s in
  let fx = 256 * x in
  let fy = 256 * y in
  let v5 = seatV s >= 5 in
  let ps = pointers s in
  let old = pfocus s in
  let frames = concatMap (\p -> if v5 then msg p 5 Nil else Nil) ps in
  if old == x0 then
    if x0 == 0 then quiet s
    else Out s (concatMap (\p -> msg p 2 [10 * n, fx, fy]) ps ++ frames) Nil
  else
    let leave = if old /= 0 then concatMap (\p -> msg p 1 [n, old]) ps else Nil in
    let enter = if x0 /= 0 then concatMap (\p -> msg p 0 [n, x0, fx, fy]) ps else Nil in
    Out (s { pfocus = x0, serial = n + 1 }) (leave ++ enter ++ frames) Nil

-- a scroll on axis `ax` (0 vertical, 1 horizontal) by `v` (24.8 fixed point)
pointerAxis :: St -> Int -> Int -> Out
pointerAxis s ax v =
  if pfocus s == 0 then quiet s
  else
    let n = serial s in
    let v5 = seatV s >= 5 in
    let ev = concatMap (\p -> msg p 4 [10 * n, ax, v] ++ (if v5 then msg p 5 Nil else Nil))
                       (pointers s) in
    Out s ev Nil

-- button `b` (an evdev code: left 272, right 273, middle 274) pressed (1) or released (0)
pointerButton :: St -> Int -> Int -> Out
pointerButton s b state =
  if pfocus s == 0 then quiet s
  else
    let n = serial s in
    let v5 = seatV s >= 5 in
    let ev = concatMap (\p -> msg p 3 [n, 10 * n, b, state] ++ (if v5 then msg p 5 Nil else Nil))
                       (pointers s) in
    Out (s { serial = n + 1 }) ev Nil

-- "wl_registry@2.0" for the log
describe :: St -> Msg -> String
describe s m =
  let i = ifaceOf (obj m) (objs s) in
  let base = ifaceName i ++ "@" ++ showInt (obj m) ++ "." ++ showInt (op m) in
  -- a damage rectangle, with where and how big
  if i == ifSurface && (op m == 2 || op m == 9) then
    base ++ " " ++ unwords (map (\k -> showInt (signed (argAt k (args m)))) [0, 1, 2, 3])
  else base

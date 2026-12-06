-- Av — axmpv's decoder: FFmpeg's libavformat/libavcodec/libswscale/libavfilter called through the
-- FFI, one demuxer + decoder kept open per stream for the whole file (mpv's model), in place of an
-- ffmpeg process per seek. A seek is exact: a seek in the open demuxer to the keyframe at or before
-- the target, a decoder flush, then decoding forward to the target (`decodeTo`; audio: `nextAudio`
-- drops what comes before it, to the sample) — tens of milliseconds, where respawning ffmpeg cost
-- ~150 ms of start-up (a few hundred shared libraries) on top of the same decoding.
--
-- A DECODER is a `Handle Dec`: a small C block (av_mallocz) holding the pointers of the objects it
-- owns, so `handleAddr d + slot` is the address of the pointer — exactly what libav's
-- `T **` out-parameters and destroyers want (avformat_open_input(&ctx), avcodec_free_context(&ctx)).
-- The handle is linear: `closeDec` frees everything it holds and then the block, and a decoder
-- that is not closed on some path is a compile error. The objects inside are plain Ints (interior
-- pointers, owned by the block — docs/ffi-trust-boundary.md §4 item 4).
--
--   slot   0 AVFormatContext*      8 AVCodecContext*     16 AVFrame* (decoded)   24 AVPacket*
--         32 SwsContext* (video) / AVFilterGraph* (audio)  40 stream index
--         48 time_base num        56 time_base den      64 stream start (pts)   72 1 = decoder drained
--         80 abuffer ctx (audio)  88 abuffersink ctx    96 AVFrame* (filtered audio)
--        104 1 = opened           112 const AVCodec*    120 stream frame rate num   128 … den
--        136 duration (ms)        144 kind (0 video, 1 audio)                152 FFmpeg release
--        160 1 = audio seek pending (`nextAudio`)   168 its target (ms)   176 its speed (%)
--        184 bytes of filtered audio still to skip before the target
--
-- STRUCT FIELDS are read at their offsets in the FFmpeg release the loaded libraries belong to,
-- 6 to 9 (libavformat/libavcodec 60 to 63; the fields axmpv reads move between releases: `ccOff`,
-- `frameTsOff`, `fmtDurOff`, measured with offsetof against each release's headers); any other
-- release is refused (the file does not open) rather than read at the wrong place. C memory is
-- read and written with `peekAddr*`/`pokeAddr*` (unchecked, like the C code itself: `axionc
-- --emit ffi` lists every such site).
--
-- The imports use the C types: `I32` for `int` (extended to `Int` on the way back: libav's
-- errors are negative), `()` for `void` (no value to misuse), `Int` for pointers and `int64_t`.

import Core

data Dec = Dec

foreign "libc.so.6" memcpy = "memcpy" :: Int -> Int -> Int -> Int
foreign "libavutil.so" avMallocz = "av_mallocz" :: Int -> Handle Dec
foreign "libavutil.so" avFree = "av_free" :: Own (Handle Dec) -> ()
foreign "libavutil.so" avOptSet = "av_opt_set" :: Int -> String -> String -> I32 -> I32
foreign "libavutil.so" avFrameAlloc = "av_frame_alloc" :: Int -> Int
foreign "libavutil.so" avFrameFree = "av_frame_free" :: Int -> ()
foreign "libavutil.so" avFrameUnref = "av_frame_unref" :: Int -> ()
foreign "libavutil.so" avLayoutDescribe = "av_channel_layout_describe" :: Int -> Int -> Int -> I32
foreign "libavformat.so" avformatVersion = "avformat_version" :: Int -> U32
foreign "libavformat.so" avOpenInput = "avformat_open_input" :: Int -> String -> Int -> Int -> I32
foreign "libavformat.so" avFindStreamInfo = "avformat_find_stream_info" :: Int -> Int -> I32
foreign "libavformat.so" avFindBestStream = "av_find_best_stream" :: Int -> I32 -> I32 -> I32 -> Int -> I32 -> I32
foreign "libavformat.so" avReadFrame = "av_read_frame" :: Int -> Int -> I32
foreign "libavformat.so" avSeekFile = "avformat_seek_file" :: Int -> I32 -> Int -> Int -> Int -> I32 -> I32
foreign "libavformat.so" avCloseInput = "avformat_close_input" :: Int -> ()
foreign "libavcodec.so" avcodecVersion = "avcodec_version" :: Int -> U32
foreign "libavcodec.so" avAllocContext = "avcodec_alloc_context3" :: Int -> Int
foreign "libavcodec.so" avParamsToContext = "avcodec_parameters_to_context" :: Int -> Int -> I32
foreign "libavcodec.so" avOpen2 = "avcodec_open2" :: Int -> Int -> Int -> I32
foreign "libavcodec.so" avFreeContext = "avcodec_free_context" :: Int -> ()
foreign "libavcodec.so" avSendPacket = "avcodec_send_packet" :: Int -> Int -> I32
foreign "libavcodec.so" avReceiveFrame = "avcodec_receive_frame" :: Int -> Int -> I32
foreign "libavcodec.so" avFlushBuffers = "avcodec_flush_buffers" :: Int -> ()
foreign "libavcodec.so" avPacketAlloc = "av_packet_alloc" :: Int -> Int
foreign "libavcodec.so" avPacketFree = "av_packet_free" :: Int -> ()
foreign "libavcodec.so" avPacketUnref = "av_packet_unref" :: Int -> ()
foreign "libswscale.so" swsGetCached = "sws_getCachedContext" :: Int -> I32 -> I32 -> I32 -> I32 -> I32 -> I32 -> I32 -> Int -> Int -> Int -> Int
foreign "libswscale.so" swsScale = "sws_scale" :: Int -> Int -> Int -> I32 -> I32 -> Int -> Int -> I32
foreign "libswscale.so" swsFree = "sws_freeContext" :: Int -> ()
foreign "libavfilter.so" avGraphAlloc = "avfilter_graph_alloc" :: Int -> Int
foreign "libavfilter.so" avGraphFree = "avfilter_graph_free" :: Int -> ()
foreign "libavfilter.so" avGraphParse = "avfilter_graph_parse2" :: Int -> String -> Int -> Int -> I32
foreign "libavfilter.so" avGraphConfig = "avfilter_graph_config" :: Int -> Int -> I32
foreign "libavfilter.so" avGraphGetFilter = "avfilter_graph_get_filter" :: Int -> String -> Int
foreign "libavfilter.so" avSrcAddFrame = "av_buffersrc_add_frame" :: Int -> Int -> I32
foreign "libavfilter.so" avSinkGetSamples = "av_buffersink_get_samples" :: Int -> Int -> I32 -> I32

-- the NUL-terminated string C wrote into `b` (at most `n` bytes). Read through the Buffer, not
-- its address: this read is what keeps `b` alive across the C call that wrote it.
cString :: Buffer Int -> Int -> Int -> List String -> String
cString b i n acc =
  if i >= n || peekU8 b i == 0 then strConcat (reverse acc)
  else cString b (i + 1) n (Cons (chr (peekU8 b i)) acc)

noPts :: Int
noPts = 0 - 9223372036854775807 - 1

int64Max :: Int
int64Max = 9223372036854775807

eagain :: Int
eagain = 0 - 11

-- the decoder's slot `k`
slot :: Handle Dec -> Int -> Int
slot d k = peekAddrU64 (handleAddr d) k

setSlot :: Handle Dec -> Int -> Int -> Int
setSlot d k v = pokeAddrU64 (handleAddr d) k v

-- The FFmpeg release of the loaded libraries: 6, 7, 8 or 9; 0 for any other (or a mixed install).
ffRelease :: Int -> Int
ffRelease z =
  let c = avcodecVersion z / 65536 in
  if c >= 60 && c <= 63 && avformatVersion 0 / 65536 == c then c - 54 else 0

-- AVCodecContext fields by name: "width" (height is 4 after), "sample_rate", "sample_fmt",
-- "ch_layout", "pkt_timebase".
ccOff :: Int -> String -> Int
ccOff r f =
  if f == "width" then (if r <= 7 then 116 else 112)
  else if f == "sample_rate" then (if r == 6 then 352 else 344)
  else if f == "sample_fmt" then (if r == 6 then 360 else 348)
  else if f == "ch_layout" then (if r == 6 then 912 else 352)
  else (if r == 6 then 716 else 92)                                  -- pkt_timebase

-- AVFrame.best_effort_timestamp
frameTsOff :: Int -> Int
frameTsOff r = if r == 6 then 344 else if r == 7 then 320 else 304

-- AVFormatContext.duration
fmtDurOff :: Int -> Int
fmtDurOff r = if r == 6 then 72 else 104

-- ─── opening ─────────────────────────────────────────────────────────────────────────────────────
-- A decoder for the best stream of `kind` (0 video, 1 audio) in file `f`. `opened` is 0 when the
-- file cannot be read or has no such stream; the handle must still be closed.
openDec :: String -> Int -> Handle Dec
openDec f kind = do
  d <- avMallocz 192
  rel <- ffRelease 0
  setSlot d 152 rel
  setSlot d 144 kind
  r <- if rel > 0 then avOpenInput (handleAddr d) f 0 0 else 0 - 1
  ok <- if r < 0 then 0 else openStream d kind
  setSlot d 104 ok
  d

openStream :: Handle Dec -> Int -> Int
openStream d kind = do
  fmt <- slot d 0
  info <- avFindStreamInfo fmt 0
  idx <- if info < 0 then 0 - 1 else avFindBestStream fmt kind (0 - 1) (0 - 1) (handleAddr d + 112) 0
  if idx < 0 then 0
  else do
    st <- peekAddrU64 (peekAddrU64 fmt 48) (idx * 8)
    discardOthers fmt idx 0 (peekAddrI32 fmt 44)
    par <- peekAddrU64 st 16
    num <- peekAddrI32 st 32
    den <- peekAddrI32 st 36
    start <- peekAddrU64 st 40
    cctx <- avAllocContext (slot d 112)
    setSlot d 8 cctx
    setSlot d 40 idx
    setSlot d 48 num
    setSlot d 56 den
    setSlot d 64 (if start == noPts then 0 else start)
    setSlot d 120 (peekAddrI32 st 88)
    setSlot d 128 (peekAddrI32 st 92)
    setSlot d 136 (fmtDurationMs fmt (slot d 152))
    p <- avParamsToContext cctx par
    tb <- ccOff (slot d 152) "pkt_timebase"
    pokeAddrU32 cctx tb num
    pokeAddrU32 cctx (tb + 4) den
    avOptSet cctx "threads" "auto" 0
    o <- if p < 0 then 0 - 1 else avOpen2 cctx (slot d 112) 0
    setSlot d 16 (avFrameAlloc 0)
    setSlot d 24 (avPacketAlloc 0)
    if o < 0 then 0 else 1

-- AVDISCARD_ALL on every other stream: the demuxer then skips their packets.
discardOthers :: Int -> Int -> Int -> Int -> Int
discardOthers fmt idx i n =
  if i >= n then 0
  else (if i == idx then 0 else pokeAddrU32 (peekAddrU64 (peekAddrU64 fmt 48) (i * 8)) 68 48)
       + discardOthers fmt idx (i + 1) n

fmtDurationMs :: Int -> Int -> Int
fmtDurationMs fmt rel = let us = peekAddrU64 fmt (fmtDurOff rel) in if us == noPts || us < 0 then 0 else us / 1000

opened :: Handle Dec -> Int
opened d = slot d 104

-- Free everything the decoder holds, then the block itself.
closeDec :: Handle Dec %1 -> ()
closeDec d = do
  let a = handleAddr d
  if slot d 144 == 1 then avGraphFree (a + 32) else swsFree (slot d 32)
  avFrameFree (a + 96)
  avFrameFree (a + 16)
  avPacketFree (a + 24)
  avFreeContext (a + 8)
  avCloseInput a
  avFree d

-- ─── decoding ────────────────────────────────────────────────────────────────────────────────────
-- Decode the next frame of the stream into slot 16: 1, or 0 at the end (or on an error).
nextFrame :: Handle Dec -> Int
nextFrame d =
  if opened d == 0 then 0 else
  let r = avReceiveFrame (slot d 8) (slot d 16) in
  if r == 0 then 1
  else if r == eagain && slot d 72 == 0 then (if feed d >= 0 then nextFrame d else 0)
  else 0

-- Give the decoder the stream's next packet (other streams' packets are discarded by the
-- demuxer); at the end of the file, the flush packet that drains it.
feed :: Handle Dec -> Int
feed d = do
  pkt <- slot d 24
  r <- avReadFrame (slot d 0) pkt
  if r < 0 then do
    avSendPacket (slot d 8) 0
    setSlot d 72 1
  else do
    if peekAddrI32 pkt 36 == slot d 40 then avSendPacket (slot d 8) pkt else 0
    avPacketUnref pkt
    0

-- The decoded frame's time in ms from the start of the stream (-1 when it has none).
framePtsMs :: Handle Dec -> Int
framePtsMs d =
  let t = peekAddrU64 (slot d 16) (frameTsOff (slot d 152)) in
  if t == noPts then 0 - 1
  else (t - slot d 64) * 1000 * slot d 48 / slot d 56

-- What the player needs to know of the file (Core.Probe): the coded size of the video, its frame
-- rate (25 when the stream does not say) and the file's duration.
probeOf :: Handle Dec -> Probe
probeOf d =
  let c = slot d 8 in
  let wo = ccOff (slot d 152) "width" in
  let fnum = slot d 120 in
  let fden = slot d 128 in
  if opened d == 0 then Probe { pw = 0, ph = 0, fpsN = 25, fpsD = 1, durMs = 0 }
  else Probe { pw = peekAddrI32 c wo, ph = peekAddrI32 c (wo + 4), fpsN = (if fnum > 0 && fden > 0 then fnum else 25)
             , fpsD = (if fnum > 0 && fden > 0 then fden else 1), durMs = slot d 136 }

frameW :: Handle Dec -> Int
frameW d = peekAddrI32 (slot d 16) 104

frameH :: Handle Dec -> Int
frameH d = peekAddrI32 (slot d 16) 108

-- The decoded video frame scaled to `w`×`h` BGRA into `buf` (w*h*4 bytes).
toBgra :: Handle Dec -> Buffer Int -> Int -> Int -> Int
toBgra d buf w h = do
  fr <- slot d 16
  fh <- peekAddrI32 fr 108
  sws <- swsGetCached (slot d 32) (peekAddrI32 fr 104) fh (peekAddrI32 fr 116) w h 28 2 0 0 0
  setSlot d 32 sws
  -- the plane pointers and strides libswscale writes through: only the first plane is used
  let ptrs = newBuffer 32
  let strides = newBuffer 16
  pokeU64 ptrs 0 (bufPtrN buf (w * h * 4))
  pokeU64 ptrs 8 0
  pokeU64 ptrs 16 0
  pokeU64 ptrs 24 0
  pokeU32 strides 0 (w * 4)
  pokeU32 strides 4 0
  pokeU32 strides 8 0
  pokeU32 strides 12 0
  borrow ptrs as pp in borrow strides as sp in swsScale sws fr (fr + 64) 0 fh pp sp

-- Jump to the keyframe at or before `ms`: the decoder is flushed and the next frame decoded is
-- that keyframe; `decodeTo` (video) and `nextAudio` (audio) then go on to `ms` itself.
seekDec :: Handle Dec -> Int -> Int
seekDec d ms =
  if opened d == 0 then 0 - 1 else do
  ts <- ms * slot d 56 / (1000 * slot d 48) + slot d 64
  r <- avSeekFile (slot d 0) (slot d 40) (0 - int64Max) ts ts 0
  avFlushBuffers (slot d 8)
  setSlot d 72 0
  r

-- After `seekDec d ms`: decode up to the frame on screen at `ms` (the last one that starts at or
-- before it, a frame lasting `fms`) into slot 16 — 1, or 0 when the stream ends first. The frames
-- before it are decoded (the codec needs them) but not scaled or shown.
decodeTo :: Handle Dec -> Int -> Int -> Int
decodeTo d ms fms =
  if nextFrame d == 0 then 0
  else let t = framePtsMs d in
  if t < 0 || t + fms > ms then 1 else decodeTo d ms fms

-- ─── audio ───────────────────────────────────────────────────────────────────────────────────────
-- The audio filter graph: the decoder's frames in, `atempo` for the speed (%), 48 kHz s16 stereo
-- out — the format the SDL device was opened with. Built at open and again after a seek or a speed
-- change (atempo keeps samples of its own, which belong to the old position).
audioGraph :: Handle Dec -> Int -> Int
audioGraph d spd =
  if opened d == 0 then 0 else do
  cctx <- slot d 8
  let lb = newBuffer 64
  rel <- slot d 152
  avLayoutDescribe (cctx + ccOff rel "ch_layout") (bufPtrN lb 64) 64
  layout <- cString lb 0 64 Nil
  rate <- peekAddrI32 cctx (ccOff rel "sample_rate")
  fmt <- peekAddrI32 cctx (ccOff rel "sample_fmt")
  let src = "abuffer@in=sample_rate=" ++ showInt rate ++ ":sample_fmt=" ++ showInt fmt
            ++ ":channel_layout=" ++ layout ++ ":time_base=1/" ++ showInt rate
  let desc = src ++ "," ++ (if spd == 100 then "" else atempoChain spd ++ ",") ++ "aresample=48000,aformat=sample_fmts=s16:channel_layouts=stereo,abuffersink@out"
  avGraphFree (handleAddr d + 32)                                      -- the previous graph (NULL: no-op)
  g <- avGraphAlloc 0
  setSlot d 32 g
  let pins = newBuffer 16
  pp <- bufPtrN pins 16
  r <- avGraphParse g desc pp (pp + 8)
  c <- if r < 0 then r else avGraphConfig g 0
  setSlot d 80 (avGraphGetFilter g "abuffer@in")
  setSlot d 88 (avGraphGetFilter g "abuffersink@out")
  if slot d 96 == 0 then setSlot d 96 (avFrameAlloc 0) else 0
  -- (`pins` is read after the parse that wrote through its address, which keeps it alive until then)
  if c < 0 || slot d 80 == 0 || slot d 88 == 0 || peekU64 pins 0 /= 0 then 0 else 1

-- Up to 1024 samples (4 bytes each) of the filtered audio into `buf`: the byte count, 0 at the end.
audioChunk :: Handle Dec -> Buffer Int -> Int
audioChunk d buf =
  if opened d == 0 || slot d 88 == 0 then 0 else
  let ofr = slot d 96 in
  let r = avSinkGetSamples (slot d 88) ofr 1024 in
  if r >= 0 then do
    n <- imin (peekAddrI32 ofr 112 * 4) 4096
    skip <- imin n (slot d 184)                           -- after a seek: the samples before its target
    setSlot d 184 (slot d 184 - skip)
    memcpy (bufPtrN buf 4096) (peekAddrU64 ofr 0 + skip) (n - skip)
    avFrameUnref ofr
    if skip > 0 && skip == n then audioChunk d buf else n - skip
  else if r == eagain then
    (if nextAudio d == 1 then do
       avSrcAddFrame (slot d 80) (slot d 16)
       audioChunk d buf
     else if slot d 72 == 2 then 0
     else do
       avSrcAddFrame (slot d 80) 0
       setSlot d 72 2
       audioChunk d buf)
  else 0

-- The next decoded audio frame into slot 16 (1, or 0 at the end). After `seekAudio` it is the first
-- frame that reaches the target: earlier frames are dropped, and the part of this one before the
-- target is skipped at the output (slot 184, in bytes of 48 kHz s16 stereo after `atempo`, which
-- divides the time by the speed).
nextAudio :: Handle Dec -> Int
nextAudio d =
  if nextFrame d == 0 then 0
  else if slot d 160 == 0 then 1
  else do
    t <- framePtsMs d
    rate <- peekAddrI32 (slot d 8) (ccOff (slot d 152) "sample_rate")
    len <- peekAddrI32 (slot d 16) 112 * 1000 / imax 1 rate
    if t >= 0 && t + len <= slot d 168 then nextAudio d
    else do
      setSlot d 160 0
      setSlot d 184 (if t < 0 then 0 else imax 0 (slot d 168 - t) * 48 * 100 / slot d 176 * 4)
      1

-- Seek the audio to `ms` exactly (where the video is) and restart the filter graph at speed `spd`.
-- The demuxer seeks 250 ms early and `nextAudio` decodes up to `ms`: Matroska returns no packet
-- before the time asked for (so the first frame would start after it), and a decoder's first frame
-- after a flush is not exact (AAC overlaps each frame with the one before; Opus asks for 80 ms of
-- pre-roll).
seekAudio :: Handle Dec -> Int -> Int -> Int
seekAudio d ms spd = do
  seekDec d (imax 0 (ms - 250))
  setSlot d 160 1
  setSlot d 168 ms
  setSlot d 176 spd
  setSlot d 184 0
  audioGraph d spd

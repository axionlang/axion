















          drop p : tuple2$tuple2$String$Int$List$tuple2$String$Int
          let $borrowcopy0 = call axion_copy_tuple2$String$Int h  ; Δ{p} · makes tuple2$String$Int
          let $borrowcopy0 = call axion_copy_tuple2$String$Int h  ; Δ{} · makes tuple2$String$Int
          let _d1000000 = call mlen$own0 _t0  ; Δ{_t0 p} · moves{_t0}
          let _t0 = call fstof $borrowcopy0  ; Δ{$borrowcopy0 p} · moves{$borrowcopy0} · makes Maybe$String
          let _t0 = call fstof $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$String
          ret _d1000000  ; Δ{}
          ret call mlen$own0 _t0  ; Δ{_t0} · moves{_t0}
        (h, rest) ->
        (h, rest) ->
      drop m
      drop m
      drop m : Maybe$String
      drop m : Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int
      drop s : String
      drop t : tuple2$String$Int skip{0}
      drop xs
      drop xs
      let _d1000000 = rtcall axion_str_len s  ; Δ{s}
      let _t0 = tuple y ys  ; Δ{y ys} · moves{y ys} · makes heap
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret case p of
      ret case p of
      ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int
      ret con Just a  ; Δ{t} · makes Maybe$String
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int
      ret rtcall axion_str_len s  ; Δ{}
    (a, b) ->
    Cons y ys ->
    Just p ->
    Just p ->
    Just s ->
    Just s ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$Int _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$tuple2$String$Int _dd1  ; Δ{}
    ret call axion_drop_tuple2$tuple2$String$Int$List$tuple2$String$Int _dd0  ; Δ{}
  ; Δ{p}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t7 : String
  else
  else
  else
  else
  let _d1000000 = putStr _t7  ; Δ{_t7}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$tuple2$String$Int _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_tuple2$String$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call mkp 5  ; Δ{} · makes tuple2$String$Int
  let _t1 = call mkp 6  ; Δ{_t0} · makes tuple2$String$Int
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$tuple2$String$Int
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$tuple2$String$Int
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$tuple2$String$Int
  let _t5 = call uncons$(String,Int) _t4  ; Δ{_t4} · moves{_t4} · makes Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int
  let _t6 = call pick$own0 _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = call show$Int _t6  ; Δ{} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case t of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret tuple "k" n  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$tuple2$String$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int _p  =
axion_drop_tuple2$String$Int _p  =
axion_drop_tuple2$tuple2$String$Int$List$tuple2$String$Int _p  =
fstof t  =
main  =
mkp n  =
mlen m  =
mlen$own0 m  =
pick m  =
pick$own0 m  =
show$Int x  =
uncons$(String,Int) xs  =

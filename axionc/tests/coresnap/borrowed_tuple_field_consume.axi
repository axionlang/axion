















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
      let _d1000000 = rtcall axion_str_len s  ; Δ{s}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret case p of
      ret case p of
      ret con Just a  ; Δ{t} · makes Maybe$String
      ret rtcall axion_str_len s  ; Δ{}
    (a, b) ->
    Just p ->
    Just p ->
    Just s ->
    Just s ->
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
  drop _t2 : String
  else
  else
  else
  else
  let _d1000000 = putStr _t2  ; Δ{_t2}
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
  let _t0 = call build 5  ; Δ{} · makes Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int
  let _t0 = call mk n  ; Δ{} · makes tuple2$String$Int
  let _t1 = + n 1  ; Δ{_t0}
  let _t1 = call pick$own0 _t0  ; Δ{_t0} · moves{_t0}
  let _t2 = call mk _t1  ; Δ{_t0} · makes tuple2$String$Int
  let _t2 = call show$Int _t1  ; Δ{} · makes String
  let _t3 = con Nil  ; Δ{_t0 _t2} · makes List$tuple2$String$Int
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t2 _t3} · moves{_t2 _t3} · makes List$tuple2$String$Int
  let _t5 = tuple _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes heap
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case t of
  ret con Just _t5  ; Δ{_t5} · moves{_t5} · makes Maybe$tuple2$tuple2$String$Int$List$tuple2$String$Int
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
build n  =
fstof t  =
main  =
mk n  =
mlen m  =
mlen$own0 m  =
pick m  =
pick$own0 m  =
show$Int x  =

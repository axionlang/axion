






      drop m
      drop m
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret callclo f x  ; Δ{x} · moves{x}
      ret d  ; Δ{}
    Just x ->
    Nothing ->
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  else
  else
  let _d1000000 = call maybe$Int d _t0 m  ; Δ{_t0}
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = if _dd0 then
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = con Just 42  ; Δ{} · makes Maybe$Int
  let _t1 = call fromMaybe$Int 0 _t0  ; Δ{_t0} · moves{_t0}
  let _t2 = con Nothing  ; Δ{} · makes Maybe$Int
  let _t3 = call fromMaybe$Int 7 _t2  ; Δ{_t2} · moves{_t2}
  ret + _t1 _t3  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case m of
  ret rtcall axion_array_free _p  ; Δ{}
  ret x  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
fromMaybe$Int d m  =
lam$0 [env ]x  =
main  =
maybe$Int d f m  =

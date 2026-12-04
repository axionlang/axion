





      drop _t0 : tuple2$Int$Int
      ret + a b  ; Δ{}
    (a, b) ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call step _p0  ; Δ{}
    let _t2 = - _p0 1  ; Δ{}
    let _t3 = call sumTo _t2  ; Δ{}
    ret + _t1 _t3  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{_t0}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == _p0 0  ; Δ{}
  let _t0 = tuple n n  ; Δ{} · makes heap
  ret 0  ; Δ{}
  ret call sumTo 300  ; Δ{}
  ret case _t0 of
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_tuple2$Int$Int _p  =
main  =
step n  =
sumTo _p0  =







      drop t : tuple2$Box$Int
      let _t0 = field v bb  ; Δ{t}
      ret + _t0 k  ; Δ{}
    (bb, k) ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_free _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = record Box { v = 7}  ; Δ{} · makes Box
  let _t1 = call wrap _t0  ; Δ{_t0} · moves{_t0} · makes tuple2$Box$Int
  ret 0  ; Δ{}
  ret call useT _t1  ; Δ{_t1} · moves{_t1}
  ret case t of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret tuple b 5  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_tuple2$Box$Int _p  =
main  =
useT t  =
wrap b  =

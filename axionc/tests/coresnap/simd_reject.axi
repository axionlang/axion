




      drop _t1 : tuple2$F64x4$Int
      let _t2 = vec.sum.F64x4 w  ; Δ{_t1}
      let _t3 = truncate _t2  ; Δ{_t1}
      ret + _t3 k  ; Δ{}
    (w, k) ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{_t1}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = vec.splat.F64x4 1f  ; Δ{}
  let _t1 = call pair _t0  ; Δ{} · makes tuple2$F64x4$Int
  ret 0  ; Δ{}
  ret case _t1 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret tuple v 1  ; Δ{} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_tuple2$F64x4$Int _p  =
main  =
pair v  =

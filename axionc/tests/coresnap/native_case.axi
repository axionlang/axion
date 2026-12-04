





      drop _t1 : tuple2$Int$Int
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret - b a  ; Δ{}
      ret 0  ; Δ{}
      ret 100  ; Δ{}
      ret 200  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret k  ; Δ{}
    (a, b) ->
    0 ->
    1 ->
    _ ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{_t1}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd2 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + n 1  ; Δ{}
  let _t0 = call swapSum 10  ; Δ{}
  let _t1 = tuple n _t0  ; Δ{} · makes heap
  ret 0  ; Δ{}
  ret call classify _t0  ; Δ{}
  ret case _t1 of
  ret case k of
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_tuple2$Int$Int _p  =
classify k  =
main  =
swapSum n  =

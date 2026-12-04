




      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret n  ; Δ{}
    Box n ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Box
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = con Box 10  ; Δ{} · makes Box
  let _t1 = call sz$Box _t0  ; Δ{_t0}
  let _t2 = call sz$Int 5  ; Δ{}
  ret * x 2  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret case b of
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
sz$Box b  =
sz$Int x  =

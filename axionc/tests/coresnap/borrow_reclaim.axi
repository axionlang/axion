



      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  drop _t0 : P
  else
  let _d1000000 = call dist _t0  ; Δ{_t0}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = field px p  ; Δ{}
  let _t0 = record P { px = 3 py = 4}  ; Δ{} · makes P
  let _t1 = field py p  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret _d1000000  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
dist p  =
main  =





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop _t0 : P
  else
  let _d1000000 = call dist _t0  ; Δ{_t0}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = field px p  ; Δ{}
  let _t0 = record P { px = 3 py = 4}  ; Δ{} · makes P
  let _t1 = field py p  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret _d1000000  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
dist p  =
main  =

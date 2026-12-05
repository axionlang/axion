




    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  drop p : P
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = field px p  ; Δ{}
  let _t0 = field px p  ; Δ{}
  let _t0 = record P { px = 3 py = 4}  ; Δ{} · makes P
  let _t1 = field py p  ; Δ{}
  let _t1 = field py p  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret + _t0 _t1  ; Δ{}
  ret call dist$own0 _t0  ; Δ{_t0} · moves{_t0}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
dist p  =
dist$own0 p  =
main  =

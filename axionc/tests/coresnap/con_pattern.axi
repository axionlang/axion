




      drop p : Point
      ret + a b  ; Δ{}
      ret + a b  ; Δ{}
    Point a b ->
    Point a b ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = record Point { x = 3 y = 4}  ; Δ{} · makes Point
  ret call sumP$own0 _t0  ; Δ{_t0} · moves{_t0}
  ret case p of
  ret case p of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
sumP p  =
sumP$own0 p  =

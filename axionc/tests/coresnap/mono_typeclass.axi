





      drop b
      ret n  ; Δ{}
      ret n  ; Δ{}
    Box n ->
    Box n ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Box 10  ; Δ{} · makes Box
  let _t1 = call sz$Box$own0 _t0  ; Δ{_t0} · moves{_t0}
  let _t2 = call sz$Int 5  ; Δ{}
  ret * x 2  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret case b of
  ret case b of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
sz$Box b  =
sz$Box$own0 b  =
sz$Int x  =




      drop _t1 : String
      let _d1000000 = putStr _t1  ; Δ{_t1}
      ret _d1000000  ; Δ{}
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{_t1}
  ; Δ{}
  drop _t0 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_read_key_timeout 1000  ; Δ{} · makes String
  let _t1 = rtcall axion_read_key_timeout 1000  ; Δ{_t0} · makes String
  let _t2 = putStr _t0  ; Δ{_t0 _t1}
  ret case _t2 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

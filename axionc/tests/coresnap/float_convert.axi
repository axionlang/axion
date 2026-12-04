


    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = toFloat 7  ; Δ{}
  let _t1 = /. _t0 2f  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret truncate _t1  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

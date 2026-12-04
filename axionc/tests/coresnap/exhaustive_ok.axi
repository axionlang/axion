



      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 2  ; Δ{}
    Blue ->
    Green ->
    Red ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Blue  ; Δ{}
  ret call rank _t0  ; Δ{}
  ret case c of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
rank c  =

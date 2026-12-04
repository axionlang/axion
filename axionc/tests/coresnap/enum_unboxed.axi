



      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret con East  ; Δ{}
      ret con North  ; Δ{}
      ret con South  ; Δ{}
      ret con West  ; Δ{}
    East ->
    North ->
    South ->
    South ->
    West ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con North  ; Δ{}
  let _t1 = call turn _t0  ; Δ{}
  let _t2 = call turn _t1  ; Δ{}
  ret case _t2 of
  ret case d of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
turn d  =

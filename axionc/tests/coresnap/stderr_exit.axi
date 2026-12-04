



      ret call die "fatal: boom"  ; Δ{}
      ret rtcall axion_exit 1  ; Δ{}
    _ ->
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
  let _t0 = rtcall axion_eputs "diagnostic to stderr"  ; Δ{}
  let _t0 = rtcall axion_eputs msg  ; Δ{}
  ret case _t0 of
  ret case _t0 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
die msg  =
main  =

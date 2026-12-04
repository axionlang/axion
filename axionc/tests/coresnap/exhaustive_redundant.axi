



      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 2  ; Δ{}
    Blue ->
    Red ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  --> axionc/tests/fixtures/exhaustive_redundant.axi:3:10
  ; Δ{}
  ; Δ{}
  = help: remove the redundant arm, or the earlier wildcard.
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = con Red  ; Δ{}
  ret call rank _t0  ; Δ{}
  ret case c of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |          ^ this arm can never match
3 | rank c = case c of
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
rank c  =
warning[AX0203]: unreachable pattern after a catch-all



    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  --> axionc/tests/fixtures/native_main_explained_reject.axi:6:16
  ; Δ{}
  = help: `length xs` reads (or consumes) the list the same way, natively too
  else
  let _dd1 = band _p 1  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |                ^ this is `length`
6 | countNone xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
hint[AX0927]: `countNone` walks its list as the prelude's `length` does

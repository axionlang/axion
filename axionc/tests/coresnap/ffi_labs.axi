


    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  --> axionc/tests/fixtures/ffi_labs.axi:6:14
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = - 0 42  ; Δ{}
  ret ffi labs _t0  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |              ^^^^^^ write `-42` (`(-42)` as an argument)
6 | main = labs (0 - 42)
axion_drop_Array _p  =
axion_drop_List _p  =
hint[AX0925]: `0 - 42` is the literal `-42`
main  =

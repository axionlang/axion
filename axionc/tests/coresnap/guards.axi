



      ret - 0 1  ; Δ{}
      ret 0  ; Δ{}
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t0 = == n 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret if _t0 then
   --> axionc/tests/fixtures/guards.axi:10:14
   |
   |              ^^^^^ write `-7` (`(-7)` as an argument)
  --> axionc/tests/fixtures/guards.axi:7:17
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = - 0 7  ; Δ{}
  let _t1 = > n 0  ; Δ{}
  let _t1 = call sign _t0  ; Δ{}
  let _t2 = call sign 5  ; Δ{}
  let _t3 = + _t1 _t2  ; Δ{}
  let _t4 = call sign 0  ; Δ{}
  ret + _t3 _t4  ; Δ{}
  ret if _dd1 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |                 ^^^^^ write `-1` (`(-1)` as an argument)
10 | main = sign (0 - 7) + sign 5 + sign 0
7 |   | otherwise = 0 - 1
axion_drop_Array _p  =
axion_drop_List _p  =
hint[AX0925]: `0 - 1` is the literal `-1`
hint[AX0925]: `0 - 7` is the literal `-7`
main  =
sign n  =

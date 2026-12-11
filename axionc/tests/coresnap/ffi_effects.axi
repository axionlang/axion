









    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
   --> axionc/tests/fixtures/ffi_effects.axi:20:20
   --> axionc/tests/fixtures/ffi_effects.axi:22:5
   --> axionc/tests/fixtures/ffi_effects.axi:23:5
   |
   |
   |
   |                    ^^^^^ write `-7` (`(-7)` as an argument)
   |     ^ move it into a `do` block or a `let` in the body to sequence the effect
   |     ^ move it into a `do` block or a `let` in the body to sequence the effect
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = - 0 7  ; Δ{}
  let _t1 = call apply$$cabs$fn _t0  ; Δ{}
  let _t2 = call shadowed 1  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret + cabs 1  ; Δ{}
  ret call cabs$fn x  ; Δ{}
  ret call logLine "wrapped"  ; Δ{}
  ret ffi labs x0  ; Δ{}
  ret ffi puts "direct"  ; Δ{}
  ret ffi puts s  ; Δ{}
  ret ffi sqrt 2f [f->f]  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
20 | main = apply cabs (0 - 7) + shadowed 1
22 |     direct = cputs "direct"
23 |     wrapped = logLine "wrapped"
apply$$cabs$fn x  =
axion_drop_Array _p  =
axion_drop_List _p  =
cabs$fn x0  =
hint[AX0925]: `0 - 7` is the literal `-7`
logLine s  =
main  =
main$direct cputs csqrt  =
main$root cputs csqrt  =
main$wrapped cputs csqrt  =
shadowed cabs  =
warning[AX0920]: effectful binding `direct` in `where` is never used — its effect will not run
warning[AX0920]: effectful binding `wrapped` in `where` is never used — its effect will not run

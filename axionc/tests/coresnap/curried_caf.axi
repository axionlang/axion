





      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = call apply$$hoflam10 20  ; Δ{}
  ret + n 1  ; Δ{}
  ret + x y  ; Δ{}
  ret call add _t0 20  ; Δ{}
  ret call hoflam10 x  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
add x y  =
apply$$hoflam10 x  =
axion_drop_Array _p  =
axion_drop_List _p  =
hoflam10 n  =
main  =

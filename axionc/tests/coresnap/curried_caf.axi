





    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call apply$$hoflam10 20  ; Δ{}
  ret + n 1  ; Δ{}
  ret + x y  ; Δ{}
  ret call add _t0 20  ; Δ{}
  ret call hoflam10 x  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
add x y  =
apply$$hoflam10 x  =
axion_drop_Array _p  =
axion_drop_List _p  =
hoflam10 n  =
main  =

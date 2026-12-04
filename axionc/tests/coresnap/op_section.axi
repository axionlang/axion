




    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  ret + _op0 _op1  ; Δ{}
  ret call apply2$$hoflam11 3 4  ; Δ{}
  ret call hoflam11 x y  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
apply2$$hoflam11 x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
hoflam11 _op0 _op1  =
main  =

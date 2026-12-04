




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
  ret == x y  ; Δ{}
  ret call allEq$Int 42 42  ; Δ{}
  ret call eq$Int x y  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
allEq$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
eq$Int x y  =
main  =

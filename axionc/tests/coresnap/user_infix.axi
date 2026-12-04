




      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret a  ; Δ{}
    ret b  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = < a b  ; Δ{}
  let _t0 = call plus 7 5  ; Δ{}
  ret + a b  ; Δ{}
  ret call min 100 _t0  ; Δ{}
  ret if _dd2 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
min a b  =
plus a b  =

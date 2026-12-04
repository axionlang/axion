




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
  let _t0 = call <+> 2 3  ; Δ{}
  let _t1 = call <> 3 2  ; Δ{}
  let a = call <> 1 _t0  ; Δ{}
  let b = call <> 10 _t1  ; Δ{}
  ret + a b  ; Δ{}
  ret + a b  ; Δ{}
  ret - a b  ; Δ{}
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
<+> a b  =
<> a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

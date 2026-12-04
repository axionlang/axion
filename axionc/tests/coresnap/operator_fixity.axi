




    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call <+> 2 3  ; Δ{}
  let _t1 = call <> 3 2  ; Δ{}
  let a = call <> 1 _t0  ; Δ{}
  let b = call <> 10 _t1  ; Δ{}
  ret + a b  ; Δ{}
  ret + a b  ; Δ{}
  ret - a b  ; Δ{}
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
<+> a b  =
<> a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
main  =

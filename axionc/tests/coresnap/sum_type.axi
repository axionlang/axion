



      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret - 0 1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret n  ; Δ{}
    Neg ->
    Pos n ->
    Zero ->
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Sig
  drop _t2 : Sig
  drop _t5 : Sig
  else
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = con Pos 7  ; Δ{} · makes Sig
  let _t1 = call val _t0  ; Δ{_t0}
  let _t2 = con Neg  ; Δ{} · makes Sig
  let _t3 = call val _t2  ; Δ{_t2}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t5 = con Zero  ; Δ{} · makes Sig
  let _t6 = call val _t5  ; Δ{_t5}
  ret + _t4 _t6  ; Δ{}
  ret case s of
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
main  =
val s  =

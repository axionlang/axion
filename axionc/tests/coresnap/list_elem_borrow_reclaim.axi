




      drop h
      drop xs
      drop xs : List$Box
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = loadraw _p+16  ; Δ{}
      let _dd2 = rtcall axion_free _dd0  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = field v h  ; Δ{h t}
      let _t1 = call sumV t  ; Δ{t} · moves{t}
      ret + _t0 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret call axion_drop_List$Box _dd1  ; Δ{}
    Cons h t ->
    Nil ->
    else
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _dd3 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret if _dd1 then
    ret if _dd3 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd2 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _t0 = record Box { v = 3}  ; Δ{} · makes Box
  let _t1 = record Box { v = 4}  ; Δ{_t0} · makes Box
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$Box
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$Box
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$Box
  ret call sumV _t4  ; Δ{_t4} · moves{_t4}
  ret case xs of
  ret if _dd2 then
  ret if _dd4 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
main  =
sumV xs  =

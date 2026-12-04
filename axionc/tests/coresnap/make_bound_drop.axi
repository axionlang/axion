




      drop _t0 : List$P
      drop _t0 : List$P
      let _d1000000 = field x y  ; Δ{_t0 y}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = loadraw _p+16  ; Δ{}
      let _dd2 = rtcall axion_free _dd0  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
      ret call axion_drop_List$P _dd1  ; Δ{}
    Cons y _ ->
    Nil ->
    else
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _dd3 = == _tag 1  ; Δ{}
    let _t1 = record P { x = n}  ; Δ{} · makes P
    let _t2 = - n 1  ; Δ{_t1}
    let _t3 = call build _t2  ; Δ{_t1} · makes List$P
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$P
    ret con Nil  ; Δ{} · makes List$P
    ret if _dd1 then
    ret if _dd3 then
  ; Δ{_t0}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  else
  let _dd2 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call build 3  ; Δ{} · makes List$P
  ret case _t0 of
  ret if _dd2 then
  ret if _dd4 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$P _p  =
build n  =
main  =

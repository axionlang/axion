






      drop xs
      drop xs
      drop y : P skip{0}
      drop ys : List$P
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = loadraw _p+16  ; Δ{}
      let _dd2 = call axion_drop_P _dd0  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _rcl2000000 = field inner y  ; Δ{y}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000000  ; Δ{y}
      ret call axion_drop_List _dd0  ; Δ{}
      ret call axion_drop_List$P _dd1  ; Δ{}
      ret record Inner { z = 0}  ; Δ{} · makes Inner
    Cons y ys ->
    Nil ->
    else
    else
    let _dd1 = == _tag 1  ; Δ{}
    let _dd3 = == _tag 1  ; Δ{}
    let _t1 = record Inner { z = n}  ; Δ{} · makes Inner
    let _t2 = record P { inner = _t1}  ; Δ{_t1} · moves{_t1} · makes P
    let _t3 = - n 1  ; Δ{_t2}
    let _t4 = call build _t3  ; Δ{_t2} · makes List$P
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$P
    ret con Nil  ; Δ{} · makes List$P
    ret if _dd1 then
    ret if _dd3 then
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : Inner
  else
  else
  else
  let _d1000000 = field z _t1  ; Δ{_t1}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = rtcall axion_free _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call build 3  ; Δ{} · makes List$P
  let _t1 = call firstInner _t0  ; Δ{_t0} · moves{_t0} · makes Inner
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret if _dd2 then
  ret if _dd4 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$P _p  =
axion_drop_P _p  =
build n  =
firstInner xs  =
main  =

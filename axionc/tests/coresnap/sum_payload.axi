





      drop o : Opt
      drop o : Opt
      let _t0 = field a q  ; Δ{o q}
      let _t0 = field a q  ; Δ{}
      let _t1 = field b q  ; Δ{o q}
      let _t1 = field b q  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
    None ->
    None ->
    Some q ->
    Some q ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = record P { a = 10 b = 5}  ; Δ{} · makes P
  let _t1 = con Some _t0  ; Δ{_t0} · moves{_t0} · makes Opt
  let _t2 = call val$own0 _t1  ; Δ{_t1} · moves{_t1}
  let _t3 = con None  ; Δ{} · makes Opt
  let _t4 = call val$own0 _t3  ; Δ{_t3} · moves{_t3}
  ret + _t2 _t4  ; Δ{}
  ret case o of
  ret case o of
  ret if _dd1 then
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Opt _p  =
main  =
val o  =
val$own0 o  =












      drop _t17 : String
      drop a : Box
      drop a : Box
      drop b
      drop b : Box
      drop b : Box
      drop dflt : Box
      drop dflt : Box
      drop xs
      drop xs
      drop xs
      drop xs
      drop y : Box
      drop y : Box
      drop ys : V
      drop ys : V
      let $fieldcopy0 = call axion_copy_Box y  ; Δ{y} · makes Box
      let $fieldcopy0 = call axion_copy_Box y  ; Δ{} · makes Box
      let _d1000000 = putStrLn _t17  ; Δ{_t17}
      let _t10 = con Box 7  ; Δ{} · makes Box
      let _t11 = con Box 8  ; Δ{_t10} · makes Box
      let _t12 = con Box 3  ; Δ{_t10 _t11} · makes Box
      let _t13 = con Vn  ; Δ{_t10 _t11 _t12} · makes V
      let _t14 = con Vc _t12 _t13  ; Δ{_t10 _t11 _t12 _t13} · moves{_t12 _t13} · makes V
      let _t15 = call pick$own2 _t10 _t11 _t14  ; Δ{_t10 _t11 _t14} · moves{_t10 _t11 _t14} · makes Box
      let _t16 = call val$own0 _t15  ; Δ{_t15} · moves{_t15}
      let _t17 = call show$Int _t16  ; Δ{} · makes String
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret _d1000000  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret b  ; Δ{}
      ret b  ; Δ{}
      ret dflt  ; Δ{}
      ret dflt  ; Δ{}
      ret n  ; Δ{}
      ret n  ; Δ{}
    Box n ->
    Box n ->
    Vc y ys ->
    Vc y ys ->
    Vc y ys ->
    Vc y ys ->
    Vn ->
    Vn ->
    Vn ->
    Vn ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_V _dd1  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t8 : String
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = con Box 9  ; Δ{} · makes Box
  let _t1 = con Box 1  ; Δ{_t0} · makes Box
  let _t2 = con Box 2  ; Δ{_t0 _t1} · makes Box
  let _t3 = con Vn  ; Δ{_t0 _t1 _t2} · makes V
  let _t4 = con Vc _t2 _t3  ; Δ{_t0 _t1 _t2 _t3} · moves{_t2 _t3} · makes V
  let _t5 = con Vc _t1 _t4  ; Δ{_t0 _t1 _t4} · moves{_t1 _t4} · makes V
  let _t6 = call headOr$own1 _t0 _t5  ; Δ{_t0 _t5} · moves{_t0 _t5} · makes Box
  let _t7 = call val$own0 _t6  ; Δ{_t6} · moves{_t6}
  let _t8 = call show$Int _t7  ; Δ{} · makes String
  let _t9 = putStrLn _t8  ; Δ{_t8}
  ret case _t9 of
  ret case b of
  ret case b of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_V _p  =
headOr dflt xs  =
headOr$own1 dflt xs  =
main  =
pick a b xs  =
pick$own2 a b xs  =
show$Int x  =
val b  =
val$own0 b  =











      drop b
      drop dflt : Box
      drop dflt : Box
      drop xs
      drop xs
      drop y
      drop ys : Lst$Box
      let $fieldcopy0 = call axion_copy_Box y  ; Δ{y} · makes Box
      let $fieldcopy0 = call axion_copy_Box y  ; Δ{} · makes Box
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret dflt  ; Δ{}
      ret dflt  ; Δ{}
      ret n  ; Δ{}
      ret n  ; Δ{}
    Box n ->
    Box n ->
    LCons y ys ->
    LCons y ys ->
    LNil ->
    LNil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_Lst _dd0  ; Δ{}
    ret call axion_drop_Lst$Box _dd1  ; Δ{}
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
  else
  let _d1000000 = putStrLn _t8  ; Δ{_t8}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = con Box 9  ; Δ{} · makes Box
  let _t1 = con Box 1  ; Δ{_t0} · makes Box
  let _t2 = con Box 2  ; Δ{_t0 _t1} · makes Box
  let _t3 = con LNil  ; Δ{_t0 _t1 _t2} · makes Lst$Box
  let _t4 = con LCons _t2 _t3  ; Δ{_t0 _t1 _t2 _t3} · moves{_t2 _t3} · makes Lst$Box
  let _t5 = con LCons _t1 _t4  ; Δ{_t0 _t1 _t4} · moves{_t1 _t4} · makes Lst$Box
  let _t6 = call headOr$own1 _t0 _t5  ; Δ{_t0 _t5} · moves{_t0 _t5} · makes Box
  let _t7 = call val$own0 _t6  ; Δ{_t6} · moves{_t6}
  let _t8 = call show$Int _t7  ; Δ{} · makes String
  ret _d1000000  ; Δ{}
  ret case b of
  ret case b of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Lst _p  =
axion_drop_Lst$Box _p  =
headOr dflt xs  =
headOr$own1 dflt xs  =
main  =
show$Int x  =
val b  =
val$own0 b  =

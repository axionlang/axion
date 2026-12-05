






      drop _t5
      drop b
      drop rest : List$Box
      drop ys
      drop ys
      let $fieldcopy1000 = call axion_copy_Box b  ; Δ{b} · makes Box
      let $fieldcopy1000 = call axion_copy_Box b  ; Δ{} · makes Box
      ret $fieldcopy1000  ; Δ{$fieldcopy1000} · moves{$fieldcopy1000}
      ret $fieldcopy1000  ; Δ{$fieldcopy1000} · moves{$fieldcopy1000}
      ret con Box 0  ; Δ{} · makes Box
      ret con Box 0  ; Δ{} · makes Box
      ret n  ; Δ{}
    Box n ->
    Cons b rest ->
    Cons b rest ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Box _dd1  ; Δ{}
  ; Δ{_t5}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = con Box 5  ; Δ{} · makes Box
  let _t1 = con Box 6  ; Δ{_t0} · makes Box
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$Box
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$Box
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$Box
  let _t5 = call headBox _t4  ; Δ{_t4} · moves{_t4} · makes Box
  ret call headBox$go$own0 xs  ; Δ{} · makes Box
  ret case _t5 of
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
headBox xs  =
headBox$go ys  =
headBox$go$own0 ys  =
main  =

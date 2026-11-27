









              drop h : Holder
              let _d1000000 = putStrLn _t20  ; Δ{h}
              let _t19 = call boxOf h  ; Δ{h}
              let _t20 = call unbox _t19  ; Δ{h}
              ret _d1000000  ; Δ{}
            _ ->
          drop _t15 : String
          drop _t16 : String
          drop _t17 : String
          drop m : Maybe$String
          let _t15 = call fromJustS m  ; Δ{h m} · makes String
          let _t16 = call fromJustS m  ; Δ{_t15 h m} · makes String
          let _t17 = rtcall axion_strcat _t15 _t16  ; Δ{_t15 _t16 h} · makes String
          let _t18 = putStrLn _t17  ; Δ{_t17 h}
          let m = con Just "j"  ; Δ{h} · makes Maybe$String
          ret case _t18 of
        _ ->
      drop _t11 : Box
      drop _t13 : String
      drop _t8 : Box
      let $fieldcopy0 = rtcall axion_strcat s ""  ; Δ{} · makes String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
      let _t10 = 0  ; Δ{_t8 h}
      let _t11 = call boxOr _t10 h  ; Δ{_t8 h} · makes Box
      let _t12 = call unbox _t11  ; Δ{_t11 _t8 h}
      let _t13 = rtcall axion_strcat _t9 _t12  ; Δ{_t11 _t8 h} · makes String
      let _t14 = putStrLn _t13  ; Δ{_t13 h}
      let _t7 = 1  ; Δ{h}
      let _t8 = call boxOr _t7 h  ; Δ{h} · makes Box
      let _t9 = call unbox _t8  ; Δ{_t8 h}
      ret "none"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret b  ; Δ{}
      ret case _t14 of
      ret s  ; Δ{}
    Box s ->
    Holder b _ ->
    Just s ->
    Nothing ->
    _ ->
    else
    else
    let $fieldcopy0 = call axion_copy_Box $fieldget0  ; Δ{} · makes Box
    let $fieldget0 = call boxOf h  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret con Box "fresh"  ; Δ{} · makes Box
  ; Δ{h}
  ; Δ{h}
  ; Δ{h}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t5 : String
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = call axion_drop_Box _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Box "inner"  ; Δ{} · makes Box
  let _t1 = call boxOf h  ; Δ{h}
  let _t2 = call unbox _t1  ; Δ{h}
  let _t3 = call boxOf h  ; Δ{h}
  let _t4 = call unbox _t3  ; Δ{h}
  let _t5 = rtcall axion_strcat _t2 _t4  ; Δ{h} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5 h}
  let h = con Holder _t0 1  ; Δ{_t0} · moves{_t0} · makes Holder
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret case _t6 of
  ret case b of
  ret case h of
  ret case m of
  ret if b then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_Holder _p  =
axion_drop_List _p  =
axion_drop_Maybe$String _p  =
boxOf h  =
boxOr b h  =
fromJustS m  =
main  =
unbox b  =

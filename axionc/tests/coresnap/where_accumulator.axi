












              drop _t1 : String
              drop _t2 : String
              drop _t5
              drop n : String
              let _t1 = showInt k  ; Δ{_t6 n rest} · makes String
              let _t2 = rtcall axion_strcat "=" _t1  ; Δ{_t1 _t6 n rest} · makes String
              let _t3 = rtcall axion_strcat n _t2  ; Δ{_t2 _t6 n rest} · makes String
              let _t4 = con Cons _t3 acc$1  ; Δ{_t3 _t6 rest} · moves{_t3} · makes List$String
              ret call names$walk _t4 rest  ; Δ{_t4 _t6 rest} · moves{_t4 rest} · makes List$String
            Item n k ->
            ret 1  ; Δ{_p1 _t6}
          Item _ _ ->
          drop _p1
          drop _p1
          drop _p1
          drop _t22 : List$String
          drop _t23 : String
          drop y : String
          let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{y ys} · makes String
          let $borrowcopy0 = rtcall axion_strcat y ""  ; Δ{} · makes String
          let _d1000000 = putStrLn _t23  ; Δ{_t23}
          let _t1 = con Cons $borrowcopy0 _p0  ; Δ{$borrowcopy0 ys} · moves{$borrowcopy0} · makes List$String
          let _t1 = con Cons $borrowcopy0 _p0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes List$String
          let _t1 = con Cons y acc$1  ; Δ{y ys} · moves{y} · makes List$String
          let _t16 = con Item "p" 1  ; Δ{} · makes Item
          let _t17 = showInt 7  ; Δ{_t16} · makes String
          let _t18 = con Item _t17 2  ; Δ{_t16 _t17} · moves{_t17} · makes Item
          let _t19 = con Nil  ; Δ{_t16 _t18} · makes List$Item
          let _t20 = con Cons _t18 _t19  ; Δ{_t16 _t18 _t19} · moves{_t18 _t19} · makes List$Item
          let _t21 = con Cons _t16 _t20  ; Δ{_t16 _t20} · moves{_t16 _t20} · makes List$Item
          let _t22 = call names _t21  ; Δ{_t21} · moves{_t21} · makes List$String
          let _t23 = rtcall axion_str_join "," _t22  ; Δ{_t22} · makes String
          ret _d1000000  ; Δ{}
          ret call rev$go _t1 ys  ; Δ{_t1 ys} · moves{_t1 ys} · makes List$String
          ret call revSigned$go _t1 ys  ; Δ{_t1} · moves{_t1} · makes List$String
          ret call revSigned$go$own1 _t1 ys  ; Δ{_t1 ys} · moves{_t1 ys} · makes List$String
          ret case _t5 of
        Cons _t5 rest ->
        Cons y ys ->
        Cons y ys ->
        Cons y ys ->
        _ ->
        ret 0  ; Δ{_p1}
        ret 0  ; Δ{_p1}
        ret 0  ; Δ{_p1}
        ret 0  ; Δ{}
        ret 1  ; Δ{_p1}
        ret 1  ; Δ{_p1}
        ret 1  ; Δ{}
        ret case _t6 of
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _t6 _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      drop _p0 : List$String
      drop _p0 : List$String
      drop _p0 : List$String
      drop _p0 : List$String
      drop _p1 : List$Item
      drop _p1 : List$String
      drop _p1 : List$String
      drop _t13 : List$String
      drop _t14 : String
      let _t10 = con Cons "z" _t9  ; Δ{_t8 _t9} · moves{_t9} · makes List$String
      let _t11 = con Cons _t8 _t10  ; Δ{_t10 _t8} · moves{_t10 _t8} · makes List$String
      let _t12 = con Cons "x" _t11  ; Δ{_t11} · moves{_t11} · makes List$String
      let _t13 = call revSigned _t12  ; Δ{_t12} · moves{_t12} · makes List$String
      let _t14 = rtcall axion_str_join "," _t13  ; Δ{_t13} · makes String
      let _t15 = putStrLn _t14  ; Δ{_t14}
      let _t8 = showInt 2  ; Δ{} · makes String
      let _t9 = con Nil  ; Δ{_t8} · makes List$String
      let acc$1 = _p0  ; Δ{_p1 _t6}
      let acc$1 = _p0  ; Δ{_p1}
      ret 0  ; Δ{_p1}
      ret 0  ; Δ{_p1}
      ret 0  ; Δ{_p1}
      ret 0  ; Δ{}
      ret 1  ; Δ{_p1}
      ret 1  ; Δ{_p1}
      ret 1  ; Δ{_p1}
      ret 1  ; Δ{}
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _t15 of
      ret rtcall axion_contract_fail "axion: no clause of 'go' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'go' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'go' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'walk' matched the arguments"  ; Δ{}
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    drop _p0 : List$String
    drop _p0 : List$String
    drop _p1 : List$Item
    drop _p1 : List$String
    drop _p1 : List$String
    else
    else
    else
    else
    let $fieldcopy0 = call axion_copy_List$String _p0  ; Δ{} · makes List$String
    let $fieldcopy0 = call axion_copy_List$String _p0  ; Δ{} · makes List$String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Item _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = case _p1 of
    let _t2 = case _p1 of
    let _t2 = case _p1 of
    let _t7 = case _p1 of
    let acc = _p0  ; Δ{}
    let acc = _p0  ; Δ{}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Item _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call rev acc  ; Δ{} · makes List$String
    ret if _t2 then
    ret if _t2 then
    ret if _t2 then
    ret if _t7 then
  ; Δ{_p1 _t6}
  ; Δ{_p1 _t6}
  ; Δ{_p1 _t6}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_p1}
  ; Δ{_t5 _t6 rest}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t5 : List$String
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = showInt 1  ; Δ{} · makes String
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t2 = con Cons "c" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
  let _t4 = con Cons "a" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t5 = call rev _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = rtcall axion_str_join "," _t5  ; Δ{_t5} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6}
  ret 0  ; Δ{}
  ret call names$walk _t0 items  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call rev$go _t0 xs  ; Δ{_t0} · moves{_t0} · makes List$String
  ret call revSigned$go$own1 _t0 xs  ; Δ{_t0} · moves{_t0} · makes List$String
  ret case _t7 of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Item _p  =
axion_drop_List _p  =
axion_drop_List$Item _p  =
axion_drop_List$String _p  =
main  =
names items  =
names$walk _p0 _p1  =
rev xs  =
rev$go _p0 _p1  =
revSigned xs  =
revSigned$go _p0 _p1  =
revSigned$go$own1 _p0 _p1  =

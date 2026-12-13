







                  ret 0  ; Δ{}
                  ret 1  ; Δ{}
                A ->
                _ ->
              drop _t30 : String
              let _d1000000 = putStrLn _t30  ; Δ{_t30}
              let _t22 = con B 5  ; Δ{} · makes T
              let _t23 = con A  ; Δ{_t22} · makes T
              let _t24 = con C _t22 _t23  ; Δ{_t22 _t23} · moves{_t22 _t23} · makes T
              let _t25 = con A  ; Δ{_t24} · makes T
              let _t26 = con A  ; Δ{_t24 _t25} · makes T
              let _t27 = con C _t25 _t26  ; Δ{_t24 _t25 _t26} · moves{_t25 _t26} · makes T
              let _t28 = call f _t24 _t27  ; Δ{_t24 _t27} · moves{_t24 _t27} · makes T
              let _t29 = call size$own0 _t28  ; Δ{_t28} · moves{_t28}
              let _t30 = showInt _t29  ; Δ{} · makes String
              ret 0  ; Δ{}
              ret _d1000000  ; Δ{}
              ret case _t2 of
            C _ _t2 ->
            _ ->
            _ ->
          drop _t20 : String
          let _t12 = con B 3  ; Δ{} · makes T
          let _t13 = con A  ; Δ{_t12} · makes T
          let _t14 = con A  ; Δ{_t12 _t13} · makes T
          let _t15 = con C _t13 _t14  ; Δ{_t12 _t13 _t14} · moves{_t13 _t14} · makes T
          let _t16 = con B 1  ; Δ{_t12 _t15} · makes T
          let _t17 = con C _t15 _t16  ; Δ{_t12 _t15 _t16} · moves{_t15 _t16} · makes T
          let _t18 = call f _t12 _t17  ; Δ{_t12 _t17} · moves{_t12 _t17} · makes T
          let _t19 = call size$own0 _t18  ; Δ{_t18} · moves{_t18}
          let _t20 = showInt _t19  ; Δ{} · makes String
          let _t21 = putStrLn _t20  ; Δ{_t20}
          ret 0  ; Δ{}
          ret case _p1 of
          ret case _t21 of
        A ->
        _ ->
        _ ->
        drop _p0
        drop _p0
        drop _p1 : T
        drop _t0 : T
        drop _t0 : T
        ret v1  ; Δ{}
        ret v1  ; Δ{}
      C v1 _t0 ->
      C v1 _t0 ->
      drop _t10 : String
      drop t
      drop t
      drop t : T
      let _dd0 = loadraw _p+8  ; Δ{}
      let _dd1 = loadraw _p+16  ; Δ{}
      let _dd2 = call axion_drop_T _dd0  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = call size l  ; Δ{}
      let _t0 = call size$own0 l  ; Δ{l r} · moves{l}
      let _t1 = call size r  ; Δ{}
      let _t1 = call size$own0 r  ; Δ{r} · moves{r}
      let _t10 = showInt _t9  ; Δ{} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10}
      let _t2 = + _t0 _t1  ; Δ{}
      let _t2 = + _t0 _t1  ; Δ{}
      let _t7 = con B 4  ; Δ{} · makes T
      let _t8 = call h _t7  ; Δ{_t7} · moves{_t7} · makes T
      let _t9 = call size$own0 _t8  ; Δ{_t8} · moves{_t8}
      ret + _t2 1  ; Δ{}
      ret + _t2 1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret call axion_drop_T _dd1  ; Δ{}
      ret case _t1 of
      ret case _t11 of
      ret k  ; Δ{}
      ret k  ; Δ{}
    A ->
    A ->
    B k ->
    B k ->
    C _ _ ->
    C _ _t1 ->
    C l r ->
    C l r ->
    _ ->
    _ ->
    _ ->
    drop _p0 : T
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd3 = == _tag 2  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _p0  ; Δ{}
    ret _p1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret case _p0 of
    ret case _p0 of
    ret if _dd3 then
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t5 : String
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _t0 = con B 3  ; Δ{} · makes T
  let _t1 = case _p0 of
  let _t1 = con A  ; Δ{_t0} · makes T
  let _t2 = con C _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes T
  let _t3 = call h _t2  ; Δ{_t2} · moves{_t2} · makes T
  let _t3 = case _p0 of
  let _t4 = call size$own0 _t3  ; Δ{_t3} · moves{_t3}
  let _t5 = showInt _t4  ; Δ{} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5}
  ret case _t6 of
  ret case t of
  ret case t of
  ret if _dd1 then
  ret if _dd4 then
  ret if _t1 then
  ret if _t3 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_T _p  =
f _p0 _p1  =
h _p0  =
main  =
size t  =
size$own0 t  =

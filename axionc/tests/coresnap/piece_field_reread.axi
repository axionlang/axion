




















          drop _t0 : Maybe$C
          drop _t0 : Maybe$C
          drop _t1 : Maybe$C
          drop _t1 : Maybe$C
          drop _t1 : Maybe$C
          drop _t1 : Maybe$C
          drop _t2
          drop _t2
          drop _t2 : Maybe$Int
          drop _t2 : Maybe$Int
          drop _t30 : String
          drop _t4
          drop _t4
          drop _t4 : Maybe$Int
          drop _t4 : Maybe$Int
          let _d1000000 = putStrLn _t30  ; Δ{_t30}
          let _t29 = call once 1  ; Δ{}
          let _t3 = field ys c  ; Δ{_t0 c x}
          let _t30 = showInt _t29  ; Δ{} · makes String
          let _t4 = call length _t3  ; Δ{_t0 c x}
          let _t5 = + x _t4  ; Δ{_t0 c x}
          let _t5 = field ys c  ; Δ{_t1 c x}
          let _t5 = field ys c  ; Δ{_t1 c x}
          let _t6 = call length _t5  ; Δ{_t1 c x}
          let _t6 = call length _t5  ; Δ{_t1 c x}
          let _t6 = field xs c  ; Δ{_t0 c x}
          let _t7 = call sum _t6  ; Δ{_t0 c x}
          ret + _t5 _t7  ; Δ{x}
          ret + x _t6  ; Δ{x}
          ret + x _t6  ; Δ{x}
          ret 0  ; Δ{c}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret _d1000000  ; Δ{}
          ret x  ; Δ{c x} · moves{x}
        Just x ->
        Just x ->
        Just x ->
        Just x ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        _ ->
        drop y : C
        drop ys : List$C
        let $borrowcopy0 = call axion_copy_C y  ; Δ{} · makes C
        let $borrowcopy0 = y  ; Δ{y ys} · moves{y}
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$C
        ret call find$$hoflamcap0$own1 _cap0 ys  ; Δ{ys} · moves{ys} · makes Maybe$C
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$C
        ret con Just $borrowcopy0  ; Δ{} · makes Maybe$C
      drop _t0
      drop _t0 : Maybe$C
      drop _t0 : Maybe$C
      drop _t1 : Maybe$C
      drop _t1 : Maybe$C
      drop _t27 : String
      drop c : C skip{2}
      drop xs
      drop xs
      drop xs
      drop xs
      drop ys : List$Int
      else
      else
      let $embedfield0 = field surfs _t2  ; Δ{_t1 c}
      let $embedfield0 = field surfs _t2  ; Δ{_t1 c}
      let $embedfield0 = field xs c  ; Δ{_t0 c}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{y ys}
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{_t0 c} · makes List$Int
      let _t1 = field xs c  ; Δ{c}
      let _t2 = call head$Int _t1  ; Δ{_t0 _t1 c} · moves{_t1} · makes Maybe$Int
      let _t2 = call head$Int _t1  ; Δ{c} · makes Maybe$Int
      let _t2 = field cst c  ; Δ{_t1 c}
      let _t2 = field cst c  ; Δ{_t1 c}
      let _t24 = call viaCall 4  ; Δ{}
      let _t25 = call viaCall 0  ; Δ{}
      let _t26 = + _t24 _t25  ; Δ{}
      let _t27 = showInt _t26  ; Δ{} · makes String
      let _t28 = putStrLn _t27  ; Δ{_t27}
      let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t1 c} · makes List$Int
      let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t1 c} · makes List$Int
      let _t4 = call head$Int _t3  ; Δ{_t1 _t3 c} · moves{_t3} · makes Maybe$Int
      let _t4 = call head$Int _t3  ; Δ{_t1 _t3 c} · moves{_t3} · makes Maybe$Int
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t2 of
      ret case _t2 of
      ret case _t28 of
      ret case _t4 of
      ret case _t4 of
      ret con Just y  ; Δ{y} · moves{y} · makes Maybe$Int
      ret con Nothing  ; Δ{} · makes Maybe$C
      ret con Nothing  ; Δ{} · makes Maybe$C
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret if _t0 then
      ret if _t0 then
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just c ->
    Just c ->
    Just c ->
    Just c ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_C _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nil  ; Δ{} · makes List$Int
    let _t10 = con Cons 2 _t9  ; Δ{_t4 _t7 _t9} · moves{_t9} · makes List$Int
    let _t11 = con Cons 1 _t10  ; Δ{_t10 _t4 _t7} · moves{_t10} · makes List$Int
    let _t12 = con C i _t4 _t7 _t11  ; Δ{_t11 _t4 _t7} · moves{_t11 _t4 _t7} · makes C
    let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
    let _t3 = con Cons i _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    let _t4 = con St _t3 0  ; Δ{_t3} · moves{_t3} · makes St
    let _t5 = con Nil  ; Δ{_t4} · makes List$Int
    let _t6 = con Cons 6 _t5  ; Δ{_t4 _t5} · moves{_t5} · makes List$Int
    let _t7 = con Cons 5 _t6  ; Δ{_t4 _t6} · moves{_t6} · makes List$Int
    let _t8 = con Nil  ; Δ{_t4 _t7} · makes List$Int
    let _t9 = con Cons 3 _t8  ; Δ{_t4 _t7 _t8} · moves{_t8} · makes List$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_C _dd0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$C _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret con Just _t12  ; Δ{_t12} · moves{_t12} · makes Maybe$C
    ret con Nothing  ; Δ{} · makes Maybe$C
  ; Δ{_t0 _t2 c}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t1 _t4 c}
  ; Δ{_t1 _t4 c}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 c}
  ; Δ{y ys}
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
  drop _t22 : String
  drop cs : List$C
  else
  else
  else
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd2 = call axion_drop_St _dd0  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd1  ; Δ{}
  let _dd4 = call axion_drop_St _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > i 0  ; Δ{}
  let _t0 = call mk i  ; Δ{} · makes Maybe$C
  let _t0 = call mk i  ; Δ{} · makes Maybe$C
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field cid c  ; Δ{}
  let _t1 = call find$$hoflamcap0 i cs  ; Δ{} · makes Maybe$C
  let _t1 = call find$$hoflamcap0$own1 i cs  ; Δ{} · makes Maybe$C
  let _t1 = con Cons 7 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = con St _t9 0  ; Δ{_t8 _t9} · moves{_t9} · makes St
  let _t11 = con Nil  ; Δ{_t10 _t8} · makes List$Int
  let _t12 = con Nil  ; Δ{_t10 _t11 _t8} · makes List$Int
  let _t13 = con Cons 4 _t12  ; Δ{_t10 _t11 _t12 _t8} · moves{_t12} · makes List$Int
  let _t14 = con C 2 _t10 _t11 _t13  ; Δ{_t10 _t11 _t13 _t8} · moves{_t10 _t11 _t13} · makes C
  let _t15 = con Nil  ; Δ{_t14 _t8} · makes List$C
  let _t16 = con Cons _t14 _t15  ; Δ{_t14 _t15 _t8} · moves{_t14 _t15} · makes List$C
  let _t17 = call look 1 cs  ; Δ{cs}
  let _t18 = call look 2 cs  ; Δ{cs}
  let _t19 = + _t17 _t18  ; Δ{cs}
  let _t2 = con St _t1 0  ; Δ{_t1} · moves{_t1} · makes St
  let _t20 = call look 3 cs  ; Δ{cs}
  let _t21 = + _t19 _t20  ; Δ{}
  let _t22 = showInt _t21  ; Δ{} · makes String
  let _t23 = putStrLn _t22  ; Δ{_t22}
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = con Cons 1 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t5 = con Nil  ; Δ{_t2 _t4} · makes List$Int
  let _t6 = con Cons 9 _t5  ; Δ{_t2 _t4 _t5} · moves{_t5} · makes List$Int
  let _t7 = con Cons 9 _t6  ; Δ{_t2 _t4 _t6} · moves{_t6} · makes List$Int
  let _t8 = con C 1 _t2 _t4 _t7  ; Δ{_t2 _t4 _t7} · moves{_t2 _t4 _t7} · makes C
  let _t9 = con Nil  ; Δ{_t8} · makes List$Int
  let cs = con Cons _t8 _t16  ; Δ{_t16 _t8} · moves{_t16 _t8} · makes List$C
  ret == _t0 i  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd2  ; Δ{}
  ret case _t0 of
  ret case _t0 of
  ret case _t1 of
  ret case _t1 of
  ret case _t23 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_C _p  =
axion_drop_C_skip_2 _p  =
axion_drop_List _p  =
axion_drop_List$C _p  =
axion_drop_List$Int _p  =
axion_drop_Maybe$C _p  =
axion_drop_Maybe$Int _p  =
axion_drop_St _p  =
find$$hoflamcap0 _cap0 xs  =
find$$hoflamcap0$own1 _cap0 xs  =
head$Int xs  =
hoflamcap0 i c  =
length xs  =
look i cs  =
look$own1 i cs  =
main  =
mk i  =
once i  =
sum xs  =
viaCall i  =

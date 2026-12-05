











        let _t1 = call count$Color x ys  ; Δ{}
        let _t1 = call count$Color$own1 x ys  ; Δ{y ys} · moves{ys}
        let _t1 = call count$Int x ys  ; Δ{}
        let _t1 = call count$Int$own1 x ys  ; Δ{y ys} · moves{ys}
        ret + 1 _t1  ; Δ{y}
        ret + 1 _t1  ; Δ{y}
        ret + 1 _t1  ; Δ{}
        ret + 1 _t1  ; Δ{}
        ret call count$Color x ys  ; Δ{}
        ret call count$Color$own1 x ys  ; Δ{y ys} · moves{ys}
        ret call count$Int x ys  ; Δ{}
        ret call count$Int$own1 x ys  ; Δ{y ys} · moves{ys}
      drop xs
      drop xs
      drop xs : List$Color
      drop xs : List$Int
      else
      else
      else
      else
      let _t0 = call eq$Color x y  ; Δ{y ys}
      let _t0 = call eq$Color x y  ; Δ{}
      let _t0 = call eq$Int x y  ; Δ{y ys}
      let _t0 = call eq$Int x y  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 2  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
    Blue ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Green ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Red ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Color _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{y ys}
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
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call rank a  ; Δ{}
  let _t0 = con Red  ; Δ{}
  let _t1 = call rank b  ; Δ{}
  let _t1 = con Red  ; Δ{}
  let _t10 = con Cons _t2 _t9  ; Δ{_t9} · moves{_t9} · makes List$Color
  let _t11 = con Cons _t1 _t10  ; Δ{_t10} · moves{_t10} · makes List$Color
  let _t12 = call count$Color$own1 _t0 _t11  ; Δ{_t11} · moves{_t11}
  let _t13 = con Nil  ; Δ{} · makes List$Int
  let _t14 = con Cons 7 _t13  ; Δ{_t13} · moves{_t13} · makes List$Int
  let _t15 = con Cons 7 _t14  ; Δ{_t14} · moves{_t14} · makes List$Int
  let _t16 = con Cons 1 _t15  ; Δ{_t15} · moves{_t15} · makes List$Int
  let _t17 = con Cons 7 _t16  ; Δ{_t16} · moves{_t16} · makes List$Int
  let _t18 = call count$Int$own1 7 _t17  ; Δ{_t17} · moves{_t17}
  let _t2 = con Green  ; Δ{}
  let _t3 = con Red  ; Δ{}
  let _t4 = con Blue  ; Δ{}
  let _t5 = con Red  ; Δ{}
  let _t6 = con Nil  ; Δ{} · makes List$Color
  let _t7 = con Cons _t5 _t6  ; Δ{_t6} · moves{_t6} · makes List$Color
  let _t8 = con Cons _t4 _t7  ; Δ{_t7} · moves{_t7} · makes List$Color
  let _t9 = con Cons _t3 _t8  ; Δ{_t8} · moves{_t8} · makes List$Color
  ret + _t12 _t18  ; Δ{}
  ret == x y  ; Δ{}
  ret call eq$Int _t0 _t1  ; Δ{}
  ret case c of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Color _p  =
axion_drop_List$Int _p  =
count$Color x xs  =
count$Color$own1 x xs  =
count$Int x xs  =
count$Int$own1 x xs  =
eq$Color a b  =
eq$Int x y  =
main  =
rank c  =














        let _t1 = call count$Int x ys  ; Δ{}
        let _t1 = call count$Int$own1 x ys  ; Δ{y ys} · moves{ys}
        ret + 1 _t1  ; Δ{y}
        ret + 1 _t1  ; Δ{}
        ret call count$Int x ys  ; Δ{}
        ret call count$Int$own1 x ys  ; Δ{y ys} · moves{ys}
      drop s
      drop s : Shape
      drop xs
      drop xs : List$Int
      else
      else
      let _t0 = call eq$Int x y  ; Δ{y ys}
      let _t0 = call eq$Int x y  ; Δ{}
      ret * w h  ; Δ{}
      ret * w h  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret r  ; Δ{}
      ret r  ; Δ{}
    Circle r ->
    Circle r ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Rect w h ->
    Rect w h ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 100  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{y ys}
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
  let _t0 = call size$Shape a  ; Δ{}
  let _t0 = call size$Shape a  ; Δ{}
  let _t0 = call size$Shape$own0 a  ; Δ{}
  let _t0 = call size$Shape$own0 a  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call size$Shape b  ; Δ{}
  let _t1 = call size$Shape b  ; Δ{}
  let _t1 = call size$Shape$own0 b  ; Δ{}
  let _t1 = call size$Shape$own0 b  ; Δ{}
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = con Rect 3 4  ; Δ{} · makes Shape
  let _t11 = call size$Shape$own0 _t10  ; Δ{_t10} · moves{_t10}
  let _t12 = + _t9 _t11  ; Δ{}
  let _t13 = con Circle 12  ; Δ{} · makes Shape
  let _t14 = con Rect 3 4  ; Δ{_t13} · makes Shape
  let _t15 = call eq$Shape$own0_1 _t13 _t14  ; Δ{_t13 _t14} · moves{_t13 _t14}
  let _t16 = if _t15 then
  let _t2 = con Cons 3 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = con Cons 2 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = con Cons 1 _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
  let _t6 = call count$Int$own1 2 _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = con Circle 10  ; Δ{} · makes Shape
  let _t8 = call size$Shape$own0 _t7  ; Δ{_t7} · moves{_t7}
  let _t9 = + _t6 _t8  ; Δ{}
  ret + _t12 _t16  ; Δ{}
  ret == x y  ; Δ{}
  ret call eq$Int _t0 _t1  ; Δ{}
  ret call eq$Int _t0 _t1  ; Δ{}
  ret call eq$Int _t0 _t1  ; Δ{}
  ret call eq$Int _t0 _t1  ; Δ{}
  ret case s of
  ret case s of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
count$Int x xs  =
count$Int$own1 x xs  =
eq$Int x y  =
eq$Shape a b  =
eq$Shape$own0 a b  =
eq$Shape$own0_1 a b  =
eq$Shape$own1 a b  =
main  =
size$Shape s  =
size$Shape$own0 s  =

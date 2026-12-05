






          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
        Blue ->
        Green ->
        Green ->
        Red ->
        Red ->
        Red ->
        _ ->
        _ ->
        _ ->
        ret call maxOr$Color d ys  ; Δ{}
        ret call maxOr$Color y ys  ; Δ{}
        ret call maxOr$Color$own1 d ys  ; Δ{y ys} · moves{ys}
        ret call maxOr$Color$own1 y ys  ; Δ{y ys} · moves{y ys}
      drop xs
      drop xs
      else
      else
      let _t0 = call le$Color d y  ; Δ{y ys}
      let _t0 = call le$Color d y  ; Δ{}
      ret case y of
      ret case y of
      ret case y of
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret if _t0 then
      ret if _t0 then
    Blue ->
    Cons y ys ->
    Cons y ys ->
    Green ->
    Nil ->
    Nil ->
    Red ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t10 = con Cons _t4 _t9  ; Δ{_t9} · moves{_t9} · makes List$Color
    let _t11 = call maxOr$Color$own1 _t3 _t10  ; Δ{_t10} · moves{_t10}
    let _t12 = con Blue  ; Δ{}
    let _t3 = con Red  ; Δ{}
    let _t4 = con Green  ; Δ{}
    let _t5 = con Blue  ; Δ{}
    let _t6 = con Red  ; Δ{}
    let _t7 = con Nil  ; Δ{} · makes List$Color
    let _t8 = con Cons _t6 _t7  ; Δ{_t7} · moves{_t7} · makes List$Color
    let _t9 = con Cons _t5 _t8  ; Δ{_t8} · moves{_t8} · makes List$Color
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Color _dd0  ; Δ{}
    ret call le$Color _t11 _t12  ; Δ{}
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
  let _t0 = con Red  ; Δ{}
  let _t1 = con Blue  ; Δ{}
  let _t2 = call le$Color _t0 _t1  ; Δ{}
  ret case x of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Color _p  =
le$Color x y  =
main  =
maxOr$Color d xs  =
maxOr$Color$own1 d xs  =

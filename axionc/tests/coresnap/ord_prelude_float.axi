






        ret call maxOr$Float d ys  ; Δ{}
        ret call maxOr$Float y ys  ; Δ{}
        ret call maxOr$Float$own1 d ys  ; Δ{y ys} · moves{ys}
        ret call maxOr$Float$own1 y ys  ; Δ{y ys} · moves{y ys}
      drop xs
      drop xs
      else
      else
      let _t0 = call le$Float d y  ; Δ{y ys}
      let _t0 = call le$Float d y  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret if _t0 then
      ret if _t0 then
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret ==. x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Float _dd0  ; Δ{}
  ; Δ{y ys}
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
  let _t0 = <. x y  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Float
  let _t1 = con Cons 2f _t0  ; Δ{_t0} · moves{_t0} · makes List$Float
  let _t2 = con Cons 7f _t1  ; Δ{_t1} · moves{_t1} · makes List$Float
  let _t3 = con Cons 3f _t2  ; Δ{_t2} · moves{_t2} · makes List$Float
  ret call maxOr$Float$own1 0f _t3  ; Δ{_t3} · moves{_t3}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Float _p  =
le$Float x y  =
main  =
maxOr$Float d xs  =
maxOr$Float$own1 d xs  =








          drop y
          let _t0 = call sumB ys  ; Δ{}
          let _t0 = call sumB$own0 ys  ; Δ{y ys} · moves{ys}
          ret + n _t0  ; Δ{}
          ret + n _t0  ; Δ{}
        Box n ->
        Box n ->
      drop xs
      drop xs
      drop xs
      drop xs : List$Box
      let _t0 = call appendBox zs ys  ; Δ{z zs} · moves{zs} · makes List$Box
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case y of
      ret case y of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Box
      ret ys  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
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
  ; Δ{y ys}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = con Box 1  ; Δ{} · makes Box
  let _t1 = con Box 2  ; Δ{_t0} · makes Box
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$Box
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$Box
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$Box
  let _t5 = con Box 3  ; Δ{_t4} · makes Box
  let _t6 = con Nil  ; Δ{_t4 _t5} · makes List$Box
  let _t7 = con Cons _t5 _t6  ; Δ{_t4 _t5 _t6} · moves{_t5 _t6} · makes List$Box
  let _t8 = call appendBox _t4 _t7  ; Δ{_t4 _t7} · moves{_t4 _t7} · makes List$Box
  ret call sumB$own0 _t8  ; Δ{_t8} · moves{_t8}
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
appendBox xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
main  =
sumB xs  =
sumB$own0 xs  =

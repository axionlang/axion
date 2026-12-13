












      drop b
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Box
      let _t0 = call append$Box zs ys  ; Δ{z zs} · moves{zs} · makes List$Box
      let _t0 = call concat$Box ys  ; Δ{y ys} · moves{ys} · makes List$Box
      let _t0 = call val y  ; Δ{}
      let _t0 = call val$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$Box
      let _t1 = call sumB ys  ; Δ{}
      let _t1 = call sumB$own0 ys  ; Δ{ys} · moves{ys}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret acc  ; Δ{}
      ret call append$Box y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$Box
      ret call reverseOnto$Box ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$Box
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Box
      ret con Nil  ; Δ{} · makes List$Box
      ret n  ; Δ{}
      ret n  ; Δ{}
      ret ys  ; Δ{}
    Box n ->
    Box n ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_List$Box _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Box _dd1  ; Δ{}
    ret call axion_drop_List$List$Box _dd1  ; Δ{}
   --> axionc/tests/fixtures/generic_consume_box.axi:14:11
   |
   |           ^ this is `foldr` with a function of the element and the rest's result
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
  = help: `foldr (\y r -> …) … xs` reads (or consumes) the list the same way, natively too
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = con Box 1  ; Δ{} · makes Box
  let _t0 = con Nil  ; Δ{} · makes List$Box
  let _t1 = con Box 2  ; Δ{_t0} · makes Box
  let _t10 = con Cons _t8 _t9  ; Δ{_t5 _t8 _t9} · moves{_t8 _t9} · makes List$List$Box
  let _t11 = call concat$Box _t10  ; Δ{_t10 _t5} · moves{_t10} · makes List$Box
  let _t12 = call append$Box _t5 _t11  ; Δ{_t11 _t5} · moves{_t11 _t5} · makes List$Box
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$Box
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$Box
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$Box
  let _t5 = call reverse$Box _t4  ; Δ{_t4} · moves{_t4} · makes List$Box
  let _t6 = con Box 3  ; Δ{_t5} · makes Box
  let _t7 = con Nil  ; Δ{_t5 _t6} · makes List$Box
  let _t8 = con Cons _t6 _t7  ; Δ{_t5 _t6 _t7} · moves{_t6 _t7} · makes List$Box
  let _t9 = con Nil  ; Δ{_t5 _t8} · makes List$List$Box
  ret call reverseOnto$Box xs _t0  ; Δ{_t0} · moves{_t0} · makes List$Box
  ret call sumB$own0 _t12  ; Δ{_t12} · moves{_t12}
  ret case b of
  ret case b of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
14 | sumB xs = case xs of
append$Box xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Box _p  =
axion_drop_List$List$Box _p  =
concat$Box xs  =
hint[AX0927]: `sumB` walks its list as the prelude's `foldr` does
main  =
reverse$Box xs  =
reverseOnto$Box xs acc  =
sumB xs  =
sumB$own0 xs  =
val b  =
val$own0 b  =

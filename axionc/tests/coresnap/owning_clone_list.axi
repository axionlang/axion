









      drop xs
      drop xs
      drop xs
      drop xs
      let _t0 = + acc y  ; Δ{y ys}
      let _t0 = + acc y  ; Δ{}
      let _t0 = + y 1  ; Δ{y ys}
      let _t0 = + y 1  ; Δ{}
      let _t1 = con Cons _t0 acc  ; Δ{y ys} · makes List$Int
      let _t1 = con Cons _t0 acc  ; Δ{} · makes List$Int
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret acc  ; Δ{}
      ret call incr ys _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret call incr$own0 ys _t1  ; Δ{_t1 y ys} · moves{_t1 ys} · makes List$Int
      ret call total ys _t0  ; Δ{}
      ret call total$own0 ys _t0  ; Δ{y ys} · moves{ys}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t2 = con Cons n acc  ; Δ{} · makes List$Int
    let _t2 = con Nil  ; Δ{} · makes List$Int
    let _t3 = call build 1000 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    let _t4 = con Nil  ; Δ{_t3} · makes List$Int
    let _t5 = call incr$own0 _t3 _t4  ; Δ{_t3 _t4} · moves{_t3 _t4} · makes List$Int
    let _t6 = call total$own0 _t5 0  ; Δ{_t5} · moves{_t5}
    let _t7 = + acc _t6  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call build _t1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret call rounds _t1 _t7  ; Δ{}
   --> axionc/tests/fixtures/owning_clone_list.axi:14:16
   |
   |                ^ this is `foldl` with a function of the accumulator and the element
  --> axionc/tests/fixtures/owning_clone_list.axi:9:15
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `foldl (\acc y -> …) … xs` reads (or consumes) the list the same way, natively too
  = help: `foldl (\acc y -> …) … xs` reads (or consumes) the list the same way, natively too
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = == k 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  ret call rounds 30 0  ; Δ{}
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  |
  |               ^ this is `foldl` with a function of the accumulator and the element
14 | total xs acc = case xs of
9 | incr xs acc = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
build n acc  =
hint[AX0927]: `incr` walks its list as the prelude's `foldl` does
hint[AX0927]: `total` walks its list as the prelude's `foldl` does
incr xs acc  =
incr$own0 xs acc  =
main  =
rounds k acc  =
total xs acc  =
total$own0 xs acc  =

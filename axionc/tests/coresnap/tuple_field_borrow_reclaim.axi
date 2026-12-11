











      drop _t0 : Integer
      drop a : Integer
      drop b : Integer
      drop t : tuple2$Integer$Integer skip{0 1}
      drop xs
      drop xs
      drop xs
      drop xs
      drop y : Integer
      let _d1000000 = rtcall axion_bignum_add a b  ; Δ{t} · makes Integer
      let _d1000000 = rtcall axion_bignum_add y _t0  ; Δ{_t0 y} · makes Integer
      let _t0 = call sndSum y  ; Δ{} · makes Integer
      let _t0 = call sndSum$own0 y  ; Δ{y ys} · moves{y} · makes Integer
      let _t0 = call sumL ys  ; Δ{y ys} · moves{ys} · makes Integer
      let _t1 = call map$$sndSum ys  ; Δ{_t0} · makes List$Integer
      let _t1 = call map$$sndSum$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$Integer
      ret _d1000000  ; Δ{_d1000000 t} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Integer
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Integer
      ret con Nil  ; Δ{} · makes List$Integer
      ret con Nil  ; Δ{} · makes List$Integer
      ret rtcall axion_bignum_add a b  ; Δ{} · makes Integer
      ret rtcall axion_bignum_from_i64 0  ; Δ{} · makes Integer
    (a, b) ->
    (a, b) ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Integer$Integer _dd0  ; Δ{}
    let _dd2 = rtcall axion_bignum_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Integer _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Integer$Integer _dd1  ; Δ{}
   --> axionc/tests/fixtures/tuple_field_borrow_reclaim.axi:12:11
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
  = help: `foldr (\y r -> …) … xs` reads (or consumes) the list the same way, natively too
  drop _t0 : Integer
  drop _t1 : Integer
  drop _t10 : Integer
  drop _t11 : String
  else
  else
  else
  let _d1000000 = putStrLn _t11  ; Δ{_t11}
  let _d1000000 = rtcall axion_bignum_add _t0 _t1  ; Δ{_t0 _t1} · makes Integer
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_bignum_free _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_bignum_free _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call big  ; Δ{} · makes Integer
  let _t0 = rtcall axion_bignum_from_i64 1000000000000  ; Δ{} · makes Integer
  let _t1 = call big  ; Δ{_t0} · makes Integer
  let _t1 = rtcall axion_bignum_from_i64 1  ; Δ{_t0} · makes Integer
  let _t10 = call sumL _t9  ; Δ{_t9} · moves{_t9} · makes Integer
  let _t11 = rtcall axion_bignum_to_string _t10  ; Δ{_t10} · makes String
  let _t2 = tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
  let _t3 = call big  ; Δ{_t2} · makes Integer
  let _t4 = call big  ; Δ{_t2 _t3} · makes Integer
  let _t5 = tuple _t3 _t4  ; Δ{_t2 _t3 _t4} · moves{_t3 _t4} · makes heap
  let _t6 = con Nil  ; Δ{_t2 _t5} · makes List$tuple2$Integer$Integer
  let _t7 = con Cons _t5 _t6  ; Δ{_t2 _t5 _t6} · moves{_t5 _t6} · makes List$tuple2$Integer$Integer
  let _t8 = con Cons _t2 _t7  ; Δ{_t2 _t7} · moves{_t2 _t7} · makes List$tuple2$Integer$Integer
  let _t9 = call map$$sndSum$own0 _t8  ; Δ{_t8} · moves{_t8} · makes List$Integer
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret case t of
  ret case t of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
12 | sumL xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Integer _p  =
axion_drop_List$tuple2$Integer$Integer _p  =
axion_drop_tuple2$Integer$Integer _p  =
big  =
hint[AX0927]: `sumL` walks its list as the prelude's `foldr` does
main  =
map$$sndSum xs  =
map$$sndSum$own0 xs  =
sndSum t  =
sndSum$own0 t  =
sumL xs  =

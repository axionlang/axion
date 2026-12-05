




















      drop _t0 : Integer
      drop _t0 : Integer
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop y : Integer
      drop y : tuple2$Integer$Integer
      let $borrowcopy0 = rtcall axion_bignum_copy _t0  ; Δ{_t1 y} · makes Integer
      let $borrowcopy0 = rtcall axion_bignum_copy _t0  ; Δ{_t1} · makes Integer
      let _d1000000 = call addI y _t0  ; Δ{_t0 y} · makes Integer
      let _d1000000 = call addI y _t0  ; Δ{_t0} · makes Integer
      let _t0 = call foldr$$addI z ys  ; Δ{} · makes Integer
      let _t0 = call foldr$$addI$own1 z ys  ; Δ{y ys} · moves{ys} · makes Integer
      let _t0 = call fromInt$fn y  ; Δ{y ys} · makes Integer
      let _t0 = call fromInt$fn y  ; Δ{} · makes Integer
      let _t0 = call fstT y  ; Δ{y ys}
      let _t0 = call fstT y  ; Δ{}
      let _t0 = call pairUp y  ; Δ{y ys} · moves{y} · makes tuple2$Integer$Integer
      let _t1 = call map$$fromInt$fn ys  ; Δ{_t0} · makes List$Integer
      let _t1 = call map$$fromInt$fn$own0 ys  ; Δ{_t0 y ys} · moves{ys} · makes List$Integer
      let _t1 = call map$$fstT ys  ; Δ{} · makes List$Integer
      let _t1 = call map$$fstT$own0 ys  ; Δ{y ys} · moves{ys} · makes List$Integer
      let _t1 = call map$$pairUp ys  ; Δ{_t0 ys} · moves{ys} · makes List$tuple2$Integer$Integer
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret a  ; Δ{}
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$Integer
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$Integer
      ret con Cons _t0 _t1  ; Δ{_t0 _t1 y} · moves{_t0 _t1} · makes List$Integer
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Integer
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Integer$Integer
      ret con Nil  ; Δ{} · makes List$Integer
      ret con Nil  ; Δ{} · makes List$Integer
      ret con Nil  ; Δ{} · makes List$Integer
      ret con Nil  ; Δ{} · makes List$Integer
      ret con Nil  ; Δ{} · makes List$tuple2$Integer$Integer
      ret z  ; Δ{}
      ret z  ; Δ{}
    (a, b) ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Integer$Integer _dd0  ; Δ{}
    let _dd2 = rtcall axion_bignum_free _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = callclo c lo n  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Integer _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Integer$Integer _dd1  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret n  ; Δ{}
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
  drop _t5 : Integer
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t6  ; Δ{_t6}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_bignum_free _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_bignum_free _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = rtcall axion_bignum_from_i64 0  ; Δ{} · makes Integer
  let _t0 = rtcall axion_bignum_from_i64 0  ; Δ{} · makes Integer
  let _t1 = call range 1 5  ; Δ{_t0} · makes List$Int
  let _t2 = call map$$fromInt$fn$own0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Integer
  let _t3 = call map$$pairUp _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$tuple2$Integer$Integer
  let _t4 = call map$$fstT$own0 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Integer
  let _t5 = call foldr$$addI$own1 _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes Integer
  let _t6 = rtcall axion_bignum_to_string _t5  ; Δ{_t5} · makes String
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case t of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_add a b  ; Δ{} · makes Integer
  ret rtcall axion_bignum_from_i64 x0  ; Δ{} · makes Integer
  ret tuple n _t0  ; Δ{_t0} · moves{_t0} · makes heap
addI a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Integer _p  =
axion_drop_List$tuple2$Integer$Integer _p  =
axion_drop_tuple2$Integer$Integer _p  =
foldr$$addI z xs  =
foldr$$addI$own1 z xs  =
fromInt$fn x0  =
fstT t  =
main  =
map$$fromInt$fn xs  =
map$$fromInt$fn$own0 xs  =
map$$fstT xs  =
map$$fstT$own0 xs  =
map$$pairUp xs  =
pairUp n  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =

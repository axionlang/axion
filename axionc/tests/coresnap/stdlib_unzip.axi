


















              let _t0 = callclo f a b c  ; Δ{}
              let _t1 = call zipWith3 f as_ bs cs  ; Δ{} · makes List
              ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
              ret con Nil  ; Δ{}
            Cons c cs ->
            Nil ->
          let _t0 = + a b  ; Δ{}
          let _t1 = + _t0 c  ; Δ{}
          let _t2 = call sum3 rest  ; Δ{}
          let _t2 = call unzip$Int$Int ps  ; Δ{} · makes tuple2$List$Int$List$Int
          ret + _t1 _t2  ; Δ{}
          ret call consBoth$Int$Int a b _t2  ; Δ{_t2} · moves{_t2} · makes tuple2$List$Int$List$Int
          ret case zs of
          ret con Nil  ; Δ{}
        (a, b) ->
        (a, b, c) ->
        Cons b bs ->
        Nil ->
      drop ab : tuple2$List$Int$List$Int skip{0 1}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$tuple2$Int$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$tuple3$Int$Int$Int _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = call axion_drop_tuple2$Int$Int _dd2  ; Δ{}
      let _dd3 = call axion_drop_tuple3$Int$Int$Int _dd2  ; Δ{}
      let _t0 = call sum a  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = con Cons a as_  ; Δ{ab}
      let _t0 = con Nil  ; Δ{}
      let _t1 = call sum b  ; Δ{}
      let _t1 = con Cons b bs  ; Δ{ab}
      let _t1 = con Nil  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case p of
      ret case t of
      ret case ys of
      ret con Nil  ; Δ{}
      ret tuple _t0 _t1  ; Δ{ab} · makes heap
      ret tuple _t0 _t1  ; Δ{} · makes heap
    (a, b) ->
    (as_, bs) ->
    Cons a as_ ->
    Cons p ps ->
    Cons t rest ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    else
    else
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  drop _t12 : List$Int
  drop _t15 : List$Int
  drop _t16 : List$tuple3$Int$Int$Int
  drop _t19 : String
  drop _t4 : List$tuple2$Int$Int
  drop _t5 : tuple2$List$Int$List$Int
  drop _t9 : List$Int
  else
  else
  else
  else
  let _d1000000 = call zipWith3 _t0 xs ys zs  ; Δ{_t0} · makes List
  let _d1000000 = putStrLn _t19  ; Δ{_t19}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + a b  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = tuple 1 2  ; Δ{} · makes heap
  let _t1 = tuple 3 4  ; Δ{_t0} · makes heap
  let _t10 = con Nil  ; Δ{_t9} · makes List$Int
  let _t11 = con Cons 20 _t10  ; Δ{_t10 _t9} · moves{_t10} · makes List$Int
  let _t12 = con Cons 10 _t11  ; Δ{_t11 _t9} · moves{_t11} · makes List$Int
  let _t13 = con Nil  ; Δ{_t12 _t9} · makes List$Int
  let _t14 = con Cons 200 _t13  ; Δ{_t12 _t13 _t9} · moves{_t13} · makes List$Int
  let _t15 = con Cons 100 _t14  ; Δ{_t12 _t14 _t9} · moves{_t14} · makes List$Int
  let _t16 = call zip3 _t9 _t12 _t15  ; Δ{_t12 _t15 _t9} · makes List$tuple3$Int$Int$Int
  let _t17 = call sum3 _t16  ; Δ{_t16}
  let _t18 = + _t6 _t17  ; Δ{}
  let _t19 = call show$Int _t18  ; Δ{} · makes String
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$tuple2$Int$Int
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$tuple2$Int$Int
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$tuple2$Int$Int
  let _t5 = call unzip$Int$Int _t4  ; Δ{_t4} · makes tuple2$List$Int$List$Int
  let _t6 = call sumBoth _t5  ; Δ{_t5}
  let _t7 = con Nil  ; Δ{} · makes List$Int
  let _t8 = con Cons 2 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
  let _t9 = con Cons 1 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
  ret + _t0 c  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret case ab of
  ret case ab of
  ret case ts of
  ret case xs of
  ret case xs of
  ret case xs of
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret tuple a b c  ; Δ{} · makes heap
add3 a b c  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_List$tuple3$Int$Int$Int _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
axion_drop_tuple3$Int$Int$Int _p  =
consBoth$Int$Int a b ab  =
lam$0 [env ]a b c  =
main  =
show$Int x  =
sum xs  =
sum3 ts  =
sumBoth ab  =
unzip$Int$Int xs  =
zip3 xs ys zs  =
zipWith3 f xs ys zs  =

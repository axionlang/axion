



































              drop as_ : List$Int
              drop as_ : List$Int
              drop as_ : List$Int
              drop as_ : List$Int
              drop bs : List$Int
              drop bs : List$Int
              drop bs : List$Int
              drop cs : List$Int
              drop zs
              drop zs
              drop zs
              drop zs
              drop zs
              drop zs
              let _t0 = callclo f a b c  ; Δ{a as_ b bs c cs} · moves{a b c} · makes tuple3$Int$Int$Int
              let _t0 = callclo f a b c  ; Δ{a as_ b bs} · moves{a b} · makes tuple3$Int$Int$Int
              let _t0 = callclo f a b c  ; Δ{a as_ c cs} · moves{a c} · makes tuple3$Int$Int$Int
              let _t0 = callclo f a b c  ; Δ{a as_} · moves{a} · makes tuple3$Int$Int$Int
              let _t0 = callclo f a b c  ; Δ{b bs} · moves{b} · makes tuple3$Int$Int$Int
              let _t0 = callclo f a b c  ; Δ{c cs} · moves{c} · makes tuple3$Int$Int$Int
              let _t0 = callclo f a b c  ; Δ{} · makes tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int) f as_ bs cs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1 f as_ bs cs  ; Δ{_t0 as_} · moves{as_} · makes List$tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1_2 f as_ bs cs  ; Δ{_t0 as_ bs cs} · moves{as_ bs} · makes List$tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1_2 f as_ bs cs  ; Δ{_t0 as_ bs} · moves{as_ bs} · makes List$tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1_3 f as_ bs cs  ; Δ{_t0 as_ cs} · moves{as_ cs} · makes List$tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own2 f as_ bs cs  ; Δ{_t0 bs} · moves{bs} · makes List$tuple3$Int$Int$Int
              let _t1 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own3 f as_ bs cs  ; Δ{_t0 cs} · moves{cs} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{a b} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{a b} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{a} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{a} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{b} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
              ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Cons c cs ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
            Nil ->
          drop as_ : List$Int
          drop as_ : List$Int
          drop as_ : List$Int
          drop as_ : List$Int
          drop p : tuple2$Int$Int
          drop t : tuple3$Int$Int$Int
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop zs : List$Int
          drop zs : List$Int
          drop zs : List$Int
          let _t0 = + a b  ; Δ{rest t}
          let _t0 = + a b  ; Δ{}
          let _t1 = + _t0 c  ; Δ{rest t}
          let _t1 = + _t0 c  ; Δ{}
          let _t2 = call sum3 rest  ; Δ{}
          let _t2 = call sum3$own0 rest  ; Δ{rest t} · moves{rest}
          let _t2 = call unzip$Int$Int ps  ; Δ{} · makes tuple2$List$Int$List$Int
          let _t2 = call unzip$Int$Int$own0 ps  ; Δ{ps} · moves{ps} · makes tuple2$List$Int$List$Int
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret call consBoth$Int$Int a b _t2  ; Δ{_t2} · moves{_t2} · makes tuple2$List$Int$List$Int
          ret call consBoth$Int$Int a b _t2  ; Δ{_t2} · moves{_t2} · makes tuple2$List$Int$List$Int
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret case zs of
          ret con Nil  ; Δ{a} · makes List$tuple3$Int$Int$Int
          ret con Nil  ; Δ{a} · makes List$tuple3$Int$Int$Int
          ret con Nil  ; Δ{a} · makes List$tuple3$Int$Int$Int
          ret con Nil  ; Δ{a} · makes List$tuple3$Int$Int$Int
          ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
          ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
          ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
        (a, b) ->
        (a, b) ->
        (a, b, c) ->
        (a, b, c) ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Cons b bs ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
      drop ab : tuple2$List$Int$List$Int skip{0 1}
      drop ab : tuple2$List$Int$List$Int skip{1}
      drop ts
      drop ts : List$tuple3$Int$Int$Int
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop ys : List$Int
      drop ys : List$Int
      drop ys : List$Int
      drop zs : List$Int
      drop zs : List$Int
      drop zs : List$Int
      let _t0 = call sum a  ; Δ{ab}
      let _t0 = call sum a  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = con Cons a as_  ; Δ{ab} · makes List$Int
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t1 = call sum b  ; Δ{}
      let _t1 = call sum$own0 b  ; Δ{ab}
      let _t1 = con Cons b bs  ; Δ{_t0 ab} · makes List$Int
      let _t1 = con Nil  ; Δ{_t0} · makes List$Int
      let _t1 = con Nil  ; Δ{_t0} · makes List$Int
      ret + _t0 _t1  ; Δ{ab}
      ret + _t0 _t1  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case p of
      ret case p of
      ret case t of
      ret case t of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple3$Int$Int$Int
      ret tuple _t0 _t1  ; Δ{_t0 _t1 ab} · moves{_t0 _t1} · makes heap
      ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
      ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
    (a, b) ->
    (a, b) ->
    (as_, bs) ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons p ps ->
    Cons p ps ->
    Cons t rest ->
    Cons t rest ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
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
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple3$Int$Int$Int _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple3$Int$Int$Int _dd1  ; Δ{}
  ; Δ{a as_ b bs}
  ; Δ{a as_ b bs}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{b bs}
  ; Δ{p ps}
  ; Δ{rest t}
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
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t19 : String
  else
  else
  else
  else
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int) _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1 _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1_2 _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1_2_3 _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own1_3 _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own2 _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = call zipWith3$Int$Int$Int$(Int,Int,Int)$own3 _t0 xs ys zs  ; Δ{_t0} · makes List$tuple3$Int$Int$Int
  let _d1000000 = putStrLn _t19  ; Δ{_t19}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + a b  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = tuple 1 2  ; Δ{} · makes heap
  let _t1 = tuple 3 4  ; Δ{_t0} · makes heap
  let _t10 = con Nil  ; Δ{_t9} · makes List$Int
  let _t11 = con Cons 20 _t10  ; Δ{_t10 _t9} · moves{_t10} · makes List$Int
  let _t12 = con Cons 10 _t11  ; Δ{_t11 _t9} · moves{_t11} · makes List$Int
  let _t13 = con Nil  ; Δ{_t12 _t9} · makes List$Int
  let _t14 = con Cons 200 _t13  ; Δ{_t12 _t13 _t9} · moves{_t13} · makes List$Int
  let _t15 = con Cons 100 _t14  ; Δ{_t12 _t14 _t9} · moves{_t14} · makes List$Int
  let _t16 = call zip3$Int$Int$Int$own0_1_2 _t9 _t12 _t15  ; Δ{_t12 _t15 _t9} · moves{_t12 _t15 _t9} · makes List$tuple3$Int$Int$Int
  let _t17 = call sum3$own0 _t16  ; Δ{_t16} · moves{_t16}
  let _t18 = + _t6 _t17  ; Δ{}
  let _t19 = call show$Int _t18  ; Δ{} · makes String
  let _t2 = con Nil  ; Δ{_t0 _t1} · makes List$tuple2$Int$Int
  let _t3 = con Cons _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t1 _t2} · makes List$tuple2$Int$Int
  let _t4 = con Cons _t0 _t3  ; Δ{_t0 _t3} · moves{_t0 _t3} · makes List$tuple2$Int$Int
  let _t5 = call unzip$Int$Int$own0 _t4  ; Δ{_t4} · moves{_t4} · makes tuple2$List$Int$List$Int
  let _t6 = call sumBoth$own0 _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = con Nil  ; Δ{} · makes List$Int
  let _t8 = con Cons 2 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
  let _t9 = con Cons 1 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
  ret + _t0 c  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret case ab of
  ret case ab of
  ret case ab of
  ret case ts of
  ret case ts of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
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
axion_drop_tuple2$List$Int$List$Int_skip_1 _p  =
axion_drop_tuple3$Int$Int$Int _p  =
consBoth$Int$Int a b ab  =
lam$0 [env ]a b c  =
main  =
show$Int x  =
sum xs  =
sum$own0 xs  =
sum3 ts  =
sum3$own0 ts  =
sumBoth ab  =
sumBoth$own0 ab  =
unzip$Int$Int xs  =
unzip$Int$Int$own0 xs  =
zip3$Int$Int$Int xs ys zs  =
zip3$Int$Int$Int$own0 xs ys zs  =
zip3$Int$Int$Int$own0_1 xs ys zs  =
zip3$Int$Int$Int$own0_1_2 xs ys zs  =
zip3$Int$Int$Int$own0_2 xs ys zs  =
zip3$Int$Int$Int$own1 xs ys zs  =
zip3$Int$Int$Int$own2 xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int) f xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int)$own1 f xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int)$own1_2 f xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int)$own1_2_3 f xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int)$own1_3 f xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int)$own2 f xs ys zs  =
zipWith3$Int$Int$Int$(Int,Int,Int)$own3 f xs ys zs  =

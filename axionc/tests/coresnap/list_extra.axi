





























          drop as_ : List$Int
          drop as_ : List$Int
          drop as_ : List$Int
          drop as_ : List$Int
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          drop ys
          let _t0 = call hoflam11 a b  ; Δ{a as_ b bs}
          let _t0 = call hoflam11 a b  ; Δ{a as_}
          let _t0 = call hoflam11 a b  ; Δ{b bs}
          let _t0 = call hoflam11 a b  ; Δ{}
          let _t0 = callclo f a b  ; Δ{a as_ b bs} · moves{a b} · makes tuple2$Int$Int
          let _t0 = callclo f a b  ; Δ{a as_} · moves{a} · makes tuple2$Int$Int
          let _t0 = callclo f a b  ; Δ{b bs} · moves{b} · makes tuple2$Int$Int
          let _t0 = callclo f a b  ; Δ{} · makes tuple2$Int$Int
          let _t1 = call zipWith$$hoflam11 as_ bs  ; Δ{} · makes List$Int
          let _t1 = call zipWith$$hoflam11$own0 as_ bs  ; Δ{a as_} · moves{as_} · makes List$Int
          let _t1 = call zipWith$$hoflam11$own0_1 as_ bs  ; Δ{a as_ b bs} · moves{as_ bs} · makes List$Int
          let _t1 = call zipWith$$hoflam11$own1 as_ bs  ; Δ{b bs} · moves{bs} · makes List$Int
          let _t1 = call zipWith$Int$Int$(Int,Int) f as_ bs  ; Δ{_t0} · makes List$tuple2$Int$Int
          let _t1 = call zipWith$Int$Int$(Int,Int)$own1 f as_ bs  ; Δ{_t0 as_} · moves{as_} · makes List$tuple2$Int$Int
          let _t1 = call zipWith$Int$Int$(Int,Int)$own1_2 f as_ bs  ; Δ{_t0 as_ bs} · moves{as_ bs} · makes List$tuple2$Int$Int
          let _t1 = call zipWith$Int$Int$(Int,Int)$own2 f as_ bs  ; Δ{_t0 bs} · moves{bs} · makes List$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$tuple2$Int$Int
          ret con Cons _t0 _t1  ; Δ{_t1 a b} · moves{_t1} · makes List$Int
          ret con Cons _t0 _t1  ; Δ{_t1 a} · moves{_t1} · makes List$Int
          ret con Cons _t0 _t1  ; Δ{_t1 b} · moves{_t1} · makes List$Int
          ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
          ret con Nil  ; Δ{a} · makes List$Int
          ret con Nil  ; Δ{a} · makes List$Int
          ret con Nil  ; Δ{a} · makes List$tuple2$Int$Int
          ret con Nil  ; Δ{a} · makes List$tuple2$Int$Int
          ret con Nil  ; Δ{} · makes List$Int
          ret con Nil  ; Δ{} · makes List$Int
          ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
          ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
        Cons b bs ->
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
        Nil ->
      drop p : tuple2$Int$Int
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
      drop ys : List$Int
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call append$Int zs ys  ; Δ{z zs} · moves{zs} · makes List$Int
      let _t0 = call concat$Int ys  ; Δ{y ys} · moves{ys} · makes List$Int
      let _t0 = call snd y  ; Δ{}
      let _t0 = call snd$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t1 = call map$$snd ys  ; Δ{} · makes List$Int
      let _t1 = call map$$snd$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret b  ; Δ{}
      ret b  ; Δ{}
      ret call append$Int y _t0  ; Δ{_t0 y} · moves{_t0 y} · makes List$Int
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
      ret con Nil  ; Δ{} · makes List$tuple2$Int$Int
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (a, b) ->
    (a, b) ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons a as_ ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Cons z zs ->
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
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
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
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
  ; Δ{a as_}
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
  else
  else
  else
  else
  let _d1000000 = call zipWith$Int$Int$(Int,Int) _t0 xs ys  ; Δ{_t0} · makes List$tuple2$Int$Int
  let _d1000000 = call zipWith$Int$Int$(Int,Int)$own1 _t0 xs ys  ; Δ{_t0} · makes List$tuple2$Int$Int
  let _d1000000 = call zipWith$Int$Int$(Int,Int)$own1_2 _t0 xs ys  ; Δ{_t0} · makes List$tuple2$Int$Int
  let _d1000000 = call zipWith$Int$Int$(Int,Int)$own2 _t0 xs ys  ; Δ{_t0} · makes List$tuple2$Int$Int
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = call sum$own0 _t9  ; Δ{_t9} · moves{_t9}
  let _t11 = con Nil  ; Δ{} · makes List$Int
  let _t12 = con Cons 1 _t11  ; Δ{_t11} · moves{_t11} · makes List$Int
  let _t13 = con Nil  ; Δ{_t12} · makes List$Int
  let _t14 = con Cons 3 _t13  ; Δ{_t12 _t13} · moves{_t13} · makes List$Int
  let _t15 = con Cons 2 _t14  ; Δ{_t12 _t14} · moves{_t14} · makes List$Int
  let _t16 = con Nil  ; Δ{_t12 _t15} · makes List$List$Int
  let _t17 = con Cons _t15 _t16  ; Δ{_t12 _t15 _t16} · moves{_t15 _t16} · makes List$List$Int
  let _t18 = con Cons _t12 _t17  ; Δ{_t12 _t17} · moves{_t12 _t17} · makes List$List$Int
  let _t19 = call concat$Int _t18  ; Δ{_t18} · moves{_t18} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t20 = call sum$own0 _t19  ; Δ{_t19} · moves{_t19}
  let _t21 = + _t10 _t20  ; Δ{}
  let _t22 = con Nil  ; Δ{} · makes List$Int
  let _t23 = con Cons 3 _t22  ; Δ{_t22} · moves{_t22} · makes List$Int
  let _t24 = con Cons 2 _t23  ; Δ{_t23} · moves{_t23} · makes List$Int
  let _t25 = con Cons 1 _t24  ; Δ{_t24} · moves{_t24} · makes List$Int
  let _t26 = con Nil  ; Δ{_t25} · makes List$Int
  let _t27 = con Cons 40 _t26  ; Δ{_t25 _t26} · moves{_t26} · makes List$Int
  let _t28 = con Cons 30 _t27  ; Δ{_t25 _t27} · moves{_t27} · makes List$Int
  let _t29 = con Cons 20 _t28  ; Δ{_t25 _t28} · moves{_t28} · makes List$Int
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t30 = con Cons 10 _t29  ; Δ{_t25 _t29} · moves{_t29} · makes List$Int
  let _t31 = call zipWith$$hoflam11$own0_1 _t25 _t30  ; Δ{_t25 _t30} · moves{_t25 _t30} · makes List$Int
  let _t32 = call sum$own0 _t31  ; Δ{_t31} · moves{_t31}
  let _t33 = + _t21 _t32  ; Δ{}
  let _t34 = con Nil  ; Δ{} · makes List$Int
  let _t35 = con Cons 2 _t34  ; Δ{_t34} · moves{_t34} · makes List$Int
  let _t36 = con Cons 1 _t35  ; Δ{_t35} · moves{_t35} · makes List$Int
  let _t37 = con Nil  ; Δ{_t36} · makes List$Int
  let _t38 = con Cons 6 _t37  ; Δ{_t36 _t37} · moves{_t37} · makes List$Int
  let _t39 = con Cons 5 _t38  ; Δ{_t36 _t38} · moves{_t38} · makes List$Int
  let _t4 = con Cons 4 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t40 = call zip$Int$Int$own0_1 _t36 _t39  ; Δ{_t36 _t39} · moves{_t36 _t39} · makes List$tuple2$Int$Int
  let _t41 = call map$$snd$own0 _t40  ; Δ{_t40} · moves{_t40} · makes List$Int
  let _t42 = call sum$own0 _t41  ; Δ{_t41} · moves{_t41}
  let _t5 = con Cons 3 _t4  ; Δ{_t2 _t4} · moves{_t4} · makes List$Int
  let _t6 = con Nil  ; Δ{_t2 _t5} · makes List$Int
  let _t7 = con Cons 10 _t6  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes List$Int
  let _t8 = call append _t5 _t7  ; Δ{_t2 _t5 _t7} · moves{_t5 _t7} · makes List$Int
  let _t9 = call append _t2 _t8  ; Δ{_t2 _t8} · moves{_t2 _t8} · makes List$Int
  ret * a b  ; Δ{}
  ret + _t33 _t42  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case p of
  ret case p of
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
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret tuple a b  ; Δ{} · makes heap
append xs ys  =
append$Int xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_tuple2$Int$Int _p  =
concat$Int xs  =
hoflam11 a b  =
lam$0 [env ]a b  =
main  =
map$$snd xs  =
map$$snd$own0 xs  =
snd p  =
snd$own0 p  =
sum xs  =
sum$own0 xs  =
zip$Int$Int xs ys  =
zip$Int$Int$own0 xs ys  =
zip$Int$Int$own0_1 xs ys  =
zip$Int$Int$own1 xs ys  =
zipWith$$hoflam11 xs ys  =
zipWith$$hoflam11$own0 xs ys  =
zipWith$$hoflam11$own0_1 xs ys  =
zipWith$$hoflam11$own1 xs ys  =
zipWith$Int$Int$(Int,Int) f xs ys  =
zipWith$Int$Int$(Int,Int)$own1 f xs ys  =
zipWith$Int$Int$(Int,Int)$own1_2 f xs ys  =
zipWith$Int$Int$(Int,Int)$own2 f xs ys  =

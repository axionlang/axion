















































                  drop _t30
                  drop _t34 : List$Int
                  drop _t35
                  drop _t36 : List$Int
                  drop _t40 : String
                  drop k : Closure
                  drop k0 : Closure
                  let _d1000000 = putStrLn _t40  ; Δ{_t40}
                  let _t30 = closure lam$6  ; Δ{} · makes Closure
                  let _t31 = con Nil  ; Δ{_t30} · makes List$Int
                  let _t32 = con Cons 3 _t31  ; Δ{_t30 _t31} · moves{_t31} · makes List$Int
                  let _t33 = con Cons 2 _t32  ; Δ{_t30 _t32} · moves{_t32} · makes List$Int
                  let _t34 = con Cons 1 _t33  ; Δ{_t30 _t33} · moves{_t33} · makes List$Int
                  let _t35 = closure lam$7  ; Δ{k} · makes Closure
                  let _t36 = con Nil  ; Δ{_t35 k} · makes List$Int
                  let _t37 = callclo k 10  ; Δ{k k0}
                  let _t38 = callclo k0 4  ; Δ{k0}
                  let _t39 = + _t37 _t38  ; Δ{}
                  let _t40 = call show$Int _t39  ; Δ{} · makes String
                  let k = call mk _t30 _t34  ; Δ{_t30 _t34} · makes Closure
                  let k0 = call mk _t35 _t36  ; Δ{_t35 _t36 k} · makes Closure
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t28 : String
              drop m
              let _t23 = con Nil  ; Δ{m} · makes List$Int
              let _t24 = con Cons 0 _t23  ; Δ{_t23 m} · moves{_t23} · makes List$Int
              let _t25 = con Cons 5 _t24  ; Δ{_t24 m} · moves{_t24} · makes List$Int
              let _t26 = callclo m _t25  ; Δ{_t25 m} · moves{_t25} · makes List$Closure
              let _t27 = call map$$hoflam19$own0 _t26  ; Δ{_t26} · moves{_t26} · makes List$Int
              let _t28 = call show$List$Int$own0 _t27  ; Δ{_t27} · moves{_t27} · makes String
              let _t29 = putStrLn _t28  ; Δ{_t28}
              let m = closure lam$5  ; Δ{} · makes Closure
              ret case _t29 of
            _ ->
          drop _t15
          drop _t19 : List$Int
          drop _t21 : String
          drop r : Closure
          let _t15 = closure lam$4  ; Δ{} · makes Closure
          let _t16 = con Nil  ; Δ{_t15} · makes List$Int
          let _t17 = con Cons 3 _t16  ; Δ{_t15 _t16} · moves{_t16} · makes List$Int
          let _t18 = con Cons 2 _t17  ; Δ{_t15 _t17} · moves{_t17} · makes List$Int
          let _t19 = con Cons 1 _t18  ; Δ{_t15 _t18} · moves{_t18} · makes List$Int
          let _t20 = callclo r 10  ; Δ{r}
          let _t21 = call show$Int _t20  ; Δ{} · makes String
          let _t22 = putStrLn _t21  ; Δ{_t21}
          let r = call foldr$$hoflam17$a0 _t15 _t19  ; Δ{_t15 _t19} · makes Closure
          ret case _t22 of
        _ ->
      drop _t13 : String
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
      drop y : Closure
      drop y : Closure
      drop y : Closure
      drop y : Closure
      let $aliascopy0 = rtcall axion_closure_copy z  ; Δ{} · makes Closure
      let $aliascopy1 = rtcall axion_closure_copy z  ; Δ{} · makes Closure
      let $clocopy0 = call axion_copy_List$Int ys  ; Δ{} · makes List$Int
      let $clocopy1 = rtcall axion_closure_copy z  ; Δ{$clocopy0} · makes Closure
      let $clocopy3 = call axion_copy_List$Int ys  ; Δ{} · makes List$Int
      let $clocopy4 = rtcall axion_closure_copy z  ; Δ{$clocopy3} · makes Closure
      let _t0 = call hoflam10 y  ; Δ{y ys}
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call hoflam12 y  ; Δ{y ys} · makes Closure
      let _t0 = call hoflam12 y  ; Δ{} · makes Closure
      let _t0 = call hoflam14 y  ; Δ{y ys}
      let _t0 = call hoflam14 y  ; Δ{}
      let _t0 = call hoflam19 y  ; Δ{y ys}
      let _t0 = call hoflam19 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = closure lam$10 y owning  ; Δ{y ys} · moves{y} · makes Closure
      let _t0 = closure lam$10 y owning  ; Δ{} · makes Closure
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflam12$a0 ys  ; Δ{_t0} · makes List$Closure
      let _t1 = call map$$hoflam12$a0$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$Closure
      let _t1 = call map$$hoflam14 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam14$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflam19 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam19$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$max3$a0 ys  ; Δ{_t0} · makes List$Closure
      let _t1 = call map$$max3$a0$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$Closure
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = con Cons _t8 _t9  ; Δ{_t6 _t7 _t8 _t9} · moves{_t8 _t9} · makes List$Closure
      let _t11 = con Cons _t7 _t10  ; Δ{_t10 _t6 _t7} · moves{_t10 _t7} · makes List$Closure
      let _t12 = call map$$hoflam14$own0 halves  ; Δ{halves} · moves{halves} · makes List$Int
      let _t13 = call show$List$Int$own0 _t12  ; Δ{_t12} · moves{_t12} · makes String
      let _t14 = putStrLn _t13  ; Δ{_t13}
      let _t6 = closure lam$1 owning  ; Δ{} · makes Closure
      let _t7 = closure lam$2 owning  ; Δ{_t6} · makes Closure
      let _t8 = closure lam$3 owning  ; Δ{_t6 _t7} · makes Closure
      let _t9 = con Nil  ; Δ{_t6 _t7 _t8} · makes List$Closure
      let halves = call map$$hoflam12$a0$own0 ops  ; Δ{ops} · moves{ops} · makes List$Closure
      let ops = con Cons _t6 _t11  ; Δ{_t11 _t6} · moves{_t11 _t6} · makes List$Closure
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t14 of
      ret closure lam$0 y $clocopy0 $clocopy1 owning  ; Δ{$clocopy0 $clocopy1} · moves{$clocopy0 $clocopy1} · makes Closure
      ret closure lam$9 y $clocopy3 $clocopy4 owning  ; Δ{$clocopy3 $clocopy4} · moves{$clocopy3 $clocopy4} · makes Closure
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Closure
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Closure
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Closure
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Closure
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Closure
      ret con Nil  ; Δ{} · makes List$Closure
      ret con Nil  ; Δ{} · makes List$Closure
      ret con Nil  ; Δ{} · makes List$Closure
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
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
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_closure_drop _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret a  ; Δ{}
    ret b  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Closure _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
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
  drop $capcopy0
  drop _c0 : Closure
  drop _c1 : List$Int
  drop _c1 : List$Int
  drop _c2 : Closure
  drop _c2 : Closure
  drop _t0 : Closure
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t4 : String
  else
  else
  else
  else
  else
  let $capcopy0 = rtcall axion_closure_copy z  ; Δ{} · makes Closure
  let $clocopy2 = rtcall axion_closure_copy f  ; Δ{} · makes Closure
  let _c0 = loadraw _p+24  ; Δ{}
  let _c1 = loadraw _p+32  ; Δ{}
  let _c1 = loadraw _p+32  ; Δ{}
  let _c2 = loadraw _p+40  ; Δ{}
  let _c2 = loadraw _p+40  ; Δ{}
  let _d1000000 = call hoflam17 y _t0 eta$8  ; Δ{_t0}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = > a b  ; Δ{}
  let _t0 = call foldr$$hoflam17$a0 $capcopy0 ys  ; Δ{$capcopy0} · makes Closure
  let _t0 = call length ys  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = callclo acc y  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = + y _t0  ; Δ{}
  let _t1 = con Cons 20 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = callclo z v  ; Δ{}
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = call map$$hoflam10$own0 hs  ; Δ{hs} · moves{hs} · makes List$Int
  let _t4 = call show$List$Int$own0 _t3  ; Δ{_t3} · moves{_t3} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4}
  let hs = call map$$max3$a0$own0 _t2  ; Δ{_t2} · moves{_t2} · makes List$Closure
  ret * a b  ; Δ{}
  ret * y 2  ; Δ{}
  ret * y 2  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret + a b  ; Δ{}
  ret + x _t0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret call map$$max3$a0$own0 eta$4  ; Δ{} · makes List$Closure
  ret call max3 eta$1 eta$2  ; Δ{}
  ret call max3 y eta$10  ; Δ{}
  ret callclo f 10 eta$6  ; Δ{}
  ret callclo g 3  ; Δ{}
  ret callclo h 1  ; Δ{}
  ret callclo h 5  ; Δ{}
  ret case _t5 of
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
  ret closure lam$8 $clocopy2 owning  ; Δ{$clocopy2} · moves{$clocopy2} · makes Closure
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret y  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Closure _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_clo$lam$0 _p  =
axion_drop_clo$lam$1 _p  =
axion_drop_clo$lam$10 _p  =
axion_drop_clo$lam$2 _p  =
axion_drop_clo$lam$3 _p  =
axion_drop_clo$lam$8 _p  =
axion_drop_clo$lam$9 _p  =
foldr$$hoflam17$a0 z xs  =
hoflam10 h  =
hoflam12 f  =
hoflam14 g  =
hoflam17 x acc y  =
hoflam19 h  =
lam$0 [env y ys z]v  =
lam$1 [env ]a b  =
lam$10 [env y]eta$10  =
lam$2 [env ]a b  =
lam$3 [env ]eta$1 eta$2  =
lam$4 [env ]y  =
lam$5 [env ]eta$4  =
lam$6 [env ]y  =
lam$7 [env ]y  =
lam$8 [env f]eta$6  =
lam$9 [env y ys z]eta$8  =
length xs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$hoflam12$a0 xs  =
map$$hoflam12$a0$own0 xs  =
map$$hoflam14 xs  =
map$$hoflam14$own0 xs  =
map$$hoflam19 xs  =
map$$hoflam19$own0 xs  =
map$$max3$a0 xs  =
map$$max3$a0$own0 xs  =
max3 a b  =
mk z xs  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =

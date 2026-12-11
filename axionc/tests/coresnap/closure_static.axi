












































                              drop _t45 : String
                              let _d1000000 = putStrLn _t45  ; Δ{_t45}
                              let _t44 = call down 100000  ; Δ{}
                              let _t45 = call show$Int _t44  ; Δ{} · makes String
                              ret _d1000000  ; Δ{}
                            _ ->
                          drop _t42 : String
                          drop g : Closure
                          let _t40 = 1  ; Δ{}
                          let _t41 = callclo g 41  ; Δ{g}
                          let _t42 = call show$Int _t41  ; Δ{} · makes String
                          let _t43 = putStrLn _t42  ; Δ{_t42}
                          let g = call pick _t40  ; Δ{} · makes Closure
                          ret case _t43 of
                        _ ->
                      drop _t38 : String
                      let _t30 = closure lam$5 owning  ; Δ{} · makes Closure
                      let _t31 = closure lam$6 owning  ; Δ{_t30} · makes Closure
                      let _t32 = closure lam$7 owning  ; Δ{_t30 _t31} · makes Closure
                      let _t33 = con Nil  ; Δ{_t30 _t31 _t32} · makes List$Closure
                      let _t34 = con Cons _t32 _t33  ; Δ{_t30 _t31 _t32 _t33} · moves{_t32 _t33} · makes List$Closure
                      let _t35 = con Cons _t31 _t34  ; Δ{_t30 _t31 _t34} · moves{_t31 _t34} · makes List$Closure
                      let _t36 = con Cons _t30 _t35  ; Δ{_t30 _t35} · moves{_t30 _t35} · makes List$Closure
                      let _t37 = call callAll$own0 _t36 10  ; Δ{_t36} · moves{_t36}
                      let _t38 = call show$Int _t37  ; Δ{} · makes String
                      let _t39 = putStrLn _t38  ; Δ{_t38}
                      ret case _t39 of
                    _ ->
                  drop _t28 : String
                  let _t25 = closure lam$4 owning  ; Δ{} · makes Closure
                  let _t26 = con Just _t25  ; Δ{_t25} · moves{_t25} · makes Maybe$Closure
                  let _t27 = call callMaybe$own0 _t26 9  ; Δ{_t26} · moves{_t26}
                  let _t28 = call show$Int _t27  ; Δ{} · makes String
                  let _t29 = putStrLn _t28  ; Δ{_t28}
                  ret case _t29 of
                _ ->
              drop _t23 : String
              let _t22 = call useBoth$$dbl  ; Δ{}
              let _t23 = call show$Int _t22  ; Δ{} · makes String
              let _t24 = putStrLn _t23  ; Δ{_t23}
              ret case _t24 of
            _ ->
          drop _t14 : Closure
          drop _t17 : Closure
          drop _t20 : String
          let _t13 = 1  ; Δ{}
          let _t14 = call pick _t13  ; Δ{} · makes Closure
          let _t15 = callclo _t14 1  ; Δ{_t14}
          let _t16 = 0  ; Δ{}
          let _t17 = call pick _t16  ; Δ{} · makes Closure
          let _t18 = callclo _t17 5  ; Δ{_t17}
          let _t19 = + _t15 _t18  ; Δ{}
          let _t20 = call show$Int _t19  ; Δ{} · makes String
          let _t21 = putStrLn _t20  ; Δ{_t20}
          ret case _t21 of
        _ ->
      drop _t0 : tuple2$Closure$Closure
      drop _t11 : String
      drop f
      drop f : Closure
      drop f : Closure
      drop fs
      drop fs : List$Closure
      drop k : Closure
      drop m
      drop m : Maybe$Closure
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _d1000000 = + _t1 _t2  ; Δ{_t0}
      let _d1000000 = callclo f x  ; Δ{f}
      let _d1000000 = callclo k n  ; Δ{k}
      let _t0 = call inc y  ; Δ{y ys}
      let _t0 = call inc y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = callclo f x  ; Δ{f r}
      let _t0 = callclo f x  ; Δ{}
      let _t1 = call callAll r x  ; Δ{}
      let _t1 = call callAll$own0 r x  ; Δ{r} · moves{r}
      let _t1 = call map$$inc ys  ; Δ{} · makes List$Int
      let _t1 = call map$$inc$own0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
      let _t1 = callclo g 1  ; Δ{_t0}
      let _t10 = call apply$own0 _t9 21  ; Δ{_t9} · moves{_t9}
      let _t11 = call show$Int _t10  ; Δ{} · makes String
      let _t12 = putStrLn _t11  ; Δ{_t11}
      let _t2 = callclo h 2  ; Δ{_t0}
      let _t8 = closure lam$3 owning  ; Δ{} · makes Closure
      let _t9 = con F _t8  ; Δ{_t8} · moves{_t8} · makes F
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret callclo f x  ; Δ{}
      ret callclo k n  ; Δ{}
      ret case _t12 of
      ret con Cons _t0 _t1  ; Δ{_t1 y} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
    (g, h) ->
    Cons f r ->
    Cons f r ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    F k ->
    F k ->
    Just f ->
    Just f ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
    let _dd2 = rtcall axion_closure_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = closure lam$2 owning  ; Δ{} · makes Closure
    let _t2 = con F _t1  ; Δ{_t1} · moves{_t1} · makes F
    let _t3 = - n 1  ; Δ{_t2}
    let _t4 = call apply$own0 _t2 _t3  ; Δ{_t2} · moves{_t2}
    ret + 1 _t4  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Closure _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret closure lam$0 owning  ; Δ{} · makes Closure
    ret closure lam$1 owning  ; Δ{} · makes Closure
   --> axionc/tests/fixtures/closure_static.axi:35:16
   |
   |                ^ this is `foldr` with a function of the element and the rest's result
  ; Δ{_t0}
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
  = help: `foldr (\f r -> …) … fs` reads (or consumes) the list the same way, natively too
  drop _t6 : String
  else
  else
  else
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_closure_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call both$$dbl  ; Δ{} · makes tuple2$Closure$Closure
  let _t0 = closure lam$8 owning  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = closure lam$9 owning  ; Δ{_t0} · makes Closure
  let _t1 = con Cons 3 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = call map$$inc$own0 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = call sum$own0 _t4  ; Δ{_t4} · moves{_t4}
  let _t6 = call show$Int _t5  ; Δ{} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6}
  ret * x 2  ; Δ{}
  ret + x 1  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call dbl eta$13  ; Δ{}
  ret call dbl eta$17  ; Δ{}
  ret call dbl eta$19  ; Δ{}
  ret call dbl eta$3  ; Δ{}
  ret call dbl eta$7  ; Δ{}
  ret call down eta$5  ; Δ{}
  ret call inc eta$1  ; Δ{}
  ret call inc eta$11  ; Δ{}
  ret call inc eta$15  ; Δ{}
  ret call inc eta$9  ; Δ{}
  ret case _t0 of
  ret case _t7 of
  ret case f of
  ret case f of
  ret case fs of
  ret case fs of
  ret case m of
  ret case m of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _t0 then
  ret if b then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
35 | callAll fs x = case fs of
apply f n  =
apply$own0 f n  =
axion_drop_Array _p  =
axion_drop_F _p  =
axion_drop_List _p  =
axion_drop_List$Closure _p  =
axion_drop_List$Int _p  =
axion_drop_Maybe$Closure _p  =
axion_drop_clo$lam$0 _p  =
axion_drop_clo$lam$1 _p  =
axion_drop_clo$lam$2 _p  =
axion_drop_clo$lam$3 _p  =
axion_drop_clo$lam$4 _p  =
axion_drop_clo$lam$5 _p  =
axion_drop_clo$lam$6 _p  =
axion_drop_clo$lam$7 _p  =
axion_drop_clo$lam$8 _p  =
axion_drop_clo$lam$9 _p  =
axion_drop_tuple2$Closure$Closure _p  =
both$$dbl  =
callAll fs x  =
callAll$own0 fs x  =
callMaybe m x  =
callMaybe$own0 m x  =
dbl x  =
down n  =
hint[AX0927]: `callAll` walks its list as the prelude's `foldr` does
inc x  =
lam$0 [env ]eta$1  =
lam$1 [env ]eta$3  =
lam$2 [env ]eta$5  =
lam$3 [env ]eta$7  =
lam$4 [env ]eta$9  =
lam$5 [env ]eta$11  =
lam$6 [env ]eta$13  =
lam$7 [env ]eta$15  =
lam$8 [env ]eta$17  =
lam$9 [env ]eta$19  =
main  =
map$$inc xs  =
map$$inc$own0 xs  =
pick b  =
show$Int x  =
sum xs  =
sum$own0 xs  =
useBoth$$dbl  =

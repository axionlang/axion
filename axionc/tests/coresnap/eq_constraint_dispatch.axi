













































                                                  drop _t79 : String
                                                  let _d1000000 = putStrLn _t79  ; Δ{_t79}
                                                  let _t74 = con Nil  ; Δ{} · makes List$Int
                                                  let _t75 = con Cons 3 _t74  ; Δ{_t74} · moves{_t74} · makes List$Int
                                                  let _t76 = con Cons 2 _t75  ; Δ{_t75} · moves{_t75} · makes List$Int
                                                  let _t77 = con Cons 1 _t76  ; Δ{_t76} · moves{_t76} · makes List$Int
                                                  let _t78 = call delL$Int 1 _t77  ; Δ{_t77} · moves{_t77} · makes List$Int
                                                  let _t79 = call show$List$Int$own0 _t78  ; Δ{_t78} · moves{_t78} · makes String
                                                  ret _d1000000  ; Δ{}
                                                _ ->
                                              drop _t72 : String
                                              let _t67 = con Nil  ; Δ{} · makes List$Int
                                              let _t68 = con Cons 3 _t67  ; Δ{_t67} · moves{_t67} · makes List$Int
                                              let _t69 = con Cons 2 _t68  ; Δ{_t68} · moves{_t68} · makes List$Int
                                              let _t70 = con Cons 1 _t69  ; Δ{_t69} · moves{_t69} · makes List$Int
                                              let _t71 = call delE$Int 3 _t70  ; Δ{_t70} · moves{_t70} · makes List$Int
                                              let _t72 = call show$List$Int$own0 _t71  ; Δ{_t71} · moves{_t71} · makes String
                                              let _t73 = putStrLn _t72  ; Δ{_t72}
                                              ret case _t73 of
                                            _ ->
                                          drop _t59
                                          drop _t65 : String
                                          let _t59 = closure lam$0  ; Δ{} · makes Closure
                                          let _t60 = con Nil  ; Δ{_t59} · makes List$Int
                                          let _t61 = con Cons 3 _t60  ; Δ{_t59 _t60} · moves{_t60} · makes List$Int
                                          let _t62 = con Cons 2 _t61  ; Δ{_t59 _t61} · moves{_t61} · makes List$Int
                                          let _t63 = con Cons 1 _t62  ; Δ{_t59 _t62} · moves{_t62} · makes List$Int
                                          let _t64 = call delBy$Int _t59 2 _t63  ; Δ{_t59 _t63} · moves{_t63} · makes List$Int
                                          let _t65 = call show$List$Int$own0 _t64  ; Δ{_t64} · moves{_t64} · makes String
                                          let _t66 = putStrLn _t65  ; Δ{_t65}
                                          ret case _t66 of
                                        _ ->
                                      drop _t57 : String
                                      let _t52 = con Nil  ; Δ{} · makes List$Int
                                      let _t53 = con Cons 3 _t52  ; Δ{_t52} · moves{_t52} · makes List$Int
                                      let _t54 = con Cons 2 _t53  ; Δ{_t53} · moves{_t53} · makes List$Int
                                      let _t55 = con Cons 1 _t54  ; Δ{_t54} · moves{_t54} · makes List$Int
                                      let _t56 = call firstOut$Int 3 _t55  ; Δ{_t55} · moves{_t55} · makes List$Int
                                      let _t57 = call show$List$Int$own0 _t56  ; Δ{_t56} · moves{_t56} · makes String
                                      let _t58 = putStrLn _t57  ; Δ{_t57}
                                      ret case _t58 of
                                    _ ->
                                  drop _t48 : Integer
                                  drop _t49 : Integer
                                  drop _t50 : String
                                  let _t48 = rtcall axion_bignum_from_i64 21  ; Δ{} · makes Integer
                                  let _t49 = call dbl$Integer _t48  ; Δ{_t48} · makes Integer
                                  let _t50 = call show$Integer _t49  ; Δ{_t49} · makes String
                                  let _t51 = putStrLn _t50  ; Δ{_t50}
                                  ret case _t51 of
                                _ ->
                              drop _t46 : String
                              let _t36 = con P 1 0  ; Δ{} · makes P
                              let _t37 = con P 1 5  ; Δ{_t36} · makes P
                              let _t38 = con P 2 5  ; Δ{_t36 _t37} · makes P
                              let _t39 = con P 1 9  ; Δ{_t36 _t37 _t38} · makes P
                              let _t40 = con Nil  ; Δ{_t36 _t37 _t38 _t39} · makes List$P
                              let _t41 = con Cons _t39 _t40  ; Δ{_t36 _t37 _t38 _t39 _t40} · moves{_t39 _t40} · makes List$P
                              let _t42 = con Cons _t38 _t41  ; Δ{_t36 _t37 _t38 _t41} · moves{_t38 _t41} · makes List$P
                              let _t43 = con Cons _t37 _t42  ; Δ{_t36 _t37 _t42} · moves{_t37 _t42} · makes List$P
                              let _t44 = call count$P$own0_1 _t36 _t43  ; Δ{_t36 _t43} · moves{_t36 _t43}
                              let _t45 = - _t44 1  ; Δ{}
                              let _t46 = call show$Int _t45  ; Δ{} · makes String
                              let _t47 = putStrLn _t46  ; Δ{_t46}
                              ret case _t47 of
                            _ ->
                          drop _t30 : Integer
                          drop _t31 : Integer
                          drop _t34 : String
                          let _t30 = rtcall axion_bignum_from_i64 7  ; Δ{} · makes Integer
                          let _t31 = rtcall axion_bignum_from_i64 7  ; Δ{_t30} · makes Integer
                          let _t32 = call same$Integer _t30 _t31  ; Δ{_t30 _t31}
                          let _t33 = call b2i _t32  ; Δ{}
                          let _t34 = call show$Int _t33  ; Δ{} · makes String
                          let _t35 = putStrLn _t34  ; Δ{_t34}
                          ret case _t35 of
                        _ ->
                      drop _t28 : String
                      let _t26 = call same$String "ab" "ac"  ; Δ{}
                      let _t27 = call b2i _t26  ; Δ{}
                      let _t28 = call show$Int _t27  ; Δ{} · makes String
                      let _t29 = putStrLn _t28  ; Δ{_t28}
                      ret case _t29 of
                    _ ->
                  drop _t24 : String
                  let _t22 = call same$Float 2.5f 2.5f  ; Δ{}
                  let _t23 = call b2i _t22  ; Δ{}
                  let _t24 = call show$Int _t23  ; Δ{} · makes String
                  let _t25 = putStrLn _t24  ; Δ{_t24}
                  ret case _t25 of
                _ ->
              drop _t20 : String
              let _t18 = call same$Int 4 4  ; Δ{}
              let _t19 = call b2i _t18  ; Δ{}
              let _t20 = call show$Int _t19  ; Δ{} · makes String
              let _t21 = putStrLn _t20  ; Δ{_t20}
              ret case _t21 of
            _ ->
          drop _t16 : String
          drop a : P
          drop a : P
          drop b : P
          drop b : P
          let _t12 = con P 1 2  ; Δ{} · makes P
          let _t13 = con P 2 2  ; Δ{_t12} · makes P
          let _t14 = call same$P$own0_1 _t12 _t13  ; Δ{_t12 _t13} · moves{_t12 _t13}
          let _t15 = call b2i _t14  ; Δ{}
          let _t16 = call show$Int _t15  ; Δ{} · makes String
          let _t17 = putStrLn _t16  ; Δ{_t16}
          ret == x y  ; Δ{}
          ret == x y  ; Δ{}
          ret == x y  ; Δ{}
          ret == x y  ; Δ{}
          ret case _t17 of
        P y _ ->
        P y _ ->
        P y _ ->
        P y _ ->
        _ ->
        let _t1 = call delBy$$hoflamc2 x rest  ; Δ{rest y} · moves{rest} · makes List
        let _t1 = call delBy$$hoflamc2$Int x rest  ; Δ{rest y} · moves{rest} · makes List$Int
        let _t1 = call delBy$Int f x rest  ; Δ{rest} · moves{rest} · makes List$Int
        ret 0  ; Δ{rest}
        ret 0  ; Δ{rest}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{rest}
        ret 1  ; Δ{rest}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y}
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y}
        ret con Cons y _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
        ret rest  ; Δ{rest y} · moves{rest}
        ret rest  ; Δ{rest y} · moves{rest}
        ret rest  ; Δ{rest} · moves{rest}
      drop _t10 : String
      drop x : P
      drop x : P
      drop xs
      drop xs
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys : List$Int
      drop ys : List$P
      drop ys : List$P
      else
      else
      else
      else
      else
      else
      else
      else
      let _t0 = == x y  ; Δ{}
      let _t0 = call eq$P x y  ; Δ{}
      let _t0 = call eq$P x y  ; Δ{}
      let _t0 = call eq$P$own1 x y  ; Δ{rest y} · moves{y}
      let _t0 = call eq$P$own1 x y  ; Δ{rest y} · moves{y}
      let _t0 = call hoflamc2 x y  ; Δ{rest y}
      let _t0 = call hoflamc2$Int x y  ; Δ{rest y}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = callclo f x y  ; Δ{rest y} · moves{y}
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = if _t0 then
      let _t1 = if _t0 then
      let _t1 = if _t0 then
      let _t1 = if _t0 then
      let _t1 = if _t0 then
      let _t10 = call show$Int _t9  ; Δ{} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10}
      let _t2 = call count x rest  ; Δ{}
      let _t2 = call count$P x rest  ; Δ{}
      let _t2 = call count$P$own0 x rest  ; Δ{}
      let _t2 = call count$P$own0_1 x rest  ; Δ{rest} · moves{rest}
      let _t2 = call count$P$own1 x rest  ; Δ{rest} · moves{rest}
      let _t6 = con P 1 2  ; Δ{} · makes P
      let _t7 = con P 1 3  ; Δ{_t6} · makes P
      let _t8 = call same$P$own0_1 _t6 _t7  ; Δ{_t6 _t7} · moves{_t6 _t7}
      let _t9 = call b2i _t8  ; Δ{}
      ret + _t1 _t2  ; Δ{}
      ret + _t1 _t2  ; Δ{}
      ret + _t1 _t2  ; Δ{}
      ret + _t1 _t2  ; Δ{}
      ret + _t1 _t2  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t11 of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret rest  ; Δ{rest y} · moves{rest}
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
    Cons y rest ->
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
    P x _ ->
    P x _ ->
    P x _ ->
    P x _ ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call dropOne$Int x ys  ; Δ{} · makes List$Int
    ret ys  ; Δ{}
   --> axionc/tests/fixtures/eq_constraint_dispatch.axi:27:14
   |
   |              ^ this is `foldr` with a function of the element and the rest's result
  ; Δ{a}
  ; Δ{a}
  ; Δ{rest y}
  ; Δ{rest y}
  ; Δ{rest}
  ; Δ{rest}
  ; Δ{rest}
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
  = help: `foldr (\y r -> …) … ys` reads (or consumes) the list the same way, natively too
  drop _t0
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
  else
  let _d1000000 = call delBy$Int _t0 x ys  ; Δ{_t0} · makes List$Int
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == x x  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = closure lam$1  ; Δ{} · makes Closure
  let _t0 = con P 1 2  ; Δ{} · makes P
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = con P 1 3  ; Δ{_t0} · makes P
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = call eq$P$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = call b2i _t2  ; Δ{}
  let _t4 = call show$Int _t3  ; Δ{} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4}
  ret + x x  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret == p q  ; Δ{}
  ret == p q  ; Δ{}
  ret == x y  ; Δ{}
  ret == x y  ; Δ{}
  ret == x y  ; Δ{}
  ret ==. x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call delBy$$hoflamc2 x ys  ; Δ{} · makes List
  ret call delBy$$hoflamc2$Int x ys  ; Δ{} · makes List$Int
  ret call eq$Int eta$1 eta$2  ; Δ{}
  ret call eq$Int eta$4 eta$5  ; Δ{}
  ret call eq$P x y  ; Δ{}
  ret call eq$P$own0 x y  ; Δ{}
  ret call eq$P$own0_1 x y  ; Δ{}
  ret call eq$P$own1 x y  ; Δ{}
  ret case _t5 of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case xs of
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if b then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_add x x  ; Δ{} · makes Integer
  ret rtcall axion_bignum_eq x y  ; Δ{}
  ret rtcall axion_bignum_to_string x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
27 | count x ys = case ys of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
b2i b  =
count x ys  =
count$P x ys  =
count$P$own0 x ys  =
count$P$own0_1 x ys  =
count$P$own1 x ys  =
dbl x  =
dbl$Integer x  =
delBy$$hoflamc2 x ys  =
delBy$$hoflamc2$Int x ys  =
delBy$Int f x ys  =
delE$Int x ys  =
delL x ys  =
delL$Int x ys  =
dropOne$Int x ys  =
eq$Int x y  =
eq$P a b  =
eq$P$own0 a b  =
eq$P$own0_1 a b  =
eq$P$own1 a b  =
firstOut$Int x ys  =
hint[AX0927]: `count` walks its list as the prelude's `foldr` does
hoflamc2 p q  =
hoflamc2$Int p q  =
lam$0 [env ]eta$1 eta$2  =
lam$1 [env ]eta$4 eta$5  =
main  =
same x y  =
same$Float x y  =
same$Int x y  =
same$Integer x y  =
same$P x y  =
same$P$own0 x y  =
same$P$own0_1 x y  =
same$P$own1 x y  =
same$String x y  =
show$Int x  =
show$Integer x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =

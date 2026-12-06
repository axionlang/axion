














                                                  drop _t71 : String
                                                  let _d1000000 = putStrLn _t71  ; Δ{_t71}
                                                  let _t70 = call doubling 62  ; Δ{}
                                                  let _t71 = showInt _t70  ; Δ{} · makes String
                                                  ret _d1000000  ; Δ{}
                                                _ ->
                                              drop _t68 : String
                                              let _t65 = call pick 1  ; Δ{}
                                              let _t66 = call pick 0  ; Δ{}
                                              let _t67 = + _t65 _t66  ; Δ{}
                                              let _t68 = showInt _t67  ; Δ{} · makes String
                                              let _t69 = putStrLn _t68  ; Δ{_t68}
                                              ret case _t69 of
                                            _ ->
                                          drop _t63 : String
                                          drop g
                                          let _t55 = call say 22  ; Δ{}
                                          let _t56 = call say 23  ; Δ{g}
                                          let _t57 = call say 24  ; Δ{g}
                                          let _t58 = callclo g _t56 _t57  ; Δ{g}
                                          let _t59 = call say 25  ; Δ{g}
                                          let _t60 = call say 26  ; Δ{g}
                                          let _t61 = callclo g _t59 _t60  ; Δ{g}
                                          let _t62 = + _t58 _t61  ; Δ{}
                                          let _t63 = showInt _t62  ; Δ{} · makes String
                                          let _t64 = putStrLn _t63  ; Δ{_t63}
                                          let g = closure lam$1 _t55  ; Δ{} · makes Closure
                                          ret case _t64 of
                                        _ ->
                                      drop _t45 : tuple2$Int$Int
                                      drop _t51 : R
                                      drop _t53 : String
                                      let _t49 = call say 20  ; Δ{}
                                      let _t50 = call say 21  ; Δ{}
                                      let _t51 = record R { ra = _t49 rb = _t50}  ; Δ{} · makes R
                                      let _t52 = field rb _t51  ; Δ{_t51}
                                      let _t53 = showInt _t52  ; Δ{} · makes String
                                      let _t54 = putStrLn _t53  ; Δ{_t53}
                                      ret * a$1 b  ; Δ{}
                                      ret case _t54 of
                                    (a$1, b) ->
                                    _ ->
                                  drop _t47 : String
                                  let _t43 = call say 18  ; Δ{}
                                  let _t44 = call say 19  ; Δ{}
                                  let _t45 = tuple _t43 _t44  ; Δ{} · makes heap
                                  let _t46 = case _t45 of
                                  let _t47 = showInt _t46  ; Δ{} · makes String
                                  let _t48 = putStrLn _t47  ; Δ{_t47}
                                  ret case _t48 of
                                _ ->
                              drop _t41 : String
                              let _t37 = call say 16  ; Δ{}
                              let _t38 = call say 17  ; Δ{}
                              let _t39 = con P _t37 _t38  ; Δ{} · makes P
                              let _t40 = call sub$own0 _t39  ; Δ{_t39} · moves{_t39}
                              let _t41 = showInt _t40  ; Δ{} · makes String
                              let _t42 = putStrLn _t41  ; Δ{_t41}
                              ret case _t42 of
                            _ ->
                          drop _t32
                          drop _t35 : String
                          let _t32 = closure lam$0  ; Δ{} · makes Closure
                          let _t33 = call say 14  ; Δ{_t32}
                          let _t34 = callclo _t32 _t33  ; Δ{_t32}
                          let _t35 = showInt _t34  ; Δ{} · makes String
                          let _t36 = putStrLn _t35  ; Δ{_t35}
                          ret case _t36 of
                        _ ->
                      drop _t30 : String
                      let _t27 = call say 13  ; Δ{}
                      let _t28 = + _t27 a  ; Δ{}
                      let _t29 = + _t28 a  ; Δ{}
                      let _t30 = showInt _t29  ; Δ{} · makes String
                      let _t31 = putStrLn _t30  ; Δ{_t30}
                      let a = call say 12  ; Δ{}
                      ret call say 11  ; Δ{}
                      ret call say 99  ; Δ{}
                      ret case _t31 of
                    10 ->
                    _ ->
                    _ ->
                  drop _t25 : String
                  let _t23 = call say 10  ; Δ{}
                  let _t24 = case _t23 of
                  let _t25 = showInt _t24  ; Δ{} · makes String
                  let _t26 = putStrLn _t25  ; Δ{_t25}
                  ret case _t26 of
                _ ->
                ret call say 9  ; Δ{}
                ret call say 99  ; Δ{}
              drop _t21 : String
              else
              let _t18 = call say 8  ; Δ{}
              let _t19 = > _t18 0  ; Δ{}
              let _t20 = if _t19 then
              let _t21 = showInt _t20  ; Δ{} · makes String
              let _t22 = putStrLn _t21  ; Δ{_t21}
              ret case _t22 of
            _ ->
          drop _t16 : String
          let _t13 = call seven  ; Δ{}
          let _t14 = call seven  ; Δ{}
          let _t15 = + _t13 _t14  ; Δ{}
          let _t16 = showInt _t15  ; Δ{} · makes String
          let _t17 = putStrLn _t16  ; Δ{_t16}
          ret case _t17 of
        _ ->
      drop _t11 : String
      drop p : P
      let _t10 = - _t6 _t9  ; Δ{}
      let _t11 = showInt _t10  ; Δ{} · makes String
      let _t12 = putStrLn _t11  ; Δ{_t11}
      let _t6 = call say 4  ; Δ{}
      let _t7 = call say 5  ; Δ{}
      let _t8 = call say 6  ; Δ{}
      let _t9 = * _t7 _t8  ; Δ{}
      ret - a b  ; Δ{}
      ret - a b  ; Δ{}
      ret case _t12 of
      ret n  ; Δ{}
    P a b ->
    P a b ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call doubling$h n  ; Δ{}
    let _t1 = call say 40  ; Δ{}
    let _t2 = call pick$h x  ; Δ{}
    let _t3 = + _t1 _t2  ; Δ{}
    ret + _t1 _t1  ; Δ{}
    ret + _t3 _t2  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{_t45}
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
  drop _t0 : String
  drop _t4 : String
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = * b 2  ; Δ{}
  let _t0 = + x 40  ; Δ{}
  let _t0 = - n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = > x 0  ; Δ{}
  let _t0 = call say 1  ; Δ{}
  let _t0 = call say 15  ; Δ{}
  let _t0 = showInt n  ; Δ{} · makes String
  let _t1 = + a _t0  ; Δ{}
  let _t1 = call say 2  ; Δ{}
  let _t1 = rtcall axion_eputs _t0  ; Δ{_t0}
  let _t2 = call say 3  ; Δ{}
  let _t3 = call f3 _t0 _t1 _t2  ; Δ{}
  let _t4 = showInt _t3  ; Δ{} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4}
  ret + _t0 y  ; Δ{}
  ret - _t1 c  ; Δ{}
  ret 0  ; Δ{}
  ret call doubling _t0  ; Δ{}
  ret call f3 ev$80004 eta$1 eta$2  ; Δ{}
  ret call say 7  ; Δ{}
  ret call say _t0  ; Δ{}
  ret case _t1 of
  ret case _t5 of
  ret case p of
  ret case p of
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_tuple2$Int$Int _p  =
doubling n  =
doubling$h n  =
f3 a b c  =
lam$0 [env ]y  =
lam$1 [env ev$80004]eta$1 eta$2  =
main  =
pick x  =
pick$h x  =
say n  =
seven  =
sub p  =
sub$own0 p  =







































































                                              drop _t104 : T
                                              drop _t110 : String
                                              drop _t56 : T
                                              drop _t68 : T
                                              drop _t80 : T
                                              drop _t92 : T
                                              let _d1000000 = putStrLn _t110  ; Δ{_t103 _t110 _t55 _t67 _t79 _t91}
                                              let _t110 = call leftover 0  ; Δ{_t103 _t55 _t67 _t79 _t91} · makes String
                                              ret _d1000000  ; Δ{_t103 _t55 _t67 _t79 _t91}
                                            _ ->
                                          drop _t108 : String
                                          let _t108 = call leftover 3  ; Δ{_t103 _t55 _t67 _t79 _t91} · makes String
                                          let _t109 = putStrLn _t108  ; Δ{_t103 _t108 _t55 _t67 _t79 _t91}
                                          ret case _t109 of
                                        _ ->
                                      drop _t103 : Out skip{0}
                                      drop _t106 : String
                                      let _t100 = con Nil  ; Δ{_t55 _t67 _t79 _t91 _t97 _t99} · makes List$Int
                                      let _t101 = con Cons 3 _t100  ; Δ{_t100 _t55 _t67 _t79 _t91 _t97 _t99} · moves{_t100} · makes List$Int
                                      let _t102 = con T _t97 _t99 _t101  ; Δ{_t101 _t55 _t67 _t79 _t91 _t97 _t99} · moves{_t101 _t97 _t99} · makes T
                                      let _t103 = call step _t102 2 10  ; Δ{_t102 _t55 _t67 _t79 _t91} · moves{_t102} · makes Out
                                      let _t104 = field st _t103  ; Δ{_t103 _t55 _t67 _t79 _t91}
                                      let _t105 = call total _t104  ; Δ{_t103 _t55 _t67 _t79 _t91}
                                      let _t106 = call show$Int _t105  ; Δ{_t103 _t55 _t67 _t79 _t91} · makes String
                                      let _t107 = putStrLn _t106  ; Δ{_t103 _t106 _t55 _t67 _t79 _t91}
                                      let _t96 = con Nil  ; Δ{_t55 _t67 _t79 _t91} · makes List$Int
                                      let _t97 = con Cons 1 _t96  ; Δ{_t55 _t67 _t79 _t91 _t96} · moves{_t96} · makes List$Int
                                      let _t98 = con Nil  ; Δ{_t55 _t67 _t79 _t91 _t97} · makes List$Int
                                      let _t99 = con Cons 2 _t98  ; Δ{_t55 _t67 _t79 _t91 _t97 _t98} · moves{_t98} · makes List$Int
                                      ret case _t107 of
                                    _ ->
                                  drop _t91 : Out skip{0}
                                  drop _t94 : String
                                  let _t84 = con Nil  ; Δ{_t55 _t67 _t79} · makes List$Int
                                  let _t85 = con Cons 1 _t84  ; Δ{_t55 _t67 _t79 _t84} · moves{_t84} · makes List$Int
                                  let _t86 = con Nil  ; Δ{_t55 _t67 _t79 _t85} · makes List$Int
                                  let _t87 = con Cons 2 _t86  ; Δ{_t55 _t67 _t79 _t85 _t86} · moves{_t86} · makes List$Int
                                  let _t88 = con Nil  ; Δ{_t55 _t67 _t79 _t85 _t87} · makes List$Int
                                  let _t89 = con Cons 3 _t88  ; Δ{_t55 _t67 _t79 _t85 _t87 _t88} · moves{_t88} · makes List$Int
                                  let _t90 = con T _t85 _t87 _t89  ; Δ{_t55 _t67 _t79 _t85 _t87 _t89} · moves{_t85 _t87 _t89} · makes T
                                  let _t91 = call step _t90 1 10  ; Δ{_t55 _t67 _t79 _t90} · moves{_t90} · makes Out
                                  let _t92 = field st _t91  ; Δ{_t55 _t67 _t79 _t91}
                                  let _t93 = call total _t92  ; Δ{_t55 _t67 _t79 _t91}
                                  let _t94 = call show$Int _t93  ; Δ{_t55 _t67 _t79 _t91} · makes String
                                  let _t95 = putStrLn _t94  ; Δ{_t55 _t67 _t79 _t91 _t94}
                                  ret case _t95 of
                                _ ->
                              drop _t79 : Out skip{0}
                              drop _t82 : String
                              let _t72 = con Nil  ; Δ{_t55 _t67} · makes List$Int
                              let _t73 = con Cons 1 _t72  ; Δ{_t55 _t67 _t72} · moves{_t72} · makes List$Int
                              let _t74 = con Nil  ; Δ{_t55 _t67 _t73} · makes List$Int
                              let _t75 = con Cons 2 _t74  ; Δ{_t55 _t67 _t73 _t74} · moves{_t74} · makes List$Int
                              let _t76 = con Nil  ; Δ{_t55 _t67 _t73 _t75} · makes List$Int
                              let _t77 = con Cons 3 _t76  ; Δ{_t55 _t67 _t73 _t75 _t76} · moves{_t76} · makes List$Int
                              let _t78 = con T _t73 _t75 _t77  ; Δ{_t55 _t67 _t73 _t75 _t77} · moves{_t73 _t75 _t77} · makes T
                              let _t79 = call step _t78 0 10  ; Δ{_t55 _t67 _t78} · moves{_t78} · makes Out
                              let _t80 = field st _t79  ; Δ{_t55 _t67 _t79}
                              let _t81 = call total _t80  ; Δ{_t55 _t67 _t79}
                              let _t82 = call show$Int _t81  ; Δ{_t55 _t67 _t79} · makes String
                              let _t83 = putStrLn _t82  ; Δ{_t55 _t67 _t79 _t82}
                              ret case _t83 of
                            _ ->
                          drop _t67 : Out skip{0}
                          drop _t70 : String
                          let _t60 = con Nil  ; Δ{_t55} · makes List$Int
                          let _t61 = con Cons 1 _t60  ; Δ{_t55 _t60} · moves{_t60} · makes List$Int
                          let _t62 = con Nil  ; Δ{_t55 _t61} · makes List$Int
                          let _t63 = con Cons 2 _t62  ; Δ{_t55 _t61 _t62} · moves{_t62} · makes List$Int
                          let _t64 = con Nil  ; Δ{_t55 _t61 _t63} · makes List$Int
                          let _t65 = con Cons 3 _t64  ; Δ{_t55 _t61 _t63 _t64} · moves{_t64} · makes List$Int
                          let _t66 = con T _t61 _t63 _t65  ; Δ{_t55 _t61 _t63 _t65} · moves{_t61 _t63 _t65} · makes T
                          let _t67 = call addAll$own0 _t66 4  ; Δ{_t55 _t66} · moves{_t66} · makes Out
                          let _t68 = field st _t67  ; Δ{_t55 _t67}
                          let _t69 = call total _t68  ; Δ{_t55 _t67}
                          let _t70 = call show$Int _t69  ; Δ{_t55 _t67} · makes String
                          let _t71 = putStrLn _t70  ; Δ{_t55 _t67 _t70}
                          ret case _t71 of
                        _ ->
                      drop _t55 : Out skip{0}
                      drop _t58 : String
                      let _t47 = con Nil  ; Δ{} · makes List$Int
                      let _t48 = con Cons 1 _t47  ; Δ{_t47} · moves{_t47} · makes List$Int
                      let _t49 = con Nil  ; Δ{_t48} · makes List$Int
                      let _t50 = con Cons 5 _t49  ; Δ{_t48 _t49} · moves{_t49} · makes List$Int
                      let _t51 = con Cons 2 _t50  ; Δ{_t48 _t50} · moves{_t50} · makes List$Int
                      let _t52 = con Nil  ; Δ{_t48 _t51} · makes List$Int
                      let _t53 = con Cons 3 _t52  ; Δ{_t48 _t51 _t52} · moves{_t52} · makes List$Int
                      let _t54 = con T _t48 _t51 _t53  ; Δ{_t48 _t51 _t53} · moves{_t48 _t51 _t53} · makes T
                      let _t55 = call addAll$own0 _t54 5  ; Δ{_t54} · moves{_t54} · makes Out
                      let _t56 = field st _t55  ; Δ{_t55}
                      let _t57 = call total _t56  ; Δ{_t55}
                      let _t58 = call show$Int _t57  ; Δ{_t55} · makes String
                      let _t59 = putStrLn _t58  ; Δ{_t55 _t58}
                      ret case _t59 of
                    _ ->
                  drop _t43 : String
                  drop _t44 : List$String
                  drop _t45 : String
                  let _t40 = con Nil  ; Δ{} · makes List$String
                  let _t41 = con Cons "bc" _t40  ; Δ{_t40} · moves{_t40} · makes List$String
                  let _t42 = con Cons "a" _t41  ; Δ{_t41} · moves{_t41} · makes List$String
                  let _t43 = rtcall axion_strcat "z" "z"  ; Δ{_t42} · makes String
                  let _t44 = call pickS$own0 _t42 _t43 0  ; Δ{_t42 _t43} · moves{_t42} · makes List$String
                  let _t45 = rtcall axion_str_join "," _t44  ; Δ{_t44} · makes String
                  let _t46 = putStrLn _t45  ; Δ{_t45}
                  ret case _t46 of
                _ ->
              drop _t36 : String
              drop _t37 : List$String
              drop _t38 : String
              let _t32 = con Nil  ; Δ{} · makes List$String
              let _t33 = con Cons "d" _t32  ; Δ{_t32} · moves{_t32} · makes List$String
              let _t34 = con Cons "bc" _t33  ; Δ{_t33} · moves{_t33} · makes List$String
              let _t35 = con Cons "a" _t34  ; Δ{_t34} · moves{_t34} · makes List$String
              let _t36 = rtcall axion_strcat "z" "z"  ; Δ{_t35} · makes String
              let _t37 = call pickS$own0 _t35 _t36 1  ; Δ{_t35 _t36} · moves{_t35} · makes List$String
              let _t38 = rtcall axion_str_join "," _t37  ; Δ{_t37} · makes String
              let _t39 = putStrLn _t38  ; Δ{_t38}
              ret case _t39 of
            _ ->
          drop _t30 : String
          drop _t4 : List$Int
          drop _t4 : List$Int
          drop g : Got skip{1}
          drop g : Got skip{1}
          let _t22 = con P 1 2  ; Δ{} · makes P
          let _t23 = con P 2 3  ; Δ{_t22} · makes P
          let _t24 = con Nil  ; Δ{_t22 _t23} · makes List$P
          let _t25 = con Cons _t23 _t24  ; Δ{_t22 _t23 _t24} · moves{_t23 _t24} · makes List$P
          let _t26 = con Cons _t22 _t25  ; Δ{_t22 _t25} · moves{_t22 _t25} · makes List$P
          let _t27 = con P 2 9  ; Δ{_t26} · makes P
          let _t28 = call pickB$own0_1 _t26 _t27 2  ; Δ{_t26 _t27} · moves{_t26 _t27} · makes List$P
          let _t29 = call map$$hoflam14$own0 _t28  ; Δ{_t28} · moves{_t28} · makes List$Int
          let _t30 = call show$List$Int$own0 _t29  ; Δ{_t29} · moves{_t29} · makes String
          let _t31 = putStrLn _t30  ; Δ{_t30}
          ret "got"  ; Δ{g g2}
          ret "none"  ; Δ{g g2}
          ret case _t31 of
        Just _ ->
        Nothing ->
        _ ->
        ret call find$$hoflamcap3 _cap0 ys  ; Δ{} · makes Maybe$Int
        ret con Just y  ; Δ{} · makes Maybe$Int
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t20 : String
      drop _t5 : T skip{0 1}
      drop s : T
      drop s : T
      drop s : T skip{2}
      drop s2 : T skip{0 2}
      drop s2 : T skip{0 2}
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
      drop xs : List$P
      drop xs : List$String
      else
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call hoflam10$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call hoflam12 y  ; Δ{}
      let _t0 = call hoflam12$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call hoflam14 y  ; Δ{}
      let _t0 = call hoflam14$own0 y  ; Δ{y ys} · moves{y}
      let _t0 = call hoflamcap3 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap4 _cap0 y  ; Δ{}
      let _t0 = call hoflamcap5 _cap0 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflam12 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam12$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflam14 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam14$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflamcap4 _cap0 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflamcap5 _cap0 ys  ; Δ{} · makes List$Int
      let _t1 = call map$P f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call map$String f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t12 = con P 1 2  ; Δ{} · makes P
      let _t13 = con P 2 3  ; Δ{_t12} · makes P
      let _t14 = con Nil  ; Δ{_t12 _t13} · makes List$P
      let _t15 = con Cons _t13 _t14  ; Δ{_t12 _t13 _t14} · moves{_t13 _t14} · makes List$P
      let _t16 = con Cons _t12 _t15  ; Δ{_t12 _t15} · moves{_t12 _t15} · makes List$P
      let _t17 = con P 2 9  ; Δ{_t16} · makes P
      let _t18 = call pickB$own0_1 _t16 _t17 1  ; Δ{_t16 _t17} · moves{_t16 _t17} · makes List$P
      let _t19 = call map$$hoflam12$own0 _t18  ; Δ{_t18} · moves{_t18} · makes List$Int
      let _t2 = field ss s  ; Δ{s2 x}
      let _t2 = field ss s  ; Δ{s2 x}
      let _t20 = call show$List$Int$own0 _t19  ; Δ{_t19} · moves{_t19} · makes String
      let _t21 = putStrLn _t20  ; Δ{_t20}
      let _t3 = call map$$hoflamcap4 x _t2  ; Δ{s2 x} · makes List$Int
      let _t3 = call map$$hoflamcap4 x _t2  ; Δ{s2 x} · makes List$Int
      let _t4 = update s2 { ss = _t3}  ; Δ{_t3 s2 x} · moves{_t3} · makes heap
      let _t4 = update s2 { ss = _t3}  ; Δ{_t3 s2 x} · moves{_t3} · makes heap
      let _t5 = call added a0 s  ; Δ{} · makes T
      let _t6 = field ps s  ; Δ{_t5}
      let _t7 = con Cons a0 _t6  ; Δ{_t5 s} · makes List$Int
      let _t8 = field found g  ; Δ{g g2}
      let _t8 = update _t5 { ps = _t7}  ; Δ{_t5 _t7 s} · moves{_t7} · makes heap
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret call quiet _t4  ; Δ{_t4 s2 x} · moves{_t4} · makes Out
      ret call quiet _t4  ; Δ{_t4 s2 x} · moves{_t4} · makes Out
      ret call quiet _t8  ; Δ{_t5 _t8 s} · moves{_t8} · makes Out
      ret call quiet s  ; Δ{} · makes Out
      ret call quiet s2  ; Δ{s2} · moves{s2} · makes Out
      ret call quiet s2  ; Δ{s2} · moves{s2} · makes Out
      ret case _t21 of
      ret case _t8 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret if _t0 then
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
    Just x ->
    Just x ->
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
    Nothing ->
    Nothing ->
    _ ->
    _ ->
    drop p : P
    drop p : P
    drop p2 : P
    drop p2 : P
    drop p2 : String
    drop pend : List$Int
    drop q : P
    drop q : P
    drop q : String
    drop s : T skip{0 2}
    else
    let _d1000001 = p  ; Δ{}
    let _d1000001 = p  ; Δ{}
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
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nothing  ; Δ{} · makes Maybe$Int
    let _t1 = field ss s  ; Δ{}
    let _t2 = call map$$hoflamcap5 a0 _t1  ; Δ{} · makes List$Int
    let _t2 = con Just n  ; Δ{} · makes Maybe$Int
    let _t3 = con Nil  ; Δ{_t2} · makes List$Int
    let _t3 = update s { ss = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
    let _t4 = == o 1  ; Δ{}
    let _t4 = con Cons n _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000001  ; Δ{}
    ret _d1000001  ; Δ{}
    ret call axion_copy_P p  ; Δ{} · makes P
    ret call axion_copy_P p  ; Δ{} · makes P
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call quiet _t3  ; Δ{_t3 s} · moves{_t3} · makes Out
    ret con Got _t1 pend  ; Δ{_t1} · moves{_t1} · makes Got
    ret con Got _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes Got
    ret con P 1 70  ; Δ{} · makes P
    ret con P 1 70  ; Δ{} · makes P
    ret con P 1 70  ; Δ{} · makes P
    ret con P 1 70  ; Δ{} · makes P
    ret if _t4 then
    ret p2  ; Δ{}
    ret p2  ; Δ{}
    ret p2  ; Δ{}
    ret q  ; Δ{}
    ret q  ; Δ{}
    ret q  ; Δ{}
    ret rtcall axion_strcat "x" "y"  ; Δ{} · makes String
    ret rtcall axion_strcat "x" "y"  ; Δ{} · makes String
    ret rtcall axion_strcat p ""  ; Δ{} · makes String
    ret rtcall axion_strcat p ""  ; Δ{} · makes String
  ; Δ{_t1 s2}
  ; Δ{_t1 s2}
  ; Δ{_t103 _t55 _t67 _t79 _t91}
  ; Δ{_t103 _t55 _t67 _t79 _t91}
  ; Δ{_t55 _t67 _t79 _t91}
  ; Δ{_t55 _t67 _t79}
  ; Δ{_t55 _t67}
  ; Δ{_t55}
  ; Δ{g g2}
  ; Δ{g g2}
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
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1
  drop _t1
  drop _t1
  drop _t1
  drop _t1
  drop _t1
  drop _t1 : String
  drop _t1 : String
  drop _t10 : String
  drop _t2 : String
  drop _t2 : String
  drop _t6 : String
  drop eta$1 : P
  drop eta$11 : P
  drop eta$6 : P
  drop g2 : Got skip{1}
  drop p : P
  drop p : P
  drop p2 : P
  drop p2 : P
  drop p2 : P
  drop p2 : P
  drop p2 : P skip{0}
  drop p2 : P skip{0}
  drop p2 : P skip{0}
  drop p2 : P skip{0}
  drop p2 : String
  drop p2 : String
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$P x  ; Δ{} · makes List$P
  let $aliascopy0 = x  ; Δ{}
  let $aliascopy1 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy1 = x  ; Δ{}
  let $capcopy0 = call axion_copy_P p2  ; Δ{} · makes P
  let $capcopy1 = call axion_copy_P p2  ; Δ{} · makes P
  let $capcopy2 = rtcall axion_strcat p2 ""  ; Δ{} · makes String
  let $embedfield0 = field objs s  ; Δ{}
  let $updfield1 = field ss s  ; Δ{_t1}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1} · makes List$Int
  let $updfield2 = field ps s  ; Δ{$updfield1c0 _t1}
  let $updfield2c1 = call axion_copy_List$Int $updfield2  ; Δ{$updfield1c0 _t1} · makes List$Int
  let _d1000000 = call map$P _t0 _t1  ; Δ{_t0 _t1 p2} · moves{_t1} · makes List$P
  let _d1000000 = call map$P _t0 _t1  ; Δ{_t0 _t1 p2} · moves{_t1} · makes List$P
  let _d1000000 = call map$P _t0 _t1  ; Δ{_t0 _t1 p2} · moves{_t1} · makes List$P
  let _d1000000 = call map$P _t0 _t1  ; Δ{_t0 _t1 p2} · moves{_t1} · makes List$P
  let _d1000000 = call map$P _t1 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$P
  let _d1000000 = call map$P _t1 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$P
  let _d1000000 = call map$P _t1 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$P
  let _d1000000 = call map$P _t1 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$P
  let _d1000000 = call map$String _t1 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
  let _d1000000 = call map$String _t1 _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$String
  let _d1000000 = field pb eta$1  ; Δ{}
  let _d1000000 = field pb eta$11  ; Δ{}
  let _d1000000 = field pb eta$6  ; Δ{}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_Maybe$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_T _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd1  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == o 0  ; Δ{}
  let _t0 = == o 1  ; Δ{}
  let _t0 = == o 1  ; Δ{}
  let _t0 = == o 1  ; Δ{}
  let _t0 = == o 1  ; Δ{}
  let _t0 = == o 1  ; Δ{}
  let _t0 = == o 1  ; Δ{}
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = closure lam$0 o p2  ; Δ{p2} · makes Closure
  let _t0 = closure lam$0 o p2  ; Δ{p2} · makes Closure
  let _t0 = closure lam$0 o p2  ; Δ{p2} · makes Closure
  let _t0 = closure lam$0 o p2  ; Δ{p2} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con P 1 2  ; Δ{} · makes P
  let _t0 = field objs t  ; Δ{}
  let _t0 = field pa q  ; Δ{}
  let _t0 = field pa q  ; Δ{}
  let _t0 = field ss s  ; Δ{s2}
  let _t0 = field ss s  ; Δ{s2}
  let _t0 = rtcall axion_str_len q  ; Δ{}
  let _t1 = == _t0 1  ; Δ{}
  let _t1 = == _t0 o  ; Δ{}
  let _t1 = == _t0 o  ; Δ{}
  let _t1 = call copy~$List$P qs  ; Δ{_t0 p2} · makes List$P
  let _t1 = call copy~$List$P qs  ; Δ{_t0 p2} · makes List$P
  let _t1 = call copy~$List$P$own0 qs  ; Δ{_t0 p2} · makes List$P
  let _t1 = call copy~$List$P$own0 qs  ; Δ{_t0 p2} · makes List$P
  let _t1 = call find$$hoflamcap3 a0 _t0  ; Δ{s2} · makes Maybe$Int
  let _t1 = call find$$hoflamcap3 a0 _t0  ; Δ{s2} · makes Maybe$Int
  let _t1 = call sum _t0  ; Δ{}
  let _t1 = closure lam$1 o p2  ; Δ{} · makes Closure
  let _t1 = closure lam$1 o p2  ; Δ{} · makes Closure
  let _t1 = closure lam$1 o p2  ; Δ{} · makes Closure
  let _t1 = closure lam$1 o p2  ; Δ{} · makes Closure
  let _t1 = closure lam$2 p2  ; Δ{} · makes Closure
  let _t1 = closure lam$2 p2  ; Δ{} · makes Closure
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons o _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con P 2 3  ; Δ{_t0} · makes P
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = call show$List$Int$own0 _t9  ; Δ{_t9} · moves{_t9} · makes String
  let _t11 = putStrLn _t10  ; Δ{_t10}
  let _t2 = call copy~$List$P qs  ; Δ{_t1} · makes List$P
  let _t2 = call copy~$List$P qs  ; Δ{_t1} · makes List$P
  let _t2 = call copy~$List$P$own0 qs  ; Δ{_t1} · makes List$P
  let _t2 = call copy~$List$P$own0 qs  ; Δ{_t1} · makes List$P
  let _t2 = call copy~$List$String qs  ; Δ{_t1} · makes List$String
  let _t2 = call copy~$List$String$own0 qs  ; Δ{_t1} · makes List$String
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con P 1 4  ; Δ{_t0 _t1} · makes P
  let _t2 = field ss t  ; Δ{}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = call sum _t2  ; Δ{}
  let _t3 = con Nil  ; Δ{_t0 _t1 _t2} · makes List$P
  let _t3 = field left g  ; Δ{g}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t1 _t2 _t3} · moves{_t2 _t3} · makes List$P
  let _t4 = field left g2  ; Δ{g g2}
  let _t5 = call length _t4  ; Δ{g g2}
  let _t5 = con Cons _t1 _t4  ; Δ{_t0 _t1 _t4} · moves{_t1 _t4} · makes List$P
  let _t5 = field ps t  ; Δ{}
  let _t6 = call show$Int _t5  ; Δ{g g2} · makes String
  let _t6 = call sum _t5  ; Δ{}
  let _t6 = con Cons _t0 _t5  ; Δ{_t0 _t5} · moves{_t0 _t5} · makes List$P
  let _t7 = con P 1 9  ; Δ{_t6} · makes P
  let _t7 = putStrLn _t6  ; Δ{_t6 g g2}
  let _t8 = call setB$own0_1 _t6 _t7 1  ; Δ{_t6 _t7} · moves{_t6 _t7} · makes List$P
  let _t9 = call map$$hoflam10$own0 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
  let g = call waitG _t2 n  ; Δ{_t2} · moves{_t2} · makes Got
  let g2 = call waitG _t3 0  ; Δ{g} · makes Got
  let p2 = if _t0 then
  let p2 = if _t0 then
  let p2 = if _t0 then
  let p2 = if _t0 then
  let p2 = if _t0 then
  let p2 = if _t0 then
  let p2 = update p { pb = 7}  ; Δ{} · makes heap
  let p2 = update p { pb = 7}  ; Δ{} · makes heap
  let p2 = update p { pb = 7}  ; Δ{} · makes heap
  let p2 = update p { pb = 7}  ; Δ{} · makes heap
  let s2 = call added a0 s  ; Δ{} · makes T
  let s2 = call added a0 s  ; Δ{} · makes T
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy1  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret + x a0  ; Δ{}
  ret + y x  ; Δ{}
  ret == x a0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 p2} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 p2} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 p2} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 p2} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd2  ; Δ{}
  ret call axion_drop_Maybe$Int _dd0  ; Δ{}
  ret call hoflamcap0 o $capcopy0 eta$1  ; Δ{$capcopy0} · moves{$capcopy0} · makes P
  ret call hoflamcap1 o $capcopy1 eta$3  ; Δ{$capcopy1} · moves{$capcopy1} · makes P
  ret call hoflamcap2 $capcopy2 eta$5  ; Δ{$capcopy2} · moves{$capcopy2} · makes String
  ret case _t1 of
  ret case _t1 of
  ret case _t11 of
  ret case _t7 of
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
  ret con Out s _t0  ; Δ{_t0} · moves{_t0} · makes Out
  ret field pb eta$1  ; Δ{}
  ret field pb eta$11  ; Δ{}
  ret field pb eta$6  ; Δ{}
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret update s { objs = _t1 ps = $updfield2c1 ss = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t1} · moves{$updfield1c0 $updfield2c1 _t1} · makes heap
addAll s a0  =
addAll$own0 s a0  =
added o s  =
axion_drop_Array _p  =
axion_drop_Got _p  =
axion_drop_Got_skip_1 _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Out _p  =
axion_drop_Out_skip_0 _p  =
axion_drop_T _p  =
axion_drop_T_skip_0_1 _p  =
axion_drop_T_skip_0_2 _p  =
axion_drop_T_skip_2 _p  =
copy~$List$P x  =
copy~$List$P$own0 x  =
copy~$List$String x  =
copy~$List$String$own0 x  =
find$$hoflamcap3 _cap0 xs  =
hoflam10 eta$1  =
hoflam10$own0 eta$1  =
hoflam12 eta$6  =
hoflam12$own0 eta$6  =
hoflam14 eta$11  =
hoflam14$own0 eta$11  =
hoflamcap0 o p2 q  =
hoflamcap1 o p2 q  =
hoflamcap2 p2 q  =
hoflamcap3 a0 x  =
hoflamcap4 x y  =
hoflamcap5 a0 x  =
lam$0 [env o p2]eta$1  =
lam$1 [env o p2]eta$3  =
lam$2 [env p2]eta$5  =
leftover n  =
length xs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$$hoflam12 xs  =
map$$hoflam12$own0 xs  =
map$$hoflam14 xs  =
map$$hoflam14$own0 xs  =
map$$hoflamcap4 _cap0 xs  =
map$$hoflamcap5 _cap0 xs  =
map$P f xs  =
map$String f xs  =
pickB qs p o  =
pickB$own0 qs p o  =
pickB$own0_1 qs p o  =
pickB$own1 qs p o  =
pickS qs p o  =
pickS$own0 qs p o  =
quiet s  =
setB qs p o  =
setB$own0 qs p o  =
setB$own0_1 qs p o  =
setB$own1 qs p o  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
step s o a0  =
sum xs  =
total t  =
waitG pend n  =

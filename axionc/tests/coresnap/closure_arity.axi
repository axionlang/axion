
































































                                          drop _t102 : String
                                          let _d1000000 = putStrLn _t102  ; Δ{_t102}
                                          let _t101 = call main$twice 5  ; Δ{}
                                          let _t102 = showInt _t101  ; Δ{} · makes String
                                          ret _d1000000  ; Δ{}
                                        _ ->
                                      drop _t92 : String
                                      drop _t96 : List$String
                                      drop _t97 : String
                                      drop _t98 : String
                                      drop _t99 : String
                                      drop hello
                                      let _t100 = putStrLn _t99  ; Δ{_t99}
                                      let _t92 = callclo hello "you"  ; Δ{hello} · makes String
                                      let _t93 = con Nil  ; Δ{_t92} · makes List$String
                                      let _t94 = con Cons "b" _t93  ; Δ{_t92 _t93} · moves{_t93} · makes List$String
                                      let _t95 = con Cons "a" _t94  ; Δ{_t92 _t94} · moves{_t94} · makes List$String
                                      let _t96 = call map$$greet$own1 "hi" _t95  ; Δ{_t92 _t95} · moves{_t95} · makes List$String
                                      let _t97 = rtcall axion_str_join " | " _t96  ; Δ{_t92 _t96} · makes String
                                      let _t98 = rtcall axion_strcat "; " _t97  ; Δ{_t92 _t97} · makes String
                                      let _t99 = rtcall axion_strcat _t92 _t98  ; Δ{_t92 _t98} · makes String
                                      let hello = closure lam$23  ; Δ{} · makes Closure
                                      ret case _t100 of
                                    _ ->
                                  drop _t83 : String
                                  drop _t84 : String
                                  drop _t87 : String
                                  drop _t88 : String
                                  drop _t89 : String
                                  drop _t90 : String
                                  drop both
                                  drop l1
                                  drop label
                                  let _t83 = callclo l1 "!"  ; Δ{both l1 label} · makes String
                                  let _t84 = callclo l1 "?"  ; Δ{_t83 both l1 label} · makes String
                                  let _t85 = rtcall axion_strcat "p" "q"  ; Δ{_t83 _t84 both} · makes String
                                  let _t86 = tuple _t85 "r"  ; Δ{_t83 _t84 _t85 both} · moves{_t85} · makes heap
                                  let _t87 = callclo both _t86  ; Δ{_t83 _t84 _t86 both} · moves{_t86} · makes String
                                  let _t88 = rtcall axion_strcat " " _t87  ; Δ{_t83 _t84 _t87} · makes String
                                  let _t89 = rtcall axion_strcat _t84 _t88  ; Δ{_t83 _t84 _t88} · makes String
                                  let _t90 = rtcall axion_strcat _t83 _t89  ; Δ{_t83 _t89} · makes String
                                  let _t91 = putStrLn _t90  ; Δ{_t90}
                                  let both = closure lam$22  ; Δ{l1 label} · makes Closure
                                  let l1 = closure lam$21 label  ; Δ{label} · makes Closure
                                  let label = closure lam$20  ; Δ{} · makes Closure
                                  ret case _t91 of
                                _ ->
                              drop _t76 : String
                              drop _t79 : String
                              drop _t80 : String
                              drop _t81 : String
                              drop addPair
                              let _t74 = con Pair 1 2  ; Δ{addPair} · makes Pair
                              let _t75 = callclo addPair _t74 3  ; Δ{_t74 addPair} · moves{_t74}
                              let _t76 = showInt _t75  ; Δ{addPair} · makes String
                              let _t77 = con Pair 4 5  ; Δ{_t76 addPair} · makes Pair
                              let _t78 = callclo addPair _t77 6  ; Δ{_t76 _t77 addPair} · moves{_t77}
                              let _t79 = showInt _t78  ; Δ{_t76} · makes String
                              let _t80 = rtcall axion_strcat " " _t79  ; Δ{_t76 _t79} · makes String
                              let _t81 = rtcall axion_strcat _t76 _t80  ; Δ{_t76 _t80} · makes String
                              let _t82 = putStrLn _t81  ; Δ{_t81}
                              let addPair = closure lam$19  ; Δ{} · makes Closure
                              ret case _t82 of
                            _ ->
                          drop _t72 : String
                          drop curried
                          drop max3
                          let $clocopy0 = rtcall axion_closure_copy curried  ; Δ{_t64 curried} · makes Closure
                          let $clocopy1 = rtcall axion_closure_copy max3  ; Δ{curried max3} · makes Closure
                          let _t64 = closure lam$15 $clocopy1 owning  ; Δ{$clocopy1 curried} · moves{$clocopy1} · makes Closure
                          let _t65 = closure lam$16 $clocopy0 owning  ; Δ{$clocopy0 _t64} · moves{$clocopy0} · makes Closure
                          let _t66 = closure lam$17 owning  ; Δ{_t64 _t65} · makes Closure
                          let _t67 = con Nil  ; Δ{_t64 _t65 _t66} · makes List$Closure
                          let _t68 = con Cons _t66 _t67  ; Δ{_t64 _t65 _t66 _t67} · moves{_t66 _t67} · makes List$Closure
                          let _t69 = con Cons _t65 _t68  ; Δ{_t64 _t65 _t68} · moves{_t65 _t68} · makes List$Closure
                          let _t70 = call map$$hoflam13$own0 firsts  ; Δ{firsts} · moves{firsts} · makes List$Int
                          let _t71 = call sum$own0 _t70  ; Δ{_t70} · moves{_t70}
                          let _t72 = showInt _t71  ; Δ{} · makes String
                          let _t73 = putStrLn _t72  ; Δ{_t72}
                          let firsts = con Cons _t64 _t69  ; Δ{_t64 _t69} · moves{_t64 _t69} · makes List$Closure
                          ret case _t73 of
                        _ ->
                      drop _t62 : String
                      let _t54 = closure lam$13 owning  ; Δ{curried max3} · makes Closure
                      let _t55 = closure lam$14 owning  ; Δ{_t54 curried max3} · makes Closure
                      let _t56 = call copy~$Closure max3  ; Δ{_t54 _t55 curried max3} · makes Closure
                      let _t57 = con Nil  ; Δ{_t54 _t55 _t56 curried max3} · makes List$Closure
                      let _t58 = con Cons _t56 _t57  ; Δ{_t54 _t55 _t56 _t57 curried max3} · moves{_t56 _t57} · makes List$Closure
                      let _t59 = con Cons _t55 _t58  ; Δ{_t54 _t55 _t58 curried max3} · moves{_t55 _t58} · makes List$Closure
                      let _t60 = call map$$hoflam11$own0 ops  ; Δ{curried max3 ops} · moves{ops} · makes List$Int
                      let _t61 = call sum$own0 _t60  ; Δ{_t60 curried max3} · moves{_t60}
                      let _t62 = showInt _t61  ; Δ{curried max3} · makes String
                      let _t63 = putStrLn _t62  ; Δ{_t62 curried max3}
                      let ops = con Cons _t54 _t59  ; Δ{_t54 _t59 curried max3} · moves{_t54 _t59} · makes List$Closure
                      ret case _t63 of
                    _ ->
                  drop _t38 : String
                  drop _t40 : String
                  drop _t48 : String
                  drop _t49 : String
                  drop _t50 : String
                  drop _t51 : String
                  drop _t52 : String
                  drop inc : Closure
                  drop p
                  drop satclo0 : Closure
                  let _t35 = 1  ; Δ{curried max3 p}
                  let _t36 = 0  ; Δ{curried inc max3 p}
                  let _t37 = callclo p _t36 21  ; Δ{curried inc max3 p}
                  let _t38 = showInt _t37  ; Δ{curried inc max3} · makes String
                  let _t39 = callclo inc 41  ; Δ{_t38 curried inc max3}
                  let _t40 = showInt _t39  ; Δ{_t38 curried max3} · makes String
                  let _t41 = 0  ; Δ{_t38 _t40 curried max3}
                  let _t42 = con Nil  ; Δ{_t38 _t40 curried max3 satclo0} · makes List$Int
                  let _t43 = con Cons 3 _t42  ; Δ{_t38 _t40 _t42 curried max3 satclo0} · moves{_t42} · makes List$Int
                  let _t44 = con Cons 2 _t43  ; Δ{_t38 _t40 _t43 curried max3 satclo0} · moves{_t43} · makes List$Int
                  let _t45 = con Cons 1 _t44  ; Δ{_t38 _t40 _t44 curried max3 satclo0} · moves{_t44} · makes List$Int
                  let _t46 = call map$Int satclo0 _t45  ; Δ{_t38 _t40 _t45 curried max3 satclo0} · moves{_t45} · makes List$Int
                  let _t47 = call sum$own0 _t46  ; Δ{_t38 _t40 _t46 curried max3} · moves{_t46}
                  let _t48 = showInt _t47  ; Δ{_t38 _t40 curried max3} · makes String
                  let _t49 = rtcall axion_strcat " " _t48  ; Δ{_t38 _t40 _t48 curried max3} · makes String
                  let _t50 = rtcall axion_strcat _t40 _t49  ; Δ{_t38 _t40 _t49 curried max3} · makes String
                  let _t51 = rtcall axion_strcat " " _t50  ; Δ{_t38 _t50 curried max3} · makes String
                  let _t52 = rtcall axion_strcat _t38 _t51  ; Δ{_t38 _t51 curried max3} · makes String
                  let _t53 = putStrLn _t52  ; Δ{_t52 curried max3}
                  let inc = call pick _t35  ; Δ{curried max3 p} · makes Closure
                  let p = closure lam$12  ; Δ{curried max3} · makes Closure
                  let satclo0 = call pick _t41  ; Δ{_t38 _t40 curried max3} · makes Closure
                  ret case _t53 of
                _ ->
              drop _t29 : String
              drop _t31 : String
              drop _t32 : String
              drop _t33 : String
              drop scaled
              let _t28 = callclo scaled 2 5  ; Δ{curried max3 scaled}
              let _t29 = showInt _t28  ; Δ{curried max3} · makes String
              let _t30 = call apply2$$hoflam9  ; Δ{_t29 curried max3}
              let _t31 = showInt _t30  ; Δ{_t29 curried max3} · makes String
              let _t32 = rtcall axion_strcat " " _t31  ; Δ{_t29 _t31 curried max3} · makes String
              let _t33 = rtcall axion_strcat _t29 _t32  ; Δ{_t29 _t32 curried max3} · makes String
              let _t34 = putStrLn _t33  ; Δ{_t33 curried max3}
              let scaled = closure lam$10  ; Δ{curried max3} · makes Closure
              ret case _t34 of
            _ ->
          drop _t22 : String
          drop _t23 : String
          drop _t24 : String
          drop _t25 : String
          drop _t26 : String
          drop half
          drop tag : String
          drop wrap3
          let _t22 = showInt 7  ; Δ{curried max3} · makes String
          let _t23 = rtcall axion_strcat _t22 ">"  ; Δ{_t22 curried max3} · makes String
          let _t24 = callclo half "a" "]"  ; Δ{curried half max3 tag wrap3} · makes String
          let _t25 = callclo half "b" ")"  ; Δ{_t24 curried half max3 tag wrap3} · makes String
          let _t26 = rtcall axion_strcat _t24 _t25  ; Δ{_t24 _t25 curried max3} · makes String
          let _t27 = putStrLn _t26  ; Δ{_t26 curried max3}
          let half = closure lam$9 wrap3  ; Δ{curried max3 tag wrap3} · makes Closure
          let tag = rtcall axion_strcat "<" _t23  ; Δ{_t23 curried max3} · makes String
          let wrap3 = closure lam$8 tag  ; Δ{curried max3 tag} · makes Closure
          ret case _t27 of
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t14 : String
      drop _t18 : String
      drop _t19 : String
      drop _t20 : String
      drop a : String
      drop b : String
      drop eta$18 : Pair
      drop eta$20
      drop eta$24 : tuple2$String$String skip{0 1}
      drop s : String
      drop suffix : String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$Int
      drop y : Closure
      drop y : Closure
      drop y : String
      let _d1000000 = rtcall axion_strcat a _t0  ; Δ{_t0 eta$24} · makes String
      let _d1000000 = rtcall axion_strcat s _t1  ; Δ{_t1 s} · makes String
      let _t0 = + a b  ; Δ{eta$18}
      let _t0 = call greet _cap0 y  ; Δ{y ys} · makes String
      let _t0 = call greet _cap0 y  ; Δ{} · makes String
      let _t0 = call hoflam11 y  ; Δ{y ys}
      let _t0 = call hoflam11 y  ; Δ{}
      let _t0 = call hoflam13 y  ; Δ{y ys}
      let _t0 = call hoflam13 y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = rtcall axion_strcat "/" b  ; Δ{eta$24} · makes String
      let _t0 = showInt k  ; Δ{s} · makes String
      let _t1 = call map$$greet _cap0 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$greet$own1 _cap0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call map$$hoflam11 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam11$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$$hoflam13 ys  ; Δ{} · makes List$Int
      let _t1 = call map$$hoflam13$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call map$Int f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = rtcall axion_strcat _t0 suffix  ; Δ{_t0 s} · makes String
      let _t11 = closure lam$6 owning  ; Δ{curried max3} · makes Closure
      let _t12 = con Box _t11 "two"  ; Δ{_t11 curried max3} · moves{_t11} · makes Box
      let _t13 = call use$own0 _t12  ; Δ{_t12 curried max3} · moves{_t12}
      let _t14 = showInt _t13  ; Δ{curried max3} · makes String
      let _t15 = closure lam$7 owning  ; Δ{_t14 curried max3} · makes Closure
      let _t16 = con Box _t15 "one"  ; Δ{_t14 _t15 curried max3} · moves{_t15} · makes Box
      let _t17 = call use$own0 _t16  ; Δ{_t14 _t16 curried max3} · moves{_t16}
      let _t18 = showInt _t17  ; Δ{_t14 curried max3} · makes String
      let _t19 = rtcall axion_strcat " " _t18  ; Δ{_t14 _t18 curried max3} · makes String
      let _t20 = rtcall axion_strcat _t14 _t19  ; Δ{_t14 _t19 curried max3} · makes String
      let _t21 = putStrLn _t20  ; Δ{_t20 curried max3}
      ret + _t0 c  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 eta$24} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t21 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    (a, b) ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Lbl s k ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Pair a b ->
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
    ret closure lam$0 owning  ; Δ{} · makes Closure
    ret closure lam$1 owning  ; Δ{} · makes Closure
  ; Δ{curried max3}
  ; Δ{curried max3}
  ; Δ{curried max3}
  ; Δ{curried max3}
  ; Δ{curried max3}
  ; Δ{curried max3}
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
  drop _c0 : Closure
  drop _c0 : Closure
  drop _t0
  drop _t0
  drop _t0 : Closure
  drop _t0 : Closure
  drop _t0 : Closure
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : Closure
  drop _t3 : String
  drop _t5 : String
  drop _t6 : String
  drop _t7 : String
  drop _t8 : String
  drop _t9 : String
  drop atLeast
  drop b : Box
  drop eta$27 : String
  drop g
  drop g
  drop mid : String
  drop post : String
  drop pre : String
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = rtcall axion_closure_copy x  ; Δ{} · makes Closure
  let _c0 = loadraw _p+24  ; Δ{}
  let _c0 = loadraw _p+24  ; Δ{}
  let _d1000000 = call greet "hello" eta$27  ; Δ{} · makes String
  let _d1000000 = callclo _t0 10 eta$17  ; Δ{_t0}
  let _d1000000 = callclo _t0 5  ; Δ{_t0}
  let _d1000000 = callclo _t0 eta$11  ; Δ{_t0}
  let _d1000000 = callclo _t0 eta$8  ; Δ{_t0}
  let _d1000000 = callclo _t2 _t1  ; Δ{_t2}
  let _d1000000 = rtcall axion_strcat a _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat pre _t1  ; Δ{_t1} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > a b  ; Δ{}
  let _t0 = call hoflam9 4  ; Δ{} · makes Closure
  let _t0 = call main$adder 4  ; Δ{} · makes Closure
  let _t0 = call pick eta$10  ; Δ{} · makes Closure
  let _t0 = callclo atLeast 3  ; Δ{atLeast curried max3}
  let _t0 = callclo g 3  ; Δ{g}
  let _t0 = callclo g 3  ; Δ{g}
  let _t0 = closure lam$11 m  ; Δ{} · makes Closure
  let _t0 = closure lam$18  ; Δ{} · makes Closure
  let _t0 = field op b  ; Δ{}
  let _t0 = rtcall axion_strcat ", " b  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat mid post  ; Δ{} · makes String
  let _t0 = showInt 1  ; Δ{} · makes String
  let _t1 = callclo _t0 x  ; Δ{_t0}
  let _t1 = field op b  ; Δ{}
  let _t1 = field op b  ; Δ{}
  let _t1 = rtcall axion_strcat "x" _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_strcat tag _t0  ; Δ{_t0} · makes String
  let _t1 = showInt _t0  ; Δ{curried max3} · makes String
  let _t10 = putStrLn _t9  ; Δ{_t9 curried max3}
  let _t2 = call main$adder 3  ; Δ{} · makes Closure
  let _t2 = callclo _t1 6 7  ; Δ{}
  let _t2 = callclo _t1 6 7  ; Δ{}
  let _t2 = callclo curried 6 7  ; Δ{_t1 curried max3}
  let _t2 = con Lbl _t1 2  ; Δ{_t1} · moves{_t1} · makes Lbl
  let _t3 = showInt _t2  ; Δ{_t1 curried max3} · makes String
  let _t4 = callclo curried 2 9  ; Δ{_t1 _t3 curried max3}
  let _t5 = showInt _t4  ; Δ{_t1 _t3 curried max3} · makes String
  let _t6 = rtcall axion_strcat " " _t5  ; Δ{_t1 _t3 _t5 curried max3} · makes String
  let _t7 = rtcall axion_strcat _t3 _t6  ; Δ{_t1 _t3 _t6 curried max3} · makes String
  let _t8 = rtcall axion_strcat " " _t7  ; Δ{_t1 _t7 curried max3} · makes String
  let _t9 = rtcall axion_strcat _t1 _t8  ; Δ{_t1 _t8 curried max3} · makes String
  let atLeast = closure lam$4 max3  ; Δ{max3} · makes Closure
  let curried = closure lam$5  ; Δ{atLeast max3} · makes Closure
  let g = closure lam$2 b  ; Δ{} · makes Closure
  let g = closure lam$2 b  ; Δ{} · makes Closure
  let m = * k 10  ; Δ{}
  let max3 = closure lam$3  ; Δ{} · makes Closure
  let s = + a 1  ; Δ{}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret * a b  ; Δ{}
  ret * a b  ; Δ{}
  ret * s b  ; Δ{}
  ret * x 2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + a b  ; Δ{}
  ret + x 1  ; Δ{}
  ret + x k  ; Δ{}
  ret + x m  ; Δ{}
  ret - a b  ; Δ{}
  ret - a b  ; Δ{}
  ret - a b  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret callclo _t0 100 eta$1  ; Δ{}
  ret callclo curried 10 eta$15  ; Δ{}
  ret callclo f 3 4  ; Δ{}
  ret callclo g 2  ; Δ{}
  ret callclo label _t2 eta$23  ; Δ{_t2} · moves{_t2}
  ret callclo max3 10 eta$13  ; Δ{}
  ret callclo max3 100 eta$3  ; Δ{}
  ret callclo wrap3 "[" eta$5 eta$6  ; Δ{}
  ret case _t10 of
  ret case eta$18 of
  ret case eta$20 of
  ret case eta$24 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret closure lam$24 k  ; Δ{} · makes Closure
  ret closure lam$25 s owning  ; Δ{} · makes Closure
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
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
apply2$$hoflam9  =
axion_drop_Array _p  =
axion_drop_Box _p  =
axion_drop_Lbl _p  =
axion_drop_List _p  =
axion_drop_List$Closure _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_clo$lam$0 _p  =
axion_drop_clo$lam$1 _p  =
axion_drop_clo$lam$13 _p  =
axion_drop_clo$lam$14 _p  =
axion_drop_clo$lam$15 _p  =
axion_drop_clo$lam$16 _p  =
axion_drop_clo$lam$17 _p  =
axion_drop_clo$lam$25 _p  =
axion_drop_clo$lam$6 _p  =
axion_drop_clo$lam$7 _p  =
axion_drop_tuple2$String$String _p  =
copy~$Closure x  =
greet a b  =
hoflam11 f  =
hoflam13 g  =
hoflam9 a  =
lam$0 [env ]x  =
lam$1 [env ]x  =
lam$10 [env ]k eta$8  =
lam$11 [env m]x  =
lam$12 [env ]eta$10 eta$11  =
lam$13 [env ]a b  =
lam$14 [env ]a b  =
lam$15 [env max3]eta$13  =
lam$16 [env curried]eta$15  =
lam$17 [env ]eta$17  =
lam$18 [env ]a b  =
lam$19 [env ]eta$18 c  =
lam$2 [env b]eta$1  =
lam$20 [env ]eta$20 suffix  =
lam$21 [env label]eta$23  =
lam$22 [env ]eta$24  =
lam$23 [env ]eta$27  =
lam$24 [env k]x  =
lam$25 [env s]b  =
lam$3 [env ]a b  =
lam$4 [env max3]eta$3  =
lam$5 [env ]a b  =
lam$6 [env ]a b  =
lam$7 [env ]a b  =
lam$8 [env tag]pre mid post  =
lam$9 [env wrap3]eta$5 eta$6  =
main  =
main$adder k  =
main$twice x  =
map$$greet _cap0 xs  =
map$$greet$own1 _cap0 xs  =
map$$hoflam11 xs  =
map$$hoflam11$own0 xs  =
map$$hoflam13 xs  =
map$$hoflam13$own0 xs  =
map$Int f xs  =
pick b  =
sum xs  =
sum$own0 xs  =
use b  =
use$own0 b  =

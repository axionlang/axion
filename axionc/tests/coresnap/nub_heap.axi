


































































                                      drop _t95 : String
                                      let _d1000000 = putStrLn _t95  ; Δ{_t95}
                                      let _t90 = con Nil  ; Δ{} · makes List$Int
                                      let _t91 = con Cons 7 _t90  ; Δ{_t90} · moves{_t90} · makes List$Int
                                      let _t92 = con Cons 7 _t91  ; Δ{_t91} · moves{_t91} · makes List$Int
                                      let _t93 = con Cons 7 _t92  ; Δ{_t92} · moves{_t92} · makes List$Int
                                      let _t94 = call nub$Int _t93  ; Δ{_t93} · moves{_t93} · makes List$Int
                                      let _t95 = call show$List$Int$own0 _t94  ; Δ{_t94} · moves{_t94} · makes String
                                      ret _d1000000  ; Δ{}
                                    _ ->
                                  drop _t88 : String
                                  let _t84 = con Nil  ; Δ{} · makes List$String
                                  let _t85 = con Cons "w" _t84  ; Δ{_t84} · moves{_t84} · makes List$String
                                  let _t86 = call drop$String 1 _t85  ; Δ{_t85} · moves{_t85} · makes List$String
                                  let _t87 = call nub$String _t86  ; Δ{_t86} · moves{_t86} · makes List$String
                                  let _t88 = call show$List$String$own0 _t87  ; Δ{_t87} · moves{_t87} · makes String
                                  let _t89 = putStrLn _t88  ; Δ{_t88}
                                  ret case _t89 of
                                _ ->
                              drop _t82 : String
                              let _t77 = con Nil  ; Δ{} · makes List$String
                              let _t78 = con Cons "uv" _t77  ; Δ{_t77} · moves{_t77} · makes List$String
                              let _t79 = con Cons "z" _t78  ; Δ{_t78} · moves{_t78} · makes List$String
                              let _t80 = con Cons "xy" _t79  ; Δ{_t79} · moves{_t79} · makes List$String
                              let _t81 = call nubBy$$hoflam10 _t80  ; Δ{_t80} · moves{_t80} · makes List$String
                              let _t82 = call show$List$String$own0 _t81  ; Δ{_t81} · moves{_t81} · makes String
                              let _t83 = putStrLn _t82  ; Δ{_t82}
                              ret case _t83 of
                            _ ->
                          drop _t75 : String
                          let _t67 = con Pt 1 "a"  ; Δ{} · makes Pt
                          let _t68 = con Pt 2 "b"  ; Δ{_t67} · makes Pt
                          let _t69 = con Pt 1 "z"  ; Δ{_t67 _t68} · makes Pt
                          let _t70 = con Nil  ; Δ{_t67 _t68 _t69} · makes List$Pt
                          let _t71 = con Cons _t69 _t70  ; Δ{_t67 _t68 _t69 _t70} · moves{_t69 _t70} · makes List$Pt
                          let _t72 = con Cons _t68 _t71  ; Δ{_t67 _t68 _t71} · moves{_t68 _t71} · makes List$Pt
                          let _t73 = con Cons _t67 _t72  ; Δ{_t67 _t72} · moves{_t67 _t72} · makes List$Pt
                          let _t74 = call nubBy$$samePtX _t73  ; Δ{_t73} · moves{_t73} · makes List$Pt
                          let _t75 = call show$List$Pt$own0 _t74  ; Δ{_t74} · moves{_t74} · makes String
                          let _t76 = putStrLn _t75  ; Δ{_t75}
                          ret case _t76 of
                        _ ->
                      drop _t65 : String
                      let _t58 = con Nil  ; Δ{} · makes List$String
                      let _t59 = con Cons "e" _t58  ; Δ{_t58} · moves{_t58} · makes List$String
                      let _t60 = con Cons "ddd" _t59  ; Δ{_t59} · moves{_t59} · makes List$String
                      let _t61 = con Cons "cc" _t60  ; Δ{_t60} · moves{_t60} · makes List$String
                      let _t62 = con Cons "b" _t61  ; Δ{_t61} · moves{_t61} · makes List$String
                      let _t63 = con Cons "aa" _t62  ; Δ{_t62} · moves{_t62} · makes List$String
                      let _t64 = call nubBy$$sameLen _t63  ; Δ{_t63} · moves{_t63} · makes List$String
                      let _t65 = call show$List$String$own0 _t64  ; Δ{_t64} · moves{_t64} · makes String
                      let _t66 = putStrLn _t65  ; Δ{_t65}
                      ret case _t66 of
                    _ ->
                  drop _t56 : String
                  let _t46 = con Pt 1 "a"  ; Δ{} · makes Pt
                  let _t47 = con Pt 2 "b"  ; Δ{_t46} · makes Pt
                  let _t48 = con Pt 1 "a"  ; Δ{_t46 _t47} · makes Pt
                  let _t49 = con Pt 1 "z"  ; Δ{_t46 _t47 _t48} · makes Pt
                  let _t50 = con Nil  ; Δ{_t46 _t47 _t48 _t49} · makes List$Pt
                  let _t51 = con Cons _t49 _t50  ; Δ{_t46 _t47 _t48 _t49 _t50} · moves{_t49 _t50} · makes List$Pt
                  let _t52 = con Cons _t48 _t51  ; Δ{_t46 _t47 _t48 _t51} · moves{_t48 _t51} · makes List$Pt
                  let _t53 = con Cons _t47 _t52  ; Δ{_t46 _t47 _t52} · moves{_t47 _t52} · makes List$Pt
                  let _t54 = con Cons _t46 _t53  ; Δ{_t46 _t53} · moves{_t46 _t53} · makes List$Pt
                  let _t55 = call nub$Pt _t54  ; Δ{_t54} · moves{_t54} · makes List$Pt
                  let _t56 = call show$List$Pt$own0 _t55  ; Δ{_t55} · moves{_t55} · makes String
                  let _t57 = putStrLn _t56  ; Δ{_t56}
                  ret case _t57 of
                _ ->
              drop _t44 : String
              let _t32 = con Just "x"  ; Δ{} · makes Maybe$String
              let _t33 = con Nothing  ; Δ{_t32} · makes Maybe$String
              let _t34 = con Just "y"  ; Δ{_t32 _t33} · makes Maybe$String
              let _t35 = con Just "x"  ; Δ{_t32 _t33 _t34} · makes Maybe$String
              let _t36 = con Nothing  ; Δ{_t32 _t33 _t34 _t35} · makes Maybe$String
              let _t37 = con Nil  ; Δ{_t32 _t33 _t34 _t35 _t36} · makes List$Maybe$String
              let _t38 = con Cons _t36 _t37  ; Δ{_t32 _t33 _t34 _t35 _t36 _t37} · moves{_t36 _t37} · makes List$Maybe$String
              let _t39 = con Cons _t35 _t38  ; Δ{_t32 _t33 _t34 _t35 _t38} · moves{_t35 _t38} · makes List$Maybe$String
              let _t40 = con Cons _t34 _t39  ; Δ{_t32 _t33 _t34 _t39} · moves{_t34 _t39} · makes List$Maybe$String
              let _t41 = con Cons _t33 _t40  ; Δ{_t32 _t33 _t40} · moves{_t33 _t40} · makes List$Maybe$String
              let _t42 = con Cons _t32 _t41  ; Δ{_t32 _t41} · moves{_t32 _t41} · makes List$Maybe$String
              let _t43 = call nub$Maybe$String _t42  ; Δ{_t42} · moves{_t42} · makes List$Maybe$String
              let _t44 = call show$List$Maybe$String$own0 _t43  ; Δ{_t43} · moves{_t43} · makes String
              let _t45 = putStrLn _t44  ; Δ{_t44}
              ret case _t45 of
            _ ->
            drop _t2 : tuple2$Int$List$Int skip{1}
            drop _t2 : tuple2$List$Int$List$List$Int skip{0 1}
            drop _t2 : tuple2$Maybe$String$List$Maybe$String skip{0 1}
            drop _t2 : tuple2$Pt$List$Pt skip{0 1}
            drop _t2 : tuple2$Pt$List$Pt skip{0 1}
            drop _t2 : tuple2$String$List$String skip{0 1}
            drop _t2 : tuple2$String$List$String skip{0 1}
            drop _t2 : tuple2$String$List$String skip{0 1}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z} · makes List$Pt
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z} · makes List$String
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z} · makes List$String
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret call eq$List$Int a1 b1  ; Δ{}
            ret call eq$String a1 b1  ; Δ{}
            ret tuple y2 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes heap
            ret tuple y2 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes heap
            ret tuple y2 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
          (y2, r) ->
          (y2, r) ->
          (y2, r) ->
          (y2, r) ->
          (y2, r) ->
          (y2, r) ->
          (y2, r) ->
          (y2, r) ->
          drop _t0 : tuple2$Int$List$Int skip{1}
          drop _t0 : tuple2$List$Int$List$List$Int skip{0 1}
          drop _t0 : tuple2$Maybe$String$List$Maybe$String skip{0 1}
          drop _t0 : tuple2$Pt$List$Pt skip{0 1}
          drop _t0 : tuple2$Pt$List$Pt skip{0 1}
          drop _t0 : tuple2$String$List$String skip{0 1}
          drop _t0 : tuple2$String$List$String skip{0 1}
          drop _t0 : tuple2$String$List$String skip{0 1}
          drop _t30 : String
          else
          else
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t1 = call nub$Int rest  ; Δ{_t0} · makes List$Int
          let _t1 = call nub$List$Int rest  ; Δ{_t0} · makes List$List$Int
          let _t1 = call nub$Maybe$String rest  ; Δ{_t0} · makes List$Maybe$String
          let _t1 = call nub$Pt rest  ; Δ{_t0} · makes List$Pt
          let _t1 = call nub$String rest  ; Δ{_t0} · makes List$String
          let _t1 = call nubBy$$hoflam10 rest  ; Δ{_t0} · makes List$String
          let _t1 = call nubBy$$sameLen rest  ; Δ{_t0} · makes List$String
          let _t1 = call nubBy$$samePtX rest  ; Δ{_t0} · makes List$Pt
          let _t13 = con Nil  ; Δ{} · makes List$Int
          let _t14 = con Cons 2 _t13  ; Δ{_t13} · moves{_t13} · makes List$Int
          let _t15 = con Cons 1 _t14  ; Δ{_t14} · moves{_t14} · makes List$Int
          let _t16 = con Nil  ; Δ{_t15} · makes List$Int
          let _t17 = con Nil  ; Δ{_t15 _t16} · makes List$Int
          let _t18 = con Cons 2 _t17  ; Δ{_t15 _t16 _t17} · moves{_t17} · makes List$Int
          let _t19 = con Cons 1 _t18  ; Δ{_t15 _t16 _t18} · moves{_t18} · makes List$Int
          let _t20 = con Nil  ; Δ{_t15 _t16 _t19} · makes List$Int
          let _t21 = con Cons 3 _t20  ; Δ{_t15 _t16 _t19 _t20} · moves{_t20} · makes List$Int
          let _t22 = con Nil  ; Δ{_t15 _t16 _t19 _t21} · makes List$Int
          let _t23 = con Nil  ; Δ{_t15 _t16 _t19 _t21 _t22} · makes List$List$Int
          let _t24 = con Cons _t22 _t23  ; Δ{_t15 _t16 _t19 _t21 _t22 _t23} · moves{_t22 _t23} · makes List$List$Int
          let _t25 = con Cons _t21 _t24  ; Δ{_t15 _t16 _t19 _t21 _t24} · moves{_t21 _t24} · makes List$List$Int
          let _t26 = con Cons _t19 _t25  ; Δ{_t15 _t16 _t19 _t25} · moves{_t19 _t25} · makes List$List$Int
          let _t27 = con Cons _t16 _t26  ; Δ{_t15 _t16 _t26} · moves{_t16 _t26} · makes List$List$Int
          let _t28 = con Cons _t15 _t27  ; Δ{_t15 _t27} · moves{_t15 _t27} · makes List$List$Int
          let _t29 = call nub$List$Int _t28  ; Δ{_t28} · moves{_t28} · makes List$List$Int
          let _t30 = call show$List$List$Int$own0 _t29  ; Δ{_t29} · moves{_t29} · makes String
          let _t31 = putStrLn _t30  ; Δ{_t30}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret == x y  ; Δ{}
          ret _d1000000  ; Δ{_t0}
          ret _d1000000  ; Δ{_t0}
          ret _d1000000  ; Δ{_t0}
          ret _d1000000  ; Δ{_t0}
          ret _d1000000  ; Δ{_t0}
          ret call eq$String a0 b0  ; Δ{}
          ret case _t31 of
          ret con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Pt
          ret con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
          ret con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
          ret if _t0 then
          ret if _t0 then
        (y2, rest) ->
        (y2, rest) ->
        (y2, rest) ->
        (y2, rest) ->
        (y2, rest) ->
        (y2, rest) ->
        (y2, rest) ->
        (y2, rest) ->
        Cons b0 b1 ->
        Just b0 ->
        Nil ->
        Nothing ->
        Pt b0 b1 ->
        Pt y _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop y : String
        drop z : List$Int
        drop z : Maybe$String
        drop z : Pt
        drop z : Pt
        drop z : String
        drop z : String
        drop z : String
        let _t1 = - n 1  ; Δ{y ys}
        let _t2 = call nubByDrop$$hoflam10 y zs  ; Δ{z zs} · moves{zs} · makes tuple2$String$List$String
        let _t2 = call nubByDrop$$sameLen y zs  ; Δ{z zs} · moves{zs} · makes tuple2$String$List$String
        let _t2 = call nubByDrop$$samePtX y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Pt$List$Pt
        let _t2 = call nubDrop$Int y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Int$List$Int
        let _t2 = call nubDrop$List$Int y zs  ; Δ{z zs} · moves{zs} · makes tuple2$List$Int$List$List$Int
        let _t2 = call nubDrop$Maybe$String y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Maybe$String$List$Maybe$String
        let _t2 = call nubDrop$Pt y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Pt$List$Pt
        let _t2 = call nubDrop$String y zs  ; Δ{z zs} · moves{zs} · makes tuple2$String$List$String
        ret call drop$String _t1 ys  ; Δ{ys} · moves{ys} · makes List$String
        ret call nubByDrop$$hoflam10 y zs  ; Δ{zs} · moves{zs} · makes tuple2$String$List$String
        ret call nubByDrop$$sameLen y zs  ; Δ{zs} · moves{zs} · makes tuple2$String$List$String
        ret call nubByDrop$$samePtX y zs  ; Δ{zs} · moves{zs} · makes tuple2$Pt$List$Pt
        ret call nubDrop$Int y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Int$List$Int
        ret call nubDrop$List$Int y zs  ; Δ{zs} · moves{zs} · makes tuple2$List$Int$List$List$Int
        ret call nubDrop$Maybe$String y zs  ; Δ{zs} · moves{zs} · makes tuple2$Maybe$String$List$Maybe$String
        ret call nubDrop$Pt y zs  ; Δ{zs} · moves{zs} · makes tuple2$Pt$List$Pt
        ret call nubDrop$String y zs  ; Δ{zs} · moves{zs} · makes tuple2$String$List$String
        ret case _t2 of
        ret case _t2 of
        ret case _t2 of
        ret case _t2 of
        ret case _t2 of
        ret case _t2 of
        ret case _t2 of
        ret case _t2 of
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t11 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop a0 : String
      drop a1 : String
      drop ws : List$String
      drop x
      drop x
      drop x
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
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$List$Int
      drop xs : List$Maybe$String
      drop xs : List$Pt
      drop xs : List$String
      drop y : String
      else
      else
      else
      else
      else
      else
      else
      else
      else
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _t0 = < n 1  ; Δ{y ys}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call nubByDrop$$hoflam10 y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$String$List$String
      let _t0 = call nubByDrop$$sameLen y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$String$List$String
      let _t0 = call nubByDrop$$samePtX y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Pt$List$Pt
      let _t0 = call nubDrop$Int y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Int$List$Int
      let _t0 = call nubDrop$List$Int y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$List$Int$List$List$Int
      let _t0 = call nubDrop$Maybe$String y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Maybe$String$List$Maybe$String
      let _t0 = call nubDrop$Pt y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Pt$List$Pt
      let _t0 = call nubDrop$String y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$String$List$String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Maybe$String y  ; Δ{} · makes String
      let _t0 = call show$Maybe$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Pt y  ; Δ{} · makes String
      let _t0 = call show$Pt$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = con Nil  ; Δ{}
      let _t0 = con Nil  ; Δ{}
      let _t0 = con Nil  ; Δ{}
      let _t0 = con Nil  ; Δ{}
      let _t0 = con Nil  ; Δ{}
      let _t0 = con Nil  ; Δ{} · makes List$Pt
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Pt" " "  ; Δ{a1} · makes String
      let _t0 = rtcall axion_strcat "Pt" " "  ; Δ{} · makes String
      let _t1 = call eq$Int y z  ; Δ{z zs}
      let _t1 = call eq$List$Int y z  ; Δ{z zs}
      let _t1 = call eq$Maybe$String y z  ; Δ{z zs}
      let _t1 = call eq$Pt y z  ; Δ{z zs}
      let _t1 = call eq$String y z  ; Δ{z zs}
      let _t1 = call hoflam10 y z  ; Δ{z zs}
      let _t1 = call sameLen y z  ; Δ{z zs}
      let _t1 = call samePtX y z  ; Δ{z zs}
      let _t1 = call showArg$Int a0  ; Δ{_t0 a1} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Maybe$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Pt ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Pt$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = call length ws  ; Δ{ws}
      let _t11 = call show$Int _t10  ; Δ{} · makes String
      let _t12 = putStrLn _t11  ; Δ{_t11}
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2 a1} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t4 = call showArg$String a1  ; Δ{_t3 a1} · makes String
      let _t4 = call showArg$String a1  ; Δ{_t3} · makes String
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t0 of
      ret case _t12 of
      ret case q of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Pt
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t0 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret if _t1 then
      ret tuple y _t0  ; Δ{_t0} · moves{_t0} · makes heap
      ret tuple y _t0  ; Δ{_t0} · moves{_t0} · makes heap
      ret tuple y _t0  ; Δ{_t0} · moves{_t0} · makes heap
      ret tuple y _t0  ; Δ{} · makes heap
      ret tuple y _t0  ; Δ{} · makes heap
      ret tuple y _t0  ; Δ{} · makes heap
      ret tuple y _t0  ; Δ{} · makes heap
      ret tuple y _t0  ; Δ{} · makes heap
    Cons a0 a1 ->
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
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Cons z zs ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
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
    Nothing ->
    Pt a0 a1 ->
    Pt a0 a1 ->
    Pt a0 a1 ->
    Pt x _ ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_Maybe$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_Pt _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$String _dd1  ; Δ{}
    ret call axion_drop_List$Pt _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t0}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{_t2 z}
  ; Δ{ws}
  ; Δ{y ys}
  ; Δ{z zs}
  ; Δ{z zs}
  ; Δ{z zs}
  ; Δ{z zs}
  ; Δ{z zs}
  ; Δ{z zs}
  ; Δ{z zs}
  ; Δ{z zs}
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
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : String
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t8 : String
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Pt _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_Pt _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Pt xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Pt$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_len a  ; Δ{}
  let _t0 = rtcall axion_str_len a  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = con Cons "b" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_len b  ; Δ{}
  let _t1 = rtcall axion_str_len b  ; Δ{}
  let _t2 = con Cons "a" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons "c" _t2  ; Δ{_t2} · moves{_t2} · makes List$String
  let _t4 = con Cons "b" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  let _t5 = con Cons "a" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call copy~$List$String ws  ; Δ{ws} · makes List$String
  let _t7 = call nub$String _t6  ; Δ{_t6 ws} · moves{_t6} · makes List$String
  let _t8 = call show$List$String$own0 _t7  ; Δ{_t7 ws} · moves{_t7} · makes String
  let _t9 = putStrLn _t8  ; Δ{_t8 ws}
  let ws = con Cons "b" _t5  ; Δ{_t5} · moves{_t5} · makes List$String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret == _t0 _t1  ; Δ{}
  ret == _t0 _t1  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t9 of
  ret case p of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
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
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$Maybe$String _p  =
axion_drop_List$Pt _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$String _p  =
axion_drop_Pt _p  =
axion_drop_tuple2$Pt$List$Pt _p  =
axion_drop_tuple2$String$List$String _p  =
copy~$List$String x  =
drop$String n xs  =
eq$Int x y  =
eq$List$Int x y  =
eq$Maybe$String x y  =
eq$Pt x y  =
eq$String x y  =
hoflam10 a b  =
length xs  =
main  =
nub$Int xs  =
nub$List$Int xs  =
nub$Maybe$String xs  =
nub$Pt xs  =
nub$String xs  =
nubBy$$hoflam10 xs  =
nubBy$$sameLen xs  =
nubBy$$samePtX xs  =
nubByDrop$$hoflam10 y xs  =
nubByDrop$$sameLen y xs  =
nubByDrop$$samePtX y xs  =
nubDrop$Int y xs  =
nubDrop$List$Int y xs  =
nubDrop$Maybe$String y xs  =
nubDrop$Pt y xs  =
nubDrop$String y xs  =
sameLen a b  =
samePtX p q  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$List$List$Int xs  =
show$List$List$Int$own0 xs  =
show$List$Maybe$String xs  =
show$List$Maybe$String$own0 xs  =
show$List$Pt xs  =
show$List$Pt$own0 xs  =
show$List$String xs  =
show$List$String$own0 xs  =
show$Maybe$String x  =
show$Maybe$String$own0 x  =
show$Pt x  =
show$Pt$own0 x  =
show$String s  =
showArg$Int x  =
showArg$String s  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showListItems$List$Int xs  =
showListItems$List$Int$own0 xs  =
showListItems$Maybe$String xs  =
showListItems$Maybe$String$own0 xs  =
showListItems$Pt xs  =
showListItems$Pt$own0 xs  =
showListItems$String xs  =
showListItems$String$own0 xs  =












































































































































                                          drop _t67 : tuple2$List$Maybe$String$List$Maybe$String
                                          drop _t68 : String
                                          drop _t69 : String
                                          drop _t70 : String
                                          drop _t78 : String
                                          drop _t85 : String
                                          drop _t86 : String
                                          drop _t87 : String
                                          let _d1000000 = putStrLn _t87  ; Δ{_t87}
                                          let _d1000001 = putStrLn _t70  ; Δ{_t67 _t70}
                                          let _t68 = call show$List$Maybe$String a  ; Δ{_t67} · makes String
                                          let _t69 = call show$List$Maybe$String b  ; Δ{_t67 _t68} · makes String
                                          let _t70 = rtcall axion_strcat _t68 _t69  ; Δ{_t67 _t68 _t69} · makes String
                                          let _t72 = con Box 2  ; Δ{} · makes Box$Int
                                          let _t73 = con Box 1  ; Δ{_t72} · makes Box$Int
                                          let _t74 = con Nil  ; Δ{_t72 _t73} · makes List$Box$Int
                                          let _t75 = con Cons _t73 _t74  ; Δ{_t72 _t73 _t74} · moves{_t73 _t74} · makes List$Box$Int
                                          let _t76 = con Cons _t72 _t75  ; Δ{_t72 _t75} · moves{_t72 _t75} · makes List$Box$Int
                                          let _t77 = call firstLe$Box$Int$own0 _t76  ; Δ{_t76} · moves{_t76}
                                          let _t78 = call show$Bool _t77  ; Δ{} · makes String
                                          let _t79 = con Box 2  ; Δ{_t78} · makes Box$Int
                                          let _t80 = con Box 1  ; Δ{_t78 _t79} · makes Box$Int
                                          let _t81 = con Nil  ; Δ{_t78 _t79 _t80} · makes List$Box$Int
                                          let _t82 = con Cons _t80 _t81  ; Δ{_t78 _t79 _t80 _t81} · moves{_t80 _t81} · makes List$Box$Int
                                          let _t83 = con Cons _t79 _t82  ; Δ{_t78 _t79 _t82} · moves{_t79 _t82} · makes List$Box$Int
                                          let _t84 = call sort$Box$Int _t83  ; Δ{_t78 _t83} · moves{_t83} · makes List$Box$Int
                                          let _t85 = call show$List$Box$Int$own0 _t84  ; Δ{_t78 _t84} · moves{_t84} · makes String
                                          let _t86 = rtcall axion_strcat " " _t85  ; Δ{_t78 _t85} · makes String
                                          let _t87 = rtcall axion_strcat _t78 _t86  ; Δ{_t78 _t86} · makes String
                                          ret _d1000000  ; Δ{}
                                          ret _d1000001  ; Δ{}
                                        (a, b) ->
                                        _ ->
                                      let _t64 = con Just "t"  ; Δ{} · makes Maybe$String
                                      let _t65 = con Nil  ; Δ{_t64} · makes List$Maybe$String
                                      let _t66 = con Cons _t64 _t65  ; Δ{_t64 _t65} · moves{_t64 _t65} · makes List$Maybe$String
                                      let _t67 = call dupBoth$List$Maybe$String _t66  ; Δ{_t66} · moves{_t66} · makes tuple2$List$Maybe$String$List$Maybe$String
                                      let _t71 = case _t67 of
                                      ret case _t71 of
                                    _ ->
                                  drop _t62 : String
                                  let _t57 = con Box "a"  ; Δ{} · makes Box$String
                                  let _t58 = con Box _t57  ; Δ{_t57} · moves{_t57} · makes Box$Box$String
                                  let _t59 = con Box "b"  ; Δ{_t58} · makes Box$String
                                  let _t60 = con Box _t59  ; Δ{_t58 _t59} · moves{_t59} · makes Box$Box$String
                                  let _t61 = call maxOf$Box$Box$String _t58 _t60  ; Δ{_t58 _t60} · moves{_t58 _t60} · makes Box$Box$String
                                  let _t62 = call show$Box$Box$String$own0 _t61  ; Δ{_t61} · moves{_t61} · makes String
                                  let _t63 = putStrLn _t62  ; Δ{_t62}
                                  ret case _t63 of
                                _ ->
                              drop _t55 : String
                              let _t49 = con Nil  ; Δ{} · makes List$Int
                              let _t50 = con Cons 1 _t49  ; Δ{_t49} · moves{_t49} · makes List$Int
                              let _t51 = con Just _t50  ; Δ{_t50} · moves{_t50} · makes Maybe$List$Int
                              let _t52 = con Nil  ; Δ{_t51} · makes List$Maybe$List$Int
                              let _t53 = con Cons _t51 _t52  ; Δ{_t51 _t52} · moves{_t51 _t52} · makes List$Maybe$List$Int
                              let _t54 = call replicate$List$Maybe$List$Int$own1 2 _t53  ; Δ{_t53} · moves{_t53} · makes List$List$Maybe$List$Int
                              let _t55 = call show$List$List$Maybe$List$Int$own0 _t54  ; Δ{_t54} · moves{_t54} · makes String
                              let _t56 = putStrLn _t55  ; Δ{_t55}
                              ret case _t56 of
                            _ ->
                          drop _t47 : String
                          let _t46 = call dupOrd$String "s"  ; Δ{} · makes List$String
                          let _t47 = call show$List$String$own0 _t46  ; Δ{_t46} · moves{_t46} · makes String
                          let _t48 = putStrLn _t47  ; Δ{_t47}
                          ret case _t48 of
                        _ ->
                      drop _t44 : String
                      let _t41 = con Box "o"  ; Δ{} · makes Box$String
                      let _t42 = con Box _t41  ; Δ{_t41} · moves{_t41} · makes Box$Box$String
                      let _t43 = call dupOrd$Box$Box$String$own0 _t42  ; Δ{_t42} · moves{_t42} · makes List$Box$Box$String
                      let _t44 = call show$List$Box$Box$String$own0 _t43  ; Δ{_t43} · moves{_t43} · makes String
                      let _t45 = putStrLn _t44  ; Δ{_t44}
                      ret case _t45 of
                    _ ->
                  drop _t39 : String
                  let _t34 = con Nil  ; Δ{} · makes List$Int
                  let _t35 = con Cons 2 _t34  ; Δ{_t34} · moves{_t34} · makes List$Int
                  let _t36 = con Cons 1 _t35  ; Δ{_t35} · moves{_t35} · makes List$Int
                  let _t37 = con Just _t36  ; Δ{_t36} · moves{_t36} · makes Maybe$List$Int
                  let _t38 = call twice$Maybe$List$Int _t37  ; Δ{_t37} · moves{_t37} · makes List$Maybe$List$Int
                  let _t39 = call show$List$Maybe$List$Int$own0 _t38  ; Δ{_t38} · moves{_t38} · makes String
                  let _t40 = putStrLn _t39  ; Δ{_t39}
                  ret case _t40 of
                _ ->
              drop _t32 : String
              let _t28 = con Just "x"  ; Δ{} · makes Maybe$String
              let _t29 = con Nil  ; Δ{_t28} · makes List$Maybe$String
              let _t30 = con Cons _t28 _t29  ; Δ{_t28 _t29} · moves{_t28 _t29} · makes List$Maybe$String
              let _t31 = call twice$List$Maybe$String _t30  ; Δ{_t30} · moves{_t30} · makes List$List$Maybe$String
              let _t32 = call show$List$List$Maybe$String$own0 _t31  ; Δ{_t31} · moves{_t31} · makes String
              let _t33 = putStrLn _t32  ; Δ{_t32}
              ret case _t33 of
            _ ->
            drop _t5 : tuple2$List$Box$Box$String$List$Box$Box$String skip{0 1}
            drop _t5 : tuple2$List$Box$Int$List$Box$Int skip{0 1}
            drop _t5 : tuple2$List$Box$String$List$Box$String skip{0 1}
            drop _t5 : tuple2$List$String$List$String skip{0 1}
            let _t6 = call sortByMerge$$hoflam10 a b  ; Δ{_t2 _t5} · makes List$String
            let _t6 = call sortMerge$Box$Box$String a b  ; Δ{_t2 _t5} · makes List$Box$Box$String
            let _t6 = call sortMerge$Box$Int a b  ; Δ{_t2 _t5} · makes List$Box$Int
            let _t6 = call sortMerge$Box$String a b  ; Δ{_t2 _t5} · makes List$Box$String
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          (b, r2) ->
          (b, r2) ->
          (b, r2) ->
          drop $nf1
          drop $nf1 : List$Box$Int
          drop _d1000000 : List$Box$Int
          drop _t26 : String
          drop x : Box$Int
          drop y
          drop y
          drop y : Box$Int
          drop y : Box$Int
          let _d1000000 = loadraw $nf1+8  ; Δ{$nf1 x y}
          let _t21 = con Nil  ; Δ{} · makes List$String
          let _t22 = con Cons "bb" _t21  ; Δ{_t21} · moves{_t21} · makes List$String
          let _t23 = con Cons "a" _t22  ; Δ{_t22} · moves{_t22} · makes List$String
          let _t24 = con Cons "ccc" _t23  ; Δ{_t23} · moves{_t23} · makes List$String
          let _t25 = call sortBy$$hoflam10 _t24  ; Δ{_t24} · moves{_t24} · makes List$String
          let _t26 = call show$List$String$own0 _t25  ; Δ{_t25} · moves{_t25} · makes String
          let _t27 = putStrLn _t26  ; Δ{_t26}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret call le$Box$Int x y  ; Δ{}
          ret call le$Box$Int$own0_1 x y  ; Δ{x y} · moves{x y}
          ret call le$Box$String a0 b0  ; Δ{}
          ret call le$Int a0 b0  ; Δ{a0 b0}
          ret call le$Int a0 b0  ; Δ{a0}
          ret call le$Int a0 b0  ; Δ{b0}
          ret call le$Int a0 b0  ; Δ{}
          ret call le$String a0 b0  ; Δ{}
          ret case _t27 of
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Cons y _ ->
        Cons y _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t2 : tuple2$List$Box$Box$String$List$Box$Box$String skip{0 1}
        drop _t2 : tuple2$List$Box$Int$List$Box$Int skip{0 1}
        drop _t2 : tuple2$List$Box$String$List$Box$String skip{0 1}
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        let _t1 = call sortByMergeR$$hoflam10 y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortByMergeR$$hoflam10 y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t1 = call sortMergeR$Box$Box$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$Box$Box$String
        let _t1 = call sortMergeR$Box$Box$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Box$Box$String
        let _t1 = call sortMergeR$Box$Int y yt xt  ; Δ{x xt} · moves{xt} · makes List$Box$Int
        let _t1 = call sortMergeR$Box$Int y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Box$Int
        let _t1 = call sortMergeR$Box$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$Box$String
        let _t1 = call sortMergeR$Box$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Box$String
        let _t2 = call sortByMergeL$$hoflam10 x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortByMergeL$$hoflam10 x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = call sortMergeL$Box$Box$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Box$Box$String
        let _t2 = call sortMergeL$Box$Box$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$Box$Box$String
        let _t2 = call sortMergeL$Box$Int x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Box$Int
        let _t2 = call sortMergeL$Box$Int x xt yt  ; Δ{y yt} · moves{yt} · makes List$Box$Int
        let _t2 = call sortMergeL$Box$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Box$String
        let _t2 = call sortMergeL$Box$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$Box$String
        let _t2 = con Nil  ; Δ{} · makes List$Box$Box$String
        let _t2 = con Nil  ; Δ{} · makes List$Box$Int
        let _t2 = con Nil  ; Δ{} · makes List$Box$String
        let _t2 = con Nil  ; Δ{} · makes List$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$Box$Box$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$Box$Int
        let _t3 = con Nil  ; Δ{_t2} · makes List$Box$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$Box$Box$String
        let _t4 = con Nil  ; Δ{x xt} · makes List$Box$Int
        let _t4 = con Nil  ; Δ{x xt} · makes List$Box$String
        let _t4 = con Nil  ; Δ{x xt} · makes List$String
        let _t5 = call sortByTake$$hoflam10 _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = call sortTake$Box$Box$String _t4 r  ; Δ{_t2} · makes tuple2$List$Box$Box$String$List$Box$Box$String
        let _t5 = call sortTake$Box$Int _t4 r  ; Δ{_t2} · makes tuple2$List$Box$Int$List$Box$Int
        let _t5 = call sortTake$Box$String _t4 r  ; Δ{_t2} · makes tuple2$List$Box$String$List$Box$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Box$Box$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Box$Int
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Box$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$String
        ret case _t5 of
        ret case _t5 of
        ret case _t5 of
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x} · makes List$String
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$String
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$String
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2} · makes List$String
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
      (a, r) ->
      (a, r) ->
      (a, r) ->
      (a, r) ->
      Cons x xt ->
      Cons x xt ->
      Cons x xt ->
      Cons x xt ->
      Nil ->
      Nil ->
      Nil ->
      Nil ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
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
      drop _t1 : String
      drop _t1 : String
      drop _t1 : tuple2$List$Box$Box$String$List$Box$Box$String skip{0}
      drop _t1 : tuple2$List$Box$Int$List$Box$Int skip{0}
      drop _t1 : tuple2$List$Box$String$List$Box$String skip{0}
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop _t19 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop a0 : String
      drop a0 : String
      drop a0 : String
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
      drop x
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
      drop xs : List$Box$Box$String
      drop xs : List$Box$Int
      drop xs : List$Box$Int
      drop xs : List$Box$String
      drop y : String
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys : List$Box$Box$String
      drop ys : List$Box$Int
      drop ys : List$Box$String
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
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _d1000000 = rtcall axion_strcat _t3 ")"  ; Δ{_t3} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call hoflam10 x y  ; Δ{x xt}
      let _t0 = call hoflam10 x y  ; Δ{y yt}
      let _t0 = call le$Box$Box$String x y  ; Δ{x xt}
      let _t0 = call le$Box$Box$String x y  ; Δ{y yt}
      let _t0 = call le$Box$Int x y  ; Δ{x xt}
      let _t0 = call le$Box$Int x y  ; Δ{y yt}
      let _t0 = call le$Box$String x y  ; Δ{x xt}
      let _t0 = call le$Box$String x y  ; Δ{y yt}
      let _t0 = call show$Box$Box$String y  ; Δ{} · makes String
      let _t0 = call show$Box$Box$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Box$Int y  ; Δ{} · makes String
      let _t0 = call show$Box$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Box$String y  ; Δ{} · makes String
      let _t0 = call show$Box$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Maybe$List$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Maybe$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$List$Maybe$String y  ; Δ{} · makes String
      let _t0 = call show$List$Maybe$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Maybe$List$Int y  ; Δ{} · makes String
      let _t0 = call show$Maybe$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Maybe$String y  ; Δ{} · makes String
      let _t0 = call show$Maybe$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Box" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = call showArg$Box$String a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$Box$String$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$List$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$List$Int$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Box$Box$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Box$Box$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Box$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Box$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Box$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Box$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$Maybe$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Maybe$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$Maybe$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Maybe$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Maybe$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Maybe$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t13 = con Box "z"  ; Δ{} · makes Box$String
      let _t14 = con Box "y"  ; Δ{_t13} · makes Box$String
      let _t15 = con Nil  ; Δ{_t13 _t14} · makes List$Box$String
      let _t16 = con Cons _t14 _t15  ; Δ{_t13 _t14 _t15} · moves{_t14 _t15} · makes List$Box$String
      let _t17 = con Cons _t13 _t16  ; Δ{_t13 _t16} · moves{_t13 _t16} · makes List$Box$String
      let _t18 = call sort$Box$String _t17  ; Δ{_t17} · moves{_t17} · makes List$Box$String
      let _t19 = call show$List$Box$String$own0 _t18  ; Δ{_t18} · moves{_t18} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t20 = putStrLn _t19  ; Δ{_t19}
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat "(" _t2  ; Δ{_t2} · makes String
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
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
      ret call sortByMergeL$$hoflam10 x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$Box$Box$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Box$Box$String
      ret call sortMergeL$Box$Int x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Box$Int
      ret call sortMergeL$Box$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Box$String
      ret case $nf1 of
      ret case $nf1 of
      ret case _t20 of
      ret case y of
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
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{} · makes List$String
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{} · makes List$String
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
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (s, _) ->
    (s, _) ->
    (s, _) ->
    (s, _) ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Cons x $nf1 ->
    Cons x $nf1 ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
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
    Cons y yt ->
    Cons y yt ->
    Cons y yt ->
    Cons y yt ->
    Just a0 ->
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
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    _ ->
    _ ->
    drop x : Box$Box$String
    drop x : Box$Box$String
    drop x : List$Maybe$List$Int
    drop y : Box$Box$String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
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
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Box$Box$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_Box$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_Box$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Maybe$List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Maybe$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_Maybe$List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_Maybe$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call replicateElemCopy x  ; Δ{}
    let _t1 = call replicateElemCopy$Box$Box$String x  ; Δ{} · makes Box$Box$String
    let _t1 = call replicateElemCopy$Box$Box$String x  ; Δ{} · makes Box$Box$String
    let _t1 = call replicateElemCopy$List$Maybe$List$Int x  ; Δ{} · makes List$Maybe$List$Int
    let _t1 = call replicateElemCopy$List$Maybe$List$Int x  ; Δ{} · makes List$Maybe$List$Int
    let _t1 = call replicateElemCopy$String x  ; Δ{} · makes String
    let _t1 = con Nil  ; Δ{} · makes List$Box$Box$String
    let _t1 = con Nil  ; Δ{} · makes List$Box$Int
    let _t1 = con Nil  ; Δ{} · makes List$Box$String
    let _t1 = con Nil  ; Δ{} · makes List$String
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{_t1}
    let _t2 = - n 1  ; Δ{}
    let _t2 = call sortByTake$$hoflam10 _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = call sortTake$Box$Box$String _t1 xs  ; Δ{} · makes tuple2$List$Box$Box$String$List$Box$Box$String
    let _t2 = call sortTake$Box$Int _t1 xs  ; Δ{} · makes tuple2$List$Box$Int$List$Box$Int
    let _t2 = call sortTake$Box$String _t1 xs  ; Δ{} · makes tuple2$List$Box$String$List$Box$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _t3 = call replicate _t2 x  ; Δ{} · makes List
    let _t3 = call replicate$Box$Box$String _t2 x  ; Δ{_t1} · makes List$Box$Box$String
    let _t3 = call replicate$Box$Box$String$own1 _t2 x  ; Δ{_t1} · makes List$Box$Box$String
    let _t3 = call replicate$List$Maybe$List$Int _t2 x  ; Δ{_t1} · makes List$List$Maybe$List$Int
    let _t3 = call replicate$List$Maybe$List$Int$own1 _t2 x  ; Δ{_t1} · makes List$List$Maybe$List$Int
    let _t3 = call replicate$String _t2 x  ; Δ{_t1} · makes List$String
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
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
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Box$Box$String _dd1  ; Δ{}
    ret call axion_drop_List$Box$Int _dd1  ; Δ{}
    ret call axion_drop_List$Box$String _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Maybe$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$List$Maybe$String _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$String _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortLeaf$Box$Box$String n xs  ; Δ{} · makes tuple2$List$Box$Box$String$List$Box$Box$String
    ret call sortLeaf$Box$Int n xs  ; Δ{} · makes tuple2$List$Box$Int$List$Box$Int
    ret call sortLeaf$Box$String n xs  ; Δ{} · makes tuple2$List$Box$String$List$Box$String
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret case _t2 of
    ret case _t2 of
    ret case _t2 of
    ret case _t2 of
    ret case xs of
    ret case xs of
    ret case xs of
    ret case xs of
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$Box$Box$String
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$Box$Box$String
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$List$Maybe$List$Int
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$List$Maybe$List$Int
    ret con Cons _t1 _t3  ; Δ{_t1 _t3} · moves{_t1 _t3} · makes List$String
    ret con Cons _t1 _t3  ; Δ{_t3} · moves{_t3}
    ret con Nil  ; Δ{}
    ret con Nil  ; Δ{} · makes List$Box$Box$String
    ret con Nil  ; Δ{} · makes List$Box$Box$String
    ret con Nil  ; Δ{} · makes List$List$Maybe$List$Int
    ret con Nil  ; Δ{} · makes List$List$Maybe$List$Int
    ret con Nil  ; Δ{} · makes List$String
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret x  ; Δ{}
    ret y  ; Δ{}
  ; Δ{$nf1 x}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2 _t5}
  ; Δ{_t2 _t5}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{_t67}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{y yt}
  ; Δ{y yt}
  ; Δ{y yt}
  ; Δ{y yt}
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
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t11 : String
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
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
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
  let $aliascopy0 = call axion_copy_List$Maybe$String x  ; Δ{} · makes List$Maybe$String
  let $aliascopy1 = call axion_copy_Maybe$List$Int x  ; Δ{} · makes Maybe$List$Int
  let $aliascopy2 = call axion_copy_Box$Box$String x  ; Δ{} · makes Box$Box$String
  let $aliascopy3 = call axion_copy_List$Maybe$List$Int x  ; Δ{} · makes List$Maybe$List$Int
  let $aliascopy4 = rtcall axion_strcat x ""  ; Δ{} · makes String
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
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Box$Box$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Box$Box$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Box$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Box$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Box$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Box$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Maybe$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Box$Box$String _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Box$Int _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Box$String _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Maybe$String _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$String _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call copyP x  ; Δ{}
  let _t0 = call copyP x  ; Δ{}
  let _t0 = call copyP$List$Maybe$String x  ; Δ{} · makes List$Maybe$String
  let _t0 = call copyP$List$Maybe$String x  ; Δ{} · makes List$Maybe$String
  let _t0 = call copyP$Maybe$List$Int x  ; Δ{} · makes Maybe$List$Int
  let _t0 = call le$Box$Box$String x y  ; Δ{}
  let _t0 = call showListItems$Box$Box$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Box$Box$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Box$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Box$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Box$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Box$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Maybe$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Maybe$List$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Maybe$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Maybe$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$List$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Maybe$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Box "b"  ; Δ{} · makes Box$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_len a  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call sortByTake$$hoflam10 _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
  let _t1 = call sortTake$Box$Box$String _t0 xs  ; Δ{} · makes tuple2$List$Box$Box$String$List$Box$Box$String
  let _t1 = call sortTake$Box$Int _t0 xs  ; Δ{} · makes tuple2$List$Box$Int$List$Box$Int
  let _t1 = call sortTake$Box$String _t0 xs  ; Δ{} · makes tuple2$List$Box$String$List$Box$String
  let _t1 = con Box _t0  ; Δ{_t0} · moves{_t0} · makes Box$Box$String
  let _t1 = con Nil  ; Δ{_t0} · makes List$List$Maybe$String
  let _t1 = con Nil  ; Δ{_t0} · makes List$Maybe$List$Int
  let _t1 = con Nil  ; Δ{}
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
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_len b  ; Δ{}
  let _t10 = call sort$Box$Box$String _t9  ; Δ{_t9} · moves{_t9} · makes List$Box$Box$String
  let _t11 = call show$List$Box$Box$String$own0 _t10  ; Δ{_t10} · moves{_t10} · makes String
  let _t12 = putStrLn _t11  ; Δ{_t11}
  let _t2 = con Box "a"  ; Δ{_t1} · makes Box$String
  let _t2 = con Cons x _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$List$Maybe$String
  let _t2 = con Cons x _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Maybe$List$Int
  let _t2 = con Cons x _t1  ; Δ{}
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
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Box _t2  ; Δ{_t1 _t2} · moves{_t2} · makes Box$Box$String
  let _t4 = con Box "c"  ; Δ{_t1 _t3} · makes Box$String
  let _t5 = con Box _t4  ; Δ{_t1 _t3 _t4} · moves{_t4} · makes Box$Box$String
  let _t6 = con Nil  ; Δ{_t1 _t3 _t5} · makes List$Box$Box$String
  let _t7 = con Cons _t5 _t6  ; Δ{_t1 _t3 _t5 _t6} · moves{_t5 _t6} · makes List$Box$Box$String
  let _t8 = con Cons _t3 _t7  ; Δ{_t1 _t3 _t7} · moves{_t3 _t7} · makes List$Box$Box$String
  let _t9 = con Cons _t1 _t8  ; Δ{_t1 _t8} · moves{_t1 _t8} · makes List$Box$Box$String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
  ret $aliascopy3  ; Δ{$aliascopy3} · moves{$aliascopy3}
  ret $aliascopy4  ; Δ{$aliascopy4} · moves{$aliascopy4}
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
  ret 0  ; Δ{}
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call <=$Int _t0 _t1  ; Δ{}
  ret call axion_drop_Box$String _dd0  ; Δ{}
  ret call le$Int x y  ; Δ{}
  ret call replicate 2 x  ; Δ{} · makes List
  ret call replicate$Box$Box$String 2 x  ; Δ{} · makes List$Box$Box$String
  ret call replicate$Box$Box$String$own1 2 x  ; Δ{} · makes List$Box$Box$String
  ret call replicate$String 2 x  ; Δ{} · makes List$String
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t12 of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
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
  ret case xs of
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$List$Maybe$String
  ret con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$Maybe$List$Int
  ret con Cons _t0 _t2  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret tuple _t0 x  ; Δ{_t0} · moves{_t0} · makes heap
  ret tuple _t0 x  ; Δ{} · makes heap
  ret x  ; Δ{}
  ret x  ; Δ{}
<=$Int x y  =
axion_drop_Array _p  =
axion_drop_Box$Box$String _p  =
axion_drop_Box$Int _p  =
axion_drop_Box$String _p  =
axion_drop_List _p  =
axion_drop_List$Box$Box$String _p  =
axion_drop_List$Box$Int _p  =
axion_drop_List$Box$String _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Maybe$List$Int _p  =
axion_drop_List$List$Maybe$String _p  =
axion_drop_List$Maybe$List$Int _p  =
axion_drop_List$Maybe$String _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$List$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_tuple2$List$Box$Box$String$List$Box$Box$String _p  =
axion_drop_tuple2$List$Box$Box$String$List$Box$Box$String_skip_0 _p  =
axion_drop_tuple2$List$Box$Int$List$Box$Int _p  =
axion_drop_tuple2$List$Box$Int$List$Box$Int_skip_0 _p  =
axion_drop_tuple2$List$Box$String$List$Box$String _p  =
axion_drop_tuple2$List$Box$String$List$Box$String_skip_0 _p  =
axion_drop_tuple2$List$Maybe$String$List$Maybe$String _p  =
axion_drop_tuple2$List$String$List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_0 _p  =
copyP x  =
copyP$List$Maybe$String x  =
copyP$Maybe$List$Int x  =
dupBoth x  =
dupBoth$List$Maybe$String x  =
dupOrd x  =
dupOrd$Box$Box$String x  =
dupOrd$Box$Box$String$own0 x  =
dupOrd$String x  =
firstLe$Box$Int xs  =
firstLe$Box$Int$own0 xs  =
hoflam10 a b  =
le$Box$Box$String x y  =
le$Box$Int x y  =
le$Box$Int$own0 x y  =
le$Box$Int$own0_1 x y  =
le$Box$Int$own1 x y  =
le$Box$String x y  =
le$Int x y  =
le$String x y  =
main  =
maxOf$Box$Box$String x y  =
replicate n x  =
replicate$Box$Box$String n x  =
replicate$Box$Box$String$own1 n x  =
replicate$List$Maybe$List$Int n x  =
replicate$List$Maybe$List$Int$own1 n x  =
replicate$String n x  =
replicateElemCopy x  =
replicateElemCopy$Box$Box$String x  =
replicateElemCopy$List$Maybe$List$Int x  =
replicateElemCopy$String x  =
show$Bool x  =
show$Box$Box$String x  =
show$Box$Box$String$own0 x  =
show$Box$Int x  =
show$Box$Int$own0 x  =
show$Box$String x  =
show$Box$String$own0 x  =
show$Int x  =
show$List$Box$Box$String xs  =
show$List$Box$Box$String$own0 xs  =
show$List$Box$Int xs  =
show$List$Box$Int$own0 xs  =
show$List$Box$String xs  =
show$List$Box$String$own0 xs  =
show$List$List$Maybe$List$Int xs  =
show$List$List$Maybe$List$Int$own0 xs  =
show$List$List$Maybe$String xs  =
show$List$List$Maybe$String$own0 xs  =
show$List$Maybe$List$Int xs  =
show$List$Maybe$List$Int$own0 xs  =
show$List$Maybe$String xs  =
show$List$Maybe$String$own0 xs  =
show$List$String xs  =
show$List$String$own0 xs  =
show$Maybe$List$Int x  =
show$Maybe$List$Int$own0 x  =
show$Maybe$String x  =
show$Maybe$String$own0 x  =
show$String s  =
showArg$Box$String x  =
showArg$Box$String$own0 x  =
showArg$Int x  =
showArg$List$Int xs  =
showArg$List$Int$own0 xs  =
showArg$String s  =
showListItems$Box$Box$String xs  =
showListItems$Box$Box$String$own0 xs  =
showListItems$Box$Int xs  =
showListItems$Box$Int$own0 xs  =
showListItems$Box$String xs  =
showListItems$Box$String$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showListItems$List$Maybe$List$Int xs  =
showListItems$List$Maybe$List$Int$own0 xs  =
showListItems$List$Maybe$String xs  =
showListItems$List$Maybe$String$own0 xs  =
showListItems$Maybe$List$Int xs  =
showListItems$Maybe$List$Int$own0 xs  =
showListItems$Maybe$String xs  =
showListItems$Maybe$String$own0 xs  =
showListItems$String xs  =
showListItems$String$own0 xs  =
sort$Box$Box$String xs  =
sort$Box$Int xs  =
sort$Box$String xs  =
sortBy$$hoflam10 xs  =
sortByMerge$$hoflam10 xs ys  =
sortByMergeL$$hoflam10 x xt ys  =
sortByMergeR$$hoflam10 y yt xs  =
sortByTake$$hoflam10 n xs  =
sortLeaf$Box$Box$String n xs  =
sortLeaf$Box$Int n xs  =
sortLeaf$Box$String n xs  =
sortLeaf$String n xs  =
sortLength xs n  =
sortMerge$Box$Box$String xs ys  =
sortMerge$Box$Int xs ys  =
sortMerge$Box$String xs ys  =
sortMergeL$Box$Box$String x xt ys  =
sortMergeL$Box$Int x xt ys  =
sortMergeL$Box$String x xt ys  =
sortMergeR$Box$Box$String y yt xs  =
sortMergeR$Box$Int y yt xs  =
sortMergeR$Box$String y yt xs  =
sortTake$Box$Box$String n xs  =
sortTake$Box$Int n xs  =
sortTake$Box$String n xs  =
twice x  =
twice$List$Maybe$String x  =
twice$Maybe$List$Int x  =

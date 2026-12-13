

























































































































                          drop _t141 : String
                          let _d1000000 = putStrLn _t141  ; Δ{_t141}
                          let _t127 = con Nil  ; Δ{} · makes List$Int
                          let _t128 = con Nil  ; Δ{_t127} · makes List$Int
                          let _t129 = con Cons 2 _t128  ; Δ{_t127 _t128} · moves{_t128} · makes List$Int
                          let _t130 = con Cons 1 _t129  ; Δ{_t127 _t129} · moves{_t129} · makes List$Int
                          let _t131 = con Nil  ; Δ{_t127 _t130} · makes List$Int
                          let _t132 = con Cons 3 _t131  ; Δ{_t127 _t130 _t131} · moves{_t131} · makes List$Int
                          let _t133 = con Nil  ; Δ{_t127 _t130 _t132} · makes List$Int
                          let _t134 = con Cons 9 _t133  ; Δ{_t127 _t130 _t132 _t133} · moves{_t133} · makes List$Int
                          let _t135 = con Cons 1 _t134  ; Δ{_t127 _t130 _t132 _t134} · moves{_t134} · makes List$Int
                          let _t136 = con Nil  ; Δ{_t127 _t130 _t132 _t135} · makes List$List$Int
                          let _t137 = con Cons _t135 _t136  ; Δ{_t127 _t130 _t132 _t135 _t136} · moves{_t135 _t136} · makes List$List$Int
                          let _t138 = con Cons _t132 _t137  ; Δ{_t127 _t130 _t132 _t137} · moves{_t132 _t137} · makes List$List$Int
                          let _t139 = con Cons _t130 _t138  ; Δ{_t127 _t130 _t138} · moves{_t130 _t138} · makes List$List$Int
                          let _t140 = call maxOr$List$Int$own0_1 _t127 _t139  ; Δ{_t127 _t139} · moves{_t127 _t139} · makes List$Int
                          let _t141 = call show$List$Int$own0 _t140  ; Δ{_t140} · moves{_t140} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t107 : String
                      drop _t111 : String
                      drop _t121 : String
                      drop _t122 : String
                      drop _t123 : String
                      drop _t124 : String
                      drop _t125 : String
                      let _t100 = con Nil  ; Δ{} · makes List$Int
                      let _t101 = con Cons 2 _t100  ; Δ{_t100} · moves{_t100} · makes List$Int
                      let _t102 = con Cons 1 _t101  ; Δ{_t101} · moves{_t101} · makes List$Int
                      let _t103 = con Nil  ; Δ{_t102} · makes List$Int
                      let _t104 = con Cons 2 _t103  ; Δ{_t102 _t103} · moves{_t103} · makes List$Int
                      let _t105 = con Cons 1 _t104  ; Δ{_t102 _t104} · moves{_t104} · makes List$Int
                      let _t106 = call <=$List$Int$own0_1 _t102 _t105  ; Δ{_t102 _t105} · moves{_t102 _t105}
                      let _t107 = call show$Bool _t106  ; Δ{} · makes String
                      let _t108 = con Just 3  ; Δ{_t107} · makes Maybe$Int
                      let _t109 = con Nothing  ; Δ{_t107 _t108} · makes Maybe$Int
                      let _t110 = call >=$Maybe$Int$own0_1 _t108 _t109  ; Δ{_t107 _t108 _t109} · moves{_t108 _t109}
                      let _t111 = call show$Bool _t110  ; Δ{_t107} · makes String
                      let _t112 = con Nil  ; Δ{_t107 _t111} · makes List$Int
                      let _t113 = con Cons 1 _t112  ; Δ{_t107 _t111 _t112} · moves{_t112} · makes List$Int
                      let _t114 = con Nil  ; Δ{_t107 _t111 _t113} · makes List$List$Int
                      let _t115 = con Cons _t113 _t114  ; Δ{_t107 _t111 _t113 _t114} · moves{_t113 _t114} · makes List$List$Int
                      let _t116 = con Nil  ; Δ{_t107 _t111 _t115} · makes List$Int
                      let _t117 = con Cons 1 _t116  ; Δ{_t107 _t111 _t115 _t116} · moves{_t116} · makes List$Int
                      let _t118 = con Nil  ; Δ{_t107 _t111 _t115 _t117} · makes List$List$Int
                      let _t119 = con Cons _t117 _t118  ; Δ{_t107 _t111 _t115 _t117 _t118} · moves{_t117 _t118} · makes List$List$Int
                      let _t120 = call /=$List$List$Int$own0_1 _t115 _t119  ; Δ{_t107 _t111 _t115 _t119} · moves{_t115 _t119}
                      let _t121 = call show$Bool _t120  ; Δ{_t107 _t111} · makes String
                      let _t122 = rtcall axion_strcat " " _t121  ; Δ{_t107 _t111 _t121} · makes String
                      let _t123 = rtcall axion_strcat _t111 _t122  ; Δ{_t107 _t111 _t122} · makes String
                      let _t124 = rtcall axion_strcat " " _t123  ; Δ{_t107 _t123} · makes String
                      let _t125 = rtcall axion_strcat _t107 _t124  ; Δ{_t107 _t124} · makes String
                      let _t126 = putStrLn _t125  ; Δ{_t125}
                      ret case _t126 of
                    _ ->
                  drop _t71 : String
                  drop _t80 : String
                  drop _t88 : String
                  drop _t92 : String
                  drop _t93 : String
                  drop _t94 : String
                  drop _t95 : String
                  drop _t96 : String
                  drop _t97 : String
                  drop _t98 : String
                  let _t63 = con Nil  ; Δ{} · makes List$Int
                  let _t64 = con Cons 2 _t63  ; Δ{_t63} · moves{_t63} · makes List$Int
                  let _t65 = con Cons 1 _t64  ; Δ{_t64} · moves{_t64} · makes List$Int
                  let _t66 = con Nil  ; Δ{_t65} · makes List$Int
                  let _t67 = con Cons 3 _t66  ; Δ{_t65 _t66} · moves{_t66} · makes List$Int
                  let _t68 = con Cons 2 _t67  ; Δ{_t65 _t67} · moves{_t67} · makes List$Int
                  let _t69 = con Cons 1 _t68  ; Δ{_t65 _t68} · moves{_t68} · makes List$Int
                  let _t70 = call le$List$Int$own0_1 _t65 _t69  ; Δ{_t65 _t69} · moves{_t65 _t69}
                  let _t71 = call show$Bool _t70  ; Δ{} · makes String
                  let _t72 = con Nil  ; Δ{_t71} · makes List$Int
                  let _t73 = con Cons 3 _t72  ; Δ{_t71 _t72} · moves{_t72} · makes List$Int
                  let _t74 = con Cons 1 _t73  ; Δ{_t71 _t73} · moves{_t73} · makes List$Int
                  let _t75 = con Nil  ; Δ{_t71 _t74} · makes List$Int
                  let _t76 = con Cons 3 _t75  ; Δ{_t71 _t74 _t75} · moves{_t75} · makes List$Int
                  let _t77 = con Cons 2 _t76  ; Δ{_t71 _t74 _t76} · moves{_t76} · makes List$Int
                  let _t78 = con Cons 1 _t77  ; Δ{_t71 _t74 _t77} · moves{_t77} · makes List$Int
                  let _t79 = call le$List$Int$own0_1 _t74 _t78  ; Δ{_t71 _t74 _t78} · moves{_t74 _t78}
                  let _t80 = call show$Bool _t79  ; Δ{_t71} · makes String
                  let _t81 = con Nil  ; Δ{_t71 _t80} · makes List$Int
                  let _t82 = con Cons 2 _t81  ; Δ{_t71 _t80 _t81} · moves{_t81} · makes List$Int
                  let _t83 = con Cons 1 _t82  ; Δ{_t71 _t80 _t82} · moves{_t82} · makes List$Int
                  let _t84 = con Nil  ; Δ{_t71 _t80 _t83} · makes List$Int
                  let _t85 = con Cons 2 _t84  ; Δ{_t71 _t80 _t83 _t84} · moves{_t84} · makes List$Int
                  let _t86 = con Cons 1 _t85  ; Δ{_t71 _t80 _t83 _t85} · moves{_t85} · makes List$Int
                  let _t87 = call eq$List$Int$own0_1 _t83 _t86  ; Δ{_t71 _t80 _t83 _t86} · moves{_t83 _t86}
                  let _t88 = call show$Bool _t87  ; Δ{_t71 _t80} · makes String
                  let _t89 = con Just "x"  ; Δ{_t71 _t80 _t88} · makes Maybe$String
                  let _t90 = con Just "y"  ; Δ{_t71 _t80 _t88 _t89} · makes Maybe$String
                  let _t91 = call eq$Maybe$String$own0_1 _t89 _t90  ; Δ{_t71 _t80 _t88 _t89 _t90} · moves{_t89 _t90}
                  let _t92 = call show$Bool _t91  ; Δ{_t71 _t80 _t88} · makes String
                  let _t93 = rtcall axion_strcat " " _t92  ; Δ{_t71 _t80 _t88 _t92} · makes String
                  let _t94 = rtcall axion_strcat _t88 _t93  ; Δ{_t71 _t80 _t88 _t93} · makes String
                  let _t95 = rtcall axion_strcat " " _t94  ; Δ{_t71 _t80 _t94} · makes String
                  let _t96 = rtcall axion_strcat _t80 _t95  ; Δ{_t71 _t80 _t95} · makes String
                  let _t97 = rtcall axion_strcat " " _t96  ; Δ{_t71 _t96} · makes String
                  let _t98 = rtcall axion_strcat _t71 _t97  ; Δ{_t71 _t97} · makes String
                  let _t99 = putStrLn _t98  ; Δ{_t98}
                  ret case _t99 of
                _ ->
              drop _t61 : String
              drop a1 : List$Int
              drop a1 : List$Int
              drop b1 : List$Int
              drop b1 : List$Int
              let _t48 = con Nil  ; Δ{} · makes List$String
              let _t49 = con Cons "a" _t48  ; Δ{_t48} · moves{_t48} · makes List$String
              let _t50 = con Cons "b" _t49  ; Δ{_t49} · moves{_t49} · makes List$String
              let _t51 = con Nil  ; Δ{_t50} · makes List$String
              let _t52 = con Cons "a" _t51  ; Δ{_t50 _t51} · moves{_t51} · makes List$String
              let _t53 = con Nil  ; Δ{_t50 _t52} · makes List$String
              let _t54 = con Cons "c" _t53  ; Δ{_t50 _t52 _t53} · moves{_t53} · makes List$String
              let _t55 = con Cons "a" _t54  ; Δ{_t50 _t52 _t54} · moves{_t54} · makes List$String
              let _t56 = con Nil  ; Δ{_t50 _t52 _t55} · makes List$List$String
              let _t57 = con Cons _t55 _t56  ; Δ{_t50 _t52 _t55 _t56} · moves{_t55 _t56} · makes List$List$String
              let _t58 = con Cons _t52 _t57  ; Δ{_t50 _t52 _t57} · moves{_t52 _t57} · makes List$List$String
              let _t59 = con Cons _t50 _t58  ; Δ{_t50 _t58} · moves{_t50 _t58} · makes List$List$String
              let _t60 = call sort$List$String _t59  ; Δ{_t59} · moves{_t59} · makes List$List$String
              let _t61 = call show$List$List$String$own0 _t60  ; Δ{_t60} · moves{_t60} · makes String
              let _t62 = putStrLn _t61  ; Δ{_t61}
              ret 1  ; Δ{a0 b0}
              ret 1  ; Δ{a0}
              ret 1  ; Δ{b0}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret call le$List$Int a1 b1  ; Δ{}
              ret call le$List$Int$own0 a1 b1  ; Δ{a0 a1} · moves{a1}
              ret call le$List$Int$own0_1 a1 b1  ; Δ{a0 a1 b0 b1} · moves{a1 b1}
              ret call le$List$Int$own1 a1 b1  ; Δ{b0 b1} · moves{b1}
              ret call le$List$String a1 b1  ; Δ{}
              ret case _t62 of
            _ ->
            drop _t5 : tuple2$List$List$Int$List$List$Int skip{0 1}
            drop _t5 : tuple2$List$List$String$List$List$String skip{0 1}
            drop _t5 : tuple2$List$Maybe$List$Int$List$Maybe$List$Int skip{0 1}
            drop _t5 : tuple2$List$Maybe$String$List$Maybe$String skip{0 1}
            drop a1 : List$Int
            drop a1 : List$Int
            drop a1 : List$Int
            drop a1 : List$Int
            drop a1 : List$List$Int
            drop a1 : List$List$Int
            drop b1 : List$Int
            drop b1 : List$Int
            drop b1 : List$Int
            drop b1 : List$Int
            drop b1 : List$List$Int
            drop b1 : List$List$Int
            else
            else
            else
            else
            else
            let _t1 = call le$Int b0 a0  ; Δ{a0 a1 b0 b1}
            let _t1 = call le$Int b0 a0  ; Δ{a0 a1}
            let _t1 = call le$Int b0 a0  ; Δ{b0 b1}
            let _t1 = call le$Int b0 a0  ; Δ{}
            let _t1 = call le$String b0 a0  ; Δ{}
            let _t6 = call sortMerge$List$Int a b  ; Δ{_t2 _t5} · makes List$List$Int
            let _t6 = call sortMerge$List$String a b  ; Δ{_t2 _t5} · makes List$List$String
            let _t6 = call sortMerge$Maybe$List$Int a b  ; Δ{_t2 _t5} · makes List$Maybe$List$Int
            let _t6 = call sortMerge$Maybe$String a b  ; Δ{_t2 _t5} · makes List$Maybe$String
            ret 0  ; Δ{a0 b0}
            ret 0  ; Δ{a0 b0}
            ret 0  ; Δ{a0}
            ret 0  ; Δ{a0}
            ret 0  ; Δ{b0}
            ret 0  ; Δ{b0}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret call eq$List$Int a1 b1  ; Δ{}
            ret call eq$List$Int$own0 a1 b1  ; Δ{a0 a1} · moves{a1}
            ret call eq$List$Int$own0_1 a1 b1  ; Δ{a0 a1 b0 b1} · moves{a1 b1}
            ret call eq$List$Int$own1 a1 b1  ; Δ{b0 b1} · moves{b1}
            ret call eq$List$List$Int a1 b1  ; Δ{}
            ret call eq$List$List$Int$own0 a1 b1  ; Δ{a1} · moves{a1}
            ret call eq$List$List$Int$own0_1 a1 b1  ; Δ{a1 b1} · moves{a1 b1}
            ret call eq$List$List$Int$own1 a1 b1  ; Δ{b1} · moves{b1}
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          (b, r2) ->
          (b, r2) ->
          (b, r2) ->
          drop _t46 : String
          drop a0 : List$Int
          drop a0 : List$Int
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a1 : List$Int
          drop a1 : List$Int
          drop a1 : List$Int
          drop a1 : List$Int
          drop a1 : List$Int
          drop a1 : List$Int
          drop a1 : List$List$Int
          drop a1 : List$List$Int
          drop b0 : String
          drop b0 : String
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$List$Int
          drop x : List$List$Int
          drop x : List$List$Int
          drop x : List$List$Int
          drop x : Maybe$Int
          drop x : Maybe$Int
          drop x : Maybe$Int
          drop x : Maybe$Int
          drop x : Maybe$String
          drop x : Maybe$String
          drop x : Maybe$String
          drop x : Maybe$String
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$List$Int
          drop y : List$List$Int
          drop y : List$List$Int
          drop y : List$List$Int
          drop y : List$List$Int
          drop y : List$List$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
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
          let _d1000000 = call eq$String a0 b0  ; Δ{a0 b0}
          let _d1000000 = call eq$String a0 b0  ; Δ{a0}
          let _d1000000 = call eq$String a0 b0  ; Δ{b0}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call eq$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call eq$List$Int a0 b0  ; Δ{}
          let _t0 = call eq$List$Int$own0 a0 b0  ; Δ{a0 a1} · moves{a0}
          let _t0 = call eq$List$Int$own0_1 a0 b0  ; Δ{a0 a1 b0 b1} · moves{a0 b0}
          let _t0 = call eq$List$Int$own1 a0 b0  ; Δ{b0 b1} · moves{b0}
          let _t0 = call le$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call le$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call le$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call le$Int a0 b0  ; Δ{}
          let _t0 = call le$String a0 b0  ; Δ{}
          let _t30 = con Nil  ; Δ{} · makes List$Int
          let _t31 = con Cons 1 _t30  ; Δ{_t30} · moves{_t30} · makes List$Int
          let _t32 = con Cons 2 _t31  ; Δ{_t31} · moves{_t31} · makes List$Int
          let _t33 = con Just _t32  ; Δ{_t32} · moves{_t32} · makes Maybe$List$Int
          let _t34 = con Nil  ; Δ{_t33} · makes List$Int
          let _t35 = con Cons 1 _t34  ; Δ{_t33 _t34} · moves{_t34} · makes List$Int
          let _t36 = con Just _t35  ; Δ{_t33 _t35} · moves{_t35} · makes Maybe$List$Int
          let _t37 = con Nothing  ; Δ{_t33 _t36} · makes Maybe$List$Int
          let _t38 = con Nil  ; Δ{_t33 _t36 _t37} · makes List$Int
          let _t39 = con Just _t38  ; Δ{_t33 _t36 _t37 _t38} · moves{_t38} · makes Maybe$List$Int
          let _t40 = con Nil  ; Δ{_t33 _t36 _t37 _t39} · makes List$Maybe$List$Int
          let _t41 = con Cons _t39 _t40  ; Δ{_t33 _t36 _t37 _t39 _t40} · moves{_t39 _t40} · makes List$Maybe$List$Int
          let _t42 = con Cons _t37 _t41  ; Δ{_t33 _t36 _t37 _t41} · moves{_t37 _t41} · makes List$Maybe$List$Int
          let _t43 = con Cons _t36 _t42  ; Δ{_t33 _t36 _t42} · moves{_t36 _t42} · makes List$Maybe$List$Int
          let _t44 = con Cons _t33 _t43  ; Δ{_t33 _t43} · moves{_t33 _t43} · makes List$Maybe$List$Int
          let _t45 = call sort$Maybe$List$Int _t44  ; Δ{_t44} · moves{_t44} · makes List$Maybe$List$Int
          let _t46 = call show$List$Maybe$List$Int$own0 _t45  ; Δ{_t45} · moves{_t45} · makes String
          let _t47 = putStrLn _t46  ; Δ{_t46}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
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
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret 1  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret call eq$String a0 b0  ; Δ{}
          ret call le$Int a0 b0  ; Δ{a0 b0}
          ret call le$Int a0 b0  ; Δ{a0}
          ret call le$Int a0 b0  ; Δ{b0}
          ret call le$Int a0 b0  ; Δ{}
          ret call le$List$Int a0 b0  ; Δ{}
          ret call le$String a0 b0  ; Δ{}
          ret case _t47 of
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
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
        Just b0 ->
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
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t2 : tuple2$List$List$Int$List$List$Int skip{0 1}
        drop _t2 : tuple2$List$List$String$List$List$String skip{0 1}
        drop _t2 : tuple2$List$Maybe$List$Int$List$Maybe$List$Int skip{0 1}
        drop _t2 : tuple2$List$Maybe$String$List$Maybe$String skip{0 1}
        drop d : List$Int
        drop d : List$Int
        drop d : List$Int
        drop d : List$Int
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop y : List$Int
        drop y : List$Int
        let $aliascopy1 = call axion_copy_List$Int d  ; Δ{y ys} · makes List$Int
        let $aliascopy1 = call axion_copy_List$Int d  ; Δ{y ys} · makes List$Int
        let $aliascopy1 = call axion_copy_List$Int d  ; Δ{} · makes List$Int
        let $aliascopy1 = call axion_copy_List$Int d  ; Δ{} · makes List$Int
        let _t1 = call sortMergeR$List$Int y yt xt  ; Δ{x xt} · moves{xt} · makes List$List$Int
        let _t1 = call sortMergeR$List$Int y yt xt  ; Δ{y yt} · moves{y yt} · makes List$List$Int
        let _t1 = call sortMergeR$List$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$List$String
        let _t1 = call sortMergeR$List$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$List$String
        let _t1 = call sortMergeR$Maybe$List$Int y yt xt  ; Δ{x xt} · moves{xt} · makes List$Maybe$List$Int
        let _t1 = call sortMergeR$Maybe$List$Int y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Maybe$List$Int
        let _t1 = call sortMergeR$Maybe$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$Maybe$String
        let _t1 = call sortMergeR$Maybe$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Maybe$String
        let _t2 = call sortMergeL$List$Int x xt yt  ; Δ{x xt} · moves{x xt} · makes List$List$Int
        let _t2 = call sortMergeL$List$Int x xt yt  ; Δ{y yt} · moves{yt} · makes List$List$Int
        let _t2 = call sortMergeL$List$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$List$String
        let _t2 = call sortMergeL$List$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$List$String
        let _t2 = call sortMergeL$Maybe$List$Int x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Maybe$List$Int
        let _t2 = call sortMergeL$Maybe$List$Int x xt yt  ; Δ{y yt} · moves{yt} · makes List$Maybe$List$Int
        let _t2 = call sortMergeL$Maybe$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Maybe$String
        let _t2 = call sortMergeL$Maybe$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$Maybe$String
        let _t2 = con Nil  ; Δ{} · makes List$List$Int
        let _t2 = con Nil  ; Δ{} · makes List$List$String
        let _t2 = con Nil  ; Δ{} · makes List$Maybe$List$Int
        let _t2 = con Nil  ; Δ{} · makes List$Maybe$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$List$Int
        let _t3 = con Nil  ; Δ{_t2} · makes List$List$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$Maybe$List$Int
        let _t3 = con Nil  ; Δ{_t2} · makes List$Maybe$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$List$Int
        let _t4 = con Nil  ; Δ{x xt} · makes List$List$String
        let _t4 = con Nil  ; Δ{x xt} · makes List$Maybe$List$Int
        let _t4 = con Nil  ; Δ{x xt} · makes List$Maybe$String
        let _t5 = call sortTake$List$Int _t4 r  ; Δ{_t2} · makes tuple2$List$List$Int$List$List$Int
        let _t5 = call sortTake$List$String _t4 r  ; Δ{_t2} · makes tuple2$List$List$String$List$List$String
        let _t5 = call sortTake$Maybe$List$Int _t4 r  ; Δ{_t2} · makes tuple2$List$Maybe$List$Int$List$Maybe$List$Int
        let _t5 = call sortTake$Maybe$String _t4 r  ; Δ{_t2} · makes tuple2$List$Maybe$String$List$Maybe$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$List$Int
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$List$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Maybe$List$Int
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Maybe$String
        ret call maxOr$List$Int y ys  ; Δ{} · makes List$Int
        ret call maxOr$List$Int y ys  ; Δ{} · makes List$Int
        ret call maxOr$List$Int$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes List$Int
        ret call maxOr$List$Int$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes List$Int
        ret call maxOr$List$Int$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes List$Int
        ret call maxOr$List$Int$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes List$Int
        ret call maxOr$List$Int$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes List$Int
        ret call maxOr$List$Int$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes List$Int
        ret case _t5 of
        ret case _t5 of
        ret case _t5 of
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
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
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : tuple2$List$List$Int$List$List$Int skip{0}
      drop _t1 : tuple2$List$List$String$List$List$String skip{0}
      drop _t1 : tuple2$List$Maybe$List$Int$List$Maybe$List$Int skip{0}
      drop _t1 : tuple2$List$Maybe$String$List$Maybe$String skip{0}
      drop _t28 : String
      drop a0 : String
      drop d : List$Int
      drop d : List$Int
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
      drop xs : List$List$Int
      drop xs : List$List$String
      drop xs : List$Maybe$List$Int
      drop xs : List$Maybe$String
      drop y : String
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys : List$List$Int
      drop ys : List$List$String
      drop ys : List$Maybe$List$Int
      drop ys : List$Maybe$String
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
      let $aliascopy0 = call axion_copy_List$Int d  ; Δ{} · makes List$Int
      let $aliascopy0 = call axion_copy_List$Int d  ; Δ{} · makes List$Int
      let $aliascopy0 = call axion_copy_List$Int d  ; Δ{} · makes List$Int
      let $aliascopy0 = call axion_copy_List$Int d  ; Δ{} · makes List$Int
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call le$List$Int d y  ; Δ{y ys}
      let _t0 = call le$List$Int d y  ; Δ{y ys}
      let _t0 = call le$List$Int d y  ; Δ{}
      let _t0 = call le$List$Int d y  ; Δ{}
      let _t0 = call le$List$Int x y  ; Δ{x xt}
      let _t0 = call le$List$Int x y  ; Δ{y yt}
      let _t0 = call le$List$String x y  ; Δ{x xt}
      let _t0 = call le$List$String x y  ; Δ{y yt}
      let _t0 = call le$Maybe$List$Int x y  ; Δ{x xt}
      let _t0 = call le$Maybe$List$Int x y  ; Δ{y yt}
      let _t0 = call le$Maybe$String x y  ; Δ{x xt}
      let _t0 = call le$Maybe$String x y  ; Δ{y yt}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$List$String y  ; Δ{} · makes String
      let _t0 = call show$List$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Maybe$List$Int y  ; Δ{} · makes String
      let _t0 = call show$Maybe$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Maybe$String y  ; Δ{} · makes String
      let _t0 = call show$Maybe$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = call showArg$List$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$List$Int$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Maybe$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Maybe$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Maybe$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t20 = con Just "b"  ; Δ{} · makes Maybe$String
      let _t21 = con Nothing  ; Δ{_t20} · makes Maybe$String
      let _t22 = con Just "a"  ; Δ{_t20 _t21} · makes Maybe$String
      let _t23 = con Nil  ; Δ{_t20 _t21 _t22} · makes List$Maybe$String
      let _t24 = con Cons _t22 _t23  ; Δ{_t20 _t21 _t22 _t23} · moves{_t22 _t23} · makes List$Maybe$String
      let _t25 = con Cons _t21 _t24  ; Δ{_t20 _t21 _t24} · moves{_t21 _t24} · makes List$Maybe$String
      let _t26 = con Cons _t20 _t25  ; Δ{_t20 _t25} · moves{_t20 _t25} · makes List$Maybe$String
      let _t27 = call sort$Maybe$String _t26  ; Δ{_t26} · moves{_t26} · makes List$Maybe$String
      let _t28 = call show$List$Maybe$String$own0 _t27  ; Δ{_t27} · moves{_t27} · makes String
      let _t29 = putStrLn _t28  ; Δ{_t28}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$List$Int x xt ys  ; Δ{x xt} · moves{x xt} · makes List$List$Int
      ret call sortMergeL$List$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$List$String
      ret call sortMergeL$Maybe$List$Int x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Maybe$List$Int
      ret call sortMergeL$Maybe$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Maybe$String
      ret case _t29 of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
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
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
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
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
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
    Cons y yt ->
    Cons y yt ->
    Cons y yt ->
    Cons y yt ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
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
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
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
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$String _dd0  ; Δ{}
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
    let _t1 = con Nil  ; Δ{} · makes List$List$Int
    let _t1 = con Nil  ; Δ{} · makes List$List$String
    let _t1 = con Nil  ; Δ{} · makes List$Maybe$List$Int
    let _t1 = con Nil  ; Δ{} · makes List$Maybe$String
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = call sortTake$List$Int _t1 xs  ; Δ{} · makes tuple2$List$List$Int$List$List$Int
    let _t2 = call sortTake$List$String _t1 xs  ; Δ{} · makes tuple2$List$List$String$List$List$String
    let _t2 = call sortTake$Maybe$List$Int _t1 xs  ; Δ{} · makes tuple2$List$Maybe$List$Int$List$Maybe$List$Int
    let _t2 = call sortTake$Maybe$String _t1 xs  ; Δ{} · makes tuple2$List$Maybe$String$List$Maybe$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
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
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$List$String _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$Maybe$String _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortLeaf$List$Int n xs  ; Δ{} · makes tuple2$List$List$Int$List$List$Int
    ret call sortLeaf$List$String n xs  ; Δ{} · makes tuple2$List$List$String$List$List$String
    ret call sortLeaf$Maybe$List$Int n xs  ; Δ{} · makes tuple2$List$Maybe$List$Int$List$Maybe$List$Int
    ret call sortLeaf$Maybe$String n xs  ; Δ{} · makes tuple2$List$Maybe$String$List$Maybe$String
    ret case _t2 of
    ret case _t2 of
    ret case _t2 of
    ret case _t2 of
    ret case xs of
    ret case xs of
    ret case xs of
    ret case xs of
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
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
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a1 b1}
  ; Δ{a1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b1}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{y ys}
  ; Δ{y ys}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t18 : String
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
  let _dd0 = band _p 1  ; Δ{}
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
  let _dd1 = call axion_drop_List$List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Maybe$List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Maybe$List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Maybe$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Maybe$String _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$List$Int _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$List$String _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Maybe$List$Int _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Maybe$String _dd2  ; Δ{}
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
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call eq$List$List$Int x y  ; Δ{}
  let _t0 = call eq$List$List$Int$own0 x y  ; Δ{}
  let _t0 = call eq$List$List$Int$own0_1 x y  ; Δ{}
  let _t0 = call eq$List$List$Int$own1 x y  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$String$own0 xs  ; Δ{} · makes List$String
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
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call sortTake$List$Int _t0 xs  ; Δ{} · makes tuple2$List$List$Int$List$List$Int
  let _t1 = call sortTake$List$String _t0 xs  ; Δ{} · makes tuple2$List$List$String$List$List$String
  let _t1 = call sortTake$Maybe$List$Int _t0 xs  ; Δ{} · makes tuple2$List$Maybe$List$Int$List$Maybe$List$Int
  let _t1 = call sortTake$Maybe$String _t0 xs  ; Δ{} · makes tuple2$List$Maybe$String$List$Maybe$String
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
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
  let _t10 = con Cons 2 _t9  ; Δ{_t2 _t4 _t5 _t8 _t9} · moves{_t9} · makes List$Int
  let _t11 = con Nil  ; Δ{_t10 _t2 _t4 _t5 _t8} · makes List$List$Int
  let _t12 = con Cons _t10 _t11  ; Δ{_t10 _t11 _t2 _t4 _t5 _t8} · moves{_t10 _t11} · makes List$List$Int
  let _t13 = con Cons _t8 _t12  ; Δ{_t12 _t2 _t4 _t5 _t8} · moves{_t12 _t8} · makes List$List$Int
  let _t14 = con Cons _t5 _t13  ; Δ{_t13 _t2 _t4 _t5} · moves{_t13 _t5} · makes List$List$Int
  let _t15 = con Cons _t4 _t14  ; Δ{_t14 _t2 _t4} · moves{_t14 _t4} · makes List$List$Int
  let _t16 = con Cons _t2 _t15  ; Δ{_t15 _t2} · moves{_t15 _t2} · makes List$List$Int
  let _t17 = call sort$List$Int _t16  ; Δ{_t16} · moves{_t16} · makes List$List$Int
  let _t18 = call show$List$List$Int$own0 _t17  ; Δ{_t17} · moves{_t17} · makes String
  let _t19 = putStrLn _t18  ; Δ{_t18}
  let _t2 = con Cons 3 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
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
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t5 = con Nil  ; Δ{_t2 _t4} · makes List$Int
  let _t6 = con Nil  ; Δ{_t2 _t4 _t5} · makes List$Int
  let _t7 = con Cons 0 _t6  ; Δ{_t2 _t4 _t5 _t6} · moves{_t6} · makes List$Int
  let _t8 = con Cons 2 _t7  ; Δ{_t2 _t4 _t5 _t7} · moves{_t7} · makes List$Int
  let _t9 = con Nil  ; Δ{_t2 _t4 _t5 _t8} · makes List$Int
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 0  ; Δ{}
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call le$List$Int x y  ; Δ{}
  ret call le$List$Int$own0 x y  ; Δ{}
  ret call le$List$Int$own0_1 x y  ; Δ{}
  ret call le$List$Int$own1 x y  ; Δ{}
  ret call le$Maybe$Int y x  ; Δ{}
  ret call le$Maybe$Int$own0 y x  ; Δ{}
  ret call le$Maybe$Int$own0_1 y x  ; Δ{}
  ret call le$Maybe$Int$own1 y x  ; Δ{}
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t19 of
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
  ret case ys of
  ret case ys of
  ret case ys of
  ret case ys of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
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
  ret if _t1 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
/=$List$List$Int x y  =
/=$List$List$Int$own0 x y  =
/=$List$List$Int$own0_1 x y  =
/=$List$List$Int$own1 x y  =
<=$List$Int x y  =
<=$List$Int$own0 x y  =
<=$List$Int$own0_1 x y  =
<=$List$Int$own1 x y  =
>=$Maybe$Int x y  =
>=$Maybe$Int$own0 x y  =
>=$Maybe$Int$own0_1 x y  =
>=$Maybe$Int$own1 x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$List$String _p  =
axion_drop_List$Maybe$List$Int _p  =
axion_drop_List$Maybe$String _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$List$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_tuple2$List$List$Int$List$List$Int _p  =
axion_drop_tuple2$List$List$Int$List$List$Int_skip_0 _p  =
axion_drop_tuple2$List$List$String$List$List$String _p  =
axion_drop_tuple2$List$List$String$List$List$String_skip_0 _p  =
axion_drop_tuple2$List$Maybe$List$Int$List$Maybe$List$Int _p  =
axion_drop_tuple2$List$Maybe$List$Int$List$Maybe$List$Int_skip_0 _p  =
axion_drop_tuple2$List$Maybe$String$List$Maybe$String _p  =
axion_drop_tuple2$List$Maybe$String$List$Maybe$String_skip_0 _p  =
eq$Int x y  =
eq$List$Int x y  =
eq$List$Int$own0 x y  =
eq$List$Int$own0_1 x y  =
eq$List$Int$own1 x y  =
eq$List$List$Int x y  =
eq$List$List$Int$own0 x y  =
eq$List$List$Int$own0_1 x y  =
eq$List$List$Int$own1 x y  =
eq$Maybe$String x y  =
eq$Maybe$String$own0 x y  =
eq$Maybe$String$own0_1 x y  =
eq$Maybe$String$own1 x y  =
eq$String x y  =
le$Int x y  =
le$List$Int x y  =
le$List$Int$own0 x y  =
le$List$Int$own0_1 x y  =
le$List$Int$own1 x y  =
le$List$String x y  =
le$Maybe$Int x y  =
le$Maybe$Int$own0 x y  =
le$Maybe$Int$own0_1 x y  =
le$Maybe$Int$own1 x y  =
le$Maybe$List$Int x y  =
le$Maybe$String x y  =
le$String x y  =
main  =
maxOr$List$Int d xs  =
maxOr$List$Int$own0 d xs  =
maxOr$List$Int$own0_1 d xs  =
maxOr$List$Int$own1 d xs  =
show$Bool x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$List$List$Int xs  =
show$List$List$Int$own0 xs  =
show$List$List$String xs  =
show$List$List$String$own0 xs  =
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
showArg$List$Int xs  =
showArg$List$Int$own0 xs  =
showArg$String s  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showListItems$List$Int xs  =
showListItems$List$Int$own0 xs  =
showListItems$List$String xs  =
showListItems$List$String$own0 xs  =
showListItems$Maybe$List$Int xs  =
showListItems$Maybe$List$Int$own0 xs  =
showListItems$Maybe$String xs  =
showListItems$Maybe$String$own0 xs  =
showListItems$String xs  =
showListItems$String$own0 xs  =
sort$List$Int xs  =
sort$List$String xs  =
sort$Maybe$List$Int xs  =
sort$Maybe$String xs  =
sortLeaf$List$Int n xs  =
sortLeaf$List$String n xs  =
sortLeaf$Maybe$List$Int n xs  =
sortLeaf$Maybe$String n xs  =
sortLength xs n  =
sortMerge$List$Int xs ys  =
sortMerge$List$String xs ys  =
sortMerge$Maybe$List$Int xs ys  =
sortMerge$Maybe$String xs ys  =
sortMergeL$List$Int x xt ys  =
sortMergeL$List$String x xt ys  =
sortMergeL$Maybe$List$Int x xt ys  =
sortMergeL$Maybe$String x xt ys  =
sortMergeR$List$Int y yt xs  =
sortMergeR$List$String y yt xs  =
sortMergeR$Maybe$List$Int y yt xs  =
sortMergeR$Maybe$String y yt xs  =
sortTake$List$Int n xs  =
sortTake$List$String n xs  =
sortTake$Maybe$List$Int n xs  =
sortTake$Maybe$String n xs  =

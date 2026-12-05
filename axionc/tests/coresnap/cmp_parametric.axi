


































































































































                      drop _t131 : String
                      drop _t139 : String
                      drop _t140 : String
                      drop _t141 : String
                      let _d1000000 = putStrLn _t141  ; Δ{_t141}
                      let _t128 = con Box "q"  ; Δ{} · makes Box$String
                      let _t129 = con Box "q"  ; Δ{_t128} · makes Box$String
                      let _t130 = call sameE$String$own0_1 _t128 _t129  ; Δ{_t128 _t129} · moves{_t128 _t129}
                      let _t131 = call show$Bool _t130  ; Δ{} · makes String
                      let _t132 = con Nil  ; Δ{_t131} · makes List$Int
                      let _t133 = con Cons 1 _t132  ; Δ{_t131 _t132} · moves{_t132} · makes List$Int
                      let _t134 = con Box _t133  ; Δ{_t131 _t133} · moves{_t133} · makes Box$List$Int
                      let _t135 = con Nil  ; Δ{_t131 _t134} · makes List$Int
                      let _t136 = con Cons 2 _t135  ; Δ{_t131 _t134 _t135} · moves{_t135} · makes List$Int
                      let _t137 = con Box _t136  ; Δ{_t131 _t134 _t136} · moves{_t136} · makes Box$List$Int
                      let _t138 = call sameE$List$Int$own0_1 _t134 _t137  ; Δ{_t131 _t134 _t137} · moves{_t134 _t137}
                      let _t139 = call show$Bool _t138  ; Δ{_t131} · makes String
                      let _t140 = rtcall axion_strcat " " _t139  ; Δ{_t131 _t139} · makes String
                      let _t141 = rtcall axion_strcat _t131 _t140  ; Δ{_t131 _t140} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t112 : String
                  drop _t116 : String
                  drop _t122 : String
                  drop _t123 : String
                  drop _t124 : String
                  drop _t125 : String
                  drop _t126 : String
                  let _t109 = con P 1 2  ; Δ{} · makes P
                  let _t110 = con P 1 2  ; Δ{_t109} · makes P
                  let _t111 = call eq$P$own0_1 _t109 _t110  ; Δ{_t109 _t110} · moves{_t109 _t110}
                  let _t112 = call show$Bool _t111  ; Δ{} · makes String
                  let _t113 = con P 1 2  ; Δ{_t112} · makes P
                  let _t114 = con P 1 3  ; Δ{_t112 _t113} · makes P
                  let _t115 = call lt$P$own0_1 _t113 _t114  ; Δ{_t112 _t113 _t114} · moves{_t113 _t114}
                  let _t116 = call show$Bool _t115  ; Δ{_t112} · makes String
                  let _t117 = con P 2 0  ; Δ{_t112 _t116} · makes P
                  let _t118 = con Just _t117  ; Δ{_t112 _t116 _t117} · moves{_t117} · makes Maybe$P
                  let _t119 = con P 1 9  ; Δ{_t112 _t116 _t118} · makes P
                  let _t120 = con Just _t119  ; Δ{_t112 _t116 _t118 _t119} · moves{_t119} · makes Maybe$P
                  let _t121 = call gt$Maybe$P$own0_1 _t118 _t120  ; Δ{_t112 _t116 _t118 _t120} · moves{_t118 _t120}
                  let _t122 = call show$Bool _t121  ; Δ{_t112 _t116} · makes String
                  let _t123 = rtcall axion_strcat " " _t122  ; Δ{_t112 _t116 _t122} · makes String
                  let _t124 = rtcall axion_strcat _t116 _t123  ; Δ{_t112 _t116 _t123} · makes String
                  let _t125 = rtcall axion_strcat " " _t124  ; Δ{_t112 _t124} · makes String
                  let _t126 = rtcall axion_strcat _t112 _t125  ; Δ{_t112 _t125} · makes String
                  let _t127 = putStrLn _t126  ; Δ{_t126}
                  ret case _t127 of
                _ ->
              drop _t101 : String
              drop _t102 : String
              drop _t103 : String
              drop _t104 : String
              drop _t105 : String
              drop _t106 : String
              drop _t107 : String
              drop _t84 : String
              drop _t90 : String
              drop _t97 : String
              drop a1 : List$Int
              drop a1 : List$Int
              drop a1 : List$String
              drop a1 : List$String
              drop b1 : List$Int
              drop b1 : List$Int
              drop b1 : List$String
              drop b1 : List$String
              drop x : P
              drop x : P
              drop x : P
              drop x : P
              drop y : P
              drop y : P
              drop y : P
              drop y : P
              let _t100 = call grt$Box$Int$own0_1 _t98 _t99  ; Δ{_t84 _t90 _t97 _t98 _t99} · moves{_t98 _t99}
              let _t101 = call show$Bool _t100  ; Δ{_t84 _t90 _t97} · makes String
              let _t102 = rtcall axion_strcat " " _t101  ; Δ{_t101 _t84 _t90 _t97} · makes String
              let _t103 = rtcall axion_strcat _t97 _t102  ; Δ{_t102 _t84 _t90 _t97} · makes String
              let _t104 = rtcall axion_strcat " " _t103  ; Δ{_t103 _t84 _t90} · makes String
              let _t105 = rtcall axion_strcat _t90 _t104  ; Δ{_t104 _t84 _t90} · makes String
              let _t106 = rtcall axion_strcat " " _t105  ; Δ{_t105 _t84} · makes String
              let _t107 = rtcall axion_strcat _t84 _t106  ; Δ{_t106 _t84} · makes String
              let _t108 = putStrLn _t107  ; Δ{_t107}
              let _t77 = con Nil  ; Δ{} · makes List$Int
              let _t78 = con Cons 1 _t77  ; Δ{_t77} · moves{_t77} · makes List$Int
              let _t79 = con Box _t78  ; Δ{_t78} · moves{_t78} · makes Box$List$Int
              let _t80 = con Nil  ; Δ{_t79} · makes List$Int
              let _t81 = con Cons 1 _t80  ; Δ{_t79 _t80} · moves{_t80} · makes List$Int
              let _t82 = con Box _t81  ; Δ{_t79 _t81} · moves{_t81} · makes Box$List$Int
              let _t83 = call sameB$List$Int$own0_1 _t79 _t82  ; Δ{_t79 _t82} · moves{_t79 _t82}
              let _t84 = call show$Bool _t83  ; Δ{} · makes String
              let _t85 = con Nil  ; Δ{_t84} · makes List$String
              let _t86 = con Cons "a" _t85  ; Δ{_t84 _t85} · moves{_t85} · makes List$String
              let _t87 = con Nil  ; Δ{_t84 _t86} · makes List$String
              let _t88 = con Cons "b" _t87  ; Δ{_t84 _t86 _t87} · moves{_t87} · makes List$String
              let _t89 = call lessL$String$own0_1 _t86 _t88  ; Δ{_t84 _t86 _t88} · moves{_t86 _t88}
              let _t90 = call show$Bool _t89  ; Δ{_t84} · makes String
              let _t91 = con Nil  ; Δ{_t84 _t90} · makes List$Int
              let _t92 = con Cons 3 _t91  ; Δ{_t84 _t90 _t91} · moves{_t91} · makes List$Int
              let _t93 = con Nil  ; Δ{_t84 _t90 _t92} · makes List$Int
              let _t94 = con Cons 9 _t93  ; Δ{_t84 _t90 _t92 _t93} · moves{_t93} · makes List$Int
              let _t95 = con Cons 2 _t94  ; Δ{_t84 _t90 _t92 _t94} · moves{_t94} · makes List$Int
              let _t96 = call grt$List$Int$own0_1 _t92 _t95  ; Δ{_t84 _t90 _t92 _t95} · moves{_t92 _t95}
              let _t97 = call show$Bool _t96  ; Δ{_t84 _t90} · makes String
              let _t98 = con Box 1  ; Δ{_t84 _t90 _t97} · makes Box$Int
              let _t99 = con Box 1  ; Δ{_t84 _t90 _t97 _t98} · makes Box$Int
              ret 1  ; Δ{a0 b0}
              ret 1  ; Δ{a0}
              ret 1  ; Δ{b0}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret call le$Int a1 b1  ; Δ{}
              ret call le$Int a1 b1  ; Δ{}
              ret call le$Int a1 b1  ; Δ{}
              ret call le$Int a1 b1  ; Δ{}
              ret call le$List$Int a1 b1  ; Δ{}
              ret call le$List$Int$own0 a1 b1  ; Δ{a0 a1} · moves{a1}
              ret call le$List$Int$own0_1 a1 b1  ; Δ{a0 a1 b0 b1} · moves{a1 b1}
              ret call le$List$Int$own1 a1 b1  ; Δ{b0 b1} · moves{b1}
              ret call le$List$String a1 b1  ; Δ{}
              ret call le$List$String$own0 a1 b1  ; Δ{a1} · moves{a1}
              ret call le$List$String$own0_1 a1 b1  ; Δ{a1 b1} · moves{a1 b1}
              ret call le$List$String$own1 a1 b1  ; Δ{b1} · moves{b1}
              ret case _t108 of
            _ ->
            drop a0 : String
            drop a0 : String
            drop a0 : String
            drop a0 : String
            drop a1 : List$Int
            drop a1 : List$Int
            drop a1 : List$Int
            drop a1 : List$Int
            drop a1 : List$List$Int
            drop a1 : List$List$Int
            drop a1 : List$String
            drop a1 : List$String
            drop b0 : String
            drop b0 : String
            drop b0 : String
            drop b0 : String
            drop b1 : List$Int
            drop b1 : List$Int
            drop b1 : List$Int
            drop b1 : List$Int
            drop b1 : List$List$Int
            drop b1 : List$List$Int
            drop b1 : List$String
            drop b1 : List$String
            drop x : P
            drop x : P
            drop x : P
            drop x : P
            drop x : P
            drop x : P
            drop y : P
            drop y : P
            drop y : P
            drop y : P
            drop y : P
            drop y : P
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
            let _t1 = call le$Int b0 a0  ; Δ{a0 a1 b0 b1}
            let _t1 = call le$Int b0 a0  ; Δ{a0 a1}
            let _t1 = call le$Int b0 a0  ; Δ{b0 b1}
            let _t1 = call le$Int b0 a0  ; Δ{x y}
            let _t1 = call le$Int b0 a0  ; Δ{x}
            let _t1 = call le$Int b0 a0  ; Δ{y}
            let _t1 = call le$Int b0 a0  ; Δ{}
            let _t1 = call le$Int b0 a0  ; Δ{}
            let _t1 = call le$String b0 a0  ; Δ{a0 a1 b0 b1}
            let _t1 = call le$String b0 a0  ; Δ{a0 a1}
            let _t1 = call le$String b0 a0  ; Δ{b0 b1}
            let _t1 = call le$String b0 a0  ; Δ{}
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
            ret call eq$Int a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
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
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
          drop _t57 : String
          drop _t61 : String
          drop _t71 : String
          drop _t72 : String
          drop _t73 : String
          drop _t74 : String
          drop _t75 : String
          drop a0
          drop a0
          drop a0
          drop a0
          drop a0 : List$Int
          drop a0 : List$Int
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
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
          drop a1 : List$String
          drop a1 : List$String
          drop a1 : List$String
          drop a1 : List$String
          drop b0 : String
          drop b0 : String
          drop b0 : String
          drop b0 : String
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
          drop x : List$String
          drop x : List$String
          drop x : List$String
          drop x : List$String
          drop x : Maybe$Int
          drop x : Maybe$Int
          drop x : Maybe$Int
          drop x : Maybe$Int
          drop x : Maybe$P
          drop x : Maybe$P
          drop x : Maybe$P
          drop x : Maybe$P
          drop x : Maybe$String
          drop x : Maybe$String
          drop x : Maybe$String
          drop x : Maybe$String
          drop x : P
          drop x : P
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
          drop y
          drop y
          drop y
          drop y
          drop y : Box$Int
          drop y : Box$Int
          drop y : Box$String
          drop y : Box$String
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
          drop y : List$String
          drop y : List$String
          drop y : List$String
          drop y : List$String
          drop y : List$String
          drop y : List$String
          drop y : List$String
          drop y : List$String
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$Int
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$P
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : Maybe$String
          drop y : P
          drop y : P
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
          let _d1000000 = call eq$String a0 b0  ; Δ{a0 b0}
          let _d1000000 = call eq$String a0 b0  ; Δ{a0 b0}
          let _d1000000 = call eq$String a0 b0  ; Δ{a0}
          let _d1000000 = call eq$String a0 b0  ; Δ{a0}
          let _d1000000 = call eq$String a0 b0  ; Δ{b0}
          let _d1000000 = call eq$String a0 b0  ; Δ{b0}
          let _d1000000 = call le$String a0 b0  ; Δ{a0 b0}
          let _d1000000 = call le$String a0 b0  ; Δ{a0}
          let _d1000000 = call le$String a0 b0  ; Δ{b0}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call eq$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{x y}
          let _t0 = call eq$Int a0 b0  ; Δ{x}
          let _t0 = call eq$Int a0 b0  ; Δ{y}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call eq$List$Int a0 b0  ; Δ{}
          let _t0 = call eq$List$Int$own0 a0 b0  ; Δ{a0 a1} · moves{a0}
          let _t0 = call eq$List$Int$own0_1 a0 b0  ; Δ{a0 a1 b0 b1} · moves{a0 b0}
          let _t0 = call eq$List$Int$own1 a0 b0  ; Δ{b0 b1} · moves{b0}
          let _t0 = call le$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call le$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call le$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call le$Int a0 b0  ; Δ{x y}
          let _t0 = call le$Int a0 b0  ; Δ{x}
          let _t0 = call le$Int a0 b0  ; Δ{y}
          let _t0 = call le$Int a0 b0  ; Δ{}
          let _t0 = call le$Int a0 b0  ; Δ{}
          let _t0 = call le$String a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call le$String a0 b0  ; Δ{a0 a1}
          let _t0 = call le$String a0 b0  ; Δ{b0 b1}
          let _t0 = call le$String a0 b0  ; Δ{}
          let _t54 = con Just "x"  ; Δ{} · makes Maybe$String
          let _t55 = con Just "x"  ; Δ{_t54} · makes Maybe$String
          let _t56 = call eq$Maybe$String$own0_1 _t54 _t55  ; Δ{_t54 _t55} · moves{_t54 _t55}
          let _t57 = call show$Bool _t56  ; Δ{} · makes String
          let _t58 = con Nothing  ; Δ{_t57} · makes Maybe$Int
          let _t59 = con Just 1  ; Δ{_t57 _t58} · makes Maybe$Int
          let _t60 = call lt$Maybe$Int$own0_1 _t58 _t59  ; Δ{_t57 _t58 _t59} · moves{_t58 _t59}
          let _t61 = call show$Bool _t60  ; Δ{_t57} · makes String
          let _t62 = con Nil  ; Δ{_t57 _t61} · makes List$Int
          let _t63 = con Cons 1 _t62  ; Δ{_t57 _t61 _t62} · moves{_t62} · makes List$Int
          let _t64 = con Nil  ; Δ{_t57 _t61 _t63} · makes List$List$Int
          let _t65 = con Cons _t63 _t64  ; Δ{_t57 _t61 _t63 _t64} · moves{_t63 _t64} · makes List$List$Int
          let _t66 = con Nil  ; Δ{_t57 _t61 _t65} · makes List$Int
          let _t67 = con Cons 1 _t66  ; Δ{_t57 _t61 _t65 _t66} · moves{_t66} · makes List$Int
          let _t68 = con Nil  ; Δ{_t57 _t61 _t65 _t67} · makes List$List$Int
          let _t69 = con Cons _t67 _t68  ; Δ{_t57 _t61 _t65 _t67 _t68} · moves{_t67 _t68} · makes List$List$Int
          let _t70 = call eq$List$List$Int$own0_1 _t65 _t69  ; Δ{_t57 _t61 _t65 _t69} · moves{_t65 _t69}
          let _t71 = call show$Bool _t70  ; Δ{_t57 _t61} · makes String
          let _t72 = rtcall axion_strcat " " _t71  ; Δ{_t57 _t61 _t71} · makes String
          let _t73 = rtcall axion_strcat _t61 _t72  ; Δ{_t57 _t61 _t72} · makes String
          let _t74 = rtcall axion_strcat " " _t73  ; Δ{_t57 _t73} · makes String
          let _t75 = rtcall axion_strcat _t57 _t74  ; Δ{_t57 _t74} · makes String
          let _t76 = putStrLn _t75  ; Δ{_t75}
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
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 1  ; Δ{a0}
          ret 1  ; Δ{a0}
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
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret call eq$Int a0 b0  ; Δ{a0 b0}
          ret call eq$Int a0 b0  ; Δ{a0}
          ret call eq$Int a0 b0  ; Δ{b0}
          ret call eq$Int a0 b0  ; Δ{}
          ret call eq$List$Int a0 b0  ; Δ{}
          ret call eq$List$Int$own0 a0 b0  ; Δ{a0} · moves{a0}
          ret call eq$List$Int$own0_1 a0 b0  ; Δ{a0 b0} · moves{a0 b0}
          ret call eq$List$Int$own1 a0 b0  ; Δ{b0} · moves{b0}
          ret call eq$String a0 b0  ; Δ{}
          ret call eq$String a0 b0  ; Δ{}
          ret call le$Int a0 b0  ; Δ{a0 b0}
          ret call le$Int a0 b0  ; Δ{a0 b0}
          ret call le$Int a0 b0  ; Δ{a0}
          ret call le$Int a0 b0  ; Δ{a0}
          ret call le$Int a0 b0  ; Δ{b0}
          ret call le$Int a0 b0  ; Δ{b0}
          ret call le$Int a0 b0  ; Δ{}
          ret call le$Int a0 b0  ; Δ{}
          ret call le$P a0 b0  ; Δ{}
          ret call le$P$own0 a0 b0  ; Δ{a0} · moves{a0}
          ret call le$P$own0_1 a0 b0  ; Δ{a0 b0} · moves{a0 b0}
          ret call le$P$own1 a0 b0  ; Δ{b0} · moves{b0}
          ret call le$String a0 b0  ; Δ{}
          ret case _t76 of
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
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
        Box b0 ->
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
        Nothing ->
        Nothing ->
        Nothing ->
        Nothing ->
        P b0 b1 ->
        P b0 b1 ->
        P b0 b1 ->
        P b0 b1 ->
        P b0 b1 ->
        P b0 b1 ->
        P b0 b1 ->
        P b0 b1 ->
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
      drop _t24 : String
      drop _t32 : String
      drop _t39 : String
      drop _t46 : String
      drop _t47 : String
      drop _t48 : String
      drop _t49 : String
      drop _t50 : String
      drop _t51 : String
      drop _t52 : String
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
      let _t17 = con Nil  ; Δ{} · makes List$Int
      let _t18 = con Cons 2 _t17  ; Δ{_t17} · moves{_t17} · makes List$Int
      let _t19 = con Cons 1 _t18  ; Δ{_t18} · moves{_t18} · makes List$Int
      let _t20 = con Nil  ; Δ{_t19} · makes List$Int
      let _t21 = con Cons 2 _t20  ; Δ{_t19 _t20} · moves{_t20} · makes List$Int
      let _t22 = con Cons 1 _t21  ; Δ{_t19 _t21} · moves{_t21} · makes List$Int
      let _t23 = call eq$List$Int$own0_1 _t19 _t22  ; Δ{_t19 _t22} · moves{_t19 _t22}
      let _t24 = call show$Bool _t23  ; Δ{} · makes String
      let _t25 = con Nil  ; Δ{_t24} · makes List$Int
      let _t26 = con Cons 2 _t25  ; Δ{_t24 _t25} · moves{_t25} · makes List$Int
      let _t27 = con Cons 1 _t26  ; Δ{_t24 _t26} · moves{_t26} · makes List$Int
      let _t28 = con Nil  ; Δ{_t24 _t27} · makes List$Int
      let _t29 = con Cons 3 _t28  ; Δ{_t24 _t27 _t28} · moves{_t28} · makes List$Int
      let _t30 = con Cons 1 _t29  ; Δ{_t24 _t27 _t29} · moves{_t29} · makes List$Int
      let _t31 = call eq$List$Int$own0_1 _t27 _t30  ; Δ{_t24 _t27 _t30} · moves{_t27 _t30}
      let _t32 = call show$Bool _t31  ; Δ{_t24} · makes String
      let _t33 = con Nil  ; Δ{_t24 _t32} · makes List$Int
      let _t34 = con Cons 1 _t33  ; Δ{_t24 _t32 _t33} · moves{_t33} · makes List$Int
      let _t35 = con Nil  ; Δ{_t24 _t32 _t34} · makes List$Int
      let _t36 = con Cons 0 _t35  ; Δ{_t24 _t32 _t34 _t35} · moves{_t35} · makes List$Int
      let _t37 = con Cons 1 _t36  ; Δ{_t24 _t32 _t34 _t36} · moves{_t36} · makes List$Int
      let _t38 = call lt$List$Int$own0_1 _t34 _t37  ; Δ{_t24 _t32 _t34 _t37} · moves{_t34 _t37}
      let _t39 = call show$Bool _t38  ; Δ{_t24 _t32} · makes String
      let _t40 = con Nil  ; Δ{_t24 _t32 _t39} · makes List$Int
      let _t41 = con Cons 2 _t40  ; Δ{_t24 _t32 _t39 _t40} · moves{_t40} · makes List$Int
      let _t42 = con Nil  ; Δ{_t24 _t32 _t39 _t41} · makes List$Int
      let _t43 = con Cons 9 _t42  ; Δ{_t24 _t32 _t39 _t41 _t42} · moves{_t42} · makes List$Int
      let _t44 = con Cons 1 _t43  ; Δ{_t24 _t32 _t39 _t41 _t43} · moves{_t43} · makes List$Int
      let _t45 = call gt$List$Int$own0_1 _t41 _t44  ; Δ{_t24 _t32 _t39 _t41 _t44} · moves{_t41 _t44}
      let _t46 = call show$Bool _t45  ; Δ{_t24 _t32 _t39} · makes String
      let _t47 = rtcall axion_strcat " " _t46  ; Δ{_t24 _t32 _t39 _t46} · makes String
      let _t48 = rtcall axion_strcat _t39 _t47  ; Δ{_t24 _t32 _t39 _t47} · makes String
      let _t49 = rtcall axion_strcat " " _t48  ; Δ{_t24 _t32 _t48} · makes String
      let _t50 = rtcall axion_strcat _t32 _t49  ; Δ{_t24 _t32 _t49} · makes String
      let _t51 = rtcall axion_strcat " " _t50  ; Δ{_t24 _t50} · makes String
      let _t52 = rtcall axion_strcat _t24 _t51  ; Δ{_t24 _t51} · makes String
      let _t53 = putStrLn _t52  ; Δ{_t52}
      ret case _t53 of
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
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
    Box a0 ->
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
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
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
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_free _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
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
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{a0 a1 b0 b1}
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
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a1 b1}
  ; Δ{a1 b1}
  ; Δ{a1}
  ; Δ{a1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b1}
  ; Δ{b1}
  ; Δ{x y}
  ; Δ{x y}
  ; Δ{x y}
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
  ; Δ{x}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t11 : String
  drop _t12 : String
  drop _t13 : String
  drop _t14 : String
  drop _t15 : String
  drop _t3 : String
  drop _t7 : String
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
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call le$Box$Int x y  ; Δ{}
  let _t0 = call le$Box$Int$own0 x y  ; Δ{}
  let _t0 = call le$Box$Int$own0_1 x y  ; Δ{}
  let _t0 = call le$Box$Int$own1 x y  ; Δ{}
  let _t0 = call le$Box$String y x  ; Δ{}
  let _t0 = call le$Box$String$own0 y x  ; Δ{}
  let _t0 = call le$Box$String$own0_1 y x  ; Δ{}
  let _t0 = call le$Box$String$own1 y x  ; Δ{}
  let _t0 = call le$List$Int x y  ; Δ{}
  let _t0 = call le$List$Int y x  ; Δ{}
  let _t0 = call le$List$Int$own0 x y  ; Δ{}
  let _t0 = call le$List$Int$own0 y x  ; Δ{}
  let _t0 = call le$List$Int$own0_1 x y  ; Δ{}
  let _t0 = call le$List$Int$own0_1 y x  ; Δ{}
  let _t0 = call le$List$Int$own1 x y  ; Δ{}
  let _t0 = call le$List$Int$own1 y x  ; Δ{}
  let _t0 = call le$List$String y x  ; Δ{}
  let _t0 = call le$List$String$own0 y x  ; Δ{}
  let _t0 = call le$List$String$own0_1 y x  ; Δ{}
  let _t0 = call le$List$String$own1 y x  ; Δ{}
  let _t0 = call le$Maybe$Int y x  ; Δ{}
  let _t0 = call le$Maybe$Int$own0 y x  ; Δ{}
  let _t0 = call le$Maybe$Int$own0_1 y x  ; Δ{}
  let _t0 = call le$Maybe$Int$own1 y x  ; Δ{}
  let _t0 = call le$Maybe$P x y  ; Δ{}
  let _t0 = call le$Maybe$P$own0 x y  ; Δ{}
  let _t0 = call le$Maybe$P$own0_1 x y  ; Δ{}
  let _t0 = call le$Maybe$P$own1 x y  ; Δ{}
  let _t0 = call le$P y x  ; Δ{}
  let _t0 = call le$P$own0 y x  ; Δ{}
  let _t0 = call le$P$own0_1 y x  ; Δ{}
  let _t0 = call le$P$own1 y x  ; Δ{}
  let _t0 = con Box 1  ; Δ{} · makes Box$Int
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = con Box 1  ; Δ{_t0} · makes Box$Int
  let _t10 = call gt$Box$Int$own0_1 _t8 _t9  ; Δ{_t3 _t7 _t8 _t9} · moves{_t8 _t9}
  let _t11 = call show$Bool _t10  ; Δ{_t3 _t7} · makes String
  let _t12 = rtcall axion_strcat " " _t11  ; Δ{_t11 _t3 _t7} · makes String
  let _t13 = rtcall axion_strcat _t7 _t12  ; Δ{_t12 _t3 _t7} · makes String
  let _t14 = rtcall axion_strcat " " _t13  ; Δ{_t13 _t3} · makes String
  let _t15 = rtcall axion_strcat _t3 _t14  ; Δ{_t14 _t3} · makes String
  let _t16 = putStrLn _t15  ; Δ{_t15}
  let _t2 = call eq$Box$Int$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  let _t3 = call show$Bool _t2  ; Δ{} · makes String
  let _t4 = con Box "a"  ; Δ{_t3} · makes Box$String
  let _t5 = con Box "b"  ; Δ{_t3 _t4} · makes Box$String
  let _t6 = call lt$Box$String$own0_1 _t4 _t5  ; Δ{_t3 _t4 _t5} · moves{_t4 _t5}
  let _t7 = call show$Bool _t6  ; Δ{_t3} · makes String
  let _t8 = con Box 2  ; Δ{_t3 _t7} · makes Box$Int
  let _t9 = con Box 1  ; Δ{_t3 _t7 _t8} · makes Box$Int
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret == x y  ; Δ{}
  ret > x y  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call eq$Box$List$Int x y  ; Δ{}
  ret call eq$Box$List$Int x y  ; Δ{}
  ret call eq$Box$List$Int$own0 x y  ; Δ{}
  ret call eq$Box$List$Int$own0 x y  ; Δ{}
  ret call eq$Box$List$Int$own0_1 x y  ; Δ{}
  ret call eq$Box$List$Int$own0_1 x y  ; Δ{}
  ret call eq$Box$List$Int$own1 x y  ; Δ{}
  ret call eq$Box$List$Int$own1 x y  ; Δ{}
  ret call eq$Box$String x y  ; Δ{}
  ret call eq$Box$String$own0 x y  ; Δ{}
  ret call eq$Box$String$own0_1 x y  ; Δ{}
  ret call eq$Box$String$own1 x y  ; Δ{}
  ret call gt$Box$Int x y  ; Δ{}
  ret call gt$Box$Int$own0 x y  ; Δ{}
  ret call gt$Box$Int$own0_1 x y  ; Δ{}
  ret call gt$Box$Int$own1 x y  ; Δ{}
  ret call gt$List$Int x y  ; Δ{}
  ret call gt$List$Int$own0 x y  ; Δ{}
  ret call gt$List$Int$own0_1 x y  ; Δ{}
  ret call gt$List$Int$own1 x y  ; Δ{}
  ret call lt$List$String x y  ; Δ{}
  ret call lt$List$String$own0 x y  ; Δ{}
  ret call lt$List$String$own0_1 x y  ; Δ{}
  ret call lt$List$String$own1 x y  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret case _t16 of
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
  ret case x of
  ret case x of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t1 then
  ret if b then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Box$Int _p  =
axion_drop_Box$List$Int _p  =
axion_drop_Box$String _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$P _p  =
axion_drop_Maybe$String _p  =
eq$Box$Int x y  =
eq$Box$Int$own0 x y  =
eq$Box$Int$own0_1 x y  =
eq$Box$Int$own1 x y  =
eq$Box$List$Int x y  =
eq$Box$List$Int$own0 x y  =
eq$Box$List$Int$own0_1 x y  =
eq$Box$List$Int$own1 x y  =
eq$Box$String x y  =
eq$Box$String$own0 x y  =
eq$Box$String$own0_1 x y  =
eq$Box$String$own1 x y  =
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
eq$P x y  =
eq$P$own0 x y  =
eq$P$own0_1 x y  =
eq$P$own1 x y  =
eq$String x y  =
grt x y  =
grt$Box$Int x y  =
grt$Box$Int$own0 x y  =
grt$Box$Int$own0_1 x y  =
grt$Box$Int$own1 x y  =
grt$List$Int x y  =
grt$List$Int$own0 x y  =
grt$List$Int$own0_1 x y  =
grt$List$Int$own1 x y  =
gt$Box$Int x y  =
gt$Box$Int$own0 x y  =
gt$Box$Int$own0_1 x y  =
gt$Box$Int$own1 x y  =
gt$List$Int x y  =
gt$List$Int$own0 x y  =
gt$List$Int$own0_1 x y  =
gt$List$Int$own1 x y  =
gt$Maybe$P x y  =
gt$Maybe$P$own0 x y  =
gt$Maybe$P$own0_1 x y  =
gt$Maybe$P$own1 x y  =
le$Box$Int x y  =
le$Box$Int$own0 x y  =
le$Box$Int$own0_1 x y  =
le$Box$Int$own1 x y  =
le$Box$String x y  =
le$Box$String$own0 x y  =
le$Box$String$own0_1 x y  =
le$Box$String$own1 x y  =
le$Int x y  =
le$List$Int x y  =
le$List$Int$own0 x y  =
le$List$Int$own0_1 x y  =
le$List$Int$own1 x y  =
le$List$String x y  =
le$List$String$own0 x y  =
le$List$String$own0_1 x y  =
le$List$String$own1 x y  =
le$Maybe$Int x y  =
le$Maybe$Int$own0 x y  =
le$Maybe$Int$own0_1 x y  =
le$Maybe$Int$own1 x y  =
le$Maybe$P x y  =
le$Maybe$P$own0 x y  =
le$Maybe$P$own0_1 x y  =
le$Maybe$P$own1 x y  =
le$P x y  =
le$P$own0 x y  =
le$P$own0_1 x y  =
le$P$own1 x y  =
le$String x y  =
lessL$String x y  =
lessL$String$own0 x y  =
lessL$String$own0_1 x y  =
lessL$String$own1 x y  =
lt$Box$String x y  =
lt$Box$String$own0 x y  =
lt$Box$String$own0_1 x y  =
lt$Box$String$own1 x y  =
lt$List$Int x y  =
lt$List$Int$own0 x y  =
lt$List$Int$own0_1 x y  =
lt$List$Int$own1 x y  =
lt$List$String x y  =
lt$List$String$own0 x y  =
lt$List$String$own0_1 x y  =
lt$List$String$own1 x y  =
lt$Maybe$Int x y  =
lt$Maybe$Int$own0 x y  =
lt$Maybe$Int$own0_1 x y  =
lt$Maybe$Int$own1 x y  =
lt$P x y  =
lt$P$own0 x y  =
lt$P$own0_1 x y  =
lt$P$own1 x y  =
main  =
not b  =
sameB$List$Int x y  =
sameB$List$Int$own0 x y  =
sameB$List$Int$own0_1 x y  =
sameB$List$Int$own1 x y  =
sameE$List$Int x y  =
sameE$List$Int$own0 x y  =
sameE$List$Int$own0_1 x y  =
sameE$List$Int$own1 x y  =
sameE$String x y  =
sameE$String$own0 x y  =
sameE$String$own0_1 x y  =
sameE$String$own1 x y  =
show$Bool x  =

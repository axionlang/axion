































































































                                                      drop _t114 : String
                                                      let _d1000000 = putStrLn _t114  ; Δ{_t114}
                                                      let _t109 = call big  ; Δ{} · makes Integer
                                                      let _t110 = con Just _t109  ; Δ{_t109} · moves{_t109} · makes Maybe$Integer
                                                      let _t111 = call big  ; Δ{_t110} · makes Integer
                                                      let _t112 = con Just _t111  ; Δ{_t110 _t111} · moves{_t111} · makes Maybe$Integer
                                                      let _t113 = call eq$Maybe$Integer$own0_1 _t110 _t112  ; Δ{_t110 _t112} · moves{_t110 _t112}
                                                      let _t114 = call show$Bool _t113  ; Δ{} · makes String
                                                      ret _d1000000  ; Δ{}
                                                    _ ->
                                                  drop _t101 : Integer
                                                  drop _t102 : Integer
                                                  drop _t107 : String
                                                  let _t100 = con Cons _t98 _t99  ; Δ{_t98 _t99} · moves{_t98 _t99} · makes List$Integer
                                                  let _t101 = call big  ; Δ{_t100} · makes Integer
                                                  let _t102 = rtcall axion_bignum_from_i64 1  ; Δ{_t100 _t101} · makes Integer
                                                  let _t103 = rtcall axion_bignum_add _t101 _t102  ; Δ{_t100 _t101 _t102} · makes Integer
                                                  let _t104 = con Nil  ; Δ{_t100 _t103} · makes List$Integer
                                                  let _t105 = con Cons _t103 _t104  ; Δ{_t100 _t103 _t104} · moves{_t103 _t104} · makes List$Integer
                                                  let _t106 = call lt$List$Integer$own0_1 _t100 _t105  ; Δ{_t100 _t105} · moves{_t100 _t105}
                                                  let _t107 = call show$Bool _t106  ; Δ{} · makes String
                                                  let _t108 = putStrLn _t107  ; Δ{_t107}
                                                  let _t98 = call big  ; Δ{} · makes Integer
                                                  let _t99 = con Nil  ; Δ{_t98} · makes List$Integer
                                                  ret case _t108 of
                                                _ ->
                                              drop _t85 : Integer
                                              drop _t86 : Integer
                                              drop _t96 : String
                                              let _t83 = call big  ; Δ{} · makes Integer
                                              let _t84 = con Acct "b" _t83  ; Δ{_t83} · moves{_t83} · makes Acct
                                              let _t85 = call big  ; Δ{_t84} · makes Integer
                                              let _t86 = rtcall axion_bignum_from_i64 9  ; Δ{_t84 _t85} · makes Integer
                                              let _t87 = rtcall axion_bignum_mul _t85 _t86  ; Δ{_t84 _t85 _t86} · makes Integer
                                              let _t88 = con Acct "a" _t87  ; Δ{_t84 _t87} · moves{_t87} · makes Acct
                                              let _t89 = call big  ; Δ{_t84 _t88} · makes Integer
                                              let _t90 = con Acct "a" _t89  ; Δ{_t84 _t88 _t89} · moves{_t89} · makes Acct
                                              let _t91 = con Nil  ; Δ{_t84 _t88 _t90} · makes List$Acct
                                              let _t92 = con Cons _t90 _t91  ; Δ{_t84 _t88 _t90 _t91} · moves{_t90 _t91} · makes List$Acct
                                              let _t93 = con Cons _t88 _t92  ; Δ{_t84 _t88 _t92} · moves{_t88 _t92} · makes List$Acct
                                              let _t94 = con Cons _t84 _t93  ; Δ{_t84 _t93} · moves{_t84 _t93} · makes List$Acct
                                              let _t95 = call sort$Acct _t94  ; Δ{_t94} · moves{_t94} · makes List$Acct
                                              let _t96 = call show$List$Acct$own0 _t95  ; Δ{_t95} · moves{_t95} · makes String
                                              let _t97 = putStrLn _t96  ; Δ{_t96}
                                              ret case _t97 of
                                            _ ->
                                          drop _t81 : String
                                          let _t76 = call big  ; Δ{} · makes Integer
                                          let _t77 = con Acct "a" _t76  ; Δ{_t76} · moves{_t76} · makes Acct
                                          let _t78 = call big  ; Δ{_t77} · makes Integer
                                          let _t79 = con Acct "a" _t78  ; Δ{_t77 _t78} · moves{_t78} · makes Acct
                                          let _t80 = call eq$Acct$own0_1 _t77 _t79  ; Δ{_t77 _t79} · moves{_t77 _t79}
                                          let _t81 = call show$Bool _t80  ; Δ{} · makes String
                                          let _t82 = putStrLn _t81  ; Δ{_t81}
                                          ret case _t82 of
                                        _ ->
                                      drop _t69 : Integer
                                      drop _t70 : Integer
                                      drop _t74 : String
                                      let _t67 = call big  ; Δ{} · makes Integer
                                      let _t68 = con Acct "a" _t67  ; Δ{_t67} · moves{_t67} · makes Acct
                                      let _t69 = call big  ; Δ{_t68} · makes Integer
                                      let _t70 = rtcall axion_bignum_from_i64 2  ; Δ{_t68 _t69} · makes Integer
                                      let _t71 = rtcall axion_bignum_mul _t69 _t70  ; Δ{_t68 _t69 _t70} · makes Integer
                                      let _t72 = con Acct "a" _t71  ; Δ{_t68 _t71} · moves{_t71} · makes Acct
                                      let _t73 = call <=$Acct$own0_1 _t68 _t72  ; Δ{_t68 _t72} · moves{_t68 _t72}
                                      let _t74 = call show$Bool _t73  ; Δ{} · makes String
                                      let _t75 = putStrLn _t74  ; Δ{_t74}
                                      ret case _t75 of
                                    _ ->
                                  drop _t64 : Integer
                                  drop _t65 : String
                                  drop b : Array$Integer
                                  let _t64 = call axion_arrop_get$Integer b 2  ; Δ{b} · makes Integer
                                  let _t65 = call show$Integer _t64  ; Δ{_t64} · makes String
                                  let _t66 = putStrLn _t65  ; Δ{_t65}
                                  ret case _t66 of
                                _ ->
                              drop _t51 : Integer
                              drop _t53 : Integer
                              drop _t54 : Integer
                              drop _t55 : Integer
                              drop _t57 : Integer
                              drop _t58 : Integer
                              drop _t59 : Integer
                              drop _t61 : Integer
                              drop _t62 : String
                              let _t51 = call big  ; Δ{} · makes Integer
                              let _t52 = call axion_arrop_new$Integer 3 _t51  ; Δ{_t51} · makes Array$Integer
                              let _t53 = call big  ; Δ{a} · makes Integer
                              let _t54 = rtcall axion_bignum_from_i64 5  ; Δ{_t53 a} · makes Integer
                              let _t55 = rtcall axion_bignum_mul _t53 _t54  ; Δ{_t53 _t54 a} · makes Integer
                              let _t56 = call axion_arrop_set$Integer a 0 _t55  ; Δ{_t55 a} · moves{a} · makes Array$Integer
                              let _t57 = call big  ; Δ{_t56} · makes Integer
                              let _t58 = rtcall axion_bignum_from_i64 7  ; Δ{_t56 _t57} · makes Integer
                              let _t59 = rtcall axion_bignum_sub _t57 _t58  ; Δ{_t56 _t57 _t58} · makes Integer
                              let _t60 = call axion_arrop_set$Integer _t56 2 _t59  ; Δ{_t56 _t59} · moves{_t56} · makes Array$Integer
                              let _t61 = call axion_arrop_get$Integer b 0  ; Δ{b} · makes Integer
                              let _t62 = call show$Integer _t61  ; Δ{_t61 b} · makes String
                              let _t63 = putStrLn _t62  ; Δ{_t62 b}
                              let a = call sortArray$arr$Integer _t52  ; Δ{_t52} · moves{_t52} · makes Array$Integer
                              let b = call sortArray$arr$Integer _t60  ; Δ{_t60} · moves{_t60} · makes Array$Integer
                              ret case _t63 of
                            _ ->
                          drop _t49 : String
                          let _t48 = call sort$Integer xs  ; Δ{xs} · moves{xs} · makes List$Integer
                          let _t49 = call show$List$Integer$own0 _t48  ; Δ{_t48} · moves{_t48} · makes String
                          let _t50 = putStrLn _t49  ; Δ{_t49}
                          ret case _t50 of
                        _ ->
                      drop _t38 : Integer
                      drop _t39 : Integer
                      drop _t46 : String
                      let _t36 = call big  ; Δ{xs} · makes Integer
                      let _t37 = call big  ; Δ{_t36 xs} · makes Integer
                      let _t38 = call big  ; Δ{_t36 _t37 xs} · makes Integer
                      let _t39 = rtcall axion_bignum_from_i64 1  ; Δ{_t36 _t37 _t38 xs} · makes Integer
                      let _t40 = rtcall axion_bignum_add _t38 _t39  ; Δ{_t36 _t37 _t38 _t39 xs} · makes Integer
                      let _t41 = con Nil  ; Δ{_t36 _t37 _t40 xs} · makes List$Integer
                      let _t42 = con Cons _t40 _t41  ; Δ{_t36 _t37 _t40 _t41 xs} · moves{_t40 _t41} · makes List$Integer
                      let _t43 = con Cons _t37 _t42  ; Δ{_t36 _t37 _t42 xs} · moves{_t37 _t42} · makes List$Integer
                      let _t44 = con Cons _t36 _t43  ; Δ{_t36 _t43 xs} · moves{_t36 _t43} · makes List$Integer
                      let _t45 = call nub$Integer _t44  ; Δ{_t44 xs} · moves{_t44} · makes List$Integer
                      let _t46 = call show$List$Integer$own0 _t45  ; Δ{_t45 xs} · moves{_t45} · makes String
                      let _t47 = putStrLn _t46  ; Δ{_t46 xs}
                      ret case _t47 of
                    _ ->
                  drop _t32 : Integer
                  drop _t33 : Integer
                  drop _t34 : String
                  let _t32 = call big  ; Δ{xs} · makes Integer
                  let _t33 = call minOr$Integer _t32 xs  ; Δ{_t32 xs} · makes Integer
                  let _t34 = call show$Integer _t33  ; Δ{_t33 xs} · makes String
                  let _t35 = putStrLn _t34  ; Δ{_t34 xs}
                  ret case _t35 of
                _ ->
              drop _t28 : Integer
              drop _t29 : Integer
              drop _t30 : String
              drop a1 : Integer
              drop a1 : Integer
              drop a1 : Integer
              drop a1 : Integer
              drop a1 : List$Integer
              drop a1 : List$Integer
              drop b1 : Integer
              drop b1 : Integer
              drop b1 : Integer
              drop b1 : Integer
              drop b1 : List$Integer
              drop b1 : List$Integer
              let _d1000000 = call le$Integer a1 b1  ; Δ{a1 b1}
              let _d1000000 = call le$Integer a1 b1  ; Δ{a1}
              let _d1000000 = call le$Integer a1 b1  ; Δ{b1}
              let _t28 = call big  ; Δ{xs} · makes Integer
              let _t29 = call maxOr$Integer _t28 xs  ; Δ{_t28 xs} · makes Integer
              let _t30 = call show$Integer _t29  ; Δ{_t29 xs} · makes String
              let _t31 = putStrLn _t30  ; Δ{_t30 xs}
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
              ret call le$Integer a1 b1  ; Δ{}
              ret call le$List$Integer a1 b1  ; Δ{}
              ret call le$List$Integer$own0 a1 b1  ; Δ{a1} · moves{a1}
              ret call le$List$Integer$own0_1 a1 b1  ; Δ{a1 b1} · moves{a1 b1}
              ret call le$List$Integer$own1 a1 b1  ; Δ{b1} · moves{b1}
              ret case _t31 of
            _ ->
            drop _t2 : tuple2$Integer$List$Integer skip{0 1}
            drop _t5 : tuple2$List$Acct$List$Acct skip{0 1}
            drop _t5 : tuple2$List$Integer$List$Integer skip{0 1}
            drop a0 : Integer
            drop a0 : Integer
            drop a0 : Integer
            drop a0 : Integer
            drop a0 : String
            drop a0 : String
            drop a0 : String
            drop a0 : String
            drop a1 : Integer
            drop a1 : Integer
            drop a1 : Integer
            drop a1 : Integer
            drop a1 : Integer
            drop a1 : Integer
            drop a1 : List$Integer
            drop a1 : List$Integer
            drop b0 : Integer
            drop b0 : Integer
            drop b0 : Integer
            drop b0 : Integer
            drop b0 : String
            drop b0 : String
            drop b0 : String
            drop b0 : String
            drop b1 : Integer
            drop b1 : Integer
            drop b1 : Integer
            drop b1 : Integer
            drop b1 : Integer
            drop b1 : Integer
            drop b1 : List$Integer
            drop b1 : List$Integer
            else
            else
            else
            else
            else
            else
            else
            else
            let _d1000000 = call eq$Integer a1 b1  ; Δ{a1 b1}
            let _d1000000 = call eq$Integer a1 b1  ; Δ{a1}
            let _d1000000 = call eq$Integer a1 b1  ; Δ{b1}
            let _t1 = call le$Integer b0 a0  ; Δ{a0 a1 b0 b1}
            let _t1 = call le$Integer b0 a0  ; Δ{a0 a1}
            let _t1 = call le$Integer b0 a0  ; Δ{b0 b1}
            let _t1 = call le$Integer b0 a0  ; Δ{}
            let _t1 = call le$String b0 a0  ; Δ{a0 a1 b0 b1}
            let _t1 = call le$String b0 a0  ; Δ{a0 a1}
            let _t1 = call le$String b0 a0  ; Δ{b0 b1}
            let _t1 = call le$String b0 a0  ; Δ{}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t6 = call sortMerge$Acct a b  ; Δ{_t2 _t5} · makes List$Acct
            let _t6 = call sortMerge$Integer a b  ; Δ{_t2 _t5} · makes List$Integer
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
            ret _d1000000  ; Δ{}
            ret _d1000000  ; Δ{}
            ret _d1000000  ; Δ{}
            ret call eq$Integer a1 b1  ; Δ{}
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret if _t1 then
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
          (b, r2) ->
          (b, r2) ->
          (y2, r) ->
          drop _t0 : tuple2$Integer$List$Integer skip{0 1}
          drop _t21 : Integer
          drop _t22 : Integer
          drop _t23 : Integer
          drop _t24 : Integer
          drop _t26 : String
          drop _t7
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : Integer
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a0 : String
          drop a1 : Integer
          drop a1 : Integer
          drop a1 : List$Integer
          drop a1 : List$Integer
          drop a1 : List$Integer
          drop a1 : List$Integer
          drop b0 : Integer
          drop b0 : Integer
          drop b0 : String
          drop b0 : String
          drop x : List$Integer
          drop x : List$Integer
          drop x : List$Integer
          drop x : List$Integer
          drop x : Maybe$Integer
          drop x : Maybe$Integer
          drop x : Maybe$Integer
          drop x : Maybe$Integer
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y
          drop y : Acct
          drop y : Acct
          drop y : List$Integer
          drop y : List$Integer
          drop y : List$Integer
          drop y : List$Integer
          drop y : List$Integer
          drop y : List$Integer
          drop y : List$Integer
          drop y : List$Integer
          drop y : Maybe$Integer
          drop y : Maybe$Integer
          drop y : Maybe$Integer
          drop y : Maybe$Integer
          drop y : Maybe$Integer
          drop y : Maybe$Integer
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
          let _d1000000 = call eq$Integer a0 b0  ; Δ{a0 b0}
          let _d1000000 = call eq$Integer a0 b0  ; Δ{a0}
          let _d1000000 = call eq$Integer a0 b0  ; Δ{b0}
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _t0 = call eq$String a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call eq$String a0 b0  ; Δ{a0 a1}
          let _t0 = call eq$String a0 b0  ; Δ{b0 b1}
          let _t0 = call eq$String a0 b0  ; Δ{}
          let _t0 = call le$Integer a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call le$Integer a0 b0  ; Δ{a0 a1}
          let _t0 = call le$Integer a0 b0  ; Δ{b0 b1}
          let _t0 = call le$Integer a0 b0  ; Δ{}
          let _t0 = call le$String a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call le$String a0 b0  ; Δ{a0 a1}
          let _t0 = call le$String a0 b0  ; Δ{b0 b1}
          let _t0 = call le$String a0 b0  ; Δ{}
          let _t1 = call nub$Integer rest  ; Δ{_t0} · makes List$Integer
          let _t10 = + p 1  ; Δ{_t9}
          let _t11 = - d 1  ; Δ{_t9}
          let _t21 = call big  ; Δ{xs} · makes Integer
          let _t22 = call big  ; Δ{_t21 xs} · makes Integer
          let _t23 = rtcall axion_bignum_from_i64 2  ; Δ{_t21 _t22 xs} · makes Integer
          let _t24 = rtcall axion_bignum_mul _t22 _t23  ; Δ{_t21 _t22 _t23 xs} · makes Integer
          let _t25 = call >=$Integer _t21 _t24  ; Δ{_t21 _t24 xs}
          let _t26 = call show$Bool _t25  ; Δ{xs} · makes String
          let _t27 = putStrLn _t26  ; Δ{_t26 xs}
          let _t8 = - d 1  ; Δ{}
          let _t9 = call sortArrIntro$arr$Integer a2 lo p _t8  ; Δ{} · makes Array$Integer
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
          ret _d1000000  ; Δ{_t0}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret call eq$Integer a0 b0  ; Δ{}
          ret call sortArrIntro$arr$Integer _t9 _t10 hi _t11  ; Δ{_t9} · moves{_t9} · makes Array$Integer
          ret case _t27 of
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
        (a2, p) ->
        (y2, rest) ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Acct b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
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
        drop $aliascopy1 : Integer
        drop $aliascopy3 : Integer
        drop _t2 : tuple2$List$Acct$List$Acct skip{0 1}
        drop _t2 : tuple2$List$Integer$List$Integer skip{0 1}
        drop xs
        drop xs
        drop xs
        drop xs
        drop z : Integer
        let $aliascopy1 = rtcall axion_bignum_copy d  ; Δ{} · makes Integer
        let $aliascopy3 = rtcall axion_bignum_copy d  ; Δ{} · makes Integer
        let _d1000000 = call maxOr$Integer $aliascopy1 ys  ; Δ{$aliascopy1} · makes Integer
        let _d1000000 = call minOr$Integer $aliascopy3 ys  ; Δ{$aliascopy3} · makes Integer
        let _t1 = call sortMergeR$Acct y yt xt  ; Δ{x xt} · moves{xt} · makes List$Acct
        let _t1 = call sortMergeR$Acct y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Acct
        let _t1 = call sortMergeR$Integer y yt xt  ; Δ{x xt} · moves{xt} · makes List$Integer
        let _t1 = call sortMergeR$Integer y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Integer
        let _t2 = call nubDrop$Integer y zs  ; Δ{z zs} · moves{zs} · makes tuple2$Integer$List$Integer
        let _t2 = call sortMergeL$Acct x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Acct
        let _t2 = call sortMergeL$Acct x xt yt  ; Δ{y yt} · moves{yt} · makes List$Acct
        let _t2 = call sortMergeL$Integer x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Integer
        let _t2 = call sortMergeL$Integer x xt yt  ; Δ{y yt} · moves{yt} · makes List$Integer
        let _t2 = con Nil  ; Δ{} · makes List$Acct
        let _t2 = con Nil  ; Δ{} · makes List$Integer
        let _t3 = con Nil  ; Δ{_t2} · makes List$Acct
        let _t3 = con Nil  ; Δ{_t2} · makes List$Integer
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$Acct
        let _t4 = con Nil  ; Δ{x xt} · makes List$Integer
        let _t5 = call sortTake$Acct _t4 r  ; Δ{_t2} · makes tuple2$List$Acct$List$Acct
        let _t5 = call sortTake$Integer _t4 r  ; Δ{_t2} · makes tuple2$List$Integer$List$Integer
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Acct
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Integer
        ret + c 1  ; Δ{}
        ret 1  ; Δ{}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
        ret c  ; Δ{}
        ret call elemBy$Integer x ys  ; Δ{}
        ret call maxOr$Integer y ys  ; Δ{} · makes Integer
        ret call minOr$Integer y ys  ; Δ{} · makes Integer
        ret call nubDrop$Integer y zs  ; Δ{zs} · moves{zs} · makes tuple2$Integer$List$Integer
        ret case _t2 of
        ret case _t5 of
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
      (a, r) ->
      (a, r) ->
      Cons x xt ->
      Cons x xt ->
      Nil ->
      Nil ->
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : tuple2$List$Acct$List$Acct skip{0}
      drop _t1 : tuple2$List$Integer$List$Integer skip{0}
      drop _t14 : Integer
      drop _t15 : Integer
      drop _t16 : Integer
      drop _t17 : Integer
      drop _t19 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t6 : Integer
      drop _t8 : Integer
      drop a0 : String
      drop a1 : Integer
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
      drop xs : List$Acct
      drop xs : List$Integer
      drop xs : List$Integer
      drop y : Integer
      drop ys
      drop ys
      drop ys : List$Acct
      drop ys : List$Integer
      else
      else
      else
      else
      else
      else
      else
      else
      else
      let $aliascopy0 = rtcall axion_bignum_copy d  ; Δ{} · makes Integer
      let $aliascopy2 = rtcall axion_bignum_copy d  ; Δ{} · makes Integer
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call eq$Integer x y  ; Δ{}
      let _t0 = call le$Acct x y  ; Δ{x xt}
      let _t0 = call le$Acct x y  ; Δ{y yt}
      let _t0 = call le$Integer d y  ; Δ{}
      let _t0 = call le$Integer x y  ; Δ{x xt}
      let _t0 = call le$Integer x y  ; Δ{y yt}
      let _t0 = call le$Integer y d  ; Δ{}
      let _t0 = call nubDrop$Integer y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Integer$List$Integer
      let _t0 = call show$Acct y  ; Δ{} · makes String
      let _t0 = call show$Acct$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Integer y  ; Δ{y ys} · makes String
      let _t0 = call show$Integer y  ; Δ{} · makes String
      let _t0 = con Nil  ; Δ{}
      let _t0 = rtcall axion_strcat "Acct" " "  ; Δ{a0 a1} · makes String
      let _t0 = rtcall axion_strcat "Acct" " "  ; Δ{} · makes String
      let _t1 = call eq$Integer y z  ; Δ{z zs}
      let _t1 = call showArg$String a0  ; Δ{_t0 a0 a1} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Acct ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Acct$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Integer ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Integer$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t14 = call big  ; Δ{xs} · makes Integer
      let _t15 = + lo i  ; Δ{}
      let _t15 = call big  ; Δ{_t14 xs} · makes Integer
      let _t16 = + lo c2  ; Δ{}
      let _t16 = rtcall axion_bignum_from_i64 2  ; Δ{_t14 _t15 xs} · makes Integer
      let _t17 = call sortArrSwap$arr$Integer a _t15 _t16  ; Δ{} · makes Array$Integer
      let _t17 = rtcall axion_bignum_mul _t15 _t16  ; Δ{_t14 _t15 _t16 xs} · makes Integer
      let _t18 = call /=$Integer _t14 _t17  ; Δ{_t14 _t17 xs}
      let _t19 = call show$Bool _t18  ; Δ{xs} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1 a1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t20 = putStrLn _t19  ; Δ{_t19 xs}
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2 a1} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t4 = + i 1  ; Δ{}
      let _t4 = + lo c  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = call showArg$Integer a1  ; Δ{_t3 a1} · makes String
      let _t4 = call showArg$Integer a1  ; Δ{_t3} · makes String
      let _t4 = call sortArrPivot$arr$Integer a lo hi  ; Δ{} · makes Array$Integer
      let _t5 = + _t4 1  ; Δ{}
      let _t5 = + lo 1  ; Δ{_t4}
      let _t5 = - k 1  ; Δ{}
      let _t6 = - hi 1  ; Δ{_t4}
      let _t6 = call axion_arrop_get$Integer a _t5  ; Δ{} · makes Integer
      let _t6 = call sortArrSwap$arr$Integer a _t5 k  ; Δ{} · makes Array$Integer
      let _t7 = + lo c  ; Δ{_t6}
      let _t7 = - k 1  ; Δ{_t6}
      let _t7 = call sortArrPart$arr$Integer _t4 lo _t5 _t6  ; Δ{_t4} · moves{_t4} · makes tuple2$Array$Integer$Int
      let _t8 = call axion_arrop_get$Integer a _t7  ; Δ{_t6} · makes Integer
      let _t9 = call le$Integer _t6 _t8  ; Δ{_t6 _t8}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret c  ; Δ{}
      ret call sortArrDown$arr$Integer a lo _t4 i  ; Δ{}
      ret call sortArrHeap$arr$Integer a lo hi  ; Δ{} · makes Array$Integer
      ret call sortArrSift$arr$Integer _t17 lo c2 n  ; Δ{_t17} · moves{_t17} · makes Array$Integer
      ret call sortArrSink$arr$Integer _t6 lo _t7  ; Δ{_t6} · moves{_t6} · makes Array$Integer
      ret call sortArrUp$arr$Integer a lo _t4 j  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$Acct x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Acct
      ret call sortMergeL$Integer x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Integer
      ret case _t0 of
      ret case _t20 of
      ret case _t7 of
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
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret i  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t1 then
      ret if _t9 then
      ret j  ; Δ{}
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret tuple y _t0  ; Δ{} · makes heap
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (s, _) ->
    (s, _) ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Acct a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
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
    Cons y yt ->
    Cons y yt ->
    Cons z zs ->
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
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    drop _t1 : Integer
    drop _t1 : Integer
    drop _t11 : Integer
    drop _t13 : Integer
    drop _t2 : Integer
    drop _t2 : Integer
    drop _t2 : Integer
    drop _t3 : Integer
    else
    else
    else
    else
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_bignum_free _dd0  ; Δ{}
    let _dd2 = call axion_drop_Acct _dd0  ; Δ{}
    let _dd2 = rtcall axion_bignum_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo n  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = call axion_arrop_get$Integer a j  ; Δ{} · makes Integer
    let _t1 = call axion_arrop_get$Integer a lo  ; Δ{} · makes Integer
    let _t1 = call sortArrSift$arr$Integer a lo i n  ; Δ{} · makes Array$Integer
    let _t1 = call sortArrSink$arr$Integer a lo k  ; Δ{} · makes Array$Integer
    let _t1 = call sortArrSwap$arr$Integer a lo j2  ; Δ{} · makes Array$Integer
    let _t1 = con Nil  ; Δ{} · makes List$Acct
    let _t1 = con Nil  ; Δ{} · makes List$Integer
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t10 = + lo c2  ; Δ{}
    let _t11 = call axion_arrop_get$Integer a _t10  ; Δ{} · makes Integer
    let _t12 = + lo i  ; Δ{_t11}
    let _t13 = call axion_arrop_get$Integer a _t12  ; Δ{_t11} · makes Integer
    let _t14 = call le$Integer _t11 _t13  ; Δ{_t11 _t13}
    let _t2 = + c 1  ; Δ{}
    let _t2 = + d 1  ; Δ{}
    let _t2 = + k 1  ; Δ{_t1}
    let _t2 = + lo 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - i 1  ; Δ{_t1}
    let _t2 = call axion_arrop_get$Integer a _t1  ; Δ{} · makes Integer
    let _t2 = call axion_arrop_get$Integer a i  ; Δ{_t1} · makes Integer
    let _t2 = call axion_arrop_get$Integer a lo  ; Δ{_t1} · makes Integer
    let _t2 = call sortArrSwap$arr$Integer a i2 j2  ; Δ{} · makes Array$Integer
    let _t2 = call sortTake$Acct _t1 xs  ; Δ{} · makes tuple2$List$Acct$List$Acct
    let _t2 = call sortTake$Integer _t1 xs  ; Δ{} · makes tuple2$List$Integer$List$Integer
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _t3 = + i2 1  ; Δ{_t2}
    let _t3 = < _t2 n  ; Δ{}
    let _t3 = == d 0  ; Δ{}
    let _t3 = call axion_arrop_get$Integer a k  ; Δ{_t2} · makes Integer
    let _t3 = call le$Integer _t1 _t2  ; Δ{_t1 _t2}
    let _t3 = call le$Integer _t1 _t2  ; Δ{_t1 _t2}
    let _t3 = call sortArrSwap$arr$Integer a lo _t2  ; Δ{} · makes Array$Integer
    let _t4 = - j2 1  ; Δ{_t2}
    let _t4 = - n 1  ; Δ{_t3}
    let _t4 = call le$Integer _t2 _t3  ; Δ{_t2 _t3}
    let _t5 = call sortArrSift$arr$Integer _t3 lo 0 _t4  ; Δ{_t3} · moves{_t3} · makes Array$Integer
    let _t6 = - n 1  ; Δ{_t5}
    let c2 = if _t3 then
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret * 2 d  ; Δ{}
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
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Acct _dd1  ; Δ{}
    ret call axion_drop_List$Integer _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortArrDepth _t1 _t2  ; Δ{}
    ret call sortArrHeapOut$arr$Integer _t5 lo _t6  ; Δ{_t5} · moves{_t5} · makes Array$Integer
    ret call sortArrHeapify$arr$Integer _t1 lo n _t2  ; Δ{_t1} · moves{_t1} · makes Array$Integer
    ret call sortArrIns$arr$Integer _t1 lo _t2 hi  ; Δ{_t1} · moves{_t1} · makes Array$Integer
    ret call sortArrIns$arr$Integer a lo _t2 hi  ; Δ{} · makes Array$Integer
    ret call sortArrPart$arr$Integer _t2 lo _t3 _t4  ; Δ{_t2} · moves{_t2} · makes tuple2$Array$Integer$Int
    ret call sortArrSwap$arr$Integer a i j  ; Δ{} · makes Array$Integer
    ret call sortLeaf$Acct n xs  ; Δ{} · makes tuple2$List$Acct$List$Acct
    ret call sortLeaf$Integer n xs  ; Δ{} · makes tuple2$List$Integer$List$Integer
    ret case _t2 of
    ret case _t2 of
    ret case xs of
    ret case xs of
    ret i  ; Δ{}
    ret if _t14 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t4 then
    ret j  ; Δ{}
    ret rtcall axion_bignum_eq x y  ; Δ{}
    ret tuple _t1 j2  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
  ; Δ{_t0}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2 _t5}
  ; Δ{_t2 z}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{_t7}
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
  ; Δ{a0}
  ; Δ{a0}
  ; Δ{a1 b1}
  ; Δ{a1 b1}
  ; Δ{a1 b1}
  ; Δ{a1}
  ; Δ{a1}
  ; Δ{a1}
  ; Δ{b0 b1}
  ; Δ{b0 b1}
  ; Δ{b1}
  ; Δ{b1}
  ; Δ{b1}
  ; Δ{b}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{xs}
  ; Δ{xs}
  ; Δ{xs}
  ; Δ{xs}
  ; Δ{xs}
  ; Δ{xs}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{y yt}
  ; Δ{y yt}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Integer
  drop _t0 : Integer
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : String
  drop _t1 : Integer
  drop _t1 : Integer
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t10 : Integer
  drop _t12 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t4 : Integer
  drop _t5 : Integer
  drop x : Integer
  drop y : Integer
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
  let _d1000000 = call axion_arrop_set$Integer a1 j x  ; Δ{a1 x} · moves{a1} · makes Array$Integer
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Acct _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Acct _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Integer _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Integer _dd0  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = rtcall axion_bignum_free _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Acct _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Integer _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _i = - _n 1  ; Δ{}
  let _n = rtcall axion_array_len _p  ; Δ{}
  let _t0 = * 2 i  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call <=$Int i j  ; Δ{}
  let _t0 = call <=$Int k lo  ; Δ{}
  let _t0 = call <=$Int n 1  ; Δ{}
  let _t0 = call >=$Int i2 j2  ; Δ{}
  let _t0 = call >=$Int j i  ; Δ{}
  let _t0 = call >=$Int k hi  ; Δ{}
  let _t0 = call axion_arrop_get$Integer a i  ; Δ{} · makes Integer
  let _t0 = call big  ; Δ{} · makes Integer
  let _t0 = call eq$Integer x y  ; Δ{}
  let _t0 = call le$List$Integer y x  ; Δ{}
  let _t0 = call le$List$Integer$own0 y x  ; Δ{}
  let _t0 = call le$List$Integer$own0_1 y x  ; Δ{}
  let _t0 = call le$List$Integer$own1 y x  ; Δ{}
  let _t0 = call showListItems$Acct xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Acct$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Integer xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Integer$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortArrDepth n 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = rtcall axion_bignum_lt x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = - hi lo  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call <=$Int _t0 16  ; Δ{}
  let _t1 = call >=$Int c n  ; Δ{}
  let _t1 = call axion_arrop_get$Integer a j  ; Δ{_t0} · makes Integer
  let _t1 = call sortTake$Acct _t0 xs  ; Δ{} · makes tuple2$List$Acct$List$Acct
  let _t1 = call sortTake$Integer _t0 xs  ; Δ{} · makes tuple2$List$Integer$List$Integer
  let _t1 = div _t0 2  ; Δ{}
  let _t1 = rtcall axion_bignum_from_i64 3  ; Δ{_t0} · makes Integer
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = call big  ; Δ{xs} · makes Integer
  let _t11 = call elemBy$Integer _t10 xs  ; Δ{_t10 xs}
  let _t12 = call show$Bool _t11  ; Δ{xs} · makes String
  let _t13 = putStrLn _t12  ; Δ{_t12 xs}
  let _t2 = - hi 1  ; Δ{a1}
  let _t2 = call le$Integer _t0 _t1  ; Δ{_t0 _t1}
  let _t2 = div _t1 2  ; Δ{}
  let _t2 = rtcall axion_bignum_mul _t0 _t1  ; Δ{_t0 _t1} · makes Integer
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = call big  ; Δ{_t2} · makes Integer
  let _t4 = call big  ; Δ{_t2 _t3} · makes Integer
  let _t4 = call sortArrHeapify$arr$Integer a lo _t0 _t3  ; Δ{} · makes Array$Integer
  let _t5 = - hi lo  ; Δ{_t4}
  let _t5 = rtcall axion_bignum_from_i64 2  ; Δ{_t2 _t3 _t4} · makes Integer
  let _t6 = rtcall axion_bignum_mul _t4 _t5  ; Δ{_t2 _t3 _t4 _t5} · makes Integer
  let _t7 = con Nil  ; Δ{_t2 _t3 _t6} · makes List$Integer
  let _t8 = con Cons _t6 _t7  ; Δ{_t2 _t3 _t6 _t7} · moves{_t6 _t7} · makes List$Integer
  let _t9 = con Cons _t3 _t8  ; Δ{_t2 _t3 _t8} · moves{_t3 _t8} · makes List$Integer
  let a1 = call axion_arrop_set$Integer a i y  ; Δ{x y} · makes Array$Integer
  let a1 = call sortArrOrder$arr$Integer a lo m  ; Δ{} · makes Array$Integer
  let a2 = call sortArrOrder$arr$Integer a1 m _t2  ; Δ{a1} · moves{a1} · makes Array$Integer
  let a3 = call sortArrOrder$arr$Integer a2 lo m  ; Δ{a2} · moves{a2} · makes Array$Integer
  let c = + _t0 1  ; Δ{}
  let i2 = call sortArrUp$arr$Integer a lo i j  ; Δ{}
  let j2 = call sortArrDown$arr$Integer a lo j i2  ; Δ{}
  let m = + lo _t1  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let x = call axion_arrop_get$Integer a i  ; Δ{} · makes Integer
  let xs = con Cons _t2 _t9  ; Δ{_t2 _t9} · moves{_t2 _t9} · makes List$Integer
  let y = call axion_arrop_get$Integer a j  ; Δ{x} · makes Integer
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_arrop_dropfrom$Integer _p _i  ; Δ{}
  ret call le$Acct x y  ; Δ{}
  ret call le$Acct$own0 x y  ; Δ{}
  ret call le$Acct$own0_1 x y  ; Δ{}
  ret call le$Acct$own1 x y  ; Δ{}
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call le$Integer y x  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call sortArrHeapOut$arr$Integer _t4 lo _t5  ; Δ{_t4} · moves{_t4} · makes Array$Integer
  ret call sortArrIntro$arr$Integer a 0 n _t0  ; Δ{} · makes Array$Integer
  ret call sortArrSwap$arr$Integer a3 lo m  ; Δ{a3} · moves{a3} · makes Array$Integer
  ret case _t1 of
  ret case _t1 of
  ret case _t13 of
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
  ret case ys of
  ret case ys of
  ret if _dd1 then
  ret if _dd2 then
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
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if b then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_eq x y  ; Δ{}
  ret rtcall axion_bignum_from_str "100000000000000000000"  ; Δ{} · makes Integer
  ret rtcall axion_bignum_to_string x  ; Δ{} · makes String
  ret rtcall axion_bignum_to_string x  ; Δ{} · makes String
/=$Integer x y  =
<=$Acct x y  =
<=$Acct$own0 x y  =
<=$Acct$own0_1 x y  =
<=$Acct$own1 x y  =
<=$Int x y  =
>=$Int x y  =
>=$Integer x y  =
axion_drop_Acct _p  =
axion_drop_Array _p  =
axion_drop_Array$Integer _p  =
axion_drop_List _p  =
axion_drop_List$Acct _p  =
axion_drop_List$Integer _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Integer _p  =
axion_drop_tuple2$Array$Integer$Int _p  =
axion_drop_tuple2$List$Acct$List$Acct _p  =
axion_drop_tuple2$List$Acct$List$Acct_skip_0 _p  =
axion_drop_tuple2$List$Integer$List$Integer _p  =
axion_drop_tuple2$List$Integer$List$Integer_skip_0 _p  =
big  =
elemBy$Integer x xs  =
eq$Acct x y  =
eq$Acct$own0 x y  =
eq$Acct$own0_1 x y  =
eq$Acct$own1 x y  =
eq$Integer x y  =
eq$Maybe$Integer x y  =
eq$Maybe$Integer$own0 x y  =
eq$Maybe$Integer$own0_1 x y  =
eq$Maybe$Integer$own1 x y  =
eq$String x y  =
le$Acct x y  =
le$Acct$own0 x y  =
le$Acct$own0_1 x y  =
le$Acct$own1 x y  =
le$Int x y  =
le$Integer x y  =
le$List$Integer x y  =
le$List$Integer$own0 x y  =
le$List$Integer$own0_1 x y  =
le$List$Integer$own1 x y  =
le$String x y  =
lt$List$Integer x y  =
lt$List$Integer$own0 x y  =
lt$List$Integer$own0_1 x y  =
lt$List$Integer$own1 x y  =
main  =
maxOr$Integer d xs  =
minOr$Integer d xs  =
not b  =
nub$Integer xs  =
nubDrop$Integer y xs  =
show$Acct x  =
show$Acct$own0 x  =
show$Bool x  =
show$Integer x  =
show$List$Acct xs  =
show$List$Acct$own0 xs  =
show$List$Integer xs  =
show$List$Integer$own0 xs  =
showArg$Integer x  =
showArg$String s  =
showListItems$Acct xs  =
showListItems$Acct$own0 xs  =
showListItems$Integer xs  =
showListItems$Integer$own0 xs  =
sort$Acct xs  =
sort$Integer xs  =
sortArrDepth n d  =
sortArrDown$arr$Integer a lo j i  =
sortArrHeap$arr$Integer a lo hi  =
sortArrHeapOut$arr$Integer a lo n  =
sortArrHeapify$arr$Integer a lo n i  =
sortArrIns$arr$Integer a lo k hi  =
sortArrIntro$arr$Integer a lo hi d  =
sortArrOrder$arr$Integer a i j  =
sortArrPart$arr$Integer a lo i j  =
sortArrPivot$arr$Integer a lo hi  =
sortArrSift$arr$Integer a lo i n  =
sortArrSink$arr$Integer a lo k  =
sortArrSwap$arr$Integer a i j  =
sortArrUp$arr$Integer a lo i j  =
sortArray$arr$Integer a  =
sortLeaf$Acct n xs  =
sortLeaf$Integer n xs  =
sortLength xs n  =
sortMerge$Acct xs ys  =
sortMerge$Integer xs ys  =
sortMergeL$Acct x xt ys  =
sortMergeL$Integer x xt ys  =
sortMergeR$Acct y yt xs  =
sortMergeR$Integer y yt xs  =
sortTake$Acct n xs  =
sortTake$Integer n xs  =

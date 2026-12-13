



























































































                                                      drop _t78 : String
                                                      let _d1000000 = putStrLn _t78  ; Δ{_t78}
                                                      let _t71 = tuple 1 "a"  ; Δ{} · makes heap
                                                      let _t72 = con Nil  ; Δ{_t71} · makes List$tuple2$Int$String
                                                      let _t73 = con Cons _t71 _t72  ; Δ{_t71 _t72} · moves{_t71 _t72} · makes List$tuple2$Int$String
                                                      let _t74 = tuple 1 "a"  ; Δ{_t73} · makes heap
                                                      let _t75 = con Nil  ; Δ{_t73 _t74} · makes List$tuple2$Int$String
                                                      let _t76 = con Cons _t74 _t75  ; Δ{_t73 _t74 _t75} · moves{_t74 _t75} · makes List$tuple2$Int$String
                                                      let _t77 = call eq$List$(Int,String)$own0_1 _t73 _t76  ; Δ{_t73 _t76} · moves{_t73 _t76}
                                                      let _t78 = call show$Bool _t77  ; Δ{} · makes String
                                                      ret _d1000000  ; Δ{}
                                                    _ ->
                                                  drop _t69 : String
                                                  let _t66 = tuple 2 "a"  ; Δ{} · makes heap
                                                  let _t67 = tuple 1 "b"  ; Δ{_t66} · makes heap
                                                  let _t68 = call >=$(Int,String)$own0_1 _t66 _t67  ; Δ{_t66 _t67} · moves{_t66 _t67}
                                                  let _t69 = call show$Bool _t68  ; Δ{} · makes String
                                                  let _t70 = putStrLn _t69  ; Δ{_t69}
                                                  ret case _t70 of
                                                _ ->
                                              drop _t64 : String
                                              let _t61 = tuple 2 "a"  ; Δ{} · makes heap
                                              let _t62 = tuple 1 "b"  ; Δ{_t61} · makes heap
                                              let _t63 = call <=$(Int,String)$own0_1 _t61 _t62  ; Δ{_t61 _t62} · moves{_t61 _t62}
                                              let _t64 = call show$Bool _t63  ; Δ{} · makes String
                                              let _t65 = putStrLn _t64  ; Δ{_t64}
                                              ret case _t65 of
                                            _ ->
                                          drop _t59 : String
                                          let _t56 = tuple 1 "a"  ; Δ{} · makes heap
                                          let _t57 = tuple 1 "b"  ; Δ{_t56} · makes heap
                                          let _t58 = call /=$(Int,String)$own0_1 _t56 _t57  ; Δ{_t56 _t57} · moves{_t56 _t57}
                                          let _t59 = call show$Bool _t58  ; Δ{} · makes String
                                          let _t60 = putStrLn _t59  ; Δ{_t59}
                                          ret case _t60 of
                                        _ ->
                                      drop _t49 : Integer
                                      drop _t50 : Integer
                                      drop _t54 : String
                                      let _t47 = call big  ; Δ{} · makes Integer
                                      let _t48 = tuple _t47 "k"  ; Δ{_t47} · moves{_t47} · makes heap
                                      let _t49 = call big  ; Δ{_t48} · makes Integer
                                      let _t50 = rtcall axion_bignum_from_i64 1  ; Δ{_t48 _t49} · makes Integer
                                      let _t51 = rtcall axion_bignum_sub _t49 _t50  ; Δ{_t48 _t49 _t50} · makes Integer
                                      let _t52 = tuple _t51 "z"  ; Δ{_t48 _t51} · moves{_t51} · makes heap
                                      let _t53 = call gt$(Integer,String)$own0_1 _t48 _t52  ; Δ{_t48 _t52} · moves{_t48 _t52}
                                      let _t54 = call show$Bool _t53  ; Δ{} · makes String
                                      let _t55 = putStrLn _t54  ; Δ{_t54}
                                      ret case _t55 of
                                    _ ->
                                  drop _t45 : String
                                  let _t40 = tuple 2 "x"  ; Δ{} · makes heap
                                  let _t41 = tuple 1 _t40  ; Δ{_t40} · moves{_t40} · makes heap
                                  let _t42 = tuple 2 "y"  ; Δ{_t41} · makes heap
                                  let _t43 = tuple 1 _t42  ; Δ{_t41 _t42} · moves{_t42} · makes heap
                                  let _t44 = call lt$(Int,(Int,String))$own0_1 _t41 _t43  ; Δ{_t41 _t43} · moves{_t41 _t43}
                                  let _t45 = call show$Bool _t44  ; Δ{} · makes String
                                  let _t46 = putStrLn _t45  ; Δ{_t45}
                                  ret case _t46 of
                                _ ->
                              drop _t38 : String
                              let _t33 = tuple 2 "x"  ; Δ{} · makes heap
                              let _t34 = tuple 1 _t33  ; Δ{_t33} · moves{_t33} · makes heap
                              let _t35 = tuple 2 "x"  ; Δ{_t34} · makes heap
                              let _t36 = tuple 1 _t35  ; Δ{_t34 _t35} · moves{_t35} · makes heap
                              let _t37 = call eq$(Int,(Int,String))$own0_1 _t34 _t36  ; Δ{_t34 _t36} · moves{_t34 _t36}
                              let _t38 = call show$Bool _t37  ; Δ{} · makes String
                              let _t39 = putStrLn _t38  ; Δ{_t38}
                              ret case _t39 of
                            _ ->
                          drop _t31 : String
                          let _t28 = tuple 0 ""  ; Δ{} · makes heap
                          let _t29 = call pairs  ; Δ{_t28} · makes List$tuple2$Int$String
                          let _t30 = call maxOr$(Int,String)$own0_1 _t28 _t29  ; Δ{_t28 _t29} · moves{_t28 _t29} · makes tuple2$Int$String
                          let _t31 = call show$(Int,String)$own0 _t30  ; Δ{_t30} · moves{_t30} · makes String
                          let _t32 = putStrLn _t31  ; Δ{_t31}
                          ret case _t32 of
                        _ ->
                      drop _t26 : String
                      let _t24 = call pairs  ; Δ{} · makes List$tuple2$Int$String
                      let _t25 = call nub$(Int,String) _t24  ; Δ{_t24} · moves{_t24} · makes List$tuple2$Int$String
                      let _t26 = call show$List$(Int,String)$own0 _t25  ; Δ{_t25} · moves{_t25} · makes String
                      let _t27 = putStrLn _t26  ; Δ{_t26}
                      ret case _t27 of
                    _ ->
                  drop _t22 : String
                  let _t20 = call pairs  ; Δ{} · makes List$tuple2$Int$String
                  let _t21 = call sort$(Int,String) _t20  ; Δ{_t20} · moves{_t20} · makes List$tuple2$Int$String
                  let _t22 = call show$List$(Int,String)$own0 _t21  ; Δ{_t21} · moves{_t21} · makes String
                  let _t23 = putStrLn _t22  ; Δ{_t22}
                  ret case _t23 of
                _ ->
              drop _t18 : String
              drop a1 : tuple2$Int$String
              drop a1 : tuple2$Int$String
              drop b1 : tuple2$Int$String
              drop b1 : tuple2$Int$String
              drop x : tuple2$Int$String
              drop x : tuple2$Int$String
              drop x : tuple2$Int$String
              drop x : tuple2$Int$String
              drop x : tuple2$Int$tuple2$Int$String skip{1}
              drop x : tuple2$Int$tuple2$Int$String skip{1}
              drop x : tuple2$Int$tuple2$Int$String skip{1}
              drop x : tuple2$Int$tuple2$Int$String skip{1}
              drop x : tuple2$Integer$String
              drop x : tuple2$Integer$String
              drop x : tuple2$Integer$String
              drop x : tuple2$Integer$String
              drop y : tuple2$Int$String
              drop y : tuple2$Int$String
              drop y : tuple2$Int$String
              drop y : tuple2$Int$String
              drop y : tuple2$Int$tuple2$Int$String skip{1}
              drop y : tuple2$Int$tuple2$Int$String skip{1}
              drop y : tuple2$Int$tuple2$Int$String skip{1}
              drop y : tuple2$Int$tuple2$Int$String skip{1}
              drop y : tuple2$Integer$String
              drop y : tuple2$Integer$String
              drop y : tuple2$Integer$String
              drop y : tuple2$Integer$String
              let _d1000000 = call le$(Int,String)$own0 a1 b1  ; Δ{x}
              let _d1000000 = call le$(Int,String)$own0_1 a1 b1  ; Δ{x y}
              let _d1000000 = call le$(Int,String)$own1 a1 b1  ; Δ{y}
              let _d1000000 = call le$String a1 b1  ; Δ{x y}
              let _d1000000 = call le$String a1 b1  ; Δ{x y}
              let _d1000000 = call le$String a1 b1  ; Δ{x}
              let _d1000000 = call le$String a1 b1  ; Δ{x}
              let _d1000000 = call le$String a1 b1  ; Δ{y}
              let _d1000000 = call le$String a1 b1  ; Δ{y}
              let _t15 = tuple 2 "a"  ; Δ{} · makes heap
              let _t16 = call pairs  ; Δ{_t15} · makes List$tuple2$Int$String
              let _t17 = call elemBy$(Int,String)$own0_1 _t15 _t16  ; Δ{_t15 _t16} · moves{_t15 _t16}
              let _t18 = call show$Bool _t17  ; Δ{} · makes String
              let _t19 = putStrLn _t18  ; Δ{_t18}
              ret 1  ; Δ{x y}
              ret 1  ; Δ{x}
              ret 1  ; Δ{y}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret 1  ; Δ{}
              ret _d1000000  ; Δ{x y}
              ret _d1000000  ; Δ{x}
              ret _d1000000  ; Δ{y}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret call le$(Int,String) a1 b1  ; Δ{}
              ret call le$String a1 b1  ; Δ{}
              ret call le$String a1 b1  ; Δ{}
              ret case _t19 of
            _ ->
            drop _t2 : tuple2$tuple2$Int$String$List$tuple2$Int$String skip{0 1}
            drop _t5 : tuple2$List$tuple2$Int$String$List$tuple2$Int$String skip{0 1}
            drop a1 : List$tuple2$Int$String
            drop a1 : List$tuple2$Int$String
            drop a1 : tuple2$Int$String
            drop a1 : tuple2$Int$String
            drop a1 : tuple2$Int$String
            drop a1 : tuple2$Int$String
            drop b1 : List$tuple2$Int$String
            drop b1 : List$tuple2$Int$String
            drop b1 : tuple2$Int$String
            drop b1 : tuple2$Int$String
            drop b1 : tuple2$Int$String
            drop b1 : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$String
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Int$tuple2$Int$String skip{1}
            drop x : tuple2$Integer$String
            drop x : tuple2$Integer$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$String
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Int$tuple2$Int$String skip{1}
            drop y : tuple2$Integer$String
            drop y : tuple2$Integer$String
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
            let _d1000000 = call eq$(Int,String)$own0 a1 b1  ; Δ{x}
            let _d1000000 = call eq$(Int,String)$own0_1 a1 b1  ; Δ{x y}
            let _d1000000 = call eq$(Int,String)$own1 a1 b1  ; Δ{y}
            let _d1000000 = call eq$String a1 b1  ; Δ{x y}
            let _d1000000 = call eq$String a1 b1  ; Δ{x}
            let _d1000000 = call eq$String a1 b1  ; Δ{y}
            let _t1 = call le$Int b0 a0  ; Δ{x y}
            let _t1 = call le$Int b0 a0  ; Δ{x y}
            let _t1 = call le$Int b0 a0  ; Δ{x}
            let _t1 = call le$Int b0 a0  ; Δ{x}
            let _t1 = call le$Int b0 a0  ; Δ{y}
            let _t1 = call le$Int b0 a0  ; Δ{y}
            let _t1 = call le$Int b0 a0  ; Δ{}
            let _t1 = call le$Int b0 a0  ; Δ{}
            let _t1 = call le$Integer b0 a0  ; Δ{x y}
            let _t1 = call le$Integer b0 a0  ; Δ{x}
            let _t1 = call le$Integer b0 a0  ; Δ{y}
            let _t1 = call le$Integer b0 a0  ; Δ{}
            let _t3 = con Cons z r  ; Δ{_t2 z} · moves{z}
            let _t6 = call sortMerge$(Int,String) a b  ; Δ{_t2 _t5} · makes List$tuple2$Int$String
            ret 0  ; Δ{x y}
            ret 0  ; Δ{x y}
            ret 0  ; Δ{x}
            ret 0  ; Δ{x}
            ret 0  ; Δ{y}
            ret 0  ; Δ{y}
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
            ret _d1000000  ; Δ{x y}
            ret _d1000000  ; Δ{x}
            ret _d1000000  ; Δ{y}
            ret _d1000000  ; Δ{}
            ret _d1000000  ; Δ{}
            ret _d1000000  ; Δ{}
            ret call eq$(Int,String) a1 b1  ; Δ{}
            ret call eq$List$(Int,String) a1 b1  ; Δ{}
            ret call eq$List$(Int,String)$own0 a1 b1  ; Δ{a1} · moves{a1}
            ret call eq$List$(Int,String)$own0_1 a1 b1  ; Δ{a1 b1} · moves{a1 b1}
            ret call eq$List$(Int,String)$own1 a1 b1  ; Δ{b1} · moves{b1}
            ret call eq$String a1 b1  ; Δ{}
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
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple y2 _t3  ; Δ{_t2} · makes heap
          (b, r2) ->
          (y2, r) ->
          drop _t0 : tuple2$tuple2$Int$String$List$tuple2$Int$String skip{0 1}
          drop _t13 : String
          drop a0 : tuple2$Int$String
          drop a0 : tuple2$Int$String
          drop a1 : List$tuple2$Int$String
          drop a1 : List$tuple2$Int$String
          drop x : List$tuple2$Int$String
          drop x : List$tuple2$Int$String
          drop x : List$tuple2$Int$String
          drop x : List$tuple2$Int$String
          drop y
          drop y
          drop y : List$tuple2$Int$String
          drop y : List$tuple2$Int$String
          drop y : List$tuple2$Int$String
          drop y : List$tuple2$Int$String
          drop y : List$tuple2$Int$String
          drop y : List$tuple2$Int$String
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
          let _d1000000 = con Cons y2 _t1  ; Δ{_t0 _t1} · moves{_t1}
          let _t0 = call eq$(Int,String) a0 b0  ; Δ{}
          let _t0 = call eq$(Int,String)$own0 a0 b0  ; Δ{a0 a1} · moves{a0}
          let _t0 = call eq$(Int,String)$own0_1 a0 b0  ; Δ{a0 a1 b0 b1} · moves{a0 b0}
          let _t0 = call eq$(Int,String)$own1 a0 b0  ; Δ{b0 b1} · moves{b0}
          let _t0 = call eq$Int a0 b0  ; Δ{x y}
          let _t0 = call eq$Int a0 b0  ; Δ{x y}
          let _t0 = call eq$Int a0 b0  ; Δ{x}
          let _t0 = call eq$Int a0 b0  ; Δ{x}
          let _t0 = call eq$Int a0 b0  ; Δ{y}
          let _t0 = call eq$Int a0 b0  ; Δ{y}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t0 = call le$Int a0 b0  ; Δ{x y}
          let _t0 = call le$Int a0 b0  ; Δ{x y}
          let _t0 = call le$Int a0 b0  ; Δ{x}
          let _t0 = call le$Int a0 b0  ; Δ{x}
          let _t0 = call le$Int a0 b0  ; Δ{y}
          let _t0 = call le$Int a0 b0  ; Δ{y}
          let _t0 = call le$Int a0 b0  ; Δ{}
          let _t0 = call le$Int a0 b0  ; Δ{}
          let _t0 = call le$Integer a0 b0  ; Δ{x y}
          let _t0 = call le$Integer a0 b0  ; Δ{x}
          let _t0 = call le$Integer a0 b0  ; Δ{y}
          let _t0 = call le$Integer a0 b0  ; Δ{}
          let _t1 = call nub$(Int,String) rest  ; Δ{_t0} · makes List$tuple2$Int$String
          let _t10 = tuple 1 "a"  ; Δ{} · makes heap
          let _t11 = call pairs  ; Δ{_t10} · makes List$tuple2$Int$String
          let _t12 = call elemBy$(Int,String)$own0_1 _t10 _t11  ; Δ{_t10 _t11} · moves{_t10 _t11}
          let _t13 = call show$Bool _t12  ; Δ{} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13}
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
          ret _d1000000  ; Δ{_t0}
          ret case _t14 of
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
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (b0, b1) ->
        (y2, rest) ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Cons b0 b1 ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t2 : tuple2$List$tuple2$Int$String$List$tuple2$Int$String skip{0 1}
        drop d : tuple2$Int$String
        drop d : tuple2$Int$String
        drop d : tuple2$Int$String
        drop d : tuple2$Int$String
        drop x : tuple2$Int$String
        drop x : tuple2$Int$String
        drop xs
        drop xs
        drop y : tuple2$Int$String
        drop y : tuple2$Int$String
        drop ys : List$tuple2$Int$String
        drop ys : List$tuple2$Int$String
        drop z : tuple2$Int$String
        let $aliascopy1 = call axion_copy_tuple2$Int$String d  ; Δ{y ys} · makes tuple2$Int$String
        let $aliascopy1 = call axion_copy_tuple2$Int$String d  ; Δ{y ys} · makes tuple2$Int$String
        let $aliascopy1 = call axion_copy_tuple2$Int$String d  ; Δ{} · makes tuple2$Int$String
        let $aliascopy1 = call axion_copy_tuple2$Int$String d  ; Δ{} · makes tuple2$Int$String
        let _t1 = call sortMergeR$(Int,String) y yt xt  ; Δ{x xt} · moves{xt} · makes List$tuple2$Int$String
        let _t1 = call sortMergeR$(Int,String) y yt xt  ; Δ{y yt} · moves{y yt} · makes List$tuple2$Int$String
        let _t2 = call nubDrop$(Int,String) y zs  ; Δ{z zs} · moves{zs} · makes tuple2$tuple2$Int$String$List$tuple2$Int$String
        let _t2 = call sortMergeL$(Int,String) x xt yt  ; Δ{x xt} · moves{x xt} · makes List$tuple2$Int$String
        let _t2 = call sortMergeL$(Int,String) x xt yt  ; Δ{y yt} · moves{yt} · makes List$tuple2$Int$String
        let _t2 = con Nil  ; Δ{} · makes List$tuple2$Int$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$tuple2$Int$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$tuple2$Int$String
        let _t5 = call sortTake$(Int,String) _t4 r  ; Δ{_t2} · makes tuple2$List$tuple2$Int$String$List$tuple2$Int$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$tuple2$Int$String
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret call elemBy$(Int,String) x ys  ; Δ{}
        ret call elemBy$(Int,String)$own0 x ys  ; Δ{}
        ret call elemBy$(Int,String)$own0_1 x ys  ; Δ{ys} · moves{ys}
        ret call elemBy$(Int,String)$own1 x ys  ; Δ{ys} · moves{ys}
        ret call maxOr$(Int,String) y ys  ; Δ{} · makes tuple2$Int$String
        ret call maxOr$(Int,String) y ys  ; Δ{} · makes tuple2$Int$String
        ret call maxOr$(Int,String)$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes tuple2$Int$String
        ret call maxOr$(Int,String)$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes tuple2$Int$String
        ret call maxOr$(Int,String)$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes tuple2$Int$String
        ret call maxOr$(Int,String)$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes tuple2$Int$String
        ret call maxOr$(Int,String)$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Int$String
        ret call maxOr$(Int,String)$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$Int$String
        ret call nubDrop$(Int,String) y zs  ; Δ{zs} · moves{zs} · makes tuple2$tuple2$Int$String$List$tuple2$Int$String
        ret case _t2 of
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t5 xt  ; Δ{_t5 xt} · moves{_t5 xt} · makes heap
      (a, r) ->
      Cons x xt ->
      Nil ->
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t1 : tuple2$List$tuple2$Int$String$List$tuple2$Int$String skip{0}
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t8 : String
      drop c1 : String
      drop d : tuple2$Int$String
      drop d : tuple2$Int$String
      drop p : tuple2$Int$String skip{1}
      drop x
      drop x
      drop x : tuple2$Int$String
      drop x : tuple2$Int$String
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
      drop xs : List$tuple2$Int$String
      drop xs : List$tuple2$Int$String
      drop xs : List$tuple2$Int$String
      drop xs : List$tuple2$Int$String
      drop ys
      drop ys : List$tuple2$Int$String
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
      let $aliascopy0 = call axion_copy_tuple2$Int$String d  ; Δ{} · makes tuple2$Int$String
      let $aliascopy0 = call axion_copy_tuple2$Int$String d  ; Δ{} · makes tuple2$Int$String
      let $aliascopy0 = call axion_copy_tuple2$Int$String d  ; Δ{} · makes tuple2$Int$String
      let $aliascopy0 = call axion_copy_tuple2$Int$String d  ; Δ{} · makes tuple2$Int$String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call eq$(Int,String) x y  ; Δ{}
      let _t0 = call eq$(Int,String) x y  ; Δ{}
      let _t0 = call eq$(Int,String)$own1 x y  ; Δ{y ys} · moves{y}
      let _t0 = call eq$(Int,String)$own1 x y  ; Δ{y ys} · moves{y}
      let _t0 = call le$(Int,String) d y  ; Δ{y ys}
      let _t0 = call le$(Int,String) d y  ; Δ{y ys}
      let _t0 = call le$(Int,String) d y  ; Δ{}
      let _t0 = call le$(Int,String) d y  ; Δ{}
      let _t0 = call le$(Int,String) x y  ; Δ{x xt}
      let _t0 = call le$(Int,String) x y  ; Δ{y yt}
      let _t0 = call nubDrop$(Int,String) y ys  ; Δ{y ys} · moves{y ys} · makes tuple2$tuple2$Int$String$List$tuple2$Int$String
      let _t0 = call show$(Int,String) y  ; Δ{} · makes String
      let _t0 = call show$(Int,String)$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int c0  ; Δ{p} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = con Nil  ; Δ{}
      let _t1 = call eq$(Int,String) y z  ; Δ{z zs}
      let _t1 = call show$String c1  ; Δ{_t0 p} · makes String
      let _t1 = call show$String c1  ; Δ{_t0} · makes String
      let _t1 = call showListItems$(Int,String) ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$(Int,String)$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t5 = call mk 1  ; Δ{} · makes tuple2$Int$String
      let _t6 = call mk 2  ; Δ{_t5} · makes tuple2$Int$String
      let _t7 = call lt$(Int,String)$own0_1 _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6}
      let _t8 = call show$Bool _t7  ; Δ{} · makes String
      let _t9 = putStrLn _t8  ; Δ{_t8}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$(Int,String) x xt ys  ; Δ{x xt} · moves{x xt} · makes List$tuple2$Int$String
      ret case _t0 of
      ret case _t9 of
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
      ret con Cons x xt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Nil  ; Δ{}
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
      ret if _t1 then
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret tuple y _t0  ; Δ{} · makes heap
      ret ys  ; Δ{}
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (a0, a1) ->
    (c0, c1) ->
    (c0, c1) ->
    (s, _) ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
    Cons a0 a1 ->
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
    Cons y yt ->
    Cons z zs ->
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
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = con Nil  ; Δ{} · makes List$tuple2$Int$String
    let _t1 = div n 2  ; Δ{}
    let _t2 = call sortTake$(Int,String) _t1 xs  ; Δ{} · makes tuple2$List$tuple2$Int$String$List$tuple2$Int$String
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
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$String _dd1  ; Δ{}
    ret call sortLeaf$(Int,String) n xs  ; Δ{} · makes tuple2$List$tuple2$Int$String$List$tuple2$Int$String
    ret case _t2 of
    ret case xs of
    ret rtcall axion_bignum_eq x y  ; Δ{}
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
  ; Δ{_t0}
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2 z}
  ; Δ{_t2}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a1 b1}
  ; Δ{a1}
  ; Δ{b1}
  ; Δ{x xt}
  ; Δ{x y}
  ; Δ{x y}
  ; Δ{x y}
  ; Δ{x y}
  ; Δ{x y}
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
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y yt}
  ; Δ{ys}
  ; Δ{ys}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
  ; Δ{y}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t3 : String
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
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$tuple2$Int$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$tuple2$Int$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$Int$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$tuple2$Int$String _dd2  ; Δ{}
  let _dd3 = rtcall axion_bignum_free _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call eq$(Int,String) x y  ; Δ{}
  let _t0 = call eq$(Int,String)$own0 x y  ; Δ{}
  let _t0 = call eq$(Int,String)$own0_1 x y  ; Δ{}
  let _t0 = call eq$(Int,String)$own1 x y  ; Δ{}
  let _t0 = call le$(Int,(Int,String)) y x  ; Δ{}
  let _t0 = call le$(Int,(Int,String))$own0 y x  ; Δ{}
  let _t0 = call le$(Int,(Int,String))$own0_1 y x  ; Δ{}
  let _t0 = call le$(Int,(Int,String))$own1 y x  ; Δ{}
  let _t0 = call le$(Int,String) y x  ; Δ{}
  let _t0 = call le$(Int,String)$own0 y x  ; Δ{}
  let _t0 = call le$(Int,String)$own0_1 y x  ; Δ{}
  let _t0 = call le$(Int,String)$own1 y x  ; Δ{}
  let _t0 = call le$(Integer,String) x y  ; Δ{}
  let _t0 = call le$(Integer,String)$own0 x y  ; Δ{}
  let _t0 = call le$(Integer,String)$own0_1 x y  ; Δ{}
  let _t0 = call le$(Integer,String)$own1 x y  ; Δ{}
  let _t0 = call mk 1  ; Δ{} · makes tuple2$Int$String
  let _t0 = call showListItems$(Int,String) xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$(Int,String)$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = rtcall axion_bignum_lt x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = tuple 3 "c"  ; Δ{} · makes heap
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call mk 1  ; Δ{_t0} · makes tuple2$Int$String
  let _t1 = call sortTake$(Int,String) _t0 xs  ; Δ{} · makes tuple2$List$tuple2$Int$String$List$tuple2$Int$String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = tuple 1 "b"  ; Δ{_t0} · makes heap
  let _t2 = call eq$(Int,String)$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = tuple 1 "a"  ; Δ{_t0 _t1} · makes heap
  let _t3 = call show$Bool _t2  ; Δ{} · makes String
  let _t3 = tuple 3 "c"  ; Δ{_t0 _t1 _t2} · makes heap
  let _t4 = con Nil  ; Δ{_t0 _t1 _t2 _t3} · makes List$tuple2$Int$String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let _t5 = con Cons _t3 _t4  ; Δ{_t0 _t1 _t2 _t3 _t4} · moves{_t3 _t4} · makes List$tuple2$Int$String
  let _t6 = con Cons _t2 _t5  ; Δ{_t0 _t1 _t2 _t5} · moves{_t2 _t5} · makes List$tuple2$Int$String
  let _t7 = con Cons _t1 _t6  ; Δ{_t0 _t1 _t6} · moves{_t1 _t6} · makes List$tuple2$Int$String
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
  ret call le$(Int,String) x y  ; Δ{}
  ret call le$(Int,String) y x  ; Δ{}
  ret call le$(Int,String)$own0 x y  ; Δ{}
  ret call le$(Int,String)$own0 y x  ; Δ{}
  ret call le$(Int,String)$own0_1 x y  ; Δ{}
  ret call le$(Int,String)$own0_1 y x  ; Δ{}
  ret call le$(Int,String)$own1 x y  ; Δ{}
  ret call le$(Int,String)$own1 y x  ; Δ{}
  ret case _t1 of
  ret case _t4 of
  ret case p of
  ret case p of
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
  ret case ys of
  ret con Cons _t0 _t7  ; Δ{_t0 _t7} · moves{_t0 _t7} · makes List$tuple2$Int$String
  ret if _dd1 then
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
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_from_str "100000000000000000000"  ; Δ{} · makes Integer
  ret showInt x  ; Δ{} · makes String
  ret tuple n "a"  ; Δ{} · makes heap
/=$(Int,String) x y  =
/=$(Int,String)$own0 x y  =
/=$(Int,String)$own0_1 x y  =
/=$(Int,String)$own1 x y  =
<=$(Int,String) x y  =
<=$(Int,String)$own0 x y  =
<=$(Int,String)$own0_1 x y  =
<=$(Int,String)$own1 x y  =
>=$(Int,String) x y  =
>=$(Int,String)$own0 x y  =
>=$(Int,String)$own0_1 x y  =
>=$(Int,String)$own1 x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Int$String _p  =
axion_drop_tuple2$Int$String _p  =
axion_drop_tuple2$Int$tuple2$Int$String _p  =
axion_drop_tuple2$Integer$String _p  =
axion_drop_tuple2$List$tuple2$Int$String$List$tuple2$Int$String _p  =
axion_drop_tuple2$List$tuple2$Int$String$List$tuple2$Int$String_skip_0 _p  =
big  =
elemBy$(Int,String) x xs  =
elemBy$(Int,String)$own0 x xs  =
elemBy$(Int,String)$own0_1 x xs  =
elemBy$(Int,String)$own1 x xs  =
eq$(Int,(Int,String)) x y  =
eq$(Int,(Int,String))$own0 x y  =
eq$(Int,(Int,String))$own0_1 x y  =
eq$(Int,(Int,String))$own1 x y  =
eq$(Int,String) x y  =
eq$(Int,String)$own0 x y  =
eq$(Int,String)$own0_1 x y  =
eq$(Int,String)$own1 x y  =
eq$Int x y  =
eq$List$(Int,String) x y  =
eq$List$(Int,String)$own0 x y  =
eq$List$(Int,String)$own0_1 x y  =
eq$List$(Int,String)$own1 x y  =
eq$String x y  =
gt$(Integer,String) x y  =
gt$(Integer,String)$own0 x y  =
gt$(Integer,String)$own0_1 x y  =
gt$(Integer,String)$own1 x y  =
le$(Int,(Int,String)) x y  =
le$(Int,(Int,String))$own0 x y  =
le$(Int,(Int,String))$own0_1 x y  =
le$(Int,(Int,String))$own1 x y  =
le$(Int,String) x y  =
le$(Int,String)$own0 x y  =
le$(Int,String)$own0_1 x y  =
le$(Int,String)$own1 x y  =
le$(Integer,String) x y  =
le$(Integer,String)$own0 x y  =
le$(Integer,String)$own0_1 x y  =
le$(Integer,String)$own1 x y  =
le$Int x y  =
le$Integer x y  =
le$String x y  =
lt$(Int,(Int,String)) x y  =
lt$(Int,(Int,String))$own0 x y  =
lt$(Int,(Int,String))$own0_1 x y  =
lt$(Int,(Int,String))$own1 x y  =
lt$(Int,String) x y  =
lt$(Int,String)$own0 x y  =
lt$(Int,String)$own0_1 x y  =
lt$(Int,String)$own1 x y  =
main  =
maxOr$(Int,String) d xs  =
maxOr$(Int,String)$own0 d xs  =
maxOr$(Int,String)$own0_1 d xs  =
maxOr$(Int,String)$own1 d xs  =
mk n  =
nub$(Int,String) xs  =
nubDrop$(Int,String) y xs  =
pairs  =
show$(Int,String) p  =
show$(Int,String)$own0 p  =
show$Bool x  =
show$Int x  =
show$List$(Int,String) xs  =
show$List$(Int,String)$own0 xs  =
show$String s  =
showListItems$(Int,String) xs  =
showListItems$(Int,String)$own0 xs  =
sort$(Int,String) xs  =
sortLeaf$(Int,String) n xs  =
sortLength xs n  =
sortMerge$(Int,String) xs ys  =
sortMergeL$(Int,String) x xt ys  =
sortMergeR$(Int,String) y yt xs  =
sortTake$(Int,String) n xs  =

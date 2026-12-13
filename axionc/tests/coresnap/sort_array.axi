




















































































                                              drop _t60 : String
                                              drop _t62 : String
                                              drop _t64 : String
                                              drop _t65 : String
                                              drop _t66 : String
                                              drop _t67 : String
                                              drop _t68 : String
                                              drop b : Array
                                              let _d1000000 = putStrLn _t68  ; Δ{_t68}
                                              let _t56 = 0  ; Δ{}
                                              let _t57 = newArray 3 _t56  ; Δ{} · makes Array
                                              let _t58 = call bl _t57  ; Δ{_t57} · moves{_t57} · makes Array
                                              let _t59 = rtcall axion_array_get b 0  ; Δ{b}
                                              let _t60 = call show$Bool _t59  ; Δ{b} · makes String
                                              let _t61 = rtcall axion_array_get b 1  ; Δ{_t60 b}
                                              let _t62 = call show$Bool _t61  ; Δ{_t60 b} · makes String
                                              let _t63 = rtcall axion_array_get b 2  ; Δ{_t60 _t62 b}
                                              let _t64 = call show$Bool _t63  ; Δ{_t60 _t62} · makes String
                                              let _t65 = rtcall axion_strcat " " _t64  ; Δ{_t60 _t62 _t64} · makes String
                                              let _t66 = rtcall axion_strcat _t62 _t65  ; Δ{_t60 _t62 _t65} · makes String
                                              let _t67 = rtcall axion_strcat " " _t66  ; Δ{_t60 _t66} · makes String
                                              let _t68 = rtcall axion_strcat _t60 _t67  ; Δ{_t60 _t67} · makes String
                                              let b = call sortArray$Bool _t58  ; Δ{_t58} · moves{_t58} · makes Array
                                              ret _d1000000  ; Δ{}
                                            _ ->
                                          drop _t42 : String
                                          drop _t44 : String
                                          drop _t46 : String
                                          drop _t48 : String
                                          drop _t49 : String
                                          drop _t50 : String
                                          drop _t51 : String
                                          drop _t52 : String
                                          drop _t53 : String
                                          drop _t54 : String
                                          drop f : Array
                                          let _t39 = newArray 4 0f  ; Δ{} · makes Array
                                          let _t40 = call fl _t39  ; Δ{_t39} · moves{_t39} · makes Array
                                          let _t41 = rtcall axion_array_get f 0  ; Δ{f}
                                          let _t42 = call show$Float _t41  ; Δ{f} · makes String
                                          let _t43 = rtcall axion_array_get f 1  ; Δ{_t42 f}
                                          let _t44 = call show$Float _t43  ; Δ{_t42 f} · makes String
                                          let _t45 = rtcall axion_array_get f 2  ; Δ{_t42 _t44 f}
                                          let _t46 = call show$Float _t45  ; Δ{_t42 _t44 f} · makes String
                                          let _t47 = rtcall axion_array_get f 3  ; Δ{_t42 _t44 _t46 f}
                                          let _t48 = call show$Float _t47  ; Δ{_t42 _t44 _t46} · makes String
                                          let _t49 = rtcall axion_strcat " " _t48  ; Δ{_t42 _t44 _t46 _t48} · makes String
                                          let _t50 = rtcall axion_strcat _t46 _t49  ; Δ{_t42 _t44 _t46 _t49} · makes String
                                          let _t51 = rtcall axion_strcat " " _t50  ; Δ{_t42 _t44 _t50} · makes String
                                          let _t52 = rtcall axion_strcat _t44 _t51  ; Δ{_t42 _t44 _t51} · makes String
                                          let _t53 = rtcall axion_strcat " " _t52  ; Δ{_t42 _t52} · makes String
                                          let _t54 = rtcall axion_strcat _t42 _t53  ; Δ{_t42 _t53} · makes String
                                          let _t55 = putStrLn _t54  ; Δ{_t54}
                                          let f = call sortArray$Float _t40  ; Δ{_t40} · moves{_t40} · makes Array
                                          ret case _t55 of
                                        _ ->
                                      drop _t35 : Array
                                      drop _t37 : String
                                      let _t34 = newArray 1 4  ; Δ{} · makes Array
                                      let _t35 = call sortArray$Int _t34  ; Δ{_t34} · moves{_t34} · makes Array
                                      let _t36 = call toList _t35 0 1  ; Δ{_t35} · makes List$Int
                                      let _t37 = call show$List$Int$own0 _t36  ; Δ{_t36} · moves{_t36} · makes String
                                      let _t38 = putStrLn _t37  ; Δ{_t37}
                                      ret case _t38 of
                                    _ ->
                                  drop _t30 : Array
                                  drop _t32 : String
                                  let _t29 = newArray 0 4  ; Δ{} · makes Array
                                  let _t30 = call sortArray$Int _t29  ; Δ{_t29} · moves{_t29} · makes Array
                                  let _t31 = rtcall axion_array_len _t30  ; Δ{_t30}
                                  let _t32 = call show$Int _t31  ; Δ{} · makes String
                                  let _t33 = putStrLn _t32  ; Δ{_t32}
                                  ret case _t33 of
                                _ ->
                              drop _t25 : Array
                              drop _t27 : String
                              let _t23 = newArray 2 0  ; Δ{} · makes Array
                              let _t24 = call fillWith _t23 0 2 3 10  ; Δ{_t23} · moves{_t23} · makes Array
                              let _t25 = call sortArray$Int _t24  ; Δ{_t24} · moves{_t24} · makes Array
                              let _t26 = call toList _t25 0 2  ; Δ{_t25} · makes List$Int
                              let _t27 = call show$List$Int$own0 _t26  ; Δ{_t26} · moves{_t26} · makes String
                              let _t28 = putStrLn _t27  ; Δ{_t27}
                              ret case _t28 of
                            _ ->
                          drop _t21 : String
                          drop s2 : Array
                          let _t20 = call toList s2 195 200  ; Δ{s2} · makes List$Int
                          let _t21 = call show$List$Int$own0 _t20  ; Δ{_t20} · moves{_t20} · makes String
                          let _t22 = putStrLn _t21  ; Δ{_t21}
                          let s2 = call sortArray$Int d  ; Δ{d} · moves{d} · makes Array
                          ret case _t22 of
                        _ ->
                      drop _t18 : String
                      let _t15 = newArray 200 0  ; Δ{} · makes Array
                      let _t16 = call fillDesc _t15 0 200  ; Δ{_t15} · moves{_t15} · makes Array
                      let _t17 = call toList d 0 5  ; Δ{d} · makes List$Int
                      let _t18 = call show$List$Int$own0 _t17  ; Δ{_t17 d} · moves{_t17} · makes String
                      let _t19 = putStrLn _t18  ; Δ{_t18 d}
                      let d = call sortArray$Int _t16  ; Δ{_t16} · moves{_t16} · makes Array
                      ret case _t19 of
                    _ ->
                  drop _t13 : String
                  let _t12 = call heapPath 5 17  ; Δ{}
                  let _t13 = call show$Bool _t12  ; Δ{} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13}
                  ret case _t14 of
                _ ->
              drop _t10 : String
              let _t10 = call show$Bool _t9  ; Δ{} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10}
              let _t9 = call heapPath 300 13  ; Δ{}
              ret case _t11 of
            _ ->
            drop _t5 : tuple2$List$Int$List$Int skip{0 1}
            drop a1 : List$Int
            drop a1 : List$Int
            drop b1 : List$Int
            drop b1 : List$Int
            let _t6 = call sortMerge$Int a b  ; Δ{_t2 _t5} · makes List$Int
            ret 0  ; Δ{a0 b0}
            ret 0  ; Δ{a0}
            ret 0  ; Δ{b0}
            ret 0  ; Δ{}
            ret call eq$List$Int a1 b1  ; Δ{}
            ret call eq$List$Int$own0 a1 b1  ; Δ{a0 a1} · moves{a1}
            ret call eq$List$Int$own0_1 a1 b1  ; Δ{a0 a1 b0 b1} · moves{a1 b1}
            ret call eq$List$Int$own1 a1 b1  ; Δ{b0 b1} · moves{b1}
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          drop _t7
          drop _t7
          drop _t7
          drop _t7 : String
          drop a1 : List$Int
          drop a1 : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop x : List$Int
          drop y
          drop y
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          drop y : List$Int
          else
          else
          else
          else
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1 b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{a0 a1}
          let _t0 = call eq$Int a0 b0  ; Δ{b0 b1}
          let _t0 = call eq$Int a0 b0  ; Δ{}
          let _t10 = + p 1  ; Δ{_t9}
          let _t10 = + p 1  ; Δ{_t9}
          let _t10 = + p 1  ; Δ{_t9}
          let _t11 = - d 1  ; Δ{_t9}
          let _t11 = - d 1  ; Δ{_t9}
          let _t11 = - d 1  ; Δ{_t9}
          let _t6 = call sameAsList 200 5 1  ; Δ{}
          let _t7 = call show$Bool _t6  ; Δ{} · makes String
          let _t8 = - d 1  ; Δ{}
          let _t8 = - d 1  ; Δ{}
          let _t8 = - d 1  ; Δ{}
          let _t8 = putStrLn _t7  ; Δ{_t7}
          let _t9 = call sortArrIntro$Bool a2 lo p _t8  ; Δ{} · makes Array
          let _t9 = call sortArrIntro$Float a2 lo p _t8  ; Δ{} · makes Array
          let _t9 = call sortArrIntro$Int a2 lo p _t8  ; Δ{} · makes Array
          ret 0  ; Δ{a0}
          ret 0  ; Δ{a0}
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
          ret call sortArrIntro$Bool _t9 _t10 hi _t11  ; Δ{_t9} · moves{_t9} · makes Array
          ret call sortArrIntro$Float _t9 _t10 hi _t11  ; Δ{_t9} · moves{_t9} · makes Array
          ret call sortArrIntro$Int _t9 _t10 hi _t11  ; Δ{_t9} · moves{_t9} · makes Array
          ret case _t8 of
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
        (a2, p) ->
        (a2, p) ->
        (a2, p) ->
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
        drop _t2 : tuple2$List$Int$List$Int skip{0 1}
        drop xs
        drop xs
        let _t1 = call sortMergeR$Int y yt xt  ; Δ{x xt} · moves{xt} · makes List$Int
        let _t1 = call sortMergeR$Int y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Int
        let _t2 = call sortMergeL$Int x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Int
        let _t2 = call sortMergeL$Int x xt yt  ; Δ{y yt} · moves{yt} · makes List$Int
        let _t2 = con Nil  ; Δ{} · makes List$Int
        let _t3 = con Nil  ; Δ{_t2} · makes List$Int
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$Int
        let _t5 = call sortTake$Int _t4 r  ; Δ{_t2} · makes tuple2$List$Int$List$Int
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Int
        ret + c 1  ; Δ{}
        ret + c 1  ; Δ{}
        ret + c 1  ; Δ{}
        ret c  ; Δ{}
        ret c  ; Δ{}
        ret c  ; Δ{}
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
      drop _t1 : tuple2$List$Int$List$Int skip{0}
      drop _t4 : String
      drop x
      drop x
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      drop ys
      drop ys : List$Int
      else
      else
      else
      else
      else
      let _t0 = + n 1  ; Δ{}
      let _t0 = call le$Int x y  ; Δ{x xt}
      let _t0 = call le$Int x y  ; Δ{y yt}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t1 = - n i  ; Δ{}
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = mod s m  ; Δ{}
      let _t15 = + lo i  ; Δ{}
      let _t15 = + lo i  ; Δ{}
      let _t15 = + lo i  ; Δ{}
      let _t16 = + lo c2  ; Δ{}
      let _t16 = + lo c2  ; Δ{}
      let _t16 = + lo c2  ; Δ{}
      let _t17 = call sortArrSwap$Bool a _t15 _t16  ; Δ{} · makes Array
      let _t17 = call sortArrSwap$Float a _t15 _t16  ; Δ{} · makes Array
      let _t17 = call sortArrSwap$Int a _t15 _t16  ; Δ{} · makes Array
      let _t2 = rtcall axion_array_set a i _t1  ; Δ{} · makes Array
      let _t2 = rtcall axion_array_set a i _t1  ; Δ{} · makes Array
      let _t3 = + i 1  ; Δ{_t2}
      let _t3 = + i 1  ; Δ{_t2}
      let _t3 = call sameAsList 300 11 3  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + lo c  ; Δ{}
      let _t4 = + lo c  ; Δ{}
      let _t4 = + lo c  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = call lcg s  ; Δ{_t2}
      let _t4 = call show$Bool _t3  ; Δ{} · makes String
      let _t4 = call sortArrPivot$Bool a lo hi  ; Δ{} · makes Array
      let _t4 = call sortArrPivot$Float a lo hi  ; Δ{} · makes Array
      let _t4 = call sortArrPivot$Int a lo hi  ; Δ{} · makes Array
      let _t5 = + _t4 1  ; Δ{}
      let _t5 = + _t4 1  ; Δ{}
      let _t5 = + _t4 1  ; Δ{}
      let _t5 = + lo 1  ; Δ{_t4}
      let _t5 = + lo 1  ; Δ{_t4}
      let _t5 = + lo 1  ; Δ{_t4}
      let _t5 = - k 1  ; Δ{}
      let _t5 = - k 1  ; Δ{}
      let _t5 = - k 1  ; Δ{}
      let _t5 = putStrLn _t4  ; Δ{_t4}
      let _t6 = - hi 1  ; Δ{_t4}
      let _t6 = - hi 1  ; Δ{_t4}
      let _t6 = - hi 1  ; Δ{_t4}
      let _t6 = call sortArrSwap$Bool a _t5 k  ; Δ{} · makes Array
      let _t6 = call sortArrSwap$Float a _t5 k  ; Δ{} · makes Array
      let _t6 = call sortArrSwap$Int a _t5 k  ; Δ{} · makes Array
      let _t6 = rtcall axion_array_get a _t5  ; Δ{}
      let _t6 = rtcall axion_array_get a _t5  ; Δ{}
      let _t6 = rtcall axion_array_get a _t5  ; Δ{}
      let _t7 = + lo c  ; Δ{}
      let _t7 = + lo c  ; Δ{}
      let _t7 = + lo c  ; Δ{}
      let _t7 = - k 1  ; Δ{_t6}
      let _t7 = - k 1  ; Δ{_t6}
      let _t7 = - k 1  ; Δ{_t6}
      let _t7 = call sortArrPart$Bool _t4 lo _t5 _t6  ; Δ{_t4} · moves{_t4} · makes tuple2$Array$Bool$Int
      let _t7 = call sortArrPart$Float _t4 lo _t5 _t6  ; Δ{_t4} · moves{_t4} · makes tuple2$Array$Float$Int
      let _t7 = call sortArrPart$Int _t4 lo _t5 _t6  ; Δ{_t4} · moves{_t4} · makes tuple2$Array$Int$Int
      let _t8 = rtcall axion_array_get a _t7  ; Δ{}
      let _t8 = rtcall axion_array_get a _t7  ; Δ{}
      let _t8 = rtcall axion_array_get a _t7  ; Δ{}
      let _t9 = call le$Bool _t6 _t8  ; Δ{}
      let _t9 = call le$Float _t6 _t8  ; Δ{}
      let _t9 = call le$Int _t6 _t8  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret c  ; Δ{}
      ret c  ; Δ{}
      ret c  ; Δ{}
      ret call fillDesc _t2 _t3 n  ; Δ{_t2} · moves{_t2} · makes Array
      ret call fillWith _t2 _t3 n _t4 m  ; Δ{_t2} · moves{_t2} · makes Array
      ret call sortArrDown$Bool a lo _t4 i  ; Δ{}
      ret call sortArrDown$Float a lo _t4 i  ; Δ{}
      ret call sortArrDown$Int a lo _t4 i  ; Δ{}
      ret call sortArrHeap$Bool a lo hi  ; Δ{} · makes Array
      ret call sortArrHeap$Float a lo hi  ; Δ{} · makes Array
      ret call sortArrHeap$Int a lo hi  ; Δ{} · makes Array
      ret call sortArrSift$Bool _t17 lo c2 n  ; Δ{_t17} · moves{_t17} · makes Array
      ret call sortArrSift$Float _t17 lo c2 n  ; Δ{_t17} · moves{_t17} · makes Array
      ret call sortArrSift$Int _t17 lo c2 n  ; Δ{_t17} · moves{_t17} · makes Array
      ret call sortArrSink$Bool _t6 lo _t7  ; Δ{_t6} · moves{_t6} · makes Array
      ret call sortArrSink$Float _t6 lo _t7  ; Δ{_t6} · moves{_t6} · makes Array
      ret call sortArrSink$Int _t6 lo _t7  ; Δ{_t6} · moves{_t6} · makes Array
      ret call sortArrUp$Bool a lo _t4 j  ; Δ{}
      ret call sortArrUp$Float a lo _t4 j  ; Δ{}
      ret call sortArrUp$Int a lo _t4 j  ; Δ{}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$Int x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Int
      ret case _t5 of
      ret case _t7 of
      ret case _t7 of
      ret case _t7 of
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
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t9 then
      ret if _t9 then
      ret if _t9 then
      ret j  ; Δ{}
      ret j  ; Δ{}
      ret j  ; Δ{}
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret ys  ; Δ{}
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
    Cons y yt ->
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
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t0 = call >=$Int i n  ; Δ{}
    let _t0 = call >=$Int i n  ; Δ{}
    let _t1 = + lo n  ; Δ{}
    let _t1 = + lo n  ; Δ{}
    let _t1 = + lo n  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = - n i  ; Δ{}
    let _t1 = call sortArrSift$Bool a lo i n  ; Δ{} · makes Array
    let _t1 = call sortArrSift$Float a lo i n  ; Δ{} · makes Array
    let _t1 = call sortArrSift$Int a lo i n  ; Δ{} · makes Array
    let _t1 = call sortArrSink$Bool a lo k  ; Δ{} · makes Array
    let _t1 = call sortArrSink$Float a lo k  ; Δ{} · makes Array
    let _t1 = call sortArrSink$Int a lo k  ; Δ{} · makes Array
    let _t1 = call sortArrSwap$Bool a lo j2  ; Δ{} · makes Array
    let _t1 = call sortArrSwap$Float a lo j2  ; Δ{} · makes Array
    let _t1 = call sortArrSwap$Int a lo j2  ; Δ{} · makes Array
    let _t1 = con Nil  ; Δ{} · makes List$Int
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = mod s m  ; Δ{}
    let _t1 = mod s m  ; Δ{}
    let _t1 = rtcall axion_array_get a i  ; Δ{}
    let _t1 = rtcall axion_array_get a j  ; Δ{}
    let _t1 = rtcall axion_array_get a j  ; Δ{}
    let _t1 = rtcall axion_array_get a j  ; Δ{}
    let _t1 = rtcall axion_array_get a lo  ; Δ{}
    let _t1 = rtcall axion_array_get a lo  ; Δ{}
    let _t1 = rtcall axion_array_get a lo  ; Δ{}
    let _t10 = + lo c2  ; Δ{}
    let _t10 = + lo c2  ; Δ{}
    let _t10 = + lo c2  ; Δ{}
    let _t11 = rtcall axion_array_get a _t10  ; Δ{}
    let _t11 = rtcall axion_array_get a _t10  ; Δ{}
    let _t11 = rtcall axion_array_get a _t10  ; Δ{}
    let _t12 = + lo i  ; Δ{}
    let _t12 = + lo i  ; Δ{}
    let _t12 = + lo i  ; Δ{}
    let _t13 = rtcall axion_array_get a _t12  ; Δ{}
    let _t13 = rtcall axion_array_get a _t12  ; Δ{}
    let _t13 = rtcall axion_array_get a _t12  ; Δ{}
    let _t14 = call le$Bool _t11 _t13  ; Δ{}
    let _t14 = call le$Float _t11 _t13  ; Δ{}
    let _t14 = call le$Int _t11 _t13  ; Δ{}
    let _t2 = + c 1  ; Δ{}
    let _t2 = + c 1  ; Δ{}
    let _t2 = + c 1  ; Δ{}
    let _t2 = + d 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + i 1  ; Δ{}
    let _t2 = + k 1  ; Δ{_t1}
    let _t2 = + k 1  ; Δ{_t1}
    let _t2 = + k 1  ; Δ{_t1}
    let _t2 = + lo 1  ; Δ{}
    let _t2 = + lo 1  ; Δ{}
    let _t2 = + lo 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - i 1  ; Δ{_t1}
    let _t2 = - i 1  ; Δ{_t1}
    let _t2 = - i 1  ; Δ{_t1}
    let _t2 = call sortArrSwap$Bool a i2 j2  ; Δ{} · makes Array
    let _t2 = call sortArrSwap$Float a i2 j2  ; Δ{} · makes Array
    let _t2 = call sortArrSwap$Int a i2 j2  ; Δ{} · makes Array
    let _t2 = call sortTake$Int _t1 xs  ; Δ{} · makes tuple2$List$Int$List$Int
    let _t2 = rtcall axion_array_get a _t1  ; Δ{}
    let _t2 = rtcall axion_array_get a _t1  ; Δ{}
    let _t2 = rtcall axion_array_get a _t1  ; Δ{}
    let _t2 = rtcall axion_array_get a i  ; Δ{}
    let _t2 = rtcall axion_array_get a i  ; Δ{}
    let _t2 = rtcall axion_array_get a i  ; Δ{}
    let _t2 = rtcall axion_array_get a lo  ; Δ{}
    let _t2 = rtcall axion_array_get a lo  ; Δ{}
    let _t2 = rtcall axion_array_get a lo  ; Δ{}
    let _t2 = rtcall axion_array_set_nobc a i _t1  ; Δ{} · makes Array
    let _t2 = rtcall axion_array_set_nobc a i _t1  ; Δ{} · makes Array
    let _t3 = + i 1  ; Δ{_t2}
    let _t3 = + i 1  ; Δ{_t2}
    let _t3 = + i2 1  ; Δ{_t2}
    let _t3 = + i2 1  ; Δ{_t2}
    let _t3 = + i2 1  ; Δ{_t2}
    let _t3 = < _t2 n  ; Δ{}
    let _t3 = < _t2 n  ; Δ{}
    let _t3 = < _t2 n  ; Δ{}
    let _t3 = == d 0  ; Δ{}
    let _t3 = == d 0  ; Δ{}
    let _t3 = == d 0  ; Δ{}
    let _t3 = call lcg s  ; Δ{}
    let _t3 = call le$Bool _t1 _t2  ; Δ{}
    let _t3 = call le$Bool _t1 _t2  ; Δ{}
    let _t3 = call le$Float _t1 _t2  ; Δ{}
    let _t3 = call le$Float _t1 _t2  ; Δ{}
    let _t3 = call le$Int _t1 _t2  ; Δ{}
    let _t3 = call le$Int _t1 _t2  ; Δ{}
    let _t3 = call sortArrSwap$Bool a lo _t2  ; Δ{} · makes Array
    let _t3 = call sortArrSwap$Float a lo _t2  ; Δ{} · makes Array
    let _t3 = call sortArrSwap$Int a lo _t2  ; Δ{} · makes Array
    let _t3 = call toList a _t2 n  ; Δ{} · makes List$Int
    let _t3 = rtcall axion_array_get a k  ; Δ{}
    let _t3 = rtcall axion_array_get a k  ; Δ{}
    let _t3 = rtcall axion_array_get a k  ; Δ{}
    let _t4 = - j2 1  ; Δ{_t2}
    let _t4 = - j2 1  ; Δ{_t2}
    let _t4 = - j2 1  ; Δ{_t2}
    let _t4 = - n 1  ; Δ{_t3}
    let _t4 = - n 1  ; Δ{_t3}
    let _t4 = - n 1  ; Δ{_t3}
    let _t4 = call lcg s  ; Δ{_t2}
    let _t4 = call le$Bool _t2 _t3  ; Δ{}
    let _t4 = call le$Float _t2 _t3  ; Δ{}
    let _t4 = call le$Int _t2 _t3  ; Δ{}
    let _t4 = call listOf _t2 n _t3 m  ; Δ{} · makes List$Int
    let _t5 = call sortArrSift$Bool _t3 lo 0 _t4  ; Δ{_t3} · moves{_t3} · makes Array
    let _t5 = call sortArrSift$Float _t3 lo 0 _t4  ; Δ{_t3} · moves{_t3} · makes Array
    let _t5 = call sortArrSift$Int _t3 lo 0 _t4  ; Δ{_t3} · moves{_t3} · makes Array
    let _t6 = - n 1  ; Δ{_t5}
    let _t6 = - n 1  ; Δ{_t5}
    let _t6 = - n 1  ; Δ{_t5}
    let c2 = if _t3 then
    let c2 = if _t3 then
    let c2 = if _t3 then
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret * 2 d  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret ==. x y  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call fillDesc$bce _t2 _t3 n  ; Δ{_t2} · moves{_t2} · makes Array
    ret call fillDesc$bce a i n  ; Δ{} · makes Array
    ret call fillWith$bce _t2 _t3 n _t4 m  ; Δ{_t2} · moves{_t2} · makes Array
    ret call fillWith$bce a i n s m  ; Δ{} · makes Array
    ret call sortArrDepth _t1 _t2  ; Δ{}
    ret call sortArrHeapOut$Bool _t5 lo _t6  ; Δ{_t5} · moves{_t5} · makes Array
    ret call sortArrHeapOut$Float _t5 lo _t6  ; Δ{_t5} · moves{_t5} · makes Array
    ret call sortArrHeapOut$Int _t5 lo _t6  ; Δ{_t5} · moves{_t5} · makes Array
    ret call sortArrHeapify$Bool _t1 lo n _t2  ; Δ{_t1} · moves{_t1} · makes Array
    ret call sortArrHeapify$Float _t1 lo n _t2  ; Δ{_t1} · moves{_t1} · makes Array
    ret call sortArrHeapify$Int _t1 lo n _t2  ; Δ{_t1} · moves{_t1} · makes Array
    ret call sortArrIns$Bool _t1 lo _t2 hi  ; Δ{_t1} · moves{_t1} · makes Array
    ret call sortArrIns$Bool a lo _t2 hi  ; Δ{} · makes Array
    ret call sortArrIns$Float _t1 lo _t2 hi  ; Δ{_t1} · moves{_t1} · makes Array
    ret call sortArrIns$Float a lo _t2 hi  ; Δ{} · makes Array
    ret call sortArrIns$Int _t1 lo _t2 hi  ; Δ{_t1} · moves{_t1} · makes Array
    ret call sortArrIns$Int a lo _t2 hi  ; Δ{} · makes Array
    ret call sortArrPart$Bool _t2 lo _t3 _t4  ; Δ{_t2} · moves{_t2} · makes tuple2$Array$Bool$Int
    ret call sortArrPart$Float _t2 lo _t3 _t4  ; Δ{_t2} · moves{_t2} · makes tuple2$Array$Float$Int
    ret call sortArrPart$Int _t2 lo _t3 _t4  ; Δ{_t2} · moves{_t2} · makes tuple2$Array$Int$Int
    ret call sortArrSwap$Bool a i j  ; Δ{} · makes Array
    ret call sortArrSwap$Float a i j  ; Δ{} · makes Array
    ret call sortArrSwap$Int a i j  ; Δ{} · makes Array
    ret call sortLeaf$Int n xs  ; Δ{} · makes tuple2$List$Int$List$Int
    ret case _t2 of
    ret case xs of
    ret con Cons _t1 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
    ret con Cons _t1 _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret if _t0 then
    ret if _t0 then
    ret if _t14 then
    ret if _t14 then
    ret if _t14 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t4 then
    ret if _t4 then
    ret if _t4 then
    ret j  ; Δ{}
    ret j  ; Δ{}
    ret j  ; Δ{}
    ret tuple _t1 j2  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 j2  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 j2  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret y  ; Δ{}
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
  ; Δ{_t7}
  ; Δ{_t7}
  ; Δ{_t7}
  ; Δ{a0 a1 b0 b1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{a0 a1}
  ; Δ{b0 b1}
  ; Δ{d}
  ; Δ{x xt}
  ; Δ{x}
  ; Δ{x}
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
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop a : Array
  drop a : Array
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
  let $bce1 = > i -1  ; Δ{}
  let $bce1 = > i -1  ; Δ{}
  let $bce10 = * 1 $bce8  ; Δ{}
  let $bce10 = * 1 $bce8  ; Δ{}
  let $bce11 = - 1 $bce8  ; Δ{}
  let $bce11 = - 1 $bce8  ; Δ{}
  let $bce12 = + $bce10 $bce11  ; Δ{}
  let $bce12 = + $bce10 $bce11  ; Δ{}
  let $bce13 = - $bce5 1  ; Δ{}
  let $bce13 = - $bce5 1  ; Δ{}
  let $bce14 = div $bce13 $bce12  ; Δ{}
  let $bce14 = div $bce13 $bce12  ; Δ{}
  let $bce15 = + $bce14 2  ; Δ{}
  let $bce15 = + $bce14 2  ; Δ{}
  let $bce16 = > $bce15 n  ; Δ{}
  let $bce16 = > $bce15 n  ; Δ{}
  let $bce17 = band $bce9 $bce16  ; Δ{}
  let $bce17 = band $bce9 $bce16  ; Δ{}
  let $bce2 = rtcall axion_array_len a  ; Δ{}
  let $bce2 = rtcall axion_array_len a  ; Δ{}
  let $bce3 = > 0 -1  ; Δ{}
  let $bce3 = > 0 -1  ; Δ{}
  let $bce4 = band $bce1 $bce3  ; Δ{}
  let $bce4 = band $bce1 $bce3  ; Δ{}
  let $bce5 = - $bce2 0  ; Δ{}
  let $bce5 = - $bce2 0  ; Δ{}
  let $bce6 = > $bce5 0  ; Δ{}
  let $bce6 = > $bce5 0  ; Δ{}
  let $bce7 = band $bce4 $bce6  ; Δ{}
  let $bce7 = band $bce4 $bce6  ; Δ{}
  let $bce8 = > 1 0  ; Δ{}
  let $bce8 = > 1 0  ; Δ{}
  let $bce9 = band $bce7 $bce8  ; Δ{}
  let $bce9 = band $bce7 $bce8  ; Δ{}
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = * 2 i  ; Δ{}
  let _t0 = * 2 i  ; Δ{}
  let _t0 = * 2 i  ; Δ{}
  let _t0 = * s 1103515245  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = <. x y  ; Δ{}
  let _t0 = call <=$Int i j  ; Δ{}
  let _t0 = call <=$Int i j  ; Δ{}
  let _t0 = call <=$Int i j  ; Δ{}
  let _t0 = call <=$Int k lo  ; Δ{}
  let _t0 = call <=$Int k lo  ; Δ{}
  let _t0 = call <=$Int k lo  ; Δ{}
  let _t0 = call <=$Int n 1  ; Δ{}
  let _t0 = call <=$Int n 1  ; Δ{}
  let _t0 = call <=$Int n 1  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i2 j2  ; Δ{}
  let _t0 = call >=$Int i2 j2  ; Δ{}
  let _t0 = call >=$Int i2 j2  ; Δ{}
  let _t0 = call >=$Int j i  ; Δ{}
  let _t0 = call >=$Int j i  ; Δ{}
  let _t0 = call >=$Int j i  ; Δ{}
  let _t0 = call >=$Int k hi  ; Δ{}
  let _t0 = call >=$Int k hi  ; Δ{}
  let _t0 = call >=$Int k hi  ; Δ{}
  let _t0 = call sameAsList 400 7 1000000  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortArrDepth n 0  ; Δ{}
  let _t0 = call sortArrDepth n 0  ; Δ{}
  let _t0 = call sortArrDepth n 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = newArray n 0  ; Δ{} · makes Array
  let _t0 = newArray n 0  ; Δ{} · makes Array
  let _t0 = rtcall axion_array_get a i  ; Δ{}
  let _t0 = rtcall axion_array_get a i  ; Δ{}
  let _t0 = rtcall axion_array_get a i  ; Δ{}
  let _t0 = rtcall axion_array_set a 0 2.5f  ; Δ{} · makes Array
  let _t1 = + _t0 12345  ; Δ{}
  let _t1 = - hi lo  ; Δ{}
  let _t1 = - hi lo  ; Δ{}
  let _t1 = - hi lo  ; Δ{}
  let _t1 = -. 0f 1f  ; Δ{_t0}
  let _t1 = call <=$Int _t0 16  ; Δ{}
  let _t1 = call <=$Int _t0 16  ; Δ{}
  let _t1 = call <=$Int _t0 16  ; Δ{}
  let _t1 = call >=$Int c n  ; Δ{}
  let _t1 = call >=$Int c n  ; Δ{}
  let _t1 = call >=$Int c n  ; Δ{}
  let _t1 = call fillWith _t0 0 n s 1000  ; Δ{_t0} · moves{_t0} · makes Array
  let _t1 = call fillWith _t0 0 n s m  ; Δ{_t0} · moves{_t0} · makes Array
  let _t1 = call show$Bool _t0  ; Δ{} · makes String
  let _t1 = call sortTake$Int _t0 xs  ; Δ{} · makes tuple2$List$Int$List$Int
  let _t1 = div _t0 2  ; Δ{}
  let _t1 = div _t0 2  ; Δ{}
  let _t1 = div _t0 2  ; Δ{}
  let _t1 = rtcall axion_array_get a j  ; Δ{}
  let _t1 = rtcall axion_array_get a j  ; Δ{}
  let _t1 = rtcall axion_array_get a j  ; Δ{}
  let _t1 = rtcall axion_array_set a 0 _t0  ; Δ{} · makes Array
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = - hi 1  ; Δ{a1}
  let _t2 = - hi 1  ; Δ{a1}
  let _t2 = - hi 1  ; Δ{a1}
  let _t2 = 1  ; Δ{_t1}
  let _t2 = call le$Bool _t0 _t1  ; Δ{}
  let _t2 = call le$Float _t0 _t1  ; Δ{}
  let _t2 = call le$Int _t0 _t1  ; Δ{}
  let _t2 = call toList a 0 n  ; Δ{a} · makes List$Int
  let _t2 = call toList a 0 n  ; Δ{a} · makes List$Int
  let _t2 = div _t1 2  ; Δ{}
  let _t2 = div _t1 2  ; Δ{}
  let _t2 = div _t1 2  ; Δ{}
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_array_set _t0 1 _t1  ; Δ{_t0} · moves{_t0} · makes Array
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = call listOf 0 n s 1000  ; Δ{_t2} · makes List$Int
  let _t3 = call listOf 0 n s m  ; Δ{_t2} · makes List$Int
  let _t3 = rtcall axion_array_set _t2 2 10f  ; Δ{_t2} · moves{_t2} · makes Array
  let _t4 = call sort$Int _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t4 = call sort$Int _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t4 = call sortArrHeapify$Bool a lo _t0 _t3  ; Δ{} · makes Array
  let _t4 = call sortArrHeapify$Float a lo _t0 _t3  ; Δ{} · makes Array
  let _t4 = call sortArrHeapify$Int a lo _t0 _t3  ; Δ{} · makes Array
  let _t5 = - hi lo  ; Δ{_t4}
  let _t5 = - hi lo  ; Δ{_t4}
  let _t5 = - hi lo  ; Δ{_t4}
  let a = call sortArrIntro$Int _t1 0 n 0  ; Δ{_t1} · moves{_t1} · makes Array
  let a = call sortArray$Int _t1  ; Δ{_t1} · moves{_t1} · makes Array
  let a1 = call sortArrOrder$Bool a lo m  ; Δ{} · makes Array
  let a1 = call sortArrOrder$Float a lo m  ; Δ{} · makes Array
  let a1 = call sortArrOrder$Int a lo m  ; Δ{} · makes Array
  let a1 = rtcall axion_array_set a i y  ; Δ{} · makes Array
  let a1 = rtcall axion_array_set a i y  ; Δ{} · makes Array
  let a1 = rtcall axion_array_set a i y  ; Δ{} · makes Array
  let a2 = call sortArrOrder$Bool a1 m _t2  ; Δ{a1} · moves{a1} · makes Array
  let a2 = call sortArrOrder$Float a1 m _t2  ; Δ{a1} · moves{a1} · makes Array
  let a2 = call sortArrOrder$Int a1 m _t2  ; Δ{a1} · moves{a1} · makes Array
  let a3 = call sortArrOrder$Bool a2 lo m  ; Δ{a2} · moves{a2} · makes Array
  let a3 = call sortArrOrder$Float a2 lo m  ; Δ{a2} · moves{a2} · makes Array
  let a3 = call sortArrOrder$Int a2 lo m  ; Δ{a2} · moves{a2} · makes Array
  let c = + _t0 1  ; Δ{}
  let c = + _t0 1  ; Δ{}
  let c = + _t0 1  ; Δ{}
  let i2 = call sortArrUp$Bool a lo i j  ; Δ{}
  let i2 = call sortArrUp$Float a lo i j  ; Δ{}
  let i2 = call sortArrUp$Int a lo i j  ; Δ{}
  let j2 = call sortArrDown$Bool a lo j i2  ; Δ{}
  let j2 = call sortArrDown$Float a lo j i2  ; Δ{}
  let j2 = call sortArrDown$Int a lo j i2  ; Δ{}
  let m = + lo _t1  ; Δ{}
  let m = + lo _t1  ; Δ{}
  let m = + lo _t1  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let x = rtcall axion_array_get a i  ; Δ{}
  let x = rtcall axion_array_get a i  ; Δ{}
  let x = rtcall axion_array_get a i  ; Δ{}
  let y = rtcall axion_array_get a j  ; Δ{}
  let y = rtcall axion_array_get a j  ; Δ{}
  let y = rtcall axion_array_get a j  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call eq$List$Int$own0_1 _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4}
  ret call eq$List$Int$own0_1 _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4}
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call sortArrHeapOut$Bool _t4 lo _t5  ; Δ{_t4} · moves{_t4} · makes Array
  ret call sortArrHeapOut$Float _t4 lo _t5  ; Δ{_t4} · moves{_t4} · makes Array
  ret call sortArrHeapOut$Int _t4 lo _t5  ; Δ{_t4} · moves{_t4} · makes Array
  ret call sortArrIntro$Bool a 0 n _t0  ; Δ{} · makes Array
  ret call sortArrIntro$Float a 0 n _t0  ; Δ{} · makes Array
  ret call sortArrIntro$Int a 0 n _t0  ; Δ{} · makes Array
  ret call sortArrSwap$Bool a3 lo m  ; Δ{a3} · moves{a3} · makes Array
  ret call sortArrSwap$Float a3 lo m  ; Δ{a3} · moves{a3} · makes Array
  ret call sortArrSwap$Int a3 lo m  ; Δ{a3} · moves{a3} · makes Array
  ret case _t1 of
  ret case _t2 of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case ys of
  ret if $bce17 then
  ret if $bce17 then
  ret if _dd1 then
  ret if _dd1 then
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
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if x then
  ret if x then
  ret mod _t1 2147483648  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_array_set _t1 2 _t2  ; Δ{_t1} · moves{_t1} · makes Array
  ret rtcall axion_array_set _t3 3 0.5f  ; Δ{_t3} · moves{_t3} · makes Array
  ret rtcall axion_array_set a1 j x  ; Δ{a1} · moves{a1} · makes Array
  ret rtcall axion_array_set a1 j x  ; Δ{a1} · moves{a1} · makes Array
  ret rtcall axion_array_set a1 j x  ; Δ{a1} · moves{a1} · makes Array
  ret rtcall axion_show_float x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
<=$Int x y  =
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
axion_drop_tuple2$List$Int$List$Int_skip_0 _p  =
bl a  =
eq$Int x y  =
eq$List$Int x y  =
eq$List$Int$own0 x y  =
eq$List$Int$own0_1 x y  =
eq$List$Int$own1 x y  =
fillDesc a i n  =
fillDesc$bce a i n  =
fillWith a i n s m  =
fillWith$bce a i n s m  =
fl a  =
heapPath n s  =
lcg s  =
le$Bool x y  =
le$Float x y  =
le$Int x y  =
listOf i n s m  =
main  =
sameAsList n s m  =
show$Bool x  =
show$Float x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
sort$Int xs  =
sortArrDepth n d  =
sortArrDown$Bool a lo j i  =
sortArrDown$Float a lo j i  =
sortArrDown$Int a lo j i  =
sortArrHeap$Bool a lo hi  =
sortArrHeap$Float a lo hi  =
sortArrHeap$Int a lo hi  =
sortArrHeapOut$Bool a lo n  =
sortArrHeapOut$Float a lo n  =
sortArrHeapOut$Int a lo n  =
sortArrHeapify$Bool a lo n i  =
sortArrHeapify$Float a lo n i  =
sortArrHeapify$Int a lo n i  =
sortArrIns$Bool a lo k hi  =
sortArrIns$Float a lo k hi  =
sortArrIns$Int a lo k hi  =
sortArrIntro$Bool a lo hi d  =
sortArrIntro$Float a lo hi d  =
sortArrIntro$Int a lo hi d  =
sortArrOrder$Bool a i j  =
sortArrOrder$Float a i j  =
sortArrOrder$Int a i j  =
sortArrPart$Bool a lo i j  =
sortArrPart$Float a lo i j  =
sortArrPart$Int a lo i j  =
sortArrPivot$Bool a lo hi  =
sortArrPivot$Float a lo hi  =
sortArrPivot$Int a lo hi  =
sortArrSift$Bool a lo i n  =
sortArrSift$Float a lo i n  =
sortArrSift$Int a lo i n  =
sortArrSink$Bool a lo k  =
sortArrSink$Float a lo k  =
sortArrSink$Int a lo k  =
sortArrSwap$Bool a i j  =
sortArrSwap$Float a i j  =
sortArrSwap$Int a i j  =
sortArrUp$Bool a lo i j  =
sortArrUp$Float a lo i j  =
sortArrUp$Int a lo i j  =
sortArray$Bool a  =
sortArray$Float a  =
sortArray$Int a  =
sortLeaf$Int n xs  =
sortLength xs n  =
sortMerge$Int xs ys  =
sortMergeL$Int x xt ys  =
sortMergeR$Int y yt xs  =
sortTake$Int n xs  =
toList a i n  =






































































                              drop _t52 : String
                              drop _t53 : String
                              drop _t54 : String
                              let _d1000000 = putStrLn _t54  ; Δ{_t54}
                              let _t52 = call toUpper "Hello, World"  ; Δ{} · makes String
                              let _t53 = call toLower " ABC def"  ; Δ{_t52} · makes String
                              let _t54 = rtcall axion_strcat _t52 _t53  ; Δ{_t52 _t53} · makes String
                              ret _d1000000  ; Δ{}
                            _ ->
                          drop _t50 : String
                          let _t47 = call range 1 100  ; Δ{} · makes List$Int
                          let _t48 = call sortBy$$hoflam12 _t47  ; Δ{_t47} · moves{_t47} · makes List$Int
                          let _t49 = call sum$own0 _t48  ; Δ{_t48} · moves{_t48}
                          let _t50 = showInt _t49  ; Δ{} · makes String
                          let _t51 = putStrLn _t50  ; Δ{_t50}
                          ret case _t51 of
                        _ ->
                      drop _t45 : String
                      let _t32 = con Item 2 "b1"  ; Δ{} · makes Item
                      let _t33 = con Item 1 "a1"  ; Δ{_t32} · makes Item
                      let _t34 = con Item 2 "b2"  ; Δ{_t32 _t33} · makes Item
                      let _t35 = con Item 1 "a2"  ; Δ{_t32 _t33 _t34} · makes Item
                      let _t36 = con Item 0 "z"  ; Δ{_t32 _t33 _t34 _t35} · makes Item
                      let _t37 = con Nil  ; Δ{_t32 _t33 _t34 _t35 _t36} · makes List$Item
                      let _t38 = con Cons _t36 _t37  ; Δ{_t32 _t33 _t34 _t35 _t36 _t37} · moves{_t36 _t37} · makes List$Item
                      let _t39 = con Cons _t35 _t38  ; Δ{_t32 _t33 _t34 _t35 _t38} · moves{_t35 _t38} · makes List$Item
                      let _t40 = con Cons _t34 _t39  ; Δ{_t32 _t33 _t34 _t39} · moves{_t34 _t39} · makes List$Item
                      let _t41 = con Cons _t33 _t40  ; Δ{_t32 _t33 _t40} · moves{_t33 _t40} · makes List$Item
                      let _t42 = con Cons _t32 _t41  ; Δ{_t32 _t41} · moves{_t32 _t41} · makes List$Item
                      let _t43 = call sortBy$$hoflam10 _t42  ; Δ{_t42} · moves{_t42} · makes List$Item
                      let _t44 = call labels$own0 _t43  ; Δ{_t43} · moves{_t43} · makes List$String
                      let _t45 = call unwords$own0 _t44  ; Δ{_t44} · moves{_t44} · makes String
                      let _t46 = putStrLn _t45  ; Δ{_t45}
                      ret case _t46 of
                    _ ->
                  drop _t30 : String
                  let _t24 = con Nil  ; Δ{} · makes List$String
                  let _t25 = con Cons "apple" _t24  ; Δ{_t24} · moves{_t24} · makes List$String
                  let _t26 = con Cons "fig" _t25  ; Δ{_t25} · moves{_t25} · makes List$String
                  let _t27 = con Cons "apple" _t26  ; Δ{_t26} · moves{_t26} · makes List$String
                  let _t28 = con Cons "pear" _t27  ; Δ{_t27} · moves{_t27} · makes List$String
                  let _t29 = call sort$String _t28  ; Δ{_t28} · moves{_t28} · makes List$String
                  let _t30 = call unwords$own0 _t29  ; Δ{_t29} · moves{_t29} · makes String
                  let _t31 = putStrLn _t30  ; Δ{_t30}
                  ret case _t31 of
                _ ->
              drop _t22 : String
              let _t19 = con Nil  ; Δ{} · makes List$Int
              let _t20 = con Cons 7 _t19  ; Δ{_t19} · moves{_t19} · makes List$Int
              let _t21 = call sort$Int _t20  ; Δ{_t20} · moves{_t20} · makes List$Int
              let _t22 = call show$List$Int$own0 _t21  ; Δ{_t21} · moves{_t21} · makes String
              let _t23 = putStrLn _t22  ; Δ{_t22}
              ret case _t23 of
            _ ->
            drop _t5 : tuple2$List$Int$List$Int skip{0 1}
            drop _t5 : tuple2$List$Int$List$Int skip{0 1}
            drop _t5 : tuple2$List$Item$List$Item skip{0 1}
            drop _t5 : tuple2$List$String$List$String skip{0 1}
            let _t6 = call sortByMerge$$hoflam10 a b  ; Δ{_t2 _t5} · makes List$Item
            let _t6 = call sortByMerge$$hoflam12 a b  ; Δ{_t2 _t5} · makes List$Int
            let _t6 = call sortMerge$Int a b  ; Δ{_t2 _t5} · makes List$Int
            let _t6 = call sortMerge$String a b  ; Δ{_t2 _t5} · makes List$String
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          (b, r2) ->
          (b, r2) ->
          (b, r2) ->
          drop _t17 : String
          let _t15 = call range 1 0  ; Δ{} · makes List$Int
          let _t16 = call sort$Int _t15  ; Δ{_t15} · moves{_t15} · makes List$Int
          let _t17 = call show$List$Int$own0 _t16  ; Δ{_t16} · moves{_t16} · makes String
          let _t18 = putStrLn _t17  ; Δ{_t17}
          ret case _t18 of
        _ ->
        drop _t2 : tuple2$List$Int$List$Int skip{0 1}
        drop _t2 : tuple2$List$Int$List$Int skip{0 1}
        drop _t2 : tuple2$List$Item$List$Item skip{0 1}
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        drop xs
        let _t1 = call sortByMergeR$$hoflam10 y yt xt  ; Δ{x xt} · moves{xt} · makes List$Item
        let _t1 = call sortByMergeR$$hoflam10 y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Item
        let _t1 = call sortByMergeR$$hoflam12 y yt xt  ; Δ{x xt} · moves{xt} · makes List$Int
        let _t1 = call sortByMergeR$$hoflam12 y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Int
        let _t1 = call sortMergeR$Int y yt xt  ; Δ{x xt} · moves{xt} · makes List$Int
        let _t1 = call sortMergeR$Int y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Int
        let _t1 = call sortMergeR$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortMergeR$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t2 = call sortByMergeL$$hoflam10 x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Item
        let _t2 = call sortByMergeL$$hoflam10 x xt yt  ; Δ{y yt} · moves{yt} · makes List$Item
        let _t2 = call sortByMergeL$$hoflam12 x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Int
        let _t2 = call sortByMergeL$$hoflam12 x xt yt  ; Δ{y yt} · moves{yt} · makes List$Int
        let _t2 = call sortMergeL$Int x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Int
        let _t2 = call sortMergeL$Int x xt yt  ; Δ{y yt} · moves{yt} · makes List$Int
        let _t2 = call sortMergeL$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = con Nil  ; Δ{} · makes List$Int
        let _t2 = con Nil  ; Δ{} · makes List$Item
        let _t2 = con Nil  ; Δ{} · makes List$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$Int
        let _t3 = con Nil  ; Δ{_t2} · makes List$Item
        let _t3 = con Nil  ; Δ{_t2} · makes List$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$Int
        let _t4 = con Nil  ; Δ{x xt} · makes List$Item
        let _t4 = con Nil  ; Δ{x xt} · makes List$String
        let _t5 = call sortByTake$$hoflam10 _t4 r  ; Δ{_t2} · makes tuple2$List$Item$List$Item
        let _t5 = call sortByTake$$hoflam12 _t4 r  ; Δ{_t2} · makes tuple2$List$Int$List$Int
        let _t5 = call sortTake$Int _t4 r  ; Δ{_t2} · makes tuple2$List$Int$List$Int
        let _t5 = call sortTake$String _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Int
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Item
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$String
        ret case _t5 of
        ret case _t5 of
        ret case _t5 of
        ret case _t5 of
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x}
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x} · makes List$Int
        ret con Cons x _t1  ; Δ{_t1 x} · moves{_t1 x} · makes List$Item
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1}
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
        ret con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Item
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y}
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$Int
        ret con Cons y _t2  ; Δ{_t2 y} · moves{_t2 y} · makes List$Item
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2}
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
        ret con Cons y _t2  ; Δ{_t2} · moves{_t2} · makes List$Item
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
        ret tuple _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3} · makes heap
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
      Nil ->
      Nil ->
      Nil ->
      drop _t1 : tuple2$List$Int$List$Int skip{0}
      drop _t1 : tuple2$List$Int$List$Int skip{0}
      drop _t1 : tuple2$List$Item$List$Item skip{0}
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop _t13 : String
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
      drop xs : List$Int
      drop xs : List$String
      drop y : Item
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys
      drop ys : List$Int
      drop ys : List$String
      else
      else
      else
      else
      else
      else
      else
      else
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call hoflam10 x y  ; Δ{x xt}
      let _t0 = call hoflam10 x y  ; Δ{y yt}
      let _t0 = call hoflam12 x y  ; Δ{x xt}
      let _t0 = call hoflam12 x y  ; Δ{y yt}
      let _t0 = call label y  ; Δ{y ys}
      let _t0 = call label y  ; Δ{}
      let _t0 = call le$Int x y  ; Δ{x xt}
      let _t0 = call le$Int x y  ; Δ{y yt}
      let _t0 = call le$String x y  ; Δ{x xt}
      let _t0 = call le$String x y  ; Δ{y yt}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$Int
      let _t1 = call labels ys  ; Δ{} · makes List$String
      let _t1 = call labels$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = call range 1 9  ; Δ{} · makes List$Int
      let _t11 = call reverse$Int _t10  ; Δ{_t10} · moves{_t10} · makes List$Int
      let _t12 = call sort$Int _t11  ; Δ{_t11} · moves{_t11} · makes List$Int
      let _t13 = call show$List$Int$own0 _t12  ; Δ{_t12} · moves{_t12} · makes String
      let _t14 = putStrLn _t13  ; Δ{_t13}
      ret + c 32  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret - c 32  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret acc  ; Δ{}
      ret c  ; Δ{}
      ret c  ; Δ{}
      ret call reverseOnto$Int ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$Int
      ret call sortByMergeL$$hoflam10 x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Item
      ret call sortByMergeL$$hoflam12 x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Int
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$Int x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Int
      ret call sortMergeL$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
      ret case _t14 of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{} · makes List$Int
      ret con Cons x xt  ; Δ{} · makes List$Item
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{} · makes List$Int
      ret con Cons y yt  ; Δ{} · makes List$Item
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
      ret k  ; Δ{}
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret s  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (s, _) ->
    (s, _) ->
    (s, _) ->
    (s, _) ->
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
    Cons y yt ->
    Cons y yt ->
    Cons y yt ->
    Cons y yt ->
    Item _ s ->
    Item k _ ->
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
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Item _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = call <=$Int c 122  ; Δ{}
    let _t1 = call <=$Int c 90  ; Δ{}
    let _t1 = con Nil  ; Δ{} · makes List$Int
    let _t1 = con Nil  ; Δ{} · makes List$Item
    let _t1 = con Nil  ; Δ{} · makes List$String
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t1 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call lowerChar _t1  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = call sortByTake$$hoflam10 _t1 xs  ; Δ{} · makes tuple2$List$Item$List$Item
    let _t2 = call sortByTake$$hoflam12 _t1 xs  ; Δ{} · makes tuple2$List$Int$List$Int
    let _t2 = call sortTake$Int _t1 xs  ; Δ{} · makes tuple2$List$Int$List$Int
    let _t2 = call sortTake$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = call upperChar _t1  ; Δ{}
    let _t2 = callclo c lo n  ; Δ{}
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _t3 = rtcall axion_chr _t2  ; Δ{} · makes String
    let _t3 = rtcall axion_chr _t2  ; Δ{} · makes String
    let _t4 = + i 1  ; Δ{_t3}
    let _t4 = + i 1  ; Δ{_t3}
    let _t5 = call toLowerGo s _t4 n  ; Δ{_t3} · makes List$String
    let _t5 = call toUpperGo s _t4 n  ; Δ{_t3} · makes List$String
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret acc  ; Δ{}
    ret c  ; Δ{}
    ret c  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Item _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret call sortLeaf$Int n xs  ; Δ{} · makes tuple2$List$Int$List$Int
    ret call sortLeaf$Int n xs  ; Δ{} · makes tuple2$List$Int$List$Int
    ret call sortLeaf$Item n xs  ; Δ{} · makes tuple2$List$Item$List$Item
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret case _t2 of
    ret case _t2 of
    ret case _t2 of
    ret case _t2 of
    ret case xs of
    ret case xs of
    ret case xs of
    ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
    ret con Cons _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes List$String
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret con Nil  ; Δ{} · makes List$String
    ret con Nil  ; Δ{} · makes List$String
    ret if _t1 then
    ret if _t1 then
    ret n  ; Δ{}
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
   --> axionc/tests/fixtures/sort_merge.axi:16:13
   |
   |             ^ this is `map` with a function of the element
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
  = help: `map (\y -> …) xs` reads (or consumes) the list the same way, natively too
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t8 : String
  drop xs : List$String
  drop xs : List$String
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
  let _d1000000 = rtcall axion_str_join " " xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Item _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Item _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Item _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$String _dd2  ; Δ{}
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
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call >=$Int c 65  ; Δ{}
  let _t0 = call >=$Int c 97  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call key a  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call key b  ; Δ{}
  let _t1 = call sortByTake$$hoflam10 _t0 xs  ; Δ{} · makes tuple2$List$Item$List$Item
  let _t1 = call sortByTake$$hoflam12 _t0 xs  ; Δ{} · makes tuple2$List$Int$List$Int
  let _t1 = call sortTake$Int _t0 xs  ; Δ{} · makes tuple2$List$Int$List$Int
  let _t1 = call sortTake$String _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
  let _t1 = call toLowerGo s 0 _t0  ; Δ{} · makes List$String
  let _t1 = call toUpperGo s 0 _t0  ; Δ{} · makes List$String
  let _t1 = con Cons 4 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Cons 5 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 2 _t3  ; Δ{_t3} · moves{_t3} · makes List$Int
  let _t5 = con Cons 1 _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
  let _t6 = con Cons 3 _t5  ; Δ{_t5} · moves{_t5} · makes List$Int
  let _t7 = call sort$Int _t6  ; Δ{_t6} · moves{_t6} · makes List$Int
  let _t8 = call show$List$Int$own0 _t7  ; Δ{_t7} · moves{_t7} · makes String
  let _t9 = putStrLn _t8  ; Δ{_t8}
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
  ret call <=$Int _t0 _t1  ; Δ{}
  ret call <=$Int b a  ; Δ{}
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call reverseOnto$Int xs _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  ret call strConcat$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret call strConcat$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t1 of
  ret case _t9 of
  ret case it of
  ret case it of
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
  ret if _dd1 then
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
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join " " xs  ; Δ{} · makes String
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
16 | labels xs = case xs of
<=$Int x y  =
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_Item _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Item _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
axion_drop_tuple2$List$Int$List$Int_skip_0 _p  =
axion_drop_tuple2$List$Item$List$Item _p  =
axion_drop_tuple2$List$Item$List$Item_skip_0 _p  =
axion_drop_tuple2$List$String$List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_0 _p  =
hint[AX0927]: `labels` walks its list as the prelude's `map` does
hoflam10 a b  =
hoflam12 a b  =
key it  =
label it  =
labels xs  =
labels$own0 xs  =
le$Int x y  =
le$String x y  =
lowerChar c  =
main  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =
reverse$Int xs  =
reverseOnto$Int xs acc  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
sort$Int xs  =
sort$String xs  =
sortBy$$hoflam10 xs  =
sortBy$$hoflam12 xs  =
sortByMerge$$hoflam10 xs ys  =
sortByMerge$$hoflam12 xs ys  =
sortByMergeL$$hoflam10 x xt ys  =
sortByMergeL$$hoflam12 x xt ys  =
sortByMergeR$$hoflam10 y yt xs  =
sortByMergeR$$hoflam12 y yt xs  =
sortByTake$$hoflam10 n xs  =
sortByTake$$hoflam12 n xs  =
sortLeaf$Int n xs  =
sortLeaf$Item n xs  =
sortLeaf$String n xs  =
sortLength xs n  =
sortMerge$Int xs ys  =
sortMerge$String xs ys  =
sortMergeL$Int x xt ys  =
sortMergeL$String x xt ys  =
sortMergeR$Int y yt xs  =
sortMergeR$String y yt xs  =
sortTake$Int n xs  =
sortTake$String n xs  =
strConcat xs  =
strConcat$own0 xs  =
sum xs  =
sum$own0 xs  =
toLower s  =
toLowerGo s i n  =
toUpper s  =
toUpperGo s i n  =
unwords xs  =
unwords$own0 xs  =
upperChar c  =

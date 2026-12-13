



















































































                                              drop _t83 : String
                                              let _d1000000 = putStrLn _t83  ; Δ{_t83}
                                              let _t73 = con GT  ; Δ{}
                                              let _t74 = con LT  ; Δ{}
                                              let _t75 = con EQ  ; Δ{}
                                              let _t76 = con LT  ; Δ{}
                                              let _t77 = con Nil  ; Δ{} · makes List$Ordering
                                              let _t78 = con Cons _t76 _t77  ; Δ{_t77} · moves{_t77} · makes List$Ordering
                                              let _t79 = con Cons _t75 _t78  ; Δ{_t78} · moves{_t78} · makes List$Ordering
                                              let _t80 = con Cons _t74 _t79  ; Δ{_t79} · moves{_t79} · makes List$Ordering
                                              let _t81 = con Cons _t73 _t80  ; Δ{_t80} · moves{_t80} · makes List$Ordering
                                              let _t82 = call sort$Ordering _t81  ; Δ{_t81} · moves{_t81} · makes List$Ordering
                                              let _t83 = call show$List$Ordering$own0 _t82  ; Δ{_t82} · moves{_t82} · makes String
                                              ret _d1000000  ; Δ{}
                                            _ ->
                                          drop _t71 : String
                                          let _t68 = call compare$Int 2 5  ; Δ{}
                                          let _t69 = con LT  ; Δ{}
                                          let _t70 = call eq$Ordering _t68 _t69  ; Δ{}
                                          let _t71 = call show$Bool _t70  ; Δ{} · makes String
                                          let _t72 = putStrLn _t71  ; Δ{_t71}
                                          ret case _t72 of
                                        _ ->
                                      drop _t66 : String
                                      let _t66 = call max$String "pear" "apple"  ; Δ{} · makes String
                                      let _t67 = putStrLn _t66  ; Δ{_t66}
                                      ret case _t67 of
                                    _ ->
                                  drop _t64 : String
                                  let _t61 = call max$Int 3 9  ; Δ{}
                                  let _t62 = call min$Int 3 9  ; Δ{}
                                  let _t63 = + _t61 _t62  ; Δ{}
                                  let _t64 = call show$Int _t63  ; Δ{} · makes String
                                  let _t65 = putStrLn _t64  ; Δ{_t64}
                                  ret case _t65 of
                                _ ->
                              drop _t58 : Name
                              let _t54 = rtcall axion_strcat "ab" ""  ; Δ{} · makes String
                              let _t55 = con Name _t54  ; Δ{_t54} · moves{_t54} · makes Name
                              let _t56 = rtcall axion_strcat "c" ""  ; Δ{_t55} · makes String
                              let _t57 = con Name _t56  ; Δ{_t55 _t56} · moves{_t56} · makes Name
                              let _t58 = call min$Name _t55 _t57  ; Δ{_t55 _t57} · moves{_t55 _t57} · makes Name
                              let _t59 = call nm _t58  ; Δ{_t58}
                              let _t60 = putStrLn _t59  ; Δ{_t58}
                              ret case _t60 of
                            _ ->
                          drop _t51 : Name
                          let _t49 = con Name "ab"  ; Δ{} · makes Name
                          let _t50 = con Name "c"  ; Δ{_t49} · makes Name
                          let _t51 = call max$Name _t49 _t50  ; Δ{_t49 _t50} · moves{_t49 _t50} · makes Name
                          let _t52 = call nm _t51  ; Δ{_t51}
                          let _t53 = putStrLn _t52  ; Δ{_t51}
                          ret case _t53 of
                        _ ->
                      drop _t47 : String
                      let _t38 = con Name ""  ; Δ{} · makes Name
                      let _t39 = con Name "q"  ; Δ{_t38} · makes Name
                      let _t40 = con Name "ppp"  ; Δ{_t38 _t39} · makes Name
                      let _t41 = con Nil  ; Δ{_t38 _t39 _t40} · makes List$Name
                      let _t42 = con Cons _t40 _t41  ; Δ{_t38 _t39 _t40 _t41} · moves{_t40 _t41} · makes List$Name
                      let _t43 = con Cons _t39 _t42  ; Δ{_t38 _t39 _t42} · moves{_t39 _t42} · makes List$Name
                      let _t44 = call maxOr$Name$own0_1 _t38 _t43  ; Δ{_t38 _t43} · moves{_t38 _t43} · makes Name
                      let _t45 = con Name "ppp"  ; Δ{_t44} · makes Name
                      let _t46 = call eq$Name$own0_1 _t44 _t45  ; Δ{_t44 _t45} · moves{_t44 _t45}
                      let _t47 = call show$Bool _t46  ; Δ{} · makes String
                      let _t48 = putStrLn _t47  ; Δ{_t47}
                      ret case _t48 of
                    _ ->
                  drop _t35 : List$String
                  drop _t36 : String
                  drop m : Map$Name$Int
                  let _t30 = con Name "long"  ; Δ{} · makes Name
                  let _t31 = con Name "z"  ; Δ{_t30} · makes Name
                  let _t32 = call mapEmpty  ; Δ{_t30 _t31} · makes Map
                  let _t33 = call mapInsert$Name$Int _t31 2 _t32  ; Δ{_t30 _t31 _t32} · moves{_t31 _t32} · makes Map$Name$Int
                  let _t34 = call mapKeys$Name m  ; Δ{m} · makes List$Name
                  let _t35 = call map$$nm$own0 _t34  ; Δ{_t34} · moves{_t34} · makes List$String
                  let _t36 = rtcall axion_str_join "," _t35  ; Δ{_t35} · makes String
                  let _t37 = putStrLn _t36  ; Δ{_t36}
                  let m = call mapInsert$Name$Int _t30 1 _t33  ; Δ{_t30 _t33} · moves{_t30 _t33} · makes Map$Name$Int
                  ret case _t37 of
                _ ->
              drop _t27 : List$String
              drop _t28 : String
              drop x : String
              drop x : String
              drop x : String
              drop x : String
              drop y : String
              drop y : String
              drop y : String
              drop y : String
              let _d1000000 = call <=$String x y  ; Δ{x y}
              let _d1000000 = call <=$String x y  ; Δ{x}
              let _d1000000 = call <=$String x y  ; Δ{y}
              let _t17 = con Name "ccc"  ; Δ{} · makes Name
              let _t18 = con Name "a"  ; Δ{_t17} · makes Name
              let _t19 = con Name "bb"  ; Δ{_t17 _t18} · makes Name
              let _t20 = con Name "ab"  ; Δ{_t17 _t18 _t19} · makes Name
              let _t21 = con Nil  ; Δ{_t17 _t18 _t19 _t20} · makes List$Name
              let _t22 = con Cons _t20 _t21  ; Δ{_t17 _t18 _t19 _t20 _t21} · moves{_t20 _t21} · makes List$Name
              let _t23 = con Cons _t19 _t22  ; Δ{_t17 _t18 _t19 _t22} · moves{_t19 _t22} · makes List$Name
              let _t24 = con Cons _t18 _t23  ; Δ{_t17 _t18 _t23} · moves{_t18 _t23} · makes List$Name
              let _t25 = con Cons _t17 _t24  ; Δ{_t17 _t24} · moves{_t17 _t24} · makes List$Name
              let _t26 = call sort$Name _t25  ; Δ{_t25} · moves{_t25} · makes List$Name
              let _t27 = call map$$nm$own0 _t26  ; Δ{_t26} · moves{_t26} · makes List$String
              let _t28 = rtcall axion_str_join "," _t27  ; Δ{_t27} · makes String
              let _t29 = putStrLn _t28  ; Δ{_t28}
              ret 0  ; Δ{}
              ret 0  ; Δ{}
              ret 0  ; Δ{}
              ret 0  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret _d1000000  ; Δ{}
              ret call <=$String x y  ; Δ{}
              ret case _t29 of
            _ ->
            drop _t5 : tuple2$List$Name$List$Name skip{0 1}
            drop _t5 : tuple2$List$Ordering$List$Ordering skip{0 1}
            drop x : String
            drop x : String
            drop y : String
            drop y : String
            else
            else
            else
            else
            let _t3 = rtcall axion_str_len y  ; Δ{x y}
            let _t3 = rtcall axion_str_len y  ; Δ{x}
            let _t3 = rtcall axion_str_len y  ; Δ{y}
            let _t3 = rtcall axion_str_len y  ; Δ{}
            let _t4 = rtcall axion_str_len x  ; Δ{x y}
            let _t4 = rtcall axion_str_len x  ; Δ{x}
            let _t4 = rtcall axion_str_len x  ; Δ{y}
            let _t4 = rtcall axion_str_len x  ; Δ{}
            let _t5 = < _t3 _t4  ; Δ{x y}
            let _t5 = < _t3 _t4  ; Δ{x}
            let _t5 = < _t3 _t4  ; Δ{y}
            let _t5 = < _t3 _t4  ; Δ{}
            let _t6 = call sortMerge$Name a b  ; Δ{_t2 _t5} · makes List$Name
            let _t6 = call sortMerge$Ordering a b  ; Δ{_t2 _t5} · makes List$Ordering
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret 1  ; Δ{}
            ret if _t5 then
            ret if _t5 then
            ret if _t5 then
            ret if _t5 then
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          (b, r2) ->
          drop _t15 : String
          drop a : Name
          drop a : Name
          drop b
          drop b
          drop b : Name
          drop b : Name
          drop k2 : Name
          else
          else
          else
          else
          let _d1000000 = == _t0 0  ; Δ{a b x y}
          let _d1000000 = == _t0 0  ; Δ{a x}
          let _d1000000 = == _t0 0  ; Δ{b y}
          let _t0 = rtcall axion_str_cmp x y  ; Δ{a b x y}
          let _t0 = rtcall axion_str_cmp x y  ; Δ{a x}
          let _t0 = rtcall axion_str_cmp x y  ; Δ{b y}
          let _t0 = rtcall axion_str_cmp x y  ; Δ{}
          let _t0 = rtcall axion_str_len x  ; Δ{x y}
          let _t0 = rtcall axion_str_len x  ; Δ{x}
          let _t0 = rtcall axion_str_len x  ; Δ{y}
          let _t0 = rtcall axion_str_len x  ; Δ{}
          let _t1 = rtcall axion_str_len y  ; Δ{x y}
          let _t1 = rtcall axion_str_len y  ; Δ{x}
          let _t1 = rtcall axion_str_len y  ; Δ{y}
          let _t1 = rtcall axion_str_len y  ; Δ{}
          let _t10 = con Name "b"  ; Δ{} · makes Name
          let _t11 = con Name "a"  ; Δ{_t10} · makes Name
          let _t12 = call compare$Name$own0_1 _t10 _t11  ; Δ{_t10 _t11} · moves{_t10 _t11}
          let _t13 = con GT  ; Δ{}
          let _t14 = call eq$Ordering _t12 _t13  ; Δ{}
          let _t15 = call show$Bool _t14  ; Δ{} · makes String
          let _t16 = putStrLn _t15  ; Δ{_t15}
          let _t2 = < _t0 _t1  ; Δ{x y}
          let _t2 = < _t0 _t1  ; Δ{x}
          let _t2 = < _t0 _t1  ; Δ{y}
          let _t2 = < _t0 _t1  ; Δ{}
          let _t5 = call mapInsert$Name$Int k v r  ; Δ{k2 l r v2} · moves{r} · makes Map$Name$Int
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
          ret == _t0 0  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret _d1000000  ; Δ{}
          ret call mapBalance$Name$Int k2 v2 l _t5  ; Δ{_t5 k2 l v2} · moves{_t5 k2 l v2} · makes Map$Name$Int
          ret case _t16 of
          ret con MapBin h k v l r  ; Δ{l r v2} · moves{l r}
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
          ret if _t2 then
        EQ ->
        EQ ->
        EQ ->
        GT ->
        GT ->
        LT ->
        LT ->
        LT ->
        LT ->
        Name y ->
        Name y ->
        Name y ->
        Name y ->
        Name y ->
        Name y ->
        Name y ->
        Name y ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t2 : tuple2$List$Name$List$Name skip{0 1}
        drop _t2 : tuple2$List$Ordering$List$Ordering skip{0 1}
        drop d : Name
        drop d : Name
        drop d : Name
        drop d : Name
        drop xs
        drop xs
        drop xs
        drop xs
        drop y : Name
        drop y : Name
        else
        let $aliascopy1 = call axion_copy_Name d  ; Δ{y ys} · makes Name
        let $aliascopy1 = call axion_copy_Name d  ; Δ{y ys} · makes Name
        let $aliascopy1 = call axion_copy_Name d  ; Δ{} · makes Name
        let $aliascopy1 = call axion_copy_Name d  ; Δ{} · makes Name
        let _t1 = call sortMergeR$Name y yt xt  ; Δ{x xt} · moves{xt} · makes List$Name
        let _t1 = call sortMergeR$Name y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Name
        let _t1 = call sortMergeR$Ordering y yt xt  ; Δ{x xt} · moves{xt} · makes List$Ordering
        let _t1 = call sortMergeR$Ordering y yt xt  ; Δ{y yt} · moves{y yt} · makes List$Ordering
        let _t2 = call sortMergeL$Name x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Name
        let _t2 = call sortMergeL$Name x xt yt  ; Δ{y yt} · moves{yt} · makes List$Name
        let _t2 = call sortMergeL$Ordering x xt yt  ; Δ{x xt} · moves{x xt} · makes List$Ordering
        let _t2 = call sortMergeL$Ordering x xt yt  ; Δ{y yt} · moves{yt} · makes List$Ordering
        let _t2 = con Nil  ; Δ{} · makes List$Name
        let _t2 = con Nil  ; Δ{} · makes List$Ordering
        let _t3 = call mapInsert$Name$Int k v l  ; Δ{k2 l r v2} · moves{l} · makes Map$Name$Int
        let _t3 = con Nil  ; Δ{_t2} · makes List$Name
        let _t3 = con Nil  ; Δ{_t2} · makes List$Ordering
        let _t3 = div n 2  ; Δ{_t2}
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = call lt$Name k2 k  ; Δ{k2 l r v2}
        let _t4 = call mapNode$Name$Int k v l rl  ; Δ{rk rl rr rv} · moves{rl} · makes Map$Name$Int
        let _t4 = call mapNode$Name$Int k v lr r  ; Δ{lk ll lr lv} · moves{lr} · makes Map$Name$Int
        let _t4 = con Nil  ; Δ{x xt} · makes List$Name
        let _t4 = con Nil  ; Δ{x xt} · makes List$Ordering
        let _t5 = call sortTake$Name _t4 r  ; Δ{_t2} · makes tuple2$List$Name$List$Name
        let _t5 = call sortTake$Ordering _t4 r  ; Δ{_t2} · makes tuple2$List$Ordering$List$Ordering
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Name
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$Ordering
        ret call mapBalance$Name$Int k2 v2 _t3 r  ; Δ{_t3 k2 r v2} · moves{_t3 k2 r v2} · makes Map$Name$Int
        ret call mapNode$Name$Int lk lv ll _t4  ; Δ{_t4 lk ll lv} · moves{_t4 lk ll lv} · makes Map$Name$Int
        ret call mapNode$Name$Int rk rv _t4 rr  ; Δ{_t4 rk rr rv} · moves{_t4 rk rr rv} · makes Map$Name$Int
        ret call mapRotLR$Name$Int k v rk rv l rl rr  ; Δ{rk rl rr rv} · moves{rk rl rr rv} · makes Map$Name$Int
        ret call mapRotRL$Name$Int k v lk lv ll lr r  ; Δ{lk ll lr lv} · moves{lk ll lr lv} · makes Map$Name$Int
        ret call maxOr$Name y ys  ; Δ{} · makes Name
        ret call maxOr$Name y ys  ; Δ{} · makes Name
        ret call maxOr$Name$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes Name
        ret call maxOr$Name$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes Name
        ret call maxOr$Name$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes Name
        ret call maxOr$Name$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes Name
        ret call maxOr$Name$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes Name
        ret call maxOr$Name$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes Name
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
        ret if _t4 then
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
      drop _t1 : tuple2$List$Name$List$Name skip{0}
      drop _t1 : tuple2$List$Ordering$List$Ordering skip{0}
      drop _t8 : String
      drop a
      drop a
      drop d : Name
      drop d : Name
      drop l
      drop l
      drop lr
      drop lr
      drop m
      drop m : Map$Name$Int
      drop r
      drop r
      drop rl
      drop rl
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
      drop xs : List$Name
      drop xs : List$Ordering
      drop y : Name
      drop ys
      drop ys
      drop ys : List$Name
      drop ys : List$Ordering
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
      let $aliascopy0 = call axion_copy_Name d  ; Δ{} · makes Name
      let $aliascopy0 = call axion_copy_Name d  ; Δ{} · makes Name
      let $aliascopy0 = call axion_copy_Name d  ; Δ{} · makes Name
      let $aliascopy0 = call axion_copy_Name d  ; Δ{} · makes Name
      let $borrowcopy0 = call axion_copy_Name k  ; Δ{_t0} · makes Name
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1 y} · makes String
      let $borrowcopy0 = rtcall axion_strcat _t0 ""  ; Δ{_t1} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call le$Name d y  ; Δ{y ys}
      let _t0 = call le$Name d y  ; Δ{y ys}
      let _t0 = call le$Name d y  ; Δ{}
      let _t0 = call le$Name d y  ; Δ{}
      let _t0 = call le$Name x y  ; Δ{x xt}
      let _t0 = call le$Name x y  ; Δ{y yt}
      let _t0 = call le$Ordering x y  ; Δ{x xt}
      let _t0 = call le$Ordering x y  ; Δ{y yt}
      let _t0 = call mapKeysAcc$Name r acc  ; Δ{} · makes List$Name
      let _t0 = call nm y  ; Δ{y ys}
      let _t0 = call nm y  ; Δ{}
      let _t0 = call show$Ordering y  ; Δ{y ys} · makes String
      let _t0 = call show$Ordering y  ; Δ{} · makes String
      let _t0 = con MapTip  ; Δ{m}
      let _t0 = con MapTip  ; Δ{} · makes Map$Name$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Name$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Name$Int
      let _t0 = con MapTip  ; Δ{} · makes Map$Name$Int
      let _t1 = call map$$nm ys  ; Δ{} · makes List$String
      let _t1 = call map$$nm$own0 ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t1 = call mapHeight ll  ; Δ{lk ll lr lv}
      let _t1 = call mapHeight rr  ; Δ{rk rl rr rv}
      let _t1 = call mapNode$Name$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$Name$Int
      let _t1 = call mapNode$Name$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$Name$Int
      let _t1 = call showListItems$Ordering ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Ordering$own0 ys  ; Δ{_t0 y ys} · moves{ys} · makes List$String
      let _t1 = con Cons $borrowcopy0 _t0  ; Δ{$borrowcopy0 _t0} · moves{$borrowcopy0 _t0} · makes List$Name
      let _t1 = con MapTip  ; Δ{m}
      let _t2 = call lt$Name k k2  ; Δ{k2 l r v2}
      let _t2 = call mapHeight lr  ; Δ{lk ll lr lv}
      let _t2 = call mapHeight rl  ; Δ{rk rl rr rv}
      let _t2 = call mapNode$Name$Int k v l ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$Name$Int
      let _t2 = call mapNode$Name$Int lk lv ll ml  ; Δ{mk ml mr mv} · moves{ml} · makes Map$Name$Int
      let _t3 = < _t1 _t2  ; Δ{lk ll lr lv}
      let _t3 = < _t1 _t2  ; Δ{rk rl rr rv}
      let _t3 = call mapNode$Name$Int k v mr r  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$Name$Int
      let _t3 = call mapNode$Name$Int rk rv mr rr  ; Δ{_t2 mk mr mv} · moves{mr} · makes Map$Name$Int
      let _t5 = con Name "abc"  ; Δ{} · makes Name
      let _t6 = con Name "abd"  ; Δ{_t5} · makes Name
      let _t7 = call <=$Name$own0_1 _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6}
      let _t8 = call show$Bool _t7  ; Δ{} · makes String
      let _t9 = putStrLn _t8  ; Δ{_t8}
      ret "EQ"  ; Δ{}
      ret "GT"  ; Δ{}
      ret "LT"  ; Δ{}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret 0  ; Δ{}
      ret acc  ; Δ{}
      ret call mapKeysAcc$Name l _t1  ; Δ{_t1} · moves{_t1} · makes List$Name
      ret call mapNode$Name$Int k v _t0 r  ; Δ{_t0} · moves{_t0} · makes Map$Name$Int
      ret call mapNode$Name$Int k v l _t0  ; Δ{_t0} · moves{_t0} · makes Map$Name$Int
      ret call mapNode$Name$Int k v l r  ; Δ{} · makes Map$Name$Int
      ret call mapNode$Name$Int lk lv ll _t1  ; Δ{_t1} · moves{_t1} · makes Map$Name$Int
      ret call mapNode$Name$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$Name$Int
      ret call mapNode$Name$Int mk mv _t2 _t3  ; Δ{_t2 _t3 mk mv} · moves{_t2 _t3 mk mv} · makes Map$Name$Int
      ret call mapNode$Name$Int rk rv _t1 rr  ; Δ{_t1} · moves{_t1} · makes Map$Name$Int
      ret call mapRotL$Name$Int k v l r  ; Δ{} · makes Map$Name$Int
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$Name x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Name
      ret call sortMergeL$Ordering x xt ys  ; Δ{x xt} · moves{x xt} · makes List$Ordering
      ret case _t9 of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case b of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons $borrowcopy0 _t1  ; Δ{$borrowcopy0 _t1} · moves{$borrowcopy0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1 y} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons x xt  ; Δ{}
      ret con Cons x xt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con Cons y yt  ; Δ{}
      ret con EQ  ; Δ{}
      ret con EQ  ; Δ{}
      ret con EQ  ; Δ{}
      ret con EQ  ; Δ{}
      ret con EQ  ; Δ{}
      ret con LT  ; Δ{}
      ret con LT  ; Δ{}
      ret con LT  ; Δ{}
      ret con LT  ; Δ{}
      ret con LT  ; Δ{}
      ret con MapBin 1 k v _t0 _t1  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret h  ; Δ{}
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret if _t2 then
      ret if _t3 then
      ret if _t3 then
      ret n  ; Δ{}
      ret s  ; Δ{_t1}
      ret s  ; Δ{_t1}
      ret s  ; Δ{}
      ret ys  ; Δ{}
      ret ys  ; Δ{}
    (s, _) ->
    (s, _) ->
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
    EQ ->
    EQ ->
    EQ ->
    GT ->
    GT ->
    GT ->
    LT ->
    LT ->
    LT ->
    MapBin _ k _ l r ->
    MapBin _ lk lv ll lr ->
    MapBin _ mk mv ml mr ->
    MapBin _ mk mv ml mr ->
    MapBin _ rk rv rl rr ->
    MapBin h _ _ _ _ ->
    MapBin h k2 v2 l r ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    MapTip ->
    Name s ->
    Name x ->
    Name x ->
    Name x ->
    Name x ->
    Name x ->
    Name x ->
    Name x ->
    Name x ->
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
    drop x : Name
    drop x : Name
    drop x : Name
    drop x : Name
    drop x : String
    drop y : Name
    drop y : Name
    drop y : Name
    drop y : Name
    drop y : String
    else
    else
    else
    else
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+24  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+24  ; Δ{}
    let _dd1 = loadraw _p+32  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Map _dd0  ; Δ{}
    let _dd2 = call axion_drop_Name _dd0  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = loadraw _p+32  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd3 = call axion_drop_Map _dd1  ; Δ{}
    let _dd3 = call axion_drop_Map$Name$Int _dd1  ; Δ{}
    let _dd4 = call axion_drop_Name _dd0  ; Δ{}
    let _dd4 = call axion_drop_Name _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call le$Int y x  ; Δ{}
    let _t1 = call le$Name y x  ; Δ{}
    let _t1 = call le$Name$own0 y x  ; Δ{}
    let _t1 = call le$Name$own0_1 y x  ; Δ{}
    let _t1 = call le$Name$own1 y x  ; Δ{}
    let _t1 = con Nil  ; Δ{} · makes List$Name
    let _t1 = con Nil  ; Δ{} · makes List$Ordering
    let _t1 = div n 2  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = + hl 1  ; Δ{}
    let _t2 = call sortTake$Name _t1 xs  ; Δ{} · makes tuple2$List$Name$List$Name
    let _t2 = call sortTake$Ordering _t1 xs  ; Δ{} · makes tuple2$List$Ordering$List$Ordering
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _t3 = < _t2 hr  ; Δ{}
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
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Name _dd1  ; Δ{}
    ret call axion_drop_List$Ordering _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_Map _dd1  ; Δ{}
    ret call axion_drop_Map _dd2  ; Δ{}
    ret call axion_drop_Map$Name$Int _dd2  ; Δ{}
    ret call mapRotR$Name$Int k v l r  ; Δ{} · makes Map$Name$Int
    ret call sortLeaf$Name n xs  ; Δ{} · makes tuple2$List$Name$List$Name
    ret call sortLeaf$Ordering n xs  ; Δ{} · makes tuple2$List$Ordering$List$Ordering
    ret case _t2 of
    ret case _t2 of
    ret case xs of
    ret case xs of
    ret con GT  ; Δ{}
    ret con GT  ; Δ{}
    ret con GT  ; Δ{}
    ret con GT  ; Δ{}
    ret con GT  ; Δ{}
    ret hl  ; Δ{}
    ret hr  ; Δ{}
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t1 then
    ret if _t3 then
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
    ret x  ; Δ{}
    ret x  ; Δ{}
    ret x  ; Δ{}
    ret x  ; Δ{}
    ret x  ; Δ{}
    ret y  ; Δ{}
    ret y  ; Δ{}
    ret y  ; Δ{}
    ret y  ; Δ{}
    ret y  ; Δ{}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
  ; Δ{_t2}
  ; Δ{a x}
  ; Δ{a x}
  ; Δ{k2 l r v2}
  ; Δ{k2 l r v2}
  ; Δ{lk ll lr lv}
  ; Δ{rk rl rr rv}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{x y}
  ; Δ{x y}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{x}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y yt}
  ; Δ{y yt}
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
  drop _t0 : List$String
  drop _t0 : List$String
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
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Name _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Name _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Ordering _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$Ordering _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Name _dd2  ; Δ{}
  let _dd3 = call axion_drop_List$Ordering _dd2  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + hr 1  ; Δ{}
  let _t0 = < hl hr  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call le$Int x y  ; Δ{}
  let _t0 = call le$Int x y  ; Δ{}
  let _t0 = call le$Int x y  ; Δ{}
  let _t0 = call le$Name x y  ; Δ{}
  let _t0 = call le$Name x y  ; Δ{}
  let _t0 = call le$Name x y  ; Δ{}
  let _t0 = call le$Name x y  ; Δ{}
  let _t0 = call le$Name x y  ; Δ{}
  let _t0 = call le$Name x y  ; Δ{}
  let _t0 = call le$Name y x  ; Δ{}
  let _t0 = call le$Name$own0 y x  ; Δ{}
  let _t0 = call le$Name$own0_1 y x  ; Δ{}
  let _t0 = call le$Name$own1 y x  ; Δ{}
  let _t0 = call le$String x y  ; Δ{}
  let _t0 = call showListItems$Ordering xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Ordering$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Name "zz"  ; Δ{} · makes Name
  let _t0 = con Nil  ; Δ{} · makes List$Name
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = < _t0 hl  ; Δ{}
  let _t1 = call sortTake$Name _t0 xs  ; Δ{} · makes tuple2$List$Name$List$Name
  let _t1 = call sortTake$Ordering _t0 xs  ; Δ{} · makes tuple2$List$Ordering$List$Ordering
  let _t1 = con Name "abc"  ; Δ{_t0} · makes Name
  let _t1 = if _t0 then
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = + 1 _t1  ; Δ{}
  let _t2 = call lt$Name$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = call show$Bool _t2  ; Δ{} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let hl = call mapHeight l  ; Δ{}
  let hl = call mapHeight l  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  let hr = call mapHeight r  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call le$Name x y  ; Δ{}
  ret call le$Name$own0 x y  ; Δ{}
  ret call le$Name$own0_1 x y  ; Δ{}
  ret call le$Name$own1 x y  ; Δ{}
  ret call le$String x y  ; Δ{}
  ret call mapKeysAcc$Name m _t0  ; Δ{_t0} · moves{_t0} · makes List$Name
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret call not _t0  ; Δ{}
  ret case _t1 of
  ret case _t1 of
  ret case _t4 of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case a of
  ret case l of
  ret case lr of
  ret case m of
  ret case m of
  ret case m of
  ret case n of
  ret case r of
  ret case rl of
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
  ret case ys of
  ret case ys of
  ret con MapBin _t2 k v l r  ; Δ{} · makes Map$Name$Int
  ret con MapTip  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd5 then
  ret if _dd5 then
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
  ret if b then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
<=$Name x y  =
<=$Name$own0 x y  =
<=$Name$own0_1 x y  =
<=$Name$own1 x y  =
<=$String x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Name _p  =
axion_drop_List$Ordering _p  =
axion_drop_List$String _p  =
axion_drop_Map _p  =
axion_drop_Map$Name _p  =
axion_drop_Map$Name$Int _p  =
axion_drop_Name _p  =
axion_drop_tuple2$List$Name$List$Name _p  =
axion_drop_tuple2$List$Name$List$Name_skip_0 _p  =
axion_drop_tuple2$List$Ordering$List$Ordering _p  =
axion_drop_tuple2$List$Ordering$List$Ordering_skip_0 _p  =
compare$Int x y  =
compare$Name x y  =
compare$Name$own0 x y  =
compare$Name$own0_1 x y  =
compare$Name$own1 x y  =
eq$Name a b  =
eq$Name$own0 a b  =
eq$Name$own0_1 a b  =
eq$Name$own1 a b  =
eq$Ordering x y  =
le$Int x y  =
le$Name a b  =
le$Name$own0 a b  =
le$Name$own0_1 a b  =
le$Name$own1 a b  =
le$Ordering x y  =
le$String x y  =
lt$Name x y  =
lt$Name$own0 x y  =
lt$Name$own0_1 x y  =
lt$Name$own1 x y  =
main  =
map$$nm xs  =
map$$nm$own0 xs  =
mapBalance$Name$Int k v l r  =
mapEmpty  =
mapHeight m  =
mapInsert$Name$Int k v m  =
mapKeys$Name m  =
mapKeysAcc$Name m acc  =
mapNode$Name$Int k v l r  =
mapRotL$Name$Int k v l r  =
mapRotLR$Name$Int k v rk rv l rl rr  =
mapRotR$Name$Int k v l r  =
mapRotRL$Name$Int k v lk lv ll lr r  =
max$Int x y  =
max$Name x y  =
max$String x y  =
maxOr$Name d xs  =
maxOr$Name$own0 d xs  =
maxOr$Name$own0_1 d xs  =
maxOr$Name$own1 d xs  =
min$Int x y  =
min$Name x y  =
nm n  =
not b  =
show$Bool x  =
show$Int x  =
show$List$Ordering xs  =
show$List$Ordering$own0 xs  =
show$Ordering x  =
showListItems$Ordering xs  =
showListItems$Ordering$own0 xs  =
sort$Name xs  =
sort$Ordering xs  =
sortLeaf$Name n xs  =
sortLeaf$Ordering n xs  =
sortLength xs n  =
sortMerge$Name xs ys  =
sortMerge$Ordering xs ys  =
sortMergeL$Name x xt ys  =
sortMergeL$Ordering x xt ys  =
sortMergeR$Name y yt xs  =
sortMergeR$Ordering y yt xs  =
sortTake$Name n xs  =
sortTake$Ordering n xs  =

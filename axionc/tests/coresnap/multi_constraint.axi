




























































                          drop _t35 : String
                          let _d1000000 = putStrLn _t35  ; Δ{_t35}
                          let _t35 = call pairUp$Int$String 1 "x"  ; Δ{} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t33 : String
                      let _t30 = con Nil  ; Δ{} · makes List$String
                      let _t31 = con Cons "a" _t30  ; Δ{_t30} · moves{_t30} · makes List$String
                      let _t32 = con Cons "b" _t31  ; Δ{_t31} · moves{_t31} · makes List$String
                      let _t33 = call sortShow$String$String$own0 _t32  ; Δ{_t32} · moves{_t32} · makes String
                      let _t34 = putStrLn _t33  ; Δ{_t33}
                      ret case _t34 of
                    _ ->
                  drop _t28 : String
                  let _t22 = con P "" 0  ; Δ{} · makes P
                  let _t23 = con P "z" 1  ; Δ{_t22} · makes P
                  let _t24 = con P "a" 9  ; Δ{_t22 _t23} · makes P
                  let _t25 = con Nil  ; Δ{_t22 _t23 _t24} · makes List$P
                  let _t26 = con Cons _t24 _t25  ; Δ{_t22 _t23 _t24 _t25} · moves{_t24 _t25} · makes List$P
                  let _t27 = con Cons _t23 _t26  ; Δ{_t22 _t23 _t26} · moves{_t23 _t26} · makes List$P
                  let _t28 = call largest$P$P$own0_1 _t22 _t27  ; Δ{_t22 _t27} · moves{_t22 _t27} · makes String
                  let _t29 = putStrLn _t28  ; Δ{_t28}
                  ret case _t29 of
                _ ->
              drop _t20 : String
              let _t14 = con Red  ; Δ{}
              let _t15 = con Blue  ; Δ{}
              let _t16 = con Green  ; Δ{}
              let _t17 = con Nil  ; Δ{} · makes List$Color
              let _t18 = con Cons _t16 _t17  ; Δ{_t17} · moves{_t17} · makes List$Color
              let _t19 = con Cons _t15 _t18  ; Δ{_t18} · moves{_t18} · makes List$Color
              let _t20 = call largest$Color$Color$own1 _t14 _t19  ; Δ{_t19} · moves{_t19} · makes String
              let _t21 = putStrLn _t20  ; Δ{_t20}
              ret 1  ; Δ{}
              ret call le$Int a1 b1  ; Δ{}
              ret case _t21 of
            _ ->
            drop _t5 : tuple2$List$String$List$String skip{0 1}
            else
            let _t1 = call le$String b0 a0  ; Δ{}
            let _t6 = call sortMerge$String a b  ; Δ{_t2 _t5} · makes List$String
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret call eq$Int a1 b1  ; Δ{}
            ret if _t1 then
            ret tuple _t6 r2  ; Δ{_t2 _t5 _t6} · moves{_t6} · makes heap
          (b, r2) ->
          drop _t10 : Integer
          drop _t11 : Integer
          drop _t12 : String
          drop _t8 : Integer
          drop _t9 : Integer
          else
          else
          let _t0 = call eq$String a0 b0  ; Δ{}
          let _t0 = call le$String a0 b0  ; Δ{}
          let _t10 = rtcall axion_bignum_from_i64 1  ; Δ{_t8 _t9} · makes Integer
          let _t11 = rtcall axion_bignum_add _t9 _t10  ; Δ{_t10 _t8 _t9} · makes Integer
          let _t12 = call describe$Integer$Integer _t8 _t11  ; Δ{_t11 _t8} · makes String
          let _t13 = putStrLn _t12  ; Δ{_t12}
          let _t8 = call big  ; Δ{} · makes Integer
          let _t9 = call big  ; Δ{_t8} · makes Integer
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
          ret case _t13 of
          ret if _t0 then
          ret if _t0 then
        Blue ->
        Blue ->
        Green ->
        Green ->
        Green ->
        P b0 b1 ->
        P b0 b1 ->
        Red ->
        Red ->
        Red ->
        Red ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        _ ->
        drop _t2 : tuple2$List$String$List$String skip{0 1}
        drop d : P
        drop d : P
        drop d : P
        drop d : P
        drop xs
        drop xs
        drop y : P
        drop y : P
        let $aliascopy1 = call axion_copy_P d  ; Δ{y ys} · makes P
        let $aliascopy1 = call axion_copy_P d  ; Δ{y ys} · makes P
        let $aliascopy1 = call axion_copy_P d  ; Δ{} · makes P
        let $aliascopy1 = call axion_copy_P d  ; Δ{} · makes P
        let _t1 = call sortMergeR$String y yt xt  ; Δ{x xt} · moves{xt} · makes List$String
        let _t1 = call sortMergeR$String y yt xt  ; Δ{y yt} · moves{y yt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{x xt} · moves{x xt} · makes List$String
        let _t2 = call sortMergeL$String x xt yt  ; Δ{y yt} · moves{yt} · makes List$String
        let _t2 = con Nil  ; Δ{} · makes List$String
        let _t3 = con Nil  ; Δ{_t2} · makes List$String
        let _t3 = div n 2  ; Δ{_t2}
        let _t4 = - n _t3  ; Δ{_t2}
        let _t4 = con Nil  ; Δ{x xt} · makes List$String
        let _t5 = call sortTake$String _t4 r  ; Δ{_t2} · makes tuple2$List$String$List$String
        let _t5 = con Cons x _t4  ; Δ{_t4 x xt} · moves{_t4 x} · makes List$String
        ret call maxOr$Color d ys  ; Δ{}
        ret call maxOr$Color y ys  ; Δ{}
        ret call maxOr$Color$own1 d ys  ; Δ{y ys} · moves{ys}
        ret call maxOr$Color$own1 y ys  ; Δ{y ys} · moves{y ys}
        ret call maxOr$P y ys  ; Δ{} · makes P
        ret call maxOr$P y ys  ; Δ{} · makes P
        ret call maxOr$P$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes P
        ret call maxOr$P$own0 $aliascopy1 ys  ; Δ{$aliascopy1} · moves{$aliascopy1} · makes P
        ret call maxOr$P$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes P
        ret call maxOr$P$own0_1 $aliascopy1 ys  ; Δ{$aliascopy1 ys} · moves{$aliascopy1 ys} · makes P
        ret call maxOr$P$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes P
        ret call maxOr$P$own0_1 y ys  ; Δ{y ys} · moves{y ys} · makes P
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
      drop _t1 : tuple2$List$String$List$String skip{0}
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop _t6 : String
      drop a0 : String
      drop d : P
      drop d : P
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
      drop xs : List$String
      drop y : String
      drop ys
      drop ys : List$String
      else
      else
      else
      else
      else
      else
      else
      else
      let $aliascopy0 = call axion_copy_P d  ; Δ{} · makes P
      let $aliascopy0 = call axion_copy_P d  ; Δ{} · makes P
      let $aliascopy0 = call axion_copy_P d  ; Δ{} · makes P
      let $aliascopy0 = call axion_copy_P d  ; Δ{} · makes P
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _d1000000 = rtcall axion_strcat _t3 _t4  ; Δ{_t3 _t4} · makes String
      let _t0 = + n 1  ; Δ{}
      let _t0 = call le$Color d y  ; Δ{y ys}
      let _t0 = call le$Color d y  ; Δ{}
      let _t0 = call le$P d y  ; Δ{y ys}
      let _t0 = call le$P d y  ; Δ{y ys}
      let _t0 = call le$P d y  ; Δ{}
      let _t0 = call le$P d y  ; Δ{}
      let _t0 = call le$String x y  ; Δ{x xt}
      let _t0 = call le$String x y  ; Δ{y yt}
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "P" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "P" " "  ; Δ{} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0 a0} · makes String
      let _t1 = call showArg$String a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat _t2 " "  ; Δ{_t2} · makes String
      let _t4 = call showArg$Int a1  ; Δ{_t3} · makes String
      let _t4 = call showArg$Int a1  ; Δ{_t3} · makes String
      let _t4 = con P "a" 1  ; Δ{} · makes P
      let _t5 = con P "a" 2  ; Δ{_t4} · makes P
      let _t6 = call describe$P$P$own0_1 _t4 _t5  ; Δ{_t4 _t5} · moves{_t4 _t5} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret "Blue"  ; Δ{}
      ret "Green"  ; Δ{}
      ret "Red"  ; Δ{}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret call sortLength ys _t0  ; Δ{}
      ret call sortMergeL$String x xt ys  ; Δ{x xt} · moves{x xt} · makes List$String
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
      ret d  ; Δ{}
      ret d  ; Δ{}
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
      ret ys  ; Δ{}
    (s, _) ->
    Blue ->
    Blue ->
    Blue ->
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
    Green ->
    Green ->
    Green ->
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
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    P a0 a1 ->
    Red ->
    Red ->
    Red ->
    _ ->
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
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t3 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop _t4 : String
    drop y : P
    drop y : P
    let _d1000000 = rtcall axion_strcat _t1 " twice"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 " twice"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 " twice"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 " twice"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 " twice"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 " twice"  ; Δ{_t1} · makes String
    let _d1000001 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
    let _d1000001 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
    let _d1000001 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
    let _d1000001 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
    let _d1000001 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
    let _d1000001 = rtcall axion_strcat _t2 _t4  ; Δ{_t2 _t4} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call show$Color x  ; Δ{} · makes String
    let _t1 = call show$Integer x  ; Δ{} · makes String
    let _t1 = call show$P x  ; Δ{} · makes String
    let _t1 = call show$P x  ; Δ{} · makes String
    let _t1 = call show$P$own0 x  ; Δ{} · makes String
    let _t1 = call show$P$own0 x  ; Δ{} · makes String
    let _t1 = con Nil  ; Δ{} · makes List$String
    let _t1 = div n 2  ; Δ{}
    let _t2 = call show$Color x  ; Δ{} · makes String
    let _t2 = call show$Integer x  ; Δ{} · makes String
    let _t2 = call show$P x  ; Δ{} · makes String
    let _t2 = call show$P x  ; Δ{} · makes String
    let _t2 = call show$P$own0 x  ; Δ{} · makes String
    let _t2 = call show$P$own0 x  ; Δ{} · makes String
    let _t2 = call sortTake$String _t1 xs  ; Δ{} · makes tuple2$List$String$List$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _t3 = call show$Color y  ; Δ{_t2} · makes String
    let _t3 = call show$Integer y  ; Δ{_t2} · makes String
    let _t3 = call show$P y  ; Δ{_t2} · makes String
    let _t3 = call show$P y  ; Δ{_t2} · makes String
    let _t3 = call show$P$own0 y  ; Δ{_t2} · makes String
    let _t3 = call show$P$own0 y  ; Δ{_t2} · makes String
    let _t4 = rtcall axion_strcat " and " _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = rtcall axion_strcat " and " _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = rtcall axion_strcat " and " _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = rtcall axion_strcat " and " _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = rtcall axion_strcat " and " _t3  ; Δ{_t2 _t3} · makes String
    let _t4 = rtcall axion_strcat " and " _t3  ; Δ{_t2 _t3} · makes String
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t2 0  ; Δ{}
    ret == x y  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Color _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortLeaf$String n xs  ; Δ{} · makes tuple2$List$String$List$String
    ret case _t2 of
    ret case xs of
    ret tuple _t1 xs  ; Δ{_t1} · moves{_t1} · makes heap
  ; Δ{_t1}
  ; Δ{_t2 _t5}
  ; Δ{_t2}
  ; Δ{x xt}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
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
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : String
  drop _t0 : String
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop x : List$String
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
  let $aliascopy0 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy0 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _d1000000 = rtcall axion_strcat _t0 _t2  ; Δ{_t0 _t2} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$String _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < n 1  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call copy~$List$String xs  ; Δ{} · makes List$String
  let _t0 = call copy~$List$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call eq$Color x y  ; Δ{}
  let _t0 = call eq$P x y  ; Δ{}
  let _t0 = call eq$P x y  ; Δ{}
  let _t0 = call eq$P x y  ; Δ{}
  let _t0 = call eq$P x y  ; Δ{}
  let _t0 = call maxOr$Color d xs  ; Δ{}
  let _t0 = call maxOr$Color$own1 d xs  ; Δ{}
  let _t0 = call maxOr$P d xs  ; Δ{} · makes P
  let _t0 = call maxOr$P$own0 d xs  ; Δ{} · makes P
  let _t0 = call maxOr$P$own0_1 d xs  ; Δ{} · makes P
  let _t0 = call maxOr$P$own1 d xs  ; Δ{} · makes P
  let _t0 = call show$Int x  ; Δ{} · makes String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call sortLength xs 0  ; Δ{}
  let _t0 = con Red  ; Δ{}
  let _t0 = rtcall axion_bignum_eq x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call show$String y  ; Δ{_t0} · makes String
  let _t1 = call sort$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call sort$String _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t1 = call sortTake$String _t0 xs  ; Δ{} · makes tuple2$List$String$List$String
  let _t1 = con Red  ; Δ{}
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = call describe$Color$Color _t0 _t1  ; Δ{} · makes String
  let _t2 = rtcall axion_strcat "/" _t1  ; Δ{_t0 _t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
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
  ret call show$Color _t0  ; Δ{} · makes String
  ret call show$Color _t0  ; Δ{} · makes String
  ret call show$List$String$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret call show$List$String$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  ret call show$P$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call show$P$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call show$P$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret call show$P$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  ret case _t1 of
  ret case _t3 of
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
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_from_str "100000000000000000000"  ; Δ{} · makes Integer
  ret rtcall axion_bignum_to_string x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret x  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Color _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
axion_drop_P _p  =
axion_drop_tuple2$List$String$List$String _p  =
axion_drop_tuple2$List$String$List$String_skip_0 _p  =
big  =
copy~ x  =
copy~$List$String x  =
copy~$List$String$own0 x  =
describe$Color$Color x y  =
describe$Integer$Integer x y  =
describe$P$P x y  =
describe$P$P$own0 x y  =
describe$P$P$own0_1 x y  =
describe$P$P$own1 x y  =
eq$Color x y  =
eq$Int x y  =
eq$P x y  =
eq$String x y  =
largest$Color$Color d xs  =
largest$Color$Color$own1 d xs  =
largest$P$P d xs  =
largest$P$P$own0 d xs  =
largest$P$P$own0_1 d xs  =
largest$P$P$own1 d xs  =
le$Color x y  =
le$Int x y  =
le$P x y  =
le$String x y  =
main  =
maxOr$Color d xs  =
maxOr$Color$own1 d xs  =
maxOr$P d xs  =
maxOr$P$own0 d xs  =
maxOr$P$own0_1 d xs  =
maxOr$P$own1 d xs  =
pairUp$Int$String x y  =
show$Color x  =
show$Int x  =
show$Integer x  =
show$List$String xs  =
show$List$String$own0 xs  =
show$P x  =
show$P$own0 x  =
show$String s  =
showArg$Int x  =
showArg$String s  =
showListItems$String xs  =
showListItems$String$own0 xs  =
sort$String xs  =
sortLeaf$String n xs  =
sortLength xs n  =
sortMerge$String xs ys  =
sortMergeL$String x xt ys  =
sortMergeR$String y yt xs  =
sortShow$String$String xs  =
sortShow$String$String$own0 xs  =
sortTake$String n xs  =

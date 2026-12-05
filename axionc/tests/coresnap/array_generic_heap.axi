




























































                  drop _t28 : Array$String
                  drop _t30 : String
                  let _d1000000 = putStrLn _t30  ; Δ{_t30}
                  let _t27 = call axion_arrop_set$String big 7 "a"  ; Δ{big} · moves{big} · makes Array$String
                  let _t28 = call sortArray$arr$String _t27  ; Δ{_t27} · moves{_t27} · makes Array$String
                  let _t29 = rtcall axion_array_len _t28  ; Δ{_t28}
                  let _t30 = showInt _t29  ; Δ{} · makes String
                  let big = call fill$arr$String 40 "w"  ; Δ{} · makes Array$String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t19 : P
              drop _t21 : P
              drop _t23 : P
              drop _t24 : List$String
              drop _t25 : String
              let _t17 = con P "b" 2  ; Δ{} · makes P
              let _t18 = call fill$arr$P$own1 3 _t17  ; Δ{_t17} · moves{_t17} · makes Array$P
              let _t19 = con P "a" 9  ; Δ{_t18} · makes P
              let _t20 = call axion_arrop_set$P _t18 1 _t19  ; Δ{_t18 _t19} · moves{_t18} · makes Array$P
              let _t21 = con P "b" 1  ; Δ{_t20} · makes P
              let _t22 = call axion_arrop_set$P _t20 2 _t21  ; Δ{_t20 _t21} · moves{_t20} · makes Array$P
              let _t23 = con P "c" 0  ; Δ{_t22} · makes P
              let _t24 = call sortedPs ps  ; Δ{ps} · moves{ps} · makes List$String
              let _t25 = rtcall axion_str_join " " _t24  ; Δ{_t24} · makes String
              let _t26 = putStrLn _t25  ; Δ{_t25}
              let ps = call axion_arrop_set$P _t22 0 _t23  ; Δ{_t22 _t23} · moves{_t22} · makes Array$P
              ret case _t26 of
            _ ->
            drop s : String
            drop s : String
            drop s : String
            drop s : String
            drop t : String
            drop t : String
            drop t : String
            drop t : String
            let _d1000000 = call <=$String s t  ; Δ{s t}
            let _d1000000 = call <=$String s t  ; Δ{s}
            let _d1000000 = call <=$String s t  ; Δ{t}
            ret _d1000000  ; Δ{}
            ret _d1000000  ; Δ{}
            ret _d1000000  ; Δ{}
            ret call <=$Int n m  ; Δ{}
            ret call <=$Int n m  ; Δ{}
            ret call <=$Int n m  ; Δ{}
            ret call <=$Int n m  ; Δ{}
            ret call <=$String s t  ; Δ{}
          drop _t12 : P
          drop _t15 : String
          drop _t7
          drop _t7
          drop c : Array$P
          drop y
          drop y
          else
          else
          else
          else
          let _t0 = rtcall axion_str_cmp s t  ; Δ{s t}
          let _t0 = rtcall axion_str_cmp s t  ; Δ{s}
          let _t0 = rtcall axion_str_cmp s t  ; Δ{t}
          let _t0 = rtcall axion_str_cmp s t  ; Δ{}
          let _t1 = == _t0 0  ; Δ{s t}
          let _t1 = == _t0 0  ; Δ{s}
          let _t1 = == _t0 0  ; Δ{t}
          let _t1 = == _t0 0  ; Δ{}
          let _t10 = + p 1  ; Δ{_t9}
          let _t10 = + p 1  ; Δ{_t9}
          let _t10 = con P "a" 1  ; Δ{} · makes P
          let _t11 = - d 1  ; Δ{_t9}
          let _t11 = - d 1  ; Δ{_t9}
          let _t11 = call fill$arr$P$own1 2 _t10  ; Δ{_t10} · moves{_t10} · makes Array$P
          let _t12 = con P "b" 2  ; Δ{_t11} · makes P
          let _t13 = call axion_arrop_set$P _t11 1 _t12  ; Δ{_t11 _t12} · moves{_t11} · makes Array$P
          let _t14 = call axion_arrop_get$P c 0  ; Δ{c} · makes P
          let _t15 = call showP$own0 _t14  ; Δ{_t14} · moves{_t14} · makes String
          let _t16 = putStrLn _t15  ; Δ{_t15}
          let _t8 = - d 1  ; Δ{}
          let _t8 = - d 1  ; Δ{}
          let _t9 = call sortArrIntro$arr$P a2 lo p _t8  ; Δ{} · makes Array$P
          let _t9 = call sortArrIntro$arr$String a2 lo p _t8  ; Δ{} · makes Array$String
          let c = call swapEnds$arr$P _t13  ; Δ{_t13} · moves{_t13} · makes Array$P
          ret call sortArrIntro$arr$P _t9 _t10 hi _t11  ; Δ{_t9} · moves{_t9} · makes Array$P
          ret call sortArrIntro$arr$String _t9 _t10 hi _t11  ; Δ{_t9} · moves{_t9} · makes Array$String
          ret case _t16 of
          ret if _t1 then
          ret if _t1 then
          ret if _t1 then
          ret if _t1 then
        (a2, p) ->
        (a2, p) ->
        P t m ->
        P t m ->
        P t m ->
        P t m ->
        _ ->
        ret + c 1  ; Δ{}
        ret + c 1  ; Δ{}
        ret c  ; Δ{}
        ret c  ; Δ{}
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t6 : String
      drop _t8 : String
      drop _t8 : String
      drop b : Array$String
      drop p
      drop s : String
      drop x
      drop x
      drop xs
      drop xs
      else
      else
      let _d1000000 = rtcall axion_strcat s _t1  ; Δ{_t1 s} · makes String
      let _d1000000 = rtcall axion_strcat s _t1  ; Δ{_t1} · makes String
      let _t0 = call showP y  ; Δ{} · makes String
      let _t0 = call showP$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = showInt n  ; Δ{s} · makes String
      let _t0 = showInt n  ; Δ{} · makes String
      let _t1 = call map$$showP ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$showP$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = rtcall axion_strcat ":" _t0  ; Δ{_t0 s} · makes String
      let _t1 = rtcall axion_strcat ":" _t0  ; Δ{_t0} · makes String
      let _t15 = + lo i  ; Δ{}
      let _t15 = + lo i  ; Δ{}
      let _t16 = + lo c2  ; Δ{}
      let _t16 = + lo c2  ; Δ{}
      let _t17 = call sortArrSwap$arr$P a _t15 _t16  ; Δ{} · makes Array$P
      let _t17 = call sortArrSwap$arr$String a _t15 _t16  ; Δ{} · makes Array$String
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + lo c  ; Δ{}
      let _t4 = + lo c  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = call sortArrPivot$arr$P a lo hi  ; Δ{} · makes Array$P
      let _t4 = call sortArrPivot$arr$String a lo hi  ; Δ{} · makes Array$String
      let _t5 = + _t4 1  ; Δ{}
      let _t5 = + _t4 1  ; Δ{}
      let _t5 = + lo 1  ; Δ{_t4}
      let _t5 = + lo 1  ; Δ{_t4}
      let _t5 = - k 1  ; Δ{}
      let _t5 = - k 1  ; Δ{}
      let _t6 = - hi 1  ; Δ{_t4}
      let _t6 = - hi 1  ; Δ{_t4}
      let _t6 = call axion_arrop_get$P a _t5  ; Δ{} · makes P
      let _t6 = call axion_arrop_get$String a _t5  ; Δ{} · makes String
      let _t6 = call sortArrSwap$arr$P a _t5 k  ; Δ{} · makes Array$P
      let _t6 = call sortArrSwap$arr$String a _t5 k  ; Δ{} · makes Array$String
      let _t7 = + lo c  ; Δ{_t6}
      let _t7 = + lo c  ; Δ{_t6}
      let _t7 = - k 1  ; Δ{_t6}
      let _t7 = - k 1  ; Δ{_t6}
      let _t7 = call fill$arr$String 3 "x"  ; Δ{} · makes Array$String
      let _t7 = call sortArrPart$arr$P _t4 lo _t5 _t6  ; Δ{_t4} · moves{_t4} · makes tuple2$Array$P$Int
      let _t7 = call sortArrPart$arr$String _t4 lo _t5 _t6  ; Δ{_t4} · moves{_t4} · makes tuple2$Array$String$Int
      let _t8 = call axion_arrop_get$P a _t7  ; Δ{_t6} · makes P
      let _t8 = call axion_arrop_get$String a _t7  ; Δ{_t6} · makes String
      let _t8 = call axion_arrop_get$String b 0  ; Δ{b} · makes String
      let _t9 = call le$P$own0_1 _t6 _t8  ; Δ{_t6 _t8} · moves{_t6 _t8}
      let _t9 = call le$String _t6 _t8  ; Δ{_t6 _t8}
      let _t9 = putStrLn _t8  ; Δ{_t8}
      let b = call swapEnds$arr$String _t7  ; Δ{_t7} · moves{_t7} · makes Array$String
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret a  ; Δ{}
      ret c  ; Δ{}
      ret c  ; Δ{}
      ret call sortArrDown$arr$P a lo _t4 i  ; Δ{}
      ret call sortArrDown$arr$String a lo _t4 i  ; Δ{}
      ret call sortArrHeap$arr$P a lo hi  ; Δ{} · makes Array$P
      ret call sortArrHeap$arr$String a lo hi  ; Δ{} · makes Array$String
      ret call sortArrSift$arr$P _t17 lo c2 n  ; Δ{_t17} · moves{_t17} · makes Array$P
      ret call sortArrSift$arr$String _t17 lo c2 n  ; Δ{_t17} · moves{_t17} · makes Array$String
      ret call sortArrSink$arr$P _t6 lo _t7  ; Δ{_t6} · moves{_t6} · makes Array$P
      ret call sortArrSink$arr$String _t6 lo _t7  ; Δ{_t6} · moves{_t6} · makes Array$String
      ret call sortArrUp$arr$P a lo _t4 j  ; Δ{}
      ret call sortArrUp$arr$String a lo _t4 j  ; Δ{}
      ret case _t7 of
      ret case _t7 of
      ret case _t9 of
      ret case y of
      ret case y of
      ret case y of
      ret case y of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret i  ; Δ{}
      ret i  ; Δ{}
      ret if _t9 then
      ret if _t9 then
      ret j  ; Δ{}
      ret j  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    P s n ->
    P s n ->
    P s n ->
    P s n ->
    P s n ->
    P s n ->
    _ ->
    drop _t1 : String
    drop _t1 : String
    drop _t11 : String
    drop _t13 : String
    drop _t2 : String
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
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo n  ; Δ{}
    let _t1 = + lo n  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = - k 1  ; Δ{}
    let _t1 = call axion_arrop_get$P a j  ; Δ{} · makes P
    let _t1 = call axion_arrop_get$P a lo  ; Δ{} · makes P
    let _t1 = call axion_arrop_get$String a j  ; Δ{} · makes String
    let _t1 = call axion_arrop_get$String a lo  ; Δ{} · makes String
    let _t1 = call sortArrSift$arr$P a lo i n  ; Δ{} · makes Array$P
    let _t1 = call sortArrSift$arr$String a lo i n  ; Δ{} · makes Array$String
    let _t1 = call sortArrSink$arr$P a lo k  ; Δ{} · makes Array$P
    let _t1 = call sortArrSink$arr$String a lo k  ; Δ{} · makes Array$String
    let _t1 = call sortArrSwap$arr$P a lo j2  ; Δ{} · makes Array$P
    let _t1 = call sortArrSwap$arr$String a lo j2  ; Δ{} · makes Array$String
    let _t1 = div n 2  ; Δ{}
    let _t10 = + lo c2  ; Δ{}
    let _t10 = + lo c2  ; Δ{}
    let _t11 = call axion_arrop_get$P a _t10  ; Δ{} · makes P
    let _t11 = call axion_arrop_get$String a _t10  ; Δ{} · makes String
    let _t12 = + lo i  ; Δ{_t11}
    let _t12 = + lo i  ; Δ{_t11}
    let _t13 = call axion_arrop_get$P a _t12  ; Δ{_t11} · makes P
    let _t13 = call axion_arrop_get$String a _t12  ; Δ{_t11} · makes String
    let _t14 = call le$P$own0_1 _t11 _t13  ; Δ{_t11 _t13} · moves{_t11 _t13}
    let _t14 = call le$String _t11 _t13  ; Δ{_t11 _t13}
    let _t2 = + c 1  ; Δ{}
    let _t2 = + c 1  ; Δ{}
    let _t2 = + d 1  ; Δ{}
    let _t2 = + k 1  ; Δ{_t1}
    let _t2 = + k 1  ; Δ{_t1}
    let _t2 = + lo 1  ; Δ{}
    let _t2 = + lo 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - _t1 1  ; Δ{}
    let _t2 = - i 1  ; Δ{_t1}
    let _t2 = - i 1  ; Δ{_t1}
    let _t2 = call axion_arrop_get$P a _t1  ; Δ{} · makes P
    let _t2 = call axion_arrop_get$P a i  ; Δ{_t1} · makes P
    let _t2 = call axion_arrop_get$P a i  ; Δ{} · makes P
    let _t2 = call axion_arrop_get$P a lo  ; Δ{_t1} · makes P
    let _t2 = call axion_arrop_get$String a _t1  ; Δ{} · makes String
    let _t2 = call axion_arrop_get$String a i  ; Δ{_t1} · makes String
    let _t2 = call axion_arrop_get$String a i  ; Δ{} · makes String
    let _t2 = call axion_arrop_get$String a lo  ; Δ{_t1} · makes String
    let _t2 = call sortArrSwap$arr$P a i2 j2  ; Δ{} · makes Array$P
    let _t2 = call sortArrSwap$arr$String a i2 j2  ; Δ{} · makes Array$String
    let _t2 = rtcall axion_str_cmp x y  ; Δ{}
    let _t3 = + i 1  ; Δ{_t2}
    let _t3 = + i 1  ; Δ{_t2}
    let _t3 = + i2 1  ; Δ{_t2}
    let _t3 = + i2 1  ; Δ{_t2}
    let _t3 = < _t2 n  ; Δ{}
    let _t3 = < _t2 n  ; Δ{}
    let _t3 = == d 0  ; Δ{}
    let _t3 = == d 0  ; Δ{}
    let _t3 = call axion_arrop_get$P a k  ; Δ{_t2} · makes P
    let _t3 = call axion_arrop_get$String a k  ; Δ{_t2} · makes String
    let _t3 = call le$P$own0_1 _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2}
    let _t3 = call le$P$own0_1 _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2}
    let _t3 = call le$String _t1 _t2  ; Δ{_t1 _t2}
    let _t3 = call le$String _t1 _t2  ; Δ{_t1 _t2}
    let _t3 = call sortArrSwap$arr$P a lo _t2  ; Δ{} · makes Array$P
    let _t3 = call sortArrSwap$arr$String a lo _t2  ; Δ{} · makes Array$String
    let _t4 = - j2 1  ; Δ{_t2}
    let _t4 = - j2 1  ; Δ{_t2}
    let _t4 = - n 1  ; Δ{_t3}
    let _t4 = - n 1  ; Δ{_t3}
    let _t4 = call le$P$own0_1 _t2 _t3  ; Δ{_t2 _t3} · moves{_t2 _t3}
    let _t4 = call le$String _t2 _t3  ; Δ{_t2 _t3}
    let _t4 = call pList a _t3  ; Δ{_t2} · makes List$P
    let _t4 = call toL a _t3  ; Δ{_t2} · makes List$String
    let _t5 = call sortArrSift$arr$P _t3 lo 0 _t4  ; Δ{_t3} · moves{_t3} · makes Array$P
    let _t5 = call sortArrSift$arr$String _t3 lo 0 _t4  ; Δ{_t3} · moves{_t3} · makes Array$String
    let _t6 = - n 1  ; Δ{_t5}
    let _t6 = - n 1  ; Δ{_t5}
    let c2 = if _t3 then
    let c2 = if _t3 then
    ret * 2 d  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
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
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret a  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call sortArrDepth _t1 _t2  ; Δ{}
    ret call sortArrHeapOut$arr$P _t5 lo _t6  ; Δ{_t5} · moves{_t5} · makes Array$P
    ret call sortArrHeapOut$arr$String _t5 lo _t6  ; Δ{_t5} · moves{_t5} · makes Array$String
    ret call sortArrHeapify$arr$P _t1 lo n _t2  ; Δ{_t1} · moves{_t1} · makes Array$P
    ret call sortArrHeapify$arr$String _t1 lo n _t2  ; Δ{_t1} · moves{_t1} · makes Array$String
    ret call sortArrIns$arr$P _t1 lo _t2 hi  ; Δ{_t1} · moves{_t1} · makes Array$P
    ret call sortArrIns$arr$P a lo _t2 hi  ; Δ{} · makes Array$P
    ret call sortArrIns$arr$String _t1 lo _t2 hi  ; Δ{_t1} · moves{_t1} · makes Array$String
    ret call sortArrIns$arr$String a lo _t2 hi  ; Δ{} · makes Array$String
    ret call sortArrPart$arr$P _t2 lo _t3 _t4  ; Δ{_t2} · moves{_t2} · makes tuple2$Array$P$Int
    ret call sortArrPart$arr$String _t2 lo _t3 _t4  ; Δ{_t2} · moves{_t2} · makes tuple2$Array$String$Int
    ret call sortArrSwap$arr$P a i j  ; Δ{} · makes Array$P
    ret call sortArrSwap$arr$String a i j  ; Δ{} · makes Array$String
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$P
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$String
    ret con Nil  ; Δ{} · makes List$P
    ret con Nil  ; Δ{} · makes List$String
    ret i  ; Δ{}
    ret i  ; Δ{}
    ret if _t14 then
    ret if _t14 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t4 then
    ret if _t4 then
    ret j  ; Δ{}
    ret j  ; Δ{}
    ret tuple _t1 j2  ; Δ{_t1} · moves{_t1} · makes heap
    ret tuple _t1 j2  ; Δ{_t1} · moves{_t1} · makes heap
  ; Δ{_t7}
  ; Δ{_t7}
  ; Δ{s t}
  ; Δ{s}
  ; Δ{s}
  ; Δ{s}
  ; Δ{t}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Array$P
  drop _t0 : String
  drop _t1 : String
  drop _t3 : Array$String
  drop _t4 : List$String
  drop _t5 : String
  drop x : P
  drop x : P
  drop x : P
  drop x : String
  drop x : String
  drop y : P
  drop y : P
  drop y : String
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
  let _d1000000 = call axion_arrop_new$P n x  ; Δ{} · makes Array$P
  let _d1000000 = call axion_arrop_set$P _t1 _t2 x  ; Δ{_t1 x} · moves{_t1} · makes Array$P
  let _d1000000 = call axion_arrop_set$P a1 j x  ; Δ{a1 x} · moves{a1} · makes Array$P
  let _d1000000 = call axion_arrop_set$String _t1 _t2 x  ; Δ{_t1 x} · moves{_t1} · makes Array$String
  let _d1000000 = call axion_arrop_set$String a1 j x  ; Δ{a1 x} · moves{a1} · makes Array$String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _i = - _n 1  ; Δ{}
  let _i = - _n 1  ; Δ{}
  let _n = rtcall axion_array_len _p  ; Δ{}
  let _n = rtcall axion_array_len _p  ; Δ{}
  let _t0 = * 2 i  ; Δ{}
  let _t0 = * 2 i  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - hi lo  ; Δ{}
  let _t0 = - n 1  ; Δ{x}
  let _t0 = - n 1  ; Δ{x}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < i 0  ; Δ{}
  let _t0 = < n 2  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call <=$Int i j  ; Δ{}
  let _t0 = call <=$Int i j  ; Δ{}
  let _t0 = call <=$Int k lo  ; Δ{}
  let _t0 = call <=$Int k lo  ; Δ{}
  let _t0 = call <=$Int n 1  ; Δ{}
  let _t0 = call <=$Int n 1  ; Δ{}
  let _t0 = call >=$Int i2 j2  ; Δ{}
  let _t0 = call >=$Int i2 j2  ; Δ{}
  let _t0 = call >=$Int j i  ; Δ{}
  let _t0 = call >=$Int j i  ; Δ{}
  let _t0 = call >=$Int k hi  ; Δ{}
  let _t0 = call >=$Int k hi  ; Δ{}
  let _t0 = call axion_arrop_get$P a i  ; Δ{} · makes P
  let _t0 = call axion_arrop_get$String a i  ; Δ{} · makes String
  let _t0 = call axion_arrop_new$String 3 ""  ; Δ{} · makes Array$String
  let _t0 = call sortArrDepth n 0  ; Δ{}
  let _t0 = call sortArrDepth n 0  ; Δ{}
  let _t0 = call sortArray$arr$P a  ; Δ{} · makes Array$P
  let _t0 = rtcall axion_array_len a  ; Δ{}
  let _t0 = rtcall axion_array_len a  ; Δ{}
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = - hi lo  ; Δ{}
  let _t1 = - hi lo  ; Δ{}
  let _t1 = < _t0 0  ; Δ{}
  let _t1 = call <=$Int _t0 16  ; Δ{}
  let _t1 = call <=$Int _t0 16  ; Δ{}
  let _t1 = call >=$Int c n  ; Δ{}
  let _t1 = call >=$Int c n  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call axion_arrop_get$P a j  ; Δ{_t0} · makes P
  let _t1 = call axion_arrop_get$String a j  ; Δ{_t0} · makes String
  let _t1 = call axion_arrop_set$P a 0 y  ; Δ{x y} · makes Array$P
  let _t1 = call axion_arrop_set$String _t0 0 "pear"  ; Δ{_t0} · moves{_t0} · makes Array$String
  let _t1 = call axion_arrop_set$String a 0 y  ; Δ{x y} · makes Array$String
  let _t1 = call pList _t0 0  ; Δ{_t0} · makes List$P
  let _t1 = div _t0 2  ; Δ{}
  let _t1 = div _t0 2  ; Δ{}
  let _t2 = - hi 1  ; Δ{a1}
  let _t2 = - hi 1  ; Δ{a1}
  let _t2 = - n 1  ; Δ{_t1 x}
  let _t2 = - n 1  ; Δ{_t1 x}
  let _t2 = call axion_arrop_set$String _t1 1 "apple"  ; Δ{_t1} · moves{_t1} · makes Array$String
  let _t2 = call le$P$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  let _t2 = call le$String _t0 _t1  ; Δ{_t0 _t1}
  let _t2 = div _t1 2  ; Δ{}
  let _t2 = div _t1 2  ; Δ{}
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = - _t2 1  ; Δ{}
  let _t3 = call sortArray$arr$String a  ; Δ{a} · moves{a} · makes Array$String
  let _t4 = call sortArrHeapify$arr$P a lo _t0 _t3  ; Δ{} · makes Array$P
  let _t4 = call sortArrHeapify$arr$String a lo _t0 _t3  ; Δ{} · makes Array$String
  let _t4 = call toL _t3 0  ; Δ{_t3} · makes List$String
  let _t5 = - hi lo  ; Δ{_t4}
  let _t5 = - hi lo  ; Δ{_t4}
  let _t5 = rtcall axion_str_join " " _t4  ; Δ{_t4} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5}
  let a = call axion_arrop_set$String _t2 2 "fig"  ; Δ{_t2} · moves{_t2} · makes Array$String
  let a1 = call axion_arrop_set$P a i y  ; Δ{x y} · makes Array$P
  let a1 = call axion_arrop_set$String a i y  ; Δ{x y} · makes Array$String
  let a1 = call sortArrOrder$arr$P a lo m  ; Δ{} · makes Array$P
  let a1 = call sortArrOrder$arr$String a lo m  ; Δ{} · makes Array$String
  let a2 = call sortArrOrder$arr$P a1 m _t2  ; Δ{a1} · moves{a1} · makes Array$P
  let a2 = call sortArrOrder$arr$String a1 m _t2  ; Δ{a1} · moves{a1} · makes Array$String
  let a3 = call sortArrOrder$arr$P a2 lo m  ; Δ{a2} · moves{a2} · makes Array$P
  let a3 = call sortArrOrder$arr$String a2 lo m  ; Δ{a2} · moves{a2} · makes Array$String
  let c = + _t0 1  ; Δ{}
  let c = + _t0 1  ; Δ{}
  let i2 = call sortArrUp$arr$P a lo i j  ; Δ{}
  let i2 = call sortArrUp$arr$String a lo i j  ; Δ{}
  let j2 = call sortArrDown$arr$P a lo j i2  ; Δ{}
  let j2 = call sortArrDown$arr$String a lo j i2  ; Δ{}
  let m = + lo _t1  ; Δ{}
  let m = + lo _t1  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let n = rtcall axion_array_len a  ; Δ{}
  let x = call axion_arrop_get$P a 0  ; Δ{} · makes P
  let x = call axion_arrop_get$P a i  ; Δ{} · makes P
  let x = call axion_arrop_get$String a 0  ; Δ{} · makes String
  let x = call axion_arrop_get$String a i  ; Δ{} · makes String
  let y = call axion_arrop_get$P a _t0  ; Δ{x} · makes P
  let y = call axion_arrop_get$P a j  ; Δ{x} · makes P
  let y = call axion_arrop_get$String a _t0  ; Δ{x} · makes String
  let y = call axion_arrop_get$String a j  ; Δ{x} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_arrop_dropfrom$P _p _i  ; Δ{}
  ret call axion_arrop_dropfrom$String _p _i  ; Δ{}
  ret call axion_arrop_new$P n x  ; Δ{} · makes Array$P
  ret call axion_arrop_new$String n x  ; Δ{} · makes Array$String
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call le$String x y  ; Δ{}
  ret call map$$showP$own0 _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  ret call sortArrHeapOut$arr$P _t4 lo _t5  ; Δ{_t4} · moves{_t4} · makes Array$P
  ret call sortArrHeapOut$arr$String _t4 lo _t5  ; Δ{_t4} · moves{_t4} · makes Array$String
  ret call sortArrIntro$arr$P a 0 n _t0  ; Δ{} · makes Array$P
  ret call sortArrIntro$arr$String a 0 n _t0  ; Δ{} · makes Array$String
  ret call sortArrSwap$arr$P a3 lo m  ; Δ{a3} · moves{a3} · makes Array$P
  ret call sortArrSwap$arr$String a3 lo m  ; Δ{a3} · moves{a3} · makes Array$String
  ret case _t6 of
  ret case p of
  ret case p of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case xs of
  ret case xs of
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
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret newArray n x  ; Δ{} · makes Array
  ret rtcall axion_array_free _p  ; Δ{}
<=$Int x y  =
<=$String x y  =
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_Array$P _p  =
axion_drop_Array$String _p  =
axion_drop_List _p  =
axion_drop_List$P _p  =
axion_drop_List$String _p  =
axion_drop_P _p  =
axion_drop_tuple2$Array$P$Int _p  =
axion_drop_tuple2$Array$String$Int _p  =
fill n x  =
fill$arr$P n x  =
fill$arr$P$own1 n x  =
fill$arr$String n x  =
le$Int x y  =
le$P x y  =
le$P$own0 x y  =
le$P$own0_1 x y  =
le$P$own1 x y  =
le$String x y  =
main  =
map$$showP xs  =
map$$showP$own0 xs  =
pList a i  =
showP p  =
showP$own0 p  =
sortArrDepth n d  =
sortArrDown$arr$P a lo j i  =
sortArrDown$arr$String a lo j i  =
sortArrHeap$arr$P a lo hi  =
sortArrHeap$arr$String a lo hi  =
sortArrHeapOut$arr$P a lo n  =
sortArrHeapOut$arr$String a lo n  =
sortArrHeapify$arr$P a lo n i  =
sortArrHeapify$arr$String a lo n i  =
sortArrIns$arr$P a lo k hi  =
sortArrIns$arr$String a lo k hi  =
sortArrIntro$arr$P a lo hi d  =
sortArrIntro$arr$String a lo hi d  =
sortArrOrder$arr$P a i j  =
sortArrOrder$arr$String a i j  =
sortArrPart$arr$P a lo i j  =
sortArrPart$arr$String a lo i j  =
sortArrPivot$arr$P a lo hi  =
sortArrPivot$arr$String a lo hi  =
sortArrSift$arr$P a lo i n  =
sortArrSift$arr$String a lo i n  =
sortArrSink$arr$P a lo k  =
sortArrSink$arr$String a lo k  =
sortArrSwap$arr$P a i j  =
sortArrSwap$arr$String a i j  =
sortArrUp$arr$P a lo i j  =
sortArrUp$arr$String a lo i j  =
sortArray$arr$P a  =
sortArray$arr$String a  =
sortedPs a  =
swapEnds$arr$P a  =
swapEnds$arr$String a  =
toL a i  =

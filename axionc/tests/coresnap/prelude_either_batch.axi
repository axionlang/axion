





















































                                                          drop _t65 : String
                                                          let _d1000000 = putStrLn _t65  ; Δ{_t65}
                                                          let _t57 = con Nil  ; Δ{} · makes List$String
                                                          let _t58 = con Cons "c" _t57  ; Δ{_t57} · moves{_t57} · makes List$String
                                                          let _t59 = con Cons "b" _t58  ; Δ{_t58} · moves{_t58} · makes List$String
                                                          let _t60 = con Nil  ; Δ{_t59} · makes List$String
                                                          let _t61 = con Cons "c" _t60  ; Δ{_t59 _t60} · moves{_t60} · makes List$String
                                                          let _t62 = con Cons "b" _t61  ; Δ{_t59 _t61} · moves{_t61} · makes List$String
                                                          let _t63 = con Cons "a" _t62  ; Δ{_t59 _t62} · moves{_t62} · makes List$String
                                                          let _t64 = call isSuffixOf$String _t59 _t63  ; Δ{_t59 _t63} · moves{_t59 _t63}
                                                          let _t65 = call show$Bool _t64  ; Δ{} · makes String
                                                          ret _d1000000  ; Δ{}
                                                        _ ->
                                                      drop _t55 : String
                                                      let _t49 = con Nil  ; Δ{} · makes List$String
                                                      let _t50 = con Cons "a" _t49  ; Δ{_t49} · moves{_t49} · makes List$String
                                                      let _t51 = con Nil  ; Δ{_t50} · makes List$String
                                                      let _t52 = con Cons "b" _t51  ; Δ{_t50 _t51} · moves{_t51} · makes List$String
                                                      let _t53 = con Cons "a" _t52  ; Δ{_t50 _t52} · moves{_t52} · makes List$String
                                                      let _t54 = call isPrefixOf$String$own0_1 _t50 _t53  ; Δ{_t50 _t53} · moves{_t50 _t53}
                                                      let _t55 = call show$Bool _t54  ; Δ{} · makes String
                                                      let _t56 = putStrLn _t55  ; Δ{_t55}
                                                      ret case _t56 of
                                                    _ ->
                                                  drop _t47 : String
                                                  let _t45 = tuple 1 2  ; Δ{} · makes heap
                                                  let _t46 = call swap$Int$Int _t45  ; Δ{_t45} · moves{_t45} · makes tuple2$Int$Int
                                                  let _t47 = call show$(Int,Int)$own0 _t46  ; Δ{_t46} · moves{_t46} · makes String
                                                  let _t48 = putStrLn _t47  ; Δ{_t47}
                                                  ret case _t48 of
                                                _ ->
                                              drop _t43 : String
                                              let _t42 = call compare$Int 9 5  ; Δ{}
                                              let _t43 = call show$Ordering _t42  ; Δ{} · makes String
                                              let _t44 = putStrLn _t43  ; Δ{_t43}
                                              ret case _t44 of
                                            _ ->
                                          drop _t40 : String
                                          let _t39 = call compare$Int 3 5  ; Δ{}
                                          let _t40 = call show$Ordering _t39  ; Δ{} · makes String
                                          let _t41 = putStrLn _t40  ; Δ{_t40}
                                          ret case _t41 of
                                        _ ->
                                      drop _t35 : Either$Int$Int
                                      drop _t37 : String
                                      let _t35 = call l7  ; Δ{} · makes Either$Int$Int
                                      let _t36 = call mapRight$$hoflam14 _t35  ; Δ{_t35} · makes Either$Int$Int
                                      let _t37 = call show$Either$Int$Int$own0 _t36  ; Δ{_t36} · moves{_t36} · makes String
                                      let _t38 = putStrLn _t37  ; Δ{_t37}
                                      ret case _t38 of
                                    _ ->
                                  drop _t31 : Either$Int$Int
                                  drop _t33 : String
                                  let _t31 = call r8  ; Δ{} · makes Either$Int$Int
                                  let _t32 = call mapRight$$hoflam12 _t31  ; Δ{_t31} · makes Either$Int$Int
                                  let _t33 = call show$Either$Int$Int$own0 _t32  ; Δ{_t32} · moves{_t32} · makes String
                                  let _t34 = putStrLn _t33  ; Δ{_t33}
                                  ret case _t34 of
                                _ ->
                              drop _t27 : Either$Int$Int
                              drop _t29 : String
                              let _t27 = call l7  ; Δ{} · makes Either$Int$Int
                              let _t28 = call mapLeft$$hoflam10 _t27  ; Δ{_t27} · makes Either$Int$Int
                              let _t29 = call show$Either$Int$Int$own0 _t28  ; Δ{_t28} · moves{_t28} · makes String
                              let _t30 = putStrLn _t29  ; Δ{_t29}
                              ret case _t30 of
                            _ ->
                          drop _t25 : String
                          let _t23 = call es  ; Δ{} · makes List$Either$Int$Int
                          let _t24 = call partitionEithers$Int$Int _t23  ; Δ{_t23} · moves{_t23} · makes tuple2$List$Int$List$Int
                          let _t25 = call show$(List$Int,List$Int)$own0 _t24  ; Δ{_t24} · moves{_t24} · makes String
                          let _t26 = putStrLn _t25  ; Δ{_t25}
                          ret case _t26 of
                        _ ->
                      drop _t19 : List$Either$Int$Int
                      drop _t21 : String
                      let _t19 = call es  ; Δ{} · makes List$Either$Int$Int
                      let _t20 = call rights$Int _t19  ; Δ{_t19} · makes List$Int
                      let _t21 = call show$List$Int$own0 _t20  ; Δ{_t20} · moves{_t20} · makes String
                      let _t22 = putStrLn _t21  ; Δ{_t21}
                      ret case _t22 of
                    _ ->
                  drop _t15 : List$Either$Int$Int
                  drop _t17 : String
                  let _t15 = call es  ; Δ{} · makes List$Either$Int$Int
                  let _t16 = call lefts$Int _t15  ; Δ{_t15} · makes List$Int
                  let _t17 = call show$List$Int$own0 _t16  ; Δ{_t16} · moves{_t16} · makes String
                  let _t18 = putStrLn _t17  ; Δ{_t17}
                  ret case _t18 of
                _ ->
              drop _t12 : Either$String$Int
              drop _t13 : String
              let _t12 = call ls  ; Δ{} · makes Either$String$Int
              let _t13 = call fromLeft$String "z" _t12  ; Δ{_t12} · makes String
              let _t14 = putStrLn _t13  ; Δ{_t13}
              ret case _t14 of
            _ ->
            drop xt : List$String
            drop xt : List$String
            drop yt : List$String
            drop yt : List$String
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret 0  ; Δ{}
            ret call isPrefixOf$String xt yt  ; Δ{}
            ret call isPrefixOf$String$own0 xt yt  ; Δ{xt} · moves{xt}
            ret call isPrefixOf$String$own0_1 xt yt  ; Δ{xt yt} · moves{xt yt}
            ret call isPrefixOf$String$own1 xt yt  ; Δ{yt} · moves{yt}
          drop _t10 : String
          drop _t8 : Either$Int$Int
          drop e
          drop e
          drop x : String
          drop x : String
          drop x : String
          drop x : String
          drop xt : List$String
          drop xt : List$String
          drop y : String
          drop y : String
          drop ys
          drop ys
          drop ys : List$String
          drop ys : List$String
          else
          else
          else
          else
          let _t0 = call eq$String x y  ; Δ{x xt y yt}
          let _t0 = call eq$String x y  ; Δ{x xt}
          let _t0 = call eq$String x y  ; Δ{y yt}
          let _t0 = call eq$String x y  ; Δ{}
          let _t0 = call lefts$Int es  ; Δ{} · makes List$Int
          let _t0 = call rights$Int es  ; Δ{} · makes List$Int
          let _t0 = con Cons x ls  ; Δ{p x} · moves{x} · makes List$Int
          let _t1 = con Cons y rs  ; Δ{p y} · moves{y} · makes List$Int
          let _t10 = showInt _t9  ; Δ{} · makes String
          let _t11 = putStrLn _t10  ; Δ{_t10}
          let _t8 = call r8  ; Δ{} · makes Either$Int$Int
          let _t9 = call fromLeft$Int 99 _t8  ; Δ{_t8}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret 0  ; Δ{}
          ret call lefts$Int es  ; Δ{} · makes List$Int
          ret call rights$Int es  ; Δ{} · makes List$Int
          ret case _t11 of
          ret con Cons x _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
          ret con Cons y _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret tuple _t0 rs  ; Δ{_t0 p} · moves{_t0} · makes heap
          ret tuple ls _t1  ; Δ{_t1 p} · moves{_t1} · makes heap
        Cons y yt ->
        Cons y yt ->
        Cons y yt ->
        Cons y yt ->
        Left _ ->
        Left x ->
        Left x ->
        Nil ->
        Nil ->
        Nil ->
        Nil ->
        Right _ ->
        Right y ->
        Right y ->
        _ ->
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
      drop _t4 : Either$Int$Int
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t6 : String
      drop d : String
      drop p : tuple2$Int$Int
      drop p : tuple2$Int$Int
      drop p : tuple2$List$Int$List$Int skip{0 1}
      drop p : tuple2$List$Int$List$Int skip{0 1}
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
      drop xs : List$String
      drop xs : List$String
      drop ys : List$String
      drop ys : List$String
      let $fieldcopy0 = rtcall axion_strcat x ""  ; Δ{} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000001 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _d1000001 = rtcall axion_strcat _t2 _t3  ; Δ{_t2 _t3} · makes String
      let _t0 = call hoflam10 x  ; Δ{}
      let _t0 = call hoflam12 y  ; Δ{}
      let _t0 = call hoflam14 y  ; Δ{}
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int c0  ; Δ{} · makes String
      let _t0 = call show$List$Int$own0 c0  ; Δ{p} · makes String
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y} · makes List$String
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t0 = rtcall axion_strcat "Left" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Left" " "  ; Δ{} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$List$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$List$Int$own0 c1  ; Δ{_t0 p} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = con Nil  ; Δ{_t0} · makes List$Int
      let _t2 = call partitionEithers$Int$Int es  ; Δ{e es} · moves{es} · makes tuple2$List$Int$List$Int
      let _t2 = rtcall axion_strcat "Right" " "  ; Δ{a0$1} · makes String
      let _t2 = rtcall axion_strcat "Right" " "  ; Δ{} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t3 = call showArg$Int a0$1  ; Δ{_t2 a0$1} · moves{a0$1} · makes String
      let _t3 = call showArg$Int a0$1  ; Δ{_t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t4 = call r8  ; Δ{} · makes Either$Int$Int
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t5 = call fromRight$Int 0 _t4  ; Δ{_t4}
      let _t6 = showInt _t5  ; Δ{} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret "EQ"  ; Δ{}
      ret "GT"  ; Δ{}
      ret "LT"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret _d1000001  ; Δ{_d1000001} · moves{_d1000001}
      ret acc  ; Δ{}
      ret call consEither$Int$Int e _t2  ; Δ{_t2 e} · moves{_t2 e} · makes tuple2$List$Int$List$Int
      ret call reverseOnto$String ys _t0  ; Δ{_t0 ys} · moves{_t0 ys} · makes List$String
      ret case _t7 of
      ret case e of
      ret case e of
      ret case e of
      ret case ys of
      ret case ys of
      ret case ys of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con EQ  ; Δ{}
      ret con LT  ; Δ{}
      ret con Left _t0  ; Δ{}
      ret con Left x  ; Δ{}
      ret con Left x  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Right _t0  ; Δ{}
      ret con Right _t0  ; Δ{}
      ret con Right y  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret tuple _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes heap
      ret tuple b a  ; Δ{} · makes heap
      ret x  ; Δ{}
      ret y  ; Δ{}
    (a, b) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (ls, rs) ->
    Cons e es ->
    Cons e es ->
    Cons e es ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons x xt ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    EQ ->
    GT ->
    LT ->
    Left _ ->
    Left a0 ->
    Left a0 ->
    Left x ->
    Left x ->
    Left x ->
    Left x ->
    Left x ->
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
    Right _ ->
    Right _ ->
    Right a0$1 ->
    Right a0$1 ->
    Right y ->
    Right y ->
    Right y ->
    Right y ->
    _ ->
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = call axion_drop_Either$Int$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call le$Int y x  ; Δ{}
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
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Either$Int$Int _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret con GT  ; Δ{}
    ret if _t1 then
  ; Δ{p}
  ; Δ{x xt}
  ; Δ{x xt}
  ; Δ{xt yt}
  ; Δ{xt}
  ; Δ{yt}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Either$Int$Int
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t1 : String
  drop _t1 : String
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
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = == _tag 0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call l7  ; Δ{} · makes Either$Int$Int
  let _t0 = call le$Int x y  ; Δ{}
  let _t0 = call reverse$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Left 1  ; Δ{} · makes Either$Int$Int
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = rtcall axion_str_cmp x y  ; Δ{}
  let _t1 = call fromLeft$Int 0 _t0  ; Δ{_t0}
  let _t1 = call reverse$String ys  ; Δ{_t0} · makes List$String
  let _t1 = con Right 2  ; Δ{_t0} · makes Either$Int$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Left 3  ; Δ{_t0 _t1} · makes Either$Int$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t3 = con Right 4  ; Δ{_t0 _t1 _t2} · makes Either$Int$Int
  let _t3 = putStrLn _t2  ; Δ{_t2}
  let _t4 = con Nil  ; Δ{_t0 _t1 _t2 _t3} · makes List$Either$Int$Int
  let _t5 = con Cons _t3 _t4  ; Δ{_t0 _t1 _t2 _t3 _t4} · moves{_t3 _t4} · makes List$Either$Int$Int
  let _t6 = con Cons _t2 _t5  ; Δ{_t0 _t1 _t2 _t5} · moves{_t2 _t5} · makes List$Either$Int$Int
  let _t7 = con Cons _t1 _t6  ; Δ{_t0 _t1 _t6} · moves{_t1 _t6} · makes List$Either$Int$Int
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  let _tag = loadraw _p+0  ; Δ{}
  ret + x 100  ; Δ{}
  ret + x 100  ; Δ{}
  ret + x 100  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == _t0 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call isPrefixOf$String$own0_1 _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
  ret call reverseOnto$String xs _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  ret case _t3 of
  ret case e of
  ret case e of
  ret case e of
  ret case e of
  ret case e of
  ret case e of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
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
  ret con Cons _t0 _t7  ; Δ{_t0 _t7} · moves{_t0 _t7} · makes List$Either$Int$Int
  ret con Left "hi"  ; Δ{} · makes Either$String$Int
  ret con Left 7  ; Δ{} · makes Either$Int$Int
  ret con Right 8  ; Δ{} · makes Either$Int$Int
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_Either$Int _p  =
axion_drop_Either$Int$Int _p  =
axion_drop_Either$String _p  =
axion_drop_Either$String$Int _p  =
axion_drop_List _p  =
axion_drop_List$Either$Int$Int _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$List$Int$List$Int _p  =
compare$Int x y  =
consEither$Int$Int e p  =
eq$String x y  =
es  =
fromLeft$Int d e  =
fromLeft$String d e  =
fromRight$Int d e  =
hoflam10 x  =
hoflam12 x  =
hoflam14 x  =
isPrefixOf$String xs ys  =
isPrefixOf$String$own0 xs ys  =
isPrefixOf$String$own0_1 xs ys  =
isPrefixOf$String$own1 xs ys  =
isSuffixOf$String xs ys  =
l7  =
le$Int x y  =
lefts$Int xs  =
ls  =
main  =
mapLeft$$hoflam10 e  =
mapRight$$hoflam12 e  =
mapRight$$hoflam14 e  =
partitionEithers$Int$Int xs  =
r8  =
reverse$String xs  =
reverseOnto$String xs acc  =
rights$Int xs  =
show$(Int,Int) p  =
show$(Int,Int)$own0 p  =
show$(List$Int,List$Int) p  =
show$(List$Int,List$Int)$own0 p  =
show$Bool x  =
show$Either$Int$Int x  =
show$Either$Int$Int$own0 x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$Ordering x  =
showArg$Int x  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
swap$Int$Int p  =

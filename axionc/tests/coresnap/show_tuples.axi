






































                          drop _t30 : String
                          let _d1000000 = putStrLn _t30  ; Δ{_t30}
                          let _t27 = tuple 1 2  ; Δ{} · makes heap
                          let _t28 = tuple 3 4  ; Δ{_t27} · makes heap
                          let _t29 = tuple _t27 _t28  ; Δ{_t27 _t28} · moves{_t27 _t28} · makes heap
                          let _t30 = call show$((Int,Int),(Int,Int))$own0 _t29  ; Δ{_t29} · moves{_t29} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t25 : String
                      let _t23 = tuple 1 2  ; Δ{} · makes heap
                      let _t24 = con Just _t23  ; Δ{_t23} · moves{_t23} · makes Maybe$tuple2$Int$Int
                      let _t25 = call show$Maybe$(Int,Int)$own0 _t24  ; Δ{_t24} · moves{_t24} · makes String
                      let _t26 = putStrLn _t25  ; Δ{_t25}
                      ret case _t26 of
                    _ ->
                  drop _t21 : String
                  let _t16 = tuple 1 2  ; Δ{} · makes heap
                  let _t17 = tuple 3 4  ; Δ{_t16} · makes heap
                  let _t18 = con Nil  ; Δ{_t16 _t17} · makes List$tuple2$Int$Int
                  let _t19 = con Cons _t17 _t18  ; Δ{_t16 _t17 _t18} · moves{_t17 _t18} · makes List$tuple2$Int$Int
                  let _t20 = con Cons _t16 _t19  ; Δ{_t16 _t19} · moves{_t16 _t19} · makes List$tuple2$Int$Int
                  let _t21 = call show$List$(Int,Int)$own0 _t20  ; Δ{_t20} · moves{_t20} · makes String
                  let _t22 = putStrLn _t21  ; Δ{_t21}
                  ret case _t22 of
                _ ->
              drop _t14 : String
              let _t10 = con Nil  ; Δ{} · makes List$Int
              let _t11 = con Cons 3 _t10  ; Δ{_t10} · moves{_t10} · makes List$Int
              let _t12 = con Cons 2 _t11  ; Δ{_t11} · moves{_t11} · makes List$Int
              let _t13 = tuple 1 _t12  ; Δ{_t12} · moves{_t12} · makes heap
              let _t14 = call show$(Int,List$Int)$own0 _t13  ; Δ{_t13} · moves{_t13} · makes String
              let _t15 = putStrLn _t14  ; Δ{_t14}
              ret case _t15 of
            _ ->
          drop _t8 : String
          let _t6 = con Just 5  ; Δ{} · makes Maybe$Int
          let _t7 = tuple _t6 7  ; Δ{_t6} · moves{_t6} · makes heap
          let _t8 = call show$(Maybe$Int,Int)$own0 _t7  ; Δ{_t7} · moves{_t7} · makes String
          let _t9 = putStrLn _t8  ; Δ{_t8}
          ret case _t9 of
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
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
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
      drop _t3 : String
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
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t5 : String
      drop _t5 : String
      drop _t6 : String
      drop _t6 : String
      drop _t7 : String
      drop _t7 : String
      drop p : tuple2$Int$Int
      drop p : tuple2$Int$Int
      drop p : tuple2$Int$List$Int skip{1}
      drop p : tuple2$Maybe$Int$Int skip{0}
      drop p : tuple2$tuple2$Int$Int$tuple2$Int$Int skip{0 1}
      drop p : tuple3$Int$Int$Int
      drop x
      drop x
      drop x
      drop x
      drop xs
      drop xs
      drop xs
      drop xs
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t7  ; Δ{_t7} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t7  ; Δ{_t7} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = call show$(Int,Int) c0  ; Δ{} · makes String
      let _t0 = call show$(Int,Int) y  ; Δ{} · makes String
      let _t0 = call show$(Int,Int)$own0 c0  ; Δ{p} · makes String
      let _t0 = call show$(Int,Int)$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int c0  ; Δ{p} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$Maybe$Int c0  ; Δ{} · makes String
      let _t0 = call show$Maybe$Int$own0 c0  ; Δ{p} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = call show$(Int,Int) c1  ; Δ{_t0} · makes String
      let _t1 = call show$(Int,Int)$own0 c1  ; Δ{_t0 p} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0 p} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$List$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$List$Int$own0 c1  ; Δ{_t0 p} · makes String
      let _t1 = call showArg$(Int,Int) a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$(Int,Int)$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showListItems$(Int,Int) ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$(Int,Int)$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t2 = call show$Int c2  ; Δ{_t0 _t1} · makes String
      let _t2 = call show$Int c2  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t3 = rtcall axion_strcat _t2 ")"  ; Δ{_t0 _t1 _t2} · makes String
      let _t3 = rtcall axion_strcat _t2 ")"  ; Δ{_t0 _t1 _t2} · makes String
      let _t3 = tuple 1 2 3  ; Δ{} · makes heap
      let _t4 = call show$(Int,Int,Int)$own0 _t3  ; Δ{_t3} · moves{_t3} · makes String
      let _t4 = rtcall axion_strcat ", " _t3  ; Δ{_t0 _t1 _t3} · makes String
      let _t4 = rtcall axion_strcat ", " _t3  ; Δ{_t0 _t1 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t0 _t1 _t4} · makes String
      let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t0 _t1 _t4} · makes String
      let _t6 = rtcall axion_strcat ", " _t5  ; Δ{_t0 _t5} · makes String
      let _t6 = rtcall axion_strcat ", " _t5  ; Δ{_t0 _t5} · makes String
      let _t7 = rtcall axion_strcat _t0 _t6  ; Δ{_t0 _t6} · makes String
      let _t7 = rtcall axion_strcat _t0 _t6  ; Δ{_t0 _t6} · makes String
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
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
      ret case _t5 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1) ->
    (c0, c1, c2) ->
    (c0, c1, c2) ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Just a0 ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$Int$Int _dd1  ; Δ{}
    ret call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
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
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_Maybe$Int _dd0  ; Δ{}
  let _dd1 = call axion_drop_tuple2$Int$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_tuple2$Int$Int _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$(Int,Int) xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$(Int,Int)$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = tuple 1 2  ; Δ{} · makes heap
  let _t1 = call show$(Int,Int)$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t2 of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case p of
  ret case x of
  ret case x of
  ret case x of
  ret case x of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$Int$Int _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$tuple2$Int$Int _p  =
axion_drop_tuple2$Int$Int _p  =
axion_drop_tuple2$Int$List$Int _p  =
axion_drop_tuple2$Maybe$Int$Int _p  =
axion_drop_tuple2$tuple2$Int$Int$tuple2$Int$Int _p  =
axion_drop_tuple3$Int$Int$Int _p  =
main  =
show$((Int,Int),(Int,Int)) p  =
show$((Int,Int),(Int,Int))$own0 p  =
show$(Int,Int) p  =
show$(Int,Int)$own0 p  =
show$(Int,Int,Int) p  =
show$(Int,Int,Int)$own0 p  =
show$(Int,List$Int) p  =
show$(Int,List$Int)$own0 p  =
show$(Maybe$Int,Int) p  =
show$(Maybe$Int,Int)$own0 p  =
show$Int x  =
show$List$(Int,Int) xs  =
show$List$(Int,Int)$own0 xs  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$Maybe$(Int,Int) x  =
show$Maybe$(Int,Int)$own0 x  =
show$Maybe$Int x  =
show$Maybe$Int$own0 x  =
showArg$(Int,Int) p  =
showArg$(Int,Int)$own0 p  =
showArg$Int x  =
showListItems$(Int,Int) xs  =
showListItems$(Int,Int)$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =

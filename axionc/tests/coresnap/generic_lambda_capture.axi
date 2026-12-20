
















































































                      drop _t47 : String
                      let _d1000000 = putStrLn _t47  ; Δ{_t47}
                      let _t41 = con Nil  ; Δ{} · makes List$String
                      let _t42 = con Cons "t" _t41  ; Δ{_t41} · moves{_t41} · makes List$String
                      let _t43 = con Nil  ; Δ{_t42} · makes List$String
                      let _t44 = con Cons "b" _t43  ; Δ{_t42 _t43} · moves{_t43} · makes List$String
                      let _t45 = con Cons "a" _t44  ; Δ{_t42 _t44} · moves{_t44} · makes List$String
                      let _t46 = call tagAll$String$own0_1 _t42 _t45  ; Δ{_t42 _t45} · moves{_t42 _t45} · makes List$List$String
                      let _t47 = call show$List$List$String$own0 _t46  ; Δ{_t46} · moves{_t46} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t32 : String
                  drop _t39 : String
                  let _t32 = rtcall axion_strcat "k" ""  ; Δ{} · makes String
                  let _t33 = con Nil  ; Δ{_t32} · makes List$Int
                  let _t34 = con Cons 3 _t33  ; Δ{_t32 _t33} · moves{_t33} · makes List$Int
                  let _t35 = con Nil  ; Δ{_t32 _t34} · makes List$Int
                  let _t36 = con Cons 0 _t35  ; Δ{_t32 _t34 _t35} · moves{_t35} · makes List$Int
                  let _t37 = con Cons 0 _t36  ; Δ{_t32 _t34 _t36} · moves{_t36} · makes List$Int
                  let _t38 = call pairUp$String$List$Int$Int$own1_2 _t32 _t34 _t37  ; Δ{_t32 _t34 _t37} · moves{_t34 _t37} · makes List$tuple2$String$List$Int
                  let _t39 = call show$List$(String,List$Int)$own0 _t38  ; Δ{_t38} · moves{_t38} · makes String
                  let _t40 = putStrLn _t39  ; Δ{_t39}
                  ret case _t40 of
                _ ->
              drop _t25 : String
              drop _t30 : String
              let _t25 = rtcall axion_strcat "z" ""  ; Δ{} · makes String
              let _t26 = con Nil  ; Δ{_t25} · makes List$String
              let _t27 = con Cons "q" _t26  ; Δ{_t25 _t26} · moves{_t26} · makes List$String
              let _t28 = con Cons "p" _t27  ; Δ{_t25 _t27} · moves{_t27} · makes List$String
              let _t29 = call fill$String$own1 _t25 _t28  ; Δ{_t25 _t28} · moves{_t28} · makes List$String
              let _t30 = call show$List$String$own0 _t29  ; Δ{_t29} · moves{_t29} · makes String
              let _t31 = putStrLn _t30  ; Δ{_t30}
              ret case _t31 of
            _ ->
          drop _t23 : String
          let _t14 = con Nil  ; Δ{} · makes List$Int
          let _t15 = con Cons 2 _t14  ; Δ{_t14} · moves{_t14} · makes List$Int
          let _t16 = con Cons 1 _t15  ; Δ{_t15} · moves{_t15} · makes List$Int
          let _t17 = 1  ; Δ{_t16}
          let _t18 = 0  ; Δ{_t16}
          let _t19 = con Nil  ; Δ{_t16} · makes List$Bool
          let _t20 = con Cons _t18 _t19  ; Δ{_t16 _t19} · moves{_t19} · makes List$Bool
          let _t21 = con Cons _t17 _t20  ; Δ{_t16 _t20} · moves{_t20} · makes List$Bool
          let _t22 = call konst$List$Int$Bool$own0_1 _t16 _t21  ; Δ{_t16 _t21} · moves{_t16 _t21} · makes List$List$Int
          let _t23 = call show$List$List$Int$own0 _t22  ; Δ{_t22} · moves{_t22} · makes String
          let _t24 = putStrLn _t23  ; Δ{_t23}
          ret case _t24 of
        _ ->
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t12 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop c0 : String
      drop p : tuple2$String$List$Int skip{0 1}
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
      drop xs : List$Bool
      drop xs : List$Int
      drop xs : List$String
      drop y : String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _t0 = call show$(String,List$Int) y  ; Δ{} · makes String
      let _t0 = call show$(String,List$Int)$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$List$String y  ; Δ{} · makes String
      let _t0 = call show$List$String$own0 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$String c0  ; Δ{p} · makes String
      let _t0 = call show$String c0  ; Δ{} · makes String
      let _t0 = call show$String y  ; Δ{y ys} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t1 = call map f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call map$Bool f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call map$Int f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call map$String f ys  ; Δ{ys} · moves{ys} · makes List
      let _t1 = call show$List$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$List$Int$own0 c1  ; Δ{_t0 p} · makes String
      let _t1 = call showListItems$(String,List$Int) ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$(String,List$Int)$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$List$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$List$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$String$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = con Cons "x" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
      let _t11 = call konst$Int$String$own1 7 _t10  ; Δ{_t10} · moves{_t10} · makes List$Int
      let _t12 = call show$List$Int$own0 _t11  ; Δ{_t11} · moves{_t11} · makes String
      let _t13 = putStrLn _t12  ; Δ{_t12}
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t8 = con Nil  ; Δ{} · makes List$String
      let _t9 = con Cons "y" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t13 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    (c0, c1) ->
    (c0, c1) ->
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
    Cons y ys ->
    Cons y ys ->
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
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
    let _dd2 = call axion_drop_List$String _dd0  ; Δ{}
    let _dd2 = call axion_drop_tuple2$String$List$Int _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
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
    ret call axion_drop_List$Bool _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$List$Int _dd1  ; Δ{}
    ret call axion_drop_List$List$String _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$tuple2$String$List$Int _dd1  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
  drop _t0 : List$String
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
  drop _t6 : String
  drop t : List$String
  drop t : List$String
  drop v : List$Int
  drop v : List$Int
  drop w : List$Int
  drop w : List$Int
  drop x : String
  drop x : String
  drop y : String
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$Bool x  ; Δ{} · makes List$Bool
  let $aliascopy0 = rtcall axion_strcat v ""  ; Δ{} · makes String
  let $aliascopy0 = x  ; Δ{}
  let $aliascopy1 = call axion_copy_List$Int v  ; Δ{} · makes List$Int
  let $aliascopy1 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy1 = x  ; Δ{}
  let $aliascopy2 = call axion_copy_List$String x  ; Δ{} · makes List$String
  let $aliascopy2 = rtcall axion_strcat v ""  ; Δ{} · makes String
  let $aliascopy2 = x  ; Δ{}
  let $aliascopy5 = call axion_copy_List$String t  ; Δ{} · makes List$String
  let $capcopy3 = rtcall axion_strcat u ""  ; Δ{} · makes String
  let $capcopy4 = call axion_copy_List$Int w  ; Δ{$capcopy3} · makes List$Int
  let _d1000000 = call map _t0 xs  ; Δ{_t0} · makes List
  let _d1000000 = call map _t0 xs  ; Δ{_t0} · makes List
  let _d1000000 = call map _t0 xs  ; Δ{_t0} · makes List
  let _d1000000 = call map _t0 ys  ; Δ{_t0} · makes List
  let _d1000000 = call map$Bool _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Bool _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Bool _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Bool _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$Int _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = call map$String _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = loadraw _p+0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$(String,List$Int) xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$(String,List$Int)$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$List$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String$own0 xs  ; Δ{} · makes List$String
  let _t0 = closure lam$0 v  ; Δ{} · makes Closure
  let _t0 = closure lam$1 v  ; Δ{} · makes Closure
  let _t0 = closure lam$2 u w  ; Δ{} · makes Closure
  let _t0 = closure lam$3 t  ; Δ{} · makes Closure
  let _t0 = closure lam$4 v  ; Δ{} · makes Closure
  let _t0 = closure lam$4 v  ; Δ{} · makes Closure
  let _t0 = closure lam$5 v  ; Δ{} · makes Closure
  let _t0 = closure lam$5 v  ; Δ{} · makes Closure
  let _t0 = closure lam$6 v  ; Δ{} · makes Closure
  let _t0 = closure lam$6 v  ; Δ{} · makes Closure
  let _t0 = closure lam$6 v  ; Δ{} · makes Closure
  let _t0 = closure lam$6 v  ; Δ{} · makes Closure
  let _t0 = closure lam$7 v  ; Δ{} · makes Closure
  let _t0 = closure lam$7 v  ; Δ{} · makes Closure
  let _t0 = closure lam$8 u w  ; Δ{} · makes Closure
  let _t0 = closure lam$8 u w  ; Δ{} · makes Closure
  let _t0 = closure lam$8 u w  ; Δ{} · makes Closure
  let _t0 = closure lam$8 u w  ; Δ{} · makes Closure
  let _t0 = closure lam$9 t  ; Δ{} · makes Closure
  let _t0 = closure lam$9 t  ; Δ{} · makes Closure
  let _t0 = closure lam$9 t  ; Δ{} · makes Closure
  let _t0 = closure lam$9 t  ; Δ{} · makes Closure
  let _t0 = rtcall axion_strcat "a" "b"  ; Δ{} · makes String
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = call copy~$List$Bool xs  ; Δ{_t0} · makes List$Bool
  let _t1 = call copy~$List$Bool xs  ; Δ{_t0} · makes List$Bool
  let _t1 = call copy~$List$Bool$own0 xs  ; Δ{_t0} · makes List$Bool
  let _t1 = call copy~$List$Bool$own0 xs  ; Δ{_t0} · makes List$Bool
  let _t1 = call copy~$List$Int xs  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int xs  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int xs  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int$own0 xs  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int$own0 xs  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$Int$own0 xs  ; Δ{_t0} · makes List$Int
  let _t1 = call copy~$List$String xs  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String xs  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String ys  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String ys  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String$own0 xs  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String$own0 xs  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String$own0 ys  ; Δ{_t0} · makes List$String
  let _t1 = call copy~$List$String$own0 ys  ; Δ{_t0} · makes List$String
  let _t1 = con Nil  ; Δ{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Cons 3 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons 2 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 1 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t5 = call konst$String$Int$own1 _t0 _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$String
  let _t6 = call show$List$String$own0 _t5  ; Δ{_t5} · moves{_t5} · makes String
  let _t7 = putStrLn _t6  ; Δ{_t6}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy1  ; Δ{$aliascopy1} · moves{$aliascopy1}
  ret $aliascopy1  ; Δ{}
  ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
  ret $aliascopy2  ; Δ{$aliascopy2} · moves{$aliascopy2}
  ret $aliascopy2  ; Δ{}
  ret $aliascopy5  ; Δ{$aliascopy5} · moves{$aliascopy5}
  ret 0  ; Δ{}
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
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call tagAll$String$go t xs  ; Δ{} · makes List$List$String
  ret call tagAll$String$go$own0 t xs  ; Δ{} · makes List$List$String
  ret call tagAll$String$go$own0_1 t xs  ; Δ{} · makes List$List$String
  ret call tagAll$String$go$own1 t xs  ; Δ{} · makes List$List$String
  ret call tagAll$go t xs  ; Δ{}
  ret case _t7 of
  ret case p of
  ret case p of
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
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret t  ; Δ{}
  ret tuple $capcopy3 $capcopy4  ; Δ{$capcopy3 $capcopy4} · moves{$capcopy3 $capcopy4} · makes heap
  ret tuple u w  ; Δ{} · makes heap
  ret v  ; Δ{}
  ret v  ; Δ{}
  ret v  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Bool _p  =
axion_drop_List$Int _p  =
axion_drop_List$List$Int _p  =
axion_drop_List$List$String _p  =
axion_drop_List$String _p  =
axion_drop_List$tuple2$String$List$Int _p  =
axion_drop_tuple2$String$List$Int _p  =
copy~$List$Bool x  =
copy~$List$Bool$own0 x  =
copy~$List$Int x  =
copy~$List$Int$own0 x  =
copy~$List$String x  =
copy~$List$String$own0 x  =
fill v xs  =
fill$String v xs  =
fill$String$own1 v xs  =
konst v xs  =
konst$Int$String v xs  =
konst$Int$String$own1 v xs  =
konst$List$Int$Bool v xs  =
konst$List$Int$Bool$own0 v xs  =
konst$List$Int$Bool$own0_1 v xs  =
konst$List$Int$Bool$own1 v xs  =
konst$String$Int v xs  =
konst$String$Int$own1 v xs  =
lam$0 [env v]x  =
lam$1 [env v]x  =
lam$2 [env u w]x  =
lam$3 [env t]y  =
lam$4 [env v]x  =
lam$5 [env v]x  =
lam$6 [env v]x  =
lam$7 [env v]x  =
lam$8 [env u w]x  =
lam$9 [env t]y  =
main  =
map f xs  =
map$Bool f xs  =
map$Int f xs  =
map$String f xs  =
pairUp u w xs  =
pairUp$String$List$Int$Int u w xs  =
pairUp$String$List$Int$Int$own1 u w xs  =
pairUp$String$List$Int$Int$own1_2 u w xs  =
pairUp$String$List$Int$Int$own2 u w xs  =
show$(String,List$Int) p  =
show$(String,List$Int)$own0 p  =
show$Int x  =
show$List$(String,List$Int) xs  =
show$List$(String,List$Int)$own0 xs  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$List$List$Int xs  =
show$List$List$Int$own0 xs  =
show$List$List$String xs  =
show$List$List$String$own0 xs  =
show$List$String xs  =
show$List$String$own0 xs  =
show$String s  =
showListItems$(String,List$Int) xs  =
showListItems$(String,List$Int)$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showListItems$List$Int xs  =
showListItems$List$Int$own0 xs  =
showListItems$List$String xs  =
showListItems$List$String$own0 xs  =
showListItems$String xs  =
showListItems$String$own0 xs  =
tagAll t xs  =
tagAll$String t xs  =
tagAll$String$go t ys  =
tagAll$String$go$own0 t ys  =
tagAll$String$go$own0_1 t ys  =
tagAll$String$go$own1 t ys  =
tagAll$String$own0 t xs  =
tagAll$String$own0_1 t xs  =
tagAll$String$own1 t xs  =
tagAll$go t ys  =





































                      drop _t35 : String
                      let _d1000000 = putStrLn _t35  ; Δ{_t35}
                      let _t32 = call range 1 4  ; Δ{} · makes List$Int
                      let _t33 = call map$$double$own0 _t32  ; Δ{_t32} · moves{_t32} · makes List$Int
                      let _t34 = call last$Int _t33  ; Δ{_t33} · moves{_t33} · makes Maybe$Int
                      let _t35 = call show$Maybe$Int$own0 _t34  ; Δ{_t34} · moves{_t34} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t30 : String
                  let _t27 = call range 1 3  ; Δ{} · makes List$Int
                  let _t28 = call drop$Int 5 _t27  ; Δ{_t27} · moves{_t27} · makes List$Int
                  let _t29 = call head$Int _t28  ; Δ{_t28} · moves{_t28} · makes Maybe$Int
                  let _t30 = call show$Maybe$Int$own0 _t29  ; Δ{_t29} · moves{_t29} · makes String
                  let _t31 = putStrLn _t30  ; Δ{_t30}
                  ret case _t31 of
                _ ->
              drop _t25 : String
              let _t20 = con Nil  ; Δ{} · makes List$Int
              let _t21 = con Cons 6 _t20  ; Δ{_t20} · moves{_t20} · makes List$Int
              let _t22 = con Cons 5 _t21  ; Δ{_t21} · moves{_t21} · makes List$Int
              let _t23 = con Cons 4 _t22  ; Δ{_t22} · moves{_t22} · makes List$Int
              let _t24 = call last$Int _t23  ; Δ{_t23} · moves{_t23} · makes Maybe$Int
              let _t25 = call show$Maybe$Int$own0 _t24  ; Δ{_t24} · moves{_t24} · makes String
              let _t26 = putStrLn _t25  ; Δ{_t25}
              ret case _t26 of
            _ ->
          drop _t18 : String
          drop ys
          drop ys
          let _t0 = con Cons z zs  ; Δ{y z zs} · moves{z zs} · makes List$Int
          let _t13 = con Nil  ; Δ{} · makes List$Int
          let _t14 = con Cons 9 _t13  ; Δ{_t13} · moves{_t13} · makes List$Int
          let _t15 = con Cons 8 _t14  ; Δ{_t14} · moves{_t14} · makes List$Int
          let _t16 = con Cons 7 _t15  ; Δ{_t15} · moves{_t15} · makes List$Int
          let _t17 = call tail$Int _t16  ; Δ{_t16} · moves{_t16} · makes Maybe$List$Int
          let _t18 = call show$Maybe$List$Int$own0 _t17  ; Δ{_t17} · moves{_t17} · makes String
          let _t19 = putStrLn _t18  ; Δ{_t18}
          ret call last$Int _t0  ; Δ{_t0 y} · moves{_t0} · makes Maybe$Int
          ret case _t19 of
          ret con Just y  ; Δ{y} · moves{y} · makes Maybe$Int
        Cons z zs ->
        Nil ->
        _ ->
        let _t1 = - n 1  ; Δ{y ys}
        ret call drop$Int _t1 ys  ; Δ{y ys} · moves{ys} · makes List$Int
        ret con Cons y ys  ; Δ{y ys} · moves{y ys} · makes List$Int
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
      drop _t11 : String
      drop _t2 : String
      drop _t2 : String
      drop _t3 : String
      drop _t3 : String
      drop _t4 : String
      drop _t4 : String
      drop p : tuple2$Int$List$Int skip{1}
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
      drop xs
      drop ys : List$Int
      else
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4 p} · makes String
      let _d1000000 = rtcall axion_strcat "(" _t4  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = < n 1  ; Δ{y ys}
      let _t0 = call double y  ; Δ{y ys}
      let _t0 = call double y  ; Δ{}
      let _t0 = call show$Int c0  ; Δ{p} · makes String
      let _t0 = call show$Int c0  ; Δ{} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t0 = tuple y ys  ; Δ{y ys} · moves{y ys} · makes heap
      let _t1 = call map$$double ys  ; Δ{} · makes List$Int
      let _t1 = call map$$double$own0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
      let _t1 = call show$List$Int c1  ; Δ{_t0} · makes String
      let _t1 = call show$List$Int$own0 c1  ; Δ{_t0 p} · makes String
      let _t1 = call showArg$(Int,List$Int) a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$(Int,List$Int)$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$List$Int a0  ; Δ{_t0} · makes String
      let _t1 = call showArg$List$Int$own0 a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t10 = call head$Int _t9  ; Δ{_t9} · moves{_t9} · makes Maybe$Int
      let _t11 = call show$Maybe$Int$own0 _t10  ; Δ{_t10} · moves{_t10} · makes String
      let _t12 = putStrLn _t11  ; Δ{_t11}
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1 p} · makes String
      let _t2 = rtcall axion_strcat _t1 ")"  ; Δ{_t0 _t1} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2 p} · makes String
      let _t3 = rtcall axion_strcat ", " _t2  ; Δ{_t0 _t2} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3 p} · makes String
      let _t4 = rtcall axion_strcat _t0 _t3  ; Δ{_t0 _t3} · makes String
      let _t7 = con Nil  ; Δ{} · makes List$Int
      let _t8 = con Cons 8 _t7  ; Δ{_t7} · moves{_t7} · makes List$Int
      let _t9 = con Cons 7 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 p} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t12 of
      ret case ys of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1 y} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Just _t0  ; Δ{_t0} · moves{_t0} · makes Maybe$tuple2$Int$List$Int
      ret con Just y  ; Δ{y} · moves{y} · makes Maybe$Int
      ret con Just ys  ; Δ{y ys} · moves{ys} · makes Maybe$List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret con Nothing  ; Δ{} · makes Maybe$List$Int
      ret con Nothing  ; Δ{} · makes Maybe$tuple2$Int$List$Int
      ret if _t0 then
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
    Just a0 ->
    Just a0 ->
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
    Nothing ->
    Nothing ->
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
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t1 = + lo 1  ; Δ{}
    let _t2 = + acc lo  ; Δ{}
    let _t2 = call range _t1 hi  ; Δ{} · makes List$Int
    let _t2 = callclo c lo n  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret acc  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_tuple2$Int$List$Int _dd0  ; Δ{}
    ret call rangeFused _t1 hi c _t2  ; Δ{}
    ret call rangeFusedSum _t1 hi _t2  ; Δ{}
    ret con Cons lo _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
    ret con Nil  ; Δ{} · makes List$Int
    ret n  ; Δ{}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t5 : String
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
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = > lo hi  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 3 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = call uncons$Int _t3  ; Δ{_t3} · moves{_t3} · makes Maybe$tuple2$Int$List$Int
  let _t5 = call show$Maybe$(Int,List$Int)$own0 _t4  ; Δ{_t4} · moves{_t4} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5}
  ret + x x  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t6 of
  ret case p of
  ret case p of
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
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$List$Int _p  =
axion_drop_Maybe$tuple2$Int$List$Int _p  =
axion_drop_tuple2$Int$List$Int _p  =
double x  =
drop$Int n xs  =
head$Int xs  =
last$Int xs  =
main  =
map$$double xs  =
map$$double$own0 xs  =
range lo hi  =
rangeFused lo hi c n  =
rangeFusedSum lo hi acc  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$Maybe$(Int,List$Int) x  =
show$Maybe$(Int,List$Int)$own0 x  =
show$Maybe$Int x  =
show$Maybe$Int$own0 x  =
show$Maybe$List$Int x  =
show$Maybe$List$Int$own0 x  =
showArg$(Int,List$Int) p  =
showArg$(Int,List$Int)$own0 p  =
showArg$Int x  =
showArg$List$Int xs  =
showArg$List$Int$own0 xs  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
tail$Int xs  =
uncons$Int xs  =

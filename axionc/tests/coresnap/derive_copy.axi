










































                      drop _t47 : String
                      drop _t56 : Maybe$Mon
                      drop _t59 : String
                      drop _t60 : String
                      drop _t63 : String
                      drop _t64 : String
                      drop _t69 : String
                      drop _t70 : String
                      drop _t71 : String
                      let _d1000000 = putStrLn _t71  ; Δ{_t71 h h2}
                      let _d1000001 = putStrLn _t60  ; Δ{_t60 h h2}
                      let _t57 = field name x  ; Δ{h h2}
                      let _t58 = field subs x  ; Δ{h h2}
                      let _t59 = call show$List$String _t58  ; Δ{h h2} · makes String
                      let _t60 = rtcall axion_strcat _t57 _t59  ; Δ{_t59 h h2} · makes String
                      let _t62 = call copy$Int 5  ; Δ{h h2}
                      let _t63 = call show$Int _t62  ; Δ{h h2} · makes String
                      let _t64 = call copy$String "x"  ; Δ{_t63 h h2} · makes String
                      let _t65 = con Nil  ; Δ{_t63 _t64 h h2} · makes List$Int
                      let _t66 = con Cons 2 _t65  ; Δ{_t63 _t64 _t65 h h2} · moves{_t65} · makes List$Int
                      let _t67 = con Cons 1 _t66  ; Δ{_t63 _t64 _t66 h h2} · moves{_t66} · makes List$Int
                      let _t68 = call copy$List$Int$own0 _t67  ; Δ{_t63 _t64 _t67 h h2} · moves{_t67} · makes List$Int
                      let _t69 = call show$List$Int$own0 _t68  ; Δ{_t63 _t64 _t68 h h2} · moves{_t68} · makes String
                      let _t70 = rtcall axion_strcat _t64 _t69  ; Δ{_t63 _t64 _t69 h h2} · makes String
                      let _t71 = rtcall axion_strcat _t63 _t70  ; Δ{_t63 _t70 h h2} · makes String
                      ret _d1000000  ; Δ{h h2}
                      ret _d1000001  ; Δ{h h2}
                      ret putStrLn "-"  ; Δ{h h2}
                    Just x ->
                    Nothing ->
                    _ ->
                  drop _t54 : String
                  drop b2
                  drop b2 : Sh
                  drop h2 : Holder skip{2}
                  let _d1000002 = putStrLn _t54  ; Δ{_t54 h h2}
                  let _t54 = call show$List$Int$own0 l  ; Δ{h h2 l} · moves{l} · makes String
                  let _t56 = field best h2  ; Δ{h h2}
                  let _t61 = case _t56 of
                  ret _d1000002  ; Δ{h h2}
                  ret case _t61 of
                  ret putStrLn "?"  ; Δ{h h2}
                Box l ->
                _ ->
                _ ->
              drop _t51 : String
              drop _t52 : String
              drop s2 : Sh
              drop s2 : Sh
              let _d1000003 = putStrLn _t52  ; Δ{_t52 b2 h h2 s2 t}
              let _t51 = call show$Int k  ; Δ{b2 h h2 s2 t} · makes String
              let _t52 = rtcall axion_strcat t _t51  ; Δ{_t51 b2 h h2 s2 t} · makes String
              let _t55 = case b2 of
              ret _d1000003  ; Δ{b2 h h2}
              ret case _t55 of
              ret putStrLn "?"  ; Δ{b2 h h2}
            Circle k t ->
            _ ->
            _ ->
          let _t53 = case s2 of
          ret case _t53 of
        _ ->
        drop d : Mon
        let _dd0 = loadraw _p+8  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        let _dfree = rtcall axion_free _p  ; Δ{}
        ret 0  ; Δ{}
        ret call axion_drop_List$Int _dd0  ; Δ{}
        ret call copy$Mon x  ; Δ{} · makes Mon
        ret call findMon m rest d  ; Δ{} · makes Mon
      drop _t45 : String
      drop _t46 : Mon skip{1}
      drop _t48 : String
      drop _t49 : String
      drop h : Holder skip{0}
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      else
      else
      let _dd1 = == _tag 1  ; Δ{}
      let _dd2 = loadraw _p+16  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _t0 = call copy$Int a0  ; Δ{}
      let _t0 = call copy$Int a0  ; Δ{}
      let _t0 = call copy$Int y  ; Δ{y ys} · moves{y}
      let _t0 = call copy$Int y  ; Δ{}
      let _t0 = call copy$Mon a0  ; Δ{} · makes Mon
      let _t0 = call copy$Mon v  ; Δ{} · makes Mon
      let _t0 = call copy$Sh y  ; Δ{} · makes Sh
      let _t0 = call copy$String y  ; Δ{} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$String y  ; Δ{} · makes String
      let _t0 = field mid x  ; Δ{}
      let _t1 = == _t0 m  ; Δ{}
      let _t1 = call copy$List$Sh a1  ; Δ{_t0} · makes List$Sh
      let _t1 = call copy$String a1  ; Δ{} · makes String
      let _t1 = call copy$String a1  ; Δ{} · makes String
      let _t1 = call copyList$Int ys  ; Δ{} · makes List$Int
      let _t1 = call copyList$Int$own0 ys  ; Δ{ys} · moves{ys} · makes List$Int
      let _t1 = call copyList$Sh ys  ; Δ{_t0} · makes List$Sh
      let _t1 = call copyList$String ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = call showListItems$String ys  ; Δ{_t0} · makes List$String
      let _t2 = call copy$List$Int a0$1  ; Δ{} · makes List$Int
      let _t2 = call copy$List$Int a2  ; Δ{_t1} · makes List$Int
      let _t2 = call copy$Maybe$Mon a2  ; Δ{_t0 _t1} · makes Maybe$Mon
      let _t3 = call copy$List$String a3  ; Δ{_t1 _t2} · makes List$String
      let _t36 = con Nil  ; Δ{m m2 s s2} · makes List$Int
      let _t37 = con Cons 5 _t36  ; Δ{_t36 m m2 s s2} · moves{_t36} · makes List$Int
      let _t38 = con Cons 4 _t37  ; Δ{_t37 m m2 s s2} · moves{_t37} · makes List$Int
      let _t39 = con Nil  ; Δ{b b2 m m2 s s2} · makes List$Sh
      let _t4 = call copy$Float a4  ; Δ{_t1 _t2 _t3}
      let _t40 = con Cons b _t39  ; Δ{_t39 b b2 m m2 s s2} · moves{_t39 b} · makes List$Sh
      let _t41 = con Cons s _t40  ; Δ{_t40 b2 m m2 s s2} · moves{_t40 s} · makes List$Sh
      let _t42 = con Just m2  ; Δ{_t41 b2 m m2 s2} · moves{m2} · makes Maybe$Mon
      let _t43 = field shapes h2  ; Δ{b2 h h2 s2}
      let _t44 = call length _t43  ; Δ{b2 h h2 s2}
      let _t45 = call show$Int _t44  ; Δ{b2 h h2 s2} · makes String
      let _t46 = field mon h  ; Δ{_t45 b2 h h2 s2}
      let _t47 = field name _t46  ; Δ{_t45 b2 h h2 s2}
      let _t48 = rtcall axion_strcat " " _t47  ; Δ{_t45 b2 h h2 s2} · makes String
      let _t49 = rtcall axion_strcat _t45 _t48  ; Δ{_t45 _t48 b2 h h2 s2} · makes String
      let _t5 = call copy$Bool a5  ; Δ{_t1 _t2 _t3}
      let _t50 = putStrLn _t49  ; Δ{_t49 b2 h h2 s2}
      let b = con Box _t38  ; Δ{_t38 m m2 s s2} · moves{_t38} · makes Sh
      let b2 = call copy$Sh b  ; Δ{b m m2 s s2} · makes Sh
      let h = con Holder m _t41 _t42  ; Δ{_t41 _t42 b2 m s2} · moves{_t41 _t42 m} · makes Holder
      let h2 = call copy$Holder h  ; Δ{b2 h s2} · makes Holder
      let s = con Circle 3 "c"  ; Δ{m m2} · makes Sh
      let s2 = call copy$Sh s  ; Δ{m m2 s} · makes Sh
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t50 of
      ret con Box _t2  ; Δ{_t2} · moves{_t2} · makes Sh
      ret con Circle _t0 _t1  ; Δ{_t1} · moves{_t1} · makes Sh
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Empty  ; Δ{} · makes Sh
      ret con Holder _t0 _t1 _t2  ; Δ{_t0 _t1 _t2} · moves{_t0 _t1 _t2} · makes Holder
      ret con Just _t0  ; Δ{_t0} · moves{_t0}
      ret con Mon _t0 _t1 _t2 _t3 _t4 _t5  ; Δ{_t1 _t2 _t3} · moves{_t1 _t2 _t3} · makes Mon
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{}
      ret d  ; Δ{}
      ret if _dd1 then
      ret if _t1 then
    Box a0$1 ->
    Circle a0 a1 ->
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Empty ->
    Holder a0 a1 a2 ->
    Just v ->
    Mon a0 a1 a2 a3 a4 a5 ->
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
    _ ->
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Mon _dd0  ; Δ{}
    let _dd2 = call axion_drop_Sh _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd4 = == _tag 0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Mon _dd1  ; Δ{}
    ret call axion_drop_List$Sh _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_Mon _dd0  ; Δ{}
    ret if _dd4 then
  ; Δ{b2 h h2 s2}
  ; Δ{b2 h h2 s2}
  ; Δ{b2 h h2}
  ; Δ{b2 h h2}
  ; Δ{h h2}
  ; Δ{h h2}
  ; Δ{h h2}
  ; Δ{m m2}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t0 : String
  drop _t1 : String
  drop _t1 : String
  drop _t1 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t34 : String
  drop ms : List$Mon
  drop xs : List$String
  else
  else
  else
  else
  else
  else
  else
  let $embedfield0 = field name m2  ; Δ{_t20 m m2 ms}
  let $embedfield1 = field name m  ; Δ{m m2 ms}
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "\"" _t0  ; Δ{_t0} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Sh _dd0  ; Δ{}
  let _dd2 = call axion_drop_Mon _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = call axion_drop_List$Int _dd1  ; Δ{}
  let _dd3 = call axion_drop_List$Sh _dd1  ; Δ{}
  let _dd4 = call axion_drop_Mon _dd0  ; Δ{}
  let _dd4 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd5 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$String xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = rtcall axion_strcat s "\""  ; Δ{} · makes String
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t10 = con Cons "r" _t9  ; Δ{_t6 _t8 _t9} · moves{_t9} · makes List$String
  let _t11 = con Cons "q" _t10  ; Δ{_t10 _t6 _t8} · moves{_t10} · makes List$String
  let _t12 = 0  ; Δ{_t11 _t6 _t8}
  let _t13 = con Mon 2 "b" _t8 _t11 2.5f _t12  ; Δ{_t11 _t6 _t8} · moves{_t11 _t8} · makes Mon
  let _t14 = con Nil  ; Δ{_t13 _t6} · makes List$Mon
  let _t15 = con Cons _t13 _t14  ; Δ{_t13 _t14 _t6} · moves{_t13 _t14} · makes List$Mon
  let _t16 = con Nil  ; Δ{ms} · makes List$Int
  let _t17 = con Nil  ; Δ{_t16 ms} · makes List$String
  let _t18 = 0  ; Δ{_t16 _t17 ms}
  let _t19 = con Mon 0 "" _t16 _t17 0f _t18  ; Δ{_t16 _t17 ms} · moves{_t16 _t17} · makes Mon
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t20 = rtcall axion_strcat $embedfield1 ""  ; Δ{m m2 ms} · makes String
  let _t21 = rtcall axion_strcat $embedfield0 ""  ; Δ{_t20 m m2 ms} · makes String
  let _t22 = field tags m2  ; Δ{_t20 _t21 m m2 ms}
  let _t23 = call show$List$Int _t22  ; Δ{_t20 _t21 m m2 ms} · makes String
  let _t24 = call length ms  ; Δ{_t20 _t21 _t23 m m2 ms}
  let _t25 = call show$Int _t24  ; Δ{_t20 _t21 _t23 m m2} · makes String
  let _t26 = field f m2  ; Δ{_t20 _t21 _t23 _t25 m m2}
  let _t27 = call show$Float _t26  ; Δ{_t20 _t21 _t23 _t25 m m2} · makes String
  let _t28 = con Nil  ; Δ{_t20 _t21 _t23 _t25 _t27 m m2} · makes List$String
  let _t29 = con Cons _t27 _t28  ; Δ{_t20 _t21 _t23 _t25 _t27 _t28 m m2} · moves{_t27 _t28} · makes List$String
  let _t3 = con Nil  ; Δ{_t2} · makes List$String
  let _t30 = con Cons _t25 _t29  ; Δ{_t20 _t21 _t23 _t25 _t29 m m2} · moves{_t25 _t29} · makes List$String
  let _t31 = con Cons _t23 _t30  ; Δ{_t20 _t21 _t23 _t30 m m2} · moves{_t23 _t30} · makes List$String
  let _t32 = con Cons _t21 _t31  ; Δ{_t20 _t21 _t31 m m2} · moves{_t21 _t31} · makes List$String
  let _t33 = con Cons _t20 _t32  ; Δ{_t20 _t32 m m2} · moves{_t20 _t32} · makes List$String
  let _t34 = call strConcat$own0 _t33  ; Δ{_t33 m m2} · moves{_t33} · makes String
  let _t35 = putStrLn _t34  ; Δ{_t34 m m2}
  let _t4 = con Cons "p" _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$String
  let _t5 = 1  ; Δ{_t2 _t4}
  let _t6 = con Mon 1 "a" _t2 _t4 1.5f _t5  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes Mon
  let _t7 = con Nil  ; Δ{_t6} · makes List$Int
  let _t8 = con Cons 3 _t7  ; Δ{_t6 _t7} · moves{_t7} · makes List$Int
  let _t9 = con Nil  ; Δ{_t6 _t8} · makes List$String
  let m = call findMon 2 ms _t19  ; Δ{_t19 ms} · moves{_t19} · makes Mon
  let m2 = call copy$Mon m  ; Δ{m ms} · makes Mon
  let ms = con Cons _t6 _t15  ; Δ{_t15 _t6} · moves{_t15 _t6} · makes List$Mon
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Sh _dd1  ; Δ{}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret call axion_drop_List$String _dd2  ; Δ{}
  ret call axion_drop_Maybe$Mon _dd1  ; Δ{}
  ret call axion_drop_Maybe$Mon _dd2  ; Δ{}
  ret call copyList$Int xs  ; Δ{} · makes List$Int
  ret call copyList$Int$own0 xs  ; Δ{} · makes List$Int
  ret call copyList$Sh xs  ; Δ{} · makes List$Sh
  ret call copyList$String xs  ; Δ{} · makes List$String
  ret case _t35 of
  ret case m of
  ret case ms of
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
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _dd5 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_show_float x  ; Δ{} · makes String
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret rtcall axion_strcat s ""  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret x  ; Δ{}
  ret x  ; Δ{}
  ret x  ; Δ{}
axion_drop_Array _p  =
axion_drop_Holder _p  =
axion_drop_Holder_skip_0 _p  =
axion_drop_Holder_skip_2 _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Mon _p  =
axion_drop_List$Sh _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Mon _p  =
axion_drop_Mon _p  =
axion_drop_Mon_skip_1 _p  =
axion_drop_Sh _p  =
copy$Bool x  =
copy$Float x  =
copy$Holder x  =
copy$Int x  =
copy$List$Int xs  =
copy$List$Int$own0 xs  =
copy$List$Sh xs  =
copy$List$String xs  =
copy$Maybe$Mon m  =
copy$Mon x  =
copy$Sh x  =
copy$String s  =
copyList$Int xs  =
copyList$Int$own0 xs  =
copyList$Sh xs  =
copyList$String xs  =
findMon m ms d  =
length xs  =
main  =
show$Float x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$List$String xs  =
show$String s  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
showListItems$String xs  =
strConcat xs  =
strConcat$own0 xs  =

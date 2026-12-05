

































                  drop _t17 : String
                  let _d1000000 = putStrLn _t17  ; Δ{_t17}
                  let _t14 = call ib  ; Δ{} · makes Pair$Int$Bool
                  let _t15 = call diff  ; Δ{_t14} · makes Pair$Int$Bool
                  let _t16 = call eq$Pair$Int$Bool$own0_1 _t14 _t15  ; Δ{_t14 _t15} · moves{_t14 _t15}
                  let _t17 = call show$Bool _t16  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t12 : String
              let _t10 = call same  ; Δ{_t9} · makes Pair$Int$Bool
              let _t11 = call eq$Pair$Int$Bool$own0_1 _t9 _t10  ; Δ{_t10 _t9} · moves{_t10 _t9}
              let _t12 = call show$Bool _t11  ; Δ{} · makes String
              let _t13 = putStrLn _t12  ; Δ{_t12}
              let _t9 = call ib  ; Δ{} · makes Pair$Int$Bool
              ret case _t13 of
            _ ->
            ret 0  ; Δ{x1 x2 y1 y2}
            ret 0  ; Δ{x1 y1}
            ret 0  ; Δ{x2 y2}
            ret 0  ; Δ{}
            ret call eq$Bool y1 y2  ; Δ{x1 x2 y1 y2} · moves{y2}
            ret call eq$Bool y1 y2  ; Δ{x1 y1}
            ret call eq$Bool y1 y2  ; Δ{x2 y2} · moves{y2}
            ret call eq$Bool y1 y2  ; Δ{}
          drop _t7 : String
          drop q
          drop q
          else
          else
          else
          else
          let _t0 = call eq$Int x1 x2  ; Δ{x1 x2 y1 y2}
          let _t0 = call eq$Int x1 x2  ; Δ{x1 y1}
          let _t0 = call eq$Int x1 x2  ; Δ{x2 y2}
          let _t0 = call eq$Int x1 x2  ; Δ{}
          let _t6 = call withList  ; Δ{} · makes Pair$List$Int$Bool
          let _t7 = call show$Pair$List$Int$Bool$own0 _t6  ; Δ{_t6} · moves{_t6} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
          ret if _t0 then
        Pair x2 y2 ->
        Pair x2 y2 ->
        Pair x2 y2 ->
        Pair x2 y2 ->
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
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop _t4 : String
      drop p
      drop p
      drop p
      drop p
      drop p
      drop xs
      drop xs
      let _d1000000 = rtcall axion_strcat _t4 ">"  ; Δ{_t4 x} · makes String
      let _d1000000 = rtcall axion_strcat _t4 ">"  ; Δ{_t4 y} · makes String
      let _d1000000 = rtcall axion_strcat _t4 ">"  ; Δ{_t4 y} · makes String
      let _d1000000 = rtcall axion_strcat _t4 ">"  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat _t4 ">"  ; Δ{_t4} · makes String
      let _d1000000 = rtcall axion_strcat _t4 ">"  ; Δ{_t4} · makes String
      let _t0 = call show$Bool x  ; Δ{x y} · makes String
      let _t0 = call show$Bool x  ; Δ{} · makes String
      let _t0 = call show$Int x  ; Δ{x y} · moves{x} · makes String
      let _t0 = call show$Int x  ; Δ{} · makes String
      let _t0 = call show$Int y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call show$Int y  ; Δ{} · makes String
      let _t0 = call show$List$Int x  ; Δ{} · makes String
      let _t0 = call show$List$Int$own0 x  ; Δ{x y} · moves{x} · makes String
      let _t1 = call showListItems$Int ys  ; Δ{_t0} · makes List$String
      let _t1 = call showListItems$Int$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t1 = rtcall axion_strcat "<" _t0  ; Δ{_t0 x y} · makes String
      let _t1 = rtcall axion_strcat "<" _t0  ; Δ{_t0 y} · makes String
      let _t1 = rtcall axion_strcat "<" _t0  ; Δ{_t0 y} · makes String
      let _t1 = rtcall axion_strcat "<" _t0  ; Δ{_t0} · makes String
      let _t1 = rtcall axion_strcat "<" _t0  ; Δ{_t0} · makes String
      let _t1 = rtcall axion_strcat "<" _t0  ; Δ{_t0} · makes String
      let _t2 = call show$Bool y  ; Δ{_t1 y} · makes String
      let _t2 = call show$Bool y  ; Δ{_t1 y} · makes String
      let _t2 = call show$Bool y  ; Δ{_t1} · makes String
      let _t2 = call show$Bool y  ; Δ{_t1} · makes String
      let _t2 = call show$Int y  ; Δ{_t1 x y} · moves{y} · makes String
      let _t2 = call show$Int y  ; Δ{_t1} · makes String
      let _t3 = call bi  ; Δ{} · makes Pair$Bool$Int
      let _t3 = rtcall axion_strcat " | " _t2  ; Δ{_t1 _t2 x} · makes String
      let _t3 = rtcall axion_strcat " | " _t2  ; Δ{_t1 _t2 y} · makes String
      let _t3 = rtcall axion_strcat " | " _t2  ; Δ{_t1 _t2 y} · makes String
      let _t3 = rtcall axion_strcat " | " _t2  ; Δ{_t1 _t2} · makes String
      let _t3 = rtcall axion_strcat " | " _t2  ; Δ{_t1 _t2} · makes String
      let _t3 = rtcall axion_strcat " | " _t2  ; Δ{_t1 _t2} · makes String
      let _t4 = call show$Pair$Bool$Int$own0 _t3  ; Δ{_t3} · moves{_t3} · makes String
      let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3 x} · makes String
      let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3 y} · makes String
      let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3 y} · makes String
      let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
      let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
      let _t4 = rtcall axion_strcat _t1 _t3  ; Δ{_t1 _t3} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 x} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 y} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000 y} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t5 of
      ret case q of
      ret case q of
      ret case q of
      ret case q of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Pair x y ->
    Pair x y ->
    Pair x y ->
    Pair x y ->
    Pair x y ->
    Pair x y ->
    Pair x1 y1 ->
    Pair x1 y1 ->
    Pair x1 y1 ->
    Pair x1 y1 ->
    _ ->
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret if y then
    ret y  ; Δ{}
  ; Δ{x1 x2 y1 y2}
  ; Δ{x1 y1}
  ; Δ{x1 y1}
  ; Δ{x1 y1}
  ; Δ{x2 y2}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _d1000000 = rtcall axion_strcat "[" _t2  ; Δ{_t2} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = 1  ; Δ{}
  let _t0 = call ib  ; Δ{} · makes Pair$Int$Bool
  let _t0 = call showListItems$Int xs  ; Δ{} · makes List$String
  let _t0 = call showListItems$Int$own0 xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call show$Pair$Int$Bool$own0 _t0  ; Δ{_t0} · moves{_t0} · makes String
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t1 = rtcall axion_str_join ", " _t0  ; Δ{_t0} · makes String
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t2 = rtcall axion_strcat _t1 "]"  ; Δ{_t1} · makes String
  let _t3 = 1  ; Δ{_t2}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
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
  ret case xs of
  ret case xs of
  ret con Pair 7 _t0  ; Δ{} · makes Pair$Int$Bool
  ret con Pair 7 _t0  ; Δ{} · makes Pair$Int$Bool
  ret con Pair 7 _t0  ; Δ{} · makes Pair$Int$Bool
  ret con Pair _t0 42  ; Δ{} · makes Pair$Bool$Int
  ret con Pair _t2 _t3  ; Δ{_t2} · moves{_t2} · makes Pair$List$Int$Bool
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if x then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Pair$Bool _p  =
axion_drop_Pair$Bool$Int _p  =
axion_drop_Pair$Int _p  =
axion_drop_Pair$Int$Bool _p  =
axion_drop_Pair$List$Int _p  =
axion_drop_Pair$List$Int$Bool _p  =
bi  =
diff  =
eq$Bool x y  =
eq$Int x y  =
eq$Pair$Int$Bool p q  =
eq$Pair$Int$Bool$own0 p q  =
eq$Pair$Int$Bool$own0_1 p q  =
eq$Pair$Int$Bool$own1 p q  =
ib  =
main  =
same  =
show$Bool x  =
show$Int x  =
show$List$Int xs  =
show$List$Int$own0 xs  =
show$Pair$Bool$Int p  =
show$Pair$Bool$Int$own0 p  =
show$Pair$Int$Bool p  =
show$Pair$Int$Bool$own0 p  =
show$Pair$List$Int$Bool p  =
show$Pair$List$Int$Bool$own0 p  =
showListItems$Int xs  =
showListItems$Int$own0 xs  =
withList  =

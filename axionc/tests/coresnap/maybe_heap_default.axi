



































                                      drop _t56 : String
                                      let _d1000000 = putStrLn _t56  ; Δ{_t56}
                                      let _t55 = con Surf 1 1  ; Δ{} · makes Surf
                                      let _t56 = call pickSecond$Surf$String$own0 _t55 "second"  ; Δ{_t55} · moves{_t55} · makes String
                                      ret _d1000000  ; Δ{}
                                    _ ->
                                  drop _t51 : List$Int
                                  drop _t53 : String
                                  let _t45 = con Nil  ; Δ{} · makes List$Int
                                  let _t46 = con Cons 3 _t45  ; Δ{_t45} · moves{_t45} · makes List$Int
                                  let _t47 = con Cons 2 _t46  ; Δ{_t46} · moves{_t46} · makes List$Int
                                  let _t48 = con Cons 1 _t47  ; Δ{_t47} · moves{_t47} · makes List$Int
                                  let _t49 = con Nil  ; Δ{_t48} · makes List$Int
                                  let _t50 = con Cons 9 _t49  ; Δ{_t48 _t49} · moves{_t49} · makes List$Int
                                  let _t51 = call pickSecond$List$Int$List$Int$own0 _t48 _t50  ; Δ{_t48 _t50} · moves{_t48 _t50} · makes List$Int
                                  let _t52 = call length _t51  ; Δ{_t51}
                                  let _t53 = showInt _t52  ; Δ{} · makes String
                                  let _t54 = putStrLn _t53  ; Δ{_t53}
                                  ret case _t54 of
                                _ ->
                              drop _t43 : String
                              let _t40 = con Nil  ; Δ{} · makes List$Int
                              let _t41 = con Cons 5 _t40  ; Δ{_t40} · moves{_t40} · makes List$Int
                              let _t42 = con Cons 4 _t41  ; Δ{_t41} · moves{_t41} · makes List$Int
                              let _t43 = call firstOr$$hoflam16$own1 "empty" _t42  ; Δ{_t42} · moves{_t42} · makes String
                              let _t44 = putStrLn _t43  ; Δ{_t43}
                              ret case _t44 of
                            _ ->
                          drop _t38 : String
                          let _t36 = con Just 5  ; Δ{} · makes Maybe$Int
                          let _t37 = call maybe$$hoflam14$own1 0 _t36  ; Δ{_t36} · moves{_t36}
                          let _t38 = showInt _t37  ; Δ{} · makes String
                          let _t39 = putStrLn _t38  ; Δ{_t38}
                          ret case _t39 of
                        _ ->
                      drop _t34 : String
                      let _t33 = con Just 7  ; Δ{} · makes Maybe$Int
                      let _t34 = call maybe$$hoflam12$own1 "none" _t33  ; Δ{_t33} · moves{_t33} · makes String
                      let _t35 = putStrLn _t34  ; Δ{_t34}
                      ret case _t35 of
                    _ ->
                  drop _t29 : Surf
                  drop _t31 : String
                  let _t26 = con Surf 0 0  ; Δ{} · makes Surf
                  let _t27 = con Surf 2 5  ; Δ{_t26} · makes Surf
                  let _t28 = con Just _t27  ; Δ{_t26 _t27} · moves{_t27} · makes Maybe$Surf
                  let _t29 = call maybe$$hoflam10$own1 _t26 _t28  ; Δ{_t26 _t28} · moves{_t26 _t28} · makes Surf
                  let _t30 = field sid _t29  ; Δ{_t29}
                  let _t31 = showInt _t30  ; Δ{} · makes String
                  let _t32 = putStrLn _t31  ; Δ{_t31}
                  ret case _t32 of
                _ ->
              drop _t22 : Surf
              drop _t24 : String
              let _t19 = con Surf 0 0  ; Δ{} · makes Surf
              let _t20 = con Surf 2 5  ; Δ{_t19} · makes Surf
              let _t21 = con Just _t20  ; Δ{_t19 _t20} · moves{_t20} · makes Maybe$Surf
              let _t22 = call fromMaybe$Surf _t19 _t21  ; Δ{_t19 _t21} · moves{_t19 _t21} · makes Surf
              let _t23 = field sid _t22  ; Δ{_t22}
              let _t24 = showInt _t23  ; Δ{} · makes String
              let _t25 = putStrLn _t24  ; Δ{_t24}
              ret case _t25 of
            _ ->
          drop _t15 : List$Int
          drop _t17 : String
          let _t10 = con Cons 2 _t9  ; Δ{_t9} · moves{_t9} · makes List$Int
          let _t11 = con Cons 1 _t10  ; Δ{_t10} · moves{_t10} · makes List$Int
          let _t12 = con Nil  ; Δ{_t11} · makes List$Int
          let _t13 = con Cons 3 _t12  ; Δ{_t11 _t12} · moves{_t12} · makes List$Int
          let _t14 = con Just _t13  ; Δ{_t11 _t13} · moves{_t13} · makes Maybe$List$Int
          let _t15 = call fromMaybe$List$Int _t11 _t14  ; Δ{_t11 _t14} · moves{_t11 _t14} · makes List$Int
          let _t16 = call length _t15  ; Δ{_t15}
          let _t17 = showInt _t16  ; Δ{} · makes String
          let _t18 = putStrLn _t17  ; Δ{_t17}
          let _t9 = con Nil  ; Δ{} · makes List$Int
          ret case _t18 of
        _ ->
      drop _d1000000 : List$Int
      drop _t7 : String
      drop d : List$Int
      drop d : String
      drop d : String
      drop d : String
      drop d : String
      drop d : String
      drop d : Surf
      drop d : Surf
      drop d : Surf
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop m
      drop xs
      drop xs
      let _d1000000 = loadraw xs+8  ; Δ{x xs}
      let _t0 = call length ys  ; Δ{}
      let _t5 = rtcall axion_strcat "de" "fault"  ; Δ{} · makes String
      let _t6 = con Nothing  ; Δ{_t5} · makes Maybe$String
      let _t7 = call fromMaybe$String _t5 _t6  ; Δ{_t5 _t6} · moves{_t5 _t6} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret call hoflam10 x  ; Δ{} · makes Surf
      ret call hoflam10$own0 x  ; Δ{x} · moves{x} · makes Surf
      ret call hoflam12 x  ; Δ{x} · moves{x} · makes String
      ret call hoflam12 x  ; Δ{} · makes String
      ret call hoflam14 x  ; Δ{x}
      ret call hoflam14 x  ; Δ{}
      ret call hoflam16 x  ; Δ{x} · moves{x} · makes String
      ret call hoflam16 x  ; Δ{} · makes String
      ret callclo f x  ; Δ{x} · moves{x}
      ret callclo f x  ; Δ{x} · moves{x}
      ret callclo f x  ; Δ{x} · moves{x}
      ret case _t8 of
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
      ret d  ; Δ{}
    Cons x _ ->
    Cons x _ ->
    Cons y ys ->
    Just x ->
    Just x ->
    Just x ->
    Just x ->
    Just x ->
    Just x ->
    Just x ->
    Just x ->
    Just x ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    Nothing ->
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
    let _dd1 = rtcall axion_free _dd0  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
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
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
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
  drop _t0 : String
  drop _t3 : String
  drop s : Surf skip{1}
  drop x : List$Int
  drop x : Surf
  else
  else
  else
  else
  else
  else
  let _d1000000 = call maybe$List$Int$List$Int d _t0 m  ; Δ{_t0} · makes List$Int
  let _d1000000 = call maybe$String$String d _t0 m  ; Δ{_t0} · makes String
  let _d1000000 = call maybe$Surf$Surf d _t0 m  ; Δ{_t0} · makes Surf
  let _d1000000 = rtcall axion_strcat "first " _t0  ; Δ{_t0} · makes String
  let _d1000000 = update s { sid = _t1}  ; Δ{} · makes heap
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t0 = closure lam$1  ; Δ{} · makes Closure
  let _t0 = closure lam$2  ; Δ{} · makes Closure
  let _t0 = field sid s  ; Δ{}
  let _t0 = field sid s  ; Δ{}
  let _t0 = rtcall axion_strcat "de" "fault"  ; Δ{} · makes String
  let _t0 = showInt n  ; Δ{} · makes String
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = rtcall axion_strcat "va" "lue"  ; Δ{_t0} · makes String
  let _t2 = con Just _t1  ; Δ{_t0 _t1} · moves{_t1} · makes Maybe$String
  let _t3 = call fromMaybe$String _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  ret + x 1  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 s} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret case _t4 of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case m of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt n  ; Δ{} · makes String
  ret update s { sid = _t1}  ; Δ{} · makes heap
  ret x  ; Δ{}
  ret x  ; Δ{}
  ret x  ; Δ{}
  ret y  ; Δ{}
  ret y  ; Δ{}
  ret y  ; Δ{}
  ret y  ; Δ{}
  ret y  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_Maybe$Int _p  =
axion_drop_Maybe$List$Int _p  =
axion_drop_Maybe$String _p  =
axion_drop_Maybe$Surf _p  =
firstOr$$hoflam16 d xs  =
firstOr$$hoflam16$own1 d xs  =
fromMaybe$List$Int d m  =
fromMaybe$String d m  =
fromMaybe$Surf d m  =
hoflam10 s  =
hoflam10$own0 s  =
hoflam12 n  =
hoflam14 x  =
hoflam16 n  =
lam$0 [env ]x  =
lam$1 [env ]x  =
lam$2 [env ]x  =
length xs  =
main  =
maybe$$hoflam10 d m  =
maybe$$hoflam10$own1 d m  =
maybe$$hoflam12 d m  =
maybe$$hoflam12$own1 d m  =
maybe$$hoflam14 d m  =
maybe$$hoflam14$own1 d m  =
maybe$List$Int$List$Int d f m  =
maybe$String$String d f m  =
maybe$Surf$Surf d f m  =
pickSecond x y  =
pickSecond$List$Int$List$Int x y  =
pickSecond$List$Int$List$Int$own0 x y  =
pickSecond$Surf$String x y  =
pickSecond$Surf$String$own0 x y  =

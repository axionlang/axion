





















                          drop _t44 : String
                          drop _t46 : String
                          let _d1000000 = putStrLn _t46  ; Δ{_t46}
                          let _t36 = con Nil  ; Δ{} · makes List$Int
                          let _t37 = con Cons 5 _t36  ; Δ{_t36} · moves{_t36} · makes List$Int
                          let _t38 = con Cons 4 _t37  ; Δ{_t37} · moves{_t37} · makes List$Int
                          let _t39 = con Cons 3 _t38  ; Δ{_t38} · moves{_t38} · makes List$Int
                          let _t40 = con Cons 2 _t39  ; Δ{_t39} · moves{_t39} · makes List$Int
                          let _t41 = con Cons 1 _t40  ; Δ{_t40} · moves{_t40} · makes List$Int
                          let _t42 = con Cons 0 _t41  ; Δ{_t41} · moves{_t41} · makes List$Int
                          let _t43 = call map$$piece$own0 _t42  ; Δ{_t42} · moves{_t42} · makes List$String
                          let _t44 = call strConcat$own0 _t43  ; Δ{_t43} · moves{_t43} · makes String
                          let _t45 = rtcall axion_str_len _t44  ; Δ{_t44}
                          let _t46 = call show$Int _t45  ; Δ{} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t31 : List$String
                      drop _t32 : String
                      drop _t33 : String
                      drop _t34 : String
                      drop sep : String
                      let _t31 = call pieces 2  ; Δ{sep} · makes List$String
                      let _t32 = rtcall axion_str_join sep _t31  ; Δ{_t31 sep} · makes String
                      let _t33 = rtcall axion_strcat " " sep  ; Δ{_t32 sep} · makes String
                      let _t34 = rtcall axion_strcat _t32 _t33  ; Δ{_t32 _t33} · makes String
                      let _t35 = putStrLn _t34  ; Δ{_t34}
                      let sep = call piece 2  ; Δ{} · makes String
                      ret case _t35 of
                    _ ->
                  drop _t12 : List$String
                  drop _t13 : String
                  drop _t15 : String
                  drop _t17 : String
                  drop _t21 : String
                  drop _t22 : String
                  drop _t23 : String
                  drop _t24 : String
                  drop _t25 : String
                  drop _t26 : String
                  drop _t27 : String
                  drop _t28 : String
                  drop _t29 : String
                  let _t12 = con Nil  ; Δ{} · makes List$String
                  let _t13 = rtcall axion_str_join "-" _t12  ; Δ{_t12} · makes String
                  let _t14 = con Nil  ; Δ{_t13} · makes List$String
                  let _t15 = call unwords$own0 _t14  ; Δ{_t13 _t14} · moves{_t14} · makes String
                  let _t16 = con Nil  ; Δ{_t13 _t15} · makes List$String
                  let _t17 = call unlines$own0 _t16  ; Δ{_t13 _t15 _t16} · moves{_t16} · makes String
                  let _t18 = call piece 5  ; Δ{_t13 _t15 _t17} · makes String
                  let _t19 = con Nil  ; Δ{_t13 _t15 _t17 _t18} · makes List$String
                  let _t20 = con Cons _t18 _t19  ; Δ{_t13 _t15 _t17 _t18 _t19} · moves{_t18 _t19} · makes List$String
                  let _t21 = call strConcat$own0 _t20  ; Δ{_t13 _t15 _t17 _t20} · moves{_t20} · makes String
                  let _t22 = rtcall axion_strcat _t21 "]"  ; Δ{_t13 _t15 _t17 _t21} · makes String
                  let _t23 = rtcall axion_strcat "|" _t22  ; Δ{_t13 _t15 _t17 _t22} · makes String
                  let _t24 = rtcall axion_strcat _t17 _t23  ; Δ{_t13 _t15 _t17 _t23} · makes String
                  let _t25 = rtcall axion_strcat "|" _t24  ; Δ{_t13 _t15 _t24} · makes String
                  let _t26 = rtcall axion_strcat _t15 _t25  ; Δ{_t13 _t15 _t25} · makes String
                  let _t27 = rtcall axion_strcat "|" _t26  ; Δ{_t13 _t26} · makes String
                  let _t28 = rtcall axion_strcat _t13 _t27  ; Δ{_t13 _t27} · makes String
                  let _t29 = rtcall axion_strcat "[" _t28  ; Δ{_t28} · makes String
                  let _t30 = putStrLn _t29  ; Δ{_t29}
                  ret case _t30 of
                _ ->
              drop _t10 : String
              let _t10 = call unwords$own0 ws  ; Δ{ws} · moves{ws} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10}
              ret case _t11 of
            _ ->
          drop _t8 : String
          let _t8 = call unlines ws  ; Δ{ws} · makes String
          let _t9 = putStr _t8  ; Δ{_t8 ws}
          ret case _t9 of
        _ ->
      drop _t2 : String
      drop _t4 : String
      drop _t5 : String
      drop _t6 : String
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _t0 = call piece y  ; Δ{y ys} · makes String
      let _t0 = call piece y  ; Δ{} · makes String
      let _t0 = call strLen$fn y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t1 = call map$$piece ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$piece$own0 ys  ; Δ{_t0 y ys} · moves{ys} · makes List$String
      let _t1 = call map$$strLen$fn ys  ; Δ{} · makes List$Int
      let _t2 = call strConcat ws  ; Δ{ws} · makes String
      let _t3 = call lens ws  ; Δ{_t2 ws}
      let _t4 = call show$Int _t3  ; Δ{_t2 ws} · makes String
      let _t5 = rtcall axion_strcat " " _t4  ; Δ{_t2 _t4 ws} · makes String
      let _t6 = rtcall axion_strcat _t2 _t5  ; Δ{_t2 _t5 ws} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6 ws}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret case _t7 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1 y} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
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
    _ ->
    drop _t1 : String
    drop _t1 : String
    drop xs : List$String
    drop xs : List$String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _d1000000 = rtcall axion_strcat _t1 "\n"  ; Δ{_t1} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t1 = rtcall axion_str_join "\n" xs  ; Δ{} · makes String
    let _t2 = call piece _t1  ; Δ{} · makes String
    let _t3 = - n 1  ; Δ{_t2}
    let _t4 = call pieces _t3  ; Δ{_t2} · makes List$String
    ret ""  ; Δ{}
    ret ""  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret con Cons _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes List$String
    ret con Nil  ; Δ{} · makes List$String
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{ws}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : String
  drop xs : List$String
  drop xs : List$String
  else
  else
  else
  else
  else
  else
  let _d1000000 = rtcall axion_str_join " " xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_str_join "" xs  ; Δ{} · makes String
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = call null xs  ; Δ{}
  let _t0 = rtcall axion_str_join ", " ws  ; Δ{ws} · makes String
  let _t1 = call map$$strLen$fn xs  ; Δ{} · makes List$Int
  let _t1 = putStrLn _t0  ; Δ{_t0 ws}
  let ws = call pieces 4  ; Δ{} · makes List$String
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret case _t1 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join " " xs  ; Δ{} · makes String
  ret rtcall axion_str_join "" xs  ; Δ{} · makes String
  ret rtcall axion_str_len x0  ; Δ{}
  ret rtcall axion_substr i 3 "abcdefgh"  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
lens xs  =
main  =
map$$piece xs  =
map$$piece$own0 xs  =
map$$strLen$fn xs  =
null xs  =
piece i  =
pieces n  =
show$Int x  =
strConcat xs  =
strConcat$own0 xs  =
strLen$fn x0  =
sum xs  =
sum$own0 xs  =
unlines xs  =
unlines$own0 xs  =
unwords xs  =
unwords$own0 xs  =

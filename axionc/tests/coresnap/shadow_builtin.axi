













                      drop _t22 : String
                      let _d1000000 = putStrLn _t22  ; Δ{_t22}
                      let _t16 = con Nil  ; Δ{} · makes List$Int
                      let _t17 = con Cons 3 _t16  ; Δ{_t16} · moves{_t16} · makes List$Int
                      let _t18 = con Cons 2 _t17  ; Δ{_t17} · moves{_t17} · makes List$Int
                      let _t19 = con Cons 1 _t18  ; Δ{_t18} · moves{_t18} · makes List$Int
                      let _t20 = call map$$fromInt$own0 _t19  ; Δ{_t19} · moves{_t19} · makes List$Int
                      let _t21 = call sum$own0 _t20  ; Δ{_t20} · moves{_t20}
                      let _t22 = showInt _t21  ; Δ{} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t14 : String
                  let _t13 = call twice 5  ; Δ{}
                  let _t14 = showInt _t13  ; Δ{} · makes String
                  let _t15 = putStrLn _t14  ; Δ{_t14}
                  ret case _t15 of
                _ ->
              drop _t11 : String
              let _t10 = call lenArray 7  ; Δ{}
              let _t11 = showInt _t10  ; Δ{} · makes String
              let _t12 = putStrLn _t11  ; Δ{_t11}
              ret case _t12 of
            _ ->
          drop _t8 : String
          let _t6 = - 0 3  ; Δ{}
          let _t7 = call abs _t6  ; Δ{}
          let _t8 = showInt _t7  ; Δ{} · makes String
          let _t9 = putStrLn _t8  ; Δ{_t8}
          ret case _t9 of
        _ ->
      drop _t4 : String
      drop xs
      drop xs
      drop xs
      drop xs : List$Int
      let _t0 = call fromInt y  ; Δ{y ys}
      let _t0 = call fromInt y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t1 = call map$$fromInt ys  ; Δ{} · makes List$Int
      let _t1 = call map$$fromInt$own0 ys  ; Δ{y ys} · moves{ys} · makes List$Int
      let _t3 = call toFloat 5  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t5 of
      ret con Cons _t0 _t1  ; Δ{_t1 y} · moves{_t1} · makes List$Int
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = * n 10  ; Δ{}
    ret * n 10  ; Δ{}
    ret - 0 _t1  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
   --> axionc/tests/fixtures/shadow_builtin.axi:25:27
   |
   |                           ^^^^^ write `-3` (`(-3)` as an argument)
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
  drop _t1 : String
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = * n 2  ; Δ{}
  let _t0 = < n 0  ; Δ{}
  let _t0 = call fromInt 20  ; Δ{}
  let _t0 = call twice$sqrt n  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret * k 2  ; Δ{}
  ret + _t0 1  ; Δ{}
  ret + n 100  ; Δ{}
  ret - n 1  ; Δ{}
  ret call twice$sqrt _t0  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
25 |   putStrLn (showInt (abs (0 - 3)))
abs n  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
fromInt n  =
hint[AX0925]: `0 - 3` is the literal `-3`
lenArray n  =
main  =
map$$fromInt xs  =
map$$fromInt$own0 xs  =
sum xs  =
sum$own0 xs  =
toFloat n  =
twice n  =
twice$sqrt k  =

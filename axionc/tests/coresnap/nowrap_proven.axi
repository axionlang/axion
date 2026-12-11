









                      drop _t17 : String
                      let _d1000000 = putStrLn _t17  ; Δ{_t17}
                      let _t15 = - 0 7  ; Δ{}
                      let _t16 = mod _t15 3  ; Δ{}
                      let _t17 = showInt _t16  ; Δ{} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t13 : String
                  let _t12 = call wrapsTop 9223372036854775807  ; Δ{}
                  let _t13 = showInt _t12  ; Δ{} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13}
                  ret case _t14 of
                _ ->
              drop _t10 : String
              let _t10 = showInt _t9  ; Δ{} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10}
              let _t9 = call nearTop 9223372036854775800  ; Δ{}
              ret case _t11 of
            _ ->
          drop _t7 : String
          let _t6 = call halves 9223372036854775807  ; Δ{}
          let _t7 = showInt _t6  ; Δ{} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t4 : String
      let _t3 = call halves 1000000  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret case _t5 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call step x  ; Δ{}
    let _t1 = div n 2  ; Δ{}
    let _t2 = - n 1  ; Δ{}
    let _t2 = call halves _t1  ; Δ{}
    ret + 1 _t2  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call inner _t1 _t2  ; Δ{}
    ret x  ; Δ{}
   --> axionc/tests/fixtures/nowrap_proven.axi:28:23
   |
   |                       ^^^^^ write `-7` (`(-7)` as an argument)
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
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = + x 7  ; Δ{}
  let _t0 = + x 7  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = > n 0  ; Δ{}
  let _t0 = call <=$Int n 0  ; Δ{}
  let _t0 = call inner 3 1000  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1}
  ret + x 7  ; Δ{}
  ret - _t0 9223372036854775000  ; Δ{}
  ret call le$Int x y  ; Δ{}
  ret case _t2 of
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret mod _t0 1000000  ; Δ{}
  ret rtcall axion_array_free _p  ; Δ{}
28 |   putStrLn (showInt ((0 - 7) `mod` 3))
<=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
halves n  =
hint[AX0925]: `0 - 7` is the literal `-7`
inner x n  =
le$Int x y  =
main  =
nearTop x  =
step x  =
wrapsTop x  =

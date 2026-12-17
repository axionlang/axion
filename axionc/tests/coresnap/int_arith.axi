












                                                                                  let _t56 = toFloat k  ; Δ{}
                                                                                  let _t57 = -. 0f _t56  ; Δ{}
                                                                                  let _t58 = sqrt _t57  ; Δ{}
                                                                                  let _t59 = truncate _t58  ; Δ{}
                                                                                  ret call p _t59  ; Δ{}
                                                                                _ ->
                                                                              let _t52 = toFloat small  ; Δ{}
                                                                              let _t53 = *. _t52 2f  ; Δ{}
                                                                              let _t54 = truncate _t53  ; Δ{}
                                                                              let _t55 = call p _t54  ; Δ{}
                                                                              ret case _t55 of
                                                                            _ ->
                                                                          let _t48 = toFloat big  ; Δ{}
                                                                          let _t49 = *. _t48 2f  ; Δ{}
                                                                          let _t50 = truncate _t49  ; Δ{}
                                                                          let _t51 = call p _t50  ; Δ{}
                                                                          ret case _t51 of
                                                                        _ ->
                                                                      let _t45 = - 0 k  ; Δ{}
                                                                      let _t46 = shiftL k _t45  ; Δ{}
                                                                      let _t47 = call p _t46  ; Δ{}
                                                                      ret case _t47 of
                                                                    _ ->
                                                                  let _t43 = shiftR k 64  ; Δ{}
                                                                  let _t44 = call p _t43  ; Δ{}
                                                                  ret case _t44 of
                                                                _ ->
                                                              let _t41 = shiftR small 63  ; Δ{}
                                                              let _t42 = call p _t41  ; Δ{}
                                                              ret case _t42 of
                                                            _ ->
                                                          let _t39 = shiftL k 65  ; Δ{}
                                                          let _t40 = call p _t39  ; Δ{}
                                                          ret case _t40 of
                                                        _ ->
                                                      let _t37 = shiftL k 64  ; Δ{}
                                                      let _t38 = call p _t37  ; Δ{}
                                                      ret case _t38 of
                                                    _ ->
                                                  let _t35 = shiftL k 63  ; Δ{}
                                                  let _t36 = call p _t35  ; Δ{}
                                                  ret case _t36 of
                                                _ ->
                                              let _t31 = - 0 7  ; Δ{}
                                              let _t32 = * 2 k  ; Δ{}
                                              let _t33 = mod _t31 _t32  ; Δ{}
                                              let _t34 = call p _t33  ; Δ{}
                                              ret case _t34 of
                                            _ ->
                                          let _t27 = - 0 7  ; Δ{}
                                          let _t28 = * 2 k  ; Δ{}
                                          let _t29 = div _t27 _t28  ; Δ{}
                                          let _t30 = call p _t29  ; Δ{}
                                          ret case _t30 of
                                        _ ->
                                      let _t23 = * 2 k  ; Δ{}
                                      let _t24 = - 0 _t23  ; Δ{}
                                      let _t25 = mod 7 _t24  ; Δ{}
                                      let _t26 = call p _t25  ; Δ{}
                                      ret case _t26 of
                                    _ ->
                                  let _t19 = * 2 k  ; Δ{}
                                  let _t20 = - 0 _t19  ; Δ{}
                                  let _t21 = div 7 _t20  ; Δ{}
                                  let _t22 = call p _t21  ; Δ{}
                                  ret case _t22 of
                                _ ->
                              let _t16 = - 0 k  ; Δ{}
                              let _t17 = call rd "922337203685477580"  ; Δ{}
                              let _t17 = mod small _t16  ; Δ{}
                              let _t18 = call p _t17  ; Δ{}
                              ret call p _t17  ; Δ{}
                              ret case _t18 of
                            _ ->
                            _ ->
                          let _t13 = - 0 k  ; Δ{}
                          let _t14 = div small _t13  ; Δ{}
                          let _t15 = call p _t14  ; Δ{}
                          let _t15 = call rd "99999999999999999999"  ; Δ{}
                          let _t16 = call p _t15  ; Δ{}
                          ret case _t15 of
                          ret case _t16 of
                        _ ->
                        _ ->
                      let _t11 = - 0 small  ; Δ{}
                      let _t12 = call p _t11  ; Δ{}
                      let _t13 = call rd "9223372036854775808"  ; Δ{}
                      let _t14 = call p _t13  ; Δ{}
                      ret case _t12 of
                      ret case _t14 of
                    _ ->
                    _ ->
                  let _t10 = call p _t9  ; Δ{}
                  let _t11 = call rd "9223372036854775807"  ; Δ{}
                  let _t12 = call p _t11  ; Δ{}
                  let _t9 = - 0 small  ; Δ{}
                  ret case _t10 of
                  ret case _t12 of
                _ ->
                _ ->
              let _t10 = putStrLn "--"  ; Δ{}
              let _t6 = - 0 k  ; Δ{}
              let _t7 = * small _t6  ; Δ{}
              let _t8 = call p _t7  ; Δ{}
              ret case _t10 of
              ret case _t8 of
            _ ->
            _ ->
          let _t4 = * big 2  ; Δ{}
          let _t4 = call rd "9223372036854775807"  ; Δ{}
          let _t5 = call p _t4  ; Δ{}
          let _t5 = call rd "9223372036854775807"  ; Δ{}
          let _t6 = - 0 _t5  ; Δ{}
          let _t7 = - _t6 1  ; Δ{}
          let _t8 = call rd "1"  ; Δ{}
          let _t9 = call row _t4 _t7 _t8  ; Δ{}
          ret case _t5 of
          ret case _t9 of
        _ ->
        _ ->
        let _t10 = * acc 10  ; Δ{}
        let _t11 = rtcall axion_str_at i s  ; Δ{}
        let _t12 = - _t11 48  ; Δ{}
        let _t13 = + _t10 _t12  ; Δ{}
        let _t9 = + i 1  ; Δ{}
        ret call readIntGo s _t9 _t13  ; Δ{} · makes Maybe$Int
        ret con Nothing  ; Δ{} · makes Maybe$Int
      drop _t0
      drop _t0 : Maybe$Int
      else
      let _t2 = - small 1  ; Δ{}
      let _t3 = call p _t2  ; Δ{}
      let _t3 = putStrLn "--"  ; Δ{}
      let _t4 = rtcall axion_str_at i s  ; Δ{}
      let _t5 = - _t4 48  ; Δ{}
      let _t6 = - 9223372036854775807 _t5  ; Δ{}
      let _t7 = div _t6 10  ; Δ{}
      let _t8 = > acc _t7  ; Δ{}
      ret - 0 1  ; Δ{}
      ret case _t3 of
      ret case _t3 of
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret if _t8 then
      ret n  ; Δ{n} · moves{n}
    Just n ->
    Nothing ->
    _ ->
    _ ->
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t3 = call isDigit _t2  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call readIntGo s 0 0  ; Δ{} · makes Maybe$Int
    ret con Just acc  ; Δ{} · makes Maybe$Int
    ret con Nothing  ; Δ{} · makes Maybe$Int
    ret if _t3 then
   --> axionc/tests/fixtures/int_arith.axi:11:14
   --> axionc/tests/fixtures/int_arith.axi:18:15
   --> axionc/tests/fixtures/int_arith.axi:19:6
   --> axionc/tests/fixtures/int_arith.axi:21:17
   --> axionc/tests/fixtures/int_arith.axi:22:17
   --> axionc/tests/fixtures/int_arith.axi:25:11
   --> axionc/tests/fixtures/int_arith.axi:26:11
   --> axionc/tests/fixtures/int_arith.axi:32:16
   --> axionc/tests/fixtures/int_arith.axi:39:28
   |
   |
   |
   |
   |
   |
   |
   |
   |
   |                            ^^^^^^^^^^^^^^^^^^^^^^^ write `-9223372036854775807` (`(-9223372036854775807)` as an argument)
   |                 ^^^^^ write `-k` (`(-k)` as an argument)
   |                 ^^^^^ write `-k` (`(-k)` as an argument)
   |                ^^^^^ write `-k` (`(-k)` as an argument)
   |               ^^^^^ write `-k` (`(-k)` as an argument)
   |              ^^^^^ write `-1` (`(-1)` as an argument)
   |           ^^^^^ write `-7` (`(-7)` as an argument)
   |           ^^^^^ write `-7` (`(-7)` as an argument)
   |      ^^^^^^^^^ write `-small` (`(-small)` as an argument)
  ; Δ{_t0}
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
  drop _t0 : String
  else
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t0  ; Δ{_t0}
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = + big 1  ; Δ{}
  let _t0 = - 0 9223372036854775807  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call readInt s  ; Δ{} · makes Maybe$Int
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = showInt n  ; Δ{} · makes String
  let _t1 = - _t0 1  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call p _t0  ; Δ{}
  let _t2 = call row 9223372036854775807 _t1 1  ; Δ{}
  ret _d1000000  ; Δ{}
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret case _t0 of
  ret case _t1 of
  ret case _t2 of
  ret if _dd0 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
11 |   Nothing -> 0 - 1
18 |   p (small * (0 - k))
19 |   p (0 - small)
21 |   p (div small (0 - k))
22 |   p (mod small (0 - k))
25 |   p (div (0 - 7) (2 * k))
26 |   p (mod (0 - 7) (2 * k))
32 |   p (shiftL k (0 - k))
39 |   row 9223372036854775807 (0 - 9223372036854775807 - 1) 1
<=$Int x y  =
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
hint[AX0925]: `0 - 1` is the literal `-1`
hint[AX0925]: `0 - 7` is the literal `-7`
hint[AX0925]: `0 - 7` is the literal `-7`
hint[AX0925]: `0 - 9223372036854775807` is the literal `-9223372036854775807`
hint[AX0925]: `0 - k` is `-k`
hint[AX0925]: `0 - k` is `-k`
hint[AX0925]: `0 - k` is `-k`
hint[AX0925]: `0 - k` is `-k`
hint[AX0925]: `0 - small` is `-small`
isDigit c  =
le$Int x y  =
main  =
p n  =
rd s  =
readInt s  =
readIntGo s i acc  =
row big small k  =

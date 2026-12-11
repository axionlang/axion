


                              ret putStrLn "void ok"  ; Δ{}
                            _ ->
                          drop _t19 : String
                          let _t17 = - 0 9  ; Δ{}
                          let _t18 = ffi abs _t17  ; Δ{}
                          let _t19 = showInt _t18  ; Δ{} · makes String
                          let _t20 = putStrLn _t19  ; Δ{_t19}
                          let u = ffi srand 2 [u32->void]  ; Δ{}
                          ret case _t20 of
                        _ ->
                      let _t16 = ffi srand 1 [u32->void]  ; Δ{}
                      ret case _t16 of
                    _ ->
                  drop _t14 : String
                  let _t13 = ffi ntohl 255 [u32->i32]  ; Δ{}
                  let _t14 = showInt _t13  ; Δ{} · makes String
                  let _t15 = putStrLn _t14  ; Δ{_t14}
                  ret case _t15 of
                _ ->
              drop _t11 : String
              let _t10 = ffi htons 69172 [u16->u16]  ; Δ{}
              let _t11 = showInt _t10  ; Δ{} · makes String
              let _t12 = putStrLn _t11  ; Δ{_t11}
              ret case _t12 of
            _ ->
          drop _t8 : String
          let _t7 = ffi htons 4660 [u16->u16]  ; Δ{}
          let _t8 = showInt _t7  ; Δ{} · makes String
          let _t9 = putStrLn _t8  ; Δ{_t8}
          ret case _t9 of
        _ ->
      drop _t5 : String
      let _t4 = ffi abs 4294967289 [i32->i32]  ; Δ{}
      let _t5 = showInt _t4  ; Δ{} · makes String
      let _t6 = putStrLn _t5  ; Δ{_t5}
      ret case _t6 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
   --> axionc/tests/fixtures/ffi_c_widths.axi:14:28
   --> axionc/tests/fixtures/ffi_c_widths.axi:20:7
   --> axionc/tests/fixtures/ffi_c_widths.axi:21:32
   |
   |
   |
   |                                ^^^^^ write `-9` (`(-9)` as an argument)
   |                            ^^^^^ write `-7` (`(-7)` as an argument)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t2 : String
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = - 0 7  ; Δ{}
  let _t1 = ffi abs _t0 [i32->i32]  ; Δ{}
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  ret case _t3 of
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
14 |   putStrLn (showInt (cAbs (0 - 7)))
20 |   let u = srand 2
21 |   putStrLn (showInt (cAbsWide (0 - 9)))
axion_drop_Array _p  =
axion_drop_List _p  =
hint[AX0922]: `u` is never used: it only orders an effect
hint[AX0925]: `0 - 7` is the literal `-7`
hint[AX0925]: `0 - 9` is the literal `-9`
main  =

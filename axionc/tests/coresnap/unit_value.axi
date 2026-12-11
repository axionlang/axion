










              ret putStrLn "unit ok"  ; Δ{}
            _ ->
          drop _t14
          drop _t18 : String
          let _t10 = call byCase _t9  ; Δ{}
          let _t11 = 0  ; Δ{}
          let _t12 = call byClause _t11  ; Δ{}
          let _t13 = + _t10 _t12  ; Δ{}
          let _t14 = closure lam$0  ; Δ{} · makes Closure
          let _t15 = 0  ; Δ{_t14}
          let _t16 = callclo _t14 _t15  ; Δ{_t14}
          let _t17 = + _t13 _t16  ; Δ{}
          let _t18 = showInt _t17  ; Δ{} · makes String
          let _t19 = putStrLn _t18  ; Δ{_t18}
          let _t9 = 0  ; Δ{}
          ret case _t19 of
        _ ->
      drop _t7 : String
      let _t5 = call nothing  ; Δ{}
      let _t6 = call after _t5 5  ; Δ{}
      let _t7 = showInt _t6  ; Δ{} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 2  ; Δ{}
      ret case _t8 of
      ret ffi srand k [u32->void]  ; Δ{}
    0 ->
    _ ->
    _ ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret ffi srand s [u32->void]  ; Δ{}
   --> axionc/tests/fixtures/unit_value.axi:32:7
   --> axionc/tests/fixtures/unit_value.axi:33:7
   --> axionc/tests/fixtures/unit_value.axi:34:7
   --> axionc/tests/fixtures/unit_value.axi:35:7
   --> axionc/tests/fixtures/unit_value.axi:36:42
   |
   |
   |
   |
   |
   |                                          ^^^^^^ write `-42` (`(-42)` as an argument)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
   |       ^ write the call as a statement of a `do` block (`x <- e` for a result you use)
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t3 : String
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = == on 1  ; Δ{}
  let _t0 = call seedIf 1 3  ; Δ{}
  let _t0 = callclo f x  ; Δ{}
  let _t1 = - 0 42  ; Δ{}
  let _t1 = callclo f y  ; Δ{}
  let _t2 = call after _t0 _t1  ; Δ{}
  let _t3 = showInt _t2  ; Δ{} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  let a = call seedIf 1 7  ; Δ{}
  let b = call seedIf 0 99  ; Δ{}
  let c = call pick 0  ; Δ{}
  let d = call pick 5  ; Δ{}
  ret 0  ; Δ{}
  ret 3  ; Δ{}
  ret callclo g _t0 _t1  ; Δ{}
  ret case _p0 of
  ret case _t4 of
  ret case k of
  ret case u of
  ret ffi abs n [i32->i32]  ; Δ{}
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
32 |   let a = seedIf 1 7
33 |   let b = seedIf 0 99
34 |   let c = pick 0
35 |   let d = pick 5
36 |   putStrLn (showInt (after (seedIf 1 3) (0 - 42)))
after u n  =
axion_drop_Array _p  =
axion_drop_List _p  =
byCase u  =
byClause _p0  =
hint[AX0922]: `a` is never used: it only orders an effect
hint[AX0922]: `b` is never used: it only orders an effect
hint[AX0922]: `c` is never used: it only orders an effect
hint[AX0922]: `d` is never used: it only orders an effect
hint[AX0925]: `0 - 42` is the literal `-42`
lam$0 [env ]_w0  =
main  =
nothing  =
on g f x y  =
pick k  =
seedIf on s  =

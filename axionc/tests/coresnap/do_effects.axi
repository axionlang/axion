






            ret call say 3  ; Δ{}
            ret call say 5  ; Δ{}
          _ ->
          _ ->
          drop _t10 : String
          let _d1000000 = putStrLn _t10  ; Δ{_t10}
          let _t10 = showInt _t9  ; Δ{} · makes String
          let _t9 = call lined 1  ; Δ{}
          ret _d1000000  ; Δ{}
        _ ->
        let _t2 = call say 2  ; Δ{}
        let _t2 = call say 7  ; Δ{}
        let _t3 = call say 4  ; Δ{}
        ret + _t2 1  ; Δ{}
        ret case _t2 of
        ret case _t3 of
      _ ->
      drop _t7 : String
      else
      let _t1 = < r 0  ; Δ{}
      let _t6 = call guarded 1  ; Δ{}
      let _t7 = showInt _t6  ; Δ{} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7}
      ret case _t8 of
      ret if _t1 then
      ret n  ; Δ{}
    _ ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call say 6  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call say 8  ; Δ{}
    ret call say 9  ; Δ{}
    ret case _t1 of
   --> axionc/tests/fixtures/do_effects.axi:36:37
   |
   |                                     ^^^^^ write `-1` (`(-1)` as an argument)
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
  drop _t4 : String
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = < x 0  ; Δ{}
  let _t0 = > x 0  ; Δ{}
  let _t0 = call pick 0  ; Δ{}
  let _t0 = call say 1  ; Δ{}
  let _t0 = showInt n  ; Δ{} · makes String
  let _t1 = - 0 1  ; Δ{}
  let _t1 = rtcall axion_eputs _t0  ; Δ{_t0}
  let _t2 = call pick _t1  ; Δ{}
  let _t3 = + _t0 _t2  ; Δ{}
  let _t4 = showInt _t3  ; Δ{} · makes String
  let _t5 = putStrLn _t4  ; Δ{_t4}
  ret case _t0 of
  ret case _t1 of
  ret case _t5 of
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
36 |   putStrLn (showInt (pick 0 + pick (0 - 1)))
axion_drop_Array _p  =
axion_drop_List _p  =
guarded x  =
hint[AX0925]: `0 - 1` is the literal `-1`
lined x  =
main  =
pick r  =
say n  =

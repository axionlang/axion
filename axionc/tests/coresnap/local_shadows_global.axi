









                  drop _t13 : String
                  let _d1000000 = putStrLn _t13  ; Δ{_t13}
                  let _t12 = call byClause 2 3  ; Δ{}
                  let _t13 = showInt _t12  ; Δ{} · makes String
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t10 : String
              let _t10 = showInt _t9  ; Δ{} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10}
              let _t9 = call byClause 0 5  ; Δ{}
              ret case _t11 of
            _ ->
          drop _t7 : String
          let _t6 = call byLet 1  ; Δ{}
          let _t7 = showInt _t6  ; Δ{} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _t1
      drop _t1 : Maybe$Int
      drop _t4 : String
      let _t3 = call byCase 2  ; Δ{}
      let _t4 = showInt _t3  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret + say$90001 1  ; Δ{say$90001}
      ret 0  ; Δ{}
      ret case _t5 of
    Just say$90001 ->
    Nothing ->
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call say _p1  ; Δ{}
    ret + _p1 1  ; Δ{}
    ret + _t1 _p0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{_t1}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  drop _t1 : String
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = * say$90002 3  ; Δ{}
  let _t0 = == _p0 0  ; Δ{}
  let _t0 = call byLambda 1  ; Δ{}
  let _t0 = call say x  ; Δ{}
  let _t0 = closure lam$0  ; Δ{} · makes Closure
  let _t1 = callclo _t0 x  ; Δ{_t0}
  let _t1 = con Just x  ; Δ{} · makes Maybe$Int
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t2 = call say x  ; Δ{}
  let _t2 = case _t1 of
  let _t2 = putStrLn _t1  ; Δ{_t1}
  let say$90002 = + x 2  ; Δ{}
  ret * n 10  ; Δ{}
  ret + _t0 _t2  ; Δ{say$90001}
  ret + _t1 _t2  ; Δ{}
  ret + say$90000 9  ; Δ{}
  ret call say _t0  ; Δ{}
  ret case _t2 of
  ret if _dd0 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
byCase x  =
byClause _p0 _p1  =
byLambda x  =
byLet x  =
lam$0 [env ]say$90000  =
main  =
say n  =

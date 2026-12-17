









          ret putStrLn "after"  ; Δ{}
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
      drop _t3 : String
      else
      let _t2 = mod 7 z  ; Δ{}
      let _t3 = showInt _t2  ; Δ{} · makes String
      let _t4 = putStrLn _t3  ; Δ{_t3}
      let _t4 = rtcall axion_str_at i s  ; Δ{}
      let _t5 = - _t4 48  ; Δ{}
      let _t6 = - 9223372036854775807 _t5  ; Δ{}
      let _t7 = div _t6 10  ; Δ{}
      let _t8 = > acc _t7  ; Δ{}
      ret 1  ; Δ{}
      ret case _t4 of
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret if _t8 then
      ret n  ; Δ{n} · moves{n}
    Just n ->
    Nothing ->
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
  else
  else
  else
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call readInt "0"  ; Δ{} · makes Maybe$Int
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = putStrLn "before"  ; Δ{}
  let z = case _t0 of
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret case _t1 of
  ret if _dd0 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
<=$Int x y  =
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
isDigit c  =
le$Int x y  =
main  =
readInt s  =
readIntGo s i acc  =

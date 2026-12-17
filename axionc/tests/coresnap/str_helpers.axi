

























                                        ret 1  ; Δ{}
                                        ret 1  ; Δ{}
                                      drop _t29 : String
                                      else
                                      let _d1000000 = putStrLn _t29  ; Δ{_t29}
                                      let _t27 = 0  ; Δ{}
                                      let _t28 = if _t27 then
                                      let _t29 = call show$Bool _t28  ; Δ{} · makes String
                                      ret _d1000000  ; Δ{}
                                    _ ->
                                    ret 0  ; Δ{}
                                    ret 0  ; Δ{}
                                  drop _t25 : String
                                  else
                                  let _t23 = 1  ; Δ{}
                                  let _t24 = if _t23 then
                                  let _t25 = call show$Bool _t24  ; Δ{} · makes String
                                  let _t26 = putStrLn _t25  ; Δ{_t25}
                                  ret case _t26 of
                                _ ->
                              drop _t21 : String
                              let _t21 = call baseName "a/b/c"  ; Δ{} · makes String
                              let _t22 = putStrLn _t21  ; Δ{_t21}
                              ret case _t22 of
                            _ ->
                          drop _t19 : String
                          let _t19 = call dirName "a/b/c"  ; Δ{} · makes String
                          let _t20 = putStrLn _t19  ; Δ{_t19}
                          ret case _t20 of
                        _ ->
                      drop _t17 : String
                      let _t16 = call readInt "4x"  ; Δ{} · makes Maybe$Int
                      let _t17 = call show$Maybe$Int$own0 _t16  ; Δ{_t16} · moves{_t16} · makes String
                      let _t18 = putStrLn _t17  ; Δ{_t17}
                      ret case _t18 of
                    _ ->
                  drop _t14 : String
                  let _t13 = call readInt "42"  ; Δ{} · makes Maybe$Int
                  let _t14 = call show$Maybe$Int$own0 _t13  ; Δ{_t13} · moves{_t13} · makes String
                  let _t15 = putStrLn _t14  ; Δ{_t14}
                  ret case _t15 of
                _ ->
              drop _t11 : String
              let _t10 = call isDigit 53  ; Δ{}
              let _t11 = call show$Bool _t10  ; Δ{} · makes String
              let _t12 = putStrLn _t11  ; Δ{_t11}
              ret case _t12 of
            _ ->
          drop _t8 : String
          let _t7 = call hasSuffix "oo" "foo"  ; Δ{}
          let _t8 = call show$Bool _t7  ; Δ{} · makes String
          let _t9 = putStrLn _t8  ; Δ{_t8}
          ret case _t9 of
        _ ->
        let _t10 = * acc 10  ; Δ{}
        let _t11 = rtcall axion_str_at i s  ; Δ{}
        let _t12 = - _t11 48  ; Δ{}
        let _t13 = + _t10 _t12  ; Δ{}
        let _t9 = + i 1  ; Δ{}
        ret 1  ; Δ{}
        ret == c 13  ; Δ{}
        ret call readIntGo s _t9 _t13  ; Δ{} · makes Maybe$Int
        ret con Nothing  ; Δ{} · makes Maybe$Int
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t5 : String
      drop x
      drop x
      else
      else
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _d1000000 = rtcall axion_strcat _t0 _t1  ; Δ{_t0 _t1} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{a0} · makes String
      let _t0 = rtcall axion_strcat "Just" " "  ; Δ{} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0 a0} · moves{a0} · makes String
      let _t1 = call showArg$Int a0  ; Δ{_t0} · makes String
      let _t2 = == c 10  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = + i 1  ; Δ{}
      let _t4 = - j 1  ; Δ{}
      let _t4 = call hasPrefix "fo" "foo"  ; Δ{}
      let _t4 = rtcall axion_str_at i s  ; Δ{}
      let _t5 = + i 1  ; Δ{}
      let _t5 = - _t4 48  ; Δ{}
      let _t5 = call show$Bool _t4  ; Δ{} · makes String
      let _t6 = - 9223372036854775807 _t5  ; Δ{}
      let _t6 = putStrLn _t5  ; Δ{_t5}
      let _t7 = div _t6 10  ; Δ{}
      let _t8 = > acc _t7  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret "Nothing"  ; Δ{}
      ret 1  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret call lastIndex c s _t4 i  ; Δ{}
      ret call lastIndex c s _t5 best  ; Δ{}
      ret call trimEnd s _t4  ; Δ{}
      ret call trimStart s _t4  ; Δ{}
      ret case _t6 of
      ret con Nothing  ; Δ{} · makes Maybe$Int
      ret i  ; Δ{}
      ret if _t2 then
      ret if _t8 then
      ret j  ; Δ{}
    Just a0 ->
    Just a0 ->
    Nothing ->
    Nothing ->
    _ ->
    drop _t4 : String
    drop _t7 : String
    else
    else
    else
    else
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = + k 1  ; Δ{}
    let _t1 = - j 1  ; Δ{}
    let _t1 = == c 9  ; Δ{}
    let _t2 = rtcall axion_str_at _t1 s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t2 = rtcall axion_str_len s  ; Δ{}
    let _t3 = - _t2 k  ; Δ{}
    let _t3 = == _t2 c  ; Δ{}
    let _t3 = call isDigit _t2  ; Δ{}
    let _t3 = call isSpace _t2  ; Δ{}
    let _t3 = call isSpace _t2  ; Δ{}
    let _t3 = rtcall axion_str_len p  ; Δ{}
    let _t3 = rtcall axion_str_len s  ; Δ{}
    let _t4 = - _t3 1  ; Δ{}
    let _t4 = rtcall axion_str_len q  ; Δ{}
    let _t4 = rtcall axion_substr 0 _t3 s  ; Δ{} · makes String
    let _t5 = - _t3 _t4  ; Δ{}
    let _t5 = rtcall axion_str_cmp _t4 p  ; Δ{_t4}
    let _t6 = rtcall axion_str_len q  ; Δ{}
    let _t7 = rtcall axion_substr _t5 _t6 s  ; Δ{} · makes String
    let _t8 = rtcall axion_str_cmp _t7 q  ; Δ{_t7}
    ret "."  ; Δ{}
    ret "false"  ; Δ{}
    ret "true"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t5 0  ; Δ{}
    ret == _t8 0  ; Δ{}
    ret == x y  ; Δ{}
    ret best  ; Δ{}
    ret call <=$Int c 57  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call readIntGo s 0 0  ; Δ{} · makes Maybe$Int
    ret con Just acc  ; Δ{} · makes Maybe$Int
    ret con Nothing  ; Δ{} · makes Maybe$Int
    ret i  ; Δ{}
    ret if _t1 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret j  ; Δ{}
    ret rtcall axion_strcat s ""  ; Δ{} · makes String
    ret rtcall axion_substr 0 k s  ; Δ{} · makes String
    ret rtcall axion_substr _t1 _t4 s  ; Δ{} · makes String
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
  drop _t2 : String
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  else
  let _dd0 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = - 0 1  ; Δ{}
  let _t0 = - 0 1  ; Δ{}
  let _t0 = < k 0  ; Δ{}
  let _t0 = < k 0  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = == c 32  ; Δ{}
  let _t0 = > j 0  ; Δ{}
  let _t0 = call >=$Int c 48  ; Δ{}
  let _t0 = call trim "  ab  "  ; Δ{} · makes String
  let _t0 = call trimStart s 0  ; Δ{}
  let _t0 = rtcall axion_str_len p  ; Δ{}
  let _t0 = rtcall axion_str_len q  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = < i _t0  ; Δ{}
  let _t1 = == _t0 0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call lastIndex 47 s 0 _t0  ; Δ{}
  let _t1 = call lastIndex 47 s 0 _t0  ; Δ{}
  let _t1 = rtcall axion_str_len _t0  ; Δ{_t0}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t1 = rtcall axion_str_len s  ; Δ{}
  let _t2 = > _t0 _t1  ; Δ{}
  let _t2 = > _t0 _t1  ; Δ{}
  let _t2 = call show$Int _t1  ; Δ{} · makes String
  let _t2 = call trimEnd s _t1  ; Δ{}
  let _t3 = call trimStart s 0  ; Δ{}
  let _t3 = putStrLn _t2  ; Δ{_t2}
  let _t4 = - _t2 _t3  ; Δ{}
  ret call baseAfter s _t1  ; Δ{} · makes String
  ret call dirBefore s _t1  ; Δ{} · makes String
  ret call le$Int x y  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret case _t3 of
  ret case x of
  ret case x of
  ret if _dd0 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret if x then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_substr _t0 _t4 s  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
<=$Int x y  =
>=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_Maybe$Int _p  =
baseAfter s k  =
baseName s  =
dirBefore s k  =
dirName s  =
hasPrefix p s  =
hasSuffix q s  =
isDigit c  =
isSpace c  =
lastIndex c s i best  =
le$Int x y  =
main  =
readInt s  =
readIntGo s i acc  =
show$Bool x  =
show$Int x  =
show$Maybe$Int x  =
show$Maybe$Int$own0 x  =
showArg$Int x  =
trim s  =
trimEnd s j  =
trimStart s i  =

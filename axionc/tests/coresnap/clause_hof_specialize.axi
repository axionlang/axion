
























                                  drop _t41 : String
                                  drop ss : List$String
                                  let _d1000000 = putStrLn _t41  ; Δ{_t41}
                                  let _t40 = call length ss  ; Δ{ss}
                                  let _t41 = showInt _t40  ; Δ{} · makes String
                                  ret _d1000000  ; Δ{}
                                _ ->
                              drop _t38 : String
                              let _t35 = call firstLen$$myLen ss  ; Δ{ss}
                              let _t36 = call firstLen$$strLen$fn ss  ; Δ{ss}
                              let _t37 = + _t35 _t36  ; Δ{ss}
                              let _t38 = showInt _t37  ; Δ{ss} · makes String
                              let _t39 = putStrLn _t38  ; Δ{_t38 ss}
                              ret case _t39 of
                            _ ->
                          drop _t33 : String
                          let _t30 = call weigh$$myLen 4 ss  ; Δ{ss}
                          let _t31 = call weigh$$strLen$fn 1 ss  ; Δ{ss}
                          let _t32 = + _t30 _t31  ; Δ{ss}
                          let _t33 = showInt _t32  ; Δ{ss} · makes String
                          let _t34 = putStrLn _t33  ; Δ{_t33 ss}
                          ret case _t34 of
                        _ ->
                      drop _t28 : String
                      let _t25 = call countIf$$hoflam12 ss  ; Δ{ss}
                      let _t26 = call countIf$$hoflam14 ss  ; Δ{ss}
                      let _t27 = + _t25 _t26  ; Δ{ss}
                      let _t28 = showInt _t27  ; Δ{ss} · makes String
                      let _t29 = putStrLn _t28  ; Δ{_t28 ss}
                      ret case _t29 of
                    _ ->
                  drop _t23 : String
                  let _t20 = call sumWith$$plus 1 ss  ; Δ{ss}
                  let _t21 = call sumWith$$plus 2 ss  ; Δ{ss}
                  let _t22 = + _t20 _t21  ; Δ{ss}
                  let _t23 = showInt _t22  ; Δ{ss} · makes String
                  let _t24 = putStrLn _t23  ; Δ{_t23 ss}
                  ret case _t24 of
                _ ->
              drop _t18 : String
              let _t17 = call sumWith$$hoflamcap0 k ss  ; Δ{ss}
              let _t18 = showInt _t17  ; Δ{ss} · makes String
              let _t19 = putStrLn _t18  ; Δ{_t18 ss}
              ret case _t19 of
            _ ->
            let _t1 = call countIf$$hoflam12 xs  ; Δ{}
            let _t1 = call countIf$$hoflam14 xs  ; Δ{}
            ret + 1 _t1  ; Δ{}
            ret + 1 _t1  ; Δ{}
            ret call countIf$$hoflam12 xs  ; Δ{}
            ret call countIf$$hoflam14 xs  ; Δ{}
          drop _t15 : String
          else
          else
          let _t1 = call hoflam10 x  ; Δ{}
          let _t1 = call hoflamcap0 _p0 x  ; Δ{}
          let _t1 = call myLen x  ; Δ{}
          let _t1 = call plus _p0 x  ; Δ{}
          let _t1 = call strLen$fn x  ; Δ{}
          let _t1 = call weigh$$myLen$go x  ; Δ{}
          let _t1 = call weigh$$strLen$fn$go x  ; Δ{}
          let _t14 = call sumWith$$hoflam10 ss  ; Δ{ss}
          let _t15 = showInt _t14  ; Δ{ss} · makes String
          let _t16 = putStrLn _t15  ; Δ{_t15 ss}
          let _t2 = call hoflam12 x  ; Δ{}
          let _t2 = call hoflam14 x  ; Δ{}
          let _t2 = call sumWith$$hoflam10 xs  ; Δ{}
          let _t2 = call sumWith$$hoflamcap0 _p0 xs  ; Δ{}
          let _t2 = call sumWith$$myLen xs  ; Δ{}
          let _t2 = call sumWith$$plus _p0 xs  ; Δ{}
          let _t2 = call sumWith$$strLen$fn xs  ; Δ{}
          let _t2 = call weigh$$myLen _p0 xs  ; Δ{}
          let _t2 = call weigh$$strLen$fn _p0 xs  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret + _t1 _t2  ; Δ{}
          ret case _t16 of
          ret if _t2 then
          ret if _t2 then
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        Cons x xs ->
        _ ->
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 0  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret 1  ; Δ{}
        ret call myLen x  ; Δ{}
        ret call strLen$fn x  ; Δ{}
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons _ _ ->
      Cons x _t0 ->
      Cons x _t0 ->
      Nil ->
      Nil ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      _ ->
      drop _t12 : String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t10 = call sumWith$$strLen$fn ss  ; Δ{ss}
      let _t11 = + _t9 _t10  ; Δ{ss}
      let _t12 = showInt _t11  ; Δ{ss} · makes String
      let _t13 = putStrLn _t12  ; Δ{_t12 ss}
      let _t9 = call sumWith$$strLen$fn ss  ; Δ{ss}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret 1  ; Δ{}
      ret case _p0 of
      ret case _p0 of
      ret case _p0 of
      ret case _p0 of
      ret case _p0 of
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _p1 of
      ret case _t13 of
      ret rtcall axion_contract_fail "axion: no clause of 'countIf' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'countIf' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'firstLen' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'firstLen' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'sumWith' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'sumWith' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'sumWith' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'sumWith' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'sumWith' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'weigh' matched the arguments"  ; Δ{}
      ret rtcall axion_contract_fail "axion: no clause of 'weigh' matched the arguments"  ; Δ{}
    Cons _ _ ->
    Cons _ _ ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
    _ ->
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
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = case _p0 of
    let _t2 = case _p0 of
    let _t3 = case _p0 of
    let _t3 = case _p0 of
    let _t3 = case _p0 of
    let _t3 = case _p0 of
    let _t3 = case _p0 of
    let _t3 = case _p1 of
    let _t3 = case _p1 of
    let _t3 = case _p1 of
    let _t3 = case _p1 of
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _p0  ; Δ{}
    ret _p0  ; Δ{}
    ret case _p0 of
    ret case _p0 of
    ret if _t2 then
    ret if _t2 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
    ret if _t3 then
  ; Δ{ss}
  ; Δ{ss}
  ; Δ{ss}
  ; Δ{ss}
  ; Δ{ss}
  ; Δ{ss}
  ; Δ{ss}
  ; Δ{ss}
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
  drop _t7 : String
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
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _t0 = call myLen y  ; Δ{}
  let _t0 = call strLen$fn y  ; Δ{}
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p0 of
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = case _p1 of
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t0 = showInt 123  ; Δ{} · makes String
  let _t1 = case _p0 of
  let _t1 = case _p0 of
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t2 = con Cons "" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
  let _t4 = call sumWith$$myLen ss  ; Δ{ss}
  let _t5 = call sumWith$$myLen ss  ; Δ{ss}
  let _t6 = + _t4 _t5  ; Δ{ss}
  let _t7 = showInt _t6  ; Δ{ss} · makes String
  let _t8 = putStrLn _t7  ; Δ{_t7 ss}
  let k = 10  ; Δ{ss}
  let ss = con Cons "ab" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  ret * _t0 2  ; Δ{}
  ret * _t0 2  ; Δ{}
  ret * _t0 3  ; Δ{}
  ret + _t0 k  ; Δ{}
  ret + _t0 n  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret > _t0 1  ; Δ{}
  ret case _t8 of
  ret case xs of
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_len s  ; Δ{}
  ret rtcall axion_str_len x0  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
countIf$$hoflam12 _p0  =
countIf$$hoflam14 _p0  =
firstLen$$myLen _p0  =
firstLen$$strLen$fn _p0  =
hoflam10 s  =
hoflam12 s  =
hoflam14 s  =
hoflamcap0 k s  =
length xs  =
main  =
myLen s  =
plus n s  =
strLen$fn x0  =
sumWith$$hoflam10 _p0  =
sumWith$$hoflamcap0 _p0 _p1  =
sumWith$$myLen _p0  =
sumWith$$plus _p0 _p1  =
sumWith$$strLen$fn _p0  =
weigh$$myLen _p0 _p1  =
weigh$$myLen$go y  =
weigh$$strLen$fn _p0 _p1  =
weigh$$strLen$fn$go y  =

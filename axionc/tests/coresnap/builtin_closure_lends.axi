












                          drop _t27 : String
                          drop ss : List$String
                          let _d1000000 = putStrLn _t27  ; Δ{_t27}
                          let _t26 = call length ss  ; Δ{ss}
                          let _t27 = showInt _t26  ; Δ{} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t24 : String
                      let _t22 = call map$$strLen$fn ss  ; Δ{ss} · makes List$Int
                      let _t23 = call sum$own0 _t22  ; Δ{_t22 ss} · moves{_t22}
                      let _t24 = showInt _t23  ; Δ{ss} · makes String
                      let _t25 = putStrLn _t24  ; Δ{_t24 ss}
                      ret case _t25 of
                    _ ->
                  drop _t17 : List$Int
                  drop _t19 : String
                  let _t17 = call map$$strLen$fn ss  ; Δ{ss} · makes List$Int
                  let _t18 = call length _t17  ; Δ{_t17 ss}
                  let _t19 = showInt _t18  ; Δ{ss} · makes String
                  let _t20 = putStrLn _t19  ; Δ{_t19 ss}
                  ret case _t20 of
                _ ->
              drop _t14 : String
              let _t13 = call sumWith$$strCmp$fn "b" ss  ; Δ{ss}
              let _t14 = showInt _t13  ; Δ{ss} · makes String
              let _t15 = putStrLn _t14  ; Δ{_t14 ss}
              ret case _t15 of
            _ ->
          drop _t11 : String
          let _t10 = call sumWith$$strCmp$fn "b" ss  ; Δ{ss}
          let _t11 = showInt _t10  ; Δ{ss} · makes String
          let _t12 = putStrLn _t11  ; Δ{_t11 ss}
          ret case _t12 of
        _ ->
      drop _t8 : String
      drop xs
      drop xs : List$Int
      let _t0 = call length ys  ; Δ{}
      let _t0 = call strCmp$fn _cap0 x  ; Δ{}
      let _t0 = call strLen$fn x  ; Δ{}
      let _t0 = call strLen$fn y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t1 = call map$$strLen$fn ys  ; Δ{} · makes List$Int
      let _t1 = call sumWith$$strCmp$fn _cap0 rest  ; Δ{}
      let _t1 = call sumWith$$strLen$fn rest  ; Δ{}
      let _t7 = call sumWith$$strLen$fn ss  ; Δ{ss}
      let _t8 = showInt _t7  ; Δ{ss} · makes String
      let _t9 = putStrLn _t8  ; Δ{_t8 ss}
      ret + 1 _t0  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + _t0 _t1  ; Δ{}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t9 of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
    Cons x rest ->
    Cons x rest ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  --> axionc/tests/fixtures/builtin_closure_lends.axi:6:16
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
  = help: `foldr (\x r -> …) … xs` reads (or consumes) the list the same way, natively too
  drop _t5 : String
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = showInt 123  ; Δ{} · makes String
  let _t1 = con Nil  ; Δ{_t0} · makes List$String
  let _t2 = con Cons "" _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$String
  let _t3 = con Cons _t0 _t2  ; Δ{_t0 _t2} · moves{_t0 _t2} · makes List$String
  let _t4 = call sumWith$$strLen$fn ss  ; Δ{ss}
  let _t5 = showInt _t4  ; Δ{ss} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5 ss}
  let ss = con Cons "ab" _t3  ; Δ{_t3} · moves{_t3} · makes List$String
  ret case _t6 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_cmp x0 x1  ; Δ{}
  ret rtcall axion_str_len x0  ; Δ{}
  |
  |                ^ this is `foldr` with a function of the element and the rest's result
6 | sumWith f xs = case xs of
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
hint[AX0927]: `sumWith` walks its list as the prelude's `foldr` does
length xs  =
main  =
map$$strLen$fn xs  =
strCmp$fn x0 x1  =
strLen$fn x0  =
sum xs  =
sum$own0 xs  =
sumWith$$strCmp$fn _cap0 xs  =
sumWith$$strLen$fn xs  =

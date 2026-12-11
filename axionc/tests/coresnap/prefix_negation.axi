















                                          drop _t48 : List$String
                                          drop _t49 : String
                                          let _d1000000 = putStrLn _t49  ; Δ{_t49}
                                          let _t36 = call strIndex 61 "key=value"  ; Δ{}
                                          let _t37 = call show$Int _t36  ; Δ{} · makes String
                                          let _t38 = call strIndex 61 "none"  ; Δ{_t37}
                                          let _t39 = call show$Int _t38  ; Δ{_t37} · makes String
                                          let _t40 = call strFind "lue" "key=value"  ; Δ{_t37 _t39}
                                          let _t41 = call show$Int _t40  ; Δ{_t37 _t39} · makes String
                                          let _t42 = call strFind "abcd" "abc"  ; Δ{_t37 _t39 _t41}
                                          let _t43 = call show$Int _t42  ; Δ{_t37 _t39 _t41} · makes String
                                          let _t44 = con Nil  ; Δ{_t37 _t39 _t41 _t43} · makes List$String
                                          let _t45 = con Cons _t43 _t44  ; Δ{_t37 _t39 _t41 _t43 _t44} · moves{_t43 _t44} · makes List$String
                                          let _t46 = con Cons _t41 _t45  ; Δ{_t37 _t39 _t41 _t45} · moves{_t41 _t45} · makes List$String
                                          let _t47 = con Cons _t39 _t46  ; Δ{_t37 _t39 _t46} · moves{_t39 _t46} · makes List$String
                                          let _t48 = con Cons _t37 _t47  ; Δ{_t37 _t47} · moves{_t37 _t47} · makes List$String
                                          let _t49 = rtcall axion_str_join " " _t48  ; Δ{_t48} · makes String
                                          ret _d1000000  ; Δ{}
                                        _ ->
                                      drop _t34 : String
                                      let _t33 = - p 1  ; Δ{}
                                      let _t34 = call show$Int _t33  ; Δ{} · makes String
                                      let _t35 = putStrLn _t34  ; Δ{_t34}
                                      ret case _t35 of
                                    _ ->
                                  drop _t31 : String
                                  let _t29 = - 0 p  ; Δ{}
                                  let _t30 = call negI _t29  ; Δ{}
                                  let _t31 = call show$Int _t30  ; Δ{} · makes String
                                  let _t32 = putStrLn _t31  ; Δ{_t31}
                                  ret case _t32 of
                                _ ->
                              drop _t27 : String
                              let _t25 = - 0 p  ; Δ{}
                              let _t26 = - 10 _t25  ; Δ{}
                              let _t27 = call show$Int _t26  ; Δ{} · makes String
                              let _t28 = putStrLn _t27  ; Δ{_t27}
                              ret case _t28 of
                            _ ->
                          drop _t21 : Integer
                          drop _t22 : Integer
                          drop _t23 : String
                          drop b : Integer
                          let _t21 = rtcall axion_bignum_from_i64 0  ; Δ{b} · makes Integer
                          let _t22 = rtcall axion_bignum_sub _t21 b  ; Δ{_t21 b} · makes Integer
                          let _t23 = call show$Integer _t22  ; Δ{_t22} · makes String
                          let _t24 = putStrLn _t23  ; Δ{_t23}
                          ret case _t24 of
                        _ ->
                      drop _t19 : String
                      let _t18 = -. -0f z  ; Δ{b}
                      let _t19 = call show$Float _t18  ; Δ{b} · makes String
                      let _t20 = putStrLn _t19  ; Δ{_t19 b}
                      ret case _t20 of
                    _ ->
                  drop _t16 : String
                  let _t15 = call negF 2.5f  ; Δ{b}
                  let _t16 = call show$Float _t15  ; Δ{b} · makes String
                  let _t17 = putStrLn _t16  ; Δ{_t16 b}
                  ret case _t17 of
                _ ->
              drop _t13 : String
              let _t12 = call absI -4  ; Δ{b}
              let _t13 = call show$Int _t12  ; Δ{b} · makes String
              let _t14 = putStrLn _t13  ; Δ{_t13 b}
              ret case _t14 of
            _ ->
          drop _t10 : String
          let _t10 = call show$Int _t9  ; Δ{b} · makes String
          let _t11 = putStrLn _t10  ; Δ{_t10 b}
          let _t8 = + p 1  ; Δ{b}
          let _t9 = - 0 _t8  ; Δ{b}
          ret case _t11 of
        _ ->
      drop _t6 : String
      let _t3 = * p 3  ; Δ{b}
      let _t4 = + i 1  ; Δ{}
      let _t4 = - 0 _t3  ; Δ{b}
      let _t5 = + _t4 1  ; Δ{b}
      let _t6 = call show$Int _t5  ; Δ{b} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6 b}
      let _t8 = + i 1  ; Δ{}
      ret call strFindFrom n s _t8  ; Δ{}
      ret call strIndexFrom c s _t4  ; Δ{}
      ret case _t7 of
      ret i  ; Δ{}
      ret i  ; Δ{}
    _ ->
    drop _t5 : String
    else
    else
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t2 = rtcall axion_str_at i s  ; Δ{}
    let _t3 = == _t2 c  ; Δ{}
    let _t4 = rtcall axion_str_len n  ; Δ{}
    let _t5 = rtcall axion_substr i _t4 s  ; Δ{} · makes String
    let _t6 = rtcall axion_str_cmp _t5 n  ; Δ{_t5}
    let _t7 = == _t6 0  ; Δ{}
    ret - 0 x  ; Δ{}
    ret -1  ; Δ{}
    ret -1  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret if _t3 then
    ret if _t7 then
    ret x  ; Δ{}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
  ; Δ{b}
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
  drop _t1 : String
  else
  else
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _t0 = < x 0  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call negI p  ; Δ{b}
  let _t0 = rtcall axion_str_len n  ; Δ{}
  let _t0 = rtcall axion_str_len s  ; Δ{}
  let _t1 = + i _t0  ; Δ{}
  let _t1 = call >=$Int i _t0  ; Δ{}
  let _t1 = call show$Int _t0  ; Δ{b} · makes String
  let _t2 = putStrLn _t1  ; Δ{_t1 b}
  let _t2 = rtcall axion_str_len s  ; Δ{}
  let _t3 = > _t1 _t2  ; Δ{}
  let b = rtcall axion_bignum_from_str "123456789012345678901234567890"  ; Δ{} · makes Integer
  let p = 7  ; Δ{}
  let z = 0f  ; Δ{}
  ret - 0 p  ; Δ{}
  ret -. -0f x  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call strFindFrom n s 0  ; Δ{}
  ret call strIndexFrom c s 0  ; Δ{}
  ret case _t2 of
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_to_string x  ; Δ{} · makes String
  ret rtcall axion_show_float x  ; Δ{} · makes String
  ret showInt x  ; Δ{} · makes String
>=$Int x y  =
absI x  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
le$Int x y  =
main  =
negF x  =
negI p  =
show$Float x  =
show$Int x  =
show$Integer x  =
strFind n s  =
strFindFrom n s i  =
strIndex c s  =
strIndexFrom c s i  =

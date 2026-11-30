








                  drop _t19 : List$Int
                  drop _t21 : List$Int
                  drop _t22 : List$Int
                  drop _t24 : List$Int
                  drop _t27 : String
                  drop b : Array$List$Int
                  let _d1000000 = putStrLn _t27  ; Δ{_t27}
                  let _t17 = con Nil  ; Δ{} · makes List$Int
                  let _t18 = con Cons 2 _t17  ; Δ{_t17} · moves{_t17} · makes List$Int
                  let _t19 = con Cons 1 _t18  ; Δ{_t18} · moves{_t18} · makes List$Int
                  let _t20 = con Nil  ; Δ{a} · makes List$Int
                  let _t21 = con Cons 7 _t20  ; Δ{_t20 a} · moves{_t20} · makes List$Int
                  let _t22 = call axion_arrop_get$List$Int b 0  ; Δ{b} · makes List$Int
                  let _t23 = call sum _t22  ; Δ{_t22 b}
                  let _t24 = call axion_arrop_get$List$Int b 1  ; Δ{b} · makes List$Int
                  let _t25 = call sum _t24  ; Δ{_t24}
                  let _t26 = + _t23 _t25  ; Δ{}
                  let _t27 = showInt _t26  ; Δ{} · makes String
                  let a = call axion_arrop_new$List$Int 2 _t19  ; Δ{_t19} · makes Array$List$Int
                  let b = call axion_arrop_set$List$Int a 1 _t21  ; Δ{_t21 a} · moves{a} · makes Array$List$Int
                  ret _d1000000  ; Δ{}
                _ ->
              drop _t15 : String
              drop ys : List$Int
              let _t13 = con Nil  ; Δ{} · makes List$Int
              let _t14 = call length ys  ; Δ{ys}
              let _t15 = showInt _t14  ; Δ{} · makes String
              let _t16 = putStrLn _t15  ; Δ{_t15}
              let ys = con Cons 9 _t13  ; Δ{_t13} · moves{_t13} · makes List$Int
              ret case _t16 of
            _ ->
          drop _t11 : String
          drop xs : List$Int
          let _t10 = call length xs  ; Δ{xs}
          let _t11 = showInt _t10  ; Δ{} · makes String
          let _t12 = putStrLn _t11  ; Δ{_t11}
          let _t8 = con Nil  ; Δ{} · makes List$Int
          let _t9 = con Cons 4 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
          let m = 3  ; Δ{}
          let xs = con Cons m _t9  ; Δ{_t9} · moves{_t9} · makes List$Int
          ret case _t12 of
        _ ->
      drop _t4 : Integer
      drop _t5 : Integer
      drop _t6 : String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t4 = rtcall axion_bignum_from_i64 7  ; Δ{} · makes Integer
      let _t5 = call big _t4  ; Δ{_t4} · makes Integer
      let _t6 = rtcall axion_bignum_to_string _t5  ; Δ{_t5} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret + 1 _t0  ; Δ{}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t7 of
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    _ ->
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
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
  drop _t0 : Integer
  drop _t0 : Integer
  drop _t1 : Integer
  drop _t2 : String
  drop n : Integer
  else
  else
  let _d1000000 = rtcall axion_bignum_mul k _t0  ; Δ{_t0} · makes Integer
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _i = - _n 1  ; Δ{}
  let _n = rtcall axion_array_len _p  ; Δ{}
  let _t0 = call big$scale  ; Δ{} · makes Integer
  let _t0 = rtcall axion_bignum_from_str "100000000000000000000"  ; Δ{n} · makes Integer
  let _t1 = rtcall axion_bignum_mul n _t0  ; Δ{_t0 n} · makes Integer
  let _t2 = rtcall axion_bignum_to_string _t1  ; Δ{_t1} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  let n = rtcall axion_bignum_from_i64 5  ; Δ{} · makes Integer
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_arrop_dropfrom$List$Int _p _i  ; Δ{}
  ret case _t3 of
  ret case xs of
  ret case xs of
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_from_i64 1000000000000  ; Δ{} · makes Integer
axion_drop_Array _p  =
axion_drop_Array$List$Int _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
big k  =
big$scale  =
length xs  =
main  =
sum xs  =

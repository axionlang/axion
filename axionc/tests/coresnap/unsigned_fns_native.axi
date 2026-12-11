



















                          drop _t20 : String
                          let _d1000000 = putStrLn _t20  ; Δ{_t20}
                          let _t19 = call mkAdder 4 5  ; Δ{}
                          let _t20 = showInt _t19  ; Δ{} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t17 : String
                      let _t15 = con Nil  ; Δ{} · makes List$String
                      let _t16 = con Cons "w" _t15  ; Δ{_t15} · moves{_t15} · makes List$String
                      let _t17 = call firstWord$own0 _t16  ; Δ{_t16} · moves{_t16} · makes String
                      let _t18 = putStrLn _t17  ; Δ{_t17}
                      ret case _t18 of
                    _ ->
                  drop _t13 : String
                  drop a : Array$String
                  let _t12 = call axion_arrop_new$String 2 "a"  ; Δ{} · makes Array$String
                  let _t13 = call axion_arrop_get$String a 0  ; Δ{a} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13}
                  let a = call swap0 _t12  ; Δ{_t12} · moves{_t12} · makes Array$String
                  ret case _t14 of
                _ ->
                ret "even"  ; Δ{}
                ret "odd"  ; Δ{}
              else
              let _t10 = if _t9 then
              let _t11 = putStrLn _t10  ; Δ{}
              let _t9 = call isEven 10  ; Δ{}
              ret case _t11 of
            _ ->
          drop _t7 : String
          let _t6 = con P "k" 3  ; Δ{} · makes P
          let _t7 = call label$own0 _t6  ; Δ{_t6} · moves{_t6} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7}
          ret case _t8 of
        _ ->
      drop _d1000000 : List$String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t1 : String
      drop _t4 : String
      drop p
      drop s : String
      drop w : String
      drop ws
      drop ws
      drop xs
      drop xs : List$Int
      let $fieldcopy0 = rtcall axion_strcat w ""  ; Δ{w} · makes String
      let $fieldcopy0 = rtcall axion_strcat w ""  ; Δ{} · makes String
      let _d1000000 = loadraw ws+8  ; Δ{w ws}
      let _d1000000 = rtcall axion_strcat s _t1  ; Δ{_t1 s} · makes String
      let _d1000000 = rtcall axion_strcat s _t1  ; Δ{_t1} · makes String
      let _t0 = call total ys  ; Δ{}
      let _t0 = call total$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = showInt n  ; Δ{s} · makes String
      let _t0 = showInt n  ; Δ{} · makes String
      let _t1 = rtcall axion_strcat "=" _t0  ; Δ{_t0 s} · makes String
      let _t1 = rtcall axion_strcat "=" _t0  ; Δ{_t0} · makes String
      let _t4 = call greet "axion"  ; Δ{} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4}
      ret "none"  ; Δ{}
      ret "none"  ; Δ{}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret $fieldcopy0  ; Δ{$fieldcopy0} · moves{$fieldcopy0}
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret case _t5 of
    Cons w _ ->
    Cons w _ ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    P s n ->
    P s n ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    let _t1 = - n 1  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call isEven _t1  ; Δ{}
    ret call isOdd _t1  ; Δ{}
   --> axionc/tests/fixtures/unsigned_fns_native.axi:11:12
   |
   |            ^ this is `sum`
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
  = help: `sum xs` reads (or consumes) the list the same way, natively too
  drop _t0 : String
  drop _t1 : String
  drop _t2 : String
  drop x : String
  drop y : String
  else
  else
  else
  else
  else
  let _d1000000 = call axion_arrop_set$String _t0 1 x  ; Δ{_t0 x} · moves{_t0} · makes Array$String
  let _d1000000 = rtcall axion_strcat "hello, " _t1  ; Δ{_t1} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _i = - _n 1  ; Δ{}
  let _n = rtcall axion_array_len _p  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = == n 0  ; Δ{}
  let _t0 = call axion_arrop_set$String a 0 y  ; Δ{x y} · makes Array$String
  let _t0 = call dup 21  ; Δ{} · makes List$Int
  let _t0 = call greet$suffix  ; Δ{} · makes String
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = call total$own0 _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = con Cons x _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = rtcall axion_strcat name _t0  ; Δ{_t0} · makes String
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2}
  let x = call axion_arrop_get$String a 0  ; Δ{} · makes String
  let y = call axion_arrop_get$String a 1  ; Δ{x} · makes String
  ret "!"  ; Δ{}
  ret + v k  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_arrop_dropfrom$String _p _i  ; Δ{}
  ret case _t3 of
  ret case p of
  ret case p of
  ret case ws of
  ret case ws of
  ret case xs of
  ret case xs of
  ret con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
11 | total xs = case xs of
axion_drop_Array _p  =
axion_drop_Array$String _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_P _p  =
dup x  =
firstWord ws  =
firstWord$own0 ws  =
greet name  =
greet$suffix  =
hint[AX0927]: `total` walks its list as the prelude's `sum` does
isEven n  =
isOdd n  =
label p  =
label$own0 p  =
main  =
mkAdder k v  =
swap0 a  =
total xs  =
total$own0 xs  =























                      drop _t23 : String
                      let _d1000000 = putStrLn _t23  ; Δ{_t23}
                      let _t22 = call twice$$say 5  ; Δ{}
                      let _t23 = showInt _t22  ; Δ{} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t20 : String
                  let _t18 = con Box 20  ; Δ{} · makes Box
                  let _t19 = call size$own0 _t18  ; Δ{_t18} · moves{_t18}
                  let _t20 = showInt _t19  ; Δ{} · makes String
                  let _t21 = putStrLn _t20  ; Δ{_t20}
                  ret case _t21 of
                _ ->
              drop _t16 : String
              let _t15 = call closeAt "a<b>c" 0 5 62  ; Δ{}
              let _t16 = showInt _t15  ; Δ{} · makes String
              let _t17 = putStrLn _t16  ; Δ{_t16}
              ret case _t17 of
            _ ->
          drop _t13 : String
          let _t10 = con Cons 2 _t9  ; Δ{_t9} · moves{_t9} · makes List$Int
          let _t11 = con Cons 1 _t10  ; Δ{_t10} · moves{_t10} · makes List$Int
          let _t12 = call sumSq$own0 _t11  ; Δ{_t11} · moves{_t11}
          let _t13 = showInt _t12  ; Δ{} · makes String
          let _t14 = putStrLn _t13  ; Δ{_t13}
          let _t8 = con Nil  ; Δ{} · makes List$Int
          let _t9 = con Cons 3 _t8  ; Δ{_t8} · moves{_t8} · makes List$Int
          ret case _t14 of
        _ ->
      drop _t6 : String
      drop b : Box
      drop xs
      drop xs
      let _t0 = call hoflam13 z y  ; Δ{y ys}
      let _t0 = call hoflam13 z y  ; Δ{}
      let _t3 = + i 1  ; Δ{}
      let _t5 = call bump 40  ; Δ{}
      let _t6 = showInt _t5  ; Δ{} · makes String
      let _t7 = putStrLn _t6  ; Δ{_t6}
      ret * n 2  ; Δ{}
      ret * n 2  ; Δ{}
      ret call closeAt t _t3 n close  ; Δ{}
      ret call foldl$$hoflam13 _t0 ys  ; Δ{}
      ret call foldl$$hoflam13$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret case _t7 of
      ret i  ; Δ{}
      ret n  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    Box n ->
    Box n ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    _ ->
    _ ->
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = rtcall axion_str_at i t  ; Δ{}
    let _t2 = == _t1 close  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret == x y  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret if _t2 then
    ret n  ; Δ{}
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
  drop _t3 : String
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = * b b  ; Δ{}
  let _t0 = * w h  ; Δ{}
  let _t0 = < x y  ; Δ{}
  let _t0 = call >=$Int i n  ; Δ{}
  let _t0 = call area 0 0  ; Δ{}
  let _t0 = call hoflam10 x  ; Δ{}
  let _t0 = call measure$Box b  ; Δ{}
  let _t0 = call measure$Box$own0 b  ; Δ{}
  let _t0 = call say x  ; Δ{}
  let _t0 = showInt n  ; Δ{} · makes String
  let _t1 = call area 6 7  ; Δ{}
  let _t1 = rtcall axion_eputs _t0  ; Δ{_t0}
  let _t2 = - _t0 _t1  ; Δ{}
  let _t3 = showInt _t2  ; Δ{} · makes String
  let _t4 = putStrLn _t3  ; Δ{_t3}
  ret + _t0 1  ; Δ{}
  ret + _t0 1  ; Δ{}
  ret + a _t0  ; Δ{}
  ret + y 1  ; Δ{}
  ret abs _t0  ; Δ{}
  ret call foldl$$hoflam13 0 xs  ; Δ{}
  ret call foldl$$hoflam13$own1 0 xs  ; Δ{}
  ret call hoflam10 _t0  ; Δ{}
  ret call le$Int y x  ; Δ{}
  ret call say _t0  ; Δ{}
  ret call twice$$hoflam10 x  ; Δ{}
  ret case _t1 of
  ret case _t4 of
  ret case b of
  ret case b of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
>=$Int x y  =
area w h  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
bump x  =
closeAt t i n close  =
foldl$$hoflam13 z xs  =
foldl$$hoflam13$own1 z xs  =
hoflam10 y  =
hoflam13 a b  =
le$Int x y  =
main  =
measure$Box b  =
measure$Box$own0 b  =
say n  =
size b  =
size$own0 b  =
sumSq xs  =
sumSq$own0 xs  =
twice$$hoflam10 x  =
twice$$say x  =

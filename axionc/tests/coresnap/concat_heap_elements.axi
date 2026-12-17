




















      drop _t13 : String
      drop _t23 : String
      drop names : List$String
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      let _d1000000 = putStrLn _t23  ; Δ{_t23}
      let _t0 = call append zs ys  ; Δ{z zs} · moves{zs} · makes List
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call hoflam11$own1 z y  ; Δ{y ys} · moves{y}
      let _t0 = call hoflam13 y  ; Δ{y ys} · moves{y} · makes M
      let _t0 = call hoflam13 y  ; Δ{} · makes M
      let _t0 = call hoflam15 y  ; Δ{y ys} · moves{y} · makes String
      let _t0 = call hoflam15 y  ; Δ{} · makes String
      let _t0 = call length ys  ; Δ{}
      let _t1 = call map$$hoflam13 ys  ; Δ{_t0} · makes List$M
      let _t1 = call map$$hoflam13$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$M
      let _t1 = call map$$hoflam15 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$$hoflam15$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$String
      let _t13 = showInt 1  ; Δ{} · makes String
      let _t14 = rtcall axion_strcat "a" _t13  ; Δ{_t13} · makes String
      let _t15 = con Nil  ; Δ{_t14} · makes List$String
      let _t16 = con Cons "b" _t15  ; Δ{_t14 _t15} · moves{_t15} · makes List$String
      let _t17 = con Cons _t14 _t16  ; Δ{_t14 _t16} · moves{_t14 _t16} · makes List$String
      let _t18 = con Nil  ; Δ{_t17} · makes List$Int
      let _t19 = con Cons 3 _t18  ; Δ{_t17 _t18} · moves{_t18} · makes List$Int
      let _t20 = con Cons 2 _t19  ; Δ{_t17 _t19} · moves{_t19} · makes List$Int
      let _t21 = call map$$hoflam15$own0 _t20  ; Δ{_t17 _t20} · moves{_t20} · makes List$String
      let _t22 = call length names  ; Δ{names}
      let _t23 = showInt _t22  ; Δ{} · makes String
      let names = call append _t17 _t21  ; Δ{_t17 _t21} · moves{_t17 _t21} · makes List$String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{ys} · moves{ys}
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$M
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$M
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{} · makes List$M
      ret con Nil  ; Δ{} · makes List$M
      ret con Nil  ; Δ{} · makes List$String
      ret con Nil  ; Δ{} · makes List$String
      ret ys  ; Δ{}
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_M _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$M _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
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
  drop _t11 : String
  drop m : M
  else
  else
  else
  else
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field obj m  ; Δ{}
  let _t0 = field obj m  ; Δ{}
  let _t1 = + a _t0  ; Δ{}
  let _t1 = + a _t0  ; Δ{}
  let _t1 = con Cons 3 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = call size$own0 _t9  ; Δ{_t9} · moves{_t9}
  let _t11 = showInt _t10  ; Δ{} · makes String
  let _t12 = putStrLn _t11  ; Δ{_t11}
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = field ags m  ; Δ{}
  let _t2 = field ags m  ; Δ{}
  let _t3 = call length _t2  ; Δ{}
  let _t3 = call length _t2  ; Δ{}
  let _t3 = con Cons 1 _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t4 = call map$$hoflam13$own0 _t3  ; Δ{_t3} · moves{_t3} · makes List$M
  let _t5 = con Nil  ; Δ{_t4} · makes List$Int
  let _t6 = con M 9 _t5  ; Δ{_t4 _t5} · moves{_t5} · makes M
  let _t7 = con Nil  ; Δ{_t4 _t6} · makes List$M
  let _t8 = con Cons _t6 _t7  ; Δ{_t4 _t6 _t7} · moves{_t6 _t7} · makes List$M
  let _t9 = call append _t4 _t8  ; Δ{_t4 _t8} · moves{_t4 _t8} · makes List$M
  ret + _t1 _t3  ; Δ{}
  ret + _t1 _t3  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call foldl$$hoflam11 0 ms  ; Δ{}
  ret call foldl$$hoflam11$own1 0 ms  ; Δ{}
  ret case _t12 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con M k _t2  ; Δ{_t2} · moves{_t2} · makes M
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt k  ; Δ{} · makes String
append xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$M _p  =
axion_drop_List$String _p  =
axion_drop_M _p  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
hoflam11 a m  =
hoflam11$own1 a m  =
hoflam13 k  =
hoflam15 k  =
length xs  =
main  =
map$$hoflam13 xs  =
map$$hoflam13$own0 xs  =
map$$hoflam15 xs  =
map$$hoflam15$own0 xs  =
size ms  =
size$own0 ms  =

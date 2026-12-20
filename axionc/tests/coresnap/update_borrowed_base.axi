
























      drop _t4 : String
      drop xs
      drop xs
      let _d1000000 = putStrLn _t4  ; Δ{_t4}
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call hoflam13 y  ; Δ{}
      let _t1 = call map$$hoflam13 ys  ; Δ{} · makes List$Int
      let _t3 = call mOut$own0 o  ; Δ{o} · moves{o}
      let _t4 = showInt _t3  ; Δ{} · makes String
      ret _d1000000  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_B _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$B _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{o}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  drop _t1 : String
  drop _t10 : String
  drop _t3 : In skip{1 3 4}
  drop _t6 : String
  drop o : Out
  else
  else
  else
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = loadraw _p+32  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_In _dd0  ; Δ{}
  let _dd4 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd5 = call axion_drop_List$B _dd1  ; Δ{}
  let _dd6 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + k 1  ; Δ{}
  let _t0 = call f1 o  ; Δ{o}
  let _t0 = call getSt o  ; Δ{}
  let _t0 = call mkIn k  ; Δ{} · makes In
  let _t0 = field bid b  ; Δ{}
  let _t0 = field items i  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t1 = call mIn _t0  ; Δ{}
  let _t1 = call mIn _t0  ; Δ{}
  let _t1 = call sumL _t0  ; Δ{}
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = field bw b  ; Δ{}
  let _t1 = showInt _t0  ; Δ{o} · makes String
  let _t1 = showInt k  ; Δ{} · makes String
  let _t10 = showInt k  ; Δ{_t3 _t9} · makes String
  let _t11 = rtcall axion_strcat "in" _t10  ; Δ{_t10 _t3 _t9} · makes String
  let _t12 = * 3 k  ; Δ{_t11 _t3 _t9}
  let _t13 = con Nil  ; Δ{_t11 _t3 _t9} · makes List$Int
  let _t14 = con Cons _t12 _t13  ; Δ{_t11 _t13 _t3 _t9} · moves{_t13} · makes List$Int
  let _t2 = * 2 k  ; Δ{_t0}
  let _t2 = con Cons 9 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = field ev o  ; Δ{}
  let _t2 = field ev o  ; Δ{}
  let _t2 = field n i  ; Δ{}
  let _t2 = putStrLn _t1  ; Δ{_t1 o}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t2 = rtcall axion_strcat "b" _t1  ; Δ{_t1} · makes String
  let _t3 = + _t1 _t2  ; Δ{}
  let _t3 = call sumL _t2  ; Δ{}
  let _t3 = call sumL _t2  ; Δ{}
  let _t3 = con Cons k _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t0} · makes List$Int
  let _t3 = update _t0 { items = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = call mIn _t3  ; Δ{_t3}
  let _t4 = call mkB k  ; Δ{_t3} · makes B
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t4 = field nm i  ; Δ{}
  let _t5 = + k 2  ; Δ{_t3 _t4}
  let _t5 = call mOut o  ; Δ{_t3}
  let _t5 = con Cons k _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$Int
  let _t5 = field tag o  ; Δ{}
  let _t5 = field tag o  ; Δ{}
  let _t5 = rtcall axion_str_len _t4  ; Δ{}
  let _t6 = + _t3 _t5  ; Δ{}
  let _t6 = call mkB _t5  ; Δ{_t3 _t4} · makes B
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = showInt k  ; Δ{_t0 _t5} · makes String
  let _t7 = con Nil  ; Δ{_t3 _t4 _t6} · makes List$B
  let _t7 = field bs i  ; Δ{}
  let _t7 = rtcall axion_strcat "o" _t6  ; Δ{_t0 _t5 _t6} · makes String
  let _t8 = call map$$hoflam13 _t7  ; Δ{} · makes List$Int
  let _t8 = con Cons _t6 _t7  ; Δ{_t3 _t4 _t6 _t7} · moves{_t6 _t7} · makes List$B
  let _t9 = call sumL$own0 _t8  ; Δ{_t8} · moves{_t8}
  let _t9 = con Cons _t4 _t8  ; Δ{_t3 _t4 _t8} · moves{_t4 _t8} · makes List$B
  let o = call mkOut 9  ; Δ{} · makes Out
  ret + _t0 _t2  ; Δ{}
  ret + _t4 _t5  ; Δ{_t3}
  ret + _t4 _t6  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret + _t6 _t9  ; Δ{}
  ret + a x  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd3  ; Δ{}
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con B k _t2  ; Δ{_t2} · moves{_t2} · makes B
  ret con In _t3 _t9 k _t11 _t14  ; Δ{_t11 _t14 _t3 _t9} · moves{_t11 _t14 _t3 _t9} · makes In
  ret con Out _t0 _t5 _t7  ; Δ{_t0 _t5 _t7} · moves{_t0 _t5 _t7} · makes Out
  ret field st o  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_B _p  =
axion_drop_In _p  =
axion_drop_In_skip_1_2_3_4 _p  =
axion_drop_In_skip_1_3_4 _p  =
axion_drop_List _p  =
axion_drop_List$B _p  =
axion_drop_List$Int _p  =
axion_drop_Out _p  =
f1 o  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
getSt o  =
hoflam11 a x  =
hoflam13 b  =
mIn i  =
mOut o  =
mOut$own0 o  =
main  =
map$$hoflam13 xs  =
mkB k  =
mkIn k  =
mkOut k  =
sumL xs  =
sumL$own0 xs  =

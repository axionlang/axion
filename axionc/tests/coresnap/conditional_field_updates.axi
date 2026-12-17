






























          drop _t32 : String
          let _d1000000 = putStrLn _t32  ; Δ{_t32}
          let _t30 = call req$$pick s2 3 1  ; Δ{s2} · moves{s2} · makes St
          let _t31 = call total$own0 s3  ; Δ{s3} · moves{s3}
          let _t32 = showInt _t31  ; Δ{} · makes String
          let s3 = call req$$commit _t30 3 7  ; Δ{_t30} · moves{_t30} · makes St
          ret _d1000000  ; Δ{}
        _ ->
        let $borrowcopy0 = call axion_copy_Surf y  ; Δ{} · makes Surf
        let $embedfield2 = field dm x  ; Δ{}
        let $embedfield2 = field dm x  ; Δ{}
        let $embedfield3 = field pd x  ; Δ{}
        let $embedfield3 = field pd x  ; Δ{}
        ret call axion_copy_List$Int $embedfield2  ; Δ{} · makes List$Int
        ret call axion_copy_List$Int $embedfield2  ; Δ{} · makes List$Int
        ret call axion_copy_List$Int $embedfield3  ; Δ{} · makes List$Int
        ret call axion_copy_List$Int $embedfield3  ; Δ{} · makes List$Int
        ret call find$$hoflamcap1 _cap0 ys  ; Δ{} · makes Maybe$Surf
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$Surf
      0 ->
      0 ->
      _ ->
      _ ->
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t28 : String
      drop s : St
      drop s : St
      drop x : Surf
      drop x : Surf
      drop xs
      drop xs
      drop xs : List$Int
      drop xs : List$Surf
      else
      let $embedfield0 = field dm x  ; Δ{}
      let $embedfield0 = field dm x  ; Δ{}
      let $embedfield1 = field pd x  ; Δ{}
      let $embedfield1 = field pd x  ; Δ{}
      let _d1000000 = call commit s x b  ; Δ{x} · makes St
      let _d1000000 = call pick s x b  ; Δ{x} · makes St
      let _t0 = call hoflam10 y  ; Δ{}
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{}
      let _t0 = call sum ys  ; Δ{}
      let _t0 = call sum$own0 ys  ; Δ{y ys} · moves{ys}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t1 = call map$$hoflam10 ys  ; Δ{} · makes List$Int
      let _t1 = call map$Surf f ys  ; Δ{ys} · moves{ys} · makes List
      let _t25 = call req$$pick s1 3 5  ; Δ{s1} · moves{s1} · makes St
      let _t26 = call req$$pick _t25 1 0  ; Δ{_t25} · moves{_t25} · makes St
      let _t27 = call total s2  ; Δ{s2}
      let _t28 = showInt _t27  ; Δ{s2} · makes String
      let _t29 = putStrLn _t28  ; Δ{_t28 s2}
      let s2 = call req$$pick _t26 2 3  ; Δ{_t26} · moves{_t26} · makes St
      ret + y _t0  ; Δ{y}
      ret + y _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
      ret call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
      ret call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
      ret call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
      ret case _t29 of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Int
      ret con Nothing  ; Δ{} · makes Maybe$Surf
      ret if _t0 then
      ret s  ; Δ{}
      ret s  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just x ->
    Just x ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    drop n : Surf
    drop s : Surf
    else
    else
    let $embedfield0 = field pd x  ; Δ{}
    let $embedfield0 = field pd x  ; Δ{}
    let $embedfield1 = field dm x  ; Δ{}
    let $embedfield1 = field dm x  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Surf _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = > b 4  ; Δ{}
    let _t1 = > b 4  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
    ret call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
    ret call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
    ret call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$Surf _dd1  ; Δ{}
    ret call axion_drop_Surf _dd0  ; Δ{}
    ret case b of
    ret case b of
    ret if _t1 then
    ret if _t1 then
    ret n  ; Δ{}
    ret s  ; Δ{}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{s1}
  ; Δ{s2}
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
  drop _t0
  drop _t23 : String
  drop s : St
  drop s : St skip{1}
  drop s : St skip{1}
  drop x2 : Surf skip{0}
  drop x2 : Surf skip{0}
  drop x2 : Surf skip{0}
  drop x2 : Surf skip{0}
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
  let $aliascopy0 = call axion_copy_List$Surf x  ; Δ{} · makes List$Surf
  let $capcopy0 = call axion_copy_Surf n  ; Δ{} · makes Surf
  let $updfield1 = field dm x  ; Δ{}
  let $updfield1 = field dm x  ; Δ{}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let _d1000000 = call map$Surf _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Surf
  let _d1000000 = update s { surfs = _t4}  ; Δ{_t4 x2} · moves{_t4} · makes heap
  let _d1000000 = update s { surfs = _t4}  ; Δ{_t4 x2} · moves{_t4} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > b 2  ; Δ{}
  let _t0 = > b 2  ; Δ{}
  let _t0 = call /=$Int b 0  ; Δ{}
  let _t0 = call /=$Int b 0  ; Δ{}
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = closure lam$0 n  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field pd x  ; Δ{}
  let _t0 = field sid s  ; Δ{}
  let _t0 = field sid x  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t1 = call copy~$List$Surf ss  ; Δ{_t0} · makes List$Surf
  let _t1 = call find$$hoflamcap1 i _t0  ; Δ{} · makes Maybe$Surf
  let _t1 = call find$$hoflamcap1 i _t0  ; Δ{} · makes Maybe$Surf
  let _t1 = call map$$hoflam10 _t0  ; Δ{} · makes List$Int
  let _t1 = call map$$hoflam10 _t0  ; Δ{} · makes List$Int
  let _t1 = call sum _t0  ; Δ{}
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = field sid n  ; Δ{}
  let _t1 = if _t0 then
  let _t1 = if _t0 then
  let _t10 = con Cons 5 _t9  ; Δ{_t5 _t7 _t9} · moves{_t9} · makes List$Int
  let _t11 = con Surf 2 _t7 _t10  ; Δ{_t10 _t5 _t7} · moves{_t10 _t7} · makes Surf
  let _t12 = con Nil  ; Δ{_t11 _t5} · makes List$Int
  let _t13 = con Cons 7 _t12  ; Δ{_t11 _t12 _t5} · moves{_t12} · makes List$Int
  let _t14 = con Nil  ; Δ{_t11 _t13 _t5} · makes List$Int
  let _t15 = con Cons 8 _t14  ; Δ{_t11 _t13 _t14 _t5} · moves{_t14} · makes List$Int
  let _t16 = con Surf 3 _t13 _t15  ; Δ{_t11 _t13 _t15 _t5} · moves{_t13 _t15} · makes Surf
  let _t17 = con Nil  ; Δ{_t11 _t16 _t5} · makes List$Surf
  let _t18 = con Cons _t16 _t17  ; Δ{_t11 _t16 _t17 _t5} · moves{_t16 _t17} · makes List$Surf
  let _t19 = con Cons _t11 _t18  ; Δ{_t11 _t18 _t5} · moves{_t11 _t18} · makes List$Surf
  let _t2 = * 10 _t1  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{} · makes List$Int
  let _t2 = con Nil  ; Δ{} · makes List$Int
  let _t2 = if _t0 then
  let _t2 = if _t0 then
  let _t20 = con Cons _t5 _t19  ; Δ{_t19 _t5} · moves{_t19 _t5} · makes List$Surf
  let _t21 = call req$$commit s0 1 1  ; Δ{s0} · moves{s0} · makes St
  let _t22 = call total s1  ; Δ{s1}
  let _t23 = showInt _t22  ; Δ{s1} · makes String
  let _t24 = putStrLn _t23  ; Δ{_t23 s1}
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t3 = field dm x  ; Δ{}
  let _t3 = field surfs s  ; Δ{x2}
  let _t3 = field surfs s  ; Δ{x2}
  let _t3 = field surfs s  ; Δ{x2}
  let _t3 = field surfs s  ; Δ{x2}
  let _t4 = call putSurf x2 _t3  ; Δ{x2} · makes List$Surf
  let _t4 = call putSurf x2 _t3  ; Δ{x2} · makes List$Surf
  let _t4 = call putSurf x2 _t3  ; Δ{x2} · makes List$Surf
  let _t4 = call putSurf x2 _t3  ; Δ{x2} · makes List$Surf
  let _t4 = call sum _t3  ; Δ{}
  let _t4 = con Cons 3 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t5 = con Surf 1 _t2 _t4  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes Surf
  let _t6 = con Nil  ; Δ{_t5} · makes List$Int
  let _t7 = con Cons 4 _t6  ; Δ{_t5 _t6} · moves{_t6} · makes List$Int
  let _t8 = con Nil  ; Δ{_t5 _t7} · makes List$Int
  let _t9 = con Cons 6 _t8  ; Δ{_t5 _t7 _t8} · moves{_t8} · makes List$Int
  let s0 = con St _t20 0  ; Δ{_t20} · moves{_t20} · makes St
  let s1 = call req$$commit _t21 2 0  ; Δ{_t21} · moves{_t21} · makes St
  let x2 = update x { dm = _t1 pd = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
  let x2 = update x { dm = _t1 pd = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
  let x2 = update x { pd = _t2 dm = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  let x2 = update x { pd = _t2 dm = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret + _t2 _t4  ; Δ{}
  ret == _t0 i  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 s x2} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 s x2} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Surf _dd0  ; Δ{}
  ret call axion_drop_List$Surf _dd0  ; Δ{}
  ret call hoflamcap0 $capcopy0 eta$1  ; Δ{$capcopy0} · moves{$capcopy0} · makes Surf
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret call sum$own0 _t1  ; Δ{_t1} · moves{_t1}
  ret case _t1 of
  ret case _t1 of
  ret case _t24 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update s { surfs = _t4}  ; Δ{_t4 x2} · moves{_t4} · makes heap
  ret update s { surfs = _t4}  ; Δ{_t4 x2} · moves{_t4} · makes heap
/=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Surf _p  =
axion_drop_Maybe$Surf _p  =
axion_drop_St _p  =
axion_drop_St_skip_1 _p  =
axion_drop_Surf _p  =
axion_drop_Surf_skip_0 _p  =
commit s x b  =
commit$own0 s x b  =
copy~$List$Surf x  =
eq$Int x y  =
find$$hoflamcap1 _cap0 xs  =
hoflam10 x  =
hoflamcap0 n s  =
hoflamcap1 i x  =
lam$0 [env n]eta$1  =
main  =
map$$hoflam10 xs  =
map$Surf f xs  =
pick s x b  =
pick$own0 s x b  =
putSurf n ss  =
req$$commit s i b  =
req$$pick s i b  =
sum xs  =
sum$own0 xs  =
total s  =
total$own0 s  =

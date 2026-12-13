





































                              drop _t11 : St
                              drop _t16 : St
                              drop _t21 : St
                              drop _t26 : St
                              drop _t34 : St
                              drop _t35 : String
                              let _d1000000 = putStrLn _t35  ; Δ{_t10 _t15 _t20 _t25 _t35}
                              let _t33 = call start  ; Δ{_t10 _t15 _t20 _t25} · makes St
                              let _t34 = call setXdgOr _t33 4  ; Δ{_t10 _t15 _t20 _t25 _t33} · moves{_t33} · makes St
                              let _t35 = call xdgs _t34  ; Δ{_t10 _t15 _t20 _t25 _t34} · makes String
                              ret _d1000000  ; Δ{_t10 _t15 _t20 _t25}
                            _ ->
                          drop _t30 : St
                          drop _t31 : String
                          let _t29 = call start  ; Δ{_t10 _t15 _t20 _t25} · makes St
                          let _t30 = call setXdgOr _t29 2  ; Δ{_t10 _t15 _t20 _t25 _t29} · moves{_t29} · makes St
                          let _t31 = call xdgs _t30  ; Δ{_t10 _t15 _t20 _t25 _t30} · makes String
                          let _t32 = putStrLn _t31  ; Δ{_t10 _t15 _t20 _t25 _t31}
                          ret case _t32 of
                        _ ->
                      drop _t25 : Out skip{0}
                      drop _t27 : String
                      let _t24 = call start  ; Δ{_t10 _t15 _t20} · makes St
                      let _t25 = call setXdgIf _t24 0  ; Δ{_t10 _t15 _t20 _t24} · moves{_t24} · makes Out
                      let _t26 = field st _t25  ; Δ{_t10 _t15 _t20 _t25}
                      let _t27 = call xdgs _t26  ; Δ{_t10 _t15 _t20 _t25} · makes String
                      let _t28 = putStrLn _t27  ; Δ{_t10 _t15 _t20 _t25 _t27}
                      ret case _t28 of
                    _ ->
                  drop _t20 : Out skip{0}
                  drop _t22 : String
                  let _t19 = call start  ; Δ{_t10 _t15} · makes St
                  let _t20 = call setXdgIf _t19 1  ; Δ{_t10 _t15 _t19} · moves{_t19} · makes Out
                  let _t21 = field st _t20  ; Δ{_t10 _t15 _t20}
                  let _t22 = call xdgs _t21  ; Δ{_t10 _t15 _t20} · makes String
                  let _t23 = putStrLn _t22  ; Δ{_t10 _t15 _t20 _t22}
                  ret case _t23 of
                _ ->
              drop _t15 : Out skip{0}
              drop _t17 : String
              let _t14 = call start  ; Δ{_t10} · makes St
              let _t15 = call setXdg _t14 3  ; Δ{_t10 _t14} · moves{_t14} · makes Out
              let _t16 = field st _t15  ; Δ{_t10 _t15}
              let _t17 = call xdgs _t16  ; Δ{_t10 _t15} · makes String
              let _t18 = putStrLn _t17  ; Δ{_t10 _t15 _t17}
              ret case _t18 of
            _ ->
          drop _t10 : Out skip{0}
          drop _t12 : String
          let _t10 = call setXdg _t9 2  ; Δ{_t9} · moves{_t9} · makes Out
          let _t11 = field st _t10  ; Δ{_t10}
          let _t12 = call xdgs _t11  ; Δ{_t10} · makes String
          let _t13 = putStrLn _t12  ; Δ{_t10 _t12}
          let _t9 = call start  ; Δ{} · makes St
          ret case _t13 of
        _ ->
        drop _t2
        drop _t2
        drop _t3 : St skip{0}
        drop _t4 : Surf skip{0}
        drop _t5 : List$Surf
        drop s : St
        drop s : St skip{1}
        drop x
        let $borrowcopy0 = call axion_copy_Surf y  ; Δ{} · makes Surf
        let _t3 = call added 9 s  ; Δ{x} · makes St
        let _t4 = update x { xdg = 6}  ; Δ{_t3 x} · makes heap
        let _t5 = field surfs s  ; Δ{_t3 _t4}
        let _t6 = call putSurf _t4 _t5  ; Δ{_t3 _t4 s} · makes List$Surf
        let _t7 = update _t3 { surfs = _t6}  ; Δ{_t3 _t4 _t6 s} · moves{_t6} · makes heap
        let _t8 = call added 9 s  ; Δ{} · makes St
        ret call find$$hoflamcap0 _cap0 ys  ; Δ{} · makes Maybe$Surf
        ret call quiet _t7  ; Δ{_t3 _t4 _t7 s} · moves{_t7} · makes Out
        ret call quiet _t8  ; Δ{_t8} · moves{_t8} · makes Out
        ret con Just $borrowcopy0  ; Δ{$borrowcopy0} · moves{$borrowcopy0} · makes Maybe$Surf
      Just x ->
      Nothing ->
      drop _t1
      drop _t1
      drop _t1
      drop _t1
      drop _t2 : St skip{0}
      drop _t2 : Surf skip{0}
      drop _t3 : Surf skip{0}
      drop _t4 : List$Surf
      drop _t6 : St
      drop _t7 : String
      drop s : St skip{0}
      drop s : St skip{1}
      drop x
      drop x
      drop xs
      drop xs : List$Surf
      else
      let _d1000000 = update _t2 { surfs = _t5}  ; Δ{_t2 _t3 _t5} · moves{_t5} · makes heap
      let _t0 = call hoflam10 y  ; Δ{} · makes String
      let _t0 = call hoflamcap0 _cap0 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t1 = call map$$hoflam10 ys  ; Δ{_t0} · makes List$String
      let _t1 = call map$Surf f ys  ; Δ{ys} · moves{ys} · makes List
      let _t2 = call added 9 s  ; Δ{x} · makes St
      let _t2 = update x { xdg = 5}  ; Δ{x} · makes heap
      let _t3 = field surfs s  ; Δ{_t2}
      let _t3 = update x { xdg = 7}  ; Δ{_t2 x} · makes heap
      let _t4 = call putSurf _t2 _t3  ; Δ{_t2} · makes List$Surf
      let _t4 = call start  ; Δ{} · makes St
      let _t4 = field surfs s  ; Δ{_t2 _t3}
      let _t5 = call bumped _t4  ; Δ{_t4} · moves{_t4} · makes St
      let _t5 = call putSurf _t3 _t4  ; Δ{_t2 _t3} · makes List$Surf
      let _t5 = update s { surfs = _t4}  ; Δ{_t2 _t4} · moves{_t4} · makes heap
      let _t6 = call bumped _t5  ; Δ{_t5} · moves{_t5} · makes St
      let _t7 = call xdgs _t6  ; Δ{_t6} · makes String
      let _t8 = putStrLn _t7  ; Δ{_t7}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000 _t2 _t3} · moves{_d1000000}
      ret call quiet _t5  ; Δ{_t2 _t5 s} · moves{_t5} · makes Out
      ret call quiet s  ; Δ{} · makes Out
      ret case _t8 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$String
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$String
      ret con Nothing  ; Δ{} · makes Maybe$Surf
      ret if _t0 then
      ret s  ; Δ{}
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
    Nothing ->
    Nothing ->
    _ ->
    drop n : Surf
    drop s : Surf
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_free _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = field surfs s  ; Δ{}
    let _t2 = call surfOf o _t1  ; Δ{} · makes Maybe$Surf
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call axion_drop_List$Surf _dd1  ; Δ{}
    ret call quiet s  ; Δ{} · makes Out
    ret case _t2 of
    ret n  ; Δ{}
    ret s  ; Δ{}
  ; Δ{_t10 _t15 _t20 _t25}
  ; Δ{_t10 _t15 _t20 _t25}
  ; Δ{_t10 _t15 _t20}
  ; Δ{_t10 _t15}
  ; Δ{_t10}
  ; Δ{_t1}
  ; Δ{_t1}
  ; Δ{_t2}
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
  drop _t1 : St
  drop _t1 : String
  drop _t10 : String
  drop _t10 : String
  drop _t2 : String
  drop _t2 : String
  drop _t2 : String
  drop _t3 : String
  drop _t4 : String
  drop _t5 : String
  drop _t5 : String
  drop _t7 : String
  drop _t7 : String
  drop _t8 : String
  drop _t8 : String
  drop _t9 : String
  drop _t9 : String
  drop s : St
  drop s : St skip{0}
  drop s : St skip{2}
  drop xs : List$String
  else
  else
  else
  else
  else
  else
  else
  let $aliascopy0 = call axion_copy_List$Surf x  ; Δ{} · makes List$Surf
  let $capcopy0 = call axion_copy_Surf n  ; Δ{} · makes Surf
  let $embedfield0 = field objs s  ; Δ{}
  let $embedfield0 = field objs s  ; Δ{}
  let $updfield1 = field surfs s  ; Δ{_t1}
  let $updfield1 = field surfs s  ; Δ{_t1}
  let $updfield1c0 = call axion_copy_List$Surf $updfield1  ; Δ{_t1} · makes List$Surf
  let $updfield1c0 = call axion_copy_List$Surf $updfield1  ; Δ{_t1} · makes List$Surf
  let _d1000000 = call map$Surf _t0 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Surf
  let _d1000000 = rtcall axion_str_join " " xs  ; Δ{} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let _d1000000 = rtcall axion_strcat _t2 _t10  ; Δ{_t10 _t2} · makes String
  let _d1000000 = rtcall axion_strcat _t2 _t10  ; Δ{_t10 _t2} · makes String
  let _d1000000 = update s { objs = _t1 surfs = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
  let _d1000000 = update s { surfs = _t0}  ; Δ{_t0} · moves{_t0} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = band _p 1  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd2 = call axion_drop_St _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = == o 0  ; Δ{}
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call start  ; Δ{} · makes St
  let _t0 = closure lam$0 n  ; Δ{} · makes Closure
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Surf
  let _t0 = field serial s  ; Δ{}
  let _t0 = field sid s  ; Δ{}
  let _t0 = field sid s  ; Δ{}
  let _t0 = field sid x  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t0 = field surfs s  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = call cleared _t0  ; Δ{_t0} · moves{_t0} · makes St
  let _t1 = call copy~$List$Surf ss  ; Δ{_t0} · makes List$Surf
  let _t1 = call map$$hoflam10 _t0  ; Δ{} · makes List$String
  let _t1 = call map$$hoflam10 _t0  ; Δ{} · makes List$String
  let _t1 = call surfOf o _t0  ; Δ{} · makes Maybe$Surf
  let _t1 = call surfOf o _t0  ; Δ{} · makes Maybe$Surf
  let _t1 = con Cons 1 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons o _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons o _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = field sid n  ; Δ{}
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t10 = rtcall axion_strcat " objs " _t9  ; Δ{_t2 _t9} · makes String
  let _t10 = rtcall axion_strcat " objs " _t9  ; Δ{_t2 _t9} · makes String
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = call unwords$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t2 = call unwords$own0 _t1  ; Δ{_t1} · moves{_t1} · makes String
  let _t2 = call xdgs _t1  ; Δ{_t1} · makes String
  let _t2 = con Surf 1 0  ; Δ{_t1} · makes Surf
  let _t2 = field xdg x  ; Δ{_t1}
  let _t3 = con Surf 2 0  ; Δ{_t1 _t2} · makes Surf
  let _t3 = field objs s  ; Δ{_t2}
  let _t3 = field objs s  ; Δ{_t2}
  let _t3 = putStrLn _t2  ; Δ{_t2}
  let _t3 = showInt _t2  ; Δ{_t1} · makes String
  let _t4 = call length _t3  ; Δ{_t2}
  let _t4 = call length _t3  ; Δ{_t2}
  let _t4 = con Nil  ; Δ{_t1 _t2 _t3} · makes List$Surf
  let _t4 = rtcall axion_strcat ":" _t3  ; Δ{_t1 _t3} · makes String
  let _t5 = con Cons _t3 _t4  ; Δ{_t1 _t2 _t3 _t4} · moves{_t3 _t4} · makes List$Surf
  let _t5 = showInt _t4  ; Δ{_t2} · makes String
  let _t5 = showInt _t4  ; Δ{_t2} · makes String
  let _t6 = con Cons _t2 _t5  ; Δ{_t1 _t2 _t5} · moves{_t2 _t5} · makes List$Surf
  let _t6 = field serial s  ; Δ{_t2 _t5}
  let _t6 = field serial s  ; Δ{_t2 _t5}
  let _t7 = showInt _t6  ; Δ{_t2 _t5} · makes String
  let _t7 = showInt _t6  ; Δ{_t2 _t5} · makes String
  let _t8 = rtcall axion_strcat " serial " _t7  ; Δ{_t2 _t5 _t7} · makes String
  let _t8 = rtcall axion_strcat " serial " _t7  ; Δ{_t2 _t5 _t7} · makes String
  let _t9 = rtcall axion_strcat _t5 _t8  ; Δ{_t2 _t5 _t8} · makes String
  let _t9 = rtcall axion_strcat _t5 _t8  ; Δ{_t2 _t5 _t8} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret == _t0 o  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 s} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 s} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Surf _dd0  ; Δ{}
  ret call axion_drop_List$Surf _dd0  ; Δ{}
  ret call axion_drop_List$Surf _dd1  ; Δ{}
  ret call axion_drop_List$Surf _dd1  ; Δ{}
  ret call find$$hoflamcap0 o ss  ; Δ{} · makes Maybe$Surf
  ret call hoflamcap1 $capcopy0 eta$1  ; Δ{$capcopy0} · moves{$capcopy0} · makes Surf
  ret case _t1 of
  ret case _t1 of
  ret case _t3 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con Out s _t0  ; Δ{_t0} · moves{_t0} · makes Out
  ret con St _t1 _t6 0  ; Δ{_t1 _t6} · moves{_t1 _t6} · makes St
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd2 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t2 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join " " xs  ; Δ{} · makes String
  ret update s { objs = _t1 surfs = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
  ret update! s { serial = _t1}  ; Δ{} · makes heap
added o s  =
added$own1 o s  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_List$Surf _p  =
axion_drop_Maybe$Surf _p  =
axion_drop_Out _p  =
axion_drop_Out_skip_0 _p  =
axion_drop_St _p  =
axion_drop_St_skip_0 _p  =
axion_drop_St_skip_0_2 _p  =
axion_drop_St_skip_1 _p  =
axion_drop_St_skip_2 _p  =
bumped s  =
cleared s  =
copy~$List$Surf x  =
find$$hoflamcap0 _cap0 xs  =
hoflam10 x  =
hoflamcap0 o s  =
hoflamcap1 n s  =
lam$0 [env n]eta$1  =
length xs  =
main  =
map$$hoflam10 xs  =
map$Surf f xs  =
putSurf n ss  =
quiet s  =
setXdg s o  =
setXdgIf s o  =
setXdgOr s o  =
start  =
surfOf o ss  =
unwords xs  =
unwords$own0 xs  =
xdgs s  =
xdgs$own0 s  =

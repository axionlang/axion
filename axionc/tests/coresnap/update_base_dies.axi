


















          drop _d1000002 : List$Int
          drop _t12
          drop _t14 : String
          drop _t16 : String
          drop _t17 : String
          drop _t18 : String
          drop _t37 : String
          let _d1000000 = putStrLn _t37  ; Δ{_t37}
          let _d1000001 = putStrLn _t18  ; Δ{_t18}
          let _d1000002 = loadraw _t12+8  ; Δ{_t12 r r2}
          let _t13 = call total$own0 r  ; Δ{r r2} · moves{r}
          let _t14 = showInt _t13  ; Δ{r2} · makes String
          let _t15 = call total$own0 r2  ; Δ{_t14 r2} · moves{r2}
          let _t16 = showInt _t15  ; Δ{_t14} · makes String
          let _t17 = rtcall axion_strcat " " _t16  ; Δ{_t14 _t16} · makes String
          let _t18 = rtcall axion_strcat _t14 _t17  ; Δ{_t14 _t17} · makes String
          let _t36 = call chain 4  ; Δ{}
          let _t37 = showInt _t36  ; Δ{} · makes String
          ret _d1000000  ; Δ{}
          ret _d1000001  ; Δ{}
        Out r2 _ ->
        _ ->
      drop _d1000003 : List$Int
      drop _t27 : String
      drop _t32 : String
      drop _t33 : String
      drop _t34 : String
      drop _t6
      let _d1000003 = loadraw _t6+8  ; Δ{_t6 r}
      let _t0 = call length ys  ; Δ{}
      let _t10 = con Cons 3 _t9  ; Δ{_t8 _t9 r} · moves{_t9} · makes List$Int
      let _t11 = con R _t8 _t10 "c" 0  ; Δ{_t10 _t8 r} · moves{_t10 _t8} · makes R
      let _t12 = call both _t11 1  ; Δ{_t11 r} · moves{_t11} · makes Out
      let _t20 = con Nil  ; Δ{} · makes List$Int
      let _t21 = con Cons 1 _t20  ; Δ{_t20} · moves{_t20} · makes List$Int
      let _t22 = con Nil  ; Δ{_t21} · makes List$Int
      let _t23 = con Cons 3 _t22  ; Δ{_t21 _t22} · moves{_t22} · makes List$Int
      let _t24 = con Cons 2 _t23  ; Δ{_t21 _t23} · moves{_t23} · makes List$Int
      let _t25 = con R _t21 _t24 "xyz" 7  ; Δ{_t21 _t24} · moves{_t21 _t24} · makes R
      let _t26 = call two$own0 _t25 4  ; Δ{_t25} · moves{_t25}
      let _t27 = showInt _t26  ; Δ{} · makes String
      let _t28 = con Nil  ; Δ{_t27} · makes List$Int
      let _t29 = con Nil  ; Δ{_t27 _t28} · makes List$Int
      let _t30 = con R _t28 _t29 "" 7  ; Δ{_t27 _t28 _t29} · moves{_t28 _t29} · makes R
      let _t31 = call two$own0 _t30 0  ; Δ{_t27 _t30} · moves{_t30}
      let _t32 = showInt _t31  ; Δ{_t27} · makes String
      let _t33 = rtcall axion_strcat " " _t32  ; Δ{_t27 _t32} · makes String
      let _t34 = rtcall axion_strcat _t27 _t33  ; Δ{_t27 _t33} · makes String
      let _t35 = putStrLn _t34  ; Δ{_t34}
      let _t7 = con Nil  ; Δ{r} · makes List$Int
      let _t8 = con Cons 1 _t7  ; Δ{_t7 r} · moves{_t7} · makes List$Int
      let _t9 = con Nil  ; Δ{_t8 r} · makes List$Int
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t12 of
      ret case _t35 of
    Cons y ys ->
    Nil ->
    Out r _ ->
    _ ->
    drop _t5 : R skip{3}
    drop _t5 : R skip{3}
    drop s : R
    drop s : R
    drop s : R skip{0 1 2}
    let $embedfield0 = field ys s  ; Δ{_t2}
    let $embedfield0 = field ys s  ; Δ{_t2}
    let $embedfield1 = field xs s  ; Δ{}
    let $embedfield1 = field xs s  ; Δ{}
    let $updfield1 = field tag s  ; Δ{_t2 _t4}
    let $updfield1 = field tag s  ; Δ{_t2 _t4}
    let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{_t2 _t4} · makes String
    let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{_t2 _t4} · makes String
    let _d1000000 = call total _t5  ; Δ{_t5}
    let _d1000000 = call total _t5  ; Δ{_t5}
    let _d1000001 = field n s  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
    let _t1 = call axion_copy_List$Int $embedfield1  ; Δ{} · makes List$Int
    let _t1 = field ys s  ; Δ{}
    let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
    let _t2 = con Cons k _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
    let _t2 = con Cons k _t1  ; Δ{} · makes List$Int
    let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t2} · makes List$Int
    let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t2} · makes List$Int
    let _t3 = update s { ys = _t2}  ; Δ{_t2} · moves{_t2} · makes heap
    let _t4 = call grow$own1 k _t3  ; Δ{_t3 s} · moves{_t3} · makes R
    let _t4 = con Cons k _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
    let _t4 = con Cons k _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
    let _t5 = update s { xs = _t2 ys = _t4 tag = $updfield1c0}  ; Δ{$updfield1c0 _t2 _t4} · moves{$updfield1c0 _t2 _t4} · makes heap
    let _t5 = update s { xs = _t2 ys = _t4 tag = $updfield1c0}  ; Δ{$updfield1c0 _t2 _t4} · moves{$updfield1c0 _t2 _t4} · makes heap
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_t5}
    ret _d1000000  ; Δ{_t5}
    ret _d1000001  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call wrap _t4  ; Δ{_t4 s} · moves{_t4} · makes Out
    ret call wrap s  ; Δ{} · makes Out
    ret field n s  ; Δ{}
  ; Δ{_t12 r}
  ; Δ{_t6}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t10 : List$Int
  drop _t5 : String
  drop b1 : R skip{0 1 2}
  drop b2 : R skip{0 1 2}
  drop r : R
  drop r : R skip{3}
  else
  else
  else
  else
  else
  let $embedfield0 = field xs r  ; Δ{}
  let $embedfield0 = field xs r  ; Δ{}
  let $updfield1 = field ys r  ; Δ{_t1}
  let $updfield1 = field ys r  ; Δ{_t1}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1} · makes List$Int
  let $updfield2 = field tag r  ; Δ{$updfield1c0 _t1}
  let $updfield2 = field tag r  ; Δ{$updfield1c0 _t1}
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t1} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t1} · makes String
  let _d1000000 = update r { xs = _t1 tag = $updfield2c1 ys = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t1} · moves{$updfield1c0 $updfield2c1 _t1} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_R _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > k 0  ; Δ{}
  let _t0 = > k 0  ; Δ{}
  let _t0 = > k 5  ; Δ{}
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field xs r  ; Δ{}
  let _t0 = field xs r  ; Δ{}
  let _t1 = call length _t0  ; Δ{}
  let _t1 = call length _t0  ; Δ{}
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = con Cons k _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = field xs b2  ; Δ{b0 b1 b2}
  let _t11 = call length _t10  ; Δ{b0 b1 b2}
  let _t12 = + _t9 _t11  ; Δ{b0 b1 b2}
  let _t13 = call total$own0 b0  ; Δ{b0 b1 b2} · moves{b0}
  let _t19 = case _t6 of
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t1} · makes List$Int
  let _t2 = field ys r  ; Δ{}
  let _t2 = field ys r  ; Δ{}
  let _t3 = call length _t2  ; Δ{}
  let _t3 = call length _t2  ; Δ{}
  let _t3 = con Cons k _t2  ; Δ{_t1 _t2} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t2} · makes List$Int
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = con Cons 3 _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Cons k _t3  ; Δ{_t1 _t3} · moves{_t3} · makes List$Int
  let _t5 = con R _t2 _t4 "ab" 0  ; Δ{_t2 _t4} · moves{_t2 _t4} · makes R
  let _t5 = field tag r  ; Δ{}
  let _t5 = field tag r  ; Δ{}
  let _t5 = showInt k  ; Δ{_t1 _t4} · makes String
  let _t6 = call both _t5 9  ; Δ{_t5} · moves{_t5} · makes Out
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = rtcall axion_strcat "t" _t5  ; Δ{_t1 _t4 _t5} · makes String
  let _t7 = con Nil  ; Δ{b0 b1} · makes List$Int
  let _t8 = con Cons 2 _t7  ; Δ{_t7 b0 b1} · moves{_t7} · makes List$Int
  let _t9 = call total b1  ; Δ{b0 b1 b2}
  let b0 = con R _t1 _t4 _t6 0  ; Δ{_t1 _t4 _t6} · moves{_t1 _t4 _t6} · makes R
  let b1 = update b0 { n = 2}  ; Δ{b0} · makes heap
  let b2 = update b1 { n = 3 xs = _t8}  ; Δ{_t8 b0 b1} · moves{_t8} · makes heap
  ret + _t12 _t13  ; Δ{b1 b2}
  ret + _t4 _t6  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 r} · moves{_d1000000}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t19 of
  ret case xs of
  ret con Out r _t0  ; Δ{_t0} · moves{_t0} · makes Out
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret if _t0 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update r { xs = _t1 tag = $updfield2c1 ys = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t1} · moves{$updfield1c0 $updfield2c1 _t1} · makes heap
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_Out _p  =
axion_drop_R _p  =
axion_drop_R_skip_0_2_3 _p  =
axion_drop_R_skip_1_2 _p  =
axion_drop_R_skip_3 _p  =
both s k  =
chain k  =
grow k r  =
grow$own1 k r  =
length xs  =
main  =
total r  =
total$own0 r  =
two s k  =
two$own0 s k  =
wrap r  =

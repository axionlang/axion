

































                          drop _t42 : In
                          drop _t44 : String
                          drop _t47 : String
                          drop _t48 : List$B
                          drop _t50 : String
                          drop _t51 : String
                          drop _t52 : String
                          drop _t53 : String
                          drop _t54 : String
                          drop c : Out skip{0}
                          drop k0 : In skip{1}
                          let $updfield1 = field items _t42  ; Δ{c}
                          let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{c} · makes List$Int
                          let $updfield2 = field bs _t42  ; Δ{$updfield1c0 c}
                          let $updfield2c1 = call axion_copy_List$B $updfield2  ; Δ{$updfield1c0 c} · makes List$B
                          let $updfield3 = field nm _t42  ; Δ{$updfield1c0 $updfield2c1 c}
                          let $updfield3c2 = rtcall axion_strcat $updfield3 ""  ; Δ{$updfield1c0 $updfield2c1 c} · makes String
                          let _d1000000 = putStrLn _t54  ; Δ{_t54 c k0}
                          let _t42 = field st c  ; Δ{c}
                          let _t43 = field n k0  ; Δ{c k0}
                          let _t44 = showInt _t43  ; Δ{c k0} · makes String
                          let _t45 = field items k0  ; Δ{_t44 c k0}
                          let _t46 = call sumL _t45  ; Δ{_t44 c k0}
                          let _t47 = showInt _t46  ; Δ{_t44 c k0} · makes String
                          let _t48 = field bs k0  ; Δ{_t44 _t47 c k0}
                          let _t49 = call length _t48  ; Δ{_t44 _t47 c k0}
                          let _t50 = showInt _t49  ; Δ{_t44 _t47 c k0} · makes String
                          let _t51 = rtcall axion_strcat " " _t50  ; Δ{_t44 _t47 _t50 c k0} · makes String
                          let _t52 = rtcall axion_strcat _t47 _t51  ; Δ{_t44 _t47 _t51 c k0} · makes String
                          let _t53 = rtcall axion_strcat " " _t52  ; Δ{_t44 _t52 c k0} · makes String
                          let _t54 = rtcall axion_strcat _t44 _t53  ; Δ{_t44 _t53 c k0} · makes String
                          let k0 = update _t42 { n = 100 nm = $updfield3c2 bs = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 $updfield3c2 c} · moves{$updfield1c0 $updfield2c1 $updfield3c2} · makes heap
                          ret _d1000000  ; Δ{c k0}
                        _ ->
                      drop _t34 : String
                      drop _t38 : String
                      drop _t39 : String
                      drop _t40 : String
                      let _t32 = field ev c  ; Δ{c}
                      let _t33 = call length _t32  ; Δ{c}
                      let _t34 = showInt _t33  ; Δ{c} · makes String
                      let _t35 = field st c  ; Δ{_t34 c}
                      let _t36 = field items _t35  ; Δ{_t34 c}
                      let _t37 = call length _t36  ; Δ{_t34 c}
                      let _t38 = showInt _t37  ; Δ{_t34 c} · makes String
                      let _t39 = rtcall axion_strcat " " _t38  ; Δ{_t34 _t38 c} · makes String
                      let _t40 = rtcall axion_strcat _t34 _t39  ; Δ{_t34 _t39 c} · makes String
                      let _t41 = putStrLn _t40  ; Δ{_t40 c}
                      let c = call mkOut 7  ; Δ{} · makes Out
                      ret case _t41 of
                    _ ->
                  drop _t30 : String
                  drop o : Out
                  let _t29 = call chain o  ; Δ{o}
                  let _t30 = showInt _t29  ; Δ{} · makes String
                  let _t31 = putStrLn _t30  ; Δ{_t30}
                  ret case _t31 of
                _ ->
              drop _t19 : String
              drop _t21 : String
              drop _t23 : String
              drop _t24 : String
              drop _t25 : String
              drop _t26 : String
              drop _t27 : String
              let _t18 = call updOrRead o 2  ; Δ{o}
              let _t19 = showInt _t18  ; Δ{o} · makes String
              let _t20 = call updOrRead o 1  ; Δ{_t19 o}
              let _t21 = showInt _t20  ; Δ{_t19 o} · makes String
              let _t22 = call updOrRead o 0  ; Δ{_t19 _t21 o}
              let _t23 = showInt _t22  ; Δ{_t19 _t21 o} · makes String
              let _t24 = rtcall axion_strcat " " _t23  ; Δ{_t19 _t21 _t23 o} · makes String
              let _t25 = rtcall axion_strcat _t21 _t24  ; Δ{_t19 _t21 _t24 o} · makes String
              let _t26 = rtcall axion_strcat " " _t25  ; Δ{_t19 _t25 o} · makes String
              let _t27 = rtcall axion_strcat _t19 _t26  ; Δ{_t19 _t26 o} · makes String
              let _t28 = putStrLn _t27  ; Δ{_t27 o}
              ret case _t28 of
            _ ->
          drop _t12 : String
          drop _t14 : String
          drop _t15 : String
          drop _t16 : String
          let _t11 = call freshOrRead o 2  ; Δ{o}
          let _t12 = showInt _t11  ; Δ{o} · makes String
          let _t13 = call freshOrRead o 0  ; Δ{_t12 o}
          let _t14 = showInt _t13  ; Δ{_t12 o} · makes String
          let _t15 = rtcall axion_strcat " " _t14  ; Δ{_t12 _t14 o} · makes String
          let _t16 = rtcall axion_strcat _t12 _t15  ; Δ{_t12 _t15 o} · makes String
          let _t17 = putStrLn _t16  ; Δ{_t16 o}
          ret case _t17 of
        _ ->
      drop _t7 : Out
      drop _t9 : String
      drop xs
      drop xs
      let $fieldleaf1 = field st o  ; Δ{}
      let $updfield1 = field items _t3  ; Δ{}
      let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
      let $updfield2 = field bs _t3  ; Δ{$updfield1c0}
      let $updfield2c1 = call axion_copy_List$B $updfield2  ; Δ{$updfield1c0} · makes List$B
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call hoflam13 y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t1 = call map$$hoflam13 ys  ; Δ{} · makes List$Int
      let _t10 = putStrLn _t9  ; Δ{_t9 o}
      let _t3 = field st o  ; Δ{}
      let _t7 = call mkOut 2  ; Δ{o} · makes Out
      let _t8 = call viaLocal _t7  ; Δ{_t7 o}
      let _t9 = showInt _t8  ; Δ{o} · makes String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_copy_In $fieldleaf1  ; Δ{} · makes In
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret case _t10 of
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
      ret con Nil  ; Δ{} · makes List$Int
      ret update _t3 { nm = "z" bs = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop _t1 : In skip{0 1 3}
    else
    let $fieldleaf0 = field st o  ; Δ{}
    let _d1000000 = update _t1 { n = 1}  ; Δ{_t1} · makes heap
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_B _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call mkIn 1  ; Δ{} · makes In
    let _t2 = > x 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000 _t1} · moves{_d1000000}
    ret call axion_copy_In $fieldleaf0  ; Δ{} · makes In
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$B _dd1  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call mkIn 1  ; Δ{} · makes In
    ret if _t2 then
  ; Δ{c}
  ; Δ{o}
  ; Δ{o}
  ; Δ{o}
  ; Δ{o}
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
  drop _t1 : String
  drop _t10 : String
  drop _t3 : String
  drop _t4 : In skip{0 1 3}
  drop _t4 : In skip{0 1 3}
  drop _t4 : String
  drop _t5 : String
  drop _t6 : String
  drop i : In
  drop o : Out
  drop r : In
  drop r : In
  else
  else
  else
  else
  else
  let $updfield1 = field bs _t0  ; Δ{_t1}
  let $updfield1 = field items _t0  ; Δ{_t3}
  let $updfield1 = field items _t0  ; Δ{_t3}
  let $updfield1 = field items _t0  ; Δ{}
  let $updfield1c0 = call axion_copy_List$B $updfield1  ; Δ{_t1} · makes List$B
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t3} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t3} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
  let $updfield2 = field bs _t0  ; Δ{$updfield1c0}
  let $updfield2 = field nm _t0  ; Δ{$updfield1c0 _t1}
  let $updfield2 = field nm _t0  ; Δ{$updfield1c0 _t3}
  let $updfield2 = field nm _t0  ; Δ{$updfield1c0 _t3}
  let $updfield2c1 = call axion_copy_List$B $updfield2  ; Δ{$updfield1c0} · makes List$B
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t1} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t3} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t3} · makes String
  let $updfield3 = field nm _t0  ; Δ{$updfield1c0 $updfield2c1}
  let $updfield3c2 = rtcall axion_strcat $updfield3 ""  ; Δ{$updfield1c0 $updfield2c1} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_In _dd0  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd4 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = + k 1  ; Δ{}
  let _t0 = > x 1  ; Δ{}
  let _t0 = > x 1  ; Δ{}
  let _t0 = call mkIn k  ; Δ{} · makes In
  let _t0 = call twice o 5  ; Δ{o}
  let _t0 = call viaLocal$f2 o  ; Δ{} · makes In
  let _t0 = call viaLocal$f2 o  ; Δ{} · makes In
  let _t0 = field bid b  ; Δ{}
  let _t0 = field items i  ; Δ{}
  let _t0 = field items i  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t0 = field st o  ; Δ{}
  let _t0 = field st q  ; Δ{}
  let _t1 = call mIn _t0  ; Δ{}
  let _t1 = call mIn _t0  ; Δ{}
  let _t1 = call mIn r  ; Δ{}
  let _t1 = call mIn$own0 _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = call mIn$own0 _t0  ; Δ{_t0} · moves{_t0}
  let _t1 = call mIn$own0 r  ; Δ{r} · moves{r}
  let _t1 = call mkB 9  ; Δ{} · makes B
  let _t1 = call mkB 9  ; Δ{} · makes B
  let _t1 = call sumL _t0  ; Δ{}
  let _t1 = call sumL _t0  ; Δ{}
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = field bw b  ; Δ{}
  let _t1 = showInt _t0  ; Δ{o} · makes String
  let _t1 = showInt k  ; Δ{} · makes String
  let _t10 = showInt k  ; Δ{_t3 _t9} · makes String
  let _t11 = rtcall axion_strcat "in" _t10  ; Δ{_t10 _t3 _t9} · makes String
  let _t2 = * 2 k  ; Δ{_t0}
  let _t2 = + a _t1  ; Δ{}
  let _t2 = call mOut o  ; Δ{_t1 o}
  let _t2 = call mOut o  ; Δ{}
  let _t2 = call mOut o  ; Δ{}
  let _t2 = call mOut$own0 o  ; Δ{}
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t1} · makes List$B
  let _t2 = con Nil  ; Δ{_t1} · makes List$B
  let _t2 = field ev o  ; Δ{}
  let _t2 = field ev o  ; Δ{}
  let _t2 = field n i  ; Δ{}
  let _t2 = field n i  ; Δ{}
  let _t2 = rtcall axion_str_len _t1  ; Δ{}
  let _t2 = rtcall axion_strcat "b" _t1  ; Δ{_t1} · makes String
  let _t3 = + _t1 _t2  ; Δ{}
  let _t3 = + _t1 _t2  ; Δ{}
  let _t3 = call mOut o  ; Δ{}
  let _t3 = call sumL _t2  ; Δ{}
  let _t3 = call sumL _t2  ; Δ{}
  let _t3 = con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$B
  let _t3 = con Cons _t1 _t2  ; Δ{_t1 _t2} · moves{_t1 _t2} · makes List$B
  let _t3 = con Cons k _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t0} · makes List$Int
  let _t3 = showInt _t2  ; Δ{_t1 o} · makes String
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = + _t1 _t3  ; Δ{}
  let _t4 = call mIn r  ; Δ{_t1}
  let _t4 = call mkB k  ; Δ{_t3} · makes B
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t4 = field nm i  ; Δ{}
  let _t4 = field nm i  ; Δ{}
  let _t4 = rtcall axion_strcat " " _t3  ; Δ{_t1 _t3 o} · makes String
  let _t4 = update _t0 { bs = _t3 nm = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t3} · moves{$updfield1c0 $updfield2c1 _t3} · makes heap
  let _t4 = update _t0 { bs = _t3 nm = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t3} · moves{$updfield1c0 $updfield2c1 _t3} · makes heap
  let _t5 = + k 2  ; Δ{_t3 _t4}
  let _t5 = call mIn$own0 r  ; Δ{_t4 r} · moves{r}
  let _t5 = call mIn$own0 r  ; Δ{_t4 r} · moves{r}
  let _t5 = call mOut o  ; Δ{_t1}
  let _t5 = con Cons k _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$Int
  let _t5 = field tag o  ; Δ{}
  let _t5 = field tag o  ; Δ{}
  let _t5 = rtcall axion_str_len _t4  ; Δ{}
  let _t5 = rtcall axion_str_len _t4  ; Δ{}
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4 o} · makes String
  let _t6 = + _t3 _t5  ; Δ{}
  let _t6 = + _t3 _t5  ; Δ{}
  let _t6 = + _t4 _t5  ; Δ{_t1}
  let _t6 = call mOut o  ; Δ{_t4}
  let _t6 = call mOut$own0 o  ; Δ{_t4}
  let _t6 = call mkB _t5  ; Δ{_t3 _t4} · makes B
  let _t6 = putStrLn _t5  ; Δ{_t5 o}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = rtcall axion_str_len _t5  ; Δ{}
  let _t6 = showInt k  ; Δ{_t0 _t5} · makes String
  let _t7 = call mIn r  ; Δ{_t1}
  let _t7 = con Nil  ; Δ{_t3 _t4 _t6} · makes List$B
  let _t7 = field bs i  ; Δ{}
  let _t7 = field bs i  ; Δ{}
  let _t7 = rtcall axion_strcat "o" _t6  ; Δ{_t0 _t5 _t6} · makes String
  let _t8 = call map$$hoflam13 _t7  ; Δ{} · makes List$Int
  let _t8 = call map$$hoflam13 _t7  ; Δ{} · makes List$Int
  let _t8 = con Cons _t6 _t7  ; Δ{_t3 _t4 _t6 _t7} · moves{_t6 _t7} · makes List$B
  let _t9 = call sumL$own0 _t8  ; Δ{_t8} · moves{_t8}
  let _t9 = call sumL$own0 _t8  ; Δ{_t8} · moves{_t8}
  let _t9 = con Cons _t4 _t8  ; Δ{_t3 _t4 _t8} · moves{_t4 _t8} · makes List$B
  let a = call mOut o  ; Δ{}
  let o = call mkOut 3  ; Δ{} · makes Out
  let r = if _t0 then
  let r = if _t0 then
  let r = update _t0 { n = x nm = $updfield3c2 bs = $updfield2c1 items = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 $updfield3c2} · moves{$updfield1c0 $updfield2c1 $updfield3c2} · makes heap
  let r = update _t4 { n = 1}  ; Δ{_t4} · makes heap
  let r = update _t4 { n = 1}  ; Δ{_t4} · makes heap
  ret + _t0 _t2  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret + _t1 _t2  ; Δ{}
  ret + _t2 _t3  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret + _t4 _t6  ; Δ{}
  ret + _t5 _t6  ; Δ{_t4}
  ret + _t5 _t6  ; Δ{_t4}
  ret + _t6 _t7  ; Δ{_t1}
  ret + _t6 _t9  ; Δ{}
  ret + _t6 _t9  ; Δ{}
  ret + a x  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_drop_List$B _dd1  ; Δ{}
  ret call axion_drop_List$B _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret case _t6 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con B k _t2  ; Δ{_t2} · moves{_t2} · makes B
  ret con In _t3 _t9 k _t11  ; Δ{_t11 _t3 _t9} · moves{_t11 _t3 _t9} · makes In
  ret con Out _t0 _t5 _t7  ; Δ{_t0 _t5 _t7} · moves{_t0 _t5 _t7} · makes Out
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update _t0 { items = _t1 nm = $updfield2c1 bs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t1} · moves{$updfield1c0 $updfield2c1 _t1} · makes heap
axion_drop_Array _p  =
axion_drop_B _p  =
axion_drop_In _p  =
axion_drop_In_skip_1 _p  =
axion_drop_In_skip_2 _p  =
axion_drop_List _p  =
axion_drop_List$B _p  =
axion_drop_List$Int _p  =
axion_drop_Out _p  =
axion_drop_Out_skip_0 _p  =
chain o  =
chain$own0 o  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
freshOrRead o x  =
hoflam11 a x  =
hoflam13 b  =
length xs  =
mIn i  =
mIn$own0 i  =
mOut o  =
mOut$own0 o  =
main  =
map$$hoflam13 xs  =
mkB k  =
mkIn k  =
mkOut k  =
sumL xs  =
sumL$own0 xs  =
twice o x  =
updOrRead o x  =
viaLocal o  =
viaLocal$f2 q  =
viaLocal$own0 o  =

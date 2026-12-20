
































                          drop _t19 : String
                          let _d1000000 = putStrLn _t19  ; Δ{_t19}
                          let _t18 = call wO$own0 o  ; Δ{o} · moves{o}
                          let _t19 = showInt _t18  ; Δ{} · makes String
                          ret _d1000000  ; Δ{}
                        _ ->
                      drop _t16 : String
                      let _t15 = call freshUpdate 2  ; Δ{o}
                      let _t16 = showInt _t15  ; Δ{o} · makes String
                      let _t17 = putStrLn _t16  ; Δ{_t16 o}
                      ret case _t17 of
                    _ ->
                  drop _t13 : String
                  let _t12 = call deadShares 1  ; Δ{o}
                  let _t13 = showInt _t12  ; Δ{o} · makes String
                  let _t14 = putStrLn _t13  ; Δ{_t13 o}
                  ret case _t14 of
                _ ->
              drop _t10 : String
              let _t10 = showInt _t9  ; Δ{o} · makes String
              let _t11 = putStrLn _t10  ; Δ{_t10 o}
              let _t9 = call baseCopy 1  ; Δ{o}
              ret case _t11 of
            _ ->
          drop _t7 : String
          let _t6 = call resultLeaves o  ; Δ{o}
          let _t7 = showInt _t6  ; Δ{o} · makes String
          let _t8 = putStrLn _t7  ; Δ{_t7 o}
          ret case _t8 of
        _ ->
      drop _t4 : String
      drop xs
      drop xs
      let _t0 = call hoflam11 z y  ; Δ{y ys}
      let _t0 = call hoflam11 z y  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t3 = call aheadBase o  ; Δ{o}
      let _t4 = showInt _t3  ; Δ{o} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4 o}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret call foldl$$hoflam11 _t0 ys  ; Δ{}
      ret call foldl$$hoflam11$own1 _t0 ys  ; Δ{y ys} · moves{ys}
      ret case _t5 of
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
    let _dd2 = call axion_drop_P _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$P _dd1  ; Δ{}
  ; Δ{o}
  ; Δ{o}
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
  drop $embedfield0 : List$Int
  drop _t1 : String
  drop _t10 : String
  drop _t3 : M skip{2}
  drop _t6 : String
  drop _t8 : M skip{2}
  drop _t8 : M skip{2}
  drop ins : List$Int
  drop ins : List$Int
  drop o : O
  drop r : O skip{1}
  drop r : O skip{1}
  drop u : O skip{0}
  drop u2 : O skip{1 2}
  drop u3 : O skip{0 1 2}
  drop u3 : O skip{0 1 2}
  drop u5 : O skip{0 1 2}
  drop u5 : O skip{0}
  drop u5 : O skip{1 2}
  else
  else
  else
  let $embedfield0 = field ml _t3  ; Δ{_t2 r u3}
  let $embedfield0 = field od r  ; Δ{r u5}
  let $embedfield0 = field od u3  ; Δ{_t2 r u3}
  let $updfield1 = field ml _t0  ; Δ{_t3 u2}
  let $updfield1 = field ml _t0  ; Δ{_t3 u2}
  let $updfield1 = field od o  ; Δ{_t0}
  let $updfield1 = field ps _t0  ; Δ{_t3 r}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t0} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t3 u2} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t3 u2} · makes List$Int
  let $updfield1c0 = call axion_copy_List$P $updfield1  ; Δ{_t3 r} · makes List$P
  let $updfield2 = field ms _t0  ; Δ{$updfield1c0 _t3 r}
  let $updfield2 = field ms _t0  ; Δ{$updfield1c0 _t3 u2}
  let $updfield2 = field ms _t0  ; Δ{$updfield1c0 _t3 u2}
  let $updfield2 = field ot o  ; Δ{$updfield1c0 _t0}
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t0} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t3 r} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t3 u2} · makes String
  let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0 _t3 u2} · makes String
  let $updfield3 = field om o  ; Δ{}
  let $updfield3 = field om o  ; Δ{}
  let $updfield3c0 = call axion_copy_M $updfield3  ; Δ{} · makes M
  let $updfield3c0 = call axion_copy_M $updfield3  ; Δ{} · makes M
  let $updfield4 = field od o  ; Δ{$updfield3c0}
  let $updfield4 = field od o  ; Δ{$updfield3c0}
  let $updfield4c1 = call axion_copy_List$Int $updfield4  ; Δ{$updfield3c0} · makes List$Int
  let $updfield4c1 = call axion_copy_List$Int $updfield4  ; Δ{$updfield3c0} · makes List$Int
  let $updfield5 = field ot o  ; Δ{$updfield3c0 $updfield4c1}
  let $updfield5 = field ot o  ; Δ{$updfield3c0 $updfield4c1}
  let $updfield5c2 = rtcall axion_strcat $updfield5 ""  ; Δ{$updfield3c0 $updfield4c1} · makes String
  let $updfield5c2 = rtcall axion_strcat $updfield5 ""  ; Δ{$updfield3c0 $updfield4c1} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+16  ; Δ{}
  let _dd2 = loadraw _p+24  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
  let _dd4 = call axion_drop_List$P _dd0  ; Δ{}
  let _dd4 = call axion_drop_M _dd0  ; Δ{}
  let _dd4 = call axion_drop_M _dd0  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = * k 3  ; Δ{}
  let _t0 = + x 5  ; Δ{}
  let _t0 = + x 5  ; Δ{}
  let _t0 = call mkM 1  ; Δ{} · makes M
  let _t0 = call mkM k  ; Δ{} · makes M
  let _t0 = call mkP k  ; Δ{} · makes P
  let _t0 = call scalarSkip o  ; Δ{o}
  let _t0 = call sumL xs  ; Δ{}
  let _t0 = call sumL$own0 xs  ; Δ{}
  let _t0 = field om o  ; Δ{}
  let _t0 = field om o  ; Δ{}
  let _t0 = field om r  ; Δ{r}
  let _t0 = field om u2  ; Δ{u2}
  let _t0 = field om u2  ; Δ{u2}
  let _t1 = * 2 k  ; Δ{_t0}
  let _t1 = + k 1  ; Δ{_t0}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call length ins  ; Δ{}
  let _t1 = call mkP 4  ; Δ{u2} · makes P
  let _t1 = call mkP 4  ; Δ{u2} · makes P
  let _t1 = con Nil  ; Δ{r u3} · makes List$Int
  let _t1 = con Nil  ; Δ{r u3} · makes List$Int
  let _t1 = con Nil  ; Δ{r} · makes List$Int
  let _t1 = con Nil  ; Δ{u} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t1 = field mn _t0  ; Δ{}
  let _t1 = field mn _t0  ; Δ{}
  let _t1 = showInt _t0  ; Δ{o} · makes String
  let _t10 = call go$own0 _t7 _t9  ; Δ{_t7 u2 u5} · moves{_t7}
  let _t10 = call go$own0 _t7 _t9  ; Δ{_t7 u2 u5} · moves{_t7}
  let _t10 = field od o  ; Δ{}
  let _t10 = field od o  ; Δ{}
  let _t10 = showInt k  ; Δ{_t5 _t9} · makes String
  let _t11 = + _t5 _t10  ; Δ{u2 u5}
  let _t11 = call sumL _t10  ; Δ{}
  let _t11 = call sumL _t10  ; Δ{}
  let _t11 = rtcall axion_strcat "m" _t10  ; Δ{_t10 _t5 _t9} · makes String
  let _t12 = + _t9 _t11  ; Δ{}
  let _t12 = + _t9 _t11  ; Δ{}
  let _t12 = call wO$own0 u2  ; Δ{u2 u5} · moves{u2}
  let _t13 = field ot o  ; Δ{}
  let _t13 = field ot o  ; Δ{}
  let _t14 = rtcall axion_str_len _t13  ; Δ{}
  let _t14 = rtcall axion_str_len _t13  ; Δ{}
  let _t15 = + _t12 _t14  ; Δ{}
  let _t15 = + _t12 _t14  ; Δ{}
  let _t16 = field oc o  ; Δ{}
  let _t16 = field oc o  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = * 13 _t1  ; Δ{}
  let _t2 = call mkP _t1  ; Δ{_t0} · makes P
  let _t2 = con Cons 1 _t1  ; Δ{_t1 r u3} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1 r u3} · moves{_t1} · makes List$Int
  let _t2 = con Cons 1 _t1  ; Δ{_t1 u} · moves{_t1} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons x _t1  ; Δ{_t1 r} · moves{_t1} · makes List$Int
  let _t2 = con Nil  ; Δ{_t0} · makes List$Int
  let _t2 = con Nil  ; Δ{_t1 u2} · makes List$P
  let _t2 = con Nil  ; Δ{_t1 u2} · makes List$P
  let _t2 = field om o  ; Δ{}
  let _t2 = field om o  ; Δ{}
  let _t2 = putStrLn _t1  ; Δ{_t1 o}
  let _t3 = call axion_copy_List$Int $embedfield0  ; Δ{_t2 r u3} · makes List$Int
  let _t3 = con Cons 2 _t2  ; Δ{_t2 r} · moves{_t2} · makes List$Int
  let _t3 = con Cons 7 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t3 = con Cons _t1 _t2  ; Δ{_t1 _t2 u2} · moves{_t1 _t2} · makes List$P
  let _t3 = con Cons _t1 _t2  ; Δ{_t1 _t2 u2} · moves{_t1 _t2} · makes List$P
  let _t3 = con Cons k _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = con Nil  ; Δ{_t0 _t2} · makes List$P
  let _t3 = field ml _t2  ; Δ{}
  let _t3 = field ml _t2  ; Δ{}
  let _t3 = field om u  ; Δ{_t2 u}
  let _t3 = field om u3  ; Δ{_t2 r u3}
  let _t4 = call axion_copy_List$Int $embedfield0  ; Δ{_t2 r u3} · makes List$Int
  let _t4 = call go$own0 _t2 _t3  ; Δ{_t2 _t3 r u3} · moves{_t2 _t3}
  let _t4 = call sumL _t3  ; Δ{}
  let _t4 = call sumL _t3  ; Δ{}
  let _t4 = con Cons _t1 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t4 = con Cons _t2 _t3  ; Δ{_t0 _t2 _t3} · moves{_t2 _t3} · makes List$P
  let _t4 = field ml _t3  ; Δ{_t2 u}
  let _t4 = update _t0 { ml = _t3 ms = $updfield2c1 ps = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t3 r} · moves{$updfield1c0 $updfield2c1 _t3} · makes heap
  let _t4 = update _t0 { ps = _t3 ms = $updfield2c1 ml = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t3 u2} · moves{$updfield1c0 $updfield2c1 _t3} · makes heap
  let _t4 = update _t0 { ps = _t3 ms = $updfield2c1 ml = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t3 u2} · moves{$updfield1c0 $updfield2c1 _t3} · makes heap
  let _t5 = + _t1 _t4  ; Δ{}
  let _t5 = + _t1 _t4  ; Δ{}
  let _t5 = call go$own0 _t2 _t4  ; Δ{_t2 _t4 r u3} · moves{_t2 _t4}
  let _t5 = call wO u2  ; Δ{u2 u5}
  let _t5 = call wO u5  ; Δ{r u5}
  let _t5 = call wO u5  ; Δ{u2 u5}
  let _t5 = call wO$own0 r  ; Δ{r u3} · moves{r}
  let _t5 = con Cons _t0 _t4  ; Δ{_t0 _t4} · moves{_t0 _t4} · makes List$P
  let _t5 = con Cons k _t4  ; Δ{_t0 _t4} · moves{_t4} · makes List$Int
  let _t6 = + k 2  ; Δ{_t5}
  let _t6 = call axion_copy_List$Int $embedfield0  ; Δ{r u5} · makes List$Int
  let _t6 = con Nil  ; Δ{r u3} · makes List$Int
  let _t6 = con Nil  ; Δ{u2 u5} · makes List$Int
  let _t6 = con Nil  ; Δ{u2 u5} · makes List$Int
  let _t6 = field om o  ; Δ{}
  let _t6 = field om o  ; Δ{}
  let _t6 = showInt k  ; Δ{_t0 _t5} · makes String
  let _t7 = call go a3 _t6  ; Δ{_t6 r u5} · moves{_t6}
  let _t7 = con Cons 1 _t6  ; Δ{_t6 u2 u5} · moves{_t6} · makes List$Int
  let _t7 = con Cons 1 _t6  ; Δ{_t6 u2 u5} · moves{_t6} · makes List$Int
  let _t7 = con Cons 2 _t6  ; Δ{_t6 r u3} · moves{_t6} · makes List$Int
  let _t7 = con Nil  ; Δ{_t5} · makes List$Int
  let _t7 = field ps _t6  ; Δ{}
  let _t7 = field ps _t6  ; Δ{}
  let _t7 = rtcall axion_strcat "o" _t6  ; Δ{_t0 _t5 _t6} · makes String
  let _t8 = call length _t7  ; Δ{}
  let _t8 = call length _t7  ; Δ{}
  let _t8 = con Cons k _t7  ; Δ{_t5 _t7} · moves{_t7} · makes List$Int
  let _t8 = field od r  ; Δ{_t7 r u3}
  let _t8 = field om u5  ; Δ{_t7 u2 u5}
  let _t8 = field om u5  ; Δ{_t7 u2 u5}
  let _t9 = + _t5 _t8  ; Δ{}
  let _t9 = + _t5 _t8  ; Δ{}
  let _t9 = call go$own0 _t7 _t8  ; Δ{_t7 r u3} · moves{_t7}
  let _t9 = con Cons _t6 _t8  ; Δ{_t5 _t8} · moves{_t8} · makes List$Int
  let _t9 = field ml _t8  ; Δ{_t7 u2 u5}
  let _t9 = field ml _t8  ; Δ{_t7 u2 u5}
  let a3 = field od r  ; Δ{r}
  let o = call mkO 5  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO _t0  ; Δ{} · makes O
  let r = call mkO x  ; Δ{} · makes O
  let u = update o { om = _t0 ot = $updfield2c1 od = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 _t0} · moves{$updfield1c0 $updfield2c1 _t0} · makes heap
  let u2 = update o { oc = 0 ot = $updfield5c2 od = $updfield4c1 om = $updfield3c0}  ; Δ{$updfield3c0 $updfield4c1 $updfield5c2} · moves{$updfield3c0 $updfield4c1 $updfield5c2} · makes heap
  let u2 = update o { oc = 0 ot = $updfield5c2 od = $updfield4c1 om = $updfield3c0}  ; Δ{$updfield3c0 $updfield4c1 $updfield5c2} · moves{$updfield3c0 $updfield4c1 $updfield5c2} · makes heap
  let u3 = update r { oc = 8}  ; Δ{r} · makes heap
  let u3 = update r { oc = 8}  ; Δ{r} · makes heap
  let u5 = update r { om = _t4}  ; Δ{_t4 r} · moves{_t4} · makes heap
  let u5 = update u2 { om = _t4}  ; Δ{_t4 u2} · moves{_t4} · makes heap
  let u5 = update u2 { om = _t4}  ; Δ{_t4 u2} · moves{_t4} · makes heap
  ret + _t0 _t2  ; Δ{}
  ret + _t0 _t2  ; Δ{}
  ret + _t11 _t12  ; Δ{u5}
  ret + _t15 _t16  ; Δ{}
  ret + _t15 _t16  ; Δ{}
  ret + _t4 _t5  ; Δ{u3}
  ret + _t5 _t10  ; Δ{u2 u5}
  ret + _t5 _t7  ; Δ{r u5}
  ret + _t5 _t9  ; Δ{r u3}
  ret + a x  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret call axion_drop_List$P _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call axion_drop_M _dd0  ; Δ{}
  ret call foldl$$hoflam11 0 xs  ; Δ{}
  ret call foldl$$hoflam11$own1 0 xs  ; Δ{}
  ret call go$own0 _t2 _t4  ; Δ{_t2 u} · moves{_t2}
  ret case _t2 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret con M _t5 k _t9 _t11  ; Δ{_t11 _t5 _t9} · moves{_t11 _t5 _t9} · makes M
  ret con O _t0 _t5 _t7 k  ; Δ{_t0 _t5 _t7} · moves{_t0 _t5 _t7} · makes O
  ret con P k _t3  ; Δ{_t3} · moves{_t3} · makes P
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
aheadBase o  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$P _p  =
axion_drop_M _p  =
axion_drop_M_skip_2 _p  =
axion_drop_O _p  =
axion_drop_O_skip_0 _p  =
axion_drop_O_skip_1 _p  =
axion_drop_O_skip_1_2 _p  =
axion_drop_O_skip_1_2_3 _p  =
axion_drop_O_skip_3 _p  =
axion_drop_P _p  =
baseCopy x  =
deadShares x  =
foldl$$hoflam11 z xs  =
foldl$$hoflam11$own1 z xs  =
freshUpdate x  =
go xs ins  =
go$own0 xs ins  =
hoflam11 a x  =
length xs  =
main  =
mkM k  =
mkO k  =
mkP k  =
resultLeaves o  =
scalarSkip o  =
sumL xs  =
sumL$own0 xs  =
wO o  =
wO$own0 o  =

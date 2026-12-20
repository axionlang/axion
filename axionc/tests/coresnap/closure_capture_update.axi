





































                      drop _t1 : List$Cl
                      drop _t12 : List$Cl
                      drop _t19 : List$Cl
                      drop _t26 : List$Cl
                      drop _t33 : St skip{0}
                      drop _t34 : List$Cl
                      drop _t37 : String
                      drop k : Keep skip{1}
                      let _d1000000 = putStrLn _t37  ; Δ{_t18 _t25 _t37 k s2 s4}
                      let _t30 = call mk 4  ; Δ{_t18 _t25 s2 s4} · makes St
                      let _t31 = field kf k  ; Δ{_t18 _t25 k s2 s4}
                      let _t32 = callclo _t31 10  ; Δ{_t18 _t25 k s2 s4}
                      let _t33 = field kst k  ; Δ{_t18 _t25 k s2 s4}
                      let _t34 = field cls _t33  ; Δ{_t18 _t25 k s2 s4}
                      let _t35 = call sumCl _t34  ; Δ{_t18 _t25 k s2 s4}
                      let _t36 = + _t32 _t35  ; Δ{_t18 _t25 k s2 s4}
                      let _t37 = showInt _t36  ; Δ{_t18 _t25 k s2 s4} · makes String
                      let k = call keepIt _t30  ; Δ{_t18 _t25 _t30 s2 s4} · moves{_t30} · makes Keep
                      ret _d1000000  ; Δ{_t18 _t25 k s2 s4}
                    _ ->
                  drop _t25 : St skip{0}
                  drop _t28 : String
                  let _t23 = call mk 1  ; Δ{_t18 s2 s4} · makes St
                  let _t24 = con Nothing  ; Δ{_t18 _t23 s2 s4} · makes Maybe$Int
                  let _t25 = call byPick$own1 _t23 _t24  ; Δ{_t18 _t23 _t24 s2 s4} · moves{_t23 _t24} · makes St
                  let _t26 = field cls _t25  ; Δ{_t18 _t25 s2 s4}
                  let _t27 = call sumCl _t26  ; Δ{_t18 _t25 s2 s4}
                  let _t28 = showInt _t27  ; Δ{_t18 _t25 s2 s4} · makes String
                  let _t29 = putStrLn _t28  ; Δ{_t18 _t25 _t28 s2 s4}
                  ret case _t29 of
                _ ->
              drop _t18 : St skip{0}
              drop _t21 : String
              let _t16 = call mk 1  ; Δ{s2 s4} · makes St
              let _t17 = con Just 2  ; Δ{_t16 s2 s4} · makes Maybe$Int
              let _t18 = call byPick$own1 _t16 _t17  ; Δ{_t16 _t17 s2 s4} · moves{_t16 _t17} · makes St
              let _t19 = field cls _t18  ; Δ{_t18 s2 s4}
              let _t20 = call sumCl _t19  ; Δ{_t18 s2 s4}
              let _t21 = showInt _t20  ; Δ{_t18 s2 s4} · makes String
              let _t22 = putStrLn _t21  ; Δ{_t18 _t21 s2 s4}
              ret case _t22 of
            _ ->
          drop _t14 : String
          drop s4 : St skip{0}
          let _t12 = field cls s4  ; Δ{s2 s4}
          let _t13 = call sumCl _t12  ; Δ{s2 s4}
          let _t14 = showInt _t13  ; Δ{s2 s4} · makes String
          let _t15 = putStrLn _t14  ; Δ{_t14 s2 s4}
          let s4 = call both s3 9  ; Δ{s2 s3} · moves{s3} · makes St
          ret case _t15 of
        _ ->
        drop y : Cl
        drop y : Cl
        drop y : Cl
        let _t1 = call filter$$hoflamcap1 _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$Cl
        let _t1 = call filter$$hoflamcap2 _cap0 ys  ; Δ{y ys} · moves{ys} · makes List$Cl
        let _t1 = call filter$$hoflamcap3 _cap0 _cap1 ys  ; Δ{y ys} · moves{ys} · makes List$Cl
        ret 0  ; Δ{}
        ret 1  ; Δ{}
        ret call filter$$hoflamcap1 _cap0 ys  ; Δ{ys} · moves{ys} · makes List$Cl
        ret call filter$$hoflamcap2 _cap0 ys  ; Δ{ys} · moves{ys} · makes List$Cl
        ret call filter$$hoflamcap3 _cap0 _cap1 ys  ; Δ{ys} · moves{ys} · makes List$Cl
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$Cl
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$Cl
        ret con Cons y _t1  ; Δ{_t1 y} · moves{_t1 y} · makes List$Cl
      drop _t10 : String
      drop m
      drop m
      drop st : St
      drop st : St
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$Cl
      else
      else
      else
      else
      let $embedfield0 = field cls st  ; Δ{k}
      let $embedfield0 = field cls st  ; Δ{}
      let $updfield1 = field picked st  ; Δ{_t1 k}
      let $updfield1 = field picked st  ; Δ{_t1}
      let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t1 k} · makes List$String
      let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t1} · makes List$String
      let _rcl2000002 = update st { cls = _t1 picked = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
      let _rcl2000005 = update st { cls = _t1 picked = $updfield1c0}  ; Δ{$updfield1c0 _t1 k} · moves{$updfield1c0 _t1} · makes heap
      let _t0 = call axion_copy_List$Cl $embedfield0  ; Δ{k} · makes List$Cl
      let _t0 = call axion_copy_List$Cl $embedfield0  ; Δ{} · makes List$Cl
      let _t0 = call hoflam10 y  ; Δ{} · makes Cl
      let _t0 = call hoflam10$own0 y  ; Δ{y ys} · moves{y} · makes Cl
      let _t0 = call hoflamcap1 _cap0 y  ; Δ{y ys}
      let _t0 = call hoflamcap2 _cap0 y  ; Δ{y ys}
      let _t0 = call hoflamcap3 _cap0 _cap1 y  ; Δ{y ys}
      let _t0 = call length ys  ; Δ{}
      let _t0 = callclo f y  ; Δ{y ys} · moves{y}
      let _t0 = field cid c  ; Δ{}
      let _t1 = * _t0 7  ; Δ{}
      let _t1 = call filter$$hoflamcap3 k st _t0  ; Δ{_t0 k} · moves{_t0} · makes List$Cl
      let _t1 = call filter$$hoflamcap3 k st _t0  ; Δ{_t0} · moves{_t0} · makes List$Cl
      let _t1 = call map$$hoflam10 ys  ; Δ{_t0} · makes List$Cl
      let _t1 = call map$$hoflam10$own0 ys  ; Δ{_t0 ys} · moves{ys} · makes List$Cl
      let _t1 = call map$Cl f ys  ; Δ{ys} · moves{ys} · makes List
      let _t10 = call sumCl t  ; Δ{}
      let _t10 = showInt _t9  ; Δ{s2 s3} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10 s2 s3}
      let _t2 = field ctags c  ; Δ{}
      let _t3 = + _t1 _t2  ; Δ{}
      let _t4 = field cname c  ; Δ{}
      let _t5 = call mk 2  ; Δ{s2} · makes St
      let _t5 = rtcall axion_str_len _t4  ; Δ{}
      let _t6 = + _t3 _t5  ; Δ{}
      let _t6 = field cls s3  ; Δ{s2 s3}
      let _t7 = call sumCl _t6  ; Δ{s2 s3}
      let _t7 = field cfloat c  ; Δ{}
      let _t8 = field focus s3  ; Δ{s2 s3}
      let _t8 = if _t7 then
      let _t9 = + _t6 _t8  ; Δ{}
      let _t9 = + _t7 _t8  ; Δ{s2 s3}
      let s3 = call both _t5 1  ; Δ{_t5 s2} · moves{_t5} · makes St
      ret + 1 _t0  ; Δ{}
      ret + _t9 _t10  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _rcl2000002  ; Δ{_rcl2000002} · moves{_rcl2000002}
      ret _rcl2000005  ; Δ{_rcl2000005 k} · moves{_rcl2000005}
      ret case _t11 of
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Cl
      ret con Cons _t0 _t1  ; Δ{_t0 _t1} · moves{_t0 _t1} · makes List$Cl
      ret con Cons _t0 _t1  ; Δ{_t1} · moves{_t1}
      ret con Nil  ; Δ{}
      ret con Nil  ; Δ{} · makes List$Cl
      ret con Nil  ; Δ{} · makes List$Cl
      ret con Nil  ; Δ{} · makes List$Cl
      ret con Nil  ; Δ{} · makes List$Cl
      ret con Nil  ; Δ{} · makes List$Cl
      ret if _t0 then
      ret if _t0 then
      ret if _t0 then
      ret st  ; Δ{}
      ret st  ; Δ{}
    Cons c t ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Cons y ys ->
    Just k ->
    Just k ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nothing ->
    Nothing ->
    _ ->
    drop _t2
    drop _t5 : List$Cl
    drop c : Cl
    drop st : St
    drop st : St skip{0}
    let $embedfield0 = field cls st  ; Δ{_t3}
    let $embedfield1 = field cls st  ; Δ{}
    let $updfield1 = field cname c  ; Δ{}
    let $updfield1 = field picked st  ; Δ{_t3}
    let $updfield1 = field picked st  ; Δ{_t4}
    let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t3} · makes List$String
    let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t4} · makes List$String
    let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = call axion_drop_Cl _dd0  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = update st { cls = _t4 picked = $updfield1c0}  ; Δ{$updfield1c0 _t4} · moves{$updfield1c0 _t4} · makes heap
    let _rcl2000003 = update c { cfloat = _t4 cname = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
    let _rcl2000004 = update st { cls = _t3 focus = _t6 picked = $updfield1c0}  ; Δ{$updfield1c0 _t3} · moves{$updfield1c0 _t3} · makes heap
    let _t1 = call axion_copy_List$Cl $embedfield1  ; Δ{} · makes List$Cl
    let _t2 = call filter$$hoflamcap1 st _t1  ; Δ{_t1} · moves{_t1} · makes List$Cl
    let _t2 = closure lam$0 st  ; Δ{} · makes Closure
    let _t2 = field ctags c  ; Δ{}
    let _t3 = call map$$hoflam10$own0 _t2  ; Δ{_t2} · moves{_t2} · makes List$Cl
    let _t3 = field cfloat c  ; Δ{}
    let _t3 = field cid c  ; Δ{}
    let _t3 = field cid c  ; Δ{}
    let _t3 = field cls st  ; Δ{_t2}
    let _t3 = field view st  ; Δ{}
    let _t4 = call axion_copy_List$Cl $embedfield0  ; Δ{_t3} · makes List$Cl
    let _t4 = call map$Cl _t2 _t3  ; Δ{_t2} · makes List$Cl
    let _t4 = call not _t3  ; Δ{}
    let _t4 = field focus st  ; Δ{}
    let _t4 = field focus st  ; Δ{}
    let _t5 = call filter$$hoflamcap2 st _t4  ; Δ{_t3 _t4} · moves{_t4} · makes List$Cl
    let _t6 = call length _t5  ; Δ{_t3 _t5}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret 1  ; Δ{}
    ret == _t3 _t4  ; Δ{}
    ret == _t3 _t4  ; Δ{}
    ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
    ret _rcl2000003  ; Δ{_rcl2000003} · moves{_rcl2000003}
    ret _rcl2000004  ; Δ{_rcl2000004} · moves{_rcl2000004}
    ret c  ; Δ{}
    ret call /=$Int _t2 _t3  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Cl _dd1  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret st  ; Δ{}
    ret st  ; Δ{}
   --> axionc/tests/fixtures/closure_capture_update.axi:31:11
   |
   |           ^ this is `foldr` with a function of the element and the rest's result
  ; Δ{_t18 _t25 s2 s4}
  ; Δ{_t18 s2 s4}
  ; Δ{s2 s3}
  ; Δ{s2 s4}
  ; Δ{s2}
  ; Δ{y ys}
  ; Δ{y ys}
  ; Δ{y ys}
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
  ; Δ{}
  ; Δ{}
  ; Δ{}
  = help: `foldr (\c r -> …) … l` reads (or consumes) the list the same way, natively too
  drop _c0 : St
  drop _t3 : String
  drop c : Cl skip{0 3}
  drop s2 : St skip{0}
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
  else
  else
  let $clocopy0 = call axion_copy_St st  ; Δ{} · makes St
  let $updfield1 = field cname c  ; Δ{}
  let $updfield1 = field cname c  ; Δ{}
  let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{} · makes String
  let $updfield1c0 = rtcall axion_strcat $updfield1 ""  ; Δ{} · makes String
  let _c0 = loadraw _p+24  ; Δ{}
  let _d1000000 = update c { ctags = _t1 cname = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  let _dd0 = band _p 1  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+24  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+24  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = call axion_drop_List$Cl _dd0  ; Δ{}
  let _dd2 = rtcall axion_closure_drop _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = 0  ; Δ{}
  let _t0 = > v 5  ; Δ{}
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = call mk 1  ; Δ{} · makes St
  let _t0 = field cid c  ; Δ{}
  let _t0 = field ctags c  ; Δ{}
  let _t0 = field ctags c  ; Δ{}
  let _t0 = field ctags c  ; Δ{}
  let _t0 = field ctags c  ; Δ{}
  let _t0 = field ctags c  ; Δ{}
  let _t0 = field view st  ; Δ{}
  let _t0 = field view st  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = + _t0 1  ; Δ{}
  let _t1 = == _t0 v  ; Δ{}
  let _t1 = call /=$Int _t0 k  ; Δ{}
  let _t1 = con Cl 1 1 "a" _t0  ; Δ{} · makes Cl
  let _t1 = field cls s2  ; Δ{s2}
  let _t1 = field view st  ; Δ{}
  let _t1 = field view st  ; Δ{}
  let _t1 = field view st  ; Δ{}
  let _t10 = con Nil  ; Δ{_t9} · makes List$String
  let _t11 = con Cons "p" _t10  ; Δ{_t10 _t9} · moves{_t10} · makes List$String
  let _t2 = 1  ; Δ{_t1}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = == _t0 _t1  ; Δ{}
  let _t2 = call sumCl _t1  ; Δ{s2}
  let _t3 = con Cl 2 2 "bb" _t2  ; Δ{_t1} · makes Cl
  let _t3 = showInt _t2  ; Δ{s2} · makes String
  let _t4 = 0  ; Δ{_t1 _t3}
  let _t4 = putStrLn _t3  ; Δ{_t3 s2}
  let _t5 = con Cl 3 1 "ccc" _t4  ; Δ{_t1 _t3} · makes Cl
  let _t6 = con Nil  ; Δ{_t1 _t3 _t5} · makes List$Cl
  let _t7 = con Cons _t5 _t6  ; Δ{_t1 _t3 _t5 _t6} · moves{_t5 _t6} · makes List$Cl
  let _t8 = con Cons _t3 _t7  ; Δ{_t1 _t3 _t7} · moves{_t3 _t7} · makes List$Cl
  let _t9 = con Cons _t1 _t8  ; Δ{_t1 _t8} · moves{_t1 _t8} · makes List$Cl
  let f = closure lam$1 $clocopy0 owning  ; Δ{$clocopy0} · moves{$clocopy0} · makes Closure
  let s1 = call retag _t0 3  ; Δ{_t0} · moves{_t0} · makes St
  let s2 = call retag s1 1  ; Δ{s1} · moves{s1} · makes St
  ret + x _t0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 c} · moves{_d1000000}
  ret call axion_drop_List$String _dd0  ; Δ{}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret call axion_drop_St _dd1  ; Δ{}
  ret call hoflamcap0 st eta$1  ; Δ{} · makes Cl
  ret case _t4 of
  ret case l of
  ret case m of
  ret case m of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret if _dd0 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t0 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret if _t2 then
  ret if b then
  ret record Keep { kf = f kst = st}  ; Δ{f} · moves{f} · makes Keep
  ret record St { cls = _t9 focus = 2 view = v picked = _t11}  ; Δ{_t11 _t9} · moves{_t11 _t9} · makes St
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_free _p  ; Δ{}
  ret update c { ctags = _t1 cname = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
/=$Int x y  =
31 | sumCl l = case l of
axion_drop_Array _p  =
axion_drop_Cl _p  =
axion_drop_Cl_skip_0_3 _p  =
axion_drop_Keep _p  =
axion_drop_Keep_skip_1 _p  =
axion_drop_List _p  =
axion_drop_List$Cl _p  =
axion_drop_List$String _p  =
axion_drop_Maybe$Int _p  =
axion_drop_St _p  =
axion_drop_St_skip_0 _p  =
axion_drop_clo$lam$1 _p  =
both st v  =
byPick st m  =
byPick$own1 st m  =
eq$Int x y  =
filter$$hoflamcap1 _cap0 xs  =
filter$$hoflamcap2 _cap0 xs  =
filter$$hoflamcap3 _cap0 _cap1 xs  =
hint[AX0927]: `sumCl` walks its list as the prelude's `foldr` does
hoflam10 c  =
hoflam10$own0 c  =
hoflamcap0 st c  =
hoflamcap1 st c  =
hoflamcap2 st c  =
hoflamcap3 k st c  =
keepIt st  =
lam$0 [env st]eta$1  =
lam$1 [env st]x  =
length xs  =
main  =
map$$hoflam10 xs  =
map$$hoflam10$own0 xs  =
map$Cl f xs  =
mk v  =
not b  =
retag st v  =
sumCl l  =


















          drop _t14 : W
          drop _t15 : W
          drop _t16 : String
          drop w : W
          let _d1000000 = putStrLn _t16  ; Δ{_t16}
          let _t13 = 1  ; Δ{w}
          let _t14 = call opened w 1 _t13  ; Δ{w} · makes W
          let _t15 = call labelled _t14 7  ; Δ{_t14} · makes W
          let _t16 = call shape _t15  ; Δ{_t15} · makes String
          ret _d1000000  ; Δ{}
        _ ->
        let _t1 = + c 1  ; Δ{c rest}
        let _t2 = call change x rest  ; Δ{c rest} · moves{rest} · makes List$Int
        ret con Cons _t1 rest  ; Δ{c rest} · moves{rest} · makes List$Int
        ret con Cons c _t2  ; Δ{_t2 c} · moves{_t2 c} · makes List$Int
      drop _t10 : W
      drop _t11 : String
      drop b : W
      drop cs
      drop cs
      else
      let _t0 = == c x  ; Δ{c rest}
      let _t0 = call length ys  ; Δ{}
      let _t10 = call labelled b 2  ; Δ{b w} · makes W
      let _t11 = call shape _t10  ; Δ{_t10 w} · makes String
      let _t12 = putStrLn _t11  ; Δ{_t11 w}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t12 of
      ret con Nil  ; Δ{} · makes List$Int
      ret if _t0 then
    Cons c rest ->
    Cons y ys ->
    Nil ->
    Nil ->
    _ ->
    drop w : W
    drop w1 : W skip{0 1 2 3}
    drop w1 : W skip{0 1 2 3}
    drop w1 : W skip{0 1 2 3}
    drop w1 : W skip{0 1 2 3}
    drop w3 : W skip{0 1}
    drop w3 : W skip{0 1}
    let $updfield1 = field cs w  ; Δ{}
    let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
    let $updfield2 = field ks w  ; Δ{$updfield1c0}
    let $updfield2c1 = call axion_copy_List$String $updfield2  ; Δ{$updfield1c0} · makes List$String
    let _d1000000 = w1  ; Δ{w1} · moves{w1}
    let _d1000000 = w1  ; Δ{w1} · moves{w1}
    let _d1000000 = w1  ; Δ{w1} · moves{w1}
    let _d1000000 = w1  ; Δ{w1} · moves{w1}
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = update w { t = n m = _t2 ks = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
    let _rcl2000001 = update w3 { t = _t13}  ; Δ{w1 w3} · makes heap
    let _rcl2000002 = update w3 { t = _t13}  ; Δ{w1 w3} · makes heap
    let _t12 = field t w3  ; Δ{w1 w3}
    let _t12 = field t w3  ; Δ{w1 w3}
    let _t13 = - _t12 1  ; Δ{w1 w3}
    let _t13 = - _t12 1  ; Δ{w1 w3}
    let _t2 = field t w  ; Δ{}
    let _t3 = field m w1  ; Δ{w1}
    let _t3 = field m w1  ; Δ{w1}
    let _t5 = field cs w1  ; Δ{w1}
    let _t5 = field cs w1  ; Δ{w1}
    let _t6 = call change x _t5  ; Δ{w1} · makes List$Int
    let _t6 = call change x _t5  ; Δ{w1} · makes List$Int
    let _t6 = field cs w1  ; Δ{w1}
    let _t6 = field cs w1  ; Δ{w1}
    let _t7 = call change x _t6  ; Δ{w1} · makes List$Int
    let _t7 = call change x _t6  ; Δ{w1} · makes List$Int
    let _t7 = update w1 { cs = _t6}  ; Δ{_t6 w1} · moves{_t6} · makes heap
    let _t7 = update w1 { cs = _t6}  ; Δ{_t6 w1} · moves{_t6} · makes heap
    let _t8 = update w1 { cs = _t7}  ; Δ{_t7 w1} · moves{_t7} · makes heap
    let _t8 = update w1 { cs = _t7}  ; Δ{_t7 w1} · moves{_t7} · makes heap
    ret 0  ; Δ{w1}
    ret 0  ; Δ{w1}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _d1000000  ; Δ{}
    ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
    ret _rcl2000001  ; Δ{_rcl2000001 w1 w3} · moves{_rcl2000001}
    ret _rcl2000002  ; Δ{_rcl2000002 w1 w3} · moves{_rcl2000002}
    ret call /=$Int _t3 x  ; Δ{w1}
    ret call /=$Int _t3 x  ; Δ{w1}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call view _t7 x  ; Δ{_t7 w1} · moves{_t7} · makes W
    ret call view _t7 x  ; Δ{_t7 w1} · moves{_t7} · makes W
    ret call view _t8 n  ; Δ{_t8 w1} · moves{_t8} · makes W
    ret call view _t8 n  ; Δ{_t8 w1} · moves{_t8} · makes W
    ret w  ; Δ{}
    ret w3  ; Δ{w1 w3} · moves{w3}
    ret w3  ; Δ{w1 w3} · moves{w3}
  ; Δ{b w}
  ; Δ{c rest}
  ; Δ{w1 w3}
  ; Δ{w1 w3}
  ; Δ{w1}
  ; Δ{w1}
  ; Δ{w1}
  ; Δ{w1}
  ; Δ{w1}
  ; Δ{w1}
  ; Δ{w}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t10 : String
  drop _t10 : String
  drop _t11 : String
  drop _t11 : String
  drop _t12 : String
  drop _t12 : String
  drop _t13 : String
  drop _t13 : String
  drop _t2 : String
  drop _t2 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t4 : String
  drop _t6 : String
  drop _t6 : String
  drop _t8 : String
  drop _t8 : String
  drop _t8 : String
  drop _t9 : String
  drop _t9 : String
  drop a : W
  drop w : W
  drop w : W
  drop w : W
  drop w2 : W
  drop w2 : W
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
  else
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $embedfield0 = field cs w  ; Δ{}
  let $updfield1 = field cs w2  ; Δ{w1}
  let $updfield1 = field cs w2  ; Δ{w1}
  let $updfield1 = field ks w  ; Δ{_t2}
  let $updfield1 = field ks w  ; Δ{_t2}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{w1} · makes List$Int
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{w1} · makes List$Int
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t2} · makes List$String
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t2} · makes List$String
  let $updfield2 = field ks w2  ; Δ{$updfield1c0 w1}
  let $updfield2 = field ks w2  ; Δ{$updfield1c0 w1}
  let $updfield2c1 = call axion_copy_List$String $updfield2  ; Δ{$updfield1c0 w1} · makes List$String
  let $updfield2c1 = call axion_copy_List$String $updfield2  ; Δ{$updfield1c0 w1} · makes List$String
  let $updfield3 = field ks w  ; Δ{_t2}
  let $updfield3 = field ks w  ; Δ{_t2}
  let $updfield3c0 = call axion_copy_List$String $updfield3  ; Δ{_t2} · makes List$String
  let $updfield3c0 = call axion_copy_List$String $updfield3  ; Δ{_t2} · makes List$String
  let _d1000000 = rtcall axion_strcat _t2 _t13  ; Δ{_t13 _t2} · makes String
  let _d1000000 = rtcall axion_strcat _t2 _t13  ; Δ{_t13 _t2} · makes String
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd2 = call axion_drop_List$Int _dd0  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field cs w  ; Δ{}
  let _t0 = field cs w  ; Δ{}
  let _t0 = field t w  ; Δ{}
  let _t1 = == n _t0  ; Δ{}
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t1 = call axion_copy_List$Int $embedfield0  ; Δ{} · makes List$Int
  let _t1 = call length _t0  ; Δ{}
  let _t1 = call length _t0  ; Δ{}
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = field t w3  ; Δ{w1 w3}
  let _t10 = field t w3  ; Δ{w1 w3}
  let _t10 = rtcall axion_strcat _t6 _t9  ; Δ{_t2 _t4 _t6 _t9} · makes String
  let _t10 = rtcall axion_strcat _t6 _t9  ; Δ{_t2 _t4 _t6 _t9} · makes String
  let _t11 = > _t10 0  ; Δ{w1 w3}
  let _t11 = > _t10 0  ; Δ{w1 w3}
  let _t11 = rtcall axion_strcat " " _t10  ; Δ{_t10 _t2 _t4} · makes String
  let _t11 = rtcall axion_strcat " " _t10  ; Δ{_t10 _t2 _t4} · makes String
  let _t12 = rtcall axion_strcat _t4 _t11  ; Δ{_t11 _t2 _t4} · makes String
  let _t12 = rtcall axion_strcat _t4 _t11  ; Δ{_t11 _t2 _t4} · makes String
  let _t13 = rtcall axion_strcat " " _t12  ; Δ{_t12 _t2} · makes String
  let _t13 = rtcall axion_strcat " " _t12  ; Δ{_t12 _t2} · makes String
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con Cons x _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t2 = showInt _t1  ; Δ{} · makes String
  let _t3 = con Nil  ; Δ{_t2} · makes List$String
  let _t3 = field ks w  ; Δ{_t2}
  let _t3 = field ks w  ; Δ{_t2}
  let _t3 = field ks w1  ; Δ{w1}
  let _t3 = field ks w1  ; Δ{w1}
  let _t4 = con Cons "b" _t3  ; Δ{_t2 _t3} · moves{_t3} · makes List$String
  let _t4 = if sw then
  let _t4 = if sw then
  let _t4 = rtcall axion_str_join "" _t3  ; Δ{w1} · makes String
  let _t4 = rtcall axion_str_join "" _t3  ; Δ{w1} · makes String
  let _t4 = rtcall axion_str_join "," _t3  ; Δ{_t2} · makes String
  let _t4 = rtcall axion_str_join "," _t3  ; Δ{_t2} · makes String
  let _t5 = > x 3  ; Δ{w1}
  let _t5 = > x 3  ; Δ{w1}
  let _t5 = con Cons "a" _t4  ; Δ{_t2 _t4} · moves{_t4} · makes List$String
  let _t5 = field t w  ; Δ{_t2 _t4}
  let _t5 = field t w  ; Δ{_t2 _t4}
  let _t6 = 0  ; Δ{w}
  let _t6 = showInt _t5  ; Δ{_t2 _t4} · makes String
  let _t6 = showInt _t5  ; Δ{_t2 _t4} · makes String
  let _t7 = 1  ; Δ{a w}
  let _t7 = field m w  ; Δ{_t2 _t4 _t6}
  let _t7 = field m w  ; Δ{_t2 _t4 _t6}
  let _t8 = call shape b  ; Δ{b w} · makes String
  let _t8 = field m w2  ; Δ{w1}
  let _t8 = field m w2  ; Δ{w1}
  let _t8 = showInt _t7  ; Δ{_t2 _t4 _t6} · makes String
  let _t8 = showInt _t7  ; Δ{_t2 _t4 _t6} · makes String
  let _t9 = + _t8 1  ; Δ{w1}
  let _t9 = + _t8 1  ; Δ{w1}
  let _t9 = putStrLn _t8  ; Δ{_t8 b w}
  let _t9 = rtcall axion_strcat " " _t8  ; Δ{_t2 _t4 _t6 _t8} · makes String
  let _t9 = rtcall axion_strcat " " _t8  ; Δ{_t2 _t4 _t6 _t8} · makes String
  let a = call opened w 5 _t6  ; Δ{w} · makes W
  let b = call opened a 6 _t7  ; Δ{a w} · makes W
  let n = rtcall axion_str_len _t4  ; Δ{_t4 w1}
  let n = rtcall axion_str_len _t4  ; Δ{_t4 w1}
  let w = record W { cs = _t2 ks = _t5 t = 1 m = 0}  ; Δ{_t2 _t5} · moves{_t2 _t5} · makes W
  let w1 = update w { cs = _t2 ks = $updfield1c0}  ; Δ{$updfield1c0 _t2} · moves{$updfield1c0 _t2} · makes heap
  let w1 = update w { cs = _t2 ks = $updfield1c0}  ; Δ{$updfield1c0 _t2} · moves{$updfield1c0 _t2} · makes heap
  let w1 = update w { cs = _t2 ks = $updfield3c0}  ; Δ{$updfield3c0 _t2} · moves{$updfield3c0 _t2} · makes heap
  let w1 = update w { cs = _t2 ks = $updfield3c0}  ; Δ{$updfield3c0 _t2} · moves{$updfield3c0 _t2} · makes heap
  let w2 = if _t4 then
  let w2 = if _t4 then
  let w2 = if _t5 then
  let w2 = if _t5 then
  let w3 = update w2 { m = _t9 ks = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 w1} · moves{$updfield1c0 $updfield2c1} · makes heap
  let w3 = update w2 { m = _t9 ks = $updfield2c1 cs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1 w1} · moves{$updfield1c0 $updfield2c1} · makes heap
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret case _t9 of
  ret case cs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if _t1 then
  ret if _t11 then
  ret if _t11 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret w2  ; Δ{w1}
  ret w2  ; Δ{w1}
/=$Int x y  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_W _p  =
change x cs  =
eq$Int x y  =
labelled w x  =
labelled$own0 w x  =
length xs  =
main  =
opened w x sw  =
opened$own0 w x sw  =
shape w  =
shape$own0 w  =
view w n  =

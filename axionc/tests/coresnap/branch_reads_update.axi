























                      drop _t27 : H
                      drop _t28 : H
                      drop _t29 : String
                      let _d1000000 = putStrLn _t29  ; Δ{_t29}
                      let _t26 = 0  ; Δ{}
                      let _t27 = call mk 5  ; Δ{} · makes H
                      let _t28 = call takes _t26 _t27  ; Δ{_t27} · makes H
                      let _t29 = call show1 _t28  ; Δ{_t28} · makes String
                      ret _d1000000  ; Δ{}
                    _ ->
                  drop _t22 : H
                  drop _t23 : H
                  drop _t24 : String
                  let _t21 = 1  ; Δ{}
                  let _t22 = call mk 5  ; Δ{} · makes H
                  let _t23 = call takes _t21 _t22  ; Δ{_t22} · makes H
                  let _t24 = call show1 _t23  ; Δ{_t23} · makes String
                  let _t25 = putStrLn _t24  ; Δ{_t24}
                  ret case _t25 of
                _ ->
              drop _t17 : H
              drop _t18 : H
              drop _t19 : String
              let _t17 = call mk 4  ; Δ{} · makes H
              let _t18 = call cased _t17  ; Δ{_t17} · makes H
              let _t19 = call show1 _t18  ; Δ{_t18} · makes String
              let _t20 = putStrLn _t19  ; Δ{_t19}
              ret case _t20 of
            _ ->
          drop _t13 : H
          drop _t14 : H
          drop _t15 : String
          drop _t5 : String
          drop h : H
          let _d1000001 = putStrLn _t5  ; Δ{_t5}
          let _t12 = 0  ; Δ{}
          let _t13 = call mk 1  ; Δ{} · makes H
          let _t14 = call mixed _t12 _t13  ; Δ{_t13} · makes H
          let _t15 = call show1 _t14  ; Δ{_t14} · makes String
          let _t16 = putStrLn _t15  ; Δ{_t15}
          let _t5 = call show1 h  ; Δ{h} · makes String
          ret _d1000001  ; Δ{}
          ret case _t16 of
        _ ->
        _ ->
        let _t2 = field m x  ; Δ{h}
        ret 1  ; Δ{h}
        ret == _t2 0  ; Δ{h}
      drop _t10 : String
      drop _t3
      drop _t8 : H
      drop _t9 : H
      drop h : H skip{1}
      drop w
      else
      let $updfield1 = field names h  ; Δ{_t3 h}
      let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t3 h} · makes List$String
      let _t0 = call length ys  ; Δ{}
      let _t0 = field n x  ; Δ{h}
      let _t1 = call /=$Int _t0 0  ; Δ{h}
      let _t1 = field n x  ; Δ{}
      let _t10 = call show1 _t9  ; Δ{_t9} · makes String
      let _t11 = putStrLn _t10  ; Δ{_t10}
      let _t3 = call doneIf k x  ; Δ{h} · makes D
      let _t4 = rtcall ax_fd_close fd  ; Δ{h}
      let _t4 = update h { d = _t3 names = $updfield1c0}  ; Δ{$updfield1c0 _t3 h} · moves{$updfield1c0 _t3} · makes heap
      let _t7 = 1  ; Δ{}
      let _t8 = call mk 1  ; Δ{} · makes H
      let _t9 = call mixed _t7 _t8  ; Δ{_t8} · makes H
      let k = if _t1 then
      let x = field d h  ; Δ{h}
      ret + 1 _t0  ; Δ{}
      ret + y _t1  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret case _t11 of
      ret case _t4 of
      ret con W fd _t4 c  ; Δ{_t4 h} · moves{_t4} · makes W
    Cons y _ ->
    Cons y ys ->
    Nil ->
    Nil ->
    W fd h c ->
    W fd h c ->
    _ ->
    drop x : D
    let $fieldleaf0 = field xs x  ; Δ{}
    let $fieldleaf0 = field xs x  ; Δ{}
    let $updfield1 = field xs x  ; Δ{}
    let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{} · makes List$Int
    let $updfield2 = field tag x  ; Δ{$updfield1c0}
    let $updfield2c1 = rtcall axion_strcat $updfield2 ""  ; Δ{$updfield1c0} · makes String
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = update x { done = _t0 tag = $updfield2c1 xs = $updfield1c0}  ; Δ{$updfield1c0 $updfield2c1} · moves{$updfield1c0 $updfield2c1} · makes heap
    let _t0 = 1  ; Δ{}
    let _t0 = con Nil  ; Δ{} · makes List$Int
    let _t0 = con Nil  ; Δ{} · makes List$Int
    let _t0 = field n x  ; Δ{}
    let _t0 = field n x  ; Δ{}
    ret "-"  ; Δ{_t1 _t5 _t8}
    ret "-"  ; Δ{_t1 _t5 _t8}
    ret "done"  ; Δ{_t1 _t5 _t8}
    ret "done"  ; Δ{_t1 _t5 _t8}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 1  ; Δ{}
    ret > _t0 0  ; Δ{}
    ret > _t0 0  ; Δ{}
    ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
    ret call axion_copy_D x  ; Δ{} · makes D
    ret call axion_copy_D x  ; Δ{} · makes D
    ret call axion_copy_List$Int $fieldleaf0  ; Δ{} · makes List$Int
    ret call axion_copy_List$Int $fieldleaf0  ; Δ{} · makes List$Int
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
    ret call marked x  ; Δ{} · makes D
    ret call marked x  ; Δ{} · makes D
    ret con Cons 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
    ret con Cons 0 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
    ret x  ; Δ{}
  ; Δ{_t1 _t5 _t8}
  ; Δ{_t1 _t5 _t8}
  ; Δ{_t3}
  ; Δ{h}
  ; Δ{h}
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
  drop _t1 : String
  drop _t1 : String
  drop _t16 : String
  drop _t16 : String
  drop _t17 : String
  drop _t17 : String
  drop _t18 : String
  drop _t18 : String
  drop _t19 : String
  drop _t19 : String
  drop _t20 : String
  drop _t20 : String
  drop _t21 : String
  drop _t21 : String
  drop _t22 : String
  drop _t22 : String
  drop _t23 : String
  drop _t23 : String
  drop _t24 : String
  drop _t24 : String
  drop _t25 : String
  drop _t25 : String
  drop _t5 : String
  drop _t5 : String
  drop _t8 : String
  drop _t8 : String
  drop h : H
  drop h : H skip{0}
  drop h : H skip{0}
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
  let $updfield1 = field names h  ; Δ{_t2}
  let $updfield1 = field names h  ; Δ{_t2}
  let $updfield1 = field names h  ; Δ{_t2}
  let $updfield1 = field names h  ; Δ{}
  let $updfield1 = field names h  ; Δ{}
  let $updfield1 = field xs x  ; Δ{_t1}
  let $updfield1c0 = call axion_copy_List$Int $updfield1  ; Δ{_t1} · makes List$Int
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t2} · makes List$String
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t2} · makes List$String
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{_t2} · makes List$String
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{} · makes List$String
  let $updfield1c0 = call axion_copy_List$String $updfield1  ; Δ{} · makes List$String
  let $updfield2 = field xs x  ; Δ{}
  let $updfield2c0 = call axion_copy_List$Int $updfield2  ; Δ{} · makes List$Int
  let $updfield3 = field tag x  ; Δ{$updfield2c0}
  let $updfield3c1 = rtcall axion_strcat $updfield3 ""  ; Δ{$updfield2c0} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t25  ; Δ{_t1 _t25} · makes String
  let _d1000000 = rtcall axion_strcat _t1 _t25  ; Δ{_t1 _t25} · makes String
  let _d1000000 = update h { d = _t2 names = $updfield1c0}  ; Δ{$updfield1c0 _t2} · moves{$updfield1c0 _t2} · makes heap
  let _d1000000 = update h { d = x2 names = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+32  ; Δ{}
  let _dd2 = call axion_drop_D _dd0  ; Δ{}
  let _dd2 = call axion_drop_D _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call eq$Int x y  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t0 = field a h  ; Δ{}
  let _t0 = field a h  ; Δ{}
  let _t0 = field tag x  ; Δ{}
  let _t0 = field xs x  ; Δ{}
  let _t0 = rtcall ax_fd_memfd 8  ; Δ{}
  let _t1 = 0  ; Δ{}
  let _t1 = 0  ; Δ{}
  let _t1 = call mk 0  ; Δ{} · makes H
  let _t1 = con Cons 3 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t1 = if k then
  let _t1 = if k then
  let _t1 = rtcall axion_strcat _t0 "!"  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t1 = showInt _t0  ; Δ{} · makes String
  let _t10 = field done _t9  ; Δ{_t1 _t5 _t8}
  let _t10 = field done _t9  ; Δ{_t1 _t5 _t8}
  let _t11 = if _t10 then
  let _t11 = if _t10 then
  let _t12 = field d h  ; Δ{_t1 _t5 _t8}
  let _t12 = field d h  ; Δ{_t1 _t5 _t8}
  let _t13 = field tag _t12  ; Δ{_t1 _t5 _t8}
  let _t13 = field tag _t12  ; Δ{_t1 _t5 _t8}
  let _t14 = field names h  ; Δ{_t1 _t5 _t8}
  let _t14 = field names h  ; Δ{_t1 _t5 _t8}
  let _t15 = call length _t14  ; Δ{_t1 _t5 _t8}
  let _t15 = call length _t14  ; Δ{_t1 _t5 _t8}
  let _t16 = showInt _t15  ; Δ{_t1 _t5 _t8} · makes String
  let _t16 = showInt _t15  ; Δ{_t1 _t5 _t8} · makes String
  let _t17 = rtcall axion_strcat " " _t16  ; Δ{_t1 _t16 _t5 _t8} · makes String
  let _t17 = rtcall axion_strcat " " _t16  ; Δ{_t1 _t16 _t5 _t8} · makes String
  let _t18 = rtcall axion_strcat _t13 _t17  ; Δ{_t1 _t17 _t5 _t8} · makes String
  let _t18 = rtcall axion_strcat _t13 _t17  ; Δ{_t1 _t17 _t5 _t8} · makes String
  let _t19 = rtcall axion_strcat " " _t18  ; Δ{_t1 _t18 _t5 _t8} · makes String
  let _t19 = rtcall axion_strcat " " _t18  ; Δ{_t1 _t18 _t5 _t8} · makes String
  let _t2 = con Cons 2 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t2 = con D ys 1 2 _t1 "t"  ; Δ{} · makes D
  let _t2 = con D ys 1 2 _t1 "t"  ; Δ{} · makes D
  let _t2 = con W _t0 _t1 0  ; Δ{_t1} · moves{_t1} · makes W
  let _t2 = field d h  ; Δ{_t1}
  let _t2 = field d h  ; Δ{_t1}
  let _t2 = update x { m = s tag = $updfield3c1 xs = $updfield2c0}  ; Δ{$updfield2c0 $updfield3c1} · moves{$updfield2c0 $updfield3c1} · makes heap
  let _t20 = rtcall axion_strcat _t11 _t19  ; Δ{_t1 _t19 _t5 _t8} · makes String
  let _t20 = rtcall axion_strcat _t11 _t19  ; Δ{_t1 _t19 _t5 _t8} · makes String
  let _t21 = rtcall axion_strcat " " _t20  ; Δ{_t1 _t20 _t5 _t8} · makes String
  let _t21 = rtcall axion_strcat " " _t20  ; Δ{_t1 _t20 _t5 _t8} · makes String
  let _t22 = rtcall axion_strcat _t8 _t21  ; Δ{_t1 _t21 _t5 _t8} · makes String
  let _t22 = rtcall axion_strcat _t8 _t21  ; Δ{_t1 _t21 _t5 _t8} · makes String
  let _t23 = rtcall axion_strcat " " _t22  ; Δ{_t1 _t22 _t5} · makes String
  let _t23 = rtcall axion_strcat " " _t22  ; Δ{_t1 _t22 _t5} · makes String
  let _t24 = rtcall axion_strcat _t5 _t23  ; Δ{_t1 _t23 _t5} · makes String
  let _t24 = rtcall axion_strcat _t5 _t23  ; Δ{_t1 _t23 _t5} · makes String
  let _t25 = rtcall axion_strcat " " _t24  ; Δ{_t1 _t24} · makes String
  let _t25 = rtcall axion_strcat " " _t24  ; Δ{_t1 _t24} · makes String
  let _t3 = call scalars _t2  ; Δ{_t2} · moves{_t2} · makes W
  let _t3 = con Cons k _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  let _t3 = field xs _t2  ; Δ{_t1}
  let _t3 = field xs _t2  ; Δ{_t1}
  let _t4 = 0  ; Δ{_t3}
  let _t4 = call length _t3  ; Δ{_t1}
  let _t4 = call length _t3  ; Δ{_t1}
  let _t5 = con D _t3 k 0 _t4 "t"  ; Δ{_t3} · moves{_t3} · makes D
  let _t5 = showInt _t4  ; Δ{_t1} · makes String
  let _t5 = showInt _t4  ; Δ{_t1} · makes String
  let _t6 = case _t3 of
  let _t6 = con Nil  ; Δ{_t5} · makes List$String
  let _t6 = field d h  ; Δ{_t1 _t5}
  let _t6 = field d h  ; Δ{_t1 _t5}
  let _t7 = con Cons "b" _t6  ; Δ{_t5 _t6} · moves{_t6} · makes List$String
  let _t7 = field m _t6  ; Δ{_t1 _t5}
  let _t7 = field m _t6  ; Δ{_t1 _t5}
  let _t8 = con Cons "a" _t7  ; Δ{_t5 _t7} · moves{_t7} · makes List$String
  let _t8 = showInt _t7  ; Δ{_t1 _t5} · makes String
  let _t8 = showInt _t7  ; Δ{_t1 _t5} · makes String
  let _t9 = field d h  ; Δ{_t1 _t5 _t8}
  let _t9 = field d h  ; Δ{_t1 _t5 _t8}
  let s = case _t0 of
  let x = field d h  ; Δ{}
  let x = field d h  ; Δ{}
  let x = field d h  ; Δ{}
  let x = field d h  ; Δ{}
  let x = field d h  ; Δ{}
  let x2 = if _t1 then
  let x2 = if _t1 then
  let ys = if k then
  let ys = if k then
  ret == x y  ; Δ{}
  ret _d1000000  ; Δ{_d1000000 h} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000 h} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_H _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$String _dd0  ; Δ{}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret call axion_drop_List$String _dd1  ; Δ{}
  ret case _t6 of
  ret case w of
  ret case xs of
  ret con H k _t5 _t8  ; Δ{_t5 _t8} · moves{_t5 _t8} · makes H
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret if _t0 then
  ret if k then
  ret rtcall axion_array_free _p  ; Δ{}
  ret update h { a = s d = _t2 names = $updfield1c0}  ; Δ{$updfield1c0 _t2} · moves{$updfield1c0 _t2} · makes heap
  ret update h { d = _t2 names = $updfield1c0}  ; Δ{$updfield1c0 _t2} · moves{$updfield1c0 _t2} · makes heap
  ret update h { d = x2 names = $updfield1c0}  ; Δ{$updfield1c0} · moves{$updfield1c0} · makes heap
  ret update x { tag = _t1 xs = $updfield1c0}  ; Δ{$updfield1c0 _t1} · moves{$updfield1c0 _t1} · makes heap
/=$Int x y  =
axion_drop_Array _p  =
axion_drop_D _p  =
axion_drop_H _p  =
axion_drop_H_skip_0 _p  =
axion_drop_H_skip_1 _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_W _p  =
cased h  =
doneIf k x  =
eq$Int x y  =
length xs  =
main  =
marked x  =
mixed k h  =
mixed$own1 k h  =
mk k  =
scalars w  =
show1 h  =
show1$own0 h  =
takes k h  =
takes$own1 k h  =















          drop t
          let _t0 = con Cons t acc  ; Δ{rest t} · moves{t} · makes List$T
          ret call keepB _t0 rest  ; Δ{_t0 rest} · moves{_t0 rest} · makes List$T
          ret call keepB acc rest  ; Δ{rest} · moves{rest} · makes List$T
        A n ->
        _ ->
        drop ls : List$String
        ret 5  ; Δ{}
        ret call consume ls  ; Δ{l ls rest} · moves{ls}
      drop _t34 : List$T
      drop _t36 : String
      drop ls
      drop ls
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs
      drop xs : List$String
      else
      let _d1000000 = putStrLn _t36  ; Δ{_t36}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$T _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = call axion_drop_T _dd2  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _t0 = call append$String zs ys  ; Δ{z zs} · moves{zs} · makes List$String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call reverse$String ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t0 = rtcall axion_str_len l  ; Δ{l ls rest}
      let _t1 = > _t0 1  ; Δ{l ls rest}
      let _t1 = con Nil  ; Δ{_t0 y}
      let _t2 = con Cons y _t1  ; Δ{_t0 y} · moves{y}
      let _t24 = con Nil  ; Δ{} · makes List$T
      let _t25 = con A 1  ; Δ{_t24} · makes T
      let _t26 = con B "x"  ; Δ{_t24 _t25} · makes T
      let _t27 = con A 2  ; Δ{_t24 _t25 _t26} · makes T
      let _t28 = con B "y"  ; Δ{_t24 _t25 _t26 _t27} · makes T
      let _t29 = con Nil  ; Δ{_t24 _t25 _t26 _t27 _t28} · makes List$T
      let _t30 = con Cons _t28 _t29  ; Δ{_t24 _t25 _t26 _t27 _t28 _t29} · moves{_t28 _t29} · makes List$T
      let _t31 = con Cons _t27 _t30  ; Δ{_t24 _t25 _t26 _t27 _t30} · moves{_t27 _t30} · makes List$T
      let _t32 = con Cons _t26 _t31  ; Δ{_t24 _t25 _t26 _t31} · moves{_t26 _t31} · makes List$T
      let _t33 = con Cons _t25 _t32  ; Δ{_t24 _t25 _t32} · moves{_t25 _t32} · makes List$T
      let _t34 = call keepB _t24 _t33  ; Δ{_t24 _t33} · moves{_t24 _t33} · makes List$T
      let _t35 = call length _t34  ; Δ{_t34}
      let _t36 = call show$Int _t35  ; Δ{} · makes String
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret acc  ; Δ{}
      ret call append$String _t0 _t2  ; Δ{_t0} · moves{_t0} · makes List$String
      ret call consume ls  ; Δ{l ls rest} · moves{ls}
      ret case t of
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{}
      ret if _t1 then
      ret ys  ; Δ{}
    Cons l rest ->
    Cons l rest ->
    Cons t rest ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    else
    else
    else
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{l ls rest}
  ; Δ{rest t}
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
  drop _t0 : List$String
  drop _t22 : String
  else
  else
  else
  else
  let _d1000000 = call length _t0  ; Δ{_t0}
  let _dd2 = == _tag 1  ; Δ{}
  let _dd3 = if _dd2 then
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _dd7 = if _dd6 then
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = call reverse$String xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t1 = con Cons "b" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t10 = con Cons "ab" _t9  ; Δ{_t9} · moves{_t9} · makes List$String
  let _t11 = call passIf _t10  ; Δ{_t10} · moves{_t10}
  let _t12 = + _t7 _t11  ; Δ{}
  let _t13 = con Nil  ; Δ{} · makes List$String
  let _t14 = call pass _t13  ; Δ{_t13} · moves{_t13}
  let _t15 = + _t12 _t14  ; Δ{}
  let _t16 = con Nil  ; Δ{} · makes List$String
  let _t17 = con Cons "y" _t16  ; Δ{_t16} · moves{_t16} · makes List$String
  let _t18 = con Cons "x" _t17  ; Δ{_t17} · moves{_t17} · makes List$String
  let _t19 = call pass _t18  ; Δ{_t18} · moves{_t18}
  let _t2 = con Cons "a" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t20 = + _t15 _t19  ; Δ{}
  let _t21 = - _t20 2  ; Δ{}
  let _t22 = call show$Int _t21  ; Δ{} · makes String
  let _t23 = putStrLn _t22  ; Δ{_t22}
  let _t3 = call pass _t2  ; Δ{_t2} · moves{_t2}
  let _t4 = con Nil  ; Δ{} · makes List$String
  let _t5 = con Cons "c" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call passIf _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = + _t3 _t6  ; Δ{}
  let _t8 = con Nil  ; Δ{} · makes List$String
  let _t9 = con Cons "c" _t8  ; Δ{_t8} · moves{_t8} · makes List$String
  let _tag = loadraw _p+0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case _t23 of
  ret case ls of
  ret case ls of
  ret case xs of
  ret case xs of
  ret case xs of
  ret case xs of
  ret rtcall axion_array_free _p  ; Δ{}
  ret showInt x  ; Δ{} · makes String
append$String xs ys  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$String _p  =
axion_drop_List$T _p  =
axion_drop_T _p  =
consume xs  =
keepB acc xs  =
length xs  =
main  =
pass ls  =
passIf ls  =
reverse$String xs  =
show$Int x  =

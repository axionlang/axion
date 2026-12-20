












      drop _t13 : St
      drop _t23 : List$Int
      drop _t30 : St skip{2}
      drop _t31 : String
      drop _t32 : String
      drop _t33 : String
      drop _t34 : String
      drop _t35 : String
      drop b : Out skip{0}
      drop ks
      drop ks
      drop p : String
      drop q : String
      drop s : St skip{0 2}
      drop s : St skip{0 2}
      let $embedfield0 = field nm s1  ; Δ{a b o1 p}
      let $embedfield1 = field nm s1  ; Δ{a b o1}
      let _d1000000 = putStrLn _t35  ; Δ{_t35 a b o1}
      let _t0 = call length ys  ; Δ{}
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t0 = con Nil  ; Δ{} · makes List$Int
      let _t1 = field n s  ; Δ{k rest}
      let _t1 = field n s  ; Δ{}
      let _t2 = + _t1 k  ; Δ{k rest}
      let _t2 = + _t1 k  ; Δ{}
      let _t28 = rtcall axion_strcat $embedfield1 ""  ; Δ{a b o1} · makes String
      let _t29 = rtcall axion_strcat $embedfield0 ""  ; Δ{a b o1 p} · makes String
      let _t3 = field xs s  ; Δ{k rest}
      let _t3 = field xs s  ; Δ{}
      let _t30 = field st b  ; Δ{a b o1 p q}
      let _t31 = field nm _t30  ; Δ{a b o1 p q}
      let _t32 = rtcall axion_strcat " " _t31  ; Δ{a b o1 p q} · makes String
      let _t33 = rtcall axion_strcat q _t32  ; Δ{_t32 a b o1 p q} · makes String
      let _t34 = rtcall axion_strcat " " _t33  ; Δ{_t33 a b o1 p} · makes String
      let _t35 = rtcall axion_strcat p _t34  ; Δ{_t34 a b o1 p} · makes String
      let _t4 = con Cons k _t3  ; Δ{k rest} · moves{k} · makes List$Int
      let _t4 = con Cons k _t3  ; Δ{} · makes List$Int
      let _t5 = update s { n = _t2 xs = _t4}  ; Δ{_t4 rest} · moves{_t4} · makes heap
      let _t5 = update s { n = _t2 xs = _t4}  ; Δ{_t4} · moves{_t4} · makes heap
      let p = call keepName _t28 1  ; Δ{_t28 a b o1} · moves{_t28} · makes String
      let q = call keepName _t29 0  ; Δ{_t29 a b o1 p} · moves{_t29} · makes String
      let s1 = field st b  ; Δ{a b o1}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{a b o1}
      ret call step _t5 rest  ; Δ{_t5 s} · moves{_t5} · makes Out
      ret call step$own1 _t5 rest  ; Δ{_t5 rest s} · moves{_t5 rest} · makes Out
      ret con Out s _t0  ; Δ{_t0} · moves{_t0} · makes Out
      ret con Out s _t0  ; Δ{_t0} · moves{_t0} · makes Out
    Cons k rest ->
    Cons k rest ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    drop s : String
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = rtcall axion_strcat s "!"  ; Δ{} · makes String
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _rcl2000000  ; Δ{_rcl2000000} · moves{_rcl2000000}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret s  ; Δ{}
  ; Δ{a b o1}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t22 : St skip{0}
  drop _t26 : String
  drop a : Out skip{0}
  drop o1 : Out skip{0}
  else
  else
  else
  let $embedfield2 = field st o1  ; Δ{a o1}
  let $embedfield3 = field st o1  ; Δ{o1}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+0  ; Δ{}
  let _dd0 = loadraw _p+16  ; Δ{}
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = loadraw _p+16  ; Δ{}
  let _dd1 = loadraw _p+8  ; Δ{}
  let _dd1 = rtcall axion_str_drop _dd0  ; Δ{}
  let _dd2 = call axion_drop_St _dd0  ; Δ{}
  let _dd2 = rtcall axion_str_drop _dd1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = > k 0  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$Int
  let _t1 = con Cons 2 _t0  ; Δ{_t0} · moves{_t0} · makes List$Int
  let _t10 = con Nil  ; Δ{_t9 a o1} · makes List$Int
  let _t11 = con Cons 4 _t10  ; Δ{_t10 _t9 a o1} · moves{_t10} · makes List$Int
  let _t12 = con Cons 3 _t11  ; Δ{_t11 _t9 a o1} · moves{_t11} · makes List$Int
  let _t13 = field st a  ; Δ{a b o1}
  let _t14 = field n _t13  ; Δ{a b o1}
  let _t15 = field st b  ; Δ{a b o1}
  let _t16 = field n _t15  ; Δ{a b o1}
  let _t17 = + _t14 _t16  ; Δ{a b o1}
  let _t18 = field st b  ; Δ{a b o1}
  let _t19 = field xs _t18  ; Δ{a b o1}
  let _t2 = con Cons 1 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t20 = call length _t19  ; Δ{a b o1}
  let _t21 = + _t17 _t20  ; Δ{a b o1}
  let _t22 = field st o1  ; Δ{a b o1}
  let _t23 = field xs _t22  ; Δ{a b o1}
  let _t24 = call length _t23  ; Δ{a b o1}
  let _t25 = + _t21 _t24  ; Δ{a b o1}
  let _t26 = showInt _t25  ; Δ{a b o1} · makes String
  let _t27 = putStrLn _t26  ; Δ{_t26 a b o1}
  let _t3 = con St _t2 0 "one"  ; Δ{_t2} · moves{_t2} · makes St
  let _t4 = con Nil  ; Δ{_t3} · makes List$Int
  let _t5 = con Cons 1 _t4  ; Δ{_t3 _t4} · moves{_t4} · makes List$Int
  let _t6 = call axion_copy_St $embedfield3  ; Δ{o1} · makes St
  let _t7 = con Nil  ; Δ{_t6 o1} · makes List$Int
  let _t8 = con Cons 2 _t7  ; Δ{_t6 _t7 o1} · moves{_t7} · makes List$Int
  let _t9 = call axion_copy_St $embedfield2  ; Δ{a o1} · makes St
  let a = call step$own1 _t6 _t8  ; Δ{_t6 _t8 o1} · moves{_t6 _t8} · makes Out
  let b = call step$own1 _t9 _t12  ; Δ{_t12 _t9 a o1} · moves{_t12 _t9} · makes Out
  let o1 = call step$own1 _t3 _t5  ; Δ{_t3 _t5} · moves{_t3 _t5} · makes Out
  ret 0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd0  ; Δ{}
  ret call axion_drop_List$Int _dd1  ; Δ{}
  ret case _t27 of
  ret case ks of
  ret case ks of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret if _t0 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_Out _p  =
axion_drop_Out_skip_0 _p  =
axion_drop_St _p  =
axion_drop_St_skip_0 _p  =
axion_drop_St_skip_2 _p  =
keepName s k  =
length xs  =
main  =
step s ks  =
step$own1 s ks  =

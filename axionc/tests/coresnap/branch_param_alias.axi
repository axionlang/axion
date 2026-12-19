











        ret c  ; Δ{rest x}
        ret c  ; Δ{}
        ret p  ; Δ{rest x}
        ret p  ; Δ{}
      drop _t23 : String
      drop _t24 : String
      drop _t25 : String
      drop c : Sel
      drop p : Sel
      drop xs
      drop xs : List$Int
      else
      else
      let _d1000000 = putStrLn _t25  ; Δ{_t25}
      let _t0 = == x 0  ; Δ{rest x}
      let _t0 = == x 0  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t1 = field so sel  ; Δ{rest x}
      let _t1 = field so sel  ; Δ{}
      let _t2 = field sm sel  ; Δ{rest x}
      let _t2 = field sm sel  ; Δ{}
      let _t23 = call names c  ; Δ{c p} · makes String
      let _t24 = call names p  ; Δ{_t23 p} · makes String
      let _t25 = rtcall axion_strcat _t23 _t24  ; Δ{_t23 _t24} · makes String
      let _t3 = call length _t2  ; Δ{rest x}
      let _t3 = call length _t2  ; Δ{}
      let _t4 = + _t1 _t3  ; Δ{rest x}
      let _t4 = + _t1 _t3  ; Δ{}
      let _t5 = call walk c p rest  ; Δ{}
      let _t5 = call walk$own2 c p rest  ; Δ{rest x} · moves{rest}
      let sel = if _t0 then
      let sel = if _t0 then
      ret + 1 _t0  ; Δ{}
      ret + _t4 _t5  ; Δ{x}
      ret + _t4 _t5  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{}
      ret a  ; Δ{}
      ret b  ; Δ{}
      ret c  ; Δ{}
    0 ->
    1 ->
    Cons x rest ->
    Cons x rest ->
    Cons y ys ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    _ ->
    let _dd0 = loadraw _p+0  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd1 = loadraw _p+8  ; Δ{}
    let _dd2 = rtcall axion_str_drop _dd0  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
    ret call axion_drop_List$String _dd1  ; Δ{}
  ; Δ{c p}
  ; Δ{rest x}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t13 : String
  drop _t15 : Sel
  drop _t17 : String
  drop _t18 : String
  drop _t19 : String
  drop _t20 : String
  drop _t21 : String
  drop _t8 : List$Int
  drop _t9 : String
  drop s : Sel
  else
  else
  else
  let _d1000000 = rtcall axion_str_join "," _t0  ; Δ{} · makes String
  let _dd0 = loadraw _p+8  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _dd3 = band _p 1  ; Δ{}
  let _dfree = rtcall axion_free _p  ; Δ{}
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t0 = field sm s  ; Δ{}
  let _t0 = field sm s  ; Δ{}
  let _t1 = con Cons "a" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t10 = field so c  ; Δ{_t9 c p}
  let _t11 = field so p  ; Δ{_t9 c p}
  let _t12 = + _t10 _t11  ; Δ{_t9 c p}
  let _t13 = showInt _t12  ; Δ{_t9 c p} · makes String
  let _t14 = con Nil  ; Δ{_t13 _t9 c p} · makes List$String
  let _t15 = con Sel 5 _t14  ; Δ{_t13 _t14 _t9 c p} · moves{_t14} · makes Sel
  let _t16 = call three 1 c p _t15  ; Δ{_t13 _t15 _t9 c p}
  let _t17 = showInt _t16  ; Δ{_t13 _t9 c p} · makes String
  let _t18 = rtcall axion_strcat " " _t17  ; Δ{_t13 _t17 _t9 c p} · makes String
  let _t19 = rtcall axion_strcat _t13 _t18  ; Δ{_t13 _t18 _t9 c p} · makes String
  let _t2 = con Nil  ; Δ{c} · makes List$String
  let _t20 = rtcall axion_strcat " " _t19  ; Δ{_t19 _t9 c p} · makes String
  let _t21 = rtcall axion_strcat _t9 _t20  ; Δ{_t20 _t9 c p} · makes String
  let _t22 = putStrLn _t21  ; Δ{_t21 c p}
  let _t3 = con Cons "c" _t2  ; Δ{_t2 c} · moves{_t2} · makes List$String
  let _t4 = con Cons "b" _t3  ; Δ{_t3 c} · moves{_t3} · makes List$String
  let _t5 = con Nil  ; Δ{c p} · makes List$Int
  let _t6 = con Cons 1 _t5  ; Δ{_t5 c p} · moves{_t5} · makes List$Int
  let _t7 = con Cons 1 _t6  ; Δ{_t6 c p} · moves{_t6} · makes List$Int
  let _t8 = con Cons 0 _t7  ; Δ{_t7 c p} · moves{_t7} · makes List$Int
  let _t9 = showInt n  ; Δ{c p} · makes String
  let c = con Sel 1 _t1  ; Δ{_t1} · moves{_t1} · makes Sel
  let n = call walk c p _t8  ; Δ{_t8 c p}
  let p = con Sel 10 _t4  ; Δ{_t4 c} · moves{_t4} · makes Sel
  let s = case k of
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret call axion_drop_List$String _dd0  ; Δ{}
  ret case _t22 of
  ret case xs of
  ret case xs of
  ret case xs of
  ret field so s  ; Δ{}
  ret if _dd1 then
  ret if _dd1 then
  ret if _dd3 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_str_join "," _t0  ; Δ{} · makes String
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$String _p  =
axion_drop_Sel _p  =
length xs  =
main  =
names s  =
names$own0 s  =
three k a b c  =
walk c p xs  =
walk$own2 c p xs  =













      drop xs
      drop xs
      drop xs
      drop xs
      let _t0 = call foldr f z ys  ; Δ{y ys} · moves{ys}
      let _t0 = call foldr$Int$String f z ys  ; Δ{y ys} · moves{ys} · makes String
      ret callclo f y _t0  ; Δ{_t0 y} · moves{_t0 y}
      ret callclo f y _t0  ; Δ{y} · moves{y}
      ret z  ; Δ{}
      ret z  ; Δ{}
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret call axion_drop_List _dd0  ; Δ{}
    ret call axion_drop_List$Int _dd0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0
  drop _t0
  drop _t4 : List$Int
  drop _t5 : String
  drop acc : String
  else
  else
  let $aliascopy0 = call axion_copy_List$Int x  ; Δ{} · makes List$Int
  let $aliascopy0 = rtcall axion_strcat v ""  ; Δ{} · makes String
  let $aliascopy0 = x  ; Δ{}
  let _d1000000 = call foldr _t0 v xs  ; Δ{_t0}
  let _d1000000 = call foldr$Int$String _t0 v _t1  ; Δ{_t0 _t1} · moves{_t1} · makes String
  let _d1000000 = putStrLn _t5  ; Δ{_t5}
  let _dd1 = band _p 1  ; Δ{}
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = closure lam$0 v  ; Δ{} · makes Closure
  let _t0 = closure lam$1 v  ; Δ{} · makes Closure
  let _t0 = rtcall axion_strcat "last" "!"  ; Δ{} · makes String
  let _t1 = call copy~$List$Int xs  ; Δ{_t0} · makes List$Int
  let _t1 = con Nil  ; Δ{_t0} · makes List$Int
  let _t2 = con Cons 3 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List$Int
  let _t3 = con Cons 2 _t2  ; Δ{_t0 _t2} · moves{_t2} · makes List$Int
  let _t4 = con Cons 1 _t3  ; Δ{_t0 _t3} · moves{_t3} · makes List$Int
  let _t5 = call keepLast$String$Int _t0 _t4  ; Δ{_t0 _t4} · moves{_t0} · makes String
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
  ret $aliascopy0  ; Δ{}
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret case xs of
  ret if _dd1 then
  ret if _dd1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret v  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
copy~$List$Int x  =
copy~$List$Int$own0 x  =
foldr f z xs  =
foldr$Int$String f z xs  =
keepLast v xs  =
keepLast$String$Int v xs  =
lam$0 [env v]x acc  =
lam$1 [env v]x acc  =
main  =

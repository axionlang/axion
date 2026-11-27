












      drop _t0 : String
      drop _t0 : String
      drop _t0 : String
      drop _t1 : String
      drop _t25 : String
      drop xs
      drop xs
      drop xs
      drop xs : List$String
      drop xs : List$String
      drop xs : List$String
      let _d1000000 = putStrLn _t25  ; Δ{_t25}
      let _d1000000 = rtcall axion_str_len _t0  ; Δ{_t0}
      let _d1000000 = rtcall axion_strcat " " _t1  ; Δ{_t1} · makes String
      let _d1000000 = rtcall axion_strcat s _t0  ; Δ{_t0} · makes String
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$String _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_str_drop _dd2  ; Δ{}
      let _rcl2000001 = call length xs  ; Δ{}
      let _t0 = call append$String zs ys  ; Δ{z zs} · moves{zs} · makes List$String
      let _t0 = call length ys  ; Δ{}
      let _t0 = call reverse$String ys  ; Δ{y ys} · moves{ys} · makes List$String
      let _t0 = call unwords xs  ; Δ{} · makes String
      let _t0 = call unwordsRest ss  ; Δ{} · makes String
      let _t0 = call unwordsRest ts  ; Δ{} · makes String
      let _t1 = con Nil  ; Δ{_t0 y}
      let _t1 = rtcall axion_strcat t _t0  ; Δ{_t0} · makes String
      let _t10 = con Nil  ; Δ{} · makes List$String
      let _t11 = con Cons "b" _t10  ; Δ{_t10} · moves{_t10} · makes List$String
      let _t12 = con Cons "a" _t11  ; Δ{_t11} · moves{_t11} · makes List$String
      let _t13 = call k 0 _t12  ; Δ{_t12} · moves{_t12}
      let _t14 = con Nil  ; Δ{} · makes List$String
      let _t15 = con Cons "e" _t14  ; Δ{_t14} · moves{_t14} · makes List$String
      let _t16 = con Cons "d" _t15  ; Δ{_t15} · moves{_t15} · makes List$String
      let _t17 = con Cons "c" _t16  ; Δ{_t16} · moves{_t16} · makes List$String
      let _t18 = call k 1 _t17  ; Δ{_t17} · moves{_t17}
      let _t19 = + _t13 _t18  ; Δ{}
      let _t2 = con Cons y _t1  ; Δ{_t0 y} · moves{y}
      let _t20 = con Nil  ; Δ{} · makes List$String
      let _t21 = con Cons "z" _t20  ; Δ{_t20} · moves{_t20} · makes List$String
      let _t22 = con Cons "xy" _t21  ; Δ{_t21} · moves{_t21} · makes List$String
      let _t23 = call k 2 _t22  ; Δ{_t22} · moves{_t22}
      let _t24 = + _t19 _t23  ; Δ{}
      let _t25 = call show$Int _t24  ; Δ{} · makes String
      ret ""  ; Δ{}
      ret ""  ; Δ{}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret _d1000000  ; Δ{}
      ret _d1000000  ; Δ{}
      ret _rcl2000001  ; Δ{}
      ret call append$String _t0 _t2  ; Δ{_t0} · moves{_t0} · makes List$String
      ret call consume xs  ; Δ{}
      ret con Cons z _t0  ; Δ{_t0 z} · moves{_t0 z}
      ret con Nil  ; Δ{}
      ret ys  ; Δ{}
    0 ->
    1 ->
    Cons s ss ->
    Cons t ts ->
    Cons y ys ->
    Cons y ys ->
    Cons z zs ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    Nil ->
    _ ->
    _ ->
    drop xs : List$String
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _rcl2000000 = call length xs  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _rcl2000000  ; Δ{}
    ret call consume xs  ; Δ{}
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
  drop _t8 : String
  else
  else
  else
  let _d1000000 = call length _t0  ; Δ{_t0}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _t0 = call length xs  ; Δ{}
  let _t0 = call reverse$String xs  ; Δ{} · makes List$String
  let _t0 = con Nil  ; Δ{} · makes List$String
  let _t1 = > _t0 1  ; Δ{}
  let _t1 = case n of
  let _t1 = con Cons "b" _t0  ; Δ{_t0} · moves{_t0} · makes List$String
  let _t2 = * 10 _t1  ; Δ{}
  let _t2 = con Cons "a" _t1  ; Δ{_t1} · moves{_t1} · makes List$String
  let _t2 = if _t1 then
  let _t3 = call h _t2  ; Δ{_t2} · moves{_t2}
  let _t4 = con Nil  ; Δ{} · makes List$String
  let _t5 = con Cons "c" _t4  ; Δ{_t4} · moves{_t4} · makes List$String
  let _t6 = call h _t5  ; Δ{_t5} · moves{_t5}
  let _t7 = + _t3 _t6  ; Δ{}
  let _t8 = call show$Int _t7  ; Δ{} · makes String
  let _t9 = putStrLn _t8  ; Δ{_t8}
  ret + 1 _t2  ; Δ{}
  ret + _t2 n  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case _t9 of
  ret case ss of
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
consume xs  =
h xs  =
k n xs  =
length xs  =
main  =
reverse$String xs  =
show$Int x  =
unwords xs  =
unwordsRest ss  =

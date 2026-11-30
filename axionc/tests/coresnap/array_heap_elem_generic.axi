










      drop xs
      drop xs
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _t0 = call length ys  ; Δ{}
      let _t0 = con Cons y acc  ; Δ{y ys} · moves{y}
      ret + 1 _t0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret acc  ; Δ{}
      ret call reverseOnto$Int ys _t0  ; Δ{ys} · moves{ys} · makes List$Int
    Cons y ys ->
    Cons y ys ->
    Nil ->
    Nil ->
    else
    else
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : List$Int
  drop _t2 : List$Int
  drop _t5 : List$Int
  drop a : Array$List$Int
  else
  else
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _i = - _n 1  ; Δ{}
  let _n = rtcall axion_array_len _p  ; Δ{}
  let _t0 = + n 1  ; Δ{}
  let _t0 = call mk 1  ; Δ{} · makes List$Int
  let _t0 = con Nil  ; Δ{}
  let _t1 = call axion_arrop_get$List$Int a 0  ; Δ{a} · makes List$Int
  let _t1 = con Nil  ; Δ{} · makes List$Int
  let _t2 = call reverse$Int _t1  ; Δ{_t1 a} · moves{_t1} · makes List$Int
  let _t2 = con Cons _t0 _t1  ; Δ{_t1} · moves{_t1} · makes List$Int
  let _t3 = call length _t2  ; Δ{_t2 a}
  let _t4 = call axion_arrop_get$List$Int a 1  ; Δ{a} · makes List$Int
  let _t5 = call reverse$Int _t4  ; Δ{_t4} · moves{_t4} · makes List$Int
  let _t6 = call length _t5  ; Δ{_t5}
  let a = call fill$arr$List$Int 3 _t0  ; Δ{_t0} · makes Array$List$Int
  ret + _t3 _t6  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret call axion_arrop_dropfrom$List$Int _p _i  ; Δ{}
  ret call axion_arrop_new$List$Int n x  ; Δ{} · makes Array$List$Int
  ret call reverseOnto$Int xs _t0  ; Δ{} · makes List$Int
  ret case xs of
  ret case xs of
  ret con Cons n _t2  ; Δ{_t2} · moves{_t2} · makes List$Int
  ret newArray n x  ; Δ{} · makes Array
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_Array$List$Int _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
fill n x  =
fill$arr$List$Int n x  =
length xs  =
main  =
mk n  =
reverse$Int xs  =
reverseOnto$Int xs acc  =

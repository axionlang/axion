









      drop _t0 : Integer
      let _d1000000 = call addI y _t0  ; Δ{_t0} · makes Integer
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd0 = loadraw _p+16  ; Δ{}
      let _dd1 = call axion_drop_List _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Int _dd0  ; Δ{}
      let _dd1 = call axion_drop_List$Integer _dd0  ; Δ{}
      let _dd2 = loadraw _p+8  ; Δ{}
      let _dd3 = rtcall axion_bignum_free _dd2  ; Δ{}
      let _t0 = call foldr$$addI z ys  ; Δ{} · makes Integer
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret 0  ; Δ{}
      ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
      ret z  ; Δ{}
    Cons y ys ->
    Nil ->
    drop _t2 : Integer
    drop _t3 : Integer
    drop _t4 : Integer
    else
    else
    else
    let _d1000000 = rtcall axion_bignum_mul n _t4  ; Δ{_t4} · makes Integer
    let _dd2 = == _tag 1  ; Δ{}
    let _dd2 = == _tag 1  ; Δ{}
    let _dd3 = if _dd2 then
    let _dd3 = if _dd2 then
    let _dd4 = == _tag 1  ; Δ{}
    let _dd5 = if _dd4 then
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = call replicateElemCopy x  ; Δ{}
    let _t2 = - n 1  ; Δ{}
    let _t2 = rtcall axion_bignum_from_i64 1  ; Δ{} · makes Integer
    let _t3 = call replicate _t2 x  ; Δ{} · makes List
    let _t3 = rtcall axion_bignum_sub n _t2  ; Δ{_t2} · makes Integer
    let _t4 = call factorial _t3  ; Δ{_t3} · makes Integer
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret con Cons _t1 _t3  ; Δ{_t3} · moves{_t3}
    ret con Nil  ; Δ{}
    ret rtcall axion_bignum_from_i64 1  ; Δ{} · makes Integer
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Integer
  drop _t3 : List$Integer
  drop _t4 : Integer
  drop _t5 : String
  else
  else
  else
  else
  else
  let _d1000000 = putStrLn _t5  ; Δ{_t5}
  let _dd4 = band _p 1  ; Δ{}
  let _dd4 = band _p 1  ; Δ{}
  let _dd5 = if _dd4 then
  let _dd5 = if _dd4 then
  let _dd6 = band _p 1  ; Δ{}
  let _dd7 = if _dd6 then
  let _t0 = < n 1  ; Δ{}
  let _t0 = rtcall axion_bignum_from_i64 0  ; Δ{} · makes Integer
  let _t0 = rtcall axion_bignum_from_i64 2  ; Δ{} · makes Integer
  let _t1 = call replicate 4 20  ; Δ{_t0} · makes List$Int
  let _t1 = rtcall axion_bignum_lt n _t0  ; Δ{_t0}
  let _t2 = &worker$step  ; Δ{_t0 _t1}
  let _t3 = rtcall axion_par_map _t2 48 16 _t1  ; Δ{_t0 _t1} · moves{_t1} · makes List
  let _t4 = call foldr$$addI _t0 _t3  ; Δ{_t0 _t3} · moves{_t0} · makes Integer
  let _t5 = rtcall axion_bignum_to_string _t4  ; Δ{_t4} · makes String
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret 0  ; Δ{}
  ret _d1000000  ; Δ{}
  ret case xs of
  ret if _t0 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_bignum_add a b  ; Δ{} · makes Integer
  ret x  ; Δ{}
addI a b  =
axion_drop_Array _p  =
axion_drop_List _p  =
axion_drop_List$Int _p  =
axion_drop_List$Integer _p  =
factorial n  =
foldr$$addI z xs  =
main  =
replicate n x  =
replicateElemCopy x  =

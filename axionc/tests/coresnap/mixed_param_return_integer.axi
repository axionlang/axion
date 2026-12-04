




      let _dd0 = loadraw _p+16  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      let _dfree = rtcall axion_free _p  ; Δ{}
      ret 0  ; Δ{}
      ret call axion_drop_List _dd0  ; Δ{}
    else
    let $aliascopy0 = rtcall axion_bignum_copy x  ; Δ{} · makes Integer
    let _dd1 = == _tag 1  ; Δ{}
    let _tag = loadraw _p+0  ; Δ{}
    ret $aliascopy0  ; Δ{$aliascopy0} · moves{$aliascopy0}
    ret 0  ; Δ{}
    ret if _dd1 then
    ret rtcall axion_bignum_from_i64 0  ; Δ{} · makes Integer
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t0 : Integer
  drop _t0 : Integer
  drop _t0 : Integer
  drop _t1 : Integer
  drop _t2 : String
  drop picked : Integer
  else
  else
  let _d1000000 = putStrLn _t2  ; Δ{_t2}
  let _d1000000 = rtcall axion_bignum_add n _t0  ; Δ{_t0} · makes Integer
  let _dd2 = band _p 1  ; Δ{}
  let _t0 = rtcall axion_bignum_from_i64 0  ; Δ{} · makes Integer
  let _t0 = rtcall axion_bignum_from_i64 1  ; Δ{} · makes Integer
  let _t0 = rtcall axion_bignum_from_i64 5  ; Δ{} · makes Integer
  let _t1 = call useI _t0  ; Δ{_t0} · makes Integer
  let _t1 = rtcall axion_bignum_lt x _t0  ; Δ{_t0}
  let _t2 = rtcall axion_bignum_to_string _t1  ; Δ{_t1} · makes String
  let picked = call clampNeg n  ; Δ{} · makes Integer
  ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
  ret _d1000000  ; Δ{}
  ret if _dd2 then
  ret if _t1 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
clampNeg x  =
main  =
useI n  =

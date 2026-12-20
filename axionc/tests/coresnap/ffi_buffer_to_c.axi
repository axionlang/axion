



          drop _t6 : String
          drop t : Buffer
          let _d1000000 = putStrLn _t6  ; Δ{_t6}
          let _t6 = call clock t p  ; Δ{t} · makes String
          ret _d1000000  ; Δ{}
        _ ->
      drop _t4 : String
      let _t4 = call clock t p  ; Δ{t} · makes String
      let _t5 = putStrLn _t4  ; Δ{_t4 t}
      ret case _t5 of
    _ ->
    drop _t5 : String
    drop _t6 : String
    let _d1000000 = rtcall axion_strcat "no clock (" _t6  ; Δ{_t6} · makes String
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    let _t1 = rtcall axion_peek_u64 t 0  ; Δ{}
    let _t2 = rtcall axion_peek_u64 t 8  ; Δ{}
    let _t3 = + _t1 _t2  ; Δ{}
    let _t5 = showInt r  ; Δ{} · makes String
    let _t6 = rtcall axion_strcat _t5 ")"  ; Δ{_t5} · makes String
    ret "clock read"  ; Δ{}
    ret 0  ; Δ{}
    ret 0  ; Δ{}
    ret > _t3 0  ; Δ{}
    ret _d1000000  ; Δ{_d1000000} · moves{_d1000000}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{t}
  ; Δ{t}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t2 : String
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = + p 8  ; Δ{t}
  let _t0 = == r 0  ; Δ{}
  let _t1 = - _t0 p  ; Δ{t}
  let _t2 = showInt _t1  ; Δ{t} · makes String
  let _t3 = putStrLn _t2  ; Δ{_t2 t}
  let _t4 = if _t0 then
  let p = rtcall axion_buf_ptr_n t 16  ; Δ{t}
  let r = ffi clock_gettime 1 p [i32,-->i32]  ; Δ{}
  let t = rtcall axion_buf_new 16  ; Δ{} · makes Buffer
  ret case _t3 of
  ret if _dd1 then
  ret if _t4 then
  ret rtcall axion_array_free _p  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
clock t p  =
main  =

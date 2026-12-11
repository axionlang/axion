















            drop f : Buffer
            drop f : Buffer
            let _t23 = call rd f  ; Δ{}
            ret "no pipe"  ; Δ{}
            ret "pipe"  ; Δ{}
            ret 0  ; Δ{}
            ret > _t23 2  ; Δ{}
          else
          else
          let _t18 = call openPipe  ; Δ{} · makes Buffer
          let _t19 = call wr f  ; Δ{}
          let _t20 = call rd f  ; Δ{}
          let _t21 = + _t20 1  ; Δ{}
          let _t22 = == _t19 _t21  ; Δ{}
          let _t24 = if _t22 then
          let _t25 = if _t24 then
          let f = _t18  ; Δ{_t18} · moves{_t18}
          ret putStrLn _t25  ; Δ{}
        _ ->
      drop _t10 : String
      drop _t12 : String
      drop _t13 : String
      drop _t14 : String
      drop _t15 : String
      drop _t16 : String
      drop _t8 : String
      drop m : Buffer
      let _t10 = showInt _t9  ; Δ{_t8 m} · makes String
      let _t11 = call total m  ; Δ{_t10 _t8 m}
      let _t12 = showInt _t11  ; Δ{_t10 _t8} · makes String
      let _t13 = rtcall axion_strcat " " _t12  ; Δ{_t10 _t12 _t8} · makes String
      let _t14 = rtcall axion_strcat _t10 _t13  ; Δ{_t10 _t13 _t8} · makes String
      let _t15 = rtcall axion_strcat " " _t14  ; Δ{_t14 _t8} · makes String
      let _t16 = rtcall axion_strcat _t8 _t15  ; Δ{_t15 _t8} · makes String
      let _t17 = putStrLn _t16  ; Δ{_t16}
      let _t7 = call tag m  ; Δ{m}
      let _t8 = showInt _t7  ; Δ{m} · makes String
      let _t9 = call num m  ; Δ{_t8 m}
      let m = call fillMixed 2 6  ; Δ{} · makes Buffer
      ret case _t17 of
    _ ->
    let _dd0 = loadraw _p+8  ; Δ{}
    let _dfree = rtcall axion_free _p  ; Δ{}
    ret 0  ; Δ{}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret axsb  ; Δ{axsb} · moves{axsb}
    ret call axion_drop_List _dd0  ; Δ{}
  ; Δ{axsb}
  ; Δ{axsb}
  ; Δ{axsb}
  ; Δ{axsb}
  ; Δ{axsb}
  ; Δ{axsb}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  ; Δ{}
  drop _t1 : String
  drop _t3 : String
  drop _t4 : String
  drop _t5 : String
  drop p : Buffer
  else
  else
  else
  else
  else
  else
  else
  let _dd1 = band _p 1  ; Δ{}
  let _t0 = call lo p  ; Δ{p}
  let _t0 = rtcall axion_buf_ptr_n axsb 16  ; Δ{axsb}
  let _t0 = rtcall axion_buf_ptr_n axsb 16  ; Δ{axsb}
  let _t0 = rtcall axion_buf_ptr_n axsb 8  ; Δ{axsb}
  let _t0 = rtcall axion_poke_u32 axsb 0 rd  ; Δ{axsb}
  let _t0 = rtcall axion_poke_u64 axsb 0 lo  ; Δ{axsb}
  let _t0 = rtcall axion_poke_u8 axsb 0 tag  ; Δ{axsb}
  let _t1 = < axsr 1  ; Δ{axsb}
  let _t1 = < axsr 1  ; Δ{axsb}
  let _t1 = < axsr 1  ; Δ{axsb}
  let _t1 = rtcall axion_poke_u32 axsb 4 num  ; Δ{axsb}
  let _t1 = rtcall axion_poke_u32 axsb 4 wr  ; Δ{axsb}
  let _t1 = rtcall axion_poke_u64 axsb 8 hi  ; Δ{axsb}
  let _t1 = showInt _t0  ; Δ{p} · makes String
  let _t2 = + _t0 _t1  ; Δ{axsb}
  let _t2 = < axst 1  ; Δ{axsb}
  let _t2 = < axst 1  ; Δ{axsb}
  let _t2 = call hi p  ; Δ{_t1 p}
  let _t3 = rtcall axion_poke_u64 axsb 8 total  ; Δ{axsb}
  let _t3 = showInt _t2  ; Δ{_t1} · makes String
  let _t4 = < axst 1  ; Δ{axsb}
  let _t4 = rtcall axion_strcat " " _t3  ; Δ{_t1 _t3} · makes String
  let _t5 = rtcall axion_strcat _t1 _t4  ; Δ{_t1 _t4} · makes String
  let _t6 = putStrLn _t5  ; Δ{_t5}
  let axsb = call mk__Fds 0 0  ; Δ{} · makes Buffer
  let axsb = call mk__Mixed 0 0 0  ; Δ{} · makes Buffer
  let axsb = call mk__Pair 0 0  ; Δ{} · makes Buffer
  let axsb = rtcall axion_buf_new 16  ; Δ{} · makes Buffer
  let axsb = rtcall axion_buf_new 16  ; Δ{} · makes Buffer
  let axsb = rtcall axion_buf_new 8  ; Δ{} · makes Buffer
  let axsr = ffi memset _t0 axsx0 axsx1  ; Δ{axsb}
  let axsr = ffi memset _t0 axsx0 axsx1  ; Δ{axsb}
  let axsr = ffi pipe _t0  ; Δ{axsb}
  let axst = + _t0 _t1  ; Δ{axsb}
  let axst = + _t0 _t1  ; Δ{axsb}
  let axst = + _t2 _t3  ; Δ{axsb}
  let p = call fillPair 1 8  ; Δ{} · makes Buffer
  ret case _t6 of
  ret if _dd1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t1 then
  ret if _t2 then
  ret if _t2 then
  ret if _t4 then
  ret rtcall axion_array_free _p  ; Δ{}
  ret rtcall axion_peek_u32 axsr 0  ; Δ{}
  ret rtcall axion_peek_u32 axsr 4  ; Δ{}
  ret rtcall axion_peek_u32 axsr 4  ; Δ{}
  ret rtcall axion_peek_u64 axsr 0  ; Δ{}
  ret rtcall axion_peek_u64 axsr 8  ; Δ{}
  ret rtcall axion_peek_u64 axsr 8  ; Δ{}
  ret rtcall axion_peek_u8 axsr 0  ; Δ{}
axion_drop_Array _p  =
axion_drop_List _p  =
fillMixed axsx0 axsx1  =
fillPair axsx0 axsx1  =
hi axsr  =
lo axsr  =
main  =
mk__Fds rd wr  =
mk__Mixed tag num total  =
mk__Pair lo hi  =
num axsr  =
openPipe  =
rd axsr  =
tag axsr  =
total axsr  =
wr axsr  =
